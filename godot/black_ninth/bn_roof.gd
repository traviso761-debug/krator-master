extends RefCounted
## THE ROOFS OF THE HOUSE, from outside: hollow in section, black slate in rolls, their corners drawn up and out, a gilt tongue and a bell on each; the band of
## dyed twigs and two tiers of rafter ends under every one (bn_orn.gd: `eave`). Nine of them on the tower. Tibet's band and wedge windows, Isfahan's curve,
## and a silhouette that somebody may once have seen in a dream of the east. One function goes round any many-sided thing, square or eight-sided.
##   skirt(k, top, yt, foot, yf, o)     a roof that goes round something: from the outline `top` (x, z) at yt out and down to `foot` at yf
##   hip(k, c, half, yf, ridge, yr, o)  a whole roof over a rectangle, with a ridge
##   parapet(k, path, y, h, o)          a flat roof's edge: the band, a wall of two hands, merlons in steps
##   slit(k, hue, w, h, lit)            one of the tower's windows, as it is seen from below (part): a wedge frame, a hood, lit paper behind bars
##   bell(k), tongue(k), banner(k, h)   what stands and hangs on roofs (parts)
##   kiosk(k, r, h, o)                  a small eight- or four-sided pavilion on columns, with a roof of its own (part)
##   spire(k, h)                        the point of the whole house (part)

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const OUTSIDE := Vector2(0, 1e4)      # `at`, for a band that goes round something from outside: its first stretch looks south


## the paper in the tower's windows: `tw.<hue>`. How bright it is follows the hour (black_ninth.gd: by_sun; [the material, by day, by night] in `PAPERS`)
static var PAPERS: Array = []
static func materials(m: RefCounted) -> void:
	PAPERS = []
	for h: String in BnPlan.EIGHT:
		BnMats.variant(m, "p." + h, "tw." + h, {"energy": 0.62 if h != "white" else 0.80, "flick": 0.4})
		var s: ShaderMaterial = ((m.get("added") as Dictionary)["tw." + h] as Dictionary)["mat"]
		PAPERS.append([s, 0.22 if h != "white" else 0.30, 0.74 if h != "white" else 0.95])
		# (and behind the windows that are nailed up: nobody sits there, and a third of the light finds its way round)
		BnMats.variant(m, "p." + h, "td." + h, {"energy": 0.20, "flick": 0.0})
		PAPERS.append([((m.get("added") as Dictionary)["td." + h] as Dictionary)["mat"], 0.08, 0.27 if h != "white" else 0.35])


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func sq(hx: float, hz: float, c := Vector2.ZERO) -> PackedVector2Array:
	return PackedVector2Array([c + V(-hx, hz), c + V(hx, hz), c + V(hx, -hz), c + V(-hx, -hz)])      # S, E, N, W: side 0 looks south, 1 east, 2 north, 3 west


static func ngon(n: int, r: float, first := 0.0, c := Vector2.ZERO) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n:
		var a := deg_to_rad(first) - TAU * j / n
		p.append(c + V(cos(a), sin(a)) * r)
	return p


## o: lift .75 (how much a corner rises), push .35 (and how far it goes out), reach 1.9 (how far from the corner that begins), hollow 1.75, roll .62 (metres
##    between two rolls, 0 none), key, edge .15 (the fascia), line (its gilt), soffit [y at the wall, inset of the wall from `top`'s side], under (its stuff),
##    ends (a gilt disc at the foot of every roll), hips true, bells true, snow 0 (how much of the last one lies on it still: `_old_snow`), skip [sides], cut {side: [[from, to]]} (metres from the side's middle, its own left
##    to right as seen from outside), raf true (a tier of rafter ends behind the fascia)
static func skirt(k: Kit, top: PackedVector2Array, yt: float, foot: PackedVector2Array, yf: float, o := {}) -> void:
	var m := top.size()
	var lift: float = o.get("lift", 0.75)
	var push: float = o.get("push", 0.35)
	var reach: float = o.get("reach", 1.9)
	var hol: float = o.get("hollow", 1.75)
	var roll: float = o.get("roll", 0.62)
	var key: String = o.get("key", "n.slate")
	var under: String = o.get("under", "n.lac")
	var fas: float = o.get("edge", 0.15)
	var line: String = o.get("line", "n.giltb")
	var skip: Array = o.get("skip", [])
	var cuts: Dictionary = o.get("cut", {})
	var cen := Vector2.ZERO
	for p: Vector2 in foot:
		cen += p / m
	var nv := 6
	for j in m:
		if j in skip:
			continue
		var a0 := top[j]
		var a1 := top[(j + 1) % m]
		var b0 := foot[j]
		var b1 := foot[(j + 1) % m]
		var L := b0.distance_to(b1)
		var d0 := (b0 - a0).normalized()
		var d1 := (b1 - a1).normalized()
		var at := func(s: float, v: float) -> Vector3:      # s: metres along the foot from its left end
			var u := s / L
			var p := a0.lerp(a1, u).lerp(b0.lerp(b1, u), v)
			var l := lerpf(a0.distance_to(a1), L, v)
			var e0 := exp(-pow(u * l / reach, 1.35)) * pow(v, 1.6)
			var e1 := exp(-pow((1.0 - u) * l / reach, 1.35)) * pow(v, 1.6)
			p += d0 * push * e0 + d1 * push * e1
			return W(p.x, yt - (yt - yf) * (1.0 - pow(1.0 - v, hol)) + lift * (e0 + e1), p.y)
		var half_v := [a0.distance_to(a1) * 0.5, L * 0.5]
		var plumb := func(s: float, v: float, s0: float, s1: float) -> float:      # (a cut goes straight in from the eave to the wall, not along the fan of the rolls: what goes through it, a stair, a door, is as wide up there as down here)
			var hv := lerpf(half_v[0], half_v[1], v)
			var lo := s0 if s0 < 0.01 else L * clampf(0.5 + (s0 - L * 0.5) / (2.0 * hv), 0.0, 1.0)
			var hi := s1 if s1 > L - 0.01 else L * clampf(0.5 + (s1 - L * 0.5) / (2.0 * hv), 0.0, 1.0)
			return lerpf(lo, hi, (s - s0) / (s1 - s0))
		var spans: Array = [[0.0, L]]
		for c: Array in cuts.get(j, []):
			var ns: Array = []
			for q: Array in spans:
				var x0: float = L * 0.5 + float(c[0])
				var x1: float = L * 0.5 + float(c[1])
				if x0 > float(q[0]) + 0.1:
					ns.append([q[0], minf(q[1], x0)])
				if x1 < float(q[1]) - 0.1:
					ns.append([maxf(q[0], x1), q[1]])
			spans = ns
		var mid := (b0 + b1) * 0.5
		var u3 := W((b1 - b0).x / L, 0, (b1 - b0).y / L)
		var ae := (b1 - b0) / L
		var fall := mid - (a0 + a1) * 0.5      # (which way it falls: away from what it goes round, or into a yard)
		if (fall - ae * fall.dot(ae)).length() < 0.05:
			fall = mid - cen
		var out := (fall - ae * fall.dot(ae)).normalized()
		var o3 := W(out.x, 0, out.y)
		# how far along the foot the soffit's inner edge begins and ends for every metre it goes in: as much as that at a right angle, less at an octagon's corner,
		# and at a corner that points inward it is the longer one of the two
		var turn := func(i: int, e: Vector2) -> float:
			var n := (foot[i] + foot[(i + 1) % m] - top[i] - top[(i + 1) % m]) * 0.5
			var u := (foot[(i + 1) % m] - foot[i]).normalized()
			n = (n - u * n.dot(u)).normalized()
			return 0.0 if absf(e.dot(n)) < 0.05 or n.length() < 0.5 else (1.0 - out.dot(n)) / e.dot(n)
		var t0: float = turn.call((j + m - 1) % m, -ae)
		var t1: float = turn.call((j + 1) % m, ae)
		var sg := -1.0 if u3.cross(o3).y < 0.0 else 1.0      # (its slates look up whichever way round the outline goes)
		for q: Array in spans:
			var s0: float = q[0]
			var s1: float = q[1]
			# where its columns stand: at every roll four, and close together at the corners
			var ss := PackedFloat32Array()
			var bump := PackedFloat32Array()
			if roll > 0.0:
				var nr := maxi(1, roundi((s1 - s0) / roll))
				var st := (s1 - s0) / nr
				for c in nr:
					var x := s0 + st * c
					for t: Array in [[0.0, 0.0], [0.36, 0.0], [0.42, 0.055], [0.5, 0.085], [0.58, 0.055], [0.64, 0.0]]:
						if c > 0 or float(t[0]) >= 0.0:
							ss.append(x + st * float(t[0]))
							bump.append(t[1])
				ss.append(s1)
				bump.append(0.0)
			else:
				var nr := maxi(6, roundi((s1 - s0) / 0.9))
				for c in nr + 1:
					ss.append(lerpf(s0, s1, float(c) / nr))
					bump.append(0.0)
			var rows: Array = []
			for r in nv:
				var v := float(r) / (nv - 1)
				var row := PackedVector3Array()
				for c in ss.size():
					row.append((at.call(plumb.call(ss[c], v, s0, s1), v) as Vector3) + Vector3(0, bump[c], 0))
				rows.append(row)
			k.sheet(key, rows, false, sg, false, true)
			# the fascia: black, a gilt line on it, and what is under the eave
			var cs := PackedFloat32Array()
			var nc := maxi(4, roundi((s1 - s0) / 0.8))
			for c in nc + 1:
				cs.append(lerpf(s0, s1, float(c) / nc))
			if s0 < 0.01:
				cs.append_array([s0 + 0.2, s0 + 0.5])
			if s1 > L - 0.01:
				cs.append_array([s1 - 0.2, s1 - 0.5])
			cs.sort()
			var e_top := PackedVector3Array()
			var e_mid := PackedVector3Array()
			var e_low := PackedVector3Array()
			var e_bot := PackedVector3Array()
			for s: float in cs:
				var p: Vector3 = at.call(s, 1.0)
				e_top.append(p + Vector3(0, 0.02, 0) + o3 * 0.02)
				e_mid.append(p + Vector3(0, -0.05, 0) + o3 * 0.03)
				e_low.append(p + Vector3(0, -0.05, 0) + o3 * 0.005)
				e_bot.append(p + Vector3(0, -fas, 0) + o3 * 0.005)
			k.sheet(line, [e_top, e_mid, e_low], false, sg, false)
			k.sheet(under, [e_low, e_bot], false, sg, false)
			if o.has("soffit"):
				var sy: float = (o["soffit"] as Array)[0]
				var si: float = (o["soffit"] as Array)[1]      # how far behind the foot's line the wall stands
				var inn := PackedVector3Array()
				var f0 := t0 * si
				var f1 := L - t1 * si
				if f0 > f1:
					f0 = L * t0 / (t0 + t1)
					f1 = f0
				for s: float in cs:
					var f := f0 if s < 0.01 else (f1 if s > L - 0.01 else clampf(s, maxf(f0, 0.0), minf(f1, L)))
					var b := b0.lerp(b1, f / L) - out * si
					inn.append(W(b.x, sy, b.y))
				k.sheet(under, [e_bot, inn], false, sg, false)
				if o.get("raf", true):
					var yb := yf - fas
					var n0 := s0 + (reach * 0.8 if s0 < 0.01 else 0.1)
					var n1 := s1 - (reach * 0.8 if s1 > L - 0.01 else 0.1)
					if n1 - n0 > 0.6:
						var p0 := b0.lerp(b1, n0 / L) - out * 0.62
						var p1 := b0.lerp(b1, n1 / L) - out * 0.62
						var ym := lerpf(yb, sy, 0.62 / maxf(si, 0.63)) - 0.055
						O.rafters(k, p0, p1, out, ym, 0.11, 0.42, under, "n.tip", "n.lacr", 3.0, 190.0)
			# the ends of a cut: the roof's thickness shows; and where there is a soffit, boards down to it (one looked into the roof beside the balcony it was cut for)
			for w: Array in [[s0, s0 > 0.01, -1.0], [s1, s1 < L - 0.01, 1.0]]:
				if bool(w[1]):
					var rp := PackedVector3Array()
					var lo := PackedVector3Array()
					var ft: Vector3 = at.call(plumb.call(w[0], 1.0, s0, s1), 1.0)
					for r in nv:
						var p: Vector3 = at.call(plumb.call(w[0], float(r) / (nv - 1), s0, s1), float(r) / (nv - 1))
						var low := p.y - 0.30
						if o.has("soffit"):
							low = minf(low, lerpf(ft.y - fas, float((o["soffit"] as Array)[0]), clampf((ft - p).dot(o3) / maxf(float((o["soffit"] as Array)[1]), 0.1), 0.0, 1.0)))
						rp.append(p + Vector3(0, 0.05, 0))
						lo.append(W(p.x, low, p.z))
					k.sheet(under, [rp, lo], false, 1.0, true)
			if o.get("ends", true) and roll > 0.0:
				var nr := maxi(1, roundi((s1 - s0) / roll))
				var st := (s1 - s0) / nr
				for c in nr:
					var p: Vector3 = at.call(s0 + st * (c + 0.5), 1.0)
					k.put(_end(k), Transform3D(Basis(Vector3.UP, atan2(out.x, out.y)), p + Vector3(0, 0.03, 0) + o3 * 0.03))
			if float(o.get("snow", 0.0)) > 0.0 and roll > 0.0:
				var lee := 0.40 + 0.60 * maxf(out.y, 0.0) + 0.25 * maxf(out.x, 0.0)      # (the sun goes round by the north)
				_old_snow(k, func(s: float, v: float) -> Vector3: return at.call(plumb.call(s, v, s0, s1), v), V(s0, s1), L, a0.distance_to(a1), ((a0 + a1) * 0.5).distance_to(mid) * 1.08, float(o["snow"]) * minf(lee, 1.0), sg, roll, bool(o.get("hips", true)), roundi(cen.x * 3.0 + cen.y) + j * 17)
		# the hip at this side's left end
		if o.get("hips", true) and not ((j + m - 1) % m) in skip:
			var pts := PackedVector3Array()
			for r in 9:
				pts.append((at.call(0.0, r / 8.0) as Vector3) + Vector3(0, 0.10, 0))
			k.tube("n.lac", pts, 0.135, 7, true)
			var g := PackedVector3Array()
			for p: Vector3 in pts:
				g.append(p + Vector3(0, 0.115, 0))
			k.tube(line, g, 0.035, 5, true)
			var e := pts[8]
			var d := pts[8] - pts[7]
			k.put(tongue(k), Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), e))
			if o.get("bells", true):
				k.put(bell(k), Transform3D(Basis.IDENTITY, e + W(d0.x, 0, d0.y) * 0.02 + Vector3(0, -0.12 - fas, 0)))


## WHAT IS LEFT OF THE LAST SNOW on one side of a roof: under the ridge, where it lay deepest, in tongues down the pans with the rolls coming up through it, and
## along the hips; without it a black roof under a night sky is a hole with a gilt rim. at.call(s, v): a place on it, s metres along the foot (from q.x to q.y of
## L; `top` long above), v from the ridge (0) to the eave (1), d metres; much: how much lies
static func _old_snow(k: Kit, at: Callable, q: Vector2, L: float, top: float, d: float, much: float, sg: float, roll: float, hips: bool, seed: int) -> void:
	var rows: Array = []
	var nr := maxi(1, roundi((q.y - q.x) / roll))
	for r in 5:
		var t: float = [0.0, 0.25, 0.60, 0.88, 1.0][r]
		var row := PackedVector3Array()
		for c in nr * 2 + 1:      # (a pan, a roll, a pan)
			var s := lerpf(q.x, q.y, c / (nr * 2.0))
			var pan := c % 2 == 0
			var x := s * lerpf(top, L, 0.12) / L
			var m := much * d * (0.035 + 0.40 * pow(_n1(x / 3.3, seed), 2.2) + 0.09 * _n1(x / 0.8, seed + 5)) + (0.10 + 0.34 * _n1(x / 0.5, seed + 9) if pan else 0.05)
			var up: float = [0.13, 0.145, 0.13, 0.10, 0.055][r] if not pan else [0.13, 0.135, 0.105, 0.05, -0.02][r]
			row.append((at.call(s, (0.10 + m * t) / d) as Vector3) + Vector3(0, up, 0))
		rows.append(row)
	k.sheet("n.snow", rows, false, sg, false, true)
	if not hips or much < 0.5:
		return
	for e in 2:
		if (q.x > 0.01) if e == 0 else (q.y < L - 0.01):      # (this end is a cut and no hip)
			continue
		rows = []
		var n := maxi(6, roundi(d / 0.55))
		for r in n + 1:
			var v := lerpf(0.05, 0.95, float(r) / n)
			var w := much * (0.17 + 0.62 * pow(_n1(v * d / 1.7, seed + 31 + e), 2.0)) * (1.0 if r > 0 and r < n else 0.4)
			var row := PackedVector3Array()
			for c in 4:
				var t: float = [0.0, 0.45, 0.8, 1.0][c if e == 0 else 3 - c]
				var s := minf((0.06 + w * t) * L / lerpf(top, L, v), L * 0.5)
				row.append((at.call(s if e == 0 else L - s, v) as Vector3) + Vector3(0, 0.15 * (1.0 - t * t) - 0.02 * t, 0))
			rows.append(row)
		k.sheet("n.snow", rows, false, sg, false, true)


static func _n1(x: float, seed: int) -> float:      # (0 to 1, smooth, the same on every machine)
	var i := floori(x)
	return lerpf(float(hash([i, seed, 77]) & 0xffff), float(hash([i + 1, seed, 77]) & 0xffff), smoothstep(0.0, 1.0, x - i)) / 65535.0


## the gilt disc at the foot of a roll (part, looks to +z)
static func _end(k: Kit) -> String:
	if not k.has_part("rf_end"):
		var p := k.part("rf_end", 230.0)
		p.lathe_z("n.giltb", W(0, 0, 0.0), 0.085, 0.03, 8)
	return "rf_end"


## what a corner ends in: a tongue of gilt bronze that curls up and back (part; runs out along +z from the hip's foot)
static func tongue(k: Kit) -> String:
	if not k.has_part("rf_tongue"):
		var p := k.part("rf_tongue", 700.0)
		# a horn, thick at its root and sharp at its end. (It curled back upon itself once, and stood before the planet as a question mark)
		var pts := Kit.bend(PackedVector3Array([W(0, -0.02, -0.30), W(0, 0.04, 0.0), W(0, 0.15, 0.30), W(0, 0.36, 0.55), W(0, 0.68, 0.68), W(0, 1.02, 0.64), W(0, 1.32, 0.48)]), 0.12, 3)
		var thick := PackedFloat32Array()
		for j in pts.size():
			thick.append(0.088 * pow(1.0 - float(j) / pts.size(), 0.75) + 0.004)
		p.tube("n.gilt", pts, thick, 8, true)
		p.tube("n.gilt", PackedVector3Array([W(0, 0.30, 0.50), W(0, 0.36, 0.74), W(0, 0.52, 0.92)]), PackedFloat32Array([0.05, 0.035, 0.006]), 6, true)
		p.tube("n.gilt", PackedVector3Array([W(0, 0.12, 0.26), W(0, 0.10, 0.48), W(0, 0.20, 0.62)]), PackedFloat32Array([0.045, 0.03, 0.006]), 6, true)
		p.ball("n.gilt", W(0, 0.10, -0.02), 0.15, 10, 0.8)
	return "rf_tongue"


## a bell with a leaf of iron under it, for the wind (part; hangs from its origin)
static func bell(k: Kit) -> String:
	if not k.has_part("rf_bell"):
		var p := k.part("rf_bell", 260.0)
		p.tube("n.iron", PackedVector3Array([W(0, 0.16, 0), W(0, -0.10, 0)]), 0.012, 4)
		p.push(p.at(W(0, -0.44, 0)))
		p.lathe("n.gilt", PackedVector2Array([V(0.17, 0.0), V(0.155, 0.06), V(0.125, 0.14), V(0.115, 0.24), V(0.09, 0.31), V(0.03, 0.34), V(0.0, 0.345)]), 12)
		p.lathe("n.iron", PackedVector2Array([V(0.0, 0.05), V(0.165, 0.004)]), 12)      # (its inside, from below)
		p.tube("n.iron", PackedVector3Array([W(0, 0.05, 0), W(0, -0.20, 0)]), 0.008, 4)
		p.bx("n.gilt", -0.075, -0.40, -0.004, 0.075, -0.20, 0.004, 0.0, "")
		p.pop()
	return "rf_bell"


## a banner that never blows: a drum of black cloth between gilt rings, on a parapet's corner (part)
static func banner(k: Kit, h := 1.9) -> String:
	var nm := "rf_ban_%d" % roundi(h * 100.0)
	if not k.has_part(nm):
		var p := k.part(nm, 700.0)
		var r := h * 0.20
		p.bx("n.cut", -r * 1.25, 0.0, -r * 1.25, r * 1.25, h * 0.10, r * 1.25, 0.02, "b")
		for j in 3:
			var y0 := h * (0.12 + 0.24 * j)
			p.lathe("n.gilt", PackedVector2Array([V(r * 1.04, y0), V(r * 1.10, y0 + h * 0.015), V(r * 1.04, y0 + h * 0.03)]), 14)
			p.lathe("c.black", PackedVector2Array([V(r, y0 + h * 0.03), V(r * 0.93, y0 + h * 0.12), V(r, y0 + h * 0.24)]), 14)
		p.lathe("n.gilt", PackedVector2Array([V(r * 1.12, h * 0.84), V(r * 1.16, h * 0.86), V(r * 0.9, h * 0.89), V(r * 0.35, h * 0.91), V(r * 0.30, h * 0.93), V(r * 0.42, h * 0.95), V(r * 0.30, h * 0.98), V(r * 0.06, h * 1.0), V(0.0, h * 1.07)]), 14)
	return nm


## a flat roof's edge along a path (its wall-head at y): the band under it, two hands of wall, a gilt string, merlons in steps. at: a point outside
static func parapet(k: Kit, path: PackedVector2Array, y: float, h: float, o := {}) -> void:
	var closed: bool = o.get("closed", false)
	var at: Vector2 = o.get("at", V(0, 1000))
	var s: float = o.get("s", 1.0)
	var key: String = o.get("key", "n.wall")
	var eo := {"at": at, "closed": closed, "boss": o.get("boss", 1.3), "twig": o.get("twig", "n.twig"), "far": o.get("far", 190.0), "gap": o.get("gap", 2.6)}
	O.eave(k, path, y - s, s, eo)
	if o.has("wall"):      # (what stands on the eave is not closed: its own path)
		path = o["wall"]
		closed = false
	var so := {"closed": closed, "at": at}
	k.sweep(key, path, PackedVector2Array([V(0.10, 0.0), V(0.06, h), V(-0.44, h), V(-0.44, -0.2)]), y, so)
	k.sweep("n.dry", path, PackedVector2Array([V(0.06, h), V(0.16, h), V(0.16, h + 0.07), V(-0.54, h + 0.07), V(-0.54, h), V(-0.44, h)]), y, so)
	if not o.get("merlons", true):
		return
	var m := path.size()
	for j in (m if closed else m - 1):
		var a := path[j]
		var b := path[(j + 1) % m]
		var L := a.distance_to(b)
		var n := int(L / 1.55)
		if n < 1:
			continue
		var d := (b - a) / L
		for c in n:
			var p := a + d * (L * (c + 0.5) / n)
			k.put(_merlon(k), Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), W(p.x, y + h + 0.07, p.y)))


static func _merlon(k: Kit) -> String:
	if not k.has_part("rf_mer"):
		var p := k.part("rf_mer", 420.0)
		for q: Array in [[0.46, 0.0, 0.24], [0.30, 0.24, 0.46], [0.14, 0.46, 0.68]]:
			p.bx("n.dry", -float(q[0]), q[1], -0.17, float(q[0]), q[2], 0.17, 0.012, "b")
	return "rf_mer"


## a whole roof over a rectangle with a ridge along x (o: along "z"), and what stands on the ridge's ends
static func hip(k: Kit, c: Vector2, half: Vector2, yf: float, ridge: float, yr: float, o := {}) -> void:
	var foot := sq(half.x, half.y, c)
	var z: bool = str(o.get("along", "x")) == "z"
	var top := sq(0.12 if z else ridge, ridge if z else 0.12, c)
	skirt(k, top, yr, foot, yf, o)
	var e := V(0, ridge) if z else V(ridge, 0)
	k.tube("n.lac", PackedVector3Array([W(c.x - e.x, yr + 0.12, c.y - e.y), W(c.x + e.x, yr + 0.12, c.y + e.y)]), 0.20, 8, true)
	k.tube("n.giltb", PackedVector3Array([W(c.x - e.x, yr + 0.33, c.y - e.y), W(c.x + e.x, yr + 0.33, c.y + e.y)]), 0.05, 6, true)
	if o.get("horns", true):
		for s: float in [-1.0, 1.0]:
			k.put(finial(k, o.get("fin", 1.0)), k.at(W(c.x + e.x * s, yr + 0.25, c.y + e.y * s)))


## a pot, a neck and a flame, gilt (part)
static func finial(k: Kit, h := 1.0) -> String:
	var nm := "rf_fin_%d" % roundi(h * 100.0)
	if not k.has_part(nm):
		var p := k.part(nm, 700.0)
		p.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * h), Vector3.ZERO))
		p.lathe("n.gilt", PackedVector2Array([V(0.24, 0.0), V(0.24, 0.05), V(0.14, 0.09), V(0.12, 0.16), V(0.23, 0.26), V(0.27, 0.36), V(0.22, 0.46), V(0.11, 0.52), V(0.09, 0.58), V(0.15, 0.63), V(0.09, 0.69), V(0.07, 0.80), V(0.10, 0.88), V(0.05, 1.02), V(0.0, 1.28)]), 14)
		p.pop()
	return nm


## a window of the tower as one sees it from below (part, foot's middle at the origin, looks to +z): a wedge of black round it, the storey's colour in a line,
## paper with a lamp somewhere behind it, bars; a hood in two steps on small beam-ends. lit false: shuttered
static func slit(k: Kit, hue: String, w: float, h: float, lit := true, shut := false) -> String:
	var nm := "sl_%s_%d_%d_%d" % [hue, roundi(w * 100.0), roundi(h * 100.0), int(lit) + (2 if shut else 0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 900.0)
	var hw := w * 0.5
	var out := 0.34
	var up := 0.18
	O.slab(p, "n.bas.b", PackedVector2Array([V(-hw - out, 0), V(-hw - 0.004, 0), V(-hw - 0.004, h + 0.004), V(hw + 0.004, h + 0.004), V(hw + 0.004, 0), V(hw + out, 0), V(hw + up, h + 0.26), V(-hw - up, h + 0.26)]), -0.02, 0.10, {"bot": false})
	for s: float in [-1.0, 1.0]:      # (the lacquer in the storey's colour lies four millimetres before the stone)
		p.bx("l." + hue if hue != "black" else "n.lac", minf(s * hw, s * (hw + 0.07)), 0.0, 0.0, maxf(s * hw, s * (hw + 0.07)), h + 0.07, 0.135, 0.0, "nb")
	p.bx("l." + hue if hue != "black" else "n.lac", -hw, h, 0.0, hw, h + 0.07, 0.135, 0.0, "new")
	if shut and hue != "black":
		# (a band of colour goes round every storey, and behind most of it is wall, or a stair, or somebody who has heard one: a lattice of laths, nailed shut)
		p.quad("td." + hue, W(-hw, 0, 0.02), W(hw, 0, 0.02), W(hw, h, 0.02), W(-hw, h, 0.02), Vector3.BACK)
		for d: float in [-1.0, 1.0]:
			var c := 0.09
			while c < w + h:
				var a := V(maxf(0.0, c - h), minf(c, h))
				var b := V(minf(c, w), maxf(0.0, c - w))
				var n := V(1, 1).normalized() * 0.019
				var q: Array = [a - n, b - n, b + n, a + n]
				p.face("n.lac", PackedVector3Array(q.map(func(t: Vector2) -> Vector3: return W(d * clampf(t.x - hw, -hw, hw), clampf(t.y, 0.0, h), 0.052 + 0.012 * d))), Vector3.BACK)
				c += 0.165
	elif lit:
		p.quad("tw." + hue, W(-hw, 0, 0.02), W(hw, 0, 0.02), W(hw, h, 0.02), W(-hw, h, 0.02), Vector3.BACK)
	else:
		p.quad("n.lac", W(-hw, 0, 0.02), W(hw, 0, 0.02), W(hw, h, 0.02), W(-hw, h, 0.02), Vector3.BACK)
	var nb := maxi(2, roundi(w / 0.30)) if not shut else 1
	for j in range(1, nb):
		var x := -hw + w * j / nb
		p.bx("n.lac", x - 0.022, 0.0, 0.02, x + 0.022, h, 0.06, 0.0, "ntb")
	var ny := maxi(3, roundi(h / 0.42)) if not shut else 2
	for j in range(1, ny):
		var y := h * j / ny
		p.bx("n.lac", -hw, y - 0.018, 0.02, hw, y + 0.018, 0.055, 0.0, "new")
	p.bx("n.bas.b", -hw - out - 0.10, -0.14, -0.02, hw + out + 0.10, 0.0, 0.22, 0.01, "n")
	var x1 := hw + up + 0.16
	p.bx("n.lac", -x1, h + 0.26, -0.02, x1, h + 0.33, 0.20, 0.0, "n")
	for j in 5:
		var x := lerpf(-x1 + 0.10, x1 - 0.10, j / 4.0)
		p.bx("n.lac", x - 0.055, h + 0.33, -0.02, x + 0.055, h + 0.45, 0.36, 0.0, "nt")
		p.bx("n.giltb", x - 0.04, h + 0.345, 0.355, x + 0.04, h + 0.435, 0.365, 0.0, "n")
	p.bx("n.slate", -x1 - 0.12, h + 0.45, -0.02, x1 + 0.12, h + 0.53, 0.52, 0.0, "n")
	if hue != "black":
		# the short curtain every window of this country has, in the storey's own colour
		var nf := 5
		for j in nf:
			var a := lerpf(-x1, x1, float(j) / nf)
			var b := lerpf(-x1, x1, float(j + 1) / nf)
			var m := (a + b) * 0.5
			p.quad("c." + hue, W(a, h + 0.12, 0.43), W(m, h + 0.12, 0.49), W(m, h + 0.45, 0.49), W(a, h + 0.45, 0.43), Vector3(-0.4, 0, 1).normalized())
			p.quad("c." + hue, W(m, h + 0.12, 0.49), W(b, h + 0.12, 0.43), W(b, h + 0.45, 0.43), W(m, h + 0.45, 0.49), Vector3(0.4, 0, 1).normalized())
	return nm


## a pavilion on columns (part; middle of its floor at the origin): sides 4 or 8, the columns' ring r, their height h. o: lamp (a red lantern in it)
static func kiosk(k: Kit, r: float, h: float, o := {}) -> String:
	var n: int = o.get("n", 8)
	var nm := "rf_ki_%d_%d_%d" % [n, roundi(r * 100.0), roundi(h * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 900.0)
	var first := 180.0 / n + 90.0
	p.prism("n.cut", ngon(n, r * 1.24, first), 0.0, 0.16, {"bot": false})
	p.prism("n.bas.b", ngon(n, r * 1.14, first), 0.16, 0.30, {"bot": false})
	var ring := ngon(n, r, first)
	for q: Vector2 in ring:
		p.push(p.at(W(q.x, 0.30, q.y)))
		p.lathe("n.lac", PackedVector2Array([V(0.15, 0.0), V(0.15, 0.12), V(0.10, 0.18), V(0.085, h * 0.55), V(0.075, h - 0.62), V(0.13, h - 0.52), V(0.15, h - 0.44), V(0.15, h - 0.30)]), 9)
		p.lathe("n.gilt", PackedVector2Array([V(0.105, 0.18), V(0.125, 0.22), V(0.098, 0.26)]), 9)
		p.pop()
	# arches between, cusped
	for j in n:
		var a := ring[j]
		var b := ring[(j + 1) % n]
		var m := (a + b) * 0.5
		var w := a.distance_to(b)
		p.push(Transform3D(Basis(Vector3.UP, atan2(m.x, m.y)), W(m.x, 0.30, m.y)))
		O.cusped(p, "n.ganch", w - 0.14, h - 0.30, {"spring": h * 0.52, "foils": 5, "depth": 0.07, "t": 0.10, "back": true, "lw": 0.014})
		p.pop()
	p.taper("n.lac", ngon(n, r * 1.06, first), h, ngon(n, r * 1.30, first), h + 0.20)
	p.prism("n.giltb", ngon(n, r * 1.31, first), h + 0.20, h + 0.25, {"bot": false, "top": false})
	var rh: float = o.get("roof", r * 1.05)
	skirt(p, ngon(n, 0.16, first), h + 0.25 + rh, ngon(n, r * 1.62, first), h + 0.22, {"lift": 0.22, "push": 0.10, "reach": 0.55, "roll": 0.0, "ends": false, "bells": false, "soffit": [h + 0.20, r * 0.40], "raf": false, "edge": 0.08, "hollow": 2.0, "hips": false})
	for q: Vector2 in ngon(n, 1.0, first):
		var pts := PackedVector3Array()
		for t in 7:
			var v := t / 6.0
			var rr := lerpf(0.16, r * 1.62 + 0.10 * pow(v, 1.6), v)
			pts.append(W(q.x * rr, h + 0.25 + rh - (rh + 0.03) * (1.0 - pow(1.0 - v, 2.0)) + 0.22 * pow(v, 1.6) + 0.05, q.y * rr))
		p.tube("n.giltb", pts, 0.035, 5, true)
	p.push(p.at(W(0, h + 0.18 + rh, 0)))
	p.lathe("n.gilt", PackedVector2Array([V(0.26, 0.0), V(0.24, 0.10), V(0.12, 0.16), V(0.20, 0.30), V(0.16, 0.42), V(0.07, 0.50), V(0.10, 0.58), V(0.05, 0.70), V(0.0, 1.0)]), 12)
	p.pop()
	return nm


## the point of the house, h metres: a black pot, eight gilt rings that shrink, a gap where the ninth is left out, and over the gap a wheel with a sword
## through it, point up (part; the wheel looks to +z)
static func spire(k: Kit, h: float) -> String:
	if not k.has_part("rf_spire"):
		var p := k.part("rf_spire", 4000.0)
		var s := h / 14.0
		p.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), Vector3.ZERO))
		p.lathe("n.lac", PackedVector2Array([V(1.25, 0.0), V(1.25, 0.25), V(0.95, 0.40), V(0.80, 0.75), V(1.10, 1.35), V(1.20, 1.90), V(1.02, 2.40), V(0.62, 2.75)]), 24)
		p.lathe("n.gilt", PackedVector2Array([V(1.30, 0.22), V(1.36, 0.30), V(1.24, 0.38)]), 24)
		p.lathe("n.gilt", PackedVector2Array([V(1.21, 1.62), V(1.27, 1.72), V(1.20, 1.82)]), 24)
		p.bx("n.gilt", -0.66, 2.75, -0.66, 0.66, 3.30, 0.66, 0.05)
		p.lathe("n.iron", PackedVector2Array([V(0.30, 3.30), V(0.10, 9.6), V(0.07, 11.4)]), 10)
		for j in 8:
			var y := 3.62 + 0.62 * j
			var r := 0.86 - 0.075 * j
			p.lathe("n.gilt", PackedVector2Array([V(0.10, y - 0.05), V(r * 0.8, y - 0.09), V(r, y), V(r * 0.86, y + 0.13), V(0.10, y + 0.17)]), 22)
		p.pop()
		p.push(p.at(W(0, 11.75 * s, 0)))
		O.wheel(p, 1.30 * s, {"thick": 0.14 * s, "seg": 40, "beads": 0})
		p.pop()
	return "rf_spire"


# ------------------------------------------------------------------ on the turntable
static func sample(k: Kit) -> void:
	k.wall("n.wall", V(-5, 5), V(5, 5), 0.6, 0.0, 6.0, [], {"at": V(0, 20)})
	k.wall("n.wall", V(5, 5), V(5, -5), 0.6, 0.0, 6.0, [], {"at": V(20, 0)})
	k.wall("n.wall", V(-5, 5), V(-5, -5), 0.6, 0.0, 6.0, [], {"at": V(-20, 0)})
	skirt(k, sq(4.5, 4.5), 7.0, sq(7.4, 7.4), 5.3, {"soffit": [5.65, 2.4]})
	O.eave(k, sq(5, 5), 4.55, 1.1, {"closed": true, "at": OUTSIDE})
	for j in 3:
		k.put(slit(k, ["crimson", "saffron", "white"][j], 0.95, 2.2), k.at(W(-3.0 + 3.0 * j, 1.2, 5.0)))
	k.put(kiosk(k, 1.35, 2.6), k.at(W(0, 7.0, 0)))
	k.put(banner(k), k.at(W(9.5, 0, 4)))
	k.put(spire(k, 7.0), k.at(W(13.5, 0, 0)))
	hip(k, V(-13, 0), V(4.2, 3.2), 3.0, 2.0, 5.0, {"soffit": [3.2, 0.8]})
	parapet(k, PackedVector2Array([V(9, -4), V(17, -4)]), 3.0, 0.6, {"at": V(12, 20)})
	k.bx("n.wall", 9.0, 0.0, -4.5, 17.0, 3.0, -4.0)
