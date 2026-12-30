extends "res://sanctum/sn_person.gd"
## THE PEOPLE OF THE BLACK NINTH as one sees them from a little way off (near by they are dressed bodies out of the shared pool; bn_folk.gd says who is which). The
## figure is the Sanctum's (sn_person.gd: a robe with its folds, sleeves that hide the hands, three poses out of the same threads); the dress is this house's: wool in
## the depth of mud its wearer has come to, a wound turban, a cloth over the mouth, a cloak, a coat dyed as far as the belt. And those who come by the road.
## Facing +z, feet at the origin, 1.80 m to the top of a low turban.

## what each of them wears:
##   robe     the cloth of his robe, or three of them (one a cut)
##   dip      what the lower half of it was dipped in ("": nothing)
##   hem      how far its foot is off the ground: over 0.1 one sees his boots
##   flare    how wide it falls (1: as the Sanctum's)
##   over     "" or a cloth: the scapular of a novice, a sash's ends; `mantle` one that lies on the shoulders; `cloak` one that hangs down the back
##   head     [the turban's cloth, how wide, how high, how many turns] or "cap", "fur", "pot", "shorn", "hair"
##   face     "cloth" (over the mouth), "veil" (all of it), "bare", "beard", "iron", "oni"
##   more     "rope" (a belt of it), "sash", "plates" (on the sword shoulder), "roll" (a mat on his back), "broom", "wheel", "staff", "collar" (of lacquer), "fur", "shroud"
const DRESS := {
	"bnundyed": {"robe": "robe.raw", "mantle": "robe.raw2", "hem": 0.16, "head": "hair", "face": "bare", "more": ["rope"]},
	"bnsweeper": {"robe": "robe.raw2", "mantle": "robe.raw", "hem": 0.12, "head": ["robe.raw2", 0.112, 0.105, 2.0], "face": "beard", "more": ["rope", "broom"]},
	"bnnovice2": {"robe": "robe.mud1", "over": "robe.mud2", "hem": 0.05, "head": "cap", "face": "cloth", "more": ["rope"]},
	"bnnovice4": {"robe": "robe.mud2", "over": "robe.mud3", "hem": 0.05, "head": ["robe.mud2", 0.110, 0.090, 2.0], "face": "cloth", "more": ["rope"]},
	"bnnovice6": {"robe": "robe.mud3", "over": "robe.blk", "hem": 0.05, "head": ["robe.mud3", 0.116, 0.105, 3.0], "face": "cloth", "more": ["rope"]},
	"bnronin": {"robe": "robe.ward", "dip": "robe.blk", "hem": 0.30, "flare": 0.8, "half": "robe.felt", "head": ["robe.blk", 0.122, 0.110, 3.0], "face": "beard", "more": ["sash", "plates"]},
	"bnsworn": {"robe": "robe.blk", "cloak": "robe.blk", "hem": 0.04, "head": ["robe.blk", 0.128, 0.110, 3.0], "face": "iron", "more": ["sash", "collar"]},
	"bnshadow": {"robe": "robe.blk", "cloak": "robe.blk", "hem": 0.26, "flare": 0.7, "head": ["robe.blk", 0.112, 0.120, 4.0], "face": "veil", "more": ["sash"]},
	"bnsilk": {"robe": "robe.sil", "over": "robe.blk", "mantle": "robe.sil", "hem": 0.0, "head": ["robe.sil", 0.134, 0.190, 5.0], "face": "veil", "more": ["sash", "gilt"]},
	"bnabbot": {"robe": "robe.blk", "over": "robe.sil", "cloak": "robe.blk", "mantle": "robe.blk", "hem": 0.0, "head": ["robe.blk", 0.142, 0.230, 6.0], "face": "oni", "more": ["sash", "plates", "gilt"]},
	"bnmonk": {"robe": "robe.saf", "over": "robe.mad", "hem": 0.03, "head": "shorn", "face": "bare", "more": []},
	"bnguest": {"robe": ["robe.dun", "robe.chalk", "robe.blue"], "hem": 0.10, "head": "cap", "face": "beard", "more": ["sash"]},
	"bnmerchant": {"robe": ["robe.mad", "robe.green", "robe.blue"], "over": ["robe.dun", "robe.saf", "robe.chalk"], "hem": 0.06, "head": [["robe.chalk", "robe.saf", "robe.dun"], 0.140, 0.140, 4.0], "face": "beard", "more": ["sash"]},
	"bndrover": {"robe": ["robe.dun", "robe.brown", "robe.felt"], "hem": 0.36, "flare": 0.75, "mantle": "", "head": "fur", "face": "cloth", "more": ["sash", "roll", "fur"]},
	"bnlady": {"robe": "robe.plum", "hem": 0.0, "head": "hair", "face": "veil", "more": ["shroud"], "veil": "robe.gauze"},
	"bnguard": {"robe": ["robe.blue", "robe.green", "robe.blue"], "hem": 0.32, "flare": 0.75, "head": "pot", "face": "beard", "more": ["sash", "plates"]},
	"bnlooker": {"robe": "robe.chalk", "mantle": "robe.dun", "over": "robe.hair", "hem": 0.12, "head": ["robe.dun", 0.118, 0.100, 2.0], "face": "bare", "more": ["rope", "roll"]},      # (oneself, as the house's glasses show one)
	"bnpilgrim": {"robe": ["robe.chalk", "robe.dun", "robe.brown"], "mantle": ["robe.dun", "robe.chalk", "robe.blue"], "hem": 0.12, "head": [["robe.chalk", "robe.chalk", "robe.mad"], 0.118, 0.100, 2.0], "face": "bare", "more": ["rope", "wheel", "roll"]},
}
const WOOLS := [["robe.raw", "a99f8c", 0.35, 0.92], ["robe.raw2", "8f8674", 0.35, 0.92], ["robe.mud1", "74675a", 0.3, 0.92], ["robe.mud2", "4a423b", 0.25, 0.92], ["robe.mud3", "322e2b", 0.2, 0.92], ["robe.blk", "1e1e21", 0.0, 0.88], ["robe.sil", "2b2437", 0.2, 0.42],
	["robe.ward", "84603c", 0.35, 0.9], ["robe.felt", "4f4a42", 0.2, 0.95], ["robe.dun", "8f7c5f", 0.4, 0.92], ["robe.brown", "5e4836", 0.3, 0.92], ["robe.mad", "7c3529", 0.35, 0.88], ["robe.green", "4b5a45", 0.3, 0.9], ["robe.blue", "3c4d63", 0.3, 0.9],
	["robe.saf", "b98330", 0.3, 0.9], ["robe.chalk", "cfc8b9", 0.3, 0.92], ["robe.plum", "57344a", 0.3, 0.5], ["robe.gauze", "8d7f8e", 0.2, 0.7], ["robe.boot", "33261d", 0.2, 0.7], ["robe.hair", "17130f", 0.1, 0.6], ["robe.grey", "8b8780", 0.1, 0.8], ["robe.fur", "4c3a29", 0.3, 0.98]]
const WAY := [[1.545, 0.050, 0.3], [1.508, 0.100, 0.5], [1.462, 0.122, 0.8], [1.42, 0.145, 1.0], [1.37, 0.170, 1.0], [1.31, 0.194, 1.0], [1.245, 0.207, 1.0], [1.18, 0.187, 0.7], [1.09, 0.171, 0.5], [1.0, 0.165, 0.55]]


## the cloths, beside those of the Sanctum's own (robe.k, robe.gilt, robe.mask ...)
static func materials(m: Object) -> void:
	for q: Array in WOOLS:
		_stuff(m, q[0], "cloth.wool.fulled", q[1], q[2], {"rough": q[3], "fuzz": 0.0 if float(q[3]) < 0.8 else 0.45})
	for q: Array in [["robe.skin", "8d6348"], ["robe.skin2", "6b4632"]]:
		_stuff(m, q[0], "ceramic.mask.porcelain", q[1], 0.6, {"rough": 0.62, "fuzz": 0.12, "tile": 1.0, "depth": 0.05})
	_stuff(m, "robe.far", "cloth.wool.fulled", "ffffff", 0.0, {"rough": 0.9, "fuzz": 0.3})
	_stuff(m, "robe.lac", "ceramic.mask.porcelain", "17171a", 0.0, {"rough": 0.24, "fuzz": 0.0, "tile": 1.0, "depth": 0.05})
	_stuff(m, "robe.iron", "metal.brass.burnished", "4a4c50", 0.0, {"rough": 0.46, "fuzz": 0.0, "metal": 0.9, "tile": 1.2, "depth": 0.15})


static func _stuff(m: Object, name: String, lib: String, hex: String, sat: float, o: Dictionary) -> void:
	var rb := ShaderMaterial.new()
	rb.shader = load("res://sanctum/shaders/sn_robe.gdshader")
	var c := Color(hex).srgb_to_linear()
	rb.set_shader_parameter("alb", m.call("tex", lib, "albedo"))
	rb.set_shader_parameter("nrm", m.call("tex", lib, "normal"))
	rb.set_shader_parameter("tint", Vector3(c.r, c.g, c.b) * (1.5 if lib.begins_with("cloth") else 1.15))
	rb.set_shader_parameter("sat", sat)
	for k: String in o:
		rb.set_shader_parameter(k, o[k])
	m.call("add", name, {"mat": rb, "gi": c})


## a cloth's colour by itself, as a share of the pale one that everybody is drawn in who is a long way off ("robe.far")
static func hue(name: String) -> Color:
	for q: Array in WOOLS:
		if q[0] == name:
			return Color(str(q[1])).srgb_to_linear()
	return Color({"robe.skin": "8d6348", "robe.skin2": "6b4632", "robe.lac": "17171a", "robe.iron": "5a5c60", "robe.gilt": "b08a3c", "robe.brass": "9a7a40", "robe.mask": "1c1b1e", "robe.k": "2c2c30"}.get(name, "4a453e")).srgb_to_linear()


static func form(kind: String, pose: String, v: int, lod: int) -> RefCounted:
	var s: RefCounted = (load("res://black_ninth/bn_sim_person.gd") as Script).new()
	s.call("_make", kind, pose, v, lod)
	return s


## one of them into a kit of one's own (sanctum/tools/see_part.gd)
static func see(kit: RefCounted, kind: String, pose: String, v: int) -> void:
	var s: RefCounted = (load("res://black_ninth/bn_sim_person.gd") as Script).new()
	s.set("k", kit)
	s.call("_make", kind, pose, v, 1)


static func _one(x: Variant, v: int) -> String:
	return str(x[v % (x as Array).size()]) if x is Array else str(x)


func _make(kind: String, pose: String, v: int, lod: int) -> void:
	var d: Dictionary = DRESS[kind]
	var hi := lod > 0
	var more: Array = d["more"]
	var robe := _one(d["robe"], v)
	var trim := "robe.gilt" if "gilt" in more else ""
	var g := RandomNumberGenerator.new()
	g.seed = 71 + v * 37 + hash(kind) % 1000
	var ph := g.randf() * TAU
	var p2 := g.randf() * TAU
	var drop: float = DROP[pose]
	var st: Array = STANDS[v % 3] if pose == "stand" else [HANDS[pose], TILT[pose], 0.0]
	var dip := str(d.get("dip", ""))
	_robe(robe, dip, pose, v, hi, ph, p2, float(d["hem"]), float(d.get("flare", 1.0)))
	if float(d["hem"]) > 0.1:
		_boots(pose, hi)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, -drop, 0)))
	_sleeves([robe], trim, st[0], hi)
	if str(d.get("over", "")) != "":
		_scapular(_one(d["over"], v), pose, hi, 0.045 if kind == "bnlooker" else (0.150 if not kind in ["bnmerchant", "bnsilk", "bnabbot"] else 0.085))
	_belt(more, hi)
	if _one(d.get("mantle", ""), v) != "":
		_mantle([_one(d["mantle"], v)], trim, hi, ph, p2)
	if d.has("half"):
		_half_cloak(str(d["half"]), hi, p2)
	if "plates" in more:
		_plates(hi)
	if "collar" in more:
		k.lathe("robe.lac", PackedVector2Array([Vector2(0.150, 1.418), Vector2(0.128, 1.470), Vector2(0.104, 1.520), Vector2(0.098, 1.520), Vector2(0.10, 1.47)]), 22 if hi else 9)
	if "fur" in more:
		_ring("robe.fur", 1.485, 0.118, 0.100, 0.036, hi)
	if "roll" in more:
		k.tube("robe.dun" if robe != "robe.dun" else "robe.brown", PackedVector3Array([Vector3(-0.23, 1.265, -0.225), Vector3(0.0, 1.275, -0.235), Vector3(0.23, 1.265, -0.225)]), 0.082, 12 if hi else 6, true)
		for s: float in [-0.12, 0.12]:
			k.tube("robe.boot", PackedVector3Array([Vector3(s, 1.40, 0.10), Vector3(s * 1.05, 1.455, 0.0), Vector3(s, 1.365, -0.215), Vector3(s, 1.19, -0.29)]), 0.011, 5 if hi else 3)
	if "wheel" in more:      # a little one, in the right hand, that he turns as he goes
		k.tube("robe.boot", PackedVector3Array([Vector3(-0.185, 1.02, 0.235), Vector3(-0.185, 1.20, 0.245)]), 0.009, 5 if hi else 3)
		k.push(Transform3D(Basis.IDENTITY, Vector3(-0.185, 1.20, 0.245)))
		k.lathe("robe.brass", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.040, 0.004), Vector2(0.041, 0.066), Vector2(0.018, 0.088), Vector2(0.0, 0.094)]), 14 if hi else 6)
		k.pop()
	tilt = st[1]
	var head := Transform3D(Basis(Vector3.UP, st[2]) * Basis(Vector3.RIGHT, tilt), Vector3(0, 1.53, 0.0))
	k.push(head)
	_head(d, kind, v, hi, trim)
	k.pop()
	k.pop()
	if str(d.get("cloak", "")) != "":
		_cloak(str(d["cloak"]), pose, hi, ph, p2, float(d["hem"]))
	if "broom" in more:      # the ninth of them. It stands beside him when he sits, and he leans on it when he does not
		k.tube("robe.boot", PackedVector3Array([Vector3(-0.30, 0.30, 0.235), Vector3(-0.235, 0.95, 0.225), Vector3(-0.19, 1.46, 0.215)]), 0.013, 6 if hi else 3)
		k.push(Transform3D(Basis(Vector3.BACK, -0.08), Vector3(-0.312, 0.0, 0.238)))
		k.lathe("robe.raw2", PackedVector2Array([Vector2(0.0, 0.004), Vector2(0.100, 0.008), Vector2(0.078, 0.14), Vector2(0.034, 0.30), Vector2(0.022, 0.36), Vector2(0.0, 0.362)]), 14 if hi else 6)
		k.pop()
	if "staff" in more:
		k.tube("robe.boot", PackedVector3Array([Vector3(-0.29, 0.0, 0.21), Vector3(-0.25, 1.62, 0.19)]), 0.014, 6 if hi else 3)
	for key: String in k.bufs:
		_lit(key, 1.0)


## the robe: the Sanctum's folds, cut to this house's length, and in two colours where it went into the vat only as far as the belt
func _robe(key: String, dip: String, pose: String, v: int, hi: bool, ph: float, p2: float, hem: float, flare: float) -> void:
	var n := 72 if hi else 16
	var pl: float = [9.0, 8.0, 10.0][v % 3] if hi else 5.0
	var drop: float = DROP[pose]
	var knee := PI * 0.5 + (0.42 if v % 2 == 0 else -0.42)
	var up: Array = (SKIRT[pose] as Array).duplicate(true) + (TRUNK as Array).map(func(r: Array) -> Array: return [float(r[0]) - drop, r[1], r[2], r[3], r[4]])
	for j in 8:
		var y := float(up[j][0])
		if pose == "stand":
			up[j][0] = hem + (y - 0.012) * (0.90 - hem) / 0.888 + 0.012
			up[j][1] = lerpf(0.200, float(up[j][1]), flare)
			up[j][2] = lerpf(0.160, float(up[j][2]), flare)
		elif pose == "sit" and y < 0.41:
			up[j][0] = hem * 0.8 + 0.012 + (y - 0.012) * (0.41 - hem * 0.8 - 0.012) / 0.398
	var rows: Array = []
	var lits: Array = []
	for j in up.size():
		var r: Array = up[j]
		var row := PackedVector3Array()
		var lit := PackedFloat32Array()
		var y1 := float(r[0])
		for i in n + 1:
			var a := TAU * (i % n) / n
			var s := _fold(a, pl, ph, p2)
			var back := maxf(0.0, -sin(a))
			var amp := float(r[4]) * (0.70 + 0.55 * back + 0.28 * sin(3.0 * a + p2 * 1.7)) * (1.0 if hi else 0.6)
			var fold := (s - 0.55) * amp
			var px := cos(a) * (float(r[1]) + fold)
			var pz := float(r[3]) + sin(a) * (float(r[2]) + fold)
			if pose == "stand" and j < 8:
				pz -= 0.045 * back * smoothstep(0.42, 0.0, y1)
				var kn := exp(-pow((a - knee) / 0.40, 2.0)) * exp(-pow((y1 - 0.50) / 0.24, 2.0))
				pz += 0.030 * kn
				px += 0.012 * sin(PI * clampf(y1 / 0.9, 0.0, 1.0)) * (-1.0 if v % 2 == 0 else 1.0)
			row.append(Vector3(px, y1, pz))
			var L := 1.0 - 0.58 * (1.0 - s) * minf(1.0, amp / 0.036)
			var y0 := float((TRUNK[j - 8] as Array)[0]) if j >= 8 else 0.0
			if j >= 8 and y0 < 1.27:
				L *= 1.0 - 0.40 * smoothstep(0.1, 0.8, sin(a))
			lit.append(L * (0.80 if j == 0 else 1.0))
		rows.append(row)
		lits.append(lit)
	var put := func(kk: String, a: int, b: int) -> void:
		var lit := PackedFloat32Array()
		for j in range(a, b):
			lit.append_array(lits[j])
		_sheet(kk, rows.slice(a, b), lit, true, -1.0)
	if dip == "":
		put.call(key, 0, rows.size())
	else:
		put.call(dip, 0, 8)
		put.call(key, 7, rows.size())


func _boots(pose: String, hi: bool) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 0.098
		var pts: PackedVector3Array
		match pose:
			"stand":
				pts = PackedVector3Array([Vector3(x, 0.46, 0.0), Vector3(x, 0.30, -0.010), Vector3(x, 0.105, -0.020), Vector3(x, 0.055, 0.020), Vector3(x * 1.1, 0.045, 0.130)])
			"sit":
				pts = PackedVector3Array([Vector3(x * 1.2, 0.42, 0.40), Vector3(x * 1.2, 0.30, 0.43), Vector3(x * 1.2, 0.105, 0.425), Vector3(x * 1.2, 0.055, 0.465), Vector3(x * 1.3, 0.045, 0.575)])
			_:
				pts = PackedVector3Array([Vector3(x, 0.09, 0.02), Vector3(x, 0.07, -0.10), Vector3(x, 0.060, -0.26), Vector3(x, 0.055, -0.33), Vector3(x, 0.045, -0.42)])
		k.tube("robe.boot", pts, [0.074, 0.070, 0.056, 0.058, 0.036], 10 if hi else 5, true)


## one breadth of cloth before, from the neck to the shins, and one behind: what a novice wears over the rest so that the rest lasts
func _scapular(key: String, pose: String, hi: bool, half: float) -> void:
	var lap: Array = LAP[pose]
	var fine := 3 if hi else 1
	var m := 4 if hi else 2
	var way: Array = WAY.duplicate() + [[lap[0][0], float(lap[0][2]) + 0.004, 0.9], [lap[1][0], float(lap[1][2]) + 0.004, 1.0]]
	if pose == "stand":
		way.append([0.24, 0.292, 0.9])
	else:
		way.append([float(lap[1][0]) - 0.16, float(lap[1][2]) + 0.070, 0.8])
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in way.size():
		for e in (fine if j < way.size() - 1 else 1):
			var w := float(e) / fine
			var a: Array = way[j]
			var b: Array = way[mini(j + 1, way.size() - 1)]
			var y := lerpf(a[0], b[0], w)
			var z := lerpf(a[1], b[1], w)
			var hw := lerpf(0.55, 1.0, smoothstep(1.52, 1.36, y)) * half
			var row := PackedVector3Array()
			for i in m + 1:
				var u := 2.0 * i / m - 1.0
				row.append(Vector3(u * hw, y, z - 0.022 * u * u - 0.010 * absf(u) + 0.006 * sin(u * 9.0 + y * 5.0) * (1.0 if y < 1.0 else 0.2)))
				lit.append(lerpf(a[2], b[2], w) * (1.0 - 0.15 * absf(u)))
			rows.append(row)
	_sheet(key, rows, lit, false, 1.0)
	rows = []
	lit = PackedFloat32Array()
	var n := 9 if hi else 4
	var foot: float = {"stand": 0.20, "sit": 0.47, "kneel": 0.80}[pose]
	for j in n + 1:
		var y := lerpf(1.50, foot, float(j) / n)
		var zb := -lerpf(0.098, 0.158, smoothstep(1.50, 1.36, y)) - 0.12 * smoothstep(1.0, 0.1, y)
		var row := PackedVector3Array()
		for i in m + 1:
			var u := 2.0 * i / m - 1.0
			row.append(Vector3(u * half * lerpf(0.55, 1.0, smoothstep(1.52, 1.36, y)), y, zb + 0.026 * u * u))
			lit.append(0.92)
		rows.append(row)
	_sheet(key, rows, lit, false, -1.0)


func _ring(key: String, y: float, rx: float, rz: float, r: float, hi: bool, tip := 0.0) -> void:
	var pts := PackedVector3Array()
	var n := 18 if hi else 8
	for i in n + 1:
		var a := TAU * i / n
		pts.append(Vector3(cos(a) * rx, y + tip * sin(a), sin(a) * rz))
	k.tube(key, pts, r, 7 if hi else 4)
	_lit(key, 0.9)


func _belt(more: Array, hi: bool) -> void:
	if "rope" in more:
		_ring("robe.raw2", 1.005, 0.180, 0.146, 0.013, hi)
		_ring("robe.raw2", 1.034, 0.182, 0.148, 0.013, hi)
		k.tube("robe.raw2", PackedVector3Array([Vector3(0.05, 1.01, 0.158), Vector3(0.062, 0.90, 0.196), Vector3(0.066, 0.76, 0.212)]), [0.013, 0.010, 0.015], 5 if hi else 3)
	elif "sash" in more:
		var rows: Array = []
		var n := 24 if hi else 9
		for y: float in [0.955, 0.985, 1.045, 1.072]:
			var row := PackedVector3Array()
			for i in n + 1:
				var a := TAU * i / n
				var r := 0.010 + 0.008 * sin((y - 0.955) / 0.117 * PI)
				row.append(Vector3(cos(a) * (0.181 + r), y + 0.012 * sin(a * 2.0), sin(a) * (0.146 + r)))
			rows.append(row)
		k.sheet("robe.blk" if not "gilt" in more else "robe.gilt", rows, true, -1.0)
		_lit("robe.blk" if not "gilt" in more else "robe.gilt", 0.95)


## felt, over one shoulder and to the hip: the other arm is for the sword he has not been paid for either
func _half_cloak(key: String, hi: bool, p: float) -> void:
	var n := 18 if hi else 7
	var m := 12 if hi else 5
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in m + 1:
		var t := float(j) / m
		var y := lerpf(1.475, 0.82, pow(t, 0.86))
		var w := lerpf(0.120, 0.285, smoothstep(0.0, 0.34, t)) + 0.030 * t
		var dp := lerpf(0.100, 0.205, smoothstep(0.0, 0.4, t)) + 0.020 * t
		var row := PackedVector3Array()
		for i in n + 1:      # from the breast round the right side to the middle of the back
			var a := lerpf(deg_to_rad(68.0), deg_to_rad(292.0), float(i) / n)
			var f := 0.020 * t * sin(a * 7.0 + p)
			row.append(Vector3(cos(a) * (w + f), y - 0.03 * maxf(0.0, sin(a)) * (1.0 - t), sin(a) * (dp + f)))
			lit.append(0.82 + 0.18 * sin(a * 7.0 + p))
		rows.append(row)
	_sheet(key, rows, lit, false, 1.0)


## three rows of lacquer on the left shoulder
func _plates(hi: bool) -> void:
	for r in 3:
		k.push(Transform3D(Basis(Vector3.BACK, -(0.50 + 0.30 * r)), Vector3(0.188 + 0.032 * r, 1.448 - 0.058 * r, 0.0)))
		for j in 3 if hi else 1:
			var z := (j - 1) * 0.062 if hi else 0.0
			k.bx("robe.lac", -0.055, -0.004, z - (0.029 if hi else 0.09), 0.058, 0.008, z + (0.029 if hi else 0.09), 0.004 if hi else 0.0)
		k.pop()


## from the shoulders to the calves, and wider as it goes: what one sees of them when they have gone past
func _cloak(key: String, pose: String, hi: bool, p1: float, p2: float, hem: float) -> void:
	var n := 30 if hi else 9
	var m := 14 if hi else 5
	var drop: float = DROP[pose]
	var foot: float = maxf(0.20, hem) if pose == "stand" else 0.015
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in m + 1:
		var t := float(j) / m
		var y0 := lerpf(1.492, 0.0, t)
		var y := lerpf(1.492 - drop, foot, pow(t, 0.92))
		var w := lerpf(0.118, 0.292, smoothstep(0.0, 0.16, t)) + 0.105 * t
		var dp := lerpf(0.100, 0.198, smoothstep(0.0, 0.20, t)) + 0.150 * t
		var row := PackedVector3Array()
		for i in n + 1:
			var a := lerpf(deg_to_rad(158.0 + 14.0 * t), deg_to_rad(382.0 - 14.0 * t), float(i) / n)
			var s := _fold(a, 7.0 if hi else 4.0, p1, p2)
			var f := (s - 0.5) * 0.070 * smoothstep(0.08, 0.7, t)
			var back := maxf(0.0, -sin(a))
			row.append(Vector3(cos(a) * (w + f), y, sin(a) * (dp + f) - 0.05 * t * back * (0.6 if pose == "stand" else 1.6)))
			lit.append(1.0 - 0.50 * (1.0 - s) * smoothstep(0.08, 0.6, t))
		rows.append(row)
	_sheet(key, rows, lit, false, 1.0)


# ------------------------------------------------------------------ the head
func _egg(key: String, c: Vector3, r: Vector3, from: float, to: float, hi: bool, a0 := 0.0, a1 := TAU) -> void:
	var rows: Array = []
	var m := 9 if hi else 4
	var n := 18 if hi else 8
	for j in m + 1:
		var e := lerpf(from, to, float(j) / m)
		var row := PackedVector3Array()
		for i in n + 1:
			var a := lerpf(a0, a1, float(i) / n)
			row.append(c + Vector3(cos(a) * cos(e) * r.x, sin(e) * r.y, sin(a) * cos(e) * r.z))
		rows.append(row)
	k.sheet(key, rows, a1 - a0 > 6.2, -1.0)
	_lit(key, 0.95)


## a length of cloth wound round it: `turns` of them, one over the other
func _turban(key: String, rx: float, h: float, turns: float, v: int, hi: bool) -> void:
	var m := 20 if hi else 6
	var n := 30 if hi else 10
	var rows: Array = []
	var lit := PackedFloat32Array()
	var ph: float = [0.4, 2.3, 4.1][v % 3]
	for j in m + 1:
		var t := float(j) / m
		var r := rx * lerpf(0.80, 1.0, sin(minf(t / 0.45, 1.0) * PI * 0.5))
		if t > 0.5:
			r *= sqrt(maxf(0.0, 1.0 - pow((t - 0.5) / 0.5, 2.4)))
		var row := PackedVector3Array()
		for i in n + 1:
			var a := TAU * (i % n) / n
			var w := absf(sin(PI * (turns * t + float(i % n) / n + ph)))
			var rr := r * (0.945 + (0.085 if hi else 0.05) * w)
			row.append(Vector3(cos(a) * rr, 0.146 + h * t + 0.016 * sin(a + ph) * (1.0 - t) + (0.012 if sin(a) < 0.0 else 0.0) * -sin(a), sin(a) * rr * 1.10 - 0.008))
			lit.append((0.50 + 0.50 * smoothstep(0.0, 0.55, w)) * lerpf(0.7, 1.0, smoothstep(0.0, 0.2, t)))
		rows.append(row)
	_sheet(key, rows, lit, true, -1.0)
	if hi:      # its end, tucked in over the left ear
		k.tube(key, PackedVector3Array([Vector3(rx * 0.90, 0.170, 0.03), Vector3(rx * 0.98, 0.120, 0.01), Vector3(rx * 0.90, 0.03, -0.02)]), [0.014, 0.012, 0.017], 6)
		_lit(key, 0.9)


func _head(d: Dictionary, kind: String, v: int, hi: bool, trim: String) -> void:
	var skin: String = "robe.skin" if v % 3 != 1 else "robe.skin2"
	var face := str(d["face"])
	k.tube(skin, PackedVector3Array([Vector3(0, -0.075, -0.004), Vector3(0, 0.060, 0.004)]), 0.052, 9 if hi else 5)
	_lit(skin, 0.7)
	_egg(skin if str(d["head"]) == "shorn" or d["head"] is String and str(d["head"]) in ["cap", "pot"] else ("robe.hair" if not d["head"] is Array else skin), Vector3(0, 0.150, -0.014), Vector3(0.081, 0.112, 0.100), -1.1, PI * 0.5, hi)
	var hd: Variant = d["head"]
	var wound := _one(d["robe"], v)
	if hd is Array:
		wound = _one(hd[0], v)
		_turban(wound, hd[1], hd[2], hd[3], v, hi)
	else:
		match str(hd):
			"cap":      # a round one, of whatever was left over
				_egg("robe.mud3" if kind != "bnguest" else "robe.mad", Vector3(0, 0.180, -0.012), Vector3(0.093, 0.098, 0.110), -0.05, PI * 0.5, hi)
				_ring("robe.mud3" if kind != "bnguest" else "robe.mad", 0.184, 0.092, 0.106, 0.014, hi)
			"hair":      # and tied behind
				_egg("robe.hair", Vector3(0, 0.166, -0.022), Vector3(0.090, 0.112, 0.104), -0.25, PI * 0.5, hi)
				k.ball("robe.hair", Vector3(0, 0.150, -0.132), 0.036, 9 if hi else 5)
				_lit("robe.hair", 0.9)
			"fur":
				_ring("robe.fur", 0.186, 0.100, 0.112, 0.040, hi)
				_egg(wound, Vector3(0, 0.190, -0.012), Vector3(0.092, 0.115, 0.104), 0.0, PI * 0.5, hi)
			"pot":
				k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1, 1, 1.12)), Vector3(0, 0.168, -0.010)))
				k.lathe("robe.iron", PackedVector2Array([Vector2(0.100, 0.0), Vector2(0.106, 0.006), Vector2(0.100, 0.055), Vector2(0.070, 0.112), Vector2(0.018, 0.150), Vector2(0.007, 0.200), Vector2(0.0, 0.204)]), 20 if hi else 8)
				k.pop()
	# the face
	var hw := 0.076
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.122, 0.028)))
	Parts.face(k, skin, hw, 0.066, 16 if hi else 5, 24 if hi else 7)
	_lit(skin, 1.0)
	if hi:
		for s: float in [-1.0, 1.0]:
			_line(hw, func(t: float) -> Vector2: return Vector2(s * lerpf(0.16, 0.60, t), Parts.Face.lash(lerpf(0.16, 0.60, t)) + 0.015), 0.050)
			_line(hw, func(t: float) -> Vector2: return Vector2(s * lerpf(0.10, 0.70, t), Parts.Face.brow(lerpf(0.10, 0.70, t)) + 0.014), 0.034)
	match face:
		"cloth":
			_mouth(wound if not hd is String else ("robe.mud2" if kind == "bnnovice2" else wound), hw, hi)
		"iron":
			_mouth("robe.iron", hw, hi, -0.02)
			_scarf(wound, hi)
		"veil":
			_veil(str(d.get("veil", "robe.blk")), hw, hi)
			_scarf(wound, hi)
		"beard":
			_beard("robe.hair" if v % 3 != 2 else "robe.grey", hw, hi)
		"oni":
			_oni(hw, hi)
	k.pop()
	if face == "cloth":
		_scarf(wound if hd is Array else ("robe.mud2" if kind == "bnnovice2" else wound), hi)
	if "shroud" in (d["more"] as Array):      # a lady's: from the crown to the knees, and she inside it
		_shroud(str(d["veil"]), hi)
	if trim != "" and hi and hd is Array:      # an iron pin through it, gilt at the end
		k.tube("robe.iron", PackedVector3Array([Vector3(-0.05, 0.30, 0.13), Vector3(0.05, 0.27, 0.14)]), 0.004, 4)
		k.ball("robe.gilt", Vector3(0.056, 0.268, 0.141), 0.012, 7)


## two turns of the same stuff round the neck
func _scarf(key: String, hi: bool) -> void:
	_ring(key, -0.030, 0.092, 0.092, 0.030, hi, 0.012)
	_ring(key, 0.012, 0.080, 0.086, 0.026, hi, -0.010)


## over the mouth and the nose, and back under the ears
func _mouth(key: String, hw: float, hi: bool, top := -0.10) -> void:
	var ny := 8 if hi else 4
	var nx := 14 if hi else 6
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in ny + 1:
		var y := lerpf(-1.45, top, float(j) / ny)
		var row := PackedVector3Array()
		for i in nx + 1:
			var u := 2.0 * i / nx - 1.0
			var x := u * 1.16
			var fz := maxf(Parts.face_z(x * 0.78, maxf(y, -0.95)), 0.0)
			var z := lerpf(0.012 + 0.060 * fz, 0.060 - 0.030 * u * u, smoothstep(-0.55, -1.2, y)) - 0.095 * smoothstep(0.72, 1.0, absf(u))
			row.append(Vector3(x * hw, y * hw + 0.012 * smoothstep(0.6, 1.0, absf(u)), z))
			lit.append(0.75 + 0.25 * smoothstep(0.0, 0.4, fz))
		rows.append(row)
	_sheet(key, rows, lit, false, 1.0)


## yak hair, over all of it, to the breast
func _veil(key: String, hw: float, hi: bool) -> void:
	var ny := 14 if hi else 5
	var nx := 12 if hi else 5
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in ny + 1:
		var y := lerpf(-2.45, 0.62, float(j) / ny)
		var row := PackedVector3Array()
		for i in nx + 1:
			var x := lerpf(-1.12, 1.12, float(i) / nx)
			var fz := maxf(Parts.face_z(x * 0.78, maxf(y, -0.95)), 0.0)
			var hang := smoothstep(-0.10, -0.85, y)
			var fall := maxf(0.0, -0.10 - y) * hw
			var wave := sin(x * 6.1 + 0.7) * smoothstep(-0.5, -2.0, y)
			var z := lerpf(0.012 + 0.056 * fz + 0.018 * (1.0 - x * x), 0.093 - 0.030 * x * x + 0.006 * wave, hang) + tan(tilt) * fall * 0.80 - 0.060 * smoothstep(0.85, 1.12, absf(x)) * (1.0 - 0.5 * hang)
			row.append(Vector3(x * hw * (1.0 + 0.10 * hang), (y - 0.16 * hang * (1.0 - x * x)) * hw, z))
			lit.append((0.80 + 0.20 * smoothstep(0.0, 0.5, fz)) * (1.0 - 0.30 * smoothstep(-0.5, -1.4, y) * maxf(0.0, -wave)))
		rows.append(row)
	_sheet(key, rows, lit, false, 1.0)


func _beard(key: String, hw: float, hi: bool) -> void:
	var ny := 6 if hi else 3
	var nx := 8 if hi else 4
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in ny + 1:
		var t := float(j) / ny
		var y := lerpf(-1.62, -0.46, t)
		var w := lerpf(0.22, 0.80, pow(t, 0.7))
		var row := PackedVector3Array()
		for i in nx + 1:
			var u := 2.0 * i / nx - 1.0
			var x := u * w
			var z := 0.012 + 0.066 * maxf(Parts.face_z(x, maxf(y, -0.92)), 0.0) + 0.014 * (1.0 - u * u) + 0.022 * smoothstep(-0.8, -1.5, y)
			row.append(Vector3(x * hw, (y - 0.10 * u * u * t) * hw, z))
			lit.append(0.8 + 0.2 * (1.0 - u * u))
		rows.append(row)
	_sheet(key, rows, lit, false, 1.0)


## black, larger than a face, and mended with gold where it was once broken; two horns, and teeth
func _oni(hw: float, hi: bool) -> void:
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1.38, 1.32, 1.36)), Vector3(0, 0.004, 0.010)))
	Parts.face(k, "robe.lac", hw, 0.074, 18 if hi else 6, 26 if hi else 8)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.tube("robe.lac", PackedVector3Array([Vector3(s * 0.052, 0.090, 0.085), Vector3(s * 0.074, 0.130, 0.108), Vector3(s * 0.078, 0.178, 0.104)]), [0.018, 0.013, 0.003], 8 if hi else 4)
		k.tube("robe.gilt", PackedVector3Array([Vector3(s * 0.026, -0.066, 0.102), Vector3(s * 0.030, -0.040, 0.112)]), [0.007, 0.002], 5 if hi else 3)
	k.tube("robe.gilt", PackedVector3Array([Vector3(0.066, 0.092, 0.070), Vector3(0.040, 0.046, 0.108), Vector3(0.052, 0.004, 0.104), Vector3(0.030, -0.040, 0.112), Vector3(0.044, -0.096, 0.086)]), 0.0032, 4 if hi else 3)
	_lit("robe.lac", 1.0)


func _shroud(key: String, hi: bool) -> void:
	var n := 24 if hi else 8
	var m := 12 if hi else 5
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in m + 1:
		var t := float(j) / m
		var y := lerpf(0.285, -0.62, t)
		var r := lerpf(0.010, 0.112, sqrt(minf(t / 0.16, 1.0))) + 0.165 * smoothstep(0.30, 0.62, t)
		var row := PackedVector3Array()
		for i in n + 1:      # open before, a hand's breadth
			var a := lerpf(deg_to_rad(112.0), deg_to_rad(428.0), float(i) / n)
			var f := 0.022 * smoothstep(0.35, 1.0, t) * sin(a * 9.0)
			row.append(Vector3(cos(a) * (r + f), y, sin(a) * (r * 0.92 + f) - 0.006))
			lit.append(0.75 + 0.25 * sin(a * 9.0) * smoothstep(0.35, 1.0, t) if t > 0.3 else 0.95)
		rows.append(row)
	_sheet(key, rows, lit, false, -1.0)


# ------------------------------------------------------------------ whoever is asleep
## one under a black blanket, his head in the crook of his arm: feet at the origin, head toward +z, on y 0
static func sleeper(v: int, hi: bool) -> Kit:
	var q := Kit.new()
	var n := 14 if hi else 7
	var m := 22 if hi else 9
	var rows: Array = []
	for j in m + 1:
		var t := float(j) / m
		var z := lerpf(-0.06, 1.42, t)
		var h: float = lerpf(0.16, 0.205, smoothstep(0.0, 0.10, t)) - 0.075 * exp(-pow((t - 0.27) / 0.12, 2.0)) + 0.070 * exp(-pow((t - 0.52) / 0.12, 2.0)) + 0.075 * exp(-pow((t - 0.86) / 0.13, 2.0))
		h *= smoothstep(-0.02, 0.05, t) * (1.0 - 0.55 * smoothstep(0.93, 1.0, t))
		var w := 0.27 + 0.05 * exp(-pow((t - 0.82) / 0.2, 2.0)) + 0.012 * sin(z * 17.0 + v)
		var bend := 0.075 * sin(PI * clampf(t * 1.15, 0.0, 1.0)) * (1.0 if v % 2 == 0 else -1.0)
		var row := PackedVector3Array()
		for i in n + 1:
			var u := 2.0 * i / n - 1.0
			var a := absf(u)
			row.append(Vector3(bend + u * w, maxf(0.006, h * pow(maxf(0.0, 1.0 - pow(a, 2.6)), 0.62) + (0.010 * sin(z * 21.0 + u * 6.0 + v) if hi else 0.0) * (1.0 - a)), z))
		rows.append(row)
	q.sheet(["robe.blk", "robe.mud3", "robe.mud2"][v % 3], rows, false, -1.0)
	var hx := 0.03 * (1.0 if v % 2 == 0 else -1.0)
	q.push(Transform3D(Basis.IDENTITY.scaled(Vector3(0.92, 0.92, 1.15)), Vector3(hx, 0.115, 1.545)))
	q.ball(["robe.hair", "robe.mud3", "robe.blk"][v % 3], Vector3.ZERO, 0.108, 14 if hi else 7)
	q.pop()
	q.push(Transform3D(Basis(Vector3.UP, 0.1), Vector3(hx, 0.045, 1.56)))
	q.bx("robe.raw2", -0.17, -0.045, -0.12, 0.17, 0.045, 0.12, 0.030 if hi else 0.0)
	q.pop()
	return q
