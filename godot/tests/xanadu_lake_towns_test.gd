extends SceneTree
## The twenty lake towns as the page lays them (settlements/xanadu-lake MC3: tools/export_godot_lake_towns.js), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_lake_towns_test.gd
##   (add '--' --town=<key> for one town)
## Needs the lake pack (godot/data/xanadu-lake/kits/, git-ignored: settlements/xanadu-lake/README.md, "The modular houses").
## For every town of the twenty, each check with a negative:
##   - it stands on the page's ground (the f32 grid loaded, not the stand-in profile);
##   - it draws the page's lots, every one (its lot count is towns.json's);
##   - every lot's exact pack entry is there (<kit>:<key>#v, no #0 fallback, no massing box): the modular houses' menu entries
##     <key>~<tag>#v, the Orders' temples, the fixed pieces;
##   - every floor on its ground: a lot's floor within FLOOR_TOL of the ground under its middle, or on its plinth (at most PLINTH_MAX
##     over the lowest ground round it: xsphere/xs_lake_plinths.gd) (a water piece's deck over the
##     lake instead);
##   - the page's ways (roads, lanes) drawn, one strip each;
##   - the lake's temple of an Order, when the town holds one, is a lot of the temples' pack with its Order.

const FLOOR_TOL := 6.0
const PLINTH_MAX := 14.0      # a house over its ground stands on its plinth (xsphere/xs_lake_plinths.gd), at most this over its lowest ground
const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var only := ""


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  (", detail, ")")


## a check that must fail on the fault and pass on the fix
func neg(name: String, check: Callable, fault: Variant, fix: Variant) -> void:
	var f := bool(check.call(fault))
	var g := bool(check.call(fix))
	ok(name + " (fails the fault, passes the fix)", (not f) and g, "fault %s, fix %s" % [str(f), str(g)])


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			only = a.substr(7)
	scene = (load("res://xanadu_lake_town.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	_run()
	print("\n=== xanadu_lake_towns_test: %d passed, %d failed ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true


func _missing(city: KratorMultikitCity, lots: Array) -> Array:
	var out := []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var parsed := KratorKits.parse_key(str(L.get("key", "")), str(L.get("kit", "xanadu")))
		var pid := str(parsed["qkey"]) + "#" + str(int(L.get("v", 0)))
		if not city.protos.has(pid):
			out.append(pid)
	return out


func _off_ground(lots: Array) -> Array:
	var out := []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("water", false)):
			continue
		var g := float(scene.call("height_at", float(L["x"]), float(L["z"])))
		# over its ground: a plinth fills under it (built for every lot whose floor stands over its lowest ground), up to PLINTH_MAX
		var y := float(L["y"])
		if y - g > FLOOR_TOL:
			var lo := XsLakePlinths.ground_min(Callable(scene, "height_at"), float(L["x"]), float(L["z"]), float(L["w"]), float(L["d"]), float(L.get("ry", 0.0)))
			if y - lo <= PLINTH_MAX:
				continue
		if absf(y - g) > FLOOR_TOL:
			out.append("%s %s %.1f m" % [str(L.get("id", "")), str(L.get("key", "")), float(L["y"]) - g])
	return out


## primitive meshes (cylinder, sphere, capsule, box) under the plants' and the people's roots, or a whole node when given one
func _stand_ins(n: Node) -> Array:
	var out := []
	var roots: Array = []
	if n == scene:
		for p: String in ["LakeTownWorld/FloraRoot", "LakeTownWorld/PeopleRoot", "LakeTownWorld/LakeTownFlora"]:
			var r := n.get_node_or_null(p)
			if r != null:
				roots.append(r)
	else:
		roots.append(n)
	var stack: Array = roots.duplicate()
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		var m: Mesh = null
		if c is MeshInstance3D:
			m = (c as MeshInstance3D).mesh
		elif c is MultiMeshInstance3D and (c as MultiMeshInstance3D).multimesh != null:
			m = (c as MultiMeshInstance3D).multimesh.mesh
		if m is CylinderMesh or m is SphereMesh or m is CapsuleMesh or m is BoxMesh:
			out.append(str(c.name))
		stack.append_array(c.get_children())
	return out


func _run() -> void:
	var doc: Dictionary = KData.read_json("res://data/xanadu-lake/towns.json")
	var keys: Array = []
	for t_v: Variant in (doc.get("towns", []) as Array):
		var t: Dictionary = t_v
		if (t.get("lots", []) as Array).is_empty():
			continue
		if only == "" or str(t["key"]) == only:
			keys.append(str(t["key"]))
	ok("towns.json lays the twenty lake towns (the page's lots)", only != "" or keys.size() == 20, "%d" % keys.size())
	var first := true
	for key: String in keys:
		var want: Dictionary = {}
		for t_v: Variant in (doc["towns"] as Array):
			if str((t_v as Dictionary)["key"]) == key:
				want = t_v
		var loaded := bool(scene.call("load_town", key))
		var s: Dictionary = scene.get("stats")
		var city: KratorMultikitCity = scene.get("town_city")
		var lots: Array = scene.get("town_lots")
		var n := (want.get("lots", []) as Array).size()
		ok("%s: loads on the page's ground" % key, loaded and bool(s.get("page_ground", false)), str(s.get("page_ground", false)))
		ok("%s: draws the page's %d lots" % [key, n], int(s.get("page_lots", 0)) == n and lots.size() == n, "%d" % int(s.get("page_lots", 0)))
		var miss := _missing(city, lots)
		ok("%s: every lot's exact pack entry (%d lots, %d massing, kit dir %s)" % [key, lots.size(), int(s.get("massing_lots", 0)), str(s.get("kit_dir", ""))],
			miss.is_empty() and int(s.get("massing_lots", 0)) == 0, "%d missing, first %s" % [miss.size(), str(miss.slice(0, 3))])
		var off := _off_ground(lots)
		ok("%s: every floor on its ground (within %.0f m)" % [key, FLOOR_TOL], off.is_empty(), "%d, first %s" % [off.size(), str(off.slice(0, 3))])
		var nw := (want.get("ways", []) as Array).size()
		ok("%s: the page's %d ways drawn on the ground" % [key, nw], nw > 0 and int(s.get("street_ways", 0)) == nw, "%d ways drawn, in %d strips" % [int(s.get("street_ways", 0)), int(s.get("street_strips", 0))])
		# NO STAND-INS (the owner, 2026-12-08): the plants are the Xanadu flora library's, no primitive tree or figure anywhere
		var fl: Node = scene.get("flora")
		if fl != null:
			fl.call("settle")
		var fc: Dictionary = fl.get("counts") if fl != null else {}
		ok("%s: the plants are the flora library's (%d trees, %d clusters)" % [key, int(fc.get("trees", 0)), int(fc.get("clusters", 0))],
			fl != null and int(fc.get("trees", 0)) > 0 and int(fc.get("clusters", 0)) > 0)
		var prim := _stand_ins(scene)
		ok("%s: no stand-in primitive (tree, shrub or figure) in the plants or the people" % key, prim.is_empty() and int(s.get("box_npcs_vis", 0)) == 0, str(prim.slice(0, 3)))
		if first:
			var fake := Node3D.new()
			var mi := MeshInstance3D.new()
			mi.mesh = CylinderMesh.new()
			fake.add_child(mi)
			neg("%s: ...its negative: a cylinder tree is caught" % key, func(n: Node) -> bool: return _stand_ins(n).is_empty(), fake, Node3D.new())
		var te: Variant = want.get("temple", null)
		if te is Dictionary:
			var order := str((te as Dictionary).get("order", ""))
			var has := false
			for L_v: Variant in lots:
				var L: Dictionary = L_v
				if str(L.get("order", "")) == order and str(L.get("kit", "")) == "xanadu-temples":
					has = true
			ok("%s: the lake's %s temple is a lot of the temples' pack" % [key, order], has)
		if first and not lots.is_empty():
			first = false
			var bad: Dictionary = (lots[0] as Dictionary).duplicate()
			bad["key"] = "xa_mod_poor~arcade+dyer+small"
			neg("%s: ...its negative: a lot naming an entry the pack lacks is caught" % key, func(L: Array) -> bool: return _missing(city, L).is_empty(), [bad], [lots[0]])
			var sunk: Dictionary = (lots[0] as Dictionary).duplicate()
			sunk["y"] = float(sunk["y"]) - 20.0
			sunk.erase("water")
			var fine: Dictionary = sunk.duplicate()
			fine["y"] = float(scene.call("height_at", float(fine["x"]), float(fine["z"])))
			neg("%s: ...its negative: a floor sunk 20 m is caught" % key, func(L: Array) -> bool: return _off_ground(L).is_empty(), [sunk], [fine])
			var high: Dictionary = fine.duplicate()
			high["y"] = float(high["y"]) + 30.0
			neg("%s: ...its negative: a floor 30 m up, past any plinth, is caught" % key, func(L: Array) -> bool: return _off_ground(L).is_empty(), [high], [fine])
