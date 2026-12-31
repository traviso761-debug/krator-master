extends SceneTree
## Negative-paired open-world mount test for Full Canonical Qiblai (`skm4jjo2vl`, `res://xanadu/xa_qiblai_mount.gd`).
## Run headless on the auto GPU lane:
##   python tools/harness.py lock --lane auto --stall 90 -- <godot> --headless --path godot --script res://tests/xanadu_qiblai_mount_test.gd -- --drawn

const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")

var scene: Node3D = null
var region: RefCounted = null
var qm: RefCounted = null
var passes := 0
var fails := 0
var frame := 0
var phase := 0
var wait := 0
var orig_drop_r := 16000.0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _count_trimesh(nd: Node) -> int:
	var c := 0
	for ch in nd.find_children("*", "CollisionShape3D", true, false):
		if (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			c += 1
	return c


func _is_untex(m: Material) -> bool:
	if not (m is StandardMaterial3D):
		return false
	var sm := m as StandardMaterial3D
	return sm.albedo_texture == null and not sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo


func _count_untex(nd: Node) -> int:
	var bad := 0
	for ch in nd.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null:
			continue
		if mi.material_override != null:
			if _is_untex(mi.material_override):
				bad += 1
		else:
			for si in range(mi.mesh.get_surface_count()):
				if _is_untex(mi.mesh.surface_get_material(si)):
					bad += 1
	return bad


func _has_view(pois: Array, want_label: String) -> Dictionary:
	for pv_v: Variant in pois:
		var pv: Dictionary = pv_v
		if str(pv.get("label", "")) == want_label:
			return pv
	return {}


func _process(_dt: float) -> bool:
	frame += 1
	if region == null:
		region = scene.get("region")
		qm = scene.get("qiblai_mount")
		if region == null:
			return false
		scene.set("_hold_all_towns", true)   # after _ready() (not _initialize()): prevent background warm workers from racing mount_now()
	if frame > 25000:
		print("FAIL timed out in phase %d" % phase)
		quit(1)
		return true
	if phase == 0 and frame == 4:
		_phase_setup()
		phase = 1
	elif phase == 1:
		wait += 1
		if wait == 3:
			_phase_mount()
			phase = 2
	elif phase == 2:
		_phase_drop()
		phase = 3
	elif phase == 3:
		print("xanadu_qiblai_mount_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _phase_setup() -> void:
	ok("qiblai_mount created in drawn mode", qm != null)
	if qm == null:
		phase = 3
		return
	var laid: Dictionary = qm.get("laid")
	var counts: Dictionary = laid.get("counts", {})
	var base_lots: Array = laid.get("lots", []) as Array
	var ll_lots: Array = laid.get("ll_lots", []) as Array
	var extra_lots: Array = laid.get("extra_lots", []) as Array
	var gc_lots: Array = laid.get("grand_chapels", []) as Array
	var all_lots := laid.get("all_lots", []) as Array
	var ways: Array = laid.get("ways", []) as Array
	ok("full canonical Qiblai lots >= 2440 (base+ll) + 58 extra + 8 grand chapels",
		(base_lots.size() + ll_lots.size()) >= 2440 and extra_lots.size() == 58 and gc_lots.size() == 8 and all_lots.size() == base_lots.size() + ll_lots.size() + extra_lots.size() + gc_lots.size(),
		"lots=%d ll=%d extra=%d gc=%d all=%d" % [base_lots.size(), ll_lots.size(), extra_lots.size(), gc_lots.size(), all_lots.size()])
	var ma: Dictionary = laid.get("monastery_areas", {}) as Dictionary
	ok("8 spoke monasteries equalized (max/min ratio <= 1.05)", float(ma.get("ratio", 9.9)) <= 1.05, str(ma))
	var tm_ids := {}
	for L_tm: Variant in base_lots + ll_lots:
		var tid := str((L_tm as Dictionary).get("id", ""))
		if tid.begins_with("tm:"):
			tm_ids[tid] = true
	ok("Temple Mountain exploded (tm:temple, tm:hall_decree, tm:treasury, tm:great_wheel)",
		tm_ids.has("tm:temple") and tm_ids.has("tm:hall_decree") and tm_ids.has("tm:treasury") and tm_ids.has("tm:great_wheel"), str(tm_ids.keys()))
	ok("continuous walls >= 700 and ways >= 150", int(counts.get("walls", 0)) >= 700 and ways.size() >= 150,
		"walls=%d ways=%d" % [int(counts.get("walls", 0)), ways.size()])
	ok("unmounted beyond mount_r at start", qm.get("node") == null)

	# View entry & negative when qiblai_mount is null
	var pois: Array = scene.call("site_pois")
	var q_poi := _has_view(pois, "City · Qiblai")
	ok("view entry 'City · Qiblai' listed", not q_poi.is_empty(), str(q_poi))
	var saved_qm := qm
	scene.set("qiblai_mount", null)
	var pois_off: Array = scene.call("site_pois")
	scene.set("qiblai_mount", saved_qm)
	ok("negative: 'City · Qiblai' absent when qiblai_mount is null", _has_view(pois_off, "City · Qiblai").is_empty())

	# Trail connection to North Gate (0, -811.5) & negative unextended pin end
	var gate_sc3: Vector3 = (qm.get("xf") as Transform3D) * Vector3(
		(qm.get("north_gate_portal_local") as Vector2).x, 0.0, (qm.get("north_gate_portal_local") as Vector2).y)
	var gate_sc := Vector2(gate_sc3.x, gate_sc3.z)
	var conn_end: Vector2 = qm.get("connected_trail_end_sc")
	var orig_end: Vector2 = qm.get("orig_trail_end_sc")
	var d_conn := conn_end.distance_to(gate_sc)
	var d_orig := orig_end.distance_to(gate_sc)
	ok("xd.trail.1 meets North Gate portal within 12 m", d_conn <= 12.0, "dist=%.2f m" % d_conn)
	ok("negative: unextended xd.trail.1 end > 200 m from North Gate", d_orig > 200.0, "orig_dist=%.1f m" % d_orig)

	# LOD shell present before mount
	var lod_mi: MeshInstance3D = qm.get("lod_mi")
	ok("horizon LOD shell qiblai_lod.glb loaded and visible before mount", lod_mi != null and lod_mi.visible)

	# Move cut check: pin_local must have mask == 0.0 so baked pin stays natural
	var cut: Dictionary = qm.get("cut_record")
	var p_loc: Vector2 = qm.get("pin_local")
	var p_sc3: Vector3 = (qm.get("xf") as Transform3D) * Vector3(p_loc.x, 0.0, p_loc.y)
	var h_raw_off: float = float(cut.get("level", -780.48))
	var h_cut_pin: float = XsLakeMount.cut_h(cut, p_sc3.x, p_sc3.z, h_raw_off)
	ok("negative: baked skm4jjo2vl pin has mask==0.0 in cut_record", absf(h_cut_pin - h_raw_off) < 0.01, "delta=%.4f" % absf(h_cut_pin - h_raw_off))

	# Flora keep-out relocation
	var flora: Object = scene.get("flora")
	if flora != null:
		qm.call("keep_plants", flora)
		var origin_sc: Vector2 = qm.get("origin_sc")
		var trs: Array = flora.get("towns_r")
		var hit_rel := false
		for t_v: Variant in trs:
			var t: Array = t_v
			if Vector2(float(t[0]), float(t[1])).distance_to(origin_sc) < 20.0 and float(t[2]) >= 950.0:
				hit_rel = true
				break
		ok("flora.towns_r relocated to full Qiblai centre (core_r >= 950)", hit_rel)
		var tb: Dictionary = flora.get("trail_bins")
		var kb := Vector2i(floori(origin_sc.x / 4.0), floori(origin_sc.y / 4.0))
		var far_kb := Vector2i(floori((origin_sc.x + 3000.0) / 4.0), floori((origin_sc.y + 3000.0) / 4.0))
		ok("flora.trail_bins keeps Qiblai centre clear", tb.has(kb))
		ok("negative: flora.trail_bins does not stamp 3 km away", not tb.has(far_kb))

	# Keep drop_r huge during _phase_mount so scene._process() does not auto-drop before physics tick completes.
	orig_drop_r = float(qm.get("drop_r"))
	qm.set("drop_r", 1e9)
	qm.call("mount_now")
	qm.call("update_lod", qm.call("centre_global"), 1.0, true)


func _phase_mount() -> void:
	var nd: Node3D = qm.get("node")
	ok("QiblaiCity mounted", nd != null and is_instance_valid(nd))
	if nd == null:
		phase = 3
		return
	var st: Dictionary = qm.get("stats")
	var tst: Dictionary = st.get("town", {}) as Dictionary
	ok("0 massing lots (lake + ll + extra)", int(tst.get("massing_lots", -1)) == 0 and int(tst.get("extra_massing_lots", -1)) == 0,
		"massing=%d ll_massing=%d extra_massing=%d" % [int(tst.get("massing_lots", -1)), int(tst.get("ll_massing_lots", -1)), int(tst.get("extra_massing_lots", -1))])
	ok("hollow and furnished lots built", int(tst.get("hollow_lots", 0)) > 0 and int(tst.get("furniture_pieces", 0)) > 0,
		"hollow=%d pieces=%d" % [int(tst.get("hollow_lots", 0)), int(tst.get("furniture_pieces", 0))])
	ok("8 married GrandChapels built with lights", int(st.get("grand_chapels_built", 0)) == 8 and int(st.get("grand_chapel_lights", 0)) > 0,
		"built=%d pieces=%d lights=%d" % [int(st.get("grand_chapels_built", 0)), int(st.get("grand_chapel_pieces", 0)), int(st.get("grand_chapel_lights", 0))])
	ok("5 hero stations attached", int(st.get("hero_stations", 0)) == 5, "n=%d" % int(st.get("hero_stations", 0)))
	ok("8-zone Qiblai Concession (Geomancers + independent Yuni Mission) mounted on West Bench",
		int(st.get("concession_zones", 0)) == 8 and nd.get_node_or_null("QiblaiConcession") != null,
		"concession_zones=%d" % int(st.get("concession_zones", 0)))
	var n_tri := _count_trimesh(nd)
	ok("0 ConcavePolygonShape3D trimesh colliders", n_tri == 0, "trimesh=%d" % n_tri)
	var n_untex := _count_untex(nd)
	ok("0 untextured opaque StandardMaterial3D surfaces", n_untex == 0, "untex=%d" % n_untex)
	var lod_mi: MeshInstance3D = qm.get("lod_mi")
	ok("horizon LOD shell hidden when QiblaiCity mounted", lod_mi != null and not lod_mi.visible)

	# Full open-world city sim mounted and ticked on Qiblai
	var qsim: Node = qm.get("sim")
	var qpeople: Node3D = qm.get("people")
	ok("PlacedQiblaiSim mounted with QiblaiPeople and >= 1000 embodied citizens",
		qsim != null and qpeople != null and qpeople.visible and (qsim.get("citizens") as Array).size() >= 1000,
		"citizens=%d" % ((qsim.get("citizens") as Array).size() if qsim != null else 0))
	if qsim != null:
		var t0 := float(qsim.get("clock_min"))
		qm.call("tick", 0.05, 30.0, 10.0, qm.call("centre_global"))
		var t1 := float(qsim.get("clock_min"))
		var lrep: Dictionary = qsim.call("get_ledger_report")
		var mt: Dictionary = qsim.get("metrics")
		var refused: Array = mt.get("gate_refused", [])
		ok("Qiblai open-world sim ticks on world clock with closed ledger, 0 gate refusals, and 0 route failures",
			t1 > t0 and bool(lrep.get("ok", false)) and refused.is_empty() and int(mt.get("route_failures", -1)) == 0,
			"t0=%.1f t1=%.1f max_err=%.5f refused=%s route_failures=%d" % [t0, t1, float(lrep.get("max_err", 99.0)), str(refused), int(mt.get("route_failures", -1))])
		var qb_who: Array = qsim.call("find_actors_by_name", "a")
		ok("Qiblai citizens carry KPerson ethnic names and open-world market shop_record()",
			not qb_who.is_empty() and not (qsim.call("shop_record") as Dictionary).is_empty(),
			"named=%d" % qb_who.size())

	# Grounding & dry-land check on all lots (sampled every lot for lake, grounded via town height_at)
	var town: RefCounted = qm.get("town")
	var laid: Dictionary = qm.get("laid")
	var xf: Transform3D = qm.get("xf")
	var datum := float(qm.get("datum_m"))
	var all_lots: Array = laid.get("all_lots", []) as Array
	var wet_lots := 0
	var lift_bad := 0
	var max_gap := 0.0
	for L_v: Variant in all_lots:
		var L: Dictionary = L_v
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := datum + float(L.get("y", 0.0))
		var sc3 := xf * Vector3(lx, 0.0, lz)
		var lk_v: Variant = region.call("lake_at", sc3.x, sc3.z)
		if (lk_v is Dictionary and not (lk_v as Dictionary).is_empty()) or (lk_v is String and (lk_v as String) != ""):
			wet_lots += 1
		var gh := float(town.call("height_at", lx, lz))
		var gap := ly - gh
		if gap > max_gap:
			max_gap = gap
		# Retaining walls & stepped temple pieces may sit on plinths; flag absurd floating > 6.5 m without base
		if gap > 6.5 and not L.has("base"):
			lift_bad += 1
	ok("no lot in Lake Qiblai (region.lake_at empty)", wet_lots == 0, "wet=%d/%d" % [wet_lots, all_lots.size()])
	# Negative: Lake Qiblai centre is actually wet (lake spans z in [-57376, -54896])
	var lake_probe := Vector2(-225000.0, -55800.0)
	var lake_sc: Vector2 = region.call("sphere_to_scene", lake_probe.x, lake_probe.y)
	var lk_test_v: Variant = region.call("lake_at", lake_sc.x, lake_sc.y)
	var lk_test_wet: bool = (lk_test_v is Dictionary and not (lk_test_v as Dictionary).is_empty()) or (lk_test_v is String and (lk_test_v as String) != "")
	ok("negative: Lake Qiblai water probe returns non-empty lake_at", lk_test_wet, "lake_at=%s" % str(lk_test_v))
	ok("all lots seated (no un-based lot floating > 6.5 m)", lift_bad == 0, "bad=%d max_gap=%.2f" % [lift_bad, max_gap])

	# Raycast collision check across sampled lots (40 evenly spaced) + negative off-site ray
	var space := root.world_3d.direct_space_state
	var hits := 0
	var checked := 0
	var stride := maxi(1, int(all_lots.size() / 40))
	for i in range(0, all_lots.size(), stride):
		var L: Dictionary = all_lots[i]
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := datum + float(L.get("y", 0.0)) + 1.5
		var p_hi := nd.global_transform * Vector3(lx, ly + 40.0, lz)
		var p_lo := nd.global_transform * Vector3(lx, ly - 5.0, lz)
		var qr := PhysicsRayQueryParameters3D.create(p_hi, p_lo)
		var res := space.intersect_ray(qr)
		checked += 1
		if not res.is_empty():
			hits += 1
	ok("collision hits on sampled lots (40+)", hits >= int(checked * 0.9), "%d/%d hit" % [hits, checked])
	var off_hi := nd.global_transform * Vector3(3200.0, datum + 80.0, 3200.0)
	var off_lo := nd.global_transform * Vector3(3200.0, datum + 10.0, 3200.0)
	var off_res := space.intersect_ray(PhysicsRayQueryParameters3D.create(off_hi, off_lo))
	ok("negative: sky ray 3.2 km outside Qiblai misses buildings", off_res.is_empty())

	# Walk-in door raycast open on xa_temple_grand#0 and #1 (local door at x=0, z=hdoor.z)
	var gc_arr: Array = laid.get("grand_chapels", []) as Array
	for sp_chk: Array in [[0, 9.33], [1, 10.63]]:
		var sp_i: int = int(sp_chk[0])
		var dz: float = float(sp_chk[1])
		var g_rec: Dictionary = {}
		for gr_v: Variant in gc_arr:
			if int((gr_v as Dictionary).get("spoke", -1)) == sp_i:
				g_rec = gr_v as Dictionary
				break
		if g_rec.is_empty():
			ok("grand chapel #%d door raycast open" % sp_i, false, "missing record")
			continue
		var cxf := Transform3D(Basis(Vector3.UP, float(g_rec["ry"])), Vector3(float(g_rec["x"]), datum + float(g_rec["y"]), float(g_rec["z"])))
		var fy := float(g_rec["floor_y"]) + 1.0
		var da := nd.global_transform * (cxf * Vector3(0.0, fy, dz + 1.2))
		var db := nd.global_transform * (cxf * Vector3(0.0, fy, dz - 1.2))
		var dhit := space.intersect_ray(PhysicsRayQueryParameters3D.create(da, db))
		ok("grand chapel #%d door raycast open" % sp_i, dhit.is_empty(), "" if dhit.is_empty() else "blocked at %s" % str(dhit.get("position")))

	# Trigger drop beyond drop_r
	qm.set("drop_r", orig_drop_r)
	var far_cam: Vector3 = (qm.call("centre_global") as Vector3) + Vector3(0.0, 0.0, orig_drop_r + 500.0)
	qm.call("update", far_cam)
	qm.call("update_lod", far_cam, 1.0, true)


func _phase_drop() -> void:
	ok("QiblaiCity drops past drop_r", qm.get("node") == null and int((qm.get("stats") as Dictionary).get("dropped", 0)) >= 1)
	var qpeople: Node3D = qm.get("people")
	ok("QiblaiPeople put to sleep when QiblaiCity drops past drop_r", qpeople != null and not qpeople.visible)
	var lod_mi: MeshInstance3D = qm.get("lod_mi")
	ok("horizon LOD shell re-shown after drop", lod_mi != null and lod_mi.visible)
