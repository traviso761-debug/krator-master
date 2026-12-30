extends "res://sanctum/tools/flood_map.gd"
## A WAY, SEEN FROM THE SIDE: goes along a line and prints the floor's height under it, the slope, and whether a body fits there and can get on from the place
## before; else what is in its way. Ask it when flood_map.gd shows a place that fits (o) and is not got to: it is a lip, nearly always.
##
##   python3 tools/harness.py lock --desc "the floor along a way" --lane auto --stall 60 -- godot --headless --audio-driver Dummy --path godot \
##       --script res://sanctum/tools/floor_line.gd -- [--scene=res://black_ninth.tscn] --zones=s7,s8 --no-gi <zone> x0 y0 z0  x1 z1 [step] [more sets]
##
## (x0, y0, z0) is where it begins, on or a little above the floor, and (x1, z1) where it goes, in the zone's own axes; `step` is 0.1 unless said.


func _physics_process(_d: float) -> bool:
	frames += 1
	if frames < 4:
		return false
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size() and a[i].begins_with("--"):
		i += 1
	while i + 5 < a.size():
		var v: Array = Array(a.slice(i + 1, i + 6)).map(func(s: String) -> float: return float(s))
		var zone := a[i]
		var step := 0.1
		i += 6
		if i < a.size() and a[i].is_valid_float():
			step = float(a[i])
			i += 1
		_walk(zone, Vector3(v[0], v[1], v[2]), Vector2(v[3], v[4]), step)
	quit()
	return true


func _walk(zone: String, from: Vector3, to: Vector2, step: float) -> void:
	var fr: Transform3D = (host.get("frames") as Dictionary)[zone]
	var f: RefCounted = Audit.new()
	f.call("setup", root.get_world_3d().direct_space_state, {"step": step})
	f.call("skip_moving", root)
	var d := to - Vector2(from.x, from.z)
	var n := maxi(1, ceili(d.length() / step))
	print("== %s, from (%.2f, %.2f) to (%.2f, %.2f)" % [zone, from.x, from.z, to.x, to.y])
	var y := (fr * from).y
	var was := {}
	for j in n + 1:
		var p := Vector2(from.x, from.z) + d * j / n
		var w := fr * Vector3(p.x, 0, p.y)
		var q: Dictionary = f.call("floor_at", w.x, w.z, y)
		if q.is_empty():
			print("   %6.2f %6.2f   no floor" % [p.x, p.y])
			was = {}
			continue
		var at := Vector3(w.x, q["y"], w.z)
		var on := "" if was.is_empty() else ("" if f.call("_goes", (was["p"] as Vector3).x, (was["p"] as Vector3).z, (was["p"] as Vector3).y, at.x, at.z, at.y) else "  NOT FROM THE PLACE BEFORE")
		var u: Dictionary = f.call("under", at + Vector3(0, 0.05, 0))
		var what := ""
		if not u.is_empty():
			what = "%s, %s round %s" % [str(u["body"]).get_file(), str((u["size"] as Vector3).snappedf(0.01)), str((fr.affine_inverse() * (u["at"] as Vector3)).snappedf(0.01))]
		var free := bool(f.call("fits", at))
		print("   %6.2f %6.2f   y %7.3f  up %.2f  on %s%s%s" % [p.x, p.y, at.y - fr.origin.y, q["n"], what, "" if free else "   DOES NOT FIT: " + " and ".join(_in_the_way(f, at, fr.affine_inverse())), on])
		was = {"p": at}
		y = at.y
