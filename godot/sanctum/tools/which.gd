extends RefCounted
## WHICH HOUSE a tool of this folder is asked about: `--scene=res://black_ninth.tscn` (any other host on the Sanctum's machinery), or the Sanctum itself


static func scene() -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			return a.substr(8)
	return "res://sanctum.tscn"
