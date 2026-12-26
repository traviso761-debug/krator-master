extends SceneTree
## THE CROWN STUDIO: one species under the open world's own sky and picture settings, near the eye: as it was drawn before 2026-12-25 (the giant's
## lamp taking the sun off its leaves), as it is, and the same leaves and wood in the kit's own shaders. Three looks: the sun behind the eye, from
## the side, behind the tree. A minute's work where the open world takes ten. Needs a renderer (not --headless):
##   godot --path godot --resolution 1500x700 --script res://tests/lplant/crown_studio.gd -- --only=hyrcanoak,ginkgo --out=<folder> [--hours=8.6,17]
##   [--lod=1] [--dist=2.0 (tree heights)] [--m=6 (metres from the bole instead, the eye looking at --at=3 m up it)] [--print]
const LL := preload("res://krator/lplant/lplant_lib.gd")
const SW := preload("res://krator/lplant/lplant_swap.gd")
const XA := preload("res://krator/lplant/lplant_xanadu.gd")
const SKY := preload("res://krator/sky.gd")
const LOOK := preload("res://krator/look.gd")
const XALOOK := preload("res://xanadu/xa_look.gd")

var sky: Node3D
var xl: RefCounted


func _arg(k: String, d := "") -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.substr(k.length() + 1)
	return d


func _initialize() -> void:
	_go()


func _go() -> void:
	if DisplayServer.get_name() == "headless":
		print("crown_studio: nothing to draw with (--headless): not run")
		quit(0)
		return
	var out := _arg("--out", "user://crown_studio")
	DirAccess.make_dir_recursive_absolute(out)
	sky = SKY.new()
	sky.set("site_px", Vector2(841.0, 1507.9))
	sky.set("pressure", 1.70)
	sky.set("day", 30.0)
	sky.set("hour", 8.6)
	root.add_child(sky)
	await process_frame       # the sky's own _ready first: the look reads its environment
	xl = XALOOK.new()
	xl.call("setup", sky, LOOK.from_args(OS.get_cmdline_user_args()), root, "", -520.0, "layers")
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(4000, 4000)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.075, 0.095, 0.040).linear_to_srgb()
	gm.roughness = 1.0
	gm.metallic_specular = 0.05
	ground.material_override = gm
	root.add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 50.0
	cam.far = 9000.0
	root.add_child(cam)
	cam.current = true
	for i in 10:
		await process_frame
	var lod := int(_arg("--lod", "1"))
	var hours := _arg("--hours", "8.6").split_floats(",")
	for key: String in _arg("--only", "hyrcanoak").split(",", false):
		# (another land's by its whole name: oi.rift_larch)
		var pr0 := LL.preset(key if key.contains(".") else "xa." + key)
		var hh: Array = (XA.SPECIES.get(key, {}) as Dictionary).get("H", pr0.get("fit_h", [12.0, 12.0]))
		var H := (float(hh[0]) + float(hh[1])) * 0.5
		var pk := "studio|%s|1" % key
		var protos := {pk: {"H": H, "parts": [{}]}}
		SW.adopt(protos, SW.bake([[key, pk, lod, H, 0]], 7))
		var part: Dictionary = (protos[pk]["parts"] as Array)[0]
		var row := Node3D.new()
		root.add_child(row)
		var gap := maxf((part["mesh"] as Mesh).get_aabb().size.x, (part["mesh"] as Mesh).get_aabb().size.z) * 1.05
		for i in 3:
			var holder := Node3D.new()
			holder.position = Vector3((i - 1) * gap, 0.0, 0.0)
			row.add_child(holder)
			if i < 2:
				var mi := MeshInstance3D.new()
				mi.mesh = part["mesh"]
				var m := (part["material"] as ShaderMaterial).duplicate() as ShaderMaterial
				if i == 0:
					m.set_shader_parameter("old_crown_light", true)
					m.set_shader_parameter("distance_from_center_factor_scale", Vector3.ONE)
					m.set_shader_parameter("distance_from_center_factor_offset", -(m.get_shader_parameter("leaf_center_position") as Vector3))
				mi.material_override = m
				holder.add_child(mi)
			else:
				_kit(holder, part["mesh"], pr0)
		for h: float in hours:
			sky.set("hour", h)
			for i in 6:
				await process_frame
			var sd: Vector3 = (sky.get("sun") as DirectionalLight3D).global_transform.basis.z
			var az := atan2(sd.x, sd.z)
			for s: Array in [["behind_eye", 25.0], ["side", 90.0], ["behind_tree", 165.0]]:
				var a := az + deg_to_rad(float(s[1]))
				var way := Vector3(sin(a), 0.0, cos(a))
				row.rotation.y = a
				var d := maxf(H * float(_arg("--dist", "1.9")), gap * 2.1)
				var aim := H * 0.46
				if _arg("--m") != "":
					d = float(_arg("--m"))
					aim = float(_arg("--at", "3"))
				cam.look_at_from_position(way * d + Vector3(0.0, 1.8, 0.0), Vector3(0.0, aim, 0.0))
				for i in 4:
					await process_frame
				await RenderingServer.frame_post_draw
				var img := root.get_texture().get_image()
				var f := "%s/%s_%s_%s.png" % [out, key, str(h).replace(".", "_"), s[0]]
				img.save_png(f)
				if OS.get_cmdline_user_args().has("--print"):
					print("%s  sun %.2f at %.0f deg" % [f.get_file(), (sky.get("sun") as DirectionalLight3D).light_energy, rad_to_deg(asin(sd.y))])
		row.queue_free()
	quit(0)


## the same leaves and wood in the kit's own shaders (shaders/foliage.gdshader, a matt surface for the bark)
func _kit(holder: Node3D, mesh: Mesh, pr: Dictionary) -> void:
	var parts: Array = SW._impostor_parts(mesh, pr)
	for i in parts.size():
		var p: Dictionary = parts[i]
		var mi := MeshInstance3D.new()
		mi.mesh = p["mesh"]
		var img: Image = p["image"]
		var tex: ImageTexture = null
		if img != null:
			img = img.duplicate()
			if img.is_compressed():
				img.decompress()
			img.generate_mipmaps()
			tex = ImageTexture.create_from_image(img)
		if i == parts.size() - 1:
			var m := ShaderMaterial.new()
			m.shader = load("res://shaders/foliage.gdshader")
			m.set_shader_parameter("albedo_tex", tex)
			m.set_shader_parameter("flip_v", false)
			var t: Variant = LL.material(pr, Vector3.ZERO, 1.0).get_shader_parameter("leaf_tint")
			var tl := Vector3.ONE
			if t is Color:
				var tc: Color = (t as Color).srgb_to_linear()
				tl = Vector3(tc.r, tc.g, tc.b)
			elif t is Vector3:
				tl = t
			m.set_shader_parameter("colour", tl)
			m.set_shader_parameter("sway_a", 0.0)
			m.set_shader_parameter("alpha_test", 0.4)
			mi.material_override = m
		else:
			var b := StandardMaterial3D.new()
			b.albedo_texture = tex
			b.albedo_color = p["tint"]
			b.roughness = 0.9
			mi.material_override = b
		holder.add_child(mi)
