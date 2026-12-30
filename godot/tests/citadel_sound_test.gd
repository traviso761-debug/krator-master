extends SceneTree
## THE SOUND OF THE CITADEL (citadel/cd_audio.gd): is there a sound for every word somebody asks for, and somebody who asks for every sound; does each room answer as its size and its walls would
## have it; is water heard where it falls and a hearth where it burns; does a shut door keep a sound in; does one hear what one treads on, who works, who sings, and the hour when it is struck.
##   python3 tools/harness.py lock --lane auto --stall 150 -- godot --headless --path godot --script res://tests/citadel_sound_test.gd -- --no-gi --sound
## (the whole citadel; two minutes. Nothing is heard here: tools/listen.gd writes down what the loudspeakers get)
const DIR := "res://citadel/data/sound/"
var passed := 0
var failed := 0
var host: Node3D = null
var au: Node3D = null
var A: GDScript = null
var t := 0.0
var step := 0
var cost := 0.0


func ok(name: String, cond: bool, why: Variant = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	A = load("res://citadel/cd_audio.gd")
	_words()
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _process(dt: float) -> bool:
	t += dt
	if step == 0:
		au = host.get("audio")
		if au == null or not bool(au.get("on")):
			ok("there is sound", false, "start it with --sound")
			return _end()
		if int((au.get("stats") as Dictionary)["ms"]) == 0 and t < 40.0:
			return false
		host.set_process(false)      # (the building stands still: only what is heard goes on)
		au.set_process(false)
		ok("every sound can be read", int(au.get("stats")["made"]) == (au.get("_files") as Dictionary).size(), au.get("stats"))
		_rooms()
		_places()
		_doors()
		_floors()
		_hours()
		_people(5.0, "temple", Vector3(0, 0, 11), 1)
		step = 1
		return _end()
	return false


func _end() -> bool:
	print("citadel_sound: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
	return true


# ------------------------------------------------------------------ the words
## what the builders, the hand and the clock ask for, against what there is
func _words() -> void:
	var files: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "sound.json"))
	var kin := {}
	for n: String in files:
		kin[n] = n
		kin[n.get_slice(".", 0) if n.get_slice(".", 0) != "step" else n.get_slice(".", 0) + "." + n.get_slice(".", 1)] = n
	var c := A.get_script_constant_map()
	var asked := {}
	var said := RegEx.create_from_string("(?:sound\"?[(,] ?|_sound\\(|strike\\(|hears\\()\"([a-z_]+)\"")
	for d: String in ["res://citadel/", "res://sanctum/", "res://"]:
		for f: String in DirAccess.get_files_at(d):
			if f.ends_with(".gd") and (f.begins_with("cd_") or f == "sn_touch.gd" or f == "citadel.gd"):
				for m: RegExMatch in said.search_all(FileAccess.get_file_as_string(d + f)):
					asked[m.get_string(1)] = f
	for k: String in c["HAND"]:
		asked[c["HAND"][k][0]] = "HAND " + k
	for k: String in c["WORK"]:
		for q: Array in c["WORK"][k]:
			asked[q[1]] = "WORK " + k
	for q: Array in c["HOURS"]:
		asked[q[4]] = "HOURS"
	for l: Dictionary in [c["SINGS"], c["NIGHT_SINGS"]]:
		for z: String in l:
			for b: String in l[z]:
				asked[b] = "birds"
	var mute: Array = []
	for n: String in asked:
		if not kin.has(n):
			mute.append("%s (%s)" % [n, asked[n]])
	ok("whatever is asked for is there", mute.is_empty(), mute)
	var quiet: Array = []
	for n: String in asked:
		if not (c["LOUD"] as Dictionary).has(n) and kin.has(n) and not str(files[kin[n]]["what"]) in ["loop", "bed"]:
			quiet.append(n)
	ok("and it is said how loud it is", quiet.is_empty(), quiet)
	# the owner's rule (core/audio/README.md): a sound is kept only when something plays it
	var used := {"thump": true, "door": true, "shut": true, "clap": true, "bell_small": true, "drum_low": true, "breath": true, "chant": true, "rill": true, "sheet": true, "jet": true, "fall": true}
	used.merge(asked)
	var text := FileAccess.get_file_as_string("res://citadel/cd_audio.gd") + FileAccess.get_file_as_string("res://citadel/cd_flow.gd")
	var idle := {}
	for n: String in files:
		var fam := n.get_slice(".", 0)
		if fam in ["song", "school", "step"] or used.has(fam) or text.contains("\"%s\"" % fam):
			continue
		idle[fam] = true
	ok("nothing lies there that nobody plays", idle.is_empty(), idle.keys())
	for n: String in files:
		if not FileAccess.file_exists(DIR + n + ".ogg"):
			ok("the file of " + n, false)
	ok("a phrase for every line of the Decree", range(1, 55).all(func(i: int) -> bool: return files.has("song.%02d" % i)))


# ------------------------------------------------------------------ the rooms
func _rooms() -> void:
	var of: Array = au.get("_of")
	var node: Dictionary = au.get("_node")
	var bad: Array = []
	for o: Dictionary in of:
		if o["id"] != "" and (not is_finite(float(o["rt"])) or float(o["rt"]) < 0.25 or float(o["rt"]) > 9.0):
			bad.append(o)
	ok("every room has an echo", bad.is_empty(), bad)
	var rt := func(id: String) -> float: return float(of[int(node[id])]["rt"])
	# (what one would measure: a hall that size in stone four to seven seconds, a tent half of one)
	for q: Array in [["decree.hall", 3.5, 7.5], ["dome.hall", 5.0, 9.0], ["wheel.hub", 4.0, 8.0], ["waiting.felt", 0.25, 0.8], ["wheel.blue", 0.25, 1.0], ["ice.pits", 5.0, 9.0], ["bath.hot", 3.5, 7.5], ["sultan.bed", 0.3, 1.4], ["harem.school", 0.8, 2.4]]:
		ok("%s answers for %.1f s" % [q[0], rt.call(q[0])], rt.call(q[0]) >= q[1] and rt.call(q[0]) <= q[2], q)
	var lost: Array = []
	for r: Dictionary in host.get("rooms"):
		if not node.has(r["id"]):
			lost.append(r["id"])
		elif int(node[r["id"]]) != 0 and (au.get("_ways")[int(node[r["id"]])] as Array).is_empty():
			lost.append(r["id"])
	ok("a sound finds its way into every room", lost.is_empty(), lost)


## one stands at p (zone axes, the feet) for a moment
func _stand(z: String, p: Vector3) -> void:
	var q: Vector3 = ((host.get("frames") as Dictionary).get(z, Transform3D.IDENTITY) as Transform3D) * p
	host.set("walk_mode", true)
	(host.get("walker") as Node3D).global_position = host.call("there", q)
	(host.get("cam") as Camera3D).global_position = host.call("there", q + Vector3(0, 1.62, 0))
	au.set("_ear", q + Vector3(0, 1.62, 0))
	for v: Dictionary in au.get("_voices"):
		v["src"] = -1
		v["lv"] = 0.0
		v["to"] = 0.0
	au.call("_moment")


func _voices() -> Array:
	return (au.get("told") as Dictionary).get("voices", [])


# ------------------------------------------------------------------ what is heard where
func _places() -> void:
	var c: Node = (host.get("zones") as Dictionary)["court"]
	(c.get_meta("breath") as Dictionary)["t"] = 70.0      # (the fountain stands)
	for f: Callable in (c.get("ticks") as Array):
		f.call(0.01)
	host.set("sim_hour", 14.0)
	for q: Array in [["court", Vector3(-5, 0, 6), ["jet"], "court"], ["chasm", Vector3(0, 0, 0), ["fall", "sheet", "rill"], "chasm"], ["kitchen", Vector3(16.0, 0, -7.4), ["fire", "pot"], "kitchen"], ["ice", Vector3(-12, 0, -9), [], ""],
		["temple", Vector3(1.0, 0, 24.5), ["mill", "sheet"], "temple"], ["mint", Vector3(13.6, 0, 11.6), ["fire"], "mint"], ["waiting", Vector3(-9.0, 0, -17.0), ["fire"], "waiting"], ["tower", Vector3(3.0, 0, 4.0), ["rill", "sheet", "pot", "pipes"], "tower"], ["wheel", Vector3(0, 0, 15), [], ""]]:
		_stand(q[0], q[1])
		var v := _voices()
		var first: Array = v[0] if not v.is_empty() else ["nothing", "", 0.0]
		if (q[2] as Array).is_empty():
			ok("in %s no water and no fire of its own" % q[0], v.all(func(w: Array) -> bool: return float(w[2]) < 34.0), v)
		else:
			ok("in %s one hears %s first" % [q[0], first[0]], first[0] in q[2] and first[1] == q[3], v)
	(c.get_meta("breath") as Dictionary)["t"] = 20.0      # (and now it does not)
	for f: Callable in (c.get("ticks") as Array):
		f.call(0.01)
	_stand("court", Vector3(-5, 0, 6))
	ok("a fountain that does not stand makes no noise", _voices().all(func(w: Array) -> bool: return not (w[0] == "jet" and w[1] == "court" and float(w[2]) > 48.0)), _voices())
	var n := {}
	for s: Dictionary in au.get("_src"):
		n[s["k"]] = int(n.get(s["k"], 0)) + 1
	print("       ", n)
	ok("there are fires, falls and runnels", int(n.get("fire", 0)) >= 12 and int(n.get("rill", 0)) >= 20 and int(n.get("jet", 0)) >= 8, n)
	var t0 := Time.get_ticks_usec()
	for i in 20:
		au.call("_moment")
	ok("it costs little", Time.get_ticks_usec() - t0 < 20 * 9000, "%d us" % ((Time.get_ticks_usec() - t0) / 20))
	print("        a moment of it: %d us" % ((Time.get_ticks_usec() - t0) / 20))


## through a shut leaf only the low half of a sound comes, and little of that
func _doors() -> void:
	if host.get("doors") == null:
		return
	for d: Dictionary in (host.get("doors") as Node).get("list"):
		if d["a"] != "waiting.cabinet" and d["b"] != "waiting.cabinet":
			continue
		var from: Vector3 = d["mid"]
		var node: Dictionary = au.get("_node")
		var other := str(d["a"] if d["b"] == "waiting.cabinet" else d["b"])
		if int(node[other]) == 0:
			continue
		var mid := Vector3.INF
		for r: Dictionary in host.get("rooms"):
			if r["id"] == "waiting.cabinet":
				var c := Vector2.ZERO
				for p: Vector2 in r["poly"]:
					c += p / float((r["poly"] as PackedVector2Array).size())
				mid = Vector3(c.x, float(r["y"]), c.y)
		_stand("", mid)
		var was: float = d["e"]
		var l := []
		for e: float in [0.0, 1.0]:
			d["e"] = e
			au.call("_moment")
			var p := from + (from - (mid + Vector3(0, 1.1, 0))).normalized() * 1.5
			l.append(au.call("heard", p, int(node[other]), 70.0))
		d["e"] = was
		ok("the door %s-%s keeps %.0f dB in" % [d["a"], d["b"], float(l[1][0]) - float(l[0][0])], float(l[1][0]) - float(l[0][0]) > 9.0 and l[0][2] and not l[1][2], l)
		ok("and what comes from there comes out of it", (l[0][1] as Vector3).distance_to(from) < 1.0, l)
		return


func _floors() -> void:
	for q: Array in [["wheel", Vector3(0, 0, 15), "soft"], ["harem", Vector3(15.0, 0, 6.0), "wood"], ["decree", Vector3(12.0, 0, 0), "stone"], ["feast", Vector3(0, 0, 12), "stone"], ["court", Vector3(0, 0, -34), "stone"]]:
		var p: Vector3 = ((host.get("frames") as Dictionary)[q[0]] as Transform3D) * (q[1] as Vector3)
		var r: Dictionary = au.call("room_at", p + Vector3(0, 0.5, 0))
		var got: String = au.call("floor_of", p, q[0], str(r.get("id", "")))
		ok("in %s one treads on %s" % [r.get("id", "?"), got], got == q[2] or q[0] == "feast" and got == "soft", q)


# ------------------------------------------------------------------ the hours
func _hours() -> void:
	var out: Array = []
	for q: Array in A.get_script_constant_map()["HOURS"]:
		var p: Vector3 = ((host.get("frames") as Dictionary)[q[2]] as Transform3D) * (q[3] as Vector3)
		var r: Dictionary = au.call("room_at", p)
		if r.is_empty() and q[2] != "gate" or not r.is_empty() and r["zone"] != q[2]:
			out.append([q[0], q[2], r.get("id", "nowhere")])
	ok("what is struck hangs in its own room", out.is_empty(), out)
	_stand("talar", Vector3(0, 0, 0))
	au.set("_later", [])
	host.set("sim_hour", 11.98)
	au.call("_clock")
	host.set("sim_hour", 12.01)
	au.call("_clock")
	var l: Array = (au.get("_later") as Array).map(func(q: Array) -> String: return q[1])
	ok("at noon the gong is struck", "gong" in l, l)
	host.set("sim_hour", 12.99)
	au.call("_clock")
	au.set("_later", [])
	host.set("sim_hour", 13.02)
	au.call("_clock")
	l = (au.get("_later") as Array).map(func(q: Array) -> String: return q[1])
	ok("at one the drum of the company", "drum_low" in l, l)


# ------------------------------------------------------------------ people
func _people(hour: float, z: String, p: Vector3, day: int) -> void:
	if host.get("sim") == null:
		return
	host.set("sim_day", float(day))
	host.set("sim_hour", hour)
	_stand(z, p)
	host.call("_sim_to", float(day), hour)
	for i in 12:
		host.call("_tick_sim", 0.3)
		(host.get("sim") as Object).call("_pose_pass", true)
		au.call("_moment")
	var who := []
	for c: Dictionary in (host.get("sim") as Object).get("_near"):
		who.append("%s %s %s" % [c["line"], c["place"], ((host.get("sim") as Object).call("figure", c) as Dictionary)["how"]])
	ok("at five the monks sing", _voices().any(func(w: Array) -> bool: return w[0] == "chant"), [_voices(), au.get("_choir"), who])
