extends RefCounted
## V. THE MOUTH (PLAN.md, section 4): the cave the house was built over. Its one image: a white grinning face eleven metres high that stands in black water up to
## its lower gums, under a ring of red paper lanterns, and its twin in the water. The tongue is the stair. Its one light: the lanterns; and somebody has left a
## lamp on in its throat, so that the shadows of its teeth lie out over the water and breathe.
## Axes: the middle of the way in, on the floor of the kora; one goes in toward -z.
##   nine handsome stones, worn hollow, straight ahead: they sink (T4). The mossy ones that wind along the side are the way
##   on every ledge of the rock the small clay faces of all who have gone up
##   the throat goes west and up, the gullet south and up; behind the eyes there is a floor to stand on; at the top a bridge over the roofs, in the open air

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Glass := preload("res://black_ninth/bn_glass.gd")
const KEYS := ["flame", "g.oil", "p.lant", "parch", "l.crimson", "c.crimson", "h.black"]

const WARM := Color(1.0, 0.70, 0.40)
const RED := Color(1.0, 0.055, 0.030)      # (redder than it looks: the picture's own curve pulls a strong red toward orange)
const HOLE := Vector3(2.0, 6.08, -12.45)      # the middle of its left eye's hole (its own left); the other has the same place across
const LEVEL := -0.35                    # the water
const WAY := [[2.55, -1.95, 0.52], [3.25, -2.78, 0.55], [3.72, -3.80, 0.60], [3.62, -4.88, 0.56], [3.05, -5.82, 0.58], [2.15, -6.45, 0.60], [1.45, -7.30, 0.56], [0.92, -8.20, 0.55]]      # the rough stones: x, z, r
const WORN := [[0.0, -2.35], [0.0, -3.55], [0.0, -4.75], [0.0, -5.95], [0.0, -7.15]]                                                                                                              # the handsome ones
const S_ := 4.6                         # half the face's width, in metres
const AT := Vector3(0, 4.62, -15.55)    # the middle of its plane
const JAW := 0.26                       # how far it has been opened, in its own measure
const RING := Vector3(0, 9.7, -6.45)    # the middle of the lanterns' hoop. (Its north end stays a hand clear of the forehead: at 5.7 m round (0, -7.4) four lanterns hung inside the head)
const RING_R := 5.15
## the black of its mouth in the carving, row by row: [row, from column, to column]
const GAPE := [[129, 57, 112], [130, 56, 112], [131, 56, 112], [132, 57, 111], [133, 57, 111], [134, 58, 110], [135, 58, 110], [136, 59, 110], [137, 59, 109], [138, 60, 109], [139, 60, 108], [140, 60, 108], [141, 61, 108], [142, 61, 107],
	[143, 61, 107], [144, 62, 106], [145, 62, 106], [146, 63, 105], [147, 63, 104], [148, 64, 104], [149, 65, 103], [150, 65, 102], [151, 66, 102], [152, 66, 101], [153, 67, 101], [154, 69, 100], [155, 70, 99], [156, 72, 98], [157, 74, 96], [158, 78, 93]]
const LEDGES := [0.95, 1.75, 2.6, 3.5, 4.45, 5.5]

const NOTES := [
	{"kind": "look", "id": "face", "name": "The ninth face", "say": "Look at the face", "sub": "It was here first", "p": Vector3(0.0, 1.4, -0.9), "toward": Vector3(0, 5.6, -13), "reach": 3.0, "box": [-4.9, -0.3, -15.4, 4.9, 10.4, -10.0], "view": true,
		"text": "*No. 1.* Eight of them hang in the passage. This is the ninth. The others are for the Orders, and this one is what they are laughing at.\n\nIt was in the cave when he found the cave. Only the mouth was shut."},
	{"kind": "look", "id": "stones", "name": "The stones", "say": "Look at the stones", "sub": "Two ways of getting your feet wet", "p": Vector3(0.9, 1.0, -1.1), "toward": Vector3(0.4, -0.2, -3.4), "reach": 2.6, "box": [-0.8, -0.4, -3.2, 0.8, 0.02, -2.2],
		"text": "*No. 3.* Nine good stones, hollowed by a great many feet, straight to the door. Along the side some others, green, which nobody seems to use.\n\nOne follows those who went before. That is what they are for."},
	{"kind": "look", "id": "clear", "name": "The water", "say": "Look into the water", "sub": "One can see into it", "p": Vector3(1.6, 1.0, -0.9), "toward": Vector3(2.6, -1.0, -3.6), "reach": 2.4, "box": [1.2, -0.5, -4.4, 4.2, -0.3, -1.8], "view": true, "after": "guest.gone",
		"text": "It has a bottom. There are shoes on it, one under every stone that gives way, and hats that took longer.

It was never only water that they were afraid of. Now it is, and it comes to the waist."},
	{"kind": "look", "id": "votives", "name": "Small faces", "say": "Look at the ledges", "sub": "Clay, each as big as a hand", "at": [Vector3(6.4, 1.3, -0.9), Vector3(-6.4, 1.3, -0.9)], "reach": 3.2, "first": 0.5, "each": [[7.0, 0.9, -5.0, 9.6, 3.4, -1.0], [-9.6, 0.9, -5.0, -7.0, 3.4, -1.0]],
		"text": "Everyone who has been taken up through it leaves his face here first. One presses it into the clay, and it is not a good likeness.\n\nThere are five hundred and some. I have never been asked to count these."},
	{"kind": "look", "id": "teeth", "name": "One gold tooth", "say": "Look at the tooth", "sub": "The third from the middle", "p": Vector3(-0.5, 1.9, -10.0), "toward": Vector3(-1.22, 3.26, -11.2), "reach": 3.0, "box": [-1.52, 2.62, -12.4, -0.92, 3.92, -10.6],
		"text": "*No. 4.* The gilding of the third tooth is from the ceiling of the Sultan's bath. He said that it had always bothered him, that they were all alike."},
	{"kind": "look", "id": "tongue", "name": "The tongue", "say": "Look at the tongue", "sub": "It goes on for longer than one would think", "p": Vector3(0.0, 1.2, -16.4), "reach": 2.4, "box": [-1.10, -0.45, -18.5, 1.10, 1.15, -10.5],
		"text": "Felt, dyed in the first vat, forty metres in one piece. It goes all the way up and is nailed at the top with eight nails.\n\n*They wanted to know whether one is swallowed or whether one speaks. He said that it depends on which way one is walking.*"},
	{"kind": "look", "id": "roofs", "name": "Over the roofs", "say": "Look down", "sub": "The third watch has just gone round", "p": Vector3(-12.9, 16.1, 2.7), "toward": Vector3(-20.0, 8.0, 16.0), "reach": 2.2, "view": true, "box": [-13.8, 15.0, 3.4, -9.2, 16.1, 3.8],
		"text": "From here one sees who comes. They come up the stair with their hats in their hands, and look at the roofs, and count the eaves.\n\nNobody has ever looked up here. I used to wave."},
]
const LINES := {      # what is outlined for these, by the names of what moves here (no box finds it)
	"stones": ["Worn0", "Worn1", "Worn2", "Worn3", "Worn4"],
}

const HINTS := {
	"Climb up behind the eyes": {"sub": "Iron rungs, and a trap at the top", "name": "The rungs"},
	"Climb down": {"sub": "", "name": "The rungs"},
	"Say good evening": {"name": "The horn", "sub": "Iron, and as wide at the other end as a child is tall", "box": [-0.42, 4.7, -14.66, 0.42, 5.75, -12.7]},
}
const LIES := [
	["incense", 5.721, 0.650, -1.019, 0.0, "On the rack of lamps", 4],
	["lamp", -6.132, 0.650, -1.067, 0.0, "It is the thousand and eighth", 1],
	["handwheel", -9.900, 15.000, 2.000, 40.0, "Dropped, and not looked for", 1],
	["quill", 1.900, 0.000, -0.700, 110.0, "The water has put it here", 1],
]


static func materials(m: Object) -> void:
	BnMats.variant(m, "n.plank", "n.wornm", {"tint": "cdbca4", "gain": 1.25})      # (where the watchers' feet stand)
	BnMats.variant(m, "n.blk", "n.blkm", {"rough_min": 0.40, "rough_add": 0.22})      # (the jambs: polished, each had the ring of lanterns in it as one burnt spot)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(minf(x0, x1), minf(z0, z1)), V(maxf(x0, x1), minf(z0, z1)), V(maxf(x0, x1), maxf(z0, z1)), V(minf(x0, x1), maxf(z0, z1))])


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-10.85, -60.0, -17.6), Vector3(60.0, 60.0, 1.08)), Kit.span(Vector3(-60.0, -60.0, -17.6), Vector3(-10.85, 60.0, 1.08)), Kit.span(Vector3(-60.0, -60.0, -60.0), Vector3(60.0, 60.0, -17.6)), Kit.span(Vector3(-60.0, -60.0, 1.08), Vector3(60.0, 60.0, 60.0))]      # (the cave, the gullet, the throat, and the bridge, which is out of doors)
	z.set_meta("start", [Vector3(1.2, 0.1, 0.4), 0.0])
	z.set_meta("airs", [{"box": AABB(Vector3(-14.4, 13.6, 0.55), Vector3(9.4, 16.0, 13.0)), "sky": true, "fog": 1.0, "exp": 1.7, "ambe": 2.4}])      # (the bridge is out of doors, and by now it is night there)
	_cave(z, k)
	_shore(z, k)
	_stones(z, k)
	_face(z, k)
	_ring(z, k)
	_throat(z, k)
	_gullet(z, k)
	_bridge(z, k)
	_light(z)


# ------------------------------------------------------------------ the rock
static func _rock() -> Dictionary:
	return {"amp": 1.7, "size": 6.5, "seed": 4, "strata": 1.4, "ledges": LEDGES, "shelf": 0.42, "shelved": func(p: Vector3) -> float: return 1.0 if absf(p.x) > 6.5 else 0.0,
		"calm": func(p: Vector3) -> float: return 0.45 + 0.55 * smoothstep(5.0, 8.0, p.y)}


static func _cave(z: Node3D, k: Kit) -> void:
	var o := _rock()
	var at := {"at": V(0, -8.0), "step": 0.5, "high": 4.2, "lean": 0.03,
		"holes": [[W(0, 1.9, -16.0), W(1.95, 2.3, 2.2)], [W(0, 5.9, -16.0), W(3.05, 1.6, 2.2)]]}      # (where its throat goes through, and the room behind its eyes, as far as its boards)
	Crag.wall(k, "n.rockd", Crag.rounded(PackedVector2Array([V(6.2, 0.1), V(10.0, 0.0), V(10.0, -16.6), V(-10.0, -16.6), V(-10.0, 0.0), V(-6.2, 0.1)]), 3.2), -2.7, 14.6, o.merged(at))
	# over and beside the way in
	Crag.wall(k, "n.rockd", PackedVector2Array([V(-8.4, 0.2), V(8.4, 0.2)]), 7.22, 14.8, o.merged({"at": V(0, -8.0), "step": 0.5, "body": false, "ledges": []}, true))
	Crag.vault(k, "n.rockd", -10.4, -17.0, 10.4, 0.9, 15.2, {"amp": 2.6, "size": 5.0, "seed": 9, "strata": 0.0, "brim": 4.0, "drop": 4.6})
	k.sol_box(-10.5, 11.0, 0.2, 10.5, 15.0, 1.2)
	k.flat("n.rockd", rect(-10.6, -17.2, 10.6, 0.6), -2.62)
	k.sol_floor(rect(-10.6, -17.2, 10.6, 0.6), -2.4, 0.5)
	_water(z)
	# the way in: from the kora's own wall to the rock, a frame of black stone, and the lintel's teeth are the kora's
	for s: float in [-1.0, 1.0]:
		k.sb("n.blkm", minf(s * 4.5, s * 6.8), -0.6, -0.55, maxf(s * 4.5, s * 6.8), 7.0, 1.46, 0.03, "b")
		k.bx("n.giltb", minf(s * 4.49, s * 4.52), 0.0, -0.34, maxf(s * 4.49, s * 4.52), 7.0, -0.28, 0.0, "tb")
	k.bx("n.blk", -6.4, 7.0, -0.55, 6.4, 8.3, 1.46, 0.03, "")
	k.bx("n.blk", -6.4, 7.0, -1.66, 6.4, 7.46, -0.50, 0.03, "s")      # (a brow of the same stone, which the rock over it stands on: hanging free, the rock showed the kora its back)
	k.bx("n.blk", -6.7, 8.3, -0.75, 6.7, 8.62, 1.46, 0.03, "")
	k.flat("f.temple", rect(-4.52, -1.45, 4.52, 1.46), 0.0)
	k.sb("n.bas", -5.0, -2.5, -1.55, 5.0, -0.004, 0.0, 0.03, "b")
	k.sol_floor(rect(-4.52, -1.5, 4.52, 1.6), 0.0, 0.5)
	# drops that have hung there for longer than the house
	for j in 26:
		var x := lerpf(-8.6, 8.6, P.h1(j, 11))
		var zz := lerpf(-15.0, -1.5, P.h1(j, 12))
		var l := 0.5 + 1.9 * pow(P.h1(j, 13), 2.0)
		if V(x, zz + 7.4).length() < 6.6 and P.h1(j, 14) > 0.35:
			l *= 0.5
		k.push(k.at(W(x, 13.9 - 2.4 * clampf((absf(x) - 6.0) / 3.0, 0.0, 1.0), zz)))
		k.lathe("n.rockd", PackedVector2Array([V(0.0, -l), V(0.035, -l * 0.92), V(0.07, -l * 0.6), V(0.16, -l * 0.25), V(0.34, 0.2), V(0.5, 0.9)]), 9)
		k.pop()
	z.get("cast_only").append([Transform3D(Basis.IDENTITY, W(0, 15.8, -8.0)), Vector3(24.0, 0.4, 20.0)])
	# five hundred small faces on the ledges
	var m: RefCounted = z.get("mats")
	var names := ["mouth", "nurse", "master", "sleeper", "flatterer", "reader", "unblinking"]
	var i := 0
	for s: float in [-1.0, 1.0]:
		for y: float in LEDGES:
			var zz := -1.9
			while zz > -14.2:
				i += 1
				var h := P.h1(i, 21)
				zz -= 0.19 + 0.10 * h
				if P.h1(i, 22) > 0.93:
					zz -= 0.35
					continue
				var plain := Vector3(s * 10.0, y - 0.013, zz)
				var over := Vector3(s * 10.0, y + 0.013, zz)
				if absf(zz + 1.6) < 2.6 or absf(zz + 16.6) < 3.0:      # (the corners are round there)
					continue
				var edge := Crag.out(plain, o) + 0.03 * (y + 2.7)
				var back := Crag.out(over, o) + 0.03 * (y + 2.7)
				var x := s * (10.0 - lerpf(back + 0.05, edge - 0.10, 0.35 + 0.4 * P.h1(i, 23)))
				var nm := Masks.mask(k, m, names[int(P.h1(i, 24) * 6.99)] if P.h1(i, 25) > 0.2 else "mouth", 0.078 + 0.018 * float(int(P.h1(i, 26) * 2.99)), {"lod": 13, "bare": true, "stuff": "clay"})
				k.put(nm, Transform3D(Basis(Vector3.UP, -s * PI * 0.5 + (P.h1(i, 27) - 0.5) * 0.7) * Basis(Vector3.RIGHT, -0.18 - 0.25 * P.h1(i, 28)), W(x, y + 0.115, zz)))
				if i % 17 == 5:
					O.light_butter(k, W(x - s * 0.12, y, zz + 0.10), 0.0, 1.2)


## the water. It is black and it is still, and everything over it stands in it once more, head down (bn_glass.gd, hang(): a glass lying on its back; bn_pool.gdshader). Only round
## the stones it is never quite still, and nobody has found out why
static func _water(z: Node3D) -> void:
	var host: Node = z.get("host")
	var out: Dictionary = Glass.hang(z, "Water", Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), W(0, LEVEL, 0)), [Rect2(-10.6, 0.2, 21.2, 16.8)], {"shader": "res://black_ninth/shaders/bn_pool.gdshader",
		"px": Vector2i(1024, 768), "far": 34.0, "from": 9.0, "also": Glass.HIM, "zones": ["kora", "temple"], "fades": true, "when": func() -> bool:
			var e: Vector3 = z.transform.affine_inverse() * (host.get("cam") as Camera3D).global_position
			return absf(e.x) < 10.6 and e.z > -20.0 and e.z < 13.5 and e.y < 9.0})
	var mat: ShaderMaterial = out["mat"]
	mat.set_shader_parameter("drop", Vector4(3.4, -30.2, 6.0, 0.022))
	var at := PackedVector4Array()
	for q: Array in WAY:
		var p: Vector3 = z.transform * W(q[0], 0, q[1])
		at.append(Vector4(p.x, p.z, float(q[2]) * 1.05, 0.0))
	for q: Array in WORN:
		var p: Vector3 = z.transform * W(q[0], 0, q[1])
		at.append(Vector4(p.x, p.z, 0.72, 0.46))
	var n := at.size()
	at.resize(14)
	mat.set_shader_parameter("stone", at)
	mat.set_shader_parameter("stones", n)
	mat.set_shader_parameter("deep", Vector3(0.0035, 0.0030, 0.0032))
	mat.set_shader_parameter("least", 0.14)      # (what it gives back straight down: a little more than water does, so that the grin is there from the first stone as well)
	P.clears(z, "", Vector3(0.018, 0.060, 0.052), 6.0, mat)
	var pane: MeshInstance3D = (out["pane"] as Callable).call(0)
	pane.transform = Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), W(0, LEVEL, -0.2))
	z.add_child(pane)
	z.set_meta("glass", true)      # (whoever stands on its shore stands in it too)


# ------------------------------------------------------------------ this side of the water
static func _shore(z: Node3D, k: Kit) -> void:
	for s: float in [-1.0, 1.0]:      # two racks of lamps on the last of the floor
		k.push(k.at(W(s * 5.95, 0, -1.0)))
		k.sb("n.bas", -0.95, -2.5, -0.55, 0.95, 0.10, 0.5, 0.02, "b")
		k.push(k.at(W(0, 0.10, 0.0)))
		O.butter_rows(k, 1.5, 4, 8, {"out": 9 if s > 0.0 else 3})
		k.pop()
		k.pop()
		z.call("omni", W(s * 5.9, 1.55, -1.5), WARM, 1.5, 5.5, {"fog": 0.25, "spec": 0.08, "shadow": true, "att": 1.2})
	P.hook(z, k, W(4.52, 1.35, 0.55), -PI * 0.5, "crimson", "The stones let you pass, today")


## what happens to whoever goes in
static func _fished(z: Node3D, from: Vector3) -> void:
	var host: Node = z.get("host")
	host.call("sound", "splash", z.transform * from, 1.0)
	host.call("haul_in", z.get("id"), [from, W(from.x, -1.9, from.z), W(lerpf(from.x, 1.4, 0.6), -2.0, lerpf(from.z, -1.0, 0.5)), W(1.4, -1.0, -1.9), W(1.4, 0.05, -0.7)], 3.6, {"dark": 0.86, "look": AT + W(0, 1.0, 3.0), "then": func() -> void:
		host.call("set_flag", "fell.stones")
		host.call("toast", "A boat-hook", "Somebody has you by the collar, and stands you on the edge, and wrings out your sleeve for you. He has done it several times today.\n\n“The green ones,” he says. “Nobody ever asks me.”", 9.0)})


static func _stones(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# the way: rough, green, and they stand on the ground
	for j in WAY.size():
		var q: Array = WAY[j]
		var r: float = q[2]
		k.push(k.at(W(q[0], 0, q[1]), j * 1.3))
		var rows: Array = []
		for i in 7:
			var t: float = [0.0, 0.30, 0.62, 0.86, 1.0, 1.06, 1.16][i]
			var y: float = [0.03, 0.03, 0.022, 0.0, -0.05, -0.45, -2.6][i]
			var row := PackedVector3Array()
			for c in 25:
				var a := TAU * (c % 24) / 24.0
				var w := 1.0 + 0.07 * sin(a * 3.0 + j) + 0.05 * sin(a * 5.0 + j * 2.1)
				row.append(W(cos(a) * r * t * w, y + 0.008 * sin(a * 4.0 + j) * t, sin(a) * r * t * w))
			rows.append(row)
		k.sheet("n.moss", rows, true, 1.0)
		k.pop()
		k.sol_cyl(W(q[0], -2.6, q[1]), r * 1.02, 2.61)
	k.sol_box(1.9, -2.6, -2.2, 3.0, -0.0, -1.4)
	# the handsome ones: each on a counterweight
	for j in WORN.size():
		var q := Kit.new()
		var rows: Array = []
		for i in 6:
			var t: float = [0.0, 0.45, 0.80, 0.97, 1.0, 1.0][i]
			var y: float = [-0.030, -0.018, 0.0, -0.004, -0.03, -0.42][i]
			var row := PackedVector3Array()
			for c in 33:
				var a := TAU * (c % 32) / 32.0
				var co := signf(cos(a)) * pow(absf(cos(a)), 0.45)
				var si := signf(sin(a)) * pow(absf(sin(a)), 0.45)
				row.append(W(co * 0.72 * t, y, si * 0.46 * t))
			rows.append(row)
		q.sheet("n.bas", rows, true, 1.0)
		q.sol_box(-0.70, -0.40, -0.45, 0.70, -0.008, 0.45)
		var home := W(WORN[j][0], 0.0, WORN[j][1])
		var node: Node3D = z.call("mover", "Worn%d" % j, q, Transform3D(Basis.IDENTITY, home), true)
		var st := {"d": 0.0, "to": 0.0, "t": 0.0}
		z.call("tick", func(dt: float) -> void:
			if float(st["t"]) > 0.0:
				st["t"] = float(st["t"]) - dt
				if float(st["t"]) <= 0.0:
					st["to"] = 0.0
			var was: float = st["d"]
			st["d"] = move_toward(was, float(st["to"]), dt * (1.5 if float(st["to"]) > was else 0.35))
			if float(st["d"]) != was:
				node.position = home - W(0, 1.7 * float(st["d"]) * float(st["d"]), 0))
		z.call("snare", home + W(0, 0.3, 0), W(0.62, 0.8, 0.40), func() -> void:
			st["to"] = 1.0
			st["t"] = 5.0
			host.call("sound", "slab", z.transform * home, 0.9)
			_fished(z, home + W(0, 0.02, 0)), {"again": true, "when": func() -> bool: return not bool(host.call("paid", "crimson"))})
	# and whoever misses them all
	z.call("snare", W(0, -1.5, -8.0), W(10.0, 0.9, 9.0), func() -> void:
		var p: Vector3 = z.transform.affine_inverse() * (host.get("walker") as Node3D).global_position
		_fished(z, p), {"again": true})


# ------------------------------------------------------------------ the face
static func _open(p: Vector3) -> Vector3:
	return p - W(0, JAW * smoothstep(-0.36, -0.80, p.y), 0)


static func _face(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var key := Masks.material(m, "mouth")
	var src: Array = Masks.grid("mouth")
	var rows: Array = []
	for r in src.size():
		var row := PackedVector3Array()
		for p: Vector3 in src[r]:
			row.append(_open(p) * S_)
		rows.append(row)
	var skip := {}
	for q: Array in GAPE:
		for c in range(int(q[1]), int(q[2])):
			skip[int(q[0]) * 1000 + c] = true
	for e: Array in [[88, 60], [88, 108]]:      # the pupils: somebody may be standing behind them
		for r in range(-2, 2):
			for c in range(-2, 2):
				skip[(int(e[0]) + r) * 1000 + int(e[1]) + c] = true
	var cheek := {}      # beside the gape the carving turns inward and the paint would be drawn out: that is flesh
	for q: Array in GAPE:
		for c in range(int(q[1]) - 5, int(q[1])):
			cheek[int(q[0]) * 1000 + c] = true
		for c in range(int(q[2]), int(q[2]) + 5):
			cheek[int(q[0]) * 1000 + c] = true
	k.push(Transform3D(Basis.IDENTITY, AT))
	var nr := rows.size()
	var n: int = (rows[0] as PackedVector3Array).size()
	# its outside, and four centimetres behind it the wood it is carved from
	for side in 3:
		var b: Variant = k.buf([key, "n.tar", "n.gum"][side])
		var base: int = b.v.size()
		for r in nr:
			var row: PackedVector3Array = rows[r]
			var up: PackedVector3Array = rows[mini(r + 1, nr - 1)]
			var dn: PackedVector3Array = rows[maxi(r - 1, 0)]
			for c in n:
				var du := row[mini(c + 1, n - 1)] - row[maxi(c - 1, 0)]
				var dv := up[c] - dn[c]
				var N := dv.cross(du).normalized()
				var T := du.normalized()
				b.v.append(k.xf * (row[c] - (N * 0.05 if side == 1 else Vector3.ZERO)))
				b.n.append(k.xf.basis * (N if side != 1 else -N))
				b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
				b.u.append(Vector2(float(c) / (n - 1), float(r) / (nr - 1)) if side == 0 else Vector2(row[c].x, -row[c].y))
		for r in nr - 1:
			for c in n - 1:
				if skip.has(r * 1000 + c) or (side == 0 and cheek.has(r * 1000 + c)) or (side == 2 and not cheek.has(r * 1000 + c)):
					continue
				var i0 := base + r * n + c
				if side != 1:
					b.i.append_array(PackedInt32Array([i0, i0 + 1, i0 + n, i0 + 1, i0 + n + 1, i0 + n]))
				else:
					b.i.append_array(PackedInt32Array([i0, i0 + n, i0 + 1, i0 + 1, i0 + n, i0 + n + 1]))
	# the thickness of its lips, and of the lids round its pupils
	for q: int in skip:
		var r := q / 1000
		var c := q % 1000
		for e: Array in [[-1, 0, r, c, r, c + 1], [1, 0, r + 1, c, r + 1, c + 1], [0, -1, r, c, r + 1, c], [0, 1, r, c + 1, r + 1, c + 1]]:
			if skip.has((r + int(e[0])) * 1000 + c + int(e[1])):
				continue
			var a: Vector3 = rows[e[2]][e[3]]
			var d: Vector3 = rows[e[4]][e[5]]
			var mid: Vector3 = (rows[r][c] + rows[r + 1][c + 1]) * 0.5
			var N: Vector3 = mid - (a + d) * 0.5
			N.z = 0.0
			var deep := Vector3(0, 0, -0.18 if r > 100 else -0.12)
			if r > 100 and int(e[0]) == -1 and absf(mid.x) > 0.9:      # (the upper lip over the outer teeth ends within them: 4 cm behind them it drew a black line across each)
				deep.z = -0.11
			k.quad("n.gum" if r > 100 else "n.tar", a, d, d + deep, a + deep, N.normalized())
	k.pop()
	# horns, tusks and ears, and what it leans on
	if not k.has_part("mouth_trim"):
		var p := k.part("mouth_trim", 0.0)
		p.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * S_), Vector3.ZERO))
		Masks.trim(p, "mouth", false)
		p.pop()
	k.stands("mouth_trim")
	k.put("mouth_trim", Transform3D(Basis.IDENTITY, AT))
	for s: float in [-1.0, 1.0]:      # what holds it to the rock: raking struts, and planks between them
		for q: Array in [[W(3.45, 1.2, -15.2), W(3.9, -1.0, -17.2)], [W(3.5, 5.2, -15.0), W(3.8, 2.2, -17.2)], [W(3.0, 8.6, -15.2), W(3.4, 5.6, -17.2)]]:
			k.tube("n.beam", PackedVector3Array([(q[0] as Vector3) * W(s, 1, 1), (q[1] as Vector3) * W(s, 1, 1)]), 0.13, 8, true)
		k.wall("n.tar", V(minf(s * 2.75, s * 4.2), -15.55), V(maxf(s * 2.75, s * 4.2), -15.55), 0.06, -0.4, 9.0, [], {"at": V(0, -18.0), "solid": false, "back": true})
	# one cannot walk into it
	for s: float in [-1.0, 1.0]:      # (his cheeks. Behind the eyes there is a floor at 4.42, and two who lean on it: up there the stone begins beside them, not under their feet)
		k.sol_box(minf(s * 2.1, s * 4.9), -2.6, -16.6, maxf(s * 2.1, s * 4.9), 4.22, -13.2)
		k.sol_box(minf(s * 2.78, s * 4.9), 4.22, -16.6, maxf(s * 2.78, s * 4.9), 10.0, -13.2)
	k.sol_box(-3.6, 3.62, -14.4, 3.6, 4.30, -12.4)
	for s: float in [-1.0, 1.0]:
		k.sol_hull(PackedVector3Array([W(s * 1.25, -0.4, -12.6), W(s * 1.25, -0.4, -13.8), W(s * 2.2, -0.4, -12.6), W(s * 2.2, -0.4, -13.8), W(s * 1.8, 3.6, -12.6), W(s * 1.8, 3.6, -13.8), W(s * 2.4, 3.6, -12.6), W(s * 2.4, 3.6, -13.8)]))
	_tongue(k)
	_palate(k)
	_teeth(k)


## its upper teeth from behind, and the gum they stand in. In front they are carved out of the face; whoever stood on the tongue saw the edge of a plank, and over it into the hollow of the mask
static func _teeth(k: Kit) -> void:
	const GAPS := [-1.60, -1.27, -0.90, -0.45, 0.0, 0.45, 0.90, 1.27, 1.60]
	var gum: Array = []
	for r in 11:
		var v := r / 9.0
		var row := PackedVector3Array()
		for c in 81:
			var x := lerpf(-1.60, 1.60, c / 80.0)
			var co := pow(absf(x) / 1.75, 1.0 / 0.62)
			var top := 0.54 + 3.05 * pow(maxf(0.0, 1.0 - co * co), 0.275)
			var arch := 0.0      # (over the middle of a tooth the gum stands higher)
			for j in 8:
				if x >= GAPS[j] and x <= GAPS[j + 1]:
					arch = sin(PI * (x - float(GAPS[j])) / (float(GAPS[j + 1]) - float(GAPS[j])))
			var low := minf(top - 0.02, 2.690 + 0.040 * arch)
			if r == 10:      # (and in under the lip)
				row.append(W(x, 2.505, -13.44 - 0.0135 * x * x))
			else:
				row.append(W(x, lerpf(top, low, v), -13.555 - 0.0135 * x * x - 0.150 * sin(PI * minf(1.0, pow(v, 0.7)) * 0.80) * (0.80 + 0.20 * arch)))
		gum.append(row)
	k.sheet("n.gum", gum, false, 1.0)
	for j in 8:
		var x0: float = GAPS[j]
		var x1: float = GAPS[j + 1]
		var c := W((x0 + x1) * 0.5, 0.0, -13.560 - 0.0135 * pow((x0 + x1) * 0.5, 2.0))
		var hw := (x1 - x0) * 0.5 - 0.012
		var rows: Array = []
		for r in 12:
			var u: float = [0.0, 0.12, 0.24, 0.36, 0.50, 0.64, 0.76, 0.86, 0.92, 0.96, 0.985, 1.0][r]      # (from behind a front tooth is a shovel: broad and straight at its edge. Round at the foot, eight of them were gourds on a string)
			var y := lerpf(2.88 if j > 0 and j < 7 else 2.72, 2.400 + 0.010 * absf(j - 3.5), u)
			var a := hw * (0.84 + 0.16 * smoothstep(0.10, 0.80, u)) * (1.0 if u < 0.88 else sqrt(maxf(0.0, 1.0 - pow((u - 0.88) / 0.124, 3.0))))
			var d := lerpf(0.100, 0.020, pow(u, 0.9)) + 0.022 * exp(-pow((u - 0.42) / 0.12, 2.0))
			var row := PackedVector3Array()
			for q in 19:
				var t := TAU * q / 18.0
				row.append(c + W(a * signf(cos(t)) * pow(absf(cos(t)), 0.7), y, d * signf(sin(t)) * pow(absf(sin(t)), 0.8)))
			rows.append(row)
		k.sheet("n.gilt2" if j == 2 else "n.tooth", rows, true, 1.0)


## where the tongue's upper side is, along its middle: four steps in it
static func _tongue_y(zz: float) -> float:
	var y := 0.60
	for q: float in [-13.05, -12.0, -10.95, -9.9]:
		y -= 0.145 * smoothstep(q - 0.09, q + 0.09, zz)
	return y - 0.30 * pow(clampf((zz + 9.35) / 0.95, 0.0, 1.0), 2.0)


static func _tongue(k: Kit) -> void:
	var rows: Array = []
	var zs := PackedFloat32Array()
	var a := -18.5
	while a < -8.45:
		zs.append(a)
		a += 0.045 if (a > -13.3 and a < -9.6) else 0.18
	zs.append(-8.42)
	for zz: float in zs:
		var row := PackedVector3Array()
		var t := clampf((zz + 13.6) / 5.2, 0.0, 1.0)
		var w := lerpf(0.92, 1.36, smoothstep(0.0, 0.55, t)) * sqrt(maxf(0.0, 1.0 - pow(clampf((zz + 10.0) / 1.59, 0.0, 1.0), 2.6)))
		for c in 21:
			var u := c / 10.0 - 1.0
			var ramp := 0.60 - 0.60 * smoothstep(-13.9, -9.2, zz) - 0.30 * pow(clampf((zz + 9.35) / 0.95, 0.0, 1.0), 2.0)      # (its edges run smooth: only its middle is trodden into steps)
			var y := lerpf(_tongue_y(zz), ramp, smoothstep(0.55, 0.95, absf(u))) - 0.035 * exp(-pow(u * 7.0, 2.0)) - 0.24 * pow(absf(u), 5.0) + 0.012 * sin(u * 9.0) * sin(zz * 5.0)
			row.append(W(u * w, y, zz))
		rows.append(row)
	k.sheet("n.tongue", rows, false, -1.0)      # (rows go south, columns east: looked at from above it was its lower side, and nobody saw it)
	var under: Array = []
	for q: int in rows.size():
		var row: PackedVector3Array = rows[q]
		if row[0].z > -13.2:
			var u := PackedVector3Array()
			for c in 9:
				var t := c / 8.0
				u.append(W(lerpf(row[0].x, row[20].x, t), lerpf(row[0].y, row[20].y, t) - 0.32 * sin(PI * t), row[0].z))
			under.append(u)
	k.sheet("n.tongue", under, false, 1.0)
	for q: Array in [[-18.6, -13.05, 0.60], [-13.05, -12.0, 0.455], [-12.0, -10.95, 0.31], [-10.95, -9.9, 0.165], [-9.9, -8.75, 0.02]]:
		var hw := 1.22 if float(q[1]) > -12.9 else 0.95
		k.sol_box(-hw, -0.4, q[0], hw, float(q[2]) - 0.02, q[1])
		if float(q[2]) > 0.1:      # (its steps are round at the edge, and a shade higher than a foot is lifted: what one walks on runs up to each)
			var y: float = float(q[2]) - 0.02
			k.sol_hull(PackedVector3Array([W(-hw, y, q[1]), W(hw, y, q[1]), W(-hw, y - 0.145, float(q[1]) + 0.24), W(hw, y - 0.145, float(q[1]) + 0.24), W(-hw, y - 0.25, q[1]), W(hw, y - 0.25, q[1])]))
	k.sol_floor(rect(-1.45, -18.7, 1.45, -13.4), 0.585, 0.4)


## the roof of its mouth and its cheeks, from the teeth to the door in the rock
static func _palate(k: Kit) -> void:
	var rows: Array = []
	for r in 31:
		var t := r / 30.0
		var zz := lerpf(-13.55, -18.605, t)      # (to the wall's own face and no farther: what stood out of it was seen from outside)
		var w := lerpf(1.75, 1.42, smoothstep(0.0, 0.5, t))
		var h := lerpf(3.05, 2.76, t) - 0.10 * absf(sin(t * PI * 9.0)) * (1.0 - t)
		var row := PackedVector3Array()
		for c in 29:
			var a := lerpf(-0.10, PI + 0.10, c / 28.0)
			var co := signf(cos(a)) * pow(absf(cos(a)), 0.62)
			var si := pow(maxf(0.0, sin(a)), 0.55)
			row.append(W(-co * w, 0.52 + h * si, zz))
		rows.append(row)
	k.sheet("n.gum", rows, false, -1.0)      # (seen from below: rows go north, columns over from the west)
	var last: PackedVector3Array = rows[30]      # the corners of the door in the rock, over and beside its arch
	for c in 28:
		if absf(last[c + 1].x - last[c].x) > 0.002:
			k.quad("n.gum", last[c], last[c + 1], W(last[c + 1].x, 3.36, last[c + 1].z), W(last[c].x, 3.36, last[c].z), Vector3.FORWARD)
	k.flat("n.gum", rect(-1.75, -18.7, 1.75, -13.4), 0.50)
	# its lower lip's inner side, down into the water, and the insides of its cheeks, from the teeth round to the first arch: beside the tongue one had looked past it all into nothing
	k.quad("n.gum", W(-1.75, -0.6, -13.4), W(1.75, -0.6, -13.4), W(1.75, 0.50, -13.4), W(-1.75, 0.50, -13.4), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		var cheek: Array = []
		for r in 14:
			var y := lerpf(-0.6, 3.40, r / 13.0)
			var si := pow(clampf((y - 0.52) / 3.05, 0.0, 1.0), 1.0 / 0.55)
			var x := 1.75 * pow(sqrt(1.0 - si * si), 0.62)
			var row := PackedVector3Array()
			for c in 8:
				var t := c / 7.0
				row.append(W(s * lerpf(x, 2.95, t), y, lerpf(-13.40 if y < 0.5 else -13.55, -13.68, t) - 0.42 * sin(PI * t) * (0.85 + 0.15 * sin(y * 7.0))))
			cheek.append(row)
		k.sheet("n.gum", cheek, false, s)
	k.sol_box(-3.0, -0.4, -18.6, -1.40, 3.4, -14.2)
	k.sol_box(1.40, -0.4, -18.6, 3.0, 3.4, -14.2)


# ------------------------------------------------------------------ thirty paper lanterns
static func _ring(z: Node3D, k: Kit) -> void:
	var n := 30
	var hoop := PackedVector3Array()
	for j in 61:
		hoop.append(RING + W(cos(TAU * j / 60.0) * RING_R, 0, sin(TAU * j / 60.0) * RING_R))
	k.tube("n.iron", hoop, 0.045, 8)
	k.tube("n.iron", hoop.duplicate(), 0.012, 4)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		k.tube("n.iron", PackedVector3Array([RING + W(cos(a) * RING_R, 0, sin(a) * RING_R), RING + W(cos(a) * RING_R * 0.6, 4.2, sin(a) * RING_R * 0.6)]), 0.018, 5)
	for j in n:
		var a := TAU * (j + 0.5) / n
		var h: float = [0.55, 1.15, 0.80][j % 3]
		var big := j % 3 == 1
		var nm := O.lantern(k, h, 0.36 if big else 0.27, 0.86 if big else 0.62, "p.lant")
		k.put(nm, k.at(RING + W(cos(a) * RING_R, 0, sin(a) * RING_R), a))
		k.shadeless(nm)
	for q: Array in [[-6.9, -13.4, 3.0], [7.2, -12.2, 3.6], [-7.6, -5.0, 4.0]]:      # three that hang alone
		var nm := O.lantern(k, q[2], 0.27, 0.62, "p.lant")
		k.put(nm, k.at(W(q[0], 11.4, q[1])))
		k.shadeless(nm)
		z.call("omni", W(q[0], 11.4 - float(q[2]) - 0.35, q[1]), RED, 0.9, 6.0, {"fog": 0.5, "spec": 0.08})


# ------------------------------------------------------------------ the throat
## one rib: two legs and an arch, w across inside, h high, foot at the origin, looking along z (part)
static func _rib(k: Kit, w: float, h: float) -> String:
	var nm := "rib_%d_%d" % [roundi(w * 100.0), roundi(h * 100.0)]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var pts := PackedVector3Array()
		var spring := h - w * 0.5
		pts.append(W(-w * 0.5, -0.4, 0))
		pts.append(W(-w * 0.5, spring * 0.5, 0))
		for j in 13:
			var a := PI - PI * j / 12.0
			pts.append(W(cos(a) * w * 0.5, spring + sin(a) * w * 0.5, 0))
		pts.append(W(w * 0.5, spring * 0.5, 0))
		pts.append(W(w * 0.5, -0.4, 0))
		var r := PackedFloat32Array()
		for j in pts.size():
			var t := absf(j / float(pts.size() - 1) * 2.0 - 1.0)
			r.append(lerpf(0.13, 0.23, t))
		p.tube("n.gum", pts, r, 10)
	return nm


## the skin between the ribs, over a line of [place Vector3 (the foot), clear height] with the way's own side vector
static func _skin(k: Kit, line: Array, w: float, side: Vector3) -> void:
	var rows: Array = []
	for q: Array in line:
		var p: Vector3 = q[0]
		var h: float = q[1]
		var spring := h - w * 0.5
		var row := PackedVector3Array()
		row.append(p + side * -w * 0.5 + W(0, -0.45, 0))
		row.append(p + side * -w * 0.5 + W(0, spring * 0.5, 0))
		for j in 13:
			var a := PI - PI * j / 12.0
			row.append(p + side * (cos(a) * w * 0.5) + W(0, spring + sin(a) * w * 0.5, 0))
		row.append(p + side * w * 0.5 + W(0, spring * 0.5, 0))
		row.append(p + side * w * 0.5 + W(0, -0.45, 0))
		rows.append(row)
	var mid: PackedVector3Array = rows[rows.size() >> 1]
	var nx: PackedVector3Array = rows[(rows.size() >> 1) + 1]
	var c := 7
	var N := (mid[c + 1] - mid[c - 1]).cross(nx[c] - mid[c])
	k.sheet("n.gum", rows, false, 1.0 if N.y < 0.0 else -1.0)


## the wall round the first ring of such a skin, looking out toward -z: over its arch and beside it, as wide as `half` to both sides and as high as `top`
static func _collar(k: Kit, key: String, xf: Transform3D, w: float, h: float, half: float, top: float) -> void:
	k.push(xf)
	var r := w * 0.5
	for side: Vector3 in [Vector3.FORWARD, Vector3.BACK]:      # (and from within the tube, past its first ring)
		var d := 0.0 if side.z < 0.0 else 0.003
		for j in 12:
			var a := PI - PI * j / 12.0
			var b := PI - PI * (j + 1) / 12.0
			k.quad(key, W(cos(a) * r, h - r + sin(a) * r, d), W(cos(b) * r, h - r + sin(b) * r, d), W(cos(b) * r, top, d), W(cos(a) * r, top, d), side)
		for s: float in [-1.0, 1.0]:
			k.quad(key, W(s * r, -0.1, d), W(s * half, -0.1, d), W(s * half, top, d), W(s * r, top, d), side)
	k.pop()


## a runner of felt on a stair, in the frame of Kit.stair (up toward -z)
static func _runner(k: Kit, x0: float, y0: float, z0: float, w: float, rise: float, run: float, n: int) -> void:
	var rows: Array = []
	for j in n:
		var y := y0 + rise * j
		var zz := z0 - run * j + 0.012
		rows.append([y + 0.012, zz + (0.0 if j == 0 else 0.0)])
		rows.append([y + rise - 0.004, zz])
		rows.append([y + rise + 0.012, zz - 0.022])
	rows.append([y0 + rise * n + 0.012, z0 - run * n])
	var sh: Array = []
	for q: Array in rows:
		sh.append(PackedVector3Array([W(x0 - w * 0.5, q[0], q[1]), W(x0, float(q[0]) + 0.002, q[1]), W(x0 + w * 0.5, q[0], q[1])]))
	k.sheet("c.tongue", sh, false, 1.0)
	for j in n:      # and what holds it
		var y := y0 + rise * j + 0.030
		var zz := z0 - run * j + 0.026
		k.tube("n.iron", PackedVector3Array([W(x0 - w * 0.5 - 0.07, y, zz), W(x0 + w * 0.5 + 0.07, y, zz)]), 0.008, 5, true)


static func _throat(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# from behind the face to the west and up: thirty steps
	var c := -20.0
	k.sol_floor(rect(-2.3, -21.4, 1.7, -18.6), 0.6, 0.4)
	k.flat("n.bas", rect(-2.3, -21.4, 1.7, -18.6), 0.6)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(-2.2, 0.6, c)))
	k.stair("n.bas", 0.0, 0.0, 0.0, 2.8, 4.9 / 30.0, 0.30, 30)
	_runner(k, 0.0, 0.0, 0.0, 1.5, 4.9 / 30.0, 0.30, 30)
	k.pop()
	k.sol_floor(rect(-13.7, -21.4, -11.1, -18.3), 5.5, 0.4)
	k.flat("n.bas", rect(-13.7, -21.4, -11.1, -18.33), 5.5)      # (as far as the first riser of the gullet: there was a slit a hand wide before it)
	k.flat("c.tongue", rect(-13.15, -20.75, -11.1, -19.25), 5.513)
	k.flat("c.tongue", rect(-13.15, -20.75, -11.65, -18.36), 5.514)
	k.flat("c.tongue", rect(-2.35, -20.75, 0.75, -19.25), 0.613)
	k.flat("c.tongue", rect(-0.75, -19.25, 0.75, -18.4), 0.614)
	var line: Array = []
	for j in 27:
		var x := lerpf(-2.0, -11.2, j / 26.0)
		line.append([W(x, 0.6 + 4.9 * clampf((-2.2 - x) / 9.0, 0.0, 1.0), c), 3.7 + 0.07 * sin(j * 1.9)])
	_skin(k, line, 2.8, W(0, 0, 1))
	for j in 9:
		var x := -2.0 - 1.15 * j
		k.put(_rib(k, 2.66, 3.62), k.at(W(x, 0.6 + 4.9 * clampf((-2.2 - x) / 9.0, 0.0, 1.0), c), PI * 0.5))
	for s: float in [-21.4, -18.6]:
		var q := s - 0.5 if s < -20.0 else s
		k.sol_box(-13.9 if s < -20.0 else -10.95, 0.0, q, -1.45, 10.0, q + 0.5)      # (the south one ends where the gullet begins)
	# the end of it: a landing in the rock, where it turns
	k.wall("n.gum", V(-13.604, -21.5), V(-13.604, -18.6), 0.5, 5.0, 9.2, [], {"at": V(-12, -20)})
	k.wall("n.gum", V(-13.7, -21.404), V(-11.0, -21.404), 0.5, 5.0, 9.2, [], {"at": V(-12, -20)})
	k.flat("n.gum", rect(-13.7, -21.5, -11.0, -18.5), 9.2, false)
	_collar(k, "n.gum", k.at(W(-11.195, 5.5, c), PI * 0.5), 2.77, 3.63, 1.42, 3.76)
	k.sol_cyl(W(-11.2, 5.5, -18.68), 0.17, 2.2)      # (the last rib's leg)
	# where a tube of skin begins, the wall round its arch: at the gullet's foot, and behind the face; and the fauces, two pillars of gum in the way out over the tongue
	_collar(k, "n.gum", k.at(W(-12.4, 5.5, -18.755)), 2.37, 3.135, 1.22, 3.72)
	_collar(k, "n.dry", k.at(W(-1.995, 0.6, c), -PI * 0.5), 2.77, 3.685, 1.42, 3.76)
	k.put(_rib(k, 2.62, 2.66), k.at(W(0, 0.6, -18.62)))
	# behind the face it is high: the rock is left as it was found, and rungs go up to the eyes
	k.wall("n.dry", V(1.7, -21.5), V(1.7, -18.6), 0.5, 0.0, 10.2, [], {"at": V(0, -20)})
	k.wall("n.dry", V(-2.05, -21.404), V(1.8, -21.404), 0.5, 0.0, 10.2, [], {"at": V(0, -20)})
	k.wall("n.dry", V(-2.05, -18.596), V(1.7, -18.596), 0.4, 0.0, 10.2, [{"s": 2.05, "w": 2.8, "h": 2.7, "y": 0.6, "deep": 0.4}, {"s": 2.05, "w": 1.1, "h": 2.104, "y": 4.416, "deep": 0.4, "nosill": true}], {"at": V(0, -20), "revkey": "n.tar", "back": true, "backkey": "n.dry"})
	k.wall("n.dry", V(-2.05, -21.4), V(-2.05, -18.6), 0.4, 4.2, 10.2, [], {"at": V(0, -20)})
	for s: float in [-1.0, 1.0]:      # (its two ends: from the loft, which is wider, one looked into it)
		var e := 1.70 if s > 0.0 else -2.05
		k.quad("n.dry", W(e, 4.3, -18.6), W(e, 4.3, -18.19), W(e, 10.2, -18.19), W(e, 10.2, -18.6), W(s, 0, 0))
	k.flat("n.dry", rect(-2.2, -21.5, 1.8, -18.5), 10.2, false)
	var foot := W(1.30, 0.6, -20.6)
	var top := W(0.0, 4.44, -17.3)
	for j in 14:
		k.tube("n.iron", PackedVector3Array([W(1.71, 1.0 + 0.30 * j, -20.85), W(1.52, 0.99 + 0.30 * j, -20.85), W(1.52, 0.99 + 0.30 * j, -20.35), W(1.71, 1.0 + 0.30 * j, -20.35)]), 0.014, 6)
	k.bx("n.plank", -1.95, 4.32, -21.3, 1.65, 4.42, -18.62, 0.0, "")      # a loft over the landing; the rungs come up through its corner
	k.sol_floor(rect(-1.95, -21.3, 1.65, -18.7), 4.42, 0.1)
	k.bx("n.tar", 0.98, 4.42, -21.2, 1.62, 4.46, -20.1, 0.0, "b")
	# inside the head: planks between two beams, the back of the carving, and two holes with the red light in them
	k.bx("n.plank", -2.7, 4.32, -18.62, 2.7, 4.42, -14.35, 0.0, "")
	k.sol_floor(rect(-2.7, -18.65, 2.7, -14.35), 4.42, 0.1)
	_eyes(z, k)
	k.bx("n.plank", -2.7, 4.22, -14.37, 2.7, 4.29, -13.28, 0.004, "")      # (boards laid on beyond the rail: over it one looked down on the roof of the mouth)
	# ... and the thirty-first lantern, which hangs in the skull: it is what the eyes have in them at night
	var inner := O.lantern(k, 2.05, 0.24, 0.55, "p.lant")
	k.put(inner, k.at(W(0.0, 9.35, -15.0)))
	k.shadeless(inner)
	z.call("omni", W(0.0, 6.95, -15.15), RED, 1.5, 5.6, {"fog": 0.4, "spec": 0.12, "att": 0.9})
	k.put(P.lowtable(k, 0.62, 0.34, 0.36, "n.lac"), k.at(W(2.20, 4.42, -16.35), PI * 0.5))
	O.light_butter(k, W(2.20, 4.785, -16.35), 0.0, 1.5)
	k.put(P.seat(k, "c.black"), k.at(W(1.55, 4.42, -16.35), PI * 0.5))
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * 2.6, s * 3.0), 4.4, -18.6, maxf(s * 2.6, s * 3.0), 7.0, -14.3)
		k.bx("n.beam", s * 2.62 - 0.08, 4.42, -18.6, s * 2.62 + 0.08, 4.62, -14.4, 0.006, "")
		# the sides of the head: boards somebody put up, no two of a height, with the red water's light in the cracks between them
		for j in 21:
			var zz := -18.58 + 0.207 * j
			var up := 9.22 - 0.34 * P.h1(j, 830 + int(s)) - (0.5 if j in [6, 15] else 0.0)
			k.bx("n.plank", s * 2.74 - 0.018 + 0.010 * (P.h1(j, 832) - 0.5), 4.36, zz, s * 2.74 + 0.018, up, zz + 0.199 - 0.012 * P.h1(j, 834), 0.004, "b")
		k.quad("gd.crimson", W(s * 2.80, 4.36, -18.6), W(s * 2.80, 4.36, -14.3), W(s * 2.80, 9.3, -14.3), W(s * 2.80, 9.3, -18.6), W(-s, 0, 0))      # (that light: out there is only the back of a cave)
		for y: float in [5.35, 7.05, 8.55]:
			k.bx("n.beam", minf(s * 2.66, s * 2.72), y - 0.06, -18.6, maxf(s * 2.66, s * 2.72), y + 0.06, -14.3, 0.006, "")
		for j in 6:      # ... and between those and the wall one came through
			var xa := lerpf(1.60 if s > 0.0 else 1.95, 2.78, j / 6.0)
			var xb := lerpf(1.60 if s > 0.0 else 1.95, 2.78, (j + 1) / 6.0) - 0.006
			k.bx("n.plank", minf(s * xa, s * xb), 4.36, -18.60 - 0.010 * P.h1(j, 836 + int(s)), maxf(s * xa, s * xb), 9.30 - 0.20 * P.h1(j, 838 + int(s)), -18.565, 0.004, "b")
	# a lid of boards over the back of it, as low as its brow: over them there is only rock, seen from behind
	for j in 11:
		var y := 7.42 + 0.014 * P.h1(j, 840)
		k.bx("n.plank", -2.72 + 0.4945 * j, y, -18.60, -2.72 + 0.4945 * j + 0.487, y + 0.035, -14.80 - 0.16 * P.h1(j, 841), 0.004, "t")
	k.flat("n.tar", rect(-2.74, -18.6, 2.74, -14.98), 7.472, false)
	for zz: float in [-18.40, -16.65, -15.02]:
		k.bx("n.beam", -2.72, 7.27, zz - 0.06, 2.72, 7.425, zz + 0.06, 0.008, "ew")
	z.call("use", foot + W(0.20, 1.0, 0.0), "Climb up behind the eyes", func(_c: Dictionary) -> bool:
		host.call("haul_in", z.get("id"), [foot, W(1.25, 2.2, -20.6), W(1.2, 4.6, -20.6), W(0.6, 4.46, -19.6), top], 4.2, {"look": W(-1.99, 6.05, -12.0)})
		host.call("sound", "ladder", z.transform * foot, 0.7)
		return true, {"reach": 2.0})
	z.call("use", W(1.25, 5.0, -20.4), "Climb down", func(_c: Dictionary) -> bool:
		host.call("haul_in", z.get("id"), [W(0.6, 4.46, -19.6), W(1.2, 4.6, -20.6), W(1.25, 2.2, -20.6), W(0.9, 0.65, -20.1)], 3.8, {"look": W(-3.0, 1.8, -20.0)})
		return true, {"reach": 2.0})
	z.call("lean", HOLE * W(-1, 1, 1) + W(0, 0, -0.12), HOLE * W(-1, 1, 1) + W(0, 0, 0.02), W(2.6, 0.4, -3.2), "Look out through the eye", "It has been polished by somebody's forehead", "Through the left eye",
		"One sees the water, and the way in, and whoever stands there making up his mind. One sees quite clearly which stone he is looking at.\n\nOn the board beside the hole are strokes, in fives. The other hole has more.", {"reach": 1.5})
	z.call("lean", HOLE + W(0, 0, -0.12), HOLE + W(0, 0, 0.02), W(0.0, 6.74, 18.9), "Look out through the other eye", "Level with something", "Through the right eye",
		"Straight across the water, through both doors, is the front of the idol. From here one has his face exactly level. It has two eyes and a grin, and they are lamps; and what he has before him is two eyes and a grin.\n\nThe house was built round this. Neither of them has ever looked away.", {"reach": 1.5})
	# ... and between the eyes what it speaks with
	z.call("use", W(0.0, 5.62, -14.72), "Say good evening", func(_c: Dictionary) -> bool:
		host.call("sound", "horn", z.transform * AT, 0.9)
		host.call("toast", "The Mouth", "It says good evening. It says it from the tongue up, in a voice as wide as the cave, and the small faces on the ledges say it after it.\n\nOne had not meant it like that.", 7.0)
		return true, {"reach": 1.4})


## to each eye boards go out from the floor, with a step at their end: there one's own eyes are as high as the face's. Between them the rail goes on, and in the middle of it lies the horn
static func _eyes(z: Node3D, k: Kit) -> void:
	const Y := 4.42
	const END := -12.94
	const RAILS := {"fill": "x.bars", "h": 1.0}
	O.rail(k, V(-1.38, -14.45), V(1.38, -14.45), Y, RAILS)
	for s: float in [-1.0, 1.0]:
		O.rail(k, V(s * 1.38, -14.45), V(s * 1.38, END), Y, RAILS.merged({"no_first": true}))
		O.rail(k, V(s * 2.62, -14.45), V(s * 2.62, END), Y, RAILS)
		for j in 6:      # (no two of a length)
			var x := 1.32 + 0.226 * j
			k.bx("n.plank", minf(s * x, s * (x + 0.220)), Y - 0.09, -14.37, maxf(s * x, s * (x + 0.220)), Y, END + 0.03 + 0.07 * P.h1(j, 850 + int(s)), 0.004, "n")
		k.sol_floor(rect(s * 1.30, -14.40, s * 2.70, END), Y, 0.1)
		for x: float in [1.44, 2.56]:      # what carries them: two poles laid out from under the floor
			k.bx("n.beam", s * x - 0.05, Y - 0.215, -15.2, s * x + 0.05, Y - 0.092, END + 0.02, 0.01, "")
		k.sb("n.tar", minf(s * 1.47, s * 2.53), Y, -13.56, maxf(s * 1.47, s * 2.53), Y + 0.14, END - 0.02, 0.012, "b")
		k.quad("n.wornm", W(s * 2.0 - 0.34, Y + 0.143, -13.02), W(s * 2.0 + 0.34, Y + 0.143, -13.02), W(s * 2.0 + 0.34, Y + 0.143, -13.50), W(s * 2.0 - 0.34, Y + 0.143, -13.50), Vector3.UP)
		k.sol_box(minf(s * 1.30, s * 2.75), Y - 0.1, END, maxf(s * 1.30, s * 2.75), Y + 2.6, -12.62)
		# the strokes: a board nailed to the last post, and on it every evening's visitors, in fives
		var bx := s * 1.60
		k.bx("n.beam", bx - 0.20, Y + 0.98, END - 0.05, bx + 0.20, Y + 1.98, END - 0.015, 0.004, "")
		for r in (9 if s > 0.0 else 5):
			for g in (3 if r < (8 if s > 0.0 else 4) else 2):
				for i in 5:
					var at := W(bx + 0.168 - 0.118 * g - 0.017 * i + 0.004 * (P.h1(r * 40 + g * 7 + i, 851) - 0.5), Y + 1.90 - 0.098 * r, END - 0.0535)
					var l := 0.030 + 0.006 * P.h1(r * 40 + g * 7 + i, 852)
					var t := 0.010 * (P.h1(r * 40 + g * 7 + i, 853) - 0.5)
					k.quad("n.chalk", at + W(0.0035, -l, 0), at + W(-0.0035, -l, 0), at + W(-0.0035 + t, l, 0), at + W(0.0035 + t, l, 0), Vector3.FORWARD)
	# the horn: iron, on a fork, its mouth down toward the back of the teeth
	var pts := PackedVector3Array([W(0.0, 5.60, -14.60), W(0.0, 5.58, -14.30), W(0.0, 5.49, -13.90), W(0.0, 5.33, -13.45), W(0.0, 5.12, -13.05)])
	k.tube("n.iron", pts, PackedFloat32Array([0.030, 0.034, 0.050, 0.085, 0.150]), 16)
	k.push(Transform3D(Basis(W(1, 0, 0), W(0, -0.464, 0.886), W(0, -0.886, -0.464)), pts[4]))
	k.lathe("n.iron2", PackedVector2Array([V(0.150, 0.0), V(0.205, 0.12), V(0.300, 0.22), V(0.395, 0.27)]), 28)
	k.lathe("n.giltb", PackedVector2Array([V(0.388, 0.262), V(0.404, 0.268), V(0.404, 0.284), V(0.388, 0.280)]), 28)
	k.pop()
	k.push(Transform3D(Basis(W(1, 0, 0), W(0, 0.0, -1.0), W(0, 1.0, 0.0)), pts[0]))
	k.lathe("n.gilt", PackedVector2Array([V(0.030, -0.02), V(0.034, 0.0), V(0.066, 0.045), V(0.070, 0.055), V(0.060, 0.052), V(0.026, 0.005)]), 16)
	k.pop()
	for t: float in [-1.0, 1.0]:
		k.tube("n.lac", PackedVector3Array([W(t * 0.17, Y + 0.98, -14.45), W(t * 0.075, 5.50, -14.36), W(t * 0.085, 5.62, -14.36)]), 0.016, 6, true)
	k.sol_box(-0.42, Y, -14.40, 0.42, 5.7, -13.0)


# ------------------------------------------------------------------ the gullet
static func _gullet(z: Node3D, k: Kit) -> void:
	var x := -12.4
	var rise := 9.5 / 58.0
	var run := 0.29
	var z0 := -18.35
	var z1 := z0 + run * 29.0      # up to a landing; then the same again
	var z2 := z1 + 1.35
	var z3 := z2 + run * 29.0
	k.push(Transform3D(Basis(Vector3.UP, PI), W(x, 5.5, z0)))
	k.stair("n.bas", 0.0, 0.0, 0.0, 2.4, rise, run, 29)
	_runner(k, 0.0, 0.0, 0.0, 1.5, rise, run, 29)
	k.pop()
	k.sol_floor(rect(-13.6, z1 - 0.05, -11.2, z2 + 0.05), 10.25, 0.4)
	k.flat("n.bas", rect(-13.6, z1 - 0.05, -11.2, z2 + 0.05), 10.25)
	k.flat("c.tongue", rect(x - 0.75, z1 - 0.02, x + 0.75, z2 + 0.02), 10.262)
	k.push(Transform3D(Basis(Vector3.UP, PI), W(x, 10.25, z2)))
	k.stair("n.bas", 0.0, 0.0, 0.0, 2.4, rise, run, 29)
	_runner(k, 0.0, 0.0, 0.0, 1.5, rise, run, 29)
	k.pop()
	k.sol_floor(rect(-13.7, z3 - 0.05, -11.1, 1.9), 15.0, 0.4)
	k.flat("n.bas", rect(-13.6, z3 - 0.05, -11.2, 1.0), 15.0)
	k.flat("c.tongue", rect(x - 0.75, z3 - 0.02, x + 0.75, 0.72), 15.012)
	var yat := func(q: float) -> float:
		if q < z1:
			return 5.5 + rise * clampf((q - z0) / run, 0.0, 29.0)
		return 10.25 + rise * clampf((q - z2) / run, 0.0, 29.0)
	var line: Array = []
	for j in 53:
		var q := lerpf(-18.75, 0.62, j / 52.0)
		line.append([W(x, yat.call(q), q), 3.15 + 0.06 * sin(j * 1.7)])
	_skin(k, line, 2.4, W(1, 0, 0))
	for j in 18:
		var q := -18.2 + 1.06 * j
		k.put(_rib(k, 2.28, 3.08), k.at(W(x, yat.call(q), q)))
	for q: Array in [[-13.6, -14.1], [-11.2, -10.7]]:
		k.sol_box(minf(q[0], q[1]), 4.0, -18.6, maxf(q[0], q[1]), 19.0, 1.0)
	# eight nails at its root
	for j in 8:
		k.push(k.at(W(x - 0.62 + 0.177 * j, 15.013, 0.62)))
		k.lathe("n.gilt", PackedVector2Array([V(0.030, 0.0), V(0.026, 0.010), V(0.0, 0.018)]), 10)
		k.pop()
	# the wall it comes out through, and its door
	k.wall("n.blk", V(-13.6, 1.0), V(-11.2, 1.0), 0.45, 15.0, 19.0, [{"s": 1.2, "w": 1.8, "h": 2.6, "y": 15.0, "deep": 0.45, "nosill": true}], {"at": V(-12.4, 5.0), "revkey": "n.lac"})
	k.wall("n.gum", V(-13.6, 0.55), V(-11.2, 0.55), 0.02, 15.0, 19.0, [{"s": 1.2, "w": 1.808, "h": 2.604, "y": 15.0, "nosill": true}], {"at": V(-12.4, -5.0)})
	k.push(k.at(W(x, 15.0, 1.0)))
	O.frame(k, 1.8, 2.6, {"hue": "crimson", "out": 0.40})
	k.pop()
	P.gates(z, "Gullet", Transform3D(Basis.IDENTITY, W(x, 15.0, 0.80)), 1.8, 2.6, {"near": 2.0, "hue": "crimson"})
	var n := 0
	for q: float in [-16.9, -12.7, -8.4, -4.2, -0.9]:
		n += 1
		var s := -1.0 if n % 2 == 0 else 1.0
		var y: float = yat.call(q)
		k.push(k.at(W(x + s * 1.02, y + 0.16, q)))
		k.bx("n.bas", -0.12, -0.05, -0.10, 0.12, 0.0, 0.10, 0.006)
		k.pop()
		O.light_butter(k, W(x + s * 1.0, y + 0.16, q), 0.0, 1.7)
		z.call("omni", W(x + s * 0.72, y + 0.62, q), WARM, 1.5, 5.6, {"shadow": true, "fog": 0.35, "spec": 0.7, "att": 1.1, "far": 40.0})


# ------------------------------------------------------------------ over the roof
## a crust on a rail's hand and a drift along its foot; s: on which side of the line from a to b the deck is
static func _snowed(k: Kit, a: Vector2, b: Vector2, s: float) -> void:
	var L := a.distance_to(b)
	var u := (b - a) / L
	k.push(Transform3D(Basis(Vector3.UP, atan2(-u.y, u.x)), W(a.x, 15.0, a.y)))
	var n := int(ceilf(L / 0.30))
	var foot := PackedVector2Array([V(L, 0.0), V(0.0, 0.0)])
	for j in n + 1:
		var x := L * j / n
		var h := 0.010 + 0.024 * P.h1(j, int(a.x * 31.0) + int(b.y * 17.0))
		foot.append(V(x, s * (0.10 + 0.30 * pow(P.h1(j, int(a.y * 13.0) + 5), 2.0))))
		if j < n:
			var h2 := 0.010 + 0.024 * P.h1(j + 1, int(a.x * 31.0) + int(b.y * 17.0))
			var x2 := L * (j + 1) / n
			k.quad("n.snow", W(x, 1.03 + h, 0.040), W(x2, 1.03 + h2, 0.040), W(x2, 1.03 + h2, -0.040), W(x, 1.03 + h, -0.040), Vector3.UP)
			for t: float in [-1.0, 1.0]:
				k.quad("n.snow", W(x, 1.02, t * 0.050), W(x2, 1.02, t * 0.050), W(x2, 1.03 + h2, t * 0.040), W(x, 1.03 + h, t * 0.040), W(0, 0.3, t))
	k.flat("n.snow", foot, 0.007)
	k.pop()


static func _bridge(z: Node3D, k: Kit) -> void:
	var L := PackedVector2Array([V(-13.6, 1.45), V(-6.6, 1.45), V(-6.6, 11.6), V(-9.0, 11.6), V(-9.0, 3.6), V(-13.6, 3.6)])
	k.sol_floor(rect(-13.6, 1.0, -6.6, 3.6), 15.0, 0.25)
	k.sol_floor(rect(-9.0, 3.5, -6.6, 12.0), 15.0, 0.25)
	k.flat("f.board", rect(-13.6, 1.0, -6.6, 3.6), 15.0)
	k.flat("f.board", rect(-9.0, 3.6, -6.6, 11.602), 15.0)
	k.flat("n.beam", L, 14.80, false)
	# what it stands on: four beams, and struts down to the wall-heads of the kora
	for q: Array in [[-13.6, 1.50, -6.5, 1.50], [-13.6, 3.55, -8.9, 3.55]]:
		k.bx("n.lac", q[0], 14.52, float(q[1]) - 0.12, q[2], 14.96, float(q[1]) + 0.12, 0.012)
	for q: Array in [[-6.65, 1.4], [-8.95, 3.4]]:
		k.bx("n.lac", float(q[0]) - 0.12, 14.52, q[1], float(q[0]) + 0.12, 14.96, 11.9, 0.012)
	for q: Array in [[W(-6.65, 14.6, 1.5), W(-6.2, 8.6, 1.9)], [W(-6.65, 14.6, 6.2), W(-6.2, 8.6, 4.2)], [W(-8.95, 14.6, 6.2), W(-9.4, 8.6, 4.2)], [W(-8.95, 14.6, 3.6), W(-9.4, 8.6, 2.6)], [W(-12.9, 14.6, 3.5), W(-12.9, 8.6, 2.9)]]:
		k.tube("n.lac", PackedVector3Array([q[0], q[1]]), 0.13, 8, true)
	# rails, black prayer flags, a lamp at the corner
	O.rail(k, V(-13.5, 3.55), V(-9.0, 3.55), 15.0, {"fill": "x.step"})
	O.rail(k, V(-13.5, 1.5), V(-13.5, 3.55), 15.0, {"fill": "x.step", "no_last": true})
	O.rail(k, V(-9.0, 3.6), V(-9.0, 11.7), 15.0, {"fill": "x.step", "no_first": true})
	O.rail(k, V(-6.65, 1.5), V(-6.65, 11.7), 15.0, {"fill": "x.step"})
	O.rail(k, V(-10.9, 1.48), V(-6.65, 1.48), 15.0, {"fill": "x.step", "no_last": true})
	k.put(O.stonelamp(k, "p.lant"), k.at(W(-7.15, 15.0, 2.0)))
	k.sol_cyl(W(-7.15, 15.0, 2.0), 0.24, 2.1)
	z.call("lights_too", z.call("omni", W(-7.4, 16.35, 2.3), Color(1.0, 0.34, 0.18), 2.4, 7.5, {"fog": 0.4, "spec": 0.4, "shadow": true, "att": 1.1}), ["shell", "s2"])
	k.put(O.stonelamp(k, "p.lant"), k.at(W(-8.58, 15.0, 10.7)))      # (and another by the tower's door: one sees where one is going)
	k.sol_cyl(W(-8.58, 15.0, 10.7), 0.22, 2.1)
	z.call("lights_too", z.call("omni", W(-8.3, 16.35, 10.4), Color(1.0, 0.42, 0.22), 2.0, 6.5, {"fog": 0.3, "spec": 0.4, "att": 1.1, "shadow": true}), ["shell", "s2"])
	k.sol_box(-10.92, 15.95, 1.45, -10.68, 16.35, 1.90)
	O.light_butter(k, W(-10.80, 16.12, 1.77), 0.0, 1.2)      # (out of the rock, which stands as far as z 1.55 here: for a while the lamp hung in it and only its light was to be seen)
	k.bx("n.lac", -10.93, 16.06, 1.30, -10.67, 16.12, 1.91, 0.006, "n")
	z.call("lights_too", z.call("omni", W(-11.1, 16.55, 1.95), Color(1.0, 0.72, 0.42), 1.1, 4.2, {"fog": 0.2, "spec": 0.3, "att": 1.0}), ["shell"])
	# nobody sweeps it: what the wind has left on the rails and at their feet is the only light thing up here
	for e: Array in [[V(-13.5, 3.55), V(-9.0, 3.55), -1.0], [V(-13.5, 1.5), V(-13.5, 3.55), 1.0], [V(-9.0, 3.6), V(-9.0, 11.7), -1.0], [V(-6.65, 1.5), V(-6.65, 11.7), 1.0], [V(-10.9, 1.48), V(-6.65, 1.48), 1.0]]:
		_snowed(k, e[0], e[1], e[2])
	for q: Array in [[W(-6.65, 16.0, 11.5), W(-13.4, 18.2, 1.3)], [W(-9.0, 16.0, 11.5), W(-13.6, 17.4, 1.4)], [W(-6.6, 20.5, 11.9), W(-6.65, 16.2, 1.5)]]:
		O.flags(k, q[0], q[1], 0.75, {"gap": 0.40, "w": 0.30, "h": 0.42})


# ------------------------------------------------------------------ light
static func _light(z: Node3D) -> void:
	# the lanterns, all of them in one place, with shadows; and four low ones without, for the paper's own nearness
	var ring: Light3D = z.call("omni", RING + W(0, -1.0, 0.8), RED, 9.5, 20.0, {"shadow": true, "cube": true, "att": 0.95, "fog": 0.55, "spec": 0.16, "bias": 0.04, "name": "Ring"})
	for s: float in [-1.0, 1.0]:      # ... and what of it comes in by its eyes, to those who sit behind them
		z.call("shafts", "EyeAir%d" % int(s), Transform3D(Basis.IDENTITY, W(s * HOLE.x, 0, HOLE.z - 0.02)), [[0.0, 0.30, HOLE.y - 0.17, 0.34, 0.0, 0]], ring,
			W(minf(s * 1.2, s * 2.72), 4.42, -16.2), W(maxf(s * 1.2, s * 2.72), 6.6, HOLE.z - 0.03), {"k": 0.010, "thick": 0.3, "grey": 0.05})
	for j in 4:
		var a := TAU * j / 4.0
		z.call("omni", RING + W(cos(a) * RING_R * 0.94, -1.35, sin(a) * RING_R * 0.94), RED, 1.6, 7.0, {"fog": 0.6, "spec": 0.06})
	# what comes out of there: a red that runs along both sides of the way in, and out over the floor of those who go round. (A lamp for that side alone: with the ring's own, and its
	# shadow, everybody who goes by would have had the whole cave drawn anew)
	var spill: Light3D = z.call("lights_too", z.call("area", W(0, 3.4, 1.34), W(0, -0.05, 1.0), 8.4, 6.0, RED, 1.1, 8.0, {"fog": 0.0, "spec": 0.0, "nogi": true}), ["kora"])      # (no highlight: the polished floor of the gallery showed the whole lamp, a burning slab beside the wall of tea)
	spill.light_cull_mask &= ~int(z.call("layers"))
	# and along the ledges a few small fires among the faces, yellow: without them it would all be one red
	for q: Array in [[-9.0, 2.05, -3.6], [-8.9, 3.95, -9.2], [-8.8, 1.25, -11.6], [9.0, 1.25, -5.4], [8.9, 2.95, -9.8], [8.8, 4.9, -6.6]]:
		z.call("omni", W(q[0], q[1], q[2]), Color(1.0, 0.66, 0.32), 1.3, 3.8, {"fog": 0.2, "spec": 0.4, "att": 1.0})
	# white from below: the lamps on the shore look up at it across the water
	z.call("spot", W(2.6, 0.35, -3.0), AT + W(-0.3, 0.9, 1.0), Color(1.0, 0.88, 0.74), 3.2, 20.0, 27.0, {"att": 0.6, "fog": 0.0, "spec": 0.10, "shadow": true, "bias": 0.03})
	# and somebody has left a lamp on in its throat. It breathes
	var th: Light3D = z.call("omni", W(0.1, 2.05, -19.4), Color(1.0, 0.33, 0.10), 6.0, 15.0, {"shadow": true, "cube": true, "att": 0.80, "fog": 0.9, "spec": 0.6, "bias": 0.03, "name": "Throat"})
	var e0 := th.light_energy
	var c := {"t": 0.0}
	z.call("tick", func(dt: float) -> void:
		c["t"] = fposmod(float(c["t"]) + dt / 6.4, 1.0)
		var t: float = c["t"]
		th.light_energy = e0 * (0.72 + 0.34 * (smoothstep(0.0, 0.42, t) - smoothstep(0.52, 1.0, t))))
	z.call("omni", W(-0.2, 6.9, -19.6), WARM, 1.5, 6.0, {"shadow": true, "fog": 0.3, "spec": 0.4})
	z.call("omni", W(2.10, 5.16, -16.35), Color(1.0, 0.76, 0.48), 3.4, 7.5, {"shadow": true, "fog": 0.25, "spec": 0.2, "att": 1.1})      # (whoever watches there has a lamp by him; it is what one sees move behind the eyes)
	z.call("omni", W(-12.3, 7.7, -20.0), WARM, 1.2, 5.0, {"shadow": true, "fog": 0.3, "spec": 0.5})
	z.call("omni", W(-6.6, 4.9, -20.0), WARM, 1.4, 5.5, {"shadow": true, "fog": 0.3, "spec": 0.5})
	z.call("bounce", W(0.0, 4.25, -9.65), W(21.3, 21.3, 21.3), {"energy": 1.0, "prop": 0.65, "without": ["flame", "flame.b"]})
	z.call("bounce", W(-6.05, 7.8, -19.595), W(15.8, 15.8, 3.95), {"energy": 1.0, "prop": 0.6, "without": ["flame", "flame.b"], "more": true, "sub": VoxelGI.SUBDIV_64})
	z.call("bounce", W(-12.4, 6.9, -10.15), W(2.8, 22.4, 22.4), {"energy": 1.0, "prop": 0.6, "without": ["flame", "flame.b"], "more": true})
	z.call("probe", W(0, 6.2, -7.8), W(20.4, 18.0, 17.4), {"off": W(0, -5.2, 2.5), "far": 40.0})
	z.call("dust", W(0, 4.0, -7.5), W(17.0, 8.0, 14.0), 220, Color(1.0, 0.35, 0.22), 0.012)
