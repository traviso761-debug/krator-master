# Headless Godot 4.7.2 verification suite for KPneumaticGateGunTurret & KLodgedProjectiles.
# Run with:
#   /tmp/godot --headless --path godot --script res://tests/pneumatic_gategun_turret_test.gd
extends SceneTree

const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")

var passed: int = 0
var failed: int = 0


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] ", label)
	else:
		failed += 1
		print("  [FAIL] ", label)


var _ran: bool = false


func _process(_dt: float) -> bool:
	if _ran:
		return true
	_ran = true
	print("=== Krator Pneumatic Gate-Gun Turret & Lodged Projectiles Headless Suite ===")
	_test_1_stalker_parity_and_pace()
	_test_2_skill_perception_hit_chance_and_ballistics()
	_test_3_pc_man_aim_fire_reload_dismount()
	_test_4_npc_gunner_ai_and_xp()
	_test_5_heavy_armor_ap_stagger_and_persistent_impale()
	_test_6_ground_and_wall_miss_lodging()
	_test_7_shared_lodged_lifecycle_heal_and_half_day()

	KLodgedProjectiles.clear_all()
	KMeshyProps.clear_cache()
	print("---------------------------------------------------------------------------")
	print("Gate-Gun Turret Headless Summary: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
	return true


# Helper: build a Skeleton3D with authentic MPFB2 Humanoid bone names & rest poses
func _make_mpfb_skeleton_enemy(parent: Node3D, pos: Vector3, p_name: String = "MPFB_Enemy") -> Dictionary:
	var enemy := Node3D.new()
	enemy.name = p_name
	enemy.position = pos
	parent.add_child(enemy)

	var skel := Skeleton3D.new()
	skel.name = "Skeleton3D"
	enemy.add_child(skel)

	var bones := [
		["Hips", -1, Vector3(0.0, 1.00, 0.0)],
		["Spine", 0, Vector3(0.0, 0.10, 0.0)],
		["Spine1", 1, Vector3(0.0, 0.12, 0.0)],
		["Spine2", 2, Vector3(0.0, 0.14, 0.0)],
		["Neck", 3, Vector3(0.0, 0.18, 0.0)],
		["Head", 4, Vector3(0.0, 0.10, 0.0)],
		["LeftArm", 3, Vector3(0.20, 0.12, 0.0)],
		["RightArm", 3, Vector3(-0.20, 0.12, 0.0)],
		["LeftUpLeg", 0, Vector3(0.11, -0.05, 0.0)],
		["RightUpLeg", 0, Vector3(-0.11, -0.05, 0.0)],
	]
	for b in bones:
		var bi := skel.add_bone(String(b[0]))
		if int(b[1]) >= 0:
			skel.set_bone_parent(bi, int(b[1]))
		var xf := Transform3D(Basis.IDENTITY, b[2] as Vector3)
		skel.set_bone_rest(bi, xf)
		skel.set_bone_pose_position(bi, b[2] as Vector3)

	var stats := KCombatStats.new("human")
	var brain := KCombatBrain.new().setup(p_name, stats)
	brain.actor_3d = enemy
	enemy.add_child(brain)
	return {"node": enemy, "skeleton": skel, "stats": stats, "brain": brain, "side": "foe", "radius": 0.42, "height": 1.78}


func _make_dummy_proj(p_name: String, length_m: float = 0.76) -> Node3D:
	var n := Node3D.new()
	n.name = p_name
	n.set_meta("proj_tip_z", length_m * 0.5)
	return n


# 1. Exact Stalker Harpoon Parity against combat-links.json + KGamePace half-day constant
func _test_1_stalker_parity_and_pace() -> void:
	print("\n[Suite 1] Exact Stalker Harpoon Parity (combat-links.json) & KGamePace 1/2-Day Constant")
	var links := KCombatLinks.new()
	check(links.source_path != "" and links.has_link("stalker_harpoon_reel"),
		"Loaded combat-links.json with stalker_harpoon_reel (%s)" % links.source_path)

	var row := links.get_link("stalker_harpoon_reel")
	var prof := KPneumaticGateGunTurret.stalker_harpoon_profile(links)
	check(bool(prof["synced_from_links"]), "Turret profile synced live from combat-links.json")
	check(is_equal_approx(float(prof["speed_mps"]), 45.0)
		and is_equal_approx(float(prof["gravity"]), 9.8)
		and is_equal_approx(float(prof["range_m"]), 30.0)
		and is_equal_approx(float(prof["max_flight_m"]), 75.0)
		and is_equal_approx(float(prof["reload_s"]), 1.65),
		"Ballistic constants match st_harpooner (45 m/s, 9.8 m/s^2, 30 m opt / 75 m max, 1.65 s reload)")
	check(is_equal_approx(float(prof["base_dmg"]), float(row["base_dmg"]))
		and is_equal_approx(float(prof["base_dmg"]), 34.0)
		and is_equal_approx(float(prof["poise_dmg"]), float(row["poise_dmg"]))
		and is_equal_approx(float(prof["poise_dmg"]), 46.0)
		and String(prof["dmg_type"]) == String(row["dmg_type"])
		and String(prof["dmg_type"]) == "pierce"
		and String(prof["target_zone"]) == String(row["target_zone"])
		and is_equal_approx(float(prof["armor_pen"]), 0.80),
		"Damage parity exact: base_dmg=34, poise_dmg=46, dmg_type='pierce', zone='chest', armor_pen=0.80")

	var expected_half_day := KGamePace.DAY_REAL_MIN * 30.0
	check(is_equal_approx(KLodgedProjectiles.HALF_DAY_GAME_HOURS, 12.0)
		and is_equal_approx(KLodgedProjectiles.half_day_real_seconds(), expected_half_day)
		and is_equal_approx(expected_half_day, 2160.0),
		"KLodgedProjectiles 1/2-day lifetime matches KGamePace (12.0 h = %.1f s at %.0f min/day)" % [
			KLodgedProjectiles.half_day_real_seconds(), KGamePace.DAY_REAL_MIN,
		])


# 2. Skill + Perception Hit Chance, Effective Range, Spread & Ballistic Solver
func _test_2_skill_perception_hit_chance_and_ballistics() -> void:
	print("\n[Suite 2] Ranged + Perception + Dexterity + Dodge + Distance Monotonicity & Ballistic Lead")
	var tgt := KCombatStats.new("human")
	tgt.dodge = 25.0

	# Ranged monotonicity
	var op_r_lo := KCombatStats.new("human"); op_r_lo.ranged = 10.0; op_r_lo.perception = 40.0; op_r_lo.dexterity = 40.0
	var op_r_mi := KCombatStats.new("human"); op_r_mi.ranged = 50.0; op_r_mi.perception = 40.0; op_r_mi.dexterity = 40.0
	var op_r_hi := KCombatStats.new("human"); op_r_hi.ranged = 90.0; op_r_hi.perception = 40.0; op_r_hi.dexterity = 40.0
	var hc_r_lo := KPneumaticGateGunTurret.compute_hit_chance(op_r_lo, tgt, 20.0)
	var hc_r_mi := KPneumaticGateGunTurret.compute_hit_chance(op_r_mi, tgt, 20.0)
	var hc_r_hi := KPneumaticGateGunTurret.compute_hit_chance(op_r_hi, tgt, 20.0)
	check(hc_r_lo < hc_r_mi and hc_r_mi < hc_r_hi,
		"Ranged skill monotonically lifts hit chance at 20 m: %.3f < %.3f < %.3f" % [hc_r_lo, hc_r_mi, hc_r_hi])

	# Perception monotonicity + effective sighting range stretch at long rampart distance (40 m)
	var op_p_lo := KCombatStats.new("human"); op_p_lo.ranged = 55.0; op_p_lo.perception = 10.0; op_p_lo.dexterity = 40.0
	var op_p_mi := KCombatStats.new("human"); op_p_mi.ranged = 55.0; op_p_mi.perception = 50.0; op_p_mi.dexterity = 40.0
	var op_p_hi := KCombatStats.new("human"); op_p_hi.ranged = 55.0; op_p_hi.perception = 95.0; op_p_hi.dexterity = 40.0
	var rng_lo := KPneumaticGateGunTurret.effective_sighting_range(op_p_lo)
	var rng_mi := KPneumaticGateGunTurret.effective_sighting_range(op_p_mi)
	var rng_hi := KPneumaticGateGunTurret.effective_sighting_range(op_p_hi)
	var hc_p_lo := KPneumaticGateGunTurret.compute_hit_chance(op_p_lo, tgt, 40.0)
	var hc_p_mi := KPneumaticGateGunTurret.compute_hit_chance(op_p_mi, tgt, 40.0)
	var hc_p_hi := KPneumaticGateGunTurret.compute_hit_chance(op_p_hi, tgt, 40.0)
	check(rng_lo < rng_mi and rng_mi < rng_hi and hc_p_lo < hc_p_mi and hc_p_mi < hc_p_hi and (hc_p_hi - hc_p_lo) > 0.25,
		"Perception stretches sighting range (%.1f -> %.1f -> %.1f m) & lifts 40 m rampart accuracy (%.3f -> %.3f -> %.3f)" % [
			rng_lo, rng_mi, rng_hi, hc_p_lo, hc_p_mi, hc_p_hi,
		])

	# Dodge & distance & air visibility monotonicity
	var tgt_fast := KCombatStats.new("human"); tgt_fast.dodge = 85.0
	var tgt_slow := KCombatStats.new("human"); tgt_slow.dodge = 5.0
	var hc_slow := KPneumaticGateGunTurret.compute_hit_chance(op_p_mi, tgt_slow, 20.0)
	var hc_fast := KPneumaticGateGunTurret.compute_hit_chance(op_p_mi, tgt_fast, 20.0)
	var hc_near := KPneumaticGateGunTurret.compute_hit_chance(op_p_mi, tgt, 10.0)
	var hc_far := KPneumaticGateGunTurret.compute_hit_chance(op_p_mi, tgt, 42.0)
	var hc_fog := KPneumaticGateGunTurret.compute_hit_chance(op_p_mi, tgt, 20.0, 0.5)
	check(hc_slow > hc_fast and hc_near > hc_far and hc_fog < KPneumaticGateGunTurret.compute_hit_chance(op_p_mi, tgt, 20.0, 1.0),
		"Hit chance decreases with higher target dodge (%.3f vs %.3f), distance (%.3f vs %.3f) & fog (%.3f)" % [
			hc_slow, hc_fast, hc_near, hc_far, hc_fog,
		])

	# Spread tightening from novice (~0.085 rad) to elite (~0.012 rad)
	var nov := KCombatStats.new("human"); nov.ranged = 0.0; nov.perception = 0.0; nov.dexterity = 0.0
	var eli := KCombatStats.new("human"); eli.ranged = 100.0; eli.perception = 100.0; eli.dexterity = 100.0
	var sp_nov := KPneumaticGateGunTurret.compute_spread_rad(nov, 20.0)
	var sp_eli := KPneumaticGateGunTurret.compute_spread_rad(eli, 20.0)
	var sp_p_lo := KPneumaticGateGunTurret.compute_spread_rad(op_p_lo, 25.0)
	var sp_p_hi := KPneumaticGateGunTurret.compute_spread_rad(op_p_hi, 25.0)
	check(is_equal_approx(sp_nov, 0.085) and is_equal_approx(sp_eli, 0.012) and sp_p_hi < sp_p_lo,
		"Angular spread tightens novice %.4f rad -> elite %.4f rad (perc 10: %.4f -> perc 95: %.4f)" % [
			sp_nov, sp_eli, sp_p_lo, sp_p_hi,
		])

	# Ballistic pitch solver: level 25 m, elevated rampart (6 m -> 1.2 m), moving target lead, pitch clamp
	var m0 := Vector3(0.0, 1.2, 0.0)
	var t0 := Vector3(0.0, 1.2, 25.0)
	var sol_lvl := KPneumaticGateGunTurret.solve_ballistic_pitch(m0, t0)
	var tf := float(sol_lvl["flight_time_s"])
	var sim_end := m0 + (sol_lvl["dir"] as Vector3) * 45.0 * tf + Vector3(0.0, -0.5 * 9.8 * tf * tf, 0.0)
	check(bool(sol_lvl["reachable"]) and bool(sol_lvl["in_pitch_limits"]) and sim_end.distance_to(t0) < 0.02,
		"Level 25 m ballistic solution hits within %.4f m (pitch=%.2f deg, t=%.3f s)" % [
			sim_end.distance_to(t0), rad_to_deg(float(sol_lvl["pitch_rad"])), tf,
		])

	var m_ramp := Vector3(0.0, 6.2, 0.0)
	var t_low := Vector3(12.0, 1.2, 24.0)
	var sol_ramp := KPneumaticGateGunTurret.solve_ballistic_pitch(m_ramp, t_low)
	var tf_r := float(sol_ramp["flight_time_s"])
	var sim_r := m_ramp + (sol_ramp["dir"] as Vector3) * 45.0 * tf_r + Vector3(0.0, -0.5 * 9.8 * tf_r * tf_r, 0.0)
	check(float(sol_ramp["pitch_rad"]) < 0.0 and bool(sol_ramp["in_pitch_limits"]) and sim_r.distance_to(t_low) < 0.02,
		"Elevated rampart downward ballistic solution accurate to %.4f m (pitch=%.2f deg)" % [
			sim_r.distance_to(t_low), rad_to_deg(float(sol_ramp["pitch_rad"])),
		])

	var tv := Vector3(5.0, 0.0, -2.5)
	var sol_mv := KPneumaticGateGunTurret.solve_ballistic_pitch(m0, Vector3(-2.0, 1.3, 28.0), tv)
	var tf_m := float(sol_mv["flight_time_s"])
	var sim_m := m0 + (sol_mv["dir"] as Vector3) * 45.0 * tf_m + Vector3(0.0, -0.5 * 9.8 * tf_m * tf_m, 0.0)
	var true_tgt := Vector3(-2.0, 1.3, 28.0) + tv * tf_m
	check(sim_m.distance_to(true_tgt) < 0.03,
		"Moving-target ballistic lead intercepts within %.4f m after %.3f s flight" % [sim_m.distance_to(true_tgt), tf_m])

	var sol_high := KPneumaticGateGunTurret.solve_ballistic_pitch(m0, Vector3(0.0, 30.0, 5.0))
	check(not bool(sol_high["in_pitch_limits"]) and is_equal_approx(rad_to_deg(float(sol_high["pitch_rad"])), 32.0),
		"Extreme elevation clamps cleanly to +32.0 deg and flags in_pitch_limits=false")


# 3. PC Man, Operator_Stand Orbit, Aim, HUD, Fire, Pivot_Harpoon Hide/Reveal, Reload & Dismount
func _test_3_pc_man_aim_fire_reload_dismount() -> void:
	print("\n[Suite 3] PC Turret Controls: Man, Operator_Stand Orbit, Aim, HUD, Fire, Reload & Dismount")
	KLodgedProjectiles.clear_all()
	var world := Node3D.new()
	world.name = "PC_TestWorld"
	root.add_child(world)

	var turret := KMeshyProps.spawn_interactive_gategun_turret(world, Vector3(2.0, 0.0, -1.0), deg_to_rad(15.0), {
		"turret_id": "rampart_gun_west",
	})
	check(turret != null and not turret.rig.is_empty() and turret.operator_stand != null,
		"KMeshyProps.spawn_interactive_gategun_turret created rigged turret + Operator_Stand")

	var py: Node3D = turret.rig.get("pivot_yaw", null) as Node3D
	check(py != null and turret.operator_stand.get_parent() == py,
		"Operator_Stand is parented inside Pivot_Yaw for automatic breech orbit")

	var pc := Node3D.new()
	pc.name = "Player_PC"
	world.add_child(pc)
	var pc_stats := KCombatStats.new("human")
	pc_stats.ranged = 68.0
	pc_stats.perception = 74.0
	pc_stats.dexterity = 55.0

	var bystander := Node3D.new()
	bystander.name = "Other_NPC"
	world.add_child(bystander)

	check(turret.interact_prompt(pc) == "Man Pneumatic Gate-Gun", "Unmanned prompt is 'Man Pneumatic Gate-Gun'")
	var mounted := turret.man_turret(pc, pc_stats, null, "party", true)
	check(mounted and turret.is_manned() and turret.is_player_manned() and turret.get_operator() == pc,
		"PC successfully manned turret")
	check(turret.interact_prompt(pc) == "Leave Pneumatic Gate-Gun"
		and turret.interact_prompt(bystander) == "Turret Occupied"
		and not turret.man_turret(bystander, KCombatStats.new("human")),
		"Occupied prompt & lock reject second operator while showing 'Leave Pneumatic Gate-Gun' to PC")

	var pos_before := pc.global_position
	check(absf(pos_before.y - turret.global_position.y) < 0.01,
		"PC stands grounded at turret floor elevation (y=%.3f vs %.3f)" % [pos_before.y, turret.global_position.y])

	turret.aim_delta(deg_to_rad(35.0), deg_to_rad(14.0))
	var pos_after := pc.global_position
	check(pos_before.distance_to(pos_after) > 0.55 and absf(pos_after.y - turret.global_position.y) < 0.01,
		"Aiming yaw orbits PC behind breech on floor (moved %.2f m, y=%.3f)" % [pos_before.distance_to(pos_after), pos_after.y])

	# Pitch clamping
	turret.aim_delta(0.0, deg_to_rad(90.0))
	var p_hi := rad_to_deg(turret.aim_pitch)
	turret.aim_delta(0.0, deg_to_rad(-120.0))
	var p_lo := rad_to_deg(turret.aim_pitch)
	turret.set_aim(0.0, deg_to_rad(4.0))
	check(is_equal_approx(p_hi, 32.0) and is_equal_approx(p_lo, -18.0),
		"PC aim_delta strictly clamps pitch to [%.1f deg, +%.1f deg]" % [p_lo, p_hi])

	# HUD readout
	var dummy_tgt := Node3D.new()
	dummy_tgt.position = turret.global_position + Vector3(0.0, 0.0, 22.0)
	world.add_child(dummy_tgt)
	var hud := turret.get_aim_hud({"node": dummy_tgt, "stats": KCombatStats.new("human")})
	check(bool(hud["ready"]) and is_equal_approx(float(hud["reload_frac"]), 1.0)
		and int(hud["hit_chance_pct"]) > 50 and is_equal_approx(float(hud["ranged"]), 68.0)
		and is_equal_approx(float(hud["perception"]), 74.0),
		"get_aim_hud reports live ready/reload/ranged/perception & hit_chance_pct=%d%%" % int(hud["hit_chance_pct"]))

	# Fire -> recoil + hidden internal Pivot_Harpoon + 45 m/s flying harpoon + reload lock + winch show at 0.92s
	var fres := turret.fire({}, 10.0)
	var ph: Node3D = turret.rig.get("pivot_harpoon", null) as Node3D
	var vel_mag := (fres["velocity"] as Vector3).length()
	var second_try := turret.fire({}, 10.1)
	check(bool(fres["ok"]) and is_equal_approx(vel_mag, 45.0)
		and turret.active_projectiles.size() == 1
		and not turret.is_ready()
		and not bool(second_try["ok"]) and String(second_try["reason"]) == "reloading"
		and (ph == null or not ph.visible),
		"PC fire spawns 45.0 m/s harpoon, locks reload, and hides internal Pivot_Harpoon during flight")

	# Step to t=0.50 s (still hidden), then t=1.00 s (winch reload visible!), then t=1.70 s (reloaded!)
	for _i in range(10):
		turret.step(0.05)
	var hidden_at_050 := (ph == null or not ph.visible)
	for _i in range(10):
		turret.step(0.05)
	var shown_at_100 := (ph == null or ph.visible)
	for _i in range(15):
		turret.step(0.05)
	check(hidden_at_050 and shown_at_100 and turret.is_ready() and is_equal_approx(turret.reload_fraction(), 1.0),
		"Pivot_Harpoon hidden during flight (0.50s), reappears at winch reload (1.00s >= 0.92s), ready after 1.65s")

	var prev := turret.dismount_turret()
	check(prev == pc and not turret.is_manned() and turret.interact_prompt(pc) == "Man Pneumatic Gate-Gun",
		"PC cleanly dismounted turret and restored unmanned prompt")

	KLodgedProjectiles.clear_all()
	world.free()


# 4. NPC Gunner AI: Perception Detection Range, Friendly-Fire Exclusion, Lead Slew, Fire & XP
func _test_4_npc_gunner_ai_and_xp() -> void:
	print("\n[Suite 4] NPC Turret Gunner AI: Perception Detection, Moving Lead, Friendly Exclusion & XP")
	KLodgedProjectiles.clear_all()
	var world := Node3D.new()
	world.name = "NPC_TestWorld"
	root.add_child(world)

	var turret := KMeshyProps.spawn_interactive_gategun_turret(world, Vector3.ZERO, 0.0, {
		"turret_id": "npc_gate_gun",
	})

	# Far target at 38 m: low-perception NPC (10 -> 29.4 m) misses detection, high-perception NPC (90 -> 48.6 m) acquires!
	var far_foe := _make_mpfb_skeleton_enemy(world, Vector3(0.0, 0.0, 38.0), "Far_Raider")
	var low_npc := Node3D.new(); world.add_child(low_npc)
	var low_st := KCombatStats.new("human"); low_st.perception = 10.0; low_st.ranged = 40.0
	turret.man_turret(low_npc, low_st, null, "party", false)
	var ai_low := turret.step_npc_gunner(0.05, [far_foe], 1.0)
	turret.dismount_turret()

	var hi_npc := Node3D.new(); world.add_child(hi_npc)
	var hi_st := KCombatStats.new("human"); hi_st.perception = 90.0; hi_st.ranged = 82.0; hi_st.dexterity = 70.0
	turret.man_turret(hi_npc, hi_st, null, "party", false)
	var ai_hi := turret.step_npc_gunner(0.05, [far_foe], 1.0)
	check(not bool(ai_low["has_target"]) and bool(ai_hi["has_target"]),
		"Perception gates NPC detection range (perc=10 %.1f m misses 38 m foe; perc=90 %.1f m acquires)" % [
			float(ai_low["detect_range_m"]), float(ai_hi["detect_range_m"]),
		])

	# Friendly ally at 10 m ahead + moving hostile raider crossing from right to left at 18 m
	var ally_node := Node3D.new(); ally_node.position = Vector3(0.0, 0.0, 10.0); world.add_child(ally_node)
	var ally := {"node": ally_node, "stats": KCombatStats.new("human"), "side": "party", "radius": 0.42, "height": 1.78}

	var foe := _make_mpfb_skeleton_enemy(world, Vector3(8.0, 0.0, 18.0), "Moving_Raider")
	foe["vel"] = Vector3(-3.0, 0.0, 0.0)
	foe["force_hit"] = true

	var ranged_before := hi_st.ranged
	var perc_before := hi_st.perception
	var fired_at_foe := false
	var landed_hit := false
	var clk := 5.0
	for _step in range(80):
		var dt := 0.05
		clk += dt
		(foe["node"] as Node3D).position += (foe["vel"] as Vector3) * dt
		var ai_r := turret.step_npc_gunner(dt, [ally, foe], clk)
		if bool(ai_r.get("fired", false)):
			fired_at_foe = (ai_r.get("target") == foe["node"])
		var evs := turret.step(dt, [ally, foe])
		for ev in evs:
			if String(ev.get("kind", "")) == "target_hit" and ev.get("target_node") == foe["node"]:
				landed_hit = true
		if landed_hit:
			break

	var ally_hp := (ally["stats"] as KCombatStats).get_limb_hp("chest")
	check(fired_at_foe and landed_hit and is_equal_approx(ally_hp, 100.0),
		"NPC gunner ignored friendly ally (hp=%.0f), led moving enemy, slewed & landed hit" % ally_hp)
	check(hi_st.ranged > ranged_before and hi_st.perception > perc_before,
		"Landed turret hit granted operator BOTH ranged (%.4f -> %.4f) and perception (%.4f -> %.4f) XP" % [
			ranged_before, hi_st.ranged, perc_before, hi_st.perception,
		])

	KLodgedProjectiles.clear_all()
	world.free()


# 5. Heavy-Armor 0.80 AP Damage + Stagger + Persistent Impale on Skeleton3D & Non-Skeletal Node3D (5 m move!)
func _test_5_heavy_armor_ap_stagger_and_persistent_impale() -> void:
	print("\n[Suite 5] Heavy-Armor 0.80 AP Pierce, Stagger & Persistent Impale (Skeleton3D + Node3D, 5 m Move)")
	KLodgedProjectiles.clear_all()
	var world := Node3D.new()
	world.name = "Impale_TestWorld"
	root.add_child(world)

	# Heavy Cataphract plate AP comparison (0.80 armor_pen vs 0.0 non-AP)
	var plate_rec := {
		"people": "izani",
		"tier": "tal_cataphract",
		"toughness": 40.0,
		"armor_cut": 0.74,
		"armor_pierce": 0.64,
		"armor_blunt": 0.46,
	}
	var st_no_ap := KCombatStats.new("human"); st_no_ap.configure_from_kchar(plate_rec)
	var dmg_no_ap := float(st_no_ap.apply_limb_damage("chest", 34.0, "pierce", true, 0.0)["damage"])

	var turret := KMeshyProps.spawn_interactive_gategun_turret(world, Vector3.ZERO, 0.0, {"turret_id": "ap_test_gun"})
	var gunner := Node3D.new(); world.add_child(gunner)
	var g_stats := KCombatStats.new("human"); g_stats.ranged = 85.0; g_stats.perception = 85.0
	turret.man_turret(gunner, g_stats, null, "party", true)

	# A. Skeletal enemy in heavy Cataphract plate
	var skel_foe := _make_mpfb_skeleton_enemy(world, Vector3(0.0, 0.0, 16.0), "Plated_Cataphract")
	var skel_st: KCombatStats = skel_foe["stats"] as KCombatStats
	skel_st.configure_from_kchar(plate_rec)
	var skel_br: KCombatBrain = skel_foe["brain"] as KCombatBrain
	var poise_before := skel_st.poise
	skel_foe["force_hit"] = true

	var hit_signals := []
	turret.harpoon_hit.connect(func(_t, tn, rep, h): hit_signals.append({"node": tn, "report": rep, "harpoon": h}))

	turret.aim_at_world((skel_foe["node"] as Node3D).global_position + Vector3(0.0, 1.25, 0.0))
	turret.fire(skel_foe, 20.0)
	for _i in range(40):
		turret.step(0.025, [skel_foe])
		if not hit_signals.is_empty():
			break

	check(hit_signals.size() == 1, "Skeletal heavy-plate enemy struck and emitted harpoon_hit")
	var rep: Dictionary = hit_signals[0]["report"]
	var lodged_skel: Node3D = hit_signals[0]["harpoon"] as Node3D
	var dmg_ap := float(rep["damage"])
	check(dmg_ap > dmg_no_ap * 2.1 and is_equal_approx(float(rep["armor_pen"]), 0.80)
		and is_equal_approx(float(rep["base_dmg"]), 34.0)
		and is_equal_approx(float(rep["poise_dmg"]), 46.0),
		"0.80 AP harpoon punches through 0.64 plate: %.2f dmg vs %.2f non-AP (>2.1x)" % [dmg_ap, dmg_no_ap])
	check(skel_st.poise <= maxf(0.0, poise_before - 45.9) and skel_br.state == KCombatBrain.State.STAGGER,
		"Harpoon deals 46.0 poise damage (%.1f -> %.1f) and forces KCombatBrain.State.STAGGER" % [poise_before, skel_st.poise])

	var att := lodged_skel.get_parent() as BoneAttachment3D
	var stuck_list: Array = (skel_foe["node"] as Node3D).get_meta("stuck_harpoons", [])
	check(att != null and att.bone_name in ["Spine2", "Spine1", "Spine", "Head", "LeftArm", "RightArm"]
		and stuck_list.size() == 1 and stuck_list[0] == lodged_skel,
		"Lodged harpoon bound via BoneAttachment3D onto real MPFB2 bone '%s' & recorded in stuck_harpoons" % [
			att.bone_name if att != null else "NONE",
		])

	# Move skeletal enemy 5.0 m -> lodged harpoon MUST ride along identically!
	var h_pos_0 := lodged_skel.global_position
	var delta_move := Vector3(4.0, 0.0, 3.0)  # distance = 5.0 m!
	(skel_foe["node"] as Node3D).position += delta_move
	var h_pos_1 := lodged_skel.global_position
	check((h_pos_1 - h_pos_0).distance_to(delta_move) < 0.005,
		"Skeleton3D BoneAttachment3D impaled harpoon survives 5.0 m movement (err=%.5f m)" % (h_pos_1 - h_pos_0).distance_to(delta_move))

	# Reload turret, then test B: non-skeletal Node3D enemy surviving 5.0 m movement
	for _i in range(40):
		turret.step(0.05)
	var plain_node := Node3D.new()
	plain_node.name = "Plain_Bandit"
	plain_node.position = Vector3(-4.0, 0.0, 15.0)
	world.add_child(plain_node)
	var plain_foe := {"node": plain_node, "stats": KCombatStats.new("human"), "side": "foe", "radius": 0.42, "height": 1.78, "force_hit": true}
	turret.aim_at_world(plain_node.global_position + Vector3(0.0, 1.20, 0.0))
	turret.fire(plain_foe, 30.0)
	for _i in range(40):
		turret.step(0.025, [plain_foe])
		if hit_signals.size() >= 2:
			break

	var lodged_plain: Node3D = hit_signals[1]["harpoon"] as Node3D if hit_signals.size() >= 2 else null
	check(lodged_plain != null and lodged_plain.get_parent() == plain_node and KPneumaticGateGunTurret.get_stuck_harpoons(plain_node).size() == 1,
		"Non-skeletal Node3D enemy impaled directly via local transform & tracked in stuck_harpoons")
	var p_h0 := lodged_plain.global_position
	var delta_plain := Vector3(-3.0, 0.0, 4.0)  # distance = 5.0 m!
	plain_node.position += delta_plain
	var p_h1 := lodged_plain.global_position
	check((p_h1 - p_h0).distance_to(delta_plain) < 0.005,
		"Non-skeletal Node3D impaled harpoon survives 5.0 m movement (err=%.5f m)" % (p_h1 - p_h0).distance_to(delta_plain))

	# Verify MAX_STUCK_PER_TARGET = 8 cap
	var giant := Node3D.new(); giant.name = "Durable_Giant"; giant.position = Vector3(0.0, 0.0, 14.0); world.add_child(giant)
	var giant_st := KCombatStats.new("giant", 500.0)
	for si in range(10):
		var hn := KPneumaticGateGunTurret._build_harpoon_visual("CapH_%d" % si, 1)
		KLodgedProjectiles.attach_to_target(hn, "harpoon", giant, giant_st, "chest", giant.global_position + Vector3(0.0, 1.3, 0.0), Vector3.BACK, 0.24, float(si))
	check(KPneumaticGateGunTurret.get_stuck_harpoons(giant).size() == KLodgedProjectiles.MAX_PER_TARGET,
		"Per-target lodged cap strictly enforced at MAX_PER_TARGET=%d" % KLodgedProjectiles.MAX_PER_TARGET)

	KLodgedProjectiles.clear_all()
	world.free()


# 6. Ground & Masonry Wall (KTownSolids) Miss Lodging
func _test_6_ground_and_wall_miss_lodging() -> void:
	print("\n[Suite 6] Ground & Wall (KTownSolids) Miss Lodging")
	KLodgedProjectiles.clear_all()
	var world := Node3D.new()
	world.name = "Miss_TestWorld"
	root.add_child(world)

	var turret := KMeshyProps.spawn_interactive_gategun_turret(world, Vector3(0.0, 2.0, 0.0), 0.0, {
		"turret_id": "wall_test_gun",
		"default_ground_y": 0.0,
	})
	var op := Node3D.new(); world.add_child(op)
	var op_st := KCombatStats.new("human"); op_st.ranged = 20.0; op_st.perception = 20.0
	turret.man_turret(op, op_st, null, "party", true)

	var world_hits := []
	turret.harpoon_lodged_world.connect(func(_t, pos, nrm, h): world_hits.append({"pos": pos, "normal": nrm, "harpoon": h}))

	# A. Forced miss past enemy -> 0 enemy damage, lodges cleanly into ground!
	var foe_n := Node3D.new(); foe_n.position = Vector3(0.0, 0.0, 18.0); world.add_child(foe_n)
	var foe_st := KCombatStats.new("human")
	var foe := {"node": foe_n, "stats": foe_st, "side": "foe", "radius": 0.40, "height": 1.78, "force_miss": true}
	turret.aim_at_world(foe_n.global_position + Vector3(0.0, 1.1, 0.0))
	turret.fire(foe, 40.0)
	for _i in range(60):
		turret.step(0.03, [foe])
		if not world_hits.is_empty():
			break
	check(world_hits.size() == 1 and is_equal_approx(foe_st.get_limb_hp("chest"), 100.0)
		and absf((world_hits[0]["pos"] as Vector3).y) < 0.05
		and turret.world_lodged_harpoons.size() == 1,
		"Missed harpoon streaks past enemy (0 dmg) and embeds cleanly into ground (y=%.3f)" % (world_hits[0]["pos"] as Vector3).y)

	# Wait for reload, then B. Masonry wall (KTownSolids) between turret and enemy blocks & catches harpoon!
	for _i in range(40):
		turret.step(0.05)
	var solids := KTownSolids.new()
	solids.add_box("gate_wall", "wall", Vector2(0.0, 10.0), 8.0, 1.0, 0.0, 0.0, 4.0)
	var foe_behind := {"node": foe_n, "stats": foe_st, "side": "foe", "radius": 0.40, "height": 1.78, "force_hit": true}
	turret.aim_at_world(foe_n.global_position + Vector3(0.0, 1.2, 0.0))
	turret.fire(foe_behind, 50.0, solids)
	var wall_ev := {}
	for _i in range(40):
		var evs := turret.step(0.02, [foe_behind], solids)
		for ev in evs:
			if String(ev.get("kind", "")) == "world_lodged":
				wall_ev = ev
		if not wall_ev.is_empty():
			break
	check(String(wall_ev.get("surface", "")) == "wall"
		and is_equal_approx(foe_st.get_limb_hp("chest"), 100.0)
		and (wall_ev["impact_pos"] as Vector3).z < 11.0
		and (wall_ev["impact_pos"] as Vector3).z > 8.5,
		"KTownSolids masonry wall stops harpoon before enemy (0 dmg) & lodges at z=%.2f m" % (wall_ev["impact_pos"] as Vector3).z)

	KLodgedProjectiles.clear_all()
	world.free()


# 7. Shared KLodgedProjectiles Lifecycle: Harpoons + Arrows + Javelins, Healing Removal & 1/2-Day Auto-Expiry
func _test_7_shared_lodged_lifecycle_heal_and_half_day() -> void:
	print("\n[Suite 7] Shared KLodgedProjectiles: Harpoons/Arrows/Javelins, Healing Removal & 1/2-Day Expiry")
	KLodgedProjectiles.clear_all()
	var world := Node3D.new()
	world.name = "Lifecycle_TestWorld"
	root.add_child(world)

	# A. Multi-kind lodging (harpoon + arrow + javelin) surviving 5.0 m movement
	var tgt_a := _make_mpfb_skeleton_enemy(world, Vector3(0.0, 0.0, 10.0), "Target_Multi_HealExplicit")
	var node_a: Node3D = tgt_a["node"] as Node3D
	var st_a: KCombatStats = tgt_a["stats"] as KCombatStats
	st_a.apply_limb_damage("chest", 24.0, "pierce", false, 0.0)
	st_a.apply_limb_damage("left_arm", 14.0, "pierce", false, 0.0)
	st_a.apply_limb_damage("stomach", 20.0, "pierce", false, 0.0)

	var h_a := KPneumaticGateGunTurret._build_harpoon_visual("TestHarpoon_A", 1)
	var arr_a := _make_dummy_proj("TestArrow_A", 0.76)
	var jav_a := _make_dummy_proj("TestJavelin_A", 1.60)
	KLodgedProjectiles.attach_to_target(h_a, "harpoon", node_a, st_a, "chest", node_a.global_position + Vector3(0.0, 1.32, -0.18), Vector3(0.0, 0.0, 1.0), 0.24, 100.0, 6.0)
	KLodgedProjectiles.attach_to_target(arr_a, "arrow", node_a, st_a, "left_arm", node_a.global_position + Vector3(0.22, 1.24, -0.12), Vector3(0.0, 0.0, 1.0), 0.14, 100.0, 6.0)
	KLodgedProjectiles.attach_to_target(jav_a, "javelin", node_a, st_a, "stomach", node_a.global_position + Vector3(0.0, 1.05, -0.18), Vector3(0.0, 0.0, 1.0), 0.22, 100.0, 6.0)

	var pa0: Array[Vector3] = [h_a.global_position, arr_a.global_position, jav_a.global_position]
	var move5 := Vector3(3.0, 0.0, 4.0)  # 5.0 m
	node_a.position += move5
	var moved_ok: bool = ((h_a.global_position - pa0[0]).distance_to(move5) < 0.005
		and (arr_a.global_position - pa0[1]).distance_to(move5) < 0.005
		and (jav_a.global_position - pa0[2]).distance_to(move5) < 0.005)
	check(moved_ok and KLodgedProjectiles.target_count(node_a) == 3
		and (node_a.get_meta("stuck_projectiles", []) as Array).size() == 3
		and (node_a.get_meta("stuck_harpoons", []) as Array).size() == 1,
		"Harpoon, arrow & javelin all lodge on skeleton bones and follow 5.0 m target displacement")

	# B. Explicit healing removal (`on_healed`, as invoked by KPartyCombat._do_tend)
	var rem_a := KLodgedProjectiles.on_healed(node_a, st_a)
	check(rem_a == 3 and not is_instance_valid(h_a) and not is_instance_valid(arr_a) and not is_instance_valid(jav_a)
		and KLodgedProjectiles.target_count(node_a) == 0
		and (node_a.get_meta("stuck_projectiles", []) as Array).is_empty()
		and (node_a.get_meta("stuck_harpoons", []) as Array).is_empty(),
		"Explicit KLodgedProjectiles.on_healed immediately removes & frees harpoon, arrow & javelin (0 leaked)")

	# C. Automatic healing detection via KCombatWounds.treat() during KLodgedProjectiles.tick()
	var tgt_b := _make_mpfb_skeleton_enemy(world, Vector3(4.0, 0.0, 10.0), "Target_AutoWoundTreat")
	var node_b: Node3D = tgt_b["node"] as Node3D
	var st_b: KCombatStats = tgt_b["stats"] as KCombatStats
	st_b.apply_limb_damage("chest", 28.0, "pierce", false, 0.0)  # records open puncture wound
	var h_b := KPneumaticGateGunTurret._build_harpoon_visual("TestHarpoon_B", 1)
	var arr_b := _make_dummy_proj("TestArrow_B", 0.76)
	var jav_b := _make_dummy_proj("TestJavelin_B", 1.60)
	KLodgedProjectiles.attach_to_target(h_b, "harpoon", node_b, st_b, "chest", node_b.global_position + Vector3(0.0, 1.32, 0.0), Vector3.BACK, 0.24, 100.0, 6.0)
	KLodgedProjectiles.attach_to_target(arr_b, "arrow", node_b, st_b, "chest", node_b.global_position + Vector3(0.05, 1.30, 0.0), Vector3.BACK, 0.14, 100.0, 6.0)
	KLodgedProjectiles.attach_to_target(jav_b, "javelin", node_b, st_b, "chest", node_b.global_position + Vector3(-0.05, 1.28, 0.0), Vector3.BACK, 0.22, 100.0, 6.0)

	KCombatWounds.treat(st_b, 2, 0.35)
	var auto_rem_b := KLodgedProjectiles.tick(101.0, 6.05)
	check(auto_rem_b == 3 and not is_instance_valid(h_b) and not is_instance_valid(arr_b) and not is_instance_valid(jav_b)
		and KLodgedProjectiles.target_count(node_b) == 0,
		"Automatic KCombatWounds.treat detection in tick() extracts & frees harpoon, arrow & javelin")

	# D. Automatic healing detection via limb HP increase (e.g. rest/repair on robotic target with 0 wounds)
	var tgt_c := Node3D.new(); tgt_c.name = "Target_AutoHpHeal"; world.add_child(tgt_c)
	var st_c := KCombatStats.new("aidol")
	st_c.apply_limb_damage("chest", 34.0, "pierce", false, 0.80)
	var h_c := KPneumaticGateGunTurret._build_harpoon_visual("TestHarpoon_C", 1)
	var jav_c := _make_dummy_proj("TestJavelin_C", 1.60)
	KLodgedProjectiles.attach_to_target(h_c, "harpoon", tgt_c, st_c, "chest", Vector3(0.0, 1.3, 0.0), Vector3.BACK, 0.24, 100.0, 6.0)
	KLodgedProjectiles.attach_to_target(jav_c, "javelin", tgt_c, st_c, "chest", Vector3(0.0, 1.25, 0.0), Vector3.BACK, 0.22, 100.0, 6.0)
	# Taking MORE damage must NOT remove them!
	st_c.apply_limb_damage("chest", 10.0, "pierce", false, 0.80)
	KLodgedProjectiles.tick(102.0, 6.10)
	var still_after_more_dmg := (KLodgedProjectiles.target_count(tgt_c) == 2 and is_instance_valid(h_c))
	# Now heal/repair limb HP +12 -> automatically removes both!
	st_c.limbs["chest"]["hp"] = float(st_c.limbs["chest"]["hp"]) + 12.0
	var auto_rem_c := KLodgedProjectiles.tick(103.0, 6.15)
	check(still_after_more_dmg and auto_rem_c == 2 and not is_instance_valid(h_c) and not is_instance_valid(jav_c),
		"Additional damage keeps projectiles stuck; limb HP recovery in tick() automatically extracts & frees them")

	# E. 1/2 In-Game Day Auto-Expiry (BOTH target-lodged & world-lodged across harpoon, arrow, javelin!)
	var tgt_exp := _make_mpfb_skeleton_enemy(world, Vector3(-4.0, 0.0, 10.0), "Target_HalfDayExpiry")
	var node_e: Node3D = tgt_exp["node"] as Node3D
	var st_e: KCombatStats = tgt_exp["stats"] as KCombatStats
	var spawn_t := 100.0
	var spawn_gh := 6.0
	var half_day_s := KLodgedProjectiles.half_day_real_seconds()  # 2160.0 s

	var th := KPneumaticGateGunTurret._build_harpoon_visual("ExpTargetHarpoon", 1)
	var ta := _make_dummy_proj("ExpTargetArrow", 0.76)
	var tj := _make_dummy_proj("ExpTargetJavelin", 1.60)
	var wh := KPneumaticGateGunTurret._build_harpoon_visual("ExpWorldHarpoon", 1)
	var wa := _make_dummy_proj("ExpWorldArrow", 0.76)
	var wj := _make_dummy_proj("ExpWorldJavelin", 1.60)

	KLodgedProjectiles.attach_to_target(th, "harpoon", node_e, st_e, "chest", node_e.global_position + Vector3(0.0, 1.3, 0.0), Vector3.BACK, 0.24, spawn_t, spawn_gh)
	KLodgedProjectiles.attach_to_target(ta, "arrow", node_e, st_e, "left_arm", node_e.global_position + Vector3(0.2, 1.2, 0.0), Vector3.BACK, 0.14, spawn_t, spawn_gh)
	KLodgedProjectiles.attach_to_target(tj, "javelin", node_e, st_e, "stomach", node_e.global_position + Vector3(0.0, 1.0, 0.0), Vector3.BACK, 0.22, spawn_t, spawn_gh)
	KLodgedProjectiles.attach_to_world(wh, "harpoon", world, Vector3(1.0, 0.0, 8.0), Vector3(0.0, -0.5, 0.86), 0.18, spawn_t, spawn_gh)
	KLodgedProjectiles.attach_to_world(wa, "arrow", world, Vector3(2.0, 0.0, 8.0), Vector3(0.0, -0.5, 0.86), 0.14, spawn_t, spawn_gh)
	KLodgedProjectiles.attach_to_world(wj, "javelin", world, Vector3(3.0, 0.0, 8.0), Vector3(0.0, -0.5, 0.86), 0.20, spawn_t, spawn_gh)

	# Just BEFORE 1/2 in-game day (11.9 h / 2150 s elapsed): ALL 6 MUST remain present!
	var rem_early := KLodgedProjectiles.tick(spawn_t + half_day_s - 10.0, spawn_gh + 11.9)
	check(rem_early == 0 and KLodgedProjectiles.target_count(node_e) == 3 and KLodgedProjectiles.world_count() == 3
		and is_instance_valid(th) and is_instance_valid(ta) and is_instance_valid(tj)
		and is_instance_valid(wh) and is_instance_valid(wa) and is_instance_valid(wj),
		"At 11.9 h (%.0f s < %.0f s), all 6 lodged harpoons/arrows/javelins (target + world) remain intact" % [
			half_day_s - 10.0, half_day_s,
		])

	# AT >= 1/2 in-game day (12.0 h / 2160.0 s elapsed): ALL 6 MUST automatically despawn & free!
	var rem_exp := KLodgedProjectiles.tick(spawn_t + half_day_s, spawn_gh + 12.0)
	check(rem_exp == 6 and KLodgedProjectiles.total_count() == 0
		and not is_instance_valid(th) and not is_instance_valid(ta) and not is_instance_valid(tj)
		and not is_instance_valid(wh) and not is_instance_valid(wa) and not is_instance_valid(wj)
		and (node_e.get_meta("stuck_projectiles", []) as Array).is_empty(),
		"At 12.0 h (%.0f s = 1/2 Krator day), all 6 target & world harpoons/arrows/javelins auto-despawn & free (0 leaked)" % half_day_s)

	# F. Game-hours fast-forward (e.g. player sleeps/rests 12 h with small real-clock delta)
	var gh_h := KPneumaticGateGunTurret._build_harpoon_visual("ExpGameHoursHarpoon", 1)
	var gh_w := _make_dummy_proj("ExpGameHoursArrow", 0.76)
	KLodgedProjectiles.attach_to_target(gh_h, "harpoon", node_e, st_e, "chest", node_e.global_position + Vector3(0.0, 1.3, 0.0), Vector3.BACK, 0.24, 500.0, 2.0)
	KLodgedProjectiles.attach_to_world(gh_w, "arrow", world, Vector3(0.0, 0.0, 5.0), Vector3(0.0, -0.5, 0.86), 0.14, 500.0, 2.0)
	var rem_gh := KLodgedProjectiles.tick(505.0, 14.0)  # only +5 real s, but +12.0 game hours!
	check(rem_gh == 2 and KLodgedProjectiles.total_count() == 0 and not is_instance_valid(gh_h) and not is_instance_valid(gh_w),
		"Game-hour fast-forward (+12.0 game hours with +5 real s) also auto-despawns target & world projectiles")

	KLodgedProjectiles.clear_all()
	world.free()
