extends RefCounted
## THE QUARTERS' OTHER ROOMS (bn_z_quarters.gd has the zone, the Comb and the chant hall): the lobby where the cloaks hang, the kitchen, the wash house; and what
## people keep at their mouths, in a shape one can put many times. Axes: the zone's own; every room is laid in with the kit pushed up by F, the rooms' floor.
##   qua.lobby    between the court and the Comb: nine pegs, and the ninth one's cloak is undyed, and is one's own size
##   qua.kitchen  one fire, two pots on it; nine trays of nine; eight knives
##   qua.wash     nine basins, one running into the next: clear at the door, black at the end. The new ones wash first, while it is clean

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const Beds := preload("res://black_ninth/bn_beds.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")

const F := 0.3
const WARM := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.76, 0.48)
const RED := Color(1.0, 0.060, 0.032)
const KEPT := 16


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func Q(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, F + y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Beds.rect(x0, z0, x1, z1)


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


static func materials(m: Object) -> void:
	BnMats.variant(m, "n.earth", "clay", {"tint": "8f7358", "gain": 0.9})
	BnMats.variant(m, "n.earth", "clay.soot", {"tint": "3a302a", "gain": 0.6})
	BnMats.variant(m, "n.brz", "copper", {"tint": "d07a4c", "gain": 1.15})
	BnMats.page(m, "roll", V(0.34, 0.50), 17, 431.0)
	BnMats.variant(m, "n.lime", "comb.smoke", {"tint": "3c342e", "gain": 0.85, "macro_k": 0.8, "nscale": 0.9, "rough_mul": 0.72, "spec": 0.32})      # (the kitchen's: soot, and butter over it)
	BnMats.variant(m, "n.lime", "ash", {"tint": "8d877f", "gain": 0.72, "macro_k": 0.2, "nscale": 1.2})
	Beds.stain(m, "ashen", {"col": Vector3(0.135, 0.126, 0.117), "r0": 0.0, "r1": 0.95, "k": 0.62, "rough": 0.96})      # (what lies about before a fire; and where they walk)
	Beds.stain(m, "trod", {"col": Vector3(0.050, 0.042, 0.034), "r0": 0.0, "r1": 0.95, "k": 0.50, "rough": 0.94})
	BnMats.variant(m, "n.lime", "comb.pale", {"tint": "c9bda8", "gain": 1.05, "macro_k": 0.3, "nscale": 0.6})
	BnMats.variant(m, "n.lime", "flour", {"tint": "efe8da", "gain": 1.25, "macro_k": 0.0, "nscale": 0.2})
	BnMats.variant(m, "n.pale", "bath", {"tint": "6d5138", "gain": 0.9, "nscale": 0.8, "rough_mul": 0.7, "spec": 0.35})      # (wet for so long that it has forgotten what tree it was)
	BnMats.variant(m, "c.wool", "cloak.blk", {"tint": "4a4442", "gain": 0.85})      # (black that has been out in the snow: one can see how it hangs)
	for j in 9:      # the stone has taken it as well, in all these years
		var t := smoothstep(0.0, 1.0, j / 8.0)
		BnMats.variant(m, "n.cut", "trough.%d" % j, {"tint": Color("cfc6b6").lerp(Color("1d1a1a"), pow(t, 0.75)).to_html(false), "gain": 1.0})
		if j < 8:      # (and so have the wraps)
			BnMats.variant(m, "c.wool", "wrap.%d" % j, {"tint": Vector3(0.66, 0.61, 0.52).lerp(Vector3(0.012, 0.011, 0.012), pow(t, 0.62)), "gain": 1.0, "sat": 0.0})
	Beds.stain(m, "wet9", {"col": Vector3(0.0085, 0.0075, 0.0065), "r0": 0.0, "r1": 0.95, "k": 0.62, "rough": 0.07})
	# what the water is after so many: nobody has put a dye in it
	var clear := Vector3(0.170, 0.185, 0.180)
	for j in 9:
		var t := j / 8.0
		var c := clear.lerp(Vector3(0.072, 0.064, 0.052), smoothstep(0.0, 0.55, t)).lerp(Vector3(0.0035, 0.0030, 0.0034), smoothstep(0.45, 1.0, t))
		Beds.dye(m, "wash.%d" % j, {"dye": c, "skin": c.lerp(Vector3(0.30, 0.28, 0.25), 0.30 if j < 6 else 0.08), "kind": 1, "speed": 0.22, "scum": 0.05 + 0.05 * j, "rough": 0.03})


# ------------------------------------------------------------------ small things
static func oneleg(k: Kit) -> String:
	if not k.has_part("onelegged"):
		var st := k.part("onelegged", 0.0)
		st.lathe("n.plank", PackedVector2Array([V(0.0, 0.46), V(0.15, 0.46), V(0.165, 0.47), V(0.165, 0.495), V(0.15, 0.505), V(0.0, 0.49)]), 20)
		st.lathe("n.pale", PackedVector2Array([V(0.0, 0.0), V(0.022, 0.004), V(0.030, 0.03), V(0.026, 0.30), V(0.040, 0.46)]), 12)
	return "onelegged"


## where a thread goes through a floor (part)
static func eye(k: Kit) -> String:
	if not k.has_part("threadeye"):
		var p := k.part("threadeye", 18.0)
		p.lathe("n.giltb", PackedVector2Array([V(0.030, 0.0), V(0.029, 0.004), V(0.021, 0.006), V(0.015, 0.003), V(0.013, 0.0010)]), 16)
		p.lathe("n.tar", PackedVector2Array([V(0.014, 0.0012), V(0.0, 0.0010)]), 10)
	return "threadeye"


## an iron rung in the edge of a mouth (part): out of the wall at z 0
static func rung(k: Kit) -> String:
	if not k.has_part("combrung"):
		k.part("combrung", 30.0).tube("n.iron", Kit.bend(PackedVector3Array([W(-0.10, 0.0, -0.03), W(-0.10, 0.0, 0.125), W(0.10, 0.0, 0.125), W(0.10, 0.0, -0.03)]), 0.035, 4), 0.0105, 7)
	return "combrung"


## A LADDER ON WHEELS (part): its rail is the origin, along x; it comes down 7.86 m, its foot 0.80 out in front (+z)
static func ladder(k: Kit) -> String:
	if k.has_part("combladder"):
		return "combladder"
	var p := k.part("combladder", 0.0)
	const H := 7.86
	for s: float in [-1.0, 1.0]:
		p.tube("n.pale", PackedVector3Array([W(s * 0.215, 0.05, -0.005), W(s * 0.23, -H * 0.5, 0.40), W(s * 0.245, -H + 0.005, 0.80)]), 0.030, 8, true)
		p.tube("n.iron", Kit.bend(PackedVector3Array([W(s * 0.215, 0.02, 0.0), W(s * 0.215, 0.085, 0.0), W(s * 0.215, 0.085, -0.055), W(s * 0.215, 0.0, -0.055)]), 0.03, 4), 0.011, 6)
		p.lathe_z("n.iron2", W(s * 0.245, -H + 0.045, 0.835), 0.045, 0.022, 14, true)
		p.tube("n.iron", PackedVector3Array([W(s * 0.24, -H + 0.16, 0.785), W(s * 0.245, -H + 0.045, 0.845)]), 0.010, 6)
	for j in 26:
		var t := (0.30 + 0.29 * j) / H
		p.tube("n.pale", PackedVector3Array([W(-0.226, -H * (1.0 - t), 0.80 * (1.0 - t)), W(0.226, -H * (1.0 - t), 0.80 * (1.0 - t))]), 0.0155, 7)
	return "combladder"


## a mouth that has been bricked up: dry, and not all of them pushed home. q: its outline
static func bricked(k: Kit, q: PackedVector2Array, id: int) -> void:
	var f := PackedVector3Array()
	for p: Vector2 in q:
		f.append(W(p.x, p.y, -0.115))
	k.face("comb.in", f, Vector3.BACK)
	if not k.has_part("combbrick"):
		var b := k.part("combbrick", 0.0)
		b.bx("n.bas.b", -0.122, -0.045, -0.05, 0.122, 0.045, 0.0, 0.006, "n")
	for r in 17:
		var y := -0.77 + 0.048 + 0.0955 * r
		var off := 0.13 if r % 2 == 1 else 0.0
		for c in range(-7, 8):
			var x := 0.26 * c + off
			var inside := true
			for e: Vector2 in [V(-0.122, -0.045), V(0.122, -0.045), V(0.122, 0.045), V(-0.122, 0.045)]:
				inside = inside and Geometry2D.is_point_in_polygon(V(x, y) + e, q)
			if inside:
				var n := id * 331 + r * 17 + c + 9
				k.put("combbrick", Transform3D(Basis(Vector3.UP, 0.05 * (h1(n, 3) - 0.5)), W(x, y, -0.072 + 0.022 * h1(n, 1) + (0.045 if h1(n, 2) > 0.955 else 0.0))))


## WHAT SOMEBODY KEEPS at the mouth of his hole (part), on a nail at the origin, against the wall behind it (z 0): sixteen kinds of thing that are no use to anybody
static func kept(k: Kit, n: int) -> String:
	var nm := "kept%d" % n
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 16.0)
	p.tube("n.iron", PackedVector3Array([W(0, 0.0, -0.02), W(0, 0.004, 0.045)]), 0.0045, 5, true)
	var cord := func(l: float) -> void: p.tube("n.rope", PackedVector3Array([W(-0.012, -l, 0.035), W(0, 0.004, 0.036), W(0.012, -l, 0.035)]), 0.0028, 4)
	match n:
		0:      # a bell off a camel
			cord.call(0.10)
			p.push(Transform3D(Basis.IDENTITY, W(0, -0.24, 0.045)))
			p.lathe("n.brz", PackedVector2Array([V(0.052, 0.0), V(0.050, 0.012), V(0.040, 0.05), V(0.034, 0.10), V(0.020, 0.13), V(0.0, 0.137)]), 16)
			p.lathe("n.tar", PackedVector2Array([V(0.0, 0.012), V(0.046, 0.010)]), 14)
			p.ball("n.iron", W(0, -0.008, 0), 0.012, 8)
			p.pop()
		1:      # a camel somebody has carved
			cord.call(0.13)
			p.push(Transform3D(Basis(Vector3.UP, -1.35).scaled(Vector3.ONE * 0.62), W(0, -0.30, 0.060)))
			R.toy_camel(p)
			p.pop()
		2:      # a child's shoe
			cord.call(0.10)
			p.push(Transform3D(Basis(Vector3.RIGHT, 0.9), W(0, -0.20, 0.05)))
			P.shoe(p, 3, "n.hide", "n.rope")
			p.pop()
		3:      # a spoon
			p.tube("n.pale", PackedVector3Array([W(0, 0.0, 0.03), W(0.004, -0.17, 0.03)]), 0.0065, 6, true)
			p.push(Transform3D(Basis.IDENTITY.scaled(W(1.0, 1.45, 0.42)), W(0.004, -0.205, 0.03)))
			p.ball("n.pale", Vector3.ZERO, 0.030, 12)
			p.pop()
		4:      # apricots on a string
			p.tube("n.rope", PackedVector3Array([W(-0.05, -0.26, 0.03), W(0, 0.004, 0.03), W(0.05, -0.26, 0.03)]), 0.002, 4)
			for j in 9:
				var t := absf(j - 4) / 4.0
				p.push(Transform3D(Basis(Vector3.UP, j * 1.3).scaled(W(1.0, 1.0, 0.6)), W(0.05 * signf(j - 4) * t + 0.004 * sin(j * 5.0), -0.26 * t - 0.02, 0.034)))
				p.ball("n.hide", Vector3.ZERO, 0.019, 8)
				p.pop()
		5:      # a hand drum
			cord.call(0.06)
			p.lathe_z("n.hide", W(0, -0.17, 0.052), 0.108, 0.004, 24)
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, -0.17, 0.0)))
			p.lathe("n.beam", PackedVector2Array([V(0.108, 0.004), V(0.114, 0.008), V(0.114, 0.050), V(0.106, 0.056)]), 24)
			p.pop()
		6:      # a fan of feathers, or most of one
			p.tube("n.beam", PackedVector3Array([W(0, 0.0, 0.03), W(0, -0.10, 0.03)]), 0.007, 6, true)
			for j in 7:
				p.push(Transform3D(Basis(Vector3.BACK, (j - 3) * 0.24), W(0, -0.09, 0.026 + 0.002 * j)))
				O.slab(p, "n.bone" if j != 5 else "n.lac", PackedVector2Array([V(-0.004, 0.0), V(-0.024, -0.12), V(-0.021, -0.19), V(0.0, -0.225), V(0.021, -0.19), V(0.024, -0.12), V(0.004, 0.0)]), 0.0, 0.0012)
				p.pop()
		7:      # a gourd
			cord.call(0.08)
			p.push(Transform3D(Basis.IDENTITY, W(0, -0.29, 0.06)))
			p.lathe("n.pale", PackedVector2Array([V(0.0, 0.0), V(0.035, 0.006), V(0.056, 0.045), V(0.050, 0.085), V(0.026, 0.112), V(0.032, 0.145), V(0.028, 0.172), V(0.011, 0.19), V(0.010, 0.215), V(0.0, 0.218)]), 16)
			p.pop()
		8:      # a key to something that has been burnt down
			p.tube("n.iron2", PackedVector3Array([W(0.0, 0.006, 0.03), W(-0.026, -0.020, 0.03), W(-0.022, -0.052, 0.03), W(0.0, -0.064, 0.03), W(0.022, -0.052, 0.03), W(0.026, -0.020, 0.03), W(0.0, 0.006, 0.03)]), 0.0048, 6)
			p.tube("n.iron2", PackedVector3Array([W(0, -0.064, 0.03), W(0, -0.215, 0.03)]), 0.0062, 7, true)
			p.bx("n.iron2", 0.0, -0.212, 0.026, 0.036, -0.196, 0.034)
			p.bx("n.iron2", 0.0, -0.180, 0.026, 0.028, -0.166, 0.034)
		9:      # a coil of good rope
			for j in 5:
				var pts := PackedVector3Array()
				for q in 17:
					var a := TAU * q / 16.0
					pts.append(W(sin(a) * (0.058 + 0.006 * j), -0.115 + cos(a) * (0.108 + 0.005 * sin(j * 2.0)), 0.028 + 0.011 * (j % 3)))
				p.tube("n.ropek", pts, 0.0072, 5)
		10:     # a plait of somebody's hair
			for j in 3:
				var pts := PackedVector3Array()
				for q in 26:
					var t := q / 25.0
					pts.append(W(0.014 * sin(t * 26.0 + j * TAU / 3.0) * (1.0 - 0.45 * t), -0.36 * t, 0.030 + 0.008 * cos(t * 26.0 + j * TAU / 3.0)))
				p.tube("n.tar", pts, 0.0085, 6, true)
			p.tube("n.rope", PackedVector3Array([W(-0.013, -0.335, 0.03), W(0, -0.34, 0.044), W(0.013, -0.335, 0.03)]), 0.004, 5)
		11:     # a hand mirror, its face to the wall
			cord.call(0.05)
			p.lathe_z("n.mgilt", W(0, -0.135, 0.030), 0.072, 0.008, 24)
			p.tube("n.gilt", PackedVector3Array([W(0, -0.20, 0.026), W(0, -0.32, 0.026)]), 0.008, 7, true)
		12:     # a cage of reeds. Its door is open
			cord.call(0.05)
			for j in 12:
				var a := TAU * j / 12.0
				if j == 3:
					continue
				p.tube("n.pale", PackedVector3Array([W(0, -0.05, 0.085), W(cos(a) * 0.062, -0.10, 0.085 + sin(a) * 0.062), W(cos(a) * 0.072, -0.25, 0.085 + sin(a) * 0.072)]), 0.0024, 4)
			for y: float in [-0.10, -0.17, -0.25]:
				var ring := PackedVector3Array()
				for c in 17:
					ring.append(W(cos(TAU * c / 16.0) * (0.062 if y > -0.12 else 0.072), y, 0.085 + sin(TAU * c / 16.0) * (0.062 if y > -0.12 else 0.072)))
				p.tube("n.pale", ring, 0.0030, 4)
			p.push(Transform3D(Basis(Vector3.UP, 0.9), W(0.02, 0, 0.157)))
			p.bx("n.pale", 0.0, -0.24, 0.0, 0.042, -0.165, 0.003)
			p.pop()
		13:     # a scarf with a knot in it
			var rows: Array = []
			for r in 13:
				var t := r / 12.0
				var wd := 0.050 * (1.0 - 0.80 * exp(-pow((t - 0.30) / 0.05, 2.0))) * (1.0 - 0.55 * exp(-t * 26.0))
				var row := PackedVector3Array()
				for c in 9:
					var u := c / 4.0 - 1.0
					row.append(W(u * wd + 0.010 * sin(t * 4.0), -0.46 * t, 0.034 + 0.010 * sin(u * 5.0 + t * 3.0)))
				rows.append(row)
			O.cloth(p, "c.sack", rows)
			p.ball("c.sack", W(0.006, -0.138, 0.036), 0.021, 10, 0.9)
		14:     # a sword he had when he was six
			p.push(Transform3D(Basis(Vector3.BACK, 0.08), Vector3.ZERO))
			p.tube("n.rope", PackedVector3Array([W(0, 0.004, 0.034), W(0, -0.05, 0.034)]), 0.003, 4)
			p.bx("n.pale", -0.013, -0.15, 0.022, 0.013, -0.04, 0.040, 0.004)
			p.bx("n.pale", -0.058, -0.168, 0.020, 0.058, -0.150, 0.042, 0.004)
			O.slab(p, "n.pale", PackedVector2Array([V(-0.017, -0.168), V(-0.015, -0.46), V(0.0, -0.50), V(0.015, -0.46), V(0.017, -0.168)]), 0.026, 0.036)
			p.pop()
		15:     # a hank of wool, not dyed
			for j in 8:
				var pts := PackedVector3Array()
				for q in 13:
					var a := TAU * q / 12.0
					pts.append(W(sin(a) * (0.030 + 0.004 * (j % 3)) * (1.0 - 0.5 * exp(-pow(cos(a) + 0.1, 2.0) * 9.0)), -0.13 + cos(a) * (0.135 - 0.003 * j), 0.030 + 0.006 * (j % 4)))
				p.tube("c.sack", pts, 0.0068, 5)
			p.tube("n.tar", PackedVector3Array([W(-0.028, -0.13, 0.036), W(0, -0.13, 0.062), W(0.028, -0.13, 0.036)]), 0.006, 5)
	return nm


## a funnel of plaster over a fire: four sides, seen from outside and from under it
static func _funnel(k: Kit, a: Rect2, y0: float, b: Rect2, y1: float, out: String, inn: String) -> void:
	for g in 2:
		var d := 0.0 if g == 0 else 0.07
		var p: Array = []
		for r: Array in [[a, y0], [b, y1]]:
			var q: Rect2 = r[0]
			p.append([W(q.position.x + d, r[1], q.position.y + d), W(q.end.x - d, r[1], q.position.y + d), W(q.end.x - d, r[1], q.end.y - d), W(q.position.x + d, r[1], q.end.y - d)])
		for j in 4:
			var l := (j + 1) % 4
			var n: Vector3 = [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT][j]
			k.quad(out if g == 0 else inn, p[0][j], p[0][l], p[1][l], p[1][j], (n + Vector3.UP * 0.4) if g == 0 else -(n + Vector3.UP * 0.4))
	k.band(out, rect(a.position.x, a.position.y, a.end.x, a.end.y), rect(a.position.x + 0.07, a.position.y + 0.07, a.end.x - 0.07, a.end.y - 0.07), y0, false)


# ------------------------------------------------------------------ the lobby
static func lobby(z: Node3D, k: Kit, _m: Object, host: Node, notch: PackedVector2Array, cz: float) -> void:
	const X0 := 5.9
	const X1 := 9.3
	const Z0 := -30.4
	const Z1 := -23.45
	const H := 3.6
	const D := -29.0
	k.push(k.at(W(10.65, 0, D), PI * 0.5))
	k.stair("n.cut", 0.0, 0.0, 0.0, 1.6, 0.15, 0.30, 2, {})
	k.pop()
	k.flat("n.cut", rect(X1 - 0.02, D - 0.8, 10.06, D + 0.8), F)
	k.sol_floor(rect(X1 - 0.1, D - 0.9, 10.06, D + 0.9), F)
	k.sol_floor(rect(10.0, D - 0.9, 10.7, D + 0.9), 0.0)
	k.push(k.at(W(0, F, 0)))
	for s: float in [-1.0, 1.0]:
		k.wall("comb.wall", V(X1 + 0.4, D + s * 0.8), V(10.65, D + s * 0.8), 0.3, -F, 2.6, [], {"at": V(10.0, D)})
	k.flat("n.plank", rect(X1 + 0.38, D - 0.8, 10.65, D + 0.8), 2.6, false)
	k.quad("n.tar", W(10.646, 2.27, D - 0.82), W(10.646, 2.27, D + 0.82), W(10.646, 2.62, D + 0.82), W(10.646, 2.62, D - 0.82), Vector3.LEFT)      # (the court's lintel is a foot lower: over it one saw the back of its wall)
	k.flat("f.board", rect(X0, Z0, X1, Z1), 0.0)
	k.sol_floor(rect(X0 - 0.2, Z0 - 0.3, X1 + 0.3, Z1 + 0.3), 0.0)
	var at := {"at": V(7.6, -27), "revkey": "n.cut"}
	k.wall("comb.in", V(X1, Z1), V(X1, Z0), 0.4, 0.0, H, [{"s": Z1 - D, "w": 1.6, "h": 2.6, "nosill": true}], at)
	k.wall("comb.in", V(X0, Z0), V(X1, Z0), 0.4, 0.0, H, [], at)
	k.wall("comb.in", V(X0, Z1), V(X1, Z1), 0.35, 0.0, H, [], at)
	# the wall one goes through: its hole is two of theirs
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), W(X0, 0, cz)))
	var hole := PackedVector2Array()
	for p: Vector2 in notch:
		hole.append(V(-p.x, p.y))
	for q: PackedVector2Array in Geometry2D.clip_polygons(PackedVector2Array([V(cz - Z1, 0.0), V(cz - Z0, 0.0), V(cz - Z0, H), V(cz - Z1, H)]), hole):
		O.slab(k, "comb.in", q, -0.02, 0.0)
	k.pop()
	k.sol_box(X0 - 0.3, 0.0, Z0, X0, H, cz - 0.98)
	k.sol_box(X0 - 0.3, 0.0, cz + 0.98, X0, H, Z1)
	k.flat("n.plank", rect(X0, Z0, X1, Z1), H, false)
	for j in 6:
		var zz := Z0 + 0.55 + 1.17 * j
		k.bx("n.tar", X0, H - 0.20, zz - 0.07, X1, H, zz + 0.07, 0.01, "tew")
	# nine pegs. Eight of them are out in all weathers; the ninth has not been worn
	k.bx("n.tar", X0, 2.02, -30.05, X0 + 0.035, 2.16, -26.35, 0.008, "w")
	for j in 9:
		k.put(Beds.hung(k, "cloak.blk" if j < 8 else "wool.raw"), k.at(W(X0 + 0.035, 2.09, -29.86 + 0.42 * j), PI * 0.5))
	k.bx("n.beam", X0 + 0.02, 0.40, -30.10, X0 + 0.40, 0.445, -26.30, 0.010)
	for zz: float in [-29.9, -28.2, -26.5]:
		k.bx("n.beam", X0 + 0.06, 0.0, zz - 0.04, X0 + 0.36, 0.40, zz + 0.04, 0.008, "tb")
	k.sol_box(X0, 0.0, -30.10, X0 + 0.40, 0.445, -26.30)
	for j in 8:
		k.put(P.pair(k, [1, 3, 7, 9, 6, 0, 3, 1][j]), k.at(W(X0 + 0.16, 0.0, -29.78 + 0.42 * j), -PI * 0.5))
	k.put(P.stool(k), k.at(W(8.85, 0.0, -24.2), 0.4))
	k.put(P.broom(k), Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, 0.10), W(9.12, 0.0, -30.18)))
	# the list, and what it hangs from
	k.push(k.at(W(7.35, 1.55, Z1 - 0.004), PI))
	k.bx("n.lac", -0.21, -0.30, 0.0, 0.21, 0.30, 0.014, 0.004, "n")
	k.panel("leaf.roll", W(-0.17, -0.25, 0.016), W(0.17, -0.25, 0.016), W(0.17, 0.25, 0.016), W(-0.17, 0.25, 0.016), Vector3.BACK)
	k.pop()
	k.put(O.lantern(k, 0.42, 0.20, 0.46, "p.bone"), k.at(W(7.9, H, -27.2)))
	k.pop()
	z.call("omni", Q(7.9, 2.40, -27.2), WARM, 2.2, 7.0, {"att": 1.0, "fog": 0.4, "spec": 0.15})
	z.call("use", Q(X0 + 0.25, 1.25, -26.50), "Try it on", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", z.transform * Q(X0 + 0.2, 1.4, -26.5), 0.7)
		host.call("toast", "The ninth cloak", "It is the right length. The sleeves come exactly to where one's sleeves come.\n\nIt has been taken in a little at the left shoulder, where one carries one's bag.", 7.0)
		return true, {"kind": "use", "reach": 1.7, "name": "A cloak, not dyed", "sub": "There are eight black ones, and this"})


# ------------------------------------------------------------------ the kitchen
const RX := -14.5
const RZ := -6.0
const HATCH := [-8.975, 1.05, 1.09, 1.05]      # through the wall to the chant hall, between the second fall and the gong: its middle (z), how wide, its sill, how high
const YARD := [-1.50, 1.40, 2.10]              # the door to the yard: its middle (z), width, height
const ASH := [-3.35, 0.62, 0.22, 0.60]         # and the flap beside it: its middle, width, sill, height


static func kitchen(z: Node3D, k: Kit, _m: Object, host: Node) -> void:
	const X0 := -19.0
	const X1 := -8.4
	const Z0 := -11.4
	const Z1 := 0.0
	const H := 4.4
	k.push(k.at(W(0, F, 0)))
	k.flat("n.flag", rect(X0, Z0, X1, Z1), 0.0)
	k.sol_floor(rect(X0 - 0.3, Z0 - 0.3, X1 + 0.1, Z1 + 0.3), 0.0)
	var at := {"at": V(-14, -6), "revkey": "n.cut"}
	k.wall("comb.smoke", V(X1, Z1), V(X1, Z0), 0.7, 0.0, H, [{"s": 5.2, "w": 1.4, "h": 2.3, "nosill": true}, {"s": -float(HATCH[0]), "w": HATCH[1], "h": HATCH[3], "y": HATCH[2]}], at)
	k.wall("comb.smoke", V(X0, Z0), V(X1, Z0), 0.6, 0.0, H, [{"s": -17.2 - X0, "w": 1.1, "h": 2.2, "nosill": true}], at)
	k.wall("comb.smoke", V(X0, Z1), V(X0, Z0), 0.4, 0.0, H, [{"s": -float(YARD[0]), "w": YARD[1], "h": YARD[2], "nosill": true, "shut": true}, {"s": -float(ASH[0]), "w": ASH[1], "h": ASH[3], "y": ASH[2], "shut": true}], at)
	k.wall("comb.smoke", V(X0, Z1), V(X1, Z1), 0.4, 0.0, H, [], at)
	_yard(z, k, host)
	_hatch(z, k)
	for q: Array in [[-17.3, -2.4, 0.4], [-16.6, -3.6, 1.9], [-12.0, -4.4, 0.9], [-10.3, -5.0, 2.6], [-9.7, -7.6, 3.4], [-11.6, -8.1, 5.0], [-13.4, -8.2, 0.2], [-15.2, -8.0, 4.1], [-17.4, -8.9, 2.2], [-17.2, -10.4, 1.0]]:      # (where they walk it does not shine)
		k.push(k.at(W(q[0], 0.0, q[1]), q[2]))
		Beds.spill(k, "trod", rect(-1.0, -1.0, 1.0, 1.0), 0.0030 + 0.00025 * float(q[2]))
		k.pop()
	k.flat("n.plank", rect(X0, Z0, X1, Z1), H, false)
	for j in 7:
		var x := X0 + 0.9 + 1.47 * j
		k.bx("n.tar", x - 0.10, H - 0.28, Z0, x + 0.10, H, Z1, 0.014, "tns")
	Beds.curtain(k.part("curtain.kitchen", 0.0), "wool.raw", V(-8.30, -4.52), V(-8.30, -5.88), 0.03, 2.26, {"drawn": 0.42, "seed": 2.0})
	k.put("curtain.kitchen", Transform3D.IDENTITY)
	_range(z, k, host)
	_dumplings(z, k, host)
	_churns(z, k, host)
	_larder(k)
	_flour(k)
	_block(k)
	# the shelves: a bowl for everybody, and nine for guests
	for y: float in [0.92, 1.34, 1.76, 2.18]:
		k.bx("n.beam", X0, y - 0.04, -10.6, X0 + 0.36, y, -4.3, 0.008, "w")
		for zz: float in [-10.5, -8.5, -6.45, -4.4]:
			k.bx("n.beam", X0, y - 0.20, zz - 0.03, X0 + 0.26, y - 0.04, zz + 0.03, 0.006, "wt")
	k.sol_box(X0, 0.74, -10.6, X0 + 0.36, 2.55, -4.3)
	for r in 2:
		for j in 36:
			k.put(P.bowl(k, "n.beam", 0.068), k.at(W(X0 + 0.11 + 0.15 * (j % 2), 1.34 + 0.42 * r, -10.42 + 0.168 * j)))
	for j in 14:
		var big := j % 3 == 0
		k.put(Beds.jar(k, 0.135 if big else 0.10, 0.34 if big else 0.25, "n.bas.b", 1 if j % 2 == 0 else 0), k.at(W(X0 + 0.18, 2.18, -10.3 + 0.445 * j), j * 1.7))
	for j in 9:      # the guests' own, which are of silver, and which nobody has washed for some time
		k.put(P.bowl(k, "n.gilt2", 0.062), k.at(W(X0 + 0.18, 0.92, -10.3 + 0.30 * j)))
	for q: Array in [[-6.9, 0.16], [-6.45, 0.13], [-5.4, 0.18], [-4.75, 0.12]]:
		k.put(Beds.pot(k, q[1], "copper" if q[1] > 0.15 else "n.iron2", true), k.at(W(X0 + 0.20, 0.92, q[0]), h1(int(q[0] * 10.0), 2) * 3.0))
	# where the five sit who eat where it is warm
	k.put(P.lowtable(k, 1.9, 0.5, 0.36), k.at(W(-15.5, 0.0, -10.15), PI * 0.5))
	k.sol_box(-15.76, 0.0, -11.1, -15.24, 0.36, -9.2)
	for q: Array in [[-15.62, -10.83, "n.beam"], [-15.62, -10.15, "n.beam"], [-15.62, -9.47, "n.beam"], [-15.38, -10.52, "n.beam"], [-15.38, -9.78, "n.gilt2"]]:
		k.put(P.bowl(k, q[2], 0.068), k.at(W(q[0], 0.362, q[1])))
	k.put(O.lantern(k, 0.95, 0.17, 0.36, "p.oil"), k.at(W(-17.7, H - 0.02, -7.0)))
	k.put(O.lantern(k, 1.35, 0.16, 0.34, "p.oil"), k.at(W(-10.3, H - 0.02, -2.4)))
	k.put(O.lantern(k, 1.05, 0.16, 0.34, "p.oil"), k.at(W(-15.16, H - 0.02, -9.9)))
	k.put(O.lantern(k, 1.25, 0.16, 0.34, "p.oil"), k.at(W(-17.55, H - 0.02, -2.65)))      # (by the yard door: one sees what one is carrying in)
	k.pop()
	z.call("omni", Q(-17.7, 2.72, -7.0), WARM, 2.1, 7.5, {"att": 1.0, "fog": 0.3, "spec": 0.15})
	z.call("omni", Q(-10.3, 2.26, -2.4), WARM, 2.7, 10.5, {"att": 1.0, "fog": 0.3, "spec": 0.12, "shadow": true, "size": 0.02})
	z.call("omni", Q(-15.16, 2.58, -9.9), WARM, 2.4, 8.5, {"att": 1.0, "fog": 0.3, "spec": 0.12, "shadow": true, "size": 0.02})
	z.call("omni", Q(-17.55, 2.36, -2.65), WARM, 1.7, 6.5, {"att": 1.0, "fog": 0.3, "spec": 0.12, "nogi": true, "name": "YardDoor"})
	z.call("probe", Q(-13.7, 2.1, -5.7), W(11.0, 4.7, 11.8), {"off": W(1.8, 0.1, 2.6), "k": 0.6})


## one fire and two pots. The guests' is of copper, and is polished; the house's is not
static func _range(z: Node3D, k: Kit, host: Node) -> void:
	k.push(k.at(W(RX, 0, RZ)))
	k.taper("clay", rect(-1.78, -0.68, 1.78, 0.68), 0.0, rect(-1.70, -0.60, 1.70, 0.60), 0.74, {"bot": false})
	k.bx("clay.soot", -1.76, 0.74, -0.66, 1.76, 0.82, 0.66, 0.025, "")
	k.sol_box(-1.78, 0.0, -0.68, 1.78, 0.82, 0.68)
	for x: float in [-0.92, 0.62]:      # the stokeholes: each a mouth of clay a forearm deep
		for j in 11:
			var a0 := PI * j / 11.0
			var a1 := PI * (j + 1) / 11.0
			O.slab(k, "clay", PackedVector2Array([V(x + cos(a0) * 0.235, 0.29 + sin(a0) * 0.225), V(x + cos(a0) * 0.36, 0.29 + sin(a0) * 0.35), V(x + cos(a1) * 0.36, 0.29 + sin(a1) * 0.35), V(x + cos(a1) * 0.235, 0.29 + sin(a1) * 0.225)]), 0.62, 0.90)
		for s: float in [-1.0, 1.0]:
			k.bx("clay", x + minf(s * 0.235, s * 0.36), 0.0, 0.62, x + maxf(s * 0.235, s * 0.36), 0.292, 0.90, 0.012, "bt")
			k.bx("clay.soot", x + minf(s * 0.232, s * 0.236), 0.09, 0.62, x + maxf(s * 0.232, s * 0.236), 0.30, 0.896, 0.0, "bt")
		k.bx("n.tar", x - 0.236, 0.09, 0.688, x + 0.236, 0.515, 0.694, 0.0, "nb")
		k.bx("clay.soot", x - 0.30, 0.0, 0.62, x + 0.30, 0.088, 0.985, 0.02, "b")
		for j in 17:      # embers, and two cakes that are not yet
			var a := j * 2.39996
			var d := 0.045 * sqrt(j + 0.4)
			k.ball("g.ember" if j % 6 != 5 else "n.tar", W(x + cos(a) * d * 1.05, 0.100 + 0.030 * (1.0 - d / 0.19), 0.790 + sin(a) * d * 0.48), 0.030 + 0.012 * h1(j, 41), 7, 0.8)
		k.put(_cake(k), Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, -0.9), W(x + 0.07, 0.155, 0.745)))
		for j in 5:
			k.put(O.flame(k, 0.050 + 0.018 * (j % 2), 0.20 + 0.09 * h1(j, 43 + int(x * 10.0))), k.at(W(x - 0.15 + 0.075 * j, 0.125, 0.785 + 0.030 * (j % 2))))
		k.push(k.at(W(x, 0.0, 1.10)))      # what has been raked out
		Beds.spill(k, "ashen", rect(-1.0, -0.42, 1.0, 1.0), 0.0052)
		k.lathe("ash", PackedVector2Array([V(0.27, 0.0), V(0.22, 0.020), V(0.12, 0.052), V(0.0, 0.066)]), 15)
		for j in 5:
			k.ball("n.tar" if j % 2 == 0 else "g.ember", W(-0.13 + 0.065 * j, 0.058 - 0.016 * absf(j - 2.0), 0.035 * (j % 2)), 0.017, 6, 0.8)
		k.pop()
		for j in 3:      # the cakes that are next
			k.put(_cake(k), Transform3D(Basis(Vector3.UP, j * 1.1) * Basis(Vector3.RIGHT, 0.12 * j), W(x + 0.50 + 0.05 * j, 0.02 + 0.045 * j, 0.86)))
	k.tube("n.iron", PackedVector3Array([W(-0.36, 0.86, 0.72), W(-0.20, 0.02, 1.02)]), 0.009, 6, true)      # (the rake)
	k.bx("n.iron", -0.29, 0.0, 1.005, -0.11, 0.055, 1.025, 0.003, "")
	# the other side: a board as long as the fire, a balance, nine measures, and the sack that is open
	k.bx("n.cut", -1.78, 0.770, -1.04, 1.78, 0.830, -0.655, 0.012, "s")
	for x: float in [-1.6, -0.55, 0.55, 1.6]:
		k.bx("n.cut", x - 0.06, 0.52, -0.94, x + 0.06, 0.770, -0.655, 0.01, "st")
	k.sol_box(-1.78, 0.50, -1.04, 1.78, 0.83, -0.68)
	for j in 9:
		k.put(P.bowl(k, "n.beam" if j < 8 else "n.gilt2", 0.068), k.at(W(-1.62 + 0.165 * j, 0.832, -0.86 - 0.03 * (j % 2))))
	k.tube("n.iron", PackedVector3Array([W(0.95, 2.30, -0.86), W(0.95, 1.66, -0.86)]), 0.006, 5)      # (it hangs from the hood)
	k.tube("n.brz", PackedVector3Array([W(0.62, 1.625, -0.86), W(0.95, 1.655, -0.86), W(1.28, 1.685, -0.86)]), [0.006, 0.011, 0.006], 7, true)
	for q: Array in [[0.62, 1.625, 1.07], [1.28, 1.685, 1.13]]:
		for j in 3:
			k.tube("n.iron", PackedVector3Array([W(q[0], q[1], -0.86), W(float(q[0]) + 0.105 * cos(TAU * j / 3.0), q[2], -0.86 + 0.105 * sin(TAU * j / 3.0))]), 0.0022, 4)
		k.push(k.at(W(q[0], q[2], -0.86)))
		k.lathe("n.brz", PackedVector2Array([V(0.0, -0.030), V(0.060, -0.024), V(0.112, 0.0), V(0.108, 0.002), V(0.058, -0.019), V(0.0, -0.025)]), 20)
		k.pop()
	k.push(k.at(W(0.62, 1.045, -0.86)))
	k.lathe("n.wax", PackedVector2Array([V(0.080, 0.0), V(0.045, 0.030), V(0.0, 0.044)]), 13)
	k.pop()
	k.bx("n.iron", 1.255, 1.105, -0.885, 1.305, 1.165, -0.835, 0.006, "")
	for q: Array in [[-0.92, 0.33, "copper"], [0.62, 0.52, "n.iron2"]]:
		var r: float = q[1]
		k.lathe_at("n.iron", V(q[0], 0.0), PackedVector2Array([V(r * 1.02, 0.822), V(r * 1.02, 0.840), V(r * 0.80, 0.840)]), 30)
		k.put(Beds.pot(k, r, q[2]), k.at(W(q[0], 0.80, 0.0), 0.4))
		k.put(Beds.broth(k, "n.wax" if r < 0.4 else "n.dung"), Transform3D(Basis.IDENTITY.scaled(W(r * 1.58, 1.0, r * 1.58)), W(q[0], 0.80 + r * 1.36 - 0.075, 0.0)))
	k.push(k.at(W(1.42, 0.82, 0.10), 0.7))      # and what they drink all day
	k.lathe("copper", PackedVector2Array([V(0.0, 0.0), V(0.12, 0.0), V(0.16, 0.05), V(0.15, 0.13), V(0.08, 0.19), V(0.085, 0.20), V(0.02, 0.23), V(0.02, 0.25), V(0.0, 0.255)]), 22)
	k.tube("copper", PackedVector3Array([W(0.13, 0.07, 0), W(0.20, 0.11, 0), W(0.225, 0.19, 0)]), [0.020, 0.014, 0.010], 8, true)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.11, 0.15, 0), W(-0.11, 0.31, 0), W(0.11, 0.31, 0), W(0.11, 0.15, 0)]), 0.07, 5), 0.007, 6)
	k.pop()
	# the hood, and what hangs along it
	_funnel(k, Rect2(-1.95, -0.86, 3.9, 1.72), 2.42, Rect2(-0.55, -0.45, 1.1, 0.9), 4.4, "clay", "clay.soot")
	k.bx("n.beam", -2.02, 2.30, 0.80, 2.02, 2.44, 0.94, 0.014, "")
	k.bx("n.beam", -2.02, 2.30, -0.94, 2.02, 2.44, -0.80, 0.014, "")
	for x: float in [-2.02, 1.90]:
		k.bx("n.beam", x, 2.30, -0.94, x + 0.12, 2.44, 0.94, 0.014, "")
	for x: float in [-1.90, 1.90]:
		for zz: float in [-0.87, 0.87]:
			k.tube("n.iron", PackedVector3Array([W(x, 2.40, zz), W(x, 4.4, zz)]), 0.012, 6)
	for j in 6:      # ladles, a sieve, a hook with nothing on it
		var x := -1.55 + 0.32 * j
		k.tube("n.iron", PackedVector3Array([W(x, 2.36, 0.94), W(x, 2.35, 0.985), W(x, 2.385, 0.99)]), 0.006, 5, true)
		if j == 4:
			continue
		k.tube("n.iron2", PackedVector3Array([W(x, 2.36, 0.98), W(x + 0.004, 1.92 - 0.03 * (j % 3), 0.98)]), 0.006, 6, true)
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.5), W(x, 1.88 - 0.03 * (j % 3), 0.99)))
		k.lathe("n.iron2", PackedVector2Array([V(0.0, -0.035), V(0.030, -0.028), V(0.052, 0.0), V(0.054, 0.012), V(0.047, 0.004), V(0.028, -0.020), V(0.0, -0.027)]), 16)
		k.pop()
	k.pop()
	for x: float in [-0.92, 0.62]:      # (out of each mouth, over the floor and as far as the wall: who stands before it stands on that wall as well)
		z.call("spot", Q(RX + x, 0.30, RZ + 0.69), Q(RX + x - 0.12, 0.24, RZ + 2.6), Color(1.0, 0.60, 0.28), 7.5, 9.5, 68.0, {"att": 1.1, "fog": 0.35, "spec": 0.12, "edge": 0.75, "shadow": true, "size": 0.06, "casts": 0xFFFFF})
	z.call("omni", Q(RX - 0.15, 1.05, RZ + 1.25), FIRE, 1.5, 9.0, {"att": 1.0, "fog": 0.25, "spec": 0.0})
	P.steam(z, "PotGuests", Q(RX - 0.92, 1.22, RZ), 0.42, 1.15, {"opacity": 0.22, "energy": 0.10})
	P.steam(z, "PotHouse", Q(RX + 0.62, 1.46, RZ), 0.66, 1.0, {"opacity": 0.26, "energy": 0.10})
	z.call("use", Q(RX - 0.92, 1.22, RZ + 0.45), "Taste it", func(_c: Dictionary) -> bool:
		host.call("sound", "bowl", z.transform * Q(RX - 0.92, 1.2, RZ), 0.6)
		host.call("toast", "The guests' pot", "Mutton, turnips, and a leaf that one cannot quite place.\n\nThe cook watches one swallow, and counts something on her fingers, and stops at eight. *It is only soup,* she says.", 7.0)
		return true, {"kind": "use", "reach": 1.9, "name": "The copper pot", "sub": "For whoever comes to the gate"})
	z.call("use", Q(RX + 0.62, 1.42, RZ + 0.55), "Taste it", func(_c: Dictionary) -> bool:
		host.call("sound", "bowl", z.transform * Q(RX + 0.6, 1.4, RZ), 0.6)
		host.call("toast", "The house's pot", "Mutton, turnips, and the same leaf. It is the same soup.\n\n*Of course it is the same soup,* says the cook. *Do you think that I have two hands?*", 7.0)
		return true, {"kind": "use", "reach": 1.9, "name": "The black pot", "sub": "For the house"})


## a cake of what the yaks leave, dried on a wall: it is what they burn (part)
static func _cake(k: Kit) -> String:
	if not k.has_part("dungcake"):
		k.part("dungcake", 0.0).lathe("n.dung", PackedVector2Array([V(0.0, 0.0), V(0.095, 0.0), V(0.115, 0.012), V(0.112, 0.034), V(0.085, 0.046), V(0.0, 0.040)]), 13)
	return "dungcake"


## nine trays, and nine to a tray
static func _dumplings(z: Node3D, k: Kit, host: Node) -> void:
	const TX := -11.9
	const TZ := -10.72
	k.bx("n.beam", TX - 2.45, 0.80, TZ - 0.44, TX + 2.45, 0.86, TZ + 0.44, 0.014)
	for x: float in [-2.2, 0.0, 2.2]:
		for s: float in [-0.34, 0.34]:
			k.bx("n.beam", TX + x - 0.05, 0.0, TZ + s - 0.05, TX + x + 0.05, 0.80, TZ + s + 0.05, 0.01, "tb")
	k.sol_box(TX - 2.45, 0.0, TZ - 0.44, TX + 2.45, 0.86, TZ + 0.44)
	if not k.has_part("dumpling9"):
		var p := k.part("dumpling9", 0.0)
		var rows: Array = []
		for q: Array in [[1.0, 0.0], [1.04, 0.10], [0.93, 0.42], [0.62, 0.72], [0.30, 0.88], [0.20, 1.0], [0.06, 0.94]]:
			var row := PackedVector3Array()
			for c in 31:
				var a := TAU * c / 30.0
				var pl := 0.09 * sin(a * 10.0 + float(q[1]) * 3.0) * smoothstep(0.35, 0.85, float(q[1]))
				row.append(W(cos(a), 0, sin(a)) * 0.036 * (float(q[0]) + pl) + W(0, 0.044 * float(q[1]), 0))
			rows.append(row)
		p.sheet("n.wax", rows, true, -1.0)
	if not k.has_part("caketray"):
		var p := k.part("caketray", 0.0)
		p.lathe("n.pale", PackedVector2Array([V(0.0, 0.002), V(0.205, 0.0), V(0.212, 0.030), V(0.200, 0.030), V(0.196, 0.012), V(0.0, 0.013)]), 26)
	for t in 9:
		var c := W(TX - 2.12 + 0.53 * t, 0.86, TZ - 0.13 + (0.22 if t % 2 == 1 else 0.0))
		k.put("caketray", k.at(c))
		for j in 9:
			var a := TAU * j / 8.0
			var d := 0.128 if j < 8 else 0.0
			k.put("dumpling9", Transform3D(Basis(Vector3.UP, j * 2.1 + t).scaled(Vector3.ONE * (0.96 + 0.10 * h1(t * 9 + j, 3))), c + W(cos(a) * d, 0.013, sin(a) * d)))
	# the knives: eight, and where the ninth goes
	k.push(k.at(W(TX, 1.72, -11.4)))
	k.bx("n.tar", -1.05, -0.30, 0.0, 1.05, 0.30, 0.03, 0.010, "n")
	for j in 9:
		var x := -0.88 + 0.22 * j
		var l: float = 0.16 + 0.030 * [2, 5, 1, 4, 3, 0, 6, 2, 7][j]
		var bl := PackedVector2Array([V(x - 0.022, 0.10), V(x - 0.024, 0.10 - l * 0.7), V(x + 0.020, 0.10 - l), V(x + 0.024, 0.10)])
		if j == 8:
			O.slab(k, "n.pale", bl, 0.03, 0.0306)      # (only where it has kept the board clean)
			O.slab(k, "n.pale", PackedVector2Array([V(x - 0.017, 0.24), V(x - 0.017, 0.10), V(x + 0.017, 0.10), V(x + 0.017, 0.24)]), 0.03, 0.0306)
			continue
		O.slab(k, "n.plate", bl, 0.040, 0.0435)
		O.slab(k, "n.lac", PackedVector2Array([V(x - 0.017, 0.24), V(x - 0.017, 0.10), V(x + 0.017, 0.10), V(x + 0.017, 0.24)]), 0.034, 0.052)
		k.tube("n.iron", PackedVector3Array([W(x, 0.215, 0.03), W(x, 0.215, 0.066)]), 0.005, 5, true)
	k.pop()
	Beds.hood(k, k.at(W(TX, 4.38, TZ + 0.25)), 1.55, 0.34)
	z.call("spot", Q(TX, 2.62, TZ + 0.25), Q(TX, 0.86, TZ - 0.05), WARM, 5.0, 5.6, 72.0, {"att": 0.9, "fog": 0.25, "spec": 0.1, "edge": 1.7, "shadow": true, "size": 0.05})
	var st := {"n": 0}
	z.call("use", Q(TX + 0.3, 0.95, TZ + 0.30), "Have a dumpling", func(_c: Dictionary) -> bool:
		st["n"] = int(st["n"]) + 1
		if int(st["n"]) == 9:
			host.call("give", "pin", 1)
			host.call("pass_time", 1.0, "It has a button in it", "So one washes up. It is the rule. There are seventy-two bowls, and a pot.\n\nThe button is of horn, and has somebody's thread on it still.", Callable())
		elif int(st["n"]) < 9:
			host.call("give", "dumpling", 1)
			host.call("sound", "cloth", z.transform * Q(TX, 0.9, TZ), 0.3)
		else:
			host.call("toast", "The cook", "*That will do,* she says.", 3.0)
		return true, {"kind": "take", "reach": 1.9, "name": "Nine to a tray", "sub": "One of the nine has a button in it"})


## butter tea takes three hundred strokes
static func _churns(z: Node3D, k: Kit, host: Node) -> void:
	if not k.has_part("churn9"):
		var p := k.part("churn9", 0.0)
		p.lathe("n.beam", PackedVector2Array([V(0.0, 0.0), V(0.150, 0.0), V(0.152, 0.02), V(0.118, 0.98), V(0.118, 0.98), V(0.100, 0.98), V(0.100, 0.94), V(0.0, 0.93)]), 22)
		for y: float in [0.06, 0.34, 0.62, 0.93]:
			var r := lerpf(0.152, 0.118, y / 0.98) + 0.002
			p.lathe("n.giltb", PackedVector2Array([V(r, y - 0.022), V(r + 0.004, y - 0.018), V(r + 0.003, y + 0.018), V(r - 0.001, y + 0.022)]), 22)
		for s: float in [-1.0, 1.0]:
			p.tube("n.rope", Kit.bend(PackedVector3Array([W(s * 0.11, 0.86, -0.05), W(s * 0.18, 0.80, -0.05), W(s * 0.18, 0.80, 0.05), W(s * 0.11, 0.86, 0.05)]), 0.03, 3), 0.009, 5)
	for j in 3:
		var p := W(-15.42 + 0.62 * j, 0.0, -0.52 - 0.10 * (j % 2))
		k.put("churn9", k.at(p, j * 0.8))
		k.sol_cyl(p, 0.16, 1.0)
		if j != 1:
			k.tube("n.pale", PackedVector3Array([p + W(0, 0.90, 0), p + W(0.01, 1.22, 0.0)]), 0.014, 7, true)
			k.ball("n.pale", p + W(0.01, 1.23, 0), 0.026, 9)
	var q := Kit.new()
	q.tube("n.pale", PackedVector3Array([W(0, -0.60, 0), W(0, 0.34, 0)]), 0.014, 7, true)
	q.ball("n.pale", W(0, 0.35, 0), 0.027, 9)
	var foot := Q(-14.80, 0.92, -0.62)
	var n: Node3D = z.call("mover", "Churn", q, Transform3D(Basis.IDENTITY, foot))
	var st := {"t": 9.0, "n": 0}
	z.call("tick", func(dt: float) -> void:
		if float(st["t"]) > 4.0:
			return
		st["t"] = float(st["t"]) + dt
		n.transform = Transform3D(Basis.IDENTITY, foot + W(0, 0.20 * absf(sin(float(st["t"]) * PI * 1.25)) if float(st["t"]) < 4.0 else 0.0, 0)))
	z.call("use", foot + W(0, 0.25, 0), "Churn", func(_c: Dictionary) -> bool:
		if float(st["t"]) < 3.6:
			return true
		st["t"] = 0.0
		st["n"] = int(st["n"]) + 1
		host.call("sound", "churn", z.transform * foot, 0.8)
		if int(st["n"]) == 3:
			host.call("give", "cup", 1)
			host.call("toast", "Butter tea", "Three hundred strokes. It has salt in it, and a film on it, and it is the first thing in this house that has been simply warm.", 6.0)
		return true, {"kind": "use", "reach": 1.8, "name": "A churn", "sub": "Tea, butter, salt, and somebody's arm"})


## what they live on, against the south wall and in the corner by the door
static func _larder(k: Kit) -> void:
	for q: Array in LYING:
		k.put(Beds.sack(k, int(q[4]) % 3), Transform3D(Basis(Vector3.UP, q[3]), W(q[0], q[1], q[2])))
	k.sol_box(-10.55, 0.0, -2.35, -8.4, 0.95, -0.02)
	if not k.has_part("butterhide"):      # butter, sewn into a skin with the hair inside
		var p := k.part("butterhide", 0.0)
		p.push(Transform3D(Basis.IDENTITY.scaled(W(1.16, 0.78, 0.94)), W(0, 0.142, 0)))
		p.ball("n.hide", Vector3.ZERO, 0.19, 18)
		p.pop()
		var seam := PackedVector3Array()
		for c in 13:
			var a := PI * (0.08 + 0.84 * c / 12.0)
			seam.append(W(cos(a) * 0.222, 0.142 + sin(a) * 0.150, 0.012 * sin(c * 2.6)))
		p.tube("n.rope", seam, 0.006, 5)
	for j in 6:
		k.put("butterhide", k.at(W(-11.15 - 0.48 * (j % 3), 0.28 * int(j / 3.0), -0.32 - 0.03 * (j % 2)), 0.2 * j))
	k.sol_box(-12.4, 0.0, -0.6, -10.85, 0.62, 0.0)
	for j in 2:      # water, from the first of the nine basins, a step from the fire
		k.put(Beds.keg(k, 0.34, 0.88, "n.beam", "n.iron"), k.at(W(-16.72, 0.0, -5.22 - 0.80 * j)))
		k.sol_cyl(W(-16.72, 0.0, -5.22 - 0.80 * j), 0.36, 0.9)
	k.put(Beds.jar(k, 0.21, 0.52, "n.bas.b", 1), k.at(W(-13.62, 0.0, -0.36)))      # salt
	k.sol_cyl(W(-13.62, 0.0, -0.36), 0.2, 0.5)
	for j in 8:      # tea, in bricks, and one of them begun
		k.bx("n.hide" if j != 7 else "n.tar", -13.22 + 0.02 * (j % 2), 0.045 * j, -0.42, -12.94 + 0.02 * (j % 2) - (0.0 if j < 7 else 0.12), 0.045 * j + 0.043, -0.22, 0.004, "")
	k.sol_box(-13.24, 0.0, -0.44, -12.90, 0.37, -0.20)
	# what they burn, by the door it came in by: wood, a man's height to the shoulder; and what the yaks leave, which is most of it
	_wood(k)
	for r in 24:
		for c in 6:
			k.put(_cake(k), Transform3D(Basis(Vector3.UP, h1(r * 16 + c, 4) * 6.0) * Basis(Vector3.RIGHT, 0.05 * (h1(r * 16 + c, 6) - 0.5)), W(-17.10 + 0.222 * c + 0.04 * (r % 2) + 0.02 * (h1(c, r) - 0.5), 0.046 * r, -0.16 - 0.03 * (h1(c, r + 40) - 0.5))))
	k.sol_box(-17.24, 0.0, -0.32, -15.82, 1.10, 0.0)


## split logs between two stakes, their ends to the room: 1.5 m long and 1.2 m high
static func _wood(k: Kit) -> void:
	if not k.has_part("log9.0"):
		for t in 3:
			var p := k.part("log9.%d" % t, 0.0)
			var sh: Array = [[0.062, 9, TAU], [0.050, 8, TAU], [0.086, 5, PI]][t]
			var ring := PackedVector2Array()
			var n: int = sh[1]
			for c in n + (1 if t == 2 else 0):
				var a: float = float(sh[2]) * c / n
				var r: float = float(sh[0]) * (1.0 + 0.08 * sin(a * 3.0 + t))
				ring.append(V(cos(a) * r, sin(a) * r - (0.03 if t == 2 else 0.0)))
			O.slab(p, "n.beam", ring, -0.21, 0.205, {"top": false, "bot": false})
			O.slab(p, "n.pale", ring, 0.200, 0.2062)
	var id := 0
	var y := 0.058
	for r in 11:
		for c in 12:
			id += 1
			var x := -18.82 + 0.120 * c + 0.055 * (r % 2)
			if x > -17.44:
				continue
			var t := int(h1(id, 51) * 2.99)
			var turn := h1(id, 52) * TAU if t < 2 else 0.4 * (h1(id, 52) - 0.5) + (PI if r % 2 == 0 else 0.0)
			k.put("log9.%d" % t, Transform3D(Basis(Vector3.BACK, turn), W(x + 0.012 * (h1(id, 53) - 0.5), y, -0.225 - 0.045 * h1(id, 54))) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
		y += 0.103
	for x: float in [-18.93, -17.40]:
		k.bx("n.tar", x - 0.035, 0.0, -0.33, x + 0.035, 1.32, -0.26, 0.008, "b")
	k.sol_box(-18.97, 0.0, -0.47, -17.36, 1.22, 0.0)


## THE WAY OUT TO THE YARD, and it is barred on this side. Beside it a flap for the ash (outside there is a chute under it)
static func _yard(z: Node3D, k: Kit, host: Node) -> void:
	k.push(k.at(W(-19.0, 0.0, YARD[0]), PI * 0.5))
	for j in 5:
		var x := -0.70 + 0.28 * j
		k.bx("n.beam", x + 0.004, 0.012, -0.215, x + 0.276, 2.10, -0.165, 0.007, "n")
	for y: float in [0.34, 1.76]:
		k.bx("n.iron", -0.66, y - 0.035, -0.166, 0.60, y + 0.035, -0.157, 0.003, "n")
		for j in 9:
			k.ball("n.iron2", W(-0.60 + 0.14 * j, y, -0.156), 0.011, 6, 0.6)
	for s: float in [-1.0, 1.0]:      # the hooks, and what lies in them
		k.tube("n.iron", Kit.bend(PackedVector3Array([W(s * 0.84, 1.10, 0.0), W(s * 0.84, 1.02, 0.10), W(s * 0.84, 1.02, 0.17), W(s * 0.84, 1.22, 0.17)]), 0.04, 4), 0.017, 7, true)
	k.bx("n.tar", -1.02, 1.040, 0.012, 1.02, 1.185, 0.142, 0.016, "")
	k.bx("n.giltb", -1.022, 1.10, 0.140, 1.022, 1.112, 0.1465, 0.0, "n")
	k.push(k.at(W(0.08, 0.0, -0.16)))      # what has blown in under it
	k.lathe("flour", PackedVector2Array([V(0.40, 0.004), V(0.30, 0.016), V(0.14, 0.030), V(0.0, 0.034)]), 17, 0.0, PI)
	k.pop()
	k.pop()
	k.push(k.at(W(-19.0, 0.0, ASH[0]), PI * 0.5))
	k.bx("n.iron2", -0.300, 0.23, -0.100, 0.300, 0.805, -0.085, 0.004, "n")
	for y: float in [0.33, 0.70]:
		k.bx("n.iron", -0.290, y - 0.02, -0.086, 0.290, y + 0.02, -0.078, 0.002, "n")
	k.tube("n.iron", PackedVector3Array([W(-0.30, 0.80, -0.078), W(0.30, 0.80, -0.078)]), 0.012, 7, true)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.06, 0.40, -0.08), W(-0.06, 0.40, -0.03), W(0.06, 0.40, -0.03), W(0.06, 0.40, -0.08)]), 0.02, 4), 0.008, 6)
	k.bx("ash", -0.29, 0.221, -0.080, 0.29, 0.234, 0.0, 0.004, "b")
	k.push(k.at(W(0.05, 0.0, 0.34)))
	Beds.spill(k, "ashen", rect(-0.95, -0.34, 0.95, 0.95), 0.0056)
	k.lathe("ash", PackedVector2Array([V(0.34, 0.0), V(0.27, 0.016), V(0.12, 0.040), V(0.0, 0.050)]), 15)
	k.pop()
	k.put(Beds.pot(k, 0.20, "n.iron2"), k.at(W(0.58, 0.0, 0.30), 0.6))
	k.push(k.at(W(0.58, 0.24, 0.30)))
	k.lathe("ash", PackedVector2Array([V(0.165, 0.0), V(0.10, 0.038), V(0.0, 0.058)]), 13)
	k.pop()
	k.tube("n.pale", PackedVector3Array([W(0.62, 0.27, 0.32), W(0.72, 0.92, 0.06)]), 0.013, 6, true)
	k.sol_cyl(W(0.58, 0.0, 0.30), 0.20, 0.3)
	k.pop()
	z.call("use", Q(-18.86, 1.12, float(YARD[0])), "Lift the bar", func(_c: Dictionary) -> bool:
		host.call("sound", "wood", z.transform * Q(-18.9, 1.1, float(YARD[0])), 0.7)
		host.call("toast", "The yard door", "It is as heavy as a person, and does not come out of its hooks. Wood comes in by it on *Firaiḍē*, and ash goes out.\n\n*You are not wood,* says the cook, without turning round. *I should not like to have to think which you are.*", 7.0)
		return true, {"kind": "use", "reach": 1.8, "name": "A door with a beam across it", "sub": "The beam is on this side"})


## THE HATCH to the chant hall: they eat where they sing. What stands in it is for whoever is late, and there is always a ninth bowl, upside down
static func _hatch(z: Node3D, k: Kit) -> void:
	var c: float = HATCH[0]
	var y: float = HATCH[2]
	k.bx("n.beam", -8.62, y - 0.045, c - 0.60, -8.38, y + 0.004, c + 0.60, 0.010, "e")
	k.bx("n.beam", -7.02, y - 0.004, c - 0.52, -6.76, y + 0.040, c + 0.52, 0.010, "w")
	for j in 9:
		var at := W(-8.16 + 0.20 * (j % 4), y + 0.005, c - 0.30 + 0.21 * int(j / 4.0))
		if j < 8:
			k.put(P.bowl(k, "n.beam", 0.075), k.at(at))
			k.push(k.at(at + W(0, 0.034, 0)))
			k.lathe("n.wax", PackedVector2Array([V(0.062, 0.0), V(0.034, 0.012), V(0.0, 0.016)]), 11)
			k.pop()
		else:
			k.put(P.bowl(k, "n.beam", 0.075), Transform3D(Basis(Vector3.RIGHT, PI), W(-7.25, y + 0.046, c + 0.28)))
	O.light_butter(k, W(-7.55, y + 0.005, c + 0.36), 0.0, 0.9)
	# its shutter, let up on two chains: whoever goes by goes under it
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -1.42), W(-6.985, y + 1.05, c)))
	k.bx("n.lac", -0.56, -0.86, -0.018, 0.56, 0.0, 0.018, 0.008, "")
	k.bx("n.giltb", -0.545, -0.845, 0.017, 0.545, -0.825, 0.0205, 0.0, "n")
	k.bx("n.giltb", -0.545, -0.845, -0.0205, 0.545, -0.825, -0.017, 0.0, "s")
	k.pop()
	for s: float in [-0.50, 0.50]:
		k.tube("n.iron", PackedVector3Array([W(-6.985, y + 1.78, c + s), W(-6.985 + 0.84 * sin(1.42), y + 1.05 - 0.84 * cos(1.42) + 0.02, c + s)]), 0.006, 5, true)
		k.ball("n.iron", W(-6.985, y + 1.78, c + s), 0.024, 8, 0.8)
	z.call("omni", Q(-7.55, y + 0.30, c + 0.20), Color(1.0, 0.74, 0.42), 0.85, 3.2, {"att": 1.0, "fog": 0.3, "spec": 0.0})
	# and on the kitchen's side a light between it and the door, or that whole wall is a black one
	k.bx("n.iron", -8.64, 2.00, -7.31, -8.38, 2.015, -7.09, 0.003, "e")      # (over the door's leaf, which stands here when it is open)
	for s: float in [-0.10, 0.10]:
		k.tube("n.iron", PackedVector3Array([W(-8.39, 2.36, -7.20 + s), W(-8.44, 2.35, -7.20 + s), W(-8.63, 2.012, -7.20 + s)]), 0.006, 6, true)
	O.light_butter(k, W(-8.535, 2.015, -7.20), 0.0, 1.0)
	z.call("omni", Q(-8.84, 2.30, -7.20), WARM, 1.6, 5.4, {"att": 1.1, "fog": 0.15, "spec": 0.1, "nogi": true})


# what the smoke of forty years has made of the walls, and what is drawn on them with flour at the turn of the year, dot by dot with a thumb: a scorpion, so that
# nobody chokes; jars, so that there is something in them; yaks. And the wheel, of which each of them learned as a child how many spokes it has. In the morning
# somebody has always put in the ninth, in one stroke
static func _flour(k: Kit) -> void:
	if not k.has_part("flourdot"):
		k.part("flourdot", 26.0).lathe_z("flour", Vector3.ZERO, 1.0, 0.07, 9)
	var n := [0]
	var dot := func(at: Transform3D, x: float, y: float, r: float) -> void:
		n[0] = int(n[0]) + 1
		var i: int = n[0]
		var b := Basis(Vector3.BACK, TAU * h1(i, 71)) * Basis.from_scale(W(r * lerpf(0.85, 1.20, h1(i, 72)), r * lerpf(0.80, 1.05, h1(i, 73)), r))
		k.put("flourdot", at * Transform3D(b, W(x + 0.006 * (h1(i, 74) - 0.5), y + 0.006 * (h1(i, 75) - 0.5), 0.0)))
	# a row of threes round all four walls, under the beams
	for q: Array in [[W(-19.0, 0, 0), PI * 0.5, 0.4, 11.0], [W(-19.0, 0, -11.4), 0.0, 0.4, 10.2], [W(-8.4, 0, -11.4), -PI * 0.5, 0.4, 11.0], [W(-8.4, 0, 0), PI, 0.4, 10.2]]:
		var at := Transform3D(Basis(Vector3.UP, q[1]), q[0]) * Transform3D(Basis.IDENTITY, W(0, 0, 0.002))
		if q[1] == PI * 0.5:
			at = Transform3D(Basis(Vector3.UP, PI * 0.5), W(-19.0 + 0.002, 0, 0.0))      # (its own x runs north)
		for j in int((float(q[3]) - float(q[2])) / 0.36):
			var x := float(q[2]) + 0.36 * j
			dot.call(at, x, 3.70, 0.020)
			dot.call(at, x + 0.045, 3.62, 0.017)
			dot.call(at, x - 0.045, 3.62, 0.017)
	# the south wall: the wheel, and on its one side a scorpion, on its other the jars
	var s := Transform3D(Basis(Vector3.UP, PI), W(-13.55, 2.42, -0.002))
	for j in 46:
		dot.call(s, cos(TAU * j / 46.0) * 0.80, sin(TAU * j / 46.0) * 0.80, 0.021)
	for j in 36:
		dot.call(s, cos(TAU * j / 36.0) * 0.69, sin(TAU * j / 36.0) * 0.69, 0.012)
	for j in 9:
		dot.call(s, cos(TAU * j / 9.0) * 0.115, sin(TAU * j / 9.0) * 0.115, 0.015)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		for i in 7:
			dot.call(s, cos(a) * (0.19 + 0.072 * i), sin(a) * (0.19 + 0.072 * i), 0.019 - 0.0008 * i)
	var row := PackedVector3Array()
	var row2 := PackedVector3Array()
	for c in 15:
		var t := c / 14.0
		var w := 0.021 * pow(sin(PI * clampf(t * 0.96 + 0.03, 0.0, 1.0)), 0.35) * (1.0 - 0.35 * t)
		var x := 0.012 * sin(t * 5.0)
		row.append(s * W(x - w, lerpf(-0.93, 1.01, t), 0.0016))
		row2.append(s * W(x + w, lerpf(-0.93, 1.01, t), 0.0016))
	k.strip("flour", row, row2, Vector3.FORWARD)
	s = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.35), W(-15.72, 2.52, -0.002))
	for q: Array in [[0.0, 0.30, 0.030], [0.0, 0.225, 0.040], [0.0, 0.135, 0.043], [0.0, 0.045, 0.040], [0.0, -0.04, 0.034], [0.0, -0.115, 0.028]]:
		dot.call(s, q[0], q[1], q[2])
	for c in 9:      # its tail
		var a := -PI * 0.5 + 2.9 * c / 8.0
		dot.call(s, 0.19 + 0.20 * cos(a + PI * 0.5 + 0.55) * -1.0, -0.20 + 0.21 * sin(a) * 1.0, 0.021 - 0.0011 * c)
	for e: float in [-1.0, 1.0]:
		for i in 4:      # the legs, two joints to each
			dot.call(s, e * 0.085, 0.20 - 0.075 * i, 0.012)
			dot.call(s, e * (0.150 + 0.012 * i), 0.215 - 0.095 * i, 0.012)
			dot.call(s, e * (0.205 + 0.014 * i), 0.185 - 0.110 * i, 0.010)
		for q: Array in [[0.085, 0.345, 0.014], [0.150, 0.385, 0.015], [0.205, 0.445, 0.017], [0.215, 0.520, 0.022], [0.180, 0.585, 0.013], [0.245, 0.590, 0.013]]:
			dot.call(s, e * float(q[0]), q[1], q[2])
	for j in 3:
		s = Transform3D(Basis(Vector3.UP, PI), W(-11.72 + 0.62 * j, 2.20 + 0.06 * (j % 2), -0.002))
		var side := [[0.10, 0.0], [0.155, 0.07], [0.180, 0.15], [0.175, 0.235], [0.135, 0.31], [0.085, 0.365], [0.080, 0.425], [0.120, 0.465]]
		for q: Array in side:
			for e: float in [-1.0, 1.0]:
				dot.call(s, e * float(q[0]), q[1], 0.015)
		for x: float in [-0.055, 0.0, 0.055]:
			dot.call(s, x, 0.0, 0.013)
		if j < 2:
			for i in 5:
				dot.call(s, -0.10 + 0.05 * i, 0.150 + 0.02 * (i % 2), 0.013)
			for i in 3:
				dot.call(s, -0.05 + 0.05 * i, 0.54 + 0.06 * (i % 2), 0.012)
	# the north wall, over the trays: eight yaks on their way, against the hand
	for j in 8:
		s = Transform3D(Basis.IDENTITY, W(-14.05 + 0.625 * j, 2.62 + 0.03 * sin(j * 2.4), -11.398))
		for q: Array in [[-0.17, 0.10], [-0.115, 0.165], [-0.045, 0.19], [0.03, 0.175], [0.10, 0.170], [0.165, 0.135], [0.185, 0.06], [-0.175, 0.03], [-0.10, -0.01], [0.10, -0.01], [0.0, -0.02], [0.18, -0.01]]:
			dot.call(s, q[0], q[1], 0.014)
		for q: Array in [[-0.235, 0.115, 0.022], [-0.275, 0.080, 0.014], [-0.245, 0.170, 0.009], [-0.225, 0.200, 0.008], [-0.275, 0.165, 0.009], [-0.295, 0.195, 0.008]]:
			dot.call(s, q[0], q[1], q[2])
		for x: float in [-0.145, -0.075, 0.085, 0.160]:
			dot.call(s, x + 0.012 * sin(j * 3.0 + x * 20.0), -0.065, 0.011)
			dot.call(s, x + 0.020 * sin(j * 3.0 + x * 20.0), -0.115, 0.011)


## where it is cut up; and what hangs over it in the smoke
static func _block(k: Kit) -> void:
	const X0 := -15.9
	const X1 := -12.7
	const Z0 := -2.72
	const Z1 := -1.94
	k.bx("n.pale", X0, 0.795, Z0, X1, 0.86, Z1, 0.014)
	k.bx("n.beam", X0 + 0.10, 0.70, Z0 + 0.08, X1 - 0.10, 0.795, Z1 - 0.08, 0.0, "tb")
	for x: float in [X0 + 0.14, X1 - 0.14]:
		for zz: float in [Z0 + 0.12, Z1 - 0.12]:
			k.bx("n.beam", x - 0.05, 0.0, zz - 0.05, x + 0.05, 0.70, zz + 0.05, 0.01, "tb")
	k.bx("n.beam", X0 + 0.14, 0.20, Z0 + 0.10, X1 - 0.14, 0.235, Z1 - 0.10, 0.006)
	k.sol_box(X0, 0.0, Z0, X1, 0.86, Z1)
	# the block, the cleaver standing in it, and a leg of mutton
	k.push(k.at(W(-15.32, 0.86, -2.34), 0.3))
	k.lathe("n.pale", PackedVector2Array([V(0.0, 0.0), V(0.245, 0.0), V(0.255, 0.02), V(0.250, 0.14), V(0.235, 0.155), V(0.0, 0.148)]), 26)
	k.push(Transform3D(Basis(Vector3.UP, 0.9) * Basis(Vector3.BACK, 0.30), W(-0.12, 0.115, -0.10)))
	O.slab(k, "n.plate", PackedVector2Array([V(-0.012, 0.0), V(0.205, 0.0), V(0.215, 0.105), V(-0.012, 0.112)]), -0.0022, 0.0022)
	O.slab(k, "n.plate", PackedVector2Array([V(0.215, 0.105), V(0.205, 0.0), V(-0.012, 0.0), V(-0.012, 0.112)]), -0.0024, -0.0022)
	k.tube("n.lac", PackedVector3Array([W(-0.005, 0.082, 0.0), W(-0.075, 0.090, 0.0), W(-0.150, 0.088, 0.0)]), [0.013, 0.015, 0.013], 8, true)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -0.55) * Basis(Vector3.BACK, 0.05), W(0.02, 0.215, 0.05)))
	var rows: Array = []
	for q: Array in [[-0.34, 0.012, 0.014], [-0.31, 0.019, 0.018], [-0.24, 0.022, 0.021], [-0.17, 0.034, 0.032], [-0.08, 0.060, 0.052], [0.02, 0.085, 0.066], [0.12, 0.094, 0.068], [0.20, 0.082, 0.060], [0.245, 0.050, 0.040], [0.255, 0.002, 0.002]]:
		var r := PackedVector3Array()
		for c in 19:
			var a := TAU * c / 18.0
			r.append(W(q[0], sin(a) * float(q[2]) * (1.0 + 0.05 * sin(a * 3.0)), cos(a) * float(q[1])))
		rows.append(r)
	k.sheet("n.gum", rows, true, -1.0)
	k.tube("n.bone", PackedVector3Array([W(-0.43, 0.004, 0), W(-0.38, 0.0, 0), W(-0.29, 0.0, 0)]), [0.017, 0.011, 0.012], 9, true)
	k.lathe_at("n.wax", V(0.02, 0.0), PackedVector2Array([V(0.075, 0.055), V(0.055, 0.0665), V(0.0, 0.0705)]), 14)
	k.pop()
	k.pop()
	# turnips, a heap and some that got away; what has been cut of them
	if not k.has_part("turnip9"):
		var p := k.part("turnip9", 0.0)
		p.lathe("n.wax", PackedVector2Array([V(0.0, -0.062), V(0.004, -0.050), V(0.020, -0.036), V(0.040, -0.014), V(0.046, 0.006)]), 14)
		p.lathe("c.violet", PackedVector2Array([V(0.046, 0.006), V(0.043, 0.022), V(0.028, 0.034), V(0.010, 0.037), V(0.0, 0.035)]), 14)
		for j in 4:
			var a := TAU * j / 4.0 + 0.4
			p.tube("n.moss", PackedVector3Array([W(0, 0.033, 0), W(cos(a) * 0.012, 0.060, sin(a) * 0.012), W(cos(a) * 0.034, 0.078, sin(a) * 0.034)]), [0.004, 0.0035, 0.002], 5, true)
	for j in 17:
		var c := W(-14.52, 0.90, -2.42)
		var a := j * 2.39996
		if j < 10:
			c += W(cos(a), 0, sin(a)) * 0.055 * sqrt(j + 0.4)
		elif j < 14:
			c += W(cos(a) * 0.055, 0.070, sin(a) * 0.055)
		else:
			c = [W(-14.10, 0.90, -2.56), W(-14.86, 0.90, -2.10), W(-13.62, 0.90, -2.08)][j - 14]
		k.put("turnip9", Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 1.1 + 0.8 * (h1(j, 81) - 0.5)) * Basis.from_scale(Vector3.ONE * lerpf(0.85, 1.12, h1(j, 82))), c))
	for j in 7:
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.25 if j > 0 else 0.0), W(-14.22 + 0.030 * j, 0.862 + (0.006 if j > 0 else 0.0), -2.16 + 0.004 * (j % 2))))
		k.lathe("n.wax", PackedVector2Array([V(0.0, 0.0), V(0.040, 0.0), V(0.041, 0.007), V(0.0, 0.008)]), 14)
		k.pop()
	# a leaf, chopped; and the bundle it came down in
	k.push(k.at(W(-13.86, 0.86, -2.36)))
	k.lathe("n.moss", PackedVector2Array([V(0.150, 0.0), V(0.125, 0.012), V(0.080, 0.034), V(0.030, 0.048), V(0.0, 0.050)]), 17)
	k.pop()
	k.push(k.at(W(-13.44, 0.885, -2.46), 0.5))
	for j in 19:
		var a := j * 2.39996
		var d := 0.0062 * sqrt(j + 0.3)
		k.tube("n.moss", PackedVector3Array([W(-0.10, sin(a) * d, cos(a) * d), W(0.03, sin(a) * d * 1.2, cos(a) * d * 1.2), W(0.13, sin(a) * d * 2.6, cos(a) * d * 2.6), W(0.21 + 0.02 * h1(j, 83), sin(a) * d * 3.4 - 0.004, cos(a) * d * 3.4)]), [0.0035, 0.004, 0.009, 0.001], 4, true)
	for x: float in [-0.020, -0.013, -0.006]:
		k.tube("c.green", P_ring(x, 0.030), 0.0035, 5)
	k.pop()
	# the trays go up in a tower, and are steamed; a crock; a basket of what is next
	k.push(k.at(W(-13.02, 0.86, -2.30)))
	for j in 5:
		var y := 0.088 * j
		k.lathe("n.pale", PackedVector2Array([V(0.190, y), V(0.205, y + 0.004), V(0.205, y + 0.078), V(0.196, y + 0.086), V(0.180, y + 0.086)]), 28)
		k.lathe("n.rope", PackedVector2Array([V(0.206, y + 0.030), V(0.2095, y + 0.036), V(0.2095, y + 0.046), V(0.206, y + 0.052)]), 28)
	k.lathe("n.pale", PackedVector2Array([V(0.212, 0.440), V(0.212, 0.462), V(0.150, 0.500), V(0.0, 0.518)]), 28)
	k.tube("n.rope", Kit.bend(PackedVector3Array([W(-0.03, 0.512, 0), W(-0.03, 0.556, 0), W(0.03, 0.556, 0), W(0.03, 0.512, 0)]), 0.02, 4), 0.005, 6)
	k.pop()
	k.put(Beds.basket(k, 0.24, 0.26), k.at(W(-13.4, 0.235, -2.33), 0.7))
	for j in 9:
		var a := j * 2.39996
		k.put("turnip9", Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.7 + h1(j, 84)), W(-13.4 + cos(a) * 0.062 * sqrt(j), 0.475 + 0.012 * (j % 2), -2.33 + sin(a) * 0.062 * sqrt(j))))
	k.put(Beds.jar(k, 0.16, 0.34, "n.bas.b", 0), k.at(W(-14.3, 0.235, -2.33), 0.4))
	k.put(Beds.pot(k, 0.19, "n.iron2", true), k.at(W(-15.25, 0.235, -2.33), 1.9))
	# two poles in the smoke: meat, which is ready when it rings; and what makes it bearable
	if not k.has_part("jerky9"):
		var p := k.part("jerky9", 0.0)
		var r2: Array = []
		for c in 10:
			var t := c / 9.0
			var w := 0.022 + 0.012 * sin(t * 7.0) - 0.012 * t
			var q2 := PackedVector3Array()
			for i in 4:
				var u := i / 3.0 - 0.5
				q2.append(W(u * 2.0 * w + 0.010 * sin(t * 8.0), -0.48 * t + 0.010, 0.014 * sin(t * 6.0 + u * 2.0) + 0.006 * cos(u * 6.0)))
			r2.append(q2)
		O.cloth(p, "n.tongue", r2)
		var r3: Array = []      # (and its other side)
		for q3: PackedVector3Array in r2:
			var q4 := q3.duplicate()
			q4.reverse()
			r3.append(q4)
		O.cloth(p, "n.tongue", r3)
	if not k.has_part("chilli9"):
		var p := k.part("chilli9", 0.0)
		p.tube("n.rope", PackedVector3Array([W(0, 0.02, 0), W(0.004, -0.40, 0), W(0, -0.78, 0)]), 0.004, 5)
		for j in 34:
			var a := j * 2.39996
			var y := -0.06 - 0.021 * j
			var d := W(cos(a), 0, sin(a))
			p.tube("l.crimson", PackedVector3Array([W(0, y, 0), W(0, y - 0.012, 0) + d * 0.026, W(0, y - 0.050, 0) + d * 0.046, W(0, y - 0.088, 0) + d * 0.038]), [0.004, 0.0085, 0.0075, 0.0012], 6)
	if not k.has_part("onion9"):
		var p := k.part("onion9", 0.0)
		p.tube("n.straw", PackedVector3Array([W(0, 0.02, 0), W(0.006, -0.30, 0), W(0, -0.60, 0)]), 0.012, 6, true)
		for j in 11:
			var a := j * 2.2
			p.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.BACK, -0.5), W(cos(a) * 0.040, -0.12 - 0.050 * j, -sin(a) * 0.040)))
			p.lathe("n.wax" if j % 4 != 1 else "c.violet", PackedVector2Array([V(0.0, -0.036), V(0.022, -0.032), V(0.037, -0.012), V(0.036, 0.008), V(0.018, 0.026), V(0.006, 0.040), V(0.0, 0.041)]), 12)
			p.pop()
	for q: Array in [[-17.2, -11.4, -7.86, 0], [-13.4, -9.7, -3.86, 1]]:
		k.tube("n.beam", PackedVector3Array([W(q[0], 3.60, q[2]), W(q[1], 3.60, q[2])]), 0.022, 8, true)
		for j in 6:
			var x := -18.1 + 1.47 * j
			if x > float(q[0]) and x < float(q[1]):
				k.tube("n.ropek", PackedVector3Array([W(x, 4.14, q[2]), W(x, 3.57, q[2])]), 0.006, 5)
		var n := int((float(q[1]) - float(q[0])) / (0.21 if int(q[3]) == 0 else 0.42))
		for j in n:
			var x := lerpf(q[0], q[1], (j + 0.5) / n)
			var xf := k.at(W(x, 3.60, float(q[2])), 0.5 * (h1(j, 85) - 0.5) + (0.0 if int(q[3]) == 0 else j * 1.3))
			k.put("jerky9" if int(q[3]) == 0 else ("chilli9" if j % 3 != 2 else "onion9"), xf)


## a turn of thread round something that lies along x
static func P_ring(x: float, r: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for c in 13:
		out.append(W(x + 0.002 * sin(c * 1.7), sin(TAU * c / 12.0) * r, cos(TAU * c / 12.0) * r))
	return out


## fourteen sacks of barley: x, y, z, how it lies, which
const LYING := [[-8.86, 0.0, -0.45, 1.57, 0], [-8.88, 0.0, -1.28, 1.62, 1], [-8.84, 0.0, -2.08, 1.52, 2], [-9.40, 0.0, -0.46, 1.60, 2], [-9.42, 0.0, -1.27, 1.55, 0], [-9.40, 0.0, -2.06, 1.60, 1], [-9.96, 0.0, -0.45, 1.50, 1],
	[-9.98, 0.0, -1.26, 1.62, 2], [-8.92, 0.24, -0.85, 1.57, 1], [-8.94, 0.24, -1.68, 1.50, 0], [-9.50, 0.24, -0.86, 1.64, 0], [-9.48, 0.24, -1.66, 1.57, 2], [-9.18, 0.48, -1.05, 1.52, 1], [-9.22, 0.48, -1.86, 0.35, 2]]

## [what, in what, how many, kg in all, what those could hold (kg), (m3), its bulk density, where (x, z)]
const STORES := [
	["barley", "sack", 14, 700.0, 784.0, 1.26, 620.0, [-9.4, -1.3]],
	["butter", "hide", 6, 120.0, 132.0, 0.145, 910.0, [-11.6, -0.3]],
	["water", "butt", 2, 520.0, 600.0, 0.60, 1000.0, [-16.7, -5.6]],
	["salt", "jar", 1, 32.0, 38.0, 0.032, 1200.0, [-13.62, -0.36]],
	["tea", "brick", 8, 15.0, 16.0, 0.02, 800.0, [-13.1, -0.32]],
	["dung", "stack", 150, 90.0, 120.0, 0.28, 330.0, [-16.5, -0.16]],
]


# ------------------------------------------------------------------ the wash house
const BX := -18.65
const BW := 1.10
const DRY := -16.8          # the door to the chant hall (z)
const SHAVE := -14.4        # the middle of the shaving bench


## how high the rim of the j-th basin is
static func brim(j: int) -> float:
	return 0.98 - 0.06 * j


static func wash(z: Node3D, k: Kit, _m: Object, host: Node) -> void:
	const X0 := -19.0
	const X1 := -8.4
	const Z0 := -22.0
	const Z1 := -12.6
	const H := 3.4
	k.push(k.at(W(0, F, 0)))
	k.flat("n.flag", rect(X0, Z0, X1, Z1), 0.0)
	k.sol_floor(rect(X0 - 0.3, Z0 - 0.3, X1 + 0.3, Z1 + 0.1), 0.0)
	k.flat("n.flag", rect(-17.75, Z1 - 0.02, -16.65, -11.38), 0.0)
	k.sol_floor(rect(-17.9, Z1 - 0.1, -16.5, -11.3), 0.0)
	var at := {"at": V(-14, -17), "revkey": "n.cut"}
	k.wall("comb.in", V(X1, Z1), V(X1, Z0), 0.7, 0.0, H, [{"s": Z1 - DRY, "w": 1.2, "h": 2.2, "nosill": true}], at)
	k.flat("f.boardk", rect(X1 - 0.02, DRY - 0.6, -6.98, DRY + 0.6), 0.002)      # (straight through to the chant hall)
	k.sol_floor(rect(X1 - 0.1, DRY - 0.7, -6.9, DRY + 0.7), 0.0)
	Beds.curtain(k.part("curtain.wash", 0.0), "wool.raw", V(-8.30, DRY + 0.58), V(-8.30, DRY - 0.58), 0.03, 2.16, {"drawn": 0.48, "seed": 5.0})
	k.put("curtain.wash", Transform3D.IDENTITY)
	k.wall("comb.in", V(X0, Z0), V(X1, Z0), 0.4, 0.0, H, [], at)
	k.wall("comb.in", V(X0, Z1), V(X0, Z0), 0.4, 0.0, H, [], at)
	k.wall("comb.in", V(X0, Z1), V(X1, Z1), 0.6, 0.0, H, [{"s": -17.2 - X0, "w": 1.1, "h": 2.2, "nosill": true}], at)
	k.flat("n.plank", rect(X0, Z0, X1, Z1), H, false)
	for j in 7:
		var x := X0 + 0.9 + 1.47 * j
		k.bx("n.tar", x - 0.08, H - 0.22, Z0, x + 0.08, H, Z1, 0.012, "tns")
	# nine of them, each a hand lower than the last
	for j in 9:
		_basin(k, j)
	k.sol_box(BX, 0.0, -22.0, BX + 9.0 * BW, 0.86, -21.34)
	for j in 10:      # a board to stand on, so that one does not stand in it
		k.bx("n.pale", BX + 0.05, 0.030, -21.20 + 0.075 * j, BX + 9.0 * BW - 0.05, 0.052, -21.145 + 0.075 * j, 0.004, "b")
	for j in 10:
		k.bx("n.pale", BX + 0.10 + 1.08 * j, 0.0, -21.20, BX + 0.16 + 1.08 * j, 0.030, -20.46, 0.0, "tb")
	# the spout: it comes off the snow above the shoulder
	k.push(k.at(W(BX + 0.40, 1.36, -21.96)))
	O.slab(k, "n.cut", PackedVector2Array([V(-0.15, -0.16), V(0.15, -0.16), V(0.15, 0.10), V(0.0, 0.20), V(-0.15, 0.10)]), 0.0, 0.05)
	k.tube("n.brz", PackedVector3Array([W(0, 0, 0.0), W(0, 0.0, 0.17), W(0, -0.02, 0.22)]), [0.030, 0.026, 0.028], 12, true)
	var fall := PackedVector3Array()
	for c in 9:
		var t := c / 8.0
		fall.append(W(0.004 * sin(t * 9.0), -0.02 - 0.47 * t * t, 0.225 + 0.075 * t))
	k.tube("wash.0", fall, [0.019, 0.018, 0.016, 0.015, 0.014, 0.0135, 0.013, 0.013, 0.014], 9)
	k.pop()
	# where all of it goes
	k.push(k.at(W(-8.92, 0.0, -21.02)))
	k.lathe("n.iron", PackedVector2Array([V(0.21, 0.0), V(0.21, 0.012), V(0.17, 0.014), V(0.17, 0.002)]), 26)
	k.flat("n.tar", Beds.circle(0.172, 24), 0.003)
	for j in 5:
		k.bx("n.iron", -0.17, 0.004, -0.115 + 0.055 * j, 0.17, 0.012, -0.102 + 0.055 * j, 0.0, "b")
	k.pop()
	# opposite: nine towels, what one shaves with, what one sees it in
	k.tube("n.iron", PackedVector3Array([W(-15.6, 1.42, Z1 - 0.13), W(-10.6, 1.42, Z1 - 0.13)]), 0.013, 8, true)
	for x: float in [-15.6, -13.1, -10.6]:
		k.tube("n.iron", PackedVector3Array([W(x, 1.42, Z1), W(x, 1.42, Z1 - 0.14)]), 0.013, 6)
	for j in 9:
		k.put(_towel(k, "c.black" if j < 8 else "c.sack"), k.at(W(-15.25 + 0.54 * j, 1.433, Z1 - 0.13), PI))
	k.bx("n.beam", -15.6, 0.42, -13.02, -10.6, 0.465, -12.66, 0.01)
	for x: float in [-15.4, -13.1, -10.8]:
		k.bx("n.beam", x - 0.04, 0.0, -12.98, x + 0.04, 0.42, -12.70, 0.008, "tb")
	k.sol_box(-15.6, 0.0, -13.02, -10.6, 0.465, -12.6)
	_shave(z, k, host)
	_splash(k)
	_bath(z, k, host)
	# a kettle for whoever has a cold
	O.brazier(k, W(-14.1, 0.0, -17.3), 0.30, 0.46, true)
	k.push(k.at(W(-14.1, 0.50, -17.3), 2.2))
	k.lathe("n.iron2", PackedVector2Array([V(0.0, 0.0), V(0.14, 0.0), V(0.18, 0.06), V(0.17, 0.15), V(0.09, 0.21), V(0.095, 0.22), V(0.02, 0.25), V(0.02, 0.28), V(0.0, 0.285)]), 22)
	k.tube("n.iron2", PackedVector3Array([W(0.15, 0.08, 0), W(0.23, 0.12, 0), W(0.26, 0.21, 0)]), [0.021, 0.015, 0.010], 8, true)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(-0.12, 0.17, 0), W(-0.12, 0.35, 0), W(0.12, 0.35, 0), W(0.12, 0.17, 0)]), 0.08, 5), 0.008, 6)
	k.pop()
	for q: Array in [[-13.35, -17.0, 0.9], [-14.9, -17.7, -1.0], [-14.0, -18.25, 2.9]]:
		k.put(P.stool(k), k.at(W(q[0], 0.0, q[1]), q[2]))
		k.sol_box(float(q[0]) - 0.18, 0.0, float(q[1]) - 0.18, float(q[0]) + 0.18, 0.43, float(q[1]) + 0.18)
	if not k.has_part("bucket9"):
		var p := k.part("bucket9", 0.0)
		p.lathe("n.pale", PackedVector2Array([V(0.0, 0.0), V(0.115, 0.0), V(0.150, 0.27), V(0.150, 0.27), V(0.136, 0.27), V(0.105, 0.03), V(0.0, 0.03)]), 20)
		for y: float in [0.05, 0.21]:
			p.lathe("n.iron", PackedVector2Array([V(0.117 + 0.13 * y, y - 0.012), V(0.120 + 0.13 * y, y), V(0.119 + 0.13 * y, y + 0.012)]), 20)
		var pts := PackedVector3Array()
		for c in 11:
			var a := PI * c / 10.0
			pts.append(W(cos(a) * 0.15, 0.255 + sin(a) * 0.02, -sin(a) * 0.14))
		p.tube("n.iron", pts, 0.0045, 5)
	for q: Array in [[-17.9, -20.0, 0.3], [-16.1, -20.2, 1.2], [-15.75, -20.0, 2.0], [-11.3, -20.1, 0.7], [-18.6, -13.1, 0.0], [-18.25, -13.05, 1.0]]:
		k.put("bucket9", k.at(W(q[0], 0.0, q[1]), q[2]))
	_wraps(k)
	for q: Array in [[-17.2, 0.62, 0.15, 0.32, "p.oil", -20.4], [-12.9, 0.62, 0.15, 0.32, "p.oil", -20.4], [-9.4, 0.55, 0.14, 0.32, "p.lant", -20.4], [-9.1, 0.72, 0.15, 0.32, "p.oil", SHAVE]]:
		k.put(O.lantern(k, q[1], q[2], q[3], q[4]), k.at(W(q[0], H, q[5])))
	k.pop()
	z.call("omni", Q(-17.2, 2.20, -20.4), Color(1.0, 0.92, 0.80), 4.6, 10.0, {"att": 1.0, "fog": 0.3, "spec": 0.5})
	z.call("omni", Q(-12.9, 2.20, -20.4), WARM, 3.7, 6.4, {"att": 1.0, "fog": 0.3, "spec": 0.4})
	z.call("omni", Q(-9.4, 2.25, -20.4), RED, 0.9, 3.4, {"att": 1.0, "fog": 0.4, "spec": 0.6})
	z.call("omni", Q(-14.1, 1.02, -16.75), FIRE, 2.6, 8.0, {"att": 1.0, "fog": 0.3, "spec": 0.15})
	z.call("omni", Q(-9.1, 2.10, SHAVE), WARM, 1.7, 6.0, {"att": 1.0, "fog": 0.3, "spec": 0.2, "shadow": true, "size": 0.02})
	P.steam(z, "WashKettle", Q(-14.1, 0.70, -17.3) + W(0.26 * cos(2.2), 0.02, -0.26 * sin(2.2)), 0.13, 0.55, {})
	z.call("probe", Q(-13.7, 1.6, -17.3), W(11.0, 3.8, 9.8), {"off": W(0.0, 0.1, 0.0), "k": 0.7})
	z.call("use", Q(BX + 0.55, 1.02, -21.45), "Wash your hands", func(_c: Dictionary) -> bool:
		host.call("sound", "water", z.transform * Q(BX + 0.55, 1.0, -21.6), 0.7)
		host.call("toast", "The first", "It is so cold that one's rings are loose. What comes off goes over the lip into the second, and one watches it go down the wall from there, from one to the next, getting older.", 7.0)
		return true, {"kind": "use", "reach": 1.8, "name": "The first basin", "sub": "It comes straight off the snow"})
	z.call("use", Q(BX + 8.0 * BW + 0.55, brim(8) + 0.06, -21.45), "Put your face in it", func(_c: Dictionary) -> bool:
		host.call("sound", "splash", z.transform * Q(BX + 8.0 * BW + 0.55, 0.5, -21.6), 0.7)
		host.call("toast", "The ninth", "It is warm. It has been over eight people.\n\nWhen one opens one's eyes in it there is a floor a long way down, with a red light on it. One gets water up one's nose.", 8.0)
		return true, {"kind": "use", "reach": 1.9, "name": "The ninth basin", "sub": "It has been through all of them"})


## what they wear on their feet, on a pole under the beams: each over the basin it was washed in, three to a man. And the tub they are trodden in
static func _wraps(k: Kit) -> void:
	const Y := 2.56
	const Z := -21.12
	for j in 3:
		var x := BX + 0.10 + 3.28 * j
		k.tube("n.pale", PackedVector3Array([W(x, Y + 0.012 * (j % 2), Z), W(x + 3.34, Y + 0.012 * ((j + 1) % 2), Z)]), 0.0125, 8, true)
	for j in 7:
		var x := -18.1 + 1.47 * j
		k.tube("n.ropek", PackedVector3Array([W(x, 3.18, Z), W(x + 0.012, Y + 0.014, Z + 0.004)]), 0.0035, 5)
		k.tube("n.ropek", PackedVector3Array([W(x - 0.02, Y - 0.018, Z), W(x + 0.012, Y - 0.018, Z), W(x + 0.03, Y + 0.018, Z)]), 0.0050, 5, true)
	for j in 8:
		for c in 3:
			k.put(_wrap(k, j), k.at(W(BX + BW * (j + 0.5) + 0.27 * (c - 1) + 0.03 * (h1(j * 3 + c, 61) - 0.5), Y + 0.006, Z), 0.16 * (h1(j * 3 + c, 62) - 0.5)))
	k.push(k.at(W(BX + 8.5 * BW, 0.0, -20.2)))      # (nothing hangs over the ninth, and it drips)
	Beds.spill(k, "wet9", rect(-1.0, -1.0, 0.94, 1.0), 0.0035)
	k.pop()
	k.push(k.at(W(-18.30, 0.0, -16.95), 0.4))
	k.lathe("n.plank", PackedVector2Array([V(0.0, 0.0), V(0.395, 0.0), V(0.440, 0.42), V(0.440, 0.42), V(0.408, 0.42), V(0.372, 0.04), V(0.0, 0.04)]), 26)
	for y: float in [0.075, 0.325]:
		k.lathe("n.iron", PackedVector2Array([V(0.396 + 0.107 * y, y - 0.016), V(0.400 + 0.107 * y, y), V(0.399 + 0.107 * y, y + 0.016)]), 26)
	k.flat("wash.4", Beds.circle(0.402, 26), 0.335)
	k.sol_cyl(W(0, 0, 0), 0.44, 0.42)
	for q: Array in [[0.5, 5], [2.9, 3], [3.6, 6]]:
		k.put(_wrap(k, q[1]), Transform3D(Basis(Vector3.UP, float(q[0])), W(0.424 * sin(float(q[0])), 0.436, 0.424 * cos(float(q[0])))))
	k.pop()
	k.push(k.at(W(-18.30, 0.0, -16.95)))
	Beds.spill(k, "wet9", rect(-0.69, -1.0, 1.0, 1.0), 0.0045)
	k.pop()
	k.put(Beds.basket(k, 0.25, 0.30, "wrap.6"), k.at(W(-18.45, 0.0, -15.95), 1.1))
	k.sol_cyl(W(-18.45, 0.0, -15.95), 0.25, 0.32)
	for q: Array in [[-15.9, -20.05, 2.1], [-11.6, -20.0, 4.0]]:      # and where they stand about with wet feet
		k.push(k.at(W(q[0], 0.0, q[1]), q[2]))
		Beds.spill(k, "wet9", rect(-1.0, -1.0, 1.0, 1.0), 0.0040 + 0.0008 * float(q[2]))
		k.pop()


## A BATH, FOR ONE. They go in one after another and the new ones first; the last is the old man with the broom, and he has folded his things on the lid
const BATH := Vector3(-11.45, 0.0, -17.45)


static func _tubring(hx: float, hz: float, r: float, c := Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Array in [[1.0, 1.0, 0.0], [-1.0, 1.0, 0.5], [-1.0, -1.0, 1.0], [1.0, -1.0, 1.5]]:
		for i in 6:
			var a := PI * (float(q[2]) + 0.1 * i)
			out.append(c + V(float(q[0]) * (hx - r) + cos(a) * r, float(q[1]) * (hz - r) + sin(a) * r))
	return out


static func _bath(z: Node3D, k: Kit, host: Node) -> void:
	k.push(k.at(BATH))
	var o0 := _tubring(0.83, 1.13, 0.20)
	var o1 := _tubring(0.87, 1.17, 0.21)
	var i1 := _tubring(0.80, 1.10, 0.16)
	k.taper("bath", o0, 0.0, o1, 0.80, {"top": false, "smooth": true})
	k.taper("bath", _tubring(0.77, 1.07, 0.15), 0.15, i1, 0.80, {"top": false, "in": true, "smooth": true})
	k.band("bath", o1, i1, 0.80, true)
	k.flat("wash.7", _tubring(0.79, 1.09, 0.16), 0.665)
	k.sol_box(-0.87, 0.0, -1.17, 0.87, 0.80, 1.17)
	# its staves, and two bands of copper gone green
	var m := o0.size()
	var len := 0.0
	for j in m:
		len += o1[j].distance_to(o1[(j + 1) % m])
	var at := 0.0
	var next := 0.0
	for j in m:
		var a := o1[j]
		var b := o1[(j + 1) % m]
		var a0 := o0[j]
		var b0 := o0[(j + 1) % m]
		var l := a.distance_to(b)
		while next < at + l:
			var t := (next - at) / l
			var p := a.lerp(b, t)
			var p0 := a0.lerp(b0, t)
			var u := (b - a).normalized() * 0.0022
			var n := V(u.y, -u.x).normalized()
			if n.dot(p) < 0.0:
				n = -n
			k.quad("n.tar", W(p0.x - u.x + n.x * 0.002, 0.0, p0.y - u.y + n.y * 0.002), W(p0.x + u.x + n.x * 0.002, 0.0, p0.y + u.y + n.y * 0.002), W(p.x + u.x + n.x * 0.002, 0.80, p.y + u.y + n.y * 0.002), W(p.x - u.x + n.x * 0.002, 0.80, p.y - u.y + n.y * 0.002), W(n.x, 0, n.y))
			next += len / 46.0
		at += l
	for y: float in [0.13, 0.62]:
		var f := lerpf(0.0, 1.0, y / 0.80)
		var ring := PackedVector2Array()
		for j in m:
			ring.append(o0[j].lerp(o1[j], f))
		k.sweep("copper", ring, [V(0.0, 0.026), V(-0.007, 0.022), V(-0.007, -0.022), V(0.0, -0.026)], y, {"closed": true})
	# the lid, half of it on: four boards; and what lies on them
	for j in 4:
		k.push(k.at(W(0.0, 0.801, -1.03 + 0.262 * j), [0.0, 0.012, -0.008, 0.055][j]))
		k.bx("n.pale", -0.93, 0.0, -0.127, 0.93, 0.026, 0.127, 0.006, "")
		k.pop()
	k.push(k.at(W(-0.34, 0.828, -0.72), 0.10))
	for q: Array in [[0.0, 0.052, 0.215, 0.165], [0.052, 0.047, 0.205, 0.160], [0.099, 0.040, 0.210, 0.158]]:
		k.bx("wool.raw", -float(q[2]), q[0], -float(q[3]), q[2], float(q[0]) + float(q[1]), q[3], 0.018, "b" if float(q[0]) > 0.0 else "")
	k.bx("wool.raw", -0.10, 0.139, -0.09, 0.10, 0.166, 0.09, 0.012, "b")
	for c in 27:      # his beads
		var a := TAU * c / 27.0
		k.ball("n.bone" if c != 0 else "n.tar", W(0.055 * cos(a) + 0.006 * sin(a * 3.0), 0.1715, 0.042 * sin(a)), 0.0058, 7)
	k.pop()
	k.put(P.pair(k, 7), k.at(W(1.10, 0.0, 0.42), -PI * 0.5 + 0.08))
	k.put(P.broom(k), Transform3D(Basis(Vector3.BACK, 0.40) * Basis(Vector3.RIGHT, 0.05), W(1.245, 0.0, 0.86)))
	k.sol_cyl(W(1.18, 0.0, 0.86), 0.06, 0.8)
	# the ladle over its edge, two steps up
	k.push(k.at(W(-0.60, 0.80, 0.62), 0.4))
	k.lathe("n.pale", PackedVector2Array([V(0.0, -0.065), V(0.052, -0.065), V(0.058, 0.025), V(0.050, 0.025), V(0.045, -0.055), V(0.0, -0.055)]), 16)
	k.tube("n.pale", PackedVector3Array([W(-0.05, 0.010, 0.0), W(-0.30, 0.030, 0.0), W(-0.46, 0.040, 0.0)]), 0.008, 6, true)
	k.pop()
	for q: Array in [[1.18, 1.72, 0.0, 0.22], [1.18, 1.44, 0.22, 0.42]]:
		k.bx("n.beam", -0.42, q[2], q[0], 0.42, q[3], q[1], 0.010, "b" if float(q[2]) == 0.0 else "bn")
	k.sol_box(-0.42, 0.0, 1.17, 0.42, 0.22, 1.72)
	k.sol_box(-0.42, 0.0, 1.17, 0.42, 0.42, 1.44)
	# what heats it: a stove as long as an arm let into its side, and the pipe
	k.bx("n.iron", 0.80, 0.06, -0.98, 0.945, 0.42, -0.58, 0.012, "w")
	k.bx("n.tar", 0.944, 0.13, -0.90, 0.950, 0.34, -0.66, 0.0, "w")
	for j in 4:
		k.bx("n.iron", 0.950, 0.13, -0.888 + 0.062 * j, 0.962, 0.34, -0.870 + 0.062 * j, 0.0, "w")
	k.bx("g.ember", 0.9505, 0.135, -0.89, 0.953, 0.20, -0.67, 0.0, "w")
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(0.88, 0.40, -0.78), W(0.88, 0.66, -0.78), W(1.02, 0.80, -0.86), W(1.02, 3.40, -0.86)]), 0.10, 5), 0.062, 14)
	for y: float in [1.45, 2.35, 3.30]:
		k.lathe_at("n.iron", V(1.02, -0.86), PackedVector2Array([V(0.063, y), V(0.071, y + 0.008), V(0.071, y + 0.030), V(0.063, y + 0.038)]), 16)
	k.sol_box(0.80, 0.0, -0.98, 1.10, 2.2, -0.58)
	for j in 5:
		k.put(_cake(k), Transform3D(Basis(Vector3.UP, j * 1.7) * Basis(Vector3.RIGHT, 0.06 * j), W(1.12 + 0.03 * (j % 2), 0.0 + 0.046 * int(j / 2.0), -0.44 + 0.17 * (j % 2))))
	k.pop()
	z.call("omni", Vector3(BATH.x + 1.20, F + 0.34, BATH.z - 0.76), Color(1.0, 0.42, 0.14), 0.26, 2.2, {"att": 1.0, "fog": 0.2, "spec": 0.0})
	P.steam(z, "Bath", Vector3(BATH.x - 0.05, F + 0.70, BATH.z + 0.45), 0.62, 1.15, {"opacity": 0.20, "energy": 0.12})
	z.call("use", Vector3(BATH.x + 0.30, F + 0.85, BATH.z + 0.70), "Put a hand in", func(_c: Dictionary) -> bool:
		host.call("sound", "water", z.transform * Vector3(BATH.x, F + 0.7, BATH.z + 0.5), 0.5)
		host.call("toast", "The bath", "One would not have thought that anybody could stand it. It is as black as tea, and one's hand is gone at the wrist.\n\nThere is something on the bottom. It is only soap, and it is worn to the shape of somebody else's hand.", 7.5)
		return true, {"kind": "use", "reach": 1.7, "name": "The bath", "sub": "Somebody has folded their things on the lid", "box": [BATH.x - 0.88, F, BATH.z - 1.18, BATH.x + 0.88, F + 0.84, BATH.z + 1.18]})


## the wall as high as one splashes is hung with slate; and over it, on the west side, nine places where the wall is paler than itself
static func _splash(k: Kit) -> void:
	const H1 := 1.04
	for q: Array in [[-19.0, -21.98, -18.972, -12.60, "wb"], [-8.428, -21.98, -8.4, DRY - 0.62, "eb"], [-8.428, DRY + 0.62, -8.4, -12.60, "eb"], [-16.62, -12.628, -8.4, -12.60, "sb"], [-19.0, -12.628, -17.78, -12.60, "sb"]]:
		k.bx("n.slate", q[0], 0.0, q[1], q[2], H1, q[3], 0.0, q[4])
	for q: Array in [[-19.0, -21.98, -18.945, -12.60], [-8.455, -21.98, -8.4, DRY - 0.62], [-8.455, DRY + 0.62, -8.4, -12.60], [-16.62, -12.655, -8.4, -12.60], [-19.0, -12.655, -17.78, -12.60]]:
		k.bx("n.cut", q[0], H1, q[1], q[2], H1 + 0.05, q[3], 0.008, "")
	for j in 9:
		var zz := -20.35 + 0.79 * j
		k.push(k.at(W(-18.997, 1.80, zz), PI * 0.5))
		k.quad("comb.pale", W(-0.20, -0.27, 0), W(0.20, -0.27, 0), W(0.20, 0.27, 0), W(-0.20, 0.27, 0), Vector3.BACK)
		k.tube("n.iron", PackedVector3Array([W(0.0, 0.315, -0.01), W(0.002, 0.322, 0.045)]), [0.0035, 0.0045], 6, true)
		if j == 3:      # (one of them did not want to go)
			for q: PackedVector2Array in [PackedVector2Array([V(-0.20, -0.27), V(-0.055, -0.27), V(-0.120, -0.175), V(-0.20, -0.125)])]:
				O.slab(k, "n.mgilt", q, 0.001, 0.006)
			k.bx("n.lac", -0.225, -0.295, 0.0, -0.03, -0.27, 0.016, 0.003, "n")
			k.bx("n.lac", -0.225, -0.27, 0.0, -0.20, -0.10, 0.016, 0.003, "n")
		k.pop()


static func _wrap(k: Kit, j: int) -> String:
	var nm := "wrap9_%d" % j
	if not k.has_part(nm):
		var rows: Array = []
		for q: Array in [[-0.42, -0.021], [-0.17, -0.020], [-0.03, -0.018], [0.013, 0.0], [-0.03, 0.018], [-0.20, 0.021], [-0.38, 0.025], [-0.55, 0.026]]:
			var row := PackedVector3Array()
			for c in 5:
				var u := c / 4.0 - 0.5
				row.append(W(u * 0.17, float(q[0]) + 0.008 * sin(u * 7.0 + j), float(q[1]) + 0.012 * sin(u * 8.0 + float(q[0]) * 5.0 + j) * minf(1.0, absf(float(q[0])) * 5.0)))
			rows.append(row)
		O.cloth(k.part(nm, 0.0), "wrap.%d" % j, rows)
	return nm


## a basin cut out of one block: its rim, its bowl, the water in it, and the lip over which it goes to the next
static func _basin(k: Kit, j: int) -> void:
	var x0 := BX + BW * j
	var x1 := x0 + BW
	var y := brim(j)
	var key := "trough.%d" % j
	const ZB := -21.96
	const ZF := -21.38
	const T := 0.075
	k.bx(key, x0, 0.0, ZB, x1, y - 0.26, ZF, 0.012, "tbn")
	k.bx(key, x0, y - 0.26, ZF - T, x1, y, ZF, 0.016, "b")
	k.bx(key, x0, y - 0.26, ZB, x1, y, ZB + T, 0.010, "bn")
	k.bx(key, x0, y - 0.26, ZB + T, x0 + T, y, ZF - T, 0.010, "bns")
	k.bx(key, x1 - T, y - 0.26, ZB + T, x1, y - 0.045 if j < 8 else y, ZF - T, 0.008, "bns")
	k.flat(key, rect(x0 + T, ZB + T, x1 - T, ZF - T), y - 0.25)
	# the slab behind it: what comes up when somebody washes his face
	var q := PackedVector2Array([V(-BW * 0.5 + 0.012, y - 0.02), V(BW * 0.5 - 0.012, y - 0.02), V(BW * 0.5 - 0.012, 1.62)])
	for c in 9:
		var t := c / 8.0
		q.append(V((BW * 0.5 - 0.07) * cos(PI * 0.5 * t) if c < 8 else 0.0, 1.66 + 0.34 * sin(PI * 0.5 * t) + 0.09 * smoothstep(0.75, 1.0, t)))
	for c in range(7, -1, -1):
		var t := c / 8.0
		q.append(V(-(BW * 0.5 - 0.07) * cos(PI * 0.5 * t), 1.66 + 0.34 * sin(PI * 0.5 * t) + 0.09 * smoothstep(0.75, 1.0, t)))
	q.append(V(-BW * 0.5 + 0.012, 1.62))
	k.push(k.at(W((x0 + x1) * 0.5, 0, -22.0)))
	O.slab(k, key, q, 0.0, 0.042)
	k.pop()
	k.quad("wash.%d" % j, W(x0 + T, y - 0.038, ZB + T), W(x1 - T, y - 0.038, ZB + T), W(x1 - T, y - 0.038, ZF - T), W(x0 + T, y - 0.038, ZF - T), Vector3.UP)
	if j < 8:      # over the lip
		k.quad("wash.%d" % j, W(x1 - T, y - 0.036, ZB + 0.16), W(x1 + T, y - 0.040, ZB + 0.16), W(x1 + T, y - 0.040, ZF - 0.16), W(x1 - T, y - 0.036, ZF - 0.16), Vector3.UP)
		k.quad("wash.%d" % j, W(x1 + T + 0.003, y - 0.040, ZF - 0.16), W(x1 + T + 0.003, y - 0.040, ZB + 0.16), W(x1 + T + 0.012, y - 0.105, ZB + 0.16), W(x1 + T + 0.012, y - 0.105, ZF - 0.16), Vector3.RIGHT)
	else:
		k.quad("wash.8", W(x1 - 0.42, y + 0.003, ZF - T - 0.01), W(x1 - 0.20, y + 0.003, ZF - T - 0.01), W(x1 - 0.20, y + 0.003, ZF + 0.004), W(x1 - 0.42, y + 0.003, ZF + 0.004), Vector3.UP)
		k.quad("wash.8", W(x1 - 0.42, y + 0.003, ZF + 0.004), W(x1 - 0.20, y + 0.003, ZF + 0.004), W(x1 - 0.22, 0.01, ZF + 0.012), W(x1 - 0.40, 0.01, ZF + 0.012), Vector3.BACK)


## a towel over a rail (part): the rail at the origin along x, it hangs to +z and a little behind
static func _towel(k: Kit, key: String) -> String:
	var nm := "towel_" + key.replace(".", "")
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var rows: Array = []
		for q: Array in [[-0.40, -0.022], [-0.20, -0.020], [-0.04, -0.018], [0.004, 0.0], [-0.04, 0.020], [-0.20, 0.024], [-0.42, 0.030], [-0.66, 0.034]]:
			var row := PackedVector3Array()
			for c in 13:
				var u := c / 12.0 - 0.5
				row.append(W(u * 0.36, float(q[0]) + 0.006 * sin(u * 9.0), float(q[1]) + 0.010 * sin(u * 15.0 + float(q[0]) * 4.0) * minf(1.0, absf(float(q[0])) * 4.0)))
			rows.append(row)
		O.cloth(p, key, rows)
	return nm


## the shaving corner: razors, a stone, a basket of hair, and a mirror that is kept with its face to the wall
static func _shave(z: Node3D, k: Kit, host: Node) -> void:
	k.push(k.at(W(-8.4, 0.0, SHAVE), -PI * 0.5))
	k.bx("n.beam", -1.0, 0.78, 0.0, 1.0, 0.83, 0.42, 0.010, "n")
	for x: float in [-0.9, 0.9]:
		k.bx("n.beam", x - 0.04, 0.0, 0.32, x + 0.04, 0.78, 0.40, 0.008, "tb")
	k.sol_box(-1.0, 0.0, 0.0, 1.0, 0.83, 0.42)
	for j in 9:      # eight razors in a row, and a ninth in two halves
		k.push(k.at(W(-0.80 + 0.15 * j, 0.832, 0.22), 0.05 * (h1(j, 7) - 0.5)))
		if j < 8:
			O.slab(k, "n.plate", PackedVector2Array([V(-0.012, 0.0), V(0.014, 0.0), V(0.012, 0.004), V(-0.010, 0.003)]), -0.095, 0.0)
			k.bx("n.lac", -0.009, 0.0, 0.0, 0.009, 0.014, 0.105, 0.003, "")
		else:
			k.bx("n.lac", -0.009, 0.0, 0.05, 0.009, 0.014, 0.105, 0.003, "")
			k.bx("n.lac", 0.03, 0.0, -0.06, 0.048, 0.014, -0.02, 0.003, "")
		k.pop()
	k.bx("n.slate", 0.66, 0.83, 0.14, 0.86, 0.862, 0.24, 0.006, "b")
	k.put(P.bowl(k, "n.brz", 0.085), k.at(W(0.76, 0.83, 0.33)))
	k.put(Beds.basket(k, 0.25, 0.34), k.at(W(-1.32, 0.0, 0.30)))
	for j in 26:      # what they have had taken off: nobody's is any longer than a hand
		var a := h1(j, 1) * TAU
		var d := 0.17 * sqrt(h1(j, 2))
		k.tube("n.tar" if j % 5 != 0 else "n.pale", PackedVector3Array([W(-1.32 + cos(a) * d, 0.25 + 0.05 * h1(j, 3), 0.30 + sin(a) * d), W(-1.32 + cos(a) * d + 0.05 * sin(a * 3.0), 0.30 + 0.06 * h1(j, 4), 0.30 + sin(a) * d + 0.05 * cos(a * 2.0)), W(-1.32 + cos(a) * d * 0.6, 0.26 + 0.05 * h1(j, 5), 0.30 + sin(a) * d * 0.6 + 0.04)]), 0.011, 5, true)
	k.sol_cyl(W(-1.32, 0.0, 0.30), 0.25, 0.34)
	k.pop()
	# the mirror
	var q := Kit.new()
	for s in 2:
		q.push(Transform3D(Basis(Vector3.UP, PI * s), Vector3.ZERO))
		if s == 0:
			q.bx("n.plank", -0.25, -0.40, 0.0, 0.25, 0.40, 0.012, 0.0, "n")
			for y: float in [-0.24, 0.24]:
				q.bx("n.beam", -0.25, y - 0.03, 0.012, 0.25, y + 0.03, 0.026, 0.004, "n")
		else:
			q.quad("n.mgilt", W(-0.25, -0.40, 0.010), W(0.25, -0.40, 0.010), W(0.25, 0.40, 0.010), W(-0.25, 0.40, 0.010), Vector3.BACK)
		for e: Array in [[-0.29, -0.44, 0.29, -0.40], [-0.29, 0.40, 0.29, 0.44], [-0.29, -0.40, -0.25, 0.40], [0.25, -0.40, 0.29, 0.40]]:
			q.bx("n.lac", e[0], e[1], 0.0, e[2], e[3], 0.024, 0.004, "n")
		q.pop()
	var xf := Transform3D(Basis(Vector3.UP, -PI * 0.5), Q(-8.4 - 0.36, 1.62, SHAVE))
	for y: float in [1.16, 2.08]:
		k.tube("n.iron", PackedVector3Array([W(-8.4, y, SHAVE), W(-8.4 - 0.36, y, SHAVE)]), 0.011, 6)
	var n: Node3D = z.call("mover", "Mirror", q, xf)
	var st := {"to": 0.0, "at": 0.0}
	z.call("tick", func(dt: float) -> void:
		if float(st["at"]) == float(st["to"]):
			return
		st["at"] = move_toward(float(st["at"]), float(st["to"]), dt * 2.4)
		n.transform = xf * Transform3D(Basis(Vector3.UP, float(st["at"])), Vector3.ZERO))
	z.call("use", Q(-8.4 - 0.42, 1.62, SHAVE), "Turn it round", func(_c: Dictionary) -> bool:
		st["to"] = PI if float(st["to"]) == 0.0 else 0.0
		host.call("sound", "wood", z.transform * xf.origin, 0.5)
		if float(st["to"]) > 0.0:
			host.call("toast", "A mirror", "It is one's own face, and behind it the room, and the door that one came in by.\n\nAn old man goes past it with a broom.", 6.0)
		return true, {"kind": "use", "reach": 1.8, "name": "Something on a pin", "sub": "It is kept with its face to the wall"})
	z.call("use", Q(-15.25 + 0.54 * 8, 1.15, -12.9), "Dry your hands", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", z.transform * Q(-10.9, 1.1, -12.8), 0.6)
		host.call("toast", "The white one", "It comes away with two black hands on it. They are one's own size.", 5.0)
		return true, {"kind": "use", "reach": 1.7, "name": "Nine towels", "sub": "Eight of them do not show it"})
