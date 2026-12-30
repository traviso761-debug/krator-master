extends SceneTree
## Step 3 Headless Plan Gate for Dalab Trade Mission & Bio-Hub in Thalaba.
## Verifies 8 zones, 27 rooms, 33 links, 0 3D overlaps, 100% human reachability,
## and 100% Giant-order reachability with strict caste-boundary exclusion.

const TdPlan := preload("res://thalaba_dalab/td_plan.gd")


func _init() -> void:
	var faults: Array[String] = TdPlan.audit()
	print("DALAB PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		TdPlan.ORDER.size(), TdPlan.ROOMS.size(), TdPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: thalaba_dalab_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: thalaba_dalab_plan_test (%d faults)" % faults.size())
		quit(1)
