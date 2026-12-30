extends SceneTree
## Builds every indoor zone without drawing it and writes down where its windows are, so that the walls outside have them in the same places:
##   godot --headless --path godot -s res://citadel/tools/dump_panes.gd [-- <zone> ...]        -> citadel/data/panes.json
## Run it after moving a window. (tests/citadel_plan_test.gd says so when the file is older than a zone.)
const Zone := preload("res://citadel/cd_zone.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const OUT := "res://citadel/data/panes.json"
var done := false


func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	var want := OS.get_cmdline_user_args()
	var all: Dictionary = {}
	if FileAccess.file_exists(OUT) and not want.is_empty():
		all = JSON.parse_string(FileAccess.get_file_as_string(OUT))
	var mats: RefCounted = load("res://citadel/cd_mats.gd").new()
	for id: String in Plan.ZONES:
		var path := "res://citadel/cd_z_%s.gd" % id
		if not want.is_empty() and not want.has(id) or not ResourceLoader.exists(path) or id == "shells":
			continue
		var z: Node3D = Zone.new()
		z.call("setup", id, Plan.frame(id), mats, null, 1)
		root.add_child(z)
		(load(path) as Script).call("build", z)
		var out: Array = []
		for q: Dictionary in z.get("panes"):
			var p: Vector3 = q["p"]
			var n: Vector3 = q["n"]
			out.append([snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001), snappedf(n.x, 0.0001), snappedf(n.z, 0.0001), snappedf(q["w"], 0.001), snappedf(q["h"], 0.001), q["head"], q["fill"]])
		if out.is_empty():
			all.erase(id)
		else:
			all[id] = out
		print(id, " ", out.size(), " windows")
		z.free()
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	var keys := all.keys()
	keys.sort()
	f.store_string("{\n")
	for i in keys.size():
		f.store_string("\"%s\": [\n" % keys[i])
		var l: Array = all[keys[i]]
		for j in l.size():
			f.store_string(JSON.stringify(l[j]) + (",\n" if j < l.size() - 1 else "\n"))
		f.store_string("]" + (",\n" if i < keys.size() - 1 else "\n"))
	f.store_string("}\n")
	f.close()
	return true
