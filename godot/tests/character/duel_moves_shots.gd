extends SceneTree
## The four Mesh2Motion unarmed moves in a staged duel (data/characters/combat-links.json m2m_*), for the eye. Windowed, GPU:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/character/duel_moves_shots.gd
## The Character Lab's monk-against-monk duel with the auto bout off; each move is begun through the director with the
## outcome forced to a hit, and pictured in its wind-up and at its measured moment of contact. DUEL_SHOT: the path stem;
## DUEL_MOVES: other attack keys, comma separated. DUEL_STEP / DUEL_LEN: every so many seconds of each move, to so
## many; DUEL_RGB: in the RGB layer audit view with the defender hidden (tools/cloth_clip_audit.py counts the pictures).
var MOVES: Array = ["m2m_punch_cross", "m2m_kick_side", "m2m_kick_breach", "m2m_kick_spin"]
var lab: Node = null
var f := 0
var mi := -1
var t := 0.0
var hit_t := 0.0
var stage := 0
var wait := 0.0
var step_s := 0.0
var len_s := 1.4
var nxt := 0.0
var set_view := false
var yaw0 := 1e9


func _initialize() -> void:
	if OS.get_environment("DUEL_STEP") != "":
		step_s = float(OS.get_environment("DUEL_STEP"))
	if OS.get_environment("DUEL_LEN") != "":
		len_s = float(OS.get_environment("DUEL_LEN"))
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
	# DUEL_RGB: the lab's RGB layer audit view (each garment slot one flat colour: the trousers cyan, the top lime), the
	# other fighter hidden and the panels off, so a picture can be counted
	if OS.get_environment("DUEL_RGB") != "" and not set_view:
		set_view = true
		lab.call("set_debug_view_mode", int(OS.get_environment("DUEL_VIEW")) if OS.get_environment("DUEL_VIEW") != "" else 1)
		for cn: String in ["_combat_panel", "_combat_hud_root"]:
			var c_ui: Variant = lab.get(cn)
			if c_ui is CanvasItem:
				(c_ui as CanvasItem).visible = false
	if OS.get_environment("DUEL_RGB") != "":
		var fb_d: Dictionary = lab.get("fighter_b")
		if fb_d.has("fig") and (fb_d["fig"] as Node3D).visible:
			(fb_d["fig"] as Node3D).visible = false
	# DUEL_YAW (degrees added to the lab's own view; 90 or -90 looks down the line of the fight), DUEL_PITCH, DUEL_DIST:
	# another viewpoint; DUEL_HIDE_B: the defender out of the way of it
	if OS.get_environment("DUEL_YAW") != "":
		if yaw0 > 1e8:
			yaw0 = float(lab.get("_yaw"))
		lab.set("_yaw", yaw0 + deg_to_rad(float(OS.get_environment("DUEL_YAW"))))
	if OS.get_environment("DUEL_PITCH") != "":
		lab.set("_pitch", deg_to_rad(float(OS.get_environment("DUEL_PITCH"))))
	if OS.get_environment("DUEL_DIST") != "":
		lab.set("_dist", float(OS.get_environment("DUEL_DIST")))
	if OS.get_environment("DUEL_YAW") != "":
		lab.call("_place_cam")
	if OS.get_environment("DUEL_HIDE_B") != "":
		var fb_h: Dictionary = lab.get("fighter_b")
		if fb_h.has("fig") and (fb_h["fig"] as Node3D).visible:
			(fb_h["fig"] as Node3D).visible = false
	# DUEL_NOTAA: temporal anti-aliasing and upscaling off (they smear fast cloth across frames: ghosts in a still)
	if OS.get_environment("DUEL_NOTAA") != "":
		root.use_taa = false
		root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		root.scaling_3d_scale = 1.0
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
	if step_s > 0.0:
		# the clip in steps (DUEL_STEP seconds, to DUEL_LEN): <stem>-<move>-t<ms>.png, for tools/cloth_clip_audit.py
		if stage == 1:
			nxt = step_s
			stage = 2
		if t >= nxt:
			root.get_texture().get_image().save_png("%s-%d-t%04d.png" % [stem, mi, int(round(nxt * 1000.0))])
			nxt += step_s
		if nxt > len_s + 1e-4:
			stage = 0
			wait = 0.0
		return false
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
