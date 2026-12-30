extends RefCounted
## XII. THE NINE ABBOTS (PLAN.md, section 4; S8, White: the White Lily mocked). Its one image: a white room without a shadow in it, and in it nine identical black
## figures who all look at the middle of the floor, where one stands. Its one light: paper, all round and overhead. Drawn in ink on white: every edge that
## counts has a black hairline. One comes up into it out of the dark, through the floor.
## Axes: the tower's; +z is south. One arrives going south.
##   T11: whoever lowers his eyes to nine Abbots in the middle of the floor finds that the middle of the floor turns
##   eight of them have dust on their shoulders; behind the ninth the paper is a door; and none of them is the Abbot, who is sweeping

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Abbot := preload("res://black_ninth/bn_abbot.gd")
const Way := preload("res://black_ninth/bn_wallway.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const KEYS := ["p.white", "flame", "water", "c.white", "clear", "g.white"]

const R := 7.7
const H := 4.9
const DISC := Vector2(0.0, 1.4)
const DR := 2.4
const WELL := [-0.9, -7.5, 0.9, -2.9]        # the stair one comes up by: x0, z0, x1, z1
const PW := 3.0                              # a paper panel at its foot; its jambs lean in, one in ten, as they do in every window of this country
const PH := 3.24
const LEAN := 0.10
const BORDER := 0.26                         # the pierced white round the paper
const UNDER := 4.30                          # the undersides of the beams, and between them the paper
const SKY := 4.82
const GIRDERS := [-2.2, 5.0]                 # (x, z of the four columns: two over the veil's, two on its southern beam)
const COLS := [[-4.25, -2.2], [4.25, -2.2], [-2.1, 5.0], [2.1, 5.0]]
## the nine: x, z, which way he looks (half turns); the first is the one without dust
const SEATS := [[-5.85, -4.8, 0.5], [-5.85, -0.9, 0.5], [-5.85, 3.0, 0.5], [-4.2, 5.85, 1.0], [0.0, 5.85, 1.0], [4.2, 5.85, 1.0], [5.85, 3.0, -0.5], [5.85, -0.9, -0.5], [5.85, -4.8, -0.5]]
const BIG := 1.30                            # a man, and nearly a third
const FOOT := 0.40                           # where he sits
const RISE := 5.5 / 33.0                     # the stair behind the ninth: sixteen steps, a landing, seventeen
const RUN := 0.262
const F0 := -3.998                           # its foot, and where the second flight begins (z)
const F1 := F0 + RUN * 16.0 + 0.70
const MIDDLE := RISE * 16.0                  # the landing: as high as the carving in the white room's wall

const NOTES := [
	{"kind": "look", "id": "nine", "name": "Nine of them", "say": "Look at them", "sub": "They were looking first", "p": Vector3(0.0, 1.2, -2.5), "toward": Vector3(0, 1.3, 5.8), "reach": 2.4, "view": true, "box": [-0.9, 0.0, 5.1, 0.9, 2.2, 6.6],
		"text": "*No. 8, in nine parts.* Nine coats, nine turbans, nine faces from one mould. Inside each: two laths, an onion sack, and a cord that goes down through the seat.\n\nVisitors bow to all of them, to be on the safe side."},
	{"kind": "look", "id": "dust", "name": "Dust", "say": "Look at its shoulder", "sub": "Eight of them have it", "at": [Vector3(5.35, 1.44, -0.56), Vector3(3.86, 1.44, 5.35), Vector3(-5.35, 1.44, 2.66)], "reach": 1.7, "each": [[5.72, 1.32, -0.69, 5.98, 1.56, -0.43], [3.73, 1.32, 5.72, 3.99, 1.56, 5.98], [-5.98, 1.32, 2.53, -5.72, 1.56, 2.79]],
		"text": "They are dusted on the last day of the month. The ninth of them is never dusty.\n\nI write it in the book every month, and nobody has asked me about it yet."},
	{"kind": "look", "id": "clean", "name": "No dust", "say": "Look at its shoulder", "sub": "", "p": Vector3(-5.35, 1.44, -5.14), "reach": 1.7, "box": [-5.98, 1.32, -5.27, -5.72, 1.56, -5.01],
		"text": "Clean. The floor behind it is clean too. Beside it a broom hangs on a peg, and it is worn on the left."},
	{"kind": "look", "id": "ring", "name": "A line in the floor", "say": "Look at the floor", "sub": "As fine as a hair, and quite round", "p": Vector3(1.9, 0.6, -1.25), "toward": Vector3(1.4, 0.0, -0.5), "reach": 1.7, "box": [0.4, -0.01, -1.1, 2.2, 0.03, 0.2],
		"text": "One sees it better from the floor below.\n\n*It is only for those who lower their eyes, he says. The others have never complained.*"},
	{"kind": "look", "id": "jars", "name": "Forty jars", "say": "Look at the jars", "sub": "The White Lily's own", "p": Vector3(4.6, 1.1, -6.9), "reach": 2.2, "box": [3.0, 0.82, -7.65, 6.2, 1.25, -7.05],
		"text": "*Nos. 611 to 650.* Taken with the Lily's cart on the Theodiga road. Forty names on them, for what is wrong with people.\n\nIt is chalk in all of them. It was chalk when they came."},
	{"kind": "look", "id": "wheel", "name": "A wheel with nothing on it", "say": "Look at the wheel", "sub": "White on white", "p": Vector3(0.0, 1.6, 4.6), "toward": Vector3(0, 2.42, -7.6), "reach": 2.2, "view": true, "box": [-1.27, 1.15, -7.7, 1.27, 3.7, -7.5],
		"text": "Eight spokes, and one can see that nothing has been left out by mistake.\n\n*Eight lights make white and eight dyes make black. He has been in both rooms, and says that one can be blind in either.*"},
	{"kind": "look", "id": "cords", "name": "Nine cords", "say": "Look at the cords", "sub": "Each with a wooden handle, worn", "p": Vector3(-8.9, 2.0, -5.2), "reach": 1.7, "box": [-9.4, 1.62, -5.42, -8.35, 2.62, -5.05],
		"text": "Eight are worn by one hand and the ninth is not worn at all.\n\nThe undyed fight over who may do the heads. One must not laugh, because it comes up through the seats."},
	{"kind": "look", "id": "crust", "name": "A crust", "say": "Look under the glass", "sub": "There was a loaf round it once", "p": Vector3(-8.45, MIDDLE + 1.20, 0.06), "reach": 1.6, "box": [-8.31, MIDDLE + 1.11, -0.03, -8.105, MIDDLE + 1.35, 0.19],
		"text": "It has no number. I asked for one, and he said that it had not been taken from anybody.\n\n*Somebody had asked the nine of them which one had not eaten, and had not waited for an answer. It lay on the lap of the ninth.*"},
]
const HINTS := {
	"Bow to him": {"sub": "It is the least one can do", "name": "An Abbot"},
	"Wash your hands": {"sub": "There is a towel, very white", "name": "A basin"},
	"Pull a cord": {"sub": "It goes through the wall", "name": "Nine cords"},
}
const LIES := [
	["cure", 3.550, 0.850, -7.220, 0.0, "The label says *Regret*", 1],
	["bane", 5.750, 0.850, -7.240, 0.0, "The label says *Appetite*", 1],
	["unworn", -8.350, 0.004, -4.200, 25.0, "Swept into the corner with the dust", 1],
	["quill", 2.150, 0.000, -1.600, 35.0, "This floor is swept nine times a day", 1],      # (beside the disc, not on it: what turns is not a floor)
]


static func materials(m: Object) -> void:
	BnMats.variant(m, "p.white", "p.panel", {"energy": 1.02, "glow": Vector3(1.0, 0.965, 0.905), "spot": Vector3(0.5, 0.52, 0.66), "low": 0.62, "lattice": 0.0, "ribs": 0.0, "flick": 0.0, "tile": 0.25, "skin": Vector3(0.80, 0.77, 0.71)})
	BnMats.variant(m, "p.white", "p.sky", {"energy": 0.92, "glow": Vector3(0.96, 0.975, 1.0), "spot": Vector3(0.5, 0.5, 0.74), "low": 0.66, "lattice": 0.0, "ribs": 0.0, "flick": 0.0, "tile": 0.25, "skin": Vector3(0.78, 0.79, 0.80)})
	BnMats.variant(m, "water", "water.ink", {"deep": Vector3(0.002, 0.002, 0.003), "ripple": 0.006, "flow": 0.0, "rough": 0.02})
	BnMats.variant(m, "p.panel", "p.panel.dim", {"energy": 0.74, "glow": Vector3(1.0, 0.95, 0.87)})
	BnMats.variant(m, "p.panel", "p.moon", {"energy": 1.15, "spot": Vector3(0.5, 0.5, 0.60), "low": 0.55})
	BnMats.variant(m, "f.white", "f.ink", {"joint": 0.0042, "joint_col": Vector3(0.020, 0.020, 0.024), "vary": 0.03, "sat": 0.10, "calm": 0.8})
	# white, all of it, and an edge of ink: twigs, felt
	BnMats.variant(m, "n.ends", "n.endsw", {"dye": Vector3(0.60, 0.59, 0.56), "pitch": 0.021, "bundle": 0.086, "seam": 0.90, "vary": 0.09})      # (thicker twigs in thinner bundles, and one hardly to be told from the next: undyed, in this light, the common ones read as a wall of field stones)
	BnMats.variant(m, "tab.black", "tab.felt8", {"tint": Vector3(0.60, 0.59, 0.56), "edge": Vector3(0.018, 0.018, 0.022), "edge_w": 0.010})
	BnMats.variant(m, "tab.black", "tab.felt8b", {"tint": Vector3(0.50, 0.49, 0.465), "edge": Vector3(0.018, 0.018, 0.022), "edge_w": 0.010})
	BnMats.variant(m, "col.black", "col.felt8", {"tint": Vector3(0.60, 0.59, 0.56), "edge": Vector3(0.018, 0.018, 0.022)})
	# behind the paper: boards a hand wide, and dull ones (what shines there showed the white room, and only as far as the eye's ray goes)
	BnMats.variant(m, "n.tar", "n.tar8", {"tile": 0.74, "nscale": 0.65, "loose": true, "spec": 0.12, "rough_min": 0.78})
	BnMats.variant(m, "n.beam", "n.beam8", {"tile": 0.66, "nscale": 0.6, "loose": true, "spec": 0.12, "rough_min": 0.76})
	Abbot.materials(m)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	k.apart = [Kit.span(Vector3(-8.08, -60.0, -60.0), Vector3(7.88, 60.0, 60.0)), Kit.span(Vector3(7.88, -60.0, -60.0), Vector3(60.0, 60.0, 60.0)), Kit.span(Vector3(-60.0, -60.0, -60.0), Vector3(-8.08, 60.0, 60.0))]      # (the white room, the stair inside its wall, and the way behind)
	z.set_meta("start", [Vector3(0.0, 0.1, -2.1), 180.0])
	_floor(z, k)
	_walls(z, k)
	_ceiling(k)
	_columns(k)
	_nine(z, k)
	_disc(z, k)
	_lily(z, k)
	_behind(z, k)
	_light(z)


# ------------------------------------------------------------------ the white box
## one turned on the lathe, from the foot rail to the line under the hand rail (part)
static func _baluster(k: Kit, ninth: bool) -> String:
	var nm := "bal8n" if ninth else "bal8"
	if not k.has_part(nm):
		k.part(nm, 60.0).lathe("n.lac" if ninth else "n.white", PackedVector2Array([V(0.027, 0.0), V(0.027, 0.024), V(0.017, 0.032), V(0.021, 0.052), V(0.014, 0.078), V(0.027, 0.150), V(0.034, 0.225),
			V(0.030, 0.310), V(0.019, 0.440), V(0.013, 0.565), V(0.013, 0.596), V(0.023, 0.608), V(0.023, 0.622), V(0.013, 0.634), V(0.021, 0.684), V(0.018, 0.716)]), 12)
	return nm


static func _floor(z: Node3D, k: Kit) -> void:
	var well := rect(WELL[0], WELL[1], WELL[2], WELL[3])
	var disc := BnPlan.ngon(72, DR + 0.007, 0.0, DISC)
	for half: PackedVector2Array in [rect(-8.1, -8.1, 0.0, 8.1), rect(0.0, -8.1, 8.1, 8.1)]:
		for a: PackedVector2Array in Geometry2D.clip_polygons(half, well):
			for b: PackedVector2Array in Geometry2D.clip_polygons(a, disc):
				k.flat("f.ink", b, 0.0)
	k.sol_floor(rect(-8.1, -8.1, WELL[0], 8.1), 0.0, 0.5)
	k.sol_floor(rect(WELL[2], -8.1, 8.1, 8.1), 0.0, 0.5)
	k.sol_floor(rect(WELL[0], -8.1, WELL[2], WELL[1]), 0.0, 0.5)
	k.sol_floor(rect(WELL[0], WELL[3], WELL[2], 8.1), 0.0, 0.5)
	# what one sees of the floor's thickness on the way up
	k.quad("n.white", W(-0.9, -0.62, -7.5), W(0.9, -0.62, -7.5), W(0.9, 0, -7.5), W(-0.9, 0, -7.5), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.quad("n.white", W(s * 0.9, -0.62, -7.5), W(s * 0.9, -0.62, -2.9), W(s * 0.9, 0, -2.9), W(s * 0.9, 0, -7.5), W(-s, 0, 0))
	# round it a rail, white, with nothing on it to hold on to: turned balusters, nine to a bay, and the ninth of them in ink (pierced work before the dark of the stair was a row of
	# crosses, the one thing in the room that read as a sign)
	O.rail(k, V(-1.20, -2.60), V(-1.20, -7.60), 0.0, {"key": "n.white", "fill": "", "h": 1.0, "line": "n.lac", "bud": "n.white"})
	O.rail(k, V(1.20, -7.60), V(1.20, -2.60), 0.0, {"key": "n.white", "fill": "", "h": 1.0, "line": "n.lac", "bud": "n.white"})
	for s: float in [-1.0, 1.0]:
		for j in 27:
			k.put(_baluster(k, j % 9 == 8), k.at(W(s * 1.20, 0.165, -2.60 - 0.075 - 5.0 / 3.0 * float(j / 9) - (5.0 / 3.0 - 0.15) * (float(j % 9) + 0.5) / 9.0)))
	k.sol_box(-1.25, 0.0, -7.7, 1.25, 1.0, -7.5)
	# a hair of ink all round the room, a foot from the wall: the hand of whoever drew it
	k.band("n.lac", rect(-7.30, -7.30, 7.30, 7.30), rect(-7.288, -7.288, 7.288, 7.288), 0.004)


## a sheet of paper, its corners as drawn (x, y), against the clock: its shader knows where on the whole panel each of them is
static func _paper(k: Kit, key: String, pts: PackedVector2Array, zz := 0.0) -> void:
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var t := (k.xf.basis * Vector3.RIGHT).normalized()
	for q: Vector2 in pts:
		b.v.append(k.xf * W(q.x, q.y, zz))
		b.n.append(k.xf.basis * Vector3.BACK)
		b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		b.u.append(V((q.x + PW * 0.5) / PW, 1.0 - q.y / PH))
	for j in range(1, pts.size() - 1):
		b.i.append_array(PackedInt32Array([base, base + j + 1, base + j]))


## half as wide as a panel is at y
static func _hw(y: float) -> float:
	return PW * 0.5 - LEAN * y


## a board along a panel's leaning edge: from d0 to d1 outside it (less than nothing: inside), from y0 to y1, thick from z0 to z1; s: which side
static func _lean(p: Kit, key: String, s: float, d0: float, d1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	O.slab(p, key, PackedVector2Array([V(s * (_hw(y0) + d0), y0), V(s * (_hw(y0) + d1), y0), V(s * (_hw(y1) + d1), y1), V(s * (_hw(y1) + d0), y1)]), z0, z1)


## what is before the paper of a panel: a border of pierced white, nine panes, a frame a hand wide with ink on both its edges, and a hood. door: the middle panes of the two
## lower rows left out, and the border under them (part)
static func _battens(k: Kit, door: bool) -> String:
	var nm := "battens_door" if door else "battens"
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var top := PH - BORDER
		var foot := BORDER + 0.04
		var zj := 0.018
		for s: float in [-1.0, 1.0]:
			_lean(p, "n.white", s, 0.0, 0.16, 0.0, PH, -0.02, 0.058)
			_lean(p, "n.lac", s, 0.16, 0.183, 0.0, PH + 0.15, -0.02, 0.043)
			_lean(p, "n.lac", s, -0.011, 0.0, 0.0, PH, 0.0, 0.050)
			_lean(p, "n.white", s, -BORDER - 0.028, -BORDER, foot, top, 0.0, 0.036)
			p.face("n.white", PackedVector3Array([W(s * 1.565, 0.15, 0.014), W(s * 1.565, PH + 0.07, 0.014), W(s * (_hw(PH + 0.07) + 0.08), PH + 0.07, 0.014)]), Vector3.BACK)
			p.face("x.white", PackedVector3Array([W(s * _hw(0.0), 0.0, zj), W(s * (_hw(0.0) - BORDER), 0.0, zj), W(s * (_hw(PH) - BORDER), PH, zj), W(s * _hw(PH), PH, zj)]), Vector3.BACK)
			p.bx("n.white", s * 0.5 - 0.011, 0.0 if door else foot, 0.0, s * 0.5 + 0.011, top, 0.030, 0.0, "nb")
		var inner := func(y: float) -> float: return _hw(y) - BORDER
		for q: Array in [[0.0, foot, zj], [top, PH, zj]]:      # the border's foot and head
			var a: float = inner.call(q[0])
			var c: float = inner.call(q[1])
			if door and float(q[0]) == 0.0:
				for s: float in [-1.0, 1.0]:
					p.face("x.white", PackedVector3Array([W(s * 0.5, 0.0, zj), W(s * a, 0.0, zj), W(s * c, foot, zj), W(s * 0.5, foot, zj)]), Vector3.BACK)
			else:
				p.face("x.white", PackedVector3Array([W(-a, q[0], zj), W(a, q[0], zj), W(c, q[1], zj), W(-c, q[1], zj)]), Vector3.BACK)
		for q: Array in [[foot, 0.028, 0.036, true], [1.10, 0.022, 0.026, true], [2.20, 0.022, 0.026, false], [top - 0.028, 0.028, 0.036, false]]:
			var a: float = inner.call(q[0])
			for x: Array in ([[-a, -0.5], [0.5, a]] if door and bool(q[3]) else [[-a, a]]):
				p.bx("n.white", x[0], q[0], 0.0, x[1], float(q[0]) + float(q[1]), q[2], 0.0, "n")
		var hd := _hw(PH) + 0.21
		p.bx("n.lac", -_hw(PH), PH - 0.011, 0.0, _hw(PH), PH, 0.050, 0.0, "n")
		p.bx("n.white", -hd, PH, -0.02, hd, PH + 0.15, 0.068, 0.006, "n")
		p.bx("n.lac", -hd - 0.002, PH + 0.15, -0.02, hd + 0.002, PH + 0.164, 0.060, 0.0, "n")
		p.bx("n.white", -1.44, PH + 0.164, -0.02, 1.44, PH + 0.205, 0.13, 0.006, "n")
		p.bx("n.lac", -1.46, PH + 0.286, -0.02, 1.46, PH + 0.298, 0.215, 0.0, "n")
		p.bx("n.white", -1.47, PH + 0.298, -0.02, 1.47, PH + 0.340, 0.225, 0.006, "n")
	return nm


static func _walls(z: Node3D, k: Kit) -> void:
	var o := {"at": Vector2.ZERO}
	var op := func(s: float, open := false) -> Dictionary:
		return {"s": s, "w": PW + 0.1, "h": PH + 0.05, "deep": 0.36, "shut": not open}
	k.wall("n.white", V(-R, -R), V(-R, R), 0.38, 0.0, H, [op.call(2.9, true), op.call(6.8), op.call(10.7)], o)
	k.wall("n.white", V(R, -R), V(R, R), 0.38, 0.0, H, [op.call(2.9), op.call(6.8), op.call(10.7)], o)
	k.wall("n.white", V(-R, R), V(R, R), 0.38, 0.0, H, [op.call(3.5), op.call(7.7), op.call(11.9), {"s": 14.72, "w": 0.96, "h": 2.16, "deep": 0.38, "nosill": true}], o)
	k.wall("n.white", V(-R, -R), V(R, -R), 0.38, 0.0, H, [op.call(3.1), op.call(12.3)], o)
	var at: Array = []
	for j in 3:
		at.append([W(-R - 0.02, 0, -4.8 + 3.9 * j), PI * 0.5])
		at.append([W(R + 0.02, 0, -4.8 + 3.9 * j), -PI * 0.5])
		at.append([W(-4.2 + 4.2 * j, 0, R + 0.02), PI])
	at.append([W(-4.6, 0, -R - 0.02), 0.0])
	at.append([W(4.6, 0, -R - 0.02), 0.0])
	for j in at.size():
		k.push(k.at(at[j][0], at[j][1]))
		if j == 0:
			_paper(k, "p.panel", PackedVector2Array([V(-_hw(0.0), 0.0), V(-0.5, 0.0), V(-0.5, PH), V(-_hw(PH), PH)]))
			_paper(k, "p.panel", PackedVector2Array([V(0.5, 0.0), V(_hw(0.0), 0.0), V(_hw(PH), PH), V(0.5, PH)]))
			_paper(k, "p.panel", PackedVector2Array([V(-0.5, 2.2), V(0.5, 2.2), V(0.5, PH), V(-0.5, PH)]))
			k.sol_box(-1.6, 0.0, -0.36, -0.5, PH, 0.05)
			k.sol_box(0.5, 0.0, -0.36, 1.6, PH, 0.05)
			k.bx("n.white", -0.5, 2.2, -0.365, 0.5, 2.24, 0.0, 0.0, "s")
			for s: float in [-1.0, 1.0]:
				k.bx("n.white", minf(s * 0.5, s * 0.54), 0.0, -0.36, maxf(s * 0.5, s * 0.54), 2.24, 0.004, 0.0, "")
		else:
			_paper(k, "p.panel", PackedVector2Array([V(-_hw(0.0), 0.0), V(_hw(0.0), 0.0), V(_hw(PH), PH), V(-_hw(PH), PH)]))
		k.put(_battens(k, j == 0), Transform3D.IDENTITY)
		O.rafters(k, V(-1.41, 0.0), V(1.41, 0.0), V(0, 1), PH + 0.2455, 0.080, 0.155, "n.white", "n.white", "n.lac", 1.95)
		k.pop()
	# the paper that gives: the same lattice goes across it
	P.pivot(z, "Ninth", Transform3D(Basis(Vector3.UP, PI * 0.5), W(-R - 0.06, 0.0, -4.8)), 0.97, 2.19, func(q: Kit, side: int) -> void:
		if side == 0:
			q.push(Transform3D(Basis.IDENTITY, W(0, 0, -0.02)))
			_paper(q, "p.panel.dim", PackedVector2Array([V(-0.485, 0.0), V(0.485, 0.0), V(0.485, 2.19), V(-0.485, 2.19)]))
			q.pop()
			q.quad("x.white", W(-0.485, 0.0, 0.004), W(0.485, 0.0, 0.004), W(0.485, BORDER + 0.04, 0.004), W(-0.485, BORDER + 0.04, 0.004), Vector3.BACK)
			q.bx("n.white", -0.485, BORDER + 0.04, -0.02, 0.485, BORDER + 0.068, 0.018, 0.0, "n")
			q.bx("n.white", -0.485, 1.10, -0.02, 0.485, 1.122, 0.010, 0.0, "n")
		else:
			q.bx("n.tar", -0.485, 0.0, -0.03, 0.485, 2.19, 0.0, 0.0, "n")
			for y: float in [0.3, 1.1, 1.9]:
				q.bx("n.lac", -0.485, y - 0.05, 0.0, 0.485, y + 0.05, 0.03, 0.004, "n"), {"t": 0.06, "prompt": "Slide a hand along the paper", "back": "Push the paper", "name": "The paper behind the ninth", "sub": "There is no lamp behind this one's lower half", "hidden": true})
	Way.panel(z, k, 8, func(q: Kit, side: int) -> void:
		q.bx("n.white" if side == 0 else "n.tar", -0.47, 0.0, -0.02, 0.47, 2.088, 0.0, 0.0, "n"), {"prompt": "Push the wall", "deep": 1.06, "sub": "There is a hair's breadth of dark round it"})
	# and the house's stair up from there, inside the east wall, to the table at the top
	Way.build(z, k, 8, Callable(), {"dress": [["shoes", 0.75, -1.0]], "lamps": [0.9, 5.47, 10.6]})
	# under the ceiling the band this country has under every ceiling and every eave, twigs laid end on; here nobody has dyed them. On it lies the plate that takes the beams
	for j in 4:
		k.push(k.at(Vector3.ZERO, j * PI * 0.5))
		k.bx("n.lac", -R, 3.688, -R, R, 3.700, -R + 0.080, 0.0, "n")
		k.bx("n.white", -R, 3.700, -R, R, 3.770, -R + 0.095, 0.010, "n")
		k.quad("n.endsw", W(-R, 3.77, -R + 0.060), W(R, 3.77, -R + 0.060), W(R, 4.21, -R + 0.060), W(-R, 4.21, -R + 0.060), Vector3.BACK)
		for i in 27:      # the ends of the poles that hold it, in two rows, as on every eave; of nine one is black
			for y: float in [3.862, 4.118]:
				k.put(_pole(k, i % 9 == 4), k.at(W(-R + 0.31 + (2.0 * R - 0.62) * i / 26.0, y, -R + 0.058)))
		k.bx("n.lac", -R, 4.208, -R, R, 4.222, -R + 0.175, 0.0, "n")
		k.bx("n.white", -R, 4.222, -R, R, UNDER + 0.002, -R + 0.190, 0.010, "nt")
		k.pop()
	# the wheel with nothing on it: a round window of paper, and in it eight white spokes
	var hub := W(0, 2.42, -R + 0.02)
	k.push(k.at(hub))
	var disc := BnPlan.ngon(64, 1.12, 0.0)
	var mb: Variant = k.buf("p.moon")
	for j in 64:
		var base: int = mb.v.size()
		for v: Vector2 in [Vector2.ZERO, disc[j], disc[(j + 1) % 64]]:
			mb.v.append(k.xf * W(v.x, v.y, 0.0))
			mb.n.append(k.xf.basis * Vector3.BACK)
			mb.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			mb.u.append(V(0.5 + v.x / 2.24, 0.5 - v.y / 2.24))
		mb.i.append_array(PackedInt32Array([base, base + 1, base + 2] if disc[j].cross(disc[(j + 1) % 64]) < 0.0 else [base, base + 2, base + 1]))
	for q: Array in [["n.white", 1.10, 1.24, 0.075], ["n.lac", 1.24, 1.262, 0.050]]:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		k.lathe(q[0], PackedVector2Array([V(q[2], 0.0), V(q[2], float(q[3])), V(q[2], float(q[3])), V(q[1], float(q[3])), V(q[1], float(q[3])), V(q[1], 0.0)]), 64)
		k.pop()
	for j in 8:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.25 * j + PI * 0.125), Vector3.ZERO))
		k.bx("n.white", 0.13, -0.020, 0.0, 1.14, 0.020, 0.040, 0.004, "n")
		k.pop()
	k.lathe_z("n.white", W(0, 0, 0.0), 0.17, 0.10, 40)
	k.lathe_z("n.lac", W(0, 0, 0.0), 0.182, 0.045, 40)
	k.pop()


## the sawn end of a pole, a hand across, with its bark on (part): it looks to +z
static func _pole(k: Kit, black: bool) -> String:
	var nm := "pole8b" if black else "pole8"
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.lathe_z("n.lac", Vector3.ZERO, 0.052, 0.016, 18)
		p.lathe_z("n.tar8" if black else "n.white", Vector3.ZERO, 0.043, 0.024, 18)
	return nm


## Eight beams, three spans of them, on two girders; and between them paper with a pierced screen under it. Half a metre of wood carries the floor above, and one sees that it does
static func _ceiling(k: Kit) -> void:
	var g := 2.0 * R / 9.0
	var b := 0.17
	var c := 0.21
	var cut: Array = [-R]
	for zz: float in GIRDERS:
		cut.append_array([zz - c, zz + c])
		k.bx("n.white", -R, UNDER - 0.06, zz - c, R, SKY + 0.08, zz + c, 0.014, "ewt")
		for s: float in [-1.0, 1.0]:
			k.bx("n.lac", -R, UNDER - 0.030, zz + s * c - 0.004, R, UNDER - 0.016, zz + s * c + 0.004, 0.0, "ewt")
	cut.append(R)
	for i in 3:
		var z0: float = cut[i * 2]
		var z1: float = cut[i * 2 + 1]
		for j in 9:
			var x0 := -R + g * j + (b if j > 0 else 0.0)
			var x1 := -R + g * (j + 1) - (b if j < 8 else 0.0)
			k.panel("p.sky", W(x0, SKY, z0), W(x1, SKY, z0), W(x1, SKY, z1), W(x0, SKY, z1), Vector3.DOWN)
			k.quad("x.white", W(x0, SKY - 0.05, z0), W(x1, SKY - 0.05, z0), W(x1, SKY - 0.05, z1), W(x0, SKY - 0.05, z1), Vector3.DOWN)
			if j > 0:
				var x := -R + g * j
				k.bx("n.white", x - b, UNDER, z0, x + b, SKY + 0.08, z1, 0.014, "nst")
				for s: float in [-1.0, 1.0]:
					k.bx("n.lac", x + s * b - 0.004, UNDER + 0.030, z0, x + s * b + 0.004, UNDER + 0.044, z1, 0.0, "nst")


## and four columns under them, in the coats every column of the house has; here they are of white felt, and what is gilt elsewhere is ink
static func _columns(k: Kit) -> void:
	var col := O.column(k, UNDER - 0.06, 0.24, {"a": "tab.felt8", "b": "tab.felt8b", "collar": "col.felt8", "wood": "n.white", "gild": "n.lac", "line": "n.lac", "base": "n.white"})
	for q: Array in COLS:
		k.put(col, k.at(W(q[0], 0, q[1])))
		k.bx("n.lac", float(q[0]) - 0.384, 0.0, float(q[1]) - 0.384, float(q[0]) + 0.384, 0.014, float(q[1]) + 0.384, 0.0, "b")
		k.sol_cyl(W(q[0], 0, q[1]), 0.40, 4.2)


# ------------------------------------------------------------------ the nine
static func _nine(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var host: Node = z.get("host")
	if not k.has_part("white_seat"):
		var p := k.part("white_seat", 0.0)
		p.bx("n.lac", -0.625, 0.0, -0.565, 0.625, 0.035, 0.565, 0.0, "tb")
		p.bx("n.white", -0.66, 0.030, -0.60, 0.66, 0.30, 0.60, 0.012)
		p.bx("n.lac", -0.665, 0.30, -0.605, 0.665, 0.312, 0.605, 0.0, "")
		p.bx("n.white", -0.62, 0.312, -0.56, 0.62, 0.38, 0.56, 0.012, "b")
		p.push(Transform3D(Basis.IDENTITY, W(0, 0.38, 0)))
		P.cushion(p, 0.98, 0.13, "c.black", "n.lac")
		p.pop()
	var heads: Array = []
	for j in SEATS.size():
		var q: Array = SEATS[j]
		var yaw := PI * float(q[2]) + (0.09 * (P.h1(j, 7) - 0.5) if j > 0 else 0.0)      # (eight of them are taken away by the undyed to be dusted, and put back)
		var at := k.at(W(q[0], 0, q[1]), yaw)
		k.put("white_seat", at)
		var clean := j == 0
		k.put(Abbot.robes(k, ".w" if clean else ".wd"), at * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * BIG), W(0, FOOT, 0)))
		k.put(Abbot.bones(k), at * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * BIG), W(0, FOOT, 0)))
		k.push(at)
		k.sol_box(-0.62, 0.0, -0.58, 0.62, FOOT + 1.2, 0.58)
		k.pop()
		var h := Kit.new()
		h.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * BIG), Vector3.ZERO))
		h.put(Abbot.turban(h, ".w" if clean else ".wd"), Transform3D.IDENTITY)
		if not clean:
			h.put(Abbot.crest(h), Transform3D.IDENTITY)
		Abbot.mask_on(h, ".w" if clean else ".wd")
		h.pop()
		var xf := at * Transform3D(Basis.IDENTITY, W(0, FOOT, 0) + Abbot.NECK * BIG)
		var node: Node3D = z.call("mover", "Head%d" % j, h, xf)
		heads.append({"node": node, "xf": xf, "yaw": yaw, "a": 0.0, "go": false})
		var say: String = "He does not return it. There is no dust on him." if clean else ["He does not return it. A little dust comes off his shoulder.", "He looks a hand's breadth over one's head, as they all do.", "Somewhere under the floor somebody is trying not to laugh."][j % 3]
		z.call("use", at * W(0, 1.45, 0.62), "Bow to him", func(_c: Dictionary) -> bool:
			host.call("bow")
			host.call("toast", "One of nine", say, 4.5)
			return true, {"kind": "use", "reach": 2.8 if j == 4 else 2.3, "id": "abbot%d" % j, "name": "An Abbot", "box": P.boxed(at, AABB(W(-0.62, 0.0, -0.58), W(1.24, 2.0, 1.16)))})
	z.set_meta("heads", heads)
	# they look at whoever is there; but nobody has ever seen one of them move
	z.call("tick", func(dt: float) -> void:
		var cam: Camera3D = host.get("cam")
		if cam == null:
			return
		var inv := z.global_transform.affine_inverse()
		var eye := inv * cam.global_position
		var fwd := -(inv.basis * cam.global_transform.basis.z)
		var all: float = z.get_meta("pulled", 0.0)
		if all > 0.0:
			z.set_meta("pulled", all - dt)
		for j in range(1, heads.size()):
			var q: Dictionary = heads[j]
			var o := (q["xf"] as Transform3D).origin
			var d := o - eye
			if all <= 0.0 and d.length() > 0.3 and fwd.dot(d.normalized()) > 0.42:
				q["go"] = false
				continue
			var want := clampf(wrapf(atan2(-d.x, -d.z) - float(q["yaw"]), -PI, PI), -1.15, 1.15)
			if all > 0.0:      # (somebody is at the cords: they all say no)
				want = 0.5 * sin(all * 5.0)
			var a: float = q["a"]
			if absf(want - a) < 0.015:
				q["go"] = false
				continue
			if not bool(q["go"]):
				q["go"] = true
				host.call("sound", "cloth", (z as Node3D).global_transform * o, 0.22)
			q["a"] = move_toward(a, want, dt * 2.6)
			(q["node"] as Node3D).transform = (q["xf"] as Transform3D) * Transform3D(Basis(Vector3.UP, float(q["a"])), Vector3.ZERO))


# ------------------------------------------------------------------ T11: the middle of the floor
static func _disc(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var q := Kit.new()
	q.flat("f.ink", BnPlan.ngon(72, DR - 0.005, 0.0), 0.0, true, DISC)
	q.lathe("n.white", PackedVector2Array([V(DR - 0.05, -0.30), V(DR - 0.005, -0.26), V(DR - 0.005, 0.0)]), 72)
	q.flat("n.lac", BnPlan.ngon(72, DR - 0.05, 0.0), -0.30, false)
	q.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, -0.36, 0)))
	O.wheel(q, DR * 0.86, {"thick": 0.03, "beads": false})
	q.pop()
	var home := Transform3D(Basis.IDENTITY, W(DISC.x, 0.0, DISC.y))
	var n: Node3D = z.call("mover", "Disc", q, home)
	z.set_meta("lines", {"ring": func() -> Array: return [Things.piece_of(n, AABB(W(-DR, -0.01, -DR), W(DR * 2.0, 0.02, DR * 2.0)))]})
	var st := {"t": 0.0}
	var turn := func() -> void:
		if float(st["t"]) > 0.0 or not (host.get("haul_now") as Dictionary).is_empty():
			return
		st["t"] = 8.0
		var p: Vector3 = z.transform.affine_inverse() * (host.get("walker") as Node3D).global_position
		host.call("sound", "slab", z.transform * home.origin, 1.0)
		if not (host.get("zones") as Dictionary).has("s7"):
			return
		host.call("haul_in", z.get("id"), [p, W(DISC.x, -1.3, DISC.y), W(0.15, -4.4, DISC.y + 0.5), W(0, -6.7, DISC.y + 0.9), W(0, -7.42, DISC.y + 1.1)], 1.55, {"fall": true, "look": W(0, -6.0, -3.2), "then": func() -> void:
			host.call("set_flag", "fell.floor")
			host.call("toast", "Three voices", "“He bowed,” says the one on the left.\n\n“They do,” says the one in the middle, and nobody looks up. The cushions here are very good, and there are a great many of them.", 9.0)})
	z.call("tick", func(dt: float) -> void:
		var t: float = st["t"]
		if t > 0.0:
			st["t"] = maxf(0.0, t - dt)
			var a := PI * smoothstep(8.0, 7.0, t) + PI * smoothstep(2.0, 0.6, t)
			n.transform = home * Transform3D(Basis(Vector3.RIGHT, a), W(0, -0.15, 0)) * Transform3D(Basis.IDENTITY, W(0, 0.15, 0))
			return
		if not bool(host.get("walk_mode")) or bool(host.call("paid", "white")) or not bool(host.call("bowed")):
			return
		var p: Vector3 = z.transform.affine_inverse() * (host.get("walker") as Node3D).global_position
		if V(p.x, p.z).distance_to(DISC) < DR - 0.25 and absf(p.y) < 0.6:
			turn.call())
	z.set_meta("turn", turn)
	z.set_meta("spin", func() -> bool:      # (the floor by itself, for whoever has the handle)
		if float(st["t"]) > 0.0:
			return false
		st["t"] = 8.0
		host.call("sound", "slab", z.transform * home.origin, 0.8)
		return true)
	P.hook(z, k, W(1.72, 1.12, -R + 0.01), 0.0, "white", "The last but one. Under the floor a pin goes home. The floor is a floor.")


# ------------------------------------------------------------------ what was the White Lily's
static func _lily(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	# a white counter with forty jars
	k.sb("n.white", 2.9, 0.0, -R, 6.3, 0.80, -R + 0.62, 0.012, "nb")
	k.bx("n.lac", 2.87, 0.80, -R, 6.33, 0.812, -R + 0.65, 0.0, "n")
	k.bx("n.white", 2.86, 0.812, -R, 6.34, 0.85, -R + 0.66, 0.008, "n")
	for j in 6:
		k.bx("n.lac", 3.02 + 0.567 * j - 0.004, 0.08, -R + 0.615, 3.02 + 0.567 * j + 0.004, 0.76, -R + 0.624, 0.0, "n")
	for v in 3:
		var nm := "jar%d" % v
		if not k.has_part(nm):
			var p := k.part(nm, 18.0)
			var prof: Array = [[[0.0, 0.0], [0.050, 0.0], [0.050, 0.0], [0.062, 0.03], [0.066, 0.11], [0.050, 0.155], [0.040, 0.165], [0.044, 0.175]], [[0.0, 0.0], [0.046, 0.0], [0.046, 0.0], [0.050, 0.02], [0.050, 0.20], [0.044, 0.215], [0.044, 0.225]], [[0.0, 0.0], [0.040, 0.0], [0.040, 0.0], [0.074, 0.06], [0.070, 0.10], [0.046, 0.125], [0.050, 0.135]]][v]
			var pr := PackedVector2Array()
			for q: Array in prof:
				pr.append(V(q[0], q[1]))
			p.lathe("s.porc", pr, 18)
			var top: float = prof[prof.size() - 1][1]
			p.lathe("s.porc", PackedVector2Array([V(0.052, top), V(0.052, top + 0.008), V(0.036, top + 0.020), V(0.010, top + 0.026), V(0.014, top + 0.040), V(0.0, top + 0.048)]), 18)
			p.lathe("n.lac", PackedVector2Array([V(0.0515, top - 0.003), V(0.0525, top)]), 18)
			p.bx("n.lac", -0.022, top * 0.38, 0.050 if v == 1 else 0.066, 0.022, top * 0.66, 0.052 if v == 1 else 0.068, 0.0, "n")
	for j in 40:
		var row := j % 2
		k.put("jar%d" % ((j / 2) % 3), k.at(W(3.08 + 0.157 * (j / 2) + 0.05 * row, 0.85, -R + (0.17 if row == 0 else 0.36)), 0.2 * (P.h1(j, 3) - 0.5)))
	# a basin, and a very white towel. The water is ink
	k.push(k.at(W(-4.6, 0, -R + 0.42)))
	k.lathe("n.white", PackedVector2Array([V(0.0, 0.0), V(0.24, 0.0), V(0.24, 0.0), V(0.22, 0.05), V(0.10, 0.12), V(0.085, 0.45), V(0.12, 0.62), V(0.36, 0.78), V(0.42, 0.86), V(0.42, 0.86), V(0.39, 0.875), V(0.36, 0.85), V(0.30, 0.78)]), 36)
	k.lathe("n.lac", PackedVector2Array([V(0.421, 0.852), V(0.423, 0.858), V(0.421, 0.864)]), 36)
	k.flat("water.ink", BnPlan.ngon(32, 0.335, 0.0), 0.825)
	P.clears(z, "water.ink", Vector3(0.16, 0.20, 0.20), 2.5)
	k.sol_cyl(W(0, 0, 0), 0.40, 0.88)
	k.bx("n.white", 0.72, 0.0, -0.16, 0.76, 1.12, -0.12, 0.006, "b")
	k.bx("n.white", 1.32, 0.0, -0.16, 1.36, 1.12, -0.12, 0.006, "b")
	k.bx("n.white", 0.66, 1.10, -0.16, 1.42, 1.14, -0.12, 0.006)
	k.bx("n.white", 0.62, 0.0, -0.30, 1.46, 0.03, 0.02, 0.006, "b")
	var rows: Array = []
	for i in 9:
		var t := i / 8.0
		var y := 1.145 - 0.62 * absf(t * 2.0 - 1.0)
		var row := PackedVector3Array()
		for c in 13:
			var u := c / 12.0
			row.append(W(lerpf(0.78, 1.30, u), y, -0.14 + 0.022 * signf(t - 0.5) + 0.010 * sin(u * 14.0) * absf(t * 2.0 - 1.0)))
		rows.append(row)
	k.sheet("c.white", rows, false, 1.0, true)
	k.pop()
	z.call("use", W(-4.6, 0.95, -R + 0.55), "Wash your hands", func(_c: Dictionary) -> bool:
		host.call("sound", "water", z.transform * W(-4.6, 0.9, -7.2), 0.6)
		if bool(host.call("has", "guest.gone")):
			host.call("toast", "The basin", ("It is water. It takes some time, and then it has all come off, and the water is black again, this time with a reason.\n\nThe towel is no longer quite so white. Somebody had to."
				if bool(host.call("has", "hands.black")) else "It is water, and rather cold. One dries one's hands on the towel, and nothing happens."), 7.0)
			host.call("set_flag", "hands.black", false)
			return true
		if bool(host.call("has", "hands.black")):
			host.call("toast", "The basin", "It has not become water in the meantime.", 4.0)
			return true
		host.call("set_flag", "hands.black")
		host.call("toast", "The basin", "It is ink. It is the best ink, too, and will be on one's hands until the end of the month.\n\nThe towel is still very white. Nobody has ever dared.", 7.0)
		return true, {"kind": "use", "reach": 1.9, "name": "A basin", "round": [0.44, 0.9, 0.05]})


# ------------------------------------------------------------------ behind the ninth: where the cords come out, and a stair
static func _behind(z: Node3D, k: Kit) -> void:
	var host: Node = z.get("host")
	var x0 := -9.7
	var x1 := -8.1
	k.flat("f.boardk", rect(x0 - 0.1, -5.5, x1 + 0.04, -3.85), 0.004)
	k.sol_floor(rect(x0 - 0.2, -5.6, x1 + 0.45, -3.8), 0.0, 0.4)
	for q: Array in [[0.0, F0, 16], [MIDDLE, F1, 17]]:
		k.push(Transform3D(Basis(Vector3.UP, PI), W((x0 + x1) * 0.5, q[0], q[1])))
		k.stair("n.beam8", 0.0, 0.0, 0.0, x1 - x0, RISE, RUN, q[2])      # (not lacquer: it would show the white room, which is a finger's breadth away, along the edge of every tread)
		k.pop()
	k.flat("f.boardk", rect(x0, F0 + RUN * 15.0 + 0.02, x1, F1), MIDDLE + 0.004)
	k.sol_floor(rect(x0 - 0.1, F0 + RUN * 16.0 - 0.1, x1 + 0.1, F1 + 0.05), MIDDLE, 0.3)
	_watch(z, k, x1)
	# a rope for the hand along the outer wall
	for q: Array in [[0.0, F0, 16], [MIDDLE, F1, 17]]:
		var line := PackedVector3Array()
		var n: int = q[2]
		for j in 5:
			var t := j / 4.0
			line.append(W(x0 + 0.055, float(q[0]) + RISE * (0.5 + (n - 1) * t) + 0.92 - 0.05 * sin(TAU * 2.0 * t) * sin(TAU * 2.0 * t), float(q[1]) + RUN * (0.5 + (n - 1) * t)))
			k.bx("n.iron", x0 - 0.01, line[j].y - 0.016, line[j].z - 0.016, x0 + 0.075, line[j].y + 0.016, line[j].z + 0.016, 0.004, "w")
		k.tube("n.ropek", line, 0.012, 6, true)
	k.sol_floor(rect(x0, 5.33, x1, 6.0), 5.5, 0.4)
	k.flat("f.boardk", rect(x0, 5.34, x1, 5.82), 5.5)
	k.wall("n.tar8", V(x0, -5.4), V(x0, 5.8), 0.3, 0.0, 7.7, [], {"at": V(-8.9, 0)})
	k.wall("n.tar8", V(x1, -5.4), V(x1, 5.8), 0.02, 0.0, 7.7, [{"s": 0.6, "w": 1.0, "h": 2.2}], {"at": V(-8.9, 0)})
	k.wall("n.tar8", V(x0, -5.4), V(x1, -5.4), 0.3, 0.0, 7.7, [], {"at": V(-8.9, 0)})
	k.bx("n.tar8", x0 - 0.05, 5.5, 5.64, -9.17, 7.7, 5.80, 0.0, "stb")      # (at the stair's head, beside the cupboard's door)
	k.sol_box(x0 - 0.1, 5.5, 5.62, -9.18, 7.7, 5.82)
	k.flat("n.tar8", rect(x0 - 0.05, -5.45, x1 + 0.05, 5.85), 7.68, false)
	# nine cords over nine small wheels, and a board to hang them on
	k.bx("n.beam8", x0 + 0.08, 2.18, -5.40, x1 - 0.08, 2.34, -5.22, 0.008, "n")
	k.bx("n.beam8", x0 + 0.08, 1.02, -5.40, x1 - 0.08, 1.12, -5.28, 0.008, "n")
	for j in 9:
		var x := x0 + 0.24 + 0.14 * j
		k.tube("n.rope", PackedVector3Array([W(x, 1.36 - 0.05 * (j % 2), -5.24), W(x, 2.24, -5.235), W(x + 0.02, 2.62 + 0.10 * j, -5.05), W(-8.12, 3.0 + 0.10 * j, -4.6 + 0.05 * j)]), 0.006, 5)
		k.push(k.at(W(x, 2.27, -5.22)))
		k.lathe_z("n.brz", Vector3.ZERO, 0.035, 0.016, 12)
		k.pop()
		k.lathe_at("n.pale" if j == 0 else "n.beam8", V(x, -5.24), PackedVector2Array([V(0.0, 1.14 - 0.05 * (j % 2)), V(0.016, 1.15 - 0.05 * (j % 2)), V(0.013, 1.24 - 0.05 * (j % 2)), V(0.018, 1.33 - 0.05 * (j % 2)), V(0.0, 1.37 - 0.05 * (j % 2))]), 9)
	z.call("use", W(-8.9, 1.4, -5.1), "Pull a cord", func(_c: Dictionary) -> bool:
		z.set_meta("pulled", 3.0)
		host.call("sound", "rope", z.transform * W(-8.9, 1.5, -5.1), 0.7)
		host.call("toast", "Nine cords", "On the other side of the paper eight heads say no.", 5.0)
		return true, {"kind": "use", "reach": 1.7, "name": "Nine cords", "box": [-9.5, 1.04, -5.4, -8.3, 1.42, -5.16]})
	# in the white room, beside the ninth: a broom on a peg, by its loop
	k.tube("n.lac", PackedVector3Array([W(-R - 0.01, 2.050, -6.95), W(-R + 0.050, 2.052, -6.95), W(-R + 0.072, 2.070, -6.95)]), 0.0075, 7, true)
	k.put(_broom(k), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, 0.035), W(-R + 0.034, 0.990, -6.95 - 0.037)))
	O.light_butter(k, W(x1 - 0.12, 1.30, -5.12), 0.0, 1.3)
	k.bx("n.beam8", x1 - 0.26, 1.24, -5.28, x1, 1.30, -4.98, 0.006)
	z.call("omni", W(-8.6, 1.95, -4.62), Color(1.0, 0.78, 0.52), 5.2, 5.0, {"shadow": true, "fog": 0.0, "spec": 0.12, "att": 0.9})
	# ... and what comes through the paper, which is white and has no lamp: along the floor, and up the boards across from it
	z.call("area", W(x1 - 0.05, 1.12, -4.80), W(-1, 0, 0), 0.90, 2.05, Color(1.0, 0.985, 0.95), 1.2, 4.6, {"spec": 0.0, "fog": 0.0, "att": 0.6, "nogi": true})
	z.call("lights_too", z.call("omni", W(-8.9, 6.9, 4.4), Color(1.0, 0.78, 0.52), 2.8, 5.5, {"fog": 0.0, "spec": 0.12, "att": 1.1, "shadow": true, "cube": true, "casts": Kit.STANDS}), ["s9"])
	# (and down the stair alone: here one's eye is that of the white room, half shut, and what does for the cupboard is nothing on these boards. A cone, and everything throws its shadow
	# in it: a round lamp whose shadow knows only the walls lit the white room's corner through the paper)
	z.call("spot", W(-8.9, 7.2, 5.1), W(-8.9, 3.2, -1.2), Color(1.0, 0.78, 0.52), 7.0, 9.5, 36.0, {"nogi": true, "fog": 0.0, "spec": 0.0, "att": 0.7, "edge": 0.6, "shadow": true, "name": "Head8"})


## a broom as they are here: no stick, but reeds as long as an arm and a half, bound in three places into a grip, and sewn out flat into a fan (part; it stands on the fan, its flat to +z)
static func _broom(k: Kit) -> String:
	if not k.has_part("broom8"):
		var p := k.part("broom8", 0.0)
		for j in 54:
			var u := (j % 27) / 13.0 - 1.0
			var back := -1.0 if j >= 27 else 1.0
			var h := 0.10 * (P.h1(j, 3) - 0.5)
			var tip := W(u * (0.150 + 0.012 * h), 0.010 * absf(u) + 0.014 * P.h1(j, 5), back * 0.010 + 0.012 * h)
			p.tube("n.straw" if (j * 5) % 7 else "n.reed", PackedVector3Array([W(u * 0.013, 0.98 + h * 0.3, back * 0.008), W(u * 0.017, 0.62, back * 0.009), W(u * 0.062, 0.40, back * 0.010), W(u * 0.115, 0.20, back * 0.011), tip]), PackedFloat32Array([0.0045, 0.0050, 0.0048, 0.0040, 0.0022]), 4)
		for y: float in [0.64, 0.76, 0.88, 0.93]:
			p.lathe("n.ropek", PackedVector2Array([V(0.021, y - 0.012), V(0.028, y - 0.006), V(0.028, y + 0.006), V(0.021, y + 0.012)]), 12)
		for q: Array in [[0.36, 0.072], [0.29, 0.092], [0.22, 0.112]]:      # (the seams that keep it flat)
			p.tube("n.ropek", PackedVector3Array([W(-float(q[1]), q[0], 0.0175), W(0.0, float(q[0]) - 0.012, 0.0195), W(float(q[1]), q[0], 0.0175)]), 0.0030, 5, true)
		p.tube("n.ropek", PackedVector3Array([W(0, 0.97, 0.0), W(0.016, 1.03, 0), W(0, 1.07, 0), W(-0.016, 1.03, 0), W(0, 0.97, 0.0)]), 0.0032, 5)
	return "broom8"


# ------------------------------------------------------------------ half way up it: where somebody waits for a bow, with a handle; and what is kept here
static func _watch(z: Node3D, k: Kit, x1: float) -> void:
	var host: Node = z.get("host")
	var y := MIDDLE + 1.50
	var zp := 0.47      # the holes
	var zh := 0.76      # the handle
	k.push(k.at(W(x1 - 0.001, y, zp), -PI * 0.5))
	O.slab(k, "n.lac", PackedVector2Array([V(-0.15, -0.12), V(0.15, -0.12), V(0.15, 0.10), V(-0.15, 0.10)]), 0.0, 0.028)
	for s: float in [-1.0, 1.0]:
		k.lathe_z("n.iron", W(s * 0.042, 0, 0.029), 0.021, 0.012, 14)
		k.lathe_z("g.white", W(s * 0.042, 0, 0.0365), 0.012, 0.006, 12)
	k.bx("n.hide", -0.13, 0.055, 0.027, 0.13, 0.085, 0.052, 0.008, "n")
	k.pop()
	k.push(k.at(Vector3.ZERO, PI * 0.5))      # (and in the white room: two points in the carving, which nobody has ever found by looking)
	for s: float in [-1.0, 1.0]:
		k.lathe_z("n.tar8", W(-zp + s * 0.042, y, -R + 0.031), 0.011, 0.002, 10)
	k.pop()
	var eye := W(-R + 0.10, y, zp)
	var at := W(0.9, 0.0, 1.1)
	z.call("lean", W(x1 - 0.05, y, zp), eye, at, "Put your eyes to the holes", "The leather is worn, and warm", "Through the carving", "All nine from above, and the line in the floor, as round as a plate.\n\n*Whoever has the watch waits here for a bow. It never takes long. In my first winter one old woman looked at all nine, and did not, and the watch had no idea what to do.*",
		{"reach": 1.6, "name": "Two holes", "box": [x1 - 0.07, y - 0.13, zp - 0.17, x1 + 0.01, y + 0.12, zp + 0.17]})
	# the handle: a rod that comes out of the landing, and a bar on it
	k.push(k.at(W(x1 - 0.075, MIDDLE, zh)))
	k.lathe("n.brz", PackedVector2Array([V(0.036, 0.004), V(0.036, 0.010), V(0.018, 0.022), V(0.013, 0.022)]), 16)
	k.tube("n.iron2", PackedVector3Array([W(0, 0.0, 0), W(0, 0.30, 0)]), 0.0075, 7)
	for h: float in [0.42, 0.84]:
		k.bx("n.iron", -0.016, h - 0.012, -0.016, 0.075, h + 0.012, 0.016, 0.003, "e")
	k.pop()
	var q := Kit.new()
	q.tube("n.iron", PackedVector3Array([W(0, 0.03, 0), W(0, 1.02, 0)]), 0.011, 8, true)
	q.tube("n.pale", PackedVector3Array([W(0, 1.03, -0.085), W(0, 1.036, -0.03), W(0, 1.036, 0.03), W(0, 1.03, 0.085)]), PackedFloat32Array([0.017, 0.014, 0.014, 0.017]), 9, true)
	var home := k.at(W(x1 - 0.075, MIDDLE, zh))
	var rod: Node3D = z.call("mover", "FloorPull", q, home)
	var st := {"t": 0.0, "to": 0.10}
	z.call("tick", func(dt: float) -> void:
		var t: float = st["t"]
		if t > 0.0:
			t = maxf(0.0, t - dt)
			st["t"] = t
			rod.transform = home.translated(W(0, float(st["to"]) * smoothstep(1.4, 1.1, t) * smoothstep(0.0, 0.6, t), 0)))
	z.call("use", W(x1 - 0.10, MIDDLE + 1.03, zh), "Pull the handle", func(_c: Dictionary) -> bool:
		var fixed := bool(host.call("paid", "white"))
		st["t"] = 1.4
		st["to"] = 0.02 if fixed else 0.10
		host.call("sound", "latch" if fixed else "chain", z.transform * W(x1, MIDDLE + 1.0, zh), 0.5)
		if fixed:
			host.call("toast", "The handle", "It comes up by a finger's breadth and stops. Somebody has paid, and there is a pin in it.", 5.0)
		elif bool(host.call("someone_near", z.global_transform * Transform3D(Basis.IDENTITY, W(DISC.x, 0.0, DISC.y)), DR, DR)):
			host.call("toast", "The handle", "It does not come. Somebody is standing on it who has not bowed.", 5.0)
		elif not bool((z.get_meta("spin") as Callable).call()):
			host.call("toast", "The handle", "One lets it come round first.", 3.0)
		elif bool(host.call("lean", z.transform * eye, z.transform * at)):
			host.call("toast", "Through the carving", "The middle of the white floor turns over like a page, and there is a wheel on the back of it. Then it lies there again as if nothing had been asked of it.", 9.0)
		return true, {"kind": "use", "reach": 1.6, "name": "A handle", "sub": "Worn, and it goes down through the floor", "box": [x1 - 0.18, MIDDLE - 0.01, zh - 0.12, x1 - 0.005, MIDDLE + 1.08, zh + 0.12]})
	# a bracket, a lamp, and under a glass what is left of a loaf
	k.push(k.at(W(x1 - 0.001, MIDDLE + 1.12, 0.03), -PI * 0.5))
	k.bx("n.lac", -0.19, -0.026, 0.0, 0.19, 0.0, 0.20, 0.004, "n")
	k.bx("n.giltb", -0.19, -0.018, 0.20, 0.19, -0.010, 0.2025, 0.0, "n")
	for s: float in [-0.12, 0.12]:
		O.slab(k, "n.beam8", PackedVector2Array([V(s - 0.014, -0.15), V(s + 0.014, -0.15), V(s + 0.014, -0.026), V(s - 0.014, -0.026)]), 0.0, 0.05)
		k.bx("n.beam8", s - 0.013, -0.060, 0.05, s + 0.013, -0.026, 0.15, 0.006, "nt")
	O.light_butter(k, W(-0.12, 0.0, 0.10), 0.0, 1.0)
	k.push(k.at(W(0.055, 0.0, 0.105)))
	k.bx("c.white", -0.088, 0.0, -0.085, 0.088, 0.006, 0.085, 0.002, "b")
	k.push(k.at(W(0.012, 0.007, 0.004), 0.9))
	var loaf := PackedVector2Array([V(0.0, 0.0), V(0.052, 0.004), V(0.061, 0.018), V(0.047, 0.036), V(0.0, 0.045)])
	k.lathe("c.sack", loaf, 12, 0.5, 3.6)
	for e: Array in [[0.5, 1.0], [3.6, -1.0]]:
		var cut := PackedVector3Array()
		for c: Vector2 in loaf:
			cut.append(W(c.x * cos(float(e[0])), c.y, c.x * sin(float(e[0]))))
		k.face("n.pale", cut, W(sin(float(e[0])), 0.0, -cos(float(e[0]))) * float(e[1]))
	k.pop()
	k.lathe("clear", PackedVector2Array([V(0.080, 0.016), V(0.080, 0.105), V(0.077, 0.128), V(0.068, 0.149), V(0.052, 0.165), V(0.030, 0.175), V(0.0, 0.178)]), 32)
	k.ball("n.gilt2", W(0, 0.187, 0), 0.009, 10)
	k.lathe("n.gilt2", PackedVector2Array([V(0.076, 0.007), V(0.087, 0.007), V(0.087, 0.012), V(0.082, 0.018), V(0.078, 0.018)]), 32)
	k.pop()
	k.pop()
	z.call("omni", W(x1 - 0.32, MIDDLE + 1.46, -0.05), Color(1.0, 0.78, 0.52), 6.0, 5.6, {"shadow": true, "fog": 0.0, "spec": 0.1, "att": 1.0})


# ------------------------------------------------------------------ light: from everywhere, so that there is no shadow
static func _light(z: Node3D) -> void:
	z.call("area", W(0, UNDER - 0.08, 0), Vector3.DOWN, 13.5, 13.5, Color(0.97, 0.98, 1.0), 0.16, 9.0, {"spec": 0.0, "fog": 0.0})
	for s: float in [-1.0, 1.0]:
		z.call("area", W(s * (R - 0.05), 2.0, -0.9), W(-s, 0, 0), 11.0, 3.4, Color(1.0, 0.965, 0.90), 0.13, 9.0, {"spec": 0.0, "fog": 0.0})
	z.call("area", W(0, 2.0, R - 0.05), W(0, 0, -1), 11.0, 3.4, Color(1.0, 0.965, 0.90), 0.13, 9.0, {"spec": 0.0, "fog": 0.0})
	z.call("bounce", W(-0.1, 3.575, 0.0), W(15.9, 7.95, 15.9), {"energy": 1.0, "prop": 0.8})      # (no further than its own walls: to the east the hidden stair goes by, and half a metre of the box on it was a milky strip down every tread, with an edge like a knife's. What it is too high for reaches up into the Abbot's floor, from where nobody sees this room)
	z.call("bounce", W(-8.9975, 3.78, -2.02), W(1.925, 7.7, 15.4), {"energy": 1.0, "prop": 0.7, "more": true})      # the way behind, and up
	z.call("probe", W(0, 2.45, 0), W(15.8, 5.4, 15.8), {"off": W(0, -0.4, 0.4)})
