extends SceneTree
const Land := preload("res://longsong/ls_land.gd")
func _init() -> void:
	Land.load_data()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--x="):
			var xs: Array = []
			for q in a.substr(4).split(","): xs.append(float(q))
			var line := "    z\\x "
			for x in xs: line += "%7.0f" % x
			print(line)
			for zz in OS.get_cmdline_user_args():
				if zz.begins_with("--z="):
					var s := zz.substr(4).split(":")
					var z := float(s[0])
					while z <= float(s[1]) + 0.01:
						line = "%7.0f " % z
						for x in xs: line += "%7.1f" % Land.ground(x, z)
						print(line)
						z += float(s[2])
	quit()
