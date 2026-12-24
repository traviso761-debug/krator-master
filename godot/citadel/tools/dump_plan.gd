extends SceneTree
## the plan's audit, and the plan as JSON for draw_plan.py:  godot --headless --path godot -s res://citadel/tools/dump_plan.gd -- <out.json>
func _init() -> void:
	var Plan := load("res://citadel/cd_plan.gd")
	var a: Dictionary = Plan.audit()
	print("rooms %d, links %d, beds %d" % [a["rooms"], a["links"], a["beds"]])
	for k: String in a:
		if a[k] is float:
			print("  %s: %.0f m" % [k, a[k]])
	print("faults: %d" % (a["faults"] as Array).size())
	for f: String in a["faults"]:
		print("  ", f)
	var wa: Dictionary = load("res://citadel/cd_water.gd").audit()
	print("water: in %.0f, to the city %.0f, down the drain %.0f L/s; lamps %.1f kW; the fall by day %.0f, by night %.0f" % [wa["in"], wa["city"], wa["foul"], wa["kw"], wa["day_fall"], wa["night_fall"]])
	print("water faults: %d" % (wa["faults"] as Array).size())
	for f: String in wa["faults"]:
		print("  ", f)
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		var fa := FileAccess.open(args[0], FileAccess.WRITE)
		var W := load("res://citadel/cd_water.gd")
		var d: Dictionary = Plan.dump()
		d["places"] = W.PLACES
		d["lines"] = W.LINES
		fa.store_string(JSON.stringify(d))
	quit(0)
