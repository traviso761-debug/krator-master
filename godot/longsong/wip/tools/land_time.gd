extends SceneTree
const Land := preload("res://longsong/ls_land.gd")
func _init() -> void:
	Land.load_data()
	var t := Time.get_ticks_usec()
	var n := 0
	var s := 0.0
	for j in range(-276, 62, 8):
		for i in range(-232, 234, 8):
			s += Land.ground(float(i), float(j))
			n += 1
	print("LAND %d samples, %.1f us each, mean %.2f; engine %s" % [n, float(Time.get_ticks_usec() - t) / n, s / n, ProjectSettings.get_setting("physics/3d/physics_engine")])
	for q: Array in [[-90, -30], [-90, -45], [44, -20], [50, -31], [70, -31], [30, -31], [0, -31], [43, -100], [41, -100], [60, -150], [-60, -150], [100, -100], [150, -100], [200, -60], [220, -60], [0, -200], [12, -200], [40, -200], [0, -2], [50, -2]]:
		print("LAND at %s: %.2f" % [q, Land.ground(float(q[0]), float(q[1]))])
	quit(0)
