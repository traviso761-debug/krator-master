extends SceneTree
## Does a room's sun-blocker stick out through the roof over it?  … -s res://citadel/tools/shades.gd [-- <zone> …]
## Every room is kept dark by a sheet nobody sees (cd_rooms.gd shade_top, _shade): it only casts a shadow. Where it lies higher than the roof one sees from
## without, that roof lies in the shadow of nothing, and the shadow goes when one walks away from it (the far cascades do not notice so little).
## (So citadel.gd hides these sheets while one stands outdoors, switch cd_shade; what this lists still matters where a zone of rooms has an open court of its own.)
## The shells and each indoor zone are built without being drawn; both are laid on one grid seen from above and the higher one is noted.
const Plan := preload("res://citadel/cd_plan.gd")
const Zone := preload("res://citadel/cd_zone.gd")
const CELL := 0.5
var done := false


func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	var ids := OS.get_cmdline_user_args()
	if ids.is_empty():
		for id: String in Plan.ZONES:
			if not bool((Plan.ZONES[id] as Dictionary).get("out", false)) and ResourceLoader.exists("res://citadel/cd_z_%s.gd" % id):
				ids.append(id)
	var roof := {}
	for id: String in ["shells", "walls", "court", "talar", "chasm"]:
		var s := _built(id)
		_lay(s.get("k"), _frame(id), roof, "")
		s.free()
	var faults := 0
	for id: String in ids:
		var z := _built(id)
		var top := {}
		_lay(z.get("sh"), _frame(id), top, "shade")
		z.free()
		var bad := {}
		for c: Vector2i in top:
			var over: float = float(top[c]) - float(roof.get(c, -INF))
			if over > 0.02 and over < 1e6:
				bad[c] = over
		# (what hangs together is one fault)
		while not bad.is_empty():
			var c0: Vector2i = bad.keys()[0]
			var q: Array = [c0]
			var most := 0.0
			var least := INF
			var a := c0
			var b := c0
			var n := 0
			bad.erase(c0)
			var rest: Dictionary = {}
			rest[c0] = top[c0]
			while not q.is_empty():
				var c: Vector2i = q.pop_back()
				n += 1
				var o: float = float(top[c]) - float(roof[c])
				most = maxf(most, o)
				least = minf(least, float(roof[c]))
				a = Vector2i(mini(a.x, c.x), mini(a.y, c.y))
				b = Vector2i(maxi(b.x, c.x), maxi(b.y, c.y))
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if bad.has(c + d):
						bad.erase(c + d)
						q.append(c + d)
			if n >= 3:
				faults += 1
				print("%-8s X %7.1f .. %7.1f  Z %7.1f .. %7.1f  %6.1f m2 open, by %.2f m at most (roof at %.2f)" % [id, a.x * CELL, (b.x + 1) * CELL, a.y * CELL, (b.y + 1) * CELL, n * CELL * CELL, most, least])
	print("sun-blockers out in the open: ", faults)
	quit(0)
	return true


func _frame(id: String) -> Transform3D:
	return Plan.frame(id) if Plan.ZONES.has(id) else Transform3D.IDENTITY


func _built(id: String) -> Node3D:
	var mats: RefCounted = load("res://citadel/cd_mats.gd").new()
	var z: Node3D = Zone.new()
	z.call("setup", id, _frame(id), mats, null, 1)
	root.add_child(z)
	(load("res://citadel/cd_z_%s.gd" % id) as Script).call("build", z)
	return z


## the highest thing over each cell of the ground (its middle), of one stuff or of all; what is made as a part and put somewhere counts too, if it is big enough to be a roof
func _lay(k: Object, fr: Transform3D, into: Dictionary, only: String) -> void:
	_lay_one(k, fr, into, only)
	if only != "":
		return
	for nm: String in (k.get("puts") as Dictionary):
		var p: Object = (k.get("parts") as Dictionary).get(nm)
		if p == null:
			continue
		var bb := AABB()
		var one := true
		for key: String in (p.get("bufs") as Dictionary):
			for q: Vector3 in ((p.get("bufs") as Dictionary)[key] as Object).get("v"):
				bb = AABB(q, Vector3.ZERO) if one else bb.expand(q)
				one = false
		if minf(bb.size.x, bb.size.z) < 1.4:
			continue
		for xf: Transform3D in (k.get("puts") as Dictionary)[nm]:
			_lay_one(p, fr * xf, into, only)


func _lay_one(k: Object, fr: Transform3D, into: Dictionary, only: String) -> void:
	for key: String in (k.get("bufs") as Dictionary):
		if (only != "" and key != only) or (only == "" and key == "shade"):
			continue
		var bf: Object = (k.get("bufs") as Dictionary)[key]
		var v: PackedVector3Array = fr * (bf.get("v") as PackedVector3Array)
		var i: PackedInt32Array = bf.get("i")
		for t in range(0, i.size(), 3):
			var A := v[i[t]]
			var B := v[i[t + 1]]
			var C := v[i[t + 2]]
			var a := Vector2(A.x, A.z)
			var b := Vector2(B.x, B.z)
			var c := Vector2(C.x, C.z)
			var den := (b - a).cross(c - a)
			if absf(den) < 1e-5:
				continue
			for x in range(floori(minf(a.x, minf(b.x, c.x)) / CELL), floori(maxf(a.x, maxf(b.x, c.x)) / CELL) + 1):
				for y in range(floori(minf(a.y, minf(b.y, c.y)) / CELL), floori(maxf(a.y, maxf(b.y, c.y)) / CELL) + 1):
					var p := Vector2((x + 0.5) * CELL, (y + 0.5) * CELL)
					var u := (p - a).cross(c - a) / den
					var w := (b - a).cross(p - a) / den
					if u < 0.0 or w < 0.0 or u + w > 1.0:
						continue
					var h := A.y + u * (B.y - A.y) + w * (C.y - A.y)
					var cell := Vector2i(x, y)
					if h > float(into.get(cell, -INF)):
						into[cell] = h
