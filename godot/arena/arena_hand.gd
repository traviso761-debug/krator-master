extends Node
## A FIGHTER IN HAND (arena/arena_host.gd): any fighter of the bout, man or beast, walked and struck with by the player from over its
## shoulder. It comes in by its gate like the others, the camera behind it; it is the player's from the gong until it falls or the winners
## walk out, and then, or whenever the player lets go, it is its own again.
##   WASD walks it, as the camera looks, and Shift runs   ·   the mouse looks, its wheel nears the camera
##   left button a light blow, right a heavy one: at whom the cross is on and where on him, or else at whoever is before it
##   Q parries, C dodges, F is the guard, up and down      ·   J or Escape lets go, Shift+J takes the next, Tab frees the pointer
## A blow on its way to it is a red ring closing on the cross. The engine lets a blow be parried in its last tenth or two of a second only,
## by skill (KCombatBrain.get_parry_window_sec): there the ring is gold.
## The bout stays the engine's (krator/party/kparty_combat.gd): it is given orders as for a party's member walked by hand (`manual`, strike,
## defend, use_guard), and its fighter has the skills and the wounds it had. The pit holds it as it holds everyone (KArenaPlan.hold); this
## keeps it off the others besides, whom one led by the engine walks round; and it does not lose its nerve, which is the player's.

const Plan := preload("res://arena/arena_plan.gd")

const MOUSE := 0.0026                    # radians to a pixel
const SHOULDER := 0.45                   # the camera stands this far to a man's right, and so far behind him
const BACK := [1.3, 5.5]
const NEAR_M := 2.6                      # a blow at nobody goes at the nearest foe with no more between the two than this ...
const NEAR_COS := 0.35                   # ... and before the camera
const SLACK := 0.08                      # how far off a limb the cross may be and still be on it
const DOWN_S := 2.5                      # the camera stays this long with a fighter who has fallen
const COME_S := 0.45                     # and comes to one taken in hand in this time
const MAN_R := 0.38                      # the room a man takes, either way
const PIECE_H := 2.4                     # what the camera keeps out of round a piece of the set
const HELP := "WASD walk · Shift run · Left light blow · Right heavy blow · Q parry as the ring turns gold · C dodge · F guard · J let go · Tab pointer"

var arena: Node3D = null
var ui: KratorHostUI = null
var names := {}                          # kind -> what the player reads
var booked: Array = []                   # [side "a" | "b", which of its side]: asked for, and taken as soon as the bout is on
var rec := {}                            # the scene's record of the one in hand (thunderdome_arena.gd `fighters`)
var node: Node3D = null                  # its body; null, there is none in hand
var leads := false                       # it is the player's: from the gong on (before it, only the camera goes with it)
var yaw := 0.0                           # the way the camera looks: +z at 0, as a body faces
var pitch := -0.12
var back := 2.7
var on := {}                             # what a blow would go at: {node, zone, gap, dead_on (the cross is on it)}
var pointer_free := false                # the mouse points, for the toolbar, and does not look round
var cross: Control = null
var _hud: CanvasLayer = null
var _aim_lbl: Label = null
var _said_lbl: Label = null
var _who_lbl: Label = null
var _help_lbl: Label = null
var _was := {}                           # what is given back with it
var _fell := 0.0
var _said_t := 0.0
var _still_t := 0.0                      # since the player last looked round
var _status_t := 0.0
var _room_k := 1.0
var _come := 1.0
var _from := Transform3D.IDENTITY
var _body_open := true


class Cross extends Control:
	var col := Color(1, 1, 1, 0.55)
	var due := 0.0                       # seconds until the blow that is on its way lands (0: there is none) ...
	var window := 0.0                    # ... and in how many of the last of them it can be parried

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var c := size * 0.5
		for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			draw_line(c + d * 5.0, c + d * 11.0, Color(0, 0, 0, col.a * 0.7), 4.0)
			draw_line(c + d * 5.0, c + d * 11.0, col, 2.0)
		draw_circle(c, 1.5, col)
		if due > 0.0:
			var now := due <= window
			draw_arc(c, 17.0 + maxf(0.0, due - window) * 130.0, 0.0, TAU, 48, Color(1.0, 0.82, 0.30) if now else Color(1.0, 0.32, 0.22, 0.85), 5.0 if now else 2.5, true)


func _ready() -> void:
	_hud = CanvasLayer.new()
	_hud.layer = 9                       # (under the toolbar's panels)
	add_child(_hud)
	cross = Cross.new()
	_hud.add_child(cross)
	_aim_lbl = _label(Vector2(0.5, 0.5), 34.0, 15)
	_said_lbl = _label(Vector2(0.5, 0.68), 0.0, 20)
	_who_lbl = _label(Vector2(0.5, 1.0), -66.0, 16)
	_help_lbl = _label(Vector2(0.5, 1.0), -34.0, 12)
	_help_lbl.text = HELP
	_hud_on(false)
	ui.status_window.connect("closed", let_go)      # (its x lets go)


func _label(at: Vector2, down: float, px: int) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", Color(0.97, 0.93, 0.82))
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03, 0.9))
	l.add_theme_constant_override("outline_size", 6)
	l.anchor_left = at.x
	l.anchor_right = at.x
	l.anchor_top = at.y
	l.anchor_bottom = at.y
	l.offset_top = down
	l.offset_bottom = down
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hud.add_child(l)
	return l


func _hud_on(yes: bool) -> void:
	for c: Control in [cross, _aim_lbl, _who_lbl, _help_lbl]:
		c.visible = yes


## a word to the player, for a moment
func say(text: String, seconds: float = 1.6) -> void:
	_said_lbl.text = text
	_said_t = seconds


# ---------------------------------------------------------------------------- whom

func of_side(side: String) -> Array:
	return arena.fighters.filter(func(f: Dictionary) -> bool: return f["side"] == ("party" if side == "a" else "foe"))


## who is in hand, or asked for: [side, which of it], [] for nobody
func whom() -> Array:
	for side: String in ["a", "b"] if node != null else []:
		var i := of_side(side).find(rec)
		if i >= 0:
			return [side, i]
	return booked


## this one: at once if the bout is on, else as soon as it is (asked for again, it is let go)
func ask(side: String, i: int) -> void:
	if whom() == [side, i]:
		booked = []
		let_go()
	elif not arena.plan.phase in ["enter", "fight"]:
		booked = [side, i]
	elif not take(side, i):
		var one := of_side(side).slice(i, i + 1)
		say("That one has given up" if not one.is_empty() and stands(one[0]) else "That one is down")


func take(side: String, i: int) -> bool:
	var list := of_side(side)
	if not arena.plan.phase in ["enter", "fight"] or i >= list.size() or not fights(list[i]):
		return false
	let_go()
	booked = []
	rec = list[i]
	node = rec["node"]
	leads = false
	yaw = node.yaw
	pitch = -0.12
	_fell = 0.0
	_still_t = 9.0
	_room_k = 1.0
	_come = 0.0
	_from = arena.cam.global_transform
	arena.cam.set_process(false)
	arena.cam.set_process_unhandled_input(false)
	arena.cam.set("_drag", 0)            # (a button held as it was taken: its release is not the camera's any more)
	_point(false)
	_body_open = ui.left_body.visible
	ui.left_body.visible = false
	_hud_on(true)
	say("The %s of the %s gate is yours" % [names[rec["kind"]], rec["home"]] + (" from the gong on" if arena.plan.phase == "enter" else ""), 2.6)
	return true


## the next fighter who is in the bout, the W gate's before the E gate's
func take_next() -> void:
	var all := of_side("a") + of_side("b")
	var at := all.find(rec)
	for k in range(1, all.size() + 1):
		var f: Dictionary = all[(at + k) % all.size()]
		if fights(f):
			var side := "a" if f["side"] == "party" else "b"
			take(side, of_side(side).find(f))
			return


func stands(f: Dictionary) -> bool:
	return is_instance_valid(f["node"]) and not arena._is_down(f["node"])


## he stands, and from the gong on he is in the bout still: one whose heart fails him gives it up and stands by until it is over
func fights(f: Dictionary) -> bool:
	return stands(f) and (arena.combat == null or not arena.combat.fighter(f["node"]).is_empty())


## its own again, where it stands; and the camera free to fly from where it is
func let_go() -> void:
	if rec.is_empty():
		return
	var c := _fight()
	if leads and not c.is_empty():
		node.manual = false
		(c["ai"] as KCombatAI).auto_face = true
		(c["stats"] as KCombatStats).fearless = _was["fearless"]
		(c["brain"] as KCombatBrain).set_stance(_was["stance"])
	node = null
	rec = {}
	leads = false
	on = {}
	arena.cam.set_process(true)
	arena.cam.set_process_unhandled_input(true)
	_point(true)
	_unveil(Vector3.ZERO)
	ui.left_body.visible = _body_open
	ui.show_selection_status({})
	_hud_on(false)


func _point(free: bool) -> void:
	pointer_free = free
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if free else Input.MOUSE_MODE_CAPTURED


func _exit_tree() -> void:
	if not rec.is_empty():
		_point(true)


## the engine's record of it, {} before the gong
func _fight() -> Dictionary:
	return arena.combat.fighter(node) if arena.combat != null and is_instance_valid(node) else {}


# ---------------------------------------------------------------------------- the keys

## (while the mouse looks round it is all the fighter's, before any panel that lies under the pointer; free, the panels come first)
func _input(ev: InputEvent) -> void:
	if node != null and not pointer_free:
		_take(ev)


func _unhandled_input(ev: InputEvent) -> void:
	if node != null and pointer_free:
		_take(ev)


func _take(ev: InputEvent) -> void:
	var mine := true
	if ev is InputEventMouseMotion:
		mine = not pointer_free
		if mine:
			look_round(ev.relative)
	elif ev is InputEventMouseButton:
		if ev.pressed:
			match ev.button_index:
				MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
					if pointer_free:
						_point(false)
					else:
						blow(ev.button_index == MOUSE_BUTTON_RIGHT)
				MOUSE_BUTTON_WHEEL_UP:
					back = maxf(back - 0.3, BACK[0])
				MOUSE_BUTTON_WHEEL_DOWN:
					back = minf(back + 0.3, BACK[1])
	elif ev is InputEventKey:
		match ev.keycode:
			KEY_Q, KEY_C, KEY_F:
				if ev.pressed and not ev.echo:
					ward({KEY_Q: "parry", KEY_C: "dodge", KEY_F: "block"}[ev.keycode])
			KEY_TAB:
				if ev.pressed and not ev.echo:
					_point(not pointer_free)
			KEY_ESCAPE:
				if ev.pressed:
					let_go()
			KEY_W, KEY_A, KEY_S, KEY_D, KEY_COMMA, KEY_PERIOD:
				pass                     # (walking is read each frame; the toolbar's next and last view would take the player off the sand)
			_:
				mine = false
	else:
		mine = false
	if mine:
		get_viewport().set_input_as_handled()


func look_round(px: Vector2) -> void:
	yaw = wrapf(yaw - px.x * MOUSE, -PI, PI)
	pitch = clampf(pitch - px.y * MOUSE, -1.1, 0.7)
	_still_t = 0.0


## a blow, light or heavy, at what the cross is on
func blow(heavy: bool) -> Dictionary:
	if not leads or _fell > 0.0:
		return {}
	if on.is_empty():
		say("Nobody in front of you")
		return {}
	var r := {}
	# (where the cross is, or, where it has no blow that goes there, as near as it has one)
	for zone: String in [on["zone"], "chest", "stomach", "head", "left_leg", "right_leg"]:
		r = arena.combat.strike(node, on["node"], zone, heavy)
		if r["ok"] or not String(r["why"]).begins_with("Nothing"):
			break
	say(r["label"] if r["ok"] else ("No blow of yours gets there" if r["why"].begins_with("Nothing") else r["why"]))
	return r


func ward(kind: String) -> Dictionary:
	if not leads or _fell > 0.0:
		return {}
	var r: Dictionary = arena.combat.use_guard(node, kind)
	say(r["why"])
	return r


# ---------------------------------------------------------------------------- each frame, after the show's

func _process(dt: float) -> void:
	_said_t -= dt
	_said_lbl.visible = _said_t > 0.0
	_said_lbl.modulate.a = clampf(_said_t * 2.0, 0.0, 1.0)
	if not booked.is_empty():
		take(booked[0], booked[1])
	if rec.is_empty():
		return
	var plan: KArenaPlan = arena.plan
	# (the winners go off by themselves, and the scene has just sent them)
	if not is_instance_valid(node) or not plan.phase in ["enter", "fight", "after"] or (plan.phase == "after" and plan.t > arena.SALUTE_S * plan.pace):
		say("It is over: " + verdict(), 3.0)
		let_go()
		return
	_still_t += dt
	if not leads:
		_lead()
	if arena._is_down(node):
		on = {}
		_fell += dt
		if _fell > DOWN_S:
			let_go()
			return
		say("You are down", 0.5)
	elif leads:
		_steer(dt)
	_see(dt)
	_tell(dt)


## from the gong on: the engine's own head stands back
func _lead() -> void:
	var c := _fight()
	if c.is_empty():
		return
	leads = true
	var st := c["stats"] as KCombatStats
	_was = {"fearless": st.fearless, "stance": (c["brain"] as KCombatBrain).stance}
	if st.routed:
		KCombatMorale.recover(st)
	st.fearless = true
	node.manual = true
	node.stop()
	_still_t = 0.0


func _steer(dt: float) -> void:
	var key := func(k: Key) -> float: return 1.0 if Input.is_key_pressed(k) else 0.0
	var ahead := Vector3(sin(yaw), 0.0, cos(yaw))
	var way: Vector3 = ahead * (key.call(KEY_W) - key.call(KEY_S)) + ahead.cross(Vector3.UP) * (key.call(KEY_D) - key.call(KEY_A))
	var free: bool = arena.combat.can_walk(node)
	(_fight()["ai"] as KCombatAI).auto_face = way == Vector3.ZERO       # (walking it looks where it goes, standing at the blow that comes)
	if way != Vector3.ZERO and free:
		# (a body runs to what is further off than RUN_OVER, and walks to what is nearer)
		node.go_to([node.position + way.normalized() * (node.RUN_OVER + 2.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0)])
	elif not node.path.is_empty():
		node.stop()
	node.position = arena.plan.hold(apart(node.position), arena.half_of(node))       # (in hand it stays in the pit, its gates open or not)
	_aim()
	if way == Vector3.ZERO and free and not on.is_empty():
		var to: Vector3 = on["node"].position - node.position
		node.yaw = lerp_angle(node.yaw, atan2(to.x, to.z), clampf(dt * 8.0, 0.0, 1.0))


## how far a beast's body goes past a man's from `at` toward a place, turned as it is: 0 for a man
static func body(n: Node3D, at: Vector3, toward: Vector3) -> float:
	return (n as KCombatCreature).bulk(at, n.yaw, toward) if n is KCombatCreature else 0.0


## the room a body takes round its middle toward a place, all told
static func girth(n: Node3D, toward: Vector3) -> float:
	return MAN_R + body(n, n.position, toward)


## the nearest place to `at` where the one in hand is not in any of the others who stand: nearer than a man's room to a man, or to a beast's
## body, which is as long and as wide as it is on that side (KCombatCreature.bulk; it shoves aside whoever it turns against, him too:
## KPartyCombat._ease_apart)
func apart(at: Vector3) -> Vector3:
	for f: Dictionary in arena.fighters:
		if f["node"] == node or not stands(f):
			continue
		var off: Vector3 = (at - f["node"].position) * Vector3(1, 0, 1)
		var room := 2.0 * MAN_R + body(node, at, f["node"].position) + body(f["node"], f["node"].position, at)
		if off.length() < room and off.length() > 0.01:
			at += off.normalized() * (room - off.length())
	return at


## what a blow would go at: the foe under the cross and the part of him it is on; or, with nobody under it or only one out of reach, the
## nearest before the camera
func _aim() -> void:
	var o: Vector3 = arena.cam.global_position
	var d: Vector3 = -arena.cam.global_transform.basis.z
	var under := {}
	var before := {}
	for f: Dictionary in arena.fighters:
		if f["side"] == rec["side"] or not fights(f):
			continue
		var foe: Node3D = f["node"]
		var to: Vector3 = (foe.position - node.position) * Vector3(1, 0, 1)
		var gap := to.length() - girth(foe, node.position) - girth(node, foe.position)
		var hit := beast_zone(foe, o, d) if foe is KCombatCreature else KCombatHitbox.zone_on_ray(foe.fig.skeleton, o, d, SLACK)
		if not hit.is_empty() and (under.is_empty() or hit["s"] < under["s"]):
			under = {"node": foe, "zone": hit["zone"], "s": hit["s"], "gap": gap, "dead_on": true}
		if gap < before.get("gap", NEAR_M) and to.normalized().dot(Vector3(sin(yaw), 0.0, cos(yaw))) > NEAR_COS:
			before = {"node": foe, "zone": "chest", "gap": gap, "dead_on": false}
	on = before if under.is_empty() or (under["gap"] > NEAR_M and not before.is_empty()) else under


## the part of a beast a look is on, as KCombatHitbox.zone_on_ray has a man's: where it goes into the block of the beast's size
static func beast_zone(b: KCombatCreature, o: Vector3, d: Vector3) -> Dictionary:
	var size: Vector3 = b.spec["size"]
	var to := b.global_transform.affine_inverse()
	var box := AABB(Vector3(-size.x * 0.5, 0.0, -size.z * 0.5), size).grow(SLACK)
	var p: Variant = box.intersects_ray(to * o, to.basis * d)
	if p == null:
		return {}
	var zone := "stomach"
	if p.z > size.z * 0.28:
		zone = "head"
	elif p.y < size.y * 0.35:
		zone = "left_leg" if p.x > 0.0 else "right_leg"
	elif p.z > 0.0:
		zone = "chest"
	return {"zone": zone, "s": (p - to * o).length()}


# ---------------------------------------------------------------------------- the camera

func _see(dt: float) -> void:
	# (coming in, it goes along behind; once the player looks round, it is the player's)
	if not leads and _still_t > 1.5:
		yaw = lerp_angle(yaw, node.yaw, clampf(dt * 2.5, 0.0, 1.0))
	var look := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var beast := node as KCombatCreature
	var head := node.position + Vector3(0, beast.spec["size"].y + 0.45 if beast != null else 1.62, 0)
	var arm: Vector3 = -look * (back + (beast.spec["size"].z * 0.6 if beast != null else 0.0)) + look.cross(Vector3.UP).normalized() * (0.0 if beast != null else SHOULDER)
	# as far back as there is room: at once nearer before a wall, and by degrees out again
	var k := 0.0
	while k < 1.0 and room(head + arm * (k + 0.05)):
		k += 0.05
	_room_k = minf(k, _room_k + dt * 1.5)
	var eye := head + arm * _room_k
	arena.cam.look_from(eye, eye + look * 6.0)
	_unveil(eye)
	if _come < 1.0:
		_come = minf(1.0, _come + dt / COME_S)
		arena.cam.global_transform = _from.interpolate_with(arena.cam.global_transform, smoothstep(0.0, 1.0, _come))


## whoever stands between the camera and the one in hand is not drawn while he does; with nobody in hand all of them are
func _unveil(eye: Vector3) -> void:
	for f: Dictionary in arena.fighters:
		if not is_instance_valid(f["node"]):
			continue
		var n: Node3D = f["node"]
		var drawn: Node3D = n if n is KCombatCreature else n.holder
		var before := false
		if node != null and n != node and stands(f):
			var it := Vector2(node.position.x, node.position.z)
			var by := Vector2(n.position.x, n.position.z)
			var near := Geometry2D.get_closest_point_to_segment(by, Vector2(eye.x, eye.z), it)
			before = near != it and by.distance_to(near) < girth(n, Vector3(near.x, 0.0, near.y)) + (0.25 if drawn.visible else 0.4)
		drawn.visible = not before


## can the camera be here: over the sand and out of the set's pieces, in a gate's corridor between its piers and under its lintel, or out on the plaza
func room(p: Vector3) -> bool:
	var r := Vector2(p.x, p.z).length()
	if p.y < 0.25:
		return false
	if r > Plan.PIT_R - 0.3:
		return r > Plan.SCREEN_R + 0.4 or (absf(p.z) < Plan.PIER_IN - 0.2 and p.y < Plan.LINTEL - 0.2)
	return p.y > PIECE_H or not arena.plan.stage_now.any(func(s: Dictionary) -> bool:
		var q: Vector3 = Transform3D(Basis(Vector3.UP, s["yaw"]), s["spot"]).affine_inverse() * p
		return absf(q.x) < Plan.PIECES[s["kind"]][2] + 0.2 and absf(q.z) < Plan.PIECES[s["kind"]][3] + 0.2)


# ---------------------------------------------------------------------------- what the player reads

func called(f: Dictionary) -> String:
	return "%s, %s gate" % [names[f["kind"]], f["home"]]


func verdict() -> String:
	return {"a": "the W gate has won", "b": "the E gate has won"}.get(arena.plan.winner, "a draw")


func _tell(dt: float) -> void:
	var plan: KArenaPlan = arena.plan
	var chrome := ui.chrome_visible
	_help_lbl.visible = chrome
	_who_lbl.visible = chrome
	_aim_lbl.visible = chrome
	cross.visible = leads and _fell <= 0.0
	var goes := "%d s to the gong" % ceili(plan.left())
	if plan.phase == "fight":
		goes = "%d against you   ·   %d s" % [of_side("b" if rec["side"] == "party" else "a").filter(fights).size(), ceili(plan.left())]
	elif plan.phase == "after":
		goes = verdict()
	_who_lbl.text = "%s   ·   %s" % [called(rec), goes]
	var col := Color(1, 1, 1, 0.5)
	_aim_lbl.text = ""
	if leads and not on.is_empty():
		var f: Dictionary = arena.fighters.filter(func(g: Dictionary) -> bool: return g["node"] == on["node"])[0]
		col = Color(1.0, 0.82, 0.30, 0.95) if on["dead_on"] else Color(1, 1, 1, 0.8)
		_aim_lbl.text = "%s%s\n%s" % [called(f), " · " + String(on["zone"]).replace("_", " ") if on["dead_on"] else "", arena.combat.condition(on["node"])]
	var br := _fight().get("brain") as KCombatBrain
	var blow_in: Dictionary = (br.director as KCombatDirector).find_incoming_exchange_for(br) if leads else {}
	cross.due = blow_in["contact_t"] - blow_in["elapsed"] if not blow_in.is_empty() else 0.0
	cross.window = br.get_parry_window_sec() if leads else 0.0
	cross.col = col
	cross.queue_redraw()
	_status_t -= dt
	if _status_t <= 0.0:
		_status_t = 0.2
		if leads:
			var s: Dictionary = arena.combat.status_of(node)
			s.merge({"kind": "npc", "badge": "In your hand", "name": called(rec), "subtitle": "", "activity_text": "Down" if _fell > 0.0 else "Fighting"})
			ui.show_selection_status(s)
