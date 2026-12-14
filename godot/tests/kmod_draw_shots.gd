extends SceneTree
## Shots of the modular houses drawn natively (kmod_draw.gd): a row of Yuni houses, poor to rich, as drawn and edited.
##   <godot> --path godot --script res://tests/kmod_draw_shots.gd -- --out=<dir>     (not headless: it renders)
## Writes <dir>/kmod_row.png (the menu's first houses of each wealth) and <dir>/kmod_edit.png (one rich house as drawn and
## with edits: a storey's windows, a door, the wall's wash).
var out_dir := "user://kmod_shots"
var frame := 0
var cam: Camera3D
var stage_root: Node3D
var stage := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out_dir)
	stage_root = Node3D.new()
	get_root().add_child(stage_root)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.74, 0.8, 0.86)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.52, 0.48)
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	stage_root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 35, 0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	stage_root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(200, 200)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.69, 0.55, 0.38)
	ground.material_override = gm
	stage_root.add_child(ground)
	cam = Camera3D.new()
	cam.fov = 50
	stage_root.add_child(cam)
	_row()


func _row() -> void:
	var packs := KModDraw.load_kit("yuni")
	var x := -36.0
	for w: String in ["poor", "middle", "rich"]:
		for id: String in KModDraw.menu(packs, w).slice(0, 2):
			var P := KModDraw.house(packs, id)
			var n := KModDraw.new().draw(stage_root, P, [])
			var lw := float(P["lot"]["w"])
			x += lw * 0.5 + 1.0
			n.position = Vector3(x, 0, 0)
			x += lw * 0.5 + 1.0
	cam.position = Vector3(0, 16, 46)
	cam.look_at(Vector3(0, 4, 0))


func _edit() -> void:
	for c: Node in stage_root.get_children():
		if c is Node3D and c.has_meta("house"):
			c.queue_free()
	var packs := KModDraw.load_kit("yuni")
	var P := KModDraw.house(packs, KModDraw.menu(packs, "rich")[1])
	var edits: Array = []
	for g: String in (P.get("groups", {}) as Dictionary):
		var parts: Array = ((P["alts"] as Dictionary).get(g, {}) as Dictionary).keys()
		if not parts.is_empty():
			edits.append({"group": g, "part": parts[parts.size() - 1]})
			break
	var sa: Dictionary = (P.get("styleAlts", {}) as Dictionary).get("wall", {})
	for v: String in sa:
		if not (sa[v] as Dictionary).get("whole", false):
			edits.append({"style": "wall", "value": v})
			break
	var a := KModDraw.new().draw(stage_root, P, [])
	a.position = Vector3(-12, 0, 0)
	var b := KModDraw.new().draw(stage_root, P, edits)
	b.position = Vector3(12, 0, 0)
	print("kmod_draw_shots: edits ", JSON.stringify(edits), " stale ", JSON.stringify(b.get_meta("stale")))
	cam.position = Vector3(0, 12, 38)
	cam.look_at(Vector3(0, 5, 0))


func _process(_dt: float) -> bool:
	frame += 1
	if frame == 12 and stage == 0:
		get_root().get_texture().get_image().save_png(out_dir + "/kmod_row.png")
		stage = 1
		_edit()
	elif frame == 26 and stage == 1:
		get_root().get_texture().get_image().save_png(out_dir + "/kmod_edit.png")
		print("kmod_draw_shots: wrote ", out_dir)
		return true
	return false
