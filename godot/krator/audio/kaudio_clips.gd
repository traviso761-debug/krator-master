# KAudioClips: one place that turns a clip id from a cue, soundscape or music record into a stream. The clips are not in
# the repo (core/audio/README.md, "The rule"): they live in the owner's audio folder until a record the game plays names
# them, so most ids resolve to nothing on most machines. Then:
#   - a family noise can stand for (KAudioSynth: wind, rain, fire, thunder, a footstep) gets a synthesised stand-in;
#   - anything else is silent.
# Every missing id is printed once and kept in `missing`, so the owner can see what to bring in. No file name is made
# up: a clip is looked for only as <folder>/<id>.<ext> and <folder>/library/<id>.<ext>, the id as the record gives it.
#   var clips := KAudioClips.new()            folders: res://audio, res://data/sfx/combat, then the audio folder
#   clips.resolve(id, hint := "", loop := false, variant := 0, may_stand_in := true) -> {stream, stand_in, family, missing}
#   clips.missing_clips() -> [{clip, family, stand_in, uses}]      sorted by id
#   KAudioClips.family_of(id, hint) -> "wind" | "rain" | "fire" | "thunder" | "step.<surface>" | ""
# The audio folder: the KRATOR_AUDIO environment variable, else `folder` in user://krator_audio.cfg ([audio]), else a
# krator-audio folder beside the repo (looked for up the project's parents).
extends RefCounted

const KAudioSynth := preload("res://krator/audio/kaudio_synth.gd")
const EXTS := ["ogg", "mp3", "wav"]
const RES_DIRS := ["res://audio", "res://data/sfx/combat", "res://data/sfx/arena"]
const USER_CFG := "user://krator_audio.cfg"
## words in a clip id or its track's name that say what it is a recording of
const FAMILY_WORDS := [["thunder", "thunder"], ["rain", "rain"], ["downpour", "rain"], ["wind", "wind"], ["brazier", "fire"],
	["campfire", "fire"], ["fireplace", "fire"], ["crackle", "fire"], ["crackling", "fire"], ["bonfire", "fire"]]

var dirs: Array = []                 # folders searched, in order
var stand_ins := true                # false: a missing clip is always silent
var quiet := false                   # true: no print (the list is still kept)
var missing := {}                    # clip id -> {clip, family, stand_in, uses}
var _cache := {}                     # "id|loop" -> AudioStream or null


func _init(p_dirs: Variant = null) -> void:
	dirs = (p_dirs as Array).duplicate() if p_dirs is Array else default_dirs()


static func external_dir() -> String:
	var env := OS.get_environment("KRATOR_AUDIO")
	if env != "" and DirAccess.dir_exists_absolute(env):
		return env
	var cf := ConfigFile.new()
	if cf.load(USER_CFG) == OK:
		var f := String(cf.get_value("audio", "folder", ""))
		if f != "" and DirAccess.dir_exists_absolute(f):
			return f
	var d := ProjectSettings.globalize_path("res://").simplify_path().trim_suffix("/")
	for i in 7:
		var up := d.get_base_dir()
		if up == d or up == "":
			break
		d = up
		var cand := d.path_join("krator-audio")
		if DirAccess.dir_exists_absolute(cand):
			return cand
	return ""


static func default_dirs() -> Array:
	var out: Array = RES_DIRS.duplicate()
	var ext := external_dir()
	if ext != "":
		out.append(ext)
	return out


static func family_of(clip: String, hint: String = "") -> String:
	var low := (clip + " " + hint).to_lower()
	if low.contains("footstep") or low.contains(" step."):
		for s: String in ["stone", "wood", "sand", "snow"]:
			if low.contains(s):
				return "step." + s
		return "step.dirt"
	# whole words only: "rainforest" is not rain, "window" is not wind
	var words := {}
	var cur := ""
	for i in low.length() + 1:
		var ch := low[i] if i < low.length() else " "
		if (ch >= "a" and ch <= "z"):
			cur += ch
		elif cur != "":
			words[cur] = true
			cur = ""
	for w: Array in FAMILY_WORDS:
		if words.has(w[0]) or words.has(w[0] + "s"):
			return w[1]
	return ""


func _find(clip: String) -> String:
	for d: String in dirs:
		for sub: String in ["", "library/"]:
			for e: String in EXTS:
				var p := "%s/%s%s.%s" % [d.trim_suffix("/"), sub, clip, e]
				if p.begins_with("res://"):
					if ResourceLoader.exists(p) or FileAccess.file_exists(p):
						return p
				elif FileAccess.file_exists(p):
					return p
	return ""


static func _load(path: String, loop: bool) -> AudioStream:
	var st: AudioStream = null
	if path.begins_with("res://") and ResourceLoader.exists(path):
		st = ResourceLoader.load(path) as AudioStream
		if st != null and loop:
			st = st.duplicate() as AudioStream
	if st == null:
		match path.get_extension().to_lower():
			"mp3":
				var bytes := FileAccess.get_file_as_bytes(path)
				if bytes.size() > 256:
					var m := AudioStreamMP3.new()
					m.data = bytes
					st = m
			"ogg":
				st = AudioStreamOggVorbis.load_from_file(path)
			"wav":
				st = AudioStreamWAV.load_from_file(path)
	if st == null:
		return null
	if loop:
		if st is AudioStreamWAV:
			var w := st as AudioStreamWAV
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			var bytes_per := (2 if w.format == AudioStreamWAV.FORMAT_16_BITS else 1) * (2 if w.stereo else 1)
			w.loop_end = w.data.size() / bytes_per
		elif "loop" in st:
			st.set("loop", true)
	return st


## a clip as a stream. `hint` is what the record says of it (a track's id and name, a cue id): it helps name the family.
## `variant` picks among the stand-ins of one family (a footstep's takes)
func resolve(clip: String, hint: String = "", loop: bool = false, variant: int = 0, may_stand_in: bool = true) -> Dictionary:
	if clip == "":
		return {"stream": null, "stand_in": false, "family": "", "missing": false}
	var key := "%s|%d" % [clip, 1 if loop else 0]
	if not _cache.has(key):
		var p := _find(clip)
		_cache[key] = _load(p, loop) if p != "" else null
	var st: AudioStream = _cache[key]
	if st != null:
		return {"stream": st, "stand_in": false, "family": "", "missing": false}
	var fam := family_of(clip, hint)
	var made: AudioStream = KAudioSynth.stream(fam, variant) if stand_ins and may_stand_in and fam != "" else null
	if not missing.has(clip):
		missing[clip] = {"clip": clip, "family": fam, "stand_in": made != null, "uses": 0}
		if not quiet:
			print("KAudio: clip '%s' is not here (%s)" % [clip, ("stand-in: " + fam) if made != null else "silent"])
	missing[clip]["uses"] = int(missing[clip]["uses"]) + 1
	return {"stream": made, "stand_in": made != null, "family": fam, "missing": true}


func missing_clips() -> Array:
	var keys := missing.keys()
	keys.sort()
	var out := []
	for k: String in keys:
		out.append(missing[k])
	return out


## the families with nothing to play on this machine: missing and with no stand-in
func silent_clips() -> Array:
	return missing_clips().filter(func(m: Dictionary) -> bool: return not bool(m["stand_in"]))
