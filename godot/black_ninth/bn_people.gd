extends RefCounted
## OTHER PEOPLE (bn_z_s5.gd, and wherever somebody's clothes hang without him): an official, a bride, a beggar, on a hook, with the face that goes with them. All of
## them are the shape they have when one sees them across a street; what is alike in all of them is the lining, which is turquoise: so that one of the house knows another
## when the wind blows. A part stands on y 0 as he would stand, looks to +z, and hangs from a rail at y RAIL.
##   coat(k, kind, pal, fine) -> part     hat(k, kind, pal) -> part     face(k, v, fine) -> part (porcelain: its chin at y 1.475)
##   person(k, i, xf, o)                  all of him at once: o {fine, bare (no face), hat (false: none), shoes}
## fine: 0 for the back rows (about 700 triangles), 1 for whoever is stood before

const Kit := preload("res://sanctum/sn_kit.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")

const RAIL := 1.98
const KINDS := ["drover", "clerk", "soldier", "lady", "monk", "servant", "lord", "porter", "beggar", "bride"]
## [the hem, half the shoulders, the chest, how high the waist, half the waist, half the hem, how deep he is for his width, folds, how deep they are, the gap at the neck, at the
##  belt, at the hem (radians to either side), the sleeve's end, its width there]
const CUT := {
	"drover": [0.36, 0.235, 0.265, 0.98, 0.235, 0.310, 0.62, 7, 0.020, 0.46, 0.06, 0.24, 0.66, 0.105],
	"clerk": [0.10, 0.205, 0.205, 0.96, 0.185, 0.225, 0.56, 6, 0.012, 0.26, 0.05, 0.12, 0.84, 0.080],
	"soldier": [0.60, 0.245, 0.250, 1.00, 0.205, 0.285, 0.58, 9, 0.012, 0.30, 0.05, 0.16, 0.92, 0.075],
	"lady": [0.03, 0.190, 0.185, 1.12, 0.165, 0.390, 0.72, 8, 0.030, 0.34, 0.05, 0.10, 0.80, 0.065],
	"monk": [0.12, 0.215, 0.225, 1.02, 0.225, 0.300, 0.60, 7, 0.026, 0.40, 0.18, 0.12, 1.02, 0.090],
	"servant": [0.16, 0.215, 0.215, 0.98, 0.195, 0.255, 0.56, 6, 0.014, 0.24, 0.05, 0.18, 0.84, 0.078],
	"lord": [0.08, 0.320, 0.300, 0.94, 0.260, 0.360, 0.66, 8, 0.018, 0.52, 0.20, 0.44, 0.78, 0.150],
	"porter": [0.84, 0.235, 0.240, 1.00, 0.220, 0.245, 0.58, 6, 0.012, 0.36, 0.06, 0.20, 0.98, 0.085],
	"beggar": [0.42, 0.205, 0.215, 0.96, 0.200, 0.280, 0.60, 7, 0.030, 0.52, 0.30, 0.50, 0.90, 0.090],
	"bride": [0.02, 0.200, 0.200, 1.10, 0.180, 0.420, 0.74, 9, 0.026, 0.22, 0.05, 0.08, 0.76, 0.120],
	"doctor": [0.08, 0.205, 0.205, 0.98, 0.190, 0.240, 0.56, 6, 0.014, 0.20, 0.05, 0.12, 0.84, 0.095],
	"nobody": [0.14, 0.212, 0.212, 0.97, 0.200, 0.232, 0.56, 5, 0.012, 0.24, 0.05, 0.12, 0.84, 0.080],
	"sultan": [0.10, 0.400, 0.560, 1.02, 0.680, 0.640, 0.86, 11, 0.016, 0.50, 0.12, 0.26, 0.80, 0.170],      # (stuffed: it hangs as he walks)
}
## [the cloth, the belt, the trimming], three to a kind
const PALS := [["w.grey", "c.black", "n.brz"], ["w.dun", "w.slate", "n.brz"], ["w.slate", "w.chalk", "n.giltb"]]
const OWN := {      # those that are known by their cloth
	"lord": [["w.broc", "w.broc", "n.gilt"], ["w.horn", "c.black", "n.gilt"], ["w.silk", "w.broc", "n.gilt"]],
	"lady": [["w.silk", "w.broc", "n.gilt"], ["w.chalk", "w.silk", "n.gilt"], ["w.slate", "w.silk", "n.gilt"]],
	"monk": [["c.turquoise", "w.chalk", "n.brz"], ["w.dun", "c.turquoise", "n.brz"], ["c.turquoise", "c.black", "n.brz"]],
	"beggar": [["w.dun", "n.ropek", "n.iron"], ["w.brown", "n.rope", "n.iron"], ["w.grey", "n.rope", "n.iron"]],
	"bride": [["w.chalk", "w.broc", "n.gilt"], ["w.chalk", "w.silk", "n.gilt"], ["w.silk", "w.broc", "n.gilt"]],
	"servant": [["c.black", "w.chalk", "n.giltb"], ["w.slate", "w.broc", "n.giltb"], ["w.grey", "c.turquoise", "n.giltb"]],
	"soldier": [["w.brown", "n.hide", "n.iron"], ["w.slate", "n.hide", "n.iron"], ["w.grey", "n.hide", "n.iron"]],
	"doctor": [["w.chalk", "w.grey", "n.brz"], ["w.chalk", "w.grey", "n.brz"], ["w.chalk", "w.grey", "n.brz"]],
	"nobody": [["w.brown", "w.brown", "n.tar"], ["w.brown", "w.brown", "n.tar"], ["w.brown", "w.brown", "n.tar"]],
	"sultan": [["w.broc", "w.silk", "n.gilt"], ["w.broc", "w.silk", "n.gilt"], ["w.broc", "w.silk", "n.gilt"]],
	"porter": [["w.brown", "w.dun", "n.iron"], ["w.dun", "w.brown", "n.iron"], ["w.slate", "w.dun", "n.iron"]],
}


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func h1(i: int, s := 0) -> float:
	return float(hash([i, s, 977]) & 0xffff) / 65535.0


static func materials(m: Object) -> void:
	for q: Array in [["w.grey", "c.wool", "747a80", 0.9], ["w.dun", "c.wool", "8c8878", 0.9], ["w.chalk", "c.sack", "c4c4bc", 1.0], ["w.slate", "c.wool", "46525c", 0.9], ["w.brown", "c.wool", "5a544a", 0.85]]:
		BnMats.variant(m, q[1], q[0], {"tint": q[2], "gain": q[3], "sat": 0.35})
	BnMats.variant(m, "c.silk", "w.silk", {"tint": "8fa6a6", "gain": 0.9, "sat": 0.3})
	BnMats.variant(m, "c.khal", "w.broc", {"tint": "7c9894", "gain": 0.8, "sat": 0.45, "tile": 0.62})
	m.call("add", "w.porc", {"lib": "ceramic.mask.porcelain", "tile": 0.5, "tint": "e6e4dc", "sat": 0.2, "gain": 1.1, "nscale": 0.08, "rough_mul": 0.45, "rough_add": 0.10, "spec": 0.6})
	BnMats.variant(m, "c.horn", "w.horn", {"tint": "8c9a98", "gain": 0.75, "sat": 0.4, "tile": 0.70})


static func pal(kind: String, p: int) -> Array:
	return ((OWN[kind] if OWN.has(kind) else PALS) as Array)[posmod(p, 3)]


## the ring a coat has at a height t (0 the neck, 1 the hem): [half across, half deep, how far forward]
static func _ring(c: Array, y: float) -> Vector3:
	var hem: float = c[0]
	var waist: float = c[3]
	var w := 0.0
	var dk: float = c[6]
	if y > 1.40:
		w = lerpf(float(c[1]), 0.070, pow(clampf((y - 1.40) / 0.09, 0, 1), 0.62))
		dk = lerpf(0.42, 0.95, clampf((y - 1.40) / 0.09, 0, 1))
	elif y > 1.24:
		w = lerpf(float(c[2]), float(c[1]), smoothstep(1.24, 1.40, y))
		dk = lerpf(float(c[6]) * 0.86, 0.42, smoothstep(1.24, 1.40, y))
	elif y > waist:
		w = lerpf(float(c[4]), float(c[2]), smoothstep(waist, 1.24, y))
		dk = float(c[6]) * lerpf(0.94, 0.86, smoothstep(waist, 1.24, y))
	else:
		w = lerpf(float(c[5]), float(c[4]), pow(smoothstep(hem, waist, y), 0.8))
		dk = float(c[6]) * lerpf(1.0, 0.94, smoothstep(hem, waist, y))
	return W(w, w * dk, 0.012 * sin((1.45 - y) * 3.0))


static func _rows(c: Array, n: int, rows: int, grow: float, seed: float, rag := 0.0) -> Array:
	var out: Array = []
	var hem: float = c[0]
	var waist: float = c[3]
	for r in rows:
		var t := float(r) / (rows - 1)
		var y := lerpf(1.488, hem, 1.0 - pow(1.0 - t, 1.25) if t < 1.0 else 1.0)
		var g: Vector3 = _ring(c, y)
		var low := clampf((waist - y) / maxf(0.05, waist - hem), 0.0, 1.0)
		var gap: float = lerpf(float(c[10]), float(c[11]), low) if y < waist else lerpf(float(c[10]), float(c[9]), clampf((y - waist) / (1.46 - waist), 0, 1))
		var row := PackedVector3Array()
		for j in n + 1:
			var a := gap + (TAU - 2.0 * gap) * j / n
			var f := float(c[8]) * (0.25 + 0.75 * low) * (sin(a * float(c[7]) + seed) + 0.4 * sin(a * (float(c[7]) * 2.0 + 1.0) + seed * 2.0)) * (1.0 if y < 1.30 else 0.25)
			var e := y
			if rag > 0.0 and r == rows - 1:
				e += rag * absf(sin(a * 5.0 + seed)) + rag * 0.6 * absf(sin(a * 13.0 + seed * 3.0))
			row.append(W(sin(a) * (g.x + f + grow), e, cos(a) * (g.y + f + grow) + g.z))
		out.append(row)
	return out


static func coat(k: Kit, kind: String, p := 0, fine := 0) -> String:
	var nm := "coat_%s%d_%d" % [kind, posmod(p, 3), fine]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 0.0 if fine > 0 else 26.0)
	var c: Array = CUT[kind]
	var pl := pal(kind, p)
	var key: String = pl[0]
	var n := 40 if fine > 0 else 20
	var m := 12 if fine > 0 else 7
	var seed := KINDS.find(kind) * 1.7 + p
	var rag := 0.12 if kind == "beggar" else 0.0
	q.sheet(key, _rows(c, n, m, 0.0, seed, rag), false, -1.0)      # (rows run down and round toward +x: outward is the other side of that)
	q.sheet("c.turquoise", _rows(c, n, m, -0.006, seed, rag), false, 1.0)
	# the edges of it, turned back so that the lining shows
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		var src := _rows(c, n, m, 0.004, seed, rag)
		for r in src.size():
			var row: PackedVector3Array = src[r]
			var a := row[0] if s > 0.0 else row[n]
			var y := a.y
			var w := (0.045 if y > float(c[3]) else 0.014) * (1.6 if kind == "lord" else 1.0)
			var b := a + W(s * w, 0.0, -0.004 - w * 0.10)
			rows.append(PackedVector3Array([a + W(-s * 0.004, 0, 0.004), b + W(0, 0, 0.012)]) if s > 0.0 else PackedVector3Array([b + W(0, 0, 0.012), a + W(-s * 0.004, 0, 0.004)]))
		q.sheet("c.turquoise", rows, false, -1.0)
	# its sleeves, hanging
	for s: float in [-1.0, 1.0]:
		var x0: float = float(c[1]) - 0.035
		var y1: float = c[12]
		var r1: float = c[13]
		var pts := PackedVector3Array([W(s * x0, 1.385, 0.0), W(s * (x0 + 0.055), 1.28, 0.004), W(s * (x0 + 0.075), lerpf(1.28, y1, 0.5), 0.018), W(s * (x0 + 0.070), y1, 0.034)])
		if kind == "monk" and s > 0.0:
			continue
		q.tube(key, pts, [0.075, 0.074, lerpf(0.070, r1, 0.5), r1], 14 if fine > 0 else 8)
		q.tube("c.turquoise", PackedVector3Array([W(s * (x0 + 0.070), y1 + 0.045, 0.032), W(s * (x0 + 0.070), y1 - 0.012, 0.034)]), [r1 + 0.004, r1 + 0.007], 14 if fine > 0 else 8, true)
	# the belt
	if kind != "lord":      # (his hangs open)
		var g := _ring(c, float(c[3]))
		var rows: Array = []
		var bh := 0.055 if kind in ["lady", "bride", "drover"] else 0.030
		for r in 2:
			var row := PackedVector3Array()
			for j in n + 1:
				var a := TAU * j / n
				row.append(W(sin(a) * (g.x + 0.017), float(c[3]) + bh - 2.0 * bh * r, cos(a) * (g.y + 0.019) + g.z))
			rows.append(row)
		q.sheet(pl[1], rows, true, -1.0)
		if kind in ["lady", "drover", "servant", "monk"]:
			q.tube(pl[1], PackedVector3Array([W(0.03, float(c[3]), g.y + g.z + 0.03), W(0.045, float(c[3]) - 0.16, g.y + g.z + 0.045), W(0.05, float(c[3]) - 0.42, g.y + g.z + 0.05)]), [0.018, 0.014, 0.017], 5)
		else:
			q.bx(pl[2], -0.030, float(c[3]) - 0.026, g.y + g.z + 0.015, 0.030, float(c[3]) + 0.026, g.y + g.z + 0.030, 0.004, "n")
	call_more(q, kind, c, pl, fine)
	# what it hangs by
	q.tube("n.pale", PackedVector3Array([W(-float(c[1]) + 0.03, 1.405, 0.0), W(-0.05, 1.462, 0.0), W(0.05, 1.462, 0.0), W(float(c[1]) - 0.03, 1.405, 0.0)]), 0.010, 5, true)
	q.tube("n.iron", PackedVector3Array([W(0, 1.46, 0.0), W(0, RAIL - 0.03, 0.0), W(0, RAIL + 0.022, 0.022), W(0, RAIL + 0.004, 0.036)]), 0.0045, 4)
	return nm


## what one knows each of them by
static func call_more(q: Kit, kind: String, c: Array, pl: Array, fine: int) -> void:
	var front := func(y: float, x: float) -> Vector3:
		var g := _ring(c, y)
		var u := clampf(x / maxf(0.01, g.x), -0.98, 0.98)
		return W(x, y, sqrt(1.0 - u * u) * g.y + g.z)
	var seg := 10 if fine > 0 else 6
	match kind:
		"drover":      # fur round the neck and down one side
			q.tube("c.fur", Kit.bend(PackedVector3Array([W(-0.10, 1.44, 0.05), W(0, 1.50, -0.055), W(0.10, 1.44, 0.05), front.call(1.18, 0.05) + W(0, 0, 0.012), front.call(1.02, 0.02) + W(0, 0, 0.012)]), 0.07, 3), 0.027, seg)
		"clerk":      # a high collar, a row of knots, three pens
			q.lathe("w.chalk", PackedVector2Array([V(0.072, 1.462), V(0.066, 1.520)]), seg * 2)
			for j in 7:
				q.ball(pl[2], front.call(1.40 - 0.075 * j, 0.012) + W(0, 0, 0.007), 0.0085, 5)
			for j in 3:
				q.tube("n.pale", PackedVector3Array([front.call(1.17, 0.085 + 0.016 * j) + W(0, 0, 0.012), front.call(1.29, 0.080 + 0.018 * j) + W(0, 0, 0.018)]), 0.0042, 4, true)
			q.bx("n.hide", 0.066, 1.12, (front.call(1.15, 0.1) as Vector3).z - 0.004, 0.142, 1.20, (front.call(1.15, 0.1) as Vector3).z + 0.014, 0.004, "")
		"soldier":      # plates on the breast and the shoulders, a strap across
			for r in 4:
				for j in 4:
					var x := -0.135 + 0.090 * j
					var y := 1.33 - 0.076 * r
					var p: Vector3 = front.call(y, x)
					q.push(Transform3D(Basis(Vector3.UP, x * 3.4), p + W(0, 0, 0.004)))
					q.bx("n.plate", -0.043, -0.044, 0.0, 0.043, 0.034, 0.008, 0.003, "n")
					q.pop()
			for s: float in [-1.0, 1.0]:
				for r in 3:
					q.push(Transform3D(Basis(Vector3.BACK, -s * (0.55 + 0.30 * r)), W(s * (float(c[1]) - 0.02 + 0.030 * r), 1.400 - 0.052 * r, 0.0)))
					q.bx("n.plate", -0.052, -0.004, -0.075, 0.052, 0.005, 0.075, 0.003)
					q.pop()
			q.tube("n.hide", PackedVector3Array([front.call(1.42, -0.14) + W(0, 0, 0.016), front.call(1.22, 0.02) + W(0, 0, 0.022), front.call(1.00, 0.19) + W(0, 0, 0.022)]), 0.013, 4)
		"lady":      # a long scarf over both shoulders
			for s: float in [-1.0, 1.0]:
				var rows: Array = []
				for r in 7:
					var y := lerpf(1.455, 0.62, r / 6.0)
					var p: Vector3 = front.call(y, s * lerpf(0.075, 0.115, r / 6.0))
					rows.append(PackedVector3Array([p + W(-0.040, 0, 0.020 + 0.010 * sin(r * 2.0)), p + W(0.0, 0, 0.030), p + W(0.040, 0, 0.018 - 0.010 * sin(r * 2.0))]))
				q.sheet("w.silk" if pl[0] != "w.silk" else "w.chalk", rows, false, -1.0)
			for j in 5:
				q.ball("n.gilt", front.call(1.36 - 0.012 * absf(j - 2.0) * -2.0, -0.05 + 0.025 * j) + W(0, 0, 0.010), 0.0085, 5)
		"monk":      # the long end over one shoulder
			var rows: Array = []
			for r in 8:
				var t := r / 7.0
				var a: Vector3 = front.call(lerpf(1.44, 0.80, t), lerpf(-0.17, 0.10, t))
				var b: Vector3 = front.call(lerpf(1.36, 0.66, t), lerpf(-0.21, -0.02, t))
				rows.append(PackedVector3Array([b + W(0, 0, 0.020), a.lerp(b, 0.66) + W(0, 0, 0.040), a.lerp(b, 0.33) + W(0, 0, 0.022), a + W(0, 0, 0.034)]))
			q.sheet(pl[1] if pl[0] == "w.dun" else "w.chalk", rows, false, -1.0)
			q.tube("n.tooth", Kit.bend(PackedVector3Array([W(-0.09, 1.46, 0.03), front.call(1.14, -0.02) + W(0, 0, 0.03), W(0.09, 1.46, 0.03)]), 0.12, 4), 0.0065, 5)
		"servant":      # a board of a coat before and behind, with the great wheel on it, the right way round
			var rows: Array = []
			for r in 5:
				var y := lerpf(1.36, 0.42, r / 4.0)
				var p: Vector3 = front.call(y, 0.0)
				rows.append(PackedVector3Array([W(-0.135, y, p.z - 0.004 + 0.012), W(0.0, y, p.z + 0.026), W(0.135, y, p.z - 0.004 + 0.012)]))
			q.sheet(pl[1], rows, false, -1.0)
			var p: Vector3 = front.call(1.17, 0.0)
			for r: float in [0.080]:
				var pts := PackedVector3Array()
				for j in 17:
					pts.append(p + W(cos(TAU * j / 16.0) * r, sin(TAU * j / 16.0) * r, 0.026))
				q.tube(pl[2], pts, 0.0055, 4)
				for j in 4:
					var a := PI * j / 4.0
					q.tube(pl[2], PackedVector3Array([p + W(cos(a) * r, sin(a) * r, 0.030), p + W(-cos(a) * r, -sin(a) * r, 0.030)]), 0.0038, 4)
		"lord", "sultan":      # a fur as wide as a yoke, a chain with a plate
			q.tube("c.fur", Kit.bend(PackedVector3Array([front.call(0.80, 0.15) + W(0, 0, 0.012), front.call(1.14, 0.12) + W(0, 0, 0.018), W(0.16, 1.42, 0.05), W(0, 1.49, -0.085), W(-0.16, 1.42, 0.05), front.call(1.14, -0.12) + W(0, 0, 0.018), front.call(0.80, -0.15) + W(0, 0, 0.012)]), 0.08, 3), 0.045, seg)
			q.tube("n.gilt", Kit.bend(PackedVector3Array([W(-0.12, 1.43, 0.085), front.call(1.18, 0.0) + W(0, 0, 0.05), W(0.12, 1.43, 0.085)]), 0.12, 4), 0.0075, 5)
			q.push(q.at(front.call(1.17, 0.0) + W(0, 0, 0.055)))
			q.lathe_z("n.gilt", Vector3.ZERO, 0.042, 0.010, 12)
			q.lathe_z("l.turquoise", W(0, 0, 0.005), 0.020, 0.012, 10)
			q.pop()
		"porter":      # trousers, and the strap for the head
			for s: float in [-1.0, 1.0]:
				q.tube(pl[1], PackedVector3Array([W(s * 0.085, 0.95, 0.0), W(s * 0.105, 0.70, 0.01), W(s * 0.110, 0.38, 0.0), W(s * 0.095, 0.13, 0.01)]), [0.105, 0.110, 0.095, 0.060], 10 if fine > 0 else 7)
			q.tube("n.ropek", Kit.bend(PackedVector3Array([W(-0.16, 1.43, 0.03), front.call(1.02, -0.12) + W(0, 0, 0.03), front.call(0.92, 0.02) + W(0, 0, 0.04), front.call(1.04, 0.13) + W(0, 0, 0.03), W(0.15, 1.43, 0.03)]), 0.08, 3), 0.011, 5)
		"beggar":      # patches; a bowl
			for e: Array in [[1.18, -0.10, 0.05, "w.slate"], [0.78, 0.13, 0.065, "w.chalk"], [0.62, -0.12, 0.055, "c.turquoise"]]:
				var p: Vector3 = front.call(e[0], e[1])
				q.push(Transform3D(Basis(Vector3.UP, float(e[1]) * 3.2) * Basis(Vector3.BACK, 0.3), p + W(0, 0, 0.024)))
				q.quad(e[3], W(-float(e[2]), -float(e[2]), 0), W(float(e[2]), -float(e[2]), 0), W(float(e[2]), float(e[2]), 0), W(-float(e[2]), float(e[2]), 0), Vector3.BACK)
				q.pop()
			q.push(q.at(front.call(0.88, 0.17) + W(0.02, 0, 0.05)))
			q.lathe("n.beam", PackedVector2Array([V(0.0, -0.045), V(0.045, -0.038), V(0.072, 0.0), V(0.072, 0.0), V(0.062, 0.0), V(0.03, -0.028), V(0.0, -0.030)]), 12)
			q.pop()
		"bride":      # money, in rows
			for r in 4:
				for j in 9 - r:
					var x := (j - (8 - r) * 0.5) * 0.031
					var p: Vector3 = front.call(1.37 - 0.042 * r - 0.8 * x * x * 4.0, x)
					q.push(Transform3D(Basis(Vector3.UP, x * 3.0), p + W(0, 0, 0.012)))
					q.lathe_z("n.gilt", Vector3.ZERO, 0.0145, 0.004, 7 if fine == 0 else 10)
					q.pop()


## a face without anybody: porcelain, grown, a little tired; v: 0 a woman, 1 a man, 2 an old one, 3 a fat one
static func face(k: Kit, v := 0, fine := 0) -> String:
	var nm := "face%d_%d" % [v, fine]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 0.0 if fine > 0 else 30.0)
	var nx := 30 if fine > 0 else 12
	var ny := 38 if fine > 0 else 16
	var wide: float = [0.072, 0.076, 0.070, 0.086][v]
	var tall: float = [0.118, 0.124, 0.122, 0.116][v]
	var bump := func(x: float, y: float, cx: float, cy: float, sx: float, sy: float) -> float: return exp(-pow((x - cx) / sx, 2.0) - pow((y - cy) / sy, 2.0))
	# u, v in -1..1 over an egg; heights in metres
	var high := func(u: float, w: float) -> float:
		var rr := u * u + w * w
		var z := 0.078 * sqrt(maxf(0.0, 1.0 - 0.94 * rr)) - 0.024
		var a := absf(u)
		var nose: float = [0.020, 0.026, 0.027, 0.024][v]
		z += nose * exp(-pow(u / lerpf(0.09, 0.17, clampf((0.18 - w) / 0.40, 0, 1)), 2.0)) * smoothstep(0.32, -0.12, w) * smoothstep(-0.30, -0.18, w)
		z += (0.0045 if v != 1 else 0.0075) * (bump.call(a, w, 0.36, 0.30, 0.30, 0.09) as float)      # the brow
		z -= 0.0115 * (bump.call(a, w, 0.37, 0.12, 0.20, 0.10) as float)      # the hollow of the eye
		z += 0.0050 * (bump.call(a, w, 0.37, 0.105, 0.155, 0.060) as float)      # ... and the lid, shut
		z += (0.0060 if v != 2 else 0.0085) * (bump.call(a, w, 0.52, -0.14, 0.20, 0.14) as float)      # the cheek
		z -= (0.0 if v != 2 else 0.0065) * (bump.call(a, w, 0.52, -0.42, 0.16, 0.16) as float)
		z += 0.0085 * (bump.call(u, w, 0.0, -0.455, 0.23, 0.055) as float) + 0.0075 * (bump.call(u, w, 0.0, -0.555, 0.18, 0.050) as float)      # the lips
		z -= 0.0060 * (bump.call(u, w, 0.0, -0.505, 0.26, 0.018) as float)
		z += 0.0075 * (bump.call(u, w, 0.0, -0.80, 0.24, 0.13) as float)      # the chin
		if v == 3:
			z += 0.0060 * (bump.call(a, w, 0.62, -0.45, 0.22, 0.26) as float)
		return z
	var rows: Array = []
	for r in ny + 1:
		var w := 1.0 - 2.0 * r / ny
		var hw := sqrt(maxf(0.0, 1.0 - w * w * 0.96)) * (1.0 - 0.16 * smoothstep(-0.1, -1.0, w) + (0.10 * smoothstep(0.0, -0.7, w) if v == 3 else 0.0))
		var row := PackedVector3Array()
		for c in nx + 1:
			var u := 2.0 * c / nx - 1.0
			row.append(W(u * hw * wide, 1.475 + tall + w * tall, (high.call(u * hw, w) as float) + 0.052))
		rows.append(row)
	q.sheet("w.porc", rows, false, -1.0)
	# the two slits, and the line of the mouth
	for s: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		for j in 7:
			var u := s * lerpf(0.20, 0.55, j / 6.0)
			var w := 0.068 - 0.030 * sin(PI * j / 6.0)
			pts.append(W(u * wide, 1.475 + tall + w * tall, (high.call(u, w) as float) + 0.0535))
		q.tube("n.tar", pts, 0.0017, 4)
	var lip := PackedVector3Array()
	for j in 7:
		var u := lerpf(-0.24, 0.24, j / 6.0)
		var w := -0.505 + (0.018 if v == 1 else 0.030) * absf(u) / 0.24 * (1.0 if v != 2 else -1.0)
		lip.append(W(u * wide, 1.475 + tall + w * tall, (high.call(u, w) as float) + 0.0525))
	q.tube("n.tar", lip, 0.0013, 4)
	# the cord it hangs by, and a cap of black felt behind it so that one does not see through the head
	q.tube("n.ropek", PackedVector3Array([W(0, 1.475 + 2.0 * tall - 0.004, 0.056), W(0, RAIL, 0.012)]), 0.0025, 4)
	q.push(q.at(W(0, 1.475 + tall, 0.045)))
	var back: Array = []
	for r in 5:
		var a := PI * 0.5 * r / 4.0
		var row := PackedVector3Array()
		for c in 15:
			var b := TAU * c / 14.0
			row.append(W(cos(b) * wide * 0.96 * cos(a), sin(b) * tall * 0.96 * cos(a), -0.085 * sin(a)))
		back.append(row)
	q.sheet("c.black", back, true, -1.0)
	q.pop()
	return nm


## what is on the head: [who wears it, how it is done]
static func hat(k: Kit, kind: String, p := 0) -> String:
	var nm := "hat_%s%d" % [kind, posmod(p, 3)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 26.0)
	var pl := pal(kind, p)
	q.push(q.at(W(0, 1.688, 0.028)))
	match kind:
		"drover":      # fur, with the flaps up
			q.lathe("c.fur", PackedVector2Array([V(0.085, -0.015), V(0.112, 0.0), V(0.118, 0.055), V(0.095, 0.085), V(0.0, 0.10)]), 14)
			q.lathe(pl[0], PackedVector2Array([V(0.088, 0.075), V(0.082, 0.13), V(0.045, 0.155), V(0.0, 0.16)]), 12)
		"doctor":      # a white cap, close to the skull
			q.lathe("w.chalk", PackedVector2Array([V(0.088, -0.02), V(0.090, 0.02), V(0.074, 0.062), V(0.040, 0.082), V(0.0, 0.086)]), 14)
		"clerk":      # a small black drum
			q.lathe("c.black", PackedVector2Array([V(0.082, -0.01), V(0.084, 0.0), V(0.090, 0.085), V(0.086, 0.095), V(0.0, 0.098)]), 14)
			q.tube("w.chalk", PackedVector3Array([W(0, 0.098, 0), W(0.05, 0.10, 0.05), W(0.10, 0.02, 0.055), W(0.105, -0.09, 0.05)]), 0.005, 4)
		"soldier":      # a pot with a point
			q.lathe("n.plate", PackedVector2Array([V(0.104, -0.03), V(0.108, 0.0), V(0.102, 0.05), V(0.070, 0.115), V(0.020, 0.155), V(0.008, 0.21), V(0.0, 0.215)]), 14)
			q.lathe("n.brz", PackedVector2Array([V(0.108, -0.032), V(0.114, -0.022), V(0.112, -0.008), V(0.106, -0.002)]), 14)
			q.lathe("n.iron", PackedVector2Array([V(0.128, -0.16), V(0.112, -0.030)]), 14, PI * 0.80, PI * 2.20)
		"lady":      # a veil from the crown to the breast, and one sees the face through it, or thinks so
			q.lathe(pl[0], PackedVector2Array([V(0.082, 0.0), V(0.080, 0.045), V(0.045, 0.080), V(0.0, 0.085)]), 14)
			q.tube("n.gilt", PackedVector3Array([W(-0.080, 0.012, 0.03), W(-0.05, 0.020, 0.072), W(0.0, 0.024, 0.088), W(0.05, 0.020, 0.072), W(0.080, 0.012, 0.03)]), 0.006, 5)
			var rows: Array = []
			for r in 6:
				var t := r / 5.0
				var row := PackedVector3Array()
				for c in 15:
					var a := lerpf(0.72, TAU - 0.72, c / 14.0)
					var rr := lerpf(0.086, 0.150, t) + 0.010 * sin(a * 7.0) * t
					row.append(W(sin(a) * rr, 0.045 - 0.40 * t, cos(a) * rr * 0.9))
				rows.append(row)
			q.sheet("w.silk" if pl[0] != "w.silk" else "w.chalk", rows, false, -1.0)
		"monk":      # a hood, down
			q.lathe(pl[0], PackedVector2Array([V(0.090, -0.03), V(0.092, 0.02), V(0.078, 0.065), V(0.040, 0.092), V(0.0, 0.10)]), 14)
		"servant":      # a white turban, tight
			for j in 4:
				var pts := PackedVector3Array()
				for e in 15:
					var a := TAU * e / 14.0
					pts.append(W(cos(a) * (0.082 - 0.006 * j), 0.004 + 0.021 * j + 0.014 * sin(a + j * 1.6), sin(a) * (0.084 - 0.006 * j)))
				q.tube(pl[1], pts, 0.020, 6)
			q.ball(pl[1], W(0, 0.07, 0), 0.055, 9, 0.5)
		"lord", "sultan":      # a turban like a cushion, with a stone in it
			for j in 5:
				var pts := PackedVector3Array()
				for e in 17:
					var a := TAU * e / 16.0
					pts.append(W(cos(a) * (0.110 - 0.004 * absf(j - 1.5)), 0.000 + 0.030 * j + 0.026 * sin(a + j * 1.3), sin(a) * (0.112 - 0.004 * absf(j - 1.5))))
				q.tube(pl[0], pts, 0.030, 7)
			q.ball(pl[1], W(0, 0.105, 0), 0.085, 10, 0.7)
			q.push(q.at(W(0, 0.055, 0.145)))
			q.lathe_z("n.gilt", Vector3.ZERO, 0.024, 0.010, 12)
			q.lathe_z("l.turquoise", W(0, 0, 0.004), 0.014, 0.012, 10)
			q.tube("n.pale", PackedVector3Array([W(0, 0.02, 0), W(0.008, 0.10, 0.002), W(0.02, 0.17, -0.02)]), [0.006, 0.009, 0.002], 4)
			q.pop()
		"porter", "beggar":      # a rag
			q.lathe(pl[0], PackedVector2Array([V(0.088, -0.02), V(0.092, 0.015), V(0.075, 0.055), V(0.0, 0.075)]), 12)
			q.tube(pl[1], PackedVector3Array([W(-0.09, 0.0, 0.0), W(-0.06, 0.004, 0.066), W(0.0, 0.0, 0.090), W(0.06, 0.004, 0.066), W(0.09, 0.0, 0.0), W(0.06, 0.0, -0.066), W(0.0, 0.0, -0.088), W(-0.06, 0.0, -0.066), W(-0.09, 0.0, 0.0)]), 0.013, 5)
		"bride":      # a crown of coins, and strings of them before the face
			q.lathe("n.gilt", PackedVector2Array([V(0.086, -0.01), V(0.094, 0.0), V(0.088, 0.05), V(0.052, 0.09), V(0.018, 0.105), V(0.0, 0.14)]), 14)
			for j in 9:
				var a := lerpf(-1.15, 1.15, j / 8.0)
				for r in 2 + (j % 2):
					q.push(Transform3D(Basis(Vector3.UP, a), W(sin(a) * 0.096, -0.022 - 0.026 * r, cos(a) * 0.098)))
					q.lathe_z("n.gilt", Vector3.ZERO, 0.0115, 0.003, 7)
					q.pop()
	q.pop()
	return nm


static func person(k: Kit, i: int, xf: Transform3D, o := {}) -> void:
	var kind: String = o.get("kind", KINDS[posmod(i * 7 + int(o.get("shift", 0)), KINDS.size())])
	var p: int = o.get("pal", int(h1(i, 3) * 3.0))
	var fine: int = o.get("fine", 0)
	k.put(coat(k, kind, p, fine), xf)
	if not bool(o.get("bare", false)):
		var v: int = 0 if kind in ["lady", "bride"] else (3 if kind == "sultan" else [1, 2, 3, 1, 0][int(h1(i, 5) * 4.99)])
		var sway := Basis(Vector3.UP, 0.22 * (h1(i, 7) - 0.5)) * Basis(Vector3.RIGHT, 0.10 * (h1(i, 8) - 0.35))
		var c := W(0, 1.90, 0.0)
		var big := 1.35 if kind == "sultan" else 1.0      # (his head is as his coat is)
		k.put(face(k, v, fine), xf * Transform3D(sway.scaled(Vector3.ONE * big), c - sway * (c * big)))
	if bool(o.get("hat", true)):
		k.put(hat(k, kind, p), xf if kind != "sultan" else xf * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.45), W(0, -1.688 * 0.45 + 0.02, 0)))


## the turntable: one of each, and one of each from behind
static func sample(k: Kit) -> void:
	for j in KINDS.size():
		person(k, j, k.at(W(-2.7 + 0.6 * j, 0, 0)), {"kind": KINDS[j], "pal": j, "fine": 1})
		person(k, j, k.at(W(-2.7 + 0.6 * j, 0, -1.4), PI if j % 2 else 0.0), {"kind": KINDS[j], "pal": j + 1, "fine": 0})
	k.tube("n.iron", PackedVector3Array([W(-3.1, RAIL, 0), W(3.1, RAIL, 0)]), 0.016, 6)
	k.tube("n.iron", PackedVector3Array([W(-3.1, RAIL, -1.4), W(3.1, RAIL, -1.4)]), 0.016, 6)
