extends SceneTree
## a sheet of the citadel's plants, each with a man's height beside it:
## godot --resolution 1800x1000 -s res://citadel/tools/garden.gd -- <out prefix> <columns> <metres a cell> <key>[:<size>]...
const Plants := preload("res://citadel/cd_plants.gd")
var n := 0


func _process(_d: float) -> bool:
	n += 1
	if n == 1:
		_make()
	if n < 24:
		return false
	root.get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + ".png")
	return true


func _make() -> void:
	var a := OS.get_cmdline_user_args()
	var cols := int(a[1])
	var cell := float(a[2])
	var keys := PackedStringArray()
	var sizes := PackedFloat32Array()
	for q in a.slice(3):
		keys.append(q.get_slice(":", 0))
		sizes.append(float(q.get_slice(":", 1)) if ":" in q else 1.0)
	var w := Node3D.new()
	root.add_child(w)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.66, 0.78)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.8, 1.0)
	env.environment.ambient_light_energy = 0.55
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	w.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.75, 0.6, 0)
	sun.light_energy = 2.2
	sun.shadow_enabled = true
	w.add_child(sun)
	var P := Plants.new(3)
	var rows := ceili(float(keys.size()) / cols)
	for i in keys.size():
		var at := Vector3((i % cols - (cols - 1) * 0.5) * cell, 0, (i / cols) * cell * 1.25)
		var t0 := Time.get_ticks_msec()
		var sp: Dictionary = Plants.species(keys[i])
		var tris := 0
		for q: Array in (sp["kinds"] as Array).slice(0, 1):
			for part: Array in q[0]:
				for s in (part[0] as Mesh).get_surface_count():
					tris += (part[0] as Mesh).surface_get_arrays(s)[Mesh.ARRAY_INDEX].size() / 3
		print("PLANT %s: %d kinds, %.1f m, %d tris, %d ms" % [keys[i], (sp["kinds"] as Array).size(), sp["h"], tris, Time.get_ticks_msec() - t0])
		if Plants.CARDS.has(keys[i]):
			P.bed([keys[i]], PackedVector2Array([Vector2(at.x - cell * 0.4, at.z - cell * 0.4), Vector2(at.x + cell * 0.4, at.z - cell * 0.4), Vector2(at.x + cell * 0.4, at.z + cell * 0.4), Vector2(at.x - cell * 0.4, at.z + cell * 0.4)]), 0.0, maxf(0.16, float(Plants.CARDS[keys[i]][4]) * 0.62))
		else:
			P.put(keys[i], at, INF, sizes[i])
		var l := Label3D.new()
		l.text = keys[i]
		l.pixel_size = cell * 0.0016
		l.position = at + Vector3(0, 0.02, cell * 0.55)
		l.rotation.x = -0.9
		l.modulate = Color.BLACK
		l.outline_size = 0
		w.add_child(l)
		var man := MeshInstance3D.new()
		man.mesh = CapsuleMesh.new()
		(man.mesh as CapsuleMesh).radius = 0.2
		(man.mesh as CapsuleMesh).height = 1.7
		man.position = at + Vector3(cell * 0.42, 0.85, cell * 0.2)
		if cell > 1.6:
			w.add_child(man)
	P.build(w, 1)
	var g := MeshInstance3D.new()
	g.mesh = PlaneMesh.new()
	(g.mesh as PlaneMesh).size = Vector2(400, 400)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.26, 0.24, 0.18)
	g.material_override = m
	w.add_child(g)
	var cam := Camera3D.new()
	cam.fov = 40
	w.add_child(cam)
	var wide := cols * cell
	var mid := Vector3(0, cell * 0.30, (rows - 1) * cell * 0.62)
	cam.position = mid + Vector3(0, wide * 0.52, wide * 0.86)
	cam.look_at(mid)
	cam.current = true
