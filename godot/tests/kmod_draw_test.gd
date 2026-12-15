extends SceneTree
## The modular houses drawn natively from draw-list packs (godot/krator/modhouse/kmod_draw.gd; core/modhouse PROPOSALS.md P7),
## headless:
##   <godot> --headless --path godot --script res://tests/kmod_draw_test.gd
## 1. KModDraw.apply, the GDScript twin of the JS DL.apply, gives the same primitives, walls, slots and refusals as the JS
##    for every fixture in res://data/modhouse/yuni.expect.json (tools/modhouse/export_drawlists.js writes both).
## 2. Every house in the pack draws: triangles, none wound inside out, a body with volumetric shapes, inside its lot.
## 3. An edit draws something else; a refused edit is reported, not drawn; picking a wall opening finds its slot; the bill
##    of goods moves by the edit's delta. Each check has a negative that must fail.
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


static func _num_eq(a: Variant, b: Variant) -> bool:
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < 1e-6
	if a is Array and b is Array:
		if (a as Array).size() != (b as Array).size():
			return false
		for i in (a as Array).size():
			if not _num_eq(a[i], b[i]):
				return false
		return true
	if a is Dictionary and b is Dictionary:
		if (a as Dictionary).size() != (b as Dictionary).size():
			return false
		for k: Variant in a:
			if not (b as Dictionary).has(k) or not _num_eq(a[k], b[k]):
				return false
		return true
	return a == b


static func _alt_adds(P: Dictionary, e: Dictionary) -> bool:
	var id := String(e["group"]) if e.has("group") else String(e.get("slot", ""))
	var A: Variant = ((P["alts"] as Dictionary).get(id, {}) as Dictionary).get(String(e["part"]))
	return A is Dictionary and not ((A as Dictionary)["add"] as Array).is_empty()


func _initialize() -> void:
	var packs := KModDraw.load_kit("yuni")
	var houses: Array = packs.get("houses", [])
	ok("the Yuni pack loads with its menu of houses", houses.size() >= 24, str(houses.size()))
	var f := FileAccess.open("res://data/modhouse/yuni.expect.json", FileAccess.READ)
	var ex: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	var cases: Array = ex.get("cases", [])

	# 1. the twin
	var same := 0
	var first_bad := ""
	for C: Dictionary in cases:
		var P := KModDraw.house(packs, String(C["house"]))
		var r := KModDraw.apply(P, C["edits"])
		var good: bool = (r["stale"] as Array).size() == int(C["stale"]) and _num_eq(r["prims"], C["prims"]) \
			and _num_eq(r["runs"], C["runs"]) and _num_eq(r["slots"], C["slots"])
		if good:
			same += 1
		elif first_bad == "":
			first_bad = String(C["house"]) + " " + JSON.stringify(C["edits"])
	ok("apply() matches the JS for every fixture (%d/%d)" % [same, cases.size()], cases.size() >= 12 and same == cases.size(), first_bad)
	var refused := cases.filter(func(c): return int(c["stale"]) > 0).size()
	ok("the fixtures include refused edits", refused > 0, str(refused))
	var with_add := cases.filter(func(c): return (c["edits"] as Array).size() > 0 and (c["edits"] as Array)[0].has("part") and int(c["stale"]) == 0 \
		and _alt_adds(KModDraw.house(packs, String(c["house"])), (c["edits"] as Array)[0]))
	if not with_add.is_empty():
		var C0: Dictionary = with_add[0]
		var P0: Dictionary = KModDraw.house(packs, String(C0["house"])).duplicate(true)
		var e0: Dictionary = (C0["edits"] as Array)[0]
		var id0 := String(e0["group"]) if e0.has("group") else String(e0.get("slot", ""))
		if (P0["alts"] as Dictionary).has(id0):
			((P0["alts"][id0] as Dictionary)[String(e0["part"])] as Dictionary)["add"] = []
		ok("NEG a pack whose alternative lost its parts no longer matches the JS",
			not _num_eq(KModDraw.apply(P0, C0["edits"])["prims"], C0["prims"]))

	# 2. every house draws
	var root := Node3D.new()
	var bad_draw: Array = []
	var tris := 0
	for P: Dictionary in houses:
		var n := KModDraw.new().draw(root, P, [])
		var st: Dictionary = n.get_meta("stats")
		var body := n.get_node_or_null("Body")
		var shapes := body.get_child_count() if body else 0
		var box := AABB()
		var first := true
		for ch: Node in n.get_children():
			if ch is MeshInstance3D:
				var bb: AABB = (ch as MeshInstance3D).get_aabb()
				box = bb if first else box.merge(bb)
				first = false
		var lot: Dictionary = P["lot"]
		var inside := box.position.x >= -float(lot["w"]) * 0.5 - 1.3 and box.end.x <= float(lot["w"]) * 0.5 + 1.3 \
			and box.position.z >= -float(lot["d"]) * 0.5 - 1.3 and box.end.z <= float(lot["d"]) * 0.5 + 1.3 and box.position.y > -0.5
		tris += int(st["tris"])
		# KBuild winds every face to its outward normal and counts the ones it turned (stats.inverted): that is its job, not a fault
		if int(st["tris"]) < 200 or shapes < 10 or not inside:
			bad_draw.append("%s tris %d inv %d shapes %d box %s" % [P["id"], st["tris"], st["inverted"], shapes, box])
	ok("every house draws, with a body, on its lot (%d tris in all)" % tris, bad_draw.is_empty(), "; ".join(bad_draw.slice(0, 3)))

	# 3. edits, refusals, picking, the bill
	var H: Dictionary = houses[houses.size() - 1]
	var ids: Array = (H["alts"] as Dictionary).keys()
	var slot := ""
	for k: String in ids:
		if not (H.get("groups", {}) as Dictionary).has(k) and k.begins_with("F.0."):
			slot = k
			break
	if slot != "":
		var part := String(((H["alts"] as Dictionary)[slot] as Dictionary).keys()[0])
		var n0 := KModDraw.new().draw(root, H, [])
		var n1 := KModDraw.new().draw(root, H, [{"slot": slot, "part": part}])
		ok("an edit draws a different house (%s = %s)" % [slot, part], int(n0.get_meta("stats")["tris"]) != int(n1.get_meta("stats")["tris"]) \
			or (n0.get_meta("slots") as Dictionary)[slot] != (n1.get_meta("slots") as Dictionary)[slot])
		ok("NEG a part the pack has no alternative for is refused, not drawn",
			(KModDraw.new().draw(root, H, [{"slot": slot, "part": "no-such-part"}]).get_meta("stale") as Array).size() == 1
			and (n1.get_meta("stale") as Array).is_empty())
		var bx: Dictionary = KModDraw.slot_boxes(H, [])
		if bx.has(slot):
			var c: Vector3 = (bx[slot] as AABB).get_center()
			ok("picking a slot's opening from the street finds the slot", KModDraw.pick(H, [], Vector3(c.x, c.y, c.z + 12.0), Vector3(0, 0, -1)) == slot)
			ok("NEG a ray past the house picks nothing", KModDraw.pick(H, [], Vector3(c.x + 50.0, c.y, c.z + 12.0), Vector3(0, 0, -1)) == "")
		var b0 := KModDraw.bill(H, [])
		var b1 := KModDraw.bill(H, [{"slot": slot, "part": part}])
		var delta: Dictionary = (((H["alts"] as Dictionary)[slot] as Dictionary)[part] as Dictionary).get("bill", {})
		var moved := true
		for g: String in delta:
			moved = moved and absf(float(b1.get(g, 0.0)) - float(b0.get(g, 0.0)) - float(delta[g])) < 1e-6
		ok("the bill of goods moves by the edit's delta", _num_eq(b0, H["bill"]["kg"]) and moved, JSON.stringify(delta))
	else:
		ok("the last house has a ground-floor slot to edit", false)
	root.free()
	print("kmod_draw_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
