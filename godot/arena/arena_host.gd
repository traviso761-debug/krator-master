extends Node
## THE THUNDERDOME'S TOOLBAR and the player's say in the show (thunderdome_arena.gd `mount_host`): the shared Krator toolbar
## (krator/host_ui.gd) over the shared fly camera (krator/fly_camera.gd), and on it three rows of the arena's own:
##   now         the bout that is on, or what goes on between two, and the seconds it has left
##   next        who fights next: by lot, one of the eight cards, or a match of one's own, up to three at each gate
##               (KArenaPlan.call_card). "Bring them on" runs the show faster until they come in
##   fight as    one of them, man or beast, to take in hand (arena/arena_hand.gd)
## The show does not wait for any of it, and does without: shots, measurements and tests run with no toolbar unless they mount it.

const Plan := preload("res://arena/arena_plan.gd")
const Hand := preload("res://arena/arena_hand.gd")

const FLY_MPS := 6.0                     # the fly camera at the toolbar's 1x (the pit is 22 m across)
const VIEWS := [["high", "Over the arena"], ["seat", "A seat in the stands"], ["floor", "On the pit floor"], ["box", "The box"], ["gate", "From the W gate to the E"]]
const MEN := ["armed", "netter", "champion", "pitfighter", "unarmed"]
const BEASTS := ["tiger", "lizard", "beetle"]
const NAMES := {"armed": "Blade", "netter": "Netter", "champion": "Champion", "pitfighter": "Pitfighter", "unarmed": "Condemned",
	"tiger": "Tiger", "lizard": "Pit lizard", "beetle": "Shell beetle"}
const SIDES := ["a", "b"]                # who comes in by the W gate, and who by the E
const GATES := {"a": "W", "b": "E"}
const PHASES := {"fill": "The crowd comes in", "enter": "They come in", "fight": "They fight", "after": "It is over", "change": "The set is changed",
	"empty": "The crowd goes home", "interval": "Between two sessions"}
const BRING_STEP := 0.05                 # "Bring them on": steps of the show of this length ...
const BRING_RATE := 12.0                 # ... so many seconds of it to a second during the opening fill ...
const BRING_FAST_RATE := 84.0            # ... and faster across stage hauls / prior bouts so combatants arrive promptly ...
const BRING_MS := 30                     # ... or as many as the machine does in so many milliseconds of a frame
const ROWS_S := 0.2                      # the rows are looked at this often

var arena: Node3D = null
var plan: KArenaPlan = null
var ui: KratorHostUI = null
var hand: Hand = null
var bringing := false
var clock_rate := 0.0                    # the sky's clock, seconds of the day to a second (the show has its own)
var card_opt: OptionButton = null
var who_opt := {"a": [], "b": []}        # side -> its three choosers
var now_lbl: Label = null
var btn_send: Button = null
var btn_bring: Button = null
var btn_crowd: Button = null
var as_row: HFlowContainer = null
var _bring_from := 0
var _rows_t := 0.0
var _shown := ""


func _ready() -> void:
	arena = get_parent() as Node3D
	plan = arena.plan
	arena.cam.speed = FLY_MPS
	ui = KratorHostUI.new()
	ui.name = "HostUI"
	add_child(ui)
	ui.set_standalone_mode(true)
	ui.btn_flora.visible = false
	ui.btn_builds.visible = false
	ui.btn_copy_xz.visible = false
	ui.set_custom_pois(VIEWS.map(func(v: Array) -> Dictionary:
		var at: Array = arena.view_of(v[0])
		return {"label": v[1], "kind": "view", "eye": at[0], "target": at[1], "walk": false, "view": v[0]}))
	ui.poi_selected.connect(func(p: Dictionary) -> void: look(p["view"]))
	ui.speed_selected.connect(func(k: float) -> void: arena.cam.speed = FLY_MPS * k)
	ui.hour_changed.connect(func(h: float) -> void: arena.sky.hour = fposmod(h, 24.0))
	ui.clock_rate_selected.connect(func(r: float) -> void: clock_rate = r)
	ui.gi_toggled.connect(func(on: bool) -> void: arena.sky.env.sdfgi_enabled = on)
	btn_crowd = KratorHostUI._make_btn("Crowd (K)", "Show / hide the spectators (K)", true)
	btn_crowd.button_pressed = arena.crowd_on
	btn_crowd.toggled.connect(func(on: bool) -> void: arena.crowd_on = on)
	ui.row_layers.add_child(btn_crowd)
	_build_rows()
	_build_map()
	hand = Hand.new()
	hand.name = "Hand"
	hand.arena = arena
	hand.ui = ui
	hand.names = NAMES
	add_child(hand)
	for k: Array in [
			["arena_pause", "Settlement & Simulation", "Pause / Go On With The Show", "Space", KEY_SPACE, func() -> void: arena.paused = not arena.paused],
			["arena_send", "Settlement & Simulation", "Send Chosen Fighters Out Immediately", "B", KEY_B, send_out_now],
			["arena_bring", "Settlement & Simulation", "Bring On The Next Bout", "N", KEY_N, bring_on],
			["arena_hand", "Settlement & Simulation", "Take A Fighter In Hand / Let Go", "J", KEY_J, jump_in],
			["arena_next", "Settlement & Simulation", "Take The Next Fighter", "Shift+J", KEY_J, func() -> void: hand.take_next(), true],
			["arena_crowd", "World, Layers & UI", "Show / Hide The Spectators", "K", KEY_K, func() -> void: btn_crowd.button_pressed = not btn_crowd.button_pressed]]:
		ui.register_shortcut(k[0], k[1], k[2], k[3], k[4], k[5], k.size() > 6)
	_sync_rows()


# ---------------------------------------------------------------------------- the rows

func _build_rows() -> void:
	var tips := ui.left_body.get_child(-1) as Label      # (the toolbar's own are for pins and a walker, and there is neither here)
	tips.text = "Drag: look | Middle drag: orbit | Wheel: nearer, farther | WASD, Q, E: fly | Shift: faster"
	now_lbl = KratorHostUI._tag_lbl("")
	now_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.60))
	ui.left_body.add_child(HSeparator.new())
	ui.left_body.add_child(now_lbl)
	card_opt = OptionButton.new()
	card_opt.tooltip_text = "Who fights next. Its set comes in with it, unless another is already on its way: then they fight in that one"
	card_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_opt.add_item("By lot")
	for c: Dictionary in Plan.CARDS:
		card_opt.add_item(_sentence(c["note"]))
	card_opt.add_item("A match of my own")
	card_opt.item_selected.connect(_pick_card)
	btn_send = KratorHostUI._make_btn("Fight now! (B)", "Place the stage set and walk the chosen combatants out through the gates immediately (B)")
	btn_bring = KratorHostUI._make_btn("Bring them on (N)", "Run the show faster until the next bout's fighters come in (N)", true)
	btn_send.pressed.connect(send_out_now)
	btn_bring.pressed.connect(bring_on)
	_row("Next:", [card_opt, btn_send, btn_bring])
	btn_send.add_theme_color_override("font_color", Color(0.72, 1.0, 0.78))
	btn_send.add_theme_stylebox_override("normal", KratorHostUI._box_style(Color(0.11, 0.27, 0.14, 0.96), Color(0.42, 0.86, 0.50, 0.96), 4, 8, 4))
	btn_send.add_theme_stylebox_override("hover", KratorHostUI._box_style(Color(0.16, 0.36, 0.20, 0.98), Color(0.62, 0.96, 0.68, 1.0), 4, 8, 4))
	for side: String in SIDES:
		for i in range(3):
			var o := OptionButton.new()
			o.tooltip_text = "Who comes in by the %s gate (choose any and it is a match of your own)" % GATES[side]
			o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if i > 0:
				o.add_item("—")
			# (two beasts at a gate and no more: the third would walk in inside the second)
			for kind: String in (MEN + BEASTS if i < 2 else MEN):
				o.add_item(NAMES[kind])
				o.set_item_metadata(o.item_count - 1, kind)
			o.item_selected.connect(func(_i: int) -> void: _pick_own())
			who_opt[side].append(o)
		_row("%s gate:" % GATES[side], who_opt[side])
	as_row = HFlowContainer.new()
	ui.left_body.add_child(as_row)


func _row(tag: String, things: Array) -> void:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 4)
	var l := KratorHostUI._tag_lbl(tag)
	l.custom_minimum_size.x = 48.0
	r.add_child(l)
	for c: Button in things:
		KratorHostUI._style_btn(c)
		r.add_child(c)
	ui.left_body.add_child(r)


static func _sentence(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1)


## the bout the player can choose a fighter of: the one that is on, or the one to come
func bout() -> Dictionary:
	return plan.card if plan.phase in ["enter", "fight"] else plan.coming()


func _pick_card(i: int) -> void:
	if i == 0:
		plan.call_card({})
	elif i <= Plan.CARDS.size():
		plan.call_card(Plan.CARDS[i - 1])
	else:
		_pick_own()
	_sync_rows()


func _pick_own() -> void:
	var sides := SIDES.map(func(s: String) -> Array:
		return who_opt[s].map(func(o: OptionButton) -> Variant: return o.get_selected_metadata()).filter(func(k: Variant) -> bool: return k != null))
	plan.call_card(Plan.own_card(sides[0], sides[1]))
	_sync_rows()


## the rows as the show is now: which card is next, who is on it, and whom one may fight as
func _sync_rows() -> void:
	var left := ceili(plan.left())
	now_lbl.text = "%s%s  ·  %s%s" % ["Bout %d of %d: " % [plan.bout_i + 1, Plan.BOUTS_PER_SESSION] if plan.phase in ["enter", "fight", "after"] else "",
		PHASES[plan.phase], "%d s" % left if left > 0 else "they walk out", "  ·  PAUSED" if arena.paused else ""]
	btn_bring.set_pressed_no_signal(bringing)
	btn_bring.disabled = false
	btn_crowd.set_pressed_no_signal(arena.crowd_on)
	var c := bout()
	var next: Dictionary = plan.coming()
	if not hand.booked.is_empty() and hand.booked[1] >= c[hand.booked[0]].size():
		hand.booked = []                 # (the match was changed, and there is no such fighter in it)
	var held: Array = hand.whom()
	var is_now := str([plan.n_bouts, plan.phase, c["a"], c["b"], next["a"], next["b"], plan.called.get("key", ""), held])
	if is_now == _shown:
		return
	_shown = is_now
	card_opt.select(0 if plan.called.is_empty() else Plan.CARDS.find_custom(func(k: Dictionary) -> bool: return k["key"] == plan.called["key"]) + 1)
	if plan.called.get("key", "") == "own":
		card_opt.select(card_opt.item_count - 1)
	for side: String in SIDES:
		for i in range(3):
			var o: OptionButton = who_opt[side][i]
			var kind: Variant = next[side][i] if i < next[side].size() else null
			for j in range(o.item_count):
				if o.get_item_metadata(j) == kind:
					o.select(j)
	for old: Node in as_row.get_children():
		as_row.remove_child(old)
		old.queue_free()
	as_row.add_child(KratorHostUI._tag_lbl("Fight as (J):" if plan.phase in ["enter", "fight"] else "Fight next as (J):"))
	for side2: String in SIDES:
		for i2 in range(c[side2].size()):
			var b := KratorHostUI._make_btn("%s · %s" % [GATES[side2], NAMES[c[side2][i2]]], "Take this fighter in hand as soon as the bout is on", true)
			b.set_pressed_no_signal(held == [side2, i2])
			b.pressed.connect(func() -> void:
				hand.ask(side2, i2)
				_sync_rows())
			as_row.add_child(b)


# ---------------------------------------------------------------------------- what they do

## one of the scene's views (a fighter in hand is let go for it)
func look(view: String) -> void:
	hand.let_go()
	arena.cam_mode = view
	var v: Array = arena.view_of(view)
	arena.cam.look_from(v[0], v[1])


## J: the first who is in the bout, or, between two bouts, the first of the next; again, and it is let go
func jump_in() -> void:
	if hand.node != null:
		hand.let_go()
	elif plan.phase in ["enter", "fight"]:
		hand.take_next()
	else:
		hand.booked = ["a", 0] if hand.booked.is_empty() else []
	_sync_rows()


## clear the sand, set the stage, and walk the chosen combatants out through the gates immediately
func send_out_now() -> void:
	if hand.node != null:
		hand.let_go()
	bringing = false
	arena.call("trigger_bout_now")
	_shown = ""
	_sync_rows()


## the show run fast until the next bout's fighters come in; asked again, it goes on at its own pace
func bring_on() -> void:
	if hand.node != null:
		hand.let_go()
	# If fighters were just spawned behind the rear screen in "enter" and no new card was queued, step them right up to the gate mouth instead of skipping their bout
	if not bringing and plan.phase == "enter" and plan.called.is_empty() and not (arena.fighters as Array).is_empty():
		var all_hidden: bool = (arena.fighters as Array).all(func(f: Dictionary) -> bool:
			return not is_instance_valid(f["node"]) or absf((f["node"] as Node3D).position.x) > Plan.GATEWAY[1])
		if all_hidden:
			arena.paused = false
			arena.crowd_waits = true
			for _k in range(80):
				if plan.phase != "enter":
					break
				var reached: bool = (arena.fighters as Array).any(func(f2: Dictionary) -> bool:
					return is_instance_valid(f2["node"]) and absf((f2["node"] as Node3D).position.x) <= Plan.GATEWAY[1] + 1.2)
				if reached:
					break
				arena.fast_stepping = true
				arena._process(BRING_STEP)
				arena.fast_stepping = false
			arena.crowd_waits = false
			_sync_rows()
			return
	bringing = not bringing
	_bring_from = plan.n_bouts
	if bringing:
		arena.paused = false
	_sync_rows()


## (these are the show's own steps, only more of them to a frame: nothing is skipped)
func _bring(dt: float) -> void:
	var t0 := Time.get_ticks_msec()
	arena.crowd_waits = true
	var rate := BRING_RATE if (plan.phase == "fill" and plan.t < 61.0) else BRING_FAST_RATE
	var n_steps := clampi(ceili(dt * rate / BRING_STEP), 1, 200)
	for i in range(n_steps):
		var is_last := i == n_steps - 1
		arena.fast_stepping = not is_last
		arena._process(BRING_STEP)
		arena.fast_stepping = false
		bringing = plan.n_bouts == _bring_from
		if not bringing or Time.get_ticks_msec() - t0 > BRING_MS:
			for f_p: Dictionary in arena.fighters:
				if is_instance_valid(f_p["node"]) and f_p["node"] is KFightBody:
					(f_p["node"] as Node3D).call("step", 0.0)
			break
	arena.crowd_waits = false


func _process(dt: float) -> void:
	if bringing:
		_bring(dt)
	if clock_rate > 0.0:
		arena.sky.hour = fposmod(arena.sky.hour + dt * clock_rate / 3600.0, 24.0)
	ui.sync_standalone_state("Thunderdome", arena.sky.hour, clock_rate, arena.sky.env.sdfgi_enabled, false)
	_rows_t -= dt
	if _rows_t <= 0.0:
		_rows_t = ROWS_S
		_sync_rows()
	if not ui.chrome_visible:
		return
	ui.coords_lbl.text = KratorHostUI.format_standalone_coords(arena.cam, 0.0, null)
	if ui.minimap_open:
		_step_map()


# ---------------------------------------------------------------------------- the map

func _build_map() -> void:
	var m := ui.minimap
	m.set_frame(-32.0, 32.0, -32.0, 32.0)
	var ring := func(r: float, y: float, col: String, what: String) -> void: m.add_disc(0.0, 0.0, r, {"y": y, "col": Color(col), "name": what})
	ring.call(Plan.SCREEN_R, 0.0, "4a3f33", "The stands")
	ring.call(Plan.PODIUM_R, 1.0, "2c261f", "The ring corridor")
	for sx: float in [-1.0, 1.0]:
		m.add_rect(sx * Plan.PIT_R, sx * (Plan.SCREEN_R + 0.6), -Plan.CORRIDOR_HALF, Plan.CORRIDOR_HALF, {"y": 2.0, "col": Color("2c261f"), "name": "The %s gate" % ("E" if sx > 0.0 else "W")})
		m.add_label(sx * 27.5, 0.0, "E" if sx > 0.0 else "W")
	ring.call(Plan.PIT_R + 0.7, 3.0, "6b5a45", "The pit's wall")
	ring.call(Plan.PIT_R, 4.0, "a08a62", "The pit")
	m.add_rect(-Plan.BOX_W * 0.5, Plan.BOX_W * 0.5, -Plan.BOX_R0 - Plan.BOX_D, -Plan.BOX_R0, {"y": 5.0, "col": Color("5b2a86"), "name": "The box"})
	ui.minimap_title.text = "MAP — THE ARENA"
	ui.minimap_picked.connect(func(xz: Vector2, _shift: bool, _rec: Dictionary) -> void:
		hand.let_go()
		arena.cam.look_from(Vector3(xz.x, 7.0, xz.y + 9.0), Vector3(xz.x, 1.0, xz.y)))


func _step_map() -> void:
	var dots: Array = []
	for s: Dictionary in plan.stage_now:
		var at: Dictionary = plan.piece_at(s)
		if at["shown"]:
			dots.append({"x": at["pos"].x, "z": at["pos"].z, "col": Color("3a3026"), "r": 4.0})
	for f: Dictionary in arena.fighters:
		if is_instance_valid(f["node"]):
			var p: Vector3 = f["node"].position
			var col := Color(0.35, 0.35, 0.35) if arena._is_down(f["node"]) else (Color(0.40, 0.78, 1.0) if f["side"] == "party" else Color(1.0, 0.42, 0.30))
			dots.append({"x": p.x, "z": p.z, "col": Color(1.0, 0.92, 0.40) if f["node"] == hand.node else col, "r": 4.5})
	ui.minimap.dynamic_dots = dots
	var o: Vector3 = arena.cam.global_position
	var d: Vector3 = -arena.cam.global_transform.basis.z
	ui.minimap.set_viewer(Vector2(o.x, o.z), Vector2(d.x, d.z))
