extends SceneTree
## The street check (krator/street_audit.gd) on every laid plan under res://data, and a negative test for each rule.
##   python tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tests/street_audit_test.gd
## Prints "STREETS <key> <buildings> <on_road> <ends> <dead_ends>" for each plan, which tools/tests/test_street_audit.py
## compares with tools/check_streets.py (the same rules over the same JSON). Ends in the shared result (tests/kresult.gd): fail
## on a failed negative test, couldn't check when no plan was read or one is still an LFS pointer.

const KStreetAudit := preload("res://krator/street_audit.gd")
const KResult := preload("res://tests/kresult.gd")
var R := KResult.new("street_audit_test")


func _ok(c: bool, msg: String) -> void:
	R.ok(msg, c)


func _walk(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with("-laid.json") or f in ["town-laid.json", "laid.json", "plan.json"]:
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_walk(dir.path_join(d), out)


func _initialize() -> void:
	var files: Array = []
	_walk("res://data", files)
	files.sort()
	var plans := 0
	for f: String in files:
		if not R.need_file(f):
			continue
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
		if not d is Dictionary:
			continue
		var o: Dictionary = d
		if not (o.get("ways") is Array and o.get("lots") is Array):
			o = o.get("town", {}) if o.get("town") is Dictionary else {}
		if not (o.get("ways") is Array and o.get("lots") is Array):
			continue
		var rel := f.trim_prefix("res://data/")
		var fn := rel.get_file()
		var key := rel.get_slice("/", 0) if fn in ["town-laid.json", "laid.json", "plan.json"] else rel.trim_suffix(".json")
		var r := KStreetAudit.audit(o)
		plans += 1
		print("STREETS %s %d %d %d %d" % [key, r["buildings"], (r["on_road"] as Array).size(), r["ends"], (r["dead_ends"] as Array).size()])
	R.need(plans > 0, "no laid town plan was found under res://data")
	print("  %d laid plans read" % plans)
	# negative tests: a clean street plan passes; a house planted on the road and a street that dangles must fail
	var lots_ok := []
	for i in 12:
		lots_ok.append({"id": "h%d" % i, "x": i * 20.0, "z": 12.0, "ry": 0.0, "w": 10.0, "d": 8.0})
		lots_ok.append({"id": "k%d" % i, "x": i * 20.0, "z": -12.0, "ry": 0.0, "w": 10.0, "d": 8.0})
		lots_ok.append({"id": "n%d" % i, "x": i * 20.0, "z": 70.0, "ry": 0.0, "w": 10.0, "d": 8.0})
		lots_ok.append({"id": "s%d" % i, "x": i * 20.0, "z": -70.0, "ry": 0.0, "w": 10.0, "d": 8.0})
	var main := {"id": "m", "cls": "main", "w": 8.0, "pts": [[-60.0, 0.0], [300.0, 0.0]]}
	var good := {"ways": [main], "lots": lots_ok}
	var g := KStreetAudit.audit(good)
	_ok((g["on_road"] as Array).is_empty() and (g["dead_ends"] as Array).is_empty(), "a clean street plan has no fault")
	var bad := good.duplicate(true)
	(bad["lots"] as Array).append({"id": "planted", "x": 100.0, "z": 0.0, "ry": 0.0, "w": 10.0, "d": 8.0})
	_ok((KStreetAudit.audit(bad)["on_road"] as Array).size() == 1, "a building planted on the road is found")
	var dangle := good.duplicate(true)
	(dangle["ways"] as Array).append({"id": "d", "cls": "side", "w": 4.0, "pts": [[110.0, 2.0], [110.0, 30.0]]})
	_ok((KStreetAudit.audit(dangle)["dead_ends"] as Array).size() == 1, "a street that ends in nothing is found")
	var door := good.duplicate(true)
	(door["ways"] as Array).append({"id": "d", "cls": "side", "w": 4.0, "pts": [[120.0, 2.0], [120.0, 9.0]]})
	_ok((KStreetAudit.audit(door)["dead_ends"] as Array).is_empty(), "a street that ends at a door is not a dead end")
	R.finish(self)
