extends SceneTree
## WHAT ONE HEARS THERE, WRITTEN DOWN (2026-12-27): the citadel is built without being drawn, one stands somewhere at some hour, and what the loudspeakers would get goes into a .wav.
##   python3 tools/harness.py lock --lane auto --stall 150 -- godot --headless --path godot -s res://citadel/tools/listen.gd -- <folder> --sound --no-gi [--zones=a,b] <name>=<zone>:<x,y,z>[:<hour>[:<day>[:<seconds>[:<x,y,z>]]]] …
## The place is in the zone's own metres (`walls`: the plan's), at the feet. With a second place one walks there while it is written. Beside each .wav goes a line on what was meant to
## be heard: the room and its echo, the beds, the voices, and every cue with its loudness at the ear. `make_sound.py --see` draws a .wav.
var host: Node3D = null
var au: Node3D = null
var jobs: Array = []
var out := ""
var at := -1
var t := 0.0
var rec: AudioEffectRecord = null
var a := Vector3.ZERO
var b := Vector3.ZERO
var secs := 12.0
var lead := 0.0


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--"):
			continue
		if q.contains("="):
			jobs.append([q.get_slice("=", 0), q.get_slice("=", 1).split(":")])
		else:
			out = q
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _v(s: String) -> Vector3:
	var p := s.split_floats(",")
	return Vector3(p[0], p[1], p[2])


func _process(dt: float) -> bool:
	t += dt
	if at < 0:
		au = host.get("audio")
		if au == null or not bool(au.get("on")):
			print("listen: there is no sound (is it asked for with --sound?)")
			quit(1)
			return true
		if int((au.get("stats") as Dictionary)["ms"]) == 0 and t < 60.0:
			return false
		print("listen: %s sounds read in %s ms; %s sources" % [au.get("stats")["made"], au.get("stats")["ms"], au.get("stats")["sources"]])
		rec = AudioEffectRecord.new()
		AudioServer.add_bus_effect(0, rec)
		at = 0
		_go()
		return false
	if at >= jobs.size():
		quit()
		return true
	var k := clampf((t - lead) / secs, 0.0, 1.0)
	_stand(a.lerp(b, k))
	if t > lead and not rec.is_recording_active() and t < lead + secs:
		rec.set_recording_active(true)
		(au.get("told") as Dictionary)["log"] = []
	if t > lead + secs:
		rec.set_recording_active(false)
		_write()
		at += 1
		if at < jobs.size():
			_go()
	return false


func _go() -> void:
	var q: PackedStringArray = jobs[at][1]
	var fr: Transform3D = (host.get("frames") as Dictionary).get(q[0], Transform3D.IDENTITY)
	a = fr * _v(q[1])
	host.set("sim_hour", float(q[2]) if q.size() > 2 and q[2] != "" else 11.0)
	host.set("sim_day", float(q[3]) if q.size() > 3 and q[3] != "" else 1.0)
	secs = float(q[4]) if q.size() > 4 and q[4] != "" else 12.0
	b = fr * _v(q[5]) if q.size() > 5 else a
	host.call("_tick_day", 0.0, true)
	host.call("_sim_to", host.get("sim_day"), host.get("sim_hour"))
	host.set("walk_mode", true)
	_stand(a)
	t = 0.0
	lead = 3.0      # (what was heard at the last place dies away first)


func _stand(p: Vector3) -> void:
	var w: Node3D = host.get("walker")
	w.global_position = host.call("there", p + Vector3(0, float(host.get("lift")) if host.get("lift") != null else 0.0, 0))
	if w is CharacterBody3D:
		(w as CharacterBody3D).velocity = Vector3.ZERO
	(host.get("cam") as Camera3D).global_position = host.call("there", p + Vector3(0, 1.62, 0))


func _write() -> void:
	var w := rec.get_recording()
	var told: Dictionary = au.get("told")
	var path := "%s/%s.wav" % [out, jobs[at][0]]
	if w == null or w.save_to_wav(path) != OK:
		print("listen: %s cannot be written" % path)
	print("\n== %s  %s" % [jobs[at][0], ":".join(jobs[at][1])])
	print("   room %s   foot %s   song %s" % [told.get("room"), told.get("foot", "-"), told.get("song", "-")])
	var beds: Dictionary = told.get("beds", {})
	var l: Array = []
	for n: String in beds:
		if float(beds[n]) > 14.0:
			l.append("%s %.0f" % [n, beds[n]])
	print("   beds %s" % "  ".join(PackedStringArray(l)))
	print("   voices %s" % str(told.get("voices", [])))
	print("   cues %s" % str((told.get("log", []) as Array).map(func(q: Array) -> String: return "%s %.0f%s" % [q[1], q[2], " (wall)" if q[3] else ""])))
