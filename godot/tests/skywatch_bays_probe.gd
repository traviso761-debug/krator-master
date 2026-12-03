extends SceneTree
## A probe: is the way from the road into each depot's cart bays clear of walls? Rays at axle and at load height from
## the road node nearest each bay to the bay, and along the lanes the caravans park in. Prints; it asserts nothing.
##   godot --headless --path godot --script res://tests/skywatch_bays_probe.gd
var sw: Node3D = null
var pf := 0


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func ray(a: Vector3, b: Vector3) -> String:
	var space := root.get_world_3d().direct_space_state
	var out := ""
	for h: float in [0.6, 1.5]:
		var q := PhysicsRayQueryParameters3D.create(a + Vector3(0.0, h, 0.0), b + Vector3(0.0, h, 0.0))
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			var col := hit["collider"] as Node
			var nm := str(col.name) if col != null else "?"
			var par := str(col.get_parent().name) if col != null and col.get_parent() != null else ""
			out += "  BLOCKED at %.1f m up, %.1f m along, by %s/%s" % [h, (hit["position"] as Vector3).distance_to(a + Vector3(0.0, h, 0.0)), par, nm]
	return out if out != "" else "  clear"


func _physics_process(_dt: float) -> bool:
	pf += 1
	if pf != 10:
		return false
	var sim: Node3D = sw.get("sim_layer")
	var nav: Dictionary = sim.get("nav_nodes")
	var blocked := 0
	for pid: String in ["sw_mesa_cliff_vault", "sw_customs_warehouse", "sw_caravanserai", "sw_serai_cart_yard", "sw_almanac_print_shop", "sw_town_granary", "sw_east_granary", "sw_south_wayfarer_inn", "sw_nw_cedar_camp", "sw_optics_smithy",
			"sw_town_windmill", "sw_west_windmill", "sw_shop_food", "sw_shop_textiles", "sw_shop_armor"]:
		var n_bays: int = 21 if pid == "sw_serai_cart_yard" else 5
		for i in range(n_bays):
			var slot: Vector3 = (sim.call("_depot_dock_slot", pid, i) as Dictionary)["pos"]
			var nid := str(sim.call("_bay_road_node", pid, i))
			var pts: Array = [(nav[nid] as Dictionary)["pos"]]
			pts.append_array(sim.call("_bay_way", pid, i) as Array)
			pts.append(slot)
			var res := ""
			for k in range(pts.size() - 1):
				var r := ray(pts[k] as Vector3, pts[k + 1] as Vector3)
				if r != "  clear":
					res += "  [leg %d %s -> %s]%s" % [k, str((pts[k] as Vector3).snappedf(0.1)), str((pts[k + 1] as Vector3).snappedf(0.1)), r]
			if res != "":
				blocked += 1
			print("BAY %s #%d %s from %s:%s" % [pid, i, str(slot.snappedf(0.1)), nid, res if res != "" else "  clear"])
	var cvs: Array = sim.get("caravans")
	for vi in range(cvs.size()):
		var lane: Dictionary = sim.call("_caravan_lane", vi)
		var lpts: Array = [(nav[str(lane["node"])] as Dictionary)["pos"]]
		lpts.append_array(lane["way"] as Array)
		var lres := ""
		for k2 in range(lpts.size() - 1):
			var r2 := ray(lpts[k2] as Vector3, lpts[k2 + 1] as Vector3)
			if r2 != "  clear":
				lres += "  [leg %d]%s" % [k2, r2]
		if lres != "":
			blocked += 1
		print("LANE caravan %d (%s) from %s, %s:%s" % [vi, str((cvs[vi] as Dictionary)["depot_id"]), str(lane["node"]), str(lane["way"]), lres if lres != "" else "  clear"])
	print("blocked ways: %d" % blocked)
	var protos: Dictionary = sim.get("_fauna_proto_nodes")
	for pk: String in protos:
		if not pk.begins_with("beast_"):
			continue
		var pn := protos[pk] as Node3D
		for mi: Node in pn.find_children("*", "MeshInstance3D", true, false):
			var m := (mi as MeshInstance3D).mesh
			var ab := m.get_aabb() if m != null else AABB()
			var names := []
			if m != null:
				for si in range(m.get_surface_count()):
					var mat := m.surface_get_material(si)
					names.append(str(mat.resource_name) if mat != null else "-")
			print("BEAST %s mesh %s aabb %s..%s surfaces %s" % [pk, str(mi.name), str(ab.position.snappedf(0.01)), str(ab.end.snappedf(0.01)), str(names)])
	var specs: Dictionary = sim.get_script().get_script_constant_map()["VEHICLE_PROTO_RIG_SPECS"]
	var seen := {}
	var nodes: Array = (sim.get("_cart_nodes") as Array).duplicate()
	for grp: Variant in (sim.get("_caravan_wagon_nodes") as Array):
		nodes.append_array(grp as Array)
	for n_v: Variant in nodes:
		var n := n_v as Node3D
		var rec: Dictionary = n.get_meta("krator_piece_record", {})
		var key := str(rec.get("key", "?"))
		if seen.has(key + str(n.get_meta("cargo_seat", Vector3.ZERO))):
			continue
		seen[key + str(n.get_meta("cargo_seat", Vector3.ZERO))] = true
		var sp: Vector3 = (specs.get(key + "#0", {}) as Dictionary).get("cargo_pos", Vector3.ZERO)
		var ch := n.get_meta("chassis_node") as Node3D
		var ab := AABB()
		var first := true
		for c in ch.get_children():
			if c is MeshInstance3D and str(c.name).begins_with("Body"):
				var b2 := ((c as MeshInstance3D).mesh as Mesh).get_aabb()
				ab = b2 if first else ab.merge(b2)
				first = false
		print("SEAT %s: from the mesh %s, the spec had %s; body %s .. %s" % [key, str((n.get_meta("cargo_seat", Vector3.ZERO) as Vector3).snappedf(0.01)), str(sp), str(ab.position.snappedf(0.01)), str(ab.end.snappedf(0.01))])
	sw.queue_free()
	quit(0)
	return true
