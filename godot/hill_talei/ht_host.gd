extends "res://esper/es_host.gd"
## Airuna & Hill Talei Upland HUD & Strategic Minimap Host:
## Paints valley moisture, revered Ancient Megalith sets, burdinola waterwheel forges, and the autumn fairground.


func setup(p_scene: Node3D) -> void:
	map_half = 1100.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "AIRUNA (+2,660 m) · HILL TALEI UPLAND & FAIRGROUND"
	map_centre_label = "Autumn Fairground & Sanctuary"
	map_h_lo = 2580.0
	map_h_span = 220.0
	var fair_label := ""
	if p_scene != null and p_scene.has_method("ht_host_config"):
		var cfg: Dictionary = p_scene.call("ht_host_config") as Dictionary
		if cfg.has("map_half"):
			map_half = float(cfg["map_half"])
		if cfg.has("map_centre"):
			map_centre = cfg["map_centre"] as Vector2
		if cfg.has("map_title"):
			map_title = str(cfg["map_title"])
		if cfg.has("map_centre_label"):
			map_centre_label = str(cfg["map_centre_label"])
		if cfg.has("map_h_lo"):
			map_h_lo = float(cfg["map_h_lo"])
		if cfg.has("map_h_span"):
			map_h_span = float(cfg["map_h_span"])
		fair_label = str(cfg.get("fair_button", ""))
	super.setup(p_scene)
	if fair_label != "" and p_scene.has_method("set_fair_active") and ui != null and ui.get("btn_ride") is BaseButton:
		var fb := ui.get("btn_ride") as BaseButton
		fb.visible = true
		fb.text = fair_label
		fb.pressed.connect(func() -> void:
			var cur: Variant = scene.get("fair_active")
			var next: bool = not (cur is bool and bool(cur))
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
				fill_obb.call(x + 20.0, z + 20.0, 20.0, 20.0, 0.0, Color(0.28, 0.48, 0.28))
			x += 40.0
		z += 40.0

	var pz: Dictionary = laid.get("plaza", {}) as Dictionary
	if pz.has("hx"):
		fill_obb.call(float(pz.get("x", 0.0)), float(pz.get("z", 0.0)), float(pz["hx"]), float(pz["hz"]), 0.0, Color(0.76, 0.62, 0.42))

	for m_v: Variant in (laid.get("megaliths", []) as Array):
		var m: Dictionary = m_v as Dictionary
		var rad := maxf(8.0, float(m.get("radius", 12.0)))
		var col := Color(0.26, 0.86, 0.84) if str(m.get("glow", "")) == "cyan" else Color(0.92, 0.56, 0.16)
		fill_obb.call(float(m["x"]), float(m["z"]), rad, rad, 0.0, col)

	for arr_k: String in ["fixed", "extras", "bloomeries", "gatehouses", "nuraghi", "tombs"]:
		for r_v: Variant in (laid.get(arr_k, []) as Array):
			var r: Dictionary = r_v as Dictionary
			var rk := str(r.get("kind", ""))
			if rk == "forge":
				fill_obb.call(float(r["x"]), float(r["z"]), 9.0, 7.0, float(r.get("yaw", 0.0)), Color(0.84, 0.34, 0.20))
			elif rk == "wind_bloomery":
				fill_obb.call(float(r["x"]), float(r["z"]), 9.0, 8.0, float(r.get("yaw", 0.0)), Color(0.92, 0.42, 0.14))
			elif rk == "gatehouse":
				fill_obb.call(float(r["x"]), float(r["z"]), 10.0, 8.0, float(r.get("yaw", 0.0)), Color(0.88, 0.72, 0.30))
			elif rk == "nuraghe":
				fill_obb.call(float(r["x"]), float(r["z"]), 8.0, 8.0, float(r.get("yaw", 0.0)), Color(0.68, 0.66, 0.64))
			elif rk == "tombs":
				fill_obb.call(float(r["x"]), float(r["z"]), 13.0, 5.0, float(r.get("yaw", 0.0)), Color(0.76, 0.36, 0.26))

	var fa: Variant = scene.get("fair_active")
	if fa is bool and bool(fa):
		for fc_v: Variant in (laid.get("fair_camps", []) as Array):
			var fc: Dictionary = fc_v as Dictionary
			for t_v: Variant in (fc.get("records", []) as Array):
				var t: Dictionary = t_v as Dictionary
				fill_obb.call(float(t["x"]), float(t["z"]), float(t.get("w", 5.8)) * 0.5, float(t.get("d", 4.4)) * 0.5, float(t.get("ry", 0.0)), Color(0.90, 0.32, 0.18))
