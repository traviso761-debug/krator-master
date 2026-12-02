extends SceneTree
## A probe of Skywatch's carts and caravans as they are drawn: where they stand when the town loads, how fast they go, and
## whether any of them jumps from one place to another between one look and the next. Prints; it asserts nothing.
##   godot --headless --path godot --script res://tests/skywatch_vehicles_probe.gd [-- --hours=4 --from=13.2]
var sw: Node3D = null
var f := 0
const HEARTH := Vector3(0.0, 4.55, 91.0)


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func arg(name: String, d: float) -> float:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + name + "="):
			return float(a.get_slice("=", 1))
	return d


func census(sim: Node3D, label: String) -> void:
	var carts: Array = sim.get("carts")
	var by_place := {}
	var near := 0
	var moving := 0
	for ct: Dictionary in carts:
		if bool(ct["moving"]):
			moving += 1
		else:
			var k := "%s/%s" % [str(ct.get("place_id", "?")), str(ct["state"])]
			by_place[k] = int(by_place.get(k, 0)) + 1
		var p: Vector3 = ct["pos"]
		if Vector2(p.x - HEARTH.x, p.z - HEARTH.z).length() < 36.0:
			near += 1
	var wag_near := 0
	for cv: Dictionary in (sim.get("caravans") as Array):
		if not bool(cv["visible"]):
			continue
		for wd: Dictionary in (cv.get("wagon_poses", []) as Array):
			var wp: Vector3 = wd["pos"]
			if Vector2(wp.x - HEARTH.x, wp.z - HEARTH.z).length() < 36.0:
				wag_near += 1
	print("%s  hour %.2f: %d of %d carts moving; within 36 m of the hearth %d carts, %d wagons; standing: %s" % [label, fposmod(float(sim.get("sim_minute")), 1440.0) / 60.0, moving, carts.size(), near, wag_near, str(by_place)])


func _process(_dt: float) -> bool:
	f += 1
	if f != 6:
		return false
	var sim: Node3D = sw.get("sim_layer")
	census(sim, "as the town loads")
	if arg("geom", 0.0) > 0.0:
		var places: Dictionary = sim.get("places")
		var nav: Dictionary = sim.get("nav_nodes")
		for cv_g: Dictionary in (sim.get("caravans") as Array):
			var r: Array = sim.call("find_nav_route", str((places[str(cv_g["port_id"])] as Dictionary)["nav_id"]), str((places[str(cv_g["depot_id"])] as Dictionary)["nav_id"]), true)
			var tail := ""
			for nid: String in r.slice(maxi(0, r.size() - 5)):
				tail += "  %s %s" % [nid, str(((nav[nid] as Dictionary)["pos"] as Vector3).snappedf(0.1))]
			print("GEOM caravan %s: %s -> %s, %d nodes, last:%s" % [str(cv_g["id"]), str(cv_g["port_id"]), str(cv_g["depot_id"]), r.size(), tail])
		for pid_g: String in ["sw_mesa_cliff_vault", "sw_customs_warehouse", "sw_caravanserai", "sw_town_granary", "sw_east_granary", "sw_south_wayfarer_inn", "sw_nw_cedar_camp", "sw_optics_smithy", "sw_town_windmill", "sw_west_windmill", "sw_shop_food", "sw_shop_textiles", "sw_shop_armor"]:
			var pl: Dictionary = places[pid_g]
			var nid_g := str(pl["nav_id"])
			var road := str(sim.call("_nearest_nav_node", (nav[nid_g] as Dictionary)["pos"], true))
			print("GEOM depot %s: door %s nav %s %s  nearest road %s %s  slot0 %s slot1 %s" % [pid_g, str((pl["door"] as Vector3).snappedf(0.1)), nid_g, str(((nav[nid_g] as Dictionary)["pos"] as Vector3).snappedf(0.1)), road, str(((nav[road] as Dictionary)["pos"] as Vector3).snappedf(0.1)),
				str(((sim.call("_depot_dock_slot", pid_g, 0) as Dictionary)["pos"] as Vector3).snappedf(0.1)), str(((sim.call("_depot_dock_slot", pid_g, 1) as Dictionary)["pos"] as Vector3).snappedf(0.1))])
		for src_dst: Array in [["sw_mesa_cliff_vault", "sw_town_granary"], ["sw_customs_warehouse", "sw_mesa_cliff_vault"], ["sw_town_granary", "sw_town_windmill"], ["sw_caravanserai", "sw_shop_textiles"]]:
			var r2: Array = sim.call("find_nav_route", str((places[str(src_dst[0])] as Dictionary)["nav_id"]), str((places[str(src_dst[1])] as Dictionary)["nav_id"]), true)
			var line := ""
			for nid2: String in r2:
				line += " %s%s" % [nid2, str(((nav[nid2] as Dictionary)["pos"] as Vector3).snappedf(1.0))]
			print("GEOM route %s -> %s:%s" % [str(src_dst[0]), str(src_dst[1]), line])
		quit(0)
		return true
	var from_h := arg("from", -1.0)
	if from_h >= 0.0:
		sim.call("jump_to_clock", 45.0, from_h)
		census(sim, "after the clock is set")
	var hours := arg("hours", 4.0)
	var step := 0.05                              # sim minutes a look (three seconds at the real-time clock)
	var carts: Array = sim.get("carts")
	var caravans: Array = sim.get("caravans")
	var last := {}
	var jumps := {}
	var worst := {}
	var speeds := {}
	var max_near := 0
	var n := int(hours * 60.0 / step)
	var viewer := Vector3(0.0, 6.0, 105.0)
	var vis_flips := {}
	var last_vis := {}
	for i in range(n):
		sim.call("step_minutes", step)
		if i % 20 == 0:
			sim.call("_update_embodiment", viewer, 0.05, false)
			var wn: Array = sim.get("_caravan_wagon_nodes")
			for vi2 in range(wn.size()):
				for wk2 in range((wn[vi2] as Array).size()):
					var node := (wn[vi2] as Array)[wk2] as Node3D
					var key2 := "caravan%d.%d" % [vi2, wk2]
					var near_v: bool = node.position.distance_to(viewer) < 150.0
					if last_vis.has(key2) and bool(last_vis[key2]) != node.visible and near_v:
						vis_flips[key2] = int(vis_flips.get(key2, 0)) + 1
					last_vis[key2] = node.visible
		var units := {}
		for ki in range(carts.size()):
			var ct: Dictionary = carts[ki]
			units["cart%02d" % ki] = [ct["pos"], bool(ct["moving"]), str(ct["state"])]
		for vi in range(caravans.size()):
			var cv: Dictionary = caravans[vi]
			if not bool(cv["visible"]):
				continue
			var wp: Array = cv.get("wagon_poses", [])
			for wk in range(wp.size()):
				units["caravan%d.%d" % [vi, wk]] = [(wp[wk] as Dictionary)["pos"], bool(cv["moving"]), str(cv["state"])]
		var near := 0
		for key: String in units:
			var p: Vector3 = (units[key] as Array)[0]
			if Vector2(p.x - HEARTH.x, p.z - HEARTH.z).length() < 36.0:
				near += 1
			if last.has(key):
				var d: float = Vector2(p.x - (last[key] as Vector3).x, p.z - (last[key] as Vector3).z).length()
				if d > 6.0:
					jumps[key] = int(jumps.get(key, 0)) + 1
					if d > float(worst.get(key, 0.0)):
						worst[key] = d
					if int(jumps[key]) <= 2:
						print("   jump  %s  %.1f m at hour %.3f  (%s, moving %s)  %s -> %s" % [key, d, fposmod(float(sim.get("sim_minute")), 1440.0) / 60.0, str((units[key] as Array)[2]), str((units[key] as Array)[1]), str(last[key]), str(p)])
				elif bool((units[key] as Array)[1]) and d > 0.01:
					var s: Array = speeds.get(key, [0.0, 0])
					speeds[key] = [float(s[0]) + d, int(s[1]) + 1]
			last[key] = p
		for gone: String in last.keys():
			if not units.has(gone):
				last.erase(gone)
		max_near = maxi(max_near, near)
		if i % int(30.0 / step) == 0:
			census(sim, "   ")
	var tot_j := 0
	for key3: String in jumps:
		tot_j += int(jumps[key3])
	print("jumps of more than 6 m between looks three seconds apart: %d in %d units over %.1f hours; worst %s" % [tot_j, jumps.size(), hours, str(worst)])
	var sp_c := 0.0
	var sp_n := 0
	var sp_v := 0.0
	var sp_vn := 0
	for key4: String in speeds:
		var s2: Array = speeds[key4]
		if key4.begins_with("cart"):
			sp_c += float(s2[0])
			sp_n += int(s2[1])
		else:
			sp_v += float(s2[0])
			sp_vn += int(s2[1])
	print("pace while moving, at the real-time clock: carts %.2f m/s, caravan wagons %.2f m/s" % [sp_c / maxf(1.0, float(sp_n)) / (step * 60.0), sp_v / maxf(1.0, float(sp_vn)) / (step * 60.0)])
	print("most vehicles within 36 m of the hearth at once: %d; wagons drawn then not (or not then drawn) within 150 m of a viewer at the forecourt: %s" % [max_near, str(vis_flips)])
	sw.queue_free()
	quit(0)
	return true
