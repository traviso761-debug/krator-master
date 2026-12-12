extends SceneTree
## The solids standing on the floors of Longsong's converted rooms (2026-12-11), read off the drawn case: the columns, a
## stair's balustrade, a basin's kerb, anything the case's colliders hold between the walls that the interiors' bake does
## not list as furniture. settlements/longsong/tools/export-godot-sim.js lays the converted rooms' new bunks, cots, bins
## and sacks clear of these (its CONVERT), so none stands in a column.
## Each room (the exporter's conversions, in monastery-sim.json) is crossed by level rays at 0.3 m and 1.0 m over its
## floor, every 0.25 m, along x and along z; a ray's hits pair into the spans it runs inside a solid (in at a face turned
## against it, out at one turned with it), and each span is written as a strip [x0, z0, x1, z1] in the page frame.
## Run after the case or the conversions change, then export again:
##   & <godot> --headless --path godot --script res://tools/longsong_room_solids.gd
const OUT := "res://../settlements/longsong/tools/room-solids.json"
const SIM_JSON := "res://data/oidong-valley/longsong/monastery-sim.json"
const STEP := 0.25
var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	scene = (load("res://oidong.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	var m: RefCounted = scene.get("monastery")
	if m == null:
		push_error("longsong_room_solids: no monastery in the scene (is the case in this checkout?)")
		quit(1)
		return true
	var imeta: Dictionary = m.get("imeta")
	var boxes := {}
	for r_v: Variant in (imeta.get("rooms", []) as Array):
		var r: Dictionary = r_v
		if r.get("box") is Array and (r["box"] as Array).size() == 6:
			boxes[str(r["id"])] = r["box"]
	var sim: Variant = KData.read_json(SIM_JSON)
	var rooms: Array = []
	for c_v: Variant in ((sim as Dictionary).get("conversions", []) as Array):
		rooms.append(str((c_v as Dictionary)["room"]))
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--room="):
			rooms.append(a.substr(7))
	# (the converted rooms' own new pieces are not the case's: their bodies are left out of the rays)
	var skip: Array[RID] = []
	var conv := scene.find_child("ConvertedRooms", true, false)
	if conv != null:
		for sb in conv.find_children("*", "CollisionObject3D", true, false):
			skip.append((sb as CollisionObject3D).get_rid())
	var space := (scene as Node3D).get_world_3d().direct_space_state
	var out := {}
	var n_spans := 0
	for rid: String in rooms:
		if not boxes.has(rid) or out.has(rid):
			continue
		var b: Array = boxes[rid]
		var spans: Array = []
		for h: float in [0.3, 1.0]:
			var y := float(b[1]) + h
			var z := float(b[2]) + STEP * 0.5
			while z < float(b[5]):
				for s: Array in _spans(m, space, skip, Vector3(float(b[0]) + 0.05, y, z), Vector3(float(b[3]) - 0.05, y, z)):
					spans.append([snappedf(s[0].x, 0.01), snappedf(z - STEP * 0.5, 0.01), snappedf(s[1].x, 0.01), snappedf(z + STEP * 0.5, 0.01)])
				z += STEP
			var x := float(b[0]) + STEP * 0.5
			while x < float(b[3]):
				for s: Array in _spans(m, space, skip, Vector3(x, y, float(b[2]) + 0.05), Vector3(x, y, float(b[5]) - 0.05)):
					spans.append([snappedf(x - STEP * 0.5, 0.01), snappedf(s[0].z, 0.01), snappedf(x + STEP * 0.5, 0.01), snappedf(s[1].z, 0.01)])
				x += STEP
		out[rid] = spans
		n_spans += spans.size()
	var doc := {"format": "krator-longsong-room-solids", "version": 1,
		"from": "godot/tools/longsong_room_solids.gd (the drawn case's colliders, level rays over each converted room's floor)",
		"frame": "the page's (metres)", "rooms": out}
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string(JSON.stringify(doc) + "\n")
	f.close()
	print("longsong_room_solids: %d rooms, %d spans -> %s" % [out.size(), n_spans, ProjectSettings.globalize_path(OUT)])
	quit(0)
	return true


## the spans of the level ray a -> b (page frame) that run inside a solid: [[in, out], ...] in the page frame
func _spans(m: RefCounted, space: PhysicsDirectSpaceState3D, skip: Array[RID], a: Vector3, b: Vector3) -> Array:
	var wa: Vector3 = m.call("to_world", a)
	var wb: Vector3 = m.call("to_world", b)
	var dir := (wb - wa).normalized()
	var from := wa
	var inside_at: Variant = null
	var spans: Array = []
	for _k in range(64):
		var q := PhysicsRayQueryParameters3D.create(from, wb)
		q.exclude = skip
		q.hit_back_faces = true
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			break
		var p: Vector3 = hit["position"]
		var nrm: Vector3 = hit["normal"]
		if nrm.dot(dir) < 0.0:
			if inside_at == null:
				inside_at = p
		elif inside_at != null:
			spans.append([m.call("to_page", inside_at), m.call("to_page", p)])
			inside_at = null
		else:
			# (out of a solid the ray began in: the span from its start)
			spans.append([a, m.call("to_page", p)])
		from = p + dir * 0.02
	if inside_at != null:
		spans.append([m.call("to_page", inside_at), b])
	return spans
