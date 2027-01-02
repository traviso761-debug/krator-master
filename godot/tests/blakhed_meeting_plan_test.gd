extends SceneTree
## Step 3 Headless Plan Gate for Blakhed Meeting Grounds.
## Verifies 8 zones, 31 rooms, 44 links, 0 3D overlaps, stacked floor slab thickness,
## rim clearances, and 100% reachability across all 7 elevations (-3.2 m to +4.2 m).

const BmPlan := preload("res://blakhed_meeting/bm_plan.gd")


func _init() -> void:
	var faults: Array[String] = BmPlan.audit()
	print("BLAKHED MEETING GROUNDS PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		BmPlan.ORDER.size(), BmPlan.ROOMS.size(), BmPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: blakhed_meeting_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: blakhed_meeting_plan_test (%d faults)" % faults.size())
		quit(1)
