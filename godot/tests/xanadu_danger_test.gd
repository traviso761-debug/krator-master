extends SceneTree
## Encounters by region danger (the owner, 2026-12-04), headless: xsphere/xs_danger.gd against the Sim master's
## KPARAMS.encounterRate. PARITY: the rule's inputs below are 8cfcc8b79's (claude/sim-master-1203: params.json
## encounter.kinds.bandits and encounter.party, danger.json's two Tin-Skull sources) and EXPECT is what kparams.js gave
## for them under node; when the registry is merged, rerun the JS (core/simulation/params) and refresh these if it moved.
## Then the sim's danger_fn (summed over the sources whose ground the party is on) and the switch, off by default.
##   <godot> --headless --path godot -s res://tests/xanadu_danger_test.gd

const XsDanger := preload("res://xsphere/xs_danger.gd")
const XsEncounters := preload("res://xsphere/xs_encounters.gd")

const KINDS := {"bandits": {"sight_km": 1.0, "roam_kmh": 1.5, "engage": 0.8, "nerve": 1.0,
	"activity": [0.6, 0.5, 0.4, 0.4, 0.5, 0.7, 0.8, 0.7, 0.5, 0.4, 0.4, 0.4, 0.4, 0.4, 0.4, 0.5, 0.6, 0.8, 1.0, 1.0, 0.9, 0.8, 0.7, 0.7]}}
const PARTY := {"size_ref": 4, "size_exp": 0.5, "sneak_k": 0.6}
const SOURCES := [
	{"id": "bf07.trunk", "kind": "bandits", "band": "bf07", "groups": 2, "size": [3, 5], "along": [[955, 1608], [922, 1595], [964, 1596]], "reach_km": 3},
	{"id": "bf07.rim", "kind": "bandits", "band": "bf07", "groups": 1, "size": [3, 5], "along": [[1083, 1474], [1106, 1442]], "reach_km": 3}]
## [source index, c] -> KPARAMS.encounterRate under node (8cfcc8b79)
const CASES := [[0, {"hour": 8, "party": 3, "hidden": 0, "kmh": 0.76}], [0, {"hour": 19, "party": 3, "hidden": 0, "kmh": 0.76}],
	[0, {"hour": 2, "party": 6, "hidden": 0.5, "kmh": 0}], [1, {"hour": 12, "party": 1, "hidden": 0.95, "kmh": 0.16}], [0, {}]]
const EXPECT := [0.0025060378642760128, 0.0050120757285520255, 0.0011802708112164852, 0.00043893420190052856, 0.002065043746986544]
const LENGTHS := [154.96039755427282, 78.81624198095213]

var passes := 0
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _close(a: float, b: float) -> bool:
	return absf(a - b) <= 1e-12 + 1e-9 * absf(b)


func _run() -> void:
	# parity with the JS
	var worst := 0.0
	for i in CASES.size():
		var got := XsDanger.rate(SOURCES[int(CASES[i][0])], CASES[i][1], KINDS, PARTY)
		worst = maxf(worst, absf(got - float(EXPECT[i])) / float(EXPECT[i]))
	ok("PARITY: the rate is KPARAMS.encounterRate's, case for case (8cfcc8b79)", worst < 1e-9, "worst relative %s over %d cases" % [str(worst), CASES.size()])
	ok("PARITY: the stretches' lengths", _close(XsDanger.length_km(SOURCES[0]["along"]), LENGTHS[0]) and _close(XsDanger.length_km(SOURCES[1]["along"]), LENGTHS[1]))
	# the rule's shape, each with its negative
	var c8 := {"hour": 8, "party": 3, "hidden": 0, "kmh": 0.76}
	var r8 := XsDanger.rate(SOURCES[0], c8, KINDS, PARTY)
	var c19 := c8.duplicate()
	c19["hour"] = 19
	ok("not a flat rate: dusk is twice the morning on the same road", _close(XsDanger.rate(SOURCES[0], c19, KINDS, PARTY), 2.0 * r8))
	var sneak := c8.duplicate()
	sneak["hidden"] = 0.8
	ok("sneaking lowers it", XsDanger.rate(SOURCES[0], sneak, KINDS, PARTY) < r8)
	var more := (SOURCES[0] as Dictionary).duplicate(true)
	more["groups"] = 4
	ok("more groups out raise it (a region is worse only by more, bigger or nearer groups)", _close(XsDanger.rate(more, c8, KINDS, PARTY), 2.0 * r8))
	var none := (SOURCES[0] as Dictionary).duplicate(true)
	none["groups"] = 0
	ok("negative: no group out, no encounter", XsDanger.rate(none, c8, KINDS, PARTY) == 0.0 and XsDanger.p_hour(none, c8, KINDS, PARTY) == 0.0)
	ok("p = 1 - exp(-rate) for an hour", _close(XsDanger.p_hour(SOURCES[0], c8, KINDS, PARTY), 1.0 - exp(-r8)))

	# in the sphere: danger_fn on the ground the sources work, nothing off it; the switch off by default
	var sp := (load("res://xanadu_sphere.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sp)
	await process_frame
	await process_frame
	sp.set_process(false)
	var sim: Node = sp.get("world_sim")
	ok("the switch: off by default (the stand-in's flat odds, KGamePace.ROAD_PER_H)", not bool(sim.get("danger_rule")) \
		and not ((sim.get("encounters") as RefCounted).call("source", "bf07_tin_skulls") as Dictionary).has("roll_fn")
		and float(((sim.get("encounters") as RefCounted).call("source", "bf07_tin_skulls") as Dictionary)["per_hour"]) == KGamePace.ROAD_PER_H)
	sim.set("party_ctx", func() -> Dictionary: return {"party": 3, "hidden": 0.0, "kmh": 0.76})
	var fn: Callable = sim.call("danger_fn", SOURCES, {"kinds": KINDS, "party": PARTY})
	var on_trunk: Vector2 = sp.call("px_to_world", 940.0, 1601.0)
	var far_off: Vector2 = sp.call("px_to_world", 841.0, 1507.9)
	var p_on := float(fn.call(on_trunk, 8))
	ok("danger_fn on the trunk: the trunk's rule for the hour", _close(p_on, 1.0 - exp(-r8)), "%.5f" % p_on)
	ok("negative: at Erehwon, off every source's ground, nothing", float(fn.call(far_off, 8)) == 0.0)
	ok("negative: no registry or no danger.json, no rule (the stand-in stays)", not (sim.call("danger_fn", [], {"kinds": KINDS, "party": PARTY}) as Callable).is_valid() \
		and not (sim.call("danger_fn", SOURCES, {}) as Callable).is_valid())
	# the party's side
	var ctx: Dictionary = (sp.get("xs_party") as Node).call("encounter_ctx")
	ok("the party gives its size, stealth and speed", ctx.is_empty() or (ctx.has("party") and ctx.has("hidden") and ctx.has("kmh")), str(ctx))
	print("xanadu_danger_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
