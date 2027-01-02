extends SceneTree
## Step 3 Headless Plan-as-Data Gate for the Summit of Mt. Abora Pilgrimage Shrine.
## Verifies 8 zones, 31 rooms, 45 links, zero 3D volume overlap, caldera-rim bounds,
## reachability from switchback_landing, basalt crest thickness, and 8 chorten bounds.

const Plan := preload("res://mt_abora/ab_plan.gd")


func _init() -> void:
	var faults: Array[String] = Plan.audit()
	if faults.is_empty():
		print("MT. ABORA PLAN AUDIT: 0 faults (%d zones, %d rooms, %d links)" % [
			Plan.ORDER.size(), Plan.ROOMS.size(), Plan.LINKS.size()
		])
		quit(0)
	else:
		for f: String in faults:
			printerr("PLAN FAULT: " + f)
		printerr("MT. ABORA PLAN AUDIT: %d faults" % faults.size())
		quit(1)
