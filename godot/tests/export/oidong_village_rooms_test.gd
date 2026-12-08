# The open world's village houses' rooms (krator/hamlet_rooms.gd, core/hamlet/rooms), headless, in the oidong-highrift
# case: the streamed villages (krator/stream_villages.gd, the villages outside the places' 1:1 boxes) and the places'
# villages (their rooms are to come in the place's export, from 88t through tools/godot_case.py: owed, not checked here).
# Each check with a negative:
#   furnished     every streamed house with a room has its room drawn: liner, furniture, a lamp, its door leaf open
#   THE FLOOR     no drawn ground comes up through a room's floor (half-metre grid); seated on its lowest ground, some would
#   THE WALK      on the physics a walker meets: every baked route's point stands on the room's floor and runs clear at knee
#                 height; the room is entered from outside its door; a ray through a side wall is stopped (the negative)
#   godot --headless --path godot --script res://tests/export/oidong_village_rooms_test.gd     exits 0 when every check passes
extends SceneTree

const CASE := "res://data/world-oidong-highrift/"
var fails := 0
var S: KratorWorldStream
var chunks: Array = []
var frame := 0


func ok(c: bool, m: String) -> void:
	print(("ok   " if c else "FAIL ") + m)
	if not c:
		fails += 1


func _initialize() -> void:
	if not FileAccess.file_exists(CASE + "index.json"):
		print("FAIL no case: run python3 tools/harness.py lock -- python3 openworld/oidong-highrift/tools/godot_case.py")
		quit(1)
		return
	S = KratorWorldStream.open(CASE + "index.json")
	S.collide = true
	S.cells = false
	root.add_child(S)
	var sv = S.stream_villages
	ok(sv != null and not (sv.by_chunk as Dictionary).is_empty(), "the case streams villages (%d chunks hold some)" % ((sv.by_chunk as Dictionary).size() if sv != null else 0))
	if sv == null:
		quit(1)
		return
	(load("res://krator/stream_villages.gd")).ensure_kit_ready("xanadu")
	# the six chunks holding the most streamed villages (ties by id)
	var bc: Dictionary = sv.by_chunk
	var ids: Array = bc.keys()
	ids.sort()
	ids.sort_custom(func(a, b): return _n(bc[a]) > _n(bc[b]))
	for id: String in ids.slice(0, 6):
		var w: Node3D = S._build_chunk(id)
		S._attach("chunk", id, w)
		chunks.append(w)


func _process(_d: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	_check()
	print("oidong_village_rooms_test: %d failed" % fails)
	quit(1 if fails > 0 else 0)
	return true


func _check() -> void:
	var lots: Array = []
	var rooms_n := 0
	var pieces := 0
	var opened := 0
	var origin_of := {}
	for w: Node3D in chunks:
		var vn := w.get_node_or_null("Villages")
		if vn == null:
			continue
		var st: Dictionary = vn.get_meta("village_stats", {})
		rooms_n += int(st.get("rooms", 0))
		pieces += int(st.get("room_pieces", 0))
		opened += int(st.get("doors_open", 0))
		for L: Dictionary in (vn.get_meta("room_lots", []) as Array):
			lots.append(L)
			origin_of[str(L["id"])] = w
	ok(lots.size() >= 10 and rooms_n == lots.size() and pieces >= lots.size() * 3 and opened >= lots.size() / 2,
		"furnished: %d streamed houses with a room in %d chunks: %d rooms drawn, %d pieces, %d door leaves open" % [lots.size(), chunks.size(), rooms_n, pieces, opened])
	# THE FLOOR on the drawn ground (the chunk's triangles)
	var buried := 0
	var old := 0
	for L: Dictionary in lots:
		var R := KratorHamletRooms.room_of(str(L["key"]))
		var b: Array = R["box"]
		var xf := KratorHamletRooms.xf_of(L)
		var top := -INF
		for j in range(int(ceil((float(b[3]) - float(b[1])) / 0.5)) + 1):
			for i in range(int(ceil((float(b[2]) - float(b[0])) / 0.5)) + 1):
				var p := xf * Vector3(minf(float(b[0]) + 0.5 * i, float(b[2])), 0.0, minf(float(b[1]) + 0.5 * j, float(b[3])))
				top = maxf(top, _h(origin_of[str(L["id"])], p.x, p.z))
		if top > float(L["y"]) + float(R["floor"]) + 0.005:
			buried += 1
		if top > float(L.get("foot", L["y"])) - 0.05 + float(R["floor"]) + 0.05:
			old += 1
	ok(buried == 0 and old >= 3, "THE FLOOR: no ground through a streamed room's floor (%d rooms; %d buried; on their lowest ground %d would be)" % [lots.size(), buried, old])
	# THE WALK, by rays on the physics, in the stream's frame (region minus its origin)
	var space := S.get_world_3d().direct_space_state
	var o := S.local(0.0, 0.0, 0.0)
	var ray := func(a: Vector3, b2: Vector3) -> Dictionary:
		return space.intersect_ray(PhysicsRayQueryParameters3D.create(a + o, b2 + o))
	var off: Array = []
	var blocked: Array = []
	var pts := 0
	for rt: Dictionary in KratorHamletRooms.routes(lots):
		var P: PackedVector3Array = rt["pts"]
		for i in range(P.size()):
			pts += 1
			var h: Dictionary = ray.call(P[i] + Vector3(0, 1.2, 0), P[i] - Vector3(0, 0.4, 0))
			if h.is_empty() or absf((h["position"] as Vector3).y - o.y - P[i].y) > 0.05:
				off.append("%s %s>%s #%d" % [rt["lot"], rt["key"], rt["to"], i])
				break
			if i > 0 and not (ray.call(P[i - 1] + Vector3(0, 0.35, 0), P[i] + Vector3(0, 0.35, 0)) as Dictionary).is_empty():
				blocked.append("%s>%s #%d" % [rt["lot"], rt["to"], i])
				break
	ok(pts >= lots.size() * 5 and off.is_empty(), "THE WALK: %d route points stand on their room's floor  %s" % [pts, ", ".join(off.slice(0, 4))])
	ok(blocked.is_empty(), "THE WALK: every route runs clear at knee height  %s" % ", ".join(blocked.slice(0, 4)))
	var shut: Array = []
	var walls := 0
	var walled := 0
	for L: Dictionary in lots:
		var R := KratorHamletRooms.room_of(str(L["key"]))
		if bool(R.get("open", false)):
			continue
		walled += 1
		var D: Dictionary = R["door"]
		var od: Array = D["out"]
		var n: Vector2 = {"+z": Vector2(0, 1), "-z": Vector2(0, -1), "+x": Vector2(1, 0), "-x": Vector2(-1, 0)}[str(D["side"])]
		var xf := KratorHamletRooms.xf_of(L)
		var fy := float(R["floor"])
		if not (ray.call(xf * Vector3(float(od[0]) + n.x * 1.5, fy + 0.35, float(od[1]) + n.y * 1.5), xf * Vector3(float(D["x"]) - n.x * 0.6, fy + 0.35, float(D["z"]) - n.y * 0.6)) as Dictionary).is_empty():
			shut.append("%s %s" % [str(L["id"]), str(L["key"])])
		var b: Array = R["box"]
		var c := Vector2((float(b[0]) + float(b[2])) * 0.5, (float(b[1]) + float(b[3])) * 0.5)
		var sw := Vector2(n.y, -n.x)
		var far := c + sw * (absf(sw.x) * (float(b[2]) - float(b[0])) + absf(sw.y) * (float(b[3]) - float(b[1])) + 2.0)
		if not (ray.call(xf * Vector3(c.x, fy + 0.35, c.y), xf * Vector3(far.x, fy + 0.35, far.y)) as Dictionary).is_empty():
			walls += 1
	ok(shut.is_empty(), "THE WALK: every walled streamed room is entered from outside its door (%d)  %s" % [walled, ", ".join(shut.slice(0, 4))])
	ok(walls == walled, "a walk through a streamed room's side wall is stopped (%d of %d)" % [walls, walled])
	# the places' villages (Longsong's fifteen) are not checked here: their rooms come in the place's export, which is
	# owed (openworld/oidong-highrift/KNOWN_ISSUES.md, "The places' village rooms")


func _n(v: Variant) -> int:
	return (v as Array).size() if v is Array else (v as Dictionary).size() if v is Dictionary else 1


func _h(w: Node3D, x: float, z: float) -> float:
	var g := (w.get_meta("ground", null) if w.has_meta("ground") else null) as MeshInstance3D
	var co: Array = w.get_meta("origin", [0.0, 0.0, 0.0])
	return KratorWorldStream.terrain_tri_height(g, x - float(co[0]), z - float(co[2])) + float(co[1])
