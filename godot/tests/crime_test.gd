extends SceneTree
## KCrime (krator/crime.gd): the Godot twin of core/simulation/77-sim-6-crime.js. Headless:
##   godot --headless --path godot --script res://tests/crime_test.gd
const KCrime := preload("res://krator/crime.gd")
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
	# the JS's hash, value for value (node: hash(1,2,3), hash(20261102,917,123456789,5000,4), hash(-5,4000000000))
	var h1 := KCrime.hash01([1, 2, 3])
	var h2 := KCrime.hash01([20261102, 917, 123456789, 5000, 4])
	var h3 := KCrime.hash01([-5, 4000000000])
	ok("the hash is the JS's own, value for value (%.12f, %.12f, %.12f)" % [h1, h2, h3], absf(h1 - 0.823007398750633) < 1e-12 and absf(h2 - 0.6305299145169556) < 1e-12 and absf(h3 - 0.5247204971965402) < 1e-12)

	var law := KCrime.new()
	# seen: the isle demo's numbers
	ok("alone by day a crime is seen one time in ten; among five, three in ten; a guard among them, eight in ten",
		absf(law.seen_odds(0, 0, 12.0) - 0.1) < 1e-9 and absf(law.seen_odds(5, 0, 12.0) - 0.3) < 1e-9 and absf(law.seen_odds(5, 1, 12.0) - 0.8) < 1e-9)
	ok("at night far less (0.4 of it), and never surer than 0.95", absf(law.seen_odds(5, 0, 23.0) - 0.12) < 1e-9 and absf(law.seen_odds(5, 0, 3.0) - 0.12) < 1e-9 and law.seen_odds(40, 3, 12.0) == 0.95)

	# standing
	var r0: Dictionary = law.offence("theft", "player", "jimjam", false, 100.0)
	var r1: Dictionary = law.offence("theft", "player", "jimjam", true, 110.0)
	var r2: Dictionary = law.offence("loot_body", "player", "jimjam", true, 120.0, 2)
	ok("an offence nobody of theirs saw costs nothing; seen, a theft costs %d standing and robbing the dead %d a thing (now %d)" % [int(r1["cost"]), int(KCrime.COST["loot_body"]), int(r2["standing"])],
		float(r0["cost"]) == 0.0 and float(r0["standing"]) == 0.0 and float(r1["cost"]) == 10.0 and float(r2["cost"]) == 12.0 and float(r2["standing"]) == -22.0)
	ok("it is that faction's standing, and that offender's", law.standing_of("izani") == 0.0 and law.standing_of("jimjam", "someone_else") == 0.0 and law.standing_of("jimjam") == -22.0)

	# arrest: by the guard's distance
	ok("a guard at the spot arrests seven times in ten, at half his reach 0.35, out of reach never", absf(law.arrest_odds(0.0) - 0.7) < 1e-9 and absf(law.arrest_odds(200.0) - 0.35) < 1e-9 and law.arrest_odds(401.0) == 0.0)
	var got := 0
	var resisted := 0
	var n := 2000
	for i in range(n):
		var a: Dictionary = law.arrest("thief_%d" % i, "theft", 5000.0 + float(i), 0.7)
		if bool(a["arrested"]):
			got += 1
			if bool(a["resisted"]):
				resisted += 1
	ok("over %d alarms at the spot %d are arrested (0.70), and %d of those resist (0.15)" % [n, got, resisted], absf(float(got) / float(n) - 0.7) < 0.03 and absf(float(resisted) / float(maxi(1, got)) - 0.15) < 0.03)
	var same_a: Dictionary = law.arrest("kira", "theft", 7000.0, 0.7)
	var law2 := KCrime.new()
	var same_b: Dictionary = law2.arrest("kira", "theft", 7000.0, 0.7)
	ok("the same offender at the same minute meets the same end, whoever asks", same_a == same_b)

	# held and let go
	var sure := KCrime.new()
	var a1: Dictionary = sure.arrest("kira", "theft", 1000.0, 1.0, false)
	var a2: Dictionary = sure.arrest("kiri", "theft", 1000.0, 1.0, true, "jimjam")
	ok("arrested, one who goes quietly is held a week, one who fights it a month (and it costs standing)", bool(a1["arrested"]) and float(a1["days"]) == 7.0 and float(a2["days"]) == 30.0 and sure.standing_of("jimjam", "kiri") == -15.0)
	ok("held until the day, and not after", sure.held("kira", 1000.0 + 6.9 * 1440.0) and not sure.held("kira", 1000.0 + 7.1 * 1440.0) and sure.held("kiri", 1000.0 + 29.0 * 1440.0))
	ok("let go, they are held no more", sure.release("kira", 2000.0) and not sure.held("kira", 2000.0) and not sure.release("kira", 2001.0))
	var small := KCrime.new(7, {"arrest": {"reach": 40.0}, "jail": {"days": 2.0}})
	ok("a host gives its own numbers where its place is small: reach 40 m, two days", absf(small.arrest_odds(20.0) - 0.35) < 1e-9 and float((small.arrest("x", "theft", 0.0, 1.0, false) as Dictionary)["days"]) == 2.0
		and absf(small.seen_odds(5, 0, 12.0) - 0.3) < 1e-9)
	ok("the report has the standing, who is held and the counts", (sure.report()["held"] as Dictionary).has("kiri") and int(law.stats["arrested"]) == got + (1 if bool(same_a["arrested"]) else 0))

	print("crime_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
