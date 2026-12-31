extends SceneTree
## Step 3 Headless Plan Gate for The Gihon Forbidden City, Imperial Mint & Heir's Palace.
## Verifies 8 concentric zones, 31 rooms, 40 links, 0 3D volume overlaps,
## 100% human reachability from North Slate-Moat Drawbridge, and bullion convoy route.

const GmPlan := preload("res://gihon_mint/gm_plan.gd")


func _init() -> void:
	var faults: Array[String] = GmPlan.audit()
	print("GIHON MINT PLAN AUDIT: zones=%d rooms=%d links=%d faults=%d" % [
		GmPlan.ORDER.size(), GmPlan.ROOMS.size(), GmPlan.LINKS.size(), faults.size()
	])
	for f: String in faults:
		printerr("  FAULT: " + f)
	if faults.is_empty():
		print("PASS: gihon_mint_plan_test (0 faults)")
		quit(0)
	else:
		print("FAIL: gihon_mint_plan_test (%d faults)" % faults.size())
		quit(1)
