extends SceneTree
## The shared registry (krator/sim/registry.json, KTownRegistry) and the KTownWork hooks it feeds: the registry's own
## checks (TECH-TREE.md 6.4), the polities' techs, placed stations, the gate's every refusal, and section 3.2's worked
## rates (flour, yarn, the rifle), each with a negative.
##   & <godot> --headless --path godot --script res://tests/sim/ktown_registry_test.gd

const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")

var passed := 0
var failed := 0


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func near(a: float, b: float, tol: float = 0.01) -> bool:
	return absf(a - b) <= tol * maxf(1.0, absf(b))


## kg an hour of a recipe's first output by one average worker at a placed station
func kg_h(reg: RefCounted, rid: String, kind: String, power: String, extra: Dictionary = {}) -> float:
	var rc: Dictionary = reg.call("recipe", rid)
	var st: Dictionary = reg.call("station_at", kind, power)
	var w := {"recipe": rc, "worker": extra.get("worker", {"skill": {str(rc["trade"]): 50.0}}), "station": st}
	if extra.has("space"):
		w["space"] = extra["space"]
	var out_kg := float((rc["out"] as Dictionary).values()[0])
	return KTownWork.per_hour(rc) * out_kg * KTownWork.work_factor(w, reg.call("table"))


func _initialize() -> void:
	var reg: RefCounted = KTownRegistry.shared()
	ok("registry: read", bool(reg.get("ok")) and (reg.get("recipes") as Dictionary).size() >= 180 and (reg.get("polities") as Dictionary).size() >= 42)
	var bad: Array = reg.call("check")
	ok("registry: its own checks pass (ids, loops, held techs, mass, inputs)", bad.is_empty(), "%d: %s" % [bad.size(), str(bad.slice(0, 8))])
	# a broken copy fails each check (the negatives)
	var broken: RefCounted = KTownRegistry.load_from(KTownRegistry.PATH)
	(broken.get("recipes") as Dictionary)["bad_mass"] = {"id": "bad_mass", "in": {"salt": 1.0}, "out": {"salt": 2.0}, "tech": "no_such_tech", "equipment": ["no_station"], "culture_tech": []}
	(broken.get("recipes") as Dictionary)["bad_input"] = {"id": "bad_input", "in": {"unobtainium": 1.0}, "out": {"x": 0.5}, "tech": "", "equipment": [], "culture_tech": []}
	(broken.get("techs_by_id") as Dictionary)["loop_a"] = {"id": "loop_a", "kind": "general", "family": "x", "level": 9, "needs": ["loop_b"]}
	(broken.get("techs_by_id") as Dictionary)["loop_b"] = {"id": "loop_b", "kind": "general", "family": "x", "level": 9, "needs": ["loop_a"]}
	var bt: String = str(broken.call("check"))
	ok("registry (neg): a missing tech, a missing station, made mass, an unmade input and a loop are each caught",
		"no tech no_such_tech" in bt and "no station no_station" in bt and "makes mass" in bt and "neither made nor gathered" in bt and "prerequisite loop" in bt, bt.left(300))
	# the polities' techs
	var rep: Array = reg.call("techs", "iron_republic")
	ok("techs: a level expands to every level under it, with its cultural techs", "arms_1" in rep and "arms_4" in rep and "gun_works" in rep)
	var kor: Array = reg.call("techs", "korona")
	ok("techs (neg): the Korona tribes at arms 1 hold neither arms_3 nor the gun works", "arms_1" in kor and not ("arms_3" in kor) and not ("gun_works" in kor))
	# the gate
	var rifle: Dictionary = reg.call("recipe", "rifle")
	var musket: Dictionary = reg.call("recipe", "musket")
	var gw: Dictionary = reg.call("station_at", "gun_works", "water")
	ok("gate: the Republic's gun works makes rifles", KTownWork.can_make(rifle, {"region": "iron_republic", "techs": rep, "station": gw}) == "")
	ok("gate (neg): the Korona cannot make a musket (tech)", KTownWork.can_make(musket, {"techs": kor, "station": reg.call("station_at", "gunsmith")}) == "tech")
	var iz: Array = reg.call("techs", "iziz")
	var iz_ok: bool = "arms_4" in iz
	ok("gate (neg): arms_4 without the Republic's cultural tech is refused (culture_tech)", not iz_ok or KTownWork.can_make(rifle, {"techs": iz, "station": gw}) == "culture_tech")
	var why_w := KTownWork.can_make(rifle, {"region": "iron_republic", "techs": rep, "station": reg.call("station_at", "gunsmith")})
	ok("gate (neg): a rifle at a gunsmith's bench is refused (workshop)", why_w == "workshop", why_w)
	var why_t := KTownWork.can_make(rifle, {"region": "iron_republic", "techs": rep, "station": reg.call("station_at", "gun_works", "water", 3)})
	ok("gate (neg): a station too low a tier is refused", why_t == "tier", why_t)
	var lac: Dictionary = reg.call("recipe", "lacquersap")
	ok("gate: a regional product is made in any of its regions", KTownWork.can_make(lac, {"region": "eternal_state", "techs": reg.call("techs", "eternal_state") + (lac.get("culture_tech", []) as Array) + [str(lac.get("tech", ""))], "station": {"equipment": lac["equipment"], "tier": 9, "culture_tech": str((lac.get("culture_tech", []) as Array)[0]) if not (lac.get("culture_tech", []) as Array).is_empty() else ""}}) == "")
	ok("gate (neg): ... and refused outside them (region)", KTownWork.can_make(lac, {"region": "korona", "techs": [], "station": {}}) == "region")
	var flour: Dictionary = reg.call("recipe", "flour")
	ok("gate: a geared mill serves the quern's recipe", KTownWork.can_make(flour, {"techs": reg.call("techs", "xanadu"), "station": reg.call("station_at", "grain_mill", "water")}) == "")
	ok("gate (neg): a loom does not (equipment)", KTownWork.can_make(flour, {"techs": reg.call("techs", "xanadu"), "station": reg.call("station_at", "loom")}) == "equipment")
	# section 3.2's worked rates
	ok("rate: flour, hand quern by hand 2.5 kg/h", near(kg_h(reg, "flour", "quern", "hand"), 2.5), str(kg_h(reg, "flour", "quern", "hand")))
	ok("rate: flour, geared mill by wind 10.4, water 14.8, electric 22.1", near(kg_h(reg, "flour", "grain_mill", "wind"), 10.4) and near(kg_h(reg, "flour", "grain_mill", "water"), 14.8)
		and near(kg_h(reg, "flour", "grain_mill", "electric"), 22.1), "%.2f %.2f %.2f" % [kg_h(reg, "flour", "grain_mill", "wind"), kg_h(reg, "flour", "grain_mill", "water"), kg_h(reg, "flour", "grain_mill", "electric")])
	ok("rate: yarn, spindle 0.0833, wheel 0.25", near(kg_h(reg, "yarn", "spindle", "hand"), 0.0833) and near(kg_h(reg, "yarn", "spinning_wheel", "hand"), 0.25))
	ok("rate: a rifle at the gun works by water 0.161", near(kg_h(reg, "rifle", "gun_works", "water"), 0.161), str(kg_h(reg, "rifle", "gun_works", "water")))
	# skill, tool, light, mods
	var dark := {"space": {"indoor": true, "windows": 0, "light": false, "night": true}}
	ok("light: fine work unlit at .4, general at .7", near(kg_h(reg, "yarn", "spindle", "hand", dark) / kg_h(reg, "yarn", "spindle", "hand"), 0.4)
		and near(kg_h(reg, "flour", "quern", "hand", dark) / kg_h(reg, "flour", "quern", "hand"), 0.7))
	var nv := dark.duplicate()
	nv["worker"] = {"skill": {"tailoring": 50.0}, "mods": ["night_vision"]}
	ok("light (neg): night vision waives the dark", near(kg_h(reg, "yarn", "spindle", "hand", nv), kg_h(reg, "yarn", "spindle", "hand")))
	var master := {"worker": {"skill": {"cooking": 100.0}, "tool": "fine"}}
	ok("skill and tool: a master with fine tools works 1.4 x 1.1", near(kg_h(reg, "flour", "quern", "hand", master) / kg_h(reg, "flour", "quern", "hand"), 1.54))
	# neutral: nothing moves for a town not on the registry
	ok("neutral (neg): the NEUTRAL table leaves a registry recipe at 1", near(KTownWork.work_factor({"recipe": flour, "worker": {"skill": {"cooking": 10.0}}, "station": {"power": "water"}}), 1.0))
	# the crew and either-or inputs
	var crew := KTownWork.crew_factor(flour, [{"skill": {"cooking": 50.0}}, {"skill": {"cooking": 100.0}}], reg.call("station_at", "quern"), {}, reg.call("table"))
	ok("crew: the factors of the hands present summed", near(crew, 2.4), str(crew))
	var picked := KTownWork.pick_inputs({"wool|cotton": 1.4, "salt": 0.1}, {"wool": 2.0, "cotton": 9.0})
	ok("inputs: an either-or input takes the one most in stock", near(float(picked.get("cotton", 0.0)), 1.4) and not picked.has("wool") and near(float(picked["salt"]), 0.1))
	# the hold (TECH-TREE 6.3 item 6): leather waits 720 h in the vat, bread 3 h; a recipe with no hold books at once
	var leather: Dictionary = reg.call("recipe", "leather")
	var vat: Array = []
	var now_out := KTownWork.hold_start(vat, leather, 2.0, 100.0)
	ok("hold: a batch started waits (nothing booked now), one record on the place's list", now_out.is_empty() and vat.size() == 1)
	var hv := KTownWork.hold_held(vat, {"leather": 500.0})
	ok("hold: the waiting output fills the vessel (kg and m3)", near(hv.x, 2.0) and near(hv.y, 0.004), str(hv))
	var early := KTownWork.hold_due(vat, 100.0 + 719.0)
	ok("hold (neg): nothing is due an hour before hold_h is out, and the list keeps it", early.is_empty() and vat.size() == 1)
	var due := KTownWork.hold_due(vat, 100.0 + 720.0)
	ok("hold: at hold_h the output comes due and leaves the list", near(float(due.get("leather", 0.0)), 2.0) and vat.is_empty(), str(due))
	var mill: Array = []
	var fl_out := KTownWork.hold_start(mill, flour, 3.0, 5.0)
	ok("hold (neg): a recipe with no hold_h books its output at once and holds nothing", near(float(fl_out.get("flour", 0.0)), 3.0) and mill.is_empty())
	var oven: Array = []
	KTownWork.hold_start(oven, reg.call("recipe", "bread"), 1.0, 10.0)
	KTownWork.hold_start(oven, reg.call("recipe", "bread"), 1.0, 11.0)
	var d1 := KTownWork.hold_due(oven, 13.0)
	ok("hold: of two loaves' batches only the one due comes out (bread 3 h)", near(float(d1.get("bread", 0.0)), 1.4) and oven.size() == 1, str(d1))
	ok("registry: dates_grove is a field recipe (estimate)", str((reg.call("recipe", "dates_grove") as Dictionary).get("basis", "")) == "estimate"
		and "field" in ((reg.call("recipe", "dates_grove") as Dictionary).get("equipment", []) as Array))
	print("ktown_registry: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
