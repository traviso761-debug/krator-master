# Cultural Combat AI Profiles (`KCombatCulturalAI`)
# Extends `KCombatAI` with `4` culturally distinct Ring Sea, Port Mira, and Zeijani
# Dhelv tactical combat doctrines:
#   1. `zeijani_tube_ambusher`   — Zero-iron poison-dart / obsidian skirmisher, skylight blind & retreat
#   2. `islander_karakoa_raider` — Aggressive `tebutebu` / war-paddle close-in shock & `kapkap` parry
#   3. `hookfleet_truce_enforcer`— Disciplined boarding-pike / shield-wall & salvage-torch armor-strip
#   4. `ring_sea_corsair_boarder`— `lantaka` / flintlock opening volley -> grapnel-pull & cutlass rush
class_name KCombatCulturalAI
extends KCombatAI

const KWeaponsDataScript := preload("res://krator/combat/weapons_data.gd")

const CULTURAL_PROFILES: Dictionary = {
	"zeijani_tube_ambusher": {
		"culture": "zeijani",
		"style": "spear",
		"stance": "evasive_skirmish",
		"zero_iron": true,
		"primary_weapons": ["msh_zeijani_obsidian_kopesh", "msh_zeijani_tube_boar_spear"],
		"ranged_weapons": ["msh_zeijani_kipuka_poison_bow", "zeijani_obsidian_atlatl"],
		"offhand_items": ["zj_bronze_skylight_mirror", "msh_zeijani_labyrinth_shield"],
		"prefer_zones": ["head", "chest", "right_arm", "left_leg"],
		"skylight_blind_cd_s": 6.5,
		"skylight_blind_range_m": 9.5,
		"skylight_sight_mult": 0.28,
		"retreat_trigger_m": 2.4,
		"skirmish_standoff_m": 6.8,
		"pause_mult": 0.85,
		"signature_clips": [
			"zeijani_skylight_mirror_signal",
			"zeijani_obsidian_atlatl_cast",
		],
	},
	"islander_karakoa_raider": {
		"culture": "islanders",
		"style": "sword_2h",
		"stance": "aggressive_shock",
		"zero_iron": false,
		"primary_weapons": ["msh_isl_tebutebu_sword", "msh_isl_valapo_war_paddle", "msh_isl_shark_knuckle_trident"],
		"ranged_weapons": ["msh_isl_stingray_longbow"],
		"offhand_items": ["msh_isl_kapkap_shield"],
		"prefer_zones": ["left_arm", "right_arm", "left_leg", "chest"],
		"kapkap_parry_bonus_s": 0.075,
		"kapkap_counter_cd_s": 3.2,
		"shock_rush_m": 9.0,
		"pause_mult": 0.68,
		"signature_clips": [
			"islander_tebutebu_shark_sweep",
			"islander_karakoa_war_paddle_stroke",
			"islander_conch_pu_blast",
		],
	},
	"hookfleet_truce_enforcer": {
		"culture": "hookfleet",
		"style": "spear",
		"stance": "disciplined_wall",
		"zero_iron": false,
		"primary_weapons": ["msh_hykkousoi_dory", "hf_salvage_cutting_torch", "msh_bandit_hullcutter_boarding_axe", "msh_mariner_boarding_cutlass"],
		"ranged_weapons": ["msh_bandit_salvage_arbalest"],
		"offhand_items": ["msh_hykkousoi_thureos_shield", "msh_hykkousoi_aspis_shield", "hf_port_mira_truce_charter_seal"],
		"prefer_zones": ["chest", "stomach", "right_arm"],
		"formation_elbow_m": 0.80,
		"torch_strip_cd_s": 4.2,
		"torch_armor_strip": 0.35,
		"pause_mult": 0.92,
		"signature_clips": [
			"hookfleet_salvage_torch_cut",
			"hookfleet_truce_seal_decree",
		],
	},
	"ring_sea_corsair_boarder": {
		"culture": "ring_sea_pirates",
		"style": "sword_1h",
		"boarding_doctrine": true,
		"stance": "volley_then_rush",
		"zero_iron": false,
		"primary_weapons": ["msh_mariner_boarding_cutlass", "msh_mariner_grapnel_boarding_pike", "msh_bandit_hullcutter_boarding_axe"],
		"ranged_weapons": ["msh_mariner_dragon_lantaka", "msh_mariner_flintlock_sea_pistol"],
		"offhand_items": ["msh_mariner_flintlock_sea_pistol"],
		"prefer_zones": ["chest", "head", "right_leg"],
		"opening_volley_range_m": 18.0,
		"volley_cd_s": 5.5,
		"grapnel_pull_range_m": 4.2,
		"grapnel_pull_m": 2.2,
		"grapnel_cd_s": 6.0,
		"pause_mult": 0.74,
		"signature_clips": [
			"pirate_lantaka_swivel_brace_fire",
			"pirate_grapnel_pike_board_pull",
		],
	},
	"seer_extraplanar_warder": {
		"culture": "seers",
		"style": "spear",
		"stance": "defensive_ward_skirmish",
		"zero_iron": true,
		"priority_tags": ["extraplanar"],
		"extraplanar_priority_bonus": 12.0,
		"primary_weapons": ["seer_extraplanar_phase_ward_rod", "seer_floating_lodestone_staff"],
		"ranged_weapons": ["seer_future_flux_hand_receiver"],
		"offhand_items": ["seer_bismuth_diamagnetic_plumb", "seer_silk_flux_declination_scroll"],
		"prefer_zones": ["chest", "head", "right_arm"],
		"ward_plant_cd_s": 5.5,
		"ward_plant_range_m": 4.8,
		"ward_poise_dmg": 32.0,
		"skirmish_standoff_m": 5.4,
		"pause_mult": 0.88,
		"signature_clips": [
			"seer_extraplanar_ward_plant",
			"seer_flux_staff_divine",
			"seer_bismuth_plumb_steady",
		],
	},
}

var profile_id := ""
var profile: Dictionary = {}
var equipped_main := ""
var equipped_off := ""
var equipped_ranged := ""

var _special_cd := 0.0
var _secondary_cd := 0.0
var _retreat_timer := 0.0
var _opened_with_volley := false
var _stripped_targets: Dictionary = {}   # instance_id -> remaining strip seconds


static func has_profile(pid: String) -> bool:
	return CULTURAL_PROFILES.has(pid)


static func get_profile_spec(pid: String) -> Dictionary:
	return (CULTURAL_PROFILES.get(pid, {}) as Dictionary).duplicate(true)


static func create_for_profile(
	pid: String,
	p_brain: KCombatBrain,
	p_body: Node3D,
	p_side: String,
	p_label: String = ""
) -> KCombatCulturalAI:
	var ai := KCombatCulturalAI.new()
	ai.setup_cultural(pid, p_brain, p_body, p_side, p_label)
	return ai


func setup_cultural(
	pid: String,
	p_brain: KCombatBrain,
	p_body: Node3D,
	p_side: String,
	p_label: String = ""
) -> KCombatCulturalAI:
	profile_id = pid if CULTURAL_PROFILES.has(pid) else "islander_karakoa_raider"
	profile = (CULTURAL_PROFILES[profile_id] as Dictionary).duplicate(true)
	var base_style := String(profile.get("style", "martial_arts"))
	setup(p_brain, p_body, p_side, base_style, p_label if p_label != "" else profile_id)

	var p_weaps: Array = profile.get("primary_weapons", []) as Array
	var r_weaps: Array = profile.get("ranged_weapons", []) as Array
	var o_items: Array = profile.get("offhand_items", []) as Array
	if not p_weaps.is_empty():
		equipped_main = String(p_weaps[_rng.randi() % p_weaps.size()])
	if not r_weaps.is_empty():
		equipped_ranged = String(r_weaps[0])
	if not o_items.is_empty():
		equipped_off = String(o_items[0])

	var zones: Array = profile.get("prefer_zones", []) as Array
	if not zones.is_empty():
		prefer_zone = String(zones[_rng.randi() % zones.size()])

	_apply_initial_stance()
	return self


func _apply_initial_stance() -> void:
	if brain == null:
		return
	match profile_id:
		"islander_karakoa_raider":
			brain.stance = KCombatBrain.Stance.AGGRESSIVE
		"hookfleet_truce_enforcer":
			brain.stance = KCombatBrain.Stance.GUARD
		"ring_sea_corsair_boarder":
			brain.stance = KCombatBrain.Stance.BALANCED
		"zeijani_tube_ambusher":
			brain.stance = KCombatBrain.Stance.BALANCED
		"seer_extraplanar_warder":
			brain.stance = KCombatBrain.Stance.GUARD


func step(dt: float, everyone: Array) -> void:
	if out or brain == null or body == null:
		return
	_special_cd = maxf(0.0, _special_cd - dt)
	_secondary_cd = maxf(0.0, _secondary_cd - dt)
	_retreat_timer = maxf(0.0, _retreat_timer - dt)

	# Decay armor-strip timers tracked by `hookfleet_truce_enforcer`
	if not _stripped_targets.is_empty():
		var expired: Array = []
		for tid_v: Variant in _stripped_targets.keys():
			var rem := float(_stripped_targets[tid_v]) - dt
			if rem <= 0.0:
				expired.append(tid_v)
			else:
				_stripped_targets[tid_v] = rem
		for ex_v: Variant in expired:
			_stripped_targets.erase(ex_v)

	# 1. `islander_karakoa_raider`: reactive `kapkap` shell-buckler counter-parry on incoming strikes!
	if profile_id == "islander_karakoa_raider" and brain.director != null and not manual:
		var inc := (brain.director as KCombatDirector).find_incoming_exchange_for(brain)
		if not inc.is_empty() and _special_cd <= 0.0 and brain.state == KCombatBrain.State.IDLE:
			brain.stance = KCombatBrain.Stance.GUARD
			brain.queue_action({"type": "parry"})
			_special_cd = float(profile.get("kapkap_counter_cd_s", 3.2))
			return
		elif inc.is_empty() and brain.state == KCombatBrain.State.IDLE:
			brain.stance = KCombatBrain.Stance.AGGRESSIVE

	# 2. `zeijani_tube_ambusher`: skylight mirror blind + tactical kite-retreat when rushed in lava tubes!
	if profile_id == "zeijani_tube_ambusher" and not manual and brain.state == KCombatBrain.State.IDLE:
		var mark := _pick_target(everyone)
		if mark != null and mark.brain != null:
			var dist := mark.off_from(pos())
			var blind_rng := float(profile.get("skylight_blind_range_m", 9.5))
			var retreat_m := float(profile.get("retreat_trigger_m", 2.4))
			if dist <= blind_rng and _special_cd <= 0.0:
				_trigger_zeijani_skylight_blind(mark)
				_special_cd = float(profile.get("skylight_blind_cd_s", 6.5))
				if dist <= retreat_m * 1.35:
					_retreat_timer = 1.15
			if _retreat_timer > 0.0 and dist < float(profile.get("skirmish_standoff_m", 6.8)):
				var away_dir := (pos() - mark.pos())
				away_dir.y = 0.0
				var away_n := away_dir.normalized() if away_dir.length_squared() > 1e-4 else Vector3(0.0, 0.0, -1.0)
				_go(pos() + away_n * 3.8)
				return

	# 3. `ring_sea_corsair_boarder`: opening `lantaka`/flintlock volley -> grapnel-pike pull -> cutlass rush!
	if profile_id == "ring_sea_corsair_boarder" and not manual and brain.state == KCombatBrain.State.IDLE:
		var mark_c := _pick_target(everyone)
		if mark_c != null and mark_c.brain != null:
			var dist_c := mark_c.off_from(pos())
			var vol_rng := float(profile.get("opening_volley_range_m", 18.0))
			if (not _opened_with_volley or _special_cd <= 0.0) and dist_c >= 3.6 and dist_c <= vol_rng:
				_fire_corsair_opening_volley(mark_c, dt)
				_opened_with_volley = true
				_special_cd = float(profile.get("volley_cd_s", 5.5))
				brain.stance = KCombatBrain.Stance.AGGRESSIVE
				return
			var pull_rng := float(profile.get("grapnel_pull_range_m", 4.2))
			if _secondary_cd <= 0.0 and dist_c >= 1.9 and dist_c <= pull_rng:
				_execute_corsair_grapnel_pull(mark_c, dt)
				_secondary_cd = float(profile.get("grapnel_cd_s", 6.0))
				brain.stance = KCombatBrain.Stance.AGGRESSIVE
				return

	# 4. `hookfleet_truce_enforcer`: shield-wall stance & oxy-arc salvage-torch armor-strip at close quarters!
	if profile_id == "hookfleet_truce_enforcer" and not manual and brain.state == KCombatBrain.State.IDLE:
		var mark_h := _pick_target(everyone)
		if mark_h != null and mark_h.brain != null:
			var dist_h := mark_h.off_from(pos())
			var tid := mark_h.get_instance_id()
			var needs_strip := not _stripped_targets.has(tid)
			if needs_strip and _special_cd <= 0.0 and dist_h <= 2.15:
				_apply_hookfleet_salvage_torch_strip(mark_h)
				_special_cd = float(profile.get("torch_strip_cd_s", 4.2))
				_stripped_targets[tid] = 8.0
				brain.stance = KCombatBrain.Stance.AGGRESSIVE
			elif not needs_strip:
				brain.stance = KCombatBrain.Stance.AGGRESSIVE
			else:
				brain.stance = KCombatBrain.Stance.GUARD

	# 5. `seer_extraplanar_warder`: defensive non-ferrous skirmisher & anti-extraplanar relic-ward planter!
	if profile_id == "seer_extraplanar_warder" and not manual and brain.state == KCombatBrain.State.IDLE:
		var mark_s := _pick_extraplanar_priority_target(everyone)
		if mark_s != null and mark_s.brain != null:
			var dist_s := mark_s.off_from(pos())
			var ward_rng := float(profile.get("ward_plant_range_m", 4.8))
			if _special_cd <= 0.0 and dist_s <= ward_rng:
				_trigger_seer_extraplanar_ward_plant(mark_s, dt)
				_special_cd = float(profile.get("ward_plant_cd_s", 5.5))
				brain.stance = KCombatBrain.Stance.GUARD
				return
			brain.stance = KCombatBrain.Stance.GUARD if dist_s <= 2.6 else KCombatBrain.Stance.BALANCED

	super.step(dt, everyone)


func _choose(at: KCombatAI) -> Dictionary:
	var ms := moves()
	if ms.is_empty():
		return {}
	var chosen := super._choose(at)
	if chosen.is_empty():
		return chosen

	# Bias strike selection & zone targeting according to cultural combat doctrine
	match profile_id:
		"islander_karakoa_raider":
			# Favor sweeping/heavy shark-tooth strikes to sever & bleed unshielded limbs
			for l: Dictionary in ms:
				if bool(l.get("sweep", false)) or bool(l.get("heavy", false)):
					if String(l.get("attack", "")) != last_attack and _rng.randf() < 0.62:
						return l
		"hookfleet_truce_enforcer":
			# Against poise-shaken or torch-stripped targets, press with heavy boarding-axe / shield-bash finishers
			var stripped := _stripped_targets.has(at.get_instance_id())
			if stripped:
				for l_h: Dictionary in ms:
					if float(l_h.get("poise_dmg", 0.0)) >= 22.0 and String(l_h.get("attack", "")) != last_attack:
						return l_h
		"zeijani_tube_ambusher":
			# Prefer fast, low-commitment obsidian slashes/thrusts so ambusher never gets locked in long recovery
			var quickest := chosen
			var best_t := float(chosen.get("hit_t", 0.5))
			for l_z: Dictionary in ms:
				var ht := float(l_z.get("hit_t", 0.5))
				if ht < best_t and String(l_z.get("attack", "")) != last_attack:
					best_t = ht
					quickest = l_z
			return quickest
		"ring_sea_corsair_boarder":
			# Alternate fast cutlass slashes with poise-breaking boarding kicks/bashes
			if attacks % 3 == 2:
				for l_c: Dictionary in ms:
					if float(l_c.get("poise_dmg", 0.0)) >= 20.0:
						return l_c
	return chosen


func _pause() -> float:
	var base_p := super._pause()
	return base_p * float(profile.get("pause_mult", 1.0))


func _trigger_zeijani_skylight_blind(mark: KCombatAI) -> void:
	if mark.brain != null and mark.brain.stats != null:
		var mult := float(profile.get("skylight_sight_mult", 0.28))
		mark.brain.stats.status.sight_m = minf(mark.brain.stats.status.sight_m, AGGRO_M * mult)
		mark.brain.stats.poise = maxf(0.0, mark.brain.stats.poise - 14.0)
	if brain != null and brain.figure != null and brain.figure.player != null:
		if brain.figure.player.has_animation(&"zeijani_skylight_mirror_signal"):
			brain.figure.player.play(&"zeijani_skylight_mirror_signal")


func _fire_corsair_opening_volley(mark: KCombatAI, dt: float) -> void:
	_face(mark.pos(), maxf(dt, 0.05), 1000.0)
	var wid := equipped_ranged if equipped_ranged != "" else "msh_mariner_flintlock_sea_pistol"
	var wspec := KWeaponsDataScript.get_weapon(wid)
	var dmg := float(wspec.get("base_dmg", 32.0))
	var poise_d := float(wspec.get("poise_dmg", 26.0))
	if mark.brain != null and mark.brain.stats != null:
		var dist := mark.off_from(pos())
		var rng := float(wspec.get("range_m", 20.0))
		var hc := KCombatArms.hit_chance(brain.stats if brain != null else null, mark.brain.stats, dist, rng)
		if _rng.randf() <= hc:
			mark.brain.stats.poise = maxf(0.0, mark.brain.stats.poise - poise_d)
			if mark.brain.stats.has_method("apply_zone_damage"):
				mark.brain.stats.call("apply_zone_damage", "chest", dmg * 0.65)
	if brain != null and brain.figure != null and brain.figure.player != null:
		if brain.figure.player.has_animation(&"pirate_lantaka_swivel_brace_fire"):
			brain.figure.player.play(&"pirate_lantaka_swivel_brace_fire")
	_think = 0.55


func _execute_corsair_grapnel_pull(mark: KCombatAI, dt: float) -> void:
	_face(mark.pos(), maxf(dt, 0.05), 1000.0)
	if mark.brain != null and mark.brain.stats != null:
		mark.brain.stats.poise = maxf(0.0, mark.brain.stats.poise - 28.0)
	var pull_dist := float(profile.get("grapnel_pull_m", 2.2))
	var toward := pos() - mark.pos()
	toward.y = 0.0
	if toward.length_squared() > 0.04 and mark.body != null:
		# (a beast is pulled no further than to its nose)
		var by := 1.15 + girth_toward(mark.body, pos())
		var dest := pos() - toward.normalized() * by
		if toward.length() > pull_dist + by:
			dest = mark.pos() + toward.normalized() * pull_dist
		mark.body.call("go_to", [dest])
	if brain != null and brain.figure != null and brain.figure.player != null:
		if brain.figure.player.has_animation(&"pirate_grapnel_pike_board_pull"):
			brain.figure.player.play(&"pirate_grapnel_pike_board_pull")
	_think = 0.35


func _apply_hookfleet_salvage_torch_strip(mark: KCombatAI) -> void:
	if mark.brain != null and mark.brain.stats != null:
		mark.brain.stats.poise = maxf(0.0, mark.brain.stats.poise - 20.0)
		if mark.brain.stats.shield > 0.0:
			mark.brain.stats.shield = maxf(0.0, mark.brain.stats.shield - 28.0)
	if brain != null and brain.figure != null and brain.figure.player != null:
		if brain.figure.player.has_animation(&"hookfleet_salvage_torch_cut"):
			brain.figure.player.play(&"hookfleet_salvage_torch_cut")
	_think = 0.40


func _is_extraplanar_target(other: KCombatAI) -> bool:
	if other == null:
		return false
	if other.label.to_lower().contains("extraplanar"):
		return true
	if other.body != null:
		if other.body.is_in_group("extraplanar"):
			return true
		if other.body.has_meta("extraplanar") and bool(other.body.get_meta("extraplanar")):
			return true
		if String(other.body.get_meta("culture", "")).to_lower().contains("extraplanar"):
			return true
	return false


func _pick_extraplanar_priority_target(everyone: Array) -> KCombatAI:
	var best: KCombatAI = null
	var best_score := INF
	var ep_bonus := float(profile.get("extraplanar_priority_bonus", 12.0))
	for cand_v: Variant in everyone:
		var cand := cand_v as KCombatAI
		if cand == null or cand == self or cand.out or cand.side == side or cand.body == null:
			continue
		var d := cand.off_from(pos())
		var sc := d - (ep_bonus if _is_extraplanar_target(cand) else 0.0)
		if sc < best_score:
			best_score = sc
			best = cand
	return best if best != null else _pick_target(everyone)


func _trigger_seer_extraplanar_ward_plant(mark: KCombatAI, dt: float) -> void:
	_face(mark.pos(), maxf(dt, 0.05), 1000.0)
	var is_ep := _is_extraplanar_target(mark)
	var p_dmg := float(profile.get("ward_poise_dmg", 32.0)) * (1.45 if is_ep else 1.0)
	if mark.brain != null and mark.brain.stats != null:
		mark.brain.stats.poise = maxf(0.0, mark.brain.stats.poise - p_dmg)
		if is_ep and mark.brain.stats.has_method("apply_zone_damage"):
			mark.brain.stats.call("apply_zone_damage", "chest", 18.0)
	if brain != null and brain.figure != null and brain.figure.player != null:
		if brain.figure.player.has_animation(&"seer_extraplanar_ward_plant"):
			brain.figure.player.play(&"seer_extraplanar_ward_plant")
	_think = 0.45
