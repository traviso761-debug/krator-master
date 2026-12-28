extends Node3D
## THE POOL TABLE AT ARCHIE'S (2026-12-23; openworld/PLAN-YUNI-CITY.md section 8): draws a KEightBall game
## (krator/games/keightball.gd) on the table the `yuni-archies` pack builds, and lets the player play it.
##   var t := preload("res://krator/games/kpool_table.gd").new()
##   t.setup(meta["poolTable"])                    # the piece's meta: {pos, yaw, w, d, ball_r}; put t under the piece's node
##   add_child(t)                                  # an [E] interactable "Play eight-ball" appears beside the table
## Playing: A/D or the mouse turn the cue, hold Space (or the left button) to draw it back, release to strike; Esc leaves.
## The house player (Archie, or whoever is at the table) takes the other turns with KEightBall.ai_shot. A wager rides on
## the game when the interaction's ctx carries a KMoney (ctx["money"], ctx["player_acct"], ctx["house_acct"], ctx["stake"]):
## the stake moves once, from the loser to the winner, when the eight drops.
## Balls are spheres with the numbered-ball colours (stripes a white ball with a coloured band); no numbers are drawn
## (no lettering on the world, godot/CLAUDE.md 4).

const KEightBall := preload("res://krator/games/keightball.gd")
const KInteractableS := preload("res://krator/interact/kinteractable.gd")

signal game_over(winner: int, result: Dictionary)
signal shot_done(result: Dictionary)

const COLOURS := [Color(0.97, 0.96, 0.90), Color(0.95, 0.78, 0.10), Color(0.10, 0.25, 0.70), Color(0.80, 0.10, 0.10),
		Color(0.35, 0.12, 0.50), Color(0.95, 0.45, 0.08), Color(0.05, 0.45, 0.20), Color(0.45, 0.08, 0.10),
		Color(0.03, 0.03, 0.03)]

var game: RefCounted = null
var felt_y := 0.80
var ball_nodes: Array[Node3D] = []
var cue: Node3D = null
var playing := false
var player_side := 0                 # the player breaks
var aim := 0.0
var charge := 0.0
var charging := false
var house_skill := 0.8
var ai_delay := 0.0
var ctx: Dictionary = {}
var stake := 0
var settled := false
var seed_v := 1
var auto_both := false               # both sides played by the house (a demo or a test)
var interactable: Node3D = null


func setup(meta: Dictionary, p_seed: int = 1) -> void:
	var pp: Array = meta.get("pos", [0.0, 0.8, 0.0])
	position = Vector3(float(pp[0]), 0.0, float(pp[2]))
	rotation.y = float(meta.get("yaw", 0.0))
	felt_y = float(pp[1])
	seed_v = p_seed


func _ready() -> void:
	game = KEightBall.new(seed_v)
	_build_balls()
	_build_cue()
	interactable = KInteractableS.new()
	interactable.prompt = "Play eight-ball"
	interactable.kind = "game"
	interactable.reach = 2.6
	interactable.position = Vector3(-KEightBall.W / 2 - 0.4, felt_y, 0.0)
	interactable.act = Callable(self, "start")
	add_child(interactable)
	_sync()


func _ball_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.18
	m.metallic_specular = 0.6
	return m


func _build_balls() -> void:
	var r := KEightBall.R
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = 2.0 * r
	sm.radial_segments = 20
	sm.rings = 10
	for i in 16:
		var n := Node3D.new()
		n.name = "ball_%d" % i
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		var base: Color = COLOURS[0] if (i == 0 or i >= 9) else COLOURS[i]
		mi.material_override = _ball_mat(base)
		n.add_child(mi)
		if i >= 9:
			var band := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = r * 1.004
			cm.bottom_radius = r * 1.004
			cm.height = r * 1.0
			cm.radial_segments = 20
			band.mesh = cm
			band.material_override = _ball_mat(COLOURS[i - 8])
			band.rotation = Vector3(PI / 2, 0.0, 0.0)
			n.add_child(band)
		add_child(n)
		ball_nodes.append(n)


func _build_cue() -> void:
	cue = Node3D.new()
	cue.name = "cue"
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0065
	cm.bottom_radius = 0.015
	cm.height = 1.45
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.55, 0.36, 0.20)
	m.roughness = 0.4
	mi.material_override = m
	mi.rotation = Vector3(0.0, 0.0, PI / 2)
	mi.position = Vector3(-0.78, 0.0, 0.0)
	cue.add_child(mi)
	add_child(cue)
	cue.visible = false


## [E] at the table: the game begins (KInteractable's act)
func start(c: Dictionary = {}) -> bool:
	ctx = c
	stake = int(c.get("stake", 0))
	settled = false
	game.call("rack")
	playing = true
	aim = 0.0
	_toast("Eight-ball at Archie's: A/D aim, hold Space to strike, Esc to leave" + ("" if stake <= 0 else " (a wager rides on it)"))
	_sync()
	return true


func stop() -> void:
	playing = false
	charging = false
	cue.visible = false


func _toast(s: String) -> void:
	var hud: Variant = ctx.get("hud", null)
	if hud is Object and (hud as Object).has_method("show_toast"):
		(hud as Object).call("show_toast", s)


func _process(dt: float) -> void:
	if game == null:
		return
	if game.get("moving"):
		game.call("step", dt)
		_sync()
		if not game.get("moving"):
			_after_shot()
		return
	if not playing:
		return
	var human: bool = not auto_both and int(game.get("turn")) == player_side
	if human:
		if Input.is_key_pressed(KEY_A):
			aim += dt * 0.9
		if Input.is_key_pressed(KEY_D):
			aim -= dt * 0.9
		if charging:
			charge = minf(1.0, charge + dt * 0.7)
		_place_cue()
	else:
		ai_delay += dt
		cue.visible = true
		if ai_delay > 0.9:
			ai_delay = 0.0
			var s: Dictionary = game.call("ai_shot", house_skill)
			aim = float(s["angle"])
			game.call("shoot", aim, float(s["power"]))
			cue.visible = false


func _unhandled_input(ev: InputEvent) -> void:
	if not playing or game.get("moving") or auto_both or int(game.get("turn")) != player_side:
		return
	if ev is InputEventMouseMotion:
		aim -= (ev as InputEventMouseMotion).relative.x * 0.003
	elif ev is InputEventKey and (ev as InputEventKey).keycode == KEY_ESCAPE and ev.is_pressed():
		stop()
	elif (ev is InputEventKey and (ev as InputEventKey).keycode == KEY_SPACE) or (ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		if ev.is_pressed() and not ev.is_echo():
			charging = true
			charge = 0.0
		elif not ev.is_pressed() and charging:
			charging = false
			game.call("shoot", aim, maxf(0.05, charge))
			cue.visible = false


func _after_shot() -> void:
	var res: Dictionary = game.get("last")
	shot_done.emit(res)
	if res.get("foul", false):
		_toast("Foul: %s" % str(res.get("why", "")))
	var w := int(game.get("winner"))
	if w >= 0:
		_toast("You win." if w == player_side else "The house wins.")
		if not settled and stake > 0 and ctx.has("money"):
			var pa := str(ctx.get("player_acct", "player"))
			var ha := str(ctx.get("house_acct", "till:archies"))
			KEightBall.settle(ctx["money"], pa if w == player_side else ha, ha if w == player_side else pa, stake)
		settled = true
		playing = false
		game_over.emit(w, res)


func _place_cue() -> void:
	var cp: Vector2 = (game.get("pos") as Array)[0]
	var dir := Vector2(cos(aim), sin(aim))
	var back := 0.04 + charge * 0.25
	cue.visible = true
	cue.position = Vector3(cp.x - dir.x * back, felt_y + KEightBall.R + 0.02, cp.y - dir.y * back)
	cue.rotation = Vector3(0.0, -aim, 0.06)


func _sync() -> void:
	var ps: Array = game.get("pos")
	var on: Array = game.get("on_table")
	for i in 16:
		var n := ball_nodes[i]
		n.visible = bool(on[i])
		var p: Vector2 = ps[i]
		n.position = Vector3(p.x, felt_y + KEightBall.R, p.y)
