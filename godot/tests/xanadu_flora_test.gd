extends SceneTree
## The Xanadu sphere's plants on the drawn world, headless (xanadu/xa_flora.gd under xanadu_open.gd; 01-FLORA-AIR-PLAN.md P2, P5):
##   & <godot> --headless --path godot --script res://tests/xanadu_flora_test.gd '--' --drawn
## Each check has a negative: a fault put in on purpose that the same check must catch.
##   - the library loads and the lattices place trees and floor clusters round the start (negative: an empty library dir loads nothing);
##   - no tree stands in the lake (negative: a tree moved onto Lake Erehwon's middle is caught);
##   - no tree or cluster in a town's core or on a trail's tread (negative: a tree put on a town's centre and on a trail point);
##   - every tree's foot is on the ground (within 1.5 m of height_at; negative: a tree lifted 4 m);
##   - the lattice is centred on the asked point in the scene frame, and the eye is the camera carried into it (negative: a point 1 km off).
## Looks are judged on GPU shots on the RTX lane, not here.

const REQUIRED := ["res://data/xanadu-drawn/index.json", "res://data/xanadu-flora/protos.json", "res://data/xanadu-flora/world.json",
	"res://xanadu_open.tscn"]
const FOOT_TOL := 1.5

var scene: Node3D = null
var fails := 0
var passes := 0
var frame := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("the drawn bake, the flora library and the scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	if not OS.get_cmdline_user_args().has("--drawn"):
		print("pass '--' --drawn: the plants grow on the drawn world only")
		quit(1)
		return
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


## [x, y, z] of every instance in a pool buffer (12 floats a transform, the origin at 3, 7, 11)
static func _points(buf: PackedFloat32Array) -> Array:
	var out: Array = []
	for k in range(int(buf.size() / 12)):
		out.append(Vector3(buf[k * 12 + 3], buf[k * 12 + 7], buf[k * 12 + 11]))
	return out


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	# the library reads on a worker (xa_flora.gd setup): the frames run until its first lattice is applied
	var fl: Node = scene.get("flora")
	if fl != null and bool(fl.call("stale")) and frame < 20000:
		if frame % 200 == 0:
			print("waiting on the library, frame %d" % frame)
		return false
	_checks()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## THE TILES (xa_flora.gd, P5): every instance the lattice placed is in a tile node that is drawn (visible in the tree, its
## multimesh holding it) and inside the node's box (custom_aabb, the frustum's and the shadows' cull): a box that misses its
## instances culls them (perf8: the meadow drew no plant)
func _tile_checks(flora: Node3D) -> void:
	var R: Dictionary = flora.get("_res")
	var placed := 0
	for pk: String in (R.get("pools", {}) as Dictionary).keys():
		placed += int(((R["pools"] as Dictionary)[pk] as PackedFloat32Array).size() / 12)
	var held := 0
	var outside := 0
	var hidden := 0
	var nodes := 0
	var first := ""
	var tp: Dictionary = flora.get("tile_pools")
	for tkey: String in tp.keys():
		var parts: Array = tp[tkey]
		if parts.is_empty():
			continue
		var mmi := parts[0] as MultiMeshInstance3D
		nodes += parts.size()
		var mm := mmi.multimesh
		if not mmi.is_visible_in_tree() or mm.instance_count == 0:
			hidden += 1
		held += mm.instance_count
		var box := mmi.custom_aabb.grow(0.01)
		# the tile's buffer as the worker cut it (the headless renderer gives no instance transform back)
		var tb: PackedFloat32Array = ((R.get("tiles", {}) as Dictionary).get(tkey, [null, PackedFloat32Array()]) as Array)[1]
		for k in int(tb.size() / 12):
			var o := Vector3(tb[k * 12 + 3], tb[k * 12 + 7], tb[k * 12 + 11])
			if not box.has_point(o):
				outside += 1
				if first == "":
					first = "%s: %s not in %s" % [tkey, str(o), str(box)]
	ok("the tiles hold every placed plant (%d of %d, %d nodes)" % [held, placed, nodes], placed > 0 and held == placed)
	ok("  every tile drawn (%d hidden)" % hidden, hidden == 0)
	ok("  every plant inside its tile's box (%d outside)" % outside, outside == 0, first)
	# negative: a box shifted off its instances is caught
	var tk0: String = tp.keys()[0] if tp.size() > 0 else ""
	var tb0: PackedFloat32Array = ((R.get("tiles", {}) as Dictionary).get(tk0, [null, PackedFloat32Array()]) as Array)[1] if tk0 != "" else PackedFloat32Array()
	if tb0.size() >= 12:
		var m0 := (tp[tk0] as Array)[0] as MultiMeshInstance3D
		var o0 := Vector3(tb0[3], tb0[7], tb0[11])
		ok("  the first plant is in its box", m0.custom_aabb.grow(0.01).has_point(o0))
		ok("  negative: a box 5 km off misses its plant", not m0.custom_aabb.grow(0.01).has_point(o0 + Vector3(5000.0, 0.0, 0.0)))


func _checks() -> void:
	var m: Dictionary = scene.get("metrics")
	var flora: Node3D = scene.get("flora")
	var region: RefCounted = scene.get("region")
	ok("the flora library loads (setup true)", bool(m.get("flora_loaded", false)) and flora != null, "flora_ms %s" % str(m.get("flora_ms", "?")))
	if flora == null:
		return
	# negative: the same loader on an empty folder loads nothing
	var s := GDScript.new()
	s.source_code = "extends \"res://xanadu/xa_flora.gd\"\nfunc _lib_dir() -> String:\n\treturn \"res://data/no-such-flora/\"\n"
	s.reload()
	var neg: Node3D = s.new()
	ok("  negative: the loader on an empty folder loads nothing", not bool(neg.call("_load_lib")))
	neg.free()

	flora.call("settle")
	ok("the library read on its worker (lib_ok, %d ms)" % int(flora.get("lib_ms")), bool(flora.get("lib_ok")))
	_tile_checks(flora)
	# the start (Erehwon's seat): the city's core (ev_flora CITY_R) is the city's own, its ring takes gardens and the country
	var city_r := 1350.0
	var near := 0
	var all0 := 0
	var R0: Dictionary = flora.get("_res")
	for pk: String in (R0.get("pools", {}) as Dictionary).keys():
		for p0: Vector3 in _points((R0["pools"] as Dictionary)[pk]):
			all0 += 1
			if Vector2(p0.x, p0.z).length() < city_r - 1.0:
				near += 1
	ok("no plant in Erehwon's core (%.0f m), its ring planted" % city_r, near == 0 and all0 > 100, "%d in the core of %d" % [near, all0])
	ok("  negative: a plant at the seat is in the core", Vector2(0.0, 60.0).length() < city_r - 1.0)
	# the country: the first point on a ring 3-9 km out that is land and in no footprint
	var P := Vector2.INF
	for r in [3000.0, 4500.0, 6000.0, 9000.0]:
		for k in 24:
			var a := TAU * k / 24.0
			var q := Vector2(r * cos(a), r * sin(a))
			if (region.call("lake_at", q.x, q.y) as Dictionary).is_empty() and not bool(flora.call("_in_house", q.x, q.y, 300.0)):
				P = q
				break
		if P != Vector2.INF:
			break
	ok("a country point off the lake and the towns", P != Vector2.INF, str(P))
	if P == Vector2.INF:
		return
	flora.call("_request", P)
	flora.call("settle")
	var R: Dictionary = flora.get("_res")
	var counts: Dictionary = flora.get("counts")
	ok("trees and floor clusters placed in the country", int(counts["trees"]) > 200 and int(counts["clusters"]) > 200, "%s at %s" % [str(counts), str(P)])
	var by_sp: Dictionary = flora.get("by_species")
	var tree_keys := {}
	for sp: String in by_sp.keys():
		var rec_sp: Dictionary = by_sp[sp]
		# a staged species (God's Hearth's) has only "stages": its tiers are optional, as xa_flora reads them
		for k: String in (rec_sp.get("hero", []) as Array) + (rec_sp.get("mid", []) as Array):
			tree_keys[k] = true
		var smap_sp: Dictionary = rec_sp.get("stages", {})
		for sk_list_v: Variant in smap_sp.values():
			for sk_v: Variant in (sk_list_v as Array):
				tree_keys[str(sk_v)] = true
	var trees: Array = []
	var clusters: Array = []
	for pkey: String in (R.get("pools", {}) as Dictionary).keys():
		var pts := _points((R["pools"] as Dictionary)[pkey])
		if tree_keys.has(pkey):
			trees.append_array(pts)
		else:
			clusters.append_array(pts)

	# in the lake: a tree whose foot is in a lake's water
	var wet_bad := func(pts: Array) -> int:
		var n := 0
		for p: Vector3 in pts:
			var L: Dictionary = region.call("lake_at", p.x, p.z)
			if not L.is_empty() and float(L["level"]) > float(region.call("height_at", p.x, p.z)) + 0.3:
				n += 1
		return n
	ok("no tree stands in a lake", int(wet_bad.call(trees)) == 0, "%d of %d" % [int(wet_bad.call(trees)), trees.size()])
	var lake_mid: Vector3 = _lake_point(region)
	ok("  negative: a tree on Lake Erehwon's water is caught", lake_mid != Vector3.INF and int(wet_bad.call([lake_mid])) == 1, str(lake_mid))

	# in a town or on a trail
	var house_bad := func(pts: Array) -> int:
		var n := 0
		for p: Vector3 in pts:
			if bool(flora.call("_in_house", p.x, p.z, 0.0)):
				n += 1
		return n
	ok("no tree or cluster in a town's core or on a trail", int(house_bad.call(trees)) + int(house_bad.call(clusters)) == 0,
		"trees %d, clusters %d" % [int(house_bad.call(trees)), int(house_bad.call(clusters))])
	var towns_r: Array = flora.get("towns_r")
	var tb: Dictionary = flora.get("trail_bins")
	var neg_pts: Array = []
	if not towns_r.is_empty():
		neg_pts.append(Vector3(float(towns_r[0][0]), 0.0, float(towns_r[0][1])))
	if not tb.is_empty():
		var c: Vector2i = tb.keys()[0]
		neg_pts.append(Vector3((c.x + 0.5) * 4.0, 0.0, (c.y + 0.5) * 4.0))
	ok("  negative: a tree on a town's centre and one on a trail are caught", neg_pts.size() == 2 and int(house_bad.call(neg_pts)) == 2,
		"%d towns, %d trail bins" % [towns_r.size(), tb.size()])

	# feet on the ground
	var foot_bad := func(pts: Array) -> Array:
		var n := 0
		var worst := 0.0
		for p: Vector3 in pts:
			var d := absf(p.y - float(region.call("height_at", p.x, p.z)))
			worst = maxf(worst, d)
			if d > FOOT_TOL:
				n += 1
		return [n, worst]
	var fb: Array = foot_bad.call(trees)
	ok("every tree's foot is on the ground (within %.1f m)" % FOOT_TOL, int(fb[0]) == 0, "%d off, worst %.2f m" % [int(fb[0]), float(fb[1])])
	if not trees.is_empty():
		var t0: Vector3 = trees[0]
		ok("  negative: a tree lifted 4 m is caught", int((foot_bad.call([t0 + Vector3(0, 4, 0)]) as Array)[0]) == 1)

	# the lattice is centred where it was asked (the scene frame), and the eye is the camera carried into that frame
	var centre: Vector2 = R["centre"]
	ok("the lattice is centred on the asked point", centre.distance_to(P) < 1.0, "centre %s" % str(centre))
	ok("  negative: a point 1 km off is not the centre", centre.distance_to(P + Vector2(1000, 0)) > 1.0)
	var cam: Camera3D = scene.get("cam")
	var eye: Vector2 = flora.call("_eye")
	var s3: Vector3 = region.call("local_to_scene", cam.global_position)
	ok("the eye is the camera in the scene frame", eye.distance_to(Vector2(s3.x, s3.z)) < 0.01, "eye %s" % str(eye))
	_stage_and_extreme_checks(flora, region, P)
	_grass_checks(scene.get("grass"), scene.get("sampler"), region, P, lake_mid)


func _stage_and_extreme_checks(flora: Node3D, region: RefCounted, P: Vector2) -> void:
	var counts_d: Dictionary = flora.get("counts")
	var stg_c: Dictionary = counts_d.get("stages", {})
	var all_five := func(d: Dictionary) -> bool:
		for sname: String in ["seedling", "sapling", "juvenile", "mature", "veteran"]:
			if int(d.get(sname, 0)) <= 0:
				return false
		return true
	ok("all 5 growth stages (seedling..veteran) populate in the country lattice", bool(all_five.call(stg_c)), str(stg_c))
	var missing_stg := stg_c.duplicate()
	missing_stg["seedling"] = 0
	ok("  negative: a lattice missing seedlings fails the 5-stage check", not bool(all_five.call(missing_stg)))

	var by_sp: Dictionary = flora.get("by_species")
	var ext_ok := true
	for esp: String in ["frostlantern", "windbonsai", "salinechalice"]:
		var rec: Dictionary = by_sp.get(esp, {})
		var smap: Dictionary = rec.get("stages", {})
		if smap.is_empty():
			ext_ok = false
			break
		for sname2: String in ["seedling", "sapling", "juvenile", "mature", "veteran"]:
			if (smap.get(sname2, []) as Array).is_empty():
				ext_ok = false
				break
	ext_ok = ext_ok and by_sp.has("xa_frostcushion") and by_sp.has("xa_saltcoral")
	ok("all 3 extreme-climate species (5 architectural stages each) and 2 extreme ground clusters load", ext_ok)
	ok("  negative: an unknown extreme species key is absent", not by_sp.has("no_such_extreme_flora"))

	# Climate-zone check: cold high-alpine sample (26544, -5688, T ~ -5 C) activates alpine zone while warm Vale meadow does not
	var h_alp := float(region.call("height_at", 26544.0, -5688.0))
	var z_alp: Dictionary = flora.call("zones", 26544.0, -5688.0, h_alp)
	var h_val := float(region.call("height_at", P.x, P.y))
	var z_val: Dictionary = flora.call("zones", P.x, P.y, h_val)
	ok("cold high-alpine terrain activates the subnival/alpine zone", float(z_alp.get("alpine", 0.0)) > 0.45,
		"alpine=%.2f, T=%.1f C" % [float(z_alp.get("alpine", 0.0)), float(z_alp.get("temp", 99.0))])
	ok("  negative: warm Vale country point does not activate the subnival/alpine zone", float(z_val.get("alpine", 0.0)) < 0.15,
		"alpine=%.2f" % float(z_val.get("alpine", 0.0)))


## THE SWARD (krator/biome_testbed_grass.gd with parent_frame, xanadu/xa_sampler.gd): built round the country point in the scene
## frame, its blades off the lake, the towns' cores and the trails, standing on the ground
func _grass_checks(grass: Node3D, smp: RefCounted, region: RefCounted, P: Vector2, lake_mid: Vector3) -> void:
	ok("the sward is set up in the scene frame", grass != null and smp != null and bool(grass.get("parent_frame")))
	if grass == null or smp == null:
		return
	var gy: float = region.call("height_at", P.x, P.y)
	grass.call("rebuild_now", Vector3(P.x, gy + 1.7, P.y))
	var lc: Dictionary = grass.get("last_counts")
	ok("blades round the country point", int(lc["near"]) + int(lc["mid"]) > 2000, str(lc))
	ok("the sward's node stands at the asked point (scene frame, 8 m snap)", Vector2(grass.position.x, grass.position.z).distance_to(P) < 12.0,
		str(grass.position))
	var blades: Array = []
	for nm: String in ["GrassNear", "GrassMid"]:
		var mm: MultiMesh = (grass.get_node(nm) as MultiMeshInstance3D).multimesh
		var b := mm.buffer
		for k in mm.instance_count:
			blades.append(grass.position + Vector3(b[k * 16 + 3], b[k * 16 + 7], b[k * 16 + 11]))
	var bad_out := 0
	var bad_foot := 0
	for p: Vector3 in blades:
		if bool(smp.call("kept_out", p.x, p.z)) or not (region.call("lake_at", p.x, p.z) as Dictionary).is_empty():
			bad_out += 1
		if absf(p.y - float(region.call("height_at", p.x, p.z))) > 0.3:
			bad_foot += 1
	ok("no blade on a lake, a town's core or a trail", bad_out == 0, "%d of %d" % [bad_out, blades.size()])
	ok("every blade's foot on the ground (0.3 m)", bad_foot == 0, "%d of %d" % [bad_foot, blades.size()])
	var towns_r: Array = (scene.get("flora") as Node).get("towns_r")
	var neg_ok: bool = not towns_r.is_empty() and bool(smp.call("kept_out", float(towns_r[0][0]), float(towns_r[0][1])))
	neg_ok = neg_ok and lake_mid != Vector3.INF and float(smp.call("water_h", lake_mid.x, lake_mid.z)) > float(region.call("height_at", lake_mid.x, lake_mid.z))
	ok("  negative: a town's centre is kept out and the lake reads as water", neg_ok)
	grass.call("rebuild_now", Vector3(P.x, gy + 400.0, P.y))
	lc = grass.get("last_counts")
	ok("  negative: from 400 m up no blade is built", int(lc["near"]) + int(lc["mid"]) == 0, str(lc))
## a point on Lake Erehwon's water, well off its shore: the lowest lake point on a coarse sweep round the scene origin
func _lake_point(region: RefCounted) -> Vector3:
	for r in [0.0, 1000.0, 2000.0, 3000.0, 4000.0, 6000.0, 8000.0]:
		for k in 16:
			var a := TAU * k / 16.0
			var x: float = r * cos(a)
			var z: float = r * sin(a)
			var L: Dictionary = region.call("lake_at", x, z)
			if not L.is_empty() and float(L["level"]) > float(region.call("height_at", x, z)) + 5.0:
				return Vector3(x, float(region.call("height_at", x, z)), z)
	return Vector3.INF
