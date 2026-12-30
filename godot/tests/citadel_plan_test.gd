extends SceneTree
## The citadel's plan and its water, as data: both audits pass, and each of them still catches what it is there to catch.
##   godot --headless --path godot --script res://tests/citadel_plan_test.gd      (a second; draws nothing)
const Plan := preload("res://citadel/cd_plan.gd")
const Water := preload("res://citadel/cd_water.gd")
const Song := preload("res://citadel/cd_song.gd")
const Guide := preload("res://citadel/cd_guide.gd")

var passed := 0
var failed := 0


func ok(name: String, cond: bool, why := "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _rooms(id: String, edit: Dictionary) -> Array:
	var rs := Plan.rooms()
	for r: Dictionary in rs:
		if r["id"] == id:
			r.merge(edit, true)
	return rs


func _links(a: String, b: String, at: int, v: Variant) -> Array:
	var ls: Array = Plan.LINKS.duplicate(true)
	for l: Array in ls:
		if l[0] == a and l[1] == b:
			l[at] = v
	return ls


func _without(a: String, b: String) -> Array:
	return Plan.LINKS.filter(func(l: Array) -> bool: return not (l[0] == a and l[1] == b))


func _finds(rs: Array, ls: Array, what: String) -> bool:
	return (Plan.audit(rs, ls)["faults"] as Array).any(func(f: String) -> bool: return f.contains(what))


func _wet(edit: Callable, what: String) -> bool:
	var ps := Water.PLACES.duplicate(true)
	var ls: Array = Water.LINES.duplicate(true)
	edit.call(ps, ls)
	return (Water.audit(ps, ls)["faults"] as Array).any(func(f: String) -> bool: return f.contains(what))


## what is wrong with the steps of the start: each part has to be drawn and raised once, in the order of the builders
func _start(steps: Array, order: Array) -> String:
	for verb: String in ["draw", "raise"]:
		var l: Array = []
		for s: Array in steps:
			var w := str(s[0]).split(" ")
			if w[0] == verb:
				l.append_array(Array(w.slice(1)))
		for i in maxi(l.size(), order.size()):
			if i >= l.size() or i >= order.size() or l[i] != order[i]:
				return "%s: %s where %s was due" % [verb, l[i] if i < l.size() else "nothing", order[i] if i < order.size() else "nothing"]
	return ""


## what is wrong with a list of places (cd_guide.gd): every room of the plan once, by a name of its own, and set down inside it
func _listed(places: Array) -> String:
	var by := Plan.by_id(Plan.rooms())
	var seen := {}
	var names := {}
	for q: Dictionary in places:
		if names.has(q["label"]):
			return "two are called “%s”" % q["label"]
		names[q["label"]] = true
		var id := str(q["room"])
		if id == "":
			continue
		if not by.has(id):
			return "there is no room " + id
		seen[id] = true
		var r: Dictionary = by[id]
		var p: Vector3 = q["walk_pos"]
		if not Plan.holds(r, Vector2(p.x, p.z)) or p.y < float(r["y"]) - 1.0 - float(r.get("deep", 0.0)) or p.y > float(r["y"]) + float(r["h"]):
			return "%s: one is set down beside it" % id
	for id: String in by:
		if not seen.has(id):
			return "%s is not in it" % id
	return ""


func _line(ls: Array, a: String, b: String) -> Array:
	for l: Array in ls:
		if l[0] == a and l[1] == b:
			return l
	return []


func _initialize() -> void:
	var a := Plan.audit()
	ok("the plan has no fault", (a["faults"] as Array).is_empty(), str(a["faults"]))
	ok("a dish reaches the feast in under 60 m, the Dome in under 220", float(a["kitchen_feast"]) < 60.0 and float(a["kitchen_dome"]) < 220.0, str(a))
	var rs := Plan.rooms()
	var ls: Array = Plan.LINKS
	print("the plan's audit, each fault put in on purpose:")
	ok("two rooms in one place", _finds(_rooms("waiting.tile", {"poly": Plan.rect(-57.8, 120, -42.8, 141)}), ls, "share"))
	ok("a room over the wall", _finds(_rooms("yard.granary", {"poly": Plan.rect(188, 150, 209, 178)}), ls, "over the wall"))
	ok("a low room", _finds(_rooms("sea.adit", {"h": 1.9}), ls, "m high"))
	ok("a door nowhere near its room", _finds(rs, _links("divan.ante", "divan.room", 2, -20.0), "m from"))
	ok("a door too small", _finds(rs, _links("vizier.court", "vizier.study", 4, 0.7), "0.7 by"))
	ok("two floors and no stair", _finds(_rooms("divan.room", {"y": 6.5}), ls, "no stair"))
	ok("a guest who cannot get in", _finds(rs, _without("temple.kora", "temple.core"), "no guest"))
	ok("a servant who cannot", _finds(rs, _without("under.long", "under.lamps").filter(func(l: Array) -> bool: return l[1] != "under.lamps"), "no servant"))
	ok("a litter stuck in a door", _finds(rs, _links("wheel.gold", "wheel.hub", 4, 2.0), "too narrow"))
	ok("a Sultan who cannot be carried to his bath", _finds(rs, _without("street.orchard", "street.baths"), "cannot be carried"))
	ok("a room served by the guests' door", _finds(rs, _without("waiting.back", "waiting.cabinet"), "nobody can bring"))
	var zs := Plan.ZONES.duplicate(true)
	zs["feast"]["bit"] = 4
	ok("two neighbours on one layer", (Plan.audit(rs, ls, zs)["faults"] as Array).any(func(f: String) -> bool: return f.contains("share a layer")))

	var w := Water.audit()
	ok("the water has no fault", (w["faults"] as Array).is_empty(), str(w["faults"]))
	ok("what comes in goes out", absf(float(w["in"]) - float(w["city"]) - float(w["foul"])) < 0.5 and absf(float(w["in"]) - Water.RIGHT) < 0.5, str(w))
	ok("the fall is the light", float(w["kw"]) > 18.0 and float(w["night_fall"]) < float(w["day_fall"]) * 0.25, str(w))
	print("the water's audit, each fault put in on purpose:")
	ok("a stream that climbs", _wet(func(ps: Dictionary, _l: Array) -> void: ps["still"][2] = 5.8, "climbs"))
	ok("a pipe too thin", _wet(func(_p: Dictionary, l: Array) -> void: _line(l, "still", "rill")[4] = [0.15], "of head"))
	ok("a channel too small", _wet(func(_p: Dictionary, l: Array) -> void: _line(l, "corner", "basin")[4] = [0.5, 0.3], "carries"))
	ok("a jet too high", _wet(func(ps: Dictionary, _l: Array) -> void: ps["siphon"][2] = 11.0, "jets of"))
	ok("a pool with no way out", _wet(func(_p: Dictionary, l: Array) -> void: l.erase(_line(l, "pool", "sill")), "stay there"))
	ok("foul in clean", _wet(func(_p: Dictionary, l: Array) -> void: l.append(["bowl", "sea", "pipe", 0.0, [0.3], {}]), "foul"))
	print("the wheels of the Water Organ:")
	var all := {}
	for v: Dictionary in Water.VALVES:
		all[v["id"]] = 1.0
	var full := Water.solve(all)
	ok("everything open is more than there is", float(full["crimson"]) < 150.0 and float(full["violet"]) + float(full["crimson"]) < 163.0, str(full))
	ok("the servants' runs whatever is open", float(full["white"]) == 25.0)
	var shut := Water.solve({"white": 1.0})
	ok("all shut, it goes over the weir", absf(float(shut["fall"]) - 275.0) < 0.01, str(shut))
	ok("the Waters: dry till noon", float(Water.solve(Water.timetable(9.0, 2))["turquoise"]) == 0.0 and float(Water.solve(Water.timetable(13.0, 2))["turquoise"]) == 45.0)
	ok("the fountain holds its breath and lets it go", Water.breath(30.0) == 0.0 and Water.breath(70.0) == 1.0 and Water.breath(94.9) < 0.1)

	var zones := {}
	var ids := {}
	for l: Dictionary in Song.LINES:
		zones[l["at"]] = true
		ids[l["id"]] = true
		if not Plan.ZONES.has(l["at"]):
			ok("the Song's %s has a place" % l["id"], false, l["at"])
		if Song.cut(l["id"]).is_empty():
			ok("the Song's %s has letters" % l["id"], false, "run tools/make_song.py")
	ok("forty lines, each its own, in %d places" % zones.size(), ids.size() == 40 and Song.LINES.size() == 40)
	print("the start, behind its loading screen:")
	var host := (load("res://citadel.gd") as GDScript).get_script_constant_map()
	var why := _start(host["LOAD_STEPS"], host["ORDER"])
	ok("every part is drawn and raised, once, in the builders' order", why == "", why)
	var less: Array = (host["LOAD_STEPS"] as Array).duplicate(true)
	less[1][0] = "draw land walls"
	ok("a part that was forgotten", _start(less, host["ORDER"]) != "")
	print("the list of places, to go to by name:")
	var built := {}
	for id: String in host["ORDER"]:
		built[id] = true
	var places := Guide.places(built)
	why = _listed(places)
	ok("every room of the plan is in it once, and one is set down inside it (%d places)" % places.size(), why == "" and places.size() > Plan.rooms().size(), why)
	ok("a room that is not in it", _listed(places.slice(1)) != "")
	print("citadel_plan_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
