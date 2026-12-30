extends RefCounted
## ARCHES OF DRESSED STONES, AND PIERS OF THEM. The mason's kit (sanctum/sn_kit.gd) cuts the head of an opening in level steps, and in a rubble wall that reads as a
## stair upside down. This lays what a mason would: a ring of wedges round the head, nine to thirteen, a thumb's joint between two of them that points at the middle, and
## a keystone that stands a hand proud. And a pier in courses: blocks that break joint, quoins that lie long and short by turns, a foot that spreads.
##   line(w, spring, rise, head)                 the curve of a head from one springing to the other (x from its middle, y up): the same one that the kit steps
##   ring(k, key, w, spring, rise, o)            the stones round it, in the wall's own axes: x along the wall, y up, z out of it. o: n (stones, odd), t (how thick the ring is),
##                                               z0, z1 (from where to where it goes through the wall), back (it is seen from behind too), key (how far the keystone stands
##                                               proud), keykey (its stuff), head (lancet, round), imposts (their stuff: a block under each end)
##   rib(k, key, a, b, t, y1, w, spring, rise, o) a wall over an arch from a to b (seen from above), t thick, up to y1, with its ring: what a vault lies on
##   block(k, key, poly, z0, z1, ch, back, uo)   one dressed stone: an outline in x and y, from z0 to z1, its front edges taken off by ch
##   courses(k, key, x0, x1, y0, y1, o)          a face of blocks, looking to +z: o: h (a course's height), out (Callable y -> how far out), cut (Callable y -> [[x0, x1], ...] that are
##                                               open there), quoin0, quoin1 (that end is a corner, and its stones are `quoins`: 0 if this is the first face of the two, 1 if it is the second), seed
##   quoins(k, key, y0, y1, o)                   the corner stones of two such faces: the corner at the origin, the first face along +x (looking to +z), the second along -z (looking
##                                               to -x). o: out, out1 (the second one's, if it is another)
const Kit := preload("res://sanctum/sn_kit.gd")
const P := preload("res://black_ninth/bn_props.gd")
const JOINT := 0.010


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func line(w: float, spring: float, rise: float, head := "lancet", n := 64) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in n + 1:
		var a := -1.0 + 2.0 * j / n
		if head == "lancet":
			var t := 1.0 - absf(a)
			out.append(V(signf(a) * w * 0.5 * (1.0 - pow(t, 1.7)), spring + rise * t))
		else:
			var f := sin(a * PI * 0.5)
			out.append(V(w * 0.5 * f, spring + rise * pow(maxf(0.0, 1.0 - f * f), 1.0 / 1.35)))
	return out


## [where on a line at length s, which way is out of the arch there]
static func _on(ln: PackedVector2Array, s: float) -> Array:
	var was := 0.0
	for j in range(1, ln.size()):
		var d := ln[j - 1].distance_to(ln[j])
		if was + d >= s or j == ln.size() - 1:
			var e := (ln[j] - ln[j - 1]).normalized()
			return [ln[j - 1] + e * (s - was), V(-e.y, e.x)]
		was += d
	return [ln[0], V(-1, 0)]


static func _long(ln: PackedVector2Array) -> float:
	var L := 0.0
	for j in range(1, ln.size()):
		L += ln[j - 1].distance_to(ln[j])
	return L


static func block(k: Kit, key: String, poly: PackedVector2Array, z0: float, z1: float, ch := 0.012, back := false, uo := Vector2.ZERO) -> void:
	var m := poly.size()
	var mid := Vector2.ZERO
	for p: Vector2 in poly:
		mid += p / m
	var ins := Kit.inset(poly, ch)
	for side in 2:
		if side == 1 and not back:
			continue
		var z := z1 if side == 0 else z0
		var f := PackedVector3Array()
		for p: Vector2 in ins:
			f.append(W(p.x, p.y, z))
		k.face(key, f, Vector3.BACK if side == 0 else Vector3.FORWARD, uo)
	var a0 := z0 + (ch if back else 0.0)
	for j in m:
		var i := (j + 1) % m
		var a := poly[j]
		var b := poly[i]
		var e := (b - a).normalized()
		var n := V(e.y, -e.x)
		if n.dot((a + b) * 0.5 - mid) < 0.0:
			n = -n
		var N := W(n.x, n.y, 0)
		k.quad(key, W(a.x, a.y, a0), W(b.x, b.y, a0), W(b.x, b.y, z1 - ch), W(a.x, a.y, z1 - ch), N, uo)
		k.quad(key, W(a.x, a.y, z1 - ch), W(b.x, b.y, z1 - ch), W(ins[i].x, ins[i].y, z1), W(ins[j].x, ins[j].y, z1), (N + Vector3.BACK).normalized(), uo)
		if back:
			k.quad(key, W(a.x, a.y, a0), W(b.x, b.y, a0), W(ins[i].x, ins[i].y, z0), W(ins[j].x, ins[j].y, z0), (N + Vector3.FORWARD).normalized(), uo)


static func ring(k: Kit, key: String, w: float, spring: float, rise: float, o := {}) -> void:
	var ln := line(w, spring, rise, o.get("head", "lancet"))
	var n: int = o.get("n", 11)
	var t: float = o.get("t", 0.40)
	var z0: float = o.get("z0", -0.05)
	var z1: float = o.get("z1", 0.03)
	var back: bool = o.get("back", false)
	var proud: float = o.get("key", 0.10)
	var ch: float = o.get("ch", 0.012)
	var seed_: int = o.get("seed", 0)
	var L := _long(ln)
	var kw := L / n * 1.18
	var each := (L - kw) / (n - 1)
	var s := 0.0
	for j in n:
		var is_key := j == n / 2
		var len_ := kw if is_key else each
		var a: Array = _on(ln, s)
		var b: Array = _on(ln, s + len_)
		s += len_
		var na: Vector2 = a[1]
		var nb: Vector2 = b[1]
		var g := JOINT * 0.5
		var pa: Vector2 = (a[0] as Vector2) + V(na.y, -na.x) * (g if j > 0 else 0.0)
		var pb: Vector2 = (b[0] as Vector2) - V(nb.y, -nb.x) * (g if j < n - 1 else 0.0)
		var uo := V(P.h1(j + seed_ * 17, 41) * 2.0, P.h1(j + seed_ * 17, 42) * 2.0)
		if is_key:
			var ta := t + proud * 0.35
			var top := V(0.0, spring + rise + t + proud * 0.9)
			var qa := pa + na * ta
			var qb := pb + nb * ta
			var poly := PackedVector2Array([V(0.0, spring + rise), pb, qb, V(qb.x * 0.62, top.y), V(qa.x * 0.62, top.y), qa, pa])
			block(k, str(o.get("keykey", key)), poly, z0 - (proud if back else 0.0), z1 + proud, ch, back, uo)
		else:
			block(k, key, PackedVector2Array([pa, pb, pb + nb * t, pa + na * t]), z0, z1 + 0.006 * (P.h1(j + seed_ * 17, 43) - 0.5), ch, back, uo)
	if o.has("imposts"):
		for g: float in [-1.0, 1.0]:
			var x0 := g * (w * 0.5 - 0.045)
			var x1 := g * (w * 0.5 + t + 0.05)
			k.bx(str(o["imposts"]), minf(x0, x1), spring - 0.16, z0 - (0.035 if back else 0.0), maxf(x0, x1), spring - 0.005, z1 + 0.045, 0.018, "" if back else "n")


## what the wall's own opening has to be under a ring of these stones: the kit cuts an arch in level steps, and those are to lie behind the stones and not in them
const MORE := 0.12


## what the ring stands on: the two sides of the opening in dressed stones, long and short by turns, up to the imposts (in the wall's own axes, as `ring`)
static func jambs(k: Kit, key: String, w: float, spring: float, z0: float, z1: float) -> void:
	var top := spring - 0.16
	var n := maxi(2, roundi(top / 0.42))
	var h := top / n
	for g: float in [-1.0, 1.0]:
		var x := g * w * 0.5
		for j in n:
			var e := x + g * (0.44 if (j + int(g > 0.0)) % 2 == 0 else 0.27)
			k.bx(key, minf(x, e), h * j + (0.004 if j > 0 else 0.0), z0, maxf(x, e), h * (j + 1) - 0.004, z1, 0.014, "b" if j == 0 else "")
		k.sol_box(minf(x, x + g * (MORE + 0.02)), 0.0, z0, maxf(x, x + g * (MORE + 0.02)), spring, z1)


static func rib(k: Kit, key: String, a: Vector2, b: Vector2, t: float, y1: float, w: float, spring: float, rise: float, o := {}) -> void:
	var d := (b - a).normalized()
	var L := a.distance_to(b)
	var X := W(d.x, 0, d.y)
	k.push(Transform3D(Basis(X, Vector3.UP, X.cross(Vector3.UP)), W((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5)))
	var ln := line(w, spring, rise, o.get("head", "lancet"), 24)
	for s: float in [-1.0, 1.0]:
		var z := s * t * 0.5
		var N := W(0, 0, s)
		for j in ln.size() - 1:
			k.quad(key, W(ln[j].x, ln[j].y, z), W(ln[j + 1].x, ln[j + 1].y, z), W(ln[j + 1].x, y1, z), W(ln[j].x, y1, z), N)
		for g: float in [-1.0, 1.0]:
			k.quad(key, W(g * w * 0.5, spring, z), W(g * L * 0.5, spring, z), W(g * L * 0.5, y1, z), W(g * w * 0.5, y1, z), N)
	for g: float in [-1.0, 1.0]:      # (what it stands on, seen from below)
		k.quad(key, W(g * w * 0.5, spring, -t * 0.5), W(g * L * 0.5, spring, -t * 0.5), W(g * L * 0.5, spring, t * 0.5), W(g * w * 0.5, spring, t * 0.5), Vector3.DOWN)
	for j in ln.size() - 1:      # behind the stones' joints: mortar
		var e := (ln[j + 1] - ln[j]).normalized()
		var n := V(-e.y, e.x)
		var p := ln[j] + n * 0.03
		var q := ln[j + 1] + n * 0.03
		k.quad(str(o.get("mortar", key)), W(p.x, p.y, -t * 0.5), W(q.x, q.y, -t * 0.5), W(q.x, q.y, t * 0.5), W(p.x, p.y, t * 0.5), W(-n.x, -n.y, 0))
	var o2 := o.duplicate()
	o2.merge({"z0": -t * 0.5 - 0.03, "z1": t * 0.5 + 0.03, "back": true})
	ring(k, str(o.get("ring", key)), w, spring, rise, o2)
	k.pop()


# ------------------------------------------------------------------ piers
static func courses(k: Kit, key: String, x0: float, x1: float, y0: float, y1: float, o := {}) -> void:
	var h: float = o.get("h", 0.437)
	var out: Callable = o.get("out", Callable())
	var cut: Callable = o.get("cut", Callable())
	var seed_: int = o.get("seed", 0)
	var deep: float = o.get("deep", 0.03)
	var c := 0
	while y0 + h * c < y1 - 0.02:
		var ya := y0 + h * c
		var yb := minf(y1, ya + h)
		var z := float(out.call((ya + yb) * 0.5)) if out.is_valid() else 0.0
		var spans: Array = [Vector2(x0, x1)]
		if cut.is_valid():
			spans = Kit._sub(spans, cut.call(ya, yb))
		for sp: Vector2 in spans:
			var x := sp.x
			var e := sp.y
			if sp.x <= x0 + 1e-4 and o.has("quoin0"):
				x += QUOIN[(c + int(o["quoin0"])) % 2]
			if sp.y >= x1 - 1e-4 and o.has("quoin1"):
				e -= QUOIN[(c + int(o["quoin1"])) % 2]
			var j := 0
			while x < e - 0.01:
				var w := lerpf(0.72, 1.38, P.h1(seed_ + c * 23 + j, 51))
				if e - x - w < 0.45:
					w = e - x
				var r := 0.012 * P.h1(seed_ + c * 23 + j, 52)
				var uo := V(P.h1(seed_ + c * 23 + j, 53) * 2.0, P.h1(seed_ + c * 23 + j, 54) * 2.0)
				var q := JOINT * 0.45
				block(k, str(o.get("wet", key)) if ya < float(o.get("wet_y", -INF)) else key, PackedVector2Array([V(x + q, ya + q), V(x + w - q, ya + q), V(x + w - q, yb - q), V(x + q, yb - q)]), z - deep, z + r, 0.014, false, uo)
				x += w
				j += 1
		c += 1


const QUOIN := [0.98, 0.46]
## out0: how far the face along x stands out (to +z) at a height, out1: how far the other one does (to -x)
static func quoins(k: Kit, key: String, y0: float, y1: float, o := {}) -> void:
	var h: float = o.get("h", 0.437)
	var out: Callable = o.get("out", Callable())
	var c := 0
	while y0 + h * c < y1 - 0.02:
		var ya := y0 + h * c
		var yb := minf(y1, ya + h)
		var z := float(out.call((ya + yb) * 0.5)) if out.is_valid() else 0.0
		var x := float((o["out1"] as Callable).call((ya + yb) * 0.5)) if o.has("out1") else z
		var q := JOINT * 0.45
		k.bx(str(o.get("wet", key)) if ya < float(o.get("wet_y", -INF)) else key, -x - 0.017, ya + q, -float(QUOIN[(c + 1) % 2]) + q, float(QUOIN[c % 2]) - q, yb - q, z + 0.017, 0.020)
		c += 1
