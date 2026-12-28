extends SceneTree
## A person stays who he is (krator/sim/town/kperson.gd; KratorSimCrowd.deal, stand_for, dress_as), headless, each check with a negative:
##   & <godot> --headless --path godot --script res://tests/person_test.gd
##   - one person's record is the same drawn again from nothing (negative: the next bed's is another's);
##   - the name is by the people's own rules and the sex the town gave; a child's follows its parents;
##   - a guard fights better than a townsman, a temper is not everybody's;
##   - two who walk past each other keep their figures (negative: dealt by rank, as before, they swap);
##   - a figure dressed as A, then others, then A again on another figure, looks the same (negative: B does not).
const KPerson := preload("res://krator/sim/town/kperson.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
var passes := 0
var fails := 0


func ok(c: bool, m: String) -> void:
	print(("ok   " if c else "FAIL ") + m)
	passes += int(c)
	fails += int(not c)


static func cit(k: int, people := "xanadu", tier := "town", age := "adult") -> Dictionary:
	return {"id": "t.cit.%d" % k, "born": "lot.%d/%d" % [k / 4, k % 4], "people": people, "tier": tier, "age": age, "body": "mpfb_male" if k % 2 == 0 else "mpfb_female"}


static func shown(fig: KCharFigure) -> String:
	var ids: Array = []
	for id: String in fig._live:
		if (fig._live[id] as MeshInstance3D).visible:
			ids.append(id)
	ids.sort()
	return "%s %s %s %.4f" % [fig.body, ids, JSON.stringify(fig.record, "", true), fig.skeleton.scale.x]


func _initialize() -> void:
	var t0 := Time.get_ticks_usec()
	var first := {}
	var names := {}
	var looks := {}
	for k in range(1200):
		var r := KPerson.of("test", cit(k))
		first[k] = JSON.stringify(r)
		names[r["name"]] = true
		looks[r["seed"]] = true
	print("     %.2f ms a person; %d names among 1200, such as %s" % [(Time.get_ticks_usec() - t0) / 1200000.0, names.size(), names.keys().slice(0, 6)])
	KPerson.forget()
	var same := 0
	var nxt := 0
	for k in range(1199, -1, -1):
		same += int(JSON.stringify(KPerson.of("test", cit(k))) == str(first[k]))
		nxt += int(str(KPerson.of("test", cit(k))["name"]) == str(JSON.parse_string(first[(k + 2) % 1200])["name"]))
	ok(same == 1200, "1200 people drawn again from nothing, in another order, are the same people (%d)" % same)
	ok(nxt < 60, "  negative: the next one's name is not his (%d the same by chance)" % nxt)
	ok(looks.size() == 1200, "each has a look of his own (%d)" % looks.size())
	var moved := cit(8)
	moved["id"] = "t.cit.9999"
	ok(str(KPerson.of("test", moved)["name"]) == str(JSON.parse_string(first[8])["name"]), "a town that counts its people otherwise keeps them: the home and the bed are what he is drawn from")
	var other := KPerson.of("test2", cit(8))
	ok(str(other["seed"]) != str(JSON.parse_string(first[8])["seed"]), "  negative: the same bed in another town is somebody else")

	var x := KPerson.of("n", cit(1))
	var jj := KPerson.of("n", cit(3, "jimjam", "lotus_weaver"))
	ok(str(x["culture"]) == "xanadu" and str(jj["culture"]) == "jimjam" and str(x["sex"]) == "f", "named by their own people's rules: %s (%s), %s (%s)" % [x["name"], x["gloss"], jj["name"], jj["gloss"]])
	var pa := KPerson.of("n", cit(4))
	var ma := KPerson.of("n", cit(5))
	var kid := KPerson.of("n", cit(6, "xanadu", "town", "child"), [pa, ma])
	print("     %s and %s, their child %s" % [pa["name"], ma["name"], kid["name"]])
	ok(int(kid["years"]) < 14 and KPerson.look(kid).has("age") and not KPerson.look(pa).has("age"), "a child is a child's age and size")

	var sums := {"town": 0.0, "askari": 0.0}
	var words := {}
	for k in range(200):
		for t: String in sums:
			var r := KPerson.of("s_" + t, cit(k, "xanadu", t))
			sums[t] = float(sums[t]) + float((r["stats"] as Dictionary)["melee_atk"]) / 200.0
			words[r["traits"]] = true
	ok(float(sums["askari"]) > float(sums["town"]) + 20.0, "a guard strikes better than a townsman (%.0f against %.0f)" % [sums["askari"], sums["town"]])
	ok(words.size() > 25, "tempers differ (%d pairs of words in 400)" % words.size())
	print("     ", KPerson.line(pa), "  ", KPerson.line(kid), "  ", pa["stats"])

	var crowd := Crowd.new()
	var specs: Array[Dictionary] = []
	for i in 6:
		specs.append({"id": "P%d" % i, "people": "xanadu", "tier": "town", "body": "mpfb_male" if i % 2 == 0 else "mpfb_female", "seed": 100 + i, "group": "town",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	root.add_child(crowd)
	while (crowd.get("npcs") as Array).size() < 6:
		crowd.call("_spawn_next_batch", 1)
	# eight walking to and fro along a line of ten metres, the eye at its end
	var held := {}
	var rank := {}
	var swaps := 0
	var by_rank := 0
	for step in range(200):
		var cands: Array = []
		for w in 5:
			cands.append([absf(10.0 * sin(step * 0.05 * (1.0 + w * 0.31) + w)), "w.%d" % w])
		cands.sort()
		var now: Dictionary = crowd.call("deal", held, cands, range(6))
		var now_r := {}
		for i in cands.size():
			now_r[i] = cands[i][1]
		for s: int in now:
			swaps += int(held.has(s) and held[s] != now[s])
		for s: int in now_r:
			by_rank += int(rank.has(s) and rank[s] != now_r[s])
		held = now
		rank = now_r
	ok(swaps == 0 and held.size() == 5, "five who walk past each other keep their figures (%d changes)" % swaps)
	ok(by_rank > 50, "  negative: dealt by who is nearest, as before, they change (%d)" % by_rank)
	var full: Array = []
	for w in 9:
		full.append([5.0 + w * 9.0, "f.%d" % w])
	var d1: Dictionary = crowd.call("deal", {}, full, range(6))
	full.push_front([4.0, "f.new"])
	var d2: Dictionary = crowd.call("deal", d1, full, range(6))
	var stayed := 0
	for s: int in d1:
		stayed += int(d2.get(s) == d1[s])
	ok(stayed == 5 and d2.values().has("f.new") and not d2.values().has("f.5"), "with every figure given out, one come near takes the farthest one's, and only his (%d kept)" % stayed)
	full = full.slice(1).slice(0, 6)
	full.append([51.0, "f.8"])
	var d3: Dictionary = crowd.call("deal", d1, full, range(6))
	ok(d3 == d1, "  negative: one no nearer than they are takes nobody's")

	# dressed as A, then as others, then as A on another figure
	var look := func(id: String) -> Dictionary: return KPerson.look(KPerson.of("d", cit(int(id.get_slice(".", 1)), "xanadu", ["town", "guild", "rich", "priest"][int(id.get_slice(".", 1)) % 4])))
	var N: Array = crowd.get("npcs")
	var got: Dictionary = crowd.call("stand_for", {0: "d.2"}, look, 1)
	var a1 := shown(N[0]["fig"])
	ok(got.get(0, "") == "d.2" and str(N[0]["talk_name"]) == str(KPerson.of("d", cit(2, "xanadu", "rich"))["name"]), "a figure is dressed as the one it stands for, and answers to his name (%s)" % N[0]["talk_name"])
	for k in [4, 6, 9, 11, 13]:
		crowd.call("stand_for", {0: "d.%d" % k}, look, 1)
	var b1 := shown(N[0]["fig"])
	ok(b1 != a1, "  negative: as somebody else it looks otherwise")
	crowd.call("stand_for", {3: "d.2"}, look, 1)
	ok(shown(N[3]["fig"]) == a1, "met again on another figure, one that had the other body, he looks the same")
	ok((crowd.call("stand_for", {0: "d.20", 1: "d.21", 2: "d.22"}, look, 1) as Dictionary).size() == 1, "one is dressed a frame; the others are not shown in someone else's clothes meanwhile")
	var most := 0
	for k in range(40):
		crowd.call("stand_for", {1: "d.%d" % (k * 2 + 1)}, look, 1)
		most = maxi(most, (N[1]["fig"] as KCharFigure)._live.size())
	ok(most < 24, "forty people on one figure leave no clothes behind (%d meshes at most)" % most)
	var ts := Time.get_ticks_usec()
	for k in range(40):
		crowd.call("stand_for", {1: "d.%d" % (k * 2 + 1)}, look, 1)
	print("     %.1f ms to dress one, his clothes read" % ((Time.get_ticks_usec() - ts) / 40000.0))
	print("person_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)