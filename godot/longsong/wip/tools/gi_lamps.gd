extends SceneTree
## which lamps lie in a bounce volume, least first: how much of the volume each one reaches, its strength, whose it is.   -- --zones=a,b,c --no-gi --of=neck --here=neck
func _initialize() -> void:
	_go.call_deferred()
	create_timer(60.0).timeout.connect(func() -> void: quit(3))


func _go() -> void:
	var host: Node = (load("res://longsong.tscn") as PackedScene).instantiate()
	(host.get("_opt") as Dictionary)["gi"] = false
	host.set("enable_crowd", false)
	root.add_child(host)
	for i in 4:
		await process_frame
	var of := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--of="):
			of = a.substr(5)
	var L: GDScript = load("res://sanctum/sn_light.gd")
	var zones: Dictionary = host.get("zones")
	var n := 0
	for box: AABB in L.call("_boxes", zones[of]):
		n += 1
		var rows: Array = []
		for q: String in zones:
			for l: Light3D in ((zones[q] as Node3D).get("lamps") as Array):
				var b := l.global_transform * l.get_aabb()
				if l.light_bake_mode != Light3D.BAKE_DISABLED and box.intersects(b):
					var c := box.intersection(b)
					rows.append([c.get_volume() / maxf(b.get_volume(), 0.001) * l.light_energy, "%-9s %-26s e %.2f reach %.1f at %s: %.0f %% of its reach is in it" % [q, l.name, l.light_energy, l.get_aabb().size.x * 0.5, l.global_position.snappedf(0.1), 100.0 * c.get_volume() / maxf(b.get_volume(), 0.001)]])
		rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		print("GILAMPS volume %d of %s %s: %d lamps" % [n, of, box, rows.size()])
		for r: Array in rows.slice(0, 14):
			print("GILAMPS   %.3f %s" % r)
	quit(0)
