extends SceneTree
## floods from --from=x,y,z and says how far up it came inside a box --box=x0,y0,z0,x1,y1,z1 (world)
const Walk := preload("res://krator/walk_audit.gd")
var host: Node
var n := 0
func _initialize() -> void:
	host = (load("res://longsong.tscn") as PackedScene).instantiate()
	root.add_child(host)
func _arg(k: String, d := "") -> String:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--" + k + "="):
			return q.trim_prefix("--" + k + "=")
	return d
func _process(_dt: float) -> bool:
	n += 1
	if n < 12:
		for z: Node in (host.get("zones") as Dictionary).values():
			for d: Dictionary in (z.get("doors") as Array):
				d["force"] = true
		return false
	if n < 80:
		return false
	var w := Walk.new()
	w.setup((host as Node3D).get_world_3d().direct_space_state, {"step": 0.25})
	var f := _arg("from").split_floats(",")
	print("FLOOD ", w.flood([Vector3(f[0], f[1], f[2])]))
	var b := _arg("box").split_floats(",")
	var top := -999.0
	var at := Vector3.ZERO
	var by := {}
	for p in w.pos:
		if p.x > b[0] and p.x < b[3] and p.y > b[1] and p.y < b[4] and p.z > b[2] and p.z < b[5]:
			by[snappedf(p.y, 0.5)] = int(by.get(snappedf(p.y, 0.5), 0)) + 1
			if p.y > top:
				top = p.y
				at = p
	print("TOP ", at, " ", by)
	quit(0)
	return true
