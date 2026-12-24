# The buildings' occluders (krator/occluders.gd, BUILDINGS; FEATURE-GAP-2026-12-21 "occlusion culling"). Headless, on
# footprints, prototypes and lots made here: a building's occluder lies strictly inside its footprint and under its
# eave, small and open buildings make none, a town's are merged per chunk, the eye's nearness leaves one out, and a
# removed building's goes. Each group has a negative.
#   godot --headless --path godot --script res://tests/occluders/building_occluders_test.gd     exits 0 when every check passes
extends SceneTree

const INSET := 0.3
var fails := 0
var passes := 0
var _done := false


func ok(c: bool, m: String) -> void:
	print(("ok   " if c else "FAIL ") + m)
	if c:
		passes += 1
	else:
		fails += 1


func _rect(w: float, d: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-w * 0.5, -d * 0.5), Vector2(w * 0.5, -d * 0.5), Vector2(w * 0.5, d * 0.5), Vector2(-w * 0.5, d * 0.5)])


# how far inside the polygon a point lies: its distance to the nearest edge, negative when it is outside (even-odd)
func _depth(p: Vector2, poly: PackedVector2Array) -> float:
	var inside := false
	var best := INF
	var n := poly.size()
	for k in n:
		var a := poly[k]
		var b := poly[(k + 1) % n]
		if (a.y > p.y) != (b.y > p.y) and p.x < a.x + (b.x - a.x) * (p.y - a.y) / (b.y - a.y):
			inside = not inside
		var ab := b - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best if inside else -best


# the inside check: every vertex of the occluder at least `margin` inside the footprint, at least `margin` under the
# eave and not under the base. `xf` carries the occluder's vertices back into the building's frame
func _inside(verts: PackedVector3Array, foot: PackedVector2Array, y0: float, eave: float, margin: float, xf := Transform3D.IDENTITY) -> bool:
	if verts.is_empty():
		return false
	var inv := xf.affine_inverse()
	for v in verts:
		var p := inv * v
		if _depth(Vector2(p.x, p.z), foot) < margin - 1e-3 or p.y > eave - margin + 1e-3 or p.y < y0 - 1e-3:
			return false
	return true


func _lot(id: String, key: String, x: float, z: float, ry := 0.0, extra := {}) -> Dictionary:
	var L := {"id": id, "key": key, "x": x, "y": 2.0, "z": z, "ry": ry}
	L.merge(extra)
	return L


func _process(_dt: float) -> bool:
	if _done:
		return true
	_done = true
	KratorOccluders.buildings_force = 1

	# ---- one building: a rectangle 10 m by 8 m, its eave at 6 m
	var foot := _rect(10.0, 8.0)
	var s := KratorOccluders.building_solid(foot, 0.0, 6.0)
	var sv: PackedVector3Array = s["v"]
	ok(str(s["why"]) == "" and _inside(sv, foot, 0.0, 6.0, INSET), "a rectangle's occluder lies %.1f m inside its footprint and under its eave (top at %.2f m)" % [INSET, float(s["y1"])])
	ok(int(s["tris"]) == 10 and sv.size() == 8, "it is four walls and a top: %d triangles on %d vertices" % [int(s["tris"]), sv.size()])
	var s0 := KratorOccluders.building_solid(foot, 0.0, 6.0, {"inset": 0.0})
	ok(str(s0["why"]) == "" and not _inside(s0["v"], foot, 0.0, 6.0, INSET) and not _inside(s0["v"], foot, 0.0, 6.0, 0.01),
		"negative: an occluder with no inset fails the inside check (it stands on the footprint's line and at the eave)")
	var grown := PackedVector3Array()
	for v in sv:
		grown.append(Vector3(v.x * 1.1, v.y, v.z * 1.1))
	ok(not _inside(grown, foot, 0.0, 6.0, INSET), "negative: the same occluder a tenth wider fails it too")

	# ---- its own node: a box for a rectangle, turned with the building; an array for an L
	var holder := Node3D.new()
	var xf := Transform3D(Basis(Vector3.UP, 0.7), Vector3(40.0, 3.0, -12.0))
	var one := KratorOccluders.building(holder, foot, 0.0, 6.0, xf)
	var one_n := one["node"] as OccluderInstance3D
	var box: BoxOccluder3D = (one_n.occluder as BoxOccluder3D) if one_n != null else null
	var box_ok := box != null and box.size.is_equal_approx(Vector3(10.0 - 2.0 * INSET, 6.0 - INSET, 8.0 - 2.0 * INSET))
	if box_ok:
		var corners := PackedVector3Array()
		for cx: float in [-0.5, 0.5]:
			for cy: float in [-0.5, 0.5]:
				for cz: float in [-0.5, 0.5]:
					corners.append(one_n.transform * (box.size * Vector3(cx, cy, cz)))
		box_ok = _inside(corners, foot, 0.0, 6.0, INSET, xf)
	ok(box_ok, "a rectangle's own node is a BoxOccluder3D, %s, inside the turned building" % [str(box.size) if box != null else "none"])
	var ell := PackedVector2Array([Vector2(0, 0), Vector2(14, 0), Vector2(14, 6), Vector2(6, 6), Vector2(6, 12), Vector2(0, 12)])
	var two := KratorOccluders.building(holder, ell, 0.0, 5.0, xf)
	var arr: ArrayOccluder3D = ((two["node"] as OccluderInstance3D).occluder as ArrayOccluder3D) if two["node"] != null else null
	var en := arr.vertices.size() / 2 if arr != null else 0
	ok(arr != null and en >= 6 and int(two["tris"]) == 3 * en - 2 and arr.indices.size() == int(two["tris"]) * 3 and _inside(arr.vertices, ell, 0.0, 5.0, INSET),
		"an L's is an ArrayOccluder3D inside the L: %d triangles on a %d-cornered outline (its walls and its top)" % [int(two["tris"]), en])
	var ell_cw := ell.duplicate()
	ell_cw.reverse()
	var s_cw := KratorOccluders.building_solid(ell_cw, 0.0, 5.0)
	ok(str(s_cw["why"]) == "" and _inside(s_cw["v"], ell, 0.0, 5.0, INSET), "the same L wound the other way is pulled in, not out")
	holder.free()

	# ---- what makes none
	ok(str(KratorOccluders.building_solid(_rect(3.2, 3.2), 0.0, 6.0)["why"]) == "small" and str(KratorOccluders.building_solid(_rect(20.0, 3.4), 0.0, 6.0)["why"]) == "small",
		"a hut 3.2 m square and a wall 3.4 m thick make none (small)")
	ok(str(KratorOccluders.building_solid(foot, 0.0, 2.2)["why"]) == "low" and str(KratorOccluders.building_solid(foot, 0.0, 6.0, {"open": true})["why"]) == "open",
		"nor a building 2.2 m to its eave (low), nor one flagged open")
	ok(str(KratorOccluders.building_solid(_rect(4.4, 4.8), 0.0, 3.0)["why"]) == "", "negative: a house 4.4 by 4.8 m, 3 m to its eave, does make one")
	var house := {"surfaces": [{"tris": 900, "glass": false}, {"tris": 60, "glass": true}], "meta": {"name": "Merchant house", "w": 10.0, "d": 8.0,
		"lighting": {"enclosed": true, "interiorBox": [-4.6, 0.2, -3.6, 4.6, 5.4, 3.6], "portals": [{"kind": "door", "w": 1.2, "h": 2.2}, {"kind": "window", "w": 1.0, "h": 1.2}]}}}
	var stall := {"surfaces": [{"tris": 200}], "meta": {"name": "Stall", "lighting": {"enclosed": false}}}
	var named := {"surfaces": [{"tris": 200}], "meta": {"name": "Ruined hall", "lighting": {"enclosed": true, "interiorBox": [-5, 0, -5, 5, 5, 5]}}}
	var arch := {"surfaces": [{"tris": 200}], "meta": {"name": "Hall", "lighting": {"enclosed": true, "interiorBox": [-5, 0, -5, 5, 5, 5], "portals": [{"kind": "arch", "w": 3.0, "h": 3.5}]}}}
	var glassy := {"surfaces": [{"tris": 300, "glass": false}, {"tris": 200, "glass": true}], "meta": {"name": "Hall", "lighting": {"enclosed": true, "interiorBox": [-5, 0, -5, 5, 5, 5]}}}
	var windows: Array = []
	for k in 40:
		windows.append({"kind": "window", "w": 1.6, "h": 2.0})
	var airy := {"surfaces": [{"tris": 300}], "meta": {"name": "Hall", "lighting": {"enclosed": true, "interiorBox": [-5, 0, -5, 5, 5, 5], "portals": windows}}}
	var court := {"surfaces": [{"tris": 800}], "meta": {"name": "Court house", "rooms": [
		{"name": "hall", "box": [-9, 0, -6, -1, 4, 6], "enclosed": true}, {"name": "yard", "box": [-1, 0, -6, 5, 4, 6], "enclosed": false},
		{"name": "store", "box": [5, 0, -6, 9, 4, 6], "enclosed": true}]}}
	var hs := KratorOccluders.proto_solids(house, "k:house#0")
	ok((hs["boxes"] as Array).size() == 1 and (hs["boxes"][0] as AABB).is_equal_approx(AABB(Vector3(-4.6, 0.2, -3.6), Vector3(9.2, 5.2, 7.2))), "an enclosed piece's solid range is its interior box")
	ok(str(KratorOccluders.proto_solids(stall, "k:stall#0")["why"]) == "open" and str(KratorOccluders.proto_solids(named, "k:hall_b#0")["why"]) == "open" and str(KratorOccluders.proto_solids(house, "k:marketStall#0")["why"]) == "open",
		"an unenclosed piece, one named a ruin and one keyed a stall make none (open)")
	ok(str(KratorOccluders.proto_solids(arch, "k:hall#0")["why"]) == "openings" and str(KratorOccluders.proto_solids(airy, "k:hall#0")["why"]) == "openings" and str(KratorOccluders.proto_solids(glassy, "k:hall#0")["why"]) == "glass",
		"nor one with a 3 m arch, one whose walls are a third windows (openings), one two fifths glass (glass)")
	var cs: Array = KratorOccluders.proto_solids(court, "k:court#0")["boxes"]
	ok(cs.size() == 2 and (cs[0] as AABB).end.x <= -1.0 + 1e-4 and (cs[1] as AABB).position.x >= 5.0 - 1e-4, "a piece round a courtyard gives its two enclosed rooms only, not the yard")
	ok(KratorOccluders.open_name("xa_gate_2") and KratorOccluders.open_name("marketStalls") and not KratorOccluders.open_name("architect_house") and not KratorOccluders.open_name("monarch_hall"),
		"negative: names are read by whole words (an architect's house is not an arch)")

	# ---- a plan: chunks of 64 m, the house six times (one of them small-scaled out by a flag), a stall, a massing box
	var protos := {"k:house#0": house, "k:stall#0": stall, "k:court#0": court}
	var batches := {
		"k:house#0": [_lot("h1", "house", 10.0, 10.0), _lot("h2", "house", 30.0, 12.0, 1.1), _lot("h3", "house", 50.0, 40.0, -0.4),
			_lot("h4", "house", 90.0, 20.0, 0.3), _lot("h5", "house", 100.0, 50.0, 2.0), _lot("h6", "house", 20.0, 50.0, 0.0, {"ruin": true})],
		"k:stall#0": [_lot("s1", "stall", 15.0, 20.0), _lot("s2", "stall", 95.0, 30.0)],
		"k:court#0": [_lot("c1", "court", 110.0, 10.0, 0.5)],
	}
	var massing := [_lot("m1", "unknown", 40.0, 20.0, 0.2, {"w": 8.0, "d": 7.0, "h": 5.0}), _lot("m2", "unknown", 45.0, 5.0, 0.0, {"w": 2.5, "d": 2.5, "h": 5.0})]
	var root := Node3D.new()
	root.name = "MultikitCity"
	var r := KratorOccluders.plan_buildings(root, protos, batches, massing, 64.0)
	var hold := root.get_node_or_null("BuildingOccluders")
	# chunk 0,0: h1 h2 h3 m1 (4 boxes); chunk 1,0: h4 h5 and the court's two rooms (4 boxes)
	ok(hold != null and hold.get_child_count() == 2 and int(r["nodes"]) == 2 and int(r["boxes"]) == 8 and int(r["buildings"]) == 7,
		"a plan's occluders are two nodes for its two chunks: %d boxes of %d buildings" % [int(r["boxes"]), int(r["buildings"])])
	var st := KratorOccluders.chunk_stats(root)
	var c00: ArrayOccluder3D = ((hold.get_node("c0_0") as OccluderInstance3D).occluder as ArrayOccluder3D) if hold != null else null
	ok(c00 != null and c00.indices.size() / 3 == 40 and c00.vertices.size() == 32 and int(st["c0_0"]["tris"]) == 40 and int(st["c1_0"]["tris"]) == 40 and int(r["tris"]) == 80,
		"each chunk's merged occluder is 40 triangles (four boxes of ten), as its counter says")
	var sk: Dictionary = r["skipped"]
	ok(int(sk.get("open", 0)) == 3 and int(sk.get("small", 0)) == 1, "skipped: the two stalls and the ruined lot (open %d), the 2.5 m box (small %d)" % [int(sk.get("open", 0)), int(sk.get("small", 0))])
	var all_in := c00 != null
	if all_in:
		var hbox := _rect(9.2, 7.2)
		var lots: Array = [batches["k:house#0"][0], batches["k:house#0"][1], batches["k:house#0"][2]]
		for li in 3:
			var L: Dictionary = lots[li]
			var lxf := Transform3D(Basis(Vector3.UP, float(L["ry"])), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
			if not _inside(c00.vertices.slice(li * 8, li * 8 + 8), hbox, 0.2, 5.4, INSET, lxf):
				all_in = false
		var mxf := Transform3D(Basis(Vector3.UP, 0.2), Vector3(40.0, 2.0, 20.0))
		if not _inside(c00.vertices.slice(24, 32), _rect(8.0, 7.0), 0.0, 5.0, INSET, mxf):
			all_in = false
	ok(all_in, "each merged box lies inside its own turned lot's solid range, the massing box inside its box")
	ok(not _inside(c00.vertices.slice(0, 8), _rect(9.2, 7.2), 0.2, 5.4, INSET, Transform3D(Basis(Vector3.UP, 0.5), Vector3(10.0, 2.0, 10.0))),
		"negative: against the lot turned half a radian the first box is not inside")
	var tot := KratorOccluders.building_totals()
	ok(int(tot["towns"]) == 1 and int(tot["nodes"]) == 2 and int(tot["boxes"]) == 8 and int(tot["tris"]) == 80, "the counter for the perf tests: %s" % JSON.stringify(tot))
	ok(str(KratorOccluders.plan_buildings(root, protos, batches, massing, 64.0)["why"]) == "has one" and root.get_child_count() == 1, "a second call adds nothing")

	# ---- the eye: in h1, its box is left out; away again, it is back
	var n_in := KratorOccluders.update_buildings(root, Vector3(10.0, 3.5, 10.0))
	var st_in := KratorOccluders.chunk_stats(root)
	ok(n_in == 1 and int(st_in["c0_0"]["tris"]) == 30 and int(st_in["c0_0"]["near_off"]) == 1 and int(st_in["c1_0"]["tris"]) == 40,
		"the eye standing in a house: its box is out of its chunk's occluder (30 triangles), the other chunk untouched")
	var n_edge := KratorOccluders.update_buildings(root, Vector3(10.0, 3.5, 10.0 - 3.3 - KratorOccluders.B_NEAR_M - 1.0))
	ok(n_edge == 0 and int(KratorOccluders.chunk_stats(root)["c0_0"]["tris"]) == 30, "one metre past the near distance it stays out (the hysteresis)")
	var n_out := KratorOccluders.update_buildings(root, Vector3(10.0, 3.5, -60.0))
	ok(n_out == 1 and int(KratorOccluders.chunk_stats(root)["c0_0"]["tris"]) == 40, "well away, it is back (40 triangles)")
	ok(KratorOccluders.update_buildings(root, Vector3(4000.0, 0.0, 4000.0)) == 0, "negative: an eye far from the town rebuilds nothing")

	# ---- removal: a lot burnt (by id), a lot swapped out (by its place), a chunk's last
	ok(KratorOccluders.remove_building(root, "h2") == 1 and int(KratorOccluders.chunk_stats(root)["c0_0"]["tris"]) == 30 and int(KratorOccluders.chunk_stats(root)["c0_0"]["total"]) == 3,
		"a removed building's box goes from its chunk (30 triangles)")
	ok(KratorOccluders.remove_building(root, "h2") == 0 and KratorOccluders.remove_building(root, "nobody") == 0, "negative: removing it again, or a lot the town has not, removes nothing")
	ok(KratorOccluders.remove_building_at(root, Vector3(50.0, 2.0, 40.0)) == 1 and KratorOccluders.remove_building_at(root, Vector3(51.0, 2.0, 40.0)) == 0,
		"a lot found by where it stands goes too; a place a metre off finds none")
	var scene := Node3D.new()
	scene.add_child(root)
	ok(KratorOccluders.remove_building(scene, "c1") == 2 and int(KratorOccluders.chunk_stats(root)["c1_0"]["tris"]) == 20, "from a node over the town: the court's two rooms go together")
	var c10 := hold.get_node("c1_0")
	var gone := KratorOccluders.remove_building(root, "h4") + KratorOccluders.remove_building(root, "h5")
	ok(gone == 2 and not is_instance_valid(c10) and hold.get_child_count() == 1 and not KratorOccluders.chunk_stats(root).has("c1_0"), "a chunk's last building removed: its occluder node is freed")
	tot = KratorOccluders.building_totals()
	ok(int(tot["nodes"]) == 1 and int(tot["boxes"]) == 2 and int(tot["tris"]) == 20, "the counter follows: %s" % JSON.stringify(tot))

	# ---- the chunk unloads: the town's root freed, and its occluders with it
	var c00_node := hold.get_node("c0_0")
	scene.free()
	tot = KratorOccluders.building_totals()
	ok(not is_instance_valid(hold) and not is_instance_valid(c00_node) and int(tot["towns"]) == 0 and int(tot["tris"]) == 0, "the town freed: its occluders are freed with it and the counter is empty")

	# ---- the switch
	KratorOccluders.buildings_force = 0
	var off_root := Node3D.new()
	var r_off := KratorOccluders.plan_buildings(off_root, protos, batches, massing, 64.0)
	var r_one := KratorOccluders.building(off_root, foot, 0.0, 6.0)
	ok(str(r_off["why"]) == "off" and r_one["node"] == null and off_root.get_child_count() == 0 and not KratorOccluders.building_totals()["on"], "switched off (--no-building-occluders): none are made")
	KratorOccluders.buildings_force = 1
	var r_plan_off := KratorOccluders.plan_buildings(off_root, protos, batches, massing, 64.0, {"occluders": false})
	ok(str(r_plan_off["why"]) == "off" and off_root.get_child_count() == 0, "a plan that says occluders: false makes none")
	var r_static := KratorOccluders.plan_buildings(off_root, protos, batches, massing, 0.0)
	var st_s := KratorOccluders.chunk_stats(off_root)
	ok(int(r_static["nodes"]) == 2 and int(r_static["boxes"]) == 8 and int(st_s["c0_0"]["tris"]) == 50 and int(st_s["c1_0"]["tris"]) == 30,
		"negative: switched on, an unchunked town makes them in its own %d m cells (50 and 30 triangles)" % int(KratorOccluders.B_CHUNK_M))
	off_root.free()
	KratorOccluders.buildings_force = -1

	print("RESULT pass=%d fail=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
