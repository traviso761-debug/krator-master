extends SceneTree
## The player's side of the Thunderdome: its toolbar and camera, who fights next, and a fighter in hand (arena/arena_host.gd,
## arena/arena_hand.gd, and KArenaPlan.call_card under them). As plain data, no scene:
##   <godot> --headless --path godot --script res://tests/arena/arena_host_test.gd
##       a card called at any point of the show is the next bout that is fought; it has its own set if none was on its way yet, and is fought
##       in that one if it was; nothing starts sooner or later for it, but that its own set may take longer or shorter to haul in, and out
##       again; the bout after it is by lot again, and the same as ever
## With '--' --scene it opens thunderdome_arena.tscn as the gallery does and plays it, by the keys and the mouse, in parts (each opens its own):
##   <godot> --headless --fixed-fps 30 --path godot --script res://tests/arena/arena_host_test.gd '--' --scene [--part=<name>]
##       toolbar   it is there; the camera flies, turns, and goes to every view; pause, speed, hour, crowd and map do what they say
##       pick      who is chosen in the rows comes in by those gates, on that set; "Bring them on" skips nothing
##       man       one asked for is followed in by the camera, clear of the walls; from the gong on he goes where he is sent and no
##                 further than the pit's wall and the set, and does nothing unasked; the bout is ticked once a frame, and a pause holds it
##       blows     he guards, dodges, parries a blow in its last moment and strikes when he is told, and is his own again when he is let go
##       beast     the same for a tiger, to the end of the bout
##       yields    one whose heart fails him gives up: he is not fought any more, nor fought as
##       fall      one who falls is let go, and the camera is free
const Plan := preload("res://arena/arena_plan.gd")
const PARTS := ["toolbar", "pick", "man", "blows", "yields", "beast", "fall"]
const DT := 1.0 / 30.0

var errors := preload("res://tests/arena/arena_errors.gd").new()
var fails := 0
var passes := 0
var arena: Node3D = null
var host: Node = null
var hand: Node = null
var plan: KArenaPlan = null
var _on := ""                          # the part that is being played


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	OS.add_logger(errors)
	var args := OS.get_cmdline_user_args()
	if not args.has("--scene"):
		_calls()
		_done()
		return
	var parts := PARTS.filter(func(p: String) -> bool: return args.has("--part=" + p))
	_play(PARTS if parts.is_empty() else parts)


func _done() -> void:
	ok("nothing of the arena's own made a script error on the way", errors.seen.is_empty(), "; ".join(errors.seen.keys()))
	print("SUMMARY arena_host passes=%d fails=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)


# ---------------------------------------------------------------------------- a card called for, as plain data

## a show run for `secs`, with `calls` made on the way: [[at second, card], ...]. {bouts: [[a, b, the set's pieces]], phases: [[phase, when]],
## hauled: when the set of each of the bouts set out}
func _show(secs: float, calls: Array) -> Dictionary:
	var P := Plan.new(5610)
	var out := {"bouts": [], "phases": [], "hauled": [], "swaps": 0}
	var todo := calls.duplicate()
	while P.clock < secs:
		P.step(0.1)
		if out["hauled"].size() == P.n_bouts and not P.next_card.is_empty():
			out["hauled"].append(P.clock)
		for ev: Dictionary in P.take_events():
			if ev["kind"] == "enter":
				out["bouts"].append([ev["a"], ev["b"], _pieces(P)])
		if not todo.is_empty() and P.clock >= todo[0][0]:
			var there := _pieces(P)
			P.call_card(todo.pop_front()[1])
			out["swaps"] += int(_pieces(P) != there)
	out["phases"] = P.history.map(func(h: Dictionary) -> Array: return [h["phase"], h["clock"]])
	return out


## which phases of two shows are not equally long, or not the same, by their place; and a change of the floor is never cut short
func _other_lengths(a: Array, b: Array) -> Array:
	return range(mini(a.size(), b.size()) - 1).filter(func(i: int) -> bool:
		var took: Array = [a, b].map(func(p: Array) -> float: return p[i + 1][1] - p[i][1])
		return a[i][0] != b[i][0] or absf(took[0] - took[1]) > 0.01 or (a[i][0] == "change" and minf(took[0], took[1]) < Plan.CHANGE_S - 0.01))


func _pieces(P: KArenaPlan) -> Array:
	return P.stage_now.filter(func(s: Dictionary) -> bool: return s["state"] == "in").map(func(s: Dictionary) -> String: return s["kind"])


func _calls() -> void:
	const SECS := 1250.0
	var lot := _show(SECS, [])
	var mine := Plan.own_card(["champion", "pitfighter"], ["beetle"])
	ok("the show left to itself has two sessions here", lot["bouts"].size() >= 6 and not lot["bouts"].any(func(b: Array) -> bool: return b[0] == mine["a"]), str(lot["bouts"].size()))
	# in the middle of every phase of two sessions, and at either end of a change of the set
	var asks: Array = []
	for i in range(lot["phases"].size() - 1):
		var from: float = lot["phases"][i][1]
		var to: float = lot["phases"][i + 1][1]
		for k: float in [0.25, 0.75]:
			asks.append([lot["phases"][i][0], lerpf(from, to, k)])
	var wrong := PackedStringArray()
	var late := PackedStringArray()
	var after := PackedStringArray()
	var sets := PackedStringArray()
	var n_own := 0
	var n_there := 0
	var n_other := 0
	for a: Array in asks:
		var next: int = lot["phases"].filter(func(p: Array) -> bool: return p[0] == "enter" and p[1] <= a[1]).size()
		if next >= lot["bouts"].size() - 1:
			continue
		var at := "%s %.0f s" % a
		var got := _show(SECS, [[a[1], mine]])
		var b: Array = got["bouts"][next]
		if b[0] != mine["a"] or b[1] != mine["b"]:
			wrong.append(at)
		if range(mini(lot["bouts"].size(), got["bouts"].size())).any(func(n: int) -> bool: return n != next and got["bouts"][n] != lot["bouts"][n]):
			after.append(at)
		# (the set is the card's own if none was on its way, and else the one that was: nothing on the sand may come or go for a call)
		var on_its_way: bool = a[1] > lot["hauled"][next]
		var odd_ones := _other_lengths(lot["phases"], got["phases"])
		# (the change before a bout and the one after it, by their place among the phases)
		var its_own: int = range(lot["phases"].size()).filter(func(i: int) -> bool: return lot["phases"][i][0] == "enter")[next] - 1
		if odd_ones.any(func(i: int) -> bool: return on_its_way or not i in [its_own, its_own + 4]):
			late.append(at)
		n_other += int(not odd_ones.is_empty())
		n_there += int(on_its_way)
		n_own += int(not on_its_way)
		if got["swaps"] > 0 or b[2] != (lot["bouts"][next][2] if on_its_way else Plan.STAGES[mine["stage"]]):
			sets.append(at)
	ok("a card called at any point of the show is the next bout fought", wrong.is_empty() and n_own > 8 and n_there > 4, "%d calls; wrong %s" % [n_own + n_there, wrong])
	ok("nothing starts sooner or later for it, but for the hauling of its own set", late.is_empty(), "%d times its set took another time than the lot's; wrong %s" % [n_other, late])
	ok("the bouts before and after it are what they would have been", after.is_empty(), str(after))
	ok("it has its own set, or meets in the one that was on its way", sets.is_empty(), "%d its own, %d the other; wrong %s" % [n_own, n_there, sets])
	var again := _show(SECS, [[20.0, mine], [40.0, {}]])
	ok("called off, the bout is by lot again", again["bouts"] == lot["bouts"] and again["phases"] == lot["phases"])
	var twice := _show(SECS, [[20.0, mine], [40.0, Plan.CARDS[0]]])
	ok("called for twice, the last one counts", twice["bouts"][0][0] == Plan.CARDS[0]["a"] and twice["bouts"][0][1] == Plan.CARDS[0]["b"])
	ok("no call, no such bout (fault caught)", _show(SECS, [])["bouts"][0][0] != mine["a"])
	# the toolbar counts every phase down to nothing: how long it says one has still to go is how long it goes on, in a change of the floor as
	# well, which lasts as long as its set and the fallen need (a bout is over when somebody has won it)
	var P := Plan.new(5610)
	P.lying = func() -> Array:
		var out: Array = []
		for i in range(P.n_bouts % 4):
			var r := 3.0 + 2.0 * i
			var a := P.h01(P.n_bouts, i, 3) * TAU
			out.append({"id": "one%d" % i, "pos": Vector3(cos(a) * r, 0, sin(a) * r), "yaw": a * 3.0, "half": 0.9, "wide": 0.3})
		return out
	var said: Array = []                      # [phase, by its place, the clock, what it said]
	while P.clock < SECS:
		P.step(0.1)
		said.append([P.phase, P.history.size(), P.clock, P.left()])
	var off := [0.0, ""]
	var long_ones := {}
	for w: Array in said:
		if w[0] == "fight" or w[1] >= P.history.size():
			continue
		var goes: float = P.history[w[1]]["clock"] - w[2]
		if absf(goes - w[3]) > off[0]:
			off = [absf(goes - w[3]), "%s, %.1f s before its end" % [w[0], goes]]
		if w[0] == "change":
			long_ones[w[1]] = maxf(long_ones.get(w[1], 0.0), goes)
	ok("how long it says a phase has still to go is how long it goes on", off[0] < 0.25 and long_ones.values().any(func(s: float) -> bool: return s > Plan.CHANGE_S + 1.0),
		"%.1f s out at the most (%s); the changes took %s s" % (off + [", ".join(long_ones.values().map(func(s: float) -> String: return "%.0f" % s))]))
	# the match of one's own has the set such a match has among the eight
	var odd := Plan.CARDS.filter(func(c: Dictionary) -> bool: return Plan.own_card(c["a"], c["b"])["stage"] != c["stage"])
	ok("each of the eight, made by hand, has its own set", odd.is_empty(), str(odd.map(func(c: Dictionary) -> String: return c["key"])))


# ---------------------------------------------------------------------------- the scene, played

## (a script error ends the part it is in and nothing else, and the tree would idle on for ever: LIMIT_S by the clock on the wall for each)
const LIMIT_S := 420.0

func _limit(p: String) -> void:
	var t0 := Time.get_ticks_msec()
	while _on == p:
		if Time.get_ticks_msec() - t0 > LIMIT_S * 1000.0:
			ok(p + ": it ends", false, "it had %d s" % LIMIT_S)
			_done()
			return
		await process_frame


func _play(parts: Array) -> void:
	Engine.physics_jitter_fix = 0.0      # (or the engine evens out the first few)
	await frames(4)
	if not is_equal_approx(root.get_process_delta_time(), DT):
		ok("the frames are of one length: run it with --fixed-fps 30 (see the head of this file)", false, str(root.get_process_delta_time()))
		_done()
		return
	for p: String in parts:
		var t0 := Time.get_ticks_msec()
		arena = (load("res://thunderdome_arena.tscn") as PackedScene).instantiate() as Node3D
		arena.set("pool_max", 40)
		root.add_child(arena)
		await process_frame
		plan = arena.get("plan")
		host = arena.get_node_or_null("Host")
		ok("%s: the arena opens with its toolbar" % p, host != null and host.get("ui") is KratorHostUI)
		if host != null:
			hand = host.get("hand")
			_on = p
			_limit(p)
			await call("_" + p)
			_on = ""
		for k: Key in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT]:
			key(k, false)
		arena.queue_free()
		await process_frame
		print("PART %s took %.0f s" % [p, (Time.get_ticks_msec() - t0) / 1000.0])
	_done()


func key(k: Key, down: bool, shift: bool = false) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	e.shift_pressed = shift
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func tap(k: Key, shift: bool = false) -> void:
	key(k, true, shift)
	key(k, false, shift)


func click(b: MouseButton, down: bool = true) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = down
	e.position = Vector2(900, 700)       # (off the toolbar's panels)
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func drag(by: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.relative = by
	e.position = Vector2(900, 700)
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func frames(n: int) -> void:
	for i in range(n):
		await process_frame


func seconds(s: float) -> void:
	await frames(ceili(s / DT))


func _toolbar() -> void:
	var ui: KratorHostUI = host.ui
	var cam: Camera3D = arena.cam
	ok("toolbar: it is on the screen, folded out", ui.left_panel.is_visible_in_tree() and ui.left_body.is_visible_in_tree() and ui.right_panel.is_visible_in_tree())
	var flown := PackedStringArray()
	for k: Array in [[KEY_W, Vector3.FORWARD], [KEY_S, Vector3.BACK], [KEY_A, Vector3.LEFT], [KEY_D, Vector3.RIGHT], [KEY_E, Vector3.UP], [KEY_Q, Vector3.DOWN]]:
		var from := cam.global_transform
		key(k[0], true)
		await seconds(0.5)
		key(k[0], false)
		await frames(1)
		var went: Vector3 = from.basis.inverse() * (cam.global_position - from.origin)
		if went.length() > 2.0 and went.normalized().dot(k[1]) > 0.99:
			flown.append(OS.get_keycode_string(k[0]))
	ok("toolbar: W, S, A, D, E and Q fly the camera", flown.size() == 6, " ".join(flown))
	var was := cam.rotation
	click(MOUSE_BUTTON_RIGHT)
	drag(Vector2(-120, 60))
	click(MOUSE_BUTTON_RIGHT, false)
	await frames(1)
	ok("toolbar: a drag of the mouse turns it", cam.rotation.y - was.y > 0.2 and cam.rotation.x - was.x < -0.1, str(cam.rotation - was))
	var p0 := cam.position
	click(MOUSE_BUTTON_WHEEL_UP)
	await frames(1)
	ok("toolbar: the wheel brings it nearer", (cam.position - p0).dot(-cam.global_transform.basis.z) > 0.2)
	tap(KEY_4)
	ok("toolbar: its speeds are the camera's", is_equal_approx(cam.speed, host.FLY_MPS * 4.0), str(cam.speed))
	tap(KEY_2)
	var views := PackedStringArray()
	for v: Array in host.VIEWS:
		tap(KEY_PERIOD)
		await frames(1)
		if arena.cam_mode == v[0] and cam.position.distance_to(arena.view_of(v[0])[0]) < 0.01:
			views.append(v[0])
	ok("toolbar: its list of views goes to each of the five", views.size() == 5, " ".join(views))
	# the show
	tap(KEY_SPACE)
	var c0 := plan.clock
	await seconds(0.3)
	var held := plan.clock == c0
	tap(KEY_SPACE)
	await seconds(0.3)
	ok("toolbar: Space holds the show, and lets it go on", held and plan.clock > c0)
	host.bring_on()
	while plan.t < 60.0:
		await process_frame
	host.bring_on()
	await frames(3)
	var here := _seen()
	tap(KEY_K)
	await frames(3)
	var gone := _seen()
	tap(KEY_K)
	await frames(3)
	ok("toolbar: K takes the spectators out of sight, and brings them back", here > 10 and gone == 0 and _seen() > 10, "%d, %d, %d" % [here, gone, _seen()])
	# every figure of a body plays off one library of clips, and one that writes to it has all of them look it through anew: 28 ms each time
	# somebody got up, here, until KCharFigure.play let be what is as it should be
	var fig: KCharFigure = arena.crowd.npcs[0]["fig"]
	var wrote := [0]
	var heard := func() -> void: wrote[0] += 1
	for c: String in ["sit", "shout"]:
		fig.play(c)
		fig.player.get_animation(c).changed.connect(heard)
	for c: String in ["sit", "shout", "sit"]:
		fig.play(c)
	# (the clips outlive the scripts as the engine shuts down: still listened to then, they end it with a crash)
	for c: String in ["sit", "shout"]:
		fig.player.get_animation(c).changed.disconnect(heard)
	ok("toolbar: one who gets up in the stands leaves the clips they all share alone", wrote[0] == 0, "%d times written to" % wrote[0])
	# the sky's clock
	ui.hour_slider.value = 20.0
	await frames(3)
	var h1: float = arena.sky.hour
	ui.rate_btns[300.0].pressed.emit()
	await seconds(1.0)
	ok("toolbar: the hour is set, stands, and runs when it is told to", is_equal_approx(h1, 20.0) and absf(arena.sky.hour - h1 - 300.0 / 3600.0) < 0.01, "%.3f, %.3f" % [h1, arena.sky.hour])
	var gi: bool = arena.sky.env.sdfgi_enabled
	ui.btn_gi.button_pressed = not gi
	await frames(2)
	ok("toolbar: the light's switch is the scene's", arena.sky.env.sdfgi_enabled != gi)
	ok("toolbar: the map has the arena on it, and where the camera is", ui.minimap.records.size() >= 7 and ui.minimap.viewer_xz.distance_to(Vector2(cam.position.x, cam.position.z)) < 0.01)
	ui.minimap_picked.emit(Vector2(4, -3), false, {})
	ok("toolbar: a click on the map goes there", Vector2(cam.position.x, cam.position.z).distance_to(Vector2(4, 6)) < 0.01)
	ok("toolbar: what there is no use for here is not on it", not ui.row_tool.visible and not ui.btn_walk.visible and not ui.btn_flora.visible and ui.btn_map.visible)


## the spectators there are figures of now (the hands who haul the set come after them in the pool, and stay)
func _seen() -> int:
	return arena.crowd.npcs.slice(0, plan.seated.size() + plan.box_places.size()).filter(func(e: Dictionary) -> bool: return e["actor"] != null and e["actor"].visible).size()


## what is chosen in a list by hand
func choose(o: OptionButton, text: String) -> void:
	for i in range(o.item_count):
		if o.get_item_text(i) == text:
			o.select(i)
			o.item_selected.emit(i)
			return
	ok("a list has '%s' in it" % text, false)


## the button that says so in the row "Fight as"
func fight_as(text: String) -> void:
	for b: Node in host.as_row.get_children():
		if b is Button and b.text == text:
			b.set_pressed_no_signal(not b.button_pressed)
			b.pressed.emit()
			return
	ok("there is a button '%s'" % text, false, str(host.as_row.get_children().map(func(c: Node) -> String: return c.text)))


## on with the show, until they come in
func come_in() -> void:
	tap(KEY_N)
	while host.bringing:
		await process_frame


func kinds(side: String) -> Array:
	return hand.of_side(side).map(func(f: Dictionary) -> String: return f["kind"])


func to_the_gong() -> void:
	while plan.phase == "enter":
		await process_frame
	await frames(2)


func _pick() -> void:
	var set0 := _pieces(plan)
	choose(host.card_opt, "A condemned man, no blade, against a tiger")
	ok("pick: the rows show whom that is", _rows() == [["Condemned"], ["Tiger"]], str(_rows()))
	await come_in()
	ok("pick: the card chosen while the crowd came in is the first bout", plan.phase == "enter" and kinds("a") == ["unarmed"] and kinds("b") == ["tiger"], "%s v %s" % [kinds("a"), kinds("b")])
	ok("pick: on the set that was coming in", _pieces(plan) == set0, str(set0))
	await frames(12)
	ok("pick: the next one is by lot again", host.card_opt.selected == 0 and _rows() != [["Condemned"], ["Tiger"]], str(_rows()))
	# a match of one's own, and both sides of it beasts: chosen while the first is fought
	await to_the_gong()
	for i in range(3):
		choose(host.who_opt["a"][i], ["Tiger", "Pit lizard", "Pitfighter"][i])
		choose(host.who_opt["b"][i], ["Shell beetle", "Champion", "—"][i])
	await frames(12)
	ok("pick: a match of one's own is on the rows", _rows() == [["Tiger", "Pit lizard", "Pitfighter"], ["Shell beetle", "Champion"]] and host.card_opt.selected == host.card_opt.item_count - 1, str(_rows()))
	ok("pick: the bout that is on is left alone", kinds("a") == ["unarmed"] and plan.phase == "fight")
	await come_in()
	ok("pick: it is the next bout", kinds("a") == ["tiger", "lizard", "pitfighter"] and kinds("b") == ["beetle", "champion"], "%s v %s" % [kinds("a"), kinds("b")])
	ok("pick: on its own set", _pieces(plan) == Plan.STAGES["hunt"], str(_pieces(plan)))
	ok("pick: every one of them came out to fight", arena.stats["fighters_missing"] == 0)
	ok("pick: and there are attendants for all that can be chosen, should they all fall", host.who_opt["a"].size() + host.who_opt["b"].size() <= Plan.DRAG_PAIRS)
	# "Bring them on" took nothing out of the show: every phase had its whole time at the least
	var odd := PackedStringArray()
	var whole := {"fill": Plan.FILL_S, "enter": Plan.ENTER_S, "after": Plan.AFTER_S, "change": Plan.CHANGE_S}
	for i in range(plan.history.size() - 1):
		var h: Dictionary = plan.history[i]
		var took: float = plan.history[i + 1]["clock"] - h["clock"]
		if whole.has(h["phase"]) and took < whole[h["phase"]] - 0.07:
			odd.append("%s %.2f" % [h["phase"], took])
	ok("pick: brought on, the show skips nothing", odd.is_empty() and plan.history.size() == 6, "%s; %s" % [odd, plan.history.map(func(h: Dictionary) -> String: return h["phase"])])
	await to_the_gong()
	var hurt := [false, false]
	while plan.phase == "fight" and hurt != [true, true] and plan.t < 40.0:
		await process_frame
		for i in range(2):
			hurt[i] = hurt[i] or hand.of_side(["a", "b"][i]).any(func(f: Dictionary) -> bool: return health(f["node"]) < 0.995)
	ok("pick: and they fight it, beast against beast", hurt == [true, true], str(hurt))
	# asked for again, it goes on at its own pace
	tap(KEY_N)
	await frames(2)
	var on: bool = host.bringing
	tap(KEY_N)
	var c0 := plan.clock
	await seconds(1.0)
	ok("pick: brought on and called off, it goes on at its own pace", on and not host.bringing and absf(plan.clock - c0 - 1.0) < 0.1, "%.2f" % (plan.clock - c0))


## who the rows say comes in by each gate
func _rows() -> Array:
	return ["a", "b"].map(func(s: String) -> Array:
		return host.who_opt[s].map(func(o: OptionButton) -> String: return o.text).filter(func(t: String) -> bool: return t != "—"))


func leads_now() -> bool:
	return hand.node != null and hand.leads and plan.phase == "fight"


## how whole somebody is, 0..1
func health(n: Node3D) -> float:
	var st: KCombatStats = arena.combat.fighter(n)["stats"]
	var hp := 0.0
	var whole := 0.0
	for z: String in KCombatStats.LIMBS:
		hp += maxf(0.0, st.limbs[z]["hp"])
		whole += st.limbs[z]["max_hp"]
	return hp / whole


func attacks(n: Node3D) -> int:
	return (arena.combat.fighter(n)["ai"] as KCombatAI).attacks


## how far into the pit's wall, or into a piece of the set, a body's middle is, metres (0: in neither)
func in_what(p: Vector3) -> float:
	var worst := Vector2(p.x, p.z).length() - Plan.PIT_R
	for s: Dictionary in plan.stage_now:
		var q: Vector3 = Basis(Vector3.UP, s["yaw"]).inverse() * (p - s["spot"])
		var pc: Array = Plan.PIECES[s["kind"]]
		worst = maxf(worst, minf(pc[2] - absf(q.x), pc[3] - absf(q.z)))
	return maxf(0.0, worst)


## two places beyond the pit's wall that nothing of the set stands before, from the middle, on either hand
func _to_the_wall() -> Array:
	var out := []
	for deg in range(0, 360, 10):
		var way := Vector3(sin(deg_to_rad(deg)), 0, cos(deg_to_rad(deg)))
		if range(0, 11).all(func(r: int) -> bool: return [-1.0, 0.0, 1.0].all(func(o: float) -> bool: return in_what((way * r + way.cross(Vector3.UP) * o).limit_length(Plan.PIT_R)) == 0.0)):
			if out.is_empty() or out[0].dot(way) < 0.0:
				out.append(way * 14.0)
	return out.slice(0, 2)


## the cross brought on the chest of one who stands at `at`, by the mouse
func aim(at: Vector3) -> void:
	var to: Vector3 = at + Vector3(0, 1.2, 0) - arena.cam.global_position
	drag(Vector2(-wrapf(atan2(to.x, to.z) - hand.yaw, -PI, PI), hand.pitch - atan2(to.y, Vector2(to.x, to.z).length())) / hand.MOUSE)


## the camera turned to look along the floor to `at` from where the one in hand stands, by the mouse
func face(at: Vector3) -> void:
	var to: Vector3 = at - hand.node.position
	drag(Vector2(-wrapf(atan2(to.x, to.z) - hand.yaw, -PI, PI) / hand.MOUSE, (hand.pitch + 0.12) / hand.MOUSE))


func _man() -> void:
	choose(host.card_opt, "Matched pair, blade against blade")
	fight_as("W · Blade")
	ok("man: he is asked for before the bout", hand.booked == ["a", 0] and hand.node == null)
	await come_in()
	await frames(1)
	var man: Node3D = hand.of_side("a")[0]["node"]
	var foe: Node3D = hand.of_side("b")[0]["node"]
	ok("man: and in hand as they come in", hand.node == man)
	# the camera goes in with him
	var far := 0.0
	var walled := 0
	var n := 0
	await seconds(0.6)
	while plan.phase == "enter":
		await process_frame
		n += 1
		var eye: Vector3 = arena.cam.global_position
		far = maxf(far, eye.distance_to(man.position))
		walled += int(not hand.room(eye))
	ok("man: the camera comes in behind him, through no wall", n > 300 and far < 4.5 and walled < 6, "%d frames, %.1f m off at the most, %d in a wall" % [n, far, walled])
	ok("man: a camera in the pit's wall, or in a gate's pier, is caught (fault)", not hand.room(Vector3(0, 2, 11.2)) and not hand.room(Vector3(13.6, 2, 1.8)) and hand.room(Vector3(13.6, 2, 0)))
	await frames(2)
	ok("man: from the gong on he is the player's", hand.leads and man.manual)
	# he does nothing of himself
	var at := man.position
	await seconds(1.5)
	ok("man: left alone he stands, and strikes at nobody", attacks(man) == 0 and man.position.distance_to(at) < 0.4, "%d blows, %.2f m" % [attacks(man), man.position.distance_to(at)])
	# he goes where he is sent, as the camera looks. (He is out of the fight's way first: a man who is struck at stands to it)
	var ways := PackedStringArray()
	for w: Array in [[KEY_S, Vector2(0, -1)], [KEY_A, Vector2(-1, 0)], [KEY_D, Vector2(1, 0)], [KEY_W, Vector2(0, 1)]]:
		foe.position = Vector3(8.0, 0, 0)
		man.position = Vector3(-3.0, 0, 0)
		await frames(1)
		var ahead := Vector3(sin(hand.yaw), 0, cos(hand.yaw))
		at = man.position
		key(w[0], true)
		await seconds(0.8)
		key(w[0], false)
		var went := man.position - at
		var along := Vector2(went.dot(ahead.cross(Vector3.UP)), went.dot(ahead))
		if along.length() > 1.0 and along.normalized().dot(w[1]) > 0.97:
			ways.append(OS.get_keycode_string(w[0]))
	ok("man: W, A, S and D walk him, as the camera looks", ways.size() == 4, " ".join(ways))
	# whoever gets between him and the camera is out of the picture for as long
	var eye: Vector3 = arena.cam.global_position
	foe.position = man.position.lerp(Vector3(eye.x, 0, eye.z), 0.6)
	await frames(2)
	var hid: bool = not foe.holder.visible and man.holder.visible
	foe.position = man.position + (man.position - Vector3(eye.x, 0, eye.z)).normalized() * 1.5
	await frames(2)
	ok("man: one who stands between him and the camera is not drawn, one before him is", hid and foe.holder.visible)
	# at the wall, and at each piece of the set, he stops
	var deepest := 0.0
	var missed := PackedStringArray()
	var goals: Array = _to_the_wall() + plan.stage_now.map(func(s: Dictionary) -> Vector3: return s["spot"])
	key(KEY_SHIFT, true)
	for g: Vector3 in goals:
		foe.position = Vector3(-g.x, 0, -g.z).limit_length(5.0)
		man.position = Vector3.ZERO
		face(g)
		key(KEY_W, true)
		var near := INF
		for i in range(75):
			await process_frame
			deepest = maxf(deepest, in_what(man.position))
			near = minf(near, (man.position - g).length())
		key(KEY_W, false)
		if near > 4.6:
			missed.append("%s from %.1f m, at %s" % [g, near, man.position])
	key(KEY_SHIFT, false)
	ok("man: he runs up to the wall and the set, and not into them", deepest == 0.0 and missed.is_empty() and goals.size() == plan.stage_now.size() + 2, "%d goals, %.2f m into them; short of %s" % [goals.size(), deepest, missed])
	ok("man: one in the wall, or in a piece of the set, is caught (fault)", in_what(Vector3(0, 0, 11.5)) > 0.5 and (plan.stage_now.is_empty() or in_what(plan.stage_now[0]["spot"]) > 0.5))
	ok("man: he keeps his nerve", not (arena.combat.fighter(man)["stats"] as KCombatStats).routed)
	# a pause is one for the fight as well, and it is ticked once a frame
	await _clocks(man)


func _blows() -> void:
	choose(host.card_opt, "Matched pair, blade against blade")
	await come_in()
	tap(KEY_J)
	await to_the_gong()
	var man: Node3D = hand.of_side("a")[0]["node"]
	var foe: Node3D = hand.of_side("b")[0]["node"]
	var at := Vector3.ZERO
	# his guard
	tap(KEY_F)
	await frames(2)
	var up: bool = arena.combat.guarding(man)
	tap(KEY_F)
	await frames(2)
	ok("blows: F puts his guard up, and down", up and not arena.combat.guarding(man))
	# (his breath gone he is worn out, and still on his feet)
	var st: KCombatStats = arena.combat.fighter(foe)["stats"]
	var had := st.poise
	st.poise = st.max_poise * 0.1
	ok("blows: one who is worn out has not fallen", arena.combat.condition(foe).contains("worn out") and not arena._is_down(foe), arena.combat.condition(foe))
	st.poise = had
	var brain: KCombatBrain = arena.combat.fighter(man)["brain"]
	tap(KEY_C)
	await frames(1)
	ok("blows: C has him dodge", brain.state == KCombatBrain.State.DODGE and hand._said_lbl.text == "Dodge", hand._said_lbl.text)
	# a blow on its way to him shows before it lands, and Q in its last moment turns it
	var parried := false
	var early := true
	var t1 := plan.t
	while plan.phase == "fight" and not parried and plan.t < t1 + 25.0 and hand.node == man:
		foe.position = foe.position if foe.position.distance_to(man.position) < 2.5 else man.position + Vector3(1.6, 0, 0)
		await process_frame
		var due: float = hand.cross.due
		if due > hand.cross.window and early:
			tap(KEY_Q)                   # (too soon: it is not to work)
			early = brain.has_riposte()
			await seconds(0.25)
		elif due > 0.0 and due <= hand.cross.window and not early:
			tap(KEY_Q)
			parried = brain.has_riposte() and hand._said_lbl.text == "Parry"
	ok("blows: a blow on its way shows, and Q in its last moment parries it, but not before", parried and not early, "in %.1f s" % (plan.t - t1))
	# at him: the mouse looks, W walks, the buttons strike
	foe.position = Vector3(2.5, 0, 0)
	man.position = Vector3(-2.5, 0, 0)
	var told := 0
	var whole := health(foe)
	var b0 := attacks(man)
	var t0 := plan.t
	var dead_on := 0
	var seen := 0
	while plan.phase == "fight" and plan.t < t0 + 25.0 and not (attacks(man) - b0 >= 4 and health(foe) < whole - 0.01) and hand.node == man:
		aim(foe.position)
		seen += 1
		var gap := (foe.position - man.position).length()
		key(KEY_W, gap > 1.5)
		if gap < 1.8 and Engine.get_process_frames() % 15 == 0:
			click(MOUSE_BUTTON_RIGHT if told % 2 == 1 else MOUSE_BUTTON_LEFT)
			told += 1
		dead_on += int(hand.on.get("dead_on", false))
		await process_frame
	key(KEY_W, false)
	var struck := attacks(man) - b0
	ok("blows: told to strike he strikes, no oftener than he is told, and it tells", struck >= 2 and struck <= told and health(foe) < whole - 0.01, "%d told, %d struck, the other man from %.2f to %.2f" % [told, struck, whole, health(foe)])
	ok("blows: the cross finds the man it is on", dead_on > seen * 0.7, "%d of %d frames" % [dead_on, seen])
	# let go, he is his own
	if plan.phase == "fight" and hand.node == man:
		tap(KEY_J)
		ok("blows: J lets him go, and the camera is free", hand.node == null and not man.manual and arena.cam.is_processing() and arena.cam.is_processing_unhandled_input())
		ok("blows: and everyone is drawn", man.holder.visible and foe.holder.visible)
		b0 = attacks(man)
		at = man.position
		while plan.phase == "fight" and attacks(man) == b0 and man.position.distance_to(at) < 0.5 and plan.t < 74.0:
			await process_frame
		ok("blows: and he fights on by himself", attacks(man) > b0 or man.position.distance_to(at) >= 0.5 or plan.phase != "fight")
	tap(KEY_J, true)
	ok("blows: Shift+J takes the next one who stands", plan.phase != "fight" or hand.node != null)
	await seconds(0.4)
	var win: Control = host.ui.status_window
	if leads_now():
		ok("blows: his window has his wounds, and no heading over needs he has none of", win.visible and win._combat_hdr_lbl.visible and not win._need_hdr_lbl.visible)
		win._close_btn.pressed.emit()
		await frames(8)
		ok("blows: and its x lets him go", hand.node == null and not win.visible)


## the champion against two, one of whom loses heart: he runs to the wall and stands there until the bout is over
func _yields() -> void:
	for i in [2, 1, 0]:
		choose(host.who_opt["a"][i], ["Champion", "—", "—"][i])
		choose(host.who_opt["b"][i], ["Blade", "Netter", "—"][i])
	await come_in()
	tap(KEY_J)
	await to_the_gong()
	var man: Node3D = hand.of_side("a")[0]["node"]
	var blade: Node3D = hand.of_side("b")[0]["node"]
	var netter: Node3D = hand.of_side("b")[1]["node"]
	await frames(2)
	var two: String = hand._who_lbl.text
	(arena.combat.fighter(netter)["stats"] as KCombatStats).morale = 1.0
	while plan.phase == "fight" and plan.t < 40.0 and not arena.combat.fighter(netter).is_empty():
		man.position = Vector3.ZERO
		blade.position = Vector3(0, 0, 9.0)
		await process_frame
	ok("yields: one whose heart fails him gives up, on his feet", plan.phase == "fight" and arena.combat.fighter(netter).is_empty() and not arena._is_down(netter), "after %.1f s" % plan.t)
	# (he is looked at from three steps off, and then from close by)
	var at_him := 0
	for gap: float in [3.0, 1.2]:
		for i in range(20):
			blade.position = Vector3(0, 0, 9.0)
			man.position = netter.position - netter.position.normalized() * gap
			aim(netter.position)
			await process_frame
			at_him += int(hand.on.get("node") == netter)
	ok("yields: he is not against the player any more, and no blow goes at him", two.contains("2 against you") and hand._who_lbl.text.contains("1 against you") and at_him == 0,
		"%s; at him in %d frames" % [hand._who_lbl.text, at_him])
	hand.ask("b", 1)
	ok("yields: nor is he to be fought as", hand.node == man and hand.booked.is_empty() and hand._said_lbl.text == "That one has given up", hand._said_lbl.text)
	hand.take("b", 0)
	hand.take_next()
	ok("yields: Shift+J goes past him", hand.node == man)
	# he is in the way all the same
	face(netter.position)
	key(KEY_W, true)
	var near := INF
	for i in range(45):
		blade.position = Vector3(0, 0, 9.0)
		await process_frame
		near = minf(near, man.position.distance_to(netter.position))
	key(KEY_W, false)
	ok("yields: but nobody walks through him", near > hand.MAN_R * 2.0 - 0.02 and near < 1.2, "%.2f m" % near)


## the fight's own clocks over some frames of a bout, and of a pause
func _clocks(man: Node3D) -> void:
	var most := 0.0
	var brains: Array = arena.combat.fighters.map(func(f: Dictionary) -> KCombatBrain: return f["brain"])
	var was: Array = brains.map(func(b: KCombatBrain) -> Array: return [b.state, b.state_time])
	for i in range(90):
		await process_frame
		for j in range(brains.size()):
			if brains[j].state == was[j][0]:
				most = maxf(most, brains[j].state_time - was[j][1])
			was[j] = [brains[j].state, brains[j].state_time]
	ok("man: the bout is ticked once a frame", most > 0.0 and most < DT * 1.05, "%.4f s in a frame of %.4f" % [most, DT])
	tap(KEY_SPACE)
	await frames(2)
	var still := func() -> Array: return brains.map(func(b: KCombatBrain) -> Array: return [b.state, b.state_time, b.actor_3d.position, health(b.actor_3d)])
	var s0: Array = still.call()
	await seconds(0.5)
	ok("man: a pause holds the bout as well", s0 == still.call())
	tap(KEY_SPACE)
	await frames(2)
	ok("man: and he is still in hand after it", hand.node == man)


func _beast() -> void:
	choose(host.card_opt, "An armed man and a condemned one against a tiger")
	await come_in()
	fight_as("E · Tiger")
	await frames(2)
	var tiger: Node3D = hand.of_side("b")[0]["node"]
	ok("beast: a tiger is taken in hand on its way in", hand.node == tiger)
	await to_the_gong()
	ok("beast: it is the player's from the gong on", hand.leads and tiger.manual)
	var b0 := attacks(tiger)
	var told := 0
	var most := 0.0
	var worst := 0.0
	var refused := false
	while plan.phase == "fight" and hand.node == tiger:
		for i in range(2):
			if not refused and arena._is_down(hand.of_side("a")[i]["node"]):
				hand.ask("a", i)
				refused = hand.node == tiger and hand.booked.is_empty()
		var foes: Array = hand.of_side("a").filter(hand.fights)
		if foes.is_empty():
			break
		var foe: Node3D = foes[0]["node"]
		# (what is looked at here comes after a bout it has won, and one that only runs at them and strikes is out cold of the pain after four
		# blows: whoever it goes at is so near that himself that its first blow fells him)
		(arena.combat.fighter(foe)["stats"] as KCombatStats).pain = KCombatStats.KO_PAIN - 5.0
		face(foe.position)
		# (between their bodies: it is kept out of his by the length of its own, and its head is before its paws)
		var gap: float = (foe.position - tiger.position).length() - hand.girth(tiger, foe.position) - hand.girth(foe, tiger.position)
		key(KEY_W, gap > 0.1)
		# (told when it stands ready: a blow told while the last one still swings is thrown after it, and is not in its count)
		var ready: bool = (arena.combat.fighter(tiger)["brain"] as KCombatBrain).state in [KCombatBrain.State.IDLE, KCombatBrain.State.APPROACH]
		if gap < 0.6 and ready and Engine.get_process_frames() % 15 == 0:
			click(MOUSE_BUTTON_LEFT)
			told += 1
		most = maxf(most, (foe.position - tiger.position).length())
		worst = maxf(worst, in_what(tiger.position))
		await process_frame
	key(KEY_W, false)
	var struck := attacks(tiger) - b0
	ok("beast: it goes at a man and strikes when it is told", struck >= 2 and struck <= told, "%d told, %d struck" % [told, struck])
	ok("beast: and keeps off the wall and the set", worst == 0.0, "%.2f m" % worst)
	ok("beast: nobody fights as a man who is down", refused)
	if plan.phase == "after":
		ok("beast: the bout won, it is in hand while the crowd cheers", hand.node == tiger and plan.winner == "b", plan.winner)
		tiger.position = Vector3(8.0, 0, 0)
		face(Vector3(14.0, 0, 0))
		key(KEY_SHIFT, true)
		key(KEY_W, true)
		var out := 0.0
		while plan.phase == "after" and plan.t < arena.SALUTE_S - 0.1:
			await process_frame
			out = maxf(out, tiger.position.x)
		key(KEY_W, false)
		key(KEY_SHIFT, false)
		var front: float = out + arena.half_of(tiger)
		ok("beast: but does not run out by its gate ahead of the bars", absf(front - Plan.PIT_R) < 0.1, "its head %.1f m from the middle, the bars %.1f" % [front, Plan.PIT_R])
		while plan.phase == "after" and plan.t < arena.SALUTE_S + 0.1:
			await process_frame
		await frames(2)
		ok("beast: and then it is let go, and walks out", hand.node == null and not tiger.manual and not tiger.path.is_empty())
	else:
		print("NOTE  beast: the bout was not won by it (%s %s)" % [plan.phase, plan.winner])


func _fall() -> void:
	choose(host.card_opt, "A condemned man, no blade, against a tiger")
	await come_in()
	tap(KEY_J)
	await frames(2)
	var man: Node3D = hand.of_side("a")[0]["node"]
	ok("fall: J takes the first of the W gate", hand.node == man)
	await to_the_gong()
	var t := 0.0
	while plan.phase == "fight" and not arena._is_down(man):
		t = plan.t
		await process_frame
	ok("fall: he falls, for nobody has raised his hands", arena._is_down(man), "%.0f s into the bout" % t)
	await seconds(1.0)
	ok("fall: the camera stays with him for a moment", hand.node == man)
	await seconds(2.5)
	ok("fall: then he is let go, and the camera is free", hand.node == null and arena.cam.is_processing())
	fight_as("W · Champion" if plan.coming()["a"][0] == "champion" else host.as_row.get_child(1).text)
	ok("fall: one asked for now is asked for in the next bout", hand.node == null and hand.booked == ["a", 0], str(hand.booked))
	var p0: Vector3 = arena.cam.position
	key(KEY_S, true)
	await seconds(0.5)
	key(KEY_S, false)
	ok("fall: it flies again", arena.cam.position.distance_to(p0) > 2.0)
