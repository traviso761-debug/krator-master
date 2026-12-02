extends "res://esper/es_host.gd"
## Kallpamarca HUD & Strategic Minimap Host:
## Paints Northern Bench moisture, Northern Huaca & Plaza, Pasture Gatehouse,
## Tower-Honey Vaults, 3 Charcoal Yards, and live-toggleable Apu's Pasture Muster camps ([Shift+F] / button).


func setup(p_scene: Node3D) -> void:
	map_half = 1000.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "KALLPAMARCA (+3,537 m) · HANAN TIGUANTIN & PASTURE GATE"
	map_centre_label = "Northern Huaca Plaza"
	map_h_lo = 3380.0
	map_h_span = 320.0
	super.setup(p_scene)
	if ui != null and ui.get("btn_ride") is BaseButton:
		var fb := ui.get("btn_ride") as BaseButton
		fb.visible = true
		fb.text = "Pasture Muster"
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
			if float(g.call("wet_at", x + 20.0, z + 20.0)) > 0.45:
				fill_obb.call(x + 20.0, z + 20.0, 20.0, 20.0, 0.0, Color(0.26, 0.50, 0.30))
			x += 40.0
		z += 40.0

	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = f_v as Dictionary
		var k := str(f.get("kind", ""))
		if k == "km_pasture_gate":
			fill_obb.call(float(f["x"]), float(f["z"]), 11.0, 9.0, float(f.get("yaw", 0.0)), Color(0.86, 0.56, 0.20))
		elif k == "km_charcoal_yard":
			fill_obb.call(float(f["x"]), float(f["z"]), 11.0, 9.0, float(f.get("yaw", 0.0)), Color(0.22, 0.20, 0.19))
		elif k == "km_honey_store":
			fill_obb.call(float(f["x"]), float(f["z"]), 9.0, 8.0, float(f.get("yaw", 0.0)), Color(0.82, 0.62, 0.24))
		elif k == "km_northern_huaca":
			fill_obb.call(float(f["x"]), float(f["z"]), 13.0, 11.0, float(f.get("yaw", 0.0)), Color(0.92, 0.88, 0.82))

	if bool(scene.get("fair_active")):
		for fc_v: Variant in (laid.get("fair_camps", []) as Array):
			var fc: Dictionary = fc_v as Dictionary
			for t_v: Variant in (fc.get("records", []) as Array):
				var t: Dictionary = t_v as Dictionary
				fill_obb.call(float(t["x"]), float(t["z"]), float(t.get("w", 6.0)) * 0.5, float(t.get("d", 4.6)) * 0.5, float(t.get("ry", 0.0)), Color(0.76, 0.24, 0.20))
