extends SceneTree
## Every modular kit drawn natively (godot/krator/modhouse/kmod_draw.gd; core/modhouse/DRAWLIST.md), headless:
##   <godot> --headless --path godot --script res://tests/kmod_kits_test.gd [-- kit,kit]
## The kits are res://data/modhouse/index.json (tools/modhouse/export_drawlists.js writes it): Yuni's frame adapter, the frame
## adapters beside it (the Yuni frontier) and every kit captured through its sealed bundle (tools/modhouse/captured.json).
## For each kit:
## 1. KModDraw.apply, the twin of the JS DL.apply, matches the JS on every fixture of <kit>.expect.json (a captured kit's
##    fixtures keep the count and the two ends of the primitive list).
## 2. Every house in the pack draws: triangles, a body with shapes, within its lot and above the ground.
## 3. An edit draws a different house, and a part the pack has no alternative for is refused.
## Negatives: a captured pack whose shapes are gone draws nothing of them; a fixture with one primitive moved does not match.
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


## a fixture's prims: the whole list (a frame kit) or {n, head, tail} (a captured kit)
static func _prims_match(got: Array, want: Variant) -> bool:
	if want is Array:
		return _num_eq(got, want)
	var w: Dictionary = want
	var n := int(w["n"])
	if got.size() != n:
		return false
	var head: Array = w["head"]
	var tail: Array = w["tail"]
	return _num_eq(got.slice(0, head.size()), head) and _num_eq(got.slice(n - tail.size(), n), tail)


func _kit(kit: String, root: Node3D) -> void:
	var packs := KModDraw.load_kit(kit)
	var houses: Array = packs.get("houses", [])
	ok("%s: the pack loads with its houses" % kit, houses.size() >= 1, str(houses.size()))
	if houses.is_empty():
		return
	var f := FileAccess.open("res://data/modhouse/" + kit + ".expect.json", FileAccess.READ)
	var ex: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	var cases: Array = ex.get("cases", [])
	var same := 0
	var first_bad := ""
	for C: Dictionary in cases:
		var P := KModDraw.house(packs, String(C["house"]))
		var r := KModDraw.apply(P, C["edits"])
		var good: bool = (r["stale"] as Array).size() == int(C["stale"]) and _prims_match(r["prims"], C["prims"]) \
			and _num_eq(r["runs"], C["runs"]) and _num_eq(r["slots"], C["slots"])
		if good:
			same += 1
		elif first_bad == "":
			first_bad = String(C["house"]) + " " + JSON.stringify(C["edits"])
	ok("%s: apply() matches the JS on every fixture (%d/%d)" % [kit, same, cases.size()], cases.size() >= 2 and same == cases.size(), first_bad)

	var bad: Array = []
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
		var lot: Dictionary = P.get("lot", {})
		# a margin of 4 m, or 40% of the lot: Zeijani's carved houses run back into the rock behind their lot
		var lw := float(lot.get("w", 40.0))
		var ld := float(lot.get("d", 40.0))
		var hw := lw * 0.5 + maxf(4.0, lw * 0.4)
		var hd := ld * 0.5 + maxf(4.0, ld * 0.4)
		var inside := box.position.x >= -hw and box.end.x <= hw and box.position.z >= -hd and box.end.z <= hd and box.position.y > -12.0
		tris += int(st["tris"])
		if int(st["tris"]) < 40 or shapes < 1 or not inside:
			bad.append("%s tris %d shapes %d box %s lot %s" % [P["id"], st["tris"], shapes, box, lot])
		n.free()
	ok("%s: every house draws, with a body, on its lot (%d houses, %d tris)" % [kit, houses.size(), tris], bad.is_empty(), "; ".join(bad.slice(0, 2)))

	var H: Dictionary = houses[0]
	var slot := ""
	for k: String in (H["alts"] as Dictionary).keys():
		var A0: Dictionary = ((H["alts"] as Dictionary)[k] as Dictionary).values()[0]
		if not (H.get("groups", {}) as Dictionary).has(k) and not ((A0["add"] as Array).is_empty() and (A0["del"] as Array).is_empty()):
			slot = k
			break
	if slot == "":
		ok("%s: the first house has a slot whose edit changes its drawing" % kit, false)
		return
	var part := String(((H["alts"] as Dictionary)[slot] as Dictionary).keys()[0])
	var n0 := KModDraw.new().draw(root, H, [])
	var n1 := KModDraw.new().draw(root, H, [{"slot": slot, "part": part}])
	ok("%s: an edit draws a different house (%s = %s)" % [kit, slot, part], int(n0.get_meta("stats")["tris"]) != int(n1.get_meta("stats")["tris"]) \
		or (n0.get_meta("slots") as Dictionary)[slot] != (n1.get_meta("slots") as Dictionary)[slot])
	ok("%s: NEG a part with no alternative is refused, not drawn" % kit,
		(KModDraw.new().draw(root, H, [{"slot": slot, "part": "no-such-part"}]).get_meta("stale") as Array).size() == 1
		and (n1.get_meta("stale") as Array).is_empty())
	if not (H.get("lib", {}) as Dictionary).is_empty():
		var P2 := H.duplicate()
		P2["lib"] = {}
		var n2 := KModDraw.new().draw(root, P2, [])
		ok("%s: NEG with its shapes gone the house draws only what is not a shape" % kit,
			int(n2.get_meta("stats")["tris"]) < int(n0.get_meta("stats")["tris"]) / 4)
	for c: Node in root.get_children():
		c.free()


func _initialize() -> void:
	var f := FileAccess.open("res://data/modhouse/index.json", FileAccess.READ)
	var idx: Dictionary = JSON.parse_string(f.get_as_text()) if f else {}
	var kits: Array = idx.get("kits", [])
	var only := ""
	for a: String in OS.get_cmdline_user_args():
		only = a
	if only != "":
		kits = only.split(",")
	ok("the index lists the kits", kits.size() >= 2, str(kits.size()))
	var root := Node3D.new()
	for k: Variant in kits:
		_kit(String(k), root)
	# NEG: a fixture with one primitive moved does not match
	var P := KModDraw.house(KModDraw.load_kit("yuni"), "yu_mod_poor#0")
	if not P.is_empty():
		var r := KModDraw.apply(P, [])
		var moved: Array = (r["prims"] as Array).duplicate(true)
		if not moved.is_empty() and (moved[0] as Dictionary).has("p"):
			(moved[0]["p"] as Array)[0] = float(moved[0]["p"][0]) + 0.5
		ok("NEG a fixture with one primitive moved does not match", not _prims_match(r["prims"], moved))
	root.free()
	print("kmod_kits_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
