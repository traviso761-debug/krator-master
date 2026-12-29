extends SceneTree
## ONE HOUSE AFTER THE OTHER, IN ONE SITTING. The home screen opens the Sanctum and the Black Ninth in the same process, and the second runs on the first
## one's machinery: what a house has set for itself (its outlines, its coarser figures, its lamps, its people's coats) must be gone when it is left, and
## what is kept between scenes to save time must be the next one's own. Each house is opened twice, turn about, and must be the same house both times:
## as many triangles, pieces, bodies, lamps, things to use, outlines and words.
##   godot --headless --audio-driver Dummy --path godot --script res://tests/two_houses_test.gd [-- --zones=gate,petitions,temple,s3]
## (without --zones a few of each; `--zones=` with nothing after it: the whole of both)
const SCENES := {"the Sanctum": "res://sanctum.tscn", "the Black Ninth": "res://black_ninth.tscn"}
const TURNS := ["the Sanctum", "the Black Ninth", "the Sanctum", "the Black Ninth"]
const SOME := "gate,petitions,house,temple,s3,s9"
const Kit := preload("res://sanctum/sn_kit.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")

var passed := 0
var failed := 0
var first := {}          # house -> what it was the first time


func ok(what: String, cond: bool, why := "") -> void:
	if cond:
		passed += 1
		print("  ok   ", what)
	else:
		failed += 1
		print("  FAIL ", what, "  ", why)


## what a house has set that belongs to nobody
func _left() -> Dictionary:
	return {"coarser figures from": Kit.coarse_from, "lamps kept clear by": Light.clear_of, "the strongest lamp bounces": Light.strongest, "outlines out of": Things.data, "leaves begin with": Things.foliage,
		"figures' finer textures": KCharFigure.mips, "figures' coats": KCharFigure.coat, "time runs at": Engine.time_scale, "steps a second": Engine.physics_ticks_per_second,
		"paused": paused, "buses": AudioServer.bus_count, "bodies in the void": root.get_child_count()}


func _count(host: Node) -> Dictionary:
	var d := {}
	var zs: Dictionary = host.get("zones")
	for id: String in zs:
		var z: Node3D = zs[id]
		var tris := 0
		var parts := 0
		var bodies := 0
		var lamps := 0
		for n: Node in z.find_children("*", "", true, false):
			if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
				parts += 1
				tris += _tris((n as MeshInstance3D).mesh)
			elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null and (n as MultiMeshInstance3D).multimesh.mesh != null:
				var mm := (n as MultiMeshInstance3D).multimesh
				parts += mm.instance_count
				tris += _tris(mm.mesh) * mm.instance_count
			elif n is CollisionShape3D:
				bodies += 1
			elif n is Light3D:
				lamps += 1
		var shapes := 0
		var drawn := 0
		var cuts: Dictionary = z.get("cuts")
		for c: String in cuts:
			var v: PackedVector3Array = (cuts[c] as RefCounted).get("v")
			var ps: Array = (cuts[c] as RefCounted).get("parts")
			shapes += 1 if v.size() + ps.size() > 0 else 0
			drawn += v.size()
		d[id] = {"triangles": tris, "pieces": parts, "bodies": bodies, "lamps": lamps, "things to use": (z.get("uses") as Array).size(), "outlines": shapes, "corners in them": drawn}
	return d


func _tris(m: Mesh) -> int:
	var n := 0
	for i: int in m.get_surface_count():
		var am := m as ArrayMesh
		if am == null:
			continue
		n += (am.surface_get_array_index_len(i) if am.surface_get_array_index_len(i) > 0 else am.surface_get_array_len(i)) / 3
	return n


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var zones := SOME
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--zones="):
			zones = q.get_slice("=", 1)
	for i: int in 4:
		await process_frame
	var bare := _left()
	print("before either: ", bare)
	for who: String in TURNS:
		var again := first.has(who)
		var t0 := Time.get_ticks_msec()
		var host: Node3D = (load(SCENES[who]) as PackedScene).instantiate()
		(host.get("_opt") as Dictionary)["gi"] = false
		(host.get("_opt") as Dictionary)["zones"] = zones
		host.set("enable_crowd", false)
		root.add_child(host)
		for i: int in 12:
			await process_frame
		var is_now := _count(host)
		print("%s, %s: %d zones in %d ms, %d MB" % [who, "again" if again else "for the first time", is_now.size(), Time.get_ticks_msec() - t0, int(OS.get_static_memory_usage() / 1048576.0)])
		ok("%s stands (%s)" % [who, "again" if again else "first"], not is_now.is_empty())
		if not again:
			first[who] = is_now
			var bare_rooms := []
			var uses := 0
			var lines := 0
			for id: String in is_now:
				uses += int(is_now[id]["things to use"])
				lines += int(is_now[id]["outlines"])
				if int(is_now[id]["things to use"]) > 4 and int(is_now[id]["outlines"]) == 0:
					bare_rooms.append(id)
			ok("%s: what can be used has its own outlines (%d for %d things; a door, a view and a hook have none)" % [who, lines, uses], bare_rooms.is_empty() and lines * 5 > uses * 2, str(bare_rooms))
		else:
			var other := []
			for id: String in is_now:
				for k: String in is_now[id]:
					if is_now[id][k] != first[who][id][k]:
						other.append("%s, %s: %s, and was %s" % [id, k, is_now[id][k], first[who][id][k]])
			ok("%s is the same house the second time" % who, other.is_empty(), "\n         ".join(other))
		root.remove_child(host)
		host.queue_free()
		for i: int in 12:
			await process_frame
		var now := _left()
		var kept := []
		for k: String in bare:
			if now[k] != bare[k]:
				kept.append("%s: %s, and was %s" % [k, now[k], bare[k]])
		ok("%s leaves nothing set behind it" % who, kept.is_empty(), str(kept))
	# (and the test itself: a house that finds the other one's outlines lying there is not the same house)
	Things.data = Things.OURS
	Things._all = {"temple": {}, "s3": {}, "s9": {}, "gate": {}, "petitions": {}, "house": {}}
	var wrong: Node3D = (load(SCENES["the Sanctum"]) as PackedScene).instantiate()
	(wrong.get("_opt") as Dictionary)["gi"] = false
	(wrong.get("_opt") as Dictionary)["zones"] = "gate"
	wrong.set("enable_crowd", false)
	root.add_child(wrong)
	for i: int in 12:
		await process_frame
	var bad := _count(wrong)
	ok("the test sees a house whose outlines are another's", int(bad["gate"]["outlines"]) == 0 and int((first["the Sanctum"] as Dictionary).get("gate", {"outlines": 1})["outlines"]) > 0, str(bad["gate"]))
	root.remove_child(wrong)
	wrong.queue_free()
	for i: int in 4:
		await process_frame
	Things._all = {}
	print("two_houses: %d passed, %d failed" % [passed, failed])
	print("KTEST-END code=%d" % (1 if failed > 0 else 0))      # (the run's last word, for tools/harness.py and black_ninth/tools/check.py: the engine itself may stumble while it shuts down)
	quit(1 if failed > 0 else 0)
