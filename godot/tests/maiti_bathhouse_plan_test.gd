extends SceneTree
## Step 3 Headless Plan Gate for The Māiti-Phāuntan Hero Bathhouse & Aristocratic Retreat.
## Verifies 8 zones, 34 rooms, 43 links, 0 3D volume overlaps, door clearances >= 1.40x2.35 m,
## and 100% reachability across all 7 terraced levels from the Lake Erehwon Noble Quay.

const MbPlan := preload("res://maiti_bathhouse/mb_plan.gd")


func _init() -> void:
	var faults: Array[String] = MbPlan.audit()
	print("MAITI BATHHOUSE PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		MbPlan.ORDER.size(), MbPlan.ROOMS.size(), MbPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: maiti_bathhouse_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: maiti_bathhouse_plan_test (%d faults)" % faults.size())
		quit(1)
