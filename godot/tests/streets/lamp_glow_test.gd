extends SceneTree
## The street lamps' map (krator/lamp_glow.gd, asset-pack study M3): every lamp of Pher, Thalaba and Erehwon City is
## painted (the table the study counted: lamps against lamps given a light), the glow peaks under a lamp and is gone past
## its disc, G / R gives the lamp heads' height, and the shader's turn takes a scene point back into the town's frame.
## Headless (it draws nothing):
##   python tools/harness.py lock --lane auto -- <godot> --headless --path godot --script res://tests/streets/lamp_glow_test.gd

var fails := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	print(("PASS  " if good else "FAIL  ") + label + ("  (" + detail + ")" if detail != "" else ""))
	if not good:
		fails += 1


func _initialize() -> void:
	var g: KLampGlow = KLampGlow.new()
	g.paint([Vector3(10.0, 4.0, 20.0), Vector3(60.0, 9.0, 20.0)])
	var under := g.sample(10.0, 20.0)
	var edge := g.sample(10.0 + KLampGlow.RADIUS * 0.8, 20.0)
	var gone := g.sample(35.0, 20.0)
	ok("A lamp's glow peaks under it, falls to its disc's edge, and is gone between two lamps 50 m apart",
		under.x > 0.8 and edge.x > 0.0 and edge.x < under.x * 0.2 and gone.x == 0.0, "under=%.3f edge=%.4f between=%.4f" % [under.x, edge.x, gone.x])
	ok("G / R is the lighting lamp's head height", absf(under.y / under.x - 4.0) < 0.01 and absf(g.sample(60.0, 20.0).y / g.sample(60.0, 20.0).x - 9.0) < 0.01)
	# the shader's turn (lib/lampglow: p = (c dx - s dz, s dx + c dz) with w = lamp_xf.w) against the node's transform
	var town := Node3D.new()
	town.transform = Transform3D(Basis(Vector3.UP, 0.7), Vector3(500.0, -40.0, -300.0))
	var local := Vector3(10.0, 4.0, 20.0)
	var wp := town.transform * local
	var turn := atan2(town.transform.basis.x.z, town.transform.basis.x.x)
	var w := -turn
	var d := wp - town.transform.origin
	var back := Vector2(cos(w) * d.x - sin(w) * d.z, sin(w) * d.x + cos(w) * d.z)
	ok("The shader's turn takes a scene point back into the town frame", back.distance_to(Vector2(local.x, local.z)) < 1e-3, str(back))
	# negative: the wrong sign misses the lamp
	var bad := Vector2(cos(turn) * d.x - sin(turn) * d.z, sin(turn) * d.x + cos(turn) * d.z)
	ok("Negative: the turn's other sign lands elsewhere", bad.distance_to(Vector2(local.x, local.z)) > 5.0, str(bad))
	town.free()
	g.free()
	# the three towns the study counted: every lamp in the map
	for t: Array in [["pher", 115, 23], ["thalaba", 69, 23], ["erehwon-city", 89, 28]]:
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s/town-laid.json" % t[0]))
		var lamps: Array = (j as Dictionary).get("lamps", []) if j is Dictionary else []
		var heads: Array = []
		for L: Variant in lamps:
			heads.append(Vector3(float(L["x"]), 3.6, float(L["z"])) if L is Dictionary else Vector3(float(L[0]), 3.6, float(L[1])))
		var m: KLampGlow = KLampGlow.new()
		m.paint(heads)
		var lit := 0
		for h: Vector3 in heads:
			if m.sample(h.x, h.z).x > 0.5:
				lit += 1
		ok("%s: every street lamp lights its ground (the study counted %d of %d)" % [t[0], t[2], t[1]], lamps.size() >= int(t[1]) * 0.9 and lit == lamps.size(),
			"lamps=%d lit=%d map=%dx%d at %.2f m" % [lamps.size(), lit, int(m.grid.w), int(m.grid.w), m.grid.z])
		m.free()
	print("RESULT fails=%d" % fails)
	quit(1 if fails > 0 else 0)
