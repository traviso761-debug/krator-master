extends SceneTree
# What the vault's seven creatures show as they fight (oidong/ov_monastery_vault.gd, update()), by the engine's own frames. A cast from further
# off than their reach shows its attack clip to the end while they keep coming on (the gait clip, played in the same frame, used to hide it),
# and within reach they stand in idle between their attacks (they used to run or walk on the spot).
#   python3 tools/harness.py lock --lane auto --stall 60 --desc "vault attacks" -- godot --headless --fixed-fps 60 --path godot --script res://tests/oidong_vault_attack_test.gd
# Needs the man's and the woman's pieces (data/characters/pieces/mpfb_male, mpfb_female), the creatures' garments and the glaive with them.
const Vault := preload("res://oidong/ov_monastery_vault.gd")
const FAR := 14.0                        # m from a creature to the player when the seal breaks
const BACK := 6.0                        # m the player steps back later on
const SLACK := 0.04                      # s: two frames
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


# the vault's one creature for `secs`, a frame of the film to each update()
func _film(m: Monastery, secs: float) -> Array:
	var e: Dictionary = m.vault.entities[0]
	var n := e["node"] as Node3D
	var film := []
	var end := m.t + secs
	while m.t < end:
		var at := n.position
		var casts := int(m.vault.stats["ability_casts"])
		await process_frame
		film.append([m.t, String((e["fig"] as KCharFigure).player.current_animation), n.position != at,
			int(m.vault.stats["ability_casts"]) > casts, n.position.distance_to(m.player)])
	return film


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


# the attack clip shows from `t0` on for the whole of its length
func _swings(film: Array, t0: float, long: float) -> bool:
	return film.all(func(f: Array) -> bool: return f[T] < t0 or f[T] > t0 + long - SLACK or f[CLIP] == "attack")


# a creature freed with the player FAR in front of it: it casts on its way to them, and a second time within reach. Then the player steps back,
# the seal holds the creature for a moment as it comes after them, and it reaches them again
func _fight(m: Monastery, e: Dictionary) -> void:
	var n := e["node"] as Node3D
	var fig := e["fig"] as KCharFigure
	var ab: Dictionary = e["ability"]
	var speed := float(e["move_speed"])
	var reach := float(e["attack_range"])
	var gait := str(e["gait"])
	var long := fig.player.get_animation("attack").length / fig.cadence
	m.player = n.position + n.basis.z.normalized() * FAR
	m.vault.set_procrastinator_intact(false)
	var film: Array = await _film(m, maxf(0.0, FAR - float(ab["range"])) / speed + float(ab["cd"]) + long + 0.5)
	var casts := film.filter(func(f: Array) -> bool: return f[CAST])
	var near := film.filter(func(f: Array) -> bool: return f[OFF] <= reach)
	if casts.size() != 2 or near.is_empty():
		ok("%s casts on its way to the player and once more within reach" % e["id"], false, "%d casts; %s" % [casts.size(), _told(film)])
		return
	var t1: float = casts[0][T]
	var t2: float = casts[1][T]
	var there: float = near[0][T]
	ok("%s casts from %.1f m off: its attack shows, to the end" % [e["id"], casts[0][OFF]],
		casts[0][OFF] > reach and _swings(film, t1, long), _told(film))
	ok("  it comes on no slower for that", absf(there - film[0][T] - (FAR - reach) / speed) < SLACK
		and film.all(func(f: Array) -> bool: return f[GOES] == (f[T] <= there)), "within reach in %.2f s" % (there - film[0][T]))
	var rest := film.filter(func(f: Array) -> bool: return f[T] < t1 or (f[T] > t1 + long + SLACK and f[T] < t2) or f[T] > t2 + long + SLACK)
	ok("  within reach it stands in idle between its attacks", _swings(film, t2, long)
		and rest.all(func(f: Array) -> bool: return f[CLIP] == (gait if f[GOES] else "idle")))

	m.player += n.position.direction_to(m.player) * BACK
	film = await _film(m, 0.4)
	m.vault.set_procrastinator_intact(true)
	await _film(m, 0.2)
	m.vault.set_procrastinator_intact(false)
	film += await _film(m, BACK / speed + long)
	ok("  the player steps back: it comes after them in its %s, and again when the seal has held it on the way" % gait,
		film.all(func(f: Array) -> bool: return not f[GOES] or f[CLIP] == gait), _told(film))
	var stands := film.filter(func(f: Array) -> bool: return not f[GOES])
	ok("  it reaches them with an attack", not stands.is_empty() and _swings(film, stands[0][T], long))


func _run() -> void:
	await process_frame
	var m := Monastery.new()
	root.add_child(m)
	m.vault.build(m)
	var ents := m.vault.entities
	ok("the seven stand in their niches", ents.size() == 7, "%d" % ents.size())
	for e: Dictionary in ents:
		m.vault.entities = [e]
		await _fight(m, e)
		m.vault.set_procrastinator_intact(true)
	m.free()
	print("oidong_vault_attack_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
