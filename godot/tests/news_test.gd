extends SceneTree
## KNews (krator/news.gd): news as records, who has heard it, how it passes on. Headless:
##   godot --headless --path godot --script res://tests/news_test.gd
const KNews := preload("res://krator/news.gd")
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
	var D := 1440.0
	var n := KNews.new()
	ok("the sources and lines load: five sources, a line set for each and the local kinds", n.load_data() and n.sources.size() == 5 and n.templates.has("local")
		and n.templates.has("jimjam_court") and n.templates.has("roketstad") and n.templates.has("north_frontier") and n.templates.has("izani_roads") and n.templates.has("historians"))

	# a record, and who knows it
	var a := n.add({"kind": "court", "about": "raja", "text": "The Raja has forgiven a tithe.", "born": 0.0, "weight": 0.6, "tone": 0.5, "ttl_days": 10})
	var b := n.add({"kind": "talk", "about": "", "text": "Small talk.", "born": 0.0, "weight": 0.2, "ttl_days": 2})
	ok("a record keeps its fields and is fresh when it happens, half gone at half its time, gone at the end",
		absf(n.fresh(a, 0.0) - 1.0) < 1e-6 and absf(n.fresh(a, 5.0 * D) - 0.5) < 1e-6 and n.fresh(a, 10.0 * D) == 0.0 and str((n.items[a] as Dictionary)["about"]) == "raja")
	ok("the same record added twice is one record", n.add(n.items[a]) == a and n.items.size() == 2)
	n.learn("cv:x", a, 10.0)
	n.learn("cv:x", b, 10.0)
	ok("a carrier knows what it was given, whole", n.knows("cv:x", a) and float((n.what("cv:x")[a] as Dictionary)["fid"]) == 1.0 and int((n.what("cv:x")[a] as Dictionary)["hops"]) == 0)

	# telling: the weightiest first, a little lost at each mouth
	var got: Array = n.tell("cv:x", "c:1", 20.0, 1)
	var k1: Dictionary = n.what("c:1").get(a, {})
	ok("told one thing, a carrier tells the weightier; the listener has it at one mouth's remove and a little less whole",
		got == [a] and not n.knows("c:1", b) and int(k1["hops"]) == 1 and absf(float(k1["fid"]) - KNews.RETELL_FID) < 1e-6 and str(k1["from"]) == "cv:x")
	n.tell("c:1", "c:2", 30.0, 1)
	n.tell("c:2", "c:3", 40.0, 1)
	var k3: Dictionary = n.what("c:3").get(a, {})
	ok("down a chain of three it is three mouths off and %.2f of it is left" % float(k3.get("fid", 0.0)), int(k3.get("hops", 0)) == 3 and absf(float(k3["fid"]) - pow(KNews.RETELL_FID, 3.0)) < 1e-6)
	ok("nobody is told what they already know as well", n.tell("c:1", "c:2", 50.0, 3).is_empty() and n.tell("c:2", "c:1", 50.0, 3).is_empty())
	ok("a fuller telling replaces a thin one: the third hand hears it from the carrier", n.tell("cv:x", "c:3", 60.0, 2).has(a) and float((n.what("c:3")[a] as Dictionary)["fid"]) > 0.85 and int(n.stats["bettered"]) == 1)
	ok("an exchange goes both ways", n.learn("c:9", n.add({"kind": "talk", "text": "A wedding.", "born": 50.0, "weight": 0.3, "ttl_days": 3}), 55.0) == 1 and n.exchange("c:9", "cv:x", 60.0, 1) == 2)
	ok("stale news is not worth telling", n.tell("cv:x", "c:5", 1.99 * D, 5).has(a) and not n.knows("c:5", b))
	ok("read off a notice, news loses nothing", n.learn("notice:hall", a, 70.0) == 1 and n.tell("notice:hall", "c:6", 80.0, 1, 1.0) == [a] and float((n.what("c:6")[a] as Dictionary)["fid"]) == 1.0 and int(n.stats["read"]) == 1)

	# standing: by what has been heard, how many heard it, how well and how lately
	var town: Array = ["c:1", "c:2", "c:3", "c:4", "c:5", "c:6", "c:7", "c:8"]
	var s_now := n.standing(town, "raja", 100.0)
	var s_late := n.standing(town, "raja", 8.0 * D)
	ok("a town's regard for the Raja rises with good news of him (%.3f with five of eight having heard), and fades as the news ages (%.3f)" % [s_now, s_late],
		s_now > 0.1 and s_late > 0.0 and s_late < s_now * 0.4 and n.standing(town, "iziz", 100.0) == 0.0 and absf(n.reach(a, town) - 0.625) < 1e-6)
	var bad := n.add({"kind": "court", "about": "raja", "text": "The Raja has raised the tithe.", "born": 100.0, "weight": 0.6, "tone": -0.6, "ttl_days": 10})
	for h: String in town:
		n.learn(h, bad, 110.0, "notice:hall", 1, 1.0)
	ok("and falls with bad news that everyone has read (%.3f)" % n.standing(town, "raja", 120.0), n.standing(town, "raja", 120.0) < 0.0)

	# what happens abroad is the same whoever asks
	var d0: Array = []
	var seen := 0
	var urgent := 0
	for day in range(40, 80):
		var rows: Array = n.from_abroad("jimjam_court", day)
		seen += rows.size()
		for r: Dictionary in rows:
			urgent += 1 if bool(r["urgent"]) else 0
		if day == 47:
			d0 = rows
	var n2 := KNews.new()
	n2.load_data()
	var same: bool = JSON.stringify(n2.from_abroad("jimjam_court", 47)) == JSON.stringify(d0)
	ok("what happened at a source on a day is the same for whoever asks; forty days of the court: %d things, %d urgent" % [seen, urgent], same and seen >= 12 and seen <= 40 and urgent >= 1)
	var filled := true
	for src: String in ["jimjam_court", "roketstad", "north_frontier", "izani_roads", "historians"]:
		for day2 in range(40, 100):
			for r2: Dictionary in n.from_abroad(src, day2):
				filled = filled and not str(r2["text"]).contains("{") and str(r2["text"]).length() > 12 and str(r2["id"]).begins_with("a:" + src)
	ok("every line comes out with its blanks filled", filled)

	# a caravan brings the freshest and weightiest of the days since it was last home
	var m := KNews.new()
	m.load_data()
	var now := 60.0 * D + 14.0 * 60.0
	var brought: Array = m.load_carrier("cv:royal", "jimjam_court", 50, 57, now, 3)
	var all_fresh := true
	for id: String in brought:
		all_fresh = all_fresh and m.fresh(id, now) > 0.05 and float((m.what("cv:royal")[id] as Dictionary)["fid"]) == 1.0
	ok("a caravan comes in with up to three things from home, each still news (%d)" % brought.size(), brought.size() >= 1 and brought.size() <= 3 and all_fresh)
	ok("and says them: \"%s\"" % m.say("cv:royal", now), m.say("cv:royal", now).length() > 12)
	var heard: Array = m.tell("cv:royal", "c:1", now + 5.0, 1)
	var line := m.say("c:1", now + 30.0, func(h: String) -> String: return "a driver of the Raja's convoy" if h.begins_with("cv:") else h)
	ok("a townsman who heard it says where he had it: \"%s\"" % line, heard.size() == 1 and line.contains("a driver of the Raja's convoy") and line.contains("just now"))

	# the town's own news goes out with the caravan and is known at the other end when it gets there
	var loc := m.local("shortage", {"good": "rice"}, now)
	var loc2 := m.local("wedding", {"a": "Anju", "b": "Vel"}, now, "l:wed:1")
	m.learn("c:1", loc, now)
	m.learn("c:1", loc2, now)
	m.exchange("c:1", "cv:royal", now + 60.0, 2)
	var went := m.carry_out("cv:royal", "jimjam_court", now + 3.0 * D)
	ok("a local event is a record of this place: \"%s\"" % str((m.items[loc] as Dictionary)["text"]), str((m.items[loc] as Dictionary)["source"]) == "local" and str((m.items[loc] as Dictionary)["about"]) == "skywatch" and loc2 == "l:wed:1")
	ok("a caravan that heard the town's news takes it home (%d pieces, none of what it brought), where nobody knows it until the caravan is there" % went,
		went == 2 and m.known_abroad("jimjam_court", now + 2.9 * D).is_empty() and m.known_abroad("jimjam_court", now + 3.1 * D).size() == 2)
	ok("and the court thinks the less of Skywatch's strength for it (%.3f)" % m.standing_abroad("jimjam_court", "skywatch", now + 3.1 * D, "power"), m.standing_abroad("jimjam_court", "skywatch", now + 3.1 * D, "power") < -0.05)

	# forgetting
	var before := m.items.size()
	var gone := m.tidy(now + 40.0 * D)
	ok("news whose time is up is forgotten by all (%d of %d), but the world keeps what it was told" % [gone, before], gone == before and m.what("c:1").is_empty() and m.known_abroad("jimjam_court", now + 40.0 * D).size() == 2)

	print("news_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
