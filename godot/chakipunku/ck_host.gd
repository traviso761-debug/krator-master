extends "res://esper/es_host.gd"
## Chakipunku HUD & Strategic Minimap Host:
## Paints irrigated oasis wetness, Salt Huaca & Plaza, East-Gate Dasri Caravan Serai,
## 4 Nitre Yards, and live-toggleable Autumn Dasri Salt-Fair camps ([Shift+F] / button).


func setup(p_scene: Node3D) -> void:
	map_half = 900.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "CHAKIPUNKU (+2,376 m) · CHAKI PUNKU OASIS & DASRI SALT FAIR"
	map_centre_label = "Salt-Fair Plaza & Oasis"
	map_h_lo = 2240.0
	map_h_span = 260.0
	super.setup(p_scene)
	if ui != null and ui.get("btn_ride") is BaseButton:
		var fb := ui.get("btn_ride") as BaseButton
		fb.visible = true
		fb.text = "Dasri Fair"
		fb.pressed.connect(func() -> void:
			var next := not bool(scene.get("fair_active"))
			scene.call("set_fair_active", next)
			_populate_minimap()
		)


func _paint_site(laid: Dictionary, fill_obb: Callable, _fill_strip: Callable) -> void:
	var g: RefCounted = scene.get("ground")
	var z := map_centre.y - map_half
	while z < map_centre.y + map_half:
		var x := map_centre.x - map_half
		while x < map_centre.x + map_half:
			if float(g.call("wet_at", x + 20.0, z + 20.0)) > 0.42:
				fill_obb.call(x + 20.0, z + 20.0, 20.0, 20.0, 0.0, Color(0.28, 0.56, 0.30))
			x += 40.0
		z += 40.0

	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = f_v as Dictionary
		var k := str(f.get("kind", ""))
		if k == "ck_dasri_serai":
			fill_obb.call(float(f["x"]), float(f["z"]), 15.0, 13.0, float(f.get("yaw", 0.0)), Color(0.86, 0.66, 0.24))
		elif k == "ck_nitre_yard":
			fill_obb.call(float(f["x"]), float(f["z"]), 10.0, 9.0, float(f.get("yaw", 0.0)), Color(0.88, 0.78, 0.72))
		elif k == "ck_salt_huaca":
			fill_obb.call(float(f["x"]), float(f["z"]), 12.0, 10.0, float(f.get("yaw", 0.0)), Color(0.95, 0.94, 0.90))

	if bool(scene.get("fair_active")):
		for fc_v: Variant in (laid.get("fair_camps", []) as Array):
			var fc: Dictionary = fc_v as Dictionary
			for t_v: Variant in (fc.get("records", []) as Array):
				var t: Dictionary = t_v as Dictionary
				fill_obb.call(float(t["x"]), float(t["z"]), float(t.get("w", 6.0)) * 0.5, float(t.get("d", 4.6)) * 0.5, float(t.get("ry", 0.0)), Color(0.92, 0.36, 0.16))
