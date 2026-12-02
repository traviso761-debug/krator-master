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

	var pz: Dictionary = laid.get("plaza", {}) as Dictionary
	if pz.has("hx"):
		fill_obb.call(float(pz.get("x", 0.0)), float(pz.get("z", 0.0)), float(pz["hx"]), float(pz["hz"]), 0.0, Color(0.76, 0.62, 0.42))

	for m_v: Variant in (laid.get("megaliths", []) as Array):
		var m: Dictionary = m_v as Dictionary
		var rad := maxf(8.0, float(m.get("radius", 12.0)))
		var col := Color(0.26, 0.86, 0.84) if str(m.get("glow", "")) == "cyan" else Color(0.92, 0.56, 0.16)
		fill_obb.call(float(m["x"]), float(m["z"]), rad, rad, 0.0, col)

	for arr_k: String in ["fixed", "extras"]:
		for r_v: Variant in (laid.get(arr_k, []) as Array):
			var r: Dictionary = r_v as Dictionary
			if str(r.get("kind", "")) == "forge":
				fill_obb.call(float(r["x"]), float(r["z"]), 9.0, 7.0, float(r.get("yaw", 0.0)), Color(0.84, 0.34, 0.20))
