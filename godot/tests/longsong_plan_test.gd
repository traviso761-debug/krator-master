extends SceneTree
## Longsong's plan, audited (headless): python tools/harness.py lock --desc "..." --lane auto -- godot --headless --path godot --script res://tests/longsong_plan_test.gd
## -- --dump=<file.json> writes it out for the drawings


func _init() -> void:
	var P := load("res://longsong/ls_plan.gd")
	var a: Dictionary = P.call("audit")
	for f: String in a["faults"]:
		print("  FAULT ", f)
	print("[longsong plan] %d zones, %d rooms, %d ways, %d m2 under a roof; the main meal: %s; %d faults" % [a["zones"], a["rooms"], a["links"], a["m2"], a["table"], (a["faults"] as Array).size()])
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--dump="):
			var f := FileAccess.open(q.trim_prefix("--dump="), FileAccess.WRITE)
			f.store_string(JSON.stringify(P.call("dump")))
			f.close()
	quit(0 if (a["faults"] as Array).is_empty() else 1)
