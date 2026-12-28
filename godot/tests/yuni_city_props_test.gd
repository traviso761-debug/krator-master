extends SceneTree
## The Yuni city's props, streetlights and tame Stalkers (krator/yuni/*.gd, data/props/yuni, data/yuni/tame_stalkers.json;
## 2026-12-23), headless, each check with a negative beside it:
##   python tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tests/yuni_city_props_test.gd
##  - the props: every root in the manifest loads from its GLB, rests on y = 0 and carries its collider; the streetlights
##    bring their lamps (in the street-lamp group); the vehicles bring turnable wheels
##  - the streetlights: off by day, on at night, a dip shared by all when the Vault's load is high, the old lamps flicker
##  - the roster: twelve tame Stalkers, two armed (the Vault pair), each with a route and a cradle
##  - a tame Stalker: wakes from the cradle and walks its round post to post; halts for an intruder without a pass, lets a
##    handler by; an armed one raises the alarm, an unarmed one does not; goes home and charges when low; obeys the wand

const YuniProps := preload("res://krator/yuni/yuni_props.gd")
const YStreet := preload("res://krator/yuni/ystreetlights.gd")
const YTame := preload("res://krator/yuni/ytame_stalker.gd")

var fails := 0
var passes := 0
var _bad: Array = []


func ok(name: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  ", detail)


func _init() -> void:
	_props()
	_streetlights()
	_roster()
	_stalker()
	YuniProps.clear()
	print("yuni_city_props_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _min_y(n: Node3D) -> float:
	var lo := INF
	var all: Array = [n]
	all.append_array(n.find_children("*", "MeshInstance3D", true, false))
	for c in all:
		var mi := c as MeshInstance3D
		if mi == null:
			continue
		if mi.mesh == null:
			continue
		var ab := mi.mesh.get_aabb()
		var xf := Transform3D.IDENTITY if mi == n else mi.transform
		var p: Node = null if mi == n else mi.get_parent()
		while p != null and p != n and p is Node3D:
			xf = (p as Node3D).transform * xf
			p = p.get_parent()
		for i in 8:
			lo = minf(lo, (xf * ab.get_endpoint(i)).y)
	return lo


func _props() -> void:
	var man: Dictionary = YuniProps.manifest()
	var pieces: Dictionary = man.get("pieces", {})
	ok("manifest: pieces listed (%d)" % pieces.size(), pieces.size() >= 40, str(pieces.size()))
	var loaded := 0
	var grounded := 0
	var bodies := 0
	for root: String in pieces:
		var n: Node3D = YuniProps.instantiate(root, true)
		if n == null:
			continue
		loaded += 1
		var my := _min_y(n)
		if absf(my) < 0.01:
			grounded += 1
		elif _bad.size() < 6:
			_bad.append("%s %.3f" % [root, my])
		if not n.find_children("Body", "StaticBody3D", true, false).is_empty():
			bodies += 1
		n.free()
	ok("props: every root loads (%d/%d)" % [loaded, pieces.size()], loaded == pieces.size())
	ok("props: every root rests on y = 0 (%d)" % grounded, grounded == loaded, "%d of %d %s" % [grounded, loaded, str(_bad)])
	ok("props: every root has its collider (%d)" % bodies, bodies == loaded)
	var lamp: Node3D = YuniProps.instantiate("st_streetlight__v0", true)
	var lamps := lamp.find_children("Lamp*", "OmniLight3D", true, false)
	ok("streetlight: brings its lamp in the street-lamp group", lamps.size() == 1 and (lamps[0] as Node).is_in_group(YuniProps.LAMP_GROUP))
	lamp.free()
	var bench: Node3D = YuniProps.instantiate("st_tile_bench__v0", true)
	ok("negative: a bench brings no lamp", bench.find_children("Lamp*", "OmniLight3D", true, false).is_empty())
	bench.free()
	var hauler: Node3D = YuniProps.instantiate("vc_ore_hauler__v0", false)
	var wheels := hauler.find_children("Wheel_*", "", true, false)
	ok("vehicle: the ore hauler has six turnable wheels", wheels.size() == 6, str(wheels.size()))
	hauler.free()
	ok("negative: an unknown root is null", YuniProps.instantiate("no_such__v0") == null)


func _streetlights() -> void:
	ok("streetlights: off at noon", YStreet.level(12.0, 0.4, 0.0, 0.5) == 0.0)
	ok("streetlights: on at night", YStreet.level(22.0, 0.4, 0.0, 0.5) == 1.0)
	var dipped := YStreet.level(22.0, 0.95, 0.0, 0.9)
	ok("streetlights: the grid dips under a high Vault load (%.2f)" % dipped, dipped < 0.8 and dipped > 0.3, str(dipped))
	var mn := 1.0
	var mn_new := 1.0
	for i in 600:
		mn = minf(mn, YStreet.level(22.0, 0.95, i * 0.05, 0.1))
		mn_new = minf(mn_new, YStreet.level(22.0, 0.95, i * 0.05, 0.9))
	ok("streetlights: an old lamp flickers under load (min %.2f)" % mn, mn < 0.2, str(mn))
	ok("negative: a newer lamp does not flicker (min %.2f)" % mn_new, mn_new > 0.3, str(mn_new))
	ok("negative: no dip at a light load", YStreet.level(22.0, 0.3, 1.0, 0.1) == 1.0)


func _roster() -> Array:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/yuni/tame_stalkers.json"))
	var units: Array = (d as Dictionary).get("units", []) if d is Dictionary else []
	var armed := 0
	var complete := 0
	for u: Dictionary in units:
		if bool(u.get("armed", false)):
			armed += 1
		if (u.get("route", []) as Array).size() >= 2 and (u.get("cradle", []) as Array).size() == 3:
			complete += 1
	ok("roster: twelve tame Stalkers", units.size() == 12, str(units.size()))
	ok("roster: two armed, the Vault pair", armed == 2)
	ok("roster: every one has a route and a cradle", complete == 12)
	return units


func _stalker() -> void:
	var rec := {"id": "ts_test", "rig": "st_blade", "armed": false, "cradle": [0, 0, -5],
				"route": [[0, 0, 0], [10, 0, 0], [10, 0, 10], [0, 0, 10]]}
	var s = YTame.new()
	s.setup(rec, false)
	s.stall_every = 1.0e9
	ok("stalker: starts in its cradle", s.state == YTame.S.CRADLED)
	s.wake()
	ok("stalker: wakes to patrol", s.state == YTame.S.PATROL)
	var legs_seen := {}
	for i in 3000:
		s.step(0.05)
		legs_seen[s.leg] = true
	ok("stalker: walks its round post to post (%d posts reached)" % legs_seen.size(), legs_seen.size() == 4, str(legs_seen))
	s.observe(s.position + Vector3(3, 0, 0), false)
	ok("stalker: halts for an intruder without a pass", s.state == YTame.S.HALT)
	var alarms := [0]
	s.alarm.connect(func(_a, _b): alarms[0] += 1)
	for i in 120:
		s.step(0.05)
	ok("negative: an unarmed one raises no alarm", alarms[0] == 0)
	s.observe(s.position + Vector3(30, 0, 0), false)
	ok("stalker: walks on when the intruder leaves", s.state == YTame.S.PATROL)
	s.observe(s.position + Vector3(2, 0, 0), true)
	ok("negative: a handler with a pass is let by", s.state == YTame.S.PATROL)
	var a = YTame.new()
	rec["armed"] = true
	a.setup(rec, false)
	a.wake()
	var al := [0]
	a.alarm.connect(func(_x, _y): al[0] += 1)
	a.observe(a.position + Vector3(2, 0, 0), false)
	for i in 120:
		a.step(0.05)
	ok("stalker: an armed one raises the alarm once", al[0] == 1, str(al[0]))
	s.charge = 0.1
	s.step(0.05)
	ok("stalker: goes home when low", s.state == YTame.S.RETURN)
	for i in 4000:
		s.step(0.05)
		if s.state == YTame.S.CRADLED:
			break
	ok("stalker: folds into its cradle", s.state == YTame.S.CRADLED and s.position.distance_to(Vector3(0, 0, -5)) < 0.3, str(s.position))
	var c0: float = s.charge
	for i in 200:
		s.step(0.5)
	ok("stalker: charges in the cradle (%.2f -> %.2f)" % [c0, s.charge], s.charge > c0 + 0.2)
	s.wake()
	s.command({"go": Vector3(-6, 0, -6)})
	for i in 400:
		s.step(0.05)
	ok("stalker: obeys the wand's go", s.position.distance_to(Vector3(-6, 0, -6)) < 0.3 and s.state == YTame.S.COMMAND, str(s.position))
	s.command({"release": true})
	ok("stalker: released back to its round", s.state == YTame.S.PATROL)
	s.free()
	a.free()
