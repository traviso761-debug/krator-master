class_name KGameMode
extends Node
## Dev mode and game mode, for any open-world scene (EH, Oidong, Esper, the Party Yard, the Xanadu sphere, 01's
## `xanadu_open.gd`): one host node, not a copy per world.
##
## Dev mode is the world as it is built today: the fly camera, the [T] tuner, the dev panels and HUDs. Game mode hands
## the world to the party: the host's game camera, its game HUD, its own input. The toggle swaps only what is drawn and
## who takes the keys. It never touches the world or the sim: the host's clock keeps stepping in both modes, and two
## toggles leave every record as it would have been without them (tests/game_mode_test.gd proves it).
##
## A host takes it so (the hook for any scene; nothing else is needed on this side):
##   var gm := KGameMode.attach(self, {
##       "dev": [tuner_panel, polity_hud, status_lbl],      # drawn only in dev mode (their visibility is kept and given back)
##       "game": [party_hud],                               # drawn only in game mode
##       "dev_camera": cam, "game_camera": party_cam,       # either may be null: the host moves one camera itself
##       "on_change": func(game: bool) -> void: ...,        # the host's own swap: mouse mode, which input it reads
##       "start": "dev",                                    # or "game"; --mode=game|dev on the command line wins
##       "clock": {},                                       # the shared clock control (krator/game_clock.gd): gm.clock
##   })
##   gm.register_dev(node) / gm.register_game(node)          # panels made later (a party HUD made when the party is)
##   if gm.is_game(): ...                                    # in the host's own input handlers
##   KGameMode.of(any_node)                                  # the scene's toggle, from anywhere in its tree (or null)
## The toggle key is F9 (`key`; `allow_key = false` for a host that toggles it itself). `mode_changed(game)` fires after
## the swap. A dev node hidden by its own panel key while in dev mode stays as the player left it: on the way back from
## game mode each gets the visibility it had on the way in.

signal mode_changed(game: bool)

const GROUP := "krator_game_mode"
const KEY_DEFAULT := KEY_F9

var game := false
var key: Key = KEY_DEFAULT
var allow_key := true
var dev_nodes: Array = []
var game_nodes: Array = []
var dev_camera: Camera3D = null
var game_camera: Camera3D = null
var on_change: Callable = Callable()
var toggles := 0                        # how many times the mode has changed (a HUD or a test may read it)
var _kept_vis := {}                     # dev node -> its visibility when game mode hid it


var clock: KGameClock = null    # the shared clock control, when attach was given {"clock": {...}} (krator/game_clock.gd)


## a toggle under `host`, set up from `o` (see the header); the command line's --mode=game|dev wins over o.start
static func attach(host: Node, o: Dictionary = {}) -> KGameMode:
	var gm := KGameMode.new()
	gm.name = "GameMode"
	for n: Variant in o.get("dev", []):
		gm.register_dev(n as Node)
	for n2: Variant in o.get("game", []):
		gm.register_game(n2 as Node)
	gm.dev_camera = o.get("dev_camera") as Camera3D
	gm.game_camera = o.get("game_camera") as Camera3D
	if o.has("on_change"):
		gm.on_change = o["on_change"] as Callable
	if o.has("key"):
		gm.key = int(o["key"]) as Key
	host.add_child(gm)
	# the shared clock control (krator/game_clock.gd, D12): its keys work in game mode, its HUD row is game mode's
	if o.get("clock") is Dictionary:
		var co: Dictionary = (o["clock"] as Dictionary).duplicate()
		co["mode"] = gm
		gm.clock = KGameClock.attach(host, co)
		if gm.clock.hud != null:
			gm.register_game(gm.clock.hud)
	var start := str(o.get("start", "dev"))
	if from_menu != "":
		start = from_menu
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			start = a.trim_prefix("--mode=")
	gm.game = false
	gm._apply()
	if start == "game":
		gm.set_game(true)
	return gm


## THE MENUS' CHOICE (krator/home/mode_switch.gd): the mode a world opened from the home screen or the Gallery starts in. Kept
## between runs; a headless run reads no one's choice unless a test names a file of its own
static var choice_path := "user://worlds_mode.txt" if DisplayServer.get_name() != "headless" else ""
static var from_menu := ""                # set as an entry opens (KratorGalleryNav.open_entry); "" when nothing was
static var _choice := ""


static func menu_choice() -> String:
	if _choice == "":
		_choice = "game" if choice_path != "" and FileAccess.file_exists(choice_path) \
			and FileAccess.get_file_as_string(choice_path).strip_edges() == "game" else "dev"
	return _choice


static func set_menu_choice(mode: String) -> void:
	_choice = "game" if mode == "game" else "dev"
	if choice_path != "":
		var f := FileAccess.open(choice_path, FileAccess.WRITE)
		if f != null:
			f.store_string(_choice)


## the toggle of the scene `n` stands in (the first in its tree), or null
static func of(n: Node) -> KGameMode:
	if n == null or not n.is_inside_tree():
		return null
	var g := n.get_tree().get_first_node_in_group(GROUP)
	return g as KGameMode


func _enter_tree() -> void:
	add_to_group(GROUP)


func is_game() -> bool:
	return game


func is_dev() -> bool:
	return not game


func register_dev(n: Node) -> void:
	if n == null or dev_nodes.has(n):
		return
	dev_nodes.append(n)
	if game:
		_kept_vis[n] = _visible(n)
		_show(n, false)


func register_game(n: Node) -> void:
	if n == null or game_nodes.has(n):
		return
	game_nodes.append(n)
	_show(n, game)


func toggle() -> bool:
	set_game(not game)
	return game


func set_game(on: bool) -> void:
	if on == game:
		return
	game = on
	toggles += 1
	if on:
		for n: Variant in dev_nodes:
			if is_instance_valid(n):
				_kept_vis[n] = _visible(n as Node)
	_apply()
	if on_change.is_valid():
		on_change.call(game)
	mode_changed.emit(game)


func _apply() -> void:
	for n: Variant in dev_nodes:
		if not is_instance_valid(n):
			continue
		_show(n as Node, (not game) and bool(_kept_vis.get(n, _visible(n as Node))))
	for n2: Variant in game_nodes:
		if is_instance_valid(n2):
			_show(n2 as Node, game)
	if not game:
		_kept_vis.clear()
	var cam := game_camera if game else dev_camera
	if cam != null and is_instance_valid(cam) and cam.is_inside_tree():
		cam.make_current()


static func _visible(n: Node) -> bool:
	if n is CanvasItem:
		return (n as CanvasItem).visible
	if n is CanvasLayer:
		return (n as CanvasLayer).visible
	if n is Node3D:
		return (n as Node3D).visible
	return true


static func _show(n: Node, on: bool) -> void:
	if n is CanvasItem:
		(n as CanvasItem).visible = on
	elif n is CanvasLayer:
		(n as CanvasLayer).visible = on
	elif n is Node3D:
		(n as Node3D).visible = on


func _unhandled_key_input(ev: InputEvent) -> void:
	if not allow_key:
		return
	var k := ev as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == key:
		toggle()
		get_viewport().set_input_as_handled()


## a stable digest of a state (nested dictionaries, arrays, numbers, strings, vectors): two equal states, equal digests.
## A host's or a test's way to say "the world and the sim are as they were" without comparing node by node
static func digest(v: Variant) -> int:
	return hash(_canon(v))


static func _canon(v: Variant) -> Variant:
	if v is Dictionary:
		var d := v as Dictionary
		var keys := d.keys()
		keys.sort_custom(func(a: Variant, b: Variant) -> bool: return str(a) < str(b))
		var out: Array = []
		for k: Variant in keys:
			out.append([str(k), _canon(d[k])])
		return out
	if v is Array:
		var out2: Array = []
		for e: Variant in v as Array:
			out2.append(_canon(e))
		return out2
	if v is float:
		return snappedf(v as float, 1e-5)
	if v is Vector3:
		var p := v as Vector3
		return [snappedf(p.x, 1e-4), snappedf(p.y, 1e-4), snappedf(p.z, 1e-4)]
	if v is Vector2:
		var q := v as Vector2
		return [snappedf(q.x, 1e-4), snappedf(q.y, 1e-4)]
	return v
