extends SceneTree
## Shots of every modular kit drawn natively (kmod_draw.gd; core/modhouse/DRAWLIST.md), one picture a kit: up to four houses of
## its pack in a row, then the first house again with three edits that change its drawing (on the right).
##   <godot> --path godot --script res://tests/kmod_kits_shots.gd -- --out=<dir> [--kits=a,b]     (not headless: it renders)
## Writes <dir>/<kit>.png for every kit of res://data/modhouse/index.json (or --kits).
var out_dir := "user://kmod_kits_shots"
var kits: Array = []
var ki := -1
var frame := 0
var cam: Camera3D
var stage_root: Node3D
var row: Node3D


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--kits="):
			kits = Array(a.substr(7).split(","))
	if kits.is_empty():
		var f := FileAccess.open("res://data/modhouse/index.json", FileAccess.READ)
		kits = (JSON.parse_string(f.get_as_text()) as Dictionary).get("kits", []) if f else []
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
	pm.size = Vector2(600, 600)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.62, 0.56, 0.45)
	ground.material_override = gm
	stage_root.add_child(ground)
	cam = Camera3D.new()
	cam.fov = 40
	cam.far = 2000
	stage_root.add_child(cam)


func _edits(P: Dictionary) -> Array:
	var out: Array = []
	for id: String in (P["alts"] as Dictionary).keys():
		if (P.get("groups", {}) as Dictionary).has(id):
			continue
		for part: String in ((P["alts"] as Dictionary)[id] as Dictionary):
			var A: Dictionary = (P["alts"] as Dictionary)[id][part]
			if (A["add"] as Array).is_empty() and (A["del"] as Array).is_empty():
				continue
			var trial := out.duplicate()
			trial.append({"slot": id, "part": part})
			if (KModDraw.apply(P, trial)["stale"] as Array).is_empty():
				out = trial
			break
		if out.size() >= 3:
			break
	return out


func _next() -> bool:
	if row:
		row.free()
	ki += 1
	if ki >= kits.size():
		return false
	row = Node3D.new()
	stage_root.add_child(row)
	var kit := String(kits[ki])
	var packs := KModDraw.load_kit(kit)
	var houses: Array = packs.get("houses", [])
	var x := 0.0
	var box := AABB()
	var first := true
	var list: Array = []
	for P: Dictionary in houses.slice(0, 4):
		list.append([P, []])
	if not houses.is_empty():
		var ed := _edits(houses[0])
		if not ed.is_empty():
			list.append([houses[0], ed])
			print("kmod_kits_shots: ", kit, " edits ", JSON.stringify(ed))
	for it: Array in list:
		var P: Dictionary = it[0]
		var n := KModDraw.new().draw(row, P, it[1])
		var lw := float((P.get("lot", {}) as Dictionary).get("w", 20.0))
		x += lw * 0.5 + 2.0
		n.position = Vector3(x, 0, 0)
		x += lw * 0.5 + 2.0
		for ch: Node in n.get_children():
			if ch is MeshInstance3D:
				var bb: AABB = (ch as MeshInstance3D).get_aabb()
				bb.position += n.position
				box = bb if first else box.merge(bb)
				first = false
	var c := box.get_center()
	var r := maxf(box.size.x * 0.5, box.size.y) + 4.0
	var dist := r / tan(deg_to_rad(cam.fov * 0.5)) * 0.62
	cam.look_at_from_position(c + Vector3(0, dist * 0.42, dist), c)
	frame = 0
	return true


func _process(_dt: float) -> bool:
	if ki < 0:
		return not _next()
	frame += 1
	if frame == 8:
		get_root().get_texture().get_image().save_png(out_dir + "/" + String(kits[ki]) + ".png")
		return not _next()
	return false
