extends SceneTree
## Skywatch's carts and caravans on the road, headless: how long they stand, why, and whether two of them ever touch. It checks nothing: it is for finding a jam
## (tests/skywatch_carts_test.gd is the check).
##   godot --headless --path godot --script res://tests/skywatch_traffic_probe.gd -- --hours=48
## --hours=N: so many of the town's hours from midnight on, 24 if not told (about two seconds each). --every=M --from=H --to=H: from hour H to hour H, every M
## minutes, every cart that waits is told with the rule that holds it (--every=100000 for none).
## It prints for each hour the share of the time on the way that the carts stand, the loads delivered so far, the minutes held; every six hours what held them,
## counted by the rules of _in_the_way in skywatch/sw_sim_layer.gd; TOUCH where two come nearer than 1.2 m; STANDS where one waits for a cart that has stopped.
## It asks the sim's own functions by their names: a rule that is added or renamed there has to be told here (_who).
var sw: Node3D
var sim: Node3D
var frame := 0
var hours := 24
var every := 120
var from := 0.0
var to_h := 99.0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--hours="):
			hours = int(a.substr(8))
		elif a.begins_with("--every="):
			every = int(a.substr(8))
		elif a.begins_with("--from="):
			from = float(a.substr(7))
		elif a.begins_with("--to="):
			to_h = float(a.substr(5))
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _process(_dt: float) -> bool:
	frame += 1
	var s: Variant = sw.get("sim_layer")
	if not (s is Node3D) or ((s as Node3D).get("citizens") as Array).is_empty() or frame < 6:
		return frame > 20000
	sim = s
	sw.set("clock_rate", 0.0)
	sw.set_process(false)
	sim.set_process(false)
	var day0: float = floorf(float(sim.get("_current_sky_day")))
	sim.call("jump_to_clock", day0, 22.0)
	for _i: int in range(120):
		sim.call("step_minutes", 1.0)
	var t0: float = sim.get("sim_minute")
	var held0 := 0.0
	var moved := 0
	var stood := 0
	var was: Array = []
	for tick: int in range(hours * 60):
		sim.call("step_minutes", 1.0)
		var now: Array = []
		var carts: Array = sim.get("carts")
		for i: int in carts.size():
			var ps: Vector3 = (sim.call("_cart_pose", carts[i], sim.get("sim_minute")) as Array)[0]
			now.append(ps)
			if not was.is_empty() and bool(sim.call("_on_way", carts[i], sim.get("sim_minute"))):
				if ps.distance_to(was[i]) < 0.35:
					stood += 1
				else:
					moved += 1
		was = now
		quiet = true
		_who(t0)
		quiet = false
		if tick % 360 == 359:
			var keys: Array = tally.keys()
			keys.sort_custom(func(a: String, b: String) -> bool: return tally[a] > tally[b])
			print("why, hours %d to %d: " % [(tick + 1) / 60 - 6, (tick + 1) / 60] + "; ".join(keys.map(func(w: String) -> String: return "%s %d" % [w, tally[w]])))
			tally.clear()
		if tick % 60 == 59:
			var m: Dictionary = sim.get("metrics")
			print("h%02d: on the way they stand %d%% of the time; deliveries %d; held %.0f min in this hour; squeezed by for %.0f min so far; longest wait now %.0f" % [(tick + 1) / 60, 100 * stood / maxi(1, stood + moved),
				int(m.get("cart_deliveries", 0)), float(m.get("carts_held_min", 0.0)) - held0, float(m.get("carts_by_min", 0.0)), carts.reduce(func(a: float, c: Dictionary) -> float: return maxf(a, float(c.get("held_min", 0.0))), 0.0)])
			held0 = float(m.get("carts_held_min", 0.0))
			stood = 0
			moved = 0
		if tick % every == every - 1 and float(tick) / 60.0 >= from and float(tick) / 60.0 <= to_h:
			_who(t0)
	print("probe: 1 passed, 0 failed")
	quit(0)
	return true


func _who(t0: float) -> void:
	var carts: Array = sim.get("carts")
	var caravans: Array = sim.get("caravans")
	var K: Dictionary = (sim.get_script() as Script).get_script_constant_map()
	var step: float = sim.get("DRIVE_STEP_MIN")
	var t: float = sim.get("_drive_min")
	var at: Array = []
	for ct: Dictionary in carts:
		var pose: Array = sim.call("_cart_pose", ct, t)
		pose[2] = pose[2] and float(ct.get("held_min", 0.0)) == 0.0
		var out: bool = bool(sim.call("_on_way", ct, t)) and t > float(ct["travel_start_min"])
		at.append(pose + [-1, sim.call("_cart_on", ct, pose[0], pose[1], t) if out else -1, out])
	for vi: int in caravans.size():
		if bool(caravans[vi]["visible"]):
			var goes: bool = bool(sim.call("_on_way", caravans[vi], t)) and float(caravans[vi].get("held_min", 0.0)) == 0.0
			for w: Dictionary in sim.call("_wagon_poses", caravans[vi], t):
				at.append([w["pos"], w["yaw"], goes, vi, sim.call("_crossing_on", w["pos"], w["yaw"]) if bool(sim.call("_on_way", caravans[vi], t)) else -1, sim.call("_on_way", caravans[vi], t)])
	var real: int = at.size()
	for vi: int in caravans.size():
		var cv: Dictionary = caravans[vi]
		if bool(cv["visible"]):
			if not quiet:
				print("   caravan %d %s, on the way %s, held %.0f, first wagon at %s" % [vi, str(cv["state"]), sim.call("_on_way", cv, t), float(cv.get("held_min", 0.0)), _p((sim.call("_wagon_poses", cv, t) as Array)[0]["pos"])])
			if bool(sim.call("_on_way", cv, t)):
				for k: int in 6:
					var gap: float = sim.call("_wagon_gap", cv, k)
					for ahead: int in range(1, maxi(3, int(gap / float(K["WAGON_LOOK_M"])))):
						var w: Dictionary = sim.call("_way_pose", cv["ways"][k], float(sim.call("_caravan_m", cv, t)) - float(cv["behind_m"][k]) + float(K["WAGON_LOOK_M"]) * float(ahead))
						at.append([w["pos"], w["yaw"], float(cv.get("held_min", 0.0)) == 0.0, vi, sim.call("_crossing_at", w["pos"]), true, gap > 0.0])
	if not quiet:
		print("   -- %.2f h" % [(t - t0) / 60.0])
	for a: int in real:
		for b: int in range(a + 1, real):
			if (int(at[a][3]) >= 0 and int(at[a][3]) == int(at[b][3])) or absf(at[a][0].x - at[b][0].x) + absf(at[a][0].z - at[b][0].z) > 9.0:
				continue
			var g: float = sim.call("_veh_gap", at[a][0], at[a][1], at[b][0], at[b][1])
			if g < 1.2 and not seen.has("t%d %d" % [a, b]):
				seen["t%d %d" % [a, b]] = true
				print("TOUCH %.2f h: gap %.2f | %s | %s" % [(t - t0) / 60.0, g, _tell(a, at, t), _tell(b, at, t)])
	var k0: int = carts.size()
	for vi: int in caravans.size():
		var cv: Dictionary = caravans[vi]
		if not bool(cv["visible"]):
			continue
		var n: int = (sim.call("_wagon_poses", cv, t) as Array).size()
		if bool(sim.call("_on_way", cv, t)):
			var line := "   caravan %d" % vi
			for k: int in n:
				line += " %s%.0f/%d" % [_p(at[k0 + k][0]), rad_to_deg(at[k0 + k][1]), int(at[k0 + k][4])]
			var toc: Array = sim.call("_wagon_poses", cv, t + step)
			var heldc: float = cv.get("held_min", 0.0)
			for k: int in n:
				var ontoc: int = sim.call("_crossing_on", toc[k]["pos"], toc[k]["yaw"])
				if ontoc >= 0 and int(at[k0 + k][4]) != ontoc and bool(sim.call("_crossing_taken", at, real, k0 + k, ontoc, toc[k]["pos"], toc[k]["yaw"], vi)):
					line += " | wagon %d: crossing %d taken" % [k, ontoc]
				if bool(sim.call("_out_taken", at, k0 + k, toc[k]["pos"], toc[k]["yaw"], vi, false)):
					line += " | wagon %d: out taken" % k
				for o: int in at.size():
					if o == k0 + k or int(at[o][3]) == vi or (o >= real and int(at[o][3]) > vi):
						continue
					var gapc: float = sim.call("_veh_gap", at[o][0], at[o][1], toc[k]["pos"], toc[k]["yaw"])
					var wasc: float = sim.call("_veh_gap", at[o][0], at[o][1], at[k0 + k][0], at[k0 + k][1])
					if gapc < float(K["VEH_CLEAR_M"]) + (0.7 if o >= real else 0.0) and gapc < wasc - 1e-4:
						line += " | wagon %d near %s%d (%.1f, was %.1f) at %s" % [k, "cart" if o < carts.size() else "wagon of ", o if o < carts.size() else int(at[o][3]), gapc, wasc, _p(at[o][0])]
			if quiet:
				if heldc > 0.0:
					var parts: PackedStringArray = line.split(" | ")
					_tally("caravan: " + (_kind(parts[1].get_slice(": ", 1) if parts[1].contains(": ") else parts[1].substr(8)) if parts.size() > 1 else "(nothing now)"))
			else:
				print(line)
		k0 += n
	for i: int in carts.size():
		var ct: Dictionary = carts[i]
		if not bool(sim.call("_on_way", ct, t)) or float(ct.get("held_min", 0.0)) <= 0.0:
			continue
		var to: Array = sim.call("_cart_pose", ct, t + step)
		var held: float = ct["held_min"]
		var setting: bool = float(ct["travel_start_min"]) >= t - step * 0.5
		var h: float = held * (0.25 if setting else 1.0)
		var why: Array = []
		if setting and bool(sim.call("_caravan_comes", to[0])):
			why.append("caravan comes")
		if setting and bool(sim.call("_cart_comes", at, real, i)):
			why.append("cart comes")
		if not setting and bool(sim.call("_turn_in_taken", at, real, i)):
			why.append("turn in taken")
		if bool(sim.call("_out_taken", at, i, to[0], to[1], -1, setting)):
			why.append("out taken")
		var onto: int = sim.call("_cart_on", ct, to[0], to[1], t + step)
		if onto >= 0 and int(at[i][4]) != onto and bool(sim.call("_crossing_taken", at, real, i, onto, to[0], to[1], -1)):
			var by: Array = []
			for o: int in at.size():
				if o != i and int(at[o][4]) == onto:
					by.append(o)
			why.append("crossing %d taken by %s" % [onto, str(by)])
		if onto >= 0 and int(at[i][4]) != onto and bool(sim.call("_full_behind", at, real, i, onto, -1)):
			why.append("no room behind crossing %d" % onto)
		if h < float(sim.get("DRIVE_HELD_MIN")) * 4.0 and bool(sim.call("_on_an_arc", at, i, to[0], to[1], -1)):
			why.append("arc of another")
		for o: int in at.size():
			if o >= real and int(at[i][4]) >= 0:
				break
			var same_dir_w: bool = at[o][5] and cos(float(at[o][1]) - float(to[1])) > 0.7
			if o == i or (h >= float(sim.get("DRIVE_HELD_MIN")) * 4.0 and not at[o][2] and not same_dir_w):
				continue
			if o >= real and not setting and cos(float(at[o][1]) - float(to[1])) > 0.7:
				continue
			var clear: float = float(K["VEH_CLEAR_M"]) + (0.7 if o >= real else 7.0 if setting and int(at[o][3]) >= 0 and at[o][5] else 3.0 if setting and at[o][2] else 0.0 if at[o][5] else -0.3)
			var gap: float = sim.call("_veh_gap", at[o][0], at[o][1], to[0], to[1])
			if gap < clear:
				var before: float = sim.call("_veh_gap", at[o][0], at[o][1], at[i][0], at[i][1])
				if gap < before - 1e-4 and (o < real or before >= float(K["VEH_CLEAR_M"])):
					why.append("near %s%d (%.1f m) at %s yaw %.0f%s" % ["cart" if o < carts.size() else "wagon" if o < real else "road of caravan ", o if o < carts.size() else int(at[o][3]), gap, _p(at[o][0]), rad_to_deg(at[o][1]),
						"" if at[o][5] else " (stands)"])
		for w: String in why:
			if w.contains("(stands)") and not seen.has("%d %s" % [i, w.get_slice(" ", 1)]):
				seen["%d %s" % [i, w.get_slice(" ", 1)]] = true
				var o: int = int(w.get_slice(" ", 1).trim_prefix("cart"))
				print("STANDS %.2f h: cart%d %s %s>%s at %s yaw %.0f, %.1f of %.1f m (out %.1f): %s; it is %s, bay_at %s, place %s, since %.1f" % [(t - t0) / 60.0, i, str(ct["state"]), str(ct.get("src_id", "")), str(ct.get("dst_id", "")), _p(at[i][0]), rad_to_deg(at[i][1]),
					float(ct["path_total_m"]) * clampf((t - float(ct["travel_start_min"])) / maxf(0.01, float(ct["arrive_min"]) - float(ct["travel_start_min"])), 0.0, 1.0), float(ct["path_total_m"]), float((ct["track"] as Dictionary).get("out_m", 0.0)), w,
					str(carts[o]["state"]), _p(carts[o]["bay_at"]["pos"]) if carts[o].has("bay_at") else "-", str(carts[o].get("place_id", "")), t - float(carts[o].get("arrive_min", 0.0))])
		if quiet:
			_tally(("bay: " if setting else "road: ") + (_kind(str(why[0])) if not why.is_empty() else "(nothing now)"))
			continue
		print("   cart%d %s to %s at %s yaw %.0f on crossing %d, held %.0f%s: %s" % [i, str(ct["state"]), str(ct.get("dst_id" if str(ct["state"]) == "to_dropoff" else "src_id", "")), _p(at[i][0]), rad_to_deg(at[i][1]), int(at[i][4]), held,
			" (setting off)" if setting else "", "; ".join(why)])


var quiet := false
var seen := {}
var tally := {}


func _tell(o: int, at: Array, t: float) -> String:
	var carts: Array = sim.get("carts")
	if o >= carts.size():
		var cv: Dictionary = (sim.get("caravans") as Array)[int(at[o][3])]
		return "wagon of %d %s at %s yaw %.0f held %.0f" % [int(at[o][3]), str(cv["state"]), _p(at[o][0]), rad_to_deg(at[o][1]), float(cv.get("held_min", 0.0))]
	var ct: Dictionary = carts[o]
	var total: float = float(ct.get("path_total_m", 0.0))
	return "cart%d %s %s>%s at %s yaw %.0f, %.1f of %.1f m (out %.1f), held %.0f, by %s, bay_at %s" % [o, str(ct["state"]), str(ct.get("src_id", "")), str(ct.get("dst_id", "")), _p(at[o][0]), rad_to_deg(at[o][1]),
		total * clampf((t - float(ct["travel_start_min"])) / maxf(0.01, float(ct["arrive_min"]) - float(ct["travel_start_min"])), 0.0, 1.0), total, float((ct.get("track", {}) as Dictionary).get("out_m", 0.0)), float(ct.get("held_min", 0.0)), str(ct.get("by", {})),
		_p(ct["bay_at"]["pos"]) if ct.has("bay_at") else "-"]


func _tally(what: String) -> void:
	tally[what] = int(tally.get(what, 0)) + 1


func _kind(why: String) -> String:
	if why.begins_with("crossing"):
		return why.get_slice(" taken", 0)
	for head: String in ["caravan comes", "cart comes", "out taken", "crossing", "no room", "near road of caravan", "near wagon", "near cart"]:
		if why.contains(head):
			return head + (" (stands)" if why.contains("(stands)") else "")
	return why


func _p(v: Vector3) -> String:
	return "(%.1f, %.1f)" % [v.x, v.z]
