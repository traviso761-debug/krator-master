extends "res://esper/es_host.gd"
## Ys Krabi-Lagoon Host UI & Bathymetric Minimap (`godot/ys/ys_host.gd`).
## Extends `esper/es_host.gd` (`KratorHostUI`), framing the drowned Ancient grid, coral tombolos,
## undercut karst sea-stacks, enclosed Hongs, bone-rib skybridges, and the Amphitriton Island.


func setup(p_scene: Node3D) -> void:
	map_half = 1250.0
	map_centre = Vector2(60.0, 260.0)
	map_title = "YS (SEA DATUM 0 m · 1.89 ATM) · KRABI LAGOON CAPITAL"
	map_centre_label = "The Amphitriton"
	map_h_lo = -25.0
	map_h_span = 115.0
	super.setup(p_scene)


func _paint_map(laid: Dictionary, cen: Vector2, fr: Array) -> Image:
	var l2 := laid.duplicate()
	l2["extras"] = []
	var img: Image = super._paint_map(l2, cen, fr)
	var n := img.get_width()
	var px_m: float = (float(fr[1]) - float(fr[0])) / float(n)

	# Paint turquoise Krabi carbonate shoals & deep cobalt lagoon lanes
	for iy in range(n):
		var wz: float = float(fr[2]) + (float(iy) + 0.5) * px_m
		for ix in range(n):
			var wx: float = float(fr[0]) + (float(ix) + 0.5) * px_m
			var h: float = float(scene.call("height_at", wx, wz))
			if h < 0.0:
				var col := Color(0.18, 0.72, 0.66).lerp(Color(0.04, 0.16, 0.28), clampf(-h / 18.0, 0.0, 1.0))
				img.set_pixel(ix, iy, col)

	# Paint bone-rib spans & the Amphitriton drawbridge in ivory-coral
	for sp_v: Variant in (laid.get("spans", []) as Array):
		var sp: Dictionary = sp_v
		var a: Array = sp["a"]
		var b: Array = sp["b"]
		var pa := Vector2(float(a[0]), float(a[2]))
		var pb := Vector2(float(b[0]), float(b[2]))
		var steps := maxi(1, int(pa.distance_to(pb) / (px_m * 0.5)))
		var col := Color(0.98, 0.80, 0.42) if str(sp.get("kind", "")) == "drawbridge" else Color(0.92, 0.88, 0.80)
		for s in range(steps + 1):
			var p := pa.lerp(pb, float(s) / float(steps))
			var ix := int((p.x - float(fr[0])) / px_m)
			var iy := int((p.y - float(fr[2])) / px_m)
			if ix >= 0 and iy >= 0 and ix < n and iy < n:
				img.set_pixel(ix, iy, col)
	return img
