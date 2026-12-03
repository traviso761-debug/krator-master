extends SceneTree
## Which legs pieces KCharSkirt takes for a kilt or skirt, and what it does to each (headless):
##   <godot> --headless --path godot --script res://tests/character/skirt_sweep.gd
## SWEEP_BODY (mpfb_female), SWEEP_MAX (0: all), SWEEP_ONLY (ids, comma-separated). A line a piece taken: its grid, the plates left out, how far the tube came
## in, the parts under it tucked inside it and how far.
func _initialize() -> void:
	var body := OS.get_environment("SWEEP_BODY") if OS.get_environment("SWEEP_BODY") != "" else "mpfb_female"
	var mx := int(OS.get_environment("SWEEP_MAX")) if OS.get_environment("SWEEP_MAX") != "" else 0
	var items: Array = []
	for f: String in ["kit.json", "kit_godot_native.json"]:
		var p := "res://data/characters/%s/%s" % [body, f]
		if FileAccess.file_exists(p):
			var j = JSON.parse_string(FileAccess.get_file_as_string(p))
			if j is Dictionary:
				items.append_array((j as Dictionary).get("items", []))
	var seen := 0
	var taken := 0
	var skirt_gd := load("res://krator/character/kchar_skirt.gd") as GDScript
	for it_v: Variant in items:
		var it: Dictionary = it_v
		if String(it.get("slot", "")) != "legs" or it.get("loose", false) or it.has("cloth"):
			continue
		if OS.get_environment("SWEEP_ONLY") != "" and not String(it.get("id", "")) in OS.get_environment("SWEEP_ONLY").split(","):
			continue
		var glb := "res://data/characters/" + String(it.get("glb", ""))
		if not FileAccess.file_exists(glb):
			continue
		seen += 1
		var t0 := Time.get_ticks_msec()
		var built: Array = KCharFigure._build(glb, true)
		for b: Dictionary in built:
			var sv: Dictionary = skirt_gd.call("variant", b)
			if not sv.is_empty():
				taken += 1
				print("%-46s %2d x %2d  plates %d  in %.1f cm  tucked %d parts %.1f cm  hidden %d tris  %d ms" % [String(it.get("id", "")), int(sv["nu"]), int(sv["nr"]), int(sv["dropped"]), float(sv["pulled_m"]) * 100.0, int(sv.get("tucked_parts", 0)), float(sv.get("tucked_m", 0.0)) * 100.0, int(sv.get("hidden_tris", 0)), Time.get_ticks_msec() - t0])
		KCharFigure._lite_cache.clear()
		if mx > 0 and seen >= mx:
			break
	print("skirt_sweep: %d legs pieces without cloth joints (not loose), %d taken" % [seen, taken])
	quit(0)
