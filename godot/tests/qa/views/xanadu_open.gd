extends "res://tests/qa/views/esper_town.gd"
## The streamed open world (xanadu_open.gd --drawn) for the random-view check: the region's own ground, lakes and rivers, the
## towns as their mounts lay them, and every part that streams in: the ground's rings, its collision, the plants, the sward, the
## bushes, the towns. A cluster is a settlement or a station (odd clusters: a random dry point of the drawn land), and its views
## lie within a few kilometres of it, so one run does not wait for the far side of the world to stream for every picture.

const REACH := 5000.0             # metres round a cluster's point its open-country, water and high-ground views lie in
const APART := 700.0              # open country: at least this far from any settlement or station
var _pois: Array = []             # [name, Vector2]
var _ways: Array = []
var _ways_read := false


func scene_path() -> String:
	return "res://xanadu_open.tscn"


func needed_args() -> Array[String]:
	return ["--drawn"]


func needed_files() -> Array[String]:
	return ["res://data/xanadu-drawn/index.json", "res://data/xanadu-drawn/wide_h.u16", "res://data/xanadu-sphere/towns.json",
		"res://data/kits/xanadu-citadel.glb", "res://data/biome-testbed/manifest.json",
		"res://../biomes/xanadu/tex/reed.albedo.webp", "res://../biomes/xanadu/tex/willow.albedo.webp"] + textures()


func broken() -> String:
	var m: Dictionary = scene.get("metrics")
	if not bool(m.get("ground_loaded", false)):
		return "the scene has no ground (python openworld/xanadu-sphere/tools/bake_drawn_ground.py)"
	if scene.get("flora") == null or not bool(m.get("flora_loaded", false)):
		return "the plants did not load (metrics.flora_loaded is false, or --no-flora)"
	if pois().is_empty():
		return "no settlement or station is drawn"
	var tw: Variant = m.get("twins_sites")
	if tw is Dictionary:
		# (one with no drawn point is missing too, and that is the scene's own affair)
		var gone: Array = ((tw as Dictionary).get("missing", []) as Array).filter(func(sid: Variant) -> bool:
			return not ["twins", "catch"].any(func(kit: String) -> bool: return FileAccess.file_exists("res://data/biome-testbed/%s/%s/station_meta.json" % [kit, sid])))
		if not gone.is_empty():
			return "%d stations have no data to be placed from: %s" % [gone.size(), ", ".join(PackedStringArray(gone))]
	return ""


func region() -> RefCounted:
	return scene.get("region")


func pois() -> Array:
	if _pois.is_empty():
		for v_v: Variant in (scene.call("site_pois") as Array):
			var v: Dictionary = v_v
			if v.has("scene_at"):
				var a: Vector3 = v["scene_at"]
				_pois.append([str(v["label"]), Vector2(a.x, a.z)])
	return _pois


func height(p: Vector2) -> float:
	return float(region().call("height_at", p.x, p.y))


func half_extent() -> float:
	return INF


func off_ground(p: Vector2) -> bool:
	# the fine ground is baked in tiles; past them the world is its 128 m far layer, which nobody should be standing on
	for d: Vector2 in [Vector2.ZERO, Vector2(600, 0), Vector2(-600, 0), Vector2(0, 600), Vector2(0, -600)]:
		if not _baked(p + d):
			return true
	return false


func _baked(p: Vector2) -> bool:
	var rg := region()
	var off: Vector2 = rg.get("off")
	return is_finite(float(rg.call("_tile_bilinear", p.x + off.x, p.y + off.y)))


func water_depth(p: Vector2) -> float:
	var rg := region()
	var L: Dictionary = rg.call("lake_at", p.x, p.y)
	if not L.is_empty():
		return float(L["level"]) - height(p)
	return 1.0 if bool(rg.call("in_river", p.x, p.y, 0.3)) else 0.0


func start_cluster(rng: RandomNumberGenerator, index: int) -> void:
	home_r = 90.0
	var ps := pois()
	if index % 2 == 0:
		var pick: Array = ps[rng.randi() % ps.size()]
		home = pick[1]
		home_name = pick[0]
		return
	# a random dry point of the drawn land: the settlements' box, grown
	var bx := Rect2(ps[0][1], Vector2.ZERO)
	for q: Array in ps:
		bx = bx.expand(q[1])
	bx = bx.grow(6000.0)
	for k in 200:
		var p := bx.position + Vector2(rng.randf(), rng.randf()) * bx.size
		if refuse(p) == "":
			home = p
			home_name = "a random point of the drawn land"
			return


func bad_lots() -> Array:
	start_cluster(RandomNumberGenerator.new(), 0)
	var out: Array = []
	var lt: RefCounted = scene.get("lake_towns")
	if lt == null:
		return out
	for T_v: Variant in (lt.get("towns") as Array):
		var T: Dictionary = T_v
		var mine: Array = []
		for L_v: Variant in ((T["town"] as Dictionary).get("lots", []) as Array):
			var L: Dictionary = L_v
			var s := (T["xf"] as Transform3D) * Vector3(float(L["x"]), 0.0, float(L["z"]))
			mine.append(["%s, %s" % [T["name"], L.get("key", L.get("id", "a lot"))], Vector2(s.x, s.z)])
		for k in mini(6, mine.size()):
			out.append(mine[k * mine.size() / mini(6, mine.size())])
		if out.size() >= 12:
			break
	return out


func _nearest_poi(p: Vector2) -> Array:
	var best: Array = []
	var bd := INF
	for q: Array in pois():
		var d := (q[1] as Vector2).distance_to(p)
		if d < bd:
			bd = d
			best = q
	return best


func propose(group: String, rng: RandomNumberGenerator) -> Dictionary:
	if group == "near_settlement":
		var q := _nearest_poi(home)
		var p: Vector2 = (q[1] as Vector2) + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60.0, 420.0)
		return {"at": p, "yaw": yaw_to(p, q[1]), "spread": deg_to_rad(40.0), "near": q[0]}
	if group == "open_country":
		var p2 := home + Vector2.from_angle(rng.randf() * TAU) * REACH * sqrt(rng.randf())
		if (_nearest_poi(p2)[1] as Vector2).distance_to(p2) < APART:
			return {"no": "within %.0f m of a settlement" % APART, "at": p2}
		return {"at": p2, "yaw": rng.randf() * TAU, "spread": PI, "near": ""}
	return super.propose(group, rng)


func _open_reach() -> Vector2:
	return Vector2(200.0, REACH)


## the streets of the towns nearest the cluster
func ways() -> Array:
	if not _ways_read:
		_ways_read = true
		var lt: RefCounted = scene.get("lake_towns")
		if lt != null:
			for T_v: Variant in (lt.get("towns") as Array):
				var T: Dictionary = T_v
				_add_ways(T["xf"], (T["town"] as Dictionary).get("ways", []) as Array, str(T["name"]))
		for m: String in ["erehwon_mount", "pher_mount", "thalaba_mount"]:
			var mt: RefCounted = scene.get(m)
			if mt != null and mt.get("laid") is Dictionary:
				_add_ways(mt.get("xf"), (mt.get("laid") as Dictionary).get("ways", []) as Array, m.trim_suffix("_mount").capitalize())
	var bd := INF
	var town := ""
	for w: Array in _ways:
		var d := _v((w[0] as Array)[0]).distance_to(home)
		if d < bd:
			bd = d
			town = w[2]
	return _ways.filter(func(w2: Array) -> bool: return w2[2] == town)


func _add_ways(xf: Transform3D, list: Array, nm: String) -> void:
	for w_v: Variant in list:
		var w: Dictionary = w_v
		var pts: Array = []
		for q: Variant in (w.get("pts", []) as Array):
			var s := xf * Vector3(float(q[0]), 0.0, float(q[1]))
			pts.append([s.x, s.z])
		if pts.size() > 1:
			_ways.append([pts, float(w.get("w", 4.0)), nm])


func _water_points(rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for S_v: Variant in (region().get("region_streams") as Array):
		var S: Dictionary = S_v
		for q: Variant in (S["pts"] as Array):
			var p := _v(q)
			if p.distance_to(home) < REACH:
				out.append([p, float(S.get("w", 2.0)) * 0.5, str(S.get("id", "a river"))])
	var near := Rect2(home - Vector2.ONE * REACH, Vector2.ONE * REACH * 2.0)
	var lakes: Array = []
	for L_v: Variant in (region().get("region_lakes") as Array):
		var b: Array = (L_v as Dictionary)["box"]
		var r := Rect2(float(b[0]), float(b[1]), float(b[2]) - float(b[0]), float(b[3]) - float(b[1])).intersection(near)
		if r.has_area():
			lakes.append(r)
	for k in mini(24, lakes.size() * 6):
		var r2: Rect2 = lakes[rng.randi() % lakes.size()]
		var p2 := r2.position + Vector2(rng.randf(), rng.randf()) * r2.size
		if water_depth(p2) > 0.0:
			out.append([p2, 0.0, "a lake"])
	return out


func not_loaded() -> String:
	var rg := region()
	if not bool(rg.call("is_settled")):
		return "the ground's rings are still being built"
	if bool(rg.call("collision_busy")):
		return "the ground's collision is still being built"
	var eye := to_scene(camera().global_position)
	if not _baked(Vector2(eye.x, eye.z)):
		return "no fine ground is baked under the eye"
	if bool((scene.get("flora") as Object).call("stale")):
		return "the plants are still being placed"
	for part: Array in [["grass", "the sward"], ["bushes", "the bushes"], ["lake_towns", "a lake town"]]:
		var o: Variant = scene.get(part[0])
		if o != null and bool((o as Object).call("is_busy")):
			return "%s is still being built" % part[1]
	for m: String in ["erehwon_mount", "pher_mount", "thalaba_mount", "caves_of_ice_mount", "south_sites_mount", "viridian_mount"]:
		var mt: Variant = scene.get(m)
		if mt != null and int((mt as Object).get("_task")) >= 0:
			return "%s is still being built" % m.trim_suffix("_mount")
	var th: Variant = scene.call("_theodiga_town_mount")
	if th != null and int((th as Object).get("_task")) >= 0:
		return "theodiga is still being built"
	return ""


func to_scene(q: Vector3) -> Vector3:
	return region().call("local_to_scene", q)


func to_local(q: Vector3) -> Vector3:
	return region().call("scene_to_local", q)
