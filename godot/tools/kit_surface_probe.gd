extends SceneTree
## Diagnose a kit prototype's surfaces as KratorMultikitCity loads them (fam, material, transparency, alpha, shader).
## godot --headless --path godot --script res://tools/kit_surface_probe.gd -- <kit_dir> <kit_id> <proto_key>[,<proto_key>...]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 3:
		print("usage: <kit_dir> <kit_id> <keys>")
		quit(2)
		return
	var city := KratorMultikitCity.new(a[0], a[1])
	for k: String in a[2].split(","):
		city.only_protos["%s:%s#0" % [a[1], k]] = true
	city.ensure_kit(a[1])
	for k: String in a[2].split(","):
		var pid := "%s:%s#0" % [a[1], k]
		if not city.protos.has(pid):
			print("PROBE ", pid, " MISSING")
			continue
		for s_v: Variant in (city.protos[pid] as Dictionary)["surfaces"]:
			var s: Dictionary = s_v
			var m: Material = s["material"]
			var desc := "null"
			if m is BaseMaterial3D:
				var bm := m as BaseMaterial3D
				desc = "Base transp=%d alpha=%.2f cull=%d tex=%s" % [bm.transparency, bm.albedo_color.a, bm.cull_mode, str(bm.albedo_texture != null)]
			elif m is ShaderMaterial:
				var sm := m as ShaderMaterial
				var sh := sm.shader.resource_path if sm.shader != null else "?"
				var alb: Variant = sm.get_shader_parameter("albedo_tex")
				desc = "Shader %s alb=%s" % [sh, str(alb != null)]
			var arr: Array = s["arrays"]
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var mn := Vector3(INF, INF, INF)
			var mx := -mn
			for v in V:
				mn = mn.min(v)
				mx = mx.max(v)
			print("PROBE ", pid, " fam=", s["fam"], " lib=", s["lib"], " tris=", s["tris"], " ", desc, " y=", snappedf(mn.y, 0.01), "..", snappedf(mx.y, 0.01))
	quit(0)
