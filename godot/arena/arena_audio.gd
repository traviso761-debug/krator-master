extends Node
## THE THUNDERDOME'S CROWD, GONG AND PORTCULLIS SOUND DIRECTOR (arena/arena_audio.gd).
## Driven by res://data/sfx/arena/arena-cues.json and CC0 MP3 clips in res://data/sfx/arena/ (resolved with KCue so variant,
## pitch and gain selection match the core audio rules). Runs:
##   - a continuous stereo crowd murmur bed (`fs-580638-arena-bed.mp3`, `amb` bus) whose gain follows `house` (how full the
##     stands are) and `arousal` (how worked up the crowd is);
##   - crowd cheers & applause on fighter walk-on (`arena_crowd_enter`), stadium roars on knockdown (`arena_crowd_roar`),
##     sustained victory cheers & applause on bout end (`arena_crowd_victory`), and crowd gasps on guard-breaks or crippled
##     limbs (`arena_crowd_gasp`);
##   - the 32-inch bronze arena gong (`arena_gong`) when a bout starts, and 3D portcullis windlass / iron grate clangs
##     (`arena_portcullis_lift`, `arena_portcullis_drop`) at the East (+13.6, 2.2, 0) and West (-13.6, 2.2, 0) gates.

signal cue_played(cue_key: String, info: Dictionary)

const KCue := preload("res://tests/audio/kcue.gd")
const KAudioBuses := preload("res://krator/audio/kaudio_buses.gd")
const ARENA_SFX_DIR := "res://data/sfx/arena"
const ARENA_CUES_PATH := "res://data/sfx/arena/arena-cues.json"
const BED_FILE := "res://data/sfx/arena/fs-580638-arena-bed.mp3"
const POOL_SIZE := 6

var enabled: bool = true
var muted_fast: bool = false
var seed_value: int = 0x4152454E

var cues: Dictionary = {}
var kcues: Dictionary = {}
var streams: Dictionary = {}
var last_played_cue: String = ""
var last_played_info: Dictionary = {}
var cue_history: Array[String] = []

var _cue_states: Dictionary = {}
var _players: Array[AudioStreamPlayer3D] = []
var _bed: AudioStreamPlayer = null
var _bed_gain_db: float = -60.0
var _pool_cursor: int = 0
var _clock: float = 0.0
var _prev_bars := {"E": 0.0, "W": 0.0}
var _gate_moving := {"E": 0, "W": 0}   # 0 idle, 1 lifting, -1 dropping


func _ready() -> void:
	_ensure_players()
	load_cues()


func _ensure_players() -> void:
	if _players.is_empty():
		KAudioBuses.ensure()
	while _players.size() < POOL_SIZE:
		var p := AudioStreamPlayer3D.new()
		p.name = "ArenaVoice_%d" % _players.size()
		p.max_polyphony = 1
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		_players.append(p)
	if _bed == null:
		_bed = AudioStreamPlayer.new()
		_bed.name = "ArenaCrowdBed"
		_bed.bus = &"amb" if AudioServer.get_bus_index("amb") >= 0 else &"Master"
		_bed.volume_db = -60.0
		var st := _load_mp3(BED_FILE, true)
		if st != null:
			_bed.stream = st
		add_child(_bed)


static func _load_mp3(res_path: String, loop: bool = false) -> AudioStreamMP3:
	for p: String in [res_path, ProjectSettings.globalize_path(res_path).simplify_path()]:
		if FileAccess.file_exists(p):
			var bytes := FileAccess.get_file_as_bytes(p)
			if bytes.size() > 256:
				var m := AudioStreamMP3.new()
				m.data = bytes
				m.loop = loop
				return m
	if ResourceLoader.exists(res_path):
		var ld := ResourceLoader.load(res_path)
		if ld is AudioStreamMP3:
			var dup := (ld as AudioStreamMP3).duplicate() as AudioStreamMP3
			dup.loop = loop
			return dup
	return null


func load_cues() -> bool:
	_ensure_players()
	cues.clear()
	kcues.clear()
	streams.clear()
	_cue_states.clear()
	if not FileAccess.file_exists(ARENA_CUES_PATH):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARENA_CUES_PATH))
	if not (parsed is Dictionary):
		return false
	var raw_dict: Dictionary = parsed
	for cue_key in raw_dict.keys():
		var raw_cue: Variant = raw_dict[cue_key]
		if not (raw_cue is Dictionary):
			continue
		var k := String(cue_key)
		var norm := KCombatAudio._normalize_cue(k, raw_cue as Dictionary)
		cues[k] = norm
		kcues[k] = KCue.clean(raw_cue)
		var st0 := KCue.state()
		st0["ends"] = []
		_cue_states[k] = st0
		for v: Dictionary in norm["variants"]:
			var sid := String(v["short_id"])
			if sid != "" and not streams.has(sid):
				var strm := _load_mp3("%s/%s.mp3" % [ARENA_SFX_DIR, sid], false)
				if strm != null:
					streams[sid] = strm
	return not cues.is_empty()


func step(dt: float, house_ratio: float, arousal: float, crowd_visible: bool, bars: Dictionary) -> void:
	if dt > 0.0:
		_clock += dt
	_step_bed(dt, house_ratio, arousal, crowd_visible)
	_step_gates(bars)


func _step_bed(dt: float, house_ratio: float, arousal: float, crowd_visible: bool) -> void:
	if _bed == null or _bed.stream == null:
		return
	var active := enabled and not muted_fast and crowd_visible and house_ratio > 0.03
	var target_db := -60.0
	if active:
		# Base murmur from -22 dB (sparse stands) up to -11.5 dB (full house) + up to +5.5 dB surge with crowd arousal
		var fill_db := lerpf(-22.0, -11.5, clampf(house_ratio, 0.0, 1.0))
		target_db = fill_db + clampf(arousal, 0.0, 1.0) * 5.5
		if not _bed.playing:
			_bed.volume_db = target_db
			_bed.play()
	_bed_gain_db = move_toward(_bed_gain_db, target_db, maxf(1.0, dt * 18.0))
	_bed.volume_db = _bed_gain_db
	if not active and _bed.playing and _bed_gain_db <= -58.0:
		_bed.stop()


func _step_gates(bars: Dictionary) -> void:
	for g: String in ["E", "W"]:
		var now_v := float(bars.get(g, 0.0))
		var was_v := float(_prev_bars.get(g, now_v))
		var delta := now_v - was_v
		var sg := 1.0 if g == "E" else -1.0
		var gate_pos := Vector3(sg * 13.6, 2.2, 0.0)
		if delta > 0.008 and int(_gate_moving[g]) != 1:
			_gate_moving[g] = 1
			play_cue("arena_portcullis_lift", gate_pos)
		elif delta < -0.008 and int(_gate_moving[g]) != -1:
			_gate_moving[g] = -1
			play_cue("arena_portcullis_drop", gate_pos)
		elif was_v > 0.02 and now_v <= 0.02:
			if int(_gate_moving[g]) != -2:
				play_cue("arena_portcullis_drop", gate_pos)
			_gate_moving[g] = -2
		elif absf(delta) <= 0.001 and (now_v <= 0.02 or now_v >= 0.98):
			_gate_moving[g] = 0
		_prev_bars[g] = now_v


func sync_bars_quiet(bars: Dictionary) -> void:
	for g: String in ["E", "W"]:
		_prev_bars[g] = float(bars.get(g, 0.0))
		_gate_moving[g] = 0


func on_enter(crowd_visible: bool = true) -> void:
	_clock += 0.25
	if crowd_visible:
		play_cue("arena_crowd_enter", Vector3(0.0, 5.5, 0.0))


func on_gong(crowd_visible: bool = true) -> void:
	_clock += 0.25
	play_cue("arena_gong", Vector3(-13.6, 2.8, 0.0))
	if crowd_visible:
		play_cue("arena_crowd_gasp", Vector3(0.0, 5.5, 0.0))


func on_fighter_down(crowd_visible: bool = true) -> void:
	_clock += 0.20
	if crowd_visible:
		play_cue("arena_crowd_roar", Vector3(0.0, 6.0, 0.0))


func on_bout_over(_winner: String, crowd_visible: bool = true) -> void:
	_clock += 0.25
	if crowd_visible:
		play_cue("arena_crowd_victory", Vector3(0.0, 6.0, 0.0))


func on_exchange_contact(_ex: Dictionary, report: Dictionary, crowd_visible: bool = true) -> void:
	if not crowd_visible:
		return
	var big := bool(report.get("knocked_down", false)) or bool(report.get("guard_broken", false)) \
		or String(report.get("outcome", "")) == "guard_break"
	var limb_v: Variant = report.get("limb_report")
	if limb_v is Dictionary and (bool((limb_v as Dictionary).get("crippled", false)) or bool((limb_v as Dictionary).get("severed", false))):
		big = true
	if big:
		_clock += 0.08
		play_cue("arena_crowd_gasp", Vector3(0.0, 5.5, 0.0))


func _acquire_player() -> AudioStreamPlayer3D:
	_ensure_players()
	for i in _players.size():
		var idx := (_pool_cursor + i) % _players.size()
		if not _players[idx].playing:
			_pool_cursor = (idx + 1) % _players.size()
			return _players[idx]
	var fb := _players[_pool_cursor % _players.size()]
	_pool_cursor = (_pool_cursor + 1) % _players.size()
	return fb


func play_cue(cue_key: String, world_pos: Vector3 = Vector3.ZERO) -> Dictionary:
	if cues.is_empty():
		load_cues()
	if not enabled or muted_fast or not cues.has(cue_key):
		return {}
	var cue: Dictionary = cues[cue_key]
	var variants: Array = cue["variants"]
	if variants.is_empty():
		return {}
	var st: Dictionary = _cue_states[cue_key]
	var ends: Array = st["ends"]
	for i in range(ends.size() - 1, -1, -1):
		if float(ends[i]) <= _clock:
			ends.remove_at(i)
			KCue.done(st)
	var f := KCue.fire(kcues[cue_key], st, _clock, seed_value)
	if f.is_empty():
		return {}
	var pick := int(f["variant"])
	var v: Dictionary = variants[pick]
	var semitones := float(f["pitch"])
	var pitch_scale := clampf(pow(2.0, semitones / 12.0), 0.25, 4.0)
	var gain := float(f["gain"])
	var vol_db := clampf(20.0 * log(maxf(gain, 0.0001)) / log(10.0), -36.0, 8.0)
	var short_id := String(v["short_id"])
	var stream: AudioStreamMP3 = streams.get(short_id, null)
	var dur := stream.get_length() if stream != null else 1.5
	ends.append(_clock + maxf(0.1, dur - float(v["start"])) / pitch_scale)
	if stream != null and is_inside_tree():
		var player := _acquire_player()
		var want_bus := String(cue["bus"])
		player.bus = StringName(want_bus) if AudioServer.get_bus_index(want_bus) >= 0 else &"Master"
		player.stream = stream
		player.pitch_scale = pitch_scale
		player.volume_db = vol_db
		player.unit_size = float(cue["distance_min"])
		player.max_distance = float(cue["distance_max"])
		player.global_position = world_pos
		player.play(float(v["start"]))
	var info := {
		"cue": cue_key,
		"short_id": short_id,
		"variant": pick,
		"pitch_scale": pitch_scale,
		"volume_db": vol_db,
		"has_stream": stream != null,
	}
	last_played_cue = cue_key
	last_played_info = info
	cue_history.append(cue_key)
	cue_played.emit(cue_key, info)
	return info
