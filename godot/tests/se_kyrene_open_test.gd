extends SceneTree
## KYRENE'S FALL ON THE OPEN-WORLD MAP (se_basins/sb_kyrene.gd; openworld/kyrene-fall/PLAN.md K6). Headless:
##   python tools/harness.py lock --lane auto --stall 60 -- <godot> --headless --path godot --script res://tests/se_kyrene_open_test.gd -- --no-se-flora --no-rocks
## Checks, each with a negative:
##   - every piece is built by Kyrene's own builder, at its drawn point (or moved, and said why), at true scale (negative: the
##     drawn distance wreck to Darling is the 1:20 one, the wreck's width is not)
##   - each piece's plate touches the drawn ground and none floats (negative: the same plate read 50 m up floats)
##   - what lies round each piece stands on the drawn ground (negative: lifted 6 m, caught)
##   - no piece stands on a station's page or on a settlement's ground, but Darling on its own (negative: at their places points,
##     Darling's ground and the Siphon-Breach's page overlap)
##   - the wreck's nose clears the east wall (negative: where it fell, the ground under its nose stands higher)
##   - the trail reads the scene's density at the real place under a drawn point (negative: off the lattice it reads nothing), and
##     the trail host puts up wreckage on the track and none 15 km off it

const SEAT := 2.0

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://se_basins_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	_audit()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _ground(region: RefCounted, x: float, z: float) -> float:
	return float(region.call("height_at", x, z))


## the lowest a plate stands over the drawn ground, its vertices sampled every `every`
func _lowest_over(region: RefCounted, h: Node3D, lift: float, every: int) -> float:
	var o: Vector2 = h.get("origin")
	var low := INF
	for mi_v: Node in (h.get("_piece") as Node3D).get_children():
		var mi := mi_v as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for si in mi.mesh.get_surface_count():
			var v: PackedVector3Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			for k in range(0, v.size(), every):
				var p: Vector3 = mi.transform * v[k]
				low = minf(low, p.y + lift - _ground(region, o.x + p.x, o.y + p.z))
	return low


func _audit() -> void:
	var M: Dictionary = scene.get("metrics")
	var region: RefCounted = scene.get("region")
	var ky: Node3D = scene.get("kyrene")
	ok("the ground loads and Kyrene is mounted", region != null and ky != null, str(M.get("kyrene", {}).get("notes", "")))
	if region == null or ky == null:
		return
	var hosts: Dictionary = ky.get("hosts")
	var places: Dictionary = ky.get("places")
	var moved: Dictionary = ky.get("moved")

	# 1. built, where it fell (or moved and said why), true scale
	var placed := 0
	var off := []
	for id: String in hosts:
		var h: Node3D = hosts[id]
		var d: Array = places.kyrene[id].drawn
		var want: Vector2 = region.call("sphere_to_scene", float(d[0]), float(d[1]))
		var at: Vector2 = h.get("origin")
		var kept := (h.get("_piece") as Node3D).get_child_count()
		if kept > 0 and (at.distance_to(want) < 1.0 or moved.has(id)):
			placed += 1
		else:
			off.append(id)
	ok("all nine pieces built by Kyrene's own builder, at their drawn points or moved with a reason", placed == 9 and hosts.size() == 9,
		"%d of %d; off: %s; moved: %s" % [placed, hosts.size(), off, moved])
	var w: Vector2 = hosts["kf-wreck"].get("origin")
	var dl: Vector2 = hosts["kf-darling"].get("origin")
	var aabb := AABB()
	for mi_v: Node in (hosts["kf-wreck"].get("_piece") as Node3D).get_children():
		if mi_v is MeshInstance3D:
			aabb = (mi_v as MeshInstance3D).get_aabb() if aabb.size == Vector3.ZERO else aabb.merge((mi_v as MeshInstance3D).get_aabb())
	var wide := maxf(aabb.size.x, aabb.size.z)
	ok("the wreck is at true scale (over 6 km across) while the map is 1:20", wide > 6000.0 and aabb.size.y > 1500.0,
		"%.0f m across, %.0f m high" % [wide, aabb.size.y])
	ok("negative: the drawn distance wreck to Darling is the 1:20 one", absf(w.distance_to(dl) - 29500.0) < 9000.0, "%.0f m" % w.distance_to(dl))

	# 2. the plates touch the ground, none floats
	var floats := []
	var worst := 0.0
	for id: String in hosts:
		var lo := _lowest_over(region, hosts[id], 0.0, 40 if id == "kf-wreck" else 8)
		worst = maxf(worst, lo)
		if lo > SEAT:
			floats.append("%s %.1f" % [id, lo])
	ok("every piece's plate reaches the drawn ground", floats.is_empty(), "worst lowest point %.1f m over; floating: %s" % [worst, floats])
	var lifted := _lowest_over(region, hosts["kf-lattice-2"], 50.0, 8)
	ok("negative: the same plate read 50 m up floats", lifted > SEAT, "%.1f m" % lifted)

	# 3. what lies round them stands on the ground
	var n := 0
	var bad := 0
	var bad_lift := 0
	for id: String in hosts:
		var h: Node3D = hosts[id]
		var o: Vector2 = h.get("origin")
		for q: Array in h.get("field").base:
			if q[0] in ["drift", "scar"]:
				continue
			var t: Transform3D = q[1]
			var g := _ground(region, o.x + t.origin.x, o.y + t.origin.z)
			n += 1
			if t.origin.y > g + 0.5 or t.origin.y < g - float(q[2]) * 0.7:
				bad += 1
			if t.origin.y + 6.0 > g + 0.5:
				bad_lift += 1
	ok("what lies round each piece is seated on the drawn ground", n > 1000 and bad <= n / 200, "%d of %d off" % [bad, n])
	ok("negative: lifted 6 m, caught", bad_lift > n / 2, "%d of %d" % [bad_lift, n])

	# 4. clear of the stations' pages and the settlements' ground
	var sites: Node3D = scene.get("sites")
	var rects: Array = sites.call("keep_rects", 0.0) if sites != null else []
	var mine: Array = ky.call("keep_rects")
	var clash := []
	var ids: Array = hosts.keys()
	for i in mine.size():
		for rc: Rect2 in rects:
			if (mine[i] as Rect2).intersects(rc):
				clash.append(ids[i])
	ok("no piece on a station's page", clash.is_empty(), str(clash) if not clash.is_empty() else "%d pieces, %d pages" % [mine.size(), rects.size()])
	var sb: Array = places.kyrene["kf-darling"].drawn
	var dp: Vector2 = region.call("sphere_to_scene", float(sb[0]), float(sb[1]))
	var neg_clash := false
	for rc: Rect2 in rects:
		neg_clash = neg_clash or Rect2(dp.x - 900.0, dp.y - 900.0, 1800.0, 1800.0).intersects(rc)
	ok("negative: at its places point Darling's ground meets a station's page", neg_clash)

	# 5. the wreck's nose clears the wall
	var tr: Array = places.kyrene["kf-wreck"].track
	var ax := Vector2(float(tr[0]), float(tr[1]))
	var nose := w + ax * 1500.0
	var rise := _ground(region, nose.x, nose.y) - _ground(region, w.x, w.y)
	ok("the wreck's nose clears the east wall", rise <= 160.0 + 1.0, "nose %.0f m over its seat; %s" % [rise, moved.get("kf-wreck", "not moved")])
	var wd: Array = places.kyrene["kf-wreck"].drawn
	var w0: Vector2 = region.call("sphere_to_scene", float(wd[0]), float(wd[1]))
	var top0 := -INF
	for sk: float in [1000.0, 1500.0, 2300.0]:
		for ck: float in [-2600.0, 0.0, 2600.0]:
			var q := w0 + ax * sk + Vector2(-ax.y, ax.x) * ck
			top0 = maxf(top0, _ground(region, q.x, q.y))
	ok("negative: where it fell, the ground under its nose stands higher", top0 - _ground(region, w0.x, w0.y) > rise,
		"%.0f m there" % (top0 - _ground(region, w0.x, w0.y)))

	# 6. the trail
	var trail: Node3D = ky.get("trail")
	var st: RefCounted = trail.get("_trail")
	var ts: Array = places.kyrene["trail-slabs"].drawn
	var real_t: RefCounted = load("res://kyrene_fall/kf_trail.gd").new(JSON.parse_string(FileAccess.get_file_as_string("res://kyrene_fall/fall.json")))
	var px: Array = places.kyrene["trail-slabs"].px
	var d_drawn := float(st.call("density", "car", float(ts[0]), float(ts[1])))
	var d_real := float(real_t.call("density", "car", float(px[0]) * 2000.0, float(px[1]) * 2000.0))
	ok("the trail reads the scene's density at the real place under a drawn point", d_real > 0.0 and d_drawn > 0.25 * d_real and d_drawn < 4.0 * d_real,
		"%.1f a km2 drawn, %.1f in the scene" % [d_drawn, d_real])
	ok("negative: off the lattice it reads nothing", float(st.call("density", "car", float(ts[0]) + 1.0e6, float(ts[1]))) == 0.0)
	var on: Vector2 = region.call("sphere_to_scene", float(ts[0]), float(ts[1]))
	var across := on + Vector2(-ax.y, ax.x) * 15000.0
	ky.call("follow", Vector3(across.x, 0.0, across.y), true)
	var none := int(trail.get("field").pieces)
	ky.call("follow", Vector3(on.x, 0.0, on.y), true)
	var some := int(trail.get("field").pieces)
	ok("the trail host puts up wreckage on the track", some > 200, "%d pieces round the Slabfields stop" % some)
	ok("negative: and none 15 km off it", none < some / 20, "%d pieces there" % none)
	# the wreck's distance haze follows the region's sky (it is emission: left at its day colour the far wreck glowed at night)
	var sky_k: Object = scene.get("sky")
	if sky_k != null:
		var hr_k := float(sky_k.get("hour"))
		var stl: ShaderMaterial = (ky.get("hosts") as Dictionary)["kf-wreck"].get("_steel")
		var hz := {}
		for hh: float in [3.0, 15.0]:
			sky_k.set("hour", hh)
			ky.call("_haze_by_hour", true)
			hz[hh] = (stl.get_shader_parameter("haze_col") as Vector3).length()
		sky_k.set("hour", hr_k)
		ky.call("_haze_by_hour", true)
		var full := Vector3(0.60, 0.67, 0.72).length()
		ok("the wreck's haze dims at night (%.3f at 3 h, %.3f at 15 h of %.3f)" % [hz[3.0], hz[15.0], full], hz[3.0] < 0.1 * full and hz[15.0] > 0.5 * full)
		ok("negative: the host's own setting is the day colour at any hour (%.3f)" % full, hz[3.0] < full * 0.5)
	print("KYRENE %s" % JSON.stringify(M.get("kyrene", {})))
