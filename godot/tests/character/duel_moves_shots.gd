extends SceneTree
## The four Mesh2Motion unarmed moves in a staged duel (data/characters/combat-links.json m2m_*), for the eye. Windowed, GPU:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/character/duel_moves_shots.gd
## The Character Lab's monk-against-monk duel with the auto bout off; each move is begun through the director with the
## outcome forced to a hit, and pictured in its wind-up and at its measured moment of contact. DUEL_SHOT: the path stem;
## DUEL_MOVES: other attack keys, comma separated.
var MOVES: Array = ["m2m_punch_cross", "m2m_kick_side", "m2m_kick_breach", "m2m_kick_spin"]
var lab: Node = null
var f := 0
var mi := -1
var t := 0.0
var hit_t := 0.0
var stage := 0
var wait := 0.0


func _initialize() -> void:
	if OS.get_environment("DUEL_MOVES") != "":
		MOVES = Array(OS.get_environment("DUEL_MOVES").split(","))
	lab = (load("res://character_lab.tscn") as PackedScene).instantiate()
	root.add_child(lab)


func _brains() -> Array:
	var a: Dictionary = lab.get("fighter_a")
	var b: Dictionary = lab.get("fighter_b")
	if a.is_empty() or b.is_empty():
		return []
	return [a["brain"], b["brain"]]


func _process(dt: float) -> bool:
	f += 1
	if f == 12:
		lab.call("switch_studio_tab", "combat")
		lab.call("_ensure_combat_systems")
		lab.call("_apply_combat_preset", "monk_vs_monk")
		lab.set("_auto_bout", false)
	if f < 90:
		return false
	lab.set("_auto_bout", false)
	if OS.get_environment("DUEL_CLOTH") != "":
		for sl: String in ["fighter_a", "fighter_b"]:
			var fd: Dictionary = lab.get(sl)
			if fd.has("fig"):
				(fd["fig"] as Node).set("cloth", OS.get_environment("DUEL_CLOTH") == "1")
	var br := _brains()
	if br.is_empty():
		print("FAIL  the lab has no duel")
		quit(1)
		return true
	var dir: Node = lab.get("combat_director")
	var links: RefCounted = lab.get("combat_links")
	if stage == 0:
		wait += dt
		if wait < 1.6 or not bool((br[0] as Object).call("can_act_immediately")):
			return false
		mi += 1
		if mi >= MOVES.size():
			quit(0)
			return true
		var link: Dictionary = links.call("get_link", MOVES[mi])
		hit_t = float(link["hit_t"])
		var ex: Dictionary = dir.call("begin_exchange", br[0], br[1], MOVES[mi], "hit")
		print("%s: exchange %s, hit_t %.2f, the attacker plays %s" % [MOVES[mi], "begun" if not ex.is_empty() else "REFUSED", hit_t,
			str(((lab.get("fighter_a") as Dictionary)["fig"] as Node).get("_clip")) if (lab.get("fighter_a") as Dictionary).has("fig") else "?"])
		t = 0.0
		stage = 1
		return false
	t += dt
	var stem := OS.get_environment("DUEL_SHOT")
	if stage == 1 and t >= hit_t * 0.55:
		root.get_texture().get_image().save_png("%s-%d-windup.png" % [stem, mi])
		stage = 2
	elif stage == 2 and t >= hit_t + 0.02:
		root.get_texture().get_image().save_png("%s-%d-contact.png" % [stem, mi])
		stage = 3
	elif stage == 3 and t >= hit_t + 0.30:
		root.get_texture().get_image().save_png("%s-%d-after.png" % [stem, mi])
		stage = 0
		wait = 0.0
	return false
