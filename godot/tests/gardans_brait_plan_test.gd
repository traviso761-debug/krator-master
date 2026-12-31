extends SceneTree
## Step 3 Headless Plan Gate for Gārdans-Brāit Trio-Megalith Shrine.
## Verifies 8 zones, 30 rooms, 42 links, 0 3D overlaps, 100% reachability from
## orchard_forecourt, and exact vertical plumb containment of all 3 Megaliths & Roots.

const GbPlan := preload("res://gardans_brait/gb_plan.gd")


func _init() -> void:
	var faults: Array[String] = GbPlan.audit()
	print("GARDANS-BRAIT PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		GbPlan.ORDER.size(), GbPlan.ROOMS.size(), GbPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: gardans_brait_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: gardans_brait_plan_test (%d faults)" % faults.size())
		quit(1)
