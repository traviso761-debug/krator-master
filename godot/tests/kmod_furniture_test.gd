extends SceneTree
## The furniture placer (godot/krator/modhouse/kmod_furniture.gd; Travis, 2026-12-13), headless:
##   <godot> --headless --path godot --script res://tests/kmod_furniture_test.gd
## KModFurniture is the twin of openworld/outposts/src/22-outposts-furniture.js (KOFURN). It replays the JS script in
## res://data/modhouse/furniture.expect.json (a house built by a crew, pieces placed from an inventory or a store, pieces
## built in place with goods and crafters' labour, moved, taken up) with the same host stores, and must take and refuse
## the same ops with the same reasons, make the same ids, and end with the same furniture. Each check has a negative.
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


static func _eq(a: Variant, b: Variant) -> bool:
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < 1e-6
	if a is Array and b is Array:
		if (a as Array).size() != (b as Array).size():
			return false
		for i in (a as Array).size():
			if not _eq(a[i], b[i]):
				return false
		return true
	if a is Dictionary and b is Dictionary:
		if (a as Dictionary).size() != (b as Dictionary).size():
			return false
		for k: Variant in a:
			if not (b as Dictionary).has(k) or not _eq(a[k], b[k]):
				return false
		return true
	return a == b


func _replay(fx: Dictionary, seed_id: int, skip := -1) -> Dictionary:
	var B := KModBuilder.new(seed_id)
	B.apply(fx["found"])
	var F := KModFurniture.new(B)
	var hold: Dictionary = fx["hold"]
	F.has = func(from: Dictionary, key: String, _by: String) -> bool:
		return (hold.get(String(from["kind"]) + ":" + String(from["id"]), []) as Array).has(key)
	var same := 0
	var first := ""
	var steps: Array = fx["steps"]
	for i in steps.size():
		if i == skip:
			continue
		var s: Dictionary = steps[i]
		var r := F.apply(s["op"])
		if bool(r["ok"]) == bool(s["ok"]) and String(r.get("why", "")) == String(s["why"]):
			same += 1
		elif first == "":
			first = "%d %s: got %s want %s" % [i, s["op"]["op"], JSON.stringify(r), s["why"]]
	return {"F": F, "same": same, "first": first, "n": steps.size()}


func _initialize() -> void:
	var f := FileAccess.open("res://data/modhouse/furniture.expect.json", FileAccess.READ)
	var fx: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	ok("the furniture fixture and the pieces load", fx.has("steps") and KModFurniture.pieces().size() > 100)
	var seed_id := 20261214
	var R := _replay(fx, seed_id)
	ok("every op is taken or refused as the JS does, with its reason (%d/%d)" % [R["same"], R["n"]], R["same"] == R["n"], R["first"])
	var F: KModFurniture = R["F"]
	ok("the furniture ends as the JS's", _eq(F.list(), fx["furniture"]), JSON.stringify(F.list()).left(300))
	var bid := String((fx["owed"] as Dictionary).keys()[0])
	ok("the goods owed match", _eq(F.owed(bid), fx["owed"][bid]))
	var R2 := _replay(fx, seed_id, 4)
	ok("NEG without the house's finish the replay parts from the JS", R2["same"] < R2["n"] - 1)

	# ids
	var made := 0
	var places: Array = (fx["steps"] as Array).filter(func(s): return String(s["op"]["op"]) in ["FURN_PLACE", "FURN_BUILD"] and bool(s["ok"]))
	var E := KModFurniture.new(KModBuilder.new(seed_id))
	for s: Dictionary in places:
		if E.new_id(String(s["op"]["house"]), s["op"]["at"], int(s["op"]["day"])) == String(s["op"]["id"]):
			made += 1
	ok("new_id makes the JS's furniture ids (%d/%d)" % [made, places.size()], places.size() > 0 and made == places.size())

	# labour: two alike do twice one; the fit's wall rule turns on a 0.3 m step
	var a := {"work": 0, "delivered": {"timber": 90.0}, "stage": "building"}
	var b := a.duplicate(true)
	KModBuilder.crew_work(a, {"crew": [{"by": "x", "skill": 40}], "hours": 2}, {"timber": 90.0}, "T", 9.0)
	KModBuilder.crew_work(b, {"crew": [{"by": "x", "skill": 40}, {"by": "y", "skill": 40}], "hours": 2}, {"timber": 90.0}, "T", 9.0)
	ok("each crafter adds in proportion: two alike do twice one", absf(float(b["work"]) - 2.0 * float(a["work"])) < 1e-9 and float(a["work"]) > 0.0)
	var shelf: Dictionary = {}
	for X: Dictionary in F.list():
		if String(X["piece"]) == "yuni_common_wall_shelves":
			shelf = X
	var on := shelf.duplicate(true)
	var off := shelf.duplicate(true)
	off["at"] = {"x": float(shelf["at"]["x"]) - 0.3, "z": shelf["at"]["z"], "ry": shelf["at"]["ry"]}
	ok("a wall piece with its back on the wall fits", F.fit(on, String(shelf["id"])) == "")
	ok("NEG a step off the wall is refused", F.fit(off, String(shelf["id"])).contains("back on a wall"))

	# the work skills (Travis, 2026-12-13): learnt only on the job, apart from the gym's skills, credited by the hours worked
	var KP := preload("res://krator/kprogress.gd")
	var overlap: Array = KP.WORK_SKILLS.filter(func(k): return KP.SKILLS.has(k))
	ok("the work skills are their own list, none of them a gym skill", overlap.is_empty() and KP.WORK_SKILLS.has("crafting") and KP.WORK_SKILLS.has("construction"), str(overlap))
	var who := Node.new()
	who.name = "pc-ana"
	who.set_meta("progress", KP.new())
	(who.get_meta("progress") as RefCounted).call("from_preset", {})
	var before := KModFurniture.skill_of(who, "crafting")
	var crew := KModFurniture.crew_of([who], "crafting")
	var got := KModFurniture.credit([who], "crafting", 4.0)
	var rec: RefCounted = who.get_meta("progress")
	ok("a crew entry reads the member's crafting, and work raises it", absf(before - KP.WORK_DEFAULT) < 1e-9 and String(crew[0]["by"]) == "pc-ana" and got > 0.0 and KModFurniture.skill_of(who, "crafting") > before,
		"%.3f -> %.3f" % [before, KModFurniture.skill_of(who, "crafting")])
	ok("NEG work in one trade teaches no other, nor a gym skill", KModFurniture.skill_of(who, "smithing") == KP.WORK_DEFAULT and float(rec.call("work_use", "melee_atk", 4.0)) == 0.0)
	var back = KP.new()
	back.call("from_dict", rec.call("to_dict"))
	ok("the work skills ride in the save", absf(float(back.call("work_skill", "crafting")) - KModFurniture.skill_of(who, "crafting")) < 1e-9)
	who.free()

	# drawn: each standing piece on its storey's floor
	var root := Node3D.new()
	var drawn := 0
	for X: Dictionary in F.list():
		var n := F.draw(root, null, String(X["id"]))
		if n and absf(n.position.x - float(X["at"]["x"])) < 1e-6:
			drawn += 1
	ok("every piece draws where it stands (%d)" % drawn, drawn == F.list().size() and drawn > 0)
	root.free()
	print("kmod_furniture_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
