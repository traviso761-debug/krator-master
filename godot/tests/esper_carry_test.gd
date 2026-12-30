extends SceneTree
## Esper's carried goods on the figure, headless: a citizen's bag (es_sim_layer.gd: filled on FETCH, BUY, DOLE and the farm
## baskets, emptied on DELIVER and STOW) is drawn in her hand by the crowd's opt-in carry_props (krator/sim_crowd.gd
## _sync_carry): a sack, a basket or a waterskin while the bag holds something, the hand empty again when it is emptied.
##   & <godot> --headless --path godot --script res://tests/esper_carry_test.gd
## The sim runs a minute at a time through the working day; after each minute the pool is put round a carrier and every
## drawn citizen's hand is read against her bag. Then one figure's bag is set by hand (a sack, a basket, empty), and the
## crowd with carry_props off is shown to leave the hand alone (Skywatch's, Oidong's and the other towns' crowds).

const KratorSimLayer := preload("res://esper/es_sim_layer.gd")
const RUN_MIN := 720

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://esper.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 10:
		return false
	var sim: Node3D = scene.get("sim")
	var crowd: Node3D = scene.get("crowd")
	if sim == null or crowd == null:
		print("FAIL  Esper's sim or crowd did not load (character pieces in godot/data/characters/pieces?)")
		quit(1)
		return true
	scene.set_process(false)
	scene.set_physics_process(false)
	crowd.call("flush_spawns")
	ok("the crowd's carry hook is off unless a town opts in", bool(KratorSimCrowd.new().get("carry_props")) == false)
	ok("Esper opts in", bool(crowd.get("carry_props")))
	_run(sim, crowd)
	_by_hand(sim, crowd)
	print("\n%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## the hand a prop is held in (its props.json record, the left by default) and what that hand holds
func _held(fig: Variant, pid: String) -> Variant:
	var rec: Dictionary = (fig.get("props") as Dictionary).get(pid, {})
	var hand := "R" if str(rec.get("hand", "L")) == "R" else "L"
	return (fig.get("held") as Dictionary).get(hand)


## a load's prop in either hand (an empty bag must leave none; the figure's own hold, if any, may stay)
func _holds_load(fig: Variant) -> bool:
	var loads: Array = KratorSimLayer.CARRY_PROP.values() + [KratorSimLayer.CARRY_PROP_DEFAULT]
	var h: Dictionary = fig.get("held")
	return loads.has(h.get("R")) or loads.has(h.get("L"))


func _viewer_at_carrier(sim: Node3D) -> Vector3:
	for c_v: Variant in (sim.get("citizens") as Array):
		var c: Dictionary = c_v
		if (c.get("bag", {}) as Dictionary).is_empty() or c.has("hero") or bool(c.get("in_party", false)):
			continue
		var cp: Dictionary = sim.call("citizen_pos", c)
		if bool(cp["outdoor"]):
			var p: Vector2 = cp["pos"]
			return Vector3(p.x, 763.0, p.y)
	return Vector3(0.0, 763.0, 0.0)


func _run(sim: Node3D, crowd: Node3D) -> void:
	var npcs: Array = crowd.get("npcs")
	var checked := 0
	var wrong := 0
	var wrong_lines: Array = []
	var seen := {}                    # prop id -> times drawn in a hand
	var cleared := 0                  # a figure whose load went and whose hand emptied with it
	var last := {}                    # slot -> the carry it showed last minute
	var viewer := _viewer_at_carrier(sim)
	for k in range(RUN_MIN):
		sim.call("step_minutes", 1.0)
		if k % 10 == 0:
			viewer = _viewer_at_carrier(sim)
		sim.call("_update_embodiment", viewer, 0.016, k % 10 == 0)
		var slots: Dictionary = sim.get("_slot_to_cit")
		for i: int in slots.keys():
			var c: Dictionary = sim.call("_cit", str(slots[i]))
			if c.is_empty() or i >= npcs.size():
				continue
			var e: Dictionary = npcs[i]
			var fig: Variant = e.get("fig")
			if fig == null or bool(e.get("fight", false)) or not (fig.get("held") is Dictionary) or str(e.get("who", "")) != str(slots[i]):      # (given to him, not dressed as him yet: not drawn)
				continue
			var want: String = KratorSimLayer.carry_prop(c.get("bag", {}))
			checked += 1
			var good: bool
			if want == "":
				good = not _holds_load(fig)
			else:
				good = str(_held(fig, want)) == want
				seen[want] = int(seen.get(want, 0)) + 1
			if not good:
				wrong += 1
				if wrong_lines.size() < 5:
					wrong_lines.append("%s bag %s holds %s" % [c["id"], JSON.stringify(c.get("bag", {})), JSON.stringify(fig.get("held"))])
			if str(last.get(i, "")) != "" and want == "" and str(e.get("carry_shown", "x")) == "" and not _holds_load(fig):
				cleared += 1
			last[i] = want
	ok("every drawn citizen's hand follows her bag over %d minutes (%d looks, %d wrong)" % [RUN_MIN, checked, wrong], wrong == 0 and checked > 200,
		"; ".join(wrong_lines))
	ok("a carrier was drawn with her load (%s)" % JSON.stringify(seen), not seen.is_empty())
	ok("a sack drawn on a carrier (%d looks)" % int(seen.get(KratorSimLayer.CARRY_PROP_DEFAULT, 0)), int(seen.get(KratorSimLayer.CARRY_PROP_DEFAULT, 0)) > 0)
	ok("a load put down empties the hand (%d times)" % cleared, cleared > 0)


## one figure, its bag set by hand: a sack, a basket, a waterskin, empty; then the crowd with carry_props off
func _by_hand(sim: Node3D, crowd: Node3D) -> void:
	var npcs: Array = crowd.get("npcs")
	var slots: Dictionary = sim.get("_slot_to_cit")
	var slot := -1
	var c: Dictionary = {}
	for i: int in slots.keys():
		var cc: Dictionary = sim.call("_cit", str(slots[i]))
		if not cc.is_empty() and i < npcs.size() and not bool((npcs[i] as Dictionary).get("fight", false)) and not cc.has("seat"):
			slot = i
			c = cc
			break
	ok("a town figure to load by hand", slot >= 0)
	if slot < 0:
		return
	var e: Dictionary = npcs[slot]
	var fig: Variant = e["fig"]
	var cp: Dictionary = sim.call("citizen_pos", c)
	var viewer := Vector3((cp["pos"] as Vector2).x, 763.0, (cp["pos"] as Vector2).y)
	var keep_bag: Dictionary = (c["bag"] as Dictionary).duplicate()
	for case_v: Variant in [[{"grain": 22.0}, "car_corded_burlap_bale_sack"], [{"dates": 6.0, "salt": 1.0}, "basket"],
			[{"water": 9.0}, "qirba_waterskin"], [{"fodder": 14.0}, "ds_dung_fuel_basket"], [{}, ""]]:
		var bag: Dictionary = case_v[0]
		var want: String = case_v[1]
		c["bag"] = bag.duplicate()
		sim.call("_update_embodiment", viewer, 0.016, false)
		if str((sim.get("_slot_to_cit") as Dictionary).get(slot, "")) != str(c["id"]):
			ok("the figure kept its citizen", false)
			return
		if want == "":
			ok("an empty bag: empty hands (%s)" % JSON.stringify(fig.get("held")), not _holds_load(fig))
		else:
			ok("bag %s: the %s in hand" % [JSON.stringify(bag), want], str(_held(fig, want)) == want, JSON.stringify(fig.get("held")))
	# off: the hook is the town's to switch on; with it off a full bag changes nothing in the hand
	crowd.set("carry_props", false)
	c["bag"] = {"grain": 22.0}
	sim.call("_update_embodiment", viewer, 0.016, false)
	ok("with carry_props off the hand is left alone (%s)" % JSON.stringify(fig.get("held")), not _holds_load(fig))
	crowd.set("carry_props", true)
	c["bag"] = keep_bag
	sim.call("_update_embodiment", viewer, 0.016, false)
