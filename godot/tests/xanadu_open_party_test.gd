extends SceneTree
## PARTY MODE IN THE OPEN XANADU, AND THE GAMES THAT START THERE (xanadu/xa_party_mode.gd; the owner, 2026-12-29). Headless,
## one case a run (each loads the drawn world):
##   & <godot> --headless --path <abs godot> --script res://tests/xanadu_open_party_test.gd '--' --drawn --no-grass --case=party
##   ... --case=caravaneer   a new game at Erehwon's caravanserai      ... --case=monk   the novice at Longsong's gate
## A test save folder: the owner's saves are not touched

const KGame := preload("res://krator/kgame.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const STORE := "user://xo_party_test_store.json"
const SAVES := "user://xo_party_test_saves"
var which := "party"
var scene: Node = null
var pm: Node3D = null
var fails := 0
var passes := 0
var frame := 0
var _going := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--case="):
			which = a.trim_prefix("--case=")
	PlayerAvatar.set_store_path_override(STORE)
	KGame.save_dir = SAVES
	_wipe()
	if which != "party":
		var p := PlayerAvatar.sanitize_preset({"id": "t_xo", "name": "Pema Test", "culture": "xanadu", "gender": "female", "seed": 5})
		var rec := KGame.new_game(p, "caravaneer" if which == "caravaneer" else "history_monk_novice")
		KGame.current = rec
		KratorGalleryNav.pending_entry = KGame.entry_of(rec)
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _wipe() -> void:
	var d := DirAccess.open(SAVES)
	if d != null:
		for fn: String in d.get_files():
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVES + "/" + fn))


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 8 or _going:
		return false
	_going = true
	_run()
	return false


func key(code: Key) -> void:
	for down: bool in [true, false]:
		var k := InputEventKey.new()
		k.keycode = code
		k.physical_keycode = code
		k.pressed = down
		root.push_input(k)
	await process_frame


func frames(n: int) -> void:
	for _i in n:
		await process_frame
	await physics_frame


func lead() -> Node3D:
	return (pm.get("party") as Node3D).call("leader")


func members() -> Array:
	return (pm.get("party") as Node3D).get("members")


func at2() -> Vector2:
	return pm.call("leader_scene")


## the party stepped for `s` world seconds, no clock (the frame's own dt is a headless machine's)
func walk(s: float) -> void:
	var t := 0.0
	var i := 0
	while t < s:
		pm.call("step", 0.05)
		t += 0.05
		i += 1
		if i % 40 == 0:
			await process_frame


func _run() -> void:
	pm = scene.get("party_mode")
	ok("the open world has a party mode", pm != null and scene.get("game_mode") != null)
	if pm == null:
		return _end()
	match which:
		"party":
			await _party_case()
		"caravaneer":
			await _caravaneer_case()
		_:
			await _monk_case()
	_end()


func _party_case() -> void:
	var gm: KGameMode = scene.get("game_mode")
	ok("it opens in dev mode with no party", gm.is_dev() and pm.get("party") == null)
	await key(KEY_F9)
	ok("F9 is party mode: a party of three where the eye is", gm.is_game() and pm.get("party") != null and members().size() == 3)
	if pm.get("party") == null:
		return
	ok("... its people on the ground, dry", not bool(pm.call("deep_at", at2())) and absf(lead().position.y - float(scene.call("height_at", lead().position.x, lead().position.z))) < 8.0)
	ok("... stopped by walls (each has the world's)", (lead().get("solids") as Object) == pm.get("solids"))
	ok("the dev tools are put away, the party's shown", not ((scene.get("host") as Node).get("ui") as CanvasLayer).visible and (pm.get("party_hud") as CanvasLayer).visible)
	await frames(3)
	var cam: Camera3D = scene.get("cam")
	ok("the eye is on the party", cam.global_position.distance_to(lead().position) < 14.0, "%.1f m" % cam.global_position.distance_to(lead().position))
	await _walk_checks()
	await _rebase_checks()
	# dev mode takes the eye away; the party waits, and is come back to
	(pm.get("march") as Array).clear()
	for m: Node3D in members():
		m.call("stop")
	var stood := at2()
	await key(KEY_F9)
	ok("F9 again is dev mode", gm.is_dev() and ((scene.get("host") as Node).get("ui") as CanvasLayer).visible and not bool(scene.get("walk_mode")))
	scene.call("jump_to", stood.x + 9000.0, stood.y, 200.0, false)
	await frames(4)
	ok("the eye 9 km off, the party stands where it stood", at2().distance_to(stood) < 0.5, "%.2f m" % at2().distance_to(stood))
	await key(KEY_F9)
	await frames(3)
	ok("party mode comes back to it", cam.global_position.distance_to(lead().position) < 20.0 and at2().distance_to(stood) < 0.5, "the eye %.1f m off, the party %.2f m" % [cam.global_position.distance_to(lead().position), at2().distance_to(stood)])


## sent over the map: it goes, a lake is refused and the march stands
func _walk_checks() -> void:
	var from := at2()
	var to := Vector2.INF
	for k in 64:
		var q := from + Vector2.from_angle(TAU * float(k) / 16.0) * (900.0 + 150.0 * float(k / 16))
		if not bool(pm.call("deep_at", q)):
			var t0 := Time.get_ticks_msec()
			var w: Array = pm.call("way", from, q)
			if not w.is_empty():
				to = q
				ok("a way planned over the land in reasonable time", Time.get_ticks_msec() - t0 < 1500, "%d ms, %d legs" % [Time.get_ticks_msec() - t0, w.size()])
				var wet := 0
				for p: Vector2 in w:
					wet += 1 if bool(pm.call("deep_at", p)) else 0
				ok("... no leg of it ends in a lake", wet == 0)
				break
	if to == Vector2.INF:
		ok("a dry place to walk to", false)
		return
	var told := str(pm.call("map_go", to))
	ok("the map's click sends it", told.contains("km") and not (pm.get("march") as Array).is_empty(), told)
	var d0 := float(pm.call("march_len"))
	await walk(60.0)
	var gone := at2().distance_to(from)
	ok("it walks there", gone > 40.0 and float(pm.call("march_len")) < d0 - 30.0, "%.0f m in a minute, %.0f of %.0f m to go" % [gone, float(pm.call("march_len")), d0])
	var apart := 0.0
	for m: Node3D in members():
		apart = maxf(apart, m.position.distance_to(lead().position))
	ok("... together", apart < 25.0, "%.1f m" % apart)
	var lake := Vector2.INF
	for k in 6000:
		var q := from + Vector2.from_angle(float(k) * 0.7) * (float(k) * 6.0)
		if bool(pm.call("deep_at", q)):
			lake = q
			break
	ok("a lake to be refused at", lake != Vector2.INF)
	if lake != Vector2.INF:
		var was: Array = (pm.get("march") as Array).duplicate()
		var told2 := str(pm.call("map_go", lake))
		ok("negative: water is refused, and the march stands", told2.contains("water") and pm.get("march") == was, told2)


## the floating origin moved under it: everything of the party's where it was in the world
func _rebase_checks() -> void:
	var region: RefCounted = scene.get("region")
	var was := at2()
	var rel: Array = []
	for m: Node3D in members():
		rel.append(m.position - lead().position)
	var p0: Array = lead().get("path")
	var goal := pm.call("to_scene", p0[p0.size() - 1]) as Vector3 if not p0.is_empty() else Vector3.INF
	var o: Vector2 = region.get("origin")
	region.call("rebase_to", o.x + 5000.0, o.y - 3000.0)
	var same := at2().distance_to(was) < 0.05
	for i in members().size():
		same = same and ((members()[i] as Node3D).position - lead().position).distance_to(rel[i]) < 0.02
	ok("the floating origin moved 5.8 km: the party is where it was in the world", same and (region.get("origin") as Vector2).distance_to(o) > 5000.0, "%.3f m" % at2().distance_to(was))
	if goal != Vector3.INF:
		var p1: Array = lead().get("path")
		ok("... and goes to the same place", (pm.call("to_scene", p1[p1.size() - 1]) as Vector3).distance_to(goal) < 0.1)
	region.call("rebase_to", o.x, o.y)
	ok("... and back", at2().distance_to(was) < 0.05)


func town_at() -> Vector2:
	var xf: Transform3D = (scene.get("erehwon_mount") as RefCounted).get("xf")
	var s := at2()
	var p := xf.affine_inverse() * Vector3(s.x, 0.0, s.y)
	return Vector2(p.x, p.z)


func _wait_mount(m: RefCounted, max_s: float) -> void:
	m.call("mount_now")
	var t0 := Time.get_ticks_msec()
	while bool(m.call("is_busy")) and Time.get_ticks_msec() - t0 < max_s * 1000.0:
		await process_frame
	await frames(4)


func _game_opens(npc: String, objective: String) -> CanvasLayer:
	var gm: KGameMode = scene.get("game_mode")
	var s: CanvasLayer = pm.get("session")
	ok("the game opens in party mode, the player alone", gm.is_game() and s != null and members().size() == 1)
	if s == null or members().is_empty():
		return null
	ok("... seen from outside, her figure drawn", (lead().get("fig") as Node3D).visible and not bool((pm.get("party") as Node3D).get("first_person")))
	ok("... her first objective in the corner", (s.get("obj_lbl") as Label).text.contains(objective), (s.get("obj_lbl") as Label).text)
	var people: Array = s.get("people")
	ok("... %s there" % npc, people.size() == 1 and str((people[0]["rec"] as Dictionary)["name"]) == npc)
	return s


func _talk_check(s: CanvasLayer) -> void:
	if s.get("intro") != null:
		s.call("close_intro")
	var m: Node3D = (s.get("people") as Array)[0]["member"]
	var d := m.position.distance_to(lead().position)
	ok("... a few steps off, on the same ground", d > 1.5 and d < 25.0 and absf(m.position.y - lead().position.y) < 3.0, "%.1f m, %.2f up" % [d, m.position.y - lead().position.y])
	(pm.get("party") as Node3D).call("order_move", m.position + (lead().position - m.position).normalized() * 1.6, members())
	await walk(16.0)
	var dj: Variant = s.get("dojo")
	print("  before E: talk open %s, near %s, dojo %s, focus %s" % [(s.get("talk") as CanvasLayer).call("is_open"),
		((s.get("talk") as CanvasLayer).call("find_nearest_talkable", lead().call("feet"), 3.5) as Dictionary).get("id", "none"),
		(dj as Node).call("near", lead().call("feet")) if dj is Node else {}, root.gui_get_focus_owner()])
	await key(KEY_E)
	ok("walked up to: E talks", bool((s.get("talk") as CanvasLayer).call("is_open")), "%.1f m" % m.position.distance_to(lead().position))
	(s.get("talk") as CanvasLayer).call("close_talk")


func _caravaneer_case() -> void:
	var s := await _game_opens("Dorje Namgyal", "Dorje")
	if s == null:
		return
	var t := town_at()
	ok("she stands in the caravanserai's court (its lot at -810, 84)", absf(t.x + 810.0) < 17.0 and absf(t.y - 84.0) < 17.0, str(t))
	ok("a yak of her own is led behind her", (pm.get("mounts") as Array).size() == 1 and ((pm.get("mounts") as Array)[0] as KMount).species == "yak")
	ok("wearing the caravan's clothes", str(((lead().get("inv") as RefCounted).get("worn") as Dictionary).get("torso", "")) == "ctc_f_karavan_chuba")
	await _wait_mount(scene.get("erehwon_mount"), 150.0)
	await walk(1.0)
	print("  the court's floor %.2f m over the land, she at %.2f" % [lead().position.y - float(scene.call("height_at", lead().position.x, lead().position.z)), lead().position.y])
	ok("on the court's floor (y 14.95 of the plan), Dorje too", absf(lead().position.y - (-520.0 + 14.95)) < 0.12
		and absf(((s.get("people") as Array)[0]["member"] as Node3D).position.y - lead().position.y) < 0.12 and not lead().has_meta("seat"))
	ok("the city up round her: she is in no wall", not bool((pm.get("solids") as Object).call("blocked", lead().position)))
	await _talk_check(s)
	# the ranges are walls: sent straight at the back of the west one she does not come out through it
	var xf: Transform3D = (scene.get("erehwon_mount") as RefCounted).get("xf")
	var inside := at2()
	var out_w := xf * Vector3(-850.0, 0.0, 95.0)
	var party: Node3D = pm.get("party")
	lead().set("path", [pm.call("to_local2", Vector2(out_w.x, out_w.z))])
	var crossed := false
	for _i in 24:
		await walk(0.5)
		if town_at().x < -833.8:
			crossed = true
			break
	print("  sent west: at ", town_at())
	ok("negative: she does not walk out through the west range", not crossed, str(town_at()))
	lead().call("stop")
	lead().call("place", pm.call("to_local2", inside), 0.0)
	await walk(0.2)
	# out by the gate
	var gate := xf * Vector3(-810.0, 0.0, 122.0)
	party.call("order_move", pm.call("to_local2", Vector2(gate.x, gate.z)), members())
	await walk(35.0)
	ok("she goes out by the gate", town_at().y > 112.0, str(town_at()))
	var dj: Vector3 = ((s.get("people") as Array)[0]["member"] as Node3D).position
	var tp := Time.get_ticks_msec()
	party.call("order_move", dj + Vector3(1.2, 0.0, 0.0), members())
	print("  the way back in: %d ms, %d points" % [Time.get_ticks_msec() - tp, (lead().get("path") as Array).size()])
	await walk(60.0)
	ok("... and comes back up into the court", lead().position.distance_to(dj) < 3.0, "%s, %.2f under its floor" % [town_at(), dj.y - lead().position.y])
	# the saddle
	lead().call("stop")
	pm.call("toggle_ride")
	ok("Shift+M: on the yak", lead().get("mount") != null)
	pm.call("toggle_ride")
	ok("... and off it", lead().get("mount") == null)
	await _save_check(s)


func _save_check(s: CanvasLayer) -> void:
	ok("the game is saved", bool(s.call("save")))
	var rec: Dictionary = KGame.read(str((pm.get("game") as Dictionary)["slot"]))
	var pos: Array = (rec.get("location", {}) as Dictionary).get("pos", [])
	ok("... where she stands in the world, not in the floating frame", pos.size() == 3 and Vector2(float(pos[0]), float(pos[2])).distance_to(at2()) < 0.1, str(pos))
	if which == "caravaneer":
		ok("... with her yak", rec.get("beasts") == ["yak"])
	var spot: Dictionary = (load("res://xanadu/xa_party_mode.gd") as GDScript).call("game_spot", scene, rec)
	ok("... and it opens there again, facing the same way", (spot["at"] as Vector2).distance_to(at2()) < 0.1 and absf(wrapf(float(spot["yaw"]) + PI - float(lead().get("yaw")), -PI, PI)) < 0.01)


func _monk_case() -> void:
	var s := await _game_opens("Brother Tenzin", "Tenzin")
	if s == null:
		return
	var ls: RefCounted = scene.get("longsong_mount")
	var p: Vector3 = (pm.get("monastery") as RefCounted).call("to_page", lead().position)
	ok("the novice stands inside Longsong's outer gate (page 0, -188)", Vector2(p.x, p.z).distance_to(Vector2(0.0, -188.0)) < 0.6, str(p))
	await _wait_mount(ls, 200.0)
	ok("the monastery is up", ls.get("monastery") != null)
	await walk(1.0)
	p = (pm.get("monastery") as RefCounted).call("to_page", lead().position)
	ok("... she stands on its avenue (page height -7.5)", absf(p.y + 7.5) < 1.5, str(p))
	ok("... in no wall", not bool((pm.get("solids") as Object).call("blocked", lead().position)))
	await _talk_check(s)
	for _i in 30:
		await process_frame
	ok("its drill hall is open (the dojo)", s.get("dojo") != null)
	var dj: Node = s.get("dojo")
	if dj != null:
		var u := Time.get_ticks_usec()
		for _i in 20:
			dj.call("_process", 0.02)
		var ms := (Time.get_ticks_usec() - u) / 20000.0
		ok("... its class at rest while she is at the gate, 200 m off", bool(dj.call("_asleep")) and ms < 1.0, "%.2f ms a frame" % ms)
		var mem: Node3D = dj.get("member")
		var was := mem.position
		mem.position = dj.call("_w", ((dj.get("D") as Dictionary)["mat"] as Dictionary)["centre"])
		ok("negative: with her in the hall it is awake", not bool(dj.call("_asleep")))
		mem.position = was
		var q: Array = dj.get("queue")
		q.append(dj.call("player_index"))
		ok("negative: ... and with her in its line, wherever she stands", not bool(dj.call("_asleep")))
		q.pop_back()
		ok("... at rest again once she has left it", bool(dj.call("_asleep")))
	await _rebase_checks()
	await _save_check(s)


func _end() -> void:
	_wipe()
	KGame.current = {}
	print("xanadu_open_party_test %s: %d passed, %d failed" % [which, passes, fails])
	quit(1 if fails > 0 else 0)
