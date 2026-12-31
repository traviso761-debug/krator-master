extends SceneTree
## Headless architecture, 6-pillar organization sync, KMoney/KMover conservation, and walkability test
## for the three newly placed playable landmark headquarters:
##   1. `res://qiblai_concession.tscn` (`yuni_geomancers` + `yuni_merchants_guild` independent orgs)
##   2. `res://two_horns_hq.tscn` (`two_horns` Grand Fondaco in Erehwon D7)
##   3. `res://rare_devisers_hq.tscn` (`rare_devisers` + `xanadu_sultanate` 20% Royal Fifth + 6.5 m Bore to Stair)
##
## Run under GPU harness lock:
##   python tools/harness.py lock --desc "gemini town-sims: landmarks_and_orgs_walk_test" --lane auto --stall 15 -- <godot> --headless --path godot -s res://tests/landmarks_and_orgs_walk_test.gd

const QcPlan := preload("res://qiblai_concession/qc_plan.gd")
const ThPlan := preload("res://two_horns/th_plan.gd")
const RdPlan := preload("res://rare_devisers/rd_plan.gd")
const KMover := preload("res://krator/kmover.gd")

var passes := 0
var fails := 0
var phase := 0
var sub_frame := 0
var cur_scene: Node3D = null
var bore_walker: CharacterBody3D = null


func ok(label: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var qc_f := QcPlan.audit()
	var th_f := ThPlan.audit()
	var rd_f := RdPlan.audit()
	ok("QcPlan.audit() has 0 room overlaps and 100% reachability (16 rooms, 8 zones)", qc_f.is_empty(), str(qc_f))
	ok("ThPlan.audit() has 0 room overlaps and 100% reachability (11 rooms, 8 zones)", th_f.is_empty(), str(th_f))
	ok("RdPlan.audit() has 0 room overlaps and 100% reachability (11 rooms, 8 zones)", rd_f.is_empty(), str(rd_f))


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


func _count_labels(nd: Node) -> int:
	return nd.find_children("*", "Label3D", true, false).size()


func _ray_floor_y(sc: Node3D, x: float, z: float, y_top: float, y_bot: float) -> float:
	var sp := sc.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, y_top, z), Vector3(x, y_bot, z))
	q.collide_with_bodies = true
	var ex: Array[RID] = []
	for cb in sc.find_children("*", "CharacterBody3D", true, false):
		ex.append((cb as CharacterBody3D).get_rid())
	q.exclude = ex
	var hit := sp.intersect_ray(q)
	if hit.is_empty():
		return NAN
	return (hit["position"] as Vector3).y


func _audit_common(tag: String, sc: Node3D, want_citizens: int) -> void:
	var zones: Dictionary = sc.get("zones")
	ok("%s: 8 walkable zones built" % tag, zones.size() == 8, "zones=%d" % zones.size())
	var mats: RefCounted = sc.get("mats")
	var missing: Array = mats.get("missing") if mats != null else ["no_mats"]
	ok("%s: 0 missing PBR textures" % tag, missing.is_empty(), str(missing))
	var untex := _count_untex(sc)
	ok("%s: 0 untextured opaque StandardMaterial3D surfaces" % tag, untex == 0, "untex=%d" % untex)
	var tri := _count_trimesh(sc)
	ok("%s: 0 ConcavePolygonShape3D trimesh colliders" % tag, tri == 0, "trimesh=%d" % tri)
	var lbls := _count_labels(sc)
	ok("%s: 0 English/floating Label3D nodes" % tag, lbls == 0, "labels=%d" % lbls)
	var sim: Node = sc.get("sim")
	var cits: Array = sim.get("citizens") if sim != null else []
	ok("%s: %d embodied citizens spawned" % [tag, want_citizens], cits.size() == want_citizens, "citizens=%d" % cits.size())


func _step_sim_6h(tag: String, sc: Node3D, check_salvagers := false) -> void:
	var sim: Node = sc.get("sim")
	var salvager_violation := ""
	for step_i in range(72):
		sim.call("step_minutes", 5.0)
		if check_salvagers:
			for c_v: Variant in (sim.get("citizens") as Array):
				var c: Dictionary = c_v
				if str(c.get("role", "")) == "salvager_hauler":
					var px := (c["pos"] as Vector3).x
					if px >= -13.0:
						salvager_violation = "%s crossed x=%.2f" % [str(c.get("id", "")), px]
	var mv_rep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var mv_err: int = int(mv_rep.get("catchups", 0))
	var rf := int(sim.get("route_failures"))
	var mchk: Array = (sim.get("money") as RefCounted).call("check")
	var pol: KSimWorldPolities = sc.get("polities")
	var pol_res := absf(pol.conservation_residual()) if pol != null else 999.0
	ok("%s: 360-minute sim run has 0 KMover catchups & 0 route failures" % tag,
		mv_err == 0 and rf == 0, "kmover_catchups=%d route_failures=%d" % [mv_err, rf])
	ok("%s: KMoney & KSimWorldPolities double-entry books strictly conserved" % tag,
		mchk.is_empty() and pol_res < 1e-4, "money_faults=%s pol_residual=%.8f T" % [str(mchk), pol_res])
	if check_salvagers:
		ok("%s: Salvagers never cross east of x=-13.0 m Brass Portal Line" % tag,
			salvager_violation == "", salvager_violation)


func _physics_process(dt: float) -> bool:
	sub_frame += 1
	if phase == 0:
		if sub_frame == 1:
			cur_scene = (load("res://qiblai_concession.tscn") as PackedScene).instantiate() as Node3D
			root.add_child(cur_scene)
		elif sub_frame == 4:
			_test_qiblai_concession(cur_scene)
			cur_scene.queue_free()
			cur_scene = null
			phase = 1
			sub_frame = 0
	elif phase == 1:
		if sub_frame == 2:
			cur_scene = (load("res://two_horns_hq.tscn") as PackedScene).instantiate() as Node3D
			root.add_child(cur_scene)
		elif sub_frame == 5:
			_test_two_horns_hq(cur_scene)
			cur_scene.queue_free()
			cur_scene = null
			phase = 2
			sub_frame = 0
	elif phase == 2:
		if sub_frame == 2:
			cur_scene = (load("res://rare_devisers_hq.tscn") as PackedScene).instantiate() as Node3D
			root.add_child(cur_scene)
		elif sub_frame == 5:
			_test_rare_devisers_hq_static(cur_scene)
			# Spawn physical probe walker at (-20, 0.95, 0.0) and walk east into the 6.5 m Bore to Stair (+58 m)!
			bore_walker = CharacterBody3D.new()
			var cs := CollisionShape3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.35
			cap.height = 1.70
			cs.shape = cap
			bore_walker.add_child(cs)
			cur_scene.add_child(bore_walker)
			bore_walker.global_position = Vector3(-20.0, 0.95, 0.0)
			phase = 3
			sub_frame = 0
	elif phase == 3:
		# Walk straight east (+X) at 24 m/s across 220 physics steps (~3.6 s => >78 m capacity)
		bore_walker.velocity.x = 24.0
		bore_walker.velocity.z = 0.0
		if not bore_walker.is_on_floor():
			bore_walker.velocity.y -= 18.0 * dt
		else:
			bore_walker.velocity.y = -0.2
		bore_walker.move_and_slide()
		if bore_walker.global_position.x >= 58.0 or sub_frame >= 240:
			var fp := bore_walker.global_position
			ok("Rare Devisers HQ: physical CharacterBody3D walks (-20,0) -> (+58,0) straight into 6.5 m Nine-Lamp Bore to Stair",
				fp.x >= 58.0 and absf(fp.y - 0.85) < 0.65,
				"final_pos=(%.2f, %.2f, %.2f) on_floor=%s" % [fp.x, fp.y, fp.z, str(bore_walker.is_on_floor())])
			cur_scene.queue_free()
			cur_scene = null
			phase = 4
			sub_frame = 0
	elif phase == 4:
		if sub_frame >= 2:
			print("landmarks_and_orgs_walk_test: %d passed, %d failed" % [passes, fails])
			quit(1 if fails > 0 else 0)
			return true
	return false


func _test_qiblai_concession(sc: Node3D) -> void:
	_audit_common("QiblaiConcession", sc, 72)
	var sim: Node = sc.get("sim")
	var pol: KSimWorldPolities = sc.get("polities")
	var geo_org: KSimOrganization = pol.get_org("yuni_geomancers")
	var yuni_org: KSimOrganization = pol.get_org("yuni_merchants_guild")
	ok("QiblaiConcession: yuni_geomancers & yuni_merchants_guild are distinct independent KSimOrganizations",
		geo_org != null and yuni_org != null and geo_org != yuni_org and geo_org.id != yuni_org.id,
		"%s vs %s" % [geo_org.display_name if geo_org != null else "null", yuni_org.display_name if yuni_org != null else "null"])
	var rep: Dictionary = sim.call("lc06_split_report", 400.0)
	ok("QiblaiConcession: LC-06 400 t split is exact 80 Sultan / 40 Prismarchy (5 HM-03) / 280 Geomancer",
		is_equal_approx(float(rep["sultanate_t"]), 80.0)
		and is_equal_approx(float(rep["prismarchy_t"]), 40.0)
		and is_equal_approx(float(rep["hm03_share_t"]), 5.0)
		and is_equal_approx(float(rep["geomancer_market_t"]), 280.0)
		and float(rep["residual_t"]) < 1e-6,
		str(rep))
	var g_rev0: float = float(geo_org.revenues_by_kind.get("trade_sales", 0.0))
	var y_rev0: float = float(yuni_org.revenues_by_kind.get("trade_sales", 0.0))
	var hm_org: KSimOrganization = pol.get_org("order_history_monks")
	var hm_div0: float = float(hm_org.revenues_by_kind.get("prismarchy_dividend", 0.0))
	sc.call("open_geomancer_trade")
	sc.call("open_yuni_trade")
	sc.call("action_sound_tithe")
	sc.call("action_inspect_burst_box")
	sc.call("action_crank_dynamo")
	sc.call("action_ring_bell")
	var g_rev1: float = float(geo_org.revenues_by_kind.get("trade_sales", 0.0))
	var y_rev1: float = float(yuni_org.revenues_by_kind.get("trade_sales", 0.0))
	var hm_div1: float = float(hm_org.revenues_by_kind.get("prismarchy_dividend", 0.0))
	ok("QiblaiConcession: counter trades & LC-06 tithe credit Geomancer, Yuni Merchant & HM-03 org ledgers",
		g_rev1 > g_rev0 and y_rev1 > y_rev0 and hm_div1 > hm_div0,
		"geo_sales: %.2f->%.2f T, yuni_sales: %.2f->%.2f T, hm03_div: %.2f->%.2f T" % [g_rev0, g_rev1, y_rev0, y_rev1, hm_div0, hm_div1])
	_step_sim_6h("QiblaiConcession", sc)

	# Multi-level physical floor raycasts (-3.8 m, -2.4 m, 0.0 m, +4.0 m, +17.6 m)
	var y_tithe := _ray_floor_y(sc, 48.0, 0.0, 7.0, 1.0)
	var y_road := _ray_floor_y(sc, -10.0, 0.0, 3.0, -2.0)
	var y_cellar := _ray_floor_y(sc, -42.0, 80.0, -1.0, -5.5)
	var y_cloister := _ray_floor_y(sc, -10.0, -32.0, 0.5, -4.5)
	var y_belfry := _ray_floor_y(sc, -6.8, -83.0, 20.5, 15.0)
	ok("QiblaiConcession: physical floors hit at +4.0 Tithe, 0.0 Road, -3.8 Blowout Cellar, -2.4 Yuni Cloister, +17.6 Belfry",
		absf(y_tithe - 4.0) < 0.35 and absf(y_road - 0.0) < 0.35 and absf(y_cellar - (-3.8)) < 0.35
		and absf(y_cloister - (-2.4)) < 0.35 and absf(y_belfry - 17.6) < 0.45,
		"tithe=%.2f road=%.2f cellar=%.2f cloister=%.2f belfry=%.2f" % [y_tithe, y_road, y_cellar, y_cloister, y_belfry])


func _test_two_horns_hq(sc: Node3D) -> void:
	_audit_common("TwoHornsHQ", sc, 54)
	var pol: KSimWorldPolities = sc.get("polities")
	var th_org: KSimOrganization = pol.get_org("two_horns")
	var t0: float = th_org.treasury_talents
	sc.call("open_two_horns_trade")
	sc.call("action_split_tally")
	sc.call("action_match_tally_114")
	sc.call("action_flue_damper")
	sc.call("action_drop_chute")
	sc.call("action_sound_horns")
	ok("TwoHornsHQ: Clearinghouse trade & cross-zone actions update two_horns KSimOrganization",
		th_org.treasury_talents > t0 and bool((sc.get("flags") as Dictionary).get("chute_dropped", false)),
		"two_horns: %.2f->%.2f T" % [t0, th_org.treasury_talents])
	_step_sim_6h("TwoHornsHQ", sc)

	var y_gate := _ray_floor_y(sc, -4.0, 32.0, 6.5, 1.5)
	var y_hall := _ray_floor_y(sc, 6.5, -4.0, 3.0, -2.0)
	var y_tube := _ray_floor_y(sc, -18.0, -32.0, -1.5, -6.0)
	var y_loft := _ray_floor_y(sc, -18.0, 4.0, 8.0, 3.8)
	var y_sanc := _ray_floor_y(sc, 18.0, -4.0, 13.0, 8.5)
	ok("TwoHornsHQ: physical floors hit at +3.6 Gate, 0.0 Tally Hall, -4.0 Dark-Tube, +5.6 Kang Loft, +10.2 Twins Sanctuary",
		absf(y_gate - 3.6) < 0.35 and absf(y_hall - 0.0) < 0.35 and absf(y_tube - (-4.0)) < 0.35
		and absf(y_loft - 5.6) < 0.35 and absf(y_sanc - 10.2) < 0.35,
		"gate=%.2f hall=%.2f tube=%.2f loft=%.2f sanc=%.2f" % [y_gate, y_hall, y_tube, y_loft, y_sanc])


func _test_rare_devisers_hq_static(sc: Node3D) -> void:
	_audit_common("RareDevisersHQ", sc, 52)
	var pol: KSimWorldPolities = sc.get("polities")
	var rd_org: KSimOrganization = pol.get_org("rare_devisers")
	var xs_org: KSimOrganization = pol.get_org("xanadu_sultanate")
	var rd_rev0: float = float(rd_org.revenues_by_kind.get("trade_sales", 0.0))
	var xs_rev0: float = float(xs_org.revenues_by_kind.get("royal_fifth", 0.0))
	sc.call("open_devisers_trade")
	sc.call("action_licence_gate")
	sc.call("action_remit_royal_fifth")
	sc.call("action_stamp_hm04")
	var rd_rev1: float = float(rd_org.revenues_by_kind.get("trade_sales", 0.0))
	var xs_rev1: float = float(xs_org.revenues_by_kind.get("royal_fifth", 0.0))
	ok("RareDevisersHQ: Outfitting trade & 20% Royal Fifth assay credit rare_devisers & reigning xanadu_sultanate orgs",
		rd_rev1 > rd_rev0 and xs_rev1 > xs_rev0,
		"rd_sales: %.2f->%.2f T, sultanate royal_fifth: %.2f->%.2f T" % [rd_rev0, rd_rev1, xs_rev0, xs_rev1])
	_step_sim_6h("RareDevisersHQ", sc, true)

	var y_fore := _ray_floor_y(sc, -24.0, 2.0, 3.0, -2.0)
	var y_rot := _ray_floor_y(sc, 6.0, 20.0, 3.0, -1.5)
	var y_hm04 := _ray_floor_y(sc, 22.5, 28.0, 8.0, 3.8)
	var y_loggia := _ray_floor_y(sc, 4.0, -28.0, 12.5, 8.2)
	ok("RareDevisersHQ: physical floors hit at 0.0 Forecourt, +0.4 Rotunda, +5.6 HM-04 Gallery, +10.0 Great-Dam Loggia",
		absf(y_fore - 0.0) < 0.35 and absf(y_rot - 0.4) < 0.35 and absf(y_hm04 - 5.6) < 0.35 and absf(y_loggia - 10.0) < 0.35,
		"fore=%.2f rot=%.2f hm04=%.2f loggia=%.2f" % [y_fore, y_rot, y_hm04, y_loggia])
