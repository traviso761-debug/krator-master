extends SceneTree
## Game mode in the Xanadu sphere, pictured on a GPU lane (sub-session 06's "done when"):
##   XS_PARTY_OUT=<stem> <godot> --path godot --resolution 1600x900 --script res://tests/xanadu_party_shot.gd
## In game mode (krator/game_mode.gd) the party stands outside Erehwon and sets out for Qiblai by the roads:
##   <stem>-1-leave.png     a few seconds after setting out, the party on the road from Erehwon
##   <stem>-2-travel.png    on the Alph Cascade highway, walking (the way there carried by march_skip: a demo staging,
##                          not a game rule; the sim's clock moved on by the walk's time, every hour on the way rolled)
##   <stem>-3-fight.png     the first encounter the sim rolls on the road, fought (the Tin-Skulls on the Qiblai road)
##   <stem>-4-fight.png     later in it
##   <stem>-5-after.png     over: the fallen where they fell, the outcome on the world line (the sim's ledger and news)
## Prints the ledger row. Exits 1 if no encounter was met by the road's end.

const XsTowns := preload("res://xsphere/xs_towns.gd")

var sp: Node3D = null
var xp: Node3D = null
var out := ""
var phase := 0
var t := 0.0
var wait := 0
var row: Dictionary = {}


func _initialize() -> void:
	out = OS.get_environment("XS_PARTY_OUT")
	if out == "":
		out = "user://xs_party"
	sp = (load("res://xanadu_sphere.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sp)


func _shot(name: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	var p := "%s-%s.png" % [out, name]
	img.save_png(p)
	print("xanadu_party_shot: ", p)


func _side_view(dist: float, pitch: float) -> void:
	var party: Node3D = xp.get("party")
	var lead: Node3D = party.call("leader")
	var combat: Node = xp.get("combat")
	var foes: Array = combat.call("standing", "foe")
	var fwd := Vector3(0.0, 0.0, 1.0)
	if not foes.is_empty():
		fwd = ((foes[0] as Node3D).position - lead.position)
		fwd.y = 0.0
		fwd = fwd.normalized()
	var side := Vector3(fwd.z, 0.0, -fwd.x)
	var yaw := atan2(side.x - fwd.x * 0.4, side.z - fwd.z * 0.4)
	xp.call("frame_shot", yaw, pitch, dist)


func _behind_view(dist: float, pitch: float) -> void:
	var march: Array = xp.get("march")
	var lw: Vector3 = xp.call("leader_world")
	var yaw := 0.6
	if march.size() > 3:
		var w: Vector2 = march[3]
		var back := Vector2(lw.x, lw.z) - w
		yaw = atan2(back.x, back.y) + 0.35
	xp.call("frame_shot", yaw, pitch, dist)


func _process(dt: float) -> bool:
	t += dt
	match phase:
		0:
			if t < 3.0:
				return false
			xp = sp.get("xs_party")
			(sp.get("game_mode") as KGameMode).set_game(true)
			xp.call("travel_to", XsTowns.find(sp.get("towns"), "Qiblai"))
			phase = 1
			t = 0.0
		1:
			_behind_view(11.0, -0.30)
			if t > 9.0:
				_shot("1-leave")
				var r: Dictionary = xp.call("march_skip", 150000.0)
				print("xanadu_party_shot: skipped %.0f km, %d hours, encounter: %s" % [float(r["walked"]) / 1000.0, int(r["hours"]), str((r["enc"] as Dictionary).get("id", "none"))])
				phase = 2
				t = 0.0
		2:
			_behind_view(13.0, -0.26)
			if t > 7.0:
				_shot("2-travel")
				var tries := 0
				while (xp.get("fight") as Dictionary).is_empty() and not (xp.get("march") as Array).is_empty() and tries < 400:
					xp.call("march_skip", 20000.0)
					tries += 1
				if (xp.get("fight") as Dictionary).is_empty():
					# Qiblai reached with nobody met: on along the trunk toward Strongbow
					xp.call("travel_to", XsTowns.find(sp.get("towns"), "Strongbow"))
					while (xp.get("fight") as Dictionary).is_empty() and not (xp.get("march") as Array).is_empty() and tries < 800:
						xp.call("march_skip", 20000.0)
						tries += 1
				if (xp.get("fight") as Dictionary).is_empty():
					print("xanadu_party_shot: no encounter by the road's end")
					quit(1)
					return true
				var enc: Dictionary = xp.get("fight")
				print("xanadu_party_shot: met %s (%d) at day %d %.0f min" % [str(enc["label"]), int(enc["n"]), int(sp.get("world_sim").get("day")), float(sp.get("world_sim").get("clock_min"))])
				xp.connect("fight_ended", func(r2: Dictionary) -> void: row = r2)
				phase = 3
				t = 0.0
		3:
			_side_view(12.0, -0.30)
			if t > 6.0:
				_shot("3-fight")
				phase = 4
				t = 0.0
		4:
			_side_view(15.0, -0.38)
			if wait == 0 and (t > 7.0 or not row.is_empty()):
				_shot("4-fight")
				wait = 1
			if not row.is_empty():
				phase = 5
				t = 0.0
			elif t > 240.0:
				print("xanadu_party_shot: the fight did not end")
				quit(1)
				return true
		5:
			xp.call("frame_shot", 2.2, -0.55, 13.0)
			if t > 4.0:
				_shot("5-after")
				print("xanadu_party_shot: ledger ", row)
				quit(0)
				return true
	return false
