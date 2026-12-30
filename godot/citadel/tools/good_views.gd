extends SceneTree
## WHERE ONE IS SET DOWN WHO GOES TO A ROOM BY ITS NAME (data/places.json, "rooms"). From the nodes of the walk graph in every room it looks all round (rays against whatever is solid) and
## finds the spot and the way in which one has the most before one's eyes: depth, the room's middle, and of the things that have words as many as possible, none of them hidden. A place that
## was chosen by hand stays as long as it is nearly as good; looking straight at a wall, at a door or up at the ceiling is not. It writes what it has found, it changes nothing:
##   python3 tools/harness.py lock --lane auto --stall 120 --desc "views" -- godot --headless --path godot -s res://citadel/tools/good_views.gd -- --no-gi --no-people --out=<file.json> [--zones=a,b]
const Plan := preload("res://citadel/cd_plan.gd")
const EYE := 1.62
const COLS := 48
const ROWS := [-16.0, -7.0, 1.0, 9.0, 18.0]      # degrees up
const MOST := 30                                  # spots tried in a room
const WORTH := {"look": 1.0, "read": 0.8, "use": 1.0, "sit": 0.4, "take": 0.5, "open": 0.5}
var host: Node = null
var n := 0


func _initialize() -> void:
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _process(_dt: float) -> bool:
	n += 1
	if n < 4:
		return false
	var out_file := "user://views.json"
	for q in OS.get_cmdline_user_args():
		if q.begins_with("--out="):
			out_file = q.trim_prefix("--out=")
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/places.json"))["rooms"]
	var walk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/walk.json"))
	var ids: Array = walk["rooms"]
	var nodes := {}
	for v: Array in walk["node"]:
		var id: String = ids[int(v[4])]
		if not nodes.has(id):
			nodes[id] = PackedVector3Array()
		var l: PackedVector3Array = nodes[id]
		l.append(Vector3(v[0], v[1], v[2]))
		nodes[id] = l
	var zones: Dictionary = host.get("zones")
	var things: Array = []
	for z: String in zones:
		var f: Transform3D = (zones[z] as Node3D).global_transform
		for t: Dictionary in zones[z].get("things"):
			things.append([f * (t["p"] as Vector3), float(WORTH.get(str(t.get("kind", "")), 0.5))])
	var space := (host as Node3D).get_world_3d().direct_space_state
	var res := {}
	for r: Dictionary in Plan.rooms():
		var id: String = r["id"]
		if not zones.has(id.get_slice(".", 0)) or not nodes.has(id):
			continue
		var all: PackedVector3Array = nodes[id]
		var spots: Array = []
		var step := maxi(1, ceili(all.size() / float(MOST)))
		for i in range(0, all.size(), step):
			spots.append(all[i])
		var was: Array = old.get(id, [])
		var mid := Vector2.ZERO
		for p: Vector2 in r["poly"]:
			mid += p / (r["poly"] as PackedVector2Array).size()
		var high: float = r["h"]
		var wide := sqrt(Plan.area(r["poly"]))
		var reach := clampf(wide * 0.8, 4.0, 22.0)
		var best := [-1.0]
		var now := -1.0
		if was.size() == 5:
			spots.push_front(Vector3(was[0], was[1], was[2]))
		for i in spots.size():
			var e: Vector3 = (spots[i] as Vector3) + Vector3(0, EYE, 0)
			var deep := PackedFloat32Array()
			var near := PackedFloat32Array()
			for c in COLS:
				var a := TAU * c / COLS
				var sum := 0.0
				var least := 99.0
				for up: float in ROWS:
					var u := deg_to_rad(up)
					var d := Vector3(-sin(a) * cos(u), sin(u), -cos(a) * cos(u))
					var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(e, e + d * 40.0))
					var far: float = e.distance_to(h["position"]) if not h.is_empty() else 40.0
					sum += pow(clampf((far - 0.7) / reach, 0.0, 1.0), 0.6)
					if absf(up) < 10.0:
						least = minf(least, far)
				deep.append(sum / ROWS.size())
				near.append(least)
			var seen: Array = []      # [its bearing, what it is worth]
			for t: Array in things:
				var v: Vector3 = t[0] - e
				var flat := Vector2(v.x, v.z).length()
				if flat < 1.5 or flat > minf(16.0, reach * 1.6) or absf(v.y) > flat * 0.6:
					continue
				var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(e, t[0]))
				if h.is_empty() or e.distance_to(h["position"]) > v.length() - 0.9:
					seen.append([atan2(-v.x, -v.z), float(t[1]) / (1.0 + flat * 0.06)])
			for c in COLS:
				var yaw := TAU * c / COLS
				var s := 0.0
				var w := 0.0
				var close := 0.0
				for o in range(-4, 5):      # (sixty degrees)
					var k := posmod(c + o, COLS)
					var g := 1.0 - absf(o) * 0.13
					s += deep[k] * g
					w += g
					if near[k] < 1.3:
						close += (1.3 - near[k]) * g
				var got := 0.0
				for t: Array in seen:
					var off := absf(angle_difference(yaw, t[0]))
					if off < 0.50:
						got += float(t[1]) * (1.0 - off * 1.1)
				var to_mid := Vector2(mid.x - e.x, mid.y - e.z)
				var facing := maxf(0.0, cos(angle_difference(yaw, atan2(-to_mid.x, -to_mid.y)))) if to_mid.length() > 1.0 else 0.5
				var score := 0.50 * s / w + 0.38 * (1.0 - exp(-got / 2.6)) + 0.12 * facing - 0.35 * close / w
				if i == 0 and was.size() == 5:
					var off := absf(angle_difference(yaw, deg_to_rad(float(was[3]))))
					if off < TAU / COLS * 0.51:
						now = maxf(now, score)
				if score > float(best[0]):
					best = [score, spots[i], yaw, got, s / w]
		var p: Vector3 = best[1]
		var up := clampf(rad_to_deg(atan2(minf(high, 15.0) * 0.5 - EYE, clampf(wide * 0.75, 3.0, 20.0))) * 0.55, -3.0, 9.0)
		res[id] = {"old": snappedf(now, 0.001), "new": snappedf(best[0], 0.001), "at": [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01), snappedf(rad_to_deg(wrapf(best[2], -PI, PI)), 0.1), snappedf(up, 0.1)],
			"things": snappedf(best[3], 0.01), "deep": snappedf(best[4], 0.01), "up": snappedf(up, 0.1)}
	var fl := FileAccess.open(out_file, FileAccess.WRITE)
	fl.store_string(JSON.stringify(res))
	fl.close()
	print("good_views: %d rooms" % res.size())
	quit()
	return true
