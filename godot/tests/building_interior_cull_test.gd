extends SceneTree
## Headless verification of:
##   1. IndoorSplit 3-way split ("ex" exterior, "in" windowed rooms, "blind" windowless rooms)
##   2. KratorMultikitCity & XaFurnish zero-draw windowless room culling outside, activation on PC / flying-camera entry,
##      and Dollhouse Cutaway mode peeling exterior shells & revealing all rooms
##   3. XsLakeTownsMount._strip strict exterior -> windowed interior -> furniture staged load ordering
##   4. Extended mid-far tree LOD reach (XaFlora.tree_r() = 2550 m, KLPlantSwap.imp_r() = 440 m)

const IndoorSplit := preload("res://krator/indoor_split.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")
const XaFlora := preload("res://xanadu/xa_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

var _fails := 0


func _check(cond: bool, msg: String) -> void:
	if not cond:
		push_error("FAIL: " + msg)
		print("FAIL: " + msg)
		_fails += 1
	else:
		print("PASS: " + msg)


static func _append_quad(V: PackedVector3Array, N: PackedVector3Array, IX: PackedInt32Array,
		a: Vector3, b: Vector3, c: Vector3, d: Vector3, nrm: Vector3) -> void:
	var base := V.size()
	V.append_array(PackedVector3Array([a, b, c, d]))
	N.append_array(PackedVector3Array([nrm, nrm, nrm, nrm]))
	IX.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))


static func _synthetic_two_room_arrays() -> Array:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var IX := PackedInt32Array()
	# Outer roof (facing up +Y at y = 3.4) -> exterior ("ex")
	_append_quad(V, N, IX, Vector3(-6, 3.4, -3), Vector3(6, 3.4, -3), Vector3(6, 3.4, 3), Vector3(-6, 3.4, 3), Vector3.UP)
	# Outer front wall (facing +Z at z = 3.2) -> exterior ("ex")
	_append_quad(V, N, IX, Vector3(-6, 0, 3.2), Vector3(6, 0, 3.2), Vector3(6, 3.4, 3.2), Vector3(-6, 3.4, 3.2), Vector3(0, 0, 1))
	# Room A (x: -5.5..-0.2, z: -2.6..2.6, y: 0..3.0, HAS window at x=-3, z=2.6): indoor floor & ceiling
	_append_quad(V, N, IX, Vector3(-5.2, 0.05, -2.4), Vector3(-0.5, 0.05, -2.4), Vector3(-0.5, 0.05, 2.4), Vector3(-5.2, 0.05, 2.4), Vector3.UP)
	_append_quad(V, N, IX, Vector3(-5.2, 2.95, 2.4), Vector3(-0.5, 2.95, 2.4), Vector3(-0.5, 2.95, -2.4), Vector3(-5.2, 2.95, -2.4), Vector3.DOWN)
	# Room B (x: 0.2..5.5, z: -2.6..2.6, y: 0..3.0, NO windows, only interior door): indoor floor, inner wall & ceiling -> "blind"
	_append_quad(V, N, IX, Vector3(0.5, 0.05, -2.4), Vector3(5.2, 0.05, -2.4), Vector3(5.2, 0.05, 2.4), Vector3(0.5, 0.05, 2.4), Vector3.UP)
	_append_quad(V, N, IX, Vector3(0.5, 2.95, 2.4), Vector3(5.2, 2.95, 2.4), Vector3(5.2, 2.95, -2.4), Vector3(0.5, 2.95, -2.4), Vector3.DOWN)
	_append_quad(V, N, IX, Vector3(5.45, 0.1, -2.4), Vector3(5.45, 2.9, -2.4), Vector3(5.45, 2.9, 2.4), Vector3(5.45, 0.1, 2.4), Vector3(-1, 0, 0))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = IX
	return arr


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	# 1. IndoorSplit 3-way classification
	var pmeta := {
		"rooms": [
			{"name": "front_windowed", "box": [-5.5, 0.0, -2.6, -0.2, 3.0, 2.6], "enclosed": true},
			{"name": "back_blind", "box": [0.2, 0.0, -2.6, 5.5, 3.0, 2.6], "enclosed": true},
		],
		"lighting": {
			"enclosed": true,
			"portals": [
				{"kind": "window", "pos": [-3.0, 1.1, 2.6], "w": 1.2, "h": 1.3, "yaw": 0.0},
				{"kind": "door", "pos": [0.0, 0.0, 0.0], "w": 0.9, "h": 2.1, "yaw": 1.57},
			],
		},
	}
	var ctx := IndoorSplit.plan(pmeta, false)
	var arr := _synthetic_two_room_arrays()
	IndoorSplit.prepare(ctx, [arr])
	var sp := IndoorSplit.split(ctx, arr)
	_check(int(sp["n_ex"]) >= 4, "IndoorSplit routes outer roof & facade to 'ex' (got %d)" % int(sp["n_ex"]))
	_check(int(sp["n_in"]) >= 4, "IndoorSplit routes windowed room faces to 'in' (got %d)" % int(sp["n_in"]))
	_check(int(sp["n_blind"]) >= 6, "IndoorSplit routes windowless room faces to 'blind' (got %d)" % int(sp["n_blind"]))
	var ex_arr: Array = sp["ex"]
	var in_arr: Array = sp["in"]
	var bl_arr: Array = sp["blind"]
	var ex_clean := true
	if ex_arr.size() > Mesh.ARRAY_INDEX and ex_arr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
		var ev: PackedVector3Array = ex_arr[Mesh.ARRAY_VERTEX]
		var ei: PackedInt32Array = ex_arr[Mesh.ARRAY_INDEX]
		for ti in range(0, ei.size(), 3):
			var c_ex := (ev[ei[ti]] + ev[ei[ti + 1]] + ev[ei[ti + 2]]) / 3.0
			if not (c_ex.y >= 3.35 or c_ex.z >= 3.15):
				ex_clean = false
	var in_clean := true
	if in_arr.size() > Mesh.ARRAY_INDEX and in_arr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
		var iv: PackedVector3Array = in_arr[Mesh.ARRAY_VERTEX]
		var ii: PackedInt32Array = in_arr[Mesh.ARRAY_INDEX]
		for ti2 in range(0, ii.size(), 3):
			var c_in := (iv[ii[ti2]] + iv[ii[ti2 + 1]] + iv[ii[ti2 + 2]]) / 3.0
			if c_in.x > 1.85:
				in_clean = false
	var bl_clean := true
	if bl_arr.size() > Mesh.ARRAY_INDEX and bl_arr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
		var bv: PackedVector3Array = bl_arr[Mesh.ARRAY_VERTEX]
		var bi: PackedInt32Array = bl_arr[Mesh.ARRAY_INDEX]
		for ti3 in range(0, bi.size(), 3):
			var c_bl := (bv[bi[ti3]] + bv[bi[ti3 + 1]] + bv[bi[ti3 + 2]]) / 3.0
			if not (c_bl.x > 0.15 and c_bl.y < 3.05 and c_bl.z < 2.65):
				bl_clean = false
	_check(ex_clean, "100% of 'ex' triangles lie strictly on outer roof or facade")
	_check(in_clean, "Zero non-portal windowless Room B triangles leaked into 'in'")
	_check(bl_clean, "100% of 'blind' triangles lie strictly inside windowless Room B")

	# 2. KratorMultikitCity runtime culling, PC/camera entry & Cutaway mode
	var holder := Node3D.new()
	root.add_child(holder)
	var city := KratorMultikitCity.new()
	city.enable_lighting = false
	city.enable_fixtures = false
	city.chunk_m = 64.0
	city.window_interior_m = 48.0
	var mat := StandardMaterial3D.new()
	var surf := {
		"arrays": arr,
		"surface_index": 0,
		"material": mat,
		"tris": 14,
		"fam": null,
		"lib": null,
		"glass": false,
		"emissive": false,
		"non_structural": false,
		"quantiles": [],
	}
	var ictx2 := IndoorSplit.plan(pmeta, false)
	city.protos["test:two_room#0"] = {
		"surfaces": [surf],
		"meta": pmeta,
		"aabb": AABB(Vector3(-6.0, 0.0, -3.2), Vector3(12.0, 3.4, 6.4)),
		"indoor": true,
		"indoor_ctx": ictx2,
		"indoor_rooms": ictx2["rooms"],
	}
	city.loaded_kits["test"] = {"kitId": "test", "prototypes": 1, "kmat": {}}
	var city_node := city.build_plan({"lots": [{"id": "lot_1", "kit": "test", "key": "two_room", "v": 0, "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.0}]})
	holder.add_child(city_node)

	var ex_mmi: MultiMeshInstance3D = null
	var in_mmi: MultiMeshInstance3D = null
	var blind_mmi_found := false
	for m: Node in city_node.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := m as MultiMeshInstance3D
		var ip := str(mmi.get_meta("krator_indoor_part", ""))
		if ip == "ex":
			ex_mmi = mmi
		elif ip == "in":
			in_mmi = mmi
		elif ip == "blind":
			blind_mmi_found = true

	_check(ex_mmi != null and ex_mmi.visible, "Exterior '_ex' MultiMesh is present and visible")
	_check(in_mmi != null and in_mmi.visibility_range_end > 48.0 and in_mmi.visibility_range_end < 120.0,
		"Windowed interior '_in' MultiMesh is distance-culled (end=%.1f m)" % (in_mmi.visibility_range_end if in_mmi != null else -1.0))
	_check(not blind_mmi_found, "Windowless '_blind' room creates 0 outside MultiMesh nodes")

	# Outside at 30 m: 0 active blind interiors
	var act_out := KratorMultikitCity.update_interiors(city_node, Vector3(0, 2, 30), PackedVector3Array([Vector3(0, 1.6, 30)]), false)
	_check(act_out == 0, "Outside building (30 m): 0 windowless interiors rendered")

	# PC or flying camera steps inside building OBB (x=2.5, y=1.5, z=0.0): blind room materializes!
	var act_in := KratorMultikitCity.update_interiors(city_node, Vector3(2.5, 1.5, 0.0), PackedVector3Array([Vector3(2.5, 1.5, 0.0)]), false)
	var blind_holder := city_node.get_node_or_null("BlindInteriors") as Node3D
	_check(act_in == 1 and blind_holder != null and blind_holder.get_child_count() == 1,
		"Stepping inside building materializes windowless room geometry (active=%d)" % act_in)
	_check(ex_mmi.visible, "Normal entry keeps exterior shell visible")

	# Stepping back outside hides/frees windowless room geometry
	var act_exit := KratorMultikitCity.update_interiors(city_node, Vector3(0, 18, 28), PackedVector3Array([Vector3(0, 1.6, 28)]), false)
	_check(act_exit == 0, "Stepping back outside building unrenders windowless room (active=%d)" % act_exit)

	# Activating Cutaway from 28 m outside reveals blind room AND peels exterior shell!
	var act_cut := KratorMultikitCity.update_interiors(city_node, Vector3(0, 18, 28), PackedVector3Array([Vector3(0, 1.6, 28)]), true)
	_check(act_cut == 1 and not ex_mmi.visible and in_mmi.visibility_range_end == 0.0,
		"Cutaway mode reveals windowless rooms, lifts windowed interior range, and peels exterior shell")

	# Deactivating Cutaway restores exterior shell and culls blind room again
	var act_uncut := KratorMultikitCity.update_interiors(city_node, Vector3(0, 18, 28), PackedVector3Array([Vector3(0, 1.6, 28)]), false)
	_check(act_uncut == 0 and ex_mmi.visible and in_mmi.visibility_range_end > 48.0,
		"Turning Cutaway off restores exterior shell and unrenders windowless room")

	# 3. Staged load order in XsLakeTownsMount._strip: exteriors & plinths -> windowed interiors & doors -> furniture
	var town_dummy := Node3D.new()
	town_dummy.name = "DummyTown"
	var plinths := MeshInstance3D.new()
	plinths.name = "Plinths"
	town_dummy.add_child(plinths)
	var furn := Node3D.new()
	furn.name = "TownFurniture"
	furn.set_meta("furn_cells", {"cull_m": 60.0, "cells": []})
	var fcol := StaticBody3D.new()
	fcol.name = "TownFurnitureColliders"
	furn.add_child(fcol)
	var fcell := Node3D.new()
	fcell.name = "Cell_0_0"
	furn.add_child(fcell)
	town_dummy.add_child(furn)
	city_node.get_parent().remove_child(city_node)
	var doors_nd := Node3D.new()
	doors_nd.name = "Doors"
	city_node.add_child(doors_nd)
	town_dummy.add_child(city_node)

	var q: Array = []
	XsLakeTownsMount._strip(town_dummy, q)
	var idx_ex := -1
	var idx_plinth := -1
	var idx_fcol := -1
	var idx_in := -1
	var idx_doors := -1
	var idx_fcell := -1
	var in_tree := {town_dummy: true}
	var parent_order_ok := true
	for qi in q.size():
		var pair: Array = q[qi]
		var par: Node = pair[0]
		var ch: Node = pair[1]
		if not in_tree.has(par):
			parent_order_ok = false
		in_tree[ch] = true
		if ch == ex_mmi:
			idx_ex = qi
		elif ch == plinths:
			idx_plinth = qi
		elif ch == fcol:
			idx_fcol = qi
		elif ch == in_mmi:
			idx_in = qi
		elif ch == doors_nd:
			idx_doors = qi
		elif ch == fcell:
			idx_fcell = qi
	_check(parent_order_ok, "Staged queue preserves parent-before-child invariant across all %d entries" % q.size())
	_check(idx_ex >= 0 and idx_in > idx_ex and idx_doors > idx_ex and idx_fcell > idx_in and idx_fcol < idx_in,
		"Staged queue orders exterior/colliders (ex=%d, plinth=%d, fcol=%d) -> windowed interior/doors (in=%d, doors=%d) -> furniture (fcell=%d)"
		% [idx_ex, idx_plinth, idx_fcol, idx_in, idx_doors, idx_fcell])
	for pair2: Array in q:
		(pair2[0] as Node).add_child(pair2[1] as Node)
	town_dummy.free()

	# 4. Extended Mid-Far Tree LOD reach
	_check(is_equal_approx(XaFlora.tree_r(), 3200.0), "XaFlora.tree_r() extended from 1500 m to 3200 m (got %.1f)" % XaFlora.tree_r())
	_check(is_equal_approx(KLPlantSwap.imp_r(), 440.0), "KLPlantSwap.imp_r() extended from 320 m to 440 m (got %.1f)" % KLPlantSwap.imp_r())
	var far_map := {"0|12|0|1": "0|12|0|3"}
	_check(KLPlantSwap.far_key(far_map, "0|12|0|1", 380.0) == "0|12|0|1", "Tree at 380 m retains 3D mid-LOD mesh (no early cutout)")
	_check(KLPlantSwap.far_key(far_map, "0|12|0|1", 480.0) == "0|12|0|3", "Tree at 480 m swaps cleanly to octahedral impostor out to 3200 m")

	holder.free()
	print("building_interior_cull_test finished with %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)
