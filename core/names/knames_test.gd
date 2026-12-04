# The Godot side of core/names' golden test: knames.gd on names.json must give every name in golden-names.json.
# From a Godot 4 project that holds knames.gd, krand.gd, knames_test.gd, names.json and golden-names.json in one folder:
#   godot --headless --script res://<folder>/knames_test.gd      exits 0 when every vector matches
extends SceneTree

const KNames := preload("knames.gd")


func _load(p: String) -> Dictionary:
	var f := FileAccess.open(p, FileAccess.READ)
	return JSON.parse_string(f.get_as_text())


func _init() -> void:
	var dir: String = get_script().resource_path.get_base_dir()
	var K = KNames.new(_load(dir + "/names.json"))
	var golden := _load(dir + "/golden-names.json")
	var bad := 0
	var n := 0
	for c in golden["cases"]:
		n += 1
		var opt: Dictionary = c["opt"]
		var got: Dictionary = K.person(c["culture"], int(c["world"]), c["id"], opt)
		var want: Dictionary = c["expect"]
		for k in ["name", "typed", "key", "gloss", "sex", "given"]:
			var a = got.get(k)
			var b = want.get(k)
			if str(a) != str(b):
				bad += 1
				if bad <= 20:
					print("WRONG %s %s %s: got %s, want %s" % [c["culture"], c["id"], k, str(a), str(b)])
				break
	print("knames: %d of %d cases" % [n - bad, n])
	var fbad := 0
	for pair in golden.get("forCulture", []):
		var got_c: String = K.naming_culture(pair[0])
		if got_c != pair[1]:
			fbad += 1
			print("WRONG naming_culture(%s): got %s, want %s" % [pair[0], got_c, pair[1]])
	print("knames: naming_culture %d of %d ids" % [golden.get("forCulture", []).size() - fbad, golden.get("forCulture", []).size()])
	bad += fbad
	var mbad := 0
	for m in golden.get("mix", []):
		var got_m: String = K.culture_for(m[0], m[1])
		if got_m != m[2]:
			mbad += 1
			print("WRONG culture_for(%s, %s): got %s, want %s" % [m[0], m[1], got_m, m[2]])
	print("knames: culture_for %d of %d mixed people" % [golden.get("mix", []).size() - mbad, golden.get("mix", []).size()])
	bad += mbad
	quit(1 if bad else 0)
