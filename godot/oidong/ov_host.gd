extends "res://esper/es_host.gd"
## The valley's host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over a valley station. The map is the ground's
## relief round the seat with the wet ground (the river's banks, the becks, the lake shores: ground.json's wet field).
## HUD text only: nothing here is drawn in the world (godot/CLAUDE.md: no English in the world).


func setup(p_scene: Node3D) -> void:
	var g: RefCounted = p_scene.get("ground")
	var m: Dictionary = g.get("meta") if g != null else {}
	map_half = 2400.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "%s (+%d m) · THE OIDONG VALLEY" % [str(m.get("name", "the valley")).to_upper(), int(float(m.get("datum_m", 2090.0)))]
	map_centre_label = "the seat"
	map_h_lo = float(m.get("datum_m", 2090.0)) - 40.0
	map_h_span = 160.0
	super.setup(p_scene)


## the wet ground, a 40 m cell at a time
func _paint_site(_laid: Dictionary, fill_obb: Callable, _fill_strip: Callable) -> void:
	var g: RefCounted = scene.get("ground")
	var z := map_centre.y - map_half
	while z < map_centre.y + map_half:
		var x := map_centre.x - map_half
		while x < map_centre.x + map_half:
			if float(g.call("wet_at", x + 20.0, z + 20.0)) > 0.45:
				fill_obb.call(x + 20.0, z + 20.0, 20.0, 20.0, 0.0, Color(0.26, 0.48, 0.34))
			x += 40.0
		z += 40.0
