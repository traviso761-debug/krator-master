extends SceneTree
## what pictures the plants of a list need, and whether they are here or only Git LFS pointers: godot --headless -s res://citadel/tools/leaves.gd -- xa.wisteria ...
const Presets := preload("res://krator/lplant/lplant_presets.gd")


func _process(_d: float) -> bool:
	var need := {}
	for n: String in OS.get_cmdline_user_args():
		var pr: Dictionary = Presets.by_name(n)
		if pr.is_empty():
			print("NONE ", n)
			continue
		var q: Array = []
		_look(pr, q)
		for s: String in q:
			need[s] = str(need.get(s, "")) + " " + n
	var root := ProjectSettings.globalize_path("res://").path_join("..")
	for s: String in need:
		var d := root.path_join("core/materials/library").path_join(s)
		if DirAccess.dir_exists_absolute(d):
			var f := FileAccess.open(d.path_join("albedo.png") if FileAccess.file_exists(d.path_join("albedo.png")) else d.path_join("albedo.jpg"), FileAccess.READ)
			print("LEAF ", s, " ", -1 if f == null else f.get_length(), " ", need[s].substr(0, 90))
		elif s.contains("/"):
			var f := FileAccess.open(root.path_join(s), FileAccess.READ)
			if f != null:
				print("LEAF ", s, " ", f.get_length(), " ", need[s].substr(0, 90))
	return true


func _look(v: Variant, q: Array) -> void:
	if v is Dictionary:
		for x: Variant in (v as Dictionary).values():
			_look(x, q)
	elif v is Array:
		for x: Variant in v:
			_look(x, q)
	elif v is String and (v as String).contains(".") and not q.has(v):
		q.append(v)
