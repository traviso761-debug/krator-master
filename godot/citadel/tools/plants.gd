extends SceneTree
## Every plant of the citadel in a plot of its own with its name under it, twenty to a picture. Before a leaf card is given to a plant, look at it here: a sheet cut in the wrong places, a grey picture nobody dyed
## or a mountain cushion that is meant to be blossom are seen at once in this light, and only as "something wrong" in a garden.
##   godot --path godot --resolution 1700x1150 -s res://citadel/tools/plants.gd -- <folder> [key …]      (a minute for all of them; needs a picture, so not headless)
## A tree by itself, as one sees it who stands before it: `one:<key>[:<how far off>]` in the place of the keys (-> <folder>/one_<key>.png), as many as one likes; from the other side,
## against the light, if the distance is written with a minus (-> one_<key>_against.png).
const Plants := preload("res://citadel/cd_plants.gd")
const NX := 5
const NZ := 4
func _init() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args()
	var keys: Array = Array(a.slice(1))
	if keys.is_empty():
		keys = Plants.CARDS.keys()
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.30, 0.36, 0.44)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.74, 0.95)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = e
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 38, 0)
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.light_energy = 1.6
	RenderingServer.global_shader_parameter_set("cd_sun", Vector3(1.0, 0.93, 0.82) * 1.6)
	sun.shadow_enabled = true
	root.add_child(sun)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	fl.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.20, 0.165, 0.13)
	m.roughness = 1.0
	fl.material_override = m
	root.add_child(fl)
	var cam := Camera3D.new()
	cam.fov = 40
	root.add_child(cam)
	cam.look_at_from_position(Vector3(0, 6.6, 9.4), Vector3(0, 0.25, 0.15))
	cam.current = true
	for k: String in keys.filter(func(q: String) -> bool: return q.begins_with("one:")):
		var held := Node3D.new()
		root.add_child(held)
		var g := Plants.new(77)
		var key := k.get_slice(":", 1)
		g.put(key, Vector3.ZERO, 0.6, 1.0)
		g.build(held, 1)
		print("%s: %.2f m high" % [key, float(Plants.species(key)["h"])])
		var off := float(k.get_slice(":", 2)) if k.get_slice_count(":") > 2 else 1.5 * float(Plants.species(key)["h"])
		cam.fov = 58
		cam.look_at_from_position(Vector3(0.0, 1.65, off), Vector3(0, minf(1.65 + absf(off) * 0.36, 0.5 * float(Plants.species(key)["h"]) + 0.4), 0))
		for q in 26:
			await process_frame
		root.get_texture().get_image().save_png("%s/one_%s%s.png" % [a[0], key, "_against" if off < 0.0 else ""])
		held.queue_free()
	keys = keys.filter(func(q: String) -> bool: return not q.begins_with("one:"))
	cam.fov = 40
	cam.look_at_from_position(Vector3(0, 6.6, 9.4), Vector3(0, 0.25, 0.15))
	var n := NX * NZ
	for s in ceili(float(keys.size()) / n):
		var held := Node3D.new()
		root.add_child(held)
		var g := Plants.new(77 + s)
		for i in n:
			var j := s * n + i
			if j >= keys.size():
				break
			var key: String = keys[j]
			var c := Vector3((i % NX - (NX - 1) * 0.5) * 2.25, 0, (i / NX - (NZ - 1) * 0.5) * 2.1)
			var how := str(Plants.CARDS[key][2]) if Plants.CARDS.has(key) else "tree"
			if how == "mound":
				g.put(key, c, INF, 0.9)
			elif how == "hang":
				for q in 5:
					g.put(key, c + Vector3((q - 2) * 0.26, 1.15, 0), 0.0, 1.0)
			elif how in ["mat", "pad"]:
				for q in 22:
					g.put(key, c + Vector3(g.rng.randf_range(-0.6, 0.6), 0.03 + 0.002 * q, g.rng.randf_range(-0.45, 0.45)), INF, 1.0)
			else:
				for q in 7:
					g.put(key, c + Vector3(cos(q * 2.4) * 0.17 * q ** 0.62, 0, sin(q * 2.4) * 0.15 * q ** 0.62), INF, 1.0)
			var t := Label3D.new()
			t.text = key
			t.font_size = 44
			t.pixel_size = 0.0042
			t.outline_size = 10
			t.position = c + Vector3(0, 0.02, 0.88)
			t.rotation_degrees = Vector3(-60, 0, 0)
			held.add_child(t)
		g.build(held, 1)
		for q in 26:
			await process_frame
		root.get_texture().get_image().save_png("%s/p%d.png" % [a[0], s])
		print("PLANTS %d: %s" % [s, " ".join(keys.slice(s * n, s * n + n))])
		held.queue_free()
	quit()
