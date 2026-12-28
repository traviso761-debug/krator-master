extends SceneTree
const XaRooms := preload("res://xanadu/xa_rooms.gd")
## Theodiga's town on the east bench (godot/xanadu/xa_theodiga_town.gd, from settlements/theodiga/world/lay_town.js), built alone
## in the dam frame (no sphere), each check with a negative:
##   - every lot is drawn from its kit (the scrap Xanadu set, the Qiblai kit), none as a massing box;
##   - every building has a volumetric collider, the streets are drawn;
##   - every building is seated on its ground (its foot at its footprint's lowest ground, within 0.1 m);
##   - the census is the bake's (the page's quarters, 3,673 people);
##   - walkers (CharacterBody3D) set on the streets stand on the ground; walked along a street they keep to it; walked into a
##     building they stop at its wall.
##   & godot_console --headless --path godot --script res://tests/xa_theodiga_town_test.gd

const XaTown := preload("res://xanadu/xa_theodiga_town.gd")

var fails := 0
var passes := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func walker(root: Node3D, p: Vector3) -> CharacterBody3D:
	var w := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0.0, 0.85, 0.0)
	w.add_child(cs)
	w.floor_snap_length = 0.5
	root.add_child(w)
	w.global_position = p
	return w


func _initialize() -> void:
	var root := Node3D.new()
	get_root().add_child(root)
	var T := XaTown.new()
	ok("the laid town and its ground load", T.load_data(), "res://data/theodiga/town-laid.json")
	# the ground the walkers stand on, as the open world's walker has it (krator/eh_region_ground.gd): 4 m cells of the cut ground,
	# each node held under the town's ceiling (TownGround.col_low_at, set by xa_theodiga_mount.gd), and the town's own 1 m body
	# (build_ground_body, made by T.build) over them at the benches
	var GR: RefCounted = T.ground
	var hm := HeightMapShape3D.new()
	hm.map_width = int(GR.nx)
	hm.map_depth = int(GR.nz)
	var hd := PackedFloat32Array()
	hd.resize(hm.map_width * hm.map_depth)
	var held := 0
	for i in range(hd.size()):
		var gx := float(GR.x0) + (i % int(GR.nx)) * float(GR.step)
		var gz := float(GR.z0) + floori(float(i) / float(GR.nx)) * float(GR.step)
		var h0 := float(GR.call("height_at", gx, gz))
		var h1 := minf(h0, float(GR.call("col_low_at", gx, gz)))
		if h1 < h0:
			held += 1
		hd[i] = h1
	hm.map_data = hd
	var gbody := StaticBody3D.new()
	var gcs := CollisionShape3D.new()
	gcs.shape = hm
	gcs.scale = Vector3(GR.step, 1.0, GR.step)
	gcs.position = Vector3(GR.x0 + (GR.nx - 1) * GR.step * 0.5, 0.0, GR.z0 + (GR.nz - 1) * GR.step * 0.5)
	gbody.add_child(gcs)
	root.add_child(gbody)
	var lots: Array = T.laid.get("lots", [])
	var t0 := Time.get_ticks_msec()
	T.build(root)
	var S: Dictionary = T.stats
	print("built in %d ms: %s" % [Time.get_ticks_msec() - t0, str(S).substr(0, 600)])
	var massing_keys := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not T.city.protos.has(str(L["kit"]) + ":" + str(L["key"]) + "#" + str(int(L.get("v", 0)))):
			massing_keys[str(L["key"]) + "#" + str(int(L.get("v", 0)))] = true
	ok("every lot is drawn from its kit, none as massing", int(S["lots_placed"]) == lots.size() and int(S["massing_lots"]) == 0,
		"%d placed of %d, %d massing %s" % [S["lots_placed"], lots.size(), S["massing_lots"], str(massing_keys.keys())])
	ok("  negative: the lots count is what the bake laid (not a fixed number)", lots.size() > 300, "%d" % lots.size())
	# (es_town draws a way cut at its junctions in several strips, one patch filling each junction: street_ways counts the
	# ways drawn, street_strips the strips)
	# (a stair lane is drawn in pieces, cut at each bench's wall where the flights climb it: stair_pieces)
	# (a piece under 6 m whose two ends meet one street is a stub in that junction, under its patch: krator/kways.gd graph)
	var drawn_p := T.stair_pieces(T.laid["ways"] as Array)
	var n_drawn := drawn_p.size()
	var n_long := 0
	for dp_v: Variant in drawn_p:
		var dl := 0.0
		var dq: Array = (dp_v as Dictionary)["pts"]
		for di in range(1, dq.size()):
			dl += Vector2(float(dq[di][0]), float(dq[di][-1])).distance_to(Vector2(float(dq[di - 1][0]), float(dq[di - 1][-1])))
		n_long += int(dl >= 6.0)
	ok("every building has a volumetric collider; the streets are drawn", int(S.get("colliders", 0)) >= lots.size() and n_long > 40 and int(S["street_ways"]) >= n_long,
		"%d colliders, %d ways drawn of %d, %d of them 6 m or more" % [S.get("colliders", 0), S["street_ways"], n_drawn, n_long])
	ok("  the stair lanes' strips stop at each wall (none runs up a face)", n_drawn >= (T.laid["ways"] as Array).size() + 40,
		"%d pieces from %d ways" % [n_drawn, (T.laid["ways"] as Array).size()])
	# the walks along the walls' tops kept clear of grass: every coping point with a street behind is on one of their ways
	var tw := XaTown.top_walk_ways(T.laid)
	var tw_m := 0.0
	for w_v: Variant in tw:
		tw_m += 2.0 * ((w_v["pts"] as Array).size() - 1)
	ok("the walks along the walls' tops run on between the flights, each paved once", tw.size() >= 8 and tw_m > 3000.0 and int(S["bench_walk_quads"]) < tw_m * 1.1 * ceili(XaTown.WALK_PAVE),
		"%d walks, %.0f m, %d quads" % [tw.size(), tw_m, S["bench_walk_quads"]])
	# (by the wall's own line between its points, not stair_pieces' measure)
	var up := [0, 0]
	for on in 2:
		for w_v: Variant in (T.stair_pieces(T.laid["ways"]) if on == 1 else T.laid["ways"]):
			if str(w_v["cls"]) != "stair":
				continue
			for p_v: Variant in (w_v["pts"] as Array):
				var p := Vector2(float(p_v[0]), float(p_v[(p_v as Array).size() - 1]))
				for b_v: Variant in (T.laid["benches"] as Array):
					var BP: Array = b_v["pts"]
					for i in range(1, BP.size()):
						var a := Vector2(float(BP[i - 1][0]), float(BP[i - 1][1]))
						var c := Vector2(float(BP[i][0]), float(BP[i][1]))
						var u := (p - a).dot(c - a) / maxf(0.001, a.distance_squared_to(c))
						if u < 0.0 or u > 1.0 or a.distance_squared_to(p) > 3600.0:
							continue
						var K: Array = XaTown._courses(BP[i], float(b_v["w"]) * 0.5, float(b_v.get("apron", 0.0)))
						var nd := Vector2(float(BP[i][3]), float(BP[i][4]))
						var back := -(p - a.lerp(c, u)).dot(nd)
						if back > float(K[0][0]) + 0.3 and back < float(K[-1][0]):
							up[on] += 1
						elif back > float(b_v["w"]) * 0.5 and back <= float(K[0][0]) + 0.3:
							# (in front of the wall: the strip's middle and its edges on the street's level, not turned up the face)
							var end: bool = p_v == (w_v["pts"] as Array)[0] or p_v == (w_v["pts"] as Array)[-1]
							for e: Vector2 in [Vector2(-0.5, 0.0), Vector2.ZERO, Vector2(0.5, 0.0), Vector2(0.0, 0.5 if end else 0.0)]:   # (its round cap)
								var pe := p + ((c - a).normalized() * e.x - nd * e.y) * float(w_v["w"])
								if float(T.ground.call("height_at", pe.x, pe.y)) > maxf(float(BP[i][2]), float(BP[i - 1][2])) + 0.4:
									up[on] += 1
									break
	ok("  no scrap of a lane is left on a wall's face", up[1] == 0, "%d points" % up[1])
	ok("  negative: uncut, the lanes run up the faces", up[0] > 60, "%d points" % up[0])
	ok("  negative: the strips are the pieces between junctions, more than the ways (%d strips of %d ways, %d junction patches)" % [S["street_strips"], S["street_ways"], int(S.get("junction_patches", 0))],
		int(S["street_strips"]) > int(S["street_ways"]) and int(S.get("junction_patches", 0)) > 0)
	# seated: each lot's foot at its footprint's lowest ground
	var off := 0
	var off_neg := 0
	for L_v: Variant in T._plan_lots():
		var L: Dictionary = L_v
		var lo := T._foot_y(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]), float(L["d"]))
		if absf(float(L["y"]) - lo) > 0.1:
			off += 1
		if absf(float(L["y"]) + 2.0 - lo) > 0.1:
			off_neg += 1
	ok("every building is seated on its footprint's lowest ground", off == 0, "%d off" % off)
	ok("  negative: 2 m up, every one would be off", off_neg == lots.size(), "%d" % off_neg)
	# the water (settlements/theodiga/world/leat.js): the leat and its head cistern drawn, core/water's still surface, a body
	var Wd: Dictionary = T.laid.get("water", {}) if T.laid.get("water", null) is Dictionary else {}
	var nrec := (Wd.get("leat", []) as Array).size()
	var wn: Node = root.find_child("TheodigaWater", true, false)
	var wmesh: MeshInstance3D = wn.get_node_or_null("water") as MeshInstance3D if wn != null else null
	var wsh: String = ((wmesh.material_override as ShaderMaterial).shader.resource_path) if wmesh != null and wmesh.material_override is ShaderMaterial else ""
	var wbody: Node = wn.get_node_or_null("Body") if wn != null else null
	ok("the leat and its head cistern are drawn, their water core/water's", wn != null and int(wn.get_meta("leat_segments", 0)) == nrec and int(wn.get_meta("cisterns", 0)) == 1
		and wsh.ends_with("water_still.gdshader") and wbody != null and wbody.get_child_count() >= nrec,
		"%d of %d segments, %d cistern, water %s, %d shapes" % [int(wn.get_meta("leat_segments", 0)) if wn else 0, nrec, int(wn.get_meta("cisterns", 0)) if wn else 0, wsh.get_file(), wbody.get_child_count() if wbody else 0])
	ok("  negative: the segments counted are the bake's (not a fixed number)", nrec > 50, "%d" % nrec)
	# the terrace streets' benches (hill_town.js, lay_town.js town-cut.bin): the town's ground level across each street (its middle
	# and 0.3 m in from either edge within 0.15 m of the deck), its retaining walls and flights drawn with their bodies
	var benches: Array = T.laid.get("benches", [])
	var tilt := 0
	var tilt_raw := 0
	var nq := 0
	for b_v: Variant in benches:
		var Bd: Dictionary = b_v
		var hw := float(Bd["w"]) * 0.5 - 0.3
		var P: Array = Bd["pts"]
		for i in range(1, P.size() - 1, 3):
			var q: Array = P[i]
			var deck := float(q[2])
			nq += 1
			var bad := false
			var bad_raw := false
			for e: float in [-hw, 0.0, hw]:
				var px := float(q[0]) + float(q[3]) * e
				var pz := float(q[1]) + float(q[4]) * e
				if absf(float(GR.call("height_at", px, pz)) - deck) > 0.15:
					bad = true
				if absf(float(GR.call("raw_height_at", px, pz)) - deck) > 0.15:
					bad_raw = true
			tilt += int(bad)
			tilt_raw += int(bad_raw)
	ok("every terrace street is level across on the town's ground", nq > 100 and tilt == 0, "%d of %d points tilted" % [tilt, nq])
	ok("  negative: on the uncut ground most of them tilt", tilt_raw * 2 > nq, "%d of %d" % [tilt_raw, nq])
	# the terrace streets paved end to end (2026-12-23: every stair lane's crossing had left a gap): a point each 1 m along each,
	# off its ends, under a triangle of the Streets mesh; the negative: 5 m off the line few are
	var smi := root.find_child("Streets", true, false) as MeshInstance3D
	var tris := smi.mesh.get_faces() if smi != null else PackedVector3Array()
	var tg_ := {}
	for ti in range(0, tris.size(), 3):
		var ta := Vector2(tris[ti].x, tris[ti].z)
		var bb2 := Rect2(ta, Vector2.ZERO).expand(Vector2(tris[ti + 1].x, tris[ti + 1].z)).expand(Vector2(tris[ti + 2].x, tris[ti + 2].z))
		for cx in range(floori(bb2.position.x / 4.0), floori(bb2.end.x / 4.0) + 1):
			for cz in range(floori(bb2.position.y / 4.0), floori(bb2.end.y / 4.0) + 1):
				if not tg_.has(Vector2i(cx, cz)):
					tg_[Vector2i(cx, cz)] = []
				(tg_[Vector2i(cx, cz)] as Array).append(ti)
	var paved := func(v: Vector2) -> bool:
		for ti_v: Variant in (tg_.get(Vector2i(floori(v.x / 4.0), floori(v.y / 4.0)), []) as Array):
			var k3 := int(ti_v)
			if Geometry2D.point_is_inside_triangle(v, Vector2(tris[k3].x, tris[k3].z), Vector2(tris[k3 + 1].x, tris[k3 + 1].z), Vector2(tris[k3 + 2].x, tris[k3 + 2].z)):
				return true
		return false
	var pv := [0, 0, 0]
	for w_v: Variant in (T.laid["ways"] as Array):
		if not str((w_v as Dictionary).get("name", "")).begins_with("terrace street"):
			continue
		var wp: Array = (w_v as Dictionary)["pts"]
		for pi2 in range(1, wp.size() - 2):
			var wa := Vector2(float(wp[pi2][0]), float(wp[pi2][-1]))
			var wb := Vector2(float(wp[pi2 + 1][0]), float(wp[pi2 + 1][-1]))
			var side5 := (wb - wa).normalized().orthogonal() * 5.0
			for si in range(4):
				var wm := wa.lerp(wb, si / 4.0) + Vector2(0.013, 0.007)
				pv[0] += 1
				pv[1] += int(paved.call(wm))
				pv[2] += int(paved.call(wm + side5))
	ok("the terrace streets are paved end to end, the stair lanes' crossings too", pv[0] > 3000 and pv[1] == pv[0], "%d of %d points" % [pv[1], pv[0]])
	ok("  negative: 5 m off the line most are not", pv[2] * 4 < pv[0], "%d of %d" % [pv[2], pv[0]])
	ok("the walks along the walls' tops are paved", int(S.get("bench_walk_quads", 0)) > 5000 and root.find_child("BenchTopWalks", true, false) != null, "%d quads" % int(S.get("bench_walk_quads", 0)))
	var bw: Node = root.find_child("BenchWalls", true, false)
	var bb: Node = root.find_child("BenchWallsBody", true, false)
	ok("the benches' retaining walls and flights are drawn, each with a body", bw != null and int(S.get("bench_walls", 0)) > 200 and int(S.get("bench_flights", 0)) > 5
		and bb != null and bb.get_child_count() == int(S.get("bench_walls", 0)) + int(S.get("bench_flight_pieces", 0)) + int(S.get("bench_landings", 0)) + int(S.get("bench_wall_piers", 0)) + int(S.get("bench_wall_shelves", 0)),
		"%d wall segments (%d m, tallest %.1f m), %d flights, %d shapes" % [int(S.get("bench_walls", 0)), int(S.get("bench_wall_m", 0)), float(S.get("bench_wall_tallest", 0.0)), int(S.get("bench_flights", 0)), bb.get_child_count() if bb else 0])
	# the walls broken up (the owner, 2026-12-20): a wall over hill_town.js STEP_MIN in two courses with a ledge between, no course
	# over 12 m, limewashed counterforts on the faces; the negative: the same walls in one course (the bench's whole height) would be
	var whole := 0.0
	for b_v: Variant in (T.laid.get("benches", []) as Array):
		for q_v: Variant in ((b_v as Dictionary)["pts"] as Array):
			whole = maxf(whole, float((q_v as Array)[5]) - float((q_v as Array)[2]))
	ok("the tall walls are stepped and buttressed (no course over 12 m)", float(S.get("bench_wall_course_max", 99.0)) <= 12.0 and int(S.get("bench_wall_stepped", 0)) > 200
		and int(S.get("bench_wall_piers", 0)) > 100 and root.find_child("BenchWallPiers", true, false) != null,
		"tallest course %.1f m, %d stepped segments, %d counterforts, %d shelves" % [float(S.get("bench_wall_course_max", 0.0)), int(S.get("bench_wall_stepped", 0)), int(S.get("bench_wall_piers", 0)), int(S.get("bench_wall_shelves", 0))])
	ok("  negative: in one course the tallest would be over 12 m", whole > 12.0, "%.1f m" % whole)
	# the walls' planting (the owner, 2026-12-20: "plant the ledges"): shrubs on the ledges, each standing on the town's ground there,
	# and creepers over the copings; the negative: the same shrubs 2 m up would float
	var off_g := 0
	var off_up := 0
	for tf: Transform3D in T.ledge_shrubs:
		var gy := float(GR.call("height_at", tf.origin.x, tf.origin.z))
		off_g += int(absf(tf.origin.y + 0.15 - gy) > 0.5)
		off_up += int(absf(tf.origin.y + 2.15 - gy) > 0.5)
	# (250: the flights' windows raised to the next street, 2026-12-23, narrowed some ledges under the 0.9 m a shrub takes)
	ok("the ledges are planted, every shrub on the ground, creepers over the copings", T.ledge_shrubs.size() > 250 and off_g * 20 < T.ledge_shrubs.size()
		and int(S.get("wall_creepers", 0)) > 300 and root.find_child("WallCreepers*", true, false) != null,
		"%d shrubs (%d off the ground), %d creepers" % [T.ledge_shrubs.size(), off_g, int(S.get("wall_creepers", 0))])
	ok("  negative: 2 m up the shrubs would be off the ground", off_up * 2 > T.ledge_shrubs.size(), "%d of %d" % [off_up, T.ledge_shrubs.size()])
	var C: Dictionary = T.census()
	ok("the census is the bake's (the page's quarters)", int(C.get("people", 0)) == int(((T.laid.get("counts", {}) as Dictionary)).get("people", -1)) and int(C.get("people", 0)) > 3000 and (C.get("byQuarter", {}) as Dictionary).size() == 7, str(C.get("byQuarter", {})))
	# walkers on the avenues
	await physics_frame
	await physics_frame
	# the far houses' shadows by their boxes (XaTown._tune_city): from afar every chunk's surfaces stop casting and its boxes
	# cast; come back, exactly the surfaces that cast before cast again
	var bn: Node = T.city_root.get_node("Buildings")
	var casting := func() -> Array:
		var a: Array = [0, 0]
		for c_v: Node in bn.get_children():
			var g := c_v as GeometryInstance3D
			if g == null or c_v.is_queued_for_deletion() or not g.visible or g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				continue
			a[1 if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY else 0] += 1
		return a
	var mid := T.city_root.global_transform * Vector3(float((lots[0] as Dictionary)["x"]), float((lots[0] as Dictionary)["y"]), float((lots[0] as Dictionary)["z"]))
	var cast0: Array = casting.call()
	KratorMultikitCity.update_shadow_stand_ins(T.city_root, mid + Vector3(0.0, 9000.0, 0.0))
	var cast1: Array = casting.call()
	KratorMultikitCity.update_shadow_stand_ins(T.city_root, mid)
	var cast2: Array = casting.call()
	for rec_v: Variant in ((T.city_root.get_meta("shadow_chunks") as Dictionary)["chunks"] as Array):
		var c_at: Vector3 = (rec_v as Dictionary)["c"]
		KratorMultikitCity.update_shadow_stand_ins(T.city_root, T.city_root.global_transform * c_at)
		if not bool((rec_v as Dictionary)["near"]):
			cast2[0] = -1
	ok("from afar the houses' shadows are cast by their boxes alone", cast1[0] == 0 and cast1[1] == int(S["shadow_chunks"]) and cast1[1] > 10, "%s surfaces and boxes near, %s far" % [str(cast0), str(cast1)])
	ok("  come back, the near chunks' surfaces cast again and the far ones' boxes", cast2[0] > 0 and cast2[0] < cast0[0] and cast2[1] > 0 and cast2[1] < cast1[1], str(cast2))
	ok("  negative: near, every casting surface is its own", cast0[0] > 100 and cast0[0] == int(S["shadow_casters"]) and cast0[1] == 0 and int(S["shadow_casters_split"]) == 0, str(cast0))
	# the plants' shadows (XaTown.update_plants): beside a planted chunk it casts and the far ones do not; from afar none
	var p0: Dictionary = T.plant_chunks[0]
	var pn: Node3D = (p0["nodes"] as Array)[0]
	var pc: Vector3 = (pn.get_parent() as Node3D).to_global(Vector3((p0["ck"].x + 0.5) * T.CHUNK_M, p0["y"], (p0["ck"].y + 0.5) * T.CHUNK_M))
	var pl_casting := func() -> int:
		return T.plant_chunks.filter(func(F: Dictionary) -> bool: return (F["nodes"] as Array).all(func(m: GeometryInstance3D) -> bool: return m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)).size()
	var pl0: int = pl_casting.call()
	T.update_plants(pc + Vector3(0.0, 9000.0, 0.0))
	var pl1: int = pl_casting.call()
	T.update_plants(pc)
	var pl2: int = pl_casting.call()
	var shrubs_in := 0
	for F: Dictionary in T.plant_chunks:
		for m: Node in (F["nodes"] as Array):
			shrubs_in += (m as MultiMeshInstance3D).multimesh.instance_count if m is MultiMeshInstance3D else 0
	ok("the ledge plants cast shadows near the eye alone, every shrub in a chunk", pl0 == T.plant_chunks.size() and pl0 > 5 and pl1 == 0 and pl2 > 0 and pl2 < pl0 and bool(p0["cast"]) and shrubs_in == T.ledge_shrubs.size(),
		"%d chunks: %d casting at first, %d from afar, %d beside one; %d shrubs of %d" % [T.plant_chunks.size(), pl0, pl1, pl2, shrubs_in, T.ledge_shrubs.size()])

	# the far houses joined (XaTown._merge_far): every house in one far batch; past the range the joined stand for the pieces
	# and near again the pieces alone, never both, never neither
	var far_n := 0
	var by_design := {}
	for L_v: Variant in lots:
		var dk := str((L_v as Dictionary)["kit"]) + ":" + str((L_v as Dictionary)["key"]) + "#" + str(int((L_v as Dictionary).get("v", 0)))
		by_design[T.far_meshes.get(dk)] = int(by_design.get(T.far_meshes.get(dk), 0)) + 1
	var tri_bad := 0
	for F_v: Variant in T.far_chunks:
		for fn_v: Node in ((F_v as Dictionary)["far"] as Array):
			var fn := fn_v as MultiMeshInstance3D
			if fn == null:
				continue   # (a chunk's panes: below)
			far_n += fn.multimesh.instance_count
			by_design[fn.multimesh.mesh] = int(by_design.get(fn.multimesh.mesh, 0)) - fn.multimesh.instance_count
	var state := func() -> Array:   # [chunks by their pieces, chunks joined, chunks both or neither]
		var a: Array = [0, 0, 0]
		for F_v: Variant in T.far_chunks:
			var fine: Array = (F_v as Dictionary)["fine"]
			var far: Array = (F_v as Dictionary)["far"]
			var nf := fine.filter(func(m: Node3D) -> bool: return m.visible).size()
			var nj := far.filter(func(m: Node3D) -> bool: return m.visible).size()
			a[0 if nf == fine.size() and nj == 0 else (1 if nf == 0 and nj == far.size() else 2)] += 1
		return a
	for pid: String in T.far_meshes:
		tri_bad += 0 if (T.far_meshes[pid] as ArrayMesh).get_surface_count() == 1 else 1
	var fs0: Array = state.call()
	T.update_far(mid + Vector3(0.0, 9000.0, 0.0))
	var fs1: Array = state.call()
	T.update_far(mid)
	var fs2: Array = state.call()
	ok("every house has its joined far one, one surface a design", far_n + int(by_design.get(null, 0)) == lots.size() and int(by_design.get(null, 0)) <= 5
		and by_design.keys().all(func(k: Variant) -> bool: return k == null or by_design[k] == 0) and tri_bad == 0 and T.far_meshes.size() > 50,
		"%d of %d houses (%d of designs with nothing over 6 m), %d designs; %d far batches for %d, %d tris, made in %d ms" % [far_n, lots.size(), int(by_design.get(null, 0)), T.far_meshes.size(), S["far_batches"], S["far_for"], S["far_tris"], S["ms_far_merge"]])
	# their LODs a colour at a time (XaTown._colour_lods): at every step each colour still shows its area (white boards over a
	# black backing); the engine's own over the whole mesh lose fronts
	var lost := [0, 0]
	var lost_ex := ""
	var no_lod := 0
	var lod_tris := [0, 0, 0]   # the designs' whole; at 0.25 m; at 1 m
	var t_lod := 0
	for pid: String in T.far_meshes:
		var ja := (T.far_meshes[pid] as ArrayMesh).surface_get_arrays(0)
		var jv: PackedVector3Array = ja[Mesh.ARRAY_VERTEX]
		var jc: PackedColorArray = ja[Mesh.ARRAY_COLOR]
		var jall: PackedInt32Array = ja[Mesh.ARRAY_INDEX]
		var had := {}
		var parts: Dictionary = XaTown._by_colour(jc, jall)
		for k: int in parts:
			had[k] = XaTown._shown(jv, parts[k])
		var lose := func(ix: PackedInt32Array, e: float) -> int:
			var now: Dictionary = XaTown._by_colour(jc, ix)
			var n := 0
			for k: int in had:
				n += 0 if XaTown._kept(had[k], XaTown._shown(jv, now.get(k, PackedInt32Array())), e) else 1
			return n
		var tl := Time.get_ticks_msec()
		var L2: Dictionary = XaTown._colour_lods(jv, ja[Mesh.ARRAY_NORMAL], jc, jall)
		t_lod += Time.get_ticks_msec() - tl
		no_lod += 1 if L2.is_empty() else 0
		var at := [jall.size(), jall.size()]
		for e: float in L2:
			var nl: int = lose.call(L2[e], e)
			lost[0] += nl
			if nl > 0:
				lost_ex = "%s at %.2f" % [pid, e]
			for q in 2:
				if e <= [0.25, 1.0][q]:
					at[q] = (L2[e] as PackedInt32Array).size()
		lod_tris[0] += jall.size() / 3
		lod_tris[1] += at[0] / 3
		lod_tris[2] += at[1] / 3
		var im := ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, ja)
		im.generate_lods(25.0, 60.0, [])
		lost[1] += lose.call(im.get_surface_lod_indices(0, 0), im.get_surface_lod_size(0, 0)) if im.get_surface_lod_count(0) > 0 else 0
	ok("  no far step loses a colour's front", lost[0] == 0 and no_lod <= 3 and lod_tris[2] * 2 < lod_tris[0],
		"%d lost %s; %d designs with no step; %d tris, %d at 0.25 m, %d at 1 m; made in %d ms" % [lost[0], lost_ex, no_lod, lod_tris[0], lod_tris[1], lod_tris[2], t_lod])
	ok("    negative: the whole mesh simplified at once does at its first step", lost[1] > 50, "%d colours in %d designs" % [lost[1], T.far_meshes.size()])
	ok("  the far batches are a tenth of the pieces' or fewer", int(S["far_batches"]) * 10 <= int(S["far_for"]), "%d for %d" % [S["far_batches"], S["far_for"]])
	ok("from afar every chunk is drawn joined, come back the near ones by their pieces", fs1[1] == T.far_chunks.size() and fs1[2] == 0 and fs2[0] > 0 and fs2[1] > 0 and fs2[2] == 0, "%s far, %s back" % [str(fs1), str(fs2)])
	# the panes joined a chunk (XaTown._far_glass): as many triangles as the houses' own, each inside its chunk's houses, on a
	# pack's own material; and no piece that ends by 280 m is hidden within that of its chunk
	var pane_tris := [0, 0]   # joined, the houses' own
	var pane_bad := 0
	var small_bad := [0, 0]   # chunks whose small pieces are hidden within their reach; hidden at all
	for L: Dictionary in lots:
		var pp := str(L["kit"]) + ":" + str(L["key"]) + "#" + str(int(L.get("v", 0)))
		if T.far_meshes.has(pp):
			for s: Dictionary in (T.city.protos[pp]["surfaces"] as Array):
				if (bool(s["glass"]) or bool(s["emissive"])) and s.get("_sm_") != null and (s["_sm_"] as ArrayMesh).get_aabb().get_longest_axis_size() >= T.FAR_SIZE_M:
					pane_tris[1] += (s["arrays"][Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	T.update_far(mid)
	for F: Dictionary in T.far_chunks:
		for gn_v: Node in (F["far"] as Array):
			var gn := gn_v as MeshInstance3D
			if gn == null:
				continue
			pane_tris[0] += (gn.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
			pane_bad += 0 if gn.position == F["c"] and gn.mesh.surface_get_material(0) is BaseMaterial3D and gn.get_aabb().size.length() < 2.0 * (float(F["small_m"]) - T.SMALL_END_M) else 1
		var shown := (F["small"] as Array).all(func(m: Node3D) -> bool: return m.visible)
		var away := (T.city_root.global_transform * (F["c"] as Vector3)).distance_to(mid)
		small_bad[1] += 0 if shown else 1
		small_bad[0] += 1 if not shown and away < float(F["small_m"]) else 0
	ok("the far panes are the houses' own, joined a chunk", pane_tris[0] == pane_tris[1] and pane_tris[0] > 1000 and pane_bad == 0 and int(S["far_glass"]) * 2 <= int(S["far_glass_for"]),
		"%d of %d tris, %d meshes for %d batches, %s kinds" % [pane_tris[0], pane_tris[1], S["far_glass"], S["far_glass_for"], str(S["far_glass_mats"])])
	ok("the small pieces hidden only past their own range", small_bad[0] == 0 and small_bad[1] > 0, "%d of %d chunks hidden from the middle, %d too near; %d pieces" % [small_bad[1], T.far_chunks.size(), small_bad[0], S["far_small"]])
	ok("  negative: at first every chunk is drawn by its pieces", fs0[0] == T.far_chunks.size() and fs0[1] == 0, str(fs0))
	# no box stands through its own roof (each cell it covers has its roof over the box's top)
	var through := [0, 0, 0]   # boxes checked, boxes through a roof, pieces whose one box of 0.72 of the height would be
	for pid: String in T.roof_boxes:
		var RG: Dictionary = XaTown.roof_grid(T.city.protos[pid])
		var h: PackedFloat32Array = RG["h"]
		var top := 0.0
		for v: float in h:
			top = maxf(top, v - float(RG["y0"]))
		var over := func(lo: Vector3, hi: Vector3) -> bool:
			for j in range(16):
				for i in range(16):
					var cx := float(RG["x0"]) + (i + 0.5) * float(RG["cx"])
					var cz := float(RG["z0"]) + (j + 0.5) * float(RG["cz"])
					if cx > lo.x and cx < hi.x and cz > lo.z and cz < hi.z and h[j * 16 + i] < hi.y:
						return true
			return false
		for bx: Transform3D in T.roof_boxes[pid]:
			var half := bx.basis.get_scale() * 0.5
			through[0] += 1
			through[1] += 1 if over.call(bx.origin - half, bx.origin + half) else 0
		var g0 := Vector3(float(RG["x0"]), float(RG["y0"]), float(RG["z0"]))
		var gs := Vector3(float(RG["cx"]) * 16.0, top, float(RG["cz"]) * 16.0)
		through[2] += 1 if over.call(g0 + gs * Vector3(0.09, 0.0, 0.09), g0 + gs * Vector3(0.91, 0.72, 0.91)) else 0
	ok("no shadow box stands through its own roof", through[0] > 100 and through[1] == 0 and int(S["shadow_boxes"]) >= lots.size(),
		"%d of %d boxes, %d placed on %d lots, fitted in %d ms" % [through[1], through[0], S["shadow_boxes"], lots.size(), S["ms_shadow_boxes"]])
	ok("  negative: one box a building, 0.72 of its height, would on many", through[2] > 10, "%d of %d pieces" % [through[2], T.roof_boxes.size()])
	var G: RefCounted = T.ground
	var cases: Array = []
	for w_v: Variant in (T.laid["ways"] as Array):
		var w: Dictionary = w_v
		if str(w["cls"]) != "avenue" or cases.size() >= 12:
			continue
		var P: Array = w["pts"]
		# the ways are resampled every 2 m: a run of 9 points (16 m) as the leg walked
		for i in range(0, P.size() - 9, maxi(9, P.size() / 3)):
			var a := Vector2(float(P[i][0]), float(P[i][1]))
			var b := Vector2(float(P[i + 8][0]), float(P[i + 8][1]))
			if a.distance_to(b) < 12.0:
				continue
			var d := (b - a).normalized()
			cases.append([a + d * 2.0, d, "street"])
			if cases.size() >= 12:
				break
	# into a building: from 4 m behind a lot's box, walking at its centre (its back: a hill-town building's door is on its street
	# front, so a walker aimed at the front's middle walks in through the door). Only solid lots: a hollow one (xanadu/xa_rooms.gd
	# walkable, its rooms open, its walls cut by its doors: the court houses, the guild halls) is walked into on purpose
	var nb := 0
	for L_v: Variant in T._plan_lots():
		if nb >= 10:
			break
		var L: Dictionary = L_v
		if str(L["key"]).begins_with("qb_chorten") or float(L["w"]) < 6.0 or XaRooms.walkable(str(L["key"]), int(L.get("v", 0))):
			continue
		var ry := float(L["ry"])
		var fwd := Vector2(sin(ry), cos(ry))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var kd: Dictionary = T._kit_dims(str(L["kit"]), str(L["key"]))
		var dd := float(kd.get("d", L["d"]))
		var st := c - fwd * (dd * 0.5 + 4.0)
		# (only a lot whose back is on its own level: behind a lot at a terrace wall's foot the start is on the walk along the
		# next top, and a walker off its coping lands on the roof, not at the wall)
		if absf(float(G.call("height_at", st.x, st.y)) - float(G.call("height_at", c.x, c.y))) > 1.5:
			continue
		cases.append([st, fwd, "wall", c, dd * 0.46, str(L["key"])])
		nb += 1
	var bodies: Array = []
	for c_v: Variant in cases:
		var s: Vector2 = c_v[0]
		bodies.append(walker(root, Vector3(s.x, float(G.call("height_at", s.x, s.y)) + 0.4, s.y)))
	for _i in range(240):
		for j in range(bodies.size()):
			var w: CharacterBody3D = bodies[j]
			var d2: Vector2 = cases[j][1]
			var v := Vector3(d2.x * 1.6, w.velocity.y - 9.8 / 60.0, d2.y * 1.6)
			if w.is_on_floor():
				v.y = minf(v.y, 0.0)
			w.velocity = v
			w.move_and_slide()
		await physics_frame
	var on := [0, 0]
	var stopped := [0, 0]
	var notes: Array = []
	for j in range(bodies.size()):
		var c: Array = cases[j]
		var w: CharacterBody3D = bodies[j]
		var p := Vector2(w.global_position.x, w.global_position.z)
		var gy := float(G.call("height_at", p.x, p.y))
		if c[2] == "street":
			on[1] += 1
			if absf(w.global_position.y - gy) < 0.6 and p.distance_to(c[0]) > 4.0:
				on[0] += 1
			elif notes.size() < 4:
				notes.append("street walker at %.1f over the ground, %.1f m on" % [w.global_position.y - gy, p.distance_to(c[0])])
		else:
			stopped[1] += 1
			# the collider is the kit's footprint at 92%: a walker's centre stops a capsule radius (0.3) outside it
			if p.distance_to(c[3]) > float(c[4]) + 0.1:
				stopped[0] += 1
			elif notes.size() < 6:
				notes.append("%s: %.1f m from its centre, its wall at %.1f" % [c[5], p.distance_to(c[3]), c[4]])
	ok("walkers on the avenues stand on the ground and walk on (4 s at 1.6 m/s)", on[1] >= 6 and on[0] == on[1], "%d of %d; %s" % [on[0], on[1], "; ".join(notes)])
	ok("  negative: walked into a building, a walker stops at its wall", stopped[1] >= 6 and stopped[0] == stopped[1], "%d of %d; %s" % [stopped[0], stopped[1], "; ".join(notes)])
	# up the stairs (the owner, 2026-12-21: "the streets and staircases that go between terrace levels ... are unwalkable"): a
	# walker at each stair lane's crossing of a bench, on the street, walks the flights' route (build_walls flight_routes: the
	# lower flight's foot in the lane, each flight, its landing) and must end on the top landing, at its height; the negative:
	# from the same street straight at the top, with no flights to follow, none gets up the wall
	var R: Array = T.flight_routes
	# the 4 m cells at the walls' feet: read between their nodes (bilinear), uncapped they stand over the street at the flights'
	# feet (the slope from a wall's foot to its top across one cell); held under the town's ceiling they never do
	var gb: Node = root.find_child("TownGroundBody", true, false)
	var proud := [0, 0]
	var cells := func(x: float, z: float, capped: bool) -> float:
		var fx := (x - float(GR.x0)) / float(GR.step)
		var fz := (z - float(GR.z0)) / float(GR.step)
		var v: Array = []
		for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			var nx_ := float(GR.x0) + (floori(fx) + o.x) * float(GR.step)
			var nz_ := float(GR.z0) + (floori(fz) + o.y) * float(GR.step)
			var h := float(GR.call("height_at", nx_, nz_))
			v.append(minf(h, float(GR.call("col_low_at", nx_, nz_))) if capped else h)
		var tx := fx - floori(fx)
		var tz := fz - floori(fz)
		return lerpf(lerpf(v[0], v[1], tx), lerpf(v[2], v[3], tx), tz)
	for r_v: Variant in R:
		var rt: Array = (r_v as Dictionary)["route"]
		var fi := int((r_v as Dictionary).get("foot", 1))
		for pi_ in [fi, fi + 1]:
			var q: Vector3 = rt[pi_]
			var g := float(GR.call("height_at", q.x, q.z))
			if float(cells.call(q.x, q.z, true)) > g + 0.05:
				proud[0] += 1
			if float(cells.call(q.x, q.z, false)) > g + 0.3:
				proud[1] += 1
	ok("the town carries its own 1 m ground at the walls, the walker's 4 m cells held under it (none over a flight's foot)", gb != null and held > 1000 and proud[0] == 0,
		"%d nodes held, %d of %d feet with a cell over them" % [held, proud[0], R.size() * 2])
	ok("  negative: uncapped, the 4 m cells stand over the flights' feet", proud[1] > 0, "%d of %d" % [proud[1], R.size() * 2])
	var ups: Array = []
	for k in range(2):
		var wk: Array = []
		for r_v: Variant in R:
			var rt: Array = (r_v as Dictionary)["route"]
			var a0: Vector3 = rt[0]
			wk.append(walker(root, a0 + Vector3(0.0, 0.5, 0.0)))
		var at: Array = []
		at.resize(R.size())
		at.fill(1)
		for _i in range(60 * 100):
			var moving := false
			for j in range(wk.size()):
				var rt: Array = (R[j] as Dictionary)["route"]
				var w: CharacterBody3D = wk[j]
				var tgt: Vector3 = rt[rt.size() - 1] if k == 1 else rt[mini(int(at[j]), rt.size() - 1)]
				var d2 := Vector2(tgt.x - w.global_position.x, tgt.z - w.global_position.z)
				if k == 0 and d2.length() < 0.35 and int(at[j]) < rt.size() - 1:
					at[j] = int(at[j]) + 1
				if d2.length() < 0.25:
					w.velocity = Vector3(0.0, minf(w.velocity.y, 0.0) - 9.8 / 60.0, 0.0)
				else:
					moving = true
					var hv := d2.normalized() * 1.6
					w.velocity = Vector3(hv.x, (0.0 if w.is_on_floor() else w.velocity.y) - 9.8 / 60.0, hv.y)
				w.move_and_slide()
			await physics_frame
			if not moving:
				break
		var good := 0
		var bad: Array = []
		for j in range(wk.size()):
			var rt: Array = (R[j] as Dictionary)["route"]
			var e: Vector3 = rt[rt.size() - 1]
			var w: CharacterBody3D = wk[j]
			var hz := Vector2(e.x - w.global_position.x, e.z - w.global_position.z).length()
			if hz < 1.0 and absf(w.global_position.y - (e.y + 0.1)) < 0.6:
				good += 1
			elif bad.size() < 6:
				bad.append("%s %s: %.1f m short, %.1f m under the top (leg %d of %d)" % [(R[j] as Dictionary)["way"], (R[j] as Dictionary)["bench"], hz, e.y + 0.1 - w.global_position.y, int(at[j]), rt.size() - 1])
			w.queue_free()
		ups.append([good, bad])
	ok("every stair lane's flights are walked up from the street to the top of the wall", R.size() > 40 and int(ups[0][0]) == R.size(),
		"%d of %d crossings; %s" % [int(ups[0][0]), R.size(), "; ".join(ups[0][1])])
	ok("  negative: straight at the wall, with no flights to follow, none gets up", int(ups[1][0]) == 0, "%d of %d" % [int(ups[1][0]), R.size()])
	print("xa_theodiga_town_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
