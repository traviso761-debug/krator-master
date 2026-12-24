extends SceneTree
## THE INDOOR LAYERS on a native building pack (krator/indoor_split.gd, KratorMultikitCity.split_indoor, KitLighting
## INDOOR LAYERS), headless, one pack:
##   & <godot> --headless --path godot -s res://tests/native_indoor_layers_test.gd [-- --pack=civic-trade] [--dump=<dir>]
## The interior lamps are unshadowed: on both layers each lit whatever its range reached, through walls and roofs (warm
## light on the roofs of the lower blocks beside a lit taller one). With the faces split by side and the lamps in rooms on
## the indoor layer only, per piece:
##   1. every piece that records an enclosed room is split; every face kept (in + out >= the surface's triangles)
##   2. THE LEAK: the faces each lamp reaches (in range, facing it) that the piece's own walls, floors and roofs hide from it
##      (a ray from the lamp is stopped) and that look out (not in a room, not facing into one): lit before (layer 1, the
##      lamp on both layers), now on the outside layer the lamp does not light. Their area left lit must be under LEAK_MAX
##      (10%) of the area lit before (what is left: the reveals and thresholds of the other doors, kept on the indoor layer)
##   3. NOT DARKER INSIDE: the faces each lamp sees directly (in range, facing it, the ray clear) inside a room's box: none
##      may be on the outside layer. Those it sees through an opening outside the rooms (the yard through a door) are
##      reported: the threshold's own faces are kept on the indoor layer
##   4. roof tops (role roof, facing up, outside every room) never on the indoor layer; the floors' tops in a room always on it
##   5. the built city: the "_in" MultiMeshes on layers 1 + 2, the "_ex" on layer 1; every lamp standing in an enclosed room
##      lights layer 2 only, every other lamp both
##  Negatives: the same pack with split_indoor off has no split piece, no "_in" batch and every lamp on both layers, and
##  its leak (2) is the whole of the lit-before area; a lamp moved outside the rooms keeps both layers.
## --dump=<dir> writes each piece's faces by side (<key>.f32: per triangle 9 floats + its side 1/0) for an inspection render.

const IndoorSplit := preload("res://krator/indoor_split.gd")
const KitLighting := preload("res://krator/kit_lighting.gd")
var dir := "res://data/buildings"   # --dir=res://data/kits: a JS kit (its pieces split by their interiorBox)
var max_pieces := 0                 # --max=N: the first N pieces only
const SPACING := 150.0
const LEAK_MAX := 0.10   # the share of the hidden outside faces a piece's lamps lit before that they may still light
const OCCLUDE_SKIP := ["lamp", "metal", "bronze", "brass", "copper", "glaze", "lens", "pane", "vessel", "liquid", "cloth",
	"fabric", "felt", "hide", "fleece", "loden", "plank", "timber"]

var passes := 0
var fails := 0
var pack := "civic-trade"
var dump_dir := ""
var tick := 0
var started := false
var done := false


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  " + detail) if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, "  (", detail, ")")


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pack="):
			pack = a.substr(7)
		elif a.begins_with("--dump="):
			dump_dir = a.substr(7)
		elif a.begins_with("--dir="):
			dir = a.substr(6)
		elif a.begins_with("--max="):
			max_pieces = int(a.substr(6))
	if dump_dir != "":
		DirAccess.make_dir_recursive_absolute(dump_dir)


func _process(_dt: float) -> bool:
	if done:
		print("native_indoor_layers_test: %d passed, %d failed" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	tick += 1
	if tick == 3 and not started:
		started = true
		_run()
	return false


func _role(s: Dictionary) -> String:
	return str(s.get("fam", "")).get_slice(".", 0)


## the lots of every proto in the pack, one per proto, SPACING apart
func _lots(city: KratorMultikitCity) -> Array:
	var out: Array = []
	var keys: Array = []
	for pid_v in city.protos.keys():
		if str(pid_v).begins_with(pack + ":"):
			keys.append(str(pid_v))
	keys.sort()
	if max_pieces > 0:
		keys = keys.slice(0, max_pieces)
	var i := 0
	for pid: String in keys:
		var pm: Dictionary = (city.protos[pid] as Dictionary)["meta"]
		out.append({"pid": pid, "lot": {"kit": pack, "key": str(pm["key"]), "v": int(pm["v"]), "x": float(i) * SPACING, "z": 0.0,
			"ry": 0.0, "tag": "%s_%d" % [pack, i]}, "off": Vector3(float(i) * SPACING, 0, 0)})
		i += 1
	return out


## [centroid, normal, area, part ("in" / "ex" / "both")] of every face a piece draws, in its frame
func _faces(P: Dictionary) -> Array:
	var out: Array = []
	for s_v in (P["surfaces"] as Array):
		var s: Dictionary = s_v
		var parts: Array = []
		if s.has("indoor"):
			parts = [["in", (s["indoor"] as Dictionary)["in"]], ["ex", (s["indoor"] as Dictionary)["ex"]]]
		else:
			parts = [["both" if bool(P.get("indoor", false)) else "ex", s["arrays"]]]
		for pa in parts:
			var arr: Array = pa[1]
			if arr.is_empty():
				continue
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
			var IX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
			var nt := IX.size() / 3 if IX.size() > 0 else V.size() / 3
			for t in nt:
				var i0 := IX[t * 3] if IX.size() > 0 else t * 3
				var i1 := IX[t * 3 + 1] if IX.size() > 0 else t * 3 + 1
				var i2 := IX[t * 3 + 2] if IX.size() > 0 else t * 3 + 2
				var a := V[i0]
				var b := V[i1]
				var c := V[i2]
				var area := 0.5 * (b - a).cross(c - a).length()
				var n := (N[i0] + N[i1] + N[i2]).normalized() if N.size() == V.size() else (c - a).cross(b - a).normalized()
				out.append([(a + b + c) / 3.0, n, area, str(pa[0]), _role(s), a, b, c])
	return out


## a static body of the piece's walls, floors and roofs (no glass, glow, fittings or furniture metal/cloth), at `off`
func _occluder(P: Dictionary, off: Vector3) -> StaticBody3D:
	var faces := PackedVector3Array()
	for s_v in (P["surfaces"] as Array):
		var s: Dictionary = s_v
		if bool(s.get("glass", false)) or bool(s.get("emissive", false)) or bool(s.get("non_structural", false)) or _role(s) in OCCLUDE_SKIP:
			continue
		var arr: Array = s["arrays"]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var IX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		var nt := IX.size() / 3 if IX.size() > 0 else V.size() / 3
		for t in nt:
			for k in 3:
				faces.append(V[IX[t * 3 + k] if IX.size() > 0 else t * 3 + k] + off)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := ConcavePolygonShape3D.new()
	sh.backface_collision = true
	sh.set_faces(faces)
	cs.shape = sh
	sb.add_child(cs)
	return sb


## the top of the highest room under p whose footprint holds p (in x and z), else p's own height
func _room_top(rooms: PackedFloat32Array, p: Vector3) -> float:
	var best := -INF
	var top := p.y
	for ri in rooms.size() / 6:
		var o := ri * 6
		if p.x >= rooms[o] - 0.3 and p.x <= rooms[o + 3] + 0.3 and p.z >= rooms[o + 2] - 0.3 and p.z <= rooms[o + 5] + 0.3 \
				and p.y >= rooms[o + 1] and rooms[o + 1] > best:
			best = rooms[o + 1]
			top = rooms[o + 4]
	return top


func _in_any_room(rooms: PackedFloat32Array, p: Vector3, pad: float) -> bool:
	return IndoorSplit.in_room(rooms, p, pad)


func _run() -> void:
	# ---- A: split on ----
	var city := KratorMultikitCity.new(dir)
	var t0 := Time.get_ticks_msec()
	ok("pack %s loads" % pack, city.ensure_kit(pack))
	var km: Dictionary = city.kit_ms.get(pack, {})
	print("INFO  load %d ms; split %s ms over %s pieces (kit-prof %s)" % [Time.get_ticks_msec() - t0, str(km.get("surfaces.indoor_split", "?")),
		str(km.get("indoor_split_protos", "?")), JSON.stringify(km)])
	var lots := _lots(city)
	var plan_lots: Array = []
	for R in lots:
		plan_lots.append(R["lot"])
	var tb := Time.get_ticks_msec()
	var croot := city.build_plan({"lots": plan_lots})
	root.add_child(croot)
	print("INFO  build_plan %d ms; the indoor cuts %d ms over %d pieces" % [Time.get_ticks_msec() - tb, city.indoor_split_us / 1000, lots.size()])
	var bodies: Array = []
	for R in lots:
		var sb := _occluder(city.protos[R["pid"]], R["off"])
		root.add_child(sb)
		bodies.append(sb)
	for _w in 3:
		await physics_frame
	var space := root.get_world_3d().direct_space_state
	var rig: Dictionary = croot.get_meta("lighting_rig", {})
	var by_tag := {}
	for b_v in (rig.get("buildings", []) as Array):
		by_tag[str((b_v as Dictionary)["id"])] = b_v
	var tot_before := 0.0
	var tot_after := 0.0
	var tot_seen_in_dark := 0
	for R in lots:
		var pid: String = R["pid"]
		var P: Dictionary = city.protos[pid]
		var pm: Dictionary = P["meta"]
		var rooms_ctx := IndoorSplit.plan(pm, city.split_indoor_kits)
		var want_split := not rooms_ctx.is_empty()
		ok("%s split by side when it records enclosed rooms" % pid, bool(P.get("indoor", false)) == want_split, "rooms %d" % int(rooms_ctx.get("nr", 0)))
		if not want_split:
			continue
		var rooms: PackedFloat32Array = rooms_ctx["rooms"]
		var kept := true
		var n_in := 0
		var n_ex := 0
		var n_cut := 0
		for s_v in (P["surfaces"] as Array):
			var s: Dictionary = s_v
			if not s.has("indoor"):
				continue
			var ind: Dictionary = s["indoor"]
			n_in += int(ind["n_in"])
			n_ex += int(ind["n_ex"])
			n_cut += int(ind["cut"])
			if int(ind["n_in"]) + int(ind["n_ex"]) < int(s["tris"]):
				kept = false
		ok("%s every face kept (in %d + out %d, %d cut)" % [pid, n_in, n_ex, n_cut], kept and n_in > 0 and n_ex > 0)
		var faces := _faces(P)
		if dump_dir != "":
			var f := FileAccess.open(dump_dir.path_join(str(pm["key"]) + ".f32"), FileAccess.WRITE)
			for fc in faces:
				for v: Vector3 in [fc[5], fc[6], fc[7]]:
					f.store_float(v.x); f.store_float(v.y); f.store_float(v.z)
				f.store_float(1.0 if str(fc[3]) != "ex" else 0.0)
			f.close()
		# 4. roof tops out, floors in
		var roof_in := 0
		var floor_out := 0
		for fc in faces:
			var c: Vector3 = fc[0]
			var n: Vector3 = fc[1]
			if str(fc[4]) == "roof" and n.y > 0.3 and str(fc[3]) == "in" and not _in_any_room(rooms, c, 0.1):
				roof_in += 1
			if not bool(rooms_ctx.get("box", false)) and str(fc[4]) == "floor" and n.y > 0.5 and str(fc[3]) == "ex" and _in_any_room(rooms, c + Vector3(0, 0.05, 0), 0.0):
				floor_out += 1
		ok("%s roof tops on the outside layer, floors in rooms on the indoor layer" % pid, roof_in == 0 and floor_out == 0,
			"roof tops in %d, floors out %d" % [roof_in, floor_out])
		# 2, 3: per lamp
		var bset: Dictionary = by_tag.get(str(R["lot"]["tag"]), {})
		var lamps: Array = bset.get("artificial_lights", [])
		var mask_ok := true
		var n_ind := 0
		var before := 0.0
		var after := 0.0
		var seen_dark_in := 0
		var seen_dark_out := 0.0
		var seen_all := 0.0
		var resid: Array = []   # [area, role, centre, normal, side] of each outside face a lamp still lights through the piece
		var opening_lit := 0.0  # the openings' reveals and thresholds a lamp lights through the piece (kept inside)
		for l_v in lamps:
			var om := l_v as OmniLight3D
			var lp := om.position
			var in_r := bool(om.get_meta("interior", true)) and (_in_any_room(rooms, lp, 0.35))
			var want_mask := KitLighting.INDOOR_LAYER if in_r else KitLighting.BOTH_LAYERS
			if om.light_cull_mask != want_mask:
				mask_ok = false
			if om.light_cull_mask != KitLighting.INDOOR_LAYER:
				continue
			n_ind += 1
			var Lw := lp + (R["off"] as Vector3)
			var rng := om.omni_range
			for fc in faces:
				var c: Vector3 = fc[0]
				var d := lp - c
				var dl := d.length()
				if dl > rng or dl < 0.05 or float(fc[2]) < 0.002:
					continue
				var n: Vector3 = fc[1]
				if n.dot(d) < 0.05 * dl:
					continue
				var to := c + (R["off"] as Vector3) + d / dl * 0.03
				var q := PhysicsRayQueryParameters3D.create(Lw, to)
				q.hit_back_faces = true
				q.hit_from_inside = true
				var hit := space.intersect_ray(q)
				var occl := not hit.is_empty()
				var side := str(fc[3])
				var area := float(fc[2])
				if occl:
					# an outside face: not in a room and not looking into one (a partition's other face, lit through it
					# from the next room, is an inside face either way)
					# (a ceiling, a roof's lining or a beam over a room, facing down, is an inside face; an opening's
					# reveals and threshold are kept inside on purpose and counted apart)
					var rtop := _room_top(rooms, c)
					var ceiling := n.y < -0.3 and c.y - rtop < 3.0 and _in_any_room(rooms, Vector3(c.x, minf(c.y, rtop), c.z), 0.3)
					if IndoorSplit.in_opening(rooms_ctx, c, n):
						opening_lit += area
					elif not ceiling and not _in_any_room(rooms, c, 0.08) and not _in_any_room(rooms, c + n * 0.3, 0.3):
						before += area
						if side != "ex":
							after += area
							resid.append([area, str(fc[4]), c.snapped(Vector3.ONE * 0.1), n.snapped(Vector3.ONE * 0.1), side])
				else:
					seen_all += area
					if side == "ex":
						if _in_any_room(rooms, c, -0.05):
							seen_dark_in += 1
						else:
							seen_dark_out += area
		ok("%s lamps in enclosed rooms light the indoor layer only, the rest both" % pid, mask_ok and n_ind > 0, "%d of %d indoor-only" % [n_ind, lamps.size()])
		# the door spill: a spot in each of the first two doors, on both layers, aimed out through the opening
		var n_doors := 0
		var douts: Array = []
		for pd_v in ((pm["lighting"] as Dictionary).get("portals", []) as Array):
			if str((pd_v as Dictionary).get("kind", "")) in ["door", "arch", "gate"]:
				n_doors += 1
				var yw := float((pd_v as Dictionary).get("yaw", 0.0))
				douts.append(Vector3(sin(yw), 0, cos(yw)))
		var spills: Array = bset.get("spill_lights", [])
		var sp_ok := spills.size() == mini(2, n_doors)
		for k in spills.size():
			var sp := spills[k] as SpotLight3D
			var fwd := -sp.transform.basis.z
			sp_ok = sp_ok and sp.light_cull_mask == KitLighting.BOTH_LAYERS and fwd.y < -0.2 and Vector3(fwd.x, 0, fwd.z).normalized().dot(douts[k]) > 0.95
		ok("%s door spill: a spot in each of its first two doors (%d), both layers, aimed out and down" % [pid, n_doors], sp_ok, "%d spots" % spills.size())
		# the interior probe's box takes in outside faces of a stepped piece: its ambient and reflection stay indoors
		var iprobe: ReflectionProbe = bset.get("interior_probe", null)
		if iprobe != null:
			ok("%s interior probe reaches the indoor layer only" % pid, iprobe.reflection_mask == KitLighting.INDOOR_LAYER, "mask %d" % iprobe.reflection_mask)
		resid.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
		var by_role := {}
		for rs in resid:
			by_role[str(rs[1]) + "/" + str(rs[4])] = float(by_role.get(str(rs[1]) + "/" + str(rs[4]), 0.0)) + float(rs[0])
		ok("%s THE LEAK: outside faces a lamp reaches through the piece now unlit" % pid, before <= 0.0 or after <= LEAK_MAX * before,
			"hidden outside faces lit: before %.1f m2, after %.1f m2 (%.1f%%); left by role %s; largest %s; openings' reveals and thresholds lit through the piece %.1f m2" % [before, after,
			100.0 * after / maxf(before, 0.001), str(by_role), str(resid.slice(0, 3)), opening_lit])
		# (a JS kit's box room spans courtyards and roof terraces under the sky, outside by the cover: reported only)
		ok("%s NOT DARKER INSIDE: no face a lamp sees in a room is on the outside layer" % pid, seen_dark_in == 0 or bool(rooms_ctx.get("box", false)),
			"%d faces; seen outside the rooms through openings and now unlit %.1f of %.1f m2 seen" % [seen_dark_in, seen_dark_out, seen_all])
		tot_before += before
		tot_after += after
		tot_seen_in_dark += seen_dark_in
	print("INFO  pack %s: hidden outside faces lit by the lamps %.1f m2 before, %.1f m2 after" % [pack, tot_before, tot_after])
	ok("pack %s has a leak to fix (the lamps reach hidden outside faces)" % pack, tot_before > 1.0, "%.1f m2" % tot_before)
	# 5. the batches' layers
	var n_in_b := 0
	var n_ex_b := 0
	var lay_ok := true
	for mmi_v in croot.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := mmi_v as MultiMeshInstance3D
		var part := str(mmi.get_meta("krator_indoor_part", ""))
		if part == "in":
			n_in_b += 1
			lay_ok = lay_ok and mmi.layers == KitLighting.BOTH_LAYERS
		elif part == "ex":
			n_ex_b += 1
			lay_ok = lay_ok and mmi.layers == 1
	ok("pack %s batches: indoor parts on layers 1+2, outside parts on layer 1" % pack, lay_ok and n_in_b > 0 and n_ex_b > 0, "in %d, out %d" % [n_in_b, n_ex_b])
	# negative: a lamp outside the rooms keeps both layers
	if not lots.is_empty():
		var P0: Dictionary = city.protos[lots[0]["pid"]]
		var lm0: Dictionary = ((P0["meta"] as Dictionary)["lighting"] as Dictionary).duplicate(true)
		var b0: Array = lm0["bounds"]
		lm0["fixtures"] = [{"pos": [float(b0[3]) + 3.0, 2.5, float(b0[5]) + 3.0], "floorY": 0.0, "ceilY": 3.0, "interior": true, "range": 8.0}]
		var rig2 := KitLighting.create_rig(null, "neg")
		var bs2 := KitLighting.add_building_lights(rig2, {"id": "neg", "kit_id": pack, "piece_key": "neg", "lighting": lm0,
			"indoor_rooms": P0["indoor_rooms"]})
		var l2 := (bs2["artificial_lights"] as Array)[0] as OmniLight3D
		ok("NEGATIVE: a lamp outside the rooms keeps both layers", l2.light_cull_mask == KitLighting.BOTH_LAYERS)
		(rig2["root"] as Node).free()
	croot.queue_free()
	for b in bodies:
		(b as Node).queue_free()
	# ---- B: split off (the negative) ----
	var city2 := KratorMultikitCity.new(dir)
	city2.split_indoor = false
	city2.ensure_kit(pack)
	var n_split2 := 0
	for pid2 in city2.protos.keys():
		if bool((city2.protos[pid2] as Dictionary).get("indoor", false)):
			n_split2 += 1
	var root2 := city2.build_plan({"lots": plan_lots})
	root.add_child(root2)
	var in_b2 := 0
	for mmi_v in root2.find_children("*", "MultiMeshInstance3D", true, false):
		if (mmi_v as Node).has_meta("krator_indoor_part"):
			in_b2 += 1
	var both2 := true
	var spill2 := 0
	for b_v in ((root2.get_meta("lighting_rig", {}) as Dictionary).get("buildings", []) as Array):
		spill2 += ((b_v as Dictionary).get("spill_lights", []) as Array).size()
		var ip2: ReflectionProbe = (b_v as Dictionary).get("interior_probe", null)
		if ip2 != null and ip2.reflection_mask == KitLighting.INDOOR_LAYER:
			both2 = false
		for l_v in ((b_v as Dictionary)["artificial_lights"] as Array):
			if (l_v as OmniLight3D).light_cull_mask != KitLighting.BOTH_LAYERS:
				both2 = false
	ok("NEGATIVE: split_indoor off: no piece split, no indoor batch, every lamp on both layers (the leak as before), no door spill",
		n_split2 == 0 and in_b2 == 0 and both2 and spill2 == 0, "split %d, indoor batches %d, spills %d" % [n_split2, in_b2, spill2])
	root2.queue_free()
	KratorKmat.clear_shared_maps()
	for _w in 3:
		await process_frame
	done = true
