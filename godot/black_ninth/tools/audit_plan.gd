extends SceneTree
## The plan's own check, headless:  godot --headless --path godot --script res://black_ninth/tools/audit_plan.gd [-- --dump=<file.json>]
## No two rooms in one volume, nothing in the tower's skin, every way wide enough, every room reached and left: by anyone, by a guest who knows
## only the stairs, and by the house that uses only its walls.
func _init() -> void:
	var Plan: GDScript = load("res://black_ninth/bn_plan.gd")
	var a: Dictionary = Plan.audit()
	for f: String in a["faults"]:
		print("FAULT ", f)
	for s: String in OS.get_cmdline_user_args():
		if s.begins_with("--dump="):
			var f := FileAccess.open(s.get_slice("=", 1), FileAccess.WRITE)
			f.store_string(JSON.stringify(Plan.dump()))
			f.close()
	print("black_ninth plan: %d rooms, %d ways, %d faults" % [a["rooms"], a["links"], (a["faults"] as Array).size()])
	quit(0 if (a["faults"] as Array).is_empty() else 1)
