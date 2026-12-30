extends SceneTree
## Whoever has a figure out of a town's pool has it dressed as himself, and looks the same when he is seen again (krator/sim/town/kperson.gd,
## KratorSimCrowd.stand_for), in the places whose people are not asked by town_people_test.gd. Headless:
##   & <godot> --headless --path godot --script res://tests/town_bodies_test.gd '--' --town=girder|mavs_refuge|skywatch|longsong|black_ninth|bands
## The eye stands where the most people are, goes to a second place far from it and comes back, twice, while the town's clock runs:
##   - nobody drawn changes his figure for another while he is drawn;
##   - each figure drawn wears what its person's own record says;
##   - a person drawn again after he was gone looks as he did, in whichever figure (negative: the figures' own first clothes, by which he
##     looked before 2026-12-29, are others).
const KPerson := preload("res://krator/sim/town/kperson.gd")
var fails := 0
var town := "girder"
var ad: RefCounted = null
var sim: Node = null
var scene: Node = null
var crowd: Node = null


func ok(c: bool, m: String) -> void:
	print(("PASS  " if c else "FAIL  ") + m)
	fails += int(not c)


## a band of the Catch Bowl with nothing round it: a hundred and fifty people who walk through each other by a place in the desert
class Ground extends Node3D:
	func height_at(_x: float, _z: float) -> float:
		return 0.0


class Bands extends Node3D:
	var host: Node3D = null


class BandOf extends "res://krator/bands/band_people.gd":
	var t := 0.0
	func actors(_b: Dictionary, _s: Dictionary, _p: Dictionary) -> Array:
		var out: Array = []
		for i in 150:
			var a := float(i) * 1.7 + t * (0.2 + 0.05 * float(i % 5))
			out.append({"id": "0.halt.%d" % i, "pos": Vector2(cos(a), sin(a)) * (3.0 + float(i) * 0.9), "yaw": a, "moving": true})
		return out


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			town = a.substr(7)
	_run()


func _run() -> void:
	if town == "bands":
		scene = Bands.new()
		var g := Ground.new()
		scene.add_child(g)
		(scene as Bands).host = g
		root.add_child(scene)
		sim = BandOf.new()
		scene.add_child(sim)
		sim.call("setup", scene)
	else:
		ad = (load("res://tests/sim/adapters/%s.gd" % town) as GDScript).new()
		scene = (load(str(ad.call("scene_path"))) as PackedScene).instantiate()
		root.add_child(scene)
		for i in 10:
			await process_frame
		if not bool(ad.call("bind", scene)):
			ok(false, "%s has a sim" % town)
			_end()
			return
		sim = ad.get("ms") if town == "longsong" else ad.get("sim")
	crowd = sim.get("sim_crowd") if town == "skywatch" else sim.get("crowd")
	if crowd == null:
		ok(false, "%s has a crowd to draw its people with" % town)
		_end()
		return
	_made()
	if town == "black_ninth":        # (the host shows the storeys round its own eye, and it does not run here)
		for z: Node3D in (scene.get("zones") as Dictionary).values():
			z.visible = true

	# a time of day with people out, where the most of them are, and a place far from there
	var spots: Array = []
	for tries in 40:
		spots = _people_at()
		if spots.size() >= 25:
			break
		for k in 30:
			_clock(1.0)
	var here := _thick(spots, Vector3.INF)
	var there := _thick(spots, here)
	print("  %d people to be seen; the eye at %s and at %s, %.0f m apart" % [spots.size(), here.round(), there.round(), here.distance_to(there)])
	ok(spots.size() >= 10, "there are people to look at")

	var looks := {}                  # who -> what he wears, the first time he is seen
	var in_fig := {}                 # who -> the figures he has been seen in
	var shown_by := {}               # the figure's number -> who it was first
	var held := {}
	var changed := 0
	var wrong: Array = []
	var other: Array = []
	var again := 0
	var moved := 0
	var n := 0
	var gone := {}
	for leg in 5:
		var eye: Vector3 = here if leg % 2 == 0 else there
		for step in 110:
			if step % 6 == 0:
				_clock(0.2)
			_frame(eye + Vector3(sin(step * 0.3), 0, cos(step * 0.3)) * 3.0, step % 3 == 0)
			_made()
			var npcs: Array = crowd.get("npcs")
			var now := {}
			for s in npcs.size():
				var e: Dictionary = npcs[s]
				if not (e["actor"] as Node3D).visible or not (e["fig"] is KCharFigure):
					continue
				var who := str(e.get("who", ""))
				var spec: Dictionary = sim.call("_look_of", who) if who != "" else {}
				if spec.is_empty():
					continue             # (one of the named: his figure is his alone)
				n += 1
				now[s] = who
				if held.get(s) == who:
					continue             # (as he was the frame before)
				var wears := JSON.stringify((e["fig"] as KCharFigure).record, "", true)
				if wears != JSON.stringify(crowd.call("_record_of", spec, s, (e["fig"] as KCharFigure).kit), "", true):
					wrong.append(who)
				if looks.has(who):
					again += int(gone.has(who))
					if looks[who] != wears:
						other.append(who)
				looks[who] = wears
				if not in_fig.has(who):
					in_fig[who] = {}
				(in_fig[who] as Dictionary)[s] = true
			var at := {}
			for s: int in now:
				at[now[s]] = s
			for s: int in held:
				if at.has(held[s]):
					changed += int(at[held[s]] != s)
				else:
					gone[held[s]] = true
			held = now
	for who: String in in_fig:
		moved += int((in_fig[who] as Dictionary).size() > 1)
	var faces := {}
	for who: String in looks:
		faces[looks[who]] = true
	print("  %d looks at a figure, %d people in %d; %d of them came back, %d in another figure; %d different looks" % [n, looks.size(), (crowd.get("npcs") as Array).size(), again, moved, faces.size()])
	ok(n > 500 and looks.size() >= 10, "people are drawn (%d of them)" % looks.size())
	ok(changed == 0, "nobody changes his figure while he is drawn (%d)" % changed)
	ok(wrong.is_empty(), "each wears what his own record says (%d otherwise %s)" % [wrong.size(), wrong.slice(0, 4)])
	ok(again > 0 and other.is_empty(), "whoever comes back looks as he did (%d came back, %d as another %s)" % [again, other.size(), other.slice(0, 4)])
	ok(faces.size() > looks.size() * 9 / 10, "and like nobody else (%d looks for %d people)" % [faces.size(), looks.size()])
	var specs: Array = crowd.get("spawn_specs")
	var as_number := 0
	for who: String in in_fig:
		for s: int in in_fig[who]:
			var own := JSON.stringify(crowd.call("_record_of", specs[s], s, ((crowd.get("npcs") as Array)[s]["fig"] as KCharFigure).kit), "", true)
			as_number += int(own == looks[who])
	ok(as_number == 0, "  negative: in the clothes the figures were made with they would be others (%d the same)" % as_number)
	KPerson.forget()
	var same := 0
	for who: String in looks:
		var spec2: Dictionary = sim.call("_look_of", who)
		if spec2.is_empty():
			same += 1                    # (Girder keeps the records of those who have a figure only)
			continue
		var body := str(crowd.call("_body_of", spec2, 0))
		var kit: Dictionary = (crowd.call("_get_body_template", body) as Dictionary)["kit"]
		same += int(JSON.stringify(crowd.call("_record_of", spec2, 0, kit), "", true) == looks[who])
	ok(same == looks.size(), "asked again from nothing they are the same (%d of %d)" % [same, looks.size()])
	_end()


## all the figures there are to be, made
func _made() -> void:
	var specs: int = (crowd.get("spawn_specs") as Array).size()
	while (crowd.get("npcs") as Array).size() < specs:
		crowd.call("_spawn_next_batch", 8)


func _clock(m: float) -> void:
	match town:
		"bands":
			(sim as BandOf).t += m
		"longsong", "skywatch":          # (their adapters go a minute at a time)
			_owed += m
			if _owed >= 1.0:
				_owed -= 1.0
				ad.call("step", 1.0)
		_:
			ad.call("step", m)
var _owed := 0.0


func _frame(eye: Vector3, deal: bool) -> void:
	match town:
		"girder", "mavs_refuge":
			sim.call("_update_crowd_embodiment", 0.05, eye, deal)
		"skywatch":
			sim.call("_update_embodiment", eye, 0.12, false)
		"longsong":
			if deal:
				sim.call("_reassign_embodied", eye)
			sim.call("_push_crowd_poses", 0.05, eye)
		"black_ninth":
			sim.call("_update_embodiment", eye, 0.05, deal)
			(scene.get("folk") as Object).call("draw", 0.05, eye, Callable(scene, "_shown_at"))
		"bands":
			sim.call("step", 0.05, eye, {}, {}, {})


## where everybody is who can be seen
func _people_at() -> Array:
	match town:
		"bands":
			return (sim.call("actors", {}, {}, {}) as Array).map(func(a: Dictionary) -> Vector3: return Vector3((a["pos"] as Vector2).x, 0, (a["pos"] as Vector2).y))
		"longsong":
			return (sim.get("people") as Array).filter(func(p: Dictionary) -> bool: return str(p["mode"]) != "away").map(func(p: Dictionary) -> Vector3: return (scene.get("monastery") as Object).call("to_world", sim.call("draw_pos", p)))
		"black_ninth":
			return (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return bool((c["cp"] as Dictionary)["drawn"])).map(func(c: Dictionary) -> Vector3: return (c["cp"] as Dictionary)["pos3"])
		"skywatch":
			return (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return not bool(c["hidden"])).map(func(c: Dictionary) -> Vector3: return c["pos"])
	return (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return bool(c["outdoor"])).map(func(c: Dictionary) -> Vector3: return c["pos"])


## the spot with the most people about it, 200 m or more (or as far as it goes) from `off`
func _thick(spots: Array, off: Vector3) -> Vector3:
	var best := Vector3.ZERO
	var most := -1.0
	var far := 0.0
	if off != Vector3.INF:
		for p: Vector3 in spots:
			far = maxf(far, minf(200.0, p.distance_to(off) * 0.8))
	for k in range(0, spots.size(), maxi(1, spots.size() / 120)):
		var p: Vector3 = spots[k]
		if off != Vector3.INF and p.distance_to(off) < far:
			continue
		var n := float(spots.filter(func(q: Vector3) -> bool: return q.distance_to(p) < 30.0).size())
		if n > most:
			most = n
			best = p
	return best + Vector3(0, 1.6, 0) if spots.size() > 0 else best


func _end() -> void:
	print("town_bodies_test %s: %d failed" % [town, fails])
	quit(0 if fails == 0 else 1)
