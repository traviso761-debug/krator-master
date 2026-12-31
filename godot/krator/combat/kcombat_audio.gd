# KCombatAudio: Godot 4 3D Combat SFX controller driven by data/combat-cues.json and CC0 MP3 clips
# in res://data/sfx/combat/fs-*.mp3. Pools 8 AudioStreamPlayer3D voices, connects to KCombatDirector
# signals (exchange_started, exchange_reaction, exchange_contact), picks each play with KCue (core/audio's KCUE twin,
# res://tests/audio/kcue.gd: the same variant, pitch and gain the Audio Lab picks from the same record and seed; owner,
# 2026-12-03), applies pitch_scale + volume_db + start_offset trimming, and records last_played_cue / cue_history for
# headless verification. A voice counts against the cue's maxVoices until its clip has played out.
class_name KCombatAudio
extends Node

signal cue_played(cue_key: String, info: Dictionary)

const KCue := preload("res://tests/audio/kcue.gd")
const KAudioBuses := preload("res://krator/audio/kaudio_buses.gd")
const POOL_SIZE := 8
const SFX_DIR := "res://data/sfx/combat"

@export var enabled: bool = true
@export var seed_value: int = 0x4B524154

var source_path: String = ""
var cues: Dictionary = {}                    # cue_key -> normalized cue Dictionary (short ids, streams)
var kcues: Dictionary = {}                   # cue_key -> KCue.clean(record): what picks each play
var streams: Dictionary = {}                 # short_clip_id ("fs-72191") -> AudioStreamMP3
var director: KCombatDirector = null

var last_played_cue: String = ""
var last_played_info: Dictionary = {}
var cue_history: Array[String] = []

var _cue_states: Dictionary = {}             # cue_key -> KCue.state() plus "ends": when each live voice has played out
var _players: Array[AudioStreamPlayer3D] = []
var _pool_cursor: int = 0
var _clock: float = 0.0
var _watched_brains: Dictionary = {}         # instance_id -> bool
var _cracked: Dictionary = {}                # "defender id|limb" -> true: limbs whose crack has been heard


func _init(p_director: KCombatDirector = null, preferred_cues_path: String = "") -> void:
	_ensure_pool()
	load_cues_and_streams(preferred_cues_path)
	if p_director != null:
		bind_director(p_director)


func _ready() -> void:
	_ensure_pool()
	if cues.is_empty():
		load_cues_and_streams()
	if director == null and get_parent() is KCombatDirector:
		bind_director(get_parent() as KCombatDirector)


func _process(dt: float) -> void:
	if dt > 0.0:
		_clock += dt


func _ensure_pool() -> void:
	# the cues ask for `sfx` (and `voice`, `ui`, `amb`, `music`): the game's bus layout, built here if nothing has yet
	if _players.is_empty():
		KAudioBuses.ensure()
	while _players.size() < POOL_SIZE:
		var p := AudioStreamPlayer3D.new()
		p.name = "CombatVoice_%d" % _players.size()
		p.max_polyphony = 1
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		_players.append(p)


func get_pool_size() -> int:
	return _players.size()


static func candidate_cues_paths(preferred_path: String = "") -> Array[String]:
	var out: Array[String] = []
	if preferred_path != "":
		out.append(preferred_path)
	out.append("res://data/sfx/combat/combat-cues.json")
	out.append("res://data/characters/combat-cues.json")
	out.append("res://data/combat-cues.json")
	var proj_root := ProjectSettings.globalize_path("res://").simplify_path()
	var repo_root := proj_root.get_base_dir()
	out.append(repo_root.path_join("core/charactermodels/data/combat-cues.json"))
	return out


static var _static_stream_cache: Dictionary = {}
static var _static_json_cache: Dictionary = {}


static func _read_json_cached(path: String) -> Variant:
	if _static_json_cache.has(path):
		return _static_json_cache[path]
	var txt := FileAccess.get_file_as_string(path)
	var j: Variant = JSON.parse_string(txt)
	if j is Dictionary:
		_static_json_cache[path] = j
	return j


func load_cues_and_streams(preferred_path: String = "") -> bool:
	cues.clear()
	kcues.clear()
	streams.clear()
	_cue_states.clear()
	source_path = ""

	var parsed: Variant = null
	for p in candidate_cues_paths(preferred_path):
		if FileAccess.file_exists(p):
			var j: Variant = _read_json_cached(p)
			if j is Dictionary:
				parsed = j
				source_path = p
				break

	if not (parsed is Dictionary):
		return false

	var raw_dict: Dictionary = parsed
	for cue_key in raw_dict.keys():
		var raw_cue: Variant = raw_dict[cue_key]
		if not (raw_cue is Dictionary):
			continue
		var norm := _normalize_cue(String(cue_key), raw_cue as Dictionary)
		cues[String(cue_key)] = norm
		kcues[String(cue_key)] = KCue.clean(raw_cue)
		var st0 := KCue.state()
		st0["ends"] = []
		_cue_states[String(cue_key)] = st0
		for v in norm["variants"]:
			var short_id := String(v["short_id"])
			if short_id != "" and not streams.has(short_id):
				var strm := _load_mp3_for_short_id(short_id)
				if strm != null:
					streams[short_id] = strm

	return not cues.is_empty()


## merge an arena/scene-specific cue bank (e.g. res://data/sfx/arena/arena-combat-cues.json) on top of the base 26 cues
func load_extra_cues(extra_cues_path: String, extra_sfx_dir: String = "") -> int:
	if not FileAccess.file_exists(extra_cues_path):
		return 0
	var parsed: Variant = _read_json_cached(extra_cues_path)
	if not (parsed is Dictionary):
		return 0
	var added := 0
	var raw_dict: Dictionary = parsed
	for cue_key in raw_dict.keys():
		var raw_cue: Variant = raw_dict[cue_key]
		if not (raw_cue is Dictionary):
			continue
		var k := String(cue_key)
		var norm := _normalize_cue(k, raw_cue as Dictionary)
		cues[k] = norm
		kcues[k] = KCue.clean(raw_cue)
		var st0 := KCue.state()
		st0["ends"] = []
		_cue_states[k] = st0
		for v: Dictionary in norm["variants"]:
			var short_id := String(v["short_id"])
			if short_id != "" and not streams.has(short_id):
				var cache_key := "%s|%s" % [extra_sfx_dir, short_id]
				var strm: AudioStreamMP3 = _static_stream_cache.get(cache_key, null)
				if strm == null and extra_sfx_dir != "":
					var ep := "%s/%s.mp3" % [extra_sfx_dir.trim_suffix("/"), short_id]
					for cp: String in [ep, ProjectSettings.globalize_path(ep).simplify_path()]:
						if FileAccess.file_exists(cp):
							var bytes := FileAccess.get_file_as_bytes(cp)
							if bytes.size() > 256:
								strm = AudioStreamMP3.new()
								strm.data = bytes
								_static_stream_cache[cache_key] = strm
								break
				if strm == null:
					strm = _load_mp3_for_short_id(short_id)
				if strm != null:
					streams[short_id] = strm
		added += 1
	return added


static func _normalize_cue(cue_key: String, r: Dictionary) -> Dictionary:
	var pitch_arr: Array = r.get("pitch", [-1.0, 1.0]) if r.get("pitch") is Array else [-1.0, 1.0]
	var gain_arr: Array = r.get("gainDb", [-2.0, 0.0]) if r.get("gainDb") is Array else [-2.0, 0.0]
	var p0 := float(pitch_arr[0]) if pitch_arr.size() > 0 else -1.0
	var p1 := float(pitch_arr[1]) if pitch_arr.size() > 1 else p0
	if p0 > p1:
		var tmp := p0; p0 = p1; p1 = tmp
	var g0 := float(gain_arr[0]) if gain_arr.size() > 0 else -2.0
	var g1 := float(gain_arr[1]) if gain_arr.size() > 1 else g0
	if g0 > g1:
		var tmpg := g0; g0 = g1; g1 = tmpg

	var dist_in: Dictionary = r.get("distance", {}) if r.get("distance") is Dictionary else {}
	var d_min := clampf(float(dist_in.get("min", 2.0)), 0.1, 100.0)
	var d_max := maxf(d_min + 1.0, clampf(float(dist_in.get("max", 40.0)), 1.0, 500.0))

	var variants: Array[Dictionary] = []
	var raw_vars: Array = r.get("variants", []) if r.get("variants") is Array else []
	for rv in raw_vars:
		if not (rv is Dictionary):
			continue
		var vd: Dictionary = rv
		var clip_id := String(vd.get("clip", ""))
		var file_field := String(vd.get("file", ""))
		var short_id := ""
		if file_field != "":
			short_id = file_field.get_file().get_basename()
		if short_id == "":
			short_id = clip_id.trim_prefix("lotsofsounds-")
		variants.append({
			"clip": clip_id,
			"short_id": short_id,
			"start": maxf(0.0, float(vd.get("start", 0.0))),
			"end": maxf(0.0, float(vd.get("end", 0.0))),
			"weight": clampf(float(vd.get("weight", 1.0)), 0.1, 10.0),
			"fx": vd.get("fx", {}) if vd.get("fx") is Dictionary else {},
			"name": String(vd.get("name", short_id)),
		})

	return {
		"key": cue_key,
		"id": String(r.get("id", "sfx.combat." + cue_key.replace("_", "-"))).to_lower(),
		"bus": String(r.get("bus", "sfx")),
		"variants": variants,
		"pitch": [clampf(p0, -12.0, 12.0), clampf(p1, -12.0, 12.0)],
		"gain_db": [clampf(g0, -24.0, 6.0), clampf(g1, -24.0, 6.0)],
		"no_repeat": clampi(int(r.get("noRepeat", 1)), 0, 8),
		"cooldown": clampf(float(r.get("cooldown", 0.0)), 0.0, 10.0),
		"max_voices": clampi(int(r.get("maxVoices", 4)), 1, 32),
		"distance_min": d_min,
		"distance_max": d_max,
	}


static func _load_mp3_for_short_id(short_id: String) -> AudioStreamMP3:
	if _static_stream_cache.has(short_id):
		return _static_stream_cache[short_id]
	var res_path := "%s/%s.mp3" % [SFX_DIR, short_id]
	var candidates: Array[String] = [
		res_path,
		ProjectSettings.globalize_path(res_path).simplify_path(),
		ProjectSettings.globalize_path("res://").simplify_path().get_base_dir().path_join("core/charactermodels/pieces/sfx_combat/%s.mp3" % short_id),
	]
	for p in candidates:
		if FileAccess.file_exists(p):
			var bytes := FileAccess.get_file_as_bytes(p)
			if not bytes.is_empty():
				var stream := AudioStreamMP3.new()
				stream.data = bytes
				_static_stream_cache[short_id] = stream
				return stream
	if ResourceLoader.exists(res_path):
		var loaded := ResourceLoader.load(res_path)
		if loaded is AudioStreamMP3:
			_static_stream_cache[short_id] = loaded
			return loaded as AudioStreamMP3
	return null


# ---- Director Signal Binding ----

func bind_director(p_director: KCombatDirector) -> void:
	if director == p_director:
		return
	unbind_director()
	director = p_director
	if director == null:
		return
	if not director.exchange_started.is_connected(_on_exchange_started):
		director.exchange_started.connect(_on_exchange_started)
	if not director.exchange_reaction.is_connected(_on_exchange_reaction):
		director.exchange_reaction.connect(_on_exchange_reaction)
	if not director.exchange_contact.is_connected(_on_exchange_contact):
		director.exchange_contact.connect(_on_exchange_contact)


func unbind_director() -> void:
	if director == null or not is_instance_valid(director):
		director = null
		return
	if director.exchange_started.is_connected(_on_exchange_started):
		director.exchange_started.disconnect(_on_exchange_started)
	if director.exchange_reaction.is_connected(_on_exchange_reaction):
		director.exchange_reaction.disconnect(_on_exchange_reaction)
	if director.exchange_contact.is_connected(_on_exchange_contact):
		director.exchange_contact.disconnect(_on_exchange_contact)
	director = null


func _watch_brain_reload(brain: Variant) -> void:
	if not (brain is KCombatBrain):
		return
	var b := brain as KCombatBrain
	var iid := b.get_instance_id()
	if _watched_brains.has(iid):
		return
	_watched_brains[iid] = true
	b.clip_triggered.connect(func(clip_name: String) -> void:
		if clip_name == "reload_kneel" or clip_name == "reload":
			_clock += 0.12
			play_cue("gun_reload", _fighter_pos(b))
	)


static func _fighter_pos(brain_var: Variant) -> Variant:
	if brain_var is KCombatBrain:
		var b := brain_var as KCombatBrain
		if b.actor_3d != null and is_instance_valid(b.actor_3d):
			return b.actor_3d.global_position if b.actor_3d.is_inside_tree() else b.actor_3d.position
	return null


## what an unarmed link strikes with: "kick" (a foot, shin or knee: the heavier whoosh and thud), "punch", or "" for a
## weapon, a shot or a spell. Read off the link's style and its key (kick_front, m2m_kick_side, cmu_mawashi_geri_r,
## knee_strike, leg_sweep), so a new move needs no entry here
static func strike_kind(link: Dictionary) -> String:
	var style := String(link.get("style", "")).to_lower()
	if style != "martial_arts" and style != "unarmed":
		return ""
	var key := String(link.get("attack", "")).to_lower()
	for w: String in ["kick", "geri", "knee", "sweep", "stomp"]:
		if key.contains(w):
			return "kick"
	return "punch"


const EFFORT_SHARE := 0.7        # of heavy blows thrown with a grunt
const PAIN_SHARE := 0.6          # of blows landed that draw a cry (a knock-down always does)


## a blow thrown with the whole body: the link says so, or its weight does
static func is_heavy(link: Dictionary) -> bool:
	return bool(link.get("heavy", false)) or float(link.get("poise_dmg", 0.0)) >= 26.0 or float(link.get("base_dmg", 0.0)) >= 28.0


## creature vocalization family when `brain_var` drives a non-human beast or arthropod (`"tiger"`, `"reptile"`, `"chitin"`, or `""`)
static func creature_family(brain_var: Variant, link: Dictionary = {}) -> String:
	var tag := String(link.get("style", "")).to_lower()
	if brain_var is KCombatBrain:
		var b := brain_var as KCombatBrain
		if b.actor_3d != null and is_instance_valid(b.actor_3d):
			var a := b.actor_3d
			if "pid" in a:
				tag += " " + String(a.get("pid")).to_lower()
			tag += " " + String(a.name).to_lower()
			for w: String in ["beetle", "spider", "mantis", "crab", "hornet", "scorpion", "arthropod", "centipede", "scoria"]:
				if tag.contains(w):
					return "chitin"
			for w2: String in ["lizard", "croc", "gharial", "caiman", "serpent", "snake", "boa", "drake", "reptil", "basilisk"]:
				if tag.contains(w2):
					return "reptile"
			if a is KCombatCreature:
				return "tiger"
	for w3: String in ["beetle", "spider", "mantis", "crab", "hornet", "arthropod"]:
		if tag.contains(w3):
			return "chitin"
	return ""


static func _defender_armour(brain_var: Variant) -> float:
	if not (brain_var is KCombatBrain):
		return 0.0
	var b := brain_var as KCombatBrain
	if b.stats == null:
		return 0.0
	var ch: Dictionary = b.stats.limbs.get("chest", {}) if b.stats.limbs.get("chest") is Dictionary else {}
	var hd: Dictionary = b.stats.limbs.get("head", {}) if b.stats.limbs.get("head") is Dictionary else {}
	return maxf(float(ch.get("armor_cut", 0.0)), float(hd.get("armor_cut", 0.0)))


func _creature_cue(fam: String) -> String:
	match fam:
		"tiger":
			return _first_cue(["beast_tiger_roar", "windup_whoosh"])
		"reptile":
			return _first_cue(["beast_reptile_snap", "windup_whoosh"])
		"chitin":
			return _first_cue(["beast_chitin_gore", "hit_blunt"])
	return ""


## a fighter's voice for "effort" or "pain": the cue for its body's sex, a beast's roar/snap/clack for a creature, or ""
func _voice(kind: String, brain_var: Variant) -> String:
	var cfam := creature_family(brain_var)
	if cfam != "":
		return _creature_cue(cfam) if kind == "pain" else ""
	var female := false
	if brain_var is KCombatBrain and (brain_var as KCombatBrain).figure != null:
		female = String((brain_var as KCombatBrain).figure.body).contains("female")
	var key := kind + ("_grunt_f" if female else "_grunt")
	return key if cues.has(key) else ""


## what a blocked blow sounds like: on a shield, the shield; a fist or a foot met with the arms, flesh on flesh; an armed
## blow met with a blade or haft (no shield), steel-on-steel blade clash
func _block_cue(ex: Dictionary, link: Dictionary) -> String:
	var def: Variant = ex.get("defender")
	if def is KCombatBrain and (def as KCombatBrain).figure != null:
		var fig := (def as KCombatBrain).figure
		var l: Variant = fig.held.get("L")
		if l != null and String((fig.props.get(String(l), {}) as Dictionary).get("kind", "")) == "shield":
			return "block_shield"
	if strike_kind(link) != "":
		return _first_cue(["block_forearm", "block_shield"])
	return _first_cue(["clash_blade", "parry_ring", "block_shield"])


## the first of `keys` that combat-cues.json has (a cue not yet recorded falls back to the one after it)
func _first_cue(keys: Array) -> String:
	for k: String in keys:
		if cues.has(k):
			return k
	return String(keys[keys.size() - 1])


func _on_exchange_started(ex: Dictionary) -> void:
	_clock += 0.12
	var atk: Variant = ex.get("attacker")
	_watch_brain_reload(atk)
	var link: Dictionary = ex.get("link", {}) if ex.get("link") is Dictionary else {}
	var atk_key := String(link.get("attack", ""))
	var pos: Variant = _fighter_pos(atk)
	var cfam := creature_family(atk, link)
	if cfam != "":
		play_cue(_creature_cue(cfam), pos)
		return
	match atk_key:
		"energy_burst":
			play_cue("energy_burst_charge", pos)
		"lightning_blast":
			play_cue("lightning_blast", pos)
		"bow_shot":
			play_cue("bow_shot", pos)
		"gun_shot":
			play_cue("gun_shot", pos)
		_:
			var sk := strike_kind(link)
			# a heavy blow is thrown with a grunt or war-cry (before its whoosh: the whoosh stays the last thing played)
			if is_heavy(link):
				var roll := _unit_hash(seed_value, 7001, int(ex.get("id", 0)), 1)
				if sk == "" and roll < 0.24 and cues.has("battle_cry"):
					play_cue("battle_cry", pos)
				elif roll < EFFORT_SHARE:
					play_cue(_voice("effort", atk), pos)
			match sk:
				"kick":
					play_cue(_first_cue(["whoosh_kick", "windup_whoosh"]), pos)
				"punch":
					play_cue(_first_cue(["whoosh_punch", "windup_whoosh"]), pos)
				_:
					play_cue(_first_cue(["whoosh_blade_heavy", "windup_whoosh"]) if is_heavy(link) else "windup_whoosh", pos)


func _on_exchange_reaction(ex: Dictionary) -> void:
	_clock += 0.08
	var outcome := String(ex.get("outcome", ""))
	if outcome == "dodge":
		play_cue("dodge_step", _fighter_pos(ex.get("defender")))


func _on_exchange_contact(ex: Dictionary, report: Dictionary) -> void:
	_clock += maxf(0.12, float(ex.get("contact_t", 0.35)))
	var link: Dictionary = ex.get("link", {}) if ex.get("link") is Dictionary else {}
	var atk_key := String(link.get("attack", ""))
	var dmg_type := String(link.get("dmg_type", "blunt"))
	var outcome := String(report.get("outcome", ex.get("outcome", "hit")))
	var pos: Variant = _fighter_pos(ex.get("defender"))

	# a body going down, a limb that gives (first: what did it stays the last thing played)
	if bool(report.get("knocked_down", false)) or outcome == "guard_break":
		play_cue("body_fall", pos)
	var limb0: Variant = report.get("limb_report")
	if limb0 is Dictionary and bool((limb0 as Dictionary).get("crippled", false)) and not bool((limb0 as Dictionary).get("severed", false)):
		# (once for a limb: the report says it is crippled on every blow after the one that did it)
		var def_v: Variant = ex.get("defender")
		var ck := "%d|%s" % [(def_v as Object).get_instance_id() if def_v is Object else 0, String((limb0 as Dictionary).get("limb", ""))]
		if not _cracked.has(ck):
			_cracked[ck] = true
			play_cue("bone_crack", pos)

	match outcome:
		"parry", "perfect_parry":
			play_cue("parry_ring", pos)
		"block":
			play_cue(_block_cue(ex, link), pos)
		"guard_break":
			play_cue(_block_cue(ex, link), pos)
			play_cue("guard_break", pos)
		"dodge":
			if not bool(ex.get("reacted", false)):
				play_cue("dodge_step", pos)
		_:
			if atk_key == "energy_burst":
				play_cue("energy_burst_boom", pos)
			elif atk_key == "lightning_blast":
				play_cue("lightning_blast", pos)
			else:
				# one struck by a fist, a foot, claws or a weapon may cry out (before the blow's own sound, which stays the last)
				var down_now := bool(report.get("knocked_down", false))
				if down_now or _unit_hash(seed_value, 7002, int(ex.get("id", 0)), 1) < PAIN_SHARE:
					play_cue(_voice("pain", ex.get("defender")), pos)
				var sk2 := strike_kind(link)
				if sk2 == "" and _defender_armour(ex.get("defender")) >= 0.25 and cues.has("hit_armor_metal"):
					play_cue("hit_armor_metal", pos)
				var atk_fam := creature_family(ex.get("attacker"), link)
				match sk2:
					"kick":
						play_cue(_first_cue(["hit_kick", "hit_blunt"]), pos)
					"punch":
						play_cue(_first_cue(["hit_punch_heavy" if is_heavy(link) else "hit_punch_light", "hit_blunt"]), pos)
					_:
						if atk_fam == "chitin":
							play_cue(_first_cue(["beast_chitin_gore", "hit_blade_heavy", "hit_blunt"]), pos)
						elif atk_fam == "reptile":
							play_cue(_first_cue(["beast_reptile_snap", "hit_blade_heavy", "hit_cut"]), pos)
						elif dmg_type == "cut" or dmg_type == "pierce":
							play_cue(_first_cue(["hit_blade_heavy", "hit_cut"]) if (is_heavy(link) or atk_fam == "tiger") else "hit_cut", pos)
						else:
							play_cue("hit_blunt", pos)

	if outcome != "guard_break" and bool(report.get("guard_broken", false)):
		play_cue("guard_break", pos)

	var limb_rep: Variant = report.get("limb_report")
	if limb_rep is Dictionary and bool((limb_rep as Dictionary).get("severed", false)):
		play_cue("sever_limb", pos)
	elif atk_key == "gun_shot" and String(link.get("attacker_followup", "")) == "reload_kneel":
		_clock += 0.12
		play_cue("gun_reload", _fighter_pos(ex.get("attacker")))


# ---- Cue Playback & Deterministic Variant / Pitch / Gain Selection ----

static func _unit_hash(seed_in: int, id_h: int, play_n: int, salt: int) -> float:
	var x: int = (seed_in ^ (id_h * 0x9E3779B1) ^ (play_n * 0x85EBCA6B) ^ (salt * 0xC2B2AE35)) & 0xFFFFFFFF
	x = ((x ^ (x >> 16)) * 0x7FEB352D) & 0xFFFFFFFF
	x = ((x ^ (x >> 15)) * 0x846CA68B) & 0xFFFFFFFF
	x = (x ^ (x >> 16)) & 0xFFFFFFFF
	return float(x) / 4294967296.0


func _acquire_player() -> AudioStreamPlayer3D:
	_ensure_pool()
	for i in _players.size():
		var idx := (_pool_cursor + i) % _players.size()
		if not _players[idx].playing:
			_pool_cursor = (idx + 1) % _players.size()
			return _players[idx]
	var fallback := _players[_pool_cursor % _players.size()]
	_pool_cursor = (_pool_cursor + 1) % _players.size()
	return fallback


func play_cue(cue_key: String, world_pos: Variant = null) -> Dictionary:
	if not enabled or not cues.has(cue_key):
		return {}
	var cue: Dictionary = cues[cue_key]
	var variants: Array = cue["variants"]
	if variants.is_empty():
		return {}

	var st: Dictionary = _cue_states[cue_key]
	# voices whose clip has played out free their slot (KCue.done), as the lab's host does when a voice ends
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
	var fx: Dictionary = f["fx"]
	var semitones := float(f["pitch"])
	var fx_speed := float(fx.get("speed", 1.0)) if fx.has("speed") else 1.0
	var pitch_scale := clampf(pow(2.0, semitones / 12.0) * fx_speed, 0.25, 3.0)
	var vol_db := linear_to_db(float(f["gain"]))
	var start_offset := maxf(0.0, float(f["start"]))
	var short_id := String(v["short_id"])

	var player := _acquire_player()
	var stream: AudioStreamMP3 = streams.get(short_id) as AudioStreamMP3
	var length := maxf(0.0, (stream.get_length() if stream != null else 0.0) - start_offset)
	if float(f["end"]) > start_offset:
		length = minf(length, float(f["end"]) - start_offset)
	ends.append(_clock + length / pitch_scale)
	if stream != null:
		var bus_name := String(cue["bus"])
		player.bus = KAudioBuses.resolve(bus_name)
		player.stream = stream
		player.pitch_scale = pitch_scale
		player.volume_db = vol_db
		player.unit_size = float(cue["distance_min"])
		player.max_distance = float(cue["distance_max"])
		if world_pos is Vector3:
			if player.is_inside_tree():
				player.global_position = world_pos as Vector3
			else:
				player.position = world_pos as Vector3
		if player.is_inside_tree():
			player.play(start_offset)

	var info := {
		"cue": cue_key,
		"id": String(cue["id"]),
		"clip": short_id,
		"variant": pick,
		"semitones": semitones,
		"gain": float(f["gain"]),
		"pitch_scale": pitch_scale,
		"volume_db": vol_db,
		"start_offset": start_offset,
		"has_stream": stream != null,
	}
	last_played_cue = cue_key
	last_played_info = info
	cue_history.append(cue_key)
	if cue_history.size() > 64:
		cue_history.pop_front()
	cue_played.emit(cue_key, info)
	return info
