extends SceneTree
## Step 3 Headless Plan Gate for Lightwall Half-Underground Glaziers' Temple & Meeting Hall.
## Verifies 8 zones, 27 rooms, 36 links, 0 3D overlaps, >= 1.60 m cliff rock overburden,
## dual 0.94x/1.0x door clearances, and 100% reachability from Stair Foot Plaza (-10.2 m)
## up to Band 2 Fault-Scarp Lookout (+10.2 m) and deep into the Dark Adit (-3.6 m).

const LwPlan := preload("res://lightwall_temple/lw_plan.gd")


func _init() -> void:
	var faults: Array[String] = LwPlan.audit()
	print("LIGHTWALL TEMPLE PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		LwPlan.ORDER.size(), LwPlan.ROOMS.size(), LwPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: lightwall_temple_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: lightwall_temple_plan_test (%d faults)" % faults.size())
		quit(1)
