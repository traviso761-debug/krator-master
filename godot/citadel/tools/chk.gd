extends SceneTree
## compiles scripts and shaders without a window, and says what is wrong with them:
##   godot --headless --path godot -s res://citadel/tools/chk.gd -- res://citadel/cd_kit.gd res://citadel/shaders/cd_leaf.gdshader ...
## without a name: everything of the citadel's. A shader that did not compile has no uniforms; in a picture it is plain white.


func _init() -> void:
	var what := Array(OS.get_cmdline_user_args())
	if what.is_empty():
		for d: String in ["res://citadel", "res://citadel/shaders", "res://citadel/tools"]:
			for f in DirAccess.get_files_at(d):
				if f.get_extension() in ["gd", "gdshader"]:
					what.append(d + "/" + f)
	var bad := 0
	for p: String in what:
		var r: Resource = load(p)
		var ok := r != null
		if r is Shader:
			ok = (r as Shader).code.count("uniform ") - (r as Shader).code.count("global uniform ") <= 0 or not (r as Shader).get_shader_uniform_list().is_empty()
		elif r is Script:
			ok = (r as Script).can_instantiate()
		if not ok:
			bad += 1
			print("BAD ", p)
	print("citadel: %d scripts and shaders looked at, %d bad" % [what.size(), bad])
	quit(1 if bad > 0 else 0)
