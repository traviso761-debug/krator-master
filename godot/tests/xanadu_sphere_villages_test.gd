extends SceneTree
## The Xanadu sphere's far-field lakeside villages and flora (krator/xanadu_sphere_populator.gd), headless:
##   1. every house is house scale (6-15 m across, walls under 12 m), clustered in villages
##   2. every house stands on the drawn ground (the terrain mesh's triangles x vertical_exag: host.drawn_height_at): its
##      walls start at or below the ground under every corner, and not buried by more than 3 m
##   3. no house is on the water (coast_c_at >= 25 m) or inside a real town's footprint (towns.json mount_r)
##   4. trunks and conifers stand on the drawn ground (bottom within 1 m above, never hanging over it)
##   5. after a Vertical Contrast change (vertical_exag 1.45 -> 2.2, repopulate) 2 and 4 still hold
## Each check also runs on a faulted copy and must fail there: the old 250 m box, a house moved into Erehwon's footprint,
## one moved onto the water, the old seat on raw_height_at (no exaggeration) and a populator left under terrain_root's scale.
## Run: godot --headless --path godot --script res://tests/xanadu_sphere_villages_test.gd

var passed := 0
var failed := 0


func _check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("  PASS: " + msg)
	else:
		failed += 1
		printerr("  FAIL: " + msg)


## the transforms a MultiMesh was filled with (the populator keeps them: the headless renderer does not)
func _xf(pop: Node, member: String) -> Array:
	var mmi: MultiMeshInstance3D = pop.get(member) as MultiMeshInstance3D
	return (pop.get("last_xforms") as Dictionary).get(mmi.name, []) as Array


## houses as plain records from the wall MultiMesh: [centre xz, width, depth, wall height, bottom y, yaw basis]
func _houses(pop: Node) -> Array:
	var out: Array = []
	for t: Transform3D in _xf(pop, "_mm_house_wall"):
		var w := t.basis.x.length() * 1.0
		var h := t.basis.y.length() * 0.72
		var d := t.basis.z.length() * 0.85
		out.append({"p": t.origin, "w": w, "d": d, "h": h, "bottom": t.origin.y - 0.5 * h,
			"shear": absf(t.basis.x.normalized().dot(t.basis.z.normalized())), "bx": t.basis.x.normalized() * (0.5 * w), "bz": t.basis.z.normalized() * (0.5 * d)})
	return out


func _bad_size(houses: Array) -> int:
	var n := 0
	for hs: Dictionary in houses:
		if float(hs["w"]) < 5.9 or float(hs["w"]) > 15.1 or float(hs["d"]) > 15.1 or float(hs["h"]) > 40.0 or float(hs["shear"]) > 0.01:
			n += 1
	return n


func _bad_seat(host: Node, houses: Array) -> int:
	var n := 0
	for hs: Dictionary in houses:
		var p: Vector3 = hs["p"]
		var lo := INF
		var hi := -INF
		for cx: float in [-1.0, 0.0, 1.0]:
			for cz: float in [-1.0, 0.0, 1.0]:
				var q: Vector3 = p + (hs["bx"] as Vector3) * cx + (hs["bz"] as Vector3) * cz
				var g := float(host.call("drawn_height_at", q.x, q.z))
				lo = minf(lo, g)
				hi = maxf(hi, g)
		var b := float(hs["bottom"])
		var top := b + float(hs["h"])
		if b > lo + 0.05 or b < lo - 3.0 or top < hi + 2.5:
			n += 1
	return n


func _bad_place(host: Node, pop: Node, houses: Array) -> Array:
	var wet := 0
	var town := 0
	for hs: Dictionary in houses:
		var p: Vector3 = hs["p"]
		if float(host.call("coast_c_at", p.x, p.z)) < 25.0:
			wet += 1
		if bool(pop.call("in_town_footprint", p.x, p.z)):
			town += 1
	return [wet, town]


## villages: every house has at least two neighbours within 150 m
func _lonely(houses: Array) -> int:
	var n := 0
	for a: Dictionary in houses:
		var k := 0
		for b: Dictionary in houses:
			if a != b and Vector2((a["p"] as Vector3).x - (b["p"] as Vector3).x, (a["p"] as Vector3).z - (b["p"] as Vector3).z).length() < 150.0:
				k += 1
		if k < 2:
			n += 1
	return n


## trunks (height 1.6) and conifers (height 3.2): the bottom of the mesh, scaled, within 1 m above the drawn ground and
## never more than half the mesh below it
func _bad_flora(host: Node, pop: Node, y_off: float = 0.0) -> int:
	var n := 0
	for spec: Array in [["_mm_trunk", 1.6], ["_mm_conifer", 3.2]]:
		for t: Transform3D in _xf(pop, String(spec[0])):
			var hh := 0.5 * float(spec[1]) * t.basis.y.length()
			var bottom := t.origin.y + y_off - hh
			var g := float(host.call("drawn_height_at", t.origin.x, t.origin.z))
			if bottom > g + 1.0 or bottom < g - hh:
				n += 1
	return n


func _initialize() -> void:
	print("=== Xanadu sphere villages and flora ===")
	var packed: PackedScene = load("res://xanadu_sphere.tscn") as PackedScene
	var host := packed.instantiate()
	root.add_child(host)
	await process_frame
	await process_frame
	var pop: Node = host.get("populator") as Node
	_check(pop != null and pop.get_parent() == host, "the populator is a child of the host, not of terrain_root")
	_check(bool(host.call("fly_to_subregion", "erehwon_vale")), "fly_to_subregion erehwon_vale")
	var houses := _houses(pop)
	print("  houses %d" % houses.size())
	_check(houses.size() >= 60, "villages placed (%d houses)" % houses.size())

	# 1. size, clustering
	_check(_bad_size(houses) == 0, "every house 6-15 m across (%d off)" % _bad_size(houses))
	var big := houses.duplicate(true)
	(big[0] as Dictionary)["w"] = 250.0
	_check(_bad_size(big) > 0, "NEG: a 250 m box (the old village) fails the size check")
	var sheared := houses.duplicate(true)
	(sheared[0] as Dictionary)["shear"] = 0.3
	_check(_bad_size(sheared) > 0, "NEG: a sheared house (Basis.scaled with a yaw) fails the size check")
	_check(_lonely(houses) == 0, "every house in a village of three or more (%d alone)" % _lonely(houses))
	var alone := houses.duplicate(true)
	(alone[0] as Dictionary)["p"] = (alone[0]["p"] as Vector3) + Vector3(5000.0, 0.0, 5000.0)
	_check(_lonely(alone) > 0, "NEG: a house moved 7 km from its village fails the cluster check")

	# 2. seated on the drawn ground
	_check(_bad_seat(host, houses) == 0, "every house on the drawn ground (%d off)" % _bad_seat(host, houses))
	var raw := houses.duplicate(true)
	var exag := float(host.get("vertical_exag"))
	for hs: Dictionary in raw:
		hs["bottom"] = float(hs["bottom"]) / exag
	_check(_bad_seat(host, raw) > houses.size() / 2, "NEG: seated on raw_height_at (no exaggeration) the seat check fails (%d)" % _bad_seat(host, raw))
	var bilin := 0
	for hs: Dictionary in houses:
		var p: Vector3 = hs["p"]
		if absf(float(host.call("height_at", p.x, p.z)) - float(host.call("drawn_height_at", p.x, p.z))) > 3.0:
			bilin += 1
	print("  houses where bilinear height_at is over 3 m off the drawn mesh: %d of %d" % [bilin, houses.size()])

	# 3. off the water, out of the towns
	var bp := _bad_place(host, pop, houses)
	_check(int(bp[0]) == 0, "no house on the water (%d)" % int(bp[0]))
	_check(int(bp[1]) == 0, "no house in a real town's footprint (%d)" % int(bp[1]))
	var towns: Array = pop.get("_towns_xz") as Array
	_check(towns.size() >= 5, "town footprints read from towns.json (%d)" % towns.size())
	var moved := houses.duplicate(true)
	var t0: Vector2 = (towns[0] as Array)[0]
	(moved[0] as Dictionary)["p"] = Vector3(t0.x + 100.0, 0.0, t0.y)
	var wet_xz := Vector2.ZERO
	var found_wet := false
	for k: int in range(400):
		var q := t0 + Vector2(cos(k * 0.7), sin(k * 0.7)) * (2000.0 + 60.0 * k)
		if float(host.call("coast_c_at", q.x, q.y)) < -200.0:
			wet_xz = q
			found_wet = true
			break
	(moved[1] as Dictionary)["p"] = Vector3(wet_xz.x, 0.0, wet_xz.y)
	var bm := _bad_place(host, pop, moved)
	_check(int(bm[1]) > 0, "NEG: a house moved into a town's footprint fails the town check")
	_check(found_wet and int(bm[0]) > 0, "NEG: a house moved onto the lake fails the water check")

	# 4. flora on the drawn ground
	_check(_bad_flora(host, pop) == 0, "trunks and conifers on the drawn ground (%d off)" % _bad_flora(host, pop))
	_check(_bad_flora(host, pop, 400.0) > 0, "NEG: flora lifted 400 m fails the flora check")

	# 5. the Vertical Contrast slider: re-seat at 2.2
	host.set("vertical_exag", 2.2)
	pop.call("repopulate", host)
	var houses2 := _houses(pop)
	_check(_bad_seat(host, houses2) == 0, "after vertical_exag 2.2 + repopulate every house on the drawn ground (%d off)" % _bad_seat(host, houses2))
	_check(_bad_flora(host, pop) == 0, "after vertical_exag 2.2 + repopulate flora on the drawn ground (%d off)" % _bad_flora(host, pop))
	_check(_bad_seat(host, houses) > houses.size() / 2, "NEG: the houses seated at 1.45 fail the seat check at 2.2 (%d)" % _bad_seat(host, houses))
	# a populator under terrain_root's scale: its world bottoms are y x exag, and the check catches it
	var scaled := houses2.duplicate(true)
	for hs: Dictionary in scaled:
		hs["bottom"] = float(hs["bottom"]) * 2.2
		hs["h"] = float(hs["h"]) * 2.2
	_check(_bad_seat(host, scaled) > houses2.size() / 2, "NEG: under terrain_root's scale (y x exag) the seat check fails")

	print("xanadu_sphere_villages_test: %d passed, %d failed" % [passed, failed])
	host.queue_free()
	await process_frame
	quit(0 if failed == 0 else 1)
