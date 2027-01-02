# KCombatStalker: 3-State Proximity Ambush Mech & Harpoon Tether Reel Controller (`res://krator/combat/kcombat_stalker.gd`).
# Drives `res://data/mechs/stalker_rigs.glb` (`st_harpooner` and `st_blade`):
#   - `BURIED`: Folded flat below `y <= 0.02 m` (`buried_idle` loop) so only the `+0.08 m` dorsal sensor-fin / harpoon tip
#     breaks the sand/sinter surface; zero HUD / TalkHitbox label (`WHAZ` `excludeHunter` secrecy rule).
#   - `RISING`: Triggered when a walker or caravan enters `ambush_radius_m` (`9.5 m` harpooner, `6.5 m` blade); plays
#     one-shot hydraulic `ambush_rise` (`1.10 s`) and registers its `KCombatBrain` (`species = "aidol"`, zero bleed).
#   - `ACTIVE`: Full `KCombatBrain` + `KCombatDirector` participant; when `stalker_harpoon_reel` lands `"hit"` or
#     `"guard_break"`, reels the defender `75%` of the way toward `pos + fwd * pull_dist_m` over `t = 0.45..0.95 s`
#     matching the baked winch-back phase of `HarpoonTether_L` (`TetherSeg_0..3`) and applies `STAGGER`!
class_name KCombatStalker
extends Node3D

enum AmbushPhase {
	BURIED,
	RISING,
	ACTIVE,
	BURYING,
}

signal ambush_triggered(stalker: Node3D, target_pos: Vector3)
signal ambush_active(stalker: Node3D)
signal harpoon_reeled(stalker: Node3D, defender: KCombatBrain, start_pos: Vector3, end_pos: Vector3)
signal blade_tornado_started(stalker: Node3D)

const STALKER_RIGS_GLB := "res://data/mechs/stalker_rigs.glb"
const RISE_DURATION_SEC := 1.10
const BURY_DURATION_SEC := 1.30
const TORNADO_DURATION_SEC := 1.80

@export_enum("st_harpooner", "st_blade") var rig_variant: String = "st_harpooner"
@export var ambush_radius_m: float = 9.5
@export var use_sand_fx: bool = true
@export var sand_color: Color = Color(0.76, 0.64, 0.46)
@export var blade_tornado_enabled: bool = true

var phase: AmbushPhase = AmbushPhase.BURIED
var phase_elapsed: float = 0.0
var hud_marker_visible: bool = false
var _tornado_active: bool = false
var _tornado_elapsed: float = 0.0

var rig_root: Node3D = null
var skeleton: Skeleton3D = null
var anim_player: AnimationPlayer = null
var sand_fx: KStalkerSandFx = null
var brain: KCombatBrain = null
var director: KCombatDirector = null
var links: KCombatLinks = null

# Active harpoon reel interpolation state
var _reel_active: bool = false
var _reel_defender: KCombatBrain = null
var _reel_start_pos: Vector3 = Vector3.ZERO
var _reel_end_pos: Vector3 = Vector3.ZERO
var _reel_elapsed: float = 0.0
const REEL_START_DELAY := 0.03
const REEL_DURATION := 0.50


static func _pos(n: Node3D) -> Vector3:
	return n.global_position if n.is_inside_tree() else n.position


static func _set_pos(n: Node3D, p: Vector3) -> void:
	if n.is_inside_tree():
		n.global_position = p
	else:
		n.position = p


static func make(p_variant: String = "st_harpooner", p_director: KCombatDirector = null, p_links: KCombatLinks = null) -> Node3D:
	var s := new()
	s.setup(p_variant, p_director, p_links)
	return s


func setup(p_variant: String = "st_harpooner", p_director: KCombatDirector = null, p_links: KCombatLinks = null) -> Node3D:
	rig_variant = "st_blade" if p_variant == "st_blade" or p_variant == "stalker_blade" else "st_harpooner"
	ambush_radius_m = 6.5 if rig_variant == "st_blade" else 9.5
	name = ("Stalker_" + rig_variant).validate_node_name()
	links = p_links if p_links != null else (p_director.links if p_director != null and p_director.links != null else KCombatLinks.new())
	director = p_director

	_instantiate_rig_variant()
	_configure_brain()
	enter_buried()

	if director != null:
		bind_director(director)
	return self


func bind_director(p_director: KCombatDirector) -> void:
	if director != null and director.exchange_contact.is_connected(_on_exchange_contact):
		director.exchange_contact.disconnect(_on_exchange_contact)
	director = p_director
	if director != null and not director.exchange_contact.is_connected(_on_exchange_contact):
		director.exchange_contact.connect(_on_exchange_contact)
		if phase == AmbushPhase.ACTIVE and brain != null:
			director.register_fighter(brain)


func _instantiate_rig_variant() -> void:
	if rig_root != null:
		rig_root.free()
		rig_root = null
	if not FileAccess.file_exists(STALKER_RIGS_GLB):
		return
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(STALKER_RIGS_GLB), st) != OK:
		return
	var full_dup := doc.generate_scene(st) as Node3D
	if full_dup == null:
		return

	# Prune the non-selected variant root AND strip its animation tracks so AnimationMixer emits 0 warnings
	var other_name := "st_blade" if rig_variant == "st_harpooner" else "st_harpooner"
	var other_n := KratorGltfNames.find_named(full_dup, other_name)
	if other_n != null:
		if other_n.get_parent() != null:
			other_n.get_parent().remove_child(other_n)
		other_n.free()

	rig_root = full_dup
	add_child(rig_root)
	var sk_node := rig_root.find_child(rig_variant + "_Skeleton", true, false)
	if sk_node == null:
		var sks := rig_root.find_children("*", "Skeleton3D", true, false)
		if not sks.is_empty():
			sk_node = sks[0]
	skeleton = sk_node as Skeleton3D

	var aps := rig_root.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		anim_player = aps[0] as AnimationPlayer
		anim_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		var drop_prefix := other_name + "/"
		for lb_name in anim_player.get_animation_library_list():
			var old_lb := anim_player.get_animation_library(lb_name)
			var new_lb := AnimationLibrary.new()
			for an_name in old_lb.get_animation_list():
				var anim := old_lb.get_animation(an_name).duplicate(true) as Animation
				for ti in range(anim.get_track_count() - 1, -1, -1):
					var tp := String(anim.track_get_path(ti))
					if tp.begins_with(drop_prefix) or tp.contains("/" + drop_prefix):
						anim.remove_track(ti)
				var is_loop := String(an_name) in ["buried_idle", "idle", "walk"]
				anim.loop_mode = Animation.LOOP_LINEAR if is_loop else Animation.LOOP_NONE
				new_lb.add_animation(an_name, anim)
			anim_player.remove_animation_library(lb_name)
			anim_player.add_animation_library(lb_name, new_lb)


func _configure_brain() -> void:
	var preset_id := "stalker_blade" if rig_variant == "st_blade" else "stalker_harpooner"
	var stats := KCombatStats.new("aidol")
	var preset_dict := {}
	for f in links.fighters:
		if f is Dictionary and String(f.get("id", "")) == preset_id:
			preset_dict = f
			break
	if preset_dict.is_empty():
		preset_dict = {
			"id": preset_id,
			"species": "aidol",
			"melee_atk": 82.0 if rig_variant == "st_blade" else 68.0,
			"melee_def": 74.0 if rig_variant == "st_blade" else 62.0,
			"ranged": 78.0,
			"toughness": 75.0,
			"armor_cut": 0.72,
			"armor_pierce": 0.65,
			"armor_blunt": 0.48,
			"armor_weight_kg": 30.0,
		}
	stats.configure_from_kchar(preset_dict)
	brain = KCombatBrain.new()
	brain.name = "StalkerBrain"
	brain.setup(preset_id, stats, links, null)
	brain.idle_clip = "idle"
	brain.actor_3d = self
	brain.anim_player = anim_player
	add_child(brain)


func _ensure_sand_fx() -> void:
	if not use_sand_fx or not KFxSwitch.on("stalker_ambush_fx"):
		return
	if sand_fx == null or not is_instance_valid(sand_fx):
		sand_fx = KStalkerSandFx.new()
		add_child(sand_fx)
		sand_fx.setup(sand_color)


func hide_sand_mound() -> void:
	if sand_fx != null and is_instance_valid(sand_fx):
		sand_fx.visible = false


func align_to_terrain(ground_pos: Vector3, terrain_normal: Vector3 = Vector3.UP, yaw_rad: float = 0.0) -> void:
	var n := terrain_normal.normalized() if terrain_normal.length_squared() > 1e-6 else Vector3.UP
	var up := Vector3.UP.lerp(n, 0.85).normalized()
	var fwd := Vector3(sin(yaw_rad), 0.0, cos(yaw_rad))
	var right := up.cross(fwd).normalized()
	if right.length_squared() < 1e-6:
		right = Vector3.RIGHT
	fwd = right.cross(up).normalized()
	var xf := Transform3D(Basis(right, up, fwd), ground_pos)
	if is_inside_tree():
		global_transform = xf
	else:
		transform = xf


func enter_buried() -> void:
	phase = AmbushPhase.BURIED
	phase_elapsed = 0.0
	hud_marker_visible = false
	if has_meta("krator_piece_record"):
		remove_meta("krator_piece_record")
	if director != null and brain != null:
		director.unregister_fighter(brain)
	if anim_player != null and anim_player.has_animation("buried_idle"):
		anim_player.play("buried_idle")
		anim_player.advance(0.0)
	_ensure_sand_fx()
	if sand_fx != null and is_instance_valid(sand_fx):
		sand_fx.visible = true
		sand_fx.enter_buried()


func begin_bury() -> void:
	if phase == AmbushPhase.BURIED or phase == AmbushPhase.BURYING:
		return
	phase = AmbushPhase.BURYING
	phase_elapsed = 0.0
	hud_marker_visible = false
	if has_meta("krator_piece_record"):
		remove_meta("krator_piece_record")
	if director != null and brain != null:
		director.unregister_fighter(brain)
	if anim_player != null and anim_player.has_animation("ambush_bury"):
		anim_player.play("ambush_bury")
		anim_player.advance(0.0)
	_ensure_sand_fx()
	if sand_fx != null and is_instance_valid(sand_fx):
		sand_fx.visible = true
		sand_fx.step_bury(0.0, 0.0)


func check_proximity_and_step(dt: float, target_world_pos: Vector3) -> void:
	var clamped_dt := clampf(dt, 0.0, 0.1)
	if phase == AmbushPhase.BURIED:
		if anim_player != null and anim_player.is_playing():
			anim_player.advance(clamped_dt)
		if sand_fx != null and is_instance_valid(sand_fx):
			sand_fx.step_buried(clamped_dt)
		if _pos(self).distance_to(target_world_pos) <= ambush_radius_m:
			trigger_ambush(target_world_pos)
	elif phase == AmbushPhase.RISING:
		phase_elapsed += clamped_dt
		if anim_player != null:
			anim_player.advance(clamped_dt)
		if sand_fx != null and is_instance_valid(sand_fx):
			sand_fx.step_rise(phase_elapsed, clamped_dt)
		if phase_elapsed >= RISE_DURATION_SEC:
			_enter_active()
	elif phase == AmbushPhase.BURYING:
		phase_elapsed += clamped_dt
		if anim_player != null:
			anim_player.advance(clamped_dt)
		if sand_fx != null and is_instance_valid(sand_fx):
			sand_fx.step_bury(phase_elapsed, clamped_dt)
		if phase_elapsed >= BURY_DURATION_SEC:
			enter_buried()
	elif phase == AmbushPhase.ACTIVE:
		if _tornado_active:
			_tornado_elapsed += clamped_dt
			if not (get_parent() is KMechBody) and anim_player != null:
				anim_player.advance(clamped_dt)
			if sand_fx != null and is_instance_valid(sand_fx):
				sand_fx.step_tornado(_tornado_elapsed)
			if _tornado_elapsed >= TORNADO_DURATION_SEC:
				_tornado_active = false
				if sand_fx != null and is_instance_valid(sand_fx):
					sand_fx.stop_tornado()
				if not (get_parent() is KMechBody) and anim_player != null and anim_player.has_animation("idle"):
					anim_player.play("idle")
					anim_player.advance(0.0)
		if sand_fx != null and is_instance_valid(sand_fx) and sand_fx.visible:
			sand_fx.step_post_rise(clamped_dt)
		if _reel_active:
			_step_harpoon_reel(clamped_dt)


func trigger_ambush(target_world_pos: Vector3 = Vector3.ZERO) -> void:
	if phase != AmbushPhase.BURIED:
		return
	phase = AmbushPhase.RISING
	phase_elapsed = 0.0
	hud_marker_visible = true
	set_meta("krator_piece_record", {
		"id": name,
		"name": "Ancient Stalker Scythe-Hunter" if rig_variant == "st_blade" else "Ancient Stalker Harpooner",
		"key": rig_variant,
		"family": "Stalker Automaton",
		"culture": "aidol",
	})
	var to_t := target_world_pos - _pos(self)
	to_t.y = 0.0
	if to_t.length_squared() > 0.01:
		var want_yaw := atan2(to_t.x, to_t.z)
		var par := get_parent()
		if par is KMechBody:
			(par as KMechBody).yaw = want_yaw
			(par as Node3D).rotation.y = want_yaw
			rotation.y = 0.0
		else:
			rotation.y = want_yaw
	if anim_player != null and anim_player.has_animation("ambush_rise"):
		anim_player.play("ambush_rise")
		anim_player.advance(0.0)
	_ensure_sand_fx()
	if sand_fx != null and is_instance_valid(sand_fx):
		sand_fx.visible = true
		sand_fx.trigger_rise()
		sand_fx.step_rise(0.0, 0.0)
	ambush_triggered.emit(self, target_world_pos)


func _enter_active() -> void:
	phase = AmbushPhase.ACTIVE
	phase_elapsed = 0.0
	hud_marker_visible = true
	if anim_player != null and anim_player.has_animation("idle"):
		anim_player.play("idle")
		anim_player.advance(0.0)
	if director != null and brain != null:
		director.register_fighter(brain)
	ambush_active.emit(self)


func trigger_blade_tornado() -> bool:
	if rig_variant != "st_blade" or not blade_tornado_enabled or phase != AmbushPhase.ACTIVE:
		return false
	_tornado_active = true
	_tornado_elapsed = 0.0
	if anim_player != null and anim_player.has_animation("blade_tornado"):
		anim_player.play("blade_tornado")
		anim_player.advance(0.0)
	_ensure_sand_fx()
	if sand_fx != null and is_instance_valid(sand_fx):
		sand_fx.visible = true
		sand_fx.step_tornado(0.0)
	blade_tornado_started.emit(self)
	return true


func preferred_attack_key(dist_to_target: float, use_special: bool = false) -> String:
	if rig_variant == "st_harpooner" and dist_to_target > 1.85:
		return "stalker_harpoon_reel"
	if rig_variant == "st_blade":
		if use_special and blade_tornado_enabled and dist_to_target <= 2.1:
			return "stalker_blade_tornado"
		return "stalker_twin_scythe"
	return "stalker_harpoon_reel"


func _on_exchange_contact(exchange: Dictionary, hit_report: Dictionary) -> void:
	if brain == null or exchange.get("attacker") != brain:
		return
	var move_d: Dictionary = exchange.get("link", {}) if exchange.get("link") is Dictionary else {}
	var atk_key := String(move_d.get("attack", exchange.get("attack", "")))
	if atk_key != "stalker_harpoon_reel":
		return
	var outcome := String(hit_report.get("outcome", exchange.get("outcome", "")))
	var guard_broken := bool(hit_report.get("guard_broken", false))
	if outcome != "hit" and outcome != "guard_break" and not guard_broken:
		return
	var def_brain := exchange.get("defender") as KCombatBrain
	if def_brain == null:
		return

	# Apply STAGGER and initiate 75% winch-back pull toward `pos + fwd * pull_dist_m`
	def_brain.state = KCombatBrain.State.STAGGER
	def_brain.state_time = 0.0
	def_brain.state_duration = maxf(def_brain.state_duration, 0.65)

	if def_brain.actor_3d != null:
		var start_p := _pos(def_brain.actor_3d)
		var self_p := _pos(self)
		var pull_dist := float(move_d.get("pull_dist_m", 1.35)) + KCombatAI.girth_toward(def_brain.actor_3d, self_p)
		var to_def := start_p - self_p
		to_def.y = 0.0
		var basis_z := (global_transform.basis.z if is_inside_tree() else transform.basis.z).normalized()
		var dir_out := to_def.normalized() if to_def.length_squared() > 1e-4 else basis_z
		var anchor_front := self_p + dir_out * pull_dist
		anchor_front.y = start_p.y
		var end_p := start_p.lerp(anchor_front, 0.75)
		_reel_active = true
		_reel_defender = def_brain
		_reel_start_pos = start_p
		_reel_end_pos = end_p
		_reel_elapsed = 0.0
		harpoon_reeled.emit(self, def_brain, start_p, end_p)


func _step_harpoon_reel(dt: float) -> void:
	if not _reel_active or _reel_defender == null or not is_instance_valid(_reel_defender) or _reel_defender.actor_3d == null:
		_reel_active = false
		return
	_reel_elapsed += dt
	if _reel_elapsed < REEL_START_DELAY:
		return
	var u := clampf((_reel_elapsed - REEL_START_DELAY) / REEL_DURATION, 0.0, 1.0)
	var smooth_u := u * u * (3.0 - 2.0 * u)
	_set_pos(_reel_defender.actor_3d, _reel_start_pos.lerp(_reel_end_pos, smooth_u))
	if u >= 1.0:
		_reel_active = false
