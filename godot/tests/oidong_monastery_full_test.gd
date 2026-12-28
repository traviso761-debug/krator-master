extends SceneTree
## Full integration test for Longsong Monastery in the Oidong Valley (PLAN-MONASTERY.md M1-M5):
##   M1/M2: monastery seated, 16-light live OmniLight3D lamp pool, meadow sward mask
##   M3:    embodied sim layer (1,494 people, 692 beds, 28 places, 20 roles, keepers at wheel,
##          real rigged KratorSimCrowd characters, zero box NPCs, schedule occupancy shift morning -> night)
##   M4:    3 hero stations (Hall of Hours clocks, woodblock press, great prayer wheel) + trailside setpieces
##   M5:    Procrastinator wheel turning + 8 seals + 3 real extraplanar.glb entities + 7 lattice colliders
## Run:
##   & <godot> --headless --path godot --script res://tests/oidong_monastery_full_test.gd '--' '--no-flora' '--no-villages' '--no-shrines'

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s" % label)
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" — " + detail) if detail != "" else ""])


## a world point inside the named room of the case (its interiors.json box, and its circle where it is round): rooms
## overlap (the Procrastinator's hall and its floor), so room_at's first match is not the test
func _in_room(m: RefCounted, rid: String, p: Vector3) -> bool:
	var lp: Vector3 = m.call("to_page", p)
	for r_v: Variant in ((m.get("imeta") as Dictionary).get("rooms", []) as Array):
		var r: Dictionary = r_v
		if str(r.get("id", "")) != rid or not (r.get("box") is Array):
			continue
		var b: Array = r["box"]
		if lp.x < float(b[0]) or lp.x > float(b[3]) or lp.y < float(b[1]) or lp.y > float(b[4]) or lp.z < float(b[2]) or lp.z > float(b[5]):
			return false
		if r.get("circle") is Array:
			var c: Array = r["circle"]
			return Vector2(lp.x - float(c[0]), lp.z - float(c[1])).length() <= float(c[2])
		return true
	return false


## the halls' serving stands (ov_monastery_econ.gd SERVING): every vat and ark the halls' stores count is drawn, on its
## floor, clear of every wall, desk and post round it, and a store's vats hold its tea and its arks its tsampa
func _serving(m: RefCounted) -> void:
	var Econ := load("res://oidong/ov_monastery_econ.gd") as GDScript
	var Sim := load("res://oidong/ov_monastery_sim.gd") as GDScript
	var KP := load("res://oidong/ov_kit_piece.gd") as GDScript
	var c := Econ.get_script_constant_map()
	var node: Node3D = m.get("node")
	var space := node.get_world_3d().direct_space_state
	var drawn := {}
	var bad: Array = []
	for r_v: Variant in (KP.get("placed") as Array):
		var r: Dictionary = r_v
		var n := r["node"] as Node3D
		if n == null or not n.has_meta("serving"):
			continue
		var id := str(n.get_meta("serving"))
		var key := str(n.get_meta("kit_root"))
		var D: Dictionary = drawn.get(id, {})
		D[key] = int(D.get(key, 0)) + 1
		drawn[id] = D
		var moved := float(r.get("moved", NAN))
		if is_nan(moved) or absf(moved) > 0.6:
			bad.append("%s %s off its floor (%s)" % [id, key, moved])
		for sb: Node in n.find_children("*", "StaticBody3D", true, false):
			var cs := sb.get_child(0) as CollisionShape3D
			var bx := (cs.shape as BoxShape3D).duplicate() as BoxShape3D
			bx.size.y -= 0.2
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = bx
			q.transform = cs.global_transform
			q.exclude = [(sb as StaticBody3D).get_rid()]
			for h: Dictionary in space.intersect_shape(q, 4):
				bad.append("%s %s stands in %s" % [id, key, (h["collider"] as Node).name])
	var want := 0
	for id2: String in (c["SERVING"] as Dictionary):
		var cap := {"butter_tea": 0.0, "tsampa": 0.0}
		for s: Array in (c["STORES"] as Dictionary)[id2]:
			var vat: bool = str(s[0]) == "tea vat"
			if not vat and str(s[0]) != "meal ark":
				continue
			want += int(s[1])
			var got := int((drawn.get(id2, {}) as Dictionary).get(c["TEA_VAT"] if vat else c["MEAL_ARK"], 0))
			if got != int(s[1]):
				bad.append("%s counts %d of its %s, %d drawn" % [id2, int(s[1]), s[0], got])
			var g := "butter_tea" if vat else "tsampa"
			cap[g] += float(s[1]) * float(s[3]) * float((c["KG_M3"] as Dictionary)[g])
		for hl: Array in (Sim.get_script_constant_map()["HAULS"] as Array):
			for g2: String in (hl[2] as Dictionary):
				if str(hl[1]) == id2 and cap.has(g2) and float(hl[2][g2]) > float(cap[g2]):
					bad.append("%s keeps %.0f kg of %s, its pieces hold %.0f" % [id2, float(hl[2][g2]), g2, float(cap[g2])])
	ok("M4: the halls' %d tea vats and meal arks drawn as their stores count them, on the floor, clear, holding their levels" % want, want == 21 and bad.is_empty(), str(bad.slice(0, 8)))


## the rooms' light (krator/kinteriors_light.gd): their day is the sky's day, by the scene's own sun at noon and at
## midnight, and no indoor surface takes it as IRRADIANCE, which SDFGI writes over (the library black at noon)
func _rooms_light(m: RefCounted) -> void:
	var KIL: GDScript = load("res://krator/kinteriors_light.gd")
	var sky: Object = scene.get("sky")
	var h0 := float(sky.get("hour"))
	var up := []
	for h in [12.0, 0.0]:
		sky.set("hour", h)
		sky.call("_update")
		up.append(float(KIL.call("sun_up", sky.get("sun"))))
	sky.set("hour", h0)
	sky.call("_update")
	var mats: Array = ((m.get("node") as Node3D).get_meta("stage7_interiors") as Dictionary)["materials"]
	var lost := 0
	for mt: ShaderMaterial in mats:
		if mt.shader.code.contains("#define K_ROOM_AMBIENT"):
			lost += 1
	ok("M1: the rooms' day is the sky's (noon %.2f, midnight %.2f), and SDFGI cannot write over it (%d of %d surfaces' light exposed)" % [up[0], up[1], lost, mats.size()],
		up[0] > 0.9 and up[1] < 0.1 and lost == 0 and not mats.is_empty())


func _initialize() -> void:
	print("=== oidong_monastery_full_test ===")
	scene = (load("res://oidong.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 10:
		return false
	var m: RefCounted = scene.get("monastery")
	ok("M1: monastery seated", m != null)
	if m == null:
		quit(1)
		return true

	var st: Dictionary = m.get("stats")
	ok("M1: 700 rooms & Deep Stair collar trimmed (rooms=%d, verts=%d)" % [int(st.get("rooms", 0)), int(st.get("deep_stair_verts", 0))],
		int(st.get("rooms", 0)) >= 690 and int(st.get("deep_stair_verts", 0)) > 0)
	ok("M1: navmesh tiles & links loaded (polys=%d, links=%d)" % [int(st.get("nav_polygons", 0)), int(st.get("nav_links", 0))],
		int(st.get("nav_polygons", 0)) > 100000 and int(st.get("nav_links", 0)) >= 10)

	# M1: the camera views of what this scene adds (data/game/monastery_views.json): in views() after the case's, in the
	# camera menu (site_pois), each indoor eye in the room it names, the lodge's eye over the valley's ground
	var extra: Array = ((KData.read_json("res://data/game/monastery_views.json") as Dictionary).get("sq80bzd7ep-monastery", []) as Array)
	var mviews: Array = m.call("views")
	var vlabels := {}
	for v_v: Variant in mviews:
		vlabels[str((v_v as Dictionary)["label"])] = v_v
	var menu := {}
	for p_v: Variant in (scene.call("site_pois") as Array):
		menu[str((p_v as Dictionary)["label"])] = p_v
	var missing: Array = []
	var off_room: Array = []
	for x_v: Variant in extra:
		var X: Dictionary = x_v
		var lb := str(X["label"])
		if not vlabels.has(lb) or not menu.has("Longsong: " + lb):
			missing.append(lb)
			continue
		if X.get("room") is String and not bool(X.get("ground", false)) and not _in_room(m, str(X["room"]), (vlabels[lb] as Dictionary)["eye"]):
			off_room.append("%s not in %s" % [lb, str(X["room"])])
	var seals_seen := 0
	for lb: String in vlabels:
		if lb.begins_with("The sealed things: LS-"):
			seals_seen += 1
	var lodge_ok := false
	if menu.has("Longsong: Shingkha: the Yuni Geomancers' lodge (outside the walls)"):
		var le: Vector3 = (menu["Longsong: Shingkha: the Yuni Geomancers' lodge (outside the walls)"] as Dictionary)["eye"]
		lodge_ok = le.y > float(scene.call("height_at", le.x, le.z)) + 2.0
	ok("M1: camera views of the scene's additions (extra=%d, views=%d, seals=%d, missing=%s, off_room=%s, lodge_over_ground=%s)" % [
		extra.size(), mviews.size(), seals_seen, str(missing), str(off_room), str(lodge_ok)],
		extra.size() >= 18 and missing.is_empty() and off_room.is_empty() and seals_seen == 8 and lodge_ok)

	# M2: Live lamp pool & meadow mask
	var vault_eye: Vector3 = m.call("to_world", Vector3(0.0, -58.0, 145.0))
	m.call("update", 0.8, vault_eye, 0.5)
	var pool: Array = m.get("_lamp_pool")
	var lit_vault := 0
	for ol_v: Variant in pool:
		if (ol_v as OmniLight3D).visible:
			lit_vault += 1
	ok("M2: live lamp pool activates in Procrastinator Vault (%d/%d lit)" % [lit_vault, pool.size()], lit_vault >= 8)

	var hall_eye: Vector3 = m.call("to_world", Vector3(0.0, 37.0, 15.0))
	m.call("update", 0.8, hall_eye, 0.5)
	var lit_hall := 0
	for ol_v: Variant in pool:
		if (ol_v as OmniLight3D).visible:
			lit_hall += 1
	ok("M2: live lamp pool activates in Hall of Pillars (%d/%d lit)" % [lit_hall, pool.size()], lit_hall >= 4)

	var meadow_in := bool(m.call("is_meadow_world", (m.call("to_world", Vector3(150.0, -7.5, -20.0)) as Vector3).x, (m.call("to_world", Vector3(150.0, -7.5, -20.0)) as Vector3).z))
	var paved_in := bool(m.call("is_meadow_world", (m.call("to_world", Vector3(0.0, -7.5, -100.0)) as Vector3).x, (m.call("to_world", Vector3(0.0, -7.5, -100.0)) as Vector3).z))
	ok("M2: meadow mask allows gardens/orchards and excludes paved avenue (garden=%s, avenue=%s)" % [str(meadow_in), str(paved_in)], meadow_in and not paved_in)

	# M3: Embodied sim layer
	var sim: Node3D = scene.get("monastery_sim")
	ok("M3: MonasterySim present", sim != null)
	if sim != null:
		var sm: Dictionary = sim.get("metrics")
		# every resident on a berth of its home or living in the valley (a home houses no more than its berths); no mats
		ok("M3: 1,494 people, every resident on a berth or living in the valley (pop=%d, berths=%d of %d, in the valley=%d, mats=%d)" % [int(sm.get("population", 0)),
			int(sm.get("beds_assigned", 0)), int(sm.get("beds_total", 0)), int(sm.get("housed_out", 0)), int(sm.get("mat_sleepers", 0))],
			int(sm.get("population", 0)) == 1494 and int(sm.get("beds_assigned", 0)) + int(sm.get("housed_out", 0)) == 1344 and int(sm.get("mat_sleepers", 0)) == 0)
		ok("M3: zero box NPCs drawn", int(sm.get("box_npcs_vis", -1)) == 0)
		# each of the 32 people drawn has a seed of their own (it decides their colouring, hair and timing): as the pool asks for them,
		# and on the bodies the crowd has made (none where the character pieces are not built)
		var crowd: Node3D = sim.get("crowd")
		var asked: Array = crowd.get("spawn_specs")
		var made: Array = crowd.get("npcs")
		var seeds := {}
		for sp_v: Variant in asked:
			seeds[int((sp_v as Dictionary)["seed"])] = true
		var made_seeds := {}
		for e_v: Variant in made:
			made_seeds[int((e_v as Dictionary)["seed"])] = true
		ok("M3: the 32 people drawn have 32 different seeds (%d of %d asked for, %d of %d made)" % [seeds.size(), asked.size(), made_seeds.size(), made.size()],
			asked.size() == 32 and seeds.size() == 32 and made_seeds.size() == made.size())
		var debate_w: Vector3 = m.call("to_world", Vector3(0.0, 40.0, 51.0))
		var d0 := int(floor(float(sim.get("now_min")) / 1440.0))
		sim.call("step", 0.6, d0 + 1, 10.0, debate_w)
		var occ_day: Dictionary = sim.call("get_occupancy")
		var sleep_day := int((occ_day["by_activity"] as Dictionary).get("SLEEP", 0))
		var emb_day := int((sim.get("metrics") as Dictionary).get("embodied", 0))
		sim.call("step", 0.6, d0 + 2, 2.0, debate_w)
		var occ_night: Dictionary = sim.call("get_occupancy")
		var sleep_night := int((occ_night["by_activity"] as Dictionary).get("SLEEP", 0))
		var keepers := int((sim.get("metrics") as Dictionary).get("keepers_at_wheel", 0))
		ok("M3: schedule shifts occupancy from day to night (day_sleep=%d, night_sleep=%d, keepers=%d, embodied=%d)" % [sleep_day, sleep_night, keepers, emb_day],
			sleep_night > sleep_day + 200 and keepers >= 3 and emb_day >= 8)

	# M4: Hero stations & trailside setpieces
	var pst: Dictionary = st.get("props", {})
	ok("M4: 3 hero stations placed (count=%d, colliders=%d)" % [int(pst.get("hero_stations", 0)), int(pst.get("colliders", 0))],
		int(pst.get("hero_stations", 0)) == 3)
	ok("M4: trailside setpieces placed (count=%d)" % int(pst.get("trailside", 0)), int(pst.get("trailside", 0)) >= 4)

	# M5: Procrastinator wheel, 7 hostile extraplanar charactermodel NPCs & temporal freezing status
	var vst: Dictionary = st.get("vault", {})
	ok("M5: 8 seals, 7 hostile extraplanar charactermodel NPCs, 7 temporal-frozen, 7 lattice colliders (seals=%d, xp=%d, frozen=%d, cols=%d, cleared=%d)" % [
		int(vst.get("seals", 0)), int(vst.get("hostile_npcs", 0)), int(vst.get("temporal_frozen", 0)), int(vst.get("colliders", 0)), int(vst.get("field_tris_cleared", 0))],
		int(vst.get("seals", 0)) == 8 and int(vst.get("hostile_npcs", 0)) == 7 and int(vst.get("temporal_frozen", 0)) == 7 and int(vst.get("colliders", 0)) == 7)
	var vault_obj: RefCounted = m.get("vault")
	var pivot: Node3D = vault_obj.get("wheel_pivot") as Node3D if vault_obj != null else null
	var ry0 := pivot.rotation.y if pivot != null else 0.0
	m.call("update", 0.8, vault_eye, 2.0)
	var ry1 := pivot.rotation.y if pivot != null else 0.0
	ok("M5: Procrastinator wheel turns while intact (dy=%.4f rad in 2s)" % absf(ry1 - ry0), absf(ry1 - ry0) > 0.05)

	# Verify hostile NPCs stay frozen while intact, and unfreeze + chase player when Procrastinator breaks
	var ents: Array = vault_obj.get("entities") if vault_obj != null else []
	if ents.size() > 0:
		var e0: Dictionary = ents[0]
		var n0: Node3D = e0["node"] as Node3D
		var p_before := n0.position
		var near_player := p_before + Vector3(0.0, 0.0, 6.0)
		vault_obj.call("update", 1.0, near_player)
		ok("M5: hostile extraplanar NPC stays frozen while Procrastinator intact (moved=%.3fm)" % n0.position.distance_to(p_before),
			bool(e0["hostile"]) and bool(e0["temporal_frozen"]) and n0.position.distance_to(p_before) < 0.001)
		vault_obj.call("set_procrastinator_intact", false)
		vault_obj.call("update", 1.0, near_player)
		var moved_after := n0.position.distance_to(p_before)
		var vstats: Dictionary = vault_obj.get("stats")
		var ops_ref: Node3D = scene.get("monastery_ops")
		var breach_alerted := bool(ops_ref.get("vault_breach_alert")) if ops_ref != null else false
		ok("M5: breaking Procrastinator unfreezes & casts KCombatBrain ability + alerts Ops (brains=%d, moved=%.2fm, casts=%d, alert=%s)" % [
			int(vstats.get("combat_brains", 0)), moved_after, int(vstats.get("ability_casts", 0)), str(breach_alerted)],
			not bool(e0["temporal_frozen"]) and moved_after > 1.0 and int(vstats.get("combat_brains", 0)) == 7 and int(vstats.get("ability_casts", 0)) >= 1 and breach_alerted)
		vault_obj.call("set_procrastinator_intact", true)
		ok("M5: restoring Procrastinator re-applies temporal freeze status", bool(e0["temporal_frozen"]))

	# M6: Economy, Gifts of Fealty & Esteem, Qiblai 8-Orders revenue, info trading, closed ledger
	var econ: Node3D = scene.get("monastery_econ")
	ok("Econ: MonasteryEcon present", econ != null)
	if econ != null:
		econ.call("trigger_special_caravan", "gifts_of_fealty")
		econ.call("trigger_special_caravan", "gifts_of_esteem")
		# a day on the one clock: the people step the economy (they eat its meals, crew its works)
		if sim != null:
			var t_now := float(sim.get("now_min"))
			for hh in range(1, 25):
				var tt := t_now + float(hh) * 60.0
				sim.call("step", 1.0, int(floor(tt / 1440.0)), fposmod(tt / 60.0, 24.0), m.call("to_world", Vector3(0.0, 40.0, 51.0)))
		else:
			econ.call("advance_hours", 24.0)
		var em: Dictionary = econ.get("metrics")
		var rep: Dictionary = econ.call("get_ledger_report")
		# (the registry rates, 2026-12-24: a chronicle is 80 scribe-hours a kilo, clockwork 50 hours, a mini-procrastinator 200)
		ok("Econ: 24h production & meals (sutras=%.1f, chronicles=%.1f, meals=%.0f, crates=%d)" % [
			float(em.get("sutras_printed", 0.0)), float(em.get("chronicles_printed", 0.0)), float(em.get("meals_served", 0.0)), int(em.get("chapterhouse_crates_sent", 0))],
			float(em.get("sutras_printed", 0.0)) > 10.0 and float(em.get("chronicles_printed", 0.0)) > 1.0 and float(em.get("meals_served", 0.0)) > 100.0)
		# (each craft worked, and its output what its hand-hours make at the registry's time, whatever the governor's pace, 0.3 to
		# 1.5: a kilo of clockwork is 50 hours, of gear 10, a mini-procrastinator 200)
		var crafts_ok := true
		for cr: Array in [["clockwork_crafted", "instruments", 50.0], ["order_gear_crafted", "order_gear", 10.0], ["mini_procrastinators_crafted", "mini_procrastinator", 200.0]]:
			var hrs: float = float(((em.get("line_diag", {}) as Dictionary).get(cr[1], [0.0]) as Array)[0])
			var worked: float = float(em.get(cr[0], 0.0)) * float(cr[2])
			print("    %s: %.2f made, %.0f hand-hours, %.0f hours' worth" % [cr[1], float(em.get(cr[0], 0.0)), hrs, worked])
			crafts_ok = crafts_ok and hrs > 0.0 and worked >= hrs * 0.25 and worked <= hrs * 1.55
		ok("Econ: skilled artisanal crafting (clockwork=%.1f, order_gear=%.1f, mini_procrastinators=%.2f)" % [
			float(em.get("clockwork_crafted", 0.0)), float(em.get("order_gear_crafted", 0.0)), float(em.get("mini_procrastinators_crafted", 0.0))],
			crafts_ok)
		ok("Econ: Gifts of Fealty & Esteem + Qiblai 8-Orders revenue (fealty=%d, esteem=%d, qiblai_shares=%d)" % [
			int(em.get("gifts_of_fealty_received", 0)), int(em.get("gifts_of_esteem_received", 0)), int(em.get("qiblai_revenue_shares", 0))],
			int(em.get("gifts_of_fealty_received", 0)) >= 1 and int(em.get("gifts_of_esteem_received", 0)) >= 1 and int(em.get("qiblai_revenue_shares", 0)) >= 2)
		ok("Econ: caravans arrive, trade & depart (arr=%d, trades=%d, dep=%d)" % [
			int(em.get("caravan_arrivals", 0)), int(em.get("caravan_trades", 0)), int(em.get("caravan_departures", 0))],
			int(em.get("caravan_arrivals", 0)) >= 2 and int(em.get("caravan_trades", 0)) >= 2 and int(em.get("caravan_departures", 0)) >= 1)
		ok("Econ: vehicle headway >= 4.8m & zero box vehicles (min_sep=%.2fm, box=%d)" % [
			float(em.get("min_veh_sep", 0.0)), int(em.get("box_vehicles_vis", -1))],
			float(em.get("min_veh_sep", 0.0)) >= 4.8 and int(em.get("box_vehicles_vis", -1)) == 0)

	# M7: Order Worship, Study, Training, Diplomacy, Year-round Xanadu Pilgrims & Internal Affairs
	var affairs: Node3D = scene.get("monastery_affairs")
	ok("Affairs: MonasteryAffairs present", affairs != null)
	if affairs != null:
		for h in range(24):
			affairs.call("step", 0.5, 1, float(h) + 0.25)
		var am: Dictionary = affairs.get("metrics")
		ok("Affairs: 24h Order cycle + Xanadu pilgrims (bells=%d, debates=%d, drills=%d, audiences=%d, pilgrims=%d, fixtures=%d)" % [
			int(am.get("bells_rung", 0)), int(am.get("debates_held", 0)), int(am.get("drills_held", 0)),
			int(am.get("audiences_held", 0)), int(am.get("xanadu_pilgrims_arrived", 0)), int(am.get("world_fixtures", 0))],
			int(am.get("bells_rung", 0)) >= 5 and int(am.get("debates_held", 0)) >= 2 and int(am.get("drills_held", 0)) >= 2
			and int(am.get("audiences_held", 0)) >= 2 and int(am.get("xanadu_pilgrims_arrived", 0)) >= 9)

	# M8: Radio Room (rw.k2.map-room), Global Operations, 3-tier Evidence, Info Trading, Expeditions & Shingkha Geomancers' Lodge
	var ops: Node3D = scene.get("monastery_ops")
	ok("Ops: MonasteryOps present", ops != null)
	if ops != null:
		for h in range(24):
			ops.call("step", 0.5, 1, float(h) + 0.25)
		var om: Dictionary = ops.get("metrics")
		ok("Ops: Radio Room & Shingkha Geomancers' Lodge outside monastery walls (fixtures=%d, outside=%s)" % [
			int(om.get("world_fixtures", 0)), str(om.get("geomancer_lodge_outside_walls", false))],
			int(om.get("world_fixtures", 0)) >= 9 and bool(om.get("geomancer_lodge_outside_walls", false)))
		ok("Ops: 3-tier evidence grammar SEEN/SAID/INFERRED + Prismatic/Qiblai + info trades (seen=%d, said=%d, inf=%d, trades=%d, exp=%d)" % [
			int(om.get("evidence_seen", 0)), int(om.get("evidence_said", 0)), int(om.get("evidence_inferred", 0)),
			int(om.get("info_trades_brokered", 0)), int(om.get("expeditions_planned", 0))],
			int(om.get("evidence_seen", 0)) > 0 and int(om.get("evidence_said", 0)) > 0 and int(om.get("evidence_inferred", 0)) > 0
			and int(om.get("info_trades_brokered", 0)) >= 2 and int(om.get("expeditions_planned", 0)) >= 3)
		if econ != null:
			var rep2: Dictionary = econ.call("get_ledger_report")
			ok("Econ: double-entry ledger & treasury remain closed after Gifts, Qiblai share, info trades & expedition outfitting (ledger_res=%.6f, treasury_res=%.6f)" % [
				float(rep2["max_residual"]), float(rep2["treasury_residual"])],
				float(rep2["max_residual"]) < 1e-4 and float(rep2["treasury_residual"]) < 1e-4)

	# M9: Annual Masked Cham Dance of the Cataclysm (Day 180, 5 acts, 8 rigged cham dancers, closed ledger offerings)
	var cham: Node3D = scene.get("monastery_cham")
	ok("Cham: MonasteryCham present", cham != null)
	if cham != null:
		for h_act in [8.5, 10.0, 11.5, 13.5, 15.0]:
			cham.call("step", 0.5, 180, h_act)
		var cm: Dictionary = cham.get("metrics")
		ok("Cham: annual Day 180 masked Cham Dance performed all 5 Cataclysm acts (dancers=%d, acts=%d, pilgrims=%d)" % [
			int(cm.get("dancers_spawned", 0)), int(cm.get("acts_performed", 0)), int(cm.get("festival_pilgrims", 0))],
			int(cm.get("dancers_spawned", 0)) == 8 and int(cm.get("acts_performed", 0)) == 5 and int(cm.get("festival_pilgrims", 0)) >= 180)
		if econ != null:
			var rep3: Dictionary = econ.call("get_ledger_report")
			ok("Cham: ledger remains strictly closed after festival offerings (ledger_res=%.6f, treasury_res=%.6f)" % [
				float(rep3["max_residual"]), float(rep3["treasury_residual"])],
				float(rep3["max_residual"]) < 1e-4 and float(rep3["treasury_residual"]) < 1e-4)

	# M10: Monastery HUD, Fast-Travel Landmarks, Proximity [E] Interactions & Procedural Audio Cues
	var mo: RefCounted = scene.get("monastery")
	var mhud: CanvasLayer = scene.get("monastery_hud")
	var minteract: RefCounted = scene.get("monastery_interact")
	var maudio: RefCounted = scene.get("monastery_audio")
	ok("M10: MonasteryHud, Interact & Audio present", mhud != null and minteract != null and maudio != null)
	if mhud != null:
		var snap: Dictionary = mhud.call("get_telemetry_snapshot")
		var lm_ok := true
		for lk: String in (snap["landmarks"] as Array):
			var wp: Vector3 = mhud.call("landmark_world_pos", lk)
			if wp == Vector3.ZERO:
				lm_ok = false
		ok("M10: HUD telemetry & 5 fast-travel landmarks valid (landmarks=%d, pilgrims=%d)" % [
			(snap["landmarks"] as Array).size(), int(snap.get("pilgrims", 0))],
			(snap["landmarks"] as Array).size() == 5 and lm_ok)
	if minteract != null:
		var st_arr: Array = minteract.get("stations")
		var map_pos: Vector3 = mo.call("to_world", Vector3(72.0, 49.0, 124.5))
		var r_map: Dictionary = minteract.call("interact", map_pos)
		var sh_h: float = float(scene.call("height_at", 96.0, 896.0))
		var r_sh: Dictionary = minteract.call("interact", Vector3(96.0, sh_h + 1.0, 896.0))
		var v_pos: Vector3 = mo.call("to_world", Vector3(0.0, -61.5, 118.0))
		var r_brk: Dictionary = minteract.call("interact", v_pos)
		if maudio != null:
			maudio.call("step", 1.5, mo, scene.get("monastery_affairs"), cham)
		var r_res: Dictionary = minteract.call("interact", v_pos)
		minteract.call("update", map_pos)
		var act_st: Dictionary = minteract.get("active_station")
		ok("M10: on the interaction contract, the station picked at the map table is the map table (%s)" % str(act_st.get("id", "")), str(act_st.get("id", "")) == "world_map_table")
		ok("M10: 7 proximity [E] stations interact cleanly (stations=%d, map=%s, shingkha=%s, vault_toggle=%s)" % [
			st_arr.size(), str(r_map["ok"]), str(r_sh["ok"]), str(r_brk["ok"] and r_res["ok"])],
			st_arr.size() == 7 and bool(r_map["ok"]) and bool(r_sh["ok"]) and bool(r_brk["ok"]) and bool(r_res["ok"]))
	if maudio != null:
		maudio.call("step", 1.5, mo, scene.get("monastery_affairs"), cham)
		var ast: Dictionary = maudio.get("stats")
		ok("M10: procedural monastery audio cues fire (bells=%d, chimes=%d, cham_drums=%d, vault_hum=%s)" % [
			int(ast.get("bell_cues", 0)), int(ast.get("chime_cues", 0)), int(ast.get("cham_drum_cues", 0)), str(ast.get("vault_hum_active", false))],
			int(ast.get("bell_cues", 0)) >= 1 and int(ast.get("chime_cues", 0)) >= 1 and int(ast.get("cham_drum_cues", 0)) >= 1 and bool(ast.get("vault_hum_active", false)))

	if not (m.get("stats") as Dictionary).has("kit_snap"):   # (a short headless run may end before the scene has seated its pieces)
		(m.get("stats") as Dictionary)["kit_snap"] = (load("res://oidong/ov_kit_piece.gd") as GDScript).call("snap_all", (m.get("node") as Node3D).get_world_3d().direct_space_state)
		m.set("_snap_frames", -1)
	_serving(m)
	_rooms_light(m)
	print("=== oidong_monastery_full_test: %d pass, %d fail ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true
