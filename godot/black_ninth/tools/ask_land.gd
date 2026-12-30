extends SceneTree
## how high the land is at some places (world axes, metres): -- x,z[,u] x,z[,u] ...   (u: under the overhang)
func _init() -> void:
	var Land: Script = load("res://black_ninth/bn_land.gd")
	for a: String in OS.get_cmdline_user_args():
		var q := a.split(",")
		var x := float(q[0])
		var z := float(q[1])
		print("LAND %8.2f %8.2f  %7.2f   road x %.2f y %.2f   brow %.2f %.2f" % [x, z, Land.call("ground", x, z, q.size() > 2), Land.call("stair_x", z), Land.call("stair_y", z), Land.call("brow_x", z), Land.call("brow_y", z)])
	quit(0)
