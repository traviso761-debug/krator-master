extends SceneTree
## WHAT STANDS BETWEEN A SPOT AND THE SUN: for finding out how light gets in where none should.
##   godot --headless --path godot -s res://citadel/tools/between.gd -- <zone> <azimuth> <altitude> <x,y,z> [<x,y,z> ...]      (degrees; the spots in the zone's own axes)
## It draws the zone's kits without a picture and lists, from the spot toward the sun, every face on the way: how far, where, what stuff, from which kit (walls, parts, shade,
## still water's own room), and whether it stops the light: the sun's side of a face must be its front, and its stuff must be one that casts. (`shade` stops the sky's sun only:
## a lamp that stands for the sun behind a window, cd_zone.gd `glass_sun`, goes through it; for that there is `blind`.)
const Plan := preload("res://citadel/cd_plan.gd")
var done := false


func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	var a := OS.get_cmdline_user_args()
	var id: String = a[0]
	var mats: RefCounted = load("res://citadel/cd_mats.gd").new()
	var z: Node3D = (load("res://citadel/cd_zone.gd") as GDScript).new()
	z.call("setup", id, Plan.frame(id), mats, null, 1)
	root.add_child(z)
	(load("res://citadel/cd_z_%s.gd" % id) as GDScript).call("build", z)
	var az := deg_to_rad(float(a[1]))
	var al := deg_to_rad(float(a[2]))
	var to := z.transform.basis.inverse() * Vector3(sin(az) * cos(al), sin(al), -cos(az) * cos(al))
	var kits: Array = [["walls", z.get("k")], ["shade", z.get("sh")]]
	for m: Dictionary in z.get("more"):
		kits.append(["water's", m["kit"]])
	for j in range(3, a.size()):
		var q := a[j].split(",")
		var p := Vector3(float(q[0]), float(q[1]), float(q[2])) + to * 0.02
		print("from ", a[j], " toward ", to.snappedf(0.001))
		var hits: Array = []
		for kq: Array in kits:
			_look(kq[1], str(kq[0]), Transform3D.IDENTITY, p, to, mats, hits)
			var puts: Dictionary = kq[1].get("puts")
			for nm: String in puts:
				var part: Object = (kq[1].get("parts") as Dictionary).get(nm)
				if part != null:
					for t: Transform3D in puts[nm]:
						_look(part, "%s %s" % [kq[0], nm], t, p, to, mats, hits)
		hits.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		for h: Array in hits.slice(0, 40):
			print("   %6.2f m  %s  %-22s %s  %s" % [h[0], str((p + to * float(h[0])).snappedf(0.01)), h[1], h[2], h[3]])
	return true


func _look(k: Object, who: String, t: Transform3D, p: Vector3, to: Vector3, mats: Object, hits: Array) -> void:
	var inv := t.affine_inverse()
	var o := inv * p
	var d := inv.basis * to
	for key: String in (k.get("bufs") as Dictionary):
		var b: Object = (k.get("bufs") as Dictionary)[key]
		var v: PackedVector3Array = b.get("v")
		var i: PackedInt32Array = b.get("i")
		var casts := key == "shade" or key == "blind" or bool(mats.call("casts", key))
		for n in range(0, i.size(), 3):
			var A := v[i[n]]
			var B := v[i[n + 1]]
			var C := v[i[n + 2]]
			var h: Variant = Geometry3D.ray_intersects_triangle(o, d, A, B, C)
			if h == null:
				continue
			var front := (B - A).cross(C - A).dot(d) < 0.0      # (clockwise: its normal is turned to the sun)
			var what := "STOPS IT" if front and casts else ("its back" if casts else "casts nothing")
			if key == "shade":
				what = "stops the sky's sun, but no lamp"
			elif key == "blind":
				what = "STOPS IT"
			hits.append([((t * (h as Vector3)) - p).length(), key, who, what])
