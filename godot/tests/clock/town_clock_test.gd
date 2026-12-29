extends SceneTree
## A town lives through every minute of its day, and its people walk where they go. Girder, Mav's Refuge and Pinnacle Rock step their sims
## to where the sky is (step_frame), but until 2026-12-24 the sky's upkeep first put the town's clock there itself, whenever the sky had moved
## 0.0005 h: at 60 frames a second the town lost a sixth of its time at 1x and half of it at 5x, at 30 frames and 5x all of it, and
## everybody was put at his goal each time instead of walking there. Setting the hour must still take the town there at once. Looked at as the
## day's work ends, when most of them are on their way to where they meet the others
##   godot --headless --path godot --script res://tests/clock/town_clock_test.gd [-- --town=girder]

const TOWNS := {"girder": "res://girder.tscn", "mavs_refuge": "res://mavs_refuge.tscn", "pinnacle_rock": "res://pinnacle_rock.tscn"}
const MEET := {"girder": 12.2, "mavs_refuge": 18.0, "pinnacle_rock": 12.2}          # the hour from which they go to meet the others
const PACES := [[60, 1.0, 2.0], [30, 1.0, 2.0], [30, 2.0, 2.0], [60, 5.0, 4.0], [30, 5.0, 4.0]]      # [frames a second, clock rate, game minutes]
const PUT_M := 1.0            # nobody walks so far in one frame, at any of these paces
const STOREY_M := 4.5         # whoever is farther up or down than this has gone to another level
const OFF_WAY_M := 90.0       # so far it may be at the most from where somebody works to the nearest of the town's ways, or from there to where he goes
                              # (over open ground: the orchards and the oil lease of Mav's Refuge reach 82 m from the nearest of its ways)

var fails := 0
var scene: Node
var sim: Node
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
	scene.get("sky").hour = 17.0
	scene.call("_process", 1.0 / 60.0)
	scene.set("clock_rate", 5.0)
	_live(30, 64.0, false)                    # (the hour of work that begins as the clock is set is worked to its end)

	for p: Array in PACES:
		scene.set("clock_rate", float(p[1]))
		var r := _live(int(p[0]), float(p[2]), false)
		var at := "at %d frames a second and %dx" % [int(p[0]), int(p[1])]
		ok("%s: they live every minute of the day" % at, absf(float(r["lived"]) - 1.0) < 0.03, "%.1f%% of %.1f minutes walked" % [100.0 * float(r["lived"]), float(r["gone"])])
		ok("%s: they walk, and nobody is put anywhere" % at, int(r["put"]) == 0 and int(r["walk"]) > 30,
			"%d on their way all the time, %d put more than %.0f m on" % [int(r["walk"]), int(r["put"]), PUT_M])
	scene.set("clock_rate", 1.0)
	var neg := _live(60, 2.0, true)
	ok("NEG with its clock put where the sky is, every sixth frame, the town loses that time", float(neg["lived"]) < 0.9 and int(neg["put"]) > 0,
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

	# whoever goes to the others, at lunch or in the evening, goes by the town's ways: straight only from his door to the nearest of them, and from
	# there to his place. The nomads' traders have farthest: they stand at the market, hundreds of metres from their camps
	scene.get("sky").hour = float(MEET[town]) - 0.95
	scene.call("_process", 1.0 / 60.0)
	scene.set("clock_rate", 5.0)
	for look: Array in [["citizens", 64.0, 30], ["nomad_members", 1.0, 1]]:          # [who, minutes lived until the look, how many must be walking]
		_live(30, float(look[1]), false)
		var who := str(look[0]).replace("nomad_members", "nomads")
		if sim.get("walk") == null:
			# (Pinnacle Rock: its people walk straight until its graph is checked, krator/sim/RECONCILE.md, "Pinnacle's walk")
			var going := (sim.get(str(look[0])) as Array).filter(func(c: Dictionary) -> bool: return bool(c["moving"])).size()
			ok("the %s walk to the others" % who, going >= int(look[2]), "%d on their way" % going)
			print("NOT CHECKED  whether the %s go by the town's ways: this town's sim walks everybody straight" % who)
			continue
		var walk := 0
		var most := 0.0
		var far := 0.0
		for c: Dictionary in sim.get(str(look[0])):
			if bool(c["moving"]) and c.has("plan"):
				var pts: PackedVector3Array = c["plan"][0]
				walk += 1
				most = maxf(most, maxf(pts[0].distance_to(pts[1]), pts[-2].distance_to(pts[-1])))
				far = maxf(far, pts[0].distance_to(pts[-1]))
		ok("on their way to the others none of the %s walks far off in a straight line" % who, walk >= int(look[2]) and most < OFF_WAY_M,
			"%d on their way, up to %.0f m, and off the town's ways %.0f m at most" % [walk, far, most])

	# the hour set, by the slider or from outside, far on or a little, on or back: the town is there at once, nothing worked through
	for h: Array in [["by the slider", 14.0], ["by the slider, six minutes on", 14.1], ["from outside", 16.0], ["from outside, a minute on", 16.02], ["back in the day", 11.0]]:
		var brought := _brought()
		if str(h[0]).begins_with("by the slider"):
			(scene.get("host_ui") as Object).emit_signal("hour_changed", float(h[1]))
		else:
			scene.get("sky").hour = float(h[1])
		scene.call("_process", 1.0 / 60.0)
		var off := absf(float(sim.get("clock_min")) - _sky_min())
		ok("the hour set %s: the town's clock is there at once" % h[0], off < 0.01 and _brought() == brought and absf(float(scene.get("sky").hour) - float(h[1])) < 0.001,
			"%.4f minutes off, the porters brought %d loads meanwhile" % [off, _brought() - brought])
	scene.queue_free()
	await process_frame


## `mins` game minutes at `fps`: what part of them those who were on their way all the time have walked (they go at a fixed pace a sim minute), how
## many they were, and how many citizens were put more than PUT_M on in a frame. `put_there`: as the sky's upkeep used to do it
func _live(fps: int, mins: float, put_there: bool) -> Dictionary:
	var t0 := _sky_min()
	var lived := {}                    # which of them -> the minutes he has walked
	var cs: Array = sim.get("citizens")
	for i in range(cs.size()):
		if bool(cs[i]["moving"]):
			lived[i] = 0.0
	var put := 0
	var n := 0
	while _sky_min() - t0 < mins:
		_remember()
		var at := {}
		for i: int in lived:
			at[i] = cs[i]["pos"]
		n += 1
		if put_there and n % 6 == 0:
			sim.set("clock_min", _sky_min() + 1440.0 * float(scene.get("clock_rate")) / fps / float(scene.get("sky").day_seconds))
			sim.call("_update_citizen_poses_for_hour", float(scene.get("sky").hour), 0.0)
		scene.call("_process", 1.0 / fps)
		for i: int in at:
			if bool(cs[i]["moving"]):
				lived[i] += (cs[i]["pos"] as Vector3).distance_to(at[i]) / float(sim.get("PORTER_M_SIM_MIN" if bool(cs[i].get("hauling", false)) else "WALK_M_SIM_MIN"))
			else:
				lived.erase(i)
		put += _moved(PUT_M)
	var all := lived.values()
	all.sort()
	return {"lived": float(all[all.size() / 2]) / (_sky_min() - t0) if not all.is_empty() else 0.0, "gone": _sky_min() - t0, "put": put, "walk": all.size()}


# how many loads the porters have brought where they go
func _brought() -> int:
	return int((sim.get("metrics") as Dictionary)["porter_deliveries"])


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
