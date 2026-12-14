extends Node3D
## THE PLAYER SETTLEMENT BUILDER, a first working scene (core/modhouse/PROPOSALS.md P8 on P7): a player's camp, and Yuni's
## modular houses built in it from their draw-list packs (krator/modhouse/kmod_draw.gd), every change an op in the save's
## log (krator/modhouse/kmod_builder.gd, the twin of openworld/outposts/src/20-outposts-houses.js).
##
##   click the ground        plan a house of the chosen wealth there (Q / E turn it first; 1 2 3 choose poor, middle, rich)
##   click a house           select it, and the slot under the cursor (a window, a door, the roofline...)
##   Tab / Shift+Tab         the next / previous part the rules allow in that slot (a storey's windows change together)
##   R                       pick another house of the same wealth (while planned)
##   W                       the next wall wash
##   G                       deliver every good still owed; F finish (only with the whole bill delivered); Delete remove
##   right drag / wheel / arrow keys   the camera
## A planned house stands ghosted; once goods are delivered it is building, and finished it is built. The HUD (English, a
## HUD only) shows the house, its slot, its bill and what is owed, and why an op was refused.
##   godot --path godot res://modhouse_builder.tscn [-- --shot=<png>]   (--shot builds a scripted street, saves, quits)

const CAMP := "ps-camp"
var B := KModBuilder.new(20261214)
var packs: Dictionary
var wealth := "middle"
var turn := 0.0
var menu_i := {"poor": 0, "middle": 0, "rich": 0}
var nodes := {}            # house id -> Node3D
var sel := ""
var sel_slot := ""
var msg := ""
var cam: Camera3D
var pivot := Vector3(0, 3, 0)
var yaw := 0.6
var pitch := -0.55
var dist := 70.0
var hud: Label
var shot := ""
var frames := 0


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			shot = a.substr(7)
	packs = KModDraw.load_kit("yuni")
	_stage()
	B.apply({"op": "ADD", "id": CAMP, "rec": {"id": CAMP, "state": "active", "place": {"x": 0.0, "z": 0.0, "r": 60.0}}})
	if shot != "":
		_scripted()
	_hud()


func _stage() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.72, 0.79, 0.86)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.56, 0.53, 0.48)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 38, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(260, 260)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.66, 0.53, 0.37)
	g.material_override = gm
	add_child(g)
	# the claim's edge, a ring of stakes
	var stake := StandardMaterial3D.new()
	stake.albedo_color = Color(0.36, 0.26, 0.17)
	for i in 48:
		var a := TAU * float(i) / 48.0
		var s := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.15, 1.0, 0.15)
		s.mesh = bm
		s.material_override = stake
		s.position = Vector3(cos(a) * 60.0, 0.5, sin(a) * 60.0)
		add_child(s)
	cam = Camera3D.new()
	cam.fov = 50
	add_child(cam)
	_place_cam()


func _place_cam() -> void:
	var off := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)) * dist
	cam.position = pivot + off
	cam.look_at_from_position(cam.position, pivot)


func _hud() -> void:
	if hud == null:
		hud = Label.new()
		hud.position = Vector2(12, 10)
		hud.add_theme_color_override("font_color", Color(0.08, 0.06, 0.05))
		var cl := CanvasLayer.new()
		add_child(cl)
		cl.add_child(hud)
	var t := "Wealth: %s (1 2 3)   turn %d deg (Q E)   houses: %d\n" % [wealth, int(rad_to_deg(turn)), B.list(CAMP).size()]
	if sel != "":
		var H: Dictionary = B.houses.get(sel, {})
		t += "%s  %s  %s  stage: %s\n" % [sel, H.get("menu", ""), H.get("wealth", ""), H.get("stage", "")]
		t += "slot: %s  (Tab: next part)\n" % (sel_slot if sel_slot != "" else "-")
		t += "bill: %s\nowed: %s\n" % [_kg(B.bill(sel)), _kg(B.owed(sel))]
	if msg != "":
		t += msg
	hud.text = t


static func _kg(d: Dictionary) -> String:
	var ks := d.keys()
	ks.sort()
	var parts: Array = []
	for k: String in ks:
		parts.append("%s %d kg" % [k, int(round(float(d[k])))])
	return ", ".join(parts) if not parts.is_empty() else "nothing"


func _redraw(id: String) -> void:
	if nodes.has(id):
		(nodes[id] as Node3D).queue_free()
		nodes.erase(id)
	if not B.houses.has(id):
		return
	var n := B.draw(self, id)
	nodes[id] = n
	if String(B.houses[id]["stage"]) == "planned":
		for c: Node in n.get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).transparency = 0.55


func _do(op: Dictionary) -> bool:
	var r := B.apply(op)
	msg = "" if r["ok"] else "refused: " + String(r["why"])
	if r["ok"] and op.has("id") and String(op["id"]).begins_with("ph-"):
		_redraw(String(op["id"]))
	_hud()
	return bool(r["ok"])


func _menu_id(w: String) -> String:
	var m := KModDraw.menu(packs, w)
	return m[int(menu_i[w]) % m.size()]


func _plan(at: Vector3) -> void:
	var a := {"x": at.x, "z": at.z, "ry": turn}
	var id := B.new_id(CAMP, a, 1)
	if _do({"op": "HOUSE_ADD", "id": id, "outpost": CAMP, "kit": "yuni", "menu": _menu_id(wealth), "at": a, "day": 1}):
		sel = id
		sel_slot = ""
		menu_i[wealth] = int(menu_i[wealth]) + 1


## the slot's allowed parts in order (its current one included), for Tab
func _cycle(dir: int) -> void:
	if sel == "" or sel_slot == "":
		return
	var H: Dictionary = B.houses[sel]
	var P := KModBuilder.pack(String(H["kit"]), String(H["menu"]))
	var group := ""
	for g: String in (P.get("groups", {}) as Dictionary):
		if (P["groups"][g] as Array).has(sel_slot):
			group = g
	var id := group if group != "" else sel_slot
	var opts: Array = ((P["alts"] as Dictionary).get(id, {}) as Dictionary).keys()
	var cur := String(KModDraw.apply(P, H["edits"])["slots"].get(sel_slot, ""))
	if not opts.has(cur):
		opts.append(cur)
	opts.sort()
	if opts.size() < 2:
		msg = "nothing else is allowed in " + sel_slot
		_hud()
		return
	var next := String(opts[(opts.find(cur) + dir + opts.size()) % opts.size()])
	var e := {"group": group, "part": next} if group != "" else {"slot": sel_slot, "part": next}
	_do({"op": "HOUSE_EDIT", "id": sel, "edit": e, "day": 1})


func _wash() -> void:
	if sel == "":
		return
	var H: Dictionary = B.houses[sel]
	var P := KModBuilder.pack(String(H["kit"]), String(H["menu"]))
	var vals: Array = []
	var sa: Dictionary = (P.get("styleAlts", {}) as Dictionary).get("wall", {})
	for v: String in sa:
		if not (sa[v] as Dictionary).get("whole", false):
			vals.append(v)
	vals.append(String(P["style"]["wall"]))
	vals.sort()
	var cur := String(P["style"]["wall"])
	for e: Dictionary in H["edits"]:
		if e.has("style") and String(e["style"]) == "wall":
			cur = String(e["value"])
	_do({"op": "HOUSE_EDIT", "id": sel, "edit": {"style": "wall", "value": vals[(vals.find(cur) + 1) % vals.size()]}, "day": 1})


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist = maxf(12.0, dist * 0.9)
			_place_cam()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist = minf(220.0, dist * 1.1)
			_place_cam()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			_click(mb.position)
	elif ev is InputEventMouseMotion and (ev as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_RIGHT:
		var mm := ev as InputEventMouseMotion
		yaw -= mm.relative.x * 0.006
		pitch = clampf(pitch - mm.relative.y * 0.006, -1.45, -0.08)
		_place_cam()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var k := (ev as InputEventKey).keycode
		match k:
			KEY_1: wealth = "poor"
			KEY_2: wealth = "middle"
			KEY_3: wealth = "rich"
			KEY_Q: turn -= PI / 8.0
			KEY_E: turn += PI / 8.0
			KEY_TAB: _cycle(-1 if (ev as InputEventKey).shift_pressed else 1)
			KEY_W: _wash()
			KEY_R:
				if sel != "":
					var w := String(B.houses[sel]["wealth"])
					menu_i[w] = int(menu_i[w]) + 1
					_do({"op": "HOUSE_REROLL", "id": sel, "menu": _menu_id(w), "day": 1})
			KEY_G:
				if sel != "":
					var o := B.owed(sel)
					if not o.is_empty():
						_do({"op": "HOUSE_DELIVER", "id": sel, "goods": o, "day": 2})
			KEY_F:
				if sel != "":
					_do({"op": "HOUSE_FINISH", "id": sel, "day": 2})
			KEY_DELETE:
				if sel != "":
					_do({"op": "HOUSE_REMOVE", "id": sel, "day": 2})
					sel = ""
		_hud()


func _process(dt: float) -> void:
	var v := Vector3.ZERO
	if Input.is_key_pressed(KEY_LEFT): v.x -= 1
	if Input.is_key_pressed(KEY_RIGHT): v.x += 1
	if Input.is_key_pressed(KEY_UP): v.z -= 1
	if Input.is_key_pressed(KEY_DOWN): v.z += 1
	if v != Vector3.ZERO:
		pivot += Basis(Vector3.UP, yaw) * v * dt * dist * 0.6
		_place_cam()
	if shot != "":
		frames += 1
		if frames == 20:
			get_viewport().get_texture().get_image().save_png(shot)
			print("modhouse_builder: wrote ", shot)
			get_tree().quit()


func _click(sp: Vector2) -> void:
	var from := cam.project_ray_origin(sp)
	var dir := cam.project_ray_normal(sp)
	# a house first: its slot under the ray, in its own frame
	var best := ""
	var bd := INF
	for id: String in nodes:
		var n: Node3D = nodes[id]
		var inv := n.global_transform.affine_inverse()
		var H: Dictionary = B.houses[id]
		var P := KModBuilder.pack(String(H["kit"]), String(H["menu"]))
		var lf: Vector3 = inv * from
		var ld: Vector3 = (inv.basis * dir).normalized()
		var lot := AABB(Vector3(-float(H["lot"]["w"]) * 0.5, 0, -float(H["lot"]["d"]) * 0.5), Vector3(float(H["lot"]["w"]), 20, float(H["lot"]["d"])))
		var hit: Variant = lot.intersects_ray(lf, ld)
		if hit is Vector3 and lf.distance_to(hit) < bd:
			bd = lf.distance_to(hit)
			best = id
			sel_slot = KModDraw.pick(P, H["edits"], lf, ld)
	if best != "":
		sel = best
		msg = ""
		_hud()
		return
	if absf(dir.y) > 1e-4:
		var t := -from.y / dir.y
		if t > 0.0:
			_plan(from + dir * t)


## --shot: a small street, planned, edited, delivered and finished, for a screenshot
func _scripted() -> void:
	var spots := [[-30.0, 0.0, "poor"], [-14.0, 0.0, "middle"], [4.0, 0.0, "middle"], [26.0, 0.0, "rich"], [-8.0, -26.0, "rich"], [22.0, -26.0, "poor"]]
	for s: Array in spots:
		wealth = s[2]
		_plan(Vector3(s[0], 0, s[1]))
		var H: Dictionary = B.houses.get(sel, {})
		if H.is_empty():
			continue
		var P := KModBuilder.pack(String(H["kit"]), String(H["menu"]))
		for id: String in (P["alts"] as Dictionary):
			if id.begins_with("windows."):
				_do({"op": "HOUSE_EDIT", "id": sel, "edit": {"group": id, "part": (P["alts"][id] as Dictionary).keys()[0]}, "day": 1})
				break
		if s[0] < 20.0:
			_do({"op": "HOUSE_DELIVER", "id": sel, "goods": B.owed(sel), "day": 2})
			_do({"op": "HOUSE_FINISH", "id": sel, "day": 2})
	pivot = Vector3(0, 2, -8)
	dist = 85.0
	_place_cam()
