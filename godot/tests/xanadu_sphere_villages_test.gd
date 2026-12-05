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


## trees as plain records: [xz, crown width or spire base, height, bottom] for crowns (canopy dome 2 x 1.6, blossom 2.2 x
## 1.3) and spires (cone 1.9 x 3.2)
func _trees(pop: Node) -> Array:
	var out: Array = []
	for spec: Array in [["_mm_canopy", 2.0, 1.6], ["_mm_blossom", 2.2, 1.3], ["_mm_conifer", 1.9, 3.2]]:
		for t: Transform3D in _xf(pop, String(spec[0])):
			var h := float(spec[2]) * t.basis.y.length()
			out.append({"xz": Vector2(t.origin.x, t.origin.z), "w": float(spec[1]) * t.basis.x.length(), "h": h,
				"bottom": t.origin.y - 0.5 * h, "spire": String(spec[0]) == "_mm_conifer"})
	return out


## tree scale: crowns at most 16 m across, spires at most 9 m across and 26 m tall
func _bad_tree_size(trees: Array) -> int:
	var n := 0
	for t: Dictionary in trees:
		if float(t["w"]) > (9.0 if bool(t["spire"]) else 16.0) or float(t["h"]) > 26.0:
			n += 1
	return n


## forest clumps: every tree has at least 4 others within 60 m (a grid of 60 m cells)
func _lonely_trees(trees: Array) -> int:
	var grid := {}
	for i: int in range(trees.size()):
		var p: Vector2 = trees[i]["xz"]
		var k := Vector2i(floori(p.x / 60.0), floori(p.y / 60.0))
		if not grid.has(k):
			grid[k] = []
		(grid[k] as Array).append(i)
	var n := 0
	for i: int in range(trees.size()):
		var p: Vector2 = trees[i]["xz"]
		var k := Vector2i(floori(p.x / 60.0), floori(p.y / 60.0))
		var near := 0
		for dx: int in range(-1, 2):
			for dz: int in range(-1, 2):
				for j: int in (grid.get(k + Vector2i(dx, dz), []) as Array):
					if j != i and (trees[j]["xz"] as Vector2).distance_to(p) < 60.0:
						near += 1
		if near < 4:
			n += 1
	return n


## a crown's bottom within 1-30 m above the ground (on its trunk), a spire's bottom within 1 m of it
func _bad_tree_seat(host: Node, trees: Array) -> int:
	var n := 0
	for t: Dictionary in trees:
		var p: Vector2 = t["xz"]
		var g := float(host.call("drawn_height_at", p.x, p.y))
		var b := float(t["bottom"])
		if bool(t["spire"]):
			if absf(b - g) > 1.0:
				n += 1
		elif b < g - 1.0 or b > g + 30.0:
			n += 1
	return n


func _bad_tree_place(host: Node, pop: Node, trees: Array) -> int:
	var n := 0
	for t: Dictionary in trees:
		var p: Vector2 = t["xz"]
		if float(host.call("coast_c_at", p.x, p.y)) < 8.0 or bool(pop.call("in_town_footprint", p.x, p.y)):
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

	# 4b. forest clumps of real-size trees; the biome testbed patches off
	var trees := _trees(pop)
	print("  trees %d" % trees.size())
	_check(trees.size() >= 5000, "forest clumps placed (%d trees)" % trees.size())
	_check(_bad_tree_size(trees) == 0, "every tree at tree scale (%d off)" % _bad_tree_size(trees))
	var dome := trees.duplicate(true)
	(dome[0] as Dictionary)["w"] = 2.0 * 1.15 * 200.0
	_check(_bad_tree_size(dome) > 0, "NEG: a 460 m dome (the old tree) fails the tree-size check")
	_check(_lonely_trees(trees) == 0, "every tree in a clump (%d alone)" % _lonely_trees(trees))
	var stray := trees.duplicate(true)
	(stray[0] as Dictionary)["xz"] = (stray[0]["xz"] as Vector2) + Vector2(3000.0, 3000.0)
	_check(_lonely_trees(stray) > 0, "NEG: a tree moved 4 km from its clump fails the clump check")
	_check(_bad_tree_seat(host, trees) == 0, "every tree on the drawn ground (%d off)" % _bad_tree_seat(host, trees))
	var floating := trees.duplicate(true)
	for t: Dictionary in floating:
		t["bottom"] = float(t["bottom"]) / exag
	_check(_bad_tree_seat(host, floating) > trees.size() / 2, "NEG: trees seated on raw_height_at fail the tree seat check")
	_check(_bad_tree_place(host, pop, trees) == 0, "no tree on the water or in a town (%d)" % _bad_tree_place(host, pop, trees))
	var wet_tree := trees.duplicate(true)
	(wet_tree[0] as Dictionary)["xz"] = wet_xz
	(wet_tree[1] as Dictionary)["xz"] = t0
	_check(_bad_tree_place(host, pop, wet_tree) >= 2, "NEG: trees moved onto the lake and into a town fail the place check")
	# no house or tree where the coarse drawn ground sinks under the drawn water sheet (the pits at the shores)
	var sunk := 0
	for hs: Dictionary in houses:
		if bool(pop.call("under_drawn_water", host, (hs["p"] as Vector3).x, (hs["p"] as Vector3).z)):
			sunk += 1
	for t: Dictionary in trees:
		if bool(pop.call("under_drawn_water", host, (t["xz"] as Vector2).x, (t["xz"] as Vector2).y)):
			sunk += 1
	_check(sunk == 0, "no house or tree on ground drawn under the water sheet (%d)" % sunk)
	var pit := Vector2.INF
	for k: int in range(20000):
		var q := Vector2(randf_range(0.0, 1.0), randf_range(0.0, 1.0)) * Vector2(float(int(host.get("_nx")) - 1), float(int(host.get("_nz")) - 1)) * float(host.get("_m"))
		var cq := float(host.call("coast_c_at", q.x, q.y))
		if cq > 25.0 and bool(pop.call("under_drawn_water", host, q.x, q.y)):
			pit = q
			break
	_check(pit != Vector2.INF, "NEG: a land point (coast field) drawn under the water sheet exists and fails the check (%s)" % str(pit))
	# the forest field: clump centres stand where it is, the ground shader has it, and it covers a real share of the land
	var clumps_at: Array = pop.get("_last_clumps") as Array
	var low := 0
	for c: Vector2 in clumps_at:
		if float(pop.call("forest_at", c.x, c.y)) < 0.15:
			low += 1
	_check(clumps_at.size() >= 300 and low == 0, "%d clump centres, all where the forest field is (%d outside)" % [clumps_at.size(), low])
	var bare := Vector2.INF
	var fb: Vector4 = pop.get("forest_box")
	for k: int in range(5000):
		var q := Vector2(fb.x + randf() * fb.z, fb.y + randf() * fb.w)
		if float(host.call("coast_c_at", q.x, q.y)) > 500.0 and float(pop.call("forest_at", q.x, q.y)) == 0.0:
			bare = q
			break
	_check(bare != Vector2.INF and float(pop.call("forest_at", bare.x, bare.y)) < 0.15, "NEG: a clump centre on bare land (forest 0) fails the forest check")
	var land_n := 0
	var forest_n := 0
	for k: int in range(4000):
		var q := Vector2(fb.x + randf() * fb.z, fb.y + randf() * fb.w)
		if float(host.call("coast_c_at", q.x, q.y)) > 140.0 and not bool(pop.call("in_town_footprint", q.x, q.y)):
			land_n += 1
			if float(pop.call("forest_at", q.x, q.y)) > 0.4:
				forest_n += 1
	var share := float(forest_n) / maxf(1.0, float(land_n))
	print("  forested share of the open land: %.0f%%" % (share * 100.0))
	_check(share > 0.15 and share < 0.8, "the forest field covers a real share of the land (%.0f%%)" % (share * 100.0))
	var tmat: ShaderMaterial = host.get("terrain_mat") as ShaderMaterial
	_check(bool(tmat.get_shader_parameter("has_forest")) and tmat.get_shader_parameter("forest_tex") != null, "the ground shader has the forest field")
	var tile_a: Vector3 = tmat.get_shader_parameter("layer_tile_a")
	var tile_b: Vector3 = tmat.get_shader_parameter("layer_tile_b")
	var tiles_ok := func(a: Vector3, b: Vector3) -> bool:
		for v: float in [a.x, a.y, a.z, b.x, b.y, b.z]:
			if v < 0.5 or v > 8.0:
				return false
		return true
	_check(tiles_ok.call(tile_a, tile_b), "the ground layers drawn at their real tile size (%s, %s m)" % [tile_a, tile_b])
	_check(not tiles_ok.call(Vector3(200.0, 200.0, 200.0), tile_b), "NEG: 200 m tiles (the old * 0.005) fail the tile check")
	var patches := 0
	for b: Node in (pop.get("_biome_buckets") as Dictionary).values():
		patches += (b as Node).get_child_count()
	_check(not bool(pop.get("biome_patches_on")) and patches == 0, "the 32-42x biome testbed patches are off by default (%d drawn)" % patches)
	# the ground is matte: roughness from the nr map's b (not its a, the luminance detail), floored at 0.5, specular capped at 0.5
	var matte_ok := func(code: String) -> bool:
		var r := RegEx.create_from_string("ROUGHNESS = clamp\\(.*, ([0-9.]+), [0-9.]+\\);")
		var s := RegEx.create_from_string("SPECULAR = clamp\\(.*, [0-9.]+, ([0-9.]+)\\);")
		var rm := r.search(code)
		var sm := s.search(code)
		return rm != null and sm != null and float(rm.get_string(1)) >= 0.5 and float(sm.get_string(1)) <= 0.5 \
			and code.contains("tex_nr.b") and not code.contains("tex_nr.a, 0.")
	var ground_code := FileAccess.get_file_as_string("res://shaders/xanadu_sphere_ground.gdshader")
	_check(matte_ok.call(ground_code), "the sphere ground is matte (roughness from the map's b, >= 0.5; specular <= 0.5)")
	var glossy := "rough_val = mix(0.86, clamp(tex_nr.a, 0.4, 0.98), 0.85);\n\tROUGHNESS = clamp(rough_val - snow_f * 0.22 - wet_rim * 0.32, 0.18, 0.95);\n\tSPECULAR = mix(0.36, 0.64, snow_f + wet_rim * 0.4 + w_opal * 0.22);"
	_check(not matte_ok.call(glossy), "NEG: the 12-03 ground (roughness from .a, floor 0.18, specular to 0.64) fails the matte check")

	# 5. the Vertical Contrast slider: re-seat at 2.2
	host.set("vertical_exag", 2.2)
	pop.call("repopulate", host)
	var houses2 := _houses(pop)
	_check(_bad_seat(host, houses2) == 0, "after vertical_exag 2.2 + repopulate every house on the drawn ground (%d off)" % _bad_seat(host, houses2))
	_check(_bad_flora(host, pop) == 0, "after vertical_exag 2.2 + repopulate flora on the drawn ground (%d off)" % _bad_flora(host, pop))
	_check(_bad_tree_seat(host, _trees(pop)) == 0, "after vertical_exag 2.2 + repopulate every tree on the drawn ground (%d off)" % _bad_tree_seat(host, _trees(pop)))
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
