extends RefCounted
## THE BACKS OF THE COURT'S HOUSES (2026-12-24): white, low, with the clerks' lattices toward the garden and the guards' toward the street, and in the middle of
## each side the iwan's own front, a portal of brick and tile. The one on the garden is the night's: under its lapis dome there is silver. The one on the street is the day's.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Facade := preload("res://citadel/cd_facade.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Company := preload("res://citadel/cd_court_company.gd")
const Keeper := preload("res://citadel/cd_court_keeper.gd")

const WARM := Color(1.0, 0.78, 0.50)
const G := -1.45
const HOUSE := {"lean": 0.045, "foot": [["poly", 0.9, 0.09]], "body": "oc.w", "frieze": {"key": "pt.ma", "h": 0.85, "disc": 2.6}, "cap": "cu.bk", "crest": ""}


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
		st["body"] = "oc.w"
	var o := {"skip": [inn, 2], "brow": "wh", "solid": true, "gold": ""}
	if e > 0.0:      # (over the gate company's fire it is open)
		o["hole"] = Cd.ring(40, 1.45, v2(Company.RING.x, Company.RING.y + 60.0))
	Shell.block(z, Cd.rect2(a, 14.4, b, 52.3), G, 6.1, st, {}, o)
	if e > 0.0:
		Company.out(z, k, 5.5)
		for q: PackedVector2Array in Rooms.cut(Cd.rect2(a, 14.4, b, 52.3), [Cd.ring(12, 1.45, v2(Company.RING.x, Company.RING.y + 60.0))]):
			k.sol_floor(q, 5.5, 0.4)
	var ops: Array = []
	for w: float in [-2.6, 1.6, 5.8, 10.0]:
		if e < 0.0 and w < 2.0:      # (behind that the Keeper's round room lies, and has none)
			continue
		ops.append(Shell.window(w * (1.0 if e < 0.0 else -1.0), 3.0, 1.0, 1.6, {"brow": "wh"}))
	Shell.block(z, Cd.rect2(a, 67.7, b, 95.6), G, 6.1, st, {out: ops}, {"skip": [inn, 0], "brow": "wh", "solid": true, "gold": "gilt"}.merged({"hole": Cd.ring(40, 1.32, v2(Keeper.C.x, Keeper.C.y + 60.0))} if e < 0.0 else {}))
	if e < 0.0:
		Keeper.out(z, k, 5.5)
		for q: PackedVector2Array in Rooms.cut(Cd.rect2(a, 67.7, b, 95.6), [Cd.ring(12, 1.32, v2(Keeper.C.x, Keeper.C.y + 60.0))]):
			k.sol_floor(q, 5.5, 0.4)
	# steps up from one roof to the other, lines to dry petitions on
	for q: Array in [[24.0, 38.0], [70.6, 82.0]]:
		for x: float in [61.4, 63.6, 65.8]:
			if e < 0.0 and x == 63.6 and float(q[0]) > 60.0:      # (there the Keeper's room has its eye)
				continue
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
	var st := {"lean": 0.0, "foot": [["cu.bk", 0.5, 0.06]], "body": "bk.net", "frieze": {}, "cap": "cu.bk", "crest": ""}
	Shell.block(z, Cd.rect2(a, 52.2, b, 67.8), G, 9.2, st, {}, {"skip": [out, 1 if night else 3], "behind": false, "gold": "", "solid": false})
	# its front: a portal, taller than the house, with the way through in it
	var zc := 60.0 if night else 64.0      # (the street's stands across the end of the street, four metres off the court's axis)
	var hw := 8.4 if night else 8.0
	var L := k.on_wall(v2(e * 69.75, zc - hw), v2(e * 69.75, zc + hw), v2(e * 120.0, zc), G)
	k.push(Transform3D(Basis.IDENTITY, Vector3(L * 0.5, 0, 0)))
	Facade.portal(k, {"hw": L * 0.5, "h": 12.0, "aw": 5.0, "ah": 7.0, "t": 0.75, "side": 1.0, "rear": 8.0, "rev": "mbro", "span": "haft" if night else "kash", "ids": [["midway"], ["mingled"], ["shadow"]] if night else [["sunny"], ["forests"], ["rills"]]})
	k.pop()
	k.pop()
	Shell.cupola(z, v2(e * 64.0, 60.0), 8.7, {"r": 4.9, "drum": 2.4, "n": 16, "dkey": "haft", "gold": metal, "eave": "cu.cm", "win": [0.7, 1.1, 0.5], "glass": ["gl.frost" if night else "gl.warm"], "jamb": "gz.wh",
		"dome": ["persian", 5.0, 6.0], "rows": 20, "keys": ["gz.nv"] if night else ["gz.tq"], "gores": 24, "lobe": 0.07, "rib": metal, "rw": 0.06, "every": 3, "fin": 1.9, "solid": false})
	for s: float in [-1.0, 1.0]:
		z.omni(Vector3(e * 71.0, 3.0, zc + s * 4.6), Color(0.66, 0.80, 1.0) if night else WARM, 2.0, 9.0, {"role": "eve", "by": 0.0, "nogi": true})
