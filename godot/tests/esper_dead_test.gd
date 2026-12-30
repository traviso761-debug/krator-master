extends SceneTree
## Esper's dead (krator/kcorpses.gd, esper/es_dead.gd): bodies left on the town's ground are seen to in daylight once
## the bell is down. Two bearers fetch each; a raider goes in the pit; a lancer of the town is laid out at the burial
## ground, mourned by his house and friends, and buried (a grave). A body out of the town's reach rots in three days
## unless salted. Headless, the sim stepped by minutes:
##   <godot> --headless --path godot --script res://tests/esper_dead_test.gd
const KCorpses := preload("res://krator/kcorpses.gd")

var es: Node3D = null
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	# the records alone first
	var reg: RefCounted = KCorpses.new()
	var a := str(reg.call("add", "A", "enemy", Vector3.ZERO, 0.0, 0.0))
	var b := str(reg.call("add", "B", "friend", Vector3.ZERO, 0.0, 0.0))
	reg.call("preserve", b, "salted")
	reg.call("tick", KCorpses.DECAY_MIN - 1.0)
	var mid: String = str((reg.call("get_rec", a) as Dictionary)["state"])
	reg.call("tick", KCorpses.DECAY_MIN + 1.0)
	ok("KCorpses: a body lies three days and is gone; one salted keeps", mid == "lying" and str((reg.call("get_rec", a) as Dictionary)["state"]) == "gone"
		and str((reg.call("get_rec", b) as Dictionary)["state"]) == "lying")
	es = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(es)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	var sim: Node3D = es.get("sim")
	var dl: Node = sim.get("dead_layer")
	var sky: Object = es.get("sky")
	var day := float(sky.get("day"))
	sim.call("jump_to", day, 7.5)
	var laid: Dictionary = sim.get("laid")
	var fields: Array = laid["fields"]
	# a raider dead in the east gardens, a lancer of the town dead by the north fields, one far out in the scrub and one
	# far out salted
	var fe: Dictionary = fields[0]
	var fn: Dictionary = fields[26]
	var raider := str(dl.call("unseen", "A rider of the Bani Qaht", "enemy", Vector2(float(fe["x"]) + 6.0, float(fe["z"])), "test.rider.0"))
	var lancer_ci := -1
	var citizens: Array = sim.get("citizens")
	for k in range(citizens.size()):
		var c: Dictionary = citizens[k]
		if str(c["role"]) == "lancer" and not c.has("hero"):
			lancer_ci = k
			break
	var lc: Dictionary = citizens[lancer_ci]
	lc["dead"] = true
	sim.call("_choose_task", lc)
	var lancer := str(dl.call("unseen", str((sim.call("person", lancer_ci) as Dictionary)["name"]), "friend", Vector2(float(fn["x"]) + 5.0, float(fn["z"])), str(lc["id"])))
	var far := str(dl.call("unseen", "A traveller", "neutral", Vector2(900.0, 700.0)))
	var far_salted := str(dl.call("unseen", "Another traveller", "neutral", Vector2(-950.0, 650.0)))
	ok("salting a body (es_dead.preserve)", bool(dl.call("preserve", far_salted, "salted")))
	ok("the dead lancer is out of the town's days: not drawn, not a combatant", not bool(sim.call("citizen_pos", lc)["outdoor"]) and not bool(sim.call("_combatant", lc)))
	var reg: RefCounted = dl.get("reg")
	var seen := {"fetching_pairs": 0, "borne": false, "mourners": 0}
	var st := func(id: String) -> String: return str((reg.call("get_rec", id) as Dictionary).get("state", ""))
	for i in range(140):   # to 21:30: a body is borne at a litter's pace, and the funeral waits for its mourners' walks (up to three hours)
		sim.call("step_minutes", 6.0)
		for j_v: Variant in (dl.get("jobs") as Dictionary).values():
			if ((j_v as Dictionary)["bearers"] as Array).size() >= 2:
				seen["fetching_pairs"] = maxi(int(seen["fetching_pairs"]), 1)
		if st.call(raider) == "borne" or st.call(lancer) == "borne":
			seen["borne"] = true
		var mourning := 0
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			if str(c["act"]) == "MOURN" and float(sim.get("clock_min")) >= float(c["t1"]):
				mourning += 1
		seen["mourners"] = maxi(int(seen["mourners"]), mourning)
		if st.call(raider) == "dumped" and st.call(lancer) == "buried":
			break
	var rep: Dictionary = dl.call("report")
	print("      said: ", dl.get("said"))
	print("      by %.1f h: %s; seen %s" % [fmod(float(sim.get("clock_min")) / 60.0, 24.0), str(rep), str(seen)])
	ok("two bearers go out to a body on the town's ground", int(seen["fetching_pairs"]) > 0)
	ok("a body is borne on the litter", bool(seen["borne"]))
	ok("the raider is thrown in the pit", st.call(raider) == "dumped")
	ok("the lancer is mourned at his grave (%d at the funeral) and buried" % int(seen["mourners"]), int(seen["mourners"]) >= 3 and st.call(lancer) == "buried" and int(rep["graves"]) == 1)
	ok("bodies out of the town's reach are not fetched", st.call(far) == "lying" and st.call(far_salted) == "lying")
	sim.call("step_minutes", KCorpses.DECAY_MIN)
	ok("three days on, the one left unsalted is gone; the salted one keeps", st.call(far) == "gone" and st.call(far_salted) == "lying")
	var undertaking := 0
	for c_v: Variant in citizens:
		if (c_v as Dictionary).has("undertake"):
			undertaking += 1
	ok("nobody is left with a body to see to", undertaking == 0 and (dl.get("jobs") as Dictionary).is_empty())
	print("esper_dead_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
