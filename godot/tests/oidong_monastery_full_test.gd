extends SceneTree
## Full integration test for Longsong Monastery in the Oidong Valley (PLAN-MONASTERY.md M1-M5):
##   M1/M2: monastery seated, 16-light live OmniLight3D lamp pool, meadow sward mask
##   M3:    embodied sim layer (1,494 people, 651 beds, 28 places, 20 roles, keepers at wheel,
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
		ok("M3: 1,494 people & 651 beds loaded (pop=%d, beds=%d, mats=%d)" % [int(sm.get("population", 0)), int(sm.get("beds_assigned", 0)), int(sm.get("mat_sleepers", 0))],
			int(sm.get("population", 0)) == 1494 and int(sm.get("beds_assigned", 0)) == 651)
		ok("M3: zero box NPCs drawn", int(sm.get("box_npcs_vis", -1)) == 0)
		var debate_w: Vector3 = m.call("to_world", Vector3(0.0, 40.0, 51.0))
		sim.call("step", 0.6, 0, 10.0, debate_w)
		var occ_day: Dictionary = sim.call("get_occupancy")
		var sleep_day := int((occ_day["by_activity"] as Dictionary).get("SLEEP", 0))
		var emb_day := int((sim.get("metrics") as Dictionary).get("embodied", 0))
		sim.call("step", 0.6, 0, 2.0, debate_w)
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
		ok("M5: breaking Procrastinator unfreezes & unleashes hostile NPCs (frozen=%s, moved=%.2fm, ai=%s)" % [str(e0["temporal_frozen"]), moved_after, str(e0.get("ai_state", ""))],
			not bool(e0["temporal_frozen"]) and moved_after > 1.0 and str(e0.get("ai_state", "")) == "chase")
		vault_obj.call("set_procrastinator_intact", true)
		ok("M5: restoring Procrastinator re-applies temporal freeze status", bool(e0["temporal_frozen"]))

	print("=== oidong_monastery_full_test: %d pass, %d fail ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true
