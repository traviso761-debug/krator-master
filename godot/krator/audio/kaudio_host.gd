# KAudioHost: the playing host core/audio/PLAN.md step A7 owes. One Node a scene adds once; it turns the directors' plain
# data (res://tests/audio: ksoundscape.gd, kmusic.gd, the records soundscapes.json, music.json, events.json) into players
# on the buses KAudioBuses builds.
#   var host := preload("res://krator/audio/kaudio_host.gd").new(); add_child(host)
#   host.listener = camera                    (else the viewport's current Camera3D)
#   host.set_time(hour)  host.set_weather({rain 0..1, wind 0..3, fog 0..1})     (else read from the Atmos autoload)
#   host.set_place("zone.erehwon.lake")  or  host.set_place({"xanadu.erehwon.lake": 0.7, "erehwon-bazaar": 0.3})
#       a soundscape's id, its biome or a zone it listens to; weights blend (KSoundscape.blend). "" is the open country:
#       only the wind and rain beds play there (open_weather)
#   host.music_biomes = "hyperjungle" / {biome: weight};  host.region = "..."; host.combat_intensity = 0..2
#   host.footstep(pos, surface, weight)       surface: a ground or floor material key, or null to ask surface_lookup
#   host.track_feet(skeleton)                 foot plants read off a live skeleton, each one a footstep
#   host.set_room(kind)                       hall / vault / cave / street / "" ; KAudioRoomZone areas set it by themselves
#   host.play_at(clip, pos, opts) / play_flat(clip, opts) / add_emitter(parent, clip, opts) / set_fire(id, pos, cells)
#   host.bind_weather(node)                   a KratorWeatherVolumes (found by itself: the group "weather_volumes", or any
#                                             node with a `thunder` signal in the tree)
#   host.missing_clips()                      what the records name that is not on this machine
# What it does each tick:
#   soundscape  blend by place, hour and weather; a looped player per bed on `ambience`, faded to its gain (a change of
#               place is a crossfade); event tracks called on KSoundscape.next_call's seeded times; a soundscape's
#               `signals` fired as world.hour crosses them
#   music       KMusic.step every half second; its commands become layered players on `music` (plain players started on
#               one frame: AudioStreamSynchronized wants every stem present up front, and most stems are not on this
#               machine); duck_bus and set_snapshot move bus volumes
#   thunder     a one-shot per `thunder(dist, power)`, quieter and duller with distance
#   rooms       the listener's zone picks the reverb send; sources behind walls move to the low-passed bus
# Headless (the dummy driver) everything runs: players play into nothing. Clips come through KAudioClips: a missing one
# is logged once and replaced by a synthesised stand-in where noise can stand for it, else it is silent.
extends Node

const KAudioBuses := preload("res://krator/audio/kaudio_buses.gd")
const KAudioClips := preload("res://krator/audio/kaudio_clips.gd")
const KAudioSynth := preload("res://krator/audio/kaudio_synth.gd")
const KAudioFoot := preload("res://krator/audio/kaudio_foot.gd")
const KAudioRoomZone := preload("res://krator/audio/kaudio_room_zone.gd")
# the directors stay where godot/tools/sync_core.py writes them (they should move to res://krator/audio/ with that tool)
const KSoundscape := preload("res://tests/audio/ksoundscape.gd")
const KMusic := preload("res://tests/audio/kmusic.gd")
const KRand := preload("res://tests/audio/krand.gd")
const DATA_DIR := "res://tests/audio"

const OPEN_BIOME := "host-open"
const WEATHER_GROUP := &"weather_volumes"
const VOICES_3D := 16
const VOICES_FLAT := 6
const FOOT_CUE := "sfx.foot.step"
const THUNDER_CUE := "sfx.weather.thunder"
const INDOOR_ROOMS := ["hall", "vault", "cave"]
const DOPPLER_PHYSICS := 2                # DOPPLER_TRACKING_PHYSICS_STEP on AudioStreamPlayer3D and Camera3D (set by name)

signal soundscape_signal(soundscape: String, id: String, cue: String, strokes: int)
signal thunder_heard(dist: float, power: float, info: Dictionary)
signal footstep_played(info: Dictionary)
signal room_changed(kind: String)
signal music_command(cmd: Dictionary)

@export var enabled := true
@export var follow_atmos := true          # hour and weather from the Atmos autoload until set_time / set_weather feed them
@export var music_on := true
@export var open_weather := true          # wind and rain beds where no soundscape covers the place
@export var doppler := false              # fast movers: 3D voices and the listener camera track Doppler
@export var occlusion := true
@export var occlusion_mask := 1
@export var crossfade_s := 2.0
@export var foot_range := 35.0
@export var seed_value := 0x4B415544

var listener: Node3D = null
var hour := 12.0
var weather := {"rain": 0.0, "wind": 1.0, "fog": 0.0}
var music_biomes: Variant = null          # String or {biome: weight}; null: no ambient piece is picked
var region := ""
var combat_intensity := 0
var music_frequency := 1.0
var surface_lookup := Callable()          # (pos: Vector3) -> a material key or a surface class

var clips: RefCounted = null              # KAudioClips
var scapes := {}                          # biome -> cleaned soundscape
var scape_keys := {}                      # id / biome / zone -> biome
var scape_signals := {}                   # biome -> [{id, hour, cue, strokes}]
var cues := {}                            # events.json's cue table: id -> {clips, ...}
var pieces := []
var beats := []
var music_state := {}
var started := false

# for a look from outside (tests, a debug panel)
var voices_started := 0
var thunders_heard := 0
var last_thunder := {}
var last_footstep := {}
var last_voice := {}

var _weights := {}                        # biome -> weight, as fed
var _layers := {}                         # "biome/track" -> bed layer
var _callers := {}                        # "biome/track" -> event caller
var _music := {}                          # key -> music voice
var _bus := {}                            # bus -> {base, duck, duck_to, duck_rate, snap, snap_to, snap_rate}
var _v3: Array = []                       # [{p, until, stop_at, home}]
var _vf: Array = []
var _emitters := {}                       # id -> AudioStreamPlayer3D
var _occ := {}                            # instance id -> {p, home, blocked}
var _occ_cursor := 0
var _occ_acc := 0.0
var _trackers: Array = []
var _weathers := {}                       # instance id -> node
var _strokes: Array = []                  # [{at, cue}]
var _clock := 0.0
var _scape_acc := 1e9
var _music_acc := 0.0
var _zone_acc := 1e9
var _hour_fed := false
var _weather_fed := false
var _prev_hour := -1.0
var _room_by_zone := false
var _step_n := 0
var _step_last := -1
var _thunder_n := 0


func _ready() -> void:
	start()


func _exit_tree() -> void:
	if is_inside_tree() and get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)


## builds the buses, loads the records and the voice pools. _ready calls it; safe to call again
func start() -> void:
	if started:
		return
	started = true
	KAudioBuses.ensure()
	if clips == null:
		clips = KAudioClips.new()
	_load_records()
	music_state = KMusic.create_state(KRand.child(seed_value, "music"))
	for i in VOICES_3D:
		var p := AudioStreamPlayer3D.new()
		p.name = "Voice3D_%d" % i
		add_child(p)
		_v3.append({"p": p, "until": 0.0, "stop_at": INF, "home": KAudioBuses.SFX})
	for i in VOICES_FLAT:
		var q := AudioStreamPlayer.new()
		q.name = "VoiceFlat_%d" % i
		add_child(q)
		_vf.append({"p": q, "until": 0.0, "stop_at": INF})
	if is_inside_tree():
		for n: Node in get_tree().get_nodes_in_group(WEATHER_GROUP):
			bind_weather(n)
		_scan_for_weather(get_tree().root, 0)
		if not get_tree().node_added.is_connected(_on_node_added):
			get_tree().node_added.connect(_on_node_added)


static func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _load_records() -> void:
	var sc: Variant = _json(DATA_DIR + "/soundscapes.json")
	if sc is Dictionary and (sc as Dictionary).get("soundscapes") is Array:
		for s: Variant in sc["soundscapes"]:
			add_soundscape(s)
	var mu: Variant = _json(DATA_DIR + "/music.json")
	if mu is Dictionary:
		for p: Variant in (mu as Dictionary).get("pieces", []):
			pieces.append(KMusic.clean_piece(p))
		for b: Variant in (mu as Dictionary).get("combatBeats", []):
			beats.append(KMusic.clean_combat_beat(b))
	var ev: Variant = _json(DATA_DIR + "/events.json")
	if ev is Dictionary and (ev as Dictionary).get("cues") is Dictionary:
		cues = ev["cues"]
	# the open country: the wind and rain beds of a record that has them (no clip named here that a record does not name)
	if not scapes.has(OPEN_BIOME):
		var got := {}
		for s: Dictionary in scapes.values():
			for t: Dictionary in s["tracks"]:
				if t["mode"] == "bed" and ["air", "rain"].has(t["id"]) and not got.has(t["id"]):
					got[t["id"]] = t
		if not got.is_empty():
			scapes[OPEN_BIOME] = {"id": "host.open", "name": "Open country: wind and rain", "biome": OPEN_BIOME, "space": 3.0, "tracks": got.values()}


## a soundscape record (as soundscapes.json holds them): a town or a biome adds its own
func add_soundscape(rec: Variant) -> String:
	var cs := KSoundscape.clean(rec)
	var biome := String(cs["biome"])
	if biome == "":
		biome = String(cs["id"])
		cs["biome"] = biome
	if biome == "":
		return ""
	scapes[biome] = cs
	scape_keys[biome] = biome
	scape_keys[String(cs["id"])] = biome
	if rec is Dictionary:
		for l: Variant in (rec as Dictionary).get("listens", []):
			if String(l).begins_with("zone."):
				scape_keys[String(l)] = biome
		var sig: Variant = (rec as Dictionary).get("signals")
		if sig is Array:
			scape_signals[biome] = (sig as Array).duplicate(true)
	return biome


# ---- what the scene feeds ----------------------------------------------------------------------------------------

func set_time(h: float) -> void:
	_hour_fed = true
	hour = fposmod(h, 24.0)


func set_weather(w: Dictionary) -> void:
	_weather_fed = true
	weather = {"rain": clampf(float(w.get("rain", 0.0)), 0.0, 1.0), "wind": clampf(float(w.get("wind", 1.0)), 0.0, 3.0),
		"fog": clampf(float(w.get("fog", 0.0)), 0.0, 1.0)}


## where the listener is: a key (a soundscape id, its biome, a zone it listens to) or {key: weight}. Unknown keys count
## for nothing; "" or {} is the open country
func set_place(place: Variant) -> void:
	_weights = {}
	if place is Dictionary:
		for k: Variant in place:
			var b := String(scape_keys.get(String(k), ""))
			if b != "" and float(place[k]) > 0.0:
				_weights[b] = float(_weights.get(b, 0.0)) + float(place[k])
	elif place != null and String(place) != "":
		var b := String(scape_keys.get(String(place), ""))
		if b != "":
			_weights[b] = 1.0
	_scape_acc = 1e9


func place_weights() -> Dictionary:
	if _weights.is_empty() and open_weather and scapes.has(OPEN_BIOME):
		return {OPEN_BIOME: 1.0}
	return _weights


func _listener_xf() -> Transform3D:
	var l := listener
	if (l == null or not is_instance_valid(l)) and is_inside_tree():
		l = get_viewport().get_camera_3d()
	if l != null and is_instance_valid(l):
		return l.global_transform if l.is_inside_tree() else l.transform
	return Transform3D.IDENTITY


func has_listener() -> bool:
	return (listener != null and is_instance_valid(listener)) or (is_inside_tree() and get_viewport().get_camera_3d() != null)


# ---- the tick ----------------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if enabled:
		tick(dt)


func tick(dt: float) -> void:
	if not started:
		start()
	dt = maxf(0.0, dt)
	_clock += dt
	_read_atmos()
	_scape_acc += dt
	if _scape_acc >= 0.25:
		_scape_acc = 0.0
		_update_soundscape()
	_run_callers(dt)
	_run_signals()
	if music_on:
		_music_acc += dt
		if _music_acc >= 0.5:
			_music_step(_music_acc)
			_music_acc = 0.0
	_zone_acc += dt
	if _zone_acc >= 0.25:
		_zone_acc = 0.0
		_update_zone()
	_run_fades(dt)
	_run_buses(dt)
	_run_voices()
	_run_trackers()


func _read_atmos() -> void:
	if not follow_atmos or (_hour_fed and _weather_fed) or not is_inside_tree():
		return
	var a := get_node_or_null("/root/Atmos")
	if a == null:
		return
	if not _hour_fed:
		hour = fposmod(float(a.get("hour")), 24.0)
	if not _weather_fed:
		var w: Variant = a.get("W")
		var wind := float((w as Dictionary).get("wind", 1.0)) if w is Dictionary else 1.0
		weather = {"rain": clampf(float(a.get("rain")), 0.0, 1.0), "wind": clampf(wind, 0.0, 3.0), "fog": clampf(float(a.get("fog")), 0.0, 1.0)}


# ---- soundscape --------------------------------------------------------------------------------------------------

func _update_soundscape() -> void:
	var b := KSoundscape.blend(scapes, place_weights(), hour, weather)
	var seen := {}
	for t: Dictionary in b["tracks"]:
		var tr: Dictionary = t["track"]
		var key := "%s/%s" % [t["biome"], tr["id"]]
		seen[key] = true
		if tr["mode"] == "bed":
			if not _layers.has(key):
				_layers[key] = _start_bed(key, tr)
			var l: Dictionary = _layers[key]
			l["target"] = float(t["effectiveGain"])
			# a wind stand-in follows the wind (Atmos.W.wind, what the atm_wind shader global is made from): it rises in pitch
			if l["family"] == "wind" and l["player"] != null:
				(l["player"] as AudioStreamPlayer).pitch_scale = float(l["pitch"]) * (0.85 + 0.25 * clampf(float(weather.get("wind", 1.0)) / 3.0, 0.0, 1.0))
		else:
			if not _callers.has(key):
				_callers[key] = {"track": tr, "last": -1.0, "idx": 0, "clock": 0.0, "next": {}, "seed": KRand.child(seed_value, key),
					"space": float((scapes[t["biome"]] as Dictionary).get("space", 2.5))}
			var c: Dictionary = _callers[key]
			c["gain_k"] = float(t["effectiveGain"]) / maxf(0.001, float(tr["vol"]))
			c["chance"] = float(t["effectiveChance"])
	for key: String in _layers:
		if not seen.has(key):
			_layers[key]["target"] = 0.0
	for key: String in _callers.keys():
		if not seen.has(key):
			_callers.erase(key)


func _start_bed(key: String, tr: Dictionary) -> Dictionary:
	var r: Dictionary = clips.resolve(String(tr["clip"]), "%s %s" % [tr["id"], tr["name"]], true)
	var pitch := float(tr["speed"]) * pow(2.0, float(tr["pitch"]) / 12.0)
	var p: AudioStreamPlayer = null
	if r["stream"] != null:
		p = AudioStreamPlayer.new()
		p.name = "Bed_" + key.validate_node_name()
		p.bus = KAudioBuses.resolve("ambience")
		p.stream = r["stream"]
		p.pitch_scale = clampf(pitch, 0.25, 3.0)
		p.volume_db = -80.0
		add_child(p)
		p.play(float(tr["start"]))
	return {"key": key, "clip": tr["clip"], "player": p, "gain": 0.0, "target": 0.0, "vol": maxf(0.05, float(tr["vol"])), "pitch": pitch,
		"fade_in": maxf(float(tr["fadeIn"]), crossfade_s), "fade_out": maxf(float(tr["fadeOut"]), crossfade_s),
		"stand_in": bool(r["stand_in"]), "family": String(r["family"]), "silent": r["stream"] == null}


## the beds now playing (or wanted and silent): [{key, clip, gain, target, stand_in, silent}]
func active_layers() -> Array:
	var out := []
	for key: String in _layers:
		var l: Dictionary = _layers[key]
		if float(l["target"]) > 0.0:
			out.append({"key": key, "clip": l["clip"], "gain": l["gain"], "target": l["target"], "stand_in": l["stand_in"], "silent": l["silent"]})
	return out


func active_layer_keys() -> Array:
	var out := []
	for l: Dictionary in active_layers():
		out.append(l["key"])
	out.sort()
	return out


## the event tracks now being called: their keys
func active_callers() -> Array:
	var out := _callers.keys()
	out.sort()
	return out


func _run_callers(dt: float) -> void:
	for key: String in _callers:
		var c: Dictionary = _callers[key]
		c["clock"] = float(c["clock"]) + dt
		var tr: Dictionary = c["track"]
		for guard in 4:
			if (c["next"] as Dictionary).is_empty():
				var t2 := tr.duplicate()
				t2["chance"] = c.get("chance", tr["chance"])
				c["next"] = KSoundscape.next_call(t2, float(c["last"]), int(c["seed"]), int(c["idx"]))
			var nc: Dictionary = c["next"]
			if float(c["clock"]) < float(nc["time"]):
				break
			c["last"] = float(nc["time"])
			c["idx"] = int(c["idx"]) + 1
			c["next"] = {}
			if not bool(nc["skip"]):
				var d := 4.0 * float(c["space"])
				var xf := _listener_xf()
				var pos := xf.origin + xf.basis.x.normalized() * float(nc["pan"]) * d - xf.basis.z.normalized() * d * 0.6
				play_at(String(tr["clip"]), pos, {"bus": "ambience", "hint": "%s %s" % [tr["id"], tr["name"]],
					"gain": float(nc["vol"]) * float(c.get("gain_k", 1.0)), "pitch": float(tr["speed"]) * pow(2.0, float(nc["pitch"]) / 12.0),
					"start": float(tr["start"]), "max_len": float(tr["maxLen"]), "flat_distance": true, "fade_out": float(tr["fadeOut"])})


func _run_signals() -> void:
	var prev := _prev_hour
	_prev_hour = hour
	# a signal sounds as the clock passes its hour; a jump of the clock (a time skip, a set hour) sounds nothing
	var gone := fposmod(hour - prev, 24.0)
	if prev >= 0.0 and gone > 0.0 and gone <= 1.0:
		var w := place_weights()
		for biome: String in scape_signals:
			if float(w.get(biome, 0.0)) <= 0.0:
				continue
			for s: Dictionary in scape_signals[biome]:
				var h := float(s.get("hour", -1.0))
				var crossed := (prev < h and hour >= h) if hour > prev else (h > prev or h <= hour)
				if crossed:
					var n := maxi(1, int(s.get("strokes", 1)))
					soundscape_signal.emit(String(scapes[biome]["id"]), String(s.get("id", "")), String(s.get("cue", "")), n)
					for i in n:
						_strokes.append({"at": _clock + 2.6 * i, "cue": String(s.get("cue", ""))})
	while not _strokes.is_empty() and float(_strokes[0]["at"]) <= _clock:
		var st: Dictionary = _strokes.pop_front()
		play_cue_flat(String(st["cue"]), {"bus": "ambience", "gain": 0.6})


# ---- fades and buses ---------------------------------------------------------------------------------------------

static func _toward(cur: float, to: float, step: float) -> float:
	return minf(to, cur + step) if cur < to else maxf(to, cur - step)


func _run_fades(dt: float) -> void:
	for key: String in _layers.keys():
		var l: Dictionary = _layers[key]
		var up := float(l["target"]) > float(l["gain"])
		l["gain"] = _toward(float(l["gain"]), float(l["target"]), dt * float(l["vol"]) / float(l["fade_in"] if up else l["fade_out"]))
		var p: AudioStreamPlayer = l["player"]
		if p != null:
			p.volume_db = linear_to_db(maxf(0.0001, float(l["gain"])))
		if float(l["target"]) <= 0.0 and float(l["gain"]) <= 0.0005:
			if p != null:
				p.stop()
				p.queue_free()
			_layers.erase(key)
	for key: String in _music.keys():
		var m: Dictionary = _music[key]
		m["gain"] = _toward(float(m["gain"]), float(m["target"]), dt * maxf(0.05, float(m["vol"])) / maxf(0.05, float(m["fade"])))
		var q: AudioStreamPlayer = m["player"]
		if q != null:
			q.volume_db = linear_to_db(maxf(0.0001, float(m["gain"])))
		if float(m["target"]) <= 0.0 and float(m["gain"]) <= 0.0005:
			if q != null:
				q.stop()
				q.queue_free()
			_music.erase(key)


func _bus_rec(bus: StringName) -> Dictionary:
	if not _bus.has(bus):
		_bus[bus] = {"base": 1.0, "duck": 1.0, "duck_to": 1.0, "duck_rate": 1.0, "snap": 1.0, "snap_to": 1.0, "snap_rate": 1.0, "dirty": true}
	return _bus[bus]


## dynamic mixing: a bus held down to `gain` (linear, 1 is no duck), reached in `fade` seconds. KMusic's duck_bus
## commands come here; so may a line of speech ducking music
func duck_bus(bus: String, gain: float, fade: float = 0.5) -> void:
	var to := KAudioBuses.resolve(bus)
	if to == KAudioBuses.MASTER and bus != "Master":
		return
	var b := _bus_rec(to)
	b["duck_to"] = clampf(gain, 0.0, 1.0)
	b["duck_rate"] = absf(float(b["duck_to"]) - float(b["duck"])) / maxf(0.01, fade)
	b["dirty"] = true


## the player's volume setting for a bus (linear): ducks and snapshots multiply it
func set_bus_volume(bus: String, linear: float) -> void:
	var b := _bus_rec(KAudioBuses.resolve(bus))
	b["base"] = clampf(linear, 0.0, 2.0)
	b["dirty"] = true


func bus_duck(bus: String) -> float:
	return float(_bus_rec(KAudioBuses.resolve(bus))["duck"])


func _set_snapshot(snapshot: String, fade: float) -> void:
	var b := _bus_rec(KAudioBuses.AMBIENCE)
	b["snap_to"] = 0.45 if snapshot == "indoors" else 1.0
	b["snap_rate"] = absf(float(b["snap_to"]) - float(b["snap"])) / maxf(0.01, fade)
	b["dirty"] = true


func _run_buses(dt: float) -> void:
	for bus: StringName in _bus:
		var b: Dictionary = _bus[bus]
		if not bool(b["dirty"]):
			continue
		b["duck"] = _toward(float(b["duck"]), float(b["duck_to"]), dt * float(b["duck_rate"]))
		b["snap"] = _toward(float(b["snap"]), float(b["snap_to"]), dt * float(b["snap_rate"]))
		KAudioBuses.set_gain(bus, float(b["base"]) * float(b["duck"]) * float(b["snap"]))
		b["dirty"] = float(b["duck"]) != float(b["duck_to"]) or float(b["snap"]) != float(b["snap_to"])


# ---- music -------------------------------------------------------------------------------------------------------

func _music_step(dt: float) -> void:
	var biomes: Variant = music_biomes
	if biomes == null or (biomes is String and String(biomes) == "") or (biomes is Dictionary and (biomes as Dictionary).is_empty()):
		biomes = {"_none": 1.0}
	var res := KMusic.step(music_state, {"biomes": biomes, "hour": hour, "weather": weather, "indoors": INDOOR_ROOMS.has(KAudioBuses.room()),
		"combatIntensity": combat_intensity, "region": region if region != "" else null, "frequency": music_frequency,
		"pieces": pieces, "combatBeats": beats}, dt)
	music_state = res["state"]
	for c: Dictionary in res["commands"]:
		apply_music_command(c)


## one KMusic command turned into players and bus moves
func apply_music_command(c: Dictionary) -> void:
	match String(c.get("type", "")):
		"start_ambient":
			for s: Dictionary in c.get("stems", []):
				_music_start("amb:%s:%s" % [c["pieceId"], s["id"]], String(s["clip"]), float(s.get("vol", 0.8)), float(c.get("fadeIn", 4.0)), false)
		"fade_ambient":
			_music_fade("amb:%s:" % c["pieceId"], float(c.get("fadeOut", 1.0)))
		"stop_ambient":
			_music_fade("amb:%s:" % c["pieceId"], 3.0)
		"start_combat_beat":
			for s: Dictionary in c.get("stems", []):
				_music_start("cbt:" + String(s["role"]), String(s["clip"]), 0.85, 0.5, true)
		"update_combat_stems":
			for s: Dictionary in c.get("addStems", []):
				_music_start("cbt:" + String(s["role"]), String(s["clip"]), 0.85, 1.0, true)
			for r: Variant in c.get("removeStems", []):
				_music_fade("cbt:" + String(r), 1.0)
		"stop_combat_beat":
			_music_fade("cbt:", float(c.get("fadeOut", 2.0)))
			if c.get("tailClip"):
				play_flat(String(c["tailClip"]), {"bus": "music", "gain": 0.8, "may_stand_in": false})
		"duck_bus":
			duck_bus(String(c.get("bus", "ambience")), float(c.get("targetGain", 1.0)), float(c.get("fadeTime", 0.5)))
		"set_snapshot":
			_set_snapshot(String(c.get("snapshot", "default")), float(c.get("fadeTime", 1.5)))
	music_command.emit(c)


func _music_start(key: String, clip: String, vol: float, fade: float, loop: bool) -> void:
	if _music.has(key):
		_music[key]["target"] = vol
		_music[key]["fade"] = fade
		return
	# music has no stand-in: a stem that is not here is silent
	var r: Dictionary = clips.resolve(clip, "music", loop, 0, false)
	var p: AudioStreamPlayer = null
	if r["stream"] != null:
		p = AudioStreamPlayer.new()
		p.name = "Music_" + key.validate_node_name()
		p.bus = KAudioBuses.resolve("music")
		p.stream = r["stream"]
		p.volume_db = -80.0
		add_child(p)
		p.play()
	_music[key] = {"key": key, "clip": clip, "player": p, "gain": 0.0, "target": vol, "vol": vol, "fade": fade, "silent": p == null}


func _music_fade(prefix: String, fade: float) -> void:
	for key: String in _music:
		if key.begins_with(prefix):
			_music[key]["target"] = 0.0
			_music[key]["fade"] = fade


## the music voices wanted now: their keys ("amb:<piece>:<stem>", "cbt:<role>")
func active_music() -> Array:
	var out := []
	for key: String in _music:
		if float(_music[key]["target"]) > 0.0:
			out.append(key)
	out.sort()
	return out


# ---- one-shots ---------------------------------------------------------------------------------------------------

func _acquire(pool: Array) -> Dictionary:
	var best: Dictionary = pool[0]
	for v: Dictionary in pool:
		if float(v["until"]) <= _clock:
			return v
		if float(v["until"]) < float(best["until"]):
			best = v
	return best


func _run_voices() -> void:
	for pool: Array in [_v3, _vf]:
		for v: Dictionary in pool:
			if float(v["stop_at"]) <= _clock:
				v["stop_at"] = INF
				v["until"] = 0.0
				(v["p"] as Node).call("stop")


func _note_voice(v: Dictionary, r: Dictionary, clip: String, o: Dictionary, gain: float, pitch: float, bus: StringName) -> Dictionary:
	var st: AudioStream = r["stream"]
	var from_s := maxf(0.0, float(o.get("start", 0.0)))
	var length := maxf(0.05, (st.get_length() if st != null else 0.0) - from_s) / maxf(0.25, pitch)
	var max_len := float(o.get("max_len", 0.0))
	v["stop_at"] = _clock + max_len if max_len > 0.0 and max_len < length else INF
	v["until"] = _clock + (minf(length, max_len) if max_len > 0.0 else length)
	voices_started += 1
	last_voice = {"clip": clip, "bus": String(bus), "gain": gain, "pitch": pitch, "stand_in": bool(r["stand_in"]), "family": String(r["family"]),
		"silent": st == null, "player": v["p"]}
	return last_voice


## a clip at a place in the world. opts: bus ("sfx"), gain (linear), pitch (a ratio), hint, variant, start, max_len,
## unit_size, max_distance, doppler, may_stand_in, flat_distance (no falloff: placed only to pan). {} when nothing plays
func play_at(clip: String, pos: Vector3, o: Dictionary = {}) -> Dictionary:
	if not started:
		start()
	var r: Dictionary = clips.resolve(clip, String(o.get("hint", "")), false, int(o.get("variant", 0)), bool(o.get("may_stand_in", true)))
	return _play_at_stream(r, clip, pos, o)


func _play_at_stream(r: Dictionary, clip: String, pos: Vector3, o: Dictionary) -> Dictionary:
	if r["stream"] == null:
		return {}
	var v := _acquire(_v3)
	var p: AudioStreamPlayer3D = v["p"]
	var bus := KAudioBuses.resolve(String(o.get("bus", "sfx")))
	var gain := maxf(0.0, float(o.get("gain", 1.0)))
	var pitch := clampf(float(o.get("pitch", 1.0)), 0.25, 3.0)
	p.stop()
	p.stream = r["stream"]
	p.bus = bus
	v["home"] = bus
	p.volume_db = linear_to_db(maxf(0.0001, gain))
	p.pitch_scale = pitch
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED if bool(o.get("flat_distance", false)) else AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p.unit_size = float(o.get("unit_size", 3.0))
	p.max_distance = float(o.get("max_distance", 0.0))
	p.set("doppler_tracking", DOPPLER_PHYSICS if (doppler or bool(o.get("doppler", false))) else 0)
	if p.is_inside_tree():
		p.global_position = pos
		p.play(maxf(0.0, float(o.get("start", 0.0))))
	else:
		p.position = pos
	if occlusion and bus == KAudioBuses.SFX and not bool(o.get("flat_distance", false)):
		_occ[p.get_instance_id()] = {"p": p, "home": bus, "blocked": false, "voice": v}
	return _note_voice(v, r, clip, o, gain, pitch, bus)


## a clip with no place (thunder overhead, a signal across a city, a music tail). opts as play_at
func play_flat(clip: String, o: Dictionary = {}) -> Dictionary:
	if not started:
		start()
	var r: Dictionary = clips.resolve(clip, String(o.get("hint", "")), false, int(o.get("variant", 0)), bool(o.get("may_stand_in", true)))
	if r["stream"] == null:
		return {}
	var v := _acquire(_vf)
	var p: AudioStreamPlayer = v["p"]
	var bus := KAudioBuses.resolve(String(o.get("bus", "sfx")))
	var gain := maxf(0.0, float(o.get("gain", 1.0)))
	var pitch := clampf(float(o.get("pitch", 1.0)), 0.25, 3.0)
	p.stop()
	p.stream = r["stream"]
	p.bus = bus
	p.volume_db = linear_to_db(maxf(0.0001, gain))
	p.pitch_scale = pitch
	if p.is_inside_tree():
		p.play(maxf(0.0, float(o.get("start", 0.0))))
	return _note_voice(v, r, clip, o, gain, pitch, bus)


## the clips a cue of events.json names
func cue_clips(cue: String) -> Array:
	var c: Variant = cues.get(cue)
	return (c as Dictionary).get("clips", []) if c is Dictionary else []


## a cue with no place: one of its clips, picked on the seed (a planned cue: no variants record yet)
func play_cue_flat(cue: String, o: Dictionary = {}) -> Dictionary:
	var list := cue_clips(cue)
	if list.is_empty():
		return {}
	var n := int(o.get("n", voices_started))
	var pick := int(KRand.unit(KRand.hash_ints(KRand.child(seed_value, cue), [n])) * list.size()) % list.size()
	var o2 := o.duplicate()
	if not o2.has("hint"):
		o2["hint"] = cue
	return play_flat(String(list[pick]), o2)


## a looped source in the world (a fountain, a forge, a train): returns its player, parented to `parent` (or to the host
## at opts.pos). opts: bus, gain, pitch, hint, unit_size, max_distance, doppler. Null when the clip has nothing to play
func add_emitter(parent: Node, clip: String, o: Dictionary = {}) -> AudioStreamPlayer3D:
	if not started:
		start()
	var r: Dictionary = clips.resolve(clip, String(o.get("hint", "")), true, 0, bool(o.get("may_stand_in", true)))
	if r["stream"] == null:
		return null
	var p := AudioStreamPlayer3D.new()
	p.stream = r["stream"]
	p.bus = KAudioBuses.resolve(String(o.get("bus", "sfx")))
	p.volume_db = linear_to_db(maxf(0.0001, float(o.get("gain", 1.0))))
	p.pitch_scale = clampf(float(o.get("pitch", 1.0)), 0.25, 3.0)
	p.unit_size = float(o.get("unit_size", 4.0))
	p.max_distance = float(o.get("max_distance", 60.0))
	if doppler or bool(o.get("doppler", false)):
		track_doppler(p)
	p.autoplay = true
	(parent if parent != null else self).add_child(p)
	if o.get("pos") is Vector3:
		p.global_position = o["pos"]
	if not p.playing:
		p.play()
	if occlusion:
		_occ[p.get_instance_id()] = {"p": p, "home": p.bus, "blocked": false, "voice": {}}
	return p


## a fire by its size: `cells` burning cells at `pos` (0 puts it out). The crackle is the braziers clip the bazaar's
## soundscape names, or its stand-in
func set_fire(id: String, pos: Vector3, cells: int) -> void:
	var key := "fire:" + id
	var p: AudioStreamPlayer3D = _emitters.get(key)
	if p != null and not is_instance_valid(p):
		p = null
	if cells <= 0:
		if p != null:
			_occ.erase(p.get_instance_id())
			p.queue_free()
		_emitters.erase(key)
		return
	if p == null:
		var clip := ""
		for s: Dictionary in scapes.values():
			for t: Dictionary in s["tracks"]:
				if t["id"] == "braziers":
					clip = String(t["clip"])
		if clip == "":
			return
		p = add_emitter(self, clip, {"hint": "fire brazier", "unit_size": 3.0, "max_distance": 70.0, "pos": pos})
		if p == null:
			return
		_emitters[key] = p
	p.global_position = pos
	p.volume_db = linear_to_db(clampf(0.25 + 0.15 * sqrt(float(cells)), 0.0, 1.3))


## fast movers: Doppler on a player of yours, and on the listener camera (both must track for the shift to be heard)
func track_doppler(p: AudioStreamPlayer3D) -> void:
	if p != null:
		p.set("doppler_tracking", DOPPLER_PHYSICS)
	var cam := listener as Camera3D
	if cam == null and is_inside_tree():
		cam = get_viewport().get_camera_3d()
	if cam != null and int(cam.get("doppler_tracking")) == 0:
		cam.set("doppler_tracking", DOPPLER_PHYSICS)


# ---- thunder -----------------------------------------------------------------------------------------------------

func bind_weather(n: Node) -> bool:
	if n == null or not n.has_signal(&"thunder") or _weathers.has(n.get_instance_id()):
		return false
	_weathers[n.get_instance_id()] = n
	n.connect(&"thunder", _on_thunder)
	return true


func _scan_for_weather(n: Node, depth: int) -> void:
	if n != self and n.get_script() != null and n.has_signal(&"thunder"):
		bind_weather(n)
	if depth < 6:
		for c: Node in n.get_children():
			_scan_for_weather(c, depth + 1)


func _on_node_added(n: Node) -> void:
	if n is Node3D and n.get_script() != null and n.has_signal(&"thunder"):
		bind_weather(n)


## thunder from a bolt `dist` metres off (the emitter has already waited dist / 343 s). Quieter with distance, and a
## stand-in also deeper; far thunder is all rumble
func _on_thunder(dist: float, power: float) -> void:
	if not enabled:
		return
	_thunder_n += 1
	thunders_heard += 1
	var gain := clampf(power, 0.0, 1.5) * clampf(600.0 / maxf(1.0, dist), 0.15, 1.0)
	var list := cue_clips(THUNDER_CUE)
	var info := {}
	if not list.is_empty():
		var pick := int(KRand.unit(KRand.hash_ints(KRand.child(seed_value, THUNDER_CUE), [_thunder_n])) * list.size()) % list.size()
		var clip := String(list[pick])
		info = play_flat(clip, {"bus": "sfx", "gain": gain, "hint": THUNDER_CUE, "variant": _thunder_n % 3})
		if not info.is_empty() and bool(info["stand_in"]):
			(info["player"] as AudioStreamPlayer).pitch_scale = lerpf(1.0, 0.7, clampf(dist / 6000.0, 0.0, 1.0))
	last_thunder = {"dist": dist, "power": power, "gain": gain, "voice": not info.is_empty(), "clip": info.get("clip", ""), "stand_in": info.get("stand_in", false)}
	thunder_heard.emit(dist, power, last_thunder)


# ---- footsteps ---------------------------------------------------------------------------------------------------

## the surface class under a foot: from a material key, a class, or (null) the scene's surface_lookup
func surface_at(pos: Vector3, surface: Variant = null) -> String:
	var key: Variant = surface
	if key == null and surface_lookup.is_valid():
		key = surface_lookup.call(pos)
	if key is Dictionary:
		# a ground sample (world_stream.gd's sample_grass_ground): Atmos' snow cover lies on whatever it is
		var a := get_node_or_null("/root/Atmos") if is_inside_tree() else null
		return KAudioFoot.surface_from_ground(key, float(a.get("snow_cover")) if a != null and a.get("snow_cover") != null else 0.0)
	return KAudioFoot.surface_of(key)


## a foot landing at `pos` on `surface` (a material key or a class; null asks surface_lookup). `weight` 1 is a grown
## walker; a child 0.5, a beast or a runner 1.5-2: heavier is louder and lower. {} when out of earshot
func footstep(pos: Vector3, surface: Variant = null, weight: float = 1.0) -> Dictionary:
	if not enabled:
		return {}
	if not started:
		start()
	if has_listener() and _listener_xf().origin.distance_to(pos) > foot_range:
		return {}
	var cls := surface_at(pos, surface)
	var takes := KAudioFoot.clips_for(cls, cue_clips(FOOT_CUE))
	_step_n += 1
	var u := KRand.unit(KRand.hash_ints(KRand.child(seed_value, FOOT_CUE), [_step_n, 1]))
	var u2 := KRand.unit(KRand.hash_ints(KRand.child(seed_value, FOOT_CUE), [_step_n, 2]))
	var w := clampf(weight, 0.2, 3.0)
	var o := {"bus": "sfx", "gain": clampf(0.3 + 0.4 * w, 0.1, 1.3), "pitch": clampf(1.14 - 0.14 * w, 0.7, 1.3) * (0.95 + 0.1 * u2),
		"hint": "step." + cls, "unit_size": 2.0, "max_distance": foot_range + 5.0}
	var info := {}
	if takes.is_empty():
		# the records name no take for this surface: the stand-in alone (no clip id is made up)
		var st: AudioStream = KAudioSynth.stream("step." + cls, _step_n % 3) if clips.stand_ins else null
		info = _play_at_stream({"stream": st, "stand_in": st != null, "family": "step." + cls, "missing": true}, "", pos, o)
	else:
		var pick := int(u * takes.size()) % takes.size()
		if pick == _step_last and takes.size() > 1:
			pick = (pick + 1) % takes.size()
		_step_last = pick
		o["variant"] = pick % 3
		info = play_at(String(takes[pick]), pos, o)
	last_footstep = {"surface": cls, "clip": info.get("clip", ""), "stand_in": info.get("stand_in", false), "played": not info.is_empty(),
		"gain": o["gain"], "pitch": o["pitch"], "pos": pos}
	footstep_played.emit(last_footstep)
	return last_footstep


## foot plants read off a live skeleton (a figure posed by code): each plant is a footstep. Returns the tracker; set its
## `surface` (a key) and `weight`, or leave surface null to ask surface_lookup. It drops out when the skeleton leaves
func track_feet(skeleton: Skeleton3D, feet: Array = ["LeftFoot", "RightFoot"], weight: float = 1.0) -> RefCounted:
	var t := KAudioFoot.Tracker.new(skeleton, feet)
	t.weight = weight
	_trackers.append(t)
	return t


func _run_trackers() -> void:
	for i in range(_trackers.size() - 1, -1, -1):
		var t: RefCounted = _trackers[i]
		if not t.call("alive"):
			_trackers.remove_at(i)
			continue
		for pl: Dictionary in t.call("step"):
			footstep(pl["pos"], t.get("surface"), float(t.get("weight")))


# ---- rooms and occlusion -----------------------------------------------------------------------------------------

## the room the listener is in: hall / vault / cave / street, "" for the open air. Zones call it; a scene may too
func set_room(kind: String) -> void:
	if not started:
		start()
	var before := KAudioBuses.room()
	KAudioBuses.set_room(kind)
	if KAudioBuses.room() != before:
		room_changed.emit(KAudioBuses.room())


func room() -> String:
	return KAudioBuses.room()


func _update_zone() -> void:
	if not is_inside_tree():
		return
	var zones := get_tree().get_nodes_in_group(KAudioRoomZone.GROUP)
	if zones.is_empty():
		if _room_by_zone:
			_room_by_zone = false
			set_room("")
		return
	var at := _listener_xf().origin
	var best: Node = null
	for z: Node in zones:
		if not z.has_method("contains") or not z.call("contains", at):
			continue
		if best == null or int(z.get("zone_priority")) > int(best.get("zone_priority")) \
				or (int(z.get("zone_priority")) == int(best.get("zone_priority")) and float(z.call("volume")) < float(best.call("volume"))):
			best = z
	_room_by_zone = true
	set_room(String(best.get("kind")) if best != null else "")


## whether a source the host watches is behind something (after the physics tick that tested it)
func is_occluded(p: Node) -> bool:
	var e: Variant = _occ.get(p.get_instance_id()) if p != null else null
	return e is Dictionary and bool((e as Dictionary)["blocked"])


## watch a player of yours for occlusion: behind a wall it moves to the low-passed bus, and back
func watch_occlusion(p: AudioStreamPlayer3D) -> void:
	if p != null:
		_occ[p.get_instance_id()] = {"p": p, "home": p.bus, "blocked": false, "voice": {}}


func _physics_process(dt: float) -> void:
	if not enabled or not occlusion or _occ.is_empty() or not is_inside_tree():
		return
	_occ_acc += dt
	if _occ_acc < 0.1:
		return
	_occ_acc = 0.0
	var vp_cam := get_viewport().get_camera_3d()
	var world: World3D = (listener.get_world_3d() if listener != null and is_instance_valid(listener) and listener.is_inside_tree() else (vp_cam.get_world_3d() if vp_cam != null else null))
	if world == null:
		return
	var space := world.direct_space_state
	if space == null:
		return
	var from := _listener_xf().origin
	var keys := _occ.keys()
	# two rays a pass, round the watched sources
	for n in mini(2, keys.size()):
		_occ_cursor = (_occ_cursor + 1) % keys.size()
		var e: Dictionary = _occ[keys[_occ_cursor]]
		var p: AudioStreamPlayer3D = e["p"]
		var v: Dictionary = e["voice"]
		if not is_instance_valid(p) or not p.is_inside_tree() or (not v.is_empty() and float(v["until"]) <= _clock):
			if is_instance_valid(p) and bool(e["blocked"]):
				p.bus = e["home"]
			_occ.erase(keys[_occ_cursor])
			continue
		var to := p.global_position
		var q := PhysicsRayQueryParameters3D.create(from, to, occlusion_mask)
		var hit := space.intersect_ray(q)
		var blocked := not hit.is_empty() and (hit["position"] as Vector3).distance_to(to) > 0.4
		if blocked != bool(e["blocked"]):
			e["blocked"] = blocked
			p.bus = KAudioBuses.OCCLUDED if blocked and KAudioBuses.has(KAudioBuses.OCCLUDED) else e["home"]


# ---- what is owed ------------------------------------------------------------------------------------------------

## every clip a record asked for that is not on this machine: [{clip, family, stand_in, uses}]
func missing_clips() -> Array:
	return clips.missing_clips() if clips != null else []


## those of them with nothing to stand in: the families that are silent until the clips are brought in
func silent_clips() -> Array:
	return clips.silent_clips() if clips != null else []
