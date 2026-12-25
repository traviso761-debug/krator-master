extends RefCounted
## Item models drawn in GDScript, for items that have no model file (no `glb` in their record): the inventory's thumbnail
## (item_thumbs.gd draws one of these as it draws a glb) and the thing itself in the world. Each rests on the ground at
## min y = 0 with its origin at its footprint's middle (the props' frame), in metres, on the material library's maps.
##   const KItemModels := preload("res://krator/items/kitem_models.gd")
##   KItemModels.has(id) -> bool;  KItemModels.build(id) -> Node3D (null for an id it does not draw)
## white_belt   a History Monk novice's rank belt: plain white cotton, tied in its knot as worn, the two ends lying out
## bandage      rolled linen bandages: a roll on its side with its loose end run out, a second roll stood on end
## ration       a trail ration: dried food in a waxed-cloth parcel, tied crosswise with cord and knotted on top

## A host's own things (KItems.register) are drawn by the host: KItemModels.register(id, func() -> Node3D: ...)

const IDS := ["white_belt", "bandage", "ration"]
static var _own := {}                        # item id -> Callable() -> Node3D


static func register(id: String, draws: Callable) -> void:
	_own[id] = draws


static func has(id: String) -> bool:
	return id in IDS or _own.has(id)


static func build(id: String) -> Node3D:
	if _own.has(id):
		return (_own[id] as Callable).call()
	match id:
		"white_belt":
			return _belt()
		"bandage":
			return _bandage()
		"ration":
			return _ration()
	return null


static func _mat(key: String) -> Material:
	match key:
		"belt":
			return KProcMesh.lib_mat("cloth.cotton.coarse", 0.25, "f6f3ec", 0.0, 1.0, 0.7)
		"linen":
			return KProcMesh.lib_mat("cloth.cotton.muslin", 0.2, "f1ece0", 0.0, 1.0, 0.6)
		"wax":
			return KProcMesh.lib_mat("cloth.canvas.oiled", 0.3, "f2e4c4", 0.0, 1.0, 0.6)
		"cord":
			return KProcMesh.lib_mat("cloth.weave.burlap", 0.08, "8a6a44", 0.0, 1.0, 0.5)
	return KProcMesh.lib_mat("cloth.plain", 0.3)


static func _wrap(nm: String, m: KProcMesh) -> Node3D:
	var root := Node3D.new()
	root.name = nm
	var mi := m.finish("Body", func(k: String) -> Material: return _mat(k))
	# on the ground (min y = 0), the origin at the footprint's middle
	var bb := mi.mesh.get_aabb()
	mi.position = Vector3(-bb.get_center().x, -bb.position.y, -bb.get_center().z)
	root.add_child(mi)
	return root


## the belt tied as worn, laid on the ground: a loop of band on its edge, the knot at its front, the two ends lying out
static func _belt() -> Node3D:
	var m := KProcMesh.new()
	var hw := 0.021           # half its width (4.2 cm)
	var ht := 0.0028          # half its thickness (folded cotton)
	var pts: Array = []
	var ups: Array = []
	for i in 40:
		var a := TAU * float(i) / 40.0
		# a little flattened where the knot pulls it, and not quite level (cloth)
		var rz := 0.115 - 0.012 * maxf(0.0, cos(a)) * 1.0
		pts.append(Vector3(sin(a) * 0.15, hw + 0.002 * sin(3.0 * a), cos(a) * rz))
		ups.append(Vector3.UP)
	m.band("belt", pts, ups, hw, ht, 12, true)
	# the knot: a wrap of band round the loop's front, squarer than round
	var kc := Vector3(0.0, hw, 0.104)
	var kp: Array = []
	var ku: Array = []
	for i in 14:
		var a := TAU * float(i) / 14.0
		kp.append(kc + Vector3(0.0, sin(a) * 0.026, cos(a) * 0.012))
		ku.append(Vector3.RIGHT)
	m.band("belt", kp, ku, 0.024, 0.004, 10, true)
	# the two ends: from under the knot, down to the ground and out, each lying flat, cut square
	for s: float in [-1.0, 1.0]:
		var e: Array = [
			Vector3(0.012 * s, hw + 0.004, 0.112), Vector3(0.03 * s, 0.028, 0.14), Vector3(0.05 * s, 0.012, 0.19),
			Vector3(0.068 * s, 0.0045, 0.25), Vector3(0.082 * s, 0.003, 0.31), Vector3(0.09 * s, 0.003, 0.345),
			Vector3(0.0905 * s, 0.003, 0.3465),
		]
		var eu: Array = []
		for i in e.size():
			# the end turns from on edge (at the knot) to lying flat
			var tw := clampf(float(i) / 3.0, 0.0, 1.0)
			eu.append(Vector3.UP.lerp(Vector3(1.0, 0.0, -0.25 * s).normalized(), tw))
		var ew: Array = [hw, hw, hw, hw, hw, hw, 0.0]
		var et: Array = [ht, ht, ht, ht, ht, ht, 0.0]
		m.band("belt", e, eu, ew, et, 12)
	return _wrap("WhiteBelt", m)


## two rolls of linen bandage: one on its side, its loose end run out over the ground; one stood on end behind it
static func _bandage() -> Node3D:
	var m := KProcMesh.new()
	var ro := 0.034
	var w := 0.07
	# a roll on its side (its axis along x), and the layers' edge on its faces: a few steps of radius
	var lie := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.03, ro, 0.0))
	m.ring("linen", 0.007, ro, -w * 0.5, w * 0.5, 32, lie)
	for k in 3:
		var r := 0.013 + 0.007 * float(k)
		m.ring("linen", r, r + 0.0012, w * 0.5, w * 0.5 + 0.0008, 32, lie)
		m.ring("linen", r, r + 0.0012, -w * 0.5 - 0.0008, -w * 0.5, 32, lie)
	# the loose end: off the roll's front, over its lip and out along the ground, a little rucked, cut square
	var tp: Array = []
	var tu: Array = []
	var tw: Array = []
	var tt: Array = []
	for i in 7:
		var a := -PI * 0.5 + (PI * 0.5 + 1.25) * float(i) / 6.0   # round the roll's front, from its top to near the ground
		tp.append(Vector3(-0.03, ro - sin(a) * (ro + 0.0016), cos(a) * (ro + 0.0016)))
	for i in range(1, 9):
		var z := 0.02 + 0.03 * float(i)
		tp.append(Vector3(-0.03 + 0.004 * sin(float(i) * 1.3), 0.0016 + 0.004 * maxf(0.0, sin(float(i) * 1.9)), z))
	tp.append((tp[tp.size() - 1] as Vector3) + Vector3(0.0, 0.0, 0.0015))
	for i in tp.size():
		tu.append(Vector3.RIGHT)
		tw.append(w * 0.48 if i < tp.size() - 1 else 0.0)
		tt.append(0.0012 if i < tp.size() - 1 else 0.0)
	m.band("linen", tp, tu, tw, tt, 12)
	# the second roll, stood on end behind
	var up := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.075, 0.0, -0.06))
	var w2 := 0.06
	var r2 := 0.029
	m.ring("linen", 0.006, r2, 0.0, w2, 32, up)
	for k in 3:
		var r := 0.011 + 0.006 * float(k)
		m.ring("linen", r, r + 0.001, w2, w2 + 0.0008, 32, up)
	return _wrap("Bandages", m)


## dried food in a waxed-cloth parcel, tied crosswise with cord and knotted on top
static func _ration() -> Node3D:
	var m := KProcMesh.new()
	var cr := 0.0028          # the cord's radius
	var lift := cr            # the cord passes under the parcel: everything stands this much up
	# the parcel: a pillow on a squarish section, longer along x
	var prof := [
		Vector2(0.0, 0.0), Vector2(0.055, 0.0015), Vector2(0.072, 0.012), Vector2(0.077, 0.028), Vector2(0.071, 0.044),
		Vector2(0.052, 0.054), Vector2(0.0, 0.056),
	]
	var ex := 1.42
	var sn := 5.0
	m.lathe("wax", prof, 32, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, lift, 0.0)), ex, 1.0, sn, false)
	# the folded ends of the wrap: a tuck across each end
	for s: float in [-1.0, 1.0]:
		m.band("wax", [Vector3(0.106 * s, lift + 0.012, -0.05), Vector3(0.109 * s, lift + 0.03, 0.0), Vector3(0.106 * s, lift + 0.012, 0.05)],
			[Vector3.UP], 0.008, 0.0015, 8)
	# the cords: one round the girth (the yz plane), one round the length (the xy plane), over the profile
	for plane in 2:
		var pts: Array = []
		var sc := 1.0 if plane == 0 else ex
		for i in prof.size():
			var p: Vector2 = prof[i]
			pts.append(_cord_pt(p, sc, 1.0, plane, cr, lift))
		for i in range(prof.size() - 2, 0, -1):
			var p: Vector2 = prof[i]
			pts.append(_cord_pt(p, sc, -1.0, plane, cr, lift))
		var rad: Array = []
		for i in pts.size():
			rad.append(cr)
		pts.append(pts[0])
		rad.append(cr)
		m.sweep("cord", pts, rad, 8)
	# the knot on top and its two short ends
	var top := Vector3(0.0, lift + 0.056 + cr, 0.0)
	m.sphere("cord", 0.007, top + Vector3(0.0, 0.002, 0.0), 10, Vector3(1.0, 0.7, 1.0))
	m.sweep("cord", [top + Vector3(0.004, 0.003, 0.0), top + Vector3(0.02, 0.004, 0.012), top + Vector3(0.036, 0.001, 0.03)], [cr, cr, cr * 0.8], 8)
	m.sweep("cord", [top + Vector3(-0.004, 0.003, 0.0), top + Vector3(-0.016, 0.005, -0.015), top + Vector3(-0.024, 0.001, -0.036)], [cr, cr, cr * 0.8], 8)
	return _wrap("Ration", m)


## a point of a cord lying round the parcel: on the profile's side `side` (+1, -1), pushed out by the cord's radius
static func _cord_pt(p: Vector2, sc: float, side: float, plane: int, cr: float, lift: float) -> Vector3:
	var r := p.x * sc + cr * 0.9
	var y := p.y + lift + (cr if p.y > 0.03 else -cr) * (1.0 if p.x < 0.06 else 0.4)
	return Vector3(0.0, y, side * r) if plane == 0 else Vector3(side * r, y, 0.0)
