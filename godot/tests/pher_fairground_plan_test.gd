extends SceneTree
## Step 3 Headless Plan Gate for The Fairground at Phēr.
## Verifies 8 zones, 35 rooms, 50 links, 0 3D overlaps, 100% reachability from
## ferry_quay_center, and >= 0.50 m structural slab clearance across all stacked storeys.

const PfPlan := preload("res://pher_fairground/pf_plan.gd")


func _init() -> void:
	var faults: Array[String] = PfPlan.audit()
	print("PHER FAIRGROUND PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		PfPlan.ORDER.size(), PfPlan.ROOMS.size(), PfPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: pher_fairground_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: pher_fairground_plan_test (%d faults)" % faults.size())
		quit(1)
