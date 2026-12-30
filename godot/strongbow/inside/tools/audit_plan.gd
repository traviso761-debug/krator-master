extends SceneTree
## Headless Step 3 plan & delve audit for Strongbow's interior.
## Verifies:
##   1. SbiPlan.audit(): shell containment, 0 room overlaps, nobody in Xanadu above T3,
##      tended Last Lamp at every lived/ruin border, full reachability & returnability.
##   2. SbiDelve.audit_delves(): KDELVE contract (border lamp, >=2 routes, tells & bypasses)
##      plus negative-paired live KHazardSet weight-crust physics (82 kg passes, 126.5 kg breaks,
##      save/restore persists broken state) and bad-air mask guard.

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const SbiDelve := preload("res://strongbow/inside/sbi_delve.gd")


func _init() -> void:
	var pa := SbiPlan.audit()
	var da := SbiDelve.audit_delves()
	print("STRONGBOW_PLAN_AUDIT rooms=%d links=%d borders=%d faults=%d" % [pa["rooms"], pa["links"], pa["borders"], (pa["faults"] as Array).size()])
	for f: String in (pa["faults"] as Array):
		printerr("  PLAN FAULT: " + f)
	print("STRONGBOW_DELVE_AUDIT delves=%d faults=%d" % [da["delves"], (da["faults"] as Array).size()])
	for f: String in (da["faults"] as Array):
		printerr("  DELVE FAULT: " + f)
	var ok := (pa["faults"] as Array).is_empty() and (da["faults"] as Array).is_empty()
	print("STRONGBOW_STEP3_AUDIT %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
