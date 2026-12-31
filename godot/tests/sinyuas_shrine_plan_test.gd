extends SceneTree
## Step 3 Headless Plan Gate for Sinyuas-Rilz Moving Reed Shrine.
## Verifies 8 zones, 31 rooms (20 fixed shore + 11 moving vessel), 44 links,
## zero lagoon intrusions, zero 3D overlaps, exact <= 1 cm gangplank alignment
## across all 4 seasonal berths (A, B, C, D), and 100% reachability at every berth!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")


func _init() -> void:
	var faults: Array[String] = SrPlan.audit()
	print("SINYUAS-RILZ SHRINE PLAN AUDIT: zones=%d rooms=%d links=%d berths=%d faults=%d" % [
		SrPlan.ORDER.size(), SrPlan.ROOMS.size(), SrPlan.LINKS.size(), SrPlan.BERTH_ORDER.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: sinyuas_shrine_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: sinyuas_shrine_plan_test (%d faults)" % faults.size())
		quit(1)
