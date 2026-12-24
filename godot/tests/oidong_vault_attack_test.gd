extends SceneTree
# What the vault's seven creatures show as they fight (oidong/ov_monastery_vault.gd, update()), by the engine's own frames: all seven let loose
# round one player. A cast from further off than their reach shows as `xp_rift_cast` while they keep coming on (their gait, played in the same
# frame, used to hide it); they get there with an attack, and between attacks they stand in idle (they used to run or walk on the spot).
#   python3 tools/harness.py lock --lane auto --stall 60 --desc "vault attacks" -- godot --headless --fixed-fps 30 --path godot --script res://tests/oidong_vault_attack_test.gd
# Needs the man's and the woman's pieces (data/characters/pieces/mpfb_male, mpfb_female), the creatures' garments and the glaive with them.
const Vault := preload("res://oidong/ov_monastery_vault.gd")
const FAR := 14.0                        # m from each creature to the player when the seal breaks
const BACK := 6.0                        # m they are set back later on
const SLACK := 0.07                      # s: two frames
enum {T, CLIP, GOES, CAST, OFF}          # a frame of a film: the time, the clip shown, went on in it, cast in it, metres to the player
var bad := 0


# the monastery: it steps its vault once a frame, as oidong.gd does by way of ov_monastery.gd
class Monastery extends Node3D:
	var vault := Vault.new()
	var player := Vector3.ZERO
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		vault.update(dt, player)


func ok(what: String, good: bool, more := "") -> void:
	print(("ok   " if good else "FAIL ") + what + ("  (%s)" % more if more != "" else ""))
	if not good:
		bad += 1


func _initialize() -> void:
	_run()


# `secs` of the vault, a film of each creature (by its id) with a frame to every update(); a cast is told by its cooldown, begun again
func _film(m: Monastery, secs: float) -> Dictionary:
	var ents := m.vault.entities
	var films := {}
	for e: Dictionary in ents:
		films[e["id"]] = []
	var end := m.t + secs
	while m.t < end:
		var was := ents.map(func(e: Dictionary) -> Array: return [(e["node"] as Node3D).position, float(e["ability_cd_rem"])])
		await process_frame
		for i in ents.size():
			var at := (ents[i]["node"] as Node3D).position
			films[ents[i]["id"]].append([m.t, String((ents[i]["fig"] as KCharFigure).player.current_animation), at != was[i][0],
				float(ents[i]["ability_cd_rem"]) > was[i][1], at.distance_to(m.player)])
	return films


# a film told: every clip in turn, and the second of the film it began in
func _told(film: Array) -> String:
	var out := PackedStringArray()
	var was := ""
	for f: Array in film:
		var now: String = f[CLIP] + ("" if f[GOES] else " standing")
		if now != was:
			out.append("%s %.2f" % [now, f[T] - film[0][T]])
			was = now
	return ", ".join(out)


# `clip` shows from `t0` to `t1`
func _shows(film: Array, clip: String, t0: float, t1: float) -> bool:
	return film.all(func(f: Array) -> bool: return f[T] < t0 or f[T] > t1 - SLACK or f[CLIP] == clip)


func _long(e: Dictionary, clip: String) -> float:
	var fig := e["fig"] as KCharFigure
	return fig.player.get_animation(clip).length / fig.cadence


# a creature's first film, up to half a second after its second attack, and the film of it set back
func _fight(e: Dictionary, film: Array, again: Array) -> void:
	var gait := str(e["gait"])
	var swing := _long(e, "attack")
	var stands := film.filter(func(f: Array) -> bool: return not f[GOES])
	var far := film.filter(func(f: Array) -> bool: return f[CAST] and f[GOES])
	var near := film.filter(func(f: Array) -> bool: return f[CAST] and not f[GOES])
	if stands.is_empty() or far.is_empty() or near.is_empty():
		ok("%s casts on its way to the player and again within reach" % e["id"], false, _told(film))
		return
	var there: float = stands[0][T]
	var t1: float = far[0][T]
	var t2: float = near[0][T]
	var cast_ends := minf(t1 + _long(e, "xp_rift_cast"), there)
	film = film.filter(func(f: Array) -> bool: return f[T] <= t2 + swing + 0.5)
	ok("%s casts from %.1f m off: its rift cast shows as it comes on" % [e["id"], far[0][OFF]], _shows(film, "xp_rift_cast", t1, cast_ends), _told(film))
	ok("  it comes on no slower for that", absf(there - film[0][T] - (FAR - float(e["attack_range"])) / float(e["move_speed"])) < SLACK
		and film.all(func(f: Array) -> bool: return f[GOES] == (f[T] < there)), "there in %.2f s" % (there - film[0][T]))
	ok("  it gets there with an attack", _shows(film, "attack", there, there + swing))
	var rest := film
	for s: Array in [[t1, cast_ends], [there, there + swing], [t2, t2 + swing]]:
		rest = rest.filter(func(f: Array) -> bool: return f[T] < s[0] or f[T] > s[1] + SLACK)
	ok("  it stands in idle between its attacks", _shows(film, "attack", t2, t2 + swing)
		and rest.all(func(f: Array) -> bool: return f[CLIP] == (gait if f[GOES] else "idle")))
	stands = again.filter(func(f: Array) -> bool: return not f[GOES])
	ok("  set back, it comes on in its %s, after the seal has held it on the way too, and gets there with an attack" % gait, not stands.is_empty()
		and again.all(func(f: Array) -> bool: return not f[GOES] or f[CLIP] == gait) and _shows(again, "attack", stands[0][T], stands[0][T] + swing), _told(again))


func _run() -> void:
	await process_frame
	var m := Monastery.new()
	root.add_child(m)
	m.vault.build(m)
	var ents := m.vault.entities
	ok("the seven stand in their niches", ents.size() == 7, "%d" % ents.size())
	var secs := 0.0
	for e: Dictionary in ents: # out of their niches, into a ring round the player
		var n := e["node"] as Node3D
		m.player = Vector3(Vault.HALL_C.x, n.position.y, Vault.HALL_C.z)
		n.position = m.player + m.player.direction_to(n.position) * FAR
		secs = maxf(secs, maxf(0.0, FAR - float(e["ability"]["range"])) / float(e["move_speed"]) + float(e["ability"]["cd"]) + _long(e, "attack") + 0.5)
	m.vault.set_procrastinator_intact(false)
	var films: Dictionary = await _film(m, secs)
	secs = 0.0
	for e: Dictionary in ents: # set back, with no cast to come before they get there; the seal holds them for a moment on the way
		var n := e["node"] as Node3D
		n.position += m.player.direction_to(n.position) * BACK
		e["ability_cd_rem"] = float(e["ability"]["cd"])
		secs = maxf(secs, BACK / float(e["move_speed"]) + _long(e, "attack"))
	var again: Dictionary = await _film(m, 0.4)
	m.vault.set_procrastinator_intact(true)
	await _film(m, 0.2)
	m.vault.set_procrastinator_intact(false)
	var on: Dictionary = await _film(m, secs)
	for e: Dictionary in ents:
		_fight(e, films[e["id"]], again[e["id"]] + on[e["id"]])
	m.free()
	print("oidong_vault_attack_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
