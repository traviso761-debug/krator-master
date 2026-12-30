extends SceneTree
## THE BLACK NINTH'S SOUNDS, listened to by a machine (black_ninth/bn_audio.gd): every cue a zone asks for has a sound; every room has its beds and every bed
## is made; and each sound is one (not silent, not clipped, no hum of direct current, a loop that joins). Headless, well under a minute.
##   godot --headless --path godot --script res://tests/black_ninth_sound_test.gd [-- --out=<folder>]      (--out: writes them as .wav, to be looked at or heard)

const DIR := "res://black_ninth/"
var good := 0
var bad := 0


func _init() -> void:
	var out := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	var A: GDScript = load(DIR + "bn_audio.gd")
	var Plan: GDScript = load(DIR + "bn_plan.gd")
	var rooms: Dictionary = A.get("ROOMS_9")
	var beds: Array = A.get("BEDS_9")
	var cues: Array = A.get("CUES_9")
	# what the zones ask for
	var asked := {}
	var rx := RegEx.create_from_string("\"sound\",\\s*\"([a-z0-9_.]+)\"|\"deep\\.[a-z]+\" if [a-z]+ else \"(deep\\.[a-z]+)\"")
	var srcs: Array = [["res://black_ninth.gd", "house"]]
	for f: String in DirAccess.get_files_at(DIR):
		if f.ends_with(".gd"):
			srcs.append([DIR + f, f])
	for q: Array in srcs:
		var s := FileAccess.get_file_as_string(q[0])
		for m: RegExMatch in rx.search_all(s):
			for i in [1, 2]:
				if m.get_string(i) != "":
					asked[m.get_string(i)] = q[1]
	var none: Array = []
	for n: String in asked:
		if not n in cues:
			none.append("%s (%s)" % [n, asked[n]])
	_say(none.is_empty() and asked.size() > 20, "every one of the %d sounds that the zones ask for is made%s" % [asked.size(), "" if none.is_empty() else ": not " + ", ".join(PackedStringArray(none))])
	_say("nothing.like.it" not in cues, "(a name nobody has made is found out)")
	none = []
	var unused := beds.duplicate()
	for z: String in (Plan.get("ZONES") as Dictionary):
		if not rooms.has(z):
			none.append(z)
			continue
		for b: String in (rooms[z][1] as Dictionary):
			if not b in beds:
				none.append("%s: %s" % [z, b])
			unused.erase(b)
	_say(none.is_empty() and unused.is_empty(), "every zone is a room with beds that are made, and no bed lies in no room%s" % ("" if none.is_empty() and unused.is_empty() else ": " + str(none + unused)))
	# the sounds themselves
	var t0 := Time.get_ticks_msec()
	var faults: Array = []
	var slow: Array = []
	var done := {}
	for n: String in cues + beds:
		if done.has(n):
			faults.append(n + ": twice in the lists")
			continue
		done[n] = true
		var t := Time.get_ticks_msec()
		var w: AudioStreamWAV = A.call("make_9", n)
		t = Time.get_ticks_msec() - t
		slow.append([t, n])
		var f := _listen(n, w, n in beds)
		if f != "":
			faults.append(n + ": " + f)
		if out != "" and w != null:
			w.save_to_wav(out.path_join(n + ".wav"))
	slow.sort()
	slow.reverse()
	_say(faults.is_empty(), "%d sounds are sounds%s" % [done.size(), "" if faults.is_empty() else ": " + "; ".join(PackedStringArray(faults))])
	_say(_listen("a", A.call("_wav", PackedFloat32Array([0.0, 0.0, 0.0]), 22050), false) != "", "(silence is found out)")
	print("made in %.1f s; longest: %s" % [(Time.get_ticks_msec() - t0) / 1000.0, ", ".join(PackedStringArray(slow.slice(0, 5).map(func(q: Array) -> String: return "%s %d ms" % [q[1], q[0]])))])
	print("BLACK_NINTH_SOUND: %d passed, %d failed" % [good, bad])
	quit(1 if bad > 0 else 0)


func _say(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	if ok:
		good += 1
	else:
		bad += 1


## what is wrong with it ("": nothing)
func _listen(n: String, w: AudioStreamWAV, loop: bool) -> String:
	if w == null:
		return "nobody has made it"
	var b := w.data
	var c := b.size() / 2
	if c < 400:
		return "no longer than a click"
	var sum := 0.0
	var sq := 0.0
	var top := 0.0
	var step := maxi(1, c / 30000)
	var m := 0
	for i in range(0, c, step):
		var v := b.decode_s16(i * 2) / 32768.0
		sum += v
		sq += v * v
		top = maxf(top, absf(v))
		m += 1
	var rms := sqrt(sq / m)
	if rms < 0.004:
		return "next to nothing in it (%.4f)" % rms
	if absf(sum / m) > 0.05:
		return "it leans (%.3f)" % (sum / m)
	if rms > 0.60:
		return "a roar (%.2f)" % rms
	if loop:
		if w.loop_mode != AudioStreamWAV.LOOP_FORWARD:
			return "it does not come round"
		# the step at the joint, against the steps there are everywhere in it
		var j := absf(b.decode_s16(0) - b.decode_s16((c - 1) * 2)) / 32768.0
		var most := 0.0
		for i in range(1, mini(c, 60000)):
			most = maxf(most, absf(b.decode_s16(i * 2) - b.decode_s16(i * 2 - 2)) / 32768.0)
		if j > most * 1.05 + 0.02:
			return "a click where it joins (%.3f; %.3f elsewhere)" % [j, most]
	elif absf(b.decode_s16((c - 1) * 2)) > 32768.0 * 0.06:
		return "it is cut off at its end (%.2f)" % (absf(b.decode_s16((c - 1) * 2)) / 32768.0)
	return "" if n != "" else "it has no name"
