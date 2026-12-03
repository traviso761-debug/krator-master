extends "res://esper/es_host.gd"
## Bè-tõ-pò's host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the crater-rim town and the Kettle. The map is
## framed on the rim and the lagoon together and paints the sea, the quay and the hoists' shafts
## (settlements/battered-port/PLAN-GODOT.md section 2). The laid town's `extras` is a record of named works here (hoists,
## boom, vault, quay), not Esper's list, so the base map is painted from a copy without it and the works painted after.


func setup(p_scene: Node3D) -> void:
	map_half = 900.0
	map_centre = Vector2(-80.0, -120.0)
	map_title = "BÈ-TÕ-PÒ (+115 m) · BATTERED ISLE"
	map_centre_label = "the rim"
	map_h_lo = -30.0
	map_h_span = 170.0
	super.setup(p_scene)


func _paint_map(laid: Dictionary, cen: Vector2, fr: Array) -> Image:
	var l2 := laid.duplicate()
	l2["extras"] = []
	l2["bp_extras"] = laid.get("extras", {}) if laid.get("extras") is Dictionary else {}
	var img: Image = super._paint_map(l2, cen, fr)
	# the sea and the Kettle: every pixel whose ground is under the water, tinted by its depth
	var n := img.get_width()
	var px_m: float = (float(fr[1]) - float(fr[0])) / float(n)
	for iy in range(n):
		var wz: float = float(fr[2]) + (float(iy) + 0.5) * px_m
		for ix in range(n):
			var wx: float = float(fr[0]) + (float(ix) + 0.5) * px_m
			var h: float = float(scene.call("height_at", wx, wz))
			if h < 0.0:
				img.set_pixel(ix, iy, Color(0.16, 0.30, 0.36).lerp(Color(0.06, 0.14, 0.20), clampf(-h / 30.0, 0.0, 1.0)))
	_paint_works(img, l2["bp_extras"], fr)
	return img


## the hoists' shafts, the quay, the boom and the vault, from the laid town's extras
func _paint_works(img: Image, ex: Dictionary, fr: Array) -> void:
	var n := img.get_width()
	var px_m: float = (float(fr[1]) - float(fr[0])) / float(n)
	var dot := func(x: float, z: float, r: float, col: Color) -> void:
		var cx := int((x - float(fr[0])) / px_m)
		var cz := int((z - float(fr[2])) / px_m)
		var rp := maxi(1, int(r / px_m))
		for j in range(cz - rp, cz + rp + 1):
			for i in range(cx - rp, cx + rp + 1):
				if i >= 0 and j >= 0 and i < n and j < n and Vector2(i - cx, j - cz).length() <= rp:
					img.set_pixel(i, j, col)
	var line := func(a: Vector2, b: Vector2, w: float, col: Color) -> void:
		var L := a.distance_to(b)
		var k := maxi(1, int(L / (px_m * 0.5)))
		for s in range(k + 1):
			var p := a.lerp(b, float(s) / k)
			dot.call(p.x, p.y, w * 0.5, col)
	for h_v: Variant in (ex.get("hoists", []) as Array):
		var H: Dictionary = h_v
		var b: Dictionary = H.get("bottom", {})
		var t: Dictionary = H.get("top", {})
		if b.has("x") and t.has("x"):
			line.call(Vector2(float(b["x"]), float(b["z"])), Vector2(float(t["x"]), float(t["z"])), 6.0, Color(0.55, 0.42, 0.30))
	if ex.get("quay") is Dictionary and ((ex["quay"] as Dictionary).get("edge") is Array):
		var e: Array = ex["quay"]["edge"]
		line.call(Vector2(float(e[0][0]), float(e[0][1])), Vector2(float(e[1][0]), float(e[1][1])), 6.0, Color(0.62, 0.58, 0.52))
	if ex.get("boom") is Dictionary:
		var B: Dictionary = ex["boom"]
		line.call(Vector2(float(B["a"][0]), float(B["a"][1])), Vector2(float(B["b"][0]), float(B["b"][1])), 4.0, Color(0.30, 0.28, 0.26))
	if ex.get("vault") is Dictionary:
		var V: Dictionary = ex["vault"]
		dot.call(float(V["cx"]), float(V["cz"]), float(V["rz"]), Color(0.10, 0.12, 0.16))
