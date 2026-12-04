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
## A shot preset store and save folder (the owner's are not touched). Exits 1 if the game does not start in 6 minutes.

const KGame := preload("res://krator/kgame.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

var out := ""
var phase := 0
var t := 0.0
var creator: Node3D = null
var place: Node3D = null


func _initialize() -> void:
	out = OS.get_environment("NG_OUT")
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
				phase = 3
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
				quit(0)
				return true
	return false
