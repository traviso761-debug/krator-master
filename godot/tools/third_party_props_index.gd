extends SceneTree
## Writes res://assets/third-party/props_index.json: the bought pieces a furnisher may place (furniture and props, not building
## fabric), each with its category, kind, footprint and height in metres (measured on the piece as KTP.piece draws it), its
## style and venues (props_rules.json), whether it is licensed (its set lives in the private submodule) and its licence line.
## Run it with the licensed submodule checked out (it refuses otherwise: the licensed pieces could not be measured):
##   godot --headless --path godot -s res://tools/third_party_props_index.gd
## It prints every piece no rule names; such a piece stays out until props_rules.json gives it a category.

const KTP := preload("res://krator/kthirdparty.gd")
const TPV := preload("res://third_party_viewer.gd")
const RULES := "res://assets/third-party/props_rules.json"
const OUT := "res://assets/third-party/props_index.json"


static func classify(id: String, rules: Dictionary, set_rule: Dictionary) -> Array:
	var low := id.to_lower()
	var ex := RegEx.create_from_string(str(set_rule.get("exclude", "^$")))
	if ex.search(low) != null or RegEx.create_from_string(str(rules.get("never", "^$"))).search(low) != null:
		return ["", "", "excluded"]
	# a category named outright wins over the fabric test (Prop_Barrel stays a barrel); the fabric test only skips what no rule names
	for r_v: Variant in (rules["categories"] as Array):
		var r: Array = r_v
		if RegEx.create_from_string(str(r[0])).search(low) != null:
			if RegEx.create_from_string(str(rules["architecture"])).search(low) != null and not str(r[1]) in ["lighting", "decor", "plant"]:
				return ["", "", "architecture"]
			return [str(r[1]), str(r[2]), ""]
	if RegEx.create_from_string(str(rules["architecture"])).search(low) != null:
		return ["", "", "architecture"]
	return ["", "", "unmatched"]


static func measure(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	var stack: Array = [[n, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var it: Array = stack.pop_back()
		var node: Node = it[0]
		var xf: Transform3D = it[1]
		if node is Node3D and node != n:
			xf = xf * (node as Node3D).transform
		if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
			var b := xf * (node as MeshInstance3D).mesh.get_aabb()
			box = b if first else box.merge(b)
			first = false
		for c: Node in node.get_children():
			stack.append([c, xf])
	return box


func _init() -> void:
	if not KTP.licensed_present():
		push_error("third_party_props_index: the licensed submodule is not checked out; the index would lose its licensed pieces")
		quit(1)
		return
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(RULES))
	var C := KTP.cfg()
	var out: Array = []
	var skipped := {"architecture": 0, "excluded": 0, "unmatched": 0}
	var unmatched: Array = []
	for set_id: String in (rules["sets"] as Dictionary).keys():
		var sr: Dictionary = rules["sets"][set_id]
		var S: Dictionary = KTP.set_of(set_id)
		if S.is_empty():
			push_error("third_party_props_index: no set " + set_id)
			continue
		var pack: Array = TPV.pack_of("set:" + set_id)
		var licensed := str(S.get("dir", "")).begins_with("licensed/")
		for pid: String in (S["pieces"] as Array):
			var c := classify(pid, rules, sr)
			if c[2] != "":
				skipped[c[2]] += 1
				if c[2] == "unmatched":
					unmatched.append(set_id + ":" + pid)
				continue
			var n := KTP.piece(set_id, pid)
			if n == null:
				push_error("third_party_props_index: %s:%s did not load" % [set_id, pid])
				continue
			var b := measure(n)
			n.free()
			out.append({"key": "tp:%s:%s" % [set_id, pid], "set": set_id, "id": pid, "category": c[0], "kind": c[1],
				"foot": [snappedf(b.size.x, 0.001), snappedf(b.size.z, 0.001)], "h": snappedf(b.size.y, 0.001),
				"min_y": snappedf(b.position.y, 0.01), "style": sr.get("style", []), "venues": sr.get("venues", []),
				"licensed": licensed, "licence": str(pack[2]) if pack.size() > 2 else "", "maker": str(pack[1]) if pack.size() > 1 else ""})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["key"]) < str(b["key"]))
	var doc := {"about": "Written by godot/tools/third_party_props_index.gd from pieces.json and props_rules.json: do not edit by hand. Read with krator/kthirdparty_props.gd (KTPProps).",
		"version": 1, "pieces": out}
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, " ", false) + "\n")
	f.close()
	print("third_party_props_index: %d pieces indexed; skipped %s" % [out.size(), str(skipped)])
	if not unmatched.is_empty():
		print("third_party_props_index: no rule names: ", ", ".join(unmatched))
	quit(0)
