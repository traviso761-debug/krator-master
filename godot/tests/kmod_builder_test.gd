extends SceneTree
## The player's houses (godot/krator/modhouse/kmod_builder.gd; core/modhouse PROPOSALS.md P8), headless:
##   <godot> --headless --path godot --script res://tests/kmod_builder_test.gd
## KModBuilder is the twin of openworld/outposts/src/20-outposts-houses.js (KOHOUSE). It replays the JS script in
## res://data/modhouse/builder.expect.json (found a camp, plan, edit, reroll, deliver, finish, remove, abandon) and must take
## and refuse the same ops with the same reasons, make the same house ids, and end with the same houses and goods owed.
## Then it draws the houses where they stand. Each check has a negative that must fail.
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
	var same := 0
	var first := ""
	var steps: Array = fx["steps"]
	for i in steps.size():
		if i == skip:
			continue
		var s: Dictionary = steps[i]
		var r := B.apply(s["op"])
		if bool(r["ok"]) == bool(s["ok"]) and String(r.get("why", "")) == String(s["why"]):
			same += 1
		elif first == "":
			first = "%d %s: got %s want %s" % [i, s["op"]["op"], JSON.stringify(r), s["why"]]
	return {"B": B, "same": same, "first": first, "n": steps.size()}


func _initialize() -> void:
	var f := FileAccess.open("res://data/modhouse/builder.expect.json", FileAccess.READ)
	var fx: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	ok("the builder fixture loads", fx.has("steps"))
	var seed_id := 20261214
	var R := _replay(fx, seed_id)
	ok("every op is taken or refused as the JS does, with its reason (%d/%d)" % [R["same"], R["n"]], R["same"] == R["n"], R["first"])
	var B: KModBuilder = R["B"]
	ok("the houses end as the JS's", _eq(B.list(), fx["houses"]), JSON.stringify(B.list()).left(300))
	var hid := String((fx["owed"] as Dictionary).keys()[0])
	ok("the goods owed match", _eq(B.owed(hid), fx["owed"][hid]))
	var R2 := _replay(fx, seed_id, 0)
	ok("NEG without the first house the replay parts from the JS", R2["same"] < R2["n"] - 1)

	# ids: the JS made the script's ids with KRAND.hash; the twin makes the same
	var E := KModBuilder.new(seed_id)
	var camp := String(fx["found"]["id"])
	var made := 0
	var adds: Array = (fx["steps"] as Array).filter(func(s): return s["op"]["op"] == "HOUSE_ADD" and bool(s["ok"]))
	for s: Dictionary in adds:
		if E.new_id(camp, s["op"]["at"], 4) == String(s["op"]["id"]):
			made += 1
	ok("new_id makes the JS's house ids (%d/%d)" % [made, adds.size()], adds.size() > 0 and made == adds.size())
	ok("NEG another save's seed makes other ids", KModBuilder.new(seed_id + 1).new_id(camp, adds[0]["op"]["at"], 4) != String(adds[0]["op"]["id"]))
	ok("khash is core/rand's hash (KRAND.hash(1, 2, 3) = 776220199)", KModBuilder.khash(1, [2, 3]) == _js_hash_1_2_3())

	# drawn where they stand
	var root := Node3D.new()
	var drawn := 0
	for H: Dictionary in B.list():
		var n := B.draw(root, String(H["id"]))
		if n and absf(n.position.x - float(H["at"]["x"])) < 1e-3 and (n.get_meta("stale") as Array).is_empty():
			drawn += 1
	ok("every house draws on its lot with its edits (%d)" % drawn, drawn == B.list().size() and drawn > 0)
	root.free()
	print("kmod_builder_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## KRAND.hash(1, 2, 3) as node prints it (node -e "require('./core/rand/08-core-rand.js');console.log(KRAND.hash(1,2,3))")
static func _js_hash_1_2_3() -> int:
	return 776220199
