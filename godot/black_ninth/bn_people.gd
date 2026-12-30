extends RefCounted
## OTHER PEOPLE (bn_z_s5.gd, and wherever somebody's clothes hang without him): an official, a bride, a beggar, on a hook, with the face that goes with them. All of
## them are the shape they have when one sees them across a street; what is alike in all of them is the lining, which is turquoise: so that one of the house knows another
## when the wind blows. A part stands on y 0 as he would stand, looks to +z, and hangs from a rail at y RAIL.
##   coat(k, kind, pal, fine) -> part     hat(k, kind, pal) -> part     face(k, v, fine) -> part (porcelain: its chin at y 1.475)
##   person(k, i, xf, o)                  all of him at once: o {fine, bare (no face), hat (false: none), shoes}
## fine: 0 for the back rows (about 700 triangles), 1 for whoever is stood before
## No two of them have been to the same tailor: eighteen cuts, from a miner's jacket to a judge's gown, some open, some crossed over, some shut to the chin; and each holds his
## sleeves as he used to (there is a wire in them). The turquoise is inside, and on a tag at the collar, and nowhere else

const Kit := preload("res://sanctum/sn_kit.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")

const RAIL := 1.98
const KINDS := ["drover", "clerk", "soldier", "lady", "monk", "servant", "lord", "porter", "beggar", "bride", "shepherd", "cook", "widow", "pilgrim", "fool", "judge", "child", "miner"]
## how tall each of them is for his hook (a child hangs on a long wire); nobody is taller than 1: the hook is there
const TALL := {"child": 0.62, "widow": 0.88, "beggar": 0.90, "lady": 0.93, "bride": 0.92, "porter": 0.94, "cook": 0.95, "pilgrim": 0.94, "miner": 0.93, "monk": 0.96}
## how it is shut: how far round to his left the edge has wandered at the waist (radians): crossed over, as they do it in the mountains; the others shut in the middle, or do not shut
const CROSS := {"drover": 0.62, "lady": 0.50, "monk": 0.70, "pilgrim": 0.66, "judge": 0.42, "doctor": 0.55, "cook": 0.46}
## [the hem, half the shoulders, the chest, how high the waist, half the waist, half the hem, how deep he is for his width, folds, how deep they are, the gap at the neck, at the
##  belt, at the hem (radians to either side), the sleeve's end, its width there]
const CUT := {
	"drover": [0.36, 0.235, 0.265, 0.98, 0.235, 0.310, 0.62, 7, 0.020, 0.46, 0.06, 0.24, 0.66, 0.105],
	"clerk": [0.10, 0.205, 0.205, 0.96, 0.185, 0.225, 0.56, 6, 0.012, 0.26, 0.05, 0.12, 0.84, 0.080],
	"soldier": [0.60, 0.245, 0.250, 1.00, 0.205, 0.285, 0.58, 9, 0.012, 0.30, 0.05, 0.16, 0.92, 0.075],
	"lady": [0.03, 0.190, 0.185, 1.12, 0.165, 0.390, 0.72, 8, 0.030, 0.34, 0.05, 0.10, 0.80, 0.065],
	"monk": [0.12, 0.215, 0.225, 1.02, 0.225, 0.300, 0.60, 7, 0.026, 0.40, 0.18, 0.12, 1.02, 0.090],
	"servant": [0.16, 0.215, 0.215, 0.98, 0.195, 0.255, 0.56, 6, 0.014, 0.24, 0.05, 0.18, 0.84, 0.078],
	"lord": [0.08, 0.320, 0.300, 0.94, 0.260, 0.360, 0.66, 8, 0.018, 0.56, 0.30, 0.50, 0.78, 0.150],
	"porter": [0.84, 0.235, 0.240, 1.00, 0.220, 0.245, 0.58, 6, 0.012, 0.36, 0.06, 0.20, 0.98, 0.085],
	"beggar": [0.42, 0.205, 0.215, 0.96, 0.200, 0.280, 0.60, 7, 0.030, 0.52, 0.30, 0.50, 0.90, 0.090],
	"bride": [0.02, 0.200, 0.200, 1.10, 0.180, 0.420, 0.74, 9, 0.026, 0.22, 0.05, 0.08, 0.76, 0.120],
	"shepherd": [0.44, 0.330, 0.310, 0.95, 0.335, 0.385, 0.50, 3, 0.005, 0.34, 0.24, 0.30, 0.0, 0.0],
	"cook": [0.72, 0.225, 0.245, 1.00, 0.245, 0.275, 0.64, 6, 0.010, 0.10, 0.03, 0.06, 0.86, 0.085],
	"widow": [0.05, 0.195, 0.200, 1.05, 0.200, 0.300, 0.66, 9, 0.022, 0.12, 0.03, 0.05, 0.0, 0.0],
	"pilgrim": [0.26, 0.215, 0.230, 0.98, 0.220, 0.290, 0.60, 7, 0.022, 0.30, 0.05, 0.16, 0.80, 0.105],
	"fool": [0.64, 0.215, 0.215, 1.04, 0.180, 0.320, 0.66, 8, 0.026, 0.16, 0.03, 0.06, 0.90, 0.080],
	"judge": [0.03, 0.270, 0.275, 1.12, 0.290, 0.400, 0.68, 11, 0.022, 0.26, 0.06, 0.08, 0.72, 0.180],
	"child": [0.46, 0.215, 0.215, 1.02, 0.205, 0.300, 0.66, 6, 0.016, 0.16, 0.04, 0.10, 0.92, 0.085],
	"miner": [0.82, 0.240, 0.250, 1.02, 0.235, 0.260, 0.60, 5, 0.010, 0.22, 0.04, 0.10, 0.94, 0.088],
	"doctor": [0.08, 0.205, 0.205, 0.98, 0.190, 0.240, 0.56, 6, 0.014, 0.20, 0.05, 0.12, 0.84, 0.095],
	"nobody": [0.14, 0.212, 0.212, 0.97, 0.200, 0.232, 0.56, 5, 0.012, 0.24, 0.05, 0.12, 0.84, 0.080],
	"sultan": [0.10, 0.400, 0.500, 0.80, 0.620, 0.555, 0.86, 12, 0.026, 0.44, 0.10, 0.15, 0.80, 0.170, true],      # (stuffed: it hangs as he walks; his rings are BELLY's)
}
## how a stuffed man is: [height, half across, half deep, how far forward]. He is widest at the navel, hangs over what is tied round him, and falls in under it
const BELLY := [[1.488, 0.070, 0.066, -0.001], [1.40, 0.392, 0.170, 0.004], [1.33, 0.440, 0.262, 0.012], [1.24, 0.505, 0.370, 0.030], [1.12, 0.578, 0.480, 0.058], [1.00, 0.628, 0.560, 0.080], [0.88, 0.642, 0.582, 0.086],
	[0.76, 0.606, 0.536, 0.066], [0.62, 0.546, 0.452, 0.034], [0.46, 0.514, 0.408, 0.014], [0.28, 0.520, 0.404, 0.005], [0.10, 0.556, 0.424, 0.0]]
## [the cloth, the belt, the trimming], three to a kind
const PALS := [["w.grey", "c.black", "n.brz"], ["w.dun", "w.slate", "n.brz"], ["w.slate", "w.chalk", "n.giltb"]]
const OWN := {      # those that are known by their cloth
	"drover": [["w.brown", "c.black", "n.brz"], ["w.dun", "w.brown", "n.brz"], ["w.slate", "w.stripe", "n.brz"]],
	"clerk": [["w.slate", "c.black", "n.brz"], ["w.grey", "c.black", "n.brz"], ["c.black", "w.chalk", "n.giltb"]],
	"lord": [["w.broc", "w.broc", "n.gilt"], ["w.horn", "c.black", "n.gilt"], ["w.mosa", "w.broc", "n.gilt"]],
	"lady": [["w.silk", "w.broc", "n.gilt"], ["w.mosa", "w.silk", "n.gilt"], ["w.slate", "w.silk", "n.gilt"]],
	"monk": [["w.dun", "w.chalk", "n.brz"], ["w.brown", "w.dun", "n.brz"], ["w.grey", "c.black", "n.brz"]],
	"beggar": [["w.dun", "n.ropek", "n.iron"], ["w.brown", "n.rope", "n.iron"], ["w.grey", "n.rope", "n.iron"]],
	"bride": [["w.chalk", "w.broc", "n.gilt"], ["w.chalk", "w.mosa", "n.gilt"], ["w.silk", "w.broc", "n.gilt"]],
	"servant": [["c.black", "w.chalk", "n.giltb"], ["w.slate", "w.broc", "n.giltb"], ["w.grey", "w.diap", "n.giltb"]],
	"shepherd": [["w.felt", "w.brown", "n.tooth"], ["w.feltd", "w.felt", "n.tooth"], ["w.felt", "c.black", "n.tooth"]],
	"cook": [["w.chalk", "w.dun", "n.brz"], ["w.stripe", "w.chalk", "n.brz"], ["w.grey", "w.chalk", "n.brz"]],
	"widow": [["c.black", "w.slate", "n.iron"], ["w.slate", "c.black", "n.iron"], ["w.brown", "c.black", "n.iron"]],
	"pilgrim": [["w.chalk", "w.brown", "n.tooth"], ["w.dun", "w.slate", "n.tooth"], ["w.chalk", "c.black", "n.tooth"]],
	"fool": [["w.diap", "w.chalk", "n.brz"], ["w.stripe", "w.slate", "n.brz"], ["c.black", "w.chalk", "n.brz"]],
	"judge": [["c.black", "w.chalk", "n.gilt"], ["w.slate", "w.chalk", "n.gilt"], ["c.black", "w.mosa", "n.gilt"]],
	"child": [["w.stripe", "w.brown", "n.brz"], ["w.brown", "w.stripe", "n.brz"], ["w.grey", "w.dun", "n.brz"]],
	"miner": [["w.slate", "n.hide", "n.iron"], ["w.brown", "n.hide", "n.iron"], ["w.grey", "n.hide", "n.iron"]],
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
	m.call("add", "w.porc", {"lib": "ceramic.mask.porcelain", "tile": 0.5, "tint": "cfc9bb", "sat": 0.2, "gain": 0.64, "nscale": 0.08, "rough_mul": 0.45, "rough_add": 0.10, "spec": 0.6})
	BnMats.variant(m, "c.horn", "w.horn", {"tint": "8c9a98", "gain": 0.75, "sat": 0.4, "tile": 0.70})
	BnMats.variant(m, "c.stripe", "w.stripe", {"tint": "a4a8a4", "gain": 0.95, "sat": 0.12, "tile": 0.42})
	BnMats.variant(m, "c.diap", "w.diap", {"tint": "a8aca8", "gain": 0.80, "sat": 0.15, "tile": 0.34})
	BnMats.variant(m, "c.mosa", "w.mosa", {"tint": "94a09e", "gain": 0.90, "sat": 0.22, "tile": 0.60})
	BnMats.variant(m, "n.felt", "w.felt", {"both": true, "tint": "d2cab8", "gain": 1.35, "sat": 0.35, "tile": 0.8})
	BnMats.variant(m, "n.felt", "w.feltd", {"both": true, "tint": "6a5c50", "gain": 0.95, "sat": 0.5, "tile": 0.8})


static func pal(kind: String, p: int) -> Array:
	return ((OWN[kind] if OWN.has(kind) else PALS) as Array)[posmod(p, 3)]


## the ring a coat has at a height t (0 the neck, 1 the hem): [half across, half deep, how far forward]
static func _ring(c: Array, y: float) -> Vector3:
	if c.size() > 14:
		var i := 0
		while i < BELLY.size() - 2 and y < float(BELLY[i + 1][0]):
			i += 1
		var q: Array = [BELLY[maxi(i - 1, 0)], BELLY[i], BELLY[i + 1], BELLY[mini(i + 2, BELLY.size() - 1)]]
		var t := clampf((float(q[1][0]) - y) / (float(q[1][0]) - float(q[2][0])), 0.0, 1.0)
		var e := Vector3.ZERO
		for d in 3:
			e[d] = cubic_interpolate(float(q[1][d + 1]), float(q[2][d + 1]), float(q[0][d + 1]), float(q[3][d + 1]), t)
		return e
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


## (way: how far round the edge has wandered at the waist; rag: a torn hem, or, below nothing, one cut into points)
static func _rows(c: Array, n: int, rows: int, grow: float, seed: float, rag := 0.0, way := 0.0) -> Array:
	var out: Array = []
	var hem: float = c[0]
	var waist: float = c[3]
	for r in rows:
		var t := float(r) / (rows - 1)
		var y := lerpf(1.488, hem, 1.0 - pow(1.0 - t, 1.25) if t < 1.0 else 1.0)
		var g: Vector3 = _ring(c, y)
		var low := clampf((waist - y) / maxf(0.05, waist - hem), 0.0, 1.0)
		var gap: float = lerpf(float(c[10]), float(c[11]), low) if y < waist else lerpf(float(c[10]), float(c[9]), clampf((y - waist) / (1.46 - waist), 0, 1))
		var off := way * clampf((1.45 - y) / maxf(0.05, 1.45 - waist), 0.0, 1.0)
		var row := PackedVector3Array()
		for j in n + 1:
			var a := off + gap + (TAU - 2.0 * gap) * j / n
			var f := float(c[8]) * (0.25 + 0.75 * low) * (sin(a * float(c[7]) + seed) + 0.4 * sin(a * (float(c[7]) * 2.0 + 1.0) + seed * 2.0)) * (1.0 if y < 1.30 else 0.25)
			var e := y
			if rag > 0.0 and r == rows - 1:
				e += rag * absf(sin(a * 5.0 + seed)) + rag * 0.6 * absf(sin(a * 13.0 + seed * 3.0))
			elif rag < 0.0 and r == rows - 1:
				e -= rag * absf(fposmod(a * 10.0 / TAU, 1.0) * 2.0 - 1.0)
			row.append(W(sin(a) * (g.x + f + grow), e, cos(a) * (g.y + f + grow) + g.z))
		out.append(row)
	return out


## one arm of it, as he holds it (s: which side): the points of a tube, from the shoulder down. There is nobody in it: a wire
static func _arm(kind: String, s: float, c: Array) -> PackedVector3Array:
	var x0: float = float(c[1]) - 0.035
	var y1: float = c[12]
	var g := _ring(c, 1.10)
	var f := g.y + g.z
	var elbow := W(s * (x0 + 0.075), lerpf(1.28, y1, 0.5), 0.018)
	var hand := W(s * (x0 + 0.070), y1, 0.034)
	match kind:
		"servant", "judge", "cook":      # folded, one in the other
			elbow = W(s * (x0 + 0.070), 1.095, 0.030)
			hand = W(s * 0.045, 1.065 + 0.012 * s, f + 0.085)
		"lady", "bride":      # clasped
			elbow = W(s * (x0 + 0.060), 1.105, 0.045)
			hand = W(s * 0.040, 1.175, f + 0.070)
		"pilgrim":      # together, before the breast
			elbow = W(s * (x0 + 0.045), 1.075, 0.060)
			hand = W(s * 0.052, 1.255, f + 0.140)
		"beggar":
			if s > 0.0:      # held out
				elbow = W(x0 + 0.055, 1.090, 0.050)
				hand = W(x0 - 0.050, 1.120, f + 0.330)
		"soldier":
			if s > 0.0:      # on his belt
				elbow = W(x0 + 0.120, 1.130, -0.030)
				hand = W(x0 + 0.010, 1.015, f - 0.010)
		"sultan":      # laid on his belly; and outside the coat all the way, for he is wider than his shoulders
			return PackedVector3Array([W(s * 0.330, 1.372, 0.0), W(s * 0.440, 1.340, 0.010), W(s * 0.560, 1.255, 0.035), W(s * 0.668, 1.150, 0.150), W(s * 0.565, 1.160, 0.340), W(s * 0.300, 1.225, 0.500)])
		"lord":      # on both hips
			elbow = W(s * (x0 + 0.130), 1.110, -0.030)
			hand = W(s * float(c[4]) * 0.86, 0.985, f * 0.62)
		"clerk":
			if s < 0.0:      # his papers under it
				elbow = W(-(x0 + 0.070), 1.090, 0.040)
				hand = W(-0.030, 1.110, f + 0.085)
		"porter":
			if s > 0.0:      # up at the strap
				elbow = W(x0 + 0.075, 1.170, 0.110)
				hand = W(x0 - 0.060, 1.350, f + 0.070)
	var cap := PackedVector3Array([W(s * (x0 - 0.045), 1.362, 0.0), W(s * (x0 + 0.010), 1.352, 0.002), W(s * (x0 + 0.050), 1.285, 0.004)])      # (round at the shoulder, and its end inside the coat)
	if hand.y < 1.0 and absf(hand.z) < 0.05:
		return cap + PackedVector3Array([elbow, hand])
	return cap + PackedVector3Array([elbow + (cap[2] - elbow) * 0.38, elbow + (hand - elbow) * 0.32 + W(0, -0.006, 0), hand])


## a coat (part). hung: with its hook, and the wood in its shoulders; else it stands on a pole (`person`, {stand})
static func coat(k: Kit, kind: String, p := 0, fine := 0, hung := true) -> String:
	var nm := "coat_%s%d_%d%s" % [kind, posmod(p, 3), fine, "" if hung else "s"]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 0.0 if fine > 0 else 26.0)
	var c: Array = CUT[kind]
	var pl := pal(kind, p)
	var key: String = pl[0]
	var n := (40 if fine > 0 else 20) if kind != "sultan" else (76 if fine > 0 else 30)
	var m := (12 if fine > 0 else 7) if kind != "sultan" else (24 if fine > 0 else 11)
	var seed := KINDS.find(kind) * 1.7 + p
	var rag := 0.12 if kind == "beggar" else (-0.13 if kind == "fool" else 0.0)
	var way: float = CROSS.get(kind, 0.0)
	var outer := _rows(c, n, m, 0.0, seed, rag, way)
	if kind == "fool":      # (two halves, of two cloths)
		var half: Array = [[], []]
		for row: PackedVector3Array in outer:
			(half[0] as Array).append(row.slice(0, n / 2 + 1))
			(half[1] as Array).append(row.slice(n / 2))
		q.sheet(key, half[0], false, -1.0)
		q.sheet(pl[1], half[1], false, -1.0)
	else:
		q.sheet(key, outer, false, -1.0)      # (rows run down and round toward +x: outward is the other side of that)
	q.sheet("c.turquoise", _rows(c, n, m, -0.006, seed, rag, way), false, 1.0)
	# its two edges, bound; and turned back below the belt, where a man has to stride: there the lining shows
	var bind: String = pl[1] if kind not in ["beggar", "nobody", "miner"] else key
	var src := _rows(c, n, m, 0.004, seed, 0.0, way)
	var turned := kind in ["soldier", "drover"]
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		var back: Array = []
		for r in src.size():
			var row: PackedVector3Array = src[r]
			var a := row[0] if s > 0.0 else row[n]
			var b0 := row[1] if s > 0.0 else row[n - 1]
			var u := (b0 - a).normalized()
			var w := 0.030 * (1.7 if kind in ["lord", "shepherd", "judge"] else 1.0)
			var up := Vector3.UP.cross(u) * s
			var x := a - u * 0.004 + up * 0.005
			var y := a + u * w + up * 0.006
			rows.append(PackedVector3Array([x, y]) if s > 0.0 else PackedVector3Array([y, x]))
			if turned and a.y < float(c[3]) - 0.10:
				var t := clampf((float(c[3]) - 0.10 - a.y) / maxf(0.05, float(c[3]) - 0.10 - float(c[0])), 0.0, 1.0)
				var e := PackedVector3Array()      # (it lies on the coat, and goes round with it)
				for u5 in 5:
					var f := u5 / 4.0 * (0.4 + 0.075 * n * t)
					var i0 := int(f)
					var g := row[i0].lerp(row[i0 + 1], f - i0) if s > 0.0 else row[n - i0].lerp(row[n - i0 - 1], f - i0)
					e.append(g + W(g.x, 0.0, g.z).normalized() * (0.010 + 0.014 * t * sin(PI * (0.25 + 0.60 * u5 / 4.0))))
				if s < 0.0:
					e.reverse()
				back.append(e)
		q.sheet(bind, rows, false, -1.0)
		if back.size() > 1:
			q.sheet("c.turquoise", back, false, -1.0, true)
	# its sleeves
	var seg := 14 if fine > 0 else 8
	for s: float in [-1.0, 1.0]:
		if kind == "monk" and s > 0.0 or float(c[13]) <= 0.0:
			continue
		var r1: float = c[13]
		var pts := _arm(kind, s, c)
		var cloth := key if kind != "fool" or s > 0.0 else str(pl[1])
		var rr: Array = [0.044, 0.070, 0.074, lerpf(0.070, r1, 0.5), r1] if pts.size() == 5 else [0.044, 0.070, 0.074, 0.070, lerpf(0.066, r1, 0.4), r1]
		if kind == "sultan":
			rr = [0.055, 0.092, 0.110, 0.118, 0.138, r1]
		if fine > 0:      # (no corner at the elbow, and a crease or two)
			var src2 := pts
			var r2 := rr
			var l5 := src2.size() - 1
			var m5 := 20 if kind == "sultan" else 13
			pts = PackedVector3Array()
			rr = []
			for u5 in m5 + 1:
				var f := float(u5) / m5 * (l5 - 0.0001)
				var i0 := int(f)
				pts.append(src2[i0].cubic_interpolate(src2[i0 + 1], src2[maxi(i0 - 1, 0)], src2[mini(i0 + 2, l5)], f - i0))
				rr.append(cubic_interpolate(float(r2[i0]), float(r2[i0 + 1]), float(r2[maxi(i0 - 1, 0)]), float(r2[mini(i0 + 2, l5)]), f - i0) + (0.004 if kind == "sultan" else 0.0022) * sin(u5 * 2.4 + s) * smoothstep(0.0, 3.0, u5) * smoothstep(float(m5), m5 - 3.0, u5))
			seg = 20 if kind == "sultan" else 14
		q.tube(cloth, pts, rr, seg)
		var e := pts[pts.size() - 1]
		var d := (e - pts[pts.size() - 2]).normalized()
		var wide := func(back: float) -> float:      # (how wide the sleeve is so far before its end: a flared one is narrow there, and what is laid in it came out of it)
			for i0 in range(pts.size() - 1, 0, -1):
				var l0 := pts[i0].distance_to(pts[i0 - 1])
				if back <= l0:
					return lerpf(float(rr[i0]), float(rr[i0 - 1]), back / l0)
				back -= l0
			return float(rr[0])
		q.tube(bind, PackedVector3Array([e - d * 0.050, e + d * 0.003]), [maxf(float(wide.call(0.050)), r1 * 0.9) + 0.004, r1 + 0.006], seg)      # (the cuff; and far up in it, the lining)
		q.tube("c.turquoise", PackedVector3Array([e - d * 0.090, e - d * 0.080, e - d * 0.002]), [0.006, minf(r1 * 0.88, float(wide.call(0.080)) * 0.90), r1 * (0.955 if seg > 10 else 0.90)], seg)
	# the belt
	if kind == "sultan":      # (no belt goes round him: eleven yards of silk, that have slipped down under his belly in front, a knot, and what was left over. And a shirt: he has a front)
		var rows: Array = []
		for r in 13:
			var t := r / 12.0
			var row := PackedVector3Array()
			for j in n + 1:
				var a := TAU * j / n
				var y := 1.050 - 0.150 * (1.0 + cos(a)) - 0.185 * t + 0.010 * sin(a * 3.0 + t * 5.0)
				var g := _ring(c, y)
				var out := lerpf(0.014, 0.026, t) + 0.026 * sin(PI * t) + 0.013 * absf(sin(PI * t * 4.0 + 0.35 * sin(a * 2.0)))
				row.append(W(sin(a) * (g.x + out), y, cos(a) * (g.y + out) + g.z))
			rows.append(row)
		q.sheet(pl[1], rows, true, -1.0)
		var shirt: Array = []
		for r in 19:
			var y := lerpf(1.462, 0.125, r / 18.0)
			var g := _ring(c, y)
			var row := PackedVector3Array()
			for j in 25:
				var a := lerpf(-1.0, 1.0, j / 24.0) * lerpf(0.30, 0.62, clampf((y - 0.80) / 0.66, 0.0, 1.0))
				var f := 0.006 * sin(a * 24.0) - lerpf(0.050, 0.022, smoothstep(0.70, 0.86, y))
				row.append(W(sin(a) * (g.x + f), y, cos(a) * (g.y + f) + g.z))
			shirt.append(row)
		q.sheet(pl[1], shirt, false, -1.0)
		var g := _ring(c, 0.655)
		var kn := W(-0.13, 0.655, sqrt(1.0 - pow(0.13 / g.x, 2.0)) * g.y + g.z + 0.052)
		q.ball(pl[1], kn, 0.052, 12)
		q.ball(pl[1], kn + W(0.048, 0.022, -0.012), 0.036, 10)
		for s: float in [-1.0, 1.0]:
			q.tube(pl[1], PackedVector3Array([kn, kn + W(s * 0.030, -0.12, 0.016), kn + W(s * 0.048, -0.26, 0.004), kn + W(s * 0.056, -0.41 - 0.05 * s, 0.006)]), [0.024, 0.030, 0.036, 0.044], 9)
			q.tube(pl[2], PackedVector3Array([kn + W(s * 0.0554, -0.385 - 0.05 * s, 0.0055), kn + W(s * 0.0562, -0.416 - 0.05 * s, 0.0061)]), [0.0445, 0.0465], 9)
	elif kind not in ["lord", "shepherd", "widow", "judge", "child"]:      # (theirs hang open, or fall straight)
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
		if kind in ["lady", "drover", "servant", "monk", "pilgrim"]:
			q.tube(pl[1], PackedVector3Array([W(0.03, float(c[3]), g.y + g.z + 0.03), W(0.045, float(c[3]) - 0.16, g.y + g.z + 0.045), W(0.05, float(c[3]) - 0.42, g.y + g.z + 0.05)]), [0.018, 0.014, 0.017], 5)
		elif kind != "fool":
			q.bx(pl[2], -0.030, float(c[3]) - 0.026, g.y + g.z + 0.015, 0.030, float(c[3]) + 0.026, g.y + g.z + 0.030, 0.004, "n")
	call_more(q, kind, c, pl, fine)
	# the house's tag, on a thread at the collar
	if hung:
		var g := _ring(c, 1.33)
		var t := W(-0.105, 1.33, sqrt(maxf(0.0, 1.0 - pow(0.105 / g.x, 2.0))) * g.y + g.z + 0.030)
		q.tube("n.ropek", PackedVector3Array([W(-0.066, 1.455, 0.040), t + W(0, 0.034, -0.004)]), 0.0014, 3)
		q.push(Transform3D(Basis(Vector3.UP, -0.30) * Basis(Vector3.BACK, 0.10), t))
		q.bx("l.turquoise", -0.019, -0.034, 0.0, 0.019, 0.034, 0.003, 0.0, "")
		q.pop()
	# what it hangs by
	var sh := float(c[1]) - 0.085 if fine > 0 else minf(float(c[1]) - 0.085, 0.040 + 0.54 * (float(c[2]) - 0.070))      # (the shoulders of the plain ones are cut straight: the wood came out of two of them)
	q.tube("n.pale", PackedVector3Array([W(-sh, 1.372, 0.0), W(-0.05, 1.448, 0.0), W(0.05, 1.448, 0.0), W(sh, 1.372, 0.0)]), 0.010, 5, true)
	if hung:
		q.tube("n.iron", PackedVector3Array([W(0, 1.46, 0.0), W(0, RAIL - 0.03, 0.0), W(0, RAIL + 0.022, 0.022), W(0, RAIL + 0.004, 0.036)]), 0.0045, 4)
	return nm


## two legs of trousers under a short coat
static func _legs(q: Kit, key: String, y0: float, w: float, seg: int, foot := 0.10) -> void:
	for s: float in [-1.0, 1.0]:
		q.tube(key, PackedVector3Array([W(s * 0.085, y0, 0.0), W(s * 0.105, lerpf(y0, foot, 0.30), 0.012), W(s * 0.108, lerpf(y0, foot, 0.68), 0.0), W(s * 0.098, foot, 0.010)]), [w, w * 1.05, w * 0.90, w * 0.62], seg)
		q.tube("c.turquoise", PackedVector3Array([W(s * 0.098, foot + 0.030, 0.010), W(s * 0.098, foot + 0.008, 0.010)]), [w * 0.60, w * 0.60], seg, true)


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
			q.push(Transform3D(Basis(Vector3.BACK, -0.24) * Basis(Vector3.RIGHT, 0.06), (front.call(1.19, -0.085) as Vector3) + W(0, 0, 0.030)))
			q.bx("w.chalk", -0.105, -0.135, 0.0, 0.105, 0.135, 0.018, 0.0, "")
			q.bx("n.hide", -0.112, -0.142, -0.004, 0.112, 0.142, 0.003, 0.0, "s")
			q.pop()
		"soldier":      # plates on the breast and the shoulders, a strap across
			for r in 4:
				for j in 4:
					var x := -0.135 + 0.090 * j
					var y := 1.33 - 0.076 * r
					var p: Vector3 = front.call(y, x)
					q.push(Transform3D(Basis(Vector3.UP, x * 3.4), p + W(0, 0, 0.004)))
					q.bx("n.plate", -0.043, -0.044, 0.0, 0.043, 0.034, 0.008, 0.003, "n")
					q.pop()
			for s: float in [-1.0, 1.0]:      # four lames over each shoulder, one on the other
				for r in 4:
					var rows: Array = []
					for u in 3:
						var y := 1.415 - 0.050 * r - 0.058 * u / 2.0
						var x0 := float(c[1]) - 0.055 + 0.105 * pow(clampf((1.415 - y) / 0.20, 0.0, 1.0), 0.55)
						var row := PackedVector3Array()
						for j in 9:
							var a := lerpf(-1.75, 1.75, j / 8.0)
							var rr := 0.048 + 0.062 * smoothstep(1.42, 1.34, y) + 0.006 * u
							row.append(W(s * (x0 - 0.050 + cos(a) * rr * 1.15), y - 0.010 * absf(sin(a)), sin(a) * rr * s * -1.0))
						rows.append(row)
					q.sheet("n.plate", rows, false, -1.0, true)
			var strap := PackedVector3Array()
			for r in 13:
				var t := r / 12.0
				strap.append((front.call(lerpf(1.425, 0.995, t), lerpf(-0.145, 0.185, t)) as Vector3) + W(0, 0, lerpf(0.014, 0.027, smoothstep(0.0, 0.25, t)) - 0.008 * smoothstep(0.88, 1.0, t)))
			q.tube("n.hide", strap, 0.0115, 5)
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
			q.sheet(pl[1], rows, false, -1.0)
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
			if kind == "lord":
				q.tube("c.fur", Kit.bend(PackedVector3Array([front.call(0.80, 0.15) + W(0, 0, 0.012), front.call(1.14, 0.12) + W(0, 0, 0.018), W(0.16, 1.42, 0.05), W(0, 1.49, -0.085), W(-0.16, 1.42, 0.05), front.call(1.14, -0.12) + W(0, 0, 0.018), front.call(0.80, -0.15) + W(0, 0, 0.012)]), 0.08, 3), 0.045, seg)
			else:      # (over his belly, and in under his sash)
				var pts := PackedVector3Array([W(0, 1.49, -0.085)])
				for e: Vector3 in [W(0.16, 1.425, 0.05), W(0.172, 1.30, 0.020), W(0.162, 1.17, 0.022), W(0.142, 1.03, 0.022), W(0.112, 0.89, 0.020), W(0.086, 0.735, -0.012)]:
					var x := e if e.y > 1.4 else (front.call(e.y, e.x) as Vector3) + W(0, 0, e.z)
					pts.append(x)
					pts.insert(0, W(-x.x, x.y, x.z))
				q.tube("c.fur", Kit.bend(pts, 0.06, 3), 0.045, seg)
			q.tube("n.gilt", Kit.bend(PackedVector3Array([W(-0.12, 1.43, 0.085), front.call(1.18, 0.0) + W(0, 0, 0.05), W(0.12, 1.43, 0.085)]), 0.12, 4), 0.0075, 5)
			q.push(q.at(front.call(1.17, 0.0) + W(0, 0, 0.055)))
			q.lathe_z("n.gilt", Vector3.ZERO, 0.042, 0.010, 12)
			q.lathe_z("l.turquoise", W(0, 0, 0.005), 0.020, 0.012, 10)
			q.pop()
		"shepherd":      # stiff white felt, with a horn sewn on each side of the breast, a band along the hem, and one across the shoulders
			var band := func(y0: float, y1: float, key: String) -> void:
				var rows: Array = []
				for r in 2:
					var y := lerpf(y1, y0, r)
					var g := _ring(c, y)
					var gap := lerpf(float(c[10]), float(c[11]), clampf((float(c[3]) - y) / (float(c[3]) - float(c[0])), 0.0, 1.0)) if y < float(c[3]) else lerpf(float(c[10]), float(c[9]), clampf((y - float(c[3])) / (1.46 - float(c[3])), 0, 1))
					var row := PackedVector3Array()
					for j in 25:
						var a := gap + (TAU - 2.0 * gap) * j / 24.0
						row.append(W(sin(a) * (g.x + 0.012), y, cos(a) * (g.y + 0.012) + g.z))
					rows.append(row)
				q.sheet(key, rows, false, -1.0)
			band.call(0.48, 0.60, pl[1])
			band.call(1.285, 1.345, pl[1])
			for s: float in [-1.0, 1.0]:
				for u: float in [0.0, 1.0]:
					var pts := PackedVector3Array()
					for j in 9:
						var a := lerpf(0.0, 4.2, j / 8.0)
						var rr := 0.074 - 0.0125 * a
						var x := s * (0.185 + (cos(a) * rr - 0.02) * (1.0 if u < 0.5 else -1.0))
						pts.append(front.call(0.98 + sin(a) * rr + 0.05 * u, x) + W(0, 0, 0.012))
					q.tube(pl[1], pts, 0.0105, 4)
		"cook":      # an apron to the shins, a cloth over one shoulder, a ladle
			var rows: Array = []
			for r in 8:
				var y := lerpf(1.24, 0.32, r / 7.0)
				var w := lerpf(0.105, 0.205, smoothstep(0.0, 0.35, r / 7.0))
				var p: Vector3 = front.call(maxf(y, 0.76), 0.0)
				var row := PackedVector3Array()
				for j in 7:
					var u := j / 3.0 - 1.0
					row.append(W(u * w, y, p.z + 0.030 - 0.075 * u * u * w / 0.205 + 0.010 * sin(u * 7.0 + y * 3.0) * (r / 7.0)))
				rows.append(row)
			q.sheet("w.chalk" if pl[0] != "w.chalk" else "w.dun", rows, false, -1.0, true)
			_legs(q, "w.slate", 0.80, 0.098, seg)
			q.tube("n.pale", PackedVector3Array([front.call(1.02, 0.16) + W(0, 0, 0.040), front.call(0.80, 0.19) + W(0, 0, 0.045)]), 0.0065, 5, true)
			q.push(q.at((front.call(0.76, 0.195) as Vector3) + W(0, 0, 0.055)))
			q.lathe("n.brz", PackedVector2Array([V(0.0, -0.040), V(0.030, -0.030), V(0.041, 0.0), V(0.041, 0.0), V(0.034, 0.0), V(0.0, -0.030)]), 10)
			q.pop()
		"pilgrim":      # a rosary as long as his arm, a shell on each shoulder, his bundle on his back
			q.tube("n.tooth", Kit.bend(PackedVector3Array([W(-0.09, 1.46, 0.03), front.call(0.86, -0.03) + W(0, 0, 0.05), W(0.09, 1.46, 0.03)]), 0.16, 5), 0.0085, 5)
			for s: float in [-1.0, 1.0]:
				q.push(q.at(front.call(1.33, s * 0.135) + W(0, 0, 0.006), s * 0.5))
				q.lathe_z("n.tooth", Vector3.ZERO, 0.030, 0.008, 9)
				q.pop()
			q.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), W(0.0, 1.22, -0.235)))
			q.lathe("w.brown" if pl[0] != "w.dun" else "w.stripe", PackedVector2Array([V(0.0, -0.250), V(0.065, -0.235), V(0.105, -0.150), V(0.115, 0.0), V(0.105, 0.150), V(0.065, 0.235), V(0.0, 0.250)]), seg + 2)
			q.pop()
			for s: float in [-1.0, 1.0]:
				q.tube("n.ropek", PackedVector3Array([W(s * 0.13, 1.22, -0.13), W(s * 0.14, 1.415, -0.02), front.call(1.30, s * 0.12) + W(0, 0, 0.012), front.call(1.06, s * 0.16) + W(0, 0, 0.014)]), 0.0085, 4)
		"fool":      # a bell at every point of him, and one on each sleeve
			for j in 10:
				var a := TAU * (j + 0.5) / 10.0
				var g := _ring(c, float(c[0]))
				q.ball(pl[2], W(sin(a) * (g.x + 0.01), float(c[0]) - 0.018, cos(a) * (g.y + 0.01) + g.z), 0.0155, 6)
			for j in 6:
				q.ball("w.chalk" if j % 2 else pl[2], front.call(1.38 - 0.062 * j, 0.0) + W(0, 0, 0.012), 0.0145, 6)
			q.lathe("w.chalk", PackedVector2Array([V(0.165, 1.415), V(0.120, 1.455), V(0.070, 1.485), V(0.066, 1.500)]), 20)
			_legs(q, pl[1], 0.80, 0.088, seg)
		"judge":      # a white band down each side of him, a chain, a great collar
			for s: float in [-1.0, 1.0]:
				var rows: Array = []
				for r in 7:
					var y := lerpf(1.440, 0.50, r / 6.0)
					var x := s * lerpf(0.095, 0.150, r / 6.0)
					var e: Array = [front.call(y, x - 0.050) + W(0, 0, 0.016), front.call(y, x) + W(0, 0, 0.022), front.call(y, x + 0.050) + W(0, 0, 0.016)]
					rows.append(PackedVector3Array([e[0], e[1], e[2]]))
				q.sheet(pl[1], rows, false, -1.0, true)
				q.tube(pl[2], PackedVector3Array([front.call(0.508, s * 0.150 - 0.053) + W(0, 0, 0.017), front.call(0.508, s * 0.150) + W(0, 0, 0.023), front.call(0.508, s * 0.150 + 0.053) + W(0, 0, 0.017)]), 0.008, 5, true)
			q.lathe("c.fur", PackedVector2Array([V(0.190, 1.385), V(0.185, 1.425), V(0.130, 1.475), V(0.078, 1.495), V(0.070, 1.470)]), 18)
			q.push(q.at(front.call(1.208, 0.0) + W(0, 0, 0.030)))
			q.lathe_z(pl[2], Vector3.ZERO, 0.048, 0.010, 12)
			q.pop()
			q.tube(pl[2], Kit.bend(PackedVector3Array([W(-0.10, 1.445, 0.10), front.call(1.22, 0.0) + W(0, 0, 0.030), W(0.10, 1.445, 0.10)]), 0.12, 4), 0.0065, 4)
		"child":      # his mittens, on a string through both sleeves; and what he had in his hand
			_legs(q, pl[1], 0.62, 0.085, seg, 0.14)
			for s: float in [-1.0, 1.0]:
				q.ball(pl[1], W(s * (float(c[1]) + 0.035), 0.835, 0.034), 0.052, 8, 1.25)
				for j in 3:
					q.ball(pl[2], front.call(1.32 - 0.16 * j, s * 0.055) + W(0, 0, 0.008), 0.017, 6)
			q.push(Transform3D(Basis(Vector3.BACK, 0.35), W(-(float(c[1]) + 0.035), 0.70, 0.050)))
			q.bx("n.pale", -0.055, -0.030, -0.018, 0.055, 0.020, 0.018, 0.008)
			q.bx("n.pale", 0.030, 0.015, -0.014, 0.065, 0.075, 0.014, 0.006)
			for x: float in [-0.036, 0.036]:
				q.lathe_z("n.tar", W(x, -0.036, -0.022), 0.022, 0.044, 10, true)
			q.pop()
		"widow":      # one shawl, from the crown to the knees, and held shut from inside
			var rows: Array = []
			var nn := 26 if fine > 0 else 16
			for r in 12:
				var t := r / 11.0
				var y := lerpf(1.765, 0.60, t)
				var wd := lerpf(0.105, 0.150, smoothstep(0.0, 0.16, t)) if t < 0.22 else lerpf(0.150, 0.300, pow(clampf((t - 0.22) / 0.30, 0.0, 1.0), 0.7)) + 0.030 * smoothstep(0.5, 1.0, t)
				var gap := lerpf(0.30, 0.72, sin(PI * clampf(t / 0.27, 0.0, 1.0))) if t < 0.27 else lerpf(0.30, 0.10, clampf((t - 0.27) / 0.25, 0.0, 1.0)) + 0.35 * smoothstep(0.72, 1.0, t)
				var row := PackedVector3Array()
				for j in nn + 1:
					var a := gap + (TAU - 2.0 * gap) * j / nn
					var fo := 0.016 * sin(a * 9.0 + t * 5.0) * smoothstep(0.25, 1.0, t)
					row.append(W(sin(a) * (wd + fo), y - 0.10 * smoothstep(0.55, 1.0, t) * pow(maxf(0.0, -cos(a)), 2.0), cos(a) * (wd * lerpf(1.02, 0.70, smoothstep(0.1, 0.5, t)) + fo) + 0.020))
				rows.append(row)
			q.sheet(pl[1], rows, false, -1.0, true)
			q.ball(pl[1], W(0, 1.755, 0.016), 0.108, 10, 0.62)
			var f0: Vector3 = front.call(1.10, 0.0)
			q.tube(pl[1], PackedVector3Array([W(-0.075, 1.13, f0.z + 0.055), W(0.0, 1.10, f0.z + 0.105), W(0.075, 1.12, f0.z + 0.055)]), [0.030, 0.046, 0.030], 7, true)
		"miner":      # leather behind, because he sits on stone; a hammer
			_legs(q, "w.brown" if pl[0] != "w.brown" else "w.slate", 0.90, 0.108, seg)
			var rows: Array = []
			for r in 6:
				var y := lerpf(1.03, 0.52, r / 5.0)
				var g := _ring(c, maxf(y, 0.84))
				var row := PackedVector3Array()
				for j in 9:
					var a := PI + lerpf(-1.05, 1.05, j / 8.0) * (1.0 - 0.25 * r / 5.0)
					row.append(W(sin(a) * (g.x + 0.030), y, cos(a) * (g.y + 0.034) + g.z))
				rows.append(row)
			q.sheet("n.hide", rows, false, -1.0, true)
			q.tube("n.pale", PackedVector3Array([front.call(1.00, -0.17) + W(0, 0, 0.040), front.call(0.86, -0.19) + W(0, -0.10, 0.045)]), 0.010, 6, true)
			q.push(Transform3D(Basis(Vector3.BACK, 0.12), (front.call(1.03, -0.165) as Vector3) + W(0, 0, 0.040)))
			q.bx("n.iron", -0.055, -0.020, -0.018, 0.055, 0.020, 0.018, 0.004)
			q.pop()
			for j in 5:
				q.ball(pl[2], front.call(1.36 - 0.075 * j, 0.0) + W(0, 0, 0.007), 0.0095, 5)
		"porter":      # trousers, and the strap for the head
			_legs(q, pl[1], 0.95, 0.106, seg, 0.13)
			q.tube("n.ropek", Kit.bend(PackedVector3Array([W(-0.16, 1.43, 0.03), front.call(1.02, -0.12) + W(0, 0, 0.03), front.call(0.92, 0.02) + W(0, 0, 0.04), front.call(1.04, 0.13) + W(0, 0, 0.03), W(0.15, 1.43, 0.03)]), 0.08, 3), 0.011, 5)
		"beggar":      # patches; a bowl
			for e: Array in [[1.18, -0.10, 0.05, "w.slate"], [0.78, 0.13, 0.065, "w.chalk"], [0.62, -0.12, 0.055, "w.stripe"]]:
				var p: Vector3 = front.call(e[0], e[1])
				q.push(Transform3D(Basis(Vector3.UP, float(e[1]) * 3.2) * Basis(Vector3.BACK, 0.3), p + W(0, 0, 0.024)))
				q.quad(e[3], W(-float(e[2]), -float(e[2]), 0), W(float(e[2]), -float(e[2]), 0), W(float(e[2]), float(e[2]), 0), W(-float(e[2]), float(e[2]), 0), Vector3.BACK)
				q.pop()
			var hand := _arm("beggar", 1.0, c)
			q.push(q.at(hand[hand.size() - 1] + W(0.0, 0.050, 0.055)))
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
static func face(k: Kit, v := 0, fine := 0, hung := true) -> String:
	var nm := "face%d_%d%s" % [v, fine, "" if hung else "s"]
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
	if hung:
		q.tube("n.ropek", PackedVector3Array([W(0, 1.475 + 2.0 * tall - 0.004, 0.056), W(0, RAIL, 0.012)]), 0.0025, 4)
	else:      # (or a neck of turned wood, and a block)
		q.lathe("n.pale", PackedVector2Array([V(0.044, 1.440), V(0.030, 1.462), V(0.027, 1.490), V(0.040, 1.520), V(0.052, 1.600), V(0.0, 1.640)]), 12)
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
				var rr: Array = []
				for e in 20:      # (a roll begins and ends behind, one end tucked in under the other)
					var a := TAU * (e - 1.5) / 16.0 - PI * 0.5 - 0.35 * j
					var tuck := 1.0 if e in [0, 19] else 0.0
					pts.append(W(cos(a) * (0.110 - 0.004 * absf(j - 1.5) - 0.016 * tuck), 0.000 + 0.030 * j + 0.026 * sin(a + j * 1.3), sin(a) * (0.112 - 0.004 * absf(j - 1.5) - 0.016 * tuck)))
					rr.append(0.030 - 0.014 * tuck - (0.0016 if e > 9 else 0.0))
				q.tube(pl[0], pts, rr, 7)
			q.ball(pl[1], W(0, 0.105, 0), 0.085, 10, 0.7)
			q.push(q.at(W(0, 0.055, 0.145)))
			q.lathe_z("n.gilt", Vector3.ZERO, 0.024, 0.010, 12)
			q.lathe_z("l.turquoise", W(0, 0, 0.004), 0.014, 0.012, 10)
			q.tube("n.pale", PackedVector3Array([W(0, 0.02, 0), W(0.008, 0.10, 0.002), W(0.02, 0.17, -0.02)]), [0.006, 0.009, 0.002], 4)
			q.pop()
		"porter", "beggar":      # a rag
			q.lathe(pl[0], PackedVector2Array([V(0.088, -0.02), V(0.092, 0.015), V(0.075, 0.055), V(0.0, 0.075)]), 12)
			q.tube(pl[1], PackedVector3Array([W(-0.09, 0.0, 0.0), W(-0.06, 0.004, 0.066), W(0.0, 0.0, 0.090), W(0.06, 0.004, 0.066), W(0.09, 0.0, 0.0), W(0.06, 0.0, -0.066), W(0.0, 0.0, -0.088), W(-0.06, 0.0, -0.066), W(-0.09, 0.0, 0.0)]), 0.013, 5)
		"shepherd":      # tall, of felt, dented by the weather
			q.lathe(pl[0], PackedVector2Array([V(0.094, -0.030), V(0.098, 0.010), V(0.088, 0.075), V(0.074, 0.150), V(0.045, 0.200), V(0.0, 0.212)]), 14)
			q.lathe(pl[1], PackedVector2Array([V(0.099, -0.034), V(0.103, -0.022), V(0.102, 0.016), V(0.097, 0.024)]), 14)
		"cook":      # a white cloth, knotted over the brow
			q.ball("w.chalk", W(0, 0.018, -0.004), 0.100, 12, 0.78)
			for s: float in [-1.0, 1.0]:
				q.tube("w.chalk", PackedVector3Array([W(0.0, 0.030, 0.094), W(s * 0.030, 0.062, 0.112), W(s * 0.052, 0.058, 0.118)]), [0.012, 0.016, 0.004], 5, true)
		"widow":      # (it is all one shawl: `call_more`)
			q.tube(pl[1], PackedVector3Array([W(-0.088, -0.03, 0.03), W(-0.05, 0.035, 0.070), W(0.0, 0.050, 0.084), W(0.05, 0.035, 0.070), W(0.088, -0.03, 0.03)]), 0.014, 5)
		"pilgrim":      # as wide as a tray, of rushes, against sun and rain
			q.lathe("n.reed", PackedVector2Array([V(0.228, -0.050), V(0.232, -0.044), V(0.150, 0.004), V(0.092, 0.040), V(0.070, 0.090), V(0.030, 0.112), V(0.0, 0.114)]), 20)
			q.lathe("n.reed", PackedVector2Array([V(0.0, 0.020), V(0.092, 0.020), V(0.150, -0.006), V(0.228, -0.051)]), 20)
			q.tube(pl[1], PackedVector3Array([W(-0.092, 0.03, 0.0), W(-0.085, -0.10, 0.045), W(-0.02, -0.225, 0.060), W(0.02, -0.225, 0.060), W(0.085, -0.10, 0.045), W(0.092, 0.03, 0.0)]), 0.004, 4)
		"fool":      # three horns, three bells
			q.ball(pl[0], W(0, 0.010, 0), 0.096, 12, 0.80)
			for j in 3:
				var a := lerpf(-1.9, 1.9, j / 2.0) + 0.0
				var d := W(sin(a), 0.0, 0.35 * cos(a))
				q.tube(pl[j % 2], PackedVector3Array([W(0, 0.050, 0), d * 0.095 + W(0, 0.125 if j != 1 else 0.165, 0), d * 0.185 + W(0, 0.110 if j != 1 else 0.185, 0.02), d * 0.225 + W(0, 0.035 if j != 1 else 0.115, 0.05)]), [0.066, 0.046, 0.026, 0.009], 8, true)
				q.ball(pl[2], d * 0.228 + W(0, 0.022 if j != 1 else 0.100, 0.052), 0.017, 7)
		"judge":      # a turban like a pumpkin, sixteen ells in twelve ribs, and the cap it is wound round
			var rows: Array = []
			for r in 10:
				var t := r / 9.0
				var th := lerpf(0.36, 2.58, t)
				var row := PackedVector3Array()
				for e in 61:
					var a := TAU * e / 60.0
					var rr := 0.152 * pow(sin(th), 0.8) + 0.010 * absf(sin((a + 0.9 * t) * 6.0)) - 0.005
					row.append(W(sin(a) * rr, 0.040 + 0.088 * cos(th), cos(a) * rr))
				rows.append(row)
			q.sheet(pl[1], rows, true, -1.0)
			q.lathe(pl[0], PackedVector2Array([V(0.070, 0.110), V(0.062, 0.146), V(0.044, 0.182), V(0.016, 0.208), V(0.0, 0.212)]), 14)
			q.ball(pl[2], W(0, 0.218, 0), 0.013, 8)
		"child":      # knitted, with a ball on it
			q.ball(pl[1], W(0, 0.012, 0), 0.098, 12, 0.86)
			q.lathe("w.chalk", PackedVector2Array([V(0.096, -0.034), V(0.108, -0.022), V(0.106, 0.012), V(0.095, 0.020)]), 14)
			q.ball("w.chalk", W(0, 0.108, 0), 0.034, 8)
		"miner":      # leather, and a lamp before it
			q.lathe("n.hide", PackedVector2Array([V(0.112, -0.026), V(0.110, -0.012), V(0.095, 0.0), V(0.092, 0.045), V(0.062, 0.084), V(0.0, 0.094)]), 14)
			q.push(q.at(W(0, 0.036, 0.098)))
			q.lathe("n.brz", PackedVector2Array([V(0.0, -0.026), V(0.024, -0.022), V(0.026, 0.010), V(0.012, 0.028), V(0.0, 0.030)]), 9)
			q.tube("n.brz", PackedVector3Array([W(0, 0.0, 0.020), W(0, 0.018, 0.052)]), [0.010, 0.006], 5, true)
			q.pop()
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


## a hand's breadth more or less of wire, for those who are not as tall as the hook (part: a metre of it, to be put as long as it is wanted)
static func _wire(k: Kit) -> String:
	if not k.has_part("wire5"):
		k.part("wire5", 20.0).tube("n.iron", PackedVector3Array([W(0, 0, 0), W(0, 1, 0)]), 0.0042, 4)
	return "wire5"


## o: kind, pal, fine, bare (no face), hat (false: none), shift, tall (1: as high as the hook), stand (on a pole, and nothing over it)
static func person(k: Kit, i: int, xf: Transform3D, o := {}) -> void:
	var kind: String = o.get("kind", KINDS[posmod(i * 7 + int(o.get("shift", 0)), KINDS.size())])
	var p: int = o.get("pal", int(h1(i, 3) * 3.0))
	var fine: int = o.get("fine", 0)
	var hung := not bool(o.get("stand", false))
	var s: float = o.get("tall", float(TALL.get(kind, 1.0)) * lerpf(0.92, 1.0, h1(i, 21)))
	var w := s * (lerpf(0.94, 1.08, h1(i, 22)) if not o.has("tall") else 1.0)
	var at := xf * Transform3D(Basis.from_scale(W(w, s, w)), Vector3.ZERO)
	k.put(coat(k, kind, p, fine, hung), at)
	if hung and s < 0.995:
		k.put(_wire(k), xf * Transform3D(Basis.from_scale(W(1.0, RAIL * (1.0 - s) + 0.004, 1.0)), W(0, RAIL * s, 0)))
	if not bool(o.get("bare", false)):
		var v: int = 0 if kind in ["lady", "bride", "widow", "child"] else (3 if kind in ["sultan", "judge", "cook"] else [1, 2, 3, 1, 0][int(h1(i, 5) * 4.99)])
		var sway := Basis(Vector3.UP, 0.22 * (h1(i, 7) - 0.5)) * Basis(Vector3.RIGHT, 0.10 * (h1(i, 8) - 0.35)) if hung else Basis.IDENTITY
		var big := 1.35 if kind == "sultan" else 1.0      # (his head is as his coat is; and it grows from where the hat sits, or the hat hangs in the air over it)
		var c := W(0, 1.90 if big == 1.0 else 1.688, 0.0)
		k.put(face(k, v, fine, hung), at * Transform3D(sway.scaled(Vector3.ONE * big), c - sway * (c * big)))
	if bool(o.get("hat", true)) or kind == "widow":
		k.put(hat(k, kind, p), at if kind != "sultan" else at * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.45), W(0, -1.688 * 0.45 - 0.012, 0)))


## the turntable: one of each, and one of each from behind
static func sample(k: Kit) -> void:
	for j in KINDS.size():
		var r := j / 9
		var x := -2.2 + 0.55 * (j % 9)
		person(k, j, k.at(W(x, 0, -1.3 * r)), {"kind": KINDS[j], "pal": j, "fine": 1})
		person(k, j + 40, k.at(W(x, 0, -2.6 - 1.3 * r), PI if j % 2 else 0.0), {"kind": KINDS[j], "pal": j + 1, "fine": 0})
	for r in 4:
		k.tube("n.iron", PackedVector3Array([W(-2.6, RAIL, -1.3 * r), W(2.6, RAIL, -1.3 * r)]), 0.016, 6)


## ... those that stand on poles
static func sample2(k: Kit) -> void:
	for j in 8:
		person(k, 200 + j, k.at(W(-2.4 + 0.68 * j + (0.15 if j > 6 else 0.0), 0, 0)), {"kind": ["nobody", "doctor", "clerk", "lord", "lady", "soldier", "monk", "sultan"][j], "pal": 0, "fine": 1, "stand": true, "tall": 1.0, "hat": j != 0})
