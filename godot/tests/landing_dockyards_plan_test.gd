extends SceneTree
## Step 3 Headless Plan Gate for The Landing Dockyards & Quay.
## Verifies 8 zones, 34 rooms, 47 links, 0 3D overlaps, >= 52 m Qiblai Wall clearance,
## uncut cataract/lake channels, and 100% reachability from pier_root_apron.

const LdPlan := preload("res://landing_dockyards/ld_plan.gd")


func _init() -> void:
	var faults: Array[String] = LdPlan.audit()
	print("LANDING DOCKYARDS PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		LdPlan.ORDER.size(), LdPlan.ROOMS.size(), LdPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: landing_dockyards_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: landing_dockyards_plan_test (%d faults)" % faults.size())
		quit(1)
