extends RefCounted
## THE HALL OF PETITIONS and THE NEAR SIDE (the podium, sector S): where a subject of the State is heard. A nave of black glass-smooth
## stone, dark but for one thing: a screen of onyx eighteen metres high, lit from behind, and on it the shadow of a giant. Every
## petition goes up a brass tube at a pier; the tubes gather along both walls and stand up beside the screen as an organ. Behind
## the screen, through a small door in the aisle's end, is a lamp, a chair, and a mask of the ordinary size.
##   the light: the screen (amber), five lanterns an aisle, the portal's cold day behind one's back. Nothing else.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")

const NX := 12.8         # the nave's wall
const PX := 11.8         # its piers' faces
const AX := 23.0         # the aisles' outer wall
const Z0 := -4.56        # the entrance wall's inner face
const Z1 := -58.4        # the screen wall
const ZB := -66.0        # the near side's back wall
const ZN := -68.56       # the Register's door
const TOP := 25.0
const VAULT := 23.0      # where the nave's coffers begin: at the crown of the arches' widest order, or one looks out over every arch
const SCREEN_W := 18.0
const SCREEN_H := 18.4
const DAIS := 1.6
## the ten forms, one kind to a stand: what is printed on it, what one may fill in, and what it is called afterwards
const FORMS := [
	["For bread", "The form gives the weight. One may write by when.", "for bread"],
	["For the return of a person", "One line for the name. The box marked REASON FOR ABSENCE is already filled in: it says \"none given\".", "for the return of a person"],
	["To be told whether the last one was read", "It has the smallest box of any of them. I drew it. I was proud of how little it would cost in ink.", "to be told whether the last one was read"],
	["For a name to be taken off a list", "One is asked which list. There is not room for it.", "for a name to be taken off a list"],
	["For leave to see one's father", "It asks for his floor. Whoever knew his floor would not need the form.", "for leave to see one's father"],
	["For a grave to be moved", "In two copies, one of them for the grave.", "for a grave to be moved"],
	["To know what one is accused of", "There is a space for what one thinks it might be.", "to know what one is accused of"],
	["For a name to be put on a list", "The same form as the other, printed on the back. It saves nineteen bales a year.", "for a name to be put on a list"],
	["For a roof to be mended", "A piece of the roof is to be enclosed. I remember why: there was a year of false roofs.", "for a roof to be mended"],
	["For nothing", "A blank one. They are the most used. We print as many of these as of the other nine together.", "with nothing written on it"],
]
const STAND := Vector2(3.3, -65.62)               # where the answers are read
const TALLY := "4,511"
const ARC := Vector3(0, DAIS + 0.95, -64.70)      # the point of light behind the screen, five metres and a third from the stone
const FLAT := 0.20                                # (a relief: so much of its true depth)
const DOLL_H := 1.30                              # ... and what sits before it. The giant is 17.2 m: 13.2 times that


static func pier_z(i: int) -> float:
	return -7.4 - 10.0 * i


static func materials(mats: Object) -> void:
	mats.call("add", "onyx.big", {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(SCREEN_W + 0.04, SCREEN_H), "slab": Vector2(3.0, 3.0), "tile": 4.4, "figure": 1, "fig_h": 17.2,
		"lamp": Vector4(0, 9.0, 9.5, 1.0), "energy": 3.4, "dark": 0.04, "lit": 1.0, "gi": Color(0.5, 0.3, 0.12), "emit": Color(1.0, 0.52, 0.17), "e": 0.8})
	# the same stone from the lamp's side: the lamp lies on its face, and so does the shadow
	mats.call("add", "onyx.in", {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(SCREEN_W + 0.04, SCREEN_H - 1.0), "slab": Vector2(3.0, 3.0), "tile": 4.4, "figure": 1, "fig_h": 17.2, "front": 1.0, "carry": 0.13, "foot": 0.70, "skin": 0.95,
		"lamp": Vector4(0, 9.0, 9.5, 1.0), "energy": 0.30, "dark": 0.05, "lit": 1.0, "gi": Color(0.5, 0.3, 0.12), "emit": Color(1.0, 0.58, 0.24), "e": 0.5})
	# (behind the screen the stone is a theatre's: near black, and grey rather than brown, so that what is lit is the shadow's stone)
	mats.call("add", "stage", {"lib": "stone.ashlar.tuff", "tile": 2.4, "tint": "5c6470", "macro_k": 0.7, "sat": 0.20, "gi": Color(0.10, 0.105, 0.11)})
	mats.call("add", "f.stage", {"s": "sn_floor", "lib": "wood.softwood", "tile": 1.5, "slab": Vector2(0.24, 3.4), "grain": 1.0, "vary": 0.22, "sat": 0.30, "calm": 0.35, "tint": "4c4d50", "rough_mul": 0.8, "rough_add": 0.04, "spec": 0.45, "joint": 0.005, "joint_metal": 0.0, "joint_col": Vector3(0.02, 0.014, 0.009),
		"gi": Color(0.16, 0.13, 0.09)})
	# the hall's floor: black, and polished, but for where people go: the ushers' round, which leaves by the one aisle's door and comes back
	# by the other's, and the two files. (Everybody who asks the way is told to look at the floor)
	var tread := PackedVector4Array()
	for q: Array in [[[-18.7, -58.6, 1.70], [-18.6, -55.4, 1.15], [-18.1, -50.0, 0.85], [-18.0, -30.0, 0.80], [-18.2, -9.0, 0.95]], [[18.7, -58.6, 1.70], [18.6, -55.4, 1.15], [18.1, -50.0, 0.85], [18.0, -30.0, 0.80], [18.2, -9.0, 0.95]],
			[[-17.6, -43.4, 0.55], [-16.6, -42.4, 0.60], [-5.4, -42.4, 0.60], [-4.4, -43.6, 0.60], [-3.4, -51.8, 0.70]], [[3.4, -51.8, 0.70], [4.4, -43.6, 0.60], [5.4, -42.4, 0.60], [16.6, -42.4, 0.60], [17.6, -43.4, 0.55]],
			[[-1.35, -48.5, 0.55], [-1.35, -22.0, 0.45]], [[1.35, -48.5, 0.55], [1.35, -22.0, 0.45]]]:
		for i in q.size():
			tread.append(Vector4(q[i][0], q[i][1], 1.0 if i == q.size() - 1 else (0.4 if absf(q[0][0]) > 18.5 else 0.0), q[i][2]))      # (.4: walked harder, the two that lead to the doors)
	var hall: Dictionary = (mats.call("spec", "f.nave") as Dictionary).duplicate()
	hall.merge({"worn": tread, "worn_n": tread.size(), "worn_k": 0.9, "worn_rag": 0.12, "worn_to": Vector2(3.4, 0.20), "worn_c": Vector3(0.050, 0.046, 0.040)}, true)
	mats.call("add", "f.hall", hall)
	mats.call("add", "sign.no", {"mat": preload("res://krator/kscript_plaques.gd").eternian_plaque_mat(["no:man"], "h", "heir"), "gi": Color(0.10, 0.09, 0.06)})
	mats.call("add", "g.arc", {"s": "sn_glow", "glow": Vector3(1.0, 0.93, 0.80), "energy": 60.0, "lit": 1.0, "cast": false})
	mats.call("add", "onyx.lan", {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(0.8, 7.0), "slab": Vector2(0.8, 1.4), "tile": 3.0, "lamp": Vector4(0, 0.4, 3.4, 1.0),
		"energy": 0.35, "dark": 0.02, "lit": 1.0, "emit": Color(1.0, 0.55, 0.2), "e": 0.03})
	# the one thing that glows at the end of an aisle: a slip of lamp-lit stone behind its door, and the turn to the stair beside it
	mats.call("add", "onyx.way", {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(1.1, 3.1), "slab": Vector2(1.1, 3.1 / 3.0), "tile": 3.2, "lamp": Vector4(0, 1.5, 2.6, 1.0),
		"energy": 1.9, "dark": 0.10, "lit": 1.0, "emit": Color(1.0, 0.60, 0.25), "e": 0.5})
	# the slot at the crown of each bay of the vault: stone with a lamp in the loft over it. One in five has its lamp
	for q: Array in [["ony.s0", 0.045], ["ony.s1", 0.30]]:
		mats.call("add", q[0], {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(20.6, 2.84), "slab": Vector2(2.942, 1.42), "tile": 3.4, "lamp": Vector4(0, 1.42, 9.0, 1.0),
			"energy": q[1], "dark": 0.25, "lit": 1.0, "emit": Color(1.0, 0.55, 0.2), "e": float(q[1]) * 0.12})
	mats.call("add", "day.oc", {"s": "sn_onyx", "lib": "stone.alabaster", "size": Vector2(6.0, 6.0), "slab": Vector2(1.0, 1.0), "tile": 2.0, "lamp": Vector4(0, 4.0, 6.0, 0.6), "glow": Vector3(0.62, 0.78, 1.0),
		"energy": 0.8, "dark": 0.4, "thick": 0.6, "lit": 1.0, "emit": Color(0.62, 0.78, 1.0), "e": 0.3})


const KEYS := ["f.nave", "brass.l", "f.hall", "hd.b", "hd.w", "verd", "sign.no", "obs", "parch", "f.way", "cel", "cream", "ash", "ashd", "cream", "blk", "bas", "brz", "brzb", "brass", "g.warm", "g.lamp", "g.dim", "g.cloth", "ony", "f.black", "dam", "blkc", "mask", "carve", "gilt", "velv", "alab", "onyx.big", "onyx.in", "g.arc", "f.stage", "iron", "onyx.lan", "day.oc", "stage", "wood", "felt", "musl"]


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, -6.0), 0.0])
	_shell(k)
	_screen(k)
	_near(k, z)
	_stands(k, z)
	_lobbies(k)
	_lobby_props(k, z)
	_wardrobe(k, z)
	z.call("portieres", k, {"hostel": ["port", "brz", 0.16, Vector2.ZERO, "ash", 0.02]})
	z.call("stores")
	_light(z)


static func _shell(k: Kit) -> void:
	k.flat("f.hall", Plan.rect(-AX, Z1, AX, Z0), 0.0)
	k.sol_box(-AX - 1.5, -1.0, ZN, AX + 1.5, 0.0, 0.0)
	# the entrance wall: the portal, and the ring window over it
	k.wall("ash", Vector2(-NX, Z0), Vector2(NX, Z0), 4.56, 0.0, TOP, [
		{"s": NX, "w": 5.0, "h": 10.5, "head": "arc", "n": 6, "rise": 2.6},
		{"s": NX, "w": 6.0, "y": 14.6, "h": 6.0, "head": "round", "n": 16, "shut": true, "fill": "day.oc", "fill_d": 1.5}],
		{"at": Vector2(0, -30), "orders": 3, "od": 0.36, "os": 0.3, "sillkey": "blk"})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, Z0 + 1.35)))
	Parts.tracery(k, "brz", {"s": 0.0, "w": 6.0, "y": 14.6, "h": 6.0, "head": "round", "n": 16}, 7, 0.86, 0.09, 0.14)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.wall("ash", Vector2(s * NX, Z0), Vector2(s * AX, Z0), 1.5, 0.0, 10.4, [], {"at": Vector2(s * 18, -30)})
	# the nave's walls: an arcade below, the brass run, and five lancets a bay of lamp-lit onyx, stepped to the middle one (0.70 and its two
	# orders each side make 1.34 of the 1.42 from one to the next: at 0.80 the mullions between them were two centimetres less than nothing)
	for s: float in [-1.0, 1.0]:
		var ops: Array = []
		for i in 5:
			var c := 10.0 * i + 5.0 + (Z0 - pier_z(0))
			ops.append({"s": c, "w": 6.4, "h": 9.2, "head": "arc", "n": 5, "rise": 2.2})
			for j in 5:
				ops.append({"s": c + (j - 2) * 1.42, "w": 0.70, "y": 13.0, "h": 7.4 - 0.9 * absf(j - 2), "head": "lancet", "n": 6, "rise": 1.5, "fill": "onyx.lan", "fill_d": 0.95, "shut": true})
		k.wall("ash", Vector2(s * NX, Z0), Vector2(s * NX, Z1), 1.8, 0.0, TOP, ops, {"at": Vector2(0, -30), "orders": 2, "od": 0.24, "os": 0.16, "back": true, "sillkey": "blk"})
		k.sweep("ash", PackedVector2Array([Vector2(s * NX, Z0), Vector2(s * NX, Z1)]), Kit.prof_string(0.46, 0.26), 9.85, {"at": Vector2.ZERO})
		k.sweep("ash", PackedVector2Array([Vector2(s * NX, Z0), Vector2(s * NX, Z1)]), Kit.prof_string(0.5, 0.3), 12.2, {"at": Vector2.ZERO})
		for i in 6:
			var zp := pier_z(i)
			k.pier("ash", Vector2(s * NX, zp), 0.0, 15.4, 1.0, 1.5, 3, 0.2, {"base": 3, "bs": 0.13, "bh": 0.34, "head": 2, "hs": 0.14, "hh": 0.36, "basekey": "blk"})
	# the stepped arches across the nave, one a pier, marching to the screen
	for i in 6:
		var zp := pier_z(i)
		k.rib("ash", Vector2(-NX, zp), Vector2(NX, zp), 2.2, 14.6, TOP, {"s": NX, "w": 23.7, "y": 0.0, "h": VAULT - 0.68, "head": "arc", "n": 9, "rise": VAULT - 0.68 - 15.4, "nosill": true}, {"orders": 2, "od": 0.28, "os": 0.34})
	k.flat("ash", Plan.rect(-NX, pier_z(0) + 1.0, NX, Z0), VAULT, false)      # (and the strip of it between the first arch and the door's wall)
	# the vault between them: a coffer of four steps a bay, black bronze at its head with a gilt ring
	for i in 5:
		var zc := pier_z(i) - 5.0
		var r := Plan.rect(-NX, zc - 3.9, NX, zc + 3.9)
		k.sweep("ash", r, Kit.prof_coffer(4, 0.62, 0.42), VAULT, {"closed": true})
		var sl := Kit.inset(r, 2.48)
		k.panel("ony.s1" if i == 2 else "ony.s0", Vector3(sl[0].x, VAULT + 1.68, sl[2].y), Vector3(sl[1].x, VAULT + 1.68, sl[2].y), Vector3(sl[1].x, VAULT + 1.68, sl[0].y), Vector3(sl[0].x, VAULT + 1.68, sl[0].y), Vector3.DOWN)
		k.sweep("gilt", Kit.inset(r, 2.48), PackedVector2Array([Vector2(0, 0.0), Vector2(0.10, 0.0), Vector2(0.10, 0.05)]), VAULT + 1.60, {"closed": true})
		for j in 7:
			var x := -9.0 + 3.0 * j
			k.bx("brz", x - 0.06, VAULT + 1.56, zc - 1.42, x + 0.06, VAULT + 1.68, zc + 1.42, 0.0, "t")
	# the aisles: a niche a bay with one of the State's dead standing in it, beams, a lantern
	for s: float in [-1.0, 1.0]:
		var ops: Array = []
		for i in 5:
			ops.append({"s": 10.0 * i + 5.0 + (Z0 - pier_z(0)), "w": 3.0, "y": 1.0, "h": 6.6, "head": "arc", "n": 5, "rise": 1.5, "fill": "ashd", "metres": true, "fill_d": 1.7, "shut": true})
		k.wall("ash", Vector2(s * AX, Z0), Vector2(s * AX, Z1), 1.9, 0.0, 10.4, ops, {"at": Vector2.ZERO, "orders": 2, "od": 0.22, "os": 0.2, "sillkey": "blk"})
		k.flat("ashd", Plan.rect(s * 14.6, Z1, s * AX, Z0), 10.4, false)
		k.sweep("ash", PackedVector2Array([Vector2(s * AX, Z0), Vector2(s * AX, Z1)]), Kit.prof_steps(3, 0.22, 0.2, false), 9.8, {"at": Vector2.ZERO})
		k.sweep("blk", PackedVector2Array([Vector2(s * AX, Z0), Vector2(s * AX, Z1)]), Kit.prof_skirt(0.5, 0.12), 0.0, {"at": Vector2.ZERO})
		for i in 6:
			var zp := pier_z(i)
			var x0 := minf(s * 14.6, s * AX)
			var x1 := maxf(s * 14.6, s * AX)
			k.bx("ash", x0, 9.0, zp - 0.75, x1, 10.4, zp + 0.75, 0.0, "tew")
			k.bx("ash", x0, 8.7, zp - 0.45, x1, 9.0, zp + 0.45, 0.0, "tew")
			k.pier("ash", Vector2(s * (AX - 0.2), zp), 0.0, 9.0, 0.62, 0.8, 2, 0.16, {"base": 2, "bs": 0.1, "bh": 0.3, "head": 2, "hs": 0.14, "hh": 0.3, "basekey": "blk"})
			k.pier("ash", Vector2(s * 14.6, zp), 0.0, 9.0, 0.42, 1.0, 2, 0.16, {"base": 2, "bs": 0.1, "bh": 0.3, "head": 2, "hs": 0.14, "hh": 0.3, "basekey": "blk"})
		# benches for those who wait; the wait is long
		for i in 5:
			var zc := pier_z(i) - 5.0
			for dz: float in [-2.6, 2.6]:
				k.put(Parts.bench(k), k.at(Vector3(s * 21.4, 0, zc + dz), PI * 0.5))
	# the Heirs' white way comes in from the atrium as its two edges only, and stops at the dais: the files stand either side of it, and
	# nobody between
	for s: float in [-1.0, 1.0]:
		k.flat("f.way", Plan.rect(minf(s * 0.74, s * 0.86), -51.66, maxf(s * 0.74, s * 0.86), -0.15), 0.008)
	# where to stand: brass discs let into the floor, two files a side, a pace and a half apart (sn_sim_plan.gd stands them there)
	var d := k.part("disc", 60.0)
	d.lathe("brass", PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.165, 0.006), Vector2(0.10, 0.006), Vector2(0.10, 0.004), Vector2(0.0, 0.004)]), 20)
	for j in 26:
		for x: float in [-3.35, -1.35, 1.35, 3.35]:
			k.put("disc", k.at(Vector3(x, 0, -47.0 + 1.55 * j)))


static func _screen(k: Kit) -> void:
	# the wall that carries it, four orders deep, and the wainscot of black bronze with the speaking grilles
	k.wall("ash", Vector2(-NX, Z1), Vector2(NX, Z1), 1.0, 0.0, TOP, [{"s": NX, "w": SCREEN_W, "y": DAIS + 1.3, "h": SCREEN_H, "head": "arc", "n": 9, "rise": 5.6, "fill": "onyx.big", "fill_d": 0.92, "shut": true}],
		{"at": Vector2.ZERO, "orders": 3, "od": 0.22, "os": 0.26, "sillkey": "brass"})
	# the bronze armature over the onyx: a grid first
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, Z1 - 0.86)))
	Parts.tracery(k, "brz", {"s": 0.0, "w": SCREEN_W, "y": DAIS + 1.3, "h": SCREEN_H, "head": "arc", "n": 9, "rise": 5.6}, 6, 3.0, 0.07, 0.10)
	k.pop()
	for i in 9:
		var x := -8.0 + 2.0 * i
		k.bx("brzb", x - 0.94, DAIS + 0.06, Z1 + 0.0, x + 0.94, DAIS + 1.2, Z1 + 0.07, 0.012, "n")
		k.bx("brz", x - 0.62, DAIS + 0.26, Z1 + 0.07, x + 0.62, DAIS + 1.0, Z1 + 0.10, 0.012, "n")
		for j in 7:
			k.bx("brass", x - 0.52 + j * 0.16, DAIS + 0.34, Z1 + 0.10, x - 0.52 + j * 0.16 + 0.07, DAIS + 0.92, Z1 + 0.13, 0.006, "n")
	k.bx("brass", -9.0, DAIS + 1.2, Z1, 9.0, DAIS + 1.3, Z1 + 0.16, 0.02, "n")
	# the dais, five steps the width of the nave
	for i in 5:
		var z := -52.0 - 0.45 * i
		k.bx("blk", -PX + 0.3, 0.0, Z1, PX - 0.3, 0.32 * (i + 1), z, 0.02, "bnew")
		k.bx("brass", -PX + 0.35, 0.32 * (i + 1) - 0.004, z - 0.12, PX - 0.35, 0.32 * (i + 1) + 0.004, z - 0.07, 0.0, "b")
		# (a giant's steps; in the middle, as in any temple, a person's are cut between them)
		k.bx("blk", -1.5, 0.32 * i, z, 1.5, 0.32 * i + 0.16, z + 0.225, 0.012, "bn")
		k.bx("brass", -1.46, 0.32 * i + 0.156, z + 0.150, 1.46, 0.32 * i + 0.164, z + 0.195, 0.0, "b")
	k.sol_hull(PackedVector3Array([Vector3(-PX, 0, -51.7), Vector3(PX, 0, -51.7), Vector3(-PX, 0, Z1), Vector3(PX, 0, Z1), Vector3(-PX, DAIS, -53.8), Vector3(PX, DAIS, -53.8), Vector3(-PX, DAIS, Z1), Vector3(PX, DAIS, Z1)]))
	for s: float in [-1.0, 1.0]:      # its cheeks, a block to each step
		for i in 5:
			var zc := -52.0 - 0.45 * i
			var h := 0.32 * (i + 1) + 0.46
			k.sb("blk", minf(s * (PX - 0.3), s * PX), 0.0, zc - (0.45 if i < 4 else 0.26), maxf(s * (PX - 0.3), s * PX), h, zc, 0.012, "b")
			k.bx("brass", minf(s * (PX - 0.27), s * (PX - 0.03)), h, zc - (0.42 if i < 4 else 0.23), maxf(s * (PX - 0.27), s * (PX - 0.03)), h + 0.012, zc - 0.03, 0.0, "b")
		k.sb("blk", minf(s * (PX - 0.3), s * PX), 0.0, -55.4, maxf(s * (PX - 0.3), s * PX), DAIS - 0.004, -54.06, 0.0, "bs")      # (and on to the pier: from the side aisle one saw under the dais)
	Parts.rails(k, Vector2(-PX + 0.6, -54.6), Vector2(-1.6, -54.6), DAIS, 2.0)
	Parts.rails(k, Vector2(1.6, -54.6), Vector2(PX - 0.6, -54.6), DAIS, 2.0)
	for s: float in [-1.0, 1.0]:      # ... and its two ends
		Parts.rails(k, Vector2(s * (PX - 0.42), -54.0), Vector2(s * (PX - 0.42), Z1 + 0.1), DAIS, 2.0)
	# the desk where the paper is given up
	k.sb("blk", -1.5, DAIS, -55.0, 1.5, DAIS + 0.9, -54.2, 0.02, "b")
	k.bx("brz", -1.6, DAIS + 0.9, -55.1, 1.6, DAIS + 1.0, -54.1, 0.02)
	for x: float in [-1.0, 0.0, 1.0]:
		k.bx("brass", x - 0.3, DAIS + 1.0, -54.7, x + 0.3, DAIS + 1.03, -54.5, 0.006, "b")
	# the organ: every pier's tubes come along the wall and stand up beside the screen, the inner ones highest
	for s: float in [-1.0, 1.0]:
		for i in 10:
			var pi := i / 2
			var zp := pier_z(pi) + (0.45 if i % 2 == 0 else -0.45)
			var y := 10.42 + 0.175 * i
			var x := 11.55
			var xc := 12.05 - 0.27 * i
			var yt := 14.4 + 0.92 * i - (1.6 if i > 7 else 0.0) * 0.0
			var path := PackedVector3Array([Vector3(s * 10.35, 1.05, zp), Vector3(s * 11.0, 1.05, zp), Vector3(s * x, 1.6, zp), Vector3(s * x, y, zp), Vector3(s * x, y, Z1 + 0.42), Vector3(s * xc, y, Z1 + 0.42), Vector3(s * xc, yt, Z1 + 0.42), Vector3(s * xc, yt, Z1 - 0.2)])
			var bent := Kit.bend(path, 0.34, 5)
			var up := 0      # where it has left the desk and stands along the pier: the screen's light grazes that stone, and a shadow so thin and long comes out as specks
			while up < bent.size() - 1 and bent[up].y < y - 0.36:
				up += 1
			k.tube("tube.l", bent.slice(0, up + 1), 0.072, 9)
			k.tube("tube", bent.slice(up), 0.072, 9)
			k.sol_box(minf(s * 10.35, s * 11.62), 0.95, zp - 0.07, maxf(s * 10.35, s * 11.62), 1.2, zp + 0.07)
			k.sol_box(minf(s * 11.48, s * 11.62), 0.95, zp - 0.07, maxf(s * 11.48, s * 11.62), 3.0, zp + 0.07)
		for i in 5:   # the brackets that carry the run
			for dz: float in [-3.4, 0.0, 3.4]:
				k.bx("brz", minf(s * 11.44, s * NX), 10.24, pier_z(i) - 5.0 + dz - 0.05, maxf(s * 11.44, s * NX), 12.14, pier_z(i) - 5.0 + dz + 0.05, 0.0)


static func _near(k: Kit, z: Node3D) -> void:
	# the aisles' end walls, a door to a person's measure in each, and the lobbies behind them
	for s: float in [-1.0, 1.0]:
		k.wall("ash", Vector2(s * 14.6, Z1), Vector2(s * AX, Z1), 1.0, 0.0, 10.4, [{"s": 4.1, "w": 2.4, "h": 4.5, "head": "step", "n": 3, "rise": 1.2}], {"at": Vector2(s * 18, 0), "orders": 3, "od": 0.2, "os": 0.3, "back": true, "backkey": "cream", "sillkey": "blk"})
		# (across it a bronze beam that says nobody may go in; and both leaves folded right back, for the ushers have their hands full. It is the
		# brightest thing in the aisle, and what falls out of it lies along the floor: whoever has waited long enough reads that, and not the beam)
		k.bx("brz", s * 18.7 - 1.2, 3.02, Z1 - 0.78, s * 18.7 + 1.2, 3.50, Z1 - 0.66, 0.0, "ew")
		k.panel("sign.no", Vector3(s * 18.7 - 0.20, 3.065, Z1 - 0.656), Vector3(s * 18.7 + 0.20, 3.065, Z1 - 0.656), Vector3(s * 18.7 + 0.20, 3.455, Z1 - 0.656), Vector3(s * 18.7 - 0.20, 3.455, Z1 - 0.656), Vector3.BACK)
		for y: float in [3.0, 3.50]:
			k.bx("brass", s * 18.7 - 1.2, y, Z1 - 0.81, s * 18.7 + 1.2, y + 0.022, Z1 - 0.63, 0.0, "ew")
		for e: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.UP, -e * 1.52), Vector3(s * 18.7 + e * 1.2, 0.0, Z1 - 0.72)))
			Parts.leaf(k, 1.19, 2.98, "brz", e > 0.0)
			k.pop()
			k.sol_box(s * 18.7 + e * 1.2 - 0.06 - 0.03 * e, 0.0, Z1 - 1.90, s * 18.7 + e * 1.2 + 0.06 - 0.03 * e, 3.0, Z1 - 0.72)
		k.flat("f.black", Plan.rect(s * 14.6, ZB, s * AX, Z1 - 1.0), 0.0)
		k.wall("cream", Vector2(s * AX, Z1 - 1.0), Vector2(s * AX, ZB), 0.5, 0.0, 5.0, [], {"at": Vector2(s * 18, -62)})
		k.wall("cream", Vector2(s * 14.6, ZB), Vector2(s * AX, ZB), 0.5, 0.0, 5.0, [{"s": 4.1, "w": 1.1, "y": 0.75, "h": 3.1, "head": "step", "n": 2, "rise": 0.5, "fill": "onyx.way", "fill_d": 0.16, "shut": true}], {"at": Vector2(s * 18, -62), "orders": 1, "od": 0.08, "os": 0.12, "sillkey": "brass"})
		k.wall("cream", Vector2(s * 14.6, Z1 - 1.0), Vector2(s * 14.6, ZB), 2.2, 0.0, 5.0, [{"s": 5.2, "w": 1.5, "y": DAIS, "h": 2.7}], {"at": Vector2(s * 18, -62), "orders": 1, "od": 0.2, "os": 0.16, "sillkey": "blk"})
		k.flat("cream", Plan.rect(s * 14.6, ZB, s * AX, Z1 - 1.0), 5.0, false)
		# (ten risers of sixteen centimetres; the last of them is the sill of the door in the wall)
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 17.2, 0, -64.6)))
		k.stair("ash", 0.0, 0.0, 0.1, 2.0, 0.16, 0.30, 10, {"nose": "brass", "to_edge": true})
		k.pop()
	# the near side: a slot of a room, as high as the screen
	k.flat("f.stage", Plan.rect(-12, ZB, 12, Z1 - 1.0), DAIS)      # (black stone before the screen; behind it boards painted black, as behind any other)
	k.sol_box(-14.7, 0.0, ZB, 14.7, DAIS, Z1 - 1.0)
	for s: float in [-1.0, 1.0]:
		k.wall("stage", Vector2(s * 12, Z1 - 1.0), Vector2(s * 12, ZB), 0.4, DAIS, 20.6, [{"s": 5.2, "w": 1.5, "y": DAIS, "h": 2.7, "nosill": true}], {"at": Vector2(0, -62)})
		k.flat("f.stage", Plan.rect(s * 12.0, Z1 - 6.95, s * 12.4, Z1 - 5.45), DAIS)      # (the boards go on through its door)
	# (as far as the Register's own wall and no farther: thirty centimetres more, and its jambs stood in the recess of the Register's door)
	k.wall("stage", Vector2(-12, ZB), Vector2(12, ZB), 2.26, 0.0, 20.6, [{"s": 12.0, "w": 2.2, "y": 0.0, "h": 5.0, "nosill": true}], {"at": Vector2(0, -62), "sillkey": "blk"})
	# ... and the back of the screen: the same stone, seen with the lamp on it
	k.wall("stage", Vector2(-12, Z1 - 1.0), Vector2(12, Z1 - 1.0), 0.06, DAIS, 20.6, [{"s": 12.0, "w": SCREEN_W + 0.02, "y": DAIS + 1.29, "h": SCREEN_H - 0.98, "head": "arc", "n": 9, "rise": 5.6, "fill": "onyx.in", "fill_d": 0.05, "shut": true}], {"at": Vector2(0, -62)})
	k.flat("stage", Plan.rect(-12, ZB, 12, Z1 - 1.0), 20.6, false)
	# the back of the wainscot: bronze, the backs of the speaking grilles, the wires of the horn; a rail of cast-off capes
	for i in 9:
		var x := -8.0 + 2.0 * i
		k.bx("brz", x - 0.96, DAIS + 0.05, Z1 - 1.12, x + 0.96, DAIS + 1.24, Z1 - 1.0, 0.012, "s")
		k.bx("brzb", x - 0.66, DAIS + 0.22, Z1 - 1.16, x + 0.66, DAIS + 1.04, Z1 - 1.12, 0.012, "s")
		k.push(k.at(Vector3(x, DAIS + 0.63, Z1 - 1.16), PI))
		k.lathe_z("brass", Vector3.ZERO, 0.24, 0.10)
		k.pop()
	k.tube("brass", PackedVector3Array([Vector3(-8.0, DAIS + 1.34, Z1 - 1.14), Vector3(8.0, DAIS + 1.34, Z1 - 1.14)]), 0.045, 8, true)
	k.bx("brz", -9.05, DAIS + 1.24, Z1 - 1.2, 9.05, DAIS + 1.29, Z1 - 1.0, 0.01, "s")
	# the wall behind: the State's grey ashlar in three courses, a lamp at each end
	for y: float in [DAIS + 5.6, DAIS + 11.2]:
		k.sweep("ash", PackedVector2Array([Vector2(-12, Z1 - 1.0), Vector2(-12, ZB), Vector2(12, ZB), Vector2(12, Z1 - 1.0)]), Kit.prof_string(0.4, 0.2), y, {"at": Vector2(0, Z1 - 1.0)})
	k.sweep("blk", PackedVector2Array([Vector2(-12, ZB), Vector2(-1.2, ZB)]), Kit.prof_skirt(0.4, 0.1), DAIS, {"at": Vector2(0, -62)})
	k.sweep("blk", PackedVector2Array([Vector2(1.2, ZB), Vector2(12, ZB)]), Kit.prof_skirt(0.4, 0.1), DAIS, {"at": Vector2(0, -62)})
	for s: float in [-1.0, 1.0]:
		k.put(Parts.sconce(k), k.at(Vector3(s * 9.6, DAIS + 1.9, ZB), 0.0))
	# two mouths in the wall for what comes in on the trays: it goes down to the Register from here
	for s: float in [-1.0, 1.0]:
		k.bx("brzb", s * 8.2 - 0.36, DAIS + 0.76, ZB, s * 8.2 + 0.36, DAIS + 1.14, ZB + 0.18, 0.02, "n")
		k.bx("brass", s * 8.2 - 0.38, DAIS + 1.14, ZB, s * 8.2 + 0.38, DAIS + 1.165, ZB + 0.20, 0.006, "n")
		k.bx("obs", s * 8.2 - 0.28, DAIS + 1.150, ZB + 0.045, s * 8.2 + 0.28, DAIS + 1.167, ZB + 0.145, 0.0, "b")
		for j in 4:
			var x := s * 8.2 - 0.20 + 0.115 * j
			k.quad("parch", Vector3(x, DAIS + 1.13, ZB + 0.075 + 0.010 * j), Vector3(x + 0.085, DAIS + 1.13, ZB + 0.075 + 0.010 * j), Vector3(x + 0.093, DAIS + 1.245 - 0.012 * (j % 2), ZB + 0.105), Vector3(x + 0.008, DAIS + 1.255 - 0.02 * (j % 3), ZB + 0.10), Vector3(0, 0.2, 1))
	# a reading stand for the answers, which are few
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 - 0.25), Vector3(STAND.x, DAIS, STAND.y)))
	k.prism("brz", Plan.ngon(6, 0.16), 0.0, 0.04)
	k.tube("brz", PackedVector3Array([Vector3(0, 0.04, 0), Vector3(0, 1.12, 0)]), 0.018, 8)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.6659), Vector3(0, 1.15, 0)))
	k.bx("brz", -0.2, -0.014, -0.178, 0.2, 0.0, 0.178, 0.0)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.20, 1.3)
	k.panel("page.a", Vector3(0.15, 1.066, -0.11), Vector3(-0.15, 1.066, -0.11), Vector3(-0.15, 1.255, 0.13), Vector3(0.15, 1.255, 0.13), Vector3(0, 0.8, -0.6))
	k.tube("brass", Kit.bend(PackedVector3Array([Vector3(0.18, 1.2, 0.12), Vector3(0.18, 1.52, 0.12), Vector3(0.0, 1.56, 0.0)]), 0.06), 0.008, 5)
	k.pop()
	# the stair down to the Register, inside the wall
	k.push(k.at(Vector3(0, 0, ZN), PI))
	k.stair("blk", 0.0, 0.0, 0.0, 2.2, 0.16, 0.256, 10, {"nose": "brass"})
	k.pop()
	# the lamp: two carbons end to end and a point of fire between them, as small as a pea: a lens of any size would smear a shadow that
	# is thrown thirteen times as large. The dish behind is struck round the point itself, and sends the light back through it. (The
	# carbons burn, and the point wanders by a hair; on the stone the giant seems to breathe)
	k.push(k.at(ARC))
	k.prism("blk", Plan.ngon(6, 0.36, 30.0, Vector2(0, -0.30)), -ARC.y + DAIS, -ARC.y + DAIS + 0.07)
	k.prism("brz", Plan.ngon(6, 0.055, 30.0, Vector2(0, -0.30)), -ARC.y + DAIS + 0.07, -0.16)
	for s: float in [-1.0, 1.0]:
		k.tube("brz", PackedVector3Array([Vector3(0, -0.17, -0.30), Vector3(s * 0.10, -0.15, -0.26), Vector3(s * 0.235, -0.06, -0.06), Vector3(s * 0.235, 0.0, 0.0)]), 0.013, 8)
		k.tube("iron", PackedVector3Array([Vector3(s * 0.225, 0, 0), Vector3(s * 0.010, 0, 0)]), 0.0065, 8, true)
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(s * 0.235, 0, 0)))
		k.lathe("brass", PackedVector2Array([Vector2(0.0, -0.022), Vector2(0.026, -0.022), Vector2(0.026, 0.022), Vector2(0.0, 0.022)]), 14)
		k.pop()
	k.ball("g.arc", Vector3.ZERO, 0.011, 10)
	k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0 - 48.0)), Vector3.ZERO))      # (its axis: up at the giant's breast)
	var dish := PackedVector2Array()
	for j in 9:
		var q := deg_to_rad(182.0 - 9.6 * j)
		dish.append(Vector2(absf(sin(q)) * 0.20, cos(q) * 0.20))
	k.lathe("gilt", dish, 30, 0.0, TAU, true)
	var back := PackedVector2Array()
	for j in 9:
		var q := deg_to_rad(182.0 - 9.6 * j)
		back.append(Vector2(absf(sin(q)) * 0.212, cos(q) * 0.212))
	k.lathe("brzb", back, 30)
	k.pop()
	k.pop()
	k.sol_cyl(Vector3(0, DAIS, ARC.z - 0.30), 0.34, 1.0)
	# what stands in front of it by the length of a forearm: a plinth, and the giant. It is a relief, as thick as a hand: anything deeper
	# would throw its near parts twice as large as its far ones, and every shadow theatre there is has come to the same answer. One
	# comes in from the side, and meets it on edge
	var dz := ARC.z + DOLL_H * (Z1 - 1.0 + 0.05 - ARC.z) / 17.2
	k.sb("blk", -0.46, DAIS, dz - 0.25, 0.46, DAIS + 0.10, dz + 0.27, 0.012, "b")
	k.sb("brzb", -0.40, DAIS + 0.10, dz - 0.21, 0.40, ARC.y - 0.02, dz + 0.23, 0.012, "b")
	k.bx("brz", -0.43, ARC.y - 0.02, dz - 0.225, 0.43, ARC.y + 0.012, dz + 0.245, 0.006, "")
	for s: float in [-1.0, 1.0]:
		k.bx("brz", s * 0.20 - 0.17, DAIS + 0.18, dz + 0.225, s * 0.20 + 0.17, ARC.y - 0.08, dz + 0.236, 0.004, "n")
	k.sol_box(-0.36, ARC.y, dz - 0.18, 0.36, ARC.y + 1.2, dz + 0.2)
	var sitter: Node3D = z.call("mover", "Sitter", _figure(true), Transform3D(Basis.from_scale(Vector3(1, 1, FLAT)), Vector3(0, ARC.y + 0.020, dz)))
	for q: Node in sitter.find_children("*", "GeometryInstance3D", true, false):      # (its shadow is drawn by the stone, on both faces alike)
		(q as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# asked something, or pushed, it bows by the breadth of a hand; and the giant, which is thirteen times as far from the lamp, by metres
	var nod := {"t": 60.0}
	var mats: Object = z.get("mats")
	var faces: Array = [mats.call("mat", "onyx.big"), mats.call("mat", "onyx.in")]
	z.call("tick", func(dt: float) -> void:
		if float(nod["t"]) > 30.0:
			return
		nod["t"] = float(nod["t"]) + dt
		var q := float(nod["t"]) - 1.5
		var n := 0.105 * exp(-q * q / 0.55)
		sitter.rotation = Vector3(n, 0, 0)
		for m: ShaderMaterial in faces:
			m.set_shader_parameter("nod", n)
		(faces[0] as ShaderMaterial).set_shader_parameter("energy", 3.4 * (1.0 + 0.55 * smoothstep(0.0, 1.0, float(nod["t"])) * smoothstep(8.5, 3.0, float(nod["t"])))))
	_uses(z, func() -> void: nod["t"] = 0.0)
	# the horn it speaks by, against the wall and clear of the light, and the tube that feeds it (both stood between the west door and the lamp:
	# whoever came in there saw a pipe, and not what is done here)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-3.4, DAIS, -65.68)))
	k.prism("brz", Plan.ngon(6, 0.20), 0.0, 0.05)
	k.tube("brass", Kit.bend(PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0, 1.36, 0), Vector3(0, 1.46, -0.20)]), 0.10), 0.026, 8)
	k.push(Transform3D(Basis.looking_at(Vector3(0, -0.35, 1.0), Vector3.UP) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 1.46, -0.20)))
	for inn: bool in [false, true]:
		k.lathe("brass", PackedVector2Array([Vector2(0.026, 0.0), Vector2(0.040, 0.10), Vector2(0.075, 0.20), Vector2(0.155, 0.27)]), 22, 0.0, TAU, inn)
	k.pop()
	k.pop()
	k.tube("tube", PackedVector3Array([Vector3(-3.70, 20.6, -65.70), Vector3(-3.70, DAIS, -65.70)]), 0.072, 10)
	k.push(k.at(Vector3(-3.70, DAIS, -65.70)))
	k.lathe("brz", PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.13, 0.03), Vector2(0.085, 0.05), Vector2(0.074, 0.05)]), 18)
	k.pop()
	k.sol_cyl(Vector3(-3.70, DAIS, -65.70), 0.10, 4.0)
	_throw(z, faces)


## the giant itself (Parts.giant), a metre and thirty from its feet to its crown; its face where it is wanted
static func _figure(faced: bool) -> Kit:
	var g := Kit.new()
	Parts.giant(g, DOLL_H, {"cloth": "dam", "faced": faced, "relief": 0.62 / FLAT})
	return g


## the lamp's light in the near side's dust, from the point of fire to the stone (shaders/sn_throw.gdshader; off with sn_shafts)
static func _throw(z: Node3D, faces: Array) -> void:
	if not preload("res://krator/fx/fx_switch.gd").on("sn_shafts"):
		return
	var deep := Z1 - 1.0 - 0.06 - ARC.z
	var up := DAIS + 1.29 - ARC.y
	var hx := SCREEN_W * 0.5
	var q: Array = [Vector3.ZERO, Vector3(-hx, up, deep), Vector3(hx, up, deep), Vector3(hx, up + SCREEN_H - 0.98, deep), Vector3(-hx, up + SCREEN_H - 0.98, deep)]
	var mid := Vector3(0, up + SCREEN_H * 0.3, deep * 0.7)
	var vs := PackedVector3Array()
	for f: Array in [[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1], [1, 2, 3], [1, 3, 4]]:
		var a: Vector3 = q[f[0]]
		var b: Vector3 = q[f[1]]
		var c: Vector3 = q[f[2]]
		var out := (b - a).cross(c - a)
		if out.dot((a + b + c) / 3.0 - mid) > 0.0:      # (the drawn side of a triangle is the one its corners run clockwise on)
			var w := b
			b = c
			c = w
		vs.append_array([a, b, c])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var m := ShaderMaterial.new()
	m.shader = load("res://sanctum/shaders/sn_throw.gdshader")
	for u: Array in [["deep", deep], ["size", Vector2(SCREEN_W, SCREEN_H - 0.98)], ["sill", up], ["fig_z", DOLL_H * (deep + 0.05) / 17.2]]:
		m.set_shader_parameter(u[0], u[1])
	var mi := MeshInstance3D.new()
	mi.name = "Throw"
	mi.mesh = am
	mi.material_override = m
	mi.position = ARC
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	faces.append(m)


## behind the hall's two far doors: the near side's store (the sim keeps it: sn_sim_plan.gd near.store) and the porters' room, where the
## ushers hang up what they are ushers in
static func _lobbies(k: Kit) -> void:
	for s: float in [-1.0, 1.0]:
		k.put(Parts.sconce(k), k.at(Vector3(s * 20.3, 1.9, ZB), 0.0))
		k.sweep("blk", PackedVector2Array([Vector2(s * AX, Z1 - 1.0), Vector2(s * AX, ZB), Vector2(s * 17.4, ZB)]), Kit.prof_skirt(0.34, 0.08), 0.0, {"at": Vector2(s * 18, -62)})
		k.sweep("cream", PackedVector2Array([Vector2(s * AX, Z1 - 1.0), Vector2(s * AX, ZB), Vector2(s * 14.6, ZB)]), Kit.prof_steps(3, 0.14, 0.13, false), 4.6, {"at": Vector2(s * 18, -62)})
		# the stair's two rails, open, so that from the door one sees the steps and the light at the head of them
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 17.2, 0, -64.6)))
		for e: float in [-1.0, 1.0]:
			var x := e * 0.95
			var hand := func(i: float) -> Vector3: return Vector3(x, 0.16 * (i + 1.0) + 0.93, 0.1 - 0.30 * i - 0.15)
			for i in 10:
				if i % 3 == 0:
					var h: Vector3 = hand.call(float(i))
					k.bx("brz", x - 0.026, 0.16 * mini(i + 1, 9) if i < 9 else 1.44, h.z - 0.026, x + 0.026, h.y, h.z + 0.026, 0.004, "tb")
			for q: Array in [[0.0, 0.030, "brass.r"], [-0.30, 0.013, "brz"], [-0.58, 0.013, "brz"]]:
				var p0: Vector3 = hand.call(-0.35 if q[2] == "brass.r" else 0.0)
				var p1: Vector3 = hand.call(8.9)
				k.tube(q[2], PackedVector3Array([p0 + Vector3(0, q[0], 0), p1 + Vector3(0, q[0], 0)]), q[1], 8, true)
			k.sol_hull(PackedVector3Array([Vector3(x - 0.03, 0.0, 0.1), Vector3(x + 0.03, 0.0, 0.1), Vector3(x - 0.03, 1.1, 0.1), Vector3(x + 0.03, 1.1, 0.1),
				Vector3(x - 0.03, 1.4, -2.6), Vector3(x + 0.03, 1.4, -2.6), Vector3(x - 0.03, 2.5, -2.6), Vector3(x + 0.03, 2.5, -2.6)]))
		k.pop()
	# (whose rooms they are is said by the lamps: a tin shade where somebody works, a cloth one where they take their shoes off)
	k.put(Parts.tin(k, 1.55, 0.27, "g.lamp"), k.at(Vector3(-20.2, 5.0, -62.2), 0.0))
	k.put(Parts.drum(k, 1.35, 0.27), k.at(Vector3(20.2, 5.0, -62.2), 0.0))
	_bench(k)
	# the porters' room: grey capes on a brass rail, felt overshoes under them so that nobody hears an usher come, two cases of visors
	var f := k.at(Vector3(AX, 0, -62.7), -PI * 0.5)
	k.push(f)
	k.tube("brass", PackedVector3Array([Vector3(-2.7, 2.05, 0.46), Vector3(2.7, 2.05, 0.46)]), 0.02, 8)
	for x: float in [-2.65, 0.0, 2.65]:
		k.tube("brass", PackedVector3Array([Vector3(x, 2.05, 0.0), Vector3(x, 2.05, 0.46)]), 0.016, 6)
	k.bx("wood", -2.7, 0.20, 0.06, 2.7, 0.23, 0.52, 0.004, "n")
	for x: float in [-2.66, -0.9, 0.9, 2.66]:
		k.bx("wood", x - 0.025, 0.0, 0.06, x + 0.025, 0.20, 0.50, 0.0, "tb")
	k.sol_box(-2.7, 0.0, 0.0, 2.7, 1.9, 0.6)
	k.pop()
	for j in 11:
		if j != 7:
			k.put(Parts.cape(k, ["felt", "velv", "felt", "musl", "felt"][j % 5], j % 3), f * Transform3D(Basis(Vector3.UP, 0.22 * sin(j * 2.3)), Vector3(-2.5 + 0.5 * j, 0, 0.46)))
	for j in 10:
		for q: float in [-0.07, 0.07]:
			if (j * 3) % 7 != 5:
				k.put(_overshoe(k), f * Transform3D(Basis(Vector3.UP, 0.10 * sin(j * 3.1 + q * 9.0)), Vector3(-2.4 + 0.53 * j + q, 0.23, 0.30)))
	k.flat("felt", Plan.rect(19.0, -64.0, 21.9, -60.9), 0.012)


const BENCH := Vector3(-16.05, 0.0, -59.4)      # the middle of the wall it stands against (Z1 - 1.0)


## the store is also where the giant is made (*proposed*): a joiner's bench under a lamp of its own, an arm of the next one lying on it, and on
## the wall every hand it has ever had, two by two, cut from board and painted. One pair is worn
static func _bench(k: Kit) -> void:
	k.push(k.at(BENCH, PI))
	# the bench: a slab, four legs, a shelf under it with bolts of damask
	k.bx("wood", -1.22, 0.84, 0.02, 1.22, 0.92, 0.74, 0.012, "")
	for x: float in [-1.08, 1.08]:
		for zz: float in [0.12, 0.64]:
			k.bx("wood", x - 0.05, 0.0, zz - 0.05, x + 0.05, 0.84, zz + 0.05, 0.006, "tb")
		k.bx("wood", x - 0.035, 0.24, 0.12, x + 0.035, 0.32, 0.64, 0.0, "")
	k.bx("wood", -1.08, 0.32, 0.10, 1.08, 0.35, 0.66, 0.004, "")
	k.sol_box(-1.24, 0.0, 0.0, 1.24, 0.95, 0.76)
	for j in 5:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.80 + 0.22 * j, 0.45 + (0.0 if j < 4 else 0.16), 0.12)))
		k.lathe(["dam", "blkc", "dam", "velv", "dam"][j], PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.095, 0.0), Vector2(0.10, 0.02), Vector2(0.10, 0.48), Vector2(0.095, 0.50), Vector2(0.0, 0.50)]), 16)
		k.pop()
	for j in 3:
		k.bx("parch", 0.42 + 0.02 * j, 0.35 + 0.05 * j, 0.16, 0.86 - 0.03 * j, 0.395 + 0.05 * j, 0.56, 0.004, "")
	# a vice at the end of it
	k.bx("iron", -1.16, 0.80, 0.74, -0.92, 0.94, 0.80, 0.008, "")
	k.bx("iron", -1.16, 0.80, 0.83, -0.92, 0.94, 0.88, 0.008, "")
	k.tube("iron", PackedVector3Array([Vector3(-1.04, 0.86, 0.80), Vector3(-1.04, 0.86, 0.99)]), 0.014, 8)
	k.tube("brass", PackedVector3Array([Vector3(-1.13, 0.82, 0.97), Vector3(-0.95, 0.90, 0.97)]), 0.007, 6)
	# the arm: a sleeve sawn out of board with the cloth already glued to it, and a hand that has had its first coat; two blocks under it
	for x: float in [-0.42, 0.10]:
		k.bx("wood", x - 0.03, 0.92, 0.26, x + 0.03, 0.965, 0.52, 0.003, "b")
	k.push(Transform3D(Basis(Vector3.UP, 0.10), Vector3(-0.10, 0.966, 0.40)))
	k.prism("dam", PackedVector2Array([Vector2(-0.50, -0.075), Vector2(-0.30, -0.095), Vector2(0.10, -0.135), Vector2(0.14, -0.10), Vector2(0.14, 0.15), Vector2(0.06, 0.17), Vector2(-0.28, 0.085), Vector2(-0.50, 0.070)]), 0.0, 0.014, {"bot": true})
	k.prism("gilt", PackedVector2Array([Vector2(0.11, -0.115), Vector2(0.14, -0.10), Vector2(0.14, 0.15), Vector2(0.11, 0.158)]), 0.014, 0.017)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0.135, 0.002, 0.02)) * Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 1.0)), Vector3.ZERO))
	_hand(k, 0, 1.0)
	k.pop()
	k.pop()
	# what it was cut with; glue, and its brush; what has fallen off it
	k.push(Transform3D(Basis(Vector3.UP, -0.5), Vector3(0.62, 0.926, 0.44)))
	k.tube("iron", Kit.bend(PackedVector3Array([Vector3(-0.14, 0, 0.0), Vector3(-0.14, 0, -0.26), Vector3(0.14, 0, -0.26), Vector3(0.14, 0, 0.0)]), 0.05, 4), 0.006, 6)
	k.tube("brass", PackedVector3Array([Vector3(-0.14, 0, 0.0), Vector3(0.14, 0, 0.0)]), 0.0016, 4)
	k.tube("wood", PackedVector3Array([Vector3(0.14, 0, 0.0), Vector3(0.14, 0, 0.12)]), [0.012, 0.015], 8, true)
	k.pop()
	k.lathe_at("brass", Vector2(0.98, 0.30), PackedVector2Array([Vector2(0.050, 0.92), Vector2(0.055, 1.01), Vector2(0.062, 1.015), Vector2(0.050, 1.012), Vector2(0.046, 0.95), Vector2(0.0, 0.95)]), 18)
	k.tube("wood", PackedVector3Array([Vector3(0.97, 0.955, 0.30), Vector3(1.03, 1.13, 0.26)]), 0.005, 6)
	var g := RandomNumberGenerator.new()
	g.seed = 5118
	for j in 60:
		var on := j < 34
		var at := Vector3(g.randf_range(-0.55, 0.75), 0.922, g.randf_range(0.24, 0.70)) if on else Vector3(g.randf_range(-0.7, 0.9), 0.004, g.randf_range(0.70, 1.15))
		var a := g.randf() * TAU
		var d := Vector3(cos(a), 0.0, sin(a)) * g.randf_range(0.010, 0.026)
		var e := Vector3(-sin(a), 0.0, cos(a)) * 0.0045
		k.quad("cream", at - d - e, at + d - e, at + d * 0.92 + e + Vector3(0, 0.006, 0), at - d + e + Vector3(0, 0.003, 0), Vector3.UP)
	# the hands, on a board of the State's green: nine pairs
	k.bx("wood", -1.22, 1.30, 0.0, 1.22, 2.62, 0.035, 0.008, "n")
	k.quad("velv", Vector3(-1.17, 1.35, 0.041), Vector3(1.17, 1.35, 0.041), Vector3(1.17, 2.57, 0.041), Vector3(-1.17, 2.57, 0.041), Vector3.BACK)
	for j in 9:
		var row := 0 if j < 5 else 1
		var cx := (-0.92 + 0.46 * j) if row == 0 else (-0.69 + 0.46 * (j - 5))
		var y := 2.10 if row == 0 else 1.52
		for s: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(cx + s * 0.100, y, 0.039)) * Transform3D(Basis(Vector3.UP, 0.0), Vector3.ZERO))
			_hand(k, j, s)
			k.pop()
			k.ball("brass", Vector3(cx + s * 0.100, y + 0.025, 0.052), 0.006, 6)
	k.pop()


## a hand sawn out of board, flat in the xz plane, its fingers toward -z, a hand's length and a half; how: what it is doing. s: which hand
static func _hand(k: Kit, how: int, s: float) -> void:
	var key := "cream" if how == 6 else "mask"      # (the paint is through to the wood on the pair that has been used)
	var f := func(b: Vector2, a: float, l: float, w: float) -> void:
		var o := PackedVector2Array()
		var d := Vector2(sin(a) * s, -cos(a))
		var n := Vector2(-d.y, d.x)
		b.x *= s
		for i in 7:
			var t := PI * i / 6.0
			o.append(b + d * l + (n * cos(t) + d * sin(t)) * w)
		o.append(b - n * w)
		o.append(b + n * w)
		if s < 0.0:
			o.reverse()
		k.prism(key, o, 0.0, 0.011, {"bot": true})
	# the palm and the wrist
	var palm := PackedVector2Array([Vector2(-0.026, 0.055), Vector2(0.026, 0.055), Vector2(0.034, 0.010), Vector2(0.040, -0.045), Vector2(-0.040, -0.045), Vector2(-0.036, 0.010)])
	if s < 0.0:
		for i in palm.size():
			palm[i].x = -palm[i].x
		palm.reverse()
	k.prism(key, palm, 0.0, 0.011, {"bot": true})
	var L := [0.066, 0.076, 0.070, 0.052]      # little finger last
	var X := [-0.030, -0.010, 0.010, 0.030]
	match how:
		0:      # open
			for i in 4:
				f.call(Vector2(X[i], -0.042), -0.10 + 0.07 * i, L[i], 0.0088)
			f.call(Vector2(-0.034, -0.004), -0.75, 0.055, 0.0100)
		1:      # shut
			for i in 4:
				f.call(Vector2(X[i], -0.042), 0.0, 0.012, 0.0100)
			f.call(Vector2(-0.030, -0.020), 0.9, 0.050, 0.0100)
		2:      # one finger up
			f.call(Vector2(X[0], -0.042), -0.02, L[0] + 0.012, 0.0088)
			for i in range(1, 4):
				f.call(Vector2(X[i], -0.042), 0.0, 0.012, 0.0100)
			f.call(Vector2(-0.030, -0.016), 0.8, 0.046, 0.0100)
		3:      # two
			for i in 4:
				f.call(Vector2(X[i], -0.042), 0.0, L[i] if i < 2 else 0.012, 0.0092)
			f.call(Vector2(-0.030, -0.016), 0.85, 0.050, 0.0100)
		4:      # no
			for i in 4:
				f.call(Vector2(X[i], -0.042), -0.42 + 0.27 * i, L[i], 0.0088)
			f.call(Vector2(-0.034, 0.0), -1.15, 0.055, 0.0100)
		5:      # it points at somebody
			for i in 4:
				f.call(Vector2(X[i], -0.042), 0.0, 0.012, 0.0100)
			f.call(Vector2(-0.034, -0.034), -1.45, L[1] + 0.012, 0.0088)
			f.call(Vector2(-0.032, 0.004), -0.9, 0.045, 0.0100)
		6:      # flat on the arm of a chair
			for i in 4:
				f.call(Vector2(X[i], -0.042), 0.0, L[i], 0.0098)
			f.call(Vector2(-0.034, -0.002), -0.28, 0.052, 0.0100)
		7:      # it gives something
			for i in 4:
				f.call(Vector2(X[i], -0.042), 0.55 + 0.06 * i, L[i], 0.0088)
			f.call(Vector2(-0.034, -0.012), 0.10, 0.056, 0.0100)
		8:      # come here
			for i in 4:
				f.call(Vector2(X[i], -0.042), -0.10, L[i] * 0.50, 0.0088)
				f.call(Vector2(X[i], -0.042) + Vector2(sin(-0.10), -cos(0.10)) * L[i] * 0.50, 1.15, L[i] * 0.42, 0.0084)
			f.call(Vector2(-0.034, -0.006), -0.55, 0.050, 0.0100)


static func _lobby_props(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	z.call("use", BENCH + Vector3(0, 1.75, -0.2), "Look at the hands", func(_c: Dictionary) -> bool:
		host.call("toast", "Nine pairs, cut out of board", "Open, shut, one finger, two; one that points at somebody, one that plainly means: come here. The paint on them is as good as new. Only the pair that lies flat on the arms of a chair is worn through. I have the entry in my head: “hands, painted, nine pair”. I had taken them for gloves.", 11.0)
		return true, {"sub": "Every one it has ever had", "reach": 2.4})
	for x: float in [20.25, 21.85]:
		z.call("prop", "eternian_court_visor_case", Vector3(x, 0, ZB + 0.26), 0.0)
	z.call("prop", "eternian_common_table", Vector3(20.6, 0, -62.6), PI * 0.5 + 0.03)
	k.put(Parts.desk_lamp(k), k.at(Vector3(20.66, 0.78, -63.05), 0.5))
	k.put(Parts.bench(k, 1.6, "wood", "brz"), k.at(Vector3(21.3, 0, Z1 - 1.34), 0.0))


## the west end of the near side: the giant that will sit there when this one is worn out, dressed and crowned already on a plain chair,
## with no face; and what a giant is made of on a shelf: crowns, lenses, damask, a row of faces
static func _wardrobe(k: Kit, z: Node3D) -> void:
	var at := Transform3D(Basis(Vector3.UP, PI - 0.5), Vector3(-10.35, DAIS, -60.45))
	k.push(at)
	k.bx("wood", -0.47, 0.46, -0.27, 0.47, 0.50, 0.25, 0.006, "")
	for q: Vector2 in [Vector2(-0.40, -0.21), Vector2(0.40, -0.21), Vector2(-0.40, 0.19), Vector2(0.40, 0.19)]:
		k.bx("wood", q.x - 0.03, 0.0, q.y - 0.03, q.x + 0.03, 0.46, q.y + 0.03, 0.004, "tb")
	for y: float in [0.12, 0.40]:
		k.bx("wood", -0.40, y, -0.23, 0.40, y + 0.05, -0.20, 0.003, "")
		k.bx("wood", -0.40, y, 0.18, 0.40, y + 0.05, 0.21, 0.003, "")
	k.sol_box(-0.5, 0.0, -0.3, 0.5, 1.8, 0.3)
	k.pop()
	var nx: Node3D = z.call("mover", "Next", _figure(false), at * Transform3D(Basis.from_scale(Vector3(1, 1, FLAT)), Vector3(0, 0.50, 0)))
	nx.name = "Next"
	k.push(k.at(Vector3(-11.98, DAIS, -62.1), PI * 0.5))
	for y: float in [0.0, 0.62, 1.16, 1.70, 2.34]:
		k.bx("wood", -1.6, y, 0.02, 1.6, y + 0.035, 0.44, 0.004, "n")
	for x: float in [-1.6, -0.53, 0.53, 1.56]:
		k.bx("wood", x, 0.0, 0.02, x + 0.04, 2.34, 0.43, 0.004, "nb")
	k.sol_box(-1.6, 0.0, 0.0, 1.6, 2.4, 0.46)
	for q: Array in [[-1.05, 1.0], [0.0, 1.25], [1.05, 1.5]]:      # crowns, each a size larger than the last
		for e: Array in [[0.15, 0.0, 0.07], [0.105, 0.07, 0.14], [0.06, 0.14, 0.25]]:
			k.prism("brass", Kit.cruci(float(e[0]) * float(q[1]), float(e[0]) * float(q[1]), 2, 0.03, Vector2(q[0], 0.23)), 0.655 + float(e[1]) * float(q[1]), 0.655 + float(e[2]) * float(q[1]))
	for q: Array in [[-1.32, 0.10], [-1.02, 0.13], [-0.72, 0.10], [0.72, 0.13], [1.12, 0.16]]:      # lenses, in rings of bronze
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.35), Vector3(q[0], 0.035 + float(q[1]) * 0.95, 0.24)))
		k.lathe("brz", PackedVector2Array([Vector2(q[1], -0.025), Vector2(float(q[1]) + 0.022, -0.025), Vector2(float(q[1]) + 0.022, 0.025), Vector2(q[1], 0.025)]), 24)
		k.lathe("alab", PackedVector2Array([Vector2(q[1], 0.0), Vector2(float(q[1]) * 0.6, 0.020), Vector2(0.0, 0.028)]), 24)
		k.pop()
	for j in 5:
		if j != 3:      # (one is in use)
			k.push(Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(-1.2 + 0.6 * j, 1.36, 0.16)))
			Parts.face(k, "mask", 0.125, 0.13, 14, 20)
			k.pop()
	for j in 6:      # and damask, folded
		var x := -1.45 + 0.52 * j + (0.06 if j > 2 else 0.0)
		k.bx("dam" if j % 2 == 0 else "blkc", x - 0.19, 1.735, 0.08, x + 0.19, 1.735 + 0.12 + 0.05 * (j % 3), 0.40, 0.02, "b")
	k.pop()
	var host: Node = z.get("host")
	z.call("use", at * Vector3(0, 1.3, 0.4), "Look at the next one", func(_c: Dictionary) -> bool:
		host.call("toast", "It has been dressed already", "A robe and a crown, damask on board, cut out by somebody with a fine saw. There is no face on it. The faces are on the shelf, and one of them is out. Every schoolbook says that the Elder on the stone has sat there for six hundred years. It does not say that it is the same one. We are careful about that, in schoolbooks.", 9.0)
		return true, {"sub": "It sits where it cannot be seen from the hall", "reach": 2.4})


static func _overshoe(k: Kit) -> String:
	if k.has_part("overshoe"):
		return "overshoe"
	var p := k.part("overshoe", 14.0)
	var el := func(a: float, b: float, c: float) -> PackedVector2Array:
		var o := PackedVector2Array()
		for i in 12:
			o.append(Vector2(cos(TAU * i / 12.0) * a, sin(TAU * i / 12.0) * b + c))
		return o
	p.taper("blkc", el.call(0.050, 0.145, 0.0), 0.0, el.call(0.044, 0.120, -0.015), 0.055, {"top": true})
	p.taper("blkc", el.call(0.038, 0.070, -0.055), 0.055, el.call(0.034, 0.055, -0.065), 0.095, {"top": true})
	return "overshoe"


## one writes a petition at a stand (each keeps one kind of form), gives it up at the screen, and is heard; what comes of it is found a
## long way from here (sn_z_register, sn_z_quiet)
static func _uses(z: Node3D, nod: Callable) -> void:
	var host: Node = z.get("host")
	for i in 10:
		var s := -1.0 if i < 5 else 1.0
		var f: Array = FORMS[i]
		z.call("use", Vector3(s * 10.0, 1.1, pier_z(i % 5)), "Fill in a petition", func(_c: Dictionary) -> bool:
			host.call("set_flag", "petition", i)
			host.call("sound", "cloth", (z as Node3D).transform * Vector3(s * 10.0, 1.1, pier_z(i % 5)), 0.6)
			host.call("toast", "\"%s\"" % f[0], "%s I was told to ask nothing here. I wrote one line, and blotted it." % f[1], 9.0)
			return true, {"sub": "Printed at the top: \"%s\"" % f[0], "reach": 2.2, "until": func() -> bool: return host.call("has", "tally")})
	z.call("use", Vector3(-1.0, DAIS + 1.0, -54.3), "Give it up", func(_c: Dictionary) -> bool:
		if host.call("has", "tally"):
			host.call("toast", "My number is %s" % TALLY, "They are hearing 118.", 6.0)
		elif host.call("flag", "petition") == null:
			host.call("toast", "Three brass trays", "The one on the left is for petitions. The other two are there so that it should not look as if there were only one. I have none to give. There are forms at the piers.", 7.0)
		else:
			host.call("set_flag", "tally", true)
			host.call("give", "number")
			nod.call()
			host.call("sound", "chime", (z as Node3D).transform * Vector3(0, DAIS + 9.0, Z1), 1.6)
			host.call("bow")
			host.call("toast", "“HEARD.”", "The giant bowed his head, and the whole hall with him. Something dropped into the tray: a brass tally, still warm. %s. I know that word. It is not an answer, it is a receipt. I have defended it before two commissions. I felt it in my knees all the same." % TALLY, 11.0)
		return true, {"sub": "Kneeling is customary", "reach": 2.6})
	# and the one the visitor has carried for twenty-five years (sn_goods_text.gd): one of the three places where it can be left
	z.call("use", Vector3(0.0, DAIS + 1.0, -54.3), "Lay my own in the middle one", func(_c: Dictionary) -> bool:
		host.call("leave", "petition", z, Vector3(0.02, DAIS + 1.03, -54.60), 0.12, "It has been heard")
		nod.call()
		host.call("sound", "chime", (z as Node3D).transform * Vector3(0, DAIS + 9.0, Z1), 1.6)
		host.call("bow")
		host.call("toast", "“HEARD.”", "It had been already, upstairs. I only thought that somebody ought to say so." if host.call("has", "sister") else "It took as long as it takes to set down a cup. Whoever sits there did not look up: I know, because I am the one who ruled that they need not. Nothing fell into the tray, since there is nothing behind this one. I had waited twenty-five years for that word. I stood there a while longer, in case there was more.", 12.0)
		return true, {"sub": "This tray is not for anything", "reach": 2.6, "until": func() -> bool: return not host.call("carries", "petition")})
	# whoever walks between the lamp and the stone is on it too: and is heard to be
	var once := [false]
	z.call("tick", func(_dt: float) -> void:
		if once[0]:
			return
		var v: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		if absf(v.y - DAIS) < 1.0 and v.z > ARC.z + 0.9 and v.z < Z1 - 1.9 and absf(v.x) < 0.6 + 0.8 * (v.z - ARC.z):
			once[0] = true
			host.call("toast", "There are two of them now", "In the hall a second giant has stood up beside the first, and it is I. On the other side of the stone, all at once, nobody was talking. Nobody will ever file a report of it, since there is no box for it. I find that I stood quite straight.", 12.0)
			var sim: Node = host.get("sim")
			if sim != null and sim.has_method("hush"):
				sim.call("hush", 3.0))
	z.call("use", ARC + Vector3(0, 0.75, 0.42), "Nod its head for it", func(_c: Dictionary) -> bool:
		nod.call()
		host.call("sound", "chime", (z as Node3D).transform * Vector3(0, DAIS + 6.0, Z1), 1.0)
		host.call("toast", "It weighs nothing", "A cut-out, damask on board, no thicker than my hand, and it goes forward at a touch. On the other side of the stone a hundred people have just been given an answer. The temptation is to do it again.", 9.0)
		return true, {"sub": "The giant is a metre and thirty high, and flat", "reach": 2.3})


static func _stands(k: Kit, z: Node3D) -> void:
	for s: float in [-1.0, 1.0]:
		for i in 5:
			var zp := pier_z(i)
			# a petition stand at each pier: a sloped desk of black stone and brass, a lamp, the mouth of the tube
			k.push(k.at(Vector3(s * 10.3, 0, zp), -s * PI * 0.5))
			k.prism("blk", Kit.cruci(0.42, 0.26, 2, 0.05), 0.0, 0.12)
			k.prism("ash", Kit.cruci(0.30, 0.17, 2, 0.05), 0.12, 0.92, {"top": false})
			k.taper("brz", Kit.cruci(0.34, 0.2, 2, 0.05), 0.92, Kit.cruci(0.60, 0.34, 2, 0.05), 1.02, {"bot": true})
			k.face("brz", PackedVector3Array([Vector3(-0.56, 1.02, 0.32), Vector3(0.56, 1.02, 0.32), Vector3(0.56, 1.22, -0.30), Vector3(-0.56, 1.22, -0.30)]), Vector3(0, 0.95, 0.3))
			k.bx("brz", -0.56, 1.0, -0.32, 0.56, 1.22, -0.28, 0.01, "b")
			for e: float in [-0.56, 0.56]:      # (its cheeks: from the side one looked in under the slope)
				k.face("brz", PackedVector3Array([Vector3(e, 1.0, 0.32), Vector3(e, 1.02, 0.32), Vector3(e, 1.22, -0.30), Vector3(e, 1.0, -0.30)]), Vector3(signf(e), 0, 0))
			k.panel("page.f", Vector3(-0.2, 1.045, 0.27), Vector3(0.16, 1.045, 0.27), Vector3(0.16, 1.20, -0.2), Vector3(-0.2, 1.20, -0.2), Vector3(0, 0.95, 0.3))      # (a form, begun)
			k.pop()
			k.put(Parts.desk_lamp(k).replace("desk_lamp", "desk_lamp"), k.at(Vector3(s * 10.62, 1.22, zp - 0.32), -s * PI * 0.5))
			k.sol_cyl(Vector3(s * 10.3, 0, zp), 0.5, 1.3)
			# what was begun and thought better of
			Parts.slips(k, Vector3(s * 10.0, 0.0, zp), [7, 4, 9, 5, 6][(i * 2 + int(s > 0.0)) % 5], 1.35, i * 2 + int(s > 0.0), func(v: Vector3) -> bool: return absf(v.x) < 10.05 or absf(v.z - zp) > 0.62)
	# (in the house's own stones and metals, clean ones: a leafed or a patined scan on a figure sparkles like foil from across the nave)
	var who := [["pray_bronze", "brzb"], ["orans_gold", "hd.b"], ["tablet_titanium", "cel"], ["cross_stone", "hd.w"], ["orans_gold", "verd"]]
	for s: float in [-1.0, 1.0]:
		for i in 5:
			var st: Array = who[(i + (2 if s > 0 else 0)) % 5]
			z.call("figure", "res://data/statues/eternian/et_statue_%s.glb" % st[0], Vector3(s * (AX + 0.75), 1.0, pier_z(i) - 5.0), -s * PI * 0.5, 4.3, {"body": st[1], "foot": "blk"})


static func _light(z: Node3D) -> void:
	var amber := Color(1.0, 0.72, 0.44)
	var lamp := Color(1.0, 0.82, 0.60)
	# the screen: a panel of light as large as itself
	z.call("area", Vector3(0, DAIS + 1.3 + 8.0, Z1 + 0.6), Vector3(0, 0, 1), 16.0, 15.0, amber, 0.34, 62.0, {"shadow": true, "size": 1.0, "fog": 2.0, "spec": 0.0, "name": "Stone"})
	# the day at one's back, through the portal
	z.call("area", Vector3(0, 5.0, Z0 + 0.2), Vector3(0, -0.12, -1), 4.6, 9.5, Color(0.62, 0.78, 1.0), 0.8, 26.0, {"shadow": true, "fog": 1.0, "spec": 0.0})
	for s: float in [-1.0, 1.0]:
		for i in 5:
			var zc := pier_z(i) - 5.0
			(z.get("k") as Kit).put(Parts.pendant(z.get("k"), 2.6, 0.34), Transform3D(Basis.IDENTITY, Vector3(s * 18.4, 10.4, zc)))
			# (the aisles are paler than the nave, or their stone reads as wood; a white figure takes a third less than a dark one)
			z.call("omni", Vector3(s * 18.4, 7.5, zc), Color(1.0, 0.89, 0.72), 0.72, 9.5, {"att": 1.4, "fog": 0.6, "far": 60.0, "gi": 1.4})
			z.call("spot", Vector3(s * 19.6, 8.4, zc), Vector3(s * 23.6, 3.4, zc), Color(1.0, 0.92, 0.80), 1.5 if i != 3 else 0.75, 9.0, 30.0, {"far": 60.0, "fog": 0.0, "nogi": true})
	# over the bench its own lamp, whiter than any of the others
	(z.get("k") as Kit).put(Parts.tin(z.get("k"), 2.35, 0.24, "g.lamp"), Transform3D(Basis.IDENTITY, Vector3(BENCH.x + 0.1, 5.0, BENCH.z - 0.62)))
	z.call("spot", Vector3(BENCH.x + 0.1, 2.72, BENCH.z - 0.62), Vector3(BENCH.x + 0.05, 0.9, BENCH.z - 0.40), Color(1.0, 0.89, 0.72), 3.4, 4.2, 62.0, {"shadow": true, "fog": 0.3, "size": 0.03, "att": 1.0, "edge": 0.5, "far": 40.0, "spec": 0.2, "name": "BenchLamp"})
	z.call("omni", Vector3(BENCH.x + 0.1, 2.35, BENCH.z - 0.95), Color(1.0, 0.87, 0.68), 0.35, 3.4, {"far": 40.0, "fog": 0.1, "spec": 0.0, "shadow": false})
	# the lobbies: a wall lamp and a table lamp each, small and warm after the hall
	for s: float in [-1.0, 1.0]:
		z.call("omni", Vector3(s * 20.3, 2.7, -65.3), lamp, 0.55, 6.5, {"far": 40.0, "fog": 0.5, "shadow": true, "cube": true})
		# (a cloth shade lets its lamp out all round; a tin one only from under its rim, or it is the shade's own shadow that fills the floor)
		z.call("omni", Vector3(s * 20.2, 3.78 if s > 0.0 else 3.40, -62.2), Color(1.0, 0.84, 0.60), 1.5 if s > 0.0 else 2.3, 8.5, {"far": 70.0, "fog": 0.4, "shadow": true, "cube": true, "att": 0.9, "spec": 0.12})
		z.call("spot", Vector3(s * 20.2, 4.32, -62.2), Vector3(s * 17.55, 0.0, -56.6), Color(1.0, 0.80, 0.52), 27.0, 17.0, 24.0, {"far": 110.0, "fog": 1.2, "shadow": true, "size": 0.05, "att": 0.9, "edge": 0.4, "spec": 0.35, "nogi": true, "name": "WayOn"})
		# ... and what the whole of the lit doorway throws out before it (no gloss: it is a hole and not a lamp)
		z.call("area", Vector3(s * 18.7, 2.3, Z1 - 0.55), Vector3(0, -0.34, 1), 2.2, 4.0, Color(1.0, 0.76, 0.46), 1.5, 15.0, {"shadow": false, "far": 110.0, "fog": 0.8, "spec": 0.0, "att": 1.0, "name": "DoorLight"})
		z.call("omni", Vector3(s * 18.7, 2.3, ZB + 0.9), Color(1.0, 0.72, 0.42), 0.9, 6.0, {"far": 70.0, "fog": 0.4, "spec": 0.0, "shadow": false, "name": "WayStone"})
	z.call("omni", Vector3(20.66, 1.35, -62.95), Color(0.80, 1.0, 0.80), 0.30, 2.6, {"far": 40.0, "fog": 0.2})      # (the porters' table lamp)
	# what the one who dresses it sees by: a lamp drawn down low over the next one
	(z.get("k") as Kit).put(Parts.tin(z.get("k"), 3.72, 0.27, "g.lamp"), Transform3D(Basis.IDENTITY, Vector3(-9.5, DAIS + 6.6, -61.3)))
	z.call("omni", Vector3(-9.5, DAIS + 2.62, -61.3), Color(1.0, 0.84, 0.60), 2.0, 7.5, {"far": 40.0, "fog": 0.5, "shadow": true, "cube": true, "att": 0.9, "spec": 0.0})
	for s: float in [-1.0, 1.0]:
		z.call("omni", Vector3(s * 10.0, 13.0, -9.0), Color(0.62, 0.78, 1.0), 0.4, 14.0, {"nogi": true, "fog": 0.0})
	# behind the screen: one lamp, and the shadow it throws. (Its light goes out level as well as up: whoever walks between it and the stone
	# is there too, and the nearer the lamp the larger)
	z.call("spot", ARC, ARC + Vector3(0, 0.643, 0.766), Color(1.0, 0.82, 0.56), 10.0, 23.0, 75.0, {"shadow": true, "fog": 1.4, "size": 0.012, "name": "ArcLamp", "att": 0.5, "edge": 0.25, "spec": 0.0, "blur": 0.6})
	# ... and what eighteen metres of lit stone give back to the room: on the boards, on the wall behind, on a porcelain face
	z.call("area", Vector3(0, DAIS + 7.4, Z1 - 1.9), Vector3(0, -0.16, -1), 15.0, 12.0, Color(1.0, 0.72, 0.42), 0.26, 13.0, {"shadow": false, "fog": 0.4, "spec": 0.05, "name": "Bounce"})
	# ... what comes out of the back of its dish climbs the wall behind
	z.call("spot", Vector3(0, DAIS + 1.35, -65.35), Vector3(0, DAIS + 13.0, -66.25), Color(1.0, 0.80, 0.54), 1.7, 17.0, 27.0, {"shadow": false, "fog": 0.5, "att": 0.5, "edge": 0.8, "spec": 0.0, "name": "Leak"})
	# ... and what the answers are read by: a hand's breadth of lamp over the stand
	z.call("omni", Vector3(STAND.x, DAIS + 1.60, STAND.y), Color(1.0, 0.86, 0.66), 0.45, 3.4, {"att": 1.3, "fog": 0.3, "shadow": true, "cube": true, "spec": 0.0, "name": "ReadingLamp"})
	# (every bare lamp in here has the polished stone in front of it, eighteen metres square, to show it as a white egg: none has a gloss)
	z.call("omni", Vector3(0, DAIS + 13.0, -62.6), Color(1.0, 0.72, 0.42), 0.8, 14.0, {"att": 1.0, "fog": 0.3, "spec": 0.0, "stands": "the lit stone, seen from behind it"})
	for s: float in [-1.0, 1.0]:
		z.call("omni", Vector3(s * 9.6, DAIS + 2.4, -63.4), lamp, 0.55, 6.0, {"att": 1.3, "fog": 0.4, "spec": 0.0})
	z.call("bounce", Vector3(0, 12.4, -31.5), Vector3(48.5, 27.0, 56.0), {"interior": true, "energy": 0.8, "prop": 0.45})
	z.call("probe", Vector3(0, 9.0, -31.4), Vector3(25.6, 25.0, 54.0), {"off": Vector3(0, -6.0, 6.0)})
	z.call("dust", Vector3(0, 6.0, -32.0), Vector3(22, 12, 50), 420, Color(1.0, 0.75, 0.45), 0.02)
