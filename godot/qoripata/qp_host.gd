extends "res://esper/es_host.gd"
## Qoripata HUD & Strategic Minimap Host:
## Paints bofedal wetness, Silver Plaza huaca/halls, downwind Blowpipe Smelters, Mine Adits & Izani Tollhouse.


func setup(p_scene: Node3D) -> void:
	map_half = 1000.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "QORIPATA (+3,408 m) · SILVER SMELTERS & IZANI ROAD TOLLHOUSE"
	map_centre_label = "Silver Plaza & Assay Hall"
	map_h_lo = 3300.0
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

	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = f_v as Dictionary
		var k := str(f.get("kind", ""))
		if k == "qp_smelter_yard":
			fill_obb.call(float(f["x"]), float(f["z"]), 9.0, 8.0, float(f.get("yaw", 0.0)), Color(0.92, 0.42, 0.14))
		elif k == "qp_mine_adit":
			fill_obb.call(float(f["x"]), float(f["z"]), 7.0, 6.0, float(f.get("yaw", 0.0)), Color(0.45, 0.50, 0.56))
		elif k == "tollhouse":
			fill_obb.call(float(f["x"]), float(f["z"]), 10.0, 8.0, float(f.get("yaw", 0.0)), Color(0.90, 0.90, 0.88))
