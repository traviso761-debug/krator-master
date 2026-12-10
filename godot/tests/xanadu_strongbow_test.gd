extends SceneTree
## Strongbow on the Oidong scarp (xanadu/xa_strongbow_mount.gd): the town table's pin walked down to the spur's end face, the
## cliff arcology built there by its own scene's builder (strongbow/sb_arcology.gd) on the open world's ground. Headless:
##   godot --headless --path godot --script res://tests/xanadu_strongbow_test.gd -- --drawn --no-grass
## Every check has its negative.

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  ", detail)


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_d: float) -> bool:
	frame += 1
	if scene.get("oidong_sites") == null and frame < 6000:
		return false
	if frame < 30:
		return false
	var rg: RefCounted = scene.get("region")
	var sb: Node3D = scene.get("strongbow")
	ok("the scene mounts Strongbow from the town table (sfgtxw10kr)", sb != null)
	if sb == null:
		return _end()
	var W: Dictionary = sb.get("walk")
	var face := float(W["lip_h"]) - float(W["foot_h"])
	ok("the pin walks down to a face %.0f m high (lip %.0f, foot %.0f; %.0f to %.0f m from the pin)" % [face, W["lip_h"], W["foot_h"], W["lip_s"], W["foot_s"]],
		face > 400.0)
	# negative: from the lake's apron the walk finds no face
	var probe: Node3D = (load("res://xanadu/xa_strongbow_mount.gd") as GDScript).new()
	var n_pads := (rg.get("shapes") as Array).size()
	var apron := Vector2(18444.8, 8074.5) + Vector2(-0.936, -0.352) * 2300.0
	ok("  negative: from the lake's apron no face is found, and no bay laid", not bool(probe.call("site", rg, apron, Vector2(-0.936, -0.352))) and (rg.get("shapes") as Array).size() == n_pads)
	probe.free()

	sb.call("build_now")
	var M: Dictionary = (sb.get("report") as Dictionary).get("metrics", {})
	var S: Dictionary = (sb.get("report") as Dictionary).get("stats", {})
	ok("the builder ran in place: %d lifts, %d spine drums, %d interiors, %d kit lots in %d ms" % [M.get("lifts", 0), M.get("spine_drums", 0),
		M.get("interiors", 0), S.get("kit_lots", 0), (sb.get("report") as Dictionary).get("build_ms", 0)],
		int(M.get("lifts", 0)) == 3 and int(M.get("spine_drums", 0)) == 4 and int(M.get("interiors", 0)) == 2 and int(S.get("kit_lots", 0)) >= 12)
	var empty: Node3D = (load("res://xanadu/xa_strongbow_mount.gd") as GDScript).new()
	empty.call("build_now")
	ok("  negative: a mount with no ground builds nothing", not bool(empty.get("built")) and empty.get_child_count() == 0)
	empty.free()

	# the foot: the podium, the lobby and the line's bay on one floor at the builder's FOOT_Y
	var FY := 760.0
	var worst := 0.0
	var offs := []
	for p: Vector2 in [Vector2(0, -8), Vector2(0, 28), Vector2(-48, 130), Vector2(56, 96), Vector2(-90, 152), Vector2(-150, 0)]:
		var e := float(sb.call("height_at", p.x, p.y)) - FY
		offs.append("%d,%d:%.2f" % [p.x, p.y, e])
		worst = maxf(worst, absf(e))
	ok("the foot holds the podium, lobby, bay, caravan road and hulls level (worst %.2f m off: %s)" % [worst, ", ".join(offs)], worst < 0.3)
	var off := absf(float(sb.call("height_at", 0.0, 420.0)) - FY)
	ok("  negative: past the pad's ease the apron is its own (%.1f m off at z 420)" % off, off > 3.0)

	# the cliff: the spine's drums stand against it
	var behind := float(sb.call("height_at", 0.0, -80.0)) - FY
	ok("the spine stands against the face (the ground %.0f m up 80 m in)" % behind, behind > 60.0)
	var front := absf(float(sb.call("height_at", 0.0, 60.0)) - FY)
	ok("  negative: 60 m out the ground is the foot's (%.2f m)" % front, front < 0.3)

	# the lip: the gallery, customs hall and stele on the table, none buried, none far above it
	var ly := float(sb.get("sb_lip_y"))
	var gaps := []
	var gmax := 0.0
	for p: Vector2 in [Vector2(-55, -210), Vector2(0, -276), Vector2(-16, -258)]:
		var g := ly - float(sb.call("height_at", p.x, p.y))
		gaps.append(snappedf(g, 0.1))
		gmax = maxf(gmax, g)
	ok("the lip pieces stand on the table (their floor over its ground by %s m)" % str(gaps), gmax >= -0.3 and gmax < 12.0)
	var low := INF
	for p: Vector2 in [Vector2(-55, -210), Vector2(0, -276), Vector2(-16, -258)]:
		low = minf(low, (ly - 20.0) - float(sb.call("height_at", p.x, p.y)))
	ok("  negative: a lip set 20 m lower would bury them (%.1f m)" % low, low < -19.0)

	# the kit lots (the records the builder laid, as the mount kept them): each footprint's lowest ground corner no more than
	# 0.6 m under its floor (no building standing out over the slope), none buried over 2.5 m at its highest
	var lots: Array = (sb.get("report") as Dictionary).get("lots", [])
	var worst_float := 0.0
	var worst_bury := 0.0
	var worst_float_up := 0.0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var hw := float(L.get("w", 10.0)) * 0.44
		var hd := float(L.get("d", 10.0)) * 0.44
		var ry := float(L.get("ry", 0.0))
		var lo := INF
		var hi := -INF
		for cx: float in [-hw, hw]:
			for cz: float in [-hd, hd]:
				var q := Vector2(cx, cz).rotated(-ry) + Vector2(float(L["x"]), float(L["z"]))
				var g := float(sb.call("height_at", q.x, q.y))
				lo = minf(lo, g)
				hi = maxf(hi, g)
		worst_float = maxf(worst_float, float(L["y"]) - lo)
		worst_bury = maxf(worst_bury, hi - float(L["y"]))
		worst_float_up = maxf(worst_float_up, float(L["y"]) + 1.0 - lo)
	ok("%d kit buildings sit on the drawn ground (floor over its lowest corner %.2f m at worst, buried %.2f m)" % [lots.size(), worst_float, worst_bury],
		lots.size() >= 12 and worst_float < 0.6 and worst_bury < 2.5)
	ok("  negative: lifted 1 m they would stand over it (%.2f m)" % worst_float_up, worst_float_up > 0.9)
	sb.call("prefetch_ground")
	var gw := 0.0
	for p: Vector2 in [Vector2(-200, -300), Vector2(0, 0), Vector2(120, 250), Vector2(-48, 130), Vector2(37, -133)]:
		var wp: Vector3 = (sb as Node3D).transform * Vector3(p.x, 0.0, p.y)
		gw = maxf(gw, absf(float(sb.call("height_at", p.x, p.y)) - (float(rg.call("height_at", wp.x, wp.z)) - (sb as Node3D).transform.origin.y)))
	ok("the worker's ground grid reads the region's ground (worst %.2f m)" % gw, gw < 0.5)
	var wp2: Vector3 = (sb as Node3D).transform * Vector3(37.0, 0.0, -133.0)
	var gw2 := absf(float(sb.call("height_at", 37.0, -133.0)) + 30.0 - (float(rg.call("height_at", wp2.x, wp2.z)) - (sb as Node3D).transform.origin.y))
	ok("  negative: 30 m off it would read wrong (%.1f m)" % gw2, gw2 > 29.0)
	print("phases (ms): ", (sb.get("report") as Dictionary).get("phase_ms", {}))
	return _end()


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
