extends SceneTree
## do the people's scripts compile, and do their tables hold together: --headless --path <project> -s res://longsong/tools/folk/check.gd
func _initialize() -> void:
	var bad := 0
	for f: String in ["ls_bodies.gd", "ls_dress.gd", "ls_folk.gd", "tools/folk/studio.gd"]:
		var s: Script = load("res://longsong/" + f)
		if s == null or not s.can_instantiate():
			print("folk: %s does not compile" % f)
			bad += 1
	if bad == 0:
		var B: GDScript = load("res://longsong/ls_bodies.gd")
		var D: GDScript = load("res://longsong/ls_dress.gd")
		if not B.call("read"):
			print("folk: nothing packed")
			bad += 1
		else:
			for k: String in D.get_script_constant_map()["KINDS"]:
				for sex: String in ["m", "f"]:
					var L: Dictionary = D.call("look", k, 3, sex)
					for p: String in L["head"]:
						if not ((B.get("J") as Dictionary)["pieces"] as Dictionary).has(B.call("_file", L["b"], p, 0)):
							print("folk: %s %s wears %s, which is not packed" % [k, sex, p])
							bad += 1
	print("folk: checked, %d wrong" % bad)
	quit(1 if bad > 0 else 0)
