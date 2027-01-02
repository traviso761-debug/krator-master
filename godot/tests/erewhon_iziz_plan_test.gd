extends SceneTree
## Step 3 Headless Plan Gate for the Custom Iziz Embassy & Trade Mission for Erewhon.
## Verifies 8 zones, 32 strictly non-overlapping rooms, 49 face-aligned links,
## 100% human reachability from South Fondaco Gate, and Twins 3.5x3.2 m choke-gauge convoy route.

const IzPlan := preload("res://erewhon_iziz/iz_plan.gd")


func _init() -> void:
	var faults: Array[String] = IzPlan.audit()
	print("EREWHON IZIZ EMBASSY PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		IzPlan.ORDER.size(), IzPlan.ROOMS.size(), IzPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: erewhon_iziz_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: erewhon_iziz_plan_test (%d faults)" % faults.size())
		quit(1)
