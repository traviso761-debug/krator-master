extends SceneTree
## The household of the citadel lives its week as it is written (cd_sim_plan.gd, lived by cd_sim_layer.gd): on paper first, then seven days of it, minute by minute, without the building.
##   python3 tools/harness.py lock --lane auto --stall 90 --desc "week test" -- godot --headless --path godot -s res://tests/citadel_sim_test.gd [-- --paper]      (some two minutes; --paper: some seconds)
## What belongs to every town (walks, meals, goods, money) is asked by the shared audit: tests/sim/town_audit.gd -- --town=citadel
const Layer := preload("res://citadel/cd_sim_layer.gd")
const Book := preload("res://citadel/cd_sim_plan.gd")
const Talk := preload("res://citadel/cd_talk.gd")
const Looks := preload("res://citadel/cd_folk_looks.gd")
const Words := preload("res://tests/citadel_words_test.gd")
const FLAGS := ["lamp:seen", "lamp:taken", "lamp:home", "form:desk", "form:fire", "form:wall"]      # what the visitor can have done (cd_things.gd)
const TOKENS := ["he", "He", "him", "his", "His", "to", "To", "what", "What"]

var passed := 0
var failed := 0
var done := false
var t0 := 0


func ok(name: String, faults: Array) -> void:
	if faults.is_empty():
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL %s (%d)" % [name, faults.size()])
		for f: String in faults.slice(0, 24):
			print("         ", f)


func _process(_dt: float) -> bool:
	if done:
		return true
	done = true
	t0 = Time.get_ticks_msec()
	var s: Node = Layer.new()
	root.add_child(s)
	s.call("setup_simulation", 0.0, 4.0)
	print("on paper")
	_week(s)
	_talk(s)
	if not "--paper" in OS.get_cmdline_user_args():
		print("seven days")
		_live(s)
		print("any hour")
		_hours(s)
	print("citadel_sim: %d passed, %d failed  (%.0f s)" % [passed, failed, (Time.get_ticks_msec() - t0) * 0.001])
	quit(0 if failed == 0 else 1)
	return true


static func clock(m: float) -> String:
	return "%s %02d.%02d" % [Book.DAYS[posmod(int(floorf(m / 1440.0)), 7)], int(fposmod(m / 60.0, 24.0)), int(fposmod(m, 60.0))]


func _week(s: Node) -> void:
	var places: Dictionary = s.get("places")
	var all: Array = s.get("citizens")
	var lost := {}
	var names := {}
	var beds: Array = []
	for c: Dictionary in all:
		for e: Array in c["week"]:
			for p: String in e[2]:
				if not p in ["bed", "own", "town"] and not p.begins_with("@") and not places.has(p):
					lost["%s: %s" % [c["line"], p]] = true
		if str(c["room"]) != "town" and (c["bed"] as Dictionary).is_empty():
			beds.append("%s has no bed in %s" % [c["id"], c["room"]])
		var nm := str(c.get("person_name", ""))
		if nm == "":
			beds.append("%s has no name" % c["id"])
		elif names.has(nm):
			beds.append("%s and %s are both called %s" % [names[nm], c["id"], nm])
		names[nm] = c["id"]
	ok("every place of the week is there (%d people, %d places)" % [all.size(), places.size()], lost.keys())
	ok("everybody has a name and a bed of their own", beds)
	# as many are sent to a place as it has room for: at an affair, where one is called; the rest of the week people choose
	var full: Array = []
	for a: Array in Book.AFFAIRS:
		if str(a[3]) == "":
			continue
		var t := (float(a[0]) * 24.0 + (float(a[1]) + float(a[2])) * 0.5) * 60.0
		var by := {}
		for c: Dictionary in all:
			var w: Array = c["week"]
			var e: Array = w[int(Book.at(w, t)[0])]
			if str(e[5]) == str(a[3]) and (e[2] as Array).size() == 1:
				by[e[2][0]] = int(by.get(e[2][0], 0)) + 1
		for p: String in by:
			if places.has(p) and int(by[p]) > ((places[p] as Dictionary)["spots"] as Array).size():
				full.append("%s: %d are called to %s, which has room for %d" % [a[3], by[p], p, ((places[p] as Dictionary)["spots"] as Array).size()])
	ok("an affair has room for all it calls", full)


func _talk(s: Node) -> void:
	var dumb: Array = []
	var wrong := {}
	var voice := {}
	var said := {}
	var re := RegEx.create_from_string("(?i)\\b(you|your|yours|yourself)\\b")
	var rk := RegEx.create_from_string("\\[E\\]|\\bAlt\\b|\\bCtrl\\b|\\b[Pp]ress (E|the key)\\b|\\binventory\\b|\\bNPC\\b|\\bplayer\\b|\\bclick\\b|\\bquest\\b|\\bsimulation\\b")
	var rt := RegEx.create_from_string("\\{(\\w+)\\}")
	var probe: Object = Words.new()
	var places: Dictionary = s.get("places")
	var lines := {}
	for c: Dictionary in s.get("citizens"):
		lines["%s:%d" % [c["line"], c["k"]]] = c
		if Talk.lines_of(str(c["line"]), int(c["k"])).is_empty():
			dumb.append(str(c["id"]))
	ok("every office has something to say", dumb)
	var tables := Talk.SAY.duplicate()
	tables["(all)"] = Talk.ALL
	for k: String in tables:
		if k != "(all)":
			for l: String in k.split(" "):
				if not lines.has(l if l.contains(":") else l + ":0"):
					wrong["nobody is %s" % l] = true
		for q: Array in tables[k]:
			for t: String in str(q[0]).split(" ", false):
				var w := t.trim_prefix("-")
				var v := w.substr(1)
				var good := false
				match w[0]:
					"!": good = Book.AFFAIRS.any(func(a: Array) -> bool: return str(a[3]).contains(v))
					"@": good = v == "bed" or places.keys().any(func(p: String) -> bool: return p.begins_with(v))
					"+": good = v in ["WORK", "REST", "EAT", "CARRY", "WAY"]
					"d": good = v.is_valid_int() and int(v) < 7
					"h": good = v.count("-") == 1 and v.get_slice("-", 0).is_valid_float() and v.get_slice("-", 1).is_valid_float()
					"f": good = v.substr(1) in FLAGS
				if not good:
					wrong["%s: %s" % [k, t]] = true
			var x := str(q[1])
			for m: RegExMatch in rt.search_all(x):
				if not m.get_string(1) in TOKENS:
					wrong["%s: {%s}" % [k, m.get_string(1)]] = true
			if x.contains("{what}") or x.contains("{What}"):
				if not str(q[0]).contains("+CARRY"):
					wrong["%s: {what} without +CARRY: %s" % [k, x]] = true
			if re.search(str(probe.call("_outside_quotes", x))) != null:
				voice["%s addresses somebody: %s" % [k, x]] = true
			if rk.search(x) != null:
				voice["%s speaks of keys: %s" % [k, x]] = true
			if x.count("“") != x.count("”") or x.contains("\""):
				voice["%s: quotation marks: %s" % [k, x]] = true
			if said.has(x):
				voice["%s and %s say the same: %s" % [k, said[x], x]] = true
			said[x] = k
	probe.call("free")
	ok("what people say asks only for what there is (%d lines)" % said.size(), wrong.keys())
	ok("what people say keeps to the voice", voice.keys())
	# whoever is spoken to at any hour has an answer, and nobody the same twice running
	var mute := {}
	var t := Talk.new()
	for id: String in lines:
		var c: Dictionary = lines[id]
		var w: Array = c["week"]
		var was := ""
		for h in 56:
			var m := h * 180.0 + 30.0
			var e: Array = w[int(Book.at(w, m)[0])]
			var f := {"place": str((e[2] as Array)[0]) if not (e[2] as Array).is_empty() else "bed", "act": str(e[1]), "way": h % 5 == 0, "carry": "", "day": int(m / 1440.0), "hour": fposmod(m / 60.0, 24.0),
				"affairs": [e[5]] if str(e[5]) != "" else [], "flags": {}}
			var x := t.say(c, f, "the Court of the Thousand" if h % 5 == 0 else "")
			if x == "" or x.contains("{") or x == was:
				mute["%s, %s: “%s”" % [id, clock(m), x]] = true
			was = x
	ok("whoever is spoken to answers", mute.keys())
	var plain: Array = []
	for c: Dictionary in s.get("citizens"):
		if not Looks.KINDS.has(str((c["look"] as Dictionary)["kind"])):
			plain.append("%s looks like %s" % [c["id"], c["look"]["kind"]])
	ok("everybody has something to wear", plain)


func _live(s: Node) -> void:
	var asked := {}      # affair -> [called, there, whoever is not]
	var off := {}
	var spots := {}
	var stacked := 0
	var all: Array = s.get("citizens")
	var begin := float(s.get("clock_min"))
	for k in 7 * 1440:
		s.call("step_minutes", 1.0)
		var now := float(s.get("clock_min"))
		for a: Array in Book.AFFAIRS:
			var t := (float(a[0]) * 24.0 + lerpf(float(a[1]), float(a[2]), 0.45)) * 60.0
			if str(a[3]) == "" or absf(fposmod(now, 10080.0) - t) > 0.5 or asked.has(a[3]):
				continue
			var q := [0, 0, []]
			for c: Dictionary in all:
				var w: Array = c["week"]
				var e: Array = w[int(Book.at(w, now)[0])]
				if str(e[5]) != str(a[3]):
					continue
				q[0] += 1
				# (there; or carrying something for it; or between two rooms of the bath, two stalls of a market)
				if str(c["act"]) in ["FETCH", "DELIVER"] or (str(c["place"]) in (e[2] as Array) and (now >= float(c["t1"]) or int(c["leg"]) > 0 or str(e[1]) in ["FREE", "REST"])):
					q[1] += 1
				else:
					(q[2] as Array).append("%s %s %s" % [str(c["id"]).trim_prefix("cd."), str(c["act"]).to_lower(), c["place"]])
			asked[a[3]] = q
		if k % 20 == 0:
			if int(s.call("off_bed_sleepers")) > 0:
				off[clock(now)] = true
			for f: String in (s.call("seat_report") as Dictionary)["audit"]:
				spots[f] = true
			stacked = maxi(stacked, int(s.call("stacked_pairs")))
	var held: Array = []
	for a: Array in Book.AFFAIRS:
		if str(a[3]) == "":
			continue
		var q: Array = asked.get(a[3], [0, 0, []])
		print("         %-72s %3d of %3d" % [a[3], q[1], q[0]])
		if int(q[0]) == 0 or float(q[1]) < 0.9 * float(q[0]):
			held.append("%s: %d of %d are there; not %s" % [a[3], q[1], q[0], ", ".join(PackedStringArray(q[2]))])
	ok("whoever is called to an affair is at it", held)
	ok("nobody sleeps but in bed", off.keys())
	ok("nobody has a place that is another's", spots.keys())
	ok("nobody stands in another out of doors", [] if stacked == 0 else ["%d pairs at once" % stacked])
	var r: Dictionary = s.call("get_ledger_report")
	ok("the week's book closes (goods %.5f kg, money %.2f)" % [r["max_abs_residual"], r["money_residual"]], [] if r["ok"] else ["it does not"])
	var hungry: Array = []
	for c: Dictionary in all:
		if float((c["nd"] as Dictionary)["eat"]) > 90.0:
			hungry.append("%s" % c["id"])
	ok("nobody is left hungry", hungry)
	if absf(float(s.get("clock_min")) - begin - 10080.0) > 0.01:
		ok("a week has seven days", ["%.2f minutes" % (float(s.get("clock_min")) - begin)])


## a picture, or a visitor who sleeps, sets the clock: at whatever hour it is set everybody is somewhere, and in what they are doing
func _hours(s: Node) -> void:
	var bad := {}
	for h in range(0, 168, 5):
		s.call("jump_to", float(h / 24), float(h % 24) + 0.4)
		var here := {}
		for c: Dictionary in s.get("citizens"):
			var f: Dictionary = s.call("figure", c)
			var at: Vector3 = f["at"]
			if not at.is_finite() or (at == Vector3.ZERO and not bool(f["hid"])):
				bad["%s at %d h is nowhere" % [c["id"], h]] = true
			if str(c["act"]) == "":
				bad["%s at %d h does nothing" % [c["id"], h]] = true
			if c.has("stand"):
				var key := "%s %d" % [c["stand"][0], int(c["stand"][1])]
				if here.has(key):
					bad["%d h: %s and %s are both at %s" % [h, here[key], c["id"], key]] = true
				here[key] = c["id"]
		if int(s.call("off_bed_sleepers")) > 0:
			bad["%d h: somebody sleeps out of bed" % h] = true
	ok("the clock can be set to any hour", bad.keys())
