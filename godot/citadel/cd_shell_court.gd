extends RefCounted
## THE BACKS OF THE COURT'S HOUSES (2026-12-24): white, low, with the clerks' lattices toward the garden and the guards' toward the street, and in the middle of
## each side the iwan's own front. The one on the garden is the night: blue under a dark blue dome with silver in it. The one on the street is the day.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Parts := preload("res://citadel/cd_parts.gd")

const WARM := Color(1.0, 0.78, 0.50)
const G := -1.45
const HOUSE := {"lean": 0.045, "foot": [["poly", 0.9, 0.09]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 0.85, "disc": 2.6}, "cap": "cu.bk", "crest": ""}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	for e: float in [-1.0, 1.0]:
		_house(z, e)
		_iwan(z, e)


static func _house(z: Node3D, e: float) -> void:
	var k: Cd = z.k
	var a := minf(e * 58.6, e * 69.1)
	var b := maxf(e * 58.6, e * 69.1)
	var inn := 1 if e < 0.0 else 3
	var out := 3 if e < 0.0 else 1
	var st: Dictionary = HOUSE.duplicate(true)
	if e > 0.0:
		st["body"] = "ad.oc"
	Shell.block(z, Cd.rect2(a, 14.4, b, 52.3), G, 6.1, st, {}, {"skip": [inn, 2], "brow": ["cr", "sf", "go", "gr", "tq", "bl", "vi"] if e < 0.0 else ["wh"], "solid": true, "gold": ""})
	var ops: Array = []
	for w: float in [-2.6, 1.6, 5.8, 10.0]:
		if e < 0.0 and w < 2.0:      # (the Keeper's own two windows are there)
			continue
		ops.append(Shell.window(w * (1.0 if e < 0.0 else -1.0), 3.0, 1.0, 1.6, {"brow": "wh"}))
	Shell.block(z, Cd.rect2(a, 67.7, b, 95.6), G, 6.1, st, {out: ops}, {"skip": [inn, 0], "brow": ["tq", "bl"], "solid": true, "gold": "gilt"})
	# steps up from one roof to the other, lines to dry petitions on
	for q: Array in [[24.0, 38.0], [70.6, 82.0]]:
		for x: float in [61.4, 63.6, 65.8]:
			k.tube("mu.oc", PackedVector3Array([Vector3(e * x, 7.2, q[0]), Vector3(e * x, 7.05, (float(q[0]) + float(q[1])) * 0.5), Vector3(e * x, 7.2, q[1])]), 0.012, 4)
			for s: float in [q[0], q[1]]:
				k.tube("beam", PackedVector3Array([Vector3(e * x, 5.4, s), Vector3(e * x, 7.3, s)]), 0.045, 6)


static func _iwan(z: Node3D, e: float) -> void:
	var k: Cd = z.k
	var night := e < 0.0
	var metal := "silv" if night else "gilt"
	var a := minf(e * 58.9, e * 69.2)
	var b := maxf(e * 58.9, e * 69.2)
	var out := 3 if night else 1
	var st := {"lean": 0.0, "foot": [["cu.bk", 0.5, 0.06]], "body": "tl.nv" if night else "ad.oc", "frieze": {}, "cap": "cu.bk", "crest": ""}
	Shell.block(z, Cd.rect2(a, 52.2, b, 67.8), G, 9.2, st, {}, {"skip": [out, 1 if night else 3], "behind": false, "gold": "", "solid": false})
	# its front: a slab of tile, taller than the house, with the way through in it
	var x := e * 69.75
	var L := k.on_wall(v2(x, 51.6), v2(x, 68.4), v2(e * 120.0, 60.0), G)
	var m := L * 0.5
	var T := 12.6
	var hues: Array = ["gz.wh", "tl.bl", "gz.tq", "tl.nv"] if night else ["gz.cr", "tl.or", "gz.go", "tl.sf"]
	var o: Array = [[0.10, -0.06, metal]]
	for j in 4:
		o.append([0.36, 0.13, hues[j]])
	o.append([0.08, -0.05, metal])
	var op := {"s": m, "w": 5.0, "h": 7.0, "head": "persian", "n": 16, "orders": o, "deep": 0.78, "rev": "mbro", "sill": "cu.bk", "door": true}
	k.opening(op)
	k.skin("cu.bk", 0.0, L, 0.0, 0.6, [Cd.hole(op)], 0.04)
	k.skin("tl.nv" if night else "tl.sf", 0.0, L, 0.6, 9.9, [Cd.hole(op)])
	k.frieze("ink.b" if night else "ink.r", ["midway" if night else "sunny"], 0.0, L, 9.9, 1.15, 0.014, {"gold": metal})
	k.skin("haft" if night else "kash", 0.0, L, 11.05, T)
	for s: float in [-1.0, 1.0]:      # the moon as it waxes, the sun as it goes
		var c := Vector3(m + s * 5.9, 7.4, 0.02)
		k.lathe_z("gz.nv" if night else "gz.cr", c, 1.15, 0.05, 36)
		if night:
			k.lathe_z("silv", c + Vector3(0, 0, 0.02), 0.92, 0.05, 36)
			k.lathe_z("gz.nv", c + Vector3(0.34 * s, 0.10, 0.045), 0.80, 0.05, 36)
		else:
			k.put(k.wheel_part("gilt", 16, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.98), c + Vector3(0, 0, 0.05)))
		for y: float in [2.0, 4.4]:
			k.put(k.wheel_part(metal, 8, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.55), Vector3(m + s * 6.2, y, 0.02)))
	for s: float in [-1.0, 1.0]:      # two reeds of glaze at the corners
		k.push(Transform3D(Basis.IDENTITY, Vector3(m + s * (m - 0.1), 0, 0.05)))
		k.lathe("maml", PackedVector2Array([v2(0.44, 0.0), v2(0.44, 0.6), v2(0.34, 0.7), v2(0.33, T + 0.3)]), 20)
		k.lathe(metal, PackedVector2Array([v2(0.34, T + 0.2), v2(0.48, T + 0.42), v2(0.48, T + 0.62), v2(0.36, T + 0.72)]), 20)
		k.dome([hues[1], hues[0]], Vector3(0, T + 0.7, 0), Cd.dome_prof("onion", 0.52, 1.2, 12), 16, {"per": 2})
		k.pop()
	k.bx("cu.bk", 0.0, T, -1.1, L, T + 0.2, 0.2, 0.02)
	k.crest("gz.wh" if night else "gilt", PackedVector2Array([v2(0.6, -0.1), v2(L - 0.6, -0.1)]), T + 0.2, 0.66, 0.8, {"kind": "step" if night else "leaf", "t": 0.2})
	k.bx("pt.wh", 0.0, 10.4, -1.0, L, T, -0.02, 0.0, "s")
	for s: float in [-1.0, 1.0]:
		k.quad("pt.wh", Vector3(m + s * m, 0, -0.75), Vector3(m + s * m, 0, 0), Vector3(m + s * m, T, 0), Vector3(m + s * m, T, -0.75), Vector3(s, 0, 0))
		k.sol_box(minf(m + s * 2.5, m + s * m), 0.0, -0.75, maxf(m + s * 2.5, m + s * m), T, 0.0)
	k.pop()
	Shell.cupola(z, v2(e * 64.0, 60.0), 8.7, {"r": 4.9, "drum": 2.4, "n": 16, "dkey": "tl.bl" if night else "tl.or", "gold": metal, "eave": "cu.cm", "win": [0.7, 1.1, 0.5], "glass": ["gl.frost" if night else "gl.warm"], "jamb": "gz.wh",
		"dome": ["persian", 5.0, 6.0], "rows": 20, "keys": ["gz.nv", "gz.bl"] if night else ["gz.sf", "gz.go"], "gores": 24, "lobe": 0.07, "rib": metal, "rw": 0.06, "every": 3, "fin": 1.9, "solid": false})
	for s: float in [-1.0, 1.0]:
		z.omni(Vector3(e * 71.0, 3.0, 60.0 + s * 4.6), Color(0.66, 0.80, 1.0) if night else WARM, 2.0, 9.0, {"role": "eve", "by": 0.0, "nogi": true})
