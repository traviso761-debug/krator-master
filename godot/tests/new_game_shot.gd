extends SceneTree
## New Game pictured on a GPU lane (the owner, 2026-12-04):
##   NG_OUT=<stem> <godot> --path godot --resolution 1600x900 --script res://tests/new_game_shot.gd
##   <stem>-1-picker.png     the creator opened by New Game: the Pick Origin panel, History Monk Novice shown
##   <stem>-2-creator.png    chosen: a Dasri woman (any people) in the novice's clothes, the origin strip with Begin
##   <stem>-3-intro.png      Begin: Longsong (the Oidong valley), the opening text over it, the objective in the corner
##   <stem>-4-longsong.png   the text closed: the novice's own view at Longsong, before the White Palace's gate
##   <stem>-4b-novice.png    the novice seen from before her (a shot's eye: in play she is not drawn from her own eyes)
##   <stem>-5-inventory.png  the inventory window (I): the white belt, bandages, rations, bread, the waterskin
##   <stem>-6-tenzin.png     E beside Brother Tenzin on the ward's avenue: his welcome in the talk window
##   <stem>-7-objective.png  his talk heard to its end: the objective now the dawn lesson
##   <stem>-8-phil.png       Traveling Phil by the gatehouse, talking (krator/kphil.gd)
##   <stem>-9a-dojo.png      the dojo (the White Palace's drill hall, krator/kdojo.gd): from its door on the Debate Court's
##                           gallery, the sparring floor and its bout; 9b the west gym, 9c the east gym, 9d its sign,
##                           9e the player on the floor in a bout (the exchange waiting on 1, 2 or 3)
## NG_FROM=dojo: straight from the start to the dojo's pictures.
## A shot preset store and save folder (the owner's are not touched). Exits 1 if the game does not start in 6 minutes.

const KGame := preload("res://krator/kgame.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

var out := ""
var phase := 0
var t := 0.0
var creator: Node3D = null
var place: Node3D = null
var from := ""
var _entered := -1   # the phase whose set-up ran (a frame at 6 fps is longer than any t < x test)


func _initialize() -> void:
	out = OS.get_environment("NG_OUT")
	from = OS.get_environment("NG_FROM")
	if out == "":
		out = "user://new_game"
	PlayerAvatar.set_store_path_override("user://new_game_shot_store.json")
	KGame.save_dir = "user://new_game_shot_saves"
	KGame.creating = true
	creator = (load("res://character_creator.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(creator)


func _shot(name: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	var p := "%s-%s.png" % [out, name]
	img.save_png(p)
	print("new_game_shot: ", p)


## the player stood 2.4 m before one of the game's people and E pressed; the shot's eye beside the player (her figure
## drawn for the shot)
func _beside(who: String) -> void:
	var gs: Node = place.get("game_session")
	var npc: Node3D = ((gs.get("people") as Array)[0] as Dictionary)["member"] if who == "people" else gs.get("phil_member")
	if npc == null:
		print("new_game_shot: no ", who)
		return
	var nf: Vector3 = npc.call("feet")
	var yw := float(npc.get("yaw"))
	var fwd := Vector3(sin(yw), 0.0, cos(yw))
	var m: Node3D = gs.get("member")
	m.call("place", nf + fwd * 2.4)
	m.set("yaw", yw + PI)
	var said := bool(gs.call("talk_nearest", m.call("feet")))
	print("new_game_shot: talk with ", who, " ", said, " | ", str(gs.call("objectives_text")), " | phil ", str(gs.get("phil").call("to_dict")) if gs.get("phil") != null else "none")
	var side := Vector3(fwd.z, 0.0, -fwd.x)
	place.call("_look_from", nf + fwd * 4.6 + side * 1.8 + Vector3(0.0, 1.8, 0.0), nf + fwd * 1.2 + Vector3(0.0, 1.2, 0.0))


func _process(dt: float) -> bool:
	t += dt
	match phase:
		0:
			if t > 4.0:
				_shot("1-picker")
				creator.call("_set_culture", "dasri", true)
				creator.call("_set_gender", "female")
				(creator.get("origin_picker") as Control).call("choose", "history_monk_novice")
				phase = 1
				t = 0.0
		1:
			if t > 4.0:
				_shot("2-creator")
				creator.set("begin_opens", false)
				var rec: Dictionary = creator.call("begin_game")
				if rec.is_empty():
					print("new_game_shot: Begin made no game")
					quit(1)
					return true
				KGame.current = rec
				KratorGalleryNav.pending_entry = KGame.entry_of(rec)
				creator.queue_free()
				place = (load(str(rec["location"]["scene"])) as PackedScene).instantiate() as Node3D
				root.add_child(place)
				phase = 2
				t = 0.0
		2:
			if place.get("game_session") != null and t > 25.0:
				_shot("3-intro")
				(place.get("game_session") as Node).call("close_intro")
				phase = 3 if from != "dojo" else 8
				t = 0.0
			elif t > 360.0:
				print("new_game_shot: no game at Longsong in 6 minutes")
				quit(1)
				return true
		3:
			if t > 4.0:
				_shot("4-longsong")
				var m: Node3D = (place.get("game_session") as Node).get("member")
				(m.get("fig") as Node3D).visible = true
				var feet: Vector3 = m.call("feet")
				var yw := float(place.get("yaw"))
				var fwd := Vector3(-sin(yw), 0.0, -cos(yw))
				place.set("walk_mode", false)
				place.call("_look_from", feet + fwd * 3.4 + Vector3(fwd.z, 0.0, -fwd.x) * 0.9 + Vector3(0.0, 1.55, 0.0), feet + Vector3(0.0, 1.0, 0.0))
				phase = 30
				t = 0.0
		30:
			if t > 3.0:
				_shot("4b-novice")
				var ph: Node = place.get("party_hud")
				if ph != null:
					ph.call("toggle_inventory", true)
				phase = 4
				t = 0.0
		4:
			if t > 3.0:
				_shot("5-inventory")
				var ph2: Node = place.get("party_hud")
				if ph2 != null:
					ph2.call("toggle_inventory", false)
				(place.get("game_session").get("member").get("fig") as Node3D).visible = true
				_beside("people")
				phase = 5
				t = 0.0
		5:
			if t > 3.0:
				_shot("6-tenzin")
				var tk: Node = (place.get("game_session") as Node).get("talk")
				for i: int in 4:
					tk.call("advance_or_close")
				phase = 6
				t = 0.0
		6:
			if t > 2.0:
				_shot("7-objective")
				_beside("phil")
				phase = 7
				t = 0.0
		7:
			if t > 3.0:
				_shot("8-phil")
				phase = 8
				t = 0.0
		8, 9, 10, 11, 12:
			# the dojo's pictures: page points in the case's frame, through the monastery's own seat; the eye held each frame
			# (the walk camera takes it back otherwise). 9e: the player put at the head of the line, her bout under way
			var V := [["9a-dojo", Vector3(-61.0, 42.3, 28.6), Vector3(-61.0, 40.7, 22.4)],
				["9b-gym-west", Vector3(-62.0, 42.6, 27.8), Vector3(-75.0, 40.4, 23.8)],
				["9c-gym-east", Vector3(-59.6, 42.6, 28.4), Vector3(-50.5, 40.4, 23.6)],
				["9d-sign", Vector3(-57.0, 41.5, 35.6), Vector3(-57.0, 41.9, 30.8)],
				["9e-bout", Vector3(-57.6, 41.9, 28.2), Vector3(-61.0, 41.0, 25.0)]]
			var gs2: Node = place.get("game_session")
			var mo: RefCounted = place.get("monastery")
			var dj: Node = gs2.get("dojo")
			var v: Array = V[phase - 8]
			var first := _entered != phase
			_entered = phase
			if first and phase == 8:
				print("new_game_shot: dojo ", dj != null)
				var m2: Node3D = gs2.get("member")
				m2.call("place", mo.call("to_world", Vector3(-62.4, 40.0, 28.2)))
			if first and phase == 11:
				# where the hall's south wall is, measured: rays in from the west corridor and out from the hall, at the door and beside it
				var ss := root.get_world_3d().direct_space_state
				for xy: Vector2 in [Vector2(-57.0, 41.0), Vector2(-57.0, 42.75), Vector2(-58.6, 41.0), Vector2(-57.0, 43.6)]:
					for dir: float in [1.0, -1.0]:
						var a: Vector3 = mo.call("to_world", Vector3(xy.x, xy.y, 28.9 if dir > 0.0 else 36.0))
						var b: Vector3 = mo.call("to_world", Vector3(xy.x, xy.y, 36.0 if dir > 0.0 else 28.9))
						var hit := ss.intersect_ray(PhysicsRayQueryParameters3D.create(a, b))
						var hz := "none"
						if not hit.is_empty():
							hz = "%.2f" % float((mo.call("to_page", hit["position"]) as Vector3).z)
						print("new_game_shot: south wall at x %.1f y %.2f, ray %s: z %s" % [xy.x, xy.y, "out" if dir > 0.0 else "in", hz])
			if first and phase == 12 and dj != null:
				var pi := int(dj.call("player_index"))
				var q: Array = dj.get("queue")
				q.erase(pi)
				q.insert(1, pi)
				dj.set("bout", {})
				dj.set("_rest", 0.0)
			place.set("walk_mode", false)
			place.call("_look_from", mo.call("to_world", v[1]), mo.call("to_world", v[2]))
			if t > (12.0 if phase == 12 else 4.0):
				_shot(str(v[0]))
				phase += 1
				t = 0.0
				if phase == 13:
					quit(0)
					return true
	return false
