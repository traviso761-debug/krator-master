extends SceneTree
## Kōlḍ-Lōḍ scene test (godot/koldlod.gd): the scene loads; both camps and their kit pieces stand on their pads; the native
## pieces (huts, heaps, the drainage adit) and the stations (when their GLBs exist) are placed and grounded; nothing floats;
## colliders are volumetric (no trimesh); no English Label3D; the ore train carries the concentrate on its beds with no
## overflow; and a CharacterBody3D walks the ore road from the mill camp to the drainage adit's mouth.
##   godot --headless --path godot -s res://tests/koldlod_test.gd

const KlLayout := preload("res://koldlod/kl_layout.gd")

var passes := 0
var fails := 0
var scene: Node3D = null
var phase := 0
var ticks := 0
var walk_pts := PackedVector3Array()
var walk_i := 0
var walk_stuck := 0
var walk_best := INF
var walk_dist := 0.0


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	ok("scene, its layout and its kit pack exist", FileAccess.file_exists("res://koldlod.tscn") and FileAccess.file_exists("res://data/koldlod/kits/xanadu.glb")
		and FileAccess.file_exists("res://data/koldlod/kits/xanadu.glb.json"))
	scene = (load("res://koldlod.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


## the lowest ground under a node's meshes' footprint (its world AABB's corners and centre) against its bottom
func _float_gap(n: Node3D) -> float:
	var box := AABB()
	var first := true
	for mi_v: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var bb := mi.global_transform * mi.get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	if first:
		return 0.0
	var gmin := INF
	for p: Vector2 in [Vector2(box.position.x, box.position.z), Vector2(box.end.x, box.position.z), Vector2(box.position.x, box.end.z),
			Vector2(box.end.x, box.end.z), Vector2(box.get_center().x, box.get_center().z)]:
		gmin = minf(gmin, float(scene.call("height_at", p.x, p.y)))
	return box.position.y - gmin


func _count_trimesh(n: Node) -> int:
	var c := 0
	for ch in n.find_children("*", "CollisionShape3D", true, false):
		if (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			c += 1
	return c


func _physics_process(_dt: float) -> bool:
	ticks += 1
	if phase == 0 and ticks == 4:
		_static_checks()
		_start_walk()
		phase = 1
		ticks = 0
	elif phase == 1:
		_walk_tick()
	return phase == 2


func _static_checks() -> void:
	var st: Dictionary = scene.get("stats")
	var lots: Array = scene.get("lots")
	var town: Node3D = scene.get("town_root")
	ok("the valley drawn on past the walked ground, the crags in rock", int(st.get("far_cells", 0)) > 1000 and int(st.get("crag_cells", 0)) > 100,
		"far %d crag %d" % [int(st.get("far_cells", 0)), int(st.get("crag_cells", 0))])
	# the terrain: the valley falls north, the adit camp ~4,800 m, the outcrop over it
	var ya := float(scene.call("height_at", KlLayout.ADIT_CAMP.x, KlLayout.ADIT_CAMP.y))
	var ym := float(scene.call("height_at", KlLayout.MILL_CAMP.x, KlLayout.MILL_CAMP.y))
	ok("adit camp at ~4,800 m above the mill camp", ya > 4780.0 and ya < 4860.0 and ym < ya - 80.0, "adit %.0f mill %.0f" % [ya, ym])
	ok("the lode's outcrop rises behind the adits", float(scene.call("height_at", -120.0, 630.0)) > float(scene.call("height_at", -120.0, 580.0)) + 25.0)
	# both camps and every kit piece standing (no massing stand-ins)
	var keys := {}
	var camps := {"adit": 0, "mill": 0}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		keys[str(L["key"])] = int(keys.get(str(L["key"]), 0)) + 1
		camps[str(L["camp"])] = int(camps[str(L["camp"])]) + 1
	ok("both camps laid", int(camps["adit"]) >= 9 and int(camps["mill"]) >= 12, str(camps))
	for k: String in ["xa_mine_head", "xa_sorting_shed", "xa_stamp_mill", "xa_placer_sluice", "xa_corral", "xa_smithy", "xa_fort_post", "xa_wayside_shrine", "xa_mine_bunkhouse"]:
		ok("kit piece %s in the plan" % k, keys.has(k))
	ok("every lot drawn from the packs (0 massing)", int(st.get("kit_lots", 0)) == lots.size() and int(st.get("massing_lots", 1)) == 0,
		"kit %d of %d, massing %d" % [int(st.get("kit_lots", 0)), lots.size(), int(st.get("massing_lots", 0))])
	var nmine := 0
	for n: Node in town.find_children("*", "Node3D", true, false):
		if str(n.name).begins_with("xa_mine_head"):
			nmine += 1
	# every lot's pad is flat: its corners within 0.35 m of its centre
	var worst := 0.0
	var worst_lot := ""
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var b := Basis(Vector3.UP, float(L["ry"]))
		var c := float(scene.call("height_at", float(L["x"]), float(L["z"])))
		for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var p := Vector3(float(L["x"]), 0.0, float(L["z"])) + b * Vector3(s.x * float(L["w"]) * 0.45, 0.0, s.y * float(L["d"]) * 0.45)
			if str(L["key"]) == "xa_stamp_mill" or str(L["key"]) == "xa_placer_sluice":
				p = Vector3(float(L["x"]), 0.0, float(L["z"])) + b * Vector3(s.x * float(L["w"]) * 0.25, 0.0, s.y * float(L["d"]) * 0.45)
			# a mine head's pad stops at its adit's face (local z -4): the back corners at the face's foot
			if str(L["key"]) == "xa_mine_head" and s.y < 0.0:
				p = Vector3(float(L["x"]), 0.0, float(L["z"])) + b * Vector3(s.x * float(L["w"]) * 0.45, 0.0, -3.6)
			var e := absf(float(scene.call("height_at", p.x, p.z)) - c)
			if e > worst:
				worst = e
				worst_lot = str(L["id"]) + " " + str(L["key"])
	ok("every lot on a flat pad", worst < 0.35, "worst corner %.2f m (%s)" % [worst, worst_lot])
	# the native pieces
	var huts: Dictionary = scene.get("huts")
	ok("tally house and searching house built", huts.has("TallyHouse") and huts.has("SearchingHouse"))
	var props: Object = scene.get("props")
	var ps: Dictionary = props.get("stats")
	ok("tailings, spoil, reef and boulders heaped", int(ps["heaps"]) >= 30 and int(ps["reef_stones"]) >= 15, str(ps))
	ok("snow patches and dung-cake stacks", int(ps["snow_patches"]) >= 40 and int(ps["dung_stacks"]) >= 6)
	ok("the stream runs from the tarn past both camps", float(st.get("stream_m", 0.0)) > 1500.0 and scene.find_child("Tarn", true, false) != null, "%.0f m" % float(st.get("stream_m", 0.0)))
	ok("the ore road leaves the mill camp north (toward Strongwall)", float(st.get("road_m", 0.0)) > 1700.0, "%.0f m" % float(st.get("road_m", 0.0)))
	ok("no trees above the tree line", int(st.get("trees", 0)) == 0)
	# the stream reads as clear dark water: foam only at the drops and riffles, none along the banks, a dark body
	var ms := scene.find_child("MeltStream", true, false) as MeshInstance3D
	var cu: PackedFloat32Array = (ms.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
	var nfoam := 0
	var nbank_foam := 0
	for i in range(0, cu.size(), 4):
		if cu[i + 2] >= 0.012:
			nfoam += 1
		if cu[i + 3] < 1.6:
			nbank_foam += 1
	var foam_frac := float(nfoam) / float(cu.size() / 4)
	var sh: Vector3 = (ms.material_override as ShaderMaterial).get_shader_parameter("shallow")
	ok("the stream runs dark and clear: white water only at drops and riffles", foam_frac > 0.02 and foam_frac < 0.35 and nbank_foam == 0 and sh.length() < 0.12,
		"foam on %.0f%% of its length, %d bank-foam vertices, shallow %s" % [foam_frac * 100.0, nbank_foam, str(sh)])
	# the adits are cut into the outcrop: the kit's hill block not drawn; at each mine head's adit face (local z -4) the
	# ground is the pad's (the mouth not buried) and the scarp's rock rises past the mouth's lagging (3.3 m) within 2 m behind
	# it and past 7 m within 5 m, across the mouth and either side of it
	var worst_rise := 0.0
	var worst_rise7 := 0.0
	var worst_foot := 0.0
	var nheads := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L["key"]) != "xa_mine_head":
			continue
		nheads += 1
		var b := Basis(Vector3.UP, float(L["ry"]))
		var y0 := float(L["y"]) + 0.1
		for lx: float in [-8.0, -2.0, 4.0]:
			var foot := Vector3(float(L["x"]), 0.0, float(L["z"])) + b * Vector3(lx, 0.0, -3.9)
			worst_foot = maxf(worst_foot, absf(float(scene.call("height_at", foot.x, foot.z)) - y0))
			var gap := 99.0
			var gap7 := 99.0
			for k in range(80):
				var p := Vector3(float(L["x"]), 0.0, float(L["z"])) + b * Vector3(lx, 0.0, -4.0 - 0.1 * float(k))
				var gh := float(scene.call("height_at", p.x, p.z))
				if gh >= y0 + 3.3 and gap > 98.0:
					gap = 0.1 * float(k)
				if gh >= y0 + 7.0:
					gap7 = 0.1 * float(k)
					break
			worst_rise = maxf(worst_rise, gap)
			worst_rise7 = maxf(worst_rise7, gap7)
	ok("the kit's mine-head hill blocks not drawn (the scarp is the rock)", int(scene.get("mine_hills_hidden")) >= 1 and nheads == 3
		and scene.find_children("AditHeading_*", "Node3D", true, false).size() == 3, "%d hidden" % int(scene.get("mine_hills_hidden")))
	ok("each adit cut into the scarp (its foot on the pad, the rock over its lagging within 2 m, past 7 m within 5 m)",
		worst_foot < 0.25 and worst_rise < 2.0 and worst_rise7 < 5.0,
		"foot %.2f m off the pad, 3.3 m within %.1f m, 7 m within %.1f m" % [worst_foot, worst_rise, worst_rise7])
	# the stream's channel drawn fine: the drawn ground and its collider follow the layout's channel (bed, banks) to a few cm
	var fine: Object = scene.get("fine")
	var lay2: Object = scene.get("layout")
	var worst_ch := 0.0
	var worst_col := 0.0
	var space := (scene as Node3D).get_world_3d().direct_space_state
	for k in range(24):
		var z := -1100.0 + 75.0 * float(k)
		for dx: float in [0.0, 2.4, -3.3, 4.5, -5.6, 7.0]:
			var x := KlLayout.stream_x(z) + dx
			var hd := float(scene.call("height_at", x, z))
			worst_ch = maxf(worst_ch, absf(hd - float(lay2.call("height", x, z))))
			var q := PhysicsRayQueryParameters3D.create(Vector3(x, hd + 6.0, z), Vector3(x, hd - 12.0, z))
			var hit := space.intersect_ray(q)
			worst_col = maxf(worst_col, absf(float((hit.get("position", Vector3(0.0, 1e9, 0.0)) as Vector3).y) - hd) if not hit.is_empty() else 99.0)
	ok("the stream's channel on the fine ground (drawn and collider)", fine != null and int(st.get("fine_cells", 0)) > 200 and worst_ch < 0.12 and worst_col < 0.12,
		"%d fine cells, %d tris, worst %.3f m off the layout, collider %.3f m off the drawn ground" % [int(st.get("fine_cells", 0)), int(st.get("fine_tris", 0)), worst_ch, worst_col])
	# the stamp mill's wheel fed by its launder from upstream, and its tail race back to the stream
	var lp: Array = scene.get("launder_pts")
	var mill: Dictionary = {}
	for L_v: Variant in lots:
		if str((L_v as Dictionary)["key"]) == "xa_stamp_mill":
			mill = L_v
	var mb := Basis(Vector3.UP, float(mill["ry"]))
	var mo := Vector3(float(mill["x"]), 0.0, float(mill["z"]))
	var flume_head := mo + mb * Vector3(KlLayout.MILL_FLUME.x, 0.0, KlLayout.MILL_FLUME.z)
	var wheel := mo + mb * Vector3(KlLayout.MILL_FLUME.x, 0.0, -3.55)
	var lend: Array = lp[lp.size() - 1]
	var gap_end := Vector2(float(lend[0]) - flume_head.x, float(lend[1]) - flume_head.z).length()
	var flume_top := float(mill["y"]) + KlLayout.MILL_FLUME.y
	var falls := true
	for i in range(1, lp.size()):
		if float((lp[i] as Array)[2]) > float((lp[i - 1] as Array)[2]) + 1e-4:
			falls = false
	var sline: Array = (scene.get("layout") as Object).call("stream_line", 6.0)
	var l0: Array = lp[0]
	var s_in := KlLayout.stream_level_at(sline, float(l0[1]))
	var near_w := INF
	for q_v: Variant in lp:
		var q: Array = q_v
		near_w = minf(near_w, Vector2(float(q[0]) - wheel.x, float(q[1]) - wheel.z).length())
	ok("the launder carries the stream onto the mill's flume (gravity-fed, falling all the way)", gap_end < 0.4 and float(lend[2]) >= flume_top - 0.02
		and falls and s_in >= float(l0[2]) and absf(float(l0[0]) - KlLayout.stream_x(float(l0[1]))) < 5.0,
		"%d points, %.0f m, intake %.2f under the stream, end %.2f m from the flume's head, %.2f m over its water; wheel %.1f m from the launder" % [
		lp.size(), absf(float(l0[1]) - float(lend[1])), s_in - float(l0[2]), gap_end, float(lend[2]) - flume_top, near_w])
	var lr: Dictionary = scene.get("launder")
	var worst_post := 0.0
	for t: Vector3 in (lr["trestles"] as Array):
		worst_post = maxf(worst_post, absf(t.y - float(scene.call("height_at", t.x, t.z))))
	ok("the launder's trestles stand on the ground", (lr["trestles"] as Array).size() >= 16 and worst_post < 0.05, "%d posts" % (lr["trestles"] as Array).size())
	# its trestles modest: the trough's floor (0.32 m under its water) at most 4 m over the ground, but for the head on the
	# kit's own flume; and nowhere buried deeper than its sides
	var tallest := 0.0
	var buried := 0.0
	for i in range(lp.size() - 1):
		var q: Array = lp[i]
		var fl := float(q[2]) - 0.32 - float(scene.call("height_at", float(q[0]), float(q[1])))
		tallest = maxf(tallest, fl)
		buried = maxf(buried, -fl)
	ok("the launder's trestles under 4 m (the mill backs onto the slope)", tallest < 4.0 and buried < 0.4, "tallest %.2f m, buried %.2f m" % [tallest, buried])
	var tr_pts: Array = scene.get("tailrace_pts")
	var tl: Array = tr_pts[tr_pts.size() - 1]
	var tr_float := 0.0
	for q_v: Variant in tr_pts:
		var q: Array = q_v
		tr_float = maxf(tr_float, float(q[2]) - float(scene.call("height_at", float(q[0]), float(q[1]))))
	ok("the tail race runs from the wheel's foot into the stream", absf(float(tl[0]) - KlLayout.stream_x(float(tl[1]))) < 2.5 and tr_float < 0.1,
		"ends %.1f m from the stream's centre, worst %.2f m over the ground" % [absf(float(tl[0]) - KlLayout.stream_x(float(tl[1]))), tr_float])
	# nothing floats: every heap's rim and every hut sit on the ground
	var worst_heap := 0.0
	for hp_v: Variant in (props.get("heaps") as Array):
		var hp: Dictionary = hp_v
		var nm := str(hp["name"])
		var n := town.find_child(nm, true, false) as Node3D
		if n == null:
			continue
		# the rim: every outer-ring vertex (props' record, in the heap's frame) at or under the drawn ground
		for rv: Vector3 in (hp["rim"] as PackedVector3Array):
			var wv := n.global_transform * rv
			worst_heap = maxf(worst_heap, wv.y - float(scene.call("height_at", wv.x, wv.z)))
	ok("no heap floats", worst_heap < 0.05, "worst gap %.3f m" % worst_heap)
	var worst_hut := 0.0
	for k: String in huts:
		worst_hut = maxf(worst_hut, _float_gap((huts[k] as Dictionary)["root"] as Node3D))
	ok("no hut floats", worst_hut < 0.05, "worst gap %.3f m" % worst_hut)
	# the catalog's mine and mill pieces in the huts and the yards (a generic piece only where the catalog lacks one)
	var hp := int(scene.get("hut_pieces"))
	var want := 0
	var cm: Dictionary = (scene.get_script() as Script).get_script_constant_map()
	for rows_v: Variant in (cm["HUT_FURNITURE"] as Dictionary).values():
		want += (rows_v as Array).size()
	want += (cm["YARD_FURNITURE"] as Array).size()
	ok("mine and mill furniture placed", hp == want, "%d of %d" % [hp, want])
	# the stations: those built placed, grounded, with colliders
	var stations: Dictionary = scene.get("stations")
	var missing: Array = scene.get("stations_missing")
	print("INFO  stations placed %d, missing %s" % [stations.size(), str(missing)])
	ok("every station either placed or awaiting its GLB", stations.size() + missing.size() == KlLayout.STATIONS.size())
	for id: String in stations:
		var rig: Node3D = stations[id]
		var gy := float(scene.call("height_at", rig.global_position.x, rig.global_position.z))
		ok("station %s grounded" % id, absf(rig.global_position.y - gy) < 0.1 and absf(_float_gap(rig)) < 0.15, "gap %.3f" % _float_gap(rig))
		ok("station %s has colliders" % id, int(rig.call("get_collider_count")) > 0)
		# its operator's spot (where a miner stands to work it, KratorHeroStationRig) on the open ground
		var op: Vector3 = (rig.call("get_operator_world_transform") as Transform3D).origin
		ok("station %s operator spot on the ground" % id, absf(op.y - float(scene.call("height_at", op.x, op.z))) < 0.35,
			"%.2f m" % (op.y - float(scene.call("height_at", op.x, op.z))))
	ok("the crew planned (miners between bunkhouses and works, the Tears at their watch)", int(st.get("crowd_planned", 0)) == 28,
		"%d planned; drawn only when the character pieces are on disk" % int(st.get("crowd_planned", 0)))
	# colliders
	var cols := town.find_children("*", "CollisionShape3D", true, false).size()
	ok("volumetric colliders, 0 trimesh", cols > 100 and _count_trimesh(scene) == 0, "%d shapes" % cols)
	ok("0 English Label3D", scene.find_children("*", "Label3D", true, false).is_empty())
	# the ore train
	var tr: Node = scene.get("ore_train")
	var ts: Dictionary = tr.get("stats")
	ok("ore train: mules loaded with the concentrate", int(ts["mules"]) >= 6 and int(ts["loaded"]) == int(ts["mules"]) and float(ts["cargo_kg"]) > 0.0, str(ts))
	ok("ore train: no overflow off the beds", float(ts["overflow_kg"]) < 0.001)
	var bad_y := 0
	for e_v: Variant in (tr.get("column") as Array):
		var rt: Node3D = (e_v as Dictionary)["root"]
		if absf(rt.global_position.y - float(scene.call("height_at", rt.global_position.x, rt.global_position.z))) > 0.15:
			bad_y += 1
	ok("ore train mules on the road", bad_y == 0)
	ok("no box stand-in people", int(st.get("box_npcs_vis", 0)) == 0)


## the walk: from the mill camp's lane up the ore road and the adits' spur to the drainage adit's mouth
func _start_walk() -> void:
	var road: Array = []
	for p_v: Variant in KlLayout.ROAD:
		var p: Vector2 = p_v
		if p.y >= -430.0 and p.y <= 470.0:
			road.append(p)
	road.reverse()
	road.append(Vector2(10.0, 500.0))
	road.append(Vector2(-50.0, 497.0))
	road.append(Vector2(-41.0, 525.0))
	road.append(Vector2(-20.0, 558.0))
	road.append(Vector2(20.0, 566.0))
	road.append(Vector2(49.0, 578.0))
	road.append(Vector2(49.0, 583.0))
	var lay: Object = scene.get("layout")
	walk_pts = lay.call("road_points", road, 6.0)
	scene.set("walk_mode", false)
	var w: CharacterBody3D = scene.get("walker")
	w.global_position = walk_pts[0] + Vector3(0.0, 0.4, 0.0)
	w.velocity = Vector3.ZERO
	walk_i = 1


func _walk_tick() -> void:
	var w: CharacterBody3D = scene.get("walker")
	for _sub in range(8):
		if walk_i >= walk_pts.size():
			break
		var tgt := walk_pts[walk_i]
		var d := Vector2(tgt.x - w.global_position.x, tgt.z - w.global_position.z)
		if d.length() < 1.2:
			walk_i += 1
			walk_stuck = 0
			walk_best = INF
			continue
		var v := d.normalized() * 7.0
		w.velocity = Vector3(v.x, -4.0 if not w.is_on_floor() else -0.5, v.y)
		var before := w.global_position
		w.move_and_slide()
		walk_dist += Vector2(w.global_position.x - before.x, w.global_position.z - before.z).length()
		if d.length() < walk_best - 0.01:
			walk_best = d.length()
			walk_stuck = 0
		else:
			walk_stuck += 1
	if walk_i >= walk_pts.size() or walk_stuck > 240 or ticks > 12000:
		if walk_i < walk_pts.size():
			var col := w.get_last_slide_collision()
			if col != null:
				var cobj := col.get_collider() as Node
				print("INFO  walker blocked by %s at %s (normal %s)" % [cobj.get_path() if cobj != null else "?", str(col.get_position()), str(col.get_normal())])
				if cobj != null:
					var sh := col.get_collider_shape() as Node
					print("INFO  blocking shape ", sh.get_path() if sh != null else "?", " ", (sh as Node3D).global_position if sh is Node3D else Vector3.ZERO)
		var end := walk_pts[walk_pts.size() - 1]
		var gap := Vector2(w.global_position.x - end.x, w.global_position.z - end.z).length()
		ok("walk from the mill camp to the drainage adit's mouth", walk_i >= walk_pts.size() and gap < 2.0,
			"reached %d/%d, %.0f m walked, end gap %.1f m at %s" % [walk_i, walk_pts.size(), walk_dist, gap, str(w.global_position)])
		var gy := float(scene.call("height_at", w.global_position.x, w.global_position.z))
		ok("walker on the ground at the adit", absf(w.global_position.y - gy) < 0.6, "y %.2f ground %.2f" % [w.global_position.y, gy])
		print("\n=== KOLD-LOD TEST SUMMARY: %d passed, %d failed ===" % [passes, fails])
		phase = 2
		quit(0 if fails == 0 else 1)
