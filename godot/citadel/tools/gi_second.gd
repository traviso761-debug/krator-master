extends SceneTree
## Into whose rooms does a zone's box of bounced light reach?  … -s res://citadel/tools/gi_second.gd
## The engine lights a mesh with two VoxelGI boxes, the first two it was found in, each by how deep in it the place lies. A room's own is told it first, and then one more of its
## zone's (citadel.gd `_own_light_first`); a zone with one box takes whatever comes as the second. This goes along the walls of every room of the plan and says how much of the light
## there would come out of a stranger's box. Where that is more than a few parts in a hundred and the two zones are ever drawn together, the zone wants a second box of its own there.
const Plan := preload("res://citadel/cd_plan.gd")
const Zone := preload("res://citadel/cd_zone.gd")
var done := false


func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	var boxes: Array = []      # [zone, j, inverse, half]
	for id: String in Plan.ZONES:
		if not ResourceLoader.exists("res://citadel/cd_z_%s.gd" % id):
			continue
		var mats: RefCounted = load("res://citadel/cd_mats.gd").new()
		var z: Node3D = Zone.new()
		z.call("setup", id, Plan.frame(id), mats, null, 1)
		root.add_child(z)
		(load("res://citadel/cd_z_%s.gd" % id) as Script).call("build", z)
		if not (z.get("gi_spec") as Dictionary).is_empty():
			z.call("_meet")
			var j := 0
			for g: Dictionary in [z.get("gi_spec")] + (z.get("gi_more") as Array):
				var t := Plan.frame(id) * Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"])
				boxes.append([id, j, t.affine_inverse(), (g["s"] as Vector3) * 0.5])
				j += 1
		z.free()
	var rows: Array = []
	for r: Dictionary in Plan.rooms():
		if bool(r.get("open", false)) or str(r["zone"]) == "":
			continue
		var poly: PackedVector2Array = r["poly"]
		var c := Vector2.ZERO
		for p in poly:
			c += p / poly.size()
		var pts: Array = []
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var n := maxi(1, roundi(a.distance_to(b) / 1.0))
			for q in n:
				var p := a.lerp(b, (q + 0.5) / n)
				p += (c - p).normalized() * 0.05
				for h: float in [0.1, 0.35, 0.65, 0.95]:
					pts.append(Vector3(p.x, float(r["y"]) + float(r["h"]) * h, p.y))
		var by := {}
		for p: Vector3 in pts:
			var own := 0.0
			var w := {}
			for x: Array in boxes:
				var l := (x[2] as Transform3D) * p
				var h: Vector3 = x[3]
				var m := 1.0 - maxf(absf(l.x) / h.x, maxf(absf(l.y) / h.y, absf(l.z) / h.z))
				if m <= 0.0:
					continue
				if x[0] == r["zone"]:
					own = maxf(own, m)
				w["%s.%d" % [x[0], x[1]]] = m
			for k: String in w:
				if k.get_slice(".", 0) != str(r["zone"]):
					var s := float(w[k]) / maxf(1e-6, float(w[k]) + own)
					if not by.has(k):
						by[k] = [0, 0.0]
					by[k][0] += 1
					by[k][1] += s
		for k: String in by:
			var share := float(by[k][1]) / pts.size()
			if share > 0.02:
				rows.append([share, "%-18s %-10s reaches %3d%% of it, would give %3d%% of its light" % [r["id"], k, roundi(100.0 * float(by[k][0]) / pts.size()), roundi(share * 100.0)]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for q: Array in rows:
		print(q[1])
	print("done ", boxes.size(), " boxes")
	return true
