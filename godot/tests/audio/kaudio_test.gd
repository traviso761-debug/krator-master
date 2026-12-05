# The Godot side of core/audio's parity test (PLAN.md step A7): kcue.gd, ksoundscape.gd and kmusic.gd, on the records the game
# reads, must give every pick, gain, call and command in golden-audio.json (written by core/audio/export-godot.js from the
# JS directors). Each part has a negative: a changed seed must NOT match, so the comparison is known to bite. Silent and fast:
# no AudioServer, no scene. From the Godot project (sync_core.py copies the files to res://tests/audio/):
#   godot --headless --path godot --script res://tests/audio/kaudio_test.gd     exits 0 when every vector matches
extends SceneTree

const KCue := preload("kcue.gd")
const KSoundscape := preload("ksoundscape.gd")
const KMusic := preload("kmusic.gd")
const EPS := 1e-9

var bad := 0
var checks := 0


func _load(p: String) -> Variant:
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return null
	return JSON.parse_string(f.get_as_text())


## deep equality with a tolerance on numbers (JSON's ints arrive as floats)
func _same(a: Variant, b: Variant) -> bool:
	var na := typeof(a) == TYPE_INT or typeof(a) == TYPE_FLOAT
	var nb := typeof(b) == TYPE_INT or typeof(b) == TYPE_FLOAT
	if na and nb:
		return absf(float(a) - float(b)) <= EPS * maxf(1.0, absf(float(b)))
	if a is Array and b is Array:
		if (a as Array).size() != (b as Array).size():
			return false
		for i in (a as Array).size():
			if not _same(a[i], b[i]):
				return false
		return true
	if a is Dictionary and b is Dictionary:
		if (a as Dictionary).size() != (b as Dictionary).size():
			return false
		for k: Variant in a:
			if not (b as Dictionary).has(k) or not _same(a[k], b[k]):
				return false
		return true
	if (a is String or a is StringName) and (b is String or b is StringName):
		return String(a) == String(b)
	return typeof(a) == typeof(b) and a == b


func _ok(name: String, pass_: bool, neg_passed: bool = false) -> void:
	checks += 1
	if not pass_ or neg_passed:
		bad += 1
		print("FAIL  " + name + (" (its negative passed)" if neg_passed else ""))


func _cue_runs(c: Dictionary, sd: int) -> Dictionary:
	var runs := {"steady": [], "burst": [], "held": []}
	var st := KCue.state()
	for i in 24:
		var f := KCue.fire(c, st, i * 0.5, sd)
		runs["steady"].append([f["variant"], f["pitch"], f["gain"]] if not f.is_empty() else null)
		if not f.is_empty():
			KCue.done(st)
	st = KCue.state()
	for i in 16:
		var f := KCue.fire(c, st, i * 0.02, sd)
		runs["burst"].append([f["variant"], f["pitch"], f["gain"]] if not f.is_empty() else null)
		if not f.is_empty():
			KCue.done(st)
	st = KCue.state()
	for i in 12:
		var f := KCue.fire(c, st, float(i), sd)
		runs["held"].append(f["variant"] if not f.is_empty() else null)
	return runs


func _cmd_key(c: Dictionary) -> String:
	var stems := []
	for s: Dictionary in c.get("stems", c.get("addStems", [])):
		stems.append(str(s.get("id", s.get("role"))) + ":" + str(s.get("clip", "")))
	var rem := []
	for r: Variant in c.get("removeStems", []):
		rem.append(str(r))
	var named := ""
	for k: String in ["pieceId", "beatId", "snapshot", "bus"]:
		if c.get(k) != null and str(c[k]) != "":
			named = str(c[k])
			break
	var fade: Variant = c["fadeTime"] if c.get("fadeTime") != null else (c["fadeOut"] if c.get("fadeOut") != null else "")
	return "|".join([c["type"], named, _num(c.get("targetGain", "")), _num(fade), ",".join(stems), ",".join(rem),
		str(c["tailClip"]) if c.get("tailClip") else "", _num(c.get("intensity", ""))])


## a number as JS's String() writes it, for the command keys
func _num(v: Variant) -> String:
	if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
		var x := float(v)
		if x == floorf(x):
			return str(int(x))
		return String.num(x, 15).rstrip("0") if String.num(x, 15).contains(".") else str(x)
	return str(v)


func _day(d: Dictionary, pieces: Array, beats: Array, sd: int) -> Array:
	var r := KMusic.simulate_day(sd, pieces, beats, d["scenario"], d["config"])
	var out := []
	for e: Dictionary in r["timeline"]:
		var keys := []
		for c: Dictionary in e["commands"]:
			keys.append(_cmd_key(c))
		out.append([e["t"], e["hour"], e["activeAmbient"], e["activeCombat"], e["busDuck"], keys])
	return [out, r["stats"]]


func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var dir: String = get_script().resource_path.get_base_dir()
	var golden: Dictionary = _load(dir + "/golden-audio.json")
	var cue_src: Variant = _load("res://data/sfx/combat/combat-cues.json")
	if cue_src == null:
		cue_src = _load(dir + "/combat-cues.json")
	var scapes: Dictionary = _load(dir + "/soundscapes.json")
	var music: Dictionary = _load(dir + "/music.json")
	if golden == null or cue_src == null or scapes == null or music == null:
		print("FAIL  a data file is missing (golden-audio.json, combat-cues.json, soundscapes.json, music.json)")
		quit(1)
		return

	# ---- KCUE: every combat cue the game plays, three seeds, three runs each
	var cues_bad := 0
	for c: Dictionary in golden["cues"]:
		var cue := KCue.clean(cue_src.get(c["key"]))
		if not _same(_cue_runs(cue, int(c["seed"])), c["runs"]):
			cues_bad += 1
			if cues_bad <= 3:
				print("  cue %s seed %d differs" % [c["key"], int(c["seed"])])
	var c0: Dictionary = golden["cues"][0]
	_ok("KCue: %d cue runs give the JS picks, pitches and gains" % golden["cues"].size(), cues_bad == 0,
		_same(_cue_runs(KCue.clean(cue_src[c0["key"]]), int(c0["seed"]) + 1), c0["runs"]))
	var rec_bad := 0
	for r: Dictionary in golden["cueRecords"]:
		var cl := KCue.clean(r["rec"])
		var fo := []
		for d: float in [0.5, 2, 5, 10, 25, 39, 60]:
			fo.append(KCue.falloff(cl, d))
		if not (_same(cl, r["clean"]) and _same(KCue.validate(cl, {"a": {"id": "a", "duration": 2}, "b": {"id": "b", "duration": 3}}), r["problems"]) and _same(fo, r["falloff"])):
			rec_bad += 1
			print("  cue record %s: clean %s / validate %s / falloff %s" % [JSON.stringify(r["rec"]), _same(cl, r["clean"]), KCue.validate(cl, {}), _same(fo, r["falloff"])])
	var r1: Dictionary = golden["cueRecords"][1]
	_ok("KCue: untrusted records clean, validate and fall off as the JS", rec_bad == 0,
		_same(KCue.clean(golden["cueRecords"][0]["rec"]), r1["clean"]))

	# ---- KSOUNDSCAPE: Erehwon's lake and bazaar, blended by place, hour and weather; every event track's calls
	var map := {}
	for s: Dictionary in scapes["soundscapes"]:
		var cs := KSoundscape.clean(s)
		map[cs["biome"]] = cs
	_ok("KSoundscape: clean() gives the JS records", _same(map.values(), golden["soundscapes"]["clean"]))
	var bl_bad := 0
	var sg: Dictionary = golden["soundscapes"]
	for b: Dictionary in sg["blends"]:
		var got := KSoundscape.blend(map, sg["weights"][int(b["w"])], b["hour"], sg["atmos"][int(b["a"])])
		var tr := []
		for t: Dictionary in got["tracks"]:
			tr.append([t["biome"], t["track"]["id"], t["effectiveGain"], t["effectiveChance"]])
		if not (_same(got["activeBiomes"], b["active"]) and _same(tr, b["tracks"])):
			bl_bad += 1
			if bl_bad <= 3:
				print("  blend w%d a%d h%s differs" % [int(b["w"]), int(b["a"]), b["hour"]])
	var b0: Dictionary = sg["blends"][5]
	var b0_got := KSoundscape.blend(map, sg["weights"][int(b0["w"])], float(b0["hour"]) + 6.0, sg["atmos"][int(b0["a"])])
	var b0_tr := []
	for t: Dictionary in b0_got["tracks"]:
		b0_tr.append([t["biome"], t["track"]["id"], t["effectiveGain"], t["effectiveChance"]])
	_ok("KSoundscape: %d blends match" % sg["blends"].size(), bl_bad == 0, _same(b0_tr, b0["tracks"]))
	var call_bad := 0
	for c: Dictionary in sg["calls"]:
		var tr2: Dictionary = {}
		for t: Dictionary in map.values().filter(func(x: Dictionary) -> bool: return x["id"] == c["soundscape"])[0]["tracks"]:
			if t["id"] == c["track"]:
				tr2 = t
		var last := -1.0
		var seq := []
		for i in 12:
			var nc := KSoundscape.next_call(tr2, last, int(c["seed"]), i)
			seq.append([nc["time"], nc["skip"], nc["pitch"], nc["vol"], nc["pan"]])
			last = nc["time"]
		if not _same(seq, c["seq"]):
			call_bad += 1
			if call_bad <= 3:
				print("  calls %s/%s seed %d differ" % [c["soundscape"], c["track"], int(c["seed"])])
	var cc: Dictionary = sg["calls"][0]
	var neg_seq := []
	var tr0: Dictionary = (map.values()[0] as Dictionary)["tracks"].filter(func(x: Dictionary) -> bool: return x["id"] == cc["track"])[0]
	var lt := -1.0
	for i in 12:
		var nc := KSoundscape.next_call(tr0, lt, int(cc["seed"]), i + 1)
		neg_seq.append([nc["time"], nc["skip"], nc["pitch"], nc["vol"], nc["pan"]])
		lt = nc["time"]
	_ok("KSoundscape: %d seeded call sequences match" % sg["calls"].size(), call_bad == 0, _same(neg_seq, cc["seq"]))

	# ---- KMUSIC: seeded days (quiet, regions + rain + fights, indoors) on music.json
	var pieces := []
	for p: Variant in music["pieces"]:
		pieces.append(KMusic.clean_piece(p))
	var beats := []
	for b: Variant in music["combatBeats"]:
		beats.append(KMusic.clean_combat_beat(b))
	var st_ok := true
	for s: Array in golden["music"]["states"]:
		var cs := KMusic.create_state(int(s[0]), s[1])
		st_ok = st_ok and _same([cs["seed"], cs["silenceTimer"]], [s[2], s[3]])
	_ok("KMusic: create_state seeds and first silences match", st_ok)
	var day_bad := 0
	for d: Dictionary in golden["music"]["days"]:
		var got := _day(d, pieces, beats, int(d["seed"]))
		if not (_same(got[0], d["timeline"]) and _same(got[1], d["stats"])):
			day_bad += 1
			var tl: Array = got[0]
			for i in mini(tl.size(), (d["timeline"] as Array).size()):
				if not _same(tl[i], d["timeline"][i]):
					print("  day '%s' seed %d first differs at %d: %s vs %s" % [d["name"], int(d["seed"]), i, JSON.stringify(tl[i]), JSON.stringify(d["timeline"][i])])
					break
	var d0: Dictionary = golden["music"]["days"][2]
	_ok("KMusic: %d seeded days give the JS commands" % golden["music"]["days"].size(), day_bad == 0,
		_same(_day(d0, pieces, beats, int(d0["seed"]) + 1)[0], d0["timeline"]))

	print(("all %d checks passed" % checks if bad == 0 else "%d of %d FAILED" % [bad, checks]) + " (%d ms)" % (Time.get_ticks_msec() - t0))
	quit(1 if bad else 0)
