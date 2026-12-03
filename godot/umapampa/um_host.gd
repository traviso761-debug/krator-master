extends "res://esper/es_host.gd"
## Umapampa HUD & strategic minimap host: paints the puna bofedal wetness, Lunar Megalith Sanctuary Circle,
## Umapampa-Pettai / Guari Core extent, northern boundary cairns, and SE Maidan piers & festival pilgrim camps.


func setup(p_scene: Node3D) -> void:
	map_half = 1100.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "UMAPAMPA (+3,770 m) · HATUN PUNA SANCTUARY & QUARTER"
	map_centre_label = "Plaza & Almanac Press"
	map_h_lo = 3700.0
	map_h_span = 180.0
	super.setup(p_scene)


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

	for m_v: Variant in (laid.get("megaliths", []) as Array):
		var m: Dictionary = m_v as Dictionary
		var rad := float(m.get("radius", 26.0))
		fill_obb.call(float(m["x"]), float(m["z"]), rad, rad, 0.0, Color(0.24, 0.86, 0.84))

	for p_v: Variant in (laid.get("maidan", []) as Array):
		var p: Dictionary = p_v as Dictionary
		fill_obb.call(float(p["x"]), float(p["z"]), 5.0, 4.0, float(p.get("yaw", 0.0)), Color(0.84, 0.54, 0.18))

	for mc_v: Variant in (laid.get("maidan_camps", []) as Array):
		var mc: Dictionary = mc_v as Dictionary
		var col := Color(0.92, 0.72, 0.20) if str(mc.get("focus", "")) == "wormwick" else Color(0.22, 0.22, 0.24)
		for t_v: Variant in (mc.get("records", []) as Array):
			var t: Dictionary = t_v as Dictionary
			fill_obb.call(float(t["x"]), float(t["z"]), float(t.get("w", 6.0)) * 0.5, float(t.get("d", 5.0)) * 0.5, float(t.get("ry", 0.0)), col)

	for c_v: Variant in (laid.get("cairns", []) as Array):
		var c: Dictionary = c_v as Dictionary
		fill_obb.call(float(c["x"]), float(c["z"]), 6.0, 6.0, float(c.get("yaw", 0.0)), Color(0.88, 0.24, 0.20))
