extends SceneTree
## A click on somebody in a town opens who they are: the town with its crowd, headless; the camera is put before people who stand outdoors and the
## mouse clicks on them (a press and a release, through the viewport, as a player's do). The status window is then to show that person, in words
## and not in ids; and a click on nobody is to show nobody.
##   <godot> --headless --path godot --script res://tests/character/town_click_test.gd -- erewhon
## (or esper, battered_port, kautoa, valapo: the towns on esper.gd's host). Skipped in a checkout with no character pieces.

const Crowd := preload("res://krator/sim_crowd.gd")
const TOWNS := ["esper", "battered_port", "erewhon", "kautoa", "valapo"]
const HOURS := [8.5, 12.0, 17.5]
const KIDS := ["erewhon", "kautoa", "valapo"]      # the towns whose children are drawn as children
const EACH := 8      # people clicked on at each hour

var passes := 0
var fails := 0
var town := "erewhon"
var scene: Node3D = null


func ok(name: String, good: bool, detail: String = "") -> void:
	passes += 1 if good else 0
	fails += 0 if good else 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, "  (%s)" % detail if detail != "" else ""])


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if TOWNS.has(a):
			town = a
	if not Crowd.has_character_pieces():
		print("SKIP  no character pieces: nobody is drawn")
		quit(0)
		return
	scene = (load("res://%s.tscn" % town) as PackedScene).instantiate()
	root.add_child(scene)
	while scene.get("sim") == null or scene.get("host") == null:
		await process_frame
	await process_frame
	scene.set_process(false)
	scene.set_physics_process(false)
	var sim: Node = scene.get("sim")
	var crowd: Node3D = sim.get("crowd")
	var host: Node = scene.get("host")
	var cam: Camera3D = scene.get("cam")
	var win: Object = (host.get("ui") as Object).get("status_window")
	crowd.call("flush_spawns")
	root.size = Vector2i(1600, 900)      # (headless opens 64 x 64, all of it under the panels)
	await process_frame
	var citizens: Array = sim.get("citizens")
	var clicked := 0
	var landed := 0            # clicks that reached the world, and no panel over it
	var none: Array = []       # clicked on, and nobody shown
	var other: Array = []      # somebody shown who is not there
	var undressed: Array = []  # in the clothes, or on the body, of another
	var mis_aged: Array = []   # a child on a grown body, or one grown on a child's
	var kids := 0
	# (where the children's clothes are not in the checkout they are drawn grown: sim_crowd.gd _instantiate_npc)
	var kid_clothes := FileAccess.file_exists("res://data/characters/pieces/mpfb_male/beast_m_peasant_shirt.glb")
	var drawn := 0
	var due := 0               # of those near enough, and no more than there may be, how many are drawn
	var ids: Array = []        # shown with an id where a word should be
	var seen := {}
	var day := float((scene.get("sky") as Node).get("day"))
	for h: float in HOURS:
		var from := Vector3(cam.global_position)
		if KIDS.has(town) and town != "erewhon":      # (from where the children are: there may be none by the town's first view)
			sim.call("tick_frame", 0.6, day, h, from)
			from = _among_children(sim, citizens, from)
		for k in 3:      # (the bodies are handed out every half second)
			sim.call("tick_frame", 0.6, day, h, from)
			await process_frame
		var slots: Dictionary = (sim.get("_slot_to_cit") as Dictionary).duplicate()
		var npcs: Array = crowd.get("npcs")
		if KIDS.has(town):
			drawn += slots.size()
			due += mini(60 if town == "erewhon" else 62, citizens.filter(func(c: Dictionary) -> bool:
				var p: Dictionary = sim.call("citizen_pos", c)
				return bool(p["outdoor"]) and (p["pos"] as Vector2).distance_to(Vector2(from.x, from.z)) < float(sim.get("EMBODY_RADIUS"))).size())
			for i: int in slots.keys():
				var c: Dictionary = citizens[int(str(slots[i]).get_slice(".", 2))]
				var kid: bool = str(c["age"]) == "child"
				var want: String = "town" if kid else ("rich" if str(c["tier"]) == "sultan_court" else str(c["tier"]))
				var fig: Object = npcs[i]["fig"]
				var rec: Dictionary = fig.get("record")
				if kid and kid_clothes:
					kids += 1
					want = "child"
					var sk: Skeleton3D = fig.get("skeleton")
					var head: float = (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head"))).origin.y - (npcs[i]["actor"] as Node3D).global_position.y
					var worn: Dictionary = rec["armour"]
					var tall := 0.0      # the top of the meshes themselves, not only of the bones
					for m: Node in sk.get_children():
						if m is MeshInstance3D and m.has_meta("part") and str(m.get_meta("part")["role"]) in ["base", "armour"]:
							tall = maxf(tall, (m as MeshInstance3D).mesh.get_aabb().end.y * sk.scale.y)
					if rec.get("age") == null or float(rec["age"]) >= KChar.ADULT or head > 1.4 or tall < 0.8 or tall > 1.55 or worn["torso"] == null or worn["legs"] == null:
						mis_aged.append([slots[i], rec.get("age"), snappedf(head, 0.01), snappedf(tall, 0.01), worn["torso"], worn["legs"]])
				elif not kid and rec.get("age") != null:
					mis_aged.append([slots[i], rec["age"]])
				if town != "erewhon":      # (the isles' grown are in any islander's clothes)
					if kid and kid_clothes and str(rec.get("body")) != str(c["body"]):
						undressed.append([slots[i], want, c["body"], npcs[i]["tier"], rec.get("body")])
				elif (str(npcs[i]["tier"]) != want and not kid) or str(rec.get("tier")) != want or str(rec.get("body")) != str(c["body"]):
					undressed.append([slots[i], want, c["body"], npcs[i]["tier"], rec.get("body")])
		var n := 0
		for i: int in slots.keys():
			if n >= EACH or not str(slots[i]).contains(".cit."):
				continue
			var a: Node3D = npcs[i].get("actor")
			if a == null or not a.visible:
				continue
			n += 1
			clicked += 1
			cam.global_position = a.global_position + Vector3(1.6, 2.2, 2.0)
			cam.look_at(a.global_position + Vector3(0.0, 1.1, 0.0))
			await process_frame
			var at := cam.unproject_position(a.global_position + Vector3(0.0, 1.1, 0.0))
			_click(at)
			landed += 1 if (scene.get("_lmb_down") as Vector2).distance_to(at) < 1.0 else 0
			var got := int(host.get("selected_ci"))
			var d: Dictionary = win.get("current_data") if bool(win.get("has_selection")) else {}
			if got < 0 or str(d.get("kind", "")) != "npc":
				none.append(slots[i])
				continue
			# (one who stands in front of them may be taken: it is somebody drawn there, under the cursor)
			var who: Array = slots.keys().filter(func(j: int) -> bool: return str(slots[j]) == str(citizens[got]["id"]))
			var b: Node3D = npcs[who[0]].get("actor") if not who.is_empty() else null
			if b == null or cam.unproject_position(b.global_position + Vector3(0.0, 1.1, 0.0)).distance_to(at) > 1.0 or str(d.get("name", "")) != str(citizens[got]["name"]):
				other.append([slots[i], got])
			for f: String in ["name", "subtitle", "activity_text", "household_summary"]:
				var s := str(d.get(f, ""))
				if s == "" or s.contains("_") or s.contains(".lot.") or s.contains(".square") or s.contains(".halt") or s.contains("?"):
					ids.append([f, s])
			seen[str(d.get("activity_text", ""))] = true
		cam.global_position = from
	ok("the clicks reach the world", landed == clicked, "%d of %d" % [landed, clicked])
	ok("a click on somebody shows who they are (%d clicked on)" % clicked, clicked >= 6 and none.is_empty(), str(none.slice(0, 6)))
	ok("and it is they who stand there", other.is_empty(), str(other.slice(0, 6)))
	ok("told in words", ids.is_empty(), str(ids.slice(0, 6)))
	if KIDS.has(town):
		ok("each is in the clothes of their own rank, a man on a man's body and a woman on a woman's" if town == "erewhon" else "a boy is on a boy's body and a girl on a girl's", undressed.is_empty(), "%d are not, %s" % [undressed.size(), undressed.slice(0, 4)])
		if kid_clothes:
			ok("a child is drawn as a child, dressed, and nobody else is (%d children)" % kids, kids > 0 and mis_aged.is_empty(), "%d are not, %s" % [mis_aged.size(), mis_aged.slice(0, 4)])
		ok("and few go undrawn for it", drawn >= 0.85 * due, "%d of %d" % [drawn, due])
	print("  e.g. ", seen.keys().slice(0, 12))
	cam.global_position += Vector3(0.0, 400.0, 0.0)      # (the sky)
	cam.rotation = Vector3(1.2, 0.0, 0.0)
	await process_frame
	_click(root.get_visible_rect().size * 0.5)
	ok("a click on nobody shows nobody", int(host.get("selected_ci")) == -1)
	var talk: Node = scene.get("talk")
	ok("the talk window can ask who a body is", talk != null and sim.has_method("talk_index_for"))
	if talk != null:
		var slots2: Dictionary = sim.get("_slot_to_cit")
		var wrong: Array = slots2.keys().filter(func(i: int) -> bool:
			return str(slots2[i]).contains(".cit.") and sim.has_method("talk_index_for") and int(sim.call("talk_index_for", str(crowd.get("npcs")[i]["id"]))) != int(str(slots2[i]).get_slice(".", 2)))
		ok("whoever is talked to is the one drawn there", wrong.is_empty(), str(wrong.slice(0, 6)))
	print("town_click_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## above the place outdoors with the most children round it, of a sample of them
func _among_children(sim: Node, citizens: Array, from: Vector3) -> Vector3:
	var at: Array = []
	for c: Dictionary in citizens:
		if str(c["age"]) == "child":
			var p: Dictionary = sim.call("citizen_pos", c)
			if bool(p["outdoor"]):
				at.append(p["pos"])
	var best := 0
	for i in range(0, at.size(), maxi(1, at.size() / 60)):
		var n: int = at.filter(func(q: Vector2) -> bool: return q.distance_to(at[i]) < 40.0).size()
		if n > best:
			best = n
			from = Vector3(at[i].x, float(scene.call("height_at", at[i].x, at[i].y)) + 12.0, at[i].y)
	return from


func _click(at: Vector2) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		root.push_input(e)
