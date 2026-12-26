extends SceneTree
## THE RANGES' SHADE FOR WHAT THE ENGINE LIGHTS (krator/khorizon_sheet.gd), on the drawn land.
##   godot --headless --path godot --script res://tests/xanadu_shade_sheet_test.gd -- --drawn
## The sheet shades a man on the floor of a valley that the ranges shade; it shades nothing that has any sun to speak of, on flats, scarps and passes,
## with the sun low and high; it lies between the land and the sun; at noon there is none. Each with its negative.
const Region := preload("res://krator/xa_region_ground.gd")
const LandShape := preload("res://krator/land_shape.gd")
const March := preload("res://krator/khorizon_march.gd")
const Sheet := preload("res://krator/khorizon_sheet.gd")

## places in the sphere's metres: a valley's floor, a pass, a scarp's foot, a rim, a gentle basin
const PLACES := {"opal": Vector2(-216608, -49888), "twins": Vector2(-221408, -71648), "high rift": Vector2(-162656, -53344), "oidong": Vector2(-211808, -57248),
	"a trail": Vector2(-235234, -64444)}
const FULL := 0.02
var fails := 0
var passes := 0
var region: RefCounted
var march: Node


func ok(nm: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), nm, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run()


static func toward(az: float, alt: float) -> Vector3:
	return Vector3(sin(deg_to_rad(az)) * cos(deg_to_rad(alt)), sin(deg_to_rad(alt)), -cos(deg_to_rad(az)) * cos(deg_to_rad(alt)))


## how high the ranges stand over a place that way, in degrees
func _skyline(at: Vector2, az: float) -> float:
	var p := Vector3(at.x, float(region.call("height_at", at.x, at.y)), at.y)
	var lo := 0.5
	var hi := 60.0
	for i in 12:
		var a := 0.5 * (lo + hi)
		if float(march.call("shade_at", p, toward(az, a))) < 0.5:
			lo = a
		else:
			hi = a
	return hi


## what the sheet leaves of the sun at a point under it, as the shader has it from its corners: 1 where none lies
func _left(r: Dictionary, S: Dictionary, x: float, z: float) -> float:
	if (r["idx"] as PackedInt32Array).is_empty():
		return 1.0
	var fx: float = (x - float(S["x0"])) / Sheet.CELL
	var fz: float = (z - float(S["z0"])) / Sheet.CELL
	var i := floori(fx)
	var j := floori(fz)
	var w: int = S["w"]
	if i < 0 or j < 0 or i >= w - 1 or j >= w - 1 or not (S["cells"] as Dictionary).has(j * w + i):
		return 1.0
	var L: PackedFloat32Array = S["left"]
	var u := fx - i
	var v := fz - j
	var k := j * w + i
	if u + v <= 1.0:
		return L[k] + (L[k + 1] - L[k]) * u + (L[k + w] - L[k]) * v
	return L[k + w + 1] + (L[k + w] - L[k + w + 1]) * (1.0 - u) + (L[k + 1] - L[k + w + 1]) * (1.0 - v)


## the corners' shade as the shader works it out, and which cells were laid
func _corners(r: Dictionary, to: Vector3) -> Dictionary:
	var verts: PackedVector3Array = r["verts"]
	var over: PackedVector2Array = r["over"]
	var mid: Vector3 = r["mid"]
	var w := roundi(sqrt(float(verts.size())))
	var L := PackedFloat32Array()
	L.resize(verts.size())
	for k in verts.size():
		L[k] = march.call("shade_at", verts[k] + mid + Vector3(0.0, over[k].x, 0.0), to)
	var cells := {}
	var idx: PackedInt32Array = r["idx"]
	for q in range(0, idx.size(), 6):
		cells[idx[q]] = true
	return {"left": L, "cells": cells, "w": w, "x0": verts[0].x + mid.x, "z0": verts[0].z + mid.z}


func _run() -> void:
	await process_frame
	var anchor := Node3D.new()
	root.add_child(anchor)
	region = Region.new()
	region.set("anchor", anchor)
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  no drawn land here")
		quit(1)
		return
	region.call("set_land_shape", LandShape.make(region, "res://data/xanadu-sphere/stands.json"))
	march = March.new()
	root.add_child(march)
	march.call("setup", region)
	var rng := RandomNumberGenerator.new()
	rng.seed = 90226

	# the shade on the processor is the shader's own
	var inc := FileAccess.get_file_as_string("res://shaders/lib/klight_horizon.gdshaderinc")
	ok("the shade worked out here has the shader's numbers", inc.contains("klight_horizon_from(wp, 256.0, 22)") and inc.contains("d *= 1.28;")
		and inc.contains("0.027 * (1.0 + min(sun_tan * sun_tan, 4.0))") and inc.contains("sun_tan > 1.2"))

	var worst := 0.0
	var worst_at := ""
	var worst_bare := 0.0
	var full := 0
	var kept := 0
	var laid := 0
	var ms := 0.0
	var sheets := 0
	var valley := {}
	for nm: String in PLACES:
		var at: Vector2 = region.call("sphere_to_scene", PLACES[nm].x, PLACES[nm].y)
		var suns := [[350.0, 28.9]]
		for q in 6:                     # and suns that just look over the ranges there, so the shade's own edge lies across the place
			suns.append([q * 60.0 + 15.0, clampf(_skyline(at, q * 60.0 + 15.0), 1.5, 45.0)])
		for sun: Array in suns:
			var to := toward(sun[0], sun[1])
			var s := Sheet.new()
			s.march = march
			var r: Dictionary = s.lay(at, to, 360.0)
			ms += float(r["stats"]["ms"])
			sheets += 1
			laid += int(r["stats"]["cells"])
			var S := _corners(r, to) if r.has("verts") else {}
			for q in 120:
				var x := at.x + rng.randf_range(-330.0, 330.0)
				var z := at.y + rng.randf_range(-330.0, 330.0)
				var y := float(region.call("height_at", x, z))
				var sun_here := float(march.call("shade_at", Vector3(x, y, z), to))
				var left := _left(r, S, x, z)
				if sun_here < 0.004:
					full += 1
					kept += 1 if left <= FULL else 0
				if left <= FULL and sun_here > worst:
					worst = sun_here
					worst_at = "%s, sun %s" % [nm, sun]
				# (a sheet at the land's own height and solid from half shade on would cut across the light)
				if left <= 0.5:
					worst_bare = maxf(worst_bare, sun_here)
			if nm == "opal" and sun[1] == 28.9:
				valley = {"r": r, "S": S, "at": at, "to": to}
			s.free()
	ok("it shades nothing that has any sun to speak of", worst < 0.03, "%.3f of the sun at the worst of %d points, %s; %d cells of %d sheets" % [worst, sheets * 120, worst_at, laid, sheets])
	ok("negative: solid from half shade on it would cut across the light", worst_bare > 0.1, "%.2f" % worst_bare)
	# (most of these suns just look over the ranges, and on a steep slope it keeps well inside the shade's edge)
	ok("where the ranges' shade is full it is there", full > 100 and kept > 0.7 * full, "%d of %d points" % [kept, full])
	ok("laid by a worker in the time of a few frames", ms / sheets < 400.0, "%.0f ms a sheet" % (ms / sheets))

	# it lies toward the sun, over whatever stands
	var V: PackedVector3Array = valley["r"].get("verts", PackedVector3Array())
	var gap := INF
	var mid: Vector3 = valley["r"].get("mid", Vector3.ZERO)
	for k in range(0, V.size(), 7):
		var p := V[k] + mid + (valley["to"] as Vector3) * 500.0
		gap = minf(gap, p.y - float(region.call("height_at", p.x, p.z)))
	ok("it lies over whatever stands", V.size() > 0 and gap > 60.0, "%.0f m over the land at the least" % gap)

	# the node: laid as the eye comes, gone at noon
	var cam := Camera3D.new()
	root.add_child(cam)
	var at2: Vector2 = valley["at"]
	cam.position = Vector3(at2.x, float(region.call("height_at", at2.x, at2.y)) + 1.7, at2.y)
	var lamp := DirectionalLight3D.new()
	lamp.directional_shadow_max_distance = 320.0
	root.add_child(lamp)
	var s2 := Sheet.new()
	s2.march = march
	s2.cam = cam
	s2.sun = lamp
	anchor.add_child(s2)
	var dark := valley["to"] as Vector3
	# (toward a sun the valley's wall hides: the darkest of sixteen ways)
	var least := 2.0
	for q in 16:
		var t := toward(q * 22.5, 14.0)
		var v := float(march.call("shade_at", cam.position, t))
		if v < least:
			least = v
			dark = t
	lamp.look_at_from_position(Vector3.ZERO, -dark, Vector3.UP)
	await _laid(s2)
	ok("the sheet is there when the eye is in the shade", s2.visible and s2.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY and least < 0.02,
		"%s, %.3f of the sun at the eye" % [s2.stats, least])
	var box := s2.global_transform * s2.custom_aabb
	ok("and its box holds it where the shader puts it", box.has_point(cam.position + dark * 499.0) and box.has_point(cam.position))
	lamp.look_at_from_position(Vector3.ZERO, -toward(180.0, 62.0), Vector3.UP)
	await _laid(s2)
	ok("negative: none with the sun high", not s2.visible)
	print("\nTHE SHADE SHEET: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)


func _laid(s: MeshInstance3D) -> void:
	for i in 4:
		await process_frame
	s.call("settle")
	await process_frame
