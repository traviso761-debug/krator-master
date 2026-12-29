extends SceneTree
## where a bounce volume has more lamps to take in than it can (32), and which they are, weakest first.   -- --zones=a,b,c --no-gi --no-crowd
func _initialize() -> void:
	_go.call_deferred()
	create_timer(90.0).timeout.connect(func() -> void: quit(3))


func _go() -> void:
	var host: Node = (load("res://longsong.tscn") as PackedScene).instantiate()
	(host.get("_opt") as Dictionary)["gi"] = false
	host.set("enable_crowd", false)
	root.add_child(host)
	for i in 4:
		await process_frame
	var L: GDScript = load("res://sanctum/sn_light.gd")
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		L.call("choose", zones[id])
	var told := {}
	for id: String in zones:
		var seen: Array = [id]
		for q: String in ((zones[id] as Node3D).get("spec") as Dictionary).get("sees", []):
			if zones.has(q):
				seen.append(q)
		for of: String in seen:
			var n := 0
			for box: AABB in L.call("_boxes", zones[of]):
				n += 1
				var rows: Array = []
				for q: String in seen:
					for l: Light3D in ((zones[q] as Node3D).get("lamps") as Array):
						var b := l.global_transform * l.get_aabb()
						if l.light_bake_mode != Light3D.BAKE_DISABLED and box.intersects(b):
							var c := box.intersection(b)
							rows.append([c.get_volume() / maxf(b.get_volume(), 0.001) * l.light_energy, "%-9s %-24s e %.2f: %.0f %% of its reach is in it" % [q, l.name, l.light_energy, 100.0 * c.get_volume() / maxf(b.get_volume(), 0.001)]])
				if rows.size() > 30:
					print("GIMOST from %s: %s's volume %d has %d" % [id, of, n, rows.size()])
					if not told.has([of, n]):
						told[[of, n]] = true
						rows.sort_custom(func(p: Array, r: Array) -> bool: return p[0] < r[0])
						for j in mini(9, rows.size()):
							print("GIMOST    ", rows[j][1])
	quit(0)
