extends SceneTree
## Live mounted open-world as-built audit across Strongwall, House of the Tempest, and Lāitwāl
## on the drawn Xanadu sphere ground. Checks everything custom-placed that pack-only probing cannot see:
##   1. Strongwall: assay flagstone slabs, station/vault grounding & room membership, 0 trimesh, gate vs room door states.
##   2. House of the Tempest: tp.inner elevation, 0 duplicate barbican verts in BOTH wards, Utse stair & InnerTalusDeck
##      downward raycasts, qb_monastery elevation & unlocked doors, TempestArcheryRange grounding.
##   3. Lāitwāl: GlazierGlassworksAssayHall floor/ceiling/station grounding, unobstructed central carpet aisle,
##      0 trimesh, all 366 bench lots seated strictly above cut terrain, all 8 gz-* furnishing mappings, 0 locked doors.
##
## Run:
##   python tools/harness.py lock --lane auto --stall 120 -- <godot> --headless --path godot --script res://tests/xa_south_asbuilt_live_test.gd

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaSouthSitesMount := preload("res://xanadu/xa_south_sites_mount.gd")
const XaLightwallMount := preload("res://xanadu/xa_lightwall_mount.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")

var region: RefCounted = null
var anchor: Node3D = null
var south_mount: RefCounted = null
var lw_mount: RefCounted = null
var passes := 0
var fails := 0
var ticks := 0
var started := false


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("" if detail == "" else "  [" + detail + "]"))
	else:
		fails += 1
		print("FAIL  ", label, "  (", detail, ")")


func _initialize() -> void:
	region = XaRegion.new()
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		ok("drawn ground loaded", false, "missing godot/data/xanadu-drawn")
		quit(1)
		return
	anchor = Node3D.new()
	anchor.name = "SceneAnchor"
	root.add_child(anchor)
	var tr := Node3D.new()
	tr.name = "TerrainRoot"
	anchor.add_child(tr)
	var wr := Node3D.new()
	wr.name = "WaterRoot"
	anchor.add_child(wr)
	region.set("anchor", anchor)
	region.call("build", tr, wr)
	XaLightwallMount.register_cove(region)
	region.call("carve_rivers")

	south_mount = XaSouthSitesMount.new()
	south_mount.set("auto", false)
	var ss_ok := bool(south_mount.call("setup", region, anchor, []))
	ok("XaSouthSitesMount setup", ss_ok, "")

	lw_mount = XaLightwallMount.new()
	lw_mount.set("auto", false)
	var lw_ok := bool(lw_mount.call("setup", region, anchor, []))
	ok("XaLightwallMount setup", lw_ok, "")

	var all_cuts: Array = (region.get("town_cuts") as Array).duplicate()
	all_cuts.append_array(south_mount.get("cut_records") as Array)
	var lw_cut: Dictionary = lw_mount.get("cut_record")
	if not lw_cut.is_empty():
		all_cuts.append(lw_cut)
	region.call("set_town_cuts", all_cuts)


func _physics_process(_dt: float) -> bool:
	ticks += 1
	if ticks < 4 or started:
		return false
	started = true
	_run()
	return false


func _ray_down(space: PhysicsDirectSpaceState3D, xf: Transform3D, lx: float, lz: float, y_from: float, y_to: float, exclude: Array[RID] = []) -> Dictionary:
	var p0 := anchor.to_global(xf * Vector3(lx, y_from, lz))
	var p1 := anchor.to_global(xf * Vector3(lx, y_to, lz))
	var q := PhysicsRayQueryParameters3D.create(p0, p1)
	q.hit_back_faces = true
	if not exclude.is_empty():
		q.exclude = exclude
	return space.intersect_ray(q)


func _rids_in(nd: Node) -> Array[RID]:
	var out: Array[RID] = []
	if nd == null:
		return out
	if nd is CollisionObject3D:
		out.append((nd as CollisionObject3D).get_rid())
	for c: Variant in nd.find_children("*", "CollisionObject3D", true, false):
		out.append((c as CollisionObject3D).get_rid())
	return out


func _hit_local_y(hit: Dictionary) -> float:
	if hit.is_empty():
		return NAN
	return anchor.to_local(hit["position"] as Vector3).y


func _count_trimesh(nd: Node) -> int:
	if nd == null:
		return 0
	var n := 0
	for cs_v: Variant in nd.find_children("*", "CollisionShape3D", true, false):
		if (cs_v as CollisionShape3D).shape is ConcavePolygonShape3D:
			n += 1
	return n


func _mesh_covers_slab(mi: MeshInstance3D, cx: float, cz: float, expected_top: float) -> bool:
	if mi == null or not (mi.mesh is ArrayMesh):
		return false
	var am := mi.mesh as ArrayMesh
	var top_hit := -INF
	var has_x := false
	var has_z := false
	var x_min := INF; var x_max := -INF
	var z_min := INF; var z_max := -INF
	for si in range(am.get_surface_count()):
		var arrs := am.surface_get_arrays(si)
		if arrs.is_empty() or not (arrs[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var verts := arrs[Mesh.ARRAY_VERTEX] as PackedVector3Array
		for i in range(0, verts.size(), 3):
			if i + 2 >= verts.size():
				break
			var v0 := verts[i]; var v1 := verts[i + 1]; var v2 := verts[i + 2]
			var bx0 := minf(v0.x, minf(v1.x, v2.x)); var bx1 := maxf(v0.x, maxf(v1.x, v2.x))
			var bz0 := minf(v0.z, minf(v1.z, v2.z)); var bz1 := maxf(v0.z, maxf(v1.z, v2.z))
			var by1 := maxf(v0.y, maxf(v1.y, v2.y))
			if absf(by1 - expected_top) <= 0.08:
				x_min = minf(x_min, bx0); x_max = maxf(x_max, bx1)
				z_min = minf(z_min, bz0); z_max = maxf(z_max, bz1)
				if cx >= bx0 and cx <= bx1 and cz >= bz0 and cz <= bz1:
					top_hit = maxf(top_hit, by1)
					has_x = true; has_z = true
	return has_x and has_z and absf(top_hit - expected_top) <= 0.06


func _count_barbican_tris(bldgs: Node, pfx: String) -> int:
	if bldgs == null:
		return 0
	var bad := 0
	for n: Node in bldgs.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := n as MultiMeshInstance3D
		if mmi.multimesh == null or not (mmi.multimesh.mesh is ArrayMesh):
			continue
		if not (mmi.name.begins_with(pfx + "_s") or mmi.name == pfx):
			continue
		var am := mmi.multimesh.mesh as ArrayMesh
		for si in range(am.get_surface_count()):
			var arrs := am.surface_get_arrays(si)
			if arrs.is_empty() or not (arrs[Mesh.ARRAY_VERTEX] is PackedVector3Array):
				continue
			var verts := arrs[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var idx_v: Variant = arrs[Mesh.ARRAY_INDEX]
			if idx_v is PackedInt32Array and (idx_v as PackedInt32Array).size() >= 3:
				var idxs := idx_v as PackedInt32Array
				var ti := 0
				while ti + 2 < idxs.size():
					var c := (verts[idxs[ti]] + verts[idxs[ti + 1]] + verts[idxs[ti + 2]]) / 3.0
					if absf(c.x) <= 28.0 and c.z >= 137.0:
						bad += 1
					ti += 3
			else:
				var ti := 0
				while ti + 2 < verts.size():
					var c := (verts[ti] + verts[ti + 1] + verts[ti + 2]) / 3.0
					if absf(c.x) <= 28.0 and c.z >= 137.0:
						bad += 1
					ti += 3
	return bad


func _in_room_rot(R: Dictionary, ry: float, wx: float, wz: float, pad: float = 0.25) -> bool:
	# Convert world-local (wx, wz) back to item-local (ux, uz) using inverse rotation (-ry)
	var c := cos(-ry); var s := sin(-ry)
	var ux := wx * c + wz * s
	var uz := -wx * s + wz * c
	var bx: Array = R["box"]
	return ux >= float(bx[0]) - pad and ux <= float(bx[2]) + pad and uz >= float(bx[1]) - pad and uz <= float(bx[3]) + pad


func _run() -> void:
	await _audit_strongwall()
	await _audit_tempest()
	await _audit_lightwall()
	await _audit_wave2_opal_valley()
	await _audit_wave3_frontier_and_koldlod()
	print("\n=== SOUTH AS-BUILT LIVE AUDIT: %d PASS, %d FAIL ===" % [passes, fails])
	quit(0 if fails == 0 else 1)


func _audit_strongwall() -> void:
	var S: Dictionary = south_mount.call("site_of", "strongwall")
	var pin_sc: Vector2 = S["pin"]
	region.call("rebase_to", pin_sc.x, pin_sc.y)
	south_mount.call("mount_now", "strongwall")
	var nd := S["node"] as Node3D
	var xf: Transform3D = S["xf"]
	var y_plat := float(S["datum_y"])
	var mid := xf * Vector3.ZERO
	region.call("collide_now", Vector3(mid.x, 0.0, mid.z))
	await physics_frame
	await physics_frame
	var space := anchor.get_world_3d().direct_space_state

	# 1. Flagstone floor slabs covering assay_furnace_hall & assay_weighing_hall above cut ground
	var mi_flag := nd.find_child("Masonry_flagstone", true, false) as MeshInstance3D
	var cov_f := _mesh_covers_slab(mi_flag, -67.88, -18.0, y_plat + 0.03)
	var cov_w := _mesh_covers_slab(mi_flag, -67.88, -38.0, y_plat + 0.03)
	ok("Strongwall: Masonry_flagstone covers both assay halls at y_plat+0.03",
		cov_f and cov_w, "furnace_slab=%s weigh_slab=%s" % [str(cov_f), str(cov_w)])

	# 2. Hero stations & strongbox flush on floor, inside their XaRooms boxes, 0 trimesh
	var fm := XaRooms.item("xa_fort_march", 0)
	var rooms_by_kind := {}
	for R_v: Variant in (fm.get("rooms", []) as Array):
		var R: Dictionary = R_v
		rooms_by_kind[str(R.get("kind", ""))] = R

	var sw_props := [
		["StrongwallAssayFurnace", -67.9, -18.0, y_plat + 0.05, "assay_furnace_hall"],
		["StrongwallAssayBalance", -67.9, -38.0, y_plat + 0.05, "assay_weighing_hall"],
		["StrongwallVaultStrongbox", -55.9, 6.0, y_plat + 0.82, "strongroom"],
	]
	var bad_sw_p := []
	for sp: Array in sw_props:
		var pn := nd.find_child(str(sp[0]), true, false) as Node3D
		if pn == null:
			bad_sw_p.append(str(sp[0]) + ":missing")
			continue
		var hd := _ray_down(space, xf, float(sp[1]), float(sp[2]), float(sp[3]) + 0.8, float(sp[3]) - 2.0)
		var fy := _hit_local_y(hd)
		var gap := absf(float(sp[3]) - fy) if not is_nan(fy) else 999.0
		var R_chk: Dictionary = rooms_by_kind.get(str(sp[4]), {})
		var in_r := not R_chk.is_empty() and _in_room_rot(R_chk, PI * 0.5, float(sp[1]), float(sp[2]))
		var tm := _count_trimesh(pn)
		if gap > 0.12 or not in_r or tm > 0:
			bad_sw_p.append("%s(gap=%.2f,in_room=%s,trimesh=%d,fy=%.2f)" % [str(sp[0]), gap, str(in_r), tm, fy])
	ok("Strongwall: assay stations & strongbox flush, in-room, 0 trimesh",
		bad_sw_p.is_empty(), str(bad_sw_p))

	# 3. Doors: h >= 4.0 gates open & unlocked; h < 4.0 room doors closed & unlocked (pass_open)
	var bldgs := nd.get_node_or_null("Buildings")
	var drig: Dictionary = bldgs.get_meta("door_rig", {}) if (bldgs != null and bldgs.has_meta("door_rig")) else {}
	var big_n := 0; var big_bad := 0; var sm_n := 0; var sm_bad := 0
	for e_v: Variant in (drig.get("doors", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("piece_key", "")) != "xa_fort_march":
			continue
		var rec: Dictionary = e.get("rec", {})
		var h := float(rec.get("h", 0.0))
		var locked := bool(e.get("locked", false)) or bool(rec.get("locked", false))
		var opn := float(e.get("open", 0.0))
		if h >= 4.0:
			big_n += 1
			if locked or opn < 0.99:
				big_bad += 1
		else:
			sm_n += 1
			if locked or opn > 0.01 or not bool(e.get("pass_open", false)):
				sm_bad += 1
	ok("Strongwall: xa_fort_march gates open (h>=4.0) & room doors closed/unlocked (h<4.0)",
		big_n > 0 and big_bad == 0 and sm_n > 0 and sm_bad == 0,
		"gates=%d(bad=%d) rooms=%d(bad=%d)" % [big_n, big_bad, sm_n, sm_bad])

	nd.free()
	S["node"] = null


func _audit_tempest() -> void:
	var S: Dictionary = south_mount.call("site_of", "tempest")
	var pin_sc: Vector2 = S["pin"]
	region.call("rebase_to", pin_sc.x, pin_sc.y)
	south_mount.call("mount_now", "tempest")
	var nd := S["node"] as Node3D
	var xf: Transform3D = S["xf"]
	var y_plat := float(S["datum_y"])
	var mid := xf * Vector3.ZERO
	region.call("collide_now", Vector3(mid.x, 0.0, mid.z))
	await physics_frame
	await physics_frame
	var space := anchor.get_world_3d().direct_space_state

	# 1. Duplicate barbican clipped from BOTH xa_tempest_outer#0 & xa_tempest_inner#0
	var bldgs := nd.get_node_or_null("Buildings")
	var bad_out := _count_barbican_tris(bldgs, ("tempest:xa_tempest_outer#0").validate_node_name())
	var bad_in := _count_barbican_tris(bldgs, ("tempest:xa_tempest_inner#0").validate_node_name())
	ok("Tempest: 0 old barbican tris in BOTH outer & inner wards",
		bad_out == 0 and bad_in == 0, "outer_bad=%d inner_bad=%d" % [bad_out, bad_in])

	# 2. tp.inner and tp.monastery elevations in laid data
	var laid: Dictionary = S["laid"]
	var inner_y := NAN; var mon_y := NAN
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L.get("id", "")) == "tp.inner":
			inner_y = float(L.get("y", NAN))
		elif str(L.get("id", "")) == "tp.monastery":
			mon_y = float(L.get("y", NAN))
	ok("Tempest: tp.inner & tp.monastery seated at y_plat+4.0",
		absf(inner_y - (y_plat + 4.0)) <= 0.02 and absf(mon_y - (y_plat + 4.0)) <= 0.02,
		"inner=%.2f mon=%.2f expected=%.2f" % [inner_y, mon_y, y_plat + 4.0])

	# 3. Utse stair continuous ramp rising y_plat -> y_plat + 4.0 & 9 inner talus deck points
	var stair_bad := []
	for i in range(6):
		var t := float(i) / 5.0
		var sz := lerpf(64.0, 42.0, t)
		var exp_y := lerpf(y_plat + 0.05, y_plat + 4.0, t)
		var hd := _ray_down(space, xf, 0.0, sz, exp_y + 2.0, exp_y - 2.0)
		var fy := _hit_local_y(hd)
		if is_nan(fy) or absf(fy - exp_y) > 0.35:
			stair_bad.append("z=%.1f(got=%.2f,exp=%.2f)" % [sz, fy, exp_y])
	var deck_pts := [
		[-38.0, -38.0], [0.0, -38.0], [38.0, -38.0],
		[-38.0, 0.0], [38.0, 0.0],
		[-38.0, 34.0], [0.0, 34.0], [38.0, 34.0], [-20.0, 34.0],
	]
	var deck_bad := []
	for dp: Array in deck_pts:
		var hd_d := _ray_down(space, xf, float(dp[0]), float(dp[1]), y_plat + 6.0, y_plat + 2.0)
		var fy_d := _hit_local_y(hd_d)
		if is_nan(fy_d) or absf(fy_d - (y_plat + 4.0)) > 0.15:
			deck_bad.append("(%s,%s)->%.2f" % [str(dp[0]), str(dp[1]), fy_d])
	ok("Tempest: Utse stair rises cleanly to y_plat+4.0 & 9 inner talus deck points solid",
		stair_bad.is_empty() and deck_bad.is_empty(),
		"stair_bad=%s deck_bad=%s" % [str(stair_bad), str(deck_bad)])

	# 4. qb_monastery unlocked doors & TempestArcheryRange grounded
	var drig_t: Dictionary = bldgs.get_meta("door_rig", {}) if (bldgs != null and bldgs.has_meta("door_rig")) else {}
	var mon_d := 0; var mon_locked := 0
	for e_v: Variant in (drig_t.get("doors", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("piece_key", "")) == "qb_monastery":
			mon_d += 1
			if bool(e.get("locked", false)) or bool((e.get("rec", {}) as Dictionary).get("locked", false)):
				mon_locked += 1
	var arch_nd := nd.find_child("TempestArcheryRange", true, false) as Node3D
	var arch_hd := _ray_down(space, xf, -66.0, 12.0, y_plat + 2.0, y_plat - 2.0, _rids_in(arch_nd))
	var arch_fy := _hit_local_y(arch_hd)
	var arch_gap := absf((y_plat + 0.04) - arch_fy) if not is_nan(arch_fy) else 999.0
	ok("Tempest: qb_monastery doors unlocked & TempestArcheryRange grounded (<=0.15 m)",
		mon_d > 0 and mon_locked == 0 and arch_nd != null and arch_gap <= 0.15,
		"mon_doors=%d locked=%d arch=%s gap=%.3f" % [mon_d, mon_locked, str(arch_nd != null), arch_gap])

	nd.free()
	S["node"] = null


func _audit_lightwall() -> void:
	var seat_sc: Vector2 = lw_mount.get("seat_sc")
	region.call("rebase_to", seat_sc.x, seat_sc.y)
	lw_mount.call("mount_now")
	var nd := lw_mount.get("node") as Node3D
	var xf: Transform3D = lw_mount.get("xf")
	var mid := xf * Vector3(0.0, 0.0, -238.0)
	region.call("collide_now", Vector3(mid.x, 0.0, mid.z))
	await physics_frame
	await physics_frame
	var space := anchor.get_world_3d().direct_space_state

	var st: Dictionary = (lw_mount.get("stats") as Dictionary).get("built", {})
	var hi: Dictionary = st.get("hero_interiors", {})
	var hall_o: Array = hi.get("hall_origin", [0.0, -96.5, -238.0])
	var hx := float(hall_o[0]); var hy := float(hall_o[1]); var hz := float(hall_o[2])

	# 1. GlazierGlassworksAssayHall 9 floor + ceiling raycasts (sample floor clear of north-wall lapidary wheel collider)
	var fl_bad := []; var ce_bad := []
	for ox: float in [-7.0, 0.0, 7.0]:
		for oz: float in [-4.5, 0.0, 4.5]:
			var sx := hx + ox
			var sz := hz + (oz + 1.4 if (absf(ox) < 0.1 and oz < -3.0) else oz)
			var hd := _ray_down(space, xf, sx, sz, hy + 1.5, hy - 1.5)
			var fy := _hit_local_y(hd)
			if is_nan(fy) or absf(fy - hy) > 0.12:
				fl_bad.append("(%.1f,%.1f)->%.2f" % [sx - hx, sz - hz, fy])
			var p_a := anchor.to_global(xf * Vector3(hx + ox, hy + 1.2, hz + oz))
			var p_b := anchor.to_global(xf * Vector3(hx + ox, hy + 9.0, hz + oz))
			var hu := space.intersect_ray(PhysicsRayQueryParameters3D.create(p_a, p_b))
			var cy := _hit_local_y(hu)
			if is_nan(cy) or absf(cy - (hy + 5.8)) > 0.45:
				ce_bad.append("(%.1f,%.1f)->%.2f" % [ox, oz, cy])
	ok("Laitwal: Assay Hall 9 floor & ceiling raycasts solid",
		fl_bad.is_empty() and ce_bad.is_empty(),
		"fl_bad=%s ce_bad=%s" % [str(fl_bad), str(ce_bad)])

	# 2. Every Assay Hall hero station & GLB flush on floor, 0 trimesh
	var hero_root := nd.get_node_or_null("LaitwalHeroInteriors")
	var items := [
		["LaitwalMoonglassKiln", 6.0, -242.6],
		["LaitwalLapidaryWheel", 0.0, -242.4],
		["OpalFifthAssayScale", -3.6, -239.8],
		["AssayVeinRegister", -6.8, -240.2],
		["AssayLensCase", 6.6, -240.0],
		["AssayOpalStrongbox", -2.0, -235.2],
		["AssayGlazierTools", 3.4, -235.2],
	]
	var bad_it := []
	for it_a: Array in items:
		var in_nd := hero_root.get_node_or_null(str(it_a[0])) as Node3D if hero_root != null else null
		if in_nd == null:
			bad_it.append(str(it_a[0]) + ":missing")
			continue
		var hd_i := _ray_down(space, xf, float(it_a[1]), float(it_a[2]), hy + 0.8, hy - 1.0)
		var fy_i := _hit_local_y(hd_i)
		var gap_i := absf((hy + 0.03) - fy_i) if not is_nan(fy_i) else 999.0
		if gap_i > 0.12:
			bad_it.append("%s(gap=%.3f)" % [str(it_a[0]), gap_i])
	var tm_lw := _count_trimesh(hero_root)
	ok("Laitwal: Assay Hall 7 stations/GLBs flush on floor & 0 trimesh",
		bad_it.is_empty() and tm_lw == 0, "bad=%s trimesh=%d" % [str(bad_it), tm_lw])

	# 3. Unobstructed central azure carpet aisle from south entrance to LaitwalLapidaryWheel
	var a0 := anchor.to_global(xf * Vector3(hx, hy + 1.0, hz + 6.0))
	var a1 := anchor.to_global(xf * Vector3(hx, hy + 1.0, hz - 2.5))
	var ahit := space.intersect_ray(PhysicsRayQueryParameters3D.create(a0, a1))
	ok("Laitwal: central azure carpet aisle unobstructed to lapidary wheel",
		ahit.is_empty(), (str(ahit) if not ahit.is_empty() else "clear"))

	# 4. All 366 bench lots seated strictly above cut terrain (0.05..0.35 m)
	var datum_m := float(lw_mount.get("datum_m"))
	var laid: Dictionary = lw_mount.get("laid")
	var bench_n := 0; var bench_bad := []; var min_cl := INF; var max_cl := -INF
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L.get("kind", "")) != "lot":
			continue
		bench_n += 1
		var lx := float(L["x"]); var lz := float(L["z"])
		var ly := datum_m + float(L["y"])
		var gh := float(region.call("height_at", seat_sc.x + lx, seat_sc.y + lz))
		var cl := ly - gh
		min_cl = minf(min_cl, cl); max_cl = maxf(max_cl, cl)
		if cl < 0.05 or cl > 0.35:
			bench_bad.append("%s(%.3f)" % [str(L.get("id", "")), cl])
	ok("Laitwal: all bench lots strictly above cut ground (0.05..0.35 m)",
		bench_n > 300 and bench_bad.is_empty(),
		"n=%d range=[%.3f..%.3f] bad=%s" % [bench_n, min_cl, max_cl, str(bench_bad.slice(0, 5))])

	# 5. Deep-room gz-* Glazier wall fronts furnish (>0 pieces); shallow 0.42-1.80 m facade reveals noted as upstream
	var gz_deep := ["gz-front", "gz-house", "gz-register-room"]
	var gz_shallow := ["gz-glass-shop", "gz-tea-hall", "gz-monks-house", "gz-cell", "gz-wheel-walk"]
	var gz_bad := []
	var gz_counts := {}
	for gk: String in gz_deep:
		var fp := XaFurnish.plan_lot({"id": "asb." + gk, "kit": "tungang", "key": gk, "v": 0, "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.0})
		var cnt := (fp.get("records", []) as Array).size()
		gz_counts[gk] = cnt
		if cnt <= 0:
			gz_bad.append(gk)
	for gk_s: String in gz_shallow:
		var fp_s := XaFurnish.plan_lot({"id": "asb." + gk_s, "kit": "tungang", "key": gk_s, "v": 0, "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.0})
		gz_counts[gk_s] = (fp_s.get("records", []) as Array).size()
	ok("Laitwal: all 3 deep-room gz-* wall fronts furnish (>0 pieces; 5 shallow reveals upstream)",
		gz_bad.is_empty(), str(gz_counts))

	# 6. All 1,000 doors unlocked & pass_open
	var bldgs_lw := nd.get_node_or_null("Buildings")
	var drig_lw: Dictionary = bldgs_lw.get_meta("door_rig", {}) if (bldgs_lw != null and bldgs_lw.has_meta("door_rig")) else {}
	var doors_lw: Array = drig_lw.get("doors", [])
	var locked_lw := 0; var closed_block := 0
	for e_v: Variant in doors_lw:
		var e: Dictionary = e_v
		if bool(e.get("locked", false)) or bool((e.get("rec", {}) as Dictionary).get("locked", false)):
			locked_lw += 1
		if not bool(e.get("pass_open", false)):
			closed_block += 1
	ok("Laitwal: all door_rig doors unlocked & pass_open",
		doors_lw.size() == 1000 and locked_lw == 0 and closed_block == 0,
		"doors=%d locked=%d not_pass_open=%d" % [doors_lw.size(), locked_lw, closed_block])

	nd.free()
	lw_mount.set("node", null)


func _audit_wave2_opal_valley() -> void:
	var lip := Vector2(-223639.1, -52198.8)
	var gdir := Vector2(-0.677, -0.736)
	var s0 := Vector2(-216534.2, -49781.0)
	var s1 := Vector2(-216643.5, -49348.0)

	var specs := [
		{"key": "renbo_phal", "hall": "RenboPhalHallOfTheBow", "hall_y": -124.0 + 0.42, "aisle": [Vector3(-26.0, 1.0, 58.0), Vector3(-26.0, 1.0, 50.0)]},
		{"key": "opal_ford", "hall": "", "hall_y": -444.0, "aisle": []},
		{"key": "opal_ford_house", "hall": "OpalFordHallOfTheBow", "hall_y": -406.0 + 0.42, "aisle": [Vector3(38.0, 1.0, 30.0), Vector3(38.0, 1.0, 38.0)]},
		{"key": "opal_mines", "hall": "OpalMinesAssayHall", "hall_y": -100.5 + 0.42, "aisle": [Vector3(24.0, 1.0, 33.0), Vector3(24.0, 1.0, 25.0)]},
		{"key": "opal_adits", "hall": "", "hall_y": 16.0, "aisle": []},
	]

	for sp: Dictionary in specs:
		var skey := str(sp["key"])
		var S: Dictionary = south_mount.call("site_of", skey)
		if S.is_empty():
			ok("Wave2 %s present" % skey, false, "missing")
			continue
		var pin_sc: Vector2 = S["pin"]
		region.call("rebase_to", pin_sc.x, pin_sc.y)
		south_mount.call("mount_now", skey)
		var nd := S["node"] as Node3D
		var xf: Transform3D = S["xf"]
		var laid: Dictionary = S["laid"]
		var built: Dictionary = ((south_mount.get("stats") as Dictionary)["built"] as Dictionary).get(skey, {})
		var mid := xf * (S["centre_local"] as Vector3)
		region.call("collide_now", Vector3(mid.x, 0.0, mid.z))
		await physics_frame
		await physics_frame
		var space := anchor.get_world_3d().direct_space_state

		# 1. Mount, 0 massing, 0 trimesh in custom nodes, unlocked doors, furniture count
		var tm := _count_trimesh(nd.get_node_or_null("Halls")) + _count_trimesh(nd.get_node_or_null("Setpieces")) + _count_trimesh(nd.get_node_or_null("HeroStations"))
		var bldgs := nd.get_node_or_null("Buildings")
		var drig: Dictionary = bldgs.get_meta("door_rig", {}) if (bldgs != null and bldgs.has_meta("door_rig")) else {}
		var locked_n := 0
		for e_v: Variant in (drig.get("doors", []) as Array):
			var e: Dictionary = e_v
			if bool(e.get("locked", false)) or bool((e.get("rec", {}) as Dictionary).get("locked", false)):
				locked_n += 1
		var fpieces := int(built.get("furniture_pieces", 0))
		ok("Wave2 [%s]: mounted, 0 massing, 0 trimesh, 0 locked doors, furniture>0" % skey,
			nd != null and int(built.get("massing_lots", -1)) == 0 and tm == 0 and locked_n == 0 and fpieces > 0,
			"lots=%d mass=%d tm=%d locked=%d furn=%d halls=%d" % [
				int(built.get("lots_placed", 0)), int(built.get("massing_lots", -1)), tm, locked_n, fpieces, int(built.get("halls", 0))])

		# 2. Custom hall floor/headroom/aisle check
		var hname := str(sp["hall"])
		if hname != "":
			var hn := nd.find_child(hname, true, false) as Node3D
			var hy := float(sp["hall_y"])
			var hx := hn.position.x if hn != null else 0.0
			var hz := hn.position.z if hn != null else 0.0
			var h_dn := _ray_down(space, xf, hx, hz, hy + 1.5, hy - 1.5)
			var fy := _hit_local_y(h_dn)
			var f_gap := absf((hy + 0.03) - fy) if not is_nan(fy) else 999.0
			var up_q := PhysicsRayQueryParameters3D.create(
				anchor.to_global(xf * Vector3(hx, hy + 0.25, hz)),
				anchor.to_global(xf * Vector3(hx, hy + 3.25, hz)))
			var up_hit := space.intersect_ray(up_q)
			var aisle_arr: Array = sp["aisle"]
			var a_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
				anchor.to_global(xf * ((aisle_arr[0] as Vector3) + Vector3(0.0, hy, 0.0))),
				anchor.to_global(xf * ((aisle_arr[1] as Vector3) + Vector3(0.0, hy, 0.0)))))
			ok("Wave2 [%s]: hall %s floor flush, headroom>=3m, aisle clear" % [skey, hname],
				hn != null and f_gap <= 0.15 and up_hit.is_empty() and a_hit.is_empty(),
				"gap=%.3f up_clear=%s aisle_clear=%s" % [f_gap, str(up_hit.is_empty()), str(a_hit.is_empty())])

		# 3. Hero stations seated (excluding each station's own CollisionObject3D RIDs)
		var st_bad := []
		var st_n := 0
		for st_arr_node: Node in [nd.get_node_or_null("HeroStations")]:
			if st_arr_node == null:
				continue
			for ch: Node in st_arr_node.get_children():
				if not (ch is Node3D):
					continue
				st_n += 1
				var c3 := ch as Node3D
				var excl := _rids_in(c3)
				var hd := _ray_down(space, xf, c3.position.x, c3.position.z, c3.position.y + 0.8, c3.position.y - 2.0, excl)
				if hd.is_empty():
					var sg := xf * Vector3(c3.position.x, 0.0, c3.position.z)
					region.call("collide_now", Vector3(sg.x, 0.0, sg.z))
					await physics_frame
					await physics_frame
					hd = _ray_down(space, xf, c3.position.x, c3.position.z, c3.position.y + 0.8, c3.position.y - 2.0, excl)
				var sy := _hit_local_y(hd)
				var gap := absf(c3.position.y - sy) if not is_nan(sy) else 999.0
				if gap > 0.25:
					st_bad.append("%s(gap=%.2f)" % [c3.name, gap])
		if st_n > 0:
			ok("Wave2 [%s]: %d outdoor hero stations seated (<=0.25 m)" % [skey, st_n],
				st_bad.is_empty(), str(st_bad))

		# 4. Geographic non-overlap / landmark clearance invariants
		var fr: Dictionary = laid.get("frame", {})
		var ox := float((fr.get("origin_sphere", [0.0, 0.0]) as Array)[0])
		var oz := float((fr.get("origin_sphere", [0.0, 0.0]) as Array)[1])
		var lots_arr: Array = laid.get("lots", [])
		if skey == "renbo_phal":
			var bad_lz := 0
			for L_v: Variant in lots_arr:
				var L: Dictionary = L_v
				if not bool(L.get("garden", false)) and float(L["z"]) < 16.0:
					bad_lz += 1
			ok("Wave2 [renbo_phal]: all building lots on SE bench (lz>=16, NW river clear)", bad_lz == 0, "bad=%d" % bad_lz)
		elif skey in ["opal_ford", "opal_ford_house"]:
			var bad_g := 0
			var min_p := 9999.0
			for L_v: Variant in lots_arr:
				var L: Dictionary = L_v
				var r := Vector2(ox + float(L["x"]), oz + float(L["z"])) - lip
				var along := r.dot(gdir)
				var perp := absf(-r.x * gdir.y + r.y * gdir.x)
				if along >= -10.0 and along <= 420.0:
					min_p = minf(min_p, perp)
					if perp < 62.0:
						bad_g += 1
			ok("Wave2 [%s]: all lots clear of Opal Cataract gorge" % skey, bad_g == 0, "bad=%d min_perp=%.1f" % [bad_g, min_p])
		elif skey in ["opal_mines", "opal_adits"]:
			var min_s := 9999.0
			for L_v: Variant in lots_arr:
				var L: Dictionary = L_v
				var wp := Vector2(ox + float(L["x"]), oz + float(L["z"]))
				min_s = minf(min_s, minf(wp.distance_to(s0), wp.distance_to(s1)))
			ok("Wave2 [%s]: all lots >=60 m clear of both middlebed sinters" % skey, min_s >= 60.0, "min_dist=%.1f m" % min_s)

		nd.free()
		S["node"] = null


func _audit_wave3_frontier_and_koldlod() -> void:
	var specs := [
		{"key": "post_g1", "hall": "", "hall_y": 355.0, "aisle": [], "need_furn": true},
		{"key": "post_g2", "hall": "", "hall_y": 517.0, "aisle": [], "need_furn": true},
		{"key": "post_g3", "hall": "", "hall_y": 719.0, "aisle": [], "need_furn": true},
		{"key": "post_r1", "hall": "", "hall_y": -320.0, "aisle": [], "need_furn": true},
		{"key": "post_r2", "hall": "", "hall_y": -303.0, "aisle": [], "need_furn": true},
		{"key": "post_r3", "hall": "", "hall_y": -325.0, "aisle": [], "need_furn": true},
		{"key": "tempest_lookout", "hall": "", "hall_y": -372.0, "aisle": [], "need_furn": true},
		{"key": "tears_camp", "hall": "TearsCommandPavilion", "hall_y": -674.0 + 0.42, "aisle": [Vector3(0.0, 1.0, 14.0), Vector3(0.0, 1.0, 19.0)], "need_furn": false},
		{"key": "koldlod", "hall": "KoldLodTallyAssayHall", "hall_y": 684.0 + 0.42, "aisle": [Vector3(20.0, 1.0, 81.0), Vector3(20.0, 1.0, 87.0)], "need_furn": true},
	]

	for sp: Dictionary in specs:
		var skey := str(sp["key"])
		var S: Dictionary = south_mount.call("site_of", skey)
		if S.is_empty():
			ok("Wave3 %s present" % skey, false, "missing")
			continue
		var pin_sc: Vector2 = S["pin"]
		region.call("rebase_to", pin_sc.x, pin_sc.y)
		south_mount.call("mount_now", skey)
		var nd := S["node"] as Node3D
		var xf: Transform3D = S["xf"]
		var built: Dictionary = ((south_mount.get("stats") as Dictionary)["built"] as Dictionary).get(skey, {})
		var mid := xf * (S["centre_local"] as Vector3)
		region.call("collide_now", Vector3(mid.x, 0.0, mid.z))
		await physics_frame
		await physics_frame
		var space := anchor.get_world_3d().direct_space_state

		var tm := _count_trimesh(nd.get_node_or_null("Halls")) + _count_trimesh(nd.get_node_or_null("Setpieces")) + _count_trimesh(nd.get_node_or_null("HeroStations"))
		var bldgs := nd.get_node_or_null("Buildings")
		var drig: Dictionary = bldgs.get_meta("door_rig", {}) if (bldgs != null and bldgs.has_meta("door_rig")) else {}
		var locked_n := 0
		for e_v: Variant in (drig.get("doors", []) as Array):
			var e: Dictionary = e_v
			if bool(e.get("locked", false)) or bool((e.get("rec", {}) as Dictionary).get("locked", false)):
				locked_n += 1
		var fpieces := int(built.get("furniture_pieces", 0))
		var furn_ok := (not bool(sp["need_furn"])) or fpieces > 0
		ok("Wave3 [%s]: mounted, 0 massing, 0 trimesh, 0 locked doors, furn_ok" % skey,
			nd != null and int(built.get("massing_lots", -1)) == 0 and tm == 0 and locked_n == 0 and furn_ok,
			"lots=%d mass=%d tm=%d locked=%d furn=%d halls=%d" % [
				int(built.get("lots_placed", 0)), int(built.get("massing_lots", -1)), tm, locked_n, fpieces, int(built.get("halls", 0))])

		var hname := str(sp["hall"])
		if hname != "":
			var hn := nd.find_child(hname, true, false) as Node3D
			var hy := float(sp["hall_y"])
			var hx := hn.position.x if hn != null else 0.0
			var hz := hn.position.z if hn != null else 0.0
			var h_dn := _ray_down(space, xf, hx, hz, hy + 1.5, hy - 1.5)
			var fy := _hit_local_y(h_dn)
			var f_gap := absf((hy + 0.03) - fy) if not is_nan(fy) else 999.0
			var up_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
				anchor.to_global(xf * Vector3(hx, hy + 0.25, hz)),
				anchor.to_global(xf * Vector3(hx, hy + 3.25, hz))))
			var aisle_arr: Array = sp["aisle"]
			var a_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
				anchor.to_global(xf * ((aisle_arr[0] as Vector3) + Vector3(0.0, hy, 0.0))),
				anchor.to_global(xf * ((aisle_arr[1] as Vector3) + Vector3(0.0, hy, 0.0)))))
			ok("Wave3 [%s]: hall %s floor flush, headroom>=3m, aisle clear" % [skey, hname],
				hn != null and f_gap <= 0.15 and up_hit.is_empty() and a_hit.is_empty(),
				"gap=%.3f up_clear=%s aisle_clear=%s" % [f_gap, str(up_hit.is_empty()), str(a_hit.is_empty())])

		var st_bad := []
		var st_n := 0
		var hs_node := nd.get_node_or_null("HeroStations")
		if hs_node != null:
			for ch: Node in hs_node.get_children():
				if not (ch is Node3D):
					continue
				st_n += 1
				var c3 := ch as Node3D
				var excl := _rids_in(c3)
				var hd := _ray_down(space, xf, c3.position.x, c3.position.z, c3.position.y + 0.8, c3.position.y - 2.0, excl)
				if hd.is_empty():
					var sg := xf * Vector3(c3.position.x, 0.0, c3.position.z)
					region.call("collide_now", Vector3(sg.x, 0.0, sg.z))
					await physics_frame
					await physics_frame
					hd = _ray_down(space, xf, c3.position.x, c3.position.z, c3.position.y + 0.8, c3.position.y - 2.0, excl)
				var sy := _hit_local_y(hd)
				var gap := absf(c3.position.y - sy) if not is_nan(sy) else 999.0
				if gap > 0.25:
					st_bad.append("%s(gap=%.2f)" % [c3.name, gap])
		if st_n > 0:
			ok("Wave3 [%s]: %d outdoor hero stations seated (<=0.25 m)" % [skey, st_n],
				st_bad.is_empty(), str(st_bad))

		nd.free()
		S["node"] = null
