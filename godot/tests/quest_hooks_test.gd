extends SceneTree
## Quest hooks (krator/quest/kquest_hooks.gd, core/quest): Pinnacle Rock's hooks load from the repo, every giver and
## step resolves against the exported plan (res://data/pinnacle_rock/plan.json) with a resolver written here, and
## one marker per giver is placed, named and tagged, with no Label3D. Headless:
##   <godot> --headless --path godot --script res://tests/quest_hooks_test.gd
var fails := 0
var passes := 0
var plan: Dictionary = {}


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


static func _find(arr: Variant, key: String, v: String) -> Variant:
	if not (arr is Array):
		return null
	for e: Variant in arr:
		if e is Dictionary and str((e as Dictionary).get(key, "")) == v:
			return e
	return null


static func _pt(e: Dictionary, y: Variant = null) -> Vector3:
	var yy: float = float(y) if y != null else float(e.get("y", 0.0))
	return Vector3(float(e["x"]), yy, float(e["z"]))


## The resolver a Pinnacle port supplies: (at: Dictionary) -> Vector3 or null.
func resolve_pinnacle(at: Dictionary) -> Variant:
	var e: Variant = null
	if at.has("lot"):
		e = _find((plan.get("town", {}) as Dictionary).get("lots"), "id", str(at["lot"]))
		return _pt(e) if e != null else null
	if at.has("deck"):
		e = _find((plan.get("roost", {}) as Dictionary).get("decks"), "id", str(at["deck"]))
		return _pt(e) if e != null else null
	if at.has("house"):
		e = _find((plan.get("garden", {}) as Dictionary).get("houses"), "tag", str(at["house"]))
		return _pt(e) if e != null else null
	if at.has("body"):
		e = _find(plan.get("rock"), "id", str(at["body"]))
		return _pt(e, e["top"]) if e != null else null
	if at.has("camp"):
		e = _find(plan.get("camps"), "id", str(at["camp"]))
		if e == null:
			return null
		var ys := 0.0
		var n := 0
		for t: Variant in (e as Dictionary).get("tents", []):
			if t is Dictionary and (t as Dictionary).has("y"):
				ys += float(t["y"])
				n += 1
		return _pt(e, ys / n if n > 0 else 0.0)
	if at.has("farm"):
		var farms: Dictionary = plan.get("farms", {}) as Dictionary
		e = _find(farms.get("houses"), "id", str(at["farm"]))
		if e == null:
			e = _find(farms.get("fields"), "id", str(at["farm"]))
		return _pt(e) if e != null else null
	if at.has("lift"):
		e = _find((plan.get("roost", {}) as Dictionary).get("lifts"), "id", str(at["lift"]))
		if e == null:
			return null
		var end: Variant = (e as Dictionary).get("foot") if str(at.get("end", "top")) == "foot" else (e as Dictionary).get("capstan")
		return _pt(end) if end is Dictionary else null
	if at.has("cavern"):
		var C: Dictionary = plan.get("cavern", {})
		if C.is_empty():
			return null
		match str(at["cavern"]):
			"door":
				return _pt(C["door"], (C["y"] as Dictionary)["door"])
			"well":
				return Vector3(float(C["well"]["c"][0]), float(C["hall"]["y"]), float(C["well"]["c"][1]))
			"hall":
				var s := Vector2.ZERO
				for q: Variant in (C["hall"]["poly"] as Array):
					s += Vector2(float(q[0]), float(q[1]))
				s /= float((C["hall"]["poly"] as Array).size())
				return Vector3(s.x, float(C["hall"]["y"]), s.y)
		return null
	return null


func _initialize() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/pinnacle_rock/plan.json"))
	ok("the Pinnacle Rock plan loads", data is Dictionary)
	if data is Dictionary:
		plan = data as Dictionary
	var hooks := KQuestHooks.load_site("pinnacle-rock")
	ok("Pinnacle Rock's hooks load from core/quest/hooks", hooks.size() >= 10, "got %d from %s" % [hooks.size(), KQuestHooks.hooks_dir()])
	var res := Callable(self, "resolve_pinnacle")
	var bad: Array = []
	var n_at := 0
	for h: Variant in hooks:
		var hd := h as Dictionary
		var ats: Array = [(hd.get("giver", {}) as Dictionary).get("at")]
		for s: Variant in hd.get("steps", []):
			ats.append((s as Dictionary).get("at"))
		for at: Variant in ats:
			n_at += 1
			if KQuestHooks.resolve(at, res) == null:
				bad.append(str(hd.get("id")) + " " + JSON.stringify(at))
	ok("every giver and step resolves on the plan (%d references)" % n_at, bad.is_empty() and n_at > 0, ", ".join(bad.slice(0, 4)))
	ok("an unknown lot does not resolve", KQuestHooks.resolve({"lot": "town.99999"}, res) == null)
	ok("xyz resolves without the site", KQuestHooks.resolve({"xyz": [1, 2, 3]}, Callable()) == Vector3(1, 2, 3))
	var holder := Node3D.new()
	root.add_child(holder)
	var placed := KQuestHooks.place_markers(holder, hooks, res)
	ok("one marker per giver", placed == hooks.size() and holder.get_child_count() == hooks.size(), "%d of %d" % [placed, hooks.size()])
	var named := true
	var labels := 0
	for c: Node in holder.get_children():
		if not (c is Marker3D) or not str(c.name).begins_with("QuestHook_") or str(c.get_meta("quest_id", "")) == "" or str(c.get_meta("quest_title", "")) == "":
			named = false
		labels += c.find_children("*", "Label3D", true, false).size()
	ok("markers are named QuestHook_<id> with quest_id and quest_title", named)
	ok("no Label3D in the world", labels == 0)
	var m0 := holder.get_child(0) as Marker3D if holder.get_child_count() > 0 else null
	ok("the first giver stands at its lot", m0 != null and m0.position.distance_to(resolve_pinnacle({"lot": "town.43"}) as Vector3) < 0.01)
	print("quest_hooks_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
