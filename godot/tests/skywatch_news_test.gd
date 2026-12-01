extends SceneTree
## Skywatch's news (KNews in the sim): caravans bring it, their people and the townsfolk pass it on, notices are read,
## the heliograph brings the urgent word, and the town's own news leaves with the caravans. Headless:
##   godot --headless --path godot --script res://tests/skywatch_news_test.gd
const KNews := preload("res://krator/news.gd")
var sw: Node3D = null
var f := 0
var done := false
var passed := 0
var failed := 0


func ok(what: String, cond: bool, note: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  ", what)
	else:
		failed += 1
		print("FAIL  ", what, "  (", note, ")")


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _knowers(news: KNews, n_cit: int) -> Dictionary:
	# how many citizens know anything, the farthest a piece has come, and how many had theirs from a caravan
	var any := 0
	var max_hops := 0
	var from_cv := 0
	var from_town := 0
	for ci in range(n_cit):
		var mine: Dictionary = news.what("c:%d" % ci)
		if mine.is_empty():
			continue
		any += 1
		for id: String in mine:
			var k: Dictionary = mine[id]
			max_hops = maxi(max_hops, int(k["hops"]))
			if str(k["from"]).begins_with("cv:"):
				from_cv += 1
			elif str(k["from"]).begins_with("c:"):
				from_town += 1
	return {"any": any, "max_hops": max_hops, "from_cv": from_cv, "from_town": from_town}


func _physics_process(_dt: float) -> bool:
	f += 1
	if f < 6 or done:
		return false
	if f > 6:
		print("FAIL  the test ran twice (a script error?)")
		quit(1)
		return true
	done = true
	var sim: Node3D = sw.get("sim_layer")
	var cits: Array = sim.get("citizens")
	var n_cit := cits.size()
	sim.call("jump_to_clock", 45.0, 6.0)
	ok("the clock set by hand starts with no news", sim.get("news") == null)

	# a day and a half, a quarter of an hour at a time
	var first_in := -1.0
	var know_evening := 0
	var know_night := 0
	var reach_evening := 0.0
	var top_id := ""
	var out_seen := false
	var road_seen := 0
	for i in range(140):                       # to 17:00 the next day
		sim.call("step_minutes", 15.0)
		var now := float(sim.get("sim_minute"))
		var hr := fposmod(now, 1440.0) / 60.0
		var day := int(floorf(now / 1440.0))
		var news: KNews = sim.get("news")
		if news == null:
			continue
		var m: Dictionary = sim.get("metrics")
		if first_in < 0.0 and int(m.get("news_brought", 0)) > 0:
			first_in = now
		if day == 45 and absf(hr - 19.0) < 0.13:
			know_evening = int(_knowers(news, n_cit)["any"])
			# the piece from abroad that has gone farthest by the evening: followed through the night
			var holders: Array = []
			for ci in range(n_cit):
				holders.append("c:%d" % ci)
			for id: String in news.items:
				if str((news.items[id] as Dictionary)["source"]) != "local" and news.reach(id, holders) > reach_evening:
					reach_evening = news.reach(id, holders)
					top_id = id
		if day == 45 and absf(hr - 22.0) < 0.13:
			know_night = int(_knowers(news, n_cit)["any"])
		if day == 46 and hr > 8.5 and not out_seen and int(m.get("news_carried_out", 0)) > 0:
			out_seen = true
			var rep0: Dictionary = sim.call("get_news_report")
			for sid: String in (rep0["abroad"] as Dictionary):
				road_seen += int(((rep0["abroad"] as Dictionary)[sid] as Dictionary)["on_the_road"])

	var news2: KNews = sim.get("news")
	var m2: Dictionary = sim.get("metrics")
	var rep: Dictionary = sim.call("get_news_report")
	var kn: Dictionary = _knowers(news2, n_cit)
	ok("the caravans came in with news from home: %d pieces over the two afternoons, the first at %02d:%02d" % [int(m2.get("news_brought", 0)), int(fposmod(first_in, 1440.0) / 60.0), int(fposmod(first_in, 60.0))],
		int(m2.get("news_brought", 0)) >= 6 and first_in > 0.0)
	ok("their people told it in the town and at the depots (%d tellings), and heard the town's news back (%d)" % [int(m2.get("news_from_caravans", 0)), int(m2.get("news_to_caravans", 0))],
		int(m2.get("news_from_caravans", 0)) >= 10 and int(m2.get("news_to_caravans", 0)) >= 3)
	ok("townsfolk passed it on among themselves: %d tellings; %d citizens knew something by seven in the evening, %d by ten, %d of %d by the next afternoon" % [int(m2.get("news_tellings", 0)), know_evening, know_night, int(kn["any"]), n_cit],
		int(m2.get("news_tellings", 0)) >= 60 and know_night >= know_evening and int(kn["any"]) > know_evening and int(kn["any"]) >= 60)
	ok("it goes from mouth to mouth: the farthest piece came through %d mouths; %d knowings straight from a caravan, %d from another citizen" % [int(kn["max_hops"]), int(kn["from_cv"]), int(kn["from_town"])],
		int(kn["max_hops"]) >= 3 and int(kn["from_town"]) > int(kn["from_cv"]))
	var holders2: Array = []
	for ci2 in range(n_cit):
		holders2.append("c:%d" % ci2)
	var reach_now := news2.reach(top_id, holders2) if news2.items.has(top_id) else reach_evening
	ok("a piece from abroad spreads: \"%s\" was known to %.1f %% of the town in the evening and %.1f %% a day on" % [str((news2.items.get(top_id, {}) as Dictionary).get("text", "(forgotten)")), reach_evening * 100.0, reach_now * 100.0],
		top_id != "" and reach_now >= reach_evening and reach_now > 0.02)
	ok("what is written is posted and read whole: %d posted, %d readings" % [int(m2.get("news_posted", 0)), int(m2.get("news_read", 0))], int(m2.get("news_posted", 0)) == 0 or int(m2.get("news_read", 0)) > 0)
	ok("the town's own events are news too: %d of them (a caravan in, the subsidy, a wedding)" % int(m2.get("news_local_events", 0)), int(m2.get("news_local_events", 0)) >= 5)
	ok("the caravans left with the town's news: %d pieces, on the road when they set off (%d), known at home only when they get there" % [int(m2.get("news_carried_out", 0)), road_seen],
		out_seen and int(m2.get("news_carried_out", 0)) >= 3 and road_seen >= 3)
	var st: Dictionary = rep["standing"]
	var moved := 0
	var st_s := ""
	for about: String in st:
		var t := float((st[about] as Dictionary)["tone"])
		var p := float((st[about] as Dictionary)["power"])
		if absf(t) > 1e-4 or absf(p) > 1e-4:
			moved += 1
			st_s += "%s %+.3f/%+.3f  " % [about, t, p]
	ok("the town's regard for the powers, and its sense of their strength, by what it has heard: %s" % st_s, moved >= 2 and st.has("raja") and float((st["raja"] as Dictionary)["tone"]) > 0.0)
	# a citizen asked for news says it
	var said := ""
	for ci3 in range(3, n_cit):
		var c: Dictionary = cits[ci3]
		if str(c["act"]) == "SLEEP":
			continue
		var lines: Array = sim.call("build_citizen_dialogue", c)
		if lines.size() >= 3:
			said = str(lines[2])
			break
	ok("a citizen asked says the news and where it came from: \"%s\"" % said, said.length() > 20 and said.contains("I had it from"))
	var led: Dictionary = sim.call("get_ledger_report")
	ok("and none of it touches the books: goods and money still close", bool(led.get("ok", false)))
	for row: Dictionary in (rep["items"] as Array):
		if float(row["reach"]) > 0.03:
			print("      %4.1f %%  %-9s %s" % [float(row["reach"]) * 100.0, str(row["source"]).left(9), str(row["text"])])

	# the heliograph: the urgent word comes the morning after, thin, to the signallers first
	var flood_day := -1
	for d in range(47, 140):
		for r: Dictionary in news2.from_abroad("jimjam_court", d):
			if bool(r["urgent"]):
				flood_day = d
		if flood_day >= 0:
			break
	sim.call("jump_to_clock", float(flood_day), 23.8)
	sim.call("step_minutes", 15.0)
	sim.call("step_minutes", 15.0)
	var news3: KNews = sim.get("news")
	var sig := 0
	var thin := true
	var hid := ""
	for ci4 in range(n_cit):
		if not str(cits[ci4]["role"]).contains("Heliograph"):
			continue
		for id2: String in news3.what("c:%d" % ci4):
			if bool((news3.items[id2] as Dictionary)["urgent"]):
				sig += 1
				hid = id2
				thin = thin and float((news3.what("c:%d" % ci4)[id2] as Dictionary)["fid"]) < 0.7
	ok("the heliograph brings the urgent word the morning after it happened (day %d: \"%s\"): %d signallers have it, and little of it" % [flood_day, str((news3.items.get(hid, {}) as Dictionary).get("text", "")), sig],
		flood_day >= 0 and sig >= 2 and thin and int((sim.get("metrics") as Dictionary).get("news_by_heliograph", 0)) >= sig)

	print("skywatch_news_test: %d passed, %d failed" % [passed, failed])
	sw.queue_free()
	quit(1 if failed > 0 else 0)
	return true
