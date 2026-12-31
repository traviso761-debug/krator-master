extends SceneTree
## Step 3 Headless Plan Gate for Sekriḍ Crimson Monastery & Victory Shrine.
## Verifies 8 zones, 32 rooms, 46 face-aligned links, 0 3D overlaps, 100% reachability from
## lake_quay_approach, and exact plumb alignment of Oath-Stone/Cistern & Deviser Horn/Proof Vault.

const SkPlan := preload("res://sekrid_monastery/sk_plan.gd")


func _init() -> void:
	var faults: Array[String] = SkPlan.audit()
	print("SEKRID CRIMSON MONASTERY PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		SkPlan.ORDER.size(), SkPlan.ROOMS.size(), SkPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: sekrid_monastery_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: sekrid_monastery_plan_test (%d faults)" % faults.size())
		quit(1)
