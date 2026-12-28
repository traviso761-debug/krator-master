extends Node3D
## The band living off the land (openworld/catch-bowl/PLAN-BANDS.md section 3, stage B3), for the band the camera is near:
##   WATER   the camp's water point (bands.json camps.<id>.water: a well dug in the wadi bed below the camp, or the stream's
##           edge), set on the lowest ground the host has within 150 m of the baked point, with its stone ring; the water
##           party's rounds, morning (06:00-08:30) and evening (16:30-19:00): the band's donkeys (the rigged donkey of
##           data/vehicles/fauna_rigged.glb, through KratorCaravanSpawner) led down in a file, held at the well while the
##           skins are filled, led back; as many rounds as the day's water needs (`living.water.trips`)
##   FUEL    the children out on the pasture in the afternoon (14:00-17:30), each on its own beat a hash of the band, the
##           day and the child gives: out, stooping for dung and brush, back to the hearth carrying
##   GRASS   the pasture eaten down round the camp: the eaten disc grows from the camp outward as the standing share falls
##           (bands.pasture_at), handed to the region's grass as `graze_discs` (catch_bowl_grass.gd: cropped short there)
## Every place is a pure function of the band, the camp and the year's minute. People are drawn by band_people.gd from
## `water_walkers` and `fuel_walkers`; the donkeys and the well here.
const WALK_M_MIN := 72.0        # a loaded donkey's walk, 4.3 km/h
const FILL_MIN := 10.0
const GAP_MIN := 5.0
const CHILD_M_MIN := 60.0
const GRAZE_R := 1500.0         # the herd's day out and back (bake_bands.js FORAGE: 707 ha)

var bands: Node3D = null
var spawner: KratorCaravanSpawner = null
var stats := {"donkeys": 0, "well": 0, "discs": 0, "water_active": 0}
var _donkeys: Array = []
var _well: Node3D = null
var _well_key := ""
var _wp_cache := {}
var _disc_sig := ""


func setup(p_bands: Node3D) -> void:
	bands = p_bands


func _h(a: int, b: int) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ 0x51A3C7E
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


## the camp's water point on the host's ground: the lowest of the baked point and two rings round it
func water_point(b: Dictionary, c: Dictionary) -> Vector2:
	var key := "%d|%s" % [int(b["i"]), str(c["id"])]
	if _wp_cache.has(key):
		return _wp_cache[key]
	var w: Dictionary = c["water"]
	var best := Vector2(float(w["x"]), float(w["z"]))
	var lo: float = float(bands.host.call("height_at", best.x, best.y))
	for ring: float in [60.0, 150.0]:
		for k in range(12):
			var p := Vector2(float(w["x"]), float(w["z"])) + Vector2(cos(TAU * k / 12.0), sin(TAU * k / 12.0)) * ring
			var y: float = float(bands.host.call("height_at", p.x, p.y))
			if y < lo - 0.3:
				lo = y
				best = p
	_wp_cache[key] = best
	return best


## the water party at minute-of-day m: {active, phase: out | fill | back, s: metres from the camp along the way, d: the way's length}
func water_state(b: Dictionary, c: Dictionary, m: float) -> Dictionary:
	var L: Dictionary = (b["living"] as Dictionary)["water"]
	var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
	var d := hc.distance_to(water_point(b, c))
	var leg := d / WALK_M_MIN
	var round := 2.0 * leg + FILL_MIN
	var trips: int = int(L["trips"])
	var wins: Array = L["windows"]
	var per_win := [int(ceil(float(trips) / 2.0)), trips / 2]
	for wi in range(2):
		var t0 := float(wins[wi][0]) * 60.0
		for j in range(int(per_win[wi])):
			var a := t0 + float(j) * (round + GAP_MIN)
			if m >= a and m < a + round:
				var u := m - a
				if u < leg:
					return {"active": true, "phase": "out", "s": u * WALK_M_MIN, "d": d, "round": j}
				if u < leg + FILL_MIN:
					return {"active": true, "phase": "fill", "s": d, "d": d, "round": j, "f": (u - leg) / FILL_MIN}
				return {"active": true, "phase": "back", "s": d - (u - leg - FILL_MIN) * WALK_M_MIN, "d": d, "round": j}
	return {"active": false, "phase": "", "s": 0.0, "d": d}


## where the file's k-th place is (k 0 the leader; the donkeys 1.., a walker behind): {pos, yaw, moving}
func water_place(b: Dictionary, c: Dictionary, st: Dictionary, k: int) -> Dictionary:
	var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
	var wp := water_point(b, c)
	var dir := (wp - hc).normalized()
	var side := Vector2(dir.y, -dir.x)
	var d: float = float(st["d"])
	if str(st["phase"]) == "fill":
		# round the well: the leader at the well head, the donkeys standing in a fan below it
		if k == 0:
			# at the rim, facing the shaft, hauling (the clip draw_water: hands from knee height, feet planted)
			return {"pos": wp - dir * 0.8, "yaw": atan2(dir.x, dir.y), "moving": false}
		var a := -0.9 + 0.45 * float(k)
		var p := wp - dir * (2.4 + 1.1 * float(k % 2)) + side * (sin(a) * 4.0)
		return {"pos": p, "yaw": atan2(dir.x, dir.y), "moving": false}
	var back: bool = str(st["phase"]) == "back"
	var s: float = float(st["s"]) + (float(k) * 2.6 if back else -float(k) * 2.6)
	s = clampf(s, 0.0, d)
	var way := (-dir) if back else dir
	return {"pos": hc + dir * s, "yaw": atan2(way.x, way.y), "moving": true}


## the fuel gatherers' places at minute-of-day m on year day `day`: [{pos, yaw, moving, clip}], `clip` what they do there or go in
func fuel_walkers(b: Dictionary, c: Dictionary, m: float, day: int) -> Array:
	var out: Array = []
	var F: Dictionary = (b["living"] as Dictionary)["fuel"]
	var t0 := float(F["window"][0]) * 60.0
	var t1 := float(F["window"][1]) * 60.0
	if m < t0 or m >= t1:
		return out
	var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
	var bi: int = int(b["i"])
	for k in range(mini(6, int(F["gatherers"]))):
		var ang := TAU * _h(bi * 1000 + day, k)
		var r := 160.0 + 260.0 * _h(bi * 1000 + day, k + 50)
		var site := hc + Vector2(cos(ang), sin(ang)) * r
		var leg := r / CHILD_M_MIN
		var u := m - t0
		if u < leg:
			var p := hc.lerp(site, u / leg)
			out.append({"pos": p, "yaw": atan2(site.x - hc.x, site.y - hc.y), "moving": true})
		elif m >= t1 - leg:
			var f := (m - (t1 - leg)) / leg
			out.append({"pos": site.lerp(hc, f), "yaw": atan2(hc.x - site.x, hc.y - site.y), "moving": true, "clip": "walk_carry"})
		else:
			# on the beat: a few steps, then a stoop, on a half-minute round
			var sec := (u - leg) * 60.0
			var step := int(sec / 30.0)
			var ph := fposmod(sec, 30.0) / 30.0
			var a0 := site + Vector2(cos(TAU * _h(k, step)), sin(TAU * _h(k, step))) * 14.0 * _h(k + 9, step)
			var a1 := site + Vector2(cos(TAU * _h(k, step + 1)), sin(TAU * _h(k, step + 1))) * 14.0 * _h(k + 9, step + 1)
			if ph < 0.6:
				out.append({"pos": a0.lerp(a1, ph / 0.6), "yaw": atan2(a1.x - a0.x, a1.y - a0.y), "moving": true})
			else:
				out.append({"pos": a1, "yaw": atan2(a1.x - a0.x, a1.y - a0.y), "moving": false, "clip": "pick_up"})
	return out


# --------------------------------------------------------------------------------------------------------------- drawn
## the well and the donkeys for the camp the band is at (called on the bands' quarter-second refresh)
func show_band(b: Dictionary, s: Dictionary) -> void:
	var o: Dictionary = s["op"]
	if not o.has("camp") or str(o["op"]) != "camped":
		_hide_donkeys()
		_set_well(b, {} if not o.has("camp") else (b["camps"] as Dictionary)[o["camp"]])
		return
	var c: Dictionary = (b["camps"] as Dictionary)[o["camp"]]
	_set_well(b, c)
	_ensure_donkeys(int(((b["living"] as Dictionary)["water"] as Dictionary)["donkeys"]))


## the donkeys' places each frame: on the water round, else tethered by the supply tent's side of the hearth
func step(dt: float, b: Dictionary, s: Dictionary) -> void:
	var o: Dictionary = s["op"]
	if _donkeys.is_empty() or not o.has("camp") or str(o["op"]) != "camped":
		return
	var c: Dictionary = (b["camps"] as Dictionary)[o["camp"]]
	var m := fposmod(float(s["t"]), 1440.0)
	var st := water_state(b, c, m)
	stats["water_active"] = 1 if bool(st["active"]) else 0
	var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
	for k in range(_donkeys.size()):
		var rig: Dictionary = _donkeys[k]
		var root := rig["root"] as Node3D
		var q: Dictionary
		if bool(st["active"]):
			q = water_place(b, c, st, k + 1)
		else:
			var a := 2.4 + 0.5 * float(k)
			q = {"pos": hc + Vector2(cos(a), sin(a)) * (float(c["R"]) + 9.0), "yaw": a + 1.2, "moving": false}
		var p: Vector2 = q["pos"]
		root.visible = true
		root.position = Vector3(p.x, float(bands.host.call("height_at", p.x, p.y)), p.y)
		root.rotation.y = float(q["yaw"])
		var ap := rig.get("anim_player") as AnimationPlayer
		if ap != null:
			var clip: String = str(rig["move_clip"]) if bool(q["moving"]) else str(rig["idle_clip"])
			if str(rig.get("current_clip", "")) != clip and ap.has_animation(clip):
				ap.play(clip, 0.2)
				rig["current_clip"] = clip
			ap.advance(dt)


func clear() -> void:
	_hide_donkeys()
	_set_well({}, {})


func _hide_donkeys() -> void:
	for rig_v: Variant in _donkeys:
		((rig_v as Dictionary)["root"] as Node3D).visible = false
	stats["water_active"] = 0


func _ensure_donkeys(n: int) -> void:
	if _donkeys.size() >= n:
		return
	if spawner == null:
		spawner = KratorCaravanSpawner.make() as KratorCaravanSpawner
		spawner.name = "Donkeys"
		add_child(spawner)
	while _donkeys.size() < n:
		var rig: Dictionary = spawner.spawn_fauna("donkey")
		if rig.is_empty():
			break
		var root := rig["root"] as Node3D
		if root.get_parent() == null:
			spawner.add_child(root)
		_donkeys.append(rig)
	stats["donkeys"] = _donkeys.size()


## the well head at the camp's water point: a ring of dry-laid stone, a hide cover over half of it, two forked posts and a
## cross pole for the rope (no open water drawn: the shaft is covered). A stream's edge gets no well
func _set_well(b: Dictionary, c: Dictionary) -> void:
	var key := "" if c.is_empty() else "%d|%s" % [int(b["i"]), str(c["id"])]
	if key == _well_key:
		return
	_well_key = key
	if _well != null:
		_well.queue_free()
		_well = null
	stats["well"] = 0
	if c.is_empty() or str((c["water"] as Dictionary)["kind"]) != "well":
		return
	var wp := water_point(b, c)
	_well = Node3D.new()
	_well.name = "Well"
	_well.position = Vector3(wp.x, float(bands.host.call("height_at", wp.x, wp.y)), wp.y)
	add_child(_well)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.36, 0.31, 0.25).srgb_to_linear()
	stone.roughness = 0.95
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.30, 0.21, 0.13).srgb_to_linear()
	wood.roughness = 0.9
	var hide := StandardMaterial3D.new()
	hide.albedo_color = Color(0.42, 0.33, 0.24).srgb_to_linear()
	hide.roughness = 0.85
	# the ring: fourteen stones, each its own size by a hash
	for k in range(14):
		var a := TAU * float(k) / 14.0
		var bm := BoxMesh.new()
		bm.size = Vector3(0.36 + 0.14 * _h(k, 1), 0.42 + 0.2 * _h(k, 2), 0.3 + 0.1 * _h(k, 3))
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = stone
		mi.position = Vector3(cos(a) * 0.95, bm.size.y * 0.5 - 0.08, sin(a) * 0.95)
		mi.rotation = Vector3(0.08 * (_h(k, 4) - 0.5), -a + PI * 0.5, 0.08 * (_h(k, 5) - 0.5))
		_well.add_child(mi)
	var cov := CylinderMesh.new()
	cov.top_radius = 0.92
	cov.bottom_radius = 0.92
	cov.height = 0.05
	cov.radial_segments = 14
	var cmi := MeshInstance3D.new()
	cmi.mesh = cov
	cmi.material_override = hide
	cmi.position = Vector3(0.0, 0.5, 0.0)
	_well.add_child(cmi)
	for sx: float in [-1.25, 1.25]:
		var post := CylinderMesh.new()
		post.top_radius = 0.05
		post.bottom_radius = 0.07
		post.height = 2.1
		var pmi := MeshInstance3D.new()
		pmi.mesh = post
		pmi.material_override = wood
		pmi.position = Vector3(sx, 1.0, 0.0)
		_well.add_child(pmi)
	var bar := CylinderMesh.new()
	bar.top_radius = 0.045
	bar.bottom_radius = 0.045
	bar.height = 2.8
	var bmi := MeshInstance3D.new()
	bmi.mesh = bar
	bmi.material_override = wood
	bmi.position = Vector3(0.0, 2.0, 0.0)
	bmi.rotation = Vector3(0.0, 0.0, PI * 0.5)
	_well.add_child(bmi)
	stats["well"] = 1


## every camp's eaten disc handed to the region's grass (a new array each time: the grass reads its snapshot on a worker);
## the grass rebuilt when a disc near the camera changed by ten metres
func update_grass(t: float, cam_pos: Vector3) -> void:
	var gr: Node = bands.host.get("grass") if "grass" in bands.host else null
	if gr == null:
		return
	var discs: Array = []
	var sig := ""
	var near := false
	for b_v: Variant in bands.bands:
		var b: Dictionary = b_v
		for cid: String in (b["camps"] as Dictionary):
			var g: float = bands.pasture_at(b, cid, t)
			if g > 0.985:
				continue
			var c: Dictionary = (b["camps"] as Dictionary)[cid]
			var r := snappedf(GRAZE_R * sqrt(1.0 - g), 10.0)
			discs.append(Vector3(float(c["x"]), float(c["z"]), r))
			sig += "%d%s:%d," % [int(b["i"]), cid, int(r)]
			if Vector2(cam_pos.x - float(c["x"]), cam_pos.z - float(c["z"])).length() < r + 120.0:
				near = true
	stats["discs"] = discs.size()
	if sig == _disc_sig:
		return
	_disc_sig = sig
	var snap: Dictionary = gr.get("_snap_static")
	if snap.is_empty():
		return
	snap["graze_discs"] = discs
	if near:
		gr.call("rebuild_now", cam_pos)
