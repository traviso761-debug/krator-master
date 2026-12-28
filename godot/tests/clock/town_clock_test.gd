extends SceneTree
## A town lives through every minute of its day, and its people walk where they go. Girder, Mav's Refuge and Pinnacle Rock step their sims
## to where the sky is (step_frame), but until 2026-12-24 the sky's upkeep first put the town's clock there itself, whenever the sky had moved
## 0.0005 h: at 60 frames a second the town lost a sixth of its time at 1x and half of it at 5x, at 30 frames and 5x all of it, and
## everybody was put at his goal each time instead of walking there. Setting the hour must still take the town there at once.
##   godot --headless --path godot --script res://tests/clock/town_clock_test.gd [-- --town=girder]

const TOWNS := {"girder": "res://girder.tscn", "mavs_refuge": "res://mavs_refuge.tscn", "pinnacle_rock": "res://pinnacle_rock.tscn"}
const PACES := [[60, 1.0, 2.0], [30, 1.0, 2.0], [30, 2.0, 2.0], [60, 5.0, 4.0], [30, 5.0, 4.0]]      # [frames a second, clock rate, game minutes]
const PUT_M := 1.0            # nobody walks so far in one frame, at any of these paces
const STOREY_M := 4.5         # the sims put whoever goes to another level straight there

var fails := 0
var scene: Node
var sim: Node
var porters: Array
var was: Array = []           # where the citizens were in the frame before


func ok(label: String, cond: bool, detail: String) -> void:
	print("  %s  %s  (%s)" % ["ok  " if cond else "FAIL", label, detail])
	if not cond:
		fails += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var one := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			one = a.trim_prefix("--town=")
	for town: String in TOWNS:
		if one == "" or one == town:
			print("== ", town)
			await _town(town)
	print("%d fails" % fails)
	quit(1 if fails > 0 else 0)


func _sky_min() -> float:
	return float(scene.get("sky").day) * 1440.0 + float(scene.get("sky").hour) * 60.0


func _town(town: String) -> void:
	scene = (load(TOWNS[town]) as PackedScene).instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	await process_frame
	sim = scene.get("sim_layer")
	porters = sim.get("town_porters") if sim.get("town_porters") is Array else sim.get("canopy_porters")
	scene.get("sky").hour = 10.0
	scene.call("_process", 1.0 / 60.0)

	for p: Array in PACES:
		scene.set("clock_rate", float(p[1]))
		var r := _live(int(p[0]), float(p[2]), false)
		var at := "at %d frames a second and %dx" % [int(p[0]), int(p[1])]
		ok("%s: the porters live every minute of the day" % at, absf(float(r["lived"]) - 1.0) < 0.01, "%.1f%% of %.1f minutes" % [100.0 * float(r["lived"]), float(r["gone"])])
		ok("%s: the citizens walk, and nobody is put anywhere" % at, int(r["put"]) == 0 and int(r["walk"]) > sim.get("citizens").size() / 4,
			"%d of %d walking in a frame, %d put more than %.0f m on" % [int(r["walk"]), sim.get("citizens").size(), int(r["put"]), PUT_M])
	scene.set("clock_rate", 1.0)
	var neg := _live(60, 2.0, true)
	ok("NEG with its clock put where the sky is, every sixth frame, the town loses that time", absf(float(neg["lived"]) - 5.0 / 6.0) < 0.02 and int(neg["put"]) > 0,
		"%.1f%% lived, %d put somewhere" % [100.0 * float(neg["lived"]), int(neg["put"])])

	# neither the weather nor the lamps are the hour: nobody is moved by them
	_live(60, 1.0, false)
	for what: String in ["the weather", "the lamps"]:
		_remember()
		if what == "the weather":
			scene.call("set_weather_mode", "rain")
		else:
			scene.set("lighting_mode", "off")
			scene.call("_sync_sky_and_eclipse")
		ok("%s changed: everybody stays where he is" % what, _moved(0.001) == 0, "%d citizens put elsewhere" % _moved(0.001))

	# at lunch whoever has far to go to where he meets the others is there at once, for the way there is a straight line; the rest walk.
	# The nomads' traders have farthest: they stand at the market, hundreds of metres from their camps, and set out at 12.2 h
	scene.get("sky").hour = 12.1
	scene.call("_process", 1.0 / 60.0)
	for look: Array in [["citizens", 5.0, 1], ["nomad_members", 2.0, 0]]:          # [who, minutes lived until the look, how many must be walking]
		_live(30, float(look[1]), false)
		var there := 0
		var walk := 0
		var most := 0.0
		for c: Dictionary in sim.get(str(look[0])):
			if str(c["act"]) == "SOCIALIZE":
				there += 1
				walk += int(bool(c["moving"]))
				most = maxf(most, (c["pos"] as Vector3).distance_to(c["social_pos"]))
		ok("at lunch none of the %s walks far off in a straight line" % str(look[0]).replace("nomad_members", "nomads"), there > 0 and walk >= int(look[2]) and most < 25.0,
			"%d of %d on their way, at most %.0f m still to go" % [walk, there, most])

	# the hour set, by the slider or from outside, far on or a little, on or back: the town is there at once, nothing worked through
	for h: Array in [["by the slider", 14.0], ["by the slider, six minutes on", 14.1], ["from outside", 16.0], ["from outside, a minute on", 16.02], ["back in the day", 11.0]]:
		var s := _ways()
		if str(h[0]).begins_with("by the slider"):
			(scene.get("host_ui") as Object).emit_signal("hour_changed", float(h[1]))
		else:
			scene.get("sky").hour = float(h[1])
		scene.call("_process", 1.0 / 60.0)
		var off := absf(float(sim.get("clock_min")) - _sky_min())
		var went := 0.0
		for i in range(porters.size()):
			went = maxf(went, absf(_ways()[i] - s[i]))
		ok("the hour set %s: the town's clock is there at once" % h[0], off < 0.01 and went < 0.05 and absf(float(scene.get("sky").hour) - float(h[1])) < 0.001,
			"%.4f minutes off, the porters %.2f m farther" % [off, went])
	scene.queue_free()
	await process_frame


## `mins` game minutes at `fps`: what part of them the porters lived through (they go at a fixed pace a sim minute), how many citizens
## walked in the last frame, and how many were put more than PUT_M on in one. `put_there`: as the sky's upkeep used to do it
func _live(fps: int, mins: float, put_there: bool) -> Dictionary:
	var t0 := _sky_min()
	var lived := PackedFloat64Array()
	lived.resize(porters.size())
	var put := 0
	var n := 0
	while _sky_min() - t0 < mins:
		var s := _ways()
		var laden := porters.map(func(pt: Dictionary) -> bool: return float(pt.get("carry_kg", 0.0)) > 0.1)
		_remember()
		n += 1
		if put_there and n % 6 == 0:
			sim.set("clock_min", _sky_min() + 1440.0 * float(scene.get("clock_rate")) / fps / float(scene.get("sky").day_seconds))
			sim.call("_update_citizen_poses_for_hour", float(scene.get("sky").hour), 0.0)
		scene.call("_process", 1.0 / fps)
		for i in range(porters.size()):
			lived[i] += absf(_ways()[i] - s[i]) / (float(sim.get("PORTER_M_SIM_MIN")) if laden[i] else float(sim.get("WALK_M_SIM_MIN")))
		put += _moved(PUT_M)
	var all := Array(lived)
	all.sort()
	return {"lived": float(all[all.size() / 2]) / (_sky_min() - t0), "gone": _sky_min() - t0, "put": put,
		"walk": sim.get("citizens").filter(func(c: Dictionary) -> bool: return bool(c["moving"])).size()}


func _ways() -> Array:
	return porters.map(func(pt: Dictionary) -> float: return float(pt["s"]))


func _remember() -> void:
	was = sim.get("citizens").map(func(c: Dictionary) -> Vector3: return c["pos"] if bool(c["outdoor"]) else Vector3.INF)


## how many citizens are more than `m` from where they were (left out: who was indoors, and who has gone to another level)
func _moved(m: float) -> int:
	var k := 0
	var cs: Array = sim.get("citizens")
	for i in range(cs.size()):
		var d: Vector3 = (cs[i]["pos"] as Vector3) - (was[i] as Vector3)
		if (was[i] as Vector3).is_finite() and d.length() > m and absf(d.y) < STOREY_M:
			k += 1
	return k
