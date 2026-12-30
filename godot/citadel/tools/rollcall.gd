extends SceneTree
## WHO IS WHERE: the household at an hour of the week, without the building (the sim alone, some seconds).
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "roll-call" -- godot --headless --path godot -s res://citadel/tools/rollcall.gd -- --day=0 --hour=10.5
## [--from=<hours before it at which the clock is set, .75>] [--who=<line, or part of an id>: those only, and all they do for --hours=24] [--at=<part of a place>: who is there, hour by hour]
## [--faults: sleepers out of their beds, whoever waits for a place, whoever is late to an affair]
## [--rooms: every room of the house by the hours of that day, how many are in it: which rooms does nobody ever go into?]
const Layer := preload("res://citadel/cd_sim_layer.gd")
const Book := preload("res://citadel/cd_sim_plan.gd")
var opt := {}
var done := false


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0).trim_prefix("--")] = a.get_slice("=", 1) if a.contains("=") else "1"


func _process(_dt: float) -> bool:
	if done:
		return true
	done = true
	var s: Node = Layer.new()
	root.add_child(s)
	var h := float(opt.get("day", "0")) * 24.0 + float(opt.get("hour", "12"))
	var before := float(opt.get("from", "0.75"))
	s.call("setup_simulation", floorf((h - before) / 24.0), fposmod(h - before, 24.0))
	s.call("step_minutes", before * 60.0)
	if opt.has("who"):
		_follow(s)
	elif opt.has("at"):
		_place(s)
	elif opt.has("faults"):
		_faults(s)
	elif opt.has("rooms"):
		_rooms(s)
	else:
		_call(s)
	quit()
	return true


static func clock(m: float) -> String:
	return "%s %02d.%02d" % [Book.DAYS[posmod(int(floorf(m / 1440.0)), 7)], int(fposmod(m / 60.0, 24.0)), int(fposmod(m, 60.0))]


func _call(s: Node) -> void:
	var now := float(s.get("clock_min"))
	print("\n%s" % clock(now), "".join(PackedStringArray((Book.affairs(now) as Array).map(func(a: Variant) -> String: return "   " + str(a)))))
	var by := {}
	var way := 0
	for c: Dictionary in s.get("citizens"):
		var w := now < float(c["t1"])
		way += 1 if w else 0
		var key := ("-> " if w else "") + str(c["place"] if str(c["place"]) != "bed" else "in bed, " + str(c["room"]))
		(by.get_or_add(key, []) as Array).append("%s %s%s" % [str(c["id"]).trim_prefix("cd."), str(c["act"]).to_lower(), "" if w else " " + str((s.call("figure", c) as Dictionary)["how"])])
	var L := by.keys()
	L.sort()
	for k: String in L:
		print("  %-26s %3d  %s" % [k, (by[k] as Array).size(), ", ".join(PackedStringArray(by[k])).left(200)])
	print("  %d on their way" % way)


func _follow(s: Node) -> void:
	var was := {}
	for k in int(float(opt.get("hours", "24")) * 60.0) + 1:
		var now := float(s.get("clock_min"))
		for c: Dictionary in s.get("citizens"):
			if not str(c["id"]).contains(str(opt["who"])):
				continue
			var st := "%s %s%s" % [c["act"], "-> " if now < float(c["t1"]) else "", c["place"]]
			if was.get(c["id"], "") != st:
				was[c["id"]] = st
				print("  %s  %-16s %s   (%.0f m, %d in the bag)" % [clock(now), str(c["id"]).trim_prefix("cd."), st, float(c["path_m"]) if now < float(c["t1"]) else 0.0, (c["bag"] as Dictionary).size()])
		s.call("step_minutes", 1.0)


## one line a room, one column an hour: who stands, sits or works in it then (nobody who is only going through)
func _rooms(s: Node) -> void:
	var at := {}
	var day := floorf(float(s.get("clock_min")) / 1440.0)
	s.call("step_minutes", maxf(0.0, day * 1440.0 + 390.0 - float(s.get("clock_min"))))
	var hours: Array = []
	for j in 17:
		hours.append(6.5 + j)
		for c: Dictionary in s.get("citizens"):
			if float(s.get("clock_min")) < float(c["t1"]) or bool((s.call("figure", c) as Dictionary)["hid"]):
				continue
			var id := str((s.get("rooms") as Array)[(s.get("node_room") as PackedInt32Array)[int(c["node"])]])
			var row: Array = at.get_or_add(id, [])
			while row.size() <= j:
				row.append(0)
			row[j] += 1
		s.call("step_minutes", 60.0)
	print("ROOMS %s   %s" % [Book.DAYS[posmod(int(day), 7)], "".join(PackedStringArray(hours.map(func(h: float) -> String: return "%5.1f" % h)))])
	for id: String in s.get("rooms"):
		var row: Array = at.get(id, [])
		var t := ""
		for j in hours.size():
			t += "%5s" % (str(row[j]) if j < row.size() and int(row[j]) > 0 else ".")
		print("  %-20s %s" % [id, t])


func _place(s: Node) -> void:
	for k in int(float(opt.get("hours", "24")) * 2.0) + 1:
		var L := PackedStringArray()
		for c: Dictionary in s.get("citizens"):
			if str(c["place"]).contains(str(opt["at"])) and float(s.get("clock_min")) >= float(c["t1"]):
				L.append("%s %s" % [str(c["id"]).trim_prefix("cd."), str(c["act"]).to_lower()])
		print("  %s  %2d  %s" % [clock(float(s.get("clock_min"))), L.size(), ", ".join(L).left(220)])
		s.call("step_minutes", 30.0)


func _faults(s: Node) -> void:
	var beds := {}
	var wait := {}
	var late := {}
	for k in int(float(opt.get("hours", "24")) * 60.0):
		s.call("step_minutes", 1.0)
		var now := float(s.get("clock_min"))
		for c: Dictionary in s.get("citizens"):
			var at := str(c["id"]).trim_prefix("cd.")
			if str(c["act"]) == "SLEEP" and now >= float(c["t1"]) and str(c["place"]) == "bed":
				var b: Dictionary = c["bed"]
				var d: float = ((s.call("figure", c) as Dictionary)["at"] as Vector3).distance_to(Vector3(b["p"][0], b["p"][1], b["p"][2]))
				if d > 0.3:
					beds[at] = "%s %.2f m from it, the bed %.2f over the floor" % [c["room"], d, float(b["p"][1]) - (c["spot"] as Vector3).y]
			if str(c["act"]) == "WAIT":
				wait["%s for %s" % [at, c["place"]]] = int(wait.get("%s for %s" % [at, c["place"]], 0)) + 1
			var e: Array = (c["week"] as Array)[int(c["wk"])]
			if str(e[5]) != "" and int(c["leg"]) == 0 and fposmod(now, 10080.0) > float(e[0]) and now < float(c["t1"]) and str(c["act"]) in ["WORK", "DUTY", "EAT", "PACK"]:
				late["%s to %s" % [at, e[5]]] = maxf(float(late.get("%s to %s" % [at, e[5]], 0.0)), fposmod(now, 10080.0) - float(e[0]))
	print("\nasleep, but not in bed:")
	for k: String in beds:
		print("  ", k, ": ", beds[k])
	print("minutes spent waiting for a place:")
	for k: String in wait:
		print("  ", k, " ", wait[k])
	print("late to an affair (minutes):")
	for k: String in late:
		if float(late[k]) > 3.0:
			print("  ", k, " %.0f" % late[k])
