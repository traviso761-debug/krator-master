extends "res://esper/es_host.gd"
## Tiguantin Viejo HUD & Strategic Minimap Host:
## Paints cloud-forest gulley moisture, terraced quarters, and the History Monks' skylight dig into tube_lesser_06.


func setup(p_scene: Node3D) -> void:
	map_half = 900.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "TIGUANTIN VIEJO (+2,684 m) · CLOUD FOREST & FIRST MONASTERY DIG"
	map_centre_label = "Terraced Plaza"
	map_h_lo = 2520.0
	map_h_span = 300.0
	super.setup(p_scene)


func _paint_site(_laid: Dictionary, fill_obb: Callable, _fill_strip: Callable) -> void:
	var g: RefCounted = scene.get("ground")
	var z := map_centre.y - map_half
	while z < map_centre.y + map_half:
		var x := map_centre.x - map_half
		while x < map_centre.x + map_half:
			if float(g.call("wet_at", x + 20.0, z + 20.0)) > 0.35:
				fill_obb.call(x + 20.0, z + 20.0, 20.0, 20.0, 0.0, Color(0.20, 0.44, 0.24))
			x += 40.0
		z += 40.0

	var meta: Dictionary = g.get("meta") if g.get("meta") is Dictionary else {}
	var tig: Dictionary = meta.get("tiguantin", {}) as Dictionary
	var sky_d: Dictionary = tig.get("skylight", {}) as Dictionary
	if sky_d.has("x"):
		fill_obb.call(float(sky_d["x"]), float(sky_d["z"]), 14.0, 14.0, 0.0, Color(0.90, 0.66, 0.22))
