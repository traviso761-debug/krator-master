extends RefCounted
## What the random-view check (tests/qa/random_views.gd) needs to know of a scene, read through the scene's own functions: its
## ground, its water, its walker, its streets, and whether everything a view shows has loaded. This one reads any scene built
## on esper.gd (Esper, Solta, Mantis, Guari ...); xanadu_open.gd beside it extends it for the streamed world, and stand_in.gd
## is the toy world the check's own test runs on. Nothing here edits a scene.
##
## Points are Vector2(x, z) in the scene's own metres. A yaw is the walker's: forward is (-sin yaw, -cos yaw).

const GROUPS: Array[String] = ["street", "near_settlement", "open_country", "water", "high_ground"]
const EDGE_M := 220.0             # kept from the edge of the ground the walker can stand on
var wade_m := 0.30                # deeper water than this is not stood in
var scene: Node3D = null
var home := Vector2.ZERO          # the settlement this cluster of views is about
var home_name := ""
var home_r := 120.0


func scene_path() -> String:
	return "res://esper.tscn"


## command-line arguments the scene must have been started with, and files it cannot be judged without
func needed_args() -> Array[String]:
	return []


func needed_files() -> Array[String]:
	return ["res://data/esper/esper-laid.json", "res://data/esper/near.bin", "res://data/esper/mid.bin",
		"res://data/kits/dasri.glb", "res://data/kits/iziz-vernacular.glb"] + textures()


## the pictures a scene reads from outside the project (the material library, the moons, the doors' brass): as LFS pointers the
## scene still runs, with plain walls and a stand-in sky, and every view of it would be judged wrong
func textures() -> Array[String]:
	return ["res://../core/materials/library/earth.floor.packed/albedo.jpg", "res://../core/materials/library/wood.timber/albedo.jpg",
		"res://../core/materials/library/sky.moon.companion/albedo.jpg", "res://../settlements/iziz/tex/cityBrass.rough.webp"]


func bind(s: Node) -> bool:
	scene = s as Node3D
	return scene != null and scene.is_node_ready() and walker() != null and camera() != null


## why nothing in this scene can be judged ("" when it can): asked once, after bind
func broken() -> String:
	var m: Dictionary = scene.get("metrics")
	if not bool(m.get("ground_loaded", false)):
		return "the scene has no ground (metrics.ground_loaded is false)"
	if m.has("town_loaded") and not bool(m["town_loaded"]):
		return "the scene has no town (metrics.town_loaded is false)"
	var st: Dictionary = scene.get("stats")
	if st.has("lots_placed") and int(st["lots_placed"]) == 0:
		return "the town drew none of its lots: its kit packs are missing"
	if int(st.get("massing_lots", 0)) * 2 > int(st.get("lots_placed", 0)):
		return "%d of the town's %d lots are plain massing: a kit pack is missing" % [int(st["massing_lots"]), int(st["lots_placed"])]
	return ""


func walker() -> CharacterBody3D:
	return scene.get("walker")


func camera() -> Camera3D:
	return scene.get("cam")


func groups() -> Array[String]:
	return GROUPS


# ---------------------------------------------------------------------------------------------------- the ground's own rules
func ground() -> RefCounted:
	return scene.get("ground")


func height(p: Vector2) -> float:
	return float(ground().call("height_at", p.x, p.y))


func half_extent() -> float:
	var g := ground()
	return maxf(float(g.get("h_mid")), float(g.get("h_wide")))


## metres of water over the ground at p (0 on dry ground)
func water_depth(p: Vector2) -> float:
	var g := ground()
	var L: Dictionary = g.call("lake_at", p.x, p.y)
	if not L.is_empty():
		return float(L["level"]) - height(p)
	for w: Array in _streams():
		if (g.call("_nearest_on", w[0], p.x, p.y) as Vector2).x < float(w[1]) * 0.5:
			return 1.0
	return 0.0


var _stream_list: Array = []
var _streams_read := false


## [points [x, z, ...], width] of every line of running water
func _streams() -> Array:
	if _streams_read:
		return _stream_list
	_streams_read = true
	var g := ground()
	for S_v: Variant in ((g.get("meta") as Dictionary).get("streams_lines", []) as Array):
		var S: Dictionary = S_v
		var pts: Array = []
		for q: Array in (S["pts"] as Array):
			pts.append([q[0], q[1], 0.0])
		_stream_list.append([_as_drawn(pts), float(S.get("w", 2.0)), str(S.get("id", "a stream"))])
	if g.get("river") is Array and not (g.get("river") as Array).is_empty():
		_stream_list.append([_as_drawn(g.get("river")), 16.0, "the river"])
	if g.get("leat") is Array and not (g.get("leat") as Array).is_empty():
		_stream_list.append([_as_drawn(g.get("leat")), 2.6, "the leat"])
	return _stream_list


## a line of [x, z, y] as es_ground.gd's _ribbon draws it: a Catmull-Rom curve, 8 m a step, where its points stand far apart
static func _as_drawn(line: Array) -> Array:
	var out: Array = []
	for i in line.size() - 1:
		var a := _v(line[i])
		var b := _v(line[i + 1])
		var m := _v(line[maxi(i - 1, 0)])
		var n := _v(line[mini(i + 2, line.size() - 1)])
		var steps := clampi(ceili(a.distance_to(b) / 8.0), 1, 48) if a.distance_to(b) > 20.0 and line.size() > 2 else 1
		for k in steps:
			var t := float(k) / steps
			var q := 0.5 * ((2.0 * a) + (b - m) * t + (2.0 * m - 5.0 * a + 4.0 * b - n) * t * t + (3.0 * a - m - 3.0 * b + n) * t * t * t)
			out.append([q.x, q.y, 0.0])
	var z := _v(line[line.size() - 1])
	out.append([z.x, z.y, 0.0])
	return out


## why a player cannot stand at p, from the ground alone ("" when nothing says so yet)
func refuse(p: Vector2) -> String:
	if off_ground(p):
		return "past the edge of the ground"
	var wd := water_depth(p)
	if wd > wade_m:
		return "underwater (%.1f m)" % wd
	var dx := height(p + Vector2(1.0, 0.0)) - height(p - Vector2(1.0, 0.0))
	var dz := height(p + Vector2(0.0, 1.0)) - height(p - Vector2(0.0, 1.0))
	var a := atan(Vector2(dx, dz).length() * 0.5)
	if a > walker().floor_max_angle:
		return "too steep to stand on (%.0f degrees)" % rad_to_deg(a)
	return ""


func off_ground(p: Vector2) -> bool:
	var h := half_extent() - EDGE_M
	return absf(p.x) > h or absf(p.y) > h


# ---------------------------------------------------------------------------------------------------- where the views are
func start_cluster(_rng: RandomNumberGenerator, _index: int) -> void:
	home = Vector2.ZERO
	home_name = str(scene.call("site_title"))
	home_r = 0.0
	var tw: RefCounted = scene.get("town")
	for L_v: Variant in ((tw.get("laid") as Dictionary).get("lots", []) as Array):
		home_r = maxf(home_r, minf(Vector2(float((L_v as Dictionary)["x"]), float((L_v as Dictionary)["z"])).length(), 600.0))
	home_r = maxf(home_r * 0.75, 60.0)


## a candidate for a group: {at, yaw, spread (radians either side), near} or {no: why}
func propose(group: String, rng: RandomNumberGenerator) -> Dictionary:
	match group:
		"street":
			return _street(rng)
		"near_settlement":
			var d := home_r + rng.randf_range(15.0, 260.0)
			var p := home + Vector2.from_angle(rng.randf() * TAU) * d
			return {"at": p, "yaw": yaw_to(p, home), "spread": deg_to_rad(40.0), "near": home_name}
		"open_country":
			var r := _open_reach()
			return {"at": home + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(r.x, r.y), "yaw": rng.randf() * TAU, "spread": PI, "near": ""}
		"water":
			return _by_water(rng)
		"high_ground":
			return _high(rng)
	return {"no": "no such group: " + group}


## spots no view may stand on: [{what, at}], for the probe set
func bad_spots() -> Array:
	var out: Array = []
	var lots := bad_lots()
	for k in mini(12, lots.size()):
		out.append({"what": "in the middle of %s" % lots[k * lots.size() / mini(12, lots.size())][0], "at": lots[k * lots.size() / mini(12, lots.size())][1]})
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen := {}
	for q: Array in _water_points(rng):
		if seen.size() < 4 and not seen.has(q[2]) and not off_ground(q[0]):
			seen[q[2]] = true
			out.append({"what": "in the middle of %s" % q[2], "at": q[0]})
	out.append({"what": "past the edge", "at": home + Vector2(1.0e6, 0.0)})
	return out


## [name, centre] of the houses
func bad_lots() -> Array:
	start_cluster(RandomNumberGenerator.new(), 0)
	return (((scene.get("town") as RefCounted).get("laid") as Dictionary).get("lots", []) as Array).map(
		func(L: Dictionary) -> Array: return ["%s %s" % [L.get("id", "a lot"), L.get("key", "")], Vector2(float(L["x"]), float(L["z"]))])


## metres from the settlement within which open country is drawn
func _open_reach() -> Vector2:
	return Vector2(home_r + 300.0, minf(home_r + 2600.0, half_extent() - EDGE_M))


## [points in the scene's metres, width, name] of the streets here
func ways() -> Array:
	var out: Array = []
	for w_v: Variant in (((scene.get("town") as RefCounted).get("laid") as Dictionary).get("ways", []) as Array):
		var w: Dictionary = w_v
		if (w.get("pts", []) as Array).size() > 1:
			out.append([w["pts"], float(w.get("w", 4.0)), home_name])
	return out


func _street(rng: RandomNumberGenerator) -> Dictionary:
	var ws := ways()
	if ws.is_empty():
		return {"no": "no street is laid here"}
	# by length, so a long street is drawn more often than an alley's stub
	var total := 0.0
	var lens: Array[float] = []
	for w: Array in ws:
		var l := 0.0
		for i in range(1, (w[0] as Array).size()):
			l += _v(w[0][i - 1]).distance_to(_v(w[0][i]))
		lens.append(l)
		total += l
	var t := rng.randf() * total
	var side := rng.randf_range(-0.35, 0.35)
	var back := rng.randf() < 0.5
	for k in ws.size():
		if t > lens[k] and k < ws.size() - 1:
			t -= lens[k]
			continue
		var pts: Array = ws[k][0]
		for i in range(1, pts.size()):
			var a := _v(pts[i - 1])
			var b := _v(pts[i])
			var l2 := a.distance_to(b)
			if t > l2 and i < pts.size() - 1:
				t -= l2
				continue
			var d := (b - a).normalized()
			var p := a + d * minf(t, l2) + Vector2(-d.y, d.x) * side * float(ws[k][1])
			return {"at": p, "yaw": yaw_to(Vector2.ZERO, -d if back else d), "spread": deg_to_rad(35.0), "near": str(ws[k][2])}
	return {"no": "no street is laid here"}


static func _v(q: Variant) -> Vector2:
	return Vector2(float(q[0]), float(q[1]))


## water within reach of the cluster: [a point in or on it, half its width there, whose water it is]
func _water_points(rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for w: Array in _streams():
		for q: Variant in (w[0] as Array):
			out.append([_v(q), float(w[1]) * 0.5, w[2]])
	for L_v: Variant in (ground().get("lakes") as Array):
		var b: Array = (L_v as Dictionary)["box"]
		for k in 6:
			var p := Vector2(rng.randf_range(float(b[0]), float(b[2])), rng.randf_range(float(b[1]), float(b[3])))
			if water_depth(p) > 0.0:
				out.append([p, 0.0, "a lake"])
	return out


## a spot on the bank: from a point of the water, out along a random bearing to the first dry ground, and a few metres on
func _by_water(rng: RandomNumberGenerator) -> Dictionary:
	var pts := _water_points(rng)
	if pts.is_empty():
		return {"no": "no water within reach"}
	# the water first, then a point of it: a brook drawn with many points is not looked at more than a river drawn with few
	var names: Array = []
	for q: Array in pts:
		if not names.has(q[2]):
			names.append(q[2])
	var whose: Variant = names[rng.randi() % names.size()]
	pts = pts.filter(func(q2: Array) -> bool: return q2[2] == whose)
	var w: Array = pts[rng.randi() % pts.size()]
	var c: Vector2 = w[0]
	var dir := Vector2.from_angle(rng.randf() * TAU)
	var on := rng.randf_range(1.5, 14.0)
	var step := 2.0
	var s := float(w[1])
	while s < 6000.0 and water_depth(c + dir * s) > 0.0:
		s += step
		step = minf(step * 1.15, 40.0)
	while s > 1.0 and step > 2.0 and water_depth(c + dir * (s - 2.0)) <= 0.0:
		s -= 2.0
	var p := c + dir * (s + on)
	# faced: the nearest water, which need not be the point it started from
	for r in range(1, 40):
		for k in 32:
			var q3 := p + Vector2.from_angle(TAU * k / 32.0) * float(r)
			if water_depth(q3) > 0.0:
				return {"at": p, "yaw": yaw_to(p, q3), "spread": deg_to_rad(25.0), "near": "%s, water %d m off" % [whose, r]}
	return {"no": "the bank drawn has no water within 40 m", "at": p}


## the highest of a draw of spots within reach that stands well over the ground round it
func _high(rng: RandomNumberGenerator) -> Dictionary:
	var r := _open_reach()
	var best := Vector2.INF
	var best_h := -INF
	var sum := 0.0
	var n := 0
	for k in 36:
		var p := home + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(r.x * 0.5, r.y)
		if refuse(p) != "":
			continue
		var h := height(p)
		sum += h
		n += 1
		if h > best_h:
			best_h = h
			best = p
	if n < 4 or best_h - sum / n < 6.0:
		return {"no": "no high ground within reach"}
	return {"at": best, "yaw": rng.randf() * TAU, "spread": PI, "near": "%.0f m over the ground round it" % (best_h - sum / n)}


static func yaw_to(from: Vector2, to: Vector2) -> float:
	var d := to - from
	return atan2(-d.x, -d.y)


# ---------------------------------------------------------------------------------------------------- taking the player there
## the walker put on the ground at p at this hour by the scene's own shot path (it brings the streamed ground, the towns and the
## plants to the spot), then left to the scene's own physics
func go(p: Vector2, yaw: float, pitch: float, hour: float) -> void:
	scene.set("_batch_jobs", [{"walk_pos": [p.x, p.y], "yaw_deg": rad_to_deg(yaw), "pitch_deg": rad_to_deg(pitch), "hour": hour,
		"clock_rate": 0.0, "hide_ui": true, "wait": 1000000}])
	scene.set("_batch_i", -1)
	scene.call("_next_batch_job")
	# the scene's own capture is not wanted: its job list let go, so its _process never saves or quits
	scene.set("_batch_jobs", [])
	scene.set("_batch_i", -1)
	var h: Variant = scene.get("host")
	var ui: Variant = (h as Object).get("ui") if h != null else null
	if ui != null and (ui as Object).get("show_pill") is Control:
		((ui as Object).get("show_pill") as Control).visible = false


func aim(yaw: float, pitch: float) -> void:
	scene.set("yaw", yaw)
	scene.set("pitch", pitch)


## the light the picture was taken in: how much of the sun the giant hides (0..1)
func light() -> Dictionary:
	var sky: Variant = scene.get("sky")
	var st: Variant = (sky as Object).get("state") if sky != null else null
	if not (st is Dictionary) or not (st as Dictionary).has("eclipse"):
		return {}
	return {"eclipse": snappedf(float((st as Dictionary)["eclipse"]), 0.01)}


## what is still loading round the eye ("" when nothing is)
func not_loaded() -> String:
	return ""


## a local (drawn) point in the scene's metres, and back (the open world's origin moves)
func to_scene(q: Vector3) -> Vector3:
	return q


func to_local(q: Vector3) -> Vector3:
	return q
