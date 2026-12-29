extends SceneTree
## do the three book files load, and does every row that names a book find it?
func _init() -> void:
	create_timer(40.0).timeout.connect(func() -> void: quit(2))
	call_deferred("_go")

func _go() -> void:
	var n := 0
	var ids := {}
	for f: String in ["order", "world", "house"]:
		var s: Script = load("res://longsong/ls_books_%s.gd" % f)
		if s == null:
			print("BOOKS cannot load ", f)
			continue
		var b: Dictionary = s.get_script_constant_map().get("BOOKS", {})
		print("BOOKS %s: %d" % [f, b.size()])
		for id: String in b:
			if ids.has(id):
				print("BOOKS twice: ", id)
			ids[id] = f
			var d: Dictionary = b[id]
			n += 1
			for k: String in ["title", "pages", "note"]:
				if not d.has(k):
					print("BOOKS %s has no %s" % [id, k])
			for p: Variant in d.get("pages", []):
				if not (p is String) or (p as String).length() < 20:
					print("BOOKS %s: a page of %d letters" % [id, str(p).length()])
	print("BOOKS all: ", n)
	var used := {}
	for f: String in DirAccess.get_files_at("res://longsong"):
		if f.begins_with("ls_z_") and f.ends_with(".gd"):
			var t := FileAccess.get_file_as_string("res://longsong/" + f)
			var re := RegEx.create_from_string("\"book\":\\s*\"([a-z]+\\.[a-z0-9]+)\"")
			for m: RegExMatch in re.search_all(t):
				used[m.get_string(1)] = f
				if not ids.has(m.get_string(1)):
					print("BOOKS a row asks for one that is not written: ", m.get_string(1), " in ", f)
	print("BOOKS named by a row so far: ", used.size())
	var none: Array = []
	for id: String in ids:
		if not used.has(id):
			none.append(id)
	print("BOOKS not named yet: ", none)
	quit(0)
