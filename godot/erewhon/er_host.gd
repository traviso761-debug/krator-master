extends "res://esper/es_host.gd"
## Erehwon's host HUD & minimap (extends esper/es_host.gd).

func setup(p_scene: Node3D) -> void:
	map_half = 520.0
	map_centre = Vector2(0.0, 80.0)
	map_title = "EREHWON (-518 m) · LAKE EREHWON"
	map_centre_label = "grand market"
	map_h_lo = -528.0
	map_h_span = 52.0
	super.setup(p_scene)


func _paint_map(laid: Dictionary, cen: Vector2, fr: Array) -> Image:
	var img: Image = super._paint_map(laid, cen, fr)
	var n: int = img.get_width()
	var x0: float = float(fr[0])
	var x1: float = float(fr[1])
	var z0: float = float(fr[2])
	var z1: float = float(fr[3])
	for iy in range(n):
		var wz: float = lerpf(z0, z1, (float(iy) + 0.5) / float(n))
		for ix in range(n):
			var wx: float = lerpf(x0, x1, (float(ix) + 0.5) / float(n))
			var h: float = float(scene.call("height_at", wx, wz))
			if h < -520.0:
				img.set_pixel(ix, iy, Color(0.08, 0.25, 0.42))
	# Tint green amphitheater land where not already drawn by lots/ways
	return img


func tick(dt: float) -> void:
	if ui == null:
		return
	var sky: Node = scene.get("sky")
	var cam: Camera3D = scene.get("cam")
	ui.sync_standalone_state("EREHWON (-518 m, Lake Erehwon)", float(sky.get("hour")), float(scene.get("clock_rate")), false, false)
	_acc += dt
	if _acc < 0.2:
		return
	_acc = 0.0
	var sim: Node = scene.get("sim")
	var extra := ""
	if sim != null:
		var sm: Dictionary = sim.get("metrics")
		var rep: Dictionary = sim.call("get_ledger_report")
		var money: Dictionary = sim.get("money")
		extra = "Erehwon: %d citizens · %d outdoors (%d rigged)" % [(sim.get("citizens") as Array).size(), int(sm.get("outdoor", 0)), int(sm.get("rigged", 0))]
		extra += "\nTreasury: %.0f qud · ledger %s" % [float(money.get("treasury", 0.0)), "closed" if bool(rep.get("ok", false)) else "OFF"]
		extra += "\nCaravans: %d glyptodont trains (sep %.1f m)" % [(sim.get("caravans") as Array).size(), float(sm.get("min_glyptodont_sep", 0.0))]
		extra += "\nWater:    %d Lake Erehwon vessels" % int(sm.get("watercraft_count", 0))
	var p: Vector3 = cam.global_position
	ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, float(scene.call("height_at", p.x, p.z)), null, extra)
	_refresh_status()
	_update_minimap()
