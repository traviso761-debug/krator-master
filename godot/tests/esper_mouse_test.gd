extends SceneTree
## Esper's mouse on the view (esper.gd _unhandled_input / _input), with real events pushed through the viewport: a right
## drag and a left drag turn the view, a short left click does not, a middle drag pans, the wheel moves the eye in.
##   <godot> --headless --path godot --script res://tests/esper_mouse_test.gd
var es: Node3D = null
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	# (a headless window is 64 pixels: the canvas is stretched to a real screen's, so a press lands where it would)
	root.content_scale_size = Vector2i(1600, 900)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	es = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(es)


func press(btn: int, at: Vector2, down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = btn
	ev.pressed = down
	ev.position = at
	ev.global_position = at
	if down:
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if btn == MOUSE_BUTTON_LEFT else (MOUSE_BUTTON_MASK_RIGHT if btn == MOUSE_BUTTON_RIGHT else MOUSE_BUTTON_MASK_MIDDLE)
	root.push_input(ev, true)


func move(btn: int, at: Vector2, rel: Vector2) -> void:
	var mm := InputEventMouseMotion.new()
	mm.position = at
	mm.global_position = at
	mm.relative = rel
	mm.button_mask = MOUSE_BUTTON_MASK_LEFT if btn == MOUSE_BUTTON_LEFT else (MOUSE_BUTTON_MASK_RIGHT if btn == MOUSE_BUTTON_RIGHT else MOUSE_BUTTON_MASK_MIDDLE)
	root.push_input(mm, true)


func drag(btn: int, from: Vector2, rel: Vector2, steps: int = 8) -> void:
	press(btn, from, true)
	var at := from
	for i in range(steps):
		at += rel / float(steps)
		move(btn, at, rel / float(steps))
	press(btn, at, false)


func _process(_dt: float) -> bool:
	f += 1
	if f != 6:
		return false
	var mid := Vector2(800, 520)
	es.set("walk_mode", false)
	var y0 := float(es.get("yaw"))
	drag(MOUSE_BUTTON_RIGHT, mid, Vector2(160, 0))
	var y1 := float(es.get("yaw"))
	ok("a right drag on the view turns it (yaw %.3f -> %.3f)" % [y0, y1], absf(y1 - y0) > 0.3)
	var p0 := float(es.get("pitch"))
	drag(MOUSE_BUTTON_LEFT, mid, Vector2(0, 120))
	var p1 := float(es.get("pitch"))
	ok("a left drag on the view turns it too (pitch %.3f -> %.3f)" % [p0, p1], absf(p1 - p0) > 0.2)
	var y2 := float(es.get("yaw"))
	drag(MOUSE_BUTTON_LEFT, mid, Vector2(2, 1), 1)
	ok("a short left click does not turn it", absf(float(es.get("yaw")) - y2) < 0.02)
	var c0: Vector3 = (es.get("cam") as Camera3D).global_position
	drag(MOUSE_BUTTON_MIDDLE, mid, Vector2(200, 0))
	var c1: Vector3 = (es.get("cam") as Camera3D).global_position
	ok("a middle drag pans the eye (%.1f m)" % c0.distance_to(c1), c0.distance_to(c1) > 2.0)
	press(MOUSE_BUTTON_WHEEL_UP, mid, true)
	var c2: Vector3 = (es.get("cam") as Camera3D).global_position
	ok("the wheel moves the eye in (%.1f m)" % c1.distance_to(c2), c1.distance_to(c2) > 1.0)
	ok("the drag lets the mouse go when it ends", int(es.get("_drag_btn")) == 0 and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
	print("esper_mouse_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
