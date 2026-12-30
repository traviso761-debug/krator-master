extends Node3D
## THE SOUND OF THE SANCTUM. No recording is played: every sound is made here, by a worker, while one walks the first steps.
## A room has three things. Its ROOM is a reverb (how long, how dull, how much of it comes back): the Throat gives back everything, the
## Quiet nothing. Its BEDS are two or three loops held under everything at a level. And what happens in it is struck once, where it happens
## (`host.sound(name, at, k)`): a door, the lift, a bell. The walker's own feet are heard on what he walks on, in that room: it is they,
## more than anything drawn, that tell him how big a place is. Where there are people the murmur follows their number, and at the two
## Stillnesses of the day it stops.
## Off with --fx-off=sn_sound. Nothing is made under the Dummy driver (tests, shots); `make(name)` is what the test listens to.

const Workers := preload("res://krator/kworkers.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const RATE := 22050
const LOW := 11025                 # beds with nothing above 4 kHz in them

## (how long and how much is the plan's own `rev`) [damping, predelay ms], {bed: dB}, the floor
const ROOMS := {
	"gate": [[0.60, 45.0], {"wind": -13.0, "murmur": -27.0}, "stone"],
	"petitions": [[0.35, 70.0], {"air": -22.0, "murmur": -15.0}, "stone"],
	"register": [[0.62, 20.0], {"keys": -17.0, "tubes": -20.0, "air": -26.0}, "wood"],
	"undercroft": [[0.25, 60.0], {"hum": -18.0, "water": -20.0}, "stone"],
	"throat": [[0.18, 90.0], {"hum": -23.0, "air": -19.0}, "stone"],
	"roll": [[0.52, 40.0], {"air": -23.0, "glass": -34.0, "murmur": -31.0}, "stone"],
	"well": [[0.46, 80.0], {"murmur": -14.0, "leaves": -23.0, "wind": -29.0}, "stone"],
	"refuge": [[0.50, 20.0], {"breath": -17.0, "hum": -27.0}, "stone"],
	"house": [[0.50, 34.0], {"water": -19.0, "clock": -28.0, "air": -26.0}, "stone"],
	"suite_kept": [[0.72, 20.0], {"clock": -21.0, "air": -30.0}, "soft"],
	"suite_held": [[0.60, 20.0], {"air": -25.0, "clock": -26.0}, "soft"],
	"gallery": [[0.34, 50.0], {"air": -22.0, "glass": -31.0}, "stone"],
	"lastlight": [[0.18, 80.0], {"glass": -21.0, "air": -25.0}, "stone"],
	"quiet": [[0.96, 20.0], {"breath": -22.0}, "soft"],
	"roof": [[0.90, 20.0], {"wind": -13.0, "leaves": -34.0}, "gravel"],
}
const BEDS := ["air", "murmur", "wind", "water", "hum", "keys", "tubes", "clock", "glass", "leaves", "breath"]
const CUES := ["step.stone.0", "step.stone.1", "step.stone.2", "step.soft.0", "step.soft.1", "step.wood.0", "step.wood.1", "step.gravel.0", "step.gravel.1", "door", "cloth", "chime",
	"lift_go", "lift_stop", "bell", "scan", "hiss", "capsule", "choir", "paper", "wood", "take"]
const STRIDE := 0.74

## another house with this one's machinery says these in its _init (black_ninth/bn_audio.gd), and overrides `made` and `level`
var its_rooms: Dictionary = ROOMS
var its_beds: Array = BEDS
var its_cues: Array = CUES
var its_plan: GDScript = Plan

var host: Node
var on := false
var stats := {"made": 0, "ms": 0, "cues": {}}
var _bed := {}                     # name -> AudioStreamPlayer
var _want := {}                    # name -> dB it is going to
var _streams := {}                 # name -> AudioStreamWAV
var _done: Array = []              # made by the worker, not yet taken
var _mx := Mutex.new()
var _task := -1
var _rev: AudioEffectReverb
var _bus := -1
var _room := [0.5, 0.5, 0.2, 20.0]
var _pool: Array = []
var _next := 0
var _foot: AudioStreamPlayer
var _gone := 0.0
var _was := Vector3.INF
var _floor := "stone"
var _heads := 0.0                  # people near enough to be heard, smoothed
var _heads_t := 0.0
var _still := false
var _n := 0


func setup(h: Node) -> void:
	host = h
	name = "Sound"
	on = KFxSwitch.on("sn_sound") and AudioServer.get_driver_name() != "Dummy" and DisplayServer.get_name() != "headless"
	if not on:
		set_process(false)
		return
	_bus = AudioServer.get_bus_index("SanctumRoom")
	if _bus < 0:
		_bus = AudioServer.bus_count
		AudioServer.add_bus(_bus)
		AudioServer.set_bus_name(_bus, "SanctumRoom")
		_rev = AudioEffectReverb.new()
		_rev.hipass = 0.08
		_rev.spread = 1.0
		AudioServer.add_bus_effect(_bus, _rev)
	else:
		_rev = AudioServer.get_bus_effect(_bus, 0) as AudioEffectReverb
	for i in 10:
		var p := AudioStreamPlayer3D.new()
		p.bus = "SanctumRoom"
		p.unit_size = 9.0
		p.max_distance = 90.0
		add_child(p)
		_pool.append(p)
	_foot = AudioStreamPlayer.new()
	_foot.bus = "SanctumRoom"
	add_child(_foot)
	_task = WorkerThreadPool.add_task(_work, false, "the Sanctum's sound")


func _exit_tree() -> void:
	if _task >= 0:
		Workers.join(_task, "sanctum sound")
		_task = -1


func _work() -> void:
	var t0 := Time.get_ticks_msec()
	for n: String in its_cues + its_beds:
		var w := made(n)
		_mx.lock()
		_done.append([n, w])
		_mx.unlock()
		if Workers.cancelled():
			break
	_mx.lock()
	_done.append(["", Time.get_ticks_msec() - t0])      # (how long it took, handed over like the rest: `stats` is the main thread's)
	_mx.unlock()


## a sound by its name (in the worker), and how loud a bed is just now, of the dB its room gives it
func made(n: String) -> AudioStreamWAV:
	return make(n)


func level(_n: String, to: float) -> float:
	return to


## the room one is in now
func enter(id: String) -> void:
	var r: Array = its_rooms.get(id, [])
	if r.is_empty():
		return
	var rev: Array = ((its_plan.get("ZONES") as Dictionary)[id] as Dictionary).get("rev", [0.4, 0.15])
	_want = (r[1] as Dictionary).duplicate()
	_floor = r[2]
	_room = [rev[0], r[0][0], rev[1], r[0][1]]


## something happens at a place in the world, k loud (1: as it is)
func cue(n: String, at: Vector3, k := 1.0, pitch := 1.0) -> void:
	stats["cues"][n] = int((stats["cues"] as Dictionary).get(n, 0)) + 1
	if not on or not _streams.has(n):
		return
	var p: AudioStreamPlayer3D = _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = _streams[n]
	p.global_position = at
	p.volume_db = linear_to_db(clampf(k, 0.02, 2.0)) - 7.0
	p.pitch_scale = pitch
	p.play()


func _process(dt: float) -> void:
	_mx.lock()
	var got := _done
	_done = []
	_mx.unlock()
	for q: Array in got:
		if q[0] == "":
			stats["ms"] = q[1]
			continue
		_streams[q[0]] = q[1]
		stats["made"] = int(stats["made"]) + 1
		if q[0] in its_beds:
			var p := AudioStreamPlayer.new()
			p.stream = q[1]
			p.volume_db = -80.0
			add_child(p)
			p.play()
			_bed[q[0]] = p
	# the room comes to meet one: a second or so from one to the next
	var k := clampf(dt * 1.8, 0.0, 1.0)
	_rev.room_size = lerpf(_rev.room_size, float(_room[0]), k)
	_rev.damping = lerpf(_rev.damping, float(_room[1]), k)
	_rev.wet = lerpf(_rev.wet, float(_room[2]), k)
	_rev.dry = 0.9
	if absf(_rev.predelay_msec - float(_room[3])) > 1.0:
		_rev.predelay_msec = float(_room[3])
	_hear_people(dt)
	for n: String in _bed:
		var p: AudioStreamPlayer = _bed[n]
		var to := level(n, float(_want.get(n, -80.0)))
		if n == "murmur" and to > -79.0:
			to = -80.0 if _still or _heads < 0.5 else to + clampf(8.0 * log(_heads / 24.0) / log(10.0), -16.0, 5.0)
		# (levels go by loudness, not by numbers: straight up from nothing would be all in the last tenth)
		var a := db_to_linear(p.volume_db)
		a = lerpf(a, db_to_linear(to), clampf(dt * (0.9 if to > p.volume_db else 1.5), 0.0, 1.0))
		p.volume_db = maxf(-80.0, linear_to_db(maxf(a, 1e-5)))
	_feet()


func _hear_people(dt: float) -> void:
	_heads_t -= dt
	if _heads_t > 0.0:
		return
	_heads_t = 0.4
	var sim: Variant = host.get("sim")
	if sim == null:
		return
	var eye: Vector3 = (host.get("cam") as Camera3D).global_position
	var n := 0.0
	for c: Dictionary in sim.get("citizens"):
		var d := ((sim.call("citizen_pos", c) as Dictionary)["pos3"] as Vector3).distance_squared_to(eye)
		if d < 1600.0 and not str(c["act"]) in ["SLEEP", "READ", "LEAN"]:
			n += 1.0 if d < 400.0 else 0.5
	_heads = lerpf(_heads, n, 0.4)
	var still := float(sim.get("clock_min")) < float(sim.get("still_until"))
	if still and not _still:
		cue("chime", eye + Vector3(0, 6, 0), 1.3)
	_still = still


func _feet() -> void:
	if not bool(host.get("walk_mode")):
		_was = Vector3.INF
		return
	var p: Vector3 = (host.get("walker") as Node3D).global_position
	if _was == Vector3.INF or p.distance_to(_was) > 2.0:
		_was = p
		return
	_gone += Vector2(p.x - _was.x, p.z - _was.z).length()
	_was = p
	if _gone < STRIDE:
		return
	_gone = 0.0
	_n += 1
	var fam := _floor
	var c := {"stone": 3}.get(fam, 2) as int
	var nm := "step.%s.%d" % [fam, (_n * 2 + _n / 5) % c]
	if _streams.has(nm):
		_foot.stream = _streams[nm]
		_foot.volume_db = -17.0 + 2.0 * sin(float(_n) * 2.3)
		_foot.pitch_scale = 1.0 + 0.05 * sin(float(_n) * 1.7)
		_foot.play()


# ================================================================================================================ the making of it
static func make(n: String) -> AudioStreamWAV:
	var g := RandomNumberGenerator.new()
	g.seed = hash("sanctum sound " + n)
	match n:
		"air": return _wav(_air(g), LOW, true)
		"wind": return _wav(_wind(g), LOW, true)
		"murmur": return _wav(_murmur(g), LOW, true)
		"hum": return _wav(_hum(), LOW, true)
		"breath": return _wav(_breath(g), LOW, true)
		"water": return _wav(_water(g), RATE, true)
		"keys": return _wav(_keys(g), RATE, true)
		"tubes": return _wav(_tubes(g), LOW, true)
		"clock": return _wav(_clock(g), RATE, true)
		"glass": return _wav(_glass(), LOW, true)
		"leaves": return _wav(_leaves(g), RATE, true)
		"door": return _wav(_door(g), RATE)
		"cloth": return _wav(_cloth(g), RATE)
		"chime": return _wav(_struck([[196.0, 1.0, 5.0], [392.8, 0.5, 4.0], [588.0, 0.32, 3.0], [1043.0, 0.18, 1.6], [1571.0, 0.08, 0.9]], 6.0, 0.6), RATE)
		"bell": return _wav(_struck([[1318.0, 1.0, 1.0], [2794.0, 0.5, 0.6], [4186.0, 0.25, 0.35]], 1.6, 0.4), RATE)
		"lift_go": return _wav(_lift(g, true), RATE)
		"lift_stop": return _wav(_lift(g, false), RATE)
		"scan": return _wav(_scan(), RATE)
		"hiss": return _wav(_hiss(g, 1.6, 0.5), RATE)
		"capsule": return _wav(_capsule(g), RATE)
		"choir": return _wav(_choir(g), RATE)
		"paper": return _wav(_paper(g), RATE)
		"wood": return _wav(_drawer(g), RATE)
		"take": return _wav(_taken(g), RATE)
	if n.begins_with("step."):
		return _wav(_step(g, n.get_slice(".", 1)), RATE)
	return null


static func _wav(s: PackedFloat32Array, rate: int, loop := false) -> AudioStreamWAV:
	if loop:
		# the last half second is laid over the first, so that the end runs into the beginning
		var f := mini(rate / 2, s.size() / 4)
		var n := s.size() - f
		for i in f:
			var t := float(i) / f
			s[i] = s[i] * sqrt(t) + s[n + i] * sqrt(1.0 - t)
		s.resize(n)
	var pk := 1e-6
	for v in s:
		pk = maxf(pk, absf(v))
	var k := 0.82 / pk * 32767.0
	var b := PackedByteArray()
	b.resize(s.size() * 2)
	for i in s.size():
		b.encode_s16(i * 2, int(s[i] * k))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = b
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = s.size()
	return w


static func _buf(sec: float, rate: int) -> PackedFloat32Array:
	var s := PackedFloat32Array()
	s.resize(int(sec * rate))
	return s


## noise through one pole down (hz) and, if low > 0, one up
static func _noise(g: RandomNumberGenerator, n: int, rate: int, hz: float, low := 0.0) -> PackedFloat32Array:
	var s := PackedFloat32Array()
	s.resize(n)
	var a := 1.0 - exp(-TAU * hz / rate)
	var b := 1.0 - exp(-TAU * low / rate)
	var y := 0.0
	var y2 := 0.0
	var z := 0.0
	for i in n:
		y += a * (g.randf() * 2.0 - 1.0 - y)
		y2 += a * (y - y2)
		z += b * (y2 - z)
		s[i] = y2 - z
	return s


## a sheet picked up: it takes the air twice, and crackles where it bends
static func _paper(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(0.62 * RATE)
	var s := _noise(g, n, RATE, 5200.0, 900.0)
	var crisp := 0.0
	for i in n:
		var t := float(i) / RATE
		var e := exp(-pow((t - 0.09) / 0.050, 2.0)) + 0.62 * exp(-pow((t - 0.31) / 0.085, 2.0))
		if g.randf() < 0.0035:
			crisp = g.randf_range(-1.0, 1.0)
		crisp *= 0.90
		s[i] = (s[i] * 0.8 + crisp * 0.32) * e
	return s


## a drawer, or a lid: wood runs on wood, and stops
static func _drawer(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(0.72 * RATE)
	var run := _noise(g, n, RATE, 900.0, 160.0)
	var s := _buf(0.72, RATE)
	for i in n:
		var t := float(i) / RATE
		var slide := smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.30, 0.42, t)) * (0.75 + 0.25 * sin(TAU * 31.0 * t + 2.0 * sin(TAU * 4.0 * t)))
		var q := maxf(t - 0.40, 0.0)
		var stop := (sin(TAU * 148.0 * q) + 0.6 * sin(TAU * 263.0 * q) + 0.3 * sin(TAU * 611.0 * q)) * exp(-q * 30.0) * (1.0 if t > 0.40 else 0.0)
		s[i] = run[i] * slide * 0.9 + stop * 0.34
	return s


## something small lifted off stone or wood, and the cloth it goes into
static func _taken(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(0.42 * RATE)
	var s := _noise(g, n, RATE, 2400.0, 300.0)
	for i in n:
		var t := float(i) / RATE
		var tick := (sin(TAU * 1240.0 * t) + 0.5 * sin(TAU * 2130.0 * t)) * exp(-t * 95.0)
		s[i] = s[i] * 0.55 * exp(-pow((t - 0.20) / 0.075, 2.0)) + tick * 0.22
	return s


## a big room with nobody speaking in it
static func _air(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _noise(g, int(9.0 * LOW), LOW, 190.0, 30.0)
	for i in s.size():
		s[i] *= 0.8 + 0.2 * sin(TAU * i / LOW / 4.25)
	return s


static func _wind(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(12.0 * LOW)
	var lo := _noise(g, n, LOW, 260.0, 40.0)
	var hi := _noise(g, n, LOW, 1300.0, 500.0)
	for i in n:
		var t := float(i) / LOW
		var gust := 0.45 + 0.30 * sin(TAU * t / 5.75) + 0.25 * sin(TAU * t / 3.83 + 1.1)
		lo[i] = lo[i] * (0.5 + 0.6 * gust) + hi[i] * gust * gust * 0.55
	return lo


## people talking low, none of whom can be made out: sixteen throats, each a buzz through two mouths' shapes that change with the syllable
static func _murmur(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(10.0 * LOW)
	var out := PackedFloat32Array()
	out.resize(n)
	for v in 16:
		var f0 := g.randf_range(84.0, 200.0)
		var far := g.randf_range(0.25, 1.0)
		var i := int(g.randf() * LOW)
		var ph := 0.0
		var y1 := 0.0
		var y2 := 0.0
		var u1 := 0.0
		var u2 := 0.0
		while i < n:
			# a phrase of a few syllables, then a breath
			for q in g.randi_range(3, 9):
				var len := int(g.randf_range(0.11, 0.26) * LOW)
				var fa := g.randf_range(280.0, 720.0)
				var fb := g.randf_range(850.0, 1900.0)
				var amp := g.randf_range(0.4, 1.0) * far
				var bend := g.randf_range(-0.10, 0.06)
				var ca := 2.0 * 0.965 * cos(TAU * fa / LOW)
				var cb := 2.0 * 0.945 * cos(TAU * fb / LOW)
				for j in mini(len, n - i):
					var t := float(j) / len
					ph += f0 * (1.0 + bend * t) / LOW
					if ph > 1.0:
						ph -= 1.0
					var x := (ph * 2.0 - 1.0) * sin(PI * t) * amp
					var a := x + ca * y1 - 0.9312 * y2
					y2 = y1
					y1 = a
					var b := x + cb * u1 - 0.893 * u2
					u2 = u1
					u1 = b
					out[i + j] += a * 0.05 + b * 0.028
				i += len
				if i >= n:
					break
			i += int(g.randf_range(0.3, 1.9) * LOW)
	return out


static func _hum() -> PackedFloat32Array:
	var s := _buf(8.0, LOW)
	for i in s.size():
		var t := float(i) / LOW
		s[i] = (sin(TAU * 50.0 * t) + 0.5 * sin(TAU * 100.25 * t) + 0.22 * sin(TAU * 150.5 * t) + 0.10 * sin(TAU * 301.0 * t)) * (0.85 + 0.15 * sin(TAU * t / 4.0))
	return s


## the walls breathe in, and out, and there is a while before they breathe in
static func _breath(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(9.5 * LOW)
	var a := _noise(g, n, LOW, 620.0, 160.0)
	var b := _noise(g, n, LOW, 340.0, 60.0)
	for i in n:
		var t := fposmod(float(i) / LOW, 9.0)
		var up := smoothstep(0.0, 1.9, t) * smoothstep(3.1, 2.5, t)
		var dn := smoothstep(3.2, 3.9, t) * smoothstep(7.4, 4.4, t)
		a[i] = a[i] * up * 0.8 + b[i] * dn * 1.6
	return a


static func _add(s: PackedFloat32Array, at: int, f: float, amp: float, dec: float, rate: int, rise := 0.0) -> void:
	var n := mini(int(dec * 6.0 * rate), s.size() - at)
	for i in n:
		var t := float(i) / rate
		s[at + i] += amp * sin(TAU * (f * t + 0.5 * rise * t * t)) * exp(-t / dec) * minf(1.0, t * 900.0)


## a thread of water falling into still water a few metres off
static func _water(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(8.0 * RATE)
	var s := _noise(g, n, RATE, 2600.0, 700.0)
	for i in n:
		s[i] *= 0.10
	for q in 420:
		_add(s, int(g.randf() * (n - 1)), g.randf_range(480.0, 2100.0), g.randf_range(0.01, 0.06), g.randf_range(0.006, 0.026), RATE, g.randf_range(0.0, 9000.0))
	return s


## forty clerks: beads on wires, a stamp, a drawer
static func _keys(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(9.0 * RATE)
	var s := _buf(9.0, RATE)
	var i := 0
	while i < n:
		var at := i
		for q in g.randi_range(2, 7):       # a run of beads under one hand
			_add(s, mini(at, n - 1), g.randf_range(1900.0, 3400.0), g.randf_range(0.04, 0.16), 0.004, RATE)
			at += int(g.randf_range(0.05, 0.11) * RATE)
		i += int(g.randf_range(0.06, 0.42) * RATE)
	for q in 5:
		var at := int(g.randf() * (n - 4000))
		_add(s, at, 118.0, 0.30, 0.035, RATE, -300.0)
		_add(s, at, 410.0, 0.10, 0.012, RATE)
	return s


static func _tubes(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(11.0 * LOW)
	var s := _noise(g, n, LOW, 900.0, 220.0)
	var hits := [[0.8, 1.7], [4.2, 1.2], [7.4, 2.1]]
	for i in n:
		var t := float(i) / LOW
		var e := 0.03
		for h: Array in hits:
			var u: float = (t - float(h[0])) / float(h[1])
			if u > 0.0 and u < 1.0:
				e += sin(PI * u) * sin(PI * u) * (0.6 + 0.4 * u)
		s[i] *= e
	for h: Array in hits:                  # each lands in its basket
		_add(s, int((float(h[0]) + float(h[1])) * LOW), 210.0, 0.16, 0.03, LOW)
	return s


static func _clock(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(8.5, RATE)
	for i in 8:
		var at := i * RATE + 200
		var f := 1480.0 if i % 2 == 0 else 1180.0
		_add(s, at, f, 0.6, 0.006, RATE)
		_add(s, at, 320.0, 0.35, 0.012, RATE)
		_add(s, at + 380 + g.randi() % 40, f * 1.6, 0.18, 0.004, RATE)
	return s


## a wet finger on the rim of something very large
static func _glass() -> PackedFloat32Array:
	var s := _buf(12.5, LOW)
	for i in s.size():
		var t := float(i) / LOW
		var a := 0.55 + 0.45 * sin(TAU * t / 6.0)
		var b := 0.55 + 0.45 * sin(TAU * t / 4.0 + 2.0)
		s[i] = sin(TAU * 293.75 * t) * a + 0.7 * sin(TAU * 440.5 * t) * b + 0.35 * sin(TAU * 587.0 * t) * (1.0 - a * 0.7) + 0.2 * sin(TAU * 881.0 * t) * a * b
	return s


## the Sunfall's leaves of alabaster, touching
static func _leaves(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(11.0 * RATE)
	var s := _buf(11.0, RATE)
	for q in 26:
		var at := int(g.randf() * (n - 1))
		var f: float = [1046.5, 1174.7, 1396.9, 1568.0, 1760.0, 2093.0][g.randi() % 6] * g.randf_range(0.994, 1.006)
		var a := g.randf_range(0.05, 0.3)
		_add(s, at, f, a, g.randf_range(0.25, 0.8), RATE)
		_add(s, at, f * 2.76, a * 0.4, 0.12, RATE)
	return s


static func _struck(parts: Array, sec: float, soft: float) -> PackedFloat32Array:
	var s := _buf(sec, RATE)
	for i in s.size():
		var t := float(i) / RATE
		var v := 0.0
		for p: Array in parts:
			v += float(p[1]) * exp(-t / float(p[2]) * 3.0) * (sin(TAU * float(p[0]) * t) + 0.35 * sin(TAU * float(p[0]) * 1.0023 * t))
		s[i] = v * minf(1.0, t / (0.002 + 0.01 * soft)) * smoothstep(sec, sec - 0.25, t)
	return s


## bronze on rollers, and the stop at the end of it
static func _door(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(1.9 * RATE)
	var s := _noise(g, n, RATE, 210.0, 45.0)
	for i in n:
		var t := float(i) / RATE
		s[i] *= 2.6 * smoothstep(0.0, 0.25, t) * smoothstep(1.35, 1.05, t) * (0.75 + 0.25 * sin(TAU * 11.0 * t))
	_add(s, int(1.22 * RATE), 74.0, 0.9, 0.10, RATE)
	_add(s, int(1.22 * RATE), 233.0, 0.25, 0.05, RATE)
	_add(s, int(0.02 * RATE), 640.0, 0.10, 0.015, RATE)
	return s


static func _cloth(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _noise(g, int(0.9 * RATE), RATE, 3200.0, 900.0)
	for i in s.size():
		var t := float(i) / s.size()
		s[i] *= sin(PI * t) * (0.6 + 0.4 * sin(t * 31.0))
	return s


static func _lift(g: RandomNumberGenerator, go: bool) -> PackedFloat32Array:
	var sec := 2.6 if go else 1.8
	var n := int(sec * RATE)
	var s := _noise(g, n, RATE, 160.0, 30.0)
	var ph := 0.0
	for i in n:
		var t := float(i) / RATE
		var k := smoothstep(0.1, 1.6, t) if go else smoothstep(0.9, 0.0, t)
		ph += (38.0 + 46.0 * k) / RATE
		var e := (smoothstep(0.0, 0.6, t) * smoothstep(sec, sec - 0.7, t)) if go else smoothstep(1.0, 0.7, t)
		s[i] = s[i] * e * 1.6 + 0.35 * e * (sin(TAU * ph) + 0.4 * sin(TAU * ph * 2.0))
	var at := int((0.06 if go else 0.92) * RATE)
	_add(s, at, 96.0, 0.9, 0.09, RATE)
	_add(s, at, 520.0, 0.25, 0.03, RATE)
	if not go:
		_add(s, at + 2600, 784.0, 0.22, 0.22, RATE)
	return s


static func _scan() -> PackedFloat32Array:
	var s := _buf(1.7, RATE)
	var ph := 0.0
	for i in s.size():
		var t := float(i) / RATE
		ph += lerpf(420.0, 660.0, 0.5 - 0.5 * cos(TAU * t / 1.7)) / RATE
		s[i] = (sin(TAU * ph) + 0.3 * sin(TAU * ph * 1.5)) * sin(PI * t / 1.7) * (0.8 + 0.2 * sin(TAU * 24.0 * t))
	return s


static func _hiss(g: RandomNumberGenerator, sec: float, fall: float) -> PackedFloat32Array:
	var s := _noise(g, int(sec * RATE), RATE, 5200.0, 1800.0)
	for i in s.size():
		var t := float(i) / RATE
		s[i] *= minf(1.0, t * 30.0) * exp(-t / fall) * smoothstep(sec, sec - 0.2, t)
	return s


static func _capsule(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(1.8 * RATE)
	var s := _noise(g, n, RATE, 1500.0, 300.0)
	for i in n:
		var t := float(i) / RATE
		s[i] *= 1.8 * smoothstep(0.0, 0.9, t) * smoothstep(1.02, 0.96, t)
	for q in 5:
		_add(s, int((1.0 + 0.085 * q * (1.0 - 0.09 * q)) * RATE), 640.0 + 130.0 * (q % 2), 0.5 / (1.0 + q), 0.02, RATE)
	return s


## twenty-four mirrors turning on their yokes, not quite together
static func _choir(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(4.5 * RATE)
	var s := _noise(g, n, RATE, 140.0, 35.0)
	for i in n:
		var t := float(i) / RATE
		s[i] *= 1.4 * smoothstep(0.0, 0.8, t) * smoothstep(4.4, 3.0, t)
	for q in 24:
		var t := 0.1 + 0.11 * q + g.randf_range(-0.04, 0.04)
		_add(s, int(t * RATE), g.randf_range(700.0, 1250.0), 0.16, 0.05, RATE)
		_add(s, int((t + 1.3) * RATE), g.randf_range(160.0, 240.0), 0.22, 0.05, RATE)
	return s


static func _step(g: RandomNumberGenerator, fam: String) -> PackedFloat32Array:
	var s := _buf(0.34, RATE)
	var n := s.size()
	match fam:
		"stone":
			_add(s, 0, g.randf_range(128.0, 150.0), 0.8, 0.016, RATE, -500.0)
			_add(s, 60, g.randf_range(1500.0, 2100.0), 0.16, 0.003, RATE)
			_add(s, int(g.randf_range(0.075, 0.095) * RATE), g.randf_range(190.0, 230.0), 0.35, 0.010, RATE)
		"wood":
			_add(s, 0, g.randf_range(92.0, 108.0), 0.9, 0.030, RATE, -200.0)
			_add(s, int(0.085 * RATE), g.randf_range(210.0, 260.0), 0.3, 0.016, RATE)
		"soft":
			_add(s, 0, g.randf_range(66.0, 80.0), 0.8, 0.020, RATE, -200.0)
		"gravel":
			for q in 22:
				_add(s, int(g.randf() * 0.16 * RATE), g.randf_range(1400.0, 4200.0), g.randf_range(0.04, 0.2), 0.0025, RATE)
	var h := _noise(g, n, RATE, {"stone": 2400.0, "wood": 1300.0, "soft": 700.0, "gravel": 5200.0}[fam], 200.0)
	for i in n:
		var t := float(i) / RATE
		s[i] += h[i] * {"stone": 0.5, "wood": 0.4, "soft": 1.1, "gravel": 0.8}[fam] * exp(-t / 0.045)
	return s
