# KPneumaticGateGunTurret: Interactive Pneumatic Repeating Harpoon Gate-Gun Turret
# (`res://krator/combat/kpneumatic_gategun_turret.gd`).
#
# Rigs `meshy_ranger_pneumatic_gategun.glb` (via `KMeshyProps.place_articulated_gategun`) as an
# interactable weapon emplacement that any PC or NPC can man, aim, fire, and dismount:
#   - Exact Stalker Harpooner ballistic & damage parity (`st_harpooner` 45 m/s, 30 m optimal range,
#     1.0 m barbed steel harpoon; `stalker_harpoon_reel` 34 base pierce dmg, 46 poise dmg, 0.80 armor_pen).
#   - Skill + Perception accuracy model (`ranged` 0.60, `perception` 0.25, `dexterity` 0.15; Perception
#     stretches effective sighting range and tightens ballistic angular dispersion).
#   - Real flying 3D barbed steel harpoons under gravity (9.8 m/s^2) with continuous swept collision.
#   - Persistent impaling on struck enemies: attaches a `BoneAttachment3D` onto the exact struck limb
#     bone of any `Skeleton3D` (MPFB2 / Stalker / generic) or directly onto non-skeletal `Node3D`s,
#     buried 0.24 m deep so ~0.76 m of steel shaft, brass collars, and tether ring remain visibly
#     sticking out of the enemy as they walk, stagger, fight, or fall.
class_name KPneumaticGateGunTurret
extends Node3D

# ---- Exact Stalker Harpooner Ballistic & Damage Parity Constants ----
const HARPOON_SPEED_MPS := 45.0          # Exact `st_harpooner` muzzle velocity (m/s)
const HARPOON_GRAVITY := 9.8             # Standard Krator gravity (m/s^2)
const HARPOON_BASE_DMG := 34.0           # Exact `stalker_harpoon_reel` base_dmg
const HARPOON_POISE_DMG := 46.0          # Exact `stalker_harpoon_reel` poise_dmg
const HARPOON_DMG_TYPE := "pierce"       # Exact `stalker_harpoon_reel` dmg_type
const HARPOON_DEFAULT_ZONE := "chest"    # Exact `stalker_harpoon_reel` target_zone
const HARPOON_ARMOR_PEN := 0.80          # Armor-piercing harpoon bypasses 80% of armor_pierce
const HARPOON_RANGE_M := 30.0            # Exact `st_harpooner` optimal range (m)
const HARPOON_MAX_FLIGHT_M := 75.0       # Maximum ballistic flight travel from elevated ramparts (m)
const HARPOON_MAX_FLIGHT_S := 4.0        # Safety flight lifetime cap (s)
const HARPOON_LENGTH_M := 1.0            # 1.0 m barbed steel harpoon length
const HARPOON_IMPALE_DEPTH_M := 0.24     # Tip penetration depth -> ~0.76 m sticks out visibly
const HARPOON_WORLD_DEPTH_M := 0.22      # Penetration depth when embedded in terrain/masonry
const RELOAD_SEC := 1.65                 # Matches embedded `fire_shot` animation cycle
const HARPOON_RELOAD_SHOW_SEC := 0.92    # When internal `Pivot_Harpoon` reappears to winch back

const PITCH_MIN_DEG := -18.0
const PITCH_MAX_DEG := 32.0
const DEFAULT_SLEW_RATE_RPS := 1.8
const DEFAULT_FIRE_ALIGN_DEG := 4.0
const DEFAULT_OPERATOR_STAND_BACK_M := 1.18
const MAX_STUCK_PER_TARGET := 8
const MAX_WORLD_LODGED := 16

# Bone lookup priority per 7-limb zone (MPFB2 Humanoid -> generic/MakeHuman -> Stalker/Mech)
const IMPALE_BONE_CANDIDATES := {
	"chest": ["Spine2", "Spine1", "spine03", "spine02", "UpperChest", "Chest", "chest", "torso", "Torso"],
	"stomach": ["Spine", "Spine1", "Hips", "spine01", "pelvis", "Pelvis", "body"],
	"head": ["Head", "head", "Neck", "neck"],
	"left_arm": ["LeftArm", "LeftForeArm", "LeftShoulder", "upperarm_L", "arm_l_sh", "arm_l_el"],
	"right_arm": ["RightArm", "RightForeArm", "RightShoulder", "upperarm_R", "arm_r_sh", "arm_r_el"],
	"left_leg": ["LeftUpLeg", "LeftLeg", "LeftDigiThigh", "thigh_L", "leg_l_hip", "leg_l_knee"],
	"right_leg": ["RightUpLeg", "RightLeg", "RightDigiThigh", "thigh_R", "leg_r_hip", "leg_r_knee"],
}

signal operator_mounted(turret: Node3D, operator_node: Node3D, is_player: bool)
signal operator_dismounted(turret: Node3D, operator_node: Node3D)
signal harpoon_fired(turret: Node3D, projectile: Dictionary)
signal harpoon_hit(turret: Node3D, target_node: Node3D, hit_report: Dictionary, lodged_harpoon: Node3D)
signal harpoon_lodged_world(turret: Node3D, pos: Vector3, normal: Vector3, lodged_harpoon: Node3D)

static var _meshy_props_cls: GDScript = null
static var _stalker_profile_cache: Dictionary = {}

@export var turret_id: String = "gategun_turret"
@export var yaw_min_rad: float = -PI
@export var yaw_max_rad: float = PI
@export var pitch_min_rad: float = deg_to_rad(PITCH_MIN_DEG)
@export var pitch_max_rad: float = deg_to_rad(PITCH_MAX_DEG)
@export var slew_rate_rps: float = DEFAULT_SLEW_RATE_RPS
@export var fire_align_rad: float = deg_to_rad(DEFAULT_FIRE_ALIGN_DEG)
@export var interact_radius_m: float = 2.6
@export var default_ground_y: float = 0.0
@export var operator_stand_back_m: float = DEFAULT_OPERATOR_STAND_BACK_M
@export var auto_step: bool = false

var rig: Dictionary = {}
var links: KCombatLinks = null
var ground_y: Callable = Callable()
var projectile_parent: Node3D = null
var layer_mask: int = 1

var operator_stand: Marker3D = null
var aim_yaw: float = 0.0
var aim_pitch: float = 0.0

var active_projectiles: Array[Dictionary] = []
var world_lodged_harpoons: Array[Node3D] = []
var _quiver_entries: Array[Dictionary] = []

var shots_fired: int = 0
var hits_landed: int = 0

var _operator_node: Node3D = null
var _operator_stats: KCombatStats = null
var _operator_brain: KCombatBrain = null
var _operator_side: String = "party"
var _operator_is_player: bool = false
var _operator_prev_slaved: Variant = null

var _cooldown_remaining: float = 0.0
var _fire_elapsed: float = 0.0
var _in_fire_cycle: bool = false
var _npc_tracked_node: Node3D = null
var _sim_clock_s: float = 0.0
var _sim_game_hours: float = NAN


static func _meshy_props() -> GDScript:
	if _meshy_props_cls == null:
		_meshy_props_cls = load("res://data/props/xanadu_landmarks/kmeshy_props.gd") as GDScript
	return _meshy_props_cls


static func _world_pos(n: Node3D) -> Vector3:
	if n == null:
		return Vector3.ZERO
	return n.global_position if n.is_inside_tree() else n.position


static func _world_xform(n: Node3D) -> Transform3D:
	if n == null:
		return Transform3D.IDENTITY
	if n.is_inside_tree():
		return n.global_transform
	var acc := n.transform
	var cur := n.get_parent()
	while cur != null and cur is Node3D:
		acc = (cur as Node3D).transform * acc
		cur = cur.get_parent()
	return acc


static func _basis_along_z(dir: Vector3) -> Basis:
	var z := dir.normalized()
	if z.length_squared() < 1e-6:
		z = Vector3(0.0, 0.0, 1.0)
	var up_ref := Vector3.UP if absf(z.dot(Vector3.UP)) < 0.96 else Vector3.RIGHT
	var x := up_ref.cross(z).normalized()
	var y := z.cross(x).normalized()
	return Basis(x, y, z)


# ---------------------------------------------------------------------------
# 1. Stalker Harpoon Parity Profile (synced dynamically with combat-links.json)
# ---------------------------------------------------------------------------

static func stalker_harpoon_profile(p_links: KCombatLinks = null) -> Dictionary:
	var prof := {
		"attack": "stalker_harpoon_reel",
		"speed_mps": HARPOON_SPEED_MPS,
		"gravity": HARPOON_GRAVITY,
		"range_m": HARPOON_RANGE_M,
		"max_flight_m": HARPOON_MAX_FLIGHT_M,
		"base_dmg": HARPOON_BASE_DMG,
		"poise_dmg": HARPOON_POISE_DMG,
		"dmg_type": HARPOON_DMG_TYPE,
		"target_zone": HARPOON_DEFAULT_ZONE,
		"armor_pen": HARPOON_ARMOR_PEN,
		"reload_s": RELOAD_SEC,
		"length_m": HARPOON_LENGTH_M,
		"synced_from_links": false,
	}
	var l := p_links
	if l == null:
		if not _stalker_profile_cache.is_empty():
			return _stalker_profile_cache.duplicate(true)
		l = KCombatLinks.new()
	if l != null and l.has_link("stalker_harpoon_reel"):
		var row := l.get_link("stalker_harpoon_reel")
		prof["base_dmg"] = float(row.get("base_dmg", HARPOON_BASE_DMG))
		prof["poise_dmg"] = float(row.get("poise_dmg", HARPOON_POISE_DMG))
		prof["dmg_type"] = String(row.get("dmg_type", HARPOON_DMG_TYPE))
		prof["target_zone"] = String(row.get("target_zone", HARPOON_DEFAULT_ZONE))
		prof["synced_from_links"] = (l.source_path != "")
	if p_links == null:
		_stalker_profile_cache = prof.duplicate(true)
	return prof


# ---------------------------------------------------------------------------
# 2. Skill + Perception Hit Chance, Ballistic Spread & Moving-Target Lead Solver
# ---------------------------------------------------------------------------

static func effective_gunner_skill(operator_stats: KCombatStats) -> float:
	if operator_stats == null:
		return 15.0
	var r := clampf(operator_stats.ranged, 0.0, 100.0)
	var p := clampf(operator_stats.perception, 0.0, 100.0)
	var d := clampf(operator_stats.dexterity, 0.0, 100.0)
	return 0.60 * r + 0.25 * p + 0.15 * d


static func effective_sighting_range(operator_stats: KCombatStats) -> float:
	var perc := clampf(operator_stats.perception if operator_stats != null else 15.0, 0.0, 100.0)
	return HARPOON_RANGE_M * (0.70 + 0.60 * clampf(perc / 100.0, 0.0, 1.0))


static func npc_detection_range(operator_stats: KCombatStats) -> float:
	var perc := clampf(operator_stats.perception if operator_stats != null else 15.0, 0.0, 100.0)
	return HARPOON_RANGE_M * (0.90 + 0.80 * clampf(perc / 100.0, 0.0, 1.0))


static func compute_hit_chance(
	operator_stats: KCombatStats,
	target_stats: KCombatStats,
	dist_m: float,
	aim_k: float = 1.0
) -> float:
	var eff_skill := effective_gunner_skill(operator_stats)
	var target_dodge := clampf(target_stats.dodge if target_stats != null else 15.0, 0.0, 100.0)
	var range_eff := effective_sighting_range(operator_stats)
	var d := maxf(0.0, dist_m)
	var raw := (0.58 + (eff_skill - target_dodge) / 200.0 - 0.34 * (d / maxf(range_eff, 1.0))) * clampf(aim_k, 0.0, 1.0)
	return clampf(raw, 0.05, 0.96)


static func compute_spread_rad(operator_stats: KCombatStats, dist_m: float = 20.0) -> float:
	var r := clampf(operator_stats.ranged if operator_stats != null else 15.0, 0.0, 100.0)
	var p := clampf(operator_stats.perception if operator_stats != null else 15.0, 0.0, 100.0)
	var d := clampf(operator_stats.dexterity if operator_stats != null else 15.0, 0.0, 100.0)
	var mastery := clampf((0.55 * r + 0.35 * p + 0.10 * d) / 100.0, 0.0, 1.0)
	var base_spread := lerpf(0.085, 0.012, mastery)
	var range_eff := effective_sighting_range(operator_stats)
	var dist_over := maxf(0.0, (maxf(0.0, dist_m) - range_eff) / maxf(range_eff, 1.0))
	return clampf(base_spread * (1.0 + 0.25 * dist_over), 0.010, 0.14)


static func solve_ballistic_pitch(
	muzzle_pos: Vector3,
	target_pos: Vector3,
	target_vel: Vector3 = Vector3.ZERO,
	speed: float = HARPOON_SPEED_MPS,
	grav: float = HARPOON_GRAVITY
) -> Dictionary:
	var v := maxf(speed, 1.0)
	var g := maxf(grav, 0.0)
	var pitch_min := deg_to_rad(PITCH_MIN_DEG)
	var pitch_max := deg_to_rad(PITCH_MAX_DEG)

	var lead_pos := target_pos
	var t_flight := muzzle_pos.distance_to(target_pos) / v
	var raw_pitch := 0.0
	var yaw_rad := 0.0
	var reachable := true

	var iters := 4 if target_vel.length_squared() > 1e-6 else 1
	for _i in range(iters):
		lead_pos = target_pos + target_vel * t_flight
		var delta := lead_pos - muzzle_pos
		var horiz := Vector2(delta.x, delta.z)
		var R := horiz.length()
		var dy := delta.y
		yaw_rad = atan2(delta.x, delta.z) if R > 1e-5 else 0.0

		if R < 1e-4:
			raw_pitch = (PI * 0.5) if dy >= 0.0 else (-PI * 0.5)
			t_flight = absf(dy) / v
			reachable = true
		elif g <= 1e-6:
			raw_pitch = atan2(dy, R)
			t_flight = delta.length() / v
			reachable = true
		else:
			var v2 := v * v
			var disc := v2 * v2 - g * (g * R * R + 2.0 * dy * v2)
			if disc >= 0.0:
				raw_pitch = atan2(v2 - sqrt(disc), g * R)
				t_flight = R / maxf(v * cos(raw_pitch), 0.1)
				reachable = true
			else:
				# Beyond ballistic envelope: best max-range angle (~45° adjusted by elevation)
				raw_pitch = clampf(atan2(dy + R, R) * 0.5, pitch_min, pitch_max)
				t_flight = R / maxf(v * cos(raw_pitch), 0.1)
				reachable = false

	var clamped_pitch := clampf(raw_pitch, pitch_min, pitch_max)
	var in_pitch_limits := (raw_pitch >= pitch_min - 1e-4 and raw_pitch <= pitch_max + 1e-4)
	var cp := cos(clamped_pitch)
	var dir := Vector3(sin(yaw_rad) * cp, sin(clamped_pitch), cos(yaw_rad) * cp).normalized()
	return {
		"yaw_rad": yaw_rad,
		"pitch_rad": clamped_pitch,
		"raw_pitch_rad": raw_pitch,
		"in_pitch_limits": in_pitch_limits,
		"reachable": reachable,
		"flight_time_s": t_flight,
		"lead_pos": lead_pos,
		"distance_m": muzzle_pos.distance_to(lead_pos),
		"dir": dir,
	}


# ---------------------------------------------------------------------------
# 3. Turret Setup, Rig Attachment & Operator Stand
# ---------------------------------------------------------------------------

func setup(cfg: Dictionary = {}) -> KPneumaticGateGunTurret:
	if cfg.has("turret_id"):
		turret_id = String(cfg["turret_id"])
	name = turret_id.validate_node_name()

	if cfg.has("yaw_min_rad"):
		yaw_min_rad = float(cfg["yaw_min_rad"])
	elif cfg.has("yaw_min_deg"):
		yaw_min_rad = deg_to_rad(float(cfg["yaw_min_deg"]))

	if cfg.has("yaw_max_rad"):
		yaw_max_rad = float(cfg["yaw_max_rad"])
	elif cfg.has("yaw_max_deg"):
		yaw_max_rad = deg_to_rad(float(cfg["yaw_max_deg"]))

	if cfg.has("pitch_min_rad"):
		pitch_min_rad = maxf(deg_to_rad(PITCH_MIN_DEG), float(cfg["pitch_min_rad"]))
	elif cfg.has("pitch_min_deg"):
		pitch_min_rad = maxf(deg_to_rad(PITCH_MIN_DEG), deg_to_rad(float(cfg["pitch_min_deg"])))

	if cfg.has("pitch_max_rad"):
		pitch_max_rad = minf(deg_to_rad(PITCH_MAX_DEG), float(cfg["pitch_max_rad"]))
	elif cfg.has("pitch_max_deg"):
		pitch_max_rad = minf(deg_to_rad(PITCH_MAX_DEG), deg_to_rad(float(cfg["pitch_max_deg"])))

	if cfg.has("slew_rate_rps"):
		slew_rate_rps = maxf(0.1, float(cfg["slew_rate_rps"]))
	if cfg.has("fire_align_deg"):
		fire_align_rad = deg_to_rad(maxf(0.5, float(cfg["fire_align_deg"])))
	if cfg.has("interact_radius_m"):
		interact_radius_m = maxf(0.8, float(cfg["interact_radius_m"]))
	if cfg.has("default_ground_y"):
		default_ground_y = float(cfg["default_ground_y"])
	if cfg.has("operator_stand_back_m"):
		operator_stand_back_m = maxf(0.65, float(cfg["operator_stand_back_m"]))
	if cfg.has("auto_step"):
		auto_step = bool(cfg["auto_step"])
	if cfg.has("ground_y") and cfg["ground_y"] is Callable:
		ground_y = cfg["ground_y"] as Callable
	if cfg.has("projectile_parent") and cfg["projectile_parent"] is Node3D:
		projectile_parent = cfg["projectile_parent"] as Node3D
	if cfg.has("links") and cfg["links"] is KCombatLinks:
		links = cfg["links"] as KCombatLinks
	else:
		links = KCombatLinks.new()

	var target_h := float(cfg.get("target_h", 1.65))
	var indoor_layers := bool(cfg.get("indoor_layers", false))
	var add_collider := bool(cfg.get("add_collider", true))
	var explicit_lmask := int(cfg.get("layer_mask", -1))

	if cfg.has("rig") and cfg["rig"] is Dictionary and not (cfg["rig"] as Dictionary).is_empty():
		rig = cfg["rig"] as Dictionary
		layer_mask = explicit_lmask if explicit_lmask >= 0 else (3 if indoor_layers else 1)
	else:
		var mp := _meshy_props()
		if mp != null:
			rig = mp.call("place_articulated_gategun", self, Vector3.ZERO, 0.0, target_h, indoor_layers, add_collider, explicit_lmask)
			layer_mask = int(mp.call("_resolve_layer_mask", self, indoor_layers, explicit_lmask))
		if rig.is_empty():
			rig = _build_fallback_rig()
			layer_mask = explicit_lmask if explicit_lmask >= 0 else (3 if indoor_layers else 1)

	# Drive fire_shot animation & VFX deterministically inside step(dt) so headless tests &
	# live Vulkan renders match 1:1 with zero drift or double-advancing.
	var ap: AnimationPlayer = rig.get("anim_player", null) as AnimationPlayer
	if ap != null:
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var ctrl: Node = rig.get("controller", null) as Node
	if ctrl != null:
		ctrl.set_process(false)

	_ensure_operator_stand()
	set_aim(float(cfg.get("init_yaw_rad", 0.0)), float(cfg.get("init_pitch_rad", 0.0)))

	set_meta("interactable_turret", true)
	set_meta("krator_piece_record", {
		"id": turret_id,
		"name": "Pneumatic Repeating Harpoon Gate-Gun",
		"key": "meshy_ranger_pneumatic_gategun",
		"family": "Interactive Turret",
		"culture": "ranger",
	})
	return self


func _build_fallback_rig() -> Dictionary:
	var root_n := Node3D.new()
	root_n.name = "Articulated_GateGun_Fallback"
	add_child(root_n)
	var base := Node3D.new()
	base.name = "Base_Pedestal"
	root_n.add_child(base)
	var py := Node3D.new()
	py.name = "Pivot_Yaw"
	py.position = Vector3(0.0, 0.54, 0.0)
	base.add_child(py)
	var pp := Node3D.new()
	pp.name = "Pivot_Pitch"
	pp.position = Vector3(0.0, 0.39, 0.0)
	py.add_child(pp)
	var pb := Node3D.new()
	pb.name = "Pivot_RecoilBarrel"
	pp.add_child(pb)
	var ph := Node3D.new()
	ph.name = "Pivot_Harpoon"
	pb.add_child(ph)
	var mz := Node3D.new()
	mz.name = "Muzzle_Socket"
	mz.position = Vector3(0.0, 0.216, 0.747)
	pb.add_child(mz)
	return {
		"root": root_n,
		"instance": base,
		"base_pedestal": base,
		"pivot_yaw": py,
		"pivot_pitch": pp,
		"pivot_recoil_barrel": pb,
		"pivot_harpoon": ph,
		"muzzle_socket": mz,
		"anim_player": null,
		"controller": null,
		"aim_yaw": 0.0,
		"aim_pitch": 0.0,
	}


func _ensure_operator_stand() -> void:
	if operator_stand != null and is_instance_valid(operator_stand):
		return
	var py: Node3D = rig.get("pivot_yaw", null) as Node3D
	operator_stand = Marker3D.new()
	operator_stand.name = "Operator_Stand"
	if py != null:
		# Place directly behind breech/flasks at floor elevation (`-py.position.y`) so the
		# gunner stands solidly on the deck/rampart and orbits naturally with `Pivot_Yaw`.
		operator_stand.position = Vector3(0.0, -py.position.y, -operator_stand_back_m)
		py.add_child(operator_stand)
	else:
		operator_stand.position = Vector3(0.0, 0.0, -operator_stand_back_m)
		add_child(operator_stand)


func _process(dt: float) -> void:
	if auto_step:
		step(dt)


# ---------------------------------------------------------------------------
# 4. PC & NPC Manning, Dismounting, Aiming & Prompt Helpers
# ---------------------------------------------------------------------------

func is_manned() -> bool:
	if _operator_node != null and not is_instance_valid(_operator_node):
		_clear_operator_refs()
	return _operator_node != null


func is_player_manned() -> bool:
	return is_manned() and _operator_is_player


func get_operator() -> Node3D:
	return _operator_node if is_manned() else null


func get_operator_stats() -> KCombatStats:
	return _operator_stats if is_manned() else null


func get_operator_brain() -> KCombatBrain:
	return _operator_brain if is_manned() else null


func get_operator_side() -> String:
	return _operator_side if is_manned() else ""


func interact_prompt(actor_node: Node3D = null) -> String:
	if not is_manned():
		return "Man Pneumatic Gate-Gun"
	if actor_node != null and actor_node == _operator_node:
		return "Leave Pneumatic Gate-Gun"
	return "Turret Occupied"


func can_interact(actor_node: Node3D) -> bool:
	if actor_node == null or not is_instance_valid(actor_node):
		return false
	if is_manned() and actor_node != _operator_node:
		return false
	return _world_pos(actor_node).distance_to(_world_pos(self)) <= interact_radius_m


func operator_stand_world_pos() -> Vector3:
	_ensure_operator_stand()
	var p := _world_xform(operator_stand).origin
	if ground_y.is_valid():
		p.y = float(ground_y.call(p.x, p.z))
	else:
		p.y = _world_xform(self).origin.y
	return p


func operator_stand_world_yaw() -> float:
	var py: Node3D = rig.get("pivot_yaw", null) as Node3D
	var xf := _world_xform(py) if py != null else _world_xform(self)
	var fwd := xf.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 1e-6:
		return 0.0
	return atan2(fwd.x, fwd.z)


func muzzle_world_pos() -> Vector3:
	var mz: Node3D = rig.get("muzzle_socket", null) as Node3D
	if mz != null:
		return _world_xform(mz).origin
	var pb: Node3D = rig.get("pivot_recoil_barrel", null) as Node3D
	if pb != null:
		return _world_xform(pb) * Vector3(0.0, 0.216, 0.747)
	return _world_xform(self) * Vector3(0.0, 1.15, 0.75)


func aim_world_dir() -> Vector3:
	# Pure aimed barrel direction (independent of transient fire_shot recoil climb!)
	var cp := cos(aim_pitch)
	var local_dir := Vector3(sin(aim_yaw) * cp, sin(aim_pitch), cos(aim_yaw) * cp)
	var world_dir := _world_xform(self).basis * local_dir
	return world_dir.normalized() if world_dir.length_squared() > 1e-6 else Vector3(0.0, 0.0, 1.0)


func man_turret(
	op_node: Node3D,
	op_stats: KCombatStats = null,
	op_brain: KCombatBrain = null,
	op_side: String = "party",
	op_is_player: bool = false
) -> bool:
	if op_node == null or not is_instance_valid(op_node):
		return false
	if is_manned() and _operator_node != op_node:
		return false
	var st := op_stats
	if st == null and op_brain != null:
		st = op_brain.stats
	if st == null:
		st = KCombatStats.new("human")
	if st.is_incapacitated():
		return false

	_operator_node = op_node
	_operator_stats = st
	_operator_brain = op_brain
	_operator_side = op_side if op_side != "" else "party"
	_operator_is_player = op_is_player
	_npc_tracked_node = null

	if "slaved" in op_node:
		_operator_prev_slaved = op_node.get("slaved")
		op_node.set("slaved", true)
	else:
		_operator_prev_slaved = null

	op_node.set_meta("manning_turret", self)
	sync_operator_pose()
	operator_mounted.emit(self, op_node, op_is_player)
	return true


func dismount_turret() -> Node3D:
	if not is_manned():
		return null
	var prev := _operator_node
	if is_instance_valid(prev):
		if prev.has_meta("manning_turret"):
			prev.remove_meta("manning_turret")
		if _operator_prev_slaved != null and "slaved" in prev:
			prev.set("slaved", _operator_prev_slaved)
	_clear_operator_refs()
	operator_dismounted.emit(self, prev)
	return prev


func _clear_operator_refs() -> void:
	_operator_node = null
	_operator_stats = null
	_operator_brain = null
	_operator_side = "party"
	_operator_is_player = false
	_operator_prev_slaved = null
	_npc_tracked_node = null


func sync_operator_pose() -> void:
	if not is_manned():
		return
	var p := operator_stand_world_pos()
	var y_ang := operator_stand_world_yaw()
	if _operator_node.is_inside_tree():
		_operator_node.global_position = p
	else:
		_operator_node.position = p
	_operator_node.rotation = Vector3(0.0, y_ang, 0.0)
	if "yaw" in _operator_node:
		_operator_node.set("yaw", y_ang)
	if _operator_node.has_method("sync_holder"):
		_operator_node.call("sync_holder")


func _clamp_yaw(raw_yaw: float) -> float:
	var w := wrapf(raw_yaw, -PI, PI)
	if (yaw_max_rad - yaw_min_rad) >= TAU - 1e-3:
		return w
	return clampf(w, yaw_min_rad, yaw_max_rad)


func _is_yaw_in_limits(raw_yaw: float) -> bool:
	if (yaw_max_rad - yaw_min_rad) >= TAU - 1e-3:
		return true
	var w := wrapf(raw_yaw, -PI, PI)
	return w >= yaw_min_rad - 1e-4 and w <= yaw_max_rad + 1e-4


func set_aim(local_yaw_rad: float, pitch_rad: float) -> void:
	aim_yaw = _clamp_yaw(local_yaw_rad)
	aim_pitch = clampf(pitch_rad, pitch_min_rad, pitch_max_rad)
	var mp := _meshy_props()
	if mp != null and not rig.is_empty():
		if _in_fire_cycle:
			# Update yaw & stored aim_pitch without canceling active fire_shot recoil animation
			var py: Node3D = rig.get("pivot_yaw", null) as Node3D
			if py != null:
				py.rotation.y = aim_yaw
			rig["aim_yaw"] = aim_yaw
			rig["aim_pitch"] = aim_pitch
		else:
			mp.call("set_gategun_aim", rig, aim_yaw, aim_pitch)
	else:
		var py: Node3D = rig.get("pivot_yaw", null) as Node3D
		var pp: Node3D = rig.get("pivot_pitch", null) as Node3D
		if py != null:
			py.rotation.y = aim_yaw
		if pp != null:
			pp.rotation.x = -aim_pitch
		rig["aim_yaw"] = aim_yaw
		rig["aim_pitch"] = aim_pitch
	sync_operator_pose()


func aim_delta(dyaw_rad: float, dpitch_rad: float) -> void:
	set_aim(aim_yaw + dyaw_rad, aim_pitch + dpitch_rad)


func _world_dir_to_local_aim(world_dir: Vector3) -> Vector2:
	var local_dir := (_world_xform(self).basis.inverse() * world_dir).normalized()
	var ly := atan2(local_dir.x, local_dir.z)
	var lp := asin(clampf(local_dir.y, -1.0, 1.0))
	return Vector2(ly, lp)


func aim_at_world(world_pt: Vector3, target_vel: Vector3 = Vector3.ZERO) -> Dictionary:
	var sol := solve_ballistic_pitch(muzzle_world_pos(), world_pt, target_vel, HARPOON_SPEED_MPS, HARPOON_GRAVITY)
	var local_aim := _world_dir_to_local_aim(sol["dir"] as Vector3)
	var in_yaw := _is_yaw_in_limits(local_aim.x)
	set_aim(local_aim.x, float(sol["pitch_rad"]))
	sol["local_yaw_rad"] = aim_yaw
	sol["raw_local_yaw_rad"] = local_aim.x
	sol["in_yaw_limits"] = in_yaw
	sol["in_arc"] = in_yaw and bool(sol["in_pitch_limits"])
	return sol


func is_ready() -> bool:
	return _cooldown_remaining <= 1e-5


func reload_fraction() -> float:
	return 1.0 - clampf(_cooldown_remaining / RELOAD_SEC, 0.0, 1.0)


func get_aim_hud(target_dict: Dictionary = {}) -> Dictionary:
	var st := _operator_stats
	var tgt := _normalize_target(target_dict) if not target_dict.is_empty() else {}
	var dist_m := HARPOON_RANGE_M * 0.5
	var tgt_stats: KCombatStats = null
	var aim_k := 1.0
	if not tgt.is_empty():
		var aim_pt := _target_aim_point(tgt)
		dist_m = muzzle_world_pos().distance_to(aim_pt)
		tgt_stats = tgt.get("stats", null) as KCombatStats
		aim_k = float(tgt.get("aim_k", 1.0))
	var hit_p := compute_hit_chance(st, tgt_stats, dist_m, aim_k)
	var spread_r := compute_spread_rad(st, dist_m)
	return {
		"manned": is_manned(),
		"is_player": _operator_is_player,
		"yaw_deg": rad_to_deg(aim_yaw),
		"pitch_deg": rad_to_deg(aim_pitch),
		"ready": is_ready(),
		"cooldown_s": _cooldown_remaining,
		"reload_frac": reload_fraction(),
		"hit_chance": hit_p,
		"hit_chance_pct": roundi(hit_p * 100.0),
		"spread_deg": rad_to_deg(spread_r),
		"range_m": dist_m,
		"effective_range_m": effective_sighting_range(st),
		"ranged": st.ranged if st != null else 0.0,
		"perception": st.perception if st != null else 0.0,
		"dexterity": st.dexterity if st != null else 0.0,
		"active_harpoons": active_projectiles.size(),
		"shots_fired": shots_fired,
		"hits_landed": hits_landed,
	}


# ---------------------------------------------------------------------------
# 5. Target Normalization & NPC Turret Gunner AI
# ---------------------------------------------------------------------------

static func _normalize_target(entry: Variant) -> Dictionary:
	if entry == null:
		return {}
	if entry is Dictionary:
		var d := entry as Dictionary
		var n: Node3D = d.get("node", d.get("body", d.get("actor", null))) as Node3D
		var br: KCombatBrain = d.get("brain", null) as KCombatBrain
		var st: KCombatStats = d.get("stats", null) as KCombatStats
		if st == null and br != null:
			st = br.stats
		if n == null and br != null:
			n = br.actor_3d
		if n == null or not is_instance_valid(n):
			return {}
		return {
			"node": n,
			"stats": st,
			"brain": br,
			"vel": d.get("vel", Vector3.ZERO) as Vector3,
			"side": String(d.get("side", "")),
			"radius": maxf(0.18, float(d.get("radius", 0.42))),
			"height": maxf(0.60, float(d.get("height", 1.78))),
			"aim_k": float(d.get("aim_k", 1.0)),
			"force_hit": bool(d.get("force_hit", false)),
			"force_miss": bool(d.get("force_miss", false)),
		}
	if entry is KCombatStalker:
		var sk := entry as KCombatStalker
		if not is_instance_valid(sk) or sk.phase == KCombatStalker.AmbushPhase.BURIED:
			return {}
		return {
			"node": sk,
			"stats": sk.brain.stats if sk.brain != null else null,
			"brain": sk.brain,
			"vel": Vector3.ZERO,
			"side": "foe",
			"radius": 0.52,
			"height": 1.95,
			"aim_k": 1.0,
			"force_hit": false,
			"force_miss": false,
		}
	if entry is KMechBody:
		var mb := entry as KMechBody
		if not is_instance_valid(mb):
			return {}
		var br_m: KCombatBrain = mb.mech.brain if mb.mech != null else null
		return {
			"node": mb,
			"stats": br_m.stats if br_m != null else null,
			"brain": br_m,
			"vel": Vector3.ZERO,
			"side": "foe",
			"radius": 0.52,
			"height": 1.95,
			"aim_k": 1.0,
			"force_hit": false,
			"force_miss": false,
		}
	if entry is KFightBody:
		var fb := entry as KFightBody
		if not is_instance_valid(fb):
			return {}
		return {
			"node": fb,
			"stats": fb.get_meta("combat_stats", null) as KCombatStats,
			"brain": fb.get_meta("combat_brain", null) as KCombatBrain,
			"vel": Vector3.ZERO,
			"side": String(fb.get_meta("combat_side", "")),
			"radius": 0.42,
			"height": 1.78,
			"aim_k": 1.0,
			"force_hit": false,
			"force_miss": false,
		}
	if entry is KCombatBrain:
		var kb := entry as KCombatBrain
		if not is_instance_valid(kb) or kb.actor_3d == null or not is_instance_valid(kb.actor_3d):
			return {}
		return {
			"node": kb.actor_3d,
			"stats": kb.stats,
			"brain": kb,
			"vel": Vector3.ZERO,
			"side": String(kb.get_meta("combat_side", "")),
			"radius": 0.42,
			"height": 1.78,
			"aim_k": 1.0,
			"force_hit": false,
			"force_miss": false,
		}
	if entry is Node3D:
		var nd := entry as Node3D
		if not is_instance_valid(nd):
			return {}
		return {
			"node": nd,
			"stats": nd.get_meta("combat_stats", null) as KCombatStats,
			"brain": nd.get_meta("combat_brain", null) as KCombatBrain,
			"vel": Vector3.ZERO,
			"side": String(nd.get_meta("combat_side", "")),
			"radius": 0.42,
			"height": 1.78,
			"aim_k": 1.0,
			"force_hit": false,
			"force_miss": false,
		}
	return {}


static func _target_aim_point(tgt: Dictionary) -> Vector3:
	var n: Node3D = tgt["node"] as Node3D
	var h := float(tgt.get("height", 1.78))
	return _world_pos(n) + Vector3(0.0, h * 0.68, 0.0)


func _is_hostile_target(tgt: Dictionary) -> bool:
	if tgt.is_empty():
		return false
	var n: Node3D = tgt["node"] as Node3D
	if n == null or not is_instance_valid(n) or n == _operator_node:
		return false
	var st: KCombatStats = tgt.get("stats", null) as KCombatStats
	if st != null and st.is_incapacitated():
		return false
	var s := String(tgt.get("side", ""))
	if s != "" and _operator_side != "" and s == _operator_side:
		return false
	return true


func _line_clear_of_solids(a: Vector3, b: Vector3, solids: Variant) -> bool:
	if solids == null or not solids.has_method("segment_hit"):
		return true
	var frac := float(solids.call("segment_hit", a, b, 0.02))
	return frac < 0.0


func step_npc_gunner(dt: float, enemies: Array, clock_s: float = 0.0, solids: Variant = null) -> Dictionary:
	if not is_manned():
		return {"active": false, "reason": "unmanned", "has_target": false, "fired": false}
	if _operator_stats != null and _operator_stats.is_incapacitated():
		dismount_turret()
		return {"active": false, "reason": "incapacitated", "has_target": false, "fired": false}

	var detect_range := npc_detection_range(_operator_stats)
	var mpos := muzzle_world_pos()
	var best_tgt := {}
	var best_sol := {}
	var best_local := Vector2.ZERO
	var best_score := -INF

	for raw in enemies:
		var tgt := _normalize_target(raw)
		if not _is_hostile_target(tgt):
			continue
		var aim_pt := _target_aim_point(tgt)
		var dist := mpos.distance_to(aim_pt)
		if dist < 1.2 or dist > detect_range:
			continue
		if not _line_clear_of_solids(mpos, aim_pt, solids):
			continue
		var sol := solve_ballistic_pitch(mpos, aim_pt, tgt["vel"] as Vector3, HARPOON_SPEED_MPS, HARPOON_GRAVITY)
		if not bool(sol["reachable"]) or not bool(sol["in_pitch_limits"]):
			continue
		var local_aim := _world_dir_to_local_aim(sol["dir"] as Vector3)
		if not _is_yaw_in_limits(local_aim.x):
			continue

		var hit_p := compute_hit_chance(_operator_stats, tgt.get("stats", null) as KCombatStats, dist, float(tgt.get("aim_k", 1.0)))
		var ang_err := absf(angle_difference(aim_yaw, local_aim.x)) + absf(aim_pitch - float(sol["pitch_rad"]))
		var score := hit_p * 1.6 + (1.0 - clampf(dist / maxf(detect_range, 1.0), 0.0, 1.0)) * 0.9 - ang_err * 0.25
		if _npc_tracked_node != null and tgt["node"] == _npc_tracked_node:
			score += 0.22
		if score > best_score:
			best_score = score
			best_tgt = tgt
			best_sol = sol
			best_local = local_aim

	if best_tgt.is_empty():
		_npc_tracked_node = null
		return {
			"active": true,
			"has_target": false,
			"fired": false,
			"detect_range_m": detect_range,
		}

	_npc_tracked_node = best_tgt["node"] as Node3D
	var want_yaw := _clamp_yaw(best_local.x)
	var want_pitch := clampf(float(best_sol["pitch_rad"]), pitch_min_rad, pitch_max_rad)
	var max_step := slew_rate_rps * maxf(dt, 0.0)

	var dy := angle_difference(aim_yaw, want_yaw)
	var next_yaw := aim_yaw + clampf(dy, -max_step, max_step)
	var dp := want_pitch - aim_pitch
	var next_pitch := aim_pitch + clampf(dp, -max_step, max_step)
	set_aim(next_yaw, next_pitch)

	var rem_yaw := absf(angle_difference(aim_yaw, want_yaw))
	var rem_pitch := absf(aim_pitch - want_pitch)
	var aligned := (rem_yaw <= fire_align_rad and rem_pitch <= fire_align_rad)

	var fire_res := {}
	var did_fire := false
	if aligned and is_ready():
		fire_res = fire(best_tgt, clock_s, solids)
		did_fire = bool(fire_res.get("ok", false))

	return {
		"active": true,
		"has_target": true,
		"target": best_tgt["node"],
		"aligned": aligned,
		"fired": did_fire,
		"fire_result": fire_res,
		"yaw_err_deg": rad_to_deg(rem_yaw),
		"pitch_err_deg": rad_to_deg(rem_pitch),
		"detect_range_m": detect_range,
	}


# ---------------------------------------------------------------------------
# 6. Firing & Flying Barbed Harpoon Projectiles
# ---------------------------------------------------------------------------

func _operator_id() -> String:
	if _operator_brain != null and _operator_brain.fighter_id != "":
		return _operator_brain.fighter_id
	if _operator_node != null and is_instance_valid(_operator_node):
		return String(_operator_node.name)
	return "gunner"


func _resolve_projectile_parent() -> Node3D:
	if projectile_parent != null and is_instance_valid(projectile_parent):
		return projectile_parent
	var p := get_parent()
	if p != null and p is Node3D:
		return p as Node3D
	return self


static func _apply_angular_offset(dir: Vector3, yaw_off: float, pitch_off: float) -> Vector3:
	var b := _basis_along_z(dir)
	var cy := cos(yaw_off)
	var sy := sin(yaw_off)
	var cp := cos(pitch_off)
	var sp := sin(pitch_off)
	# Local vector deviated by yaw_off (around Y) and pitch_off (around X)
	var local_v := Vector3(sy * cp, sp, cy * cp)
	return (b * local_v).normalized()


func fire(target_hint: Dictionary = {}, clock_s: float = 0.0, solids: Variant = null) -> Dictionary:
	if not is_manned():
		return {"ok": false, "reason": "unmanned"}
	if not is_ready():
		return {"ok": false, "reason": "reloading", "cooldown_s": _cooldown_remaining}

	shots_fired += 1
	if clock_s > _sim_clock_s:
		_sim_clock_s = clock_s
	var mpos := muzzle_world_pos()
	var base_dir := aim_world_dir()
	var who_key := "%s:%s" % [turret_id, _operator_id()]
	var roll_val := KCombatArms.roll(who_key, clock_s + float(shots_fired) * 0.05, shots_fired * 37 + 11)
	var u_az := KCombatArms.roll(who_key, clock_s + float(shots_fired) * 0.05, shots_fired * 53 + 19)
	var u_el := KCombatArms.roll(who_key, clock_s + float(shots_fired) * 0.05, shots_fired * 71 + 29)

	var tgt := _normalize_target(target_hint) if not target_hint.is_empty() else {}
	var tgt_node: Node3D = tgt.get("node", null) as Node3D
	var hit_p := compute_hit_chance(_operator_stats, null, HARPOON_RANGE_M * 0.5, 1.0)
	var spread_rad := compute_spread_rad(_operator_stats, HARPOON_RANGE_M * 0.5)
	var will_hit := true
	var launch_dir := base_dir

	if not tgt.is_empty():
		var aim_pt := _target_aim_point(tgt)
		var dist_m := mpos.distance_to(aim_pt)
		var tgt_stats: KCombatStats = tgt.get("stats", null) as KCombatStats
		var aim_k := float(tgt.get("aim_k", 1.0))
		hit_p = compute_hit_chance(_operator_stats, tgt_stats, dist_m, aim_k)
		spread_rad = compute_spread_rad(_operator_stats, dist_m)

		if bool(tgt.get("force_hit", false)):
			will_hit = true
		elif bool(tgt.get("force_miss", false)):
			will_hit = false
		else:
			will_hit = (roll_val < hit_p)

		var sol := solve_ballistic_pitch(mpos, aim_pt, tgt["vel"] as Vector3, HARPOON_SPEED_MPS, HARPOON_GRAVITY)
		var ideal_dir: Vector3 = sol["dir"] as Vector3
		var aim_ang := acos(clampf(base_dir.dot(ideal_dir), -1.0, 1.0))
		var tgt_r := float(tgt.get("radius", 0.42))

		if aim_ang <= deg_to_rad(15.0):
			if will_hit:
				# Clean ballistic trajectory with tiny natural sub-silhouette dispersion
				var max_sub_ang := minf(spread_rad * 0.25, atan2(tgt_r * 0.45, maxf(dist_m, 2.0)))
				var j_az := (u_az * 2.0 - 1.0) * max_sub_ang
				var j_el := (u_el * 2.0 - 1.0) * max_sub_ang * 0.85
				launch_dir = _apply_angular_offset(ideal_dir, j_az, j_el)
			else:
				# Skill + Perception scaled angular miss outside target silhouette so harpoon
				# visibly streaks past and embeds in ground or wall behind the target!
				var clear_ang := atan2(tgt_r + 0.42, maxf(dist_m, 2.0))
				var miss_mag := maxf(spread_rad * (0.85 + 0.55 * u_el), clear_ang)
				var side_sign := 1.0 if u_az >= 0.5 else -1.0
				var el_off := (u_el * 2.0 - 1.0) * minf(spread_rad * 0.45, 0.035)
				launch_dir = _apply_angular_offset(ideal_dir, side_sign * miss_mag, el_off)
		else:
			# Barrel deliberately pointed away from hint: respect barrel aim + natural spread
			var j_az := (u_az * 2.0 - 1.0) * spread_rad
			var j_el := (u_el * 2.0 - 1.0) * spread_rad * 0.65
			launch_dir = _apply_angular_offset(base_dir, j_az, j_el)
	else:
		# Free-fire PC shot along barrel axis with skill+perception ballistic spread
		var j_az := (u_az * 2.0 - 1.0) * spread_rad * 0.55
		var j_el := (u_el * 2.0 - 1.0) * spread_rad * 0.45
		launch_dir = _apply_angular_offset(base_dir, j_az, j_el)

	# Trigger articulated Gate-Gun firing animation (barrel recoil -0.14 m, +5 deg climb,
	# compressed-air muzzle shock rings, cyan flask surge, winch reload) and hide internal
	# `Pivot_Harpoon` while the launched harpoon is in flight (until t >= 0.92 s reload!).
	var mp := _meshy_props()
	if mp != null and not rig.is_empty():
		mp.call("fire_gategun", rig)
		var ctrl: Node = rig.get("controller", null) as Node
		if ctrl != null:
			ctrl.set_process(false)
	var ph: Node3D = rig.get("pivot_harpoon", null) as Node3D
	if ph != null:
		ph.visible = false

	_cooldown_remaining = RELOAD_SEC
	_fire_elapsed = 0.0
	_in_fire_cycle = true

	var h_node := _build_harpoon_visual("HarpoonFlight_%d" % shots_fired, layer_mask)
	var p_parent := _resolve_projectile_parent()
	p_parent.add_child(h_node)
	var spawn_xf := Transform3D(_basis_along_z(launch_dir), mpos)
	if h_node.is_inside_tree():
		h_node.global_transform = spawn_xf
	else:
		h_node.transform = _world_xform(p_parent).affine_inverse() * spawn_xf

	var proj := {
		"id": shots_fired,
		"node": h_node,
		"pos": mpos,
		"prev_pos": mpos,
		"vel": launch_dir * HARPOON_SPEED_MPS,
		"dist_traveled": 0.0,
		"age_s": 0.0,
		"operator_node": _operator_node,
		"operator_stats": _operator_stats,
		"operator_brain": _operator_brain,
		"operator_side": _operator_side,
		"target_node": tgt_node,
		"hit_chance": hit_p,
		"hit_roll": roll_val,
		"rolled_hit": will_hit,
		"spread_rad": spread_rad,
		"solids_hint": solids,
		"active": true,
	}
	active_projectiles.append(proj)
	harpoon_fired.emit(self, proj)

	return {
		"ok": true,
		"projectile": proj,
		"hit_chance": hit_p,
		"hit_roll": roll_val,
		"rolled_hit": will_hit,
		"spread_rad": spread_rad,
		"muzzle_pos": mpos,
		"velocity": proj["vel"],
	}


# ---------------------------------------------------------------------------
# 7. Per-Tick Simulation: Recoil/VFX, Ballistic Flight, Impact & Lodging
# ---------------------------------------------------------------------------

func step(dt: float, targets: Array = [], solids: Variant = null, game_hours: float = NAN) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if dt <= 0.0:
		return events

	_sim_clock_s += dt
	if not is_nan(game_hours):
		_sim_game_hours = game_hours

	if _cooldown_remaining > 0.0:
		_cooldown_remaining = maxf(0.0, _cooldown_remaining - dt)

	_step_fire_cycle(dt)
	_step_quiver(dt)

	if not active_projectiles.is_empty():
		var norm_targets: Array[Dictionary] = []
		for raw in targets:
			var t := _normalize_target(raw)
			if not t.is_empty():
				norm_targets.append(t)

		for i in range(active_projectiles.size() - 1, -1, -1):
			var proj: Dictionary = active_projectiles[i]
			if not bool(proj.get("active", false)):
				active_projectiles.remove_at(i)
				continue
			var ev := _step_projectile(proj, dt, norm_targets, solids if solids != null else proj.get("solids_hint", null))
			if not ev.is_empty():
				events.append(ev)
			if not bool(proj.get("active", false)):
				active_projectiles.remove_at(i)

	KLodgedProjectiles.tick(_sim_clock_s, _sim_game_hours)
	for wi in range(world_lodged_harpoons.size() - 1, -1, -1):
		if not is_instance_valid(world_lodged_harpoons[wi]):
			world_lodged_harpoons.remove_at(wi)

	return events


func _step_fire_cycle(dt: float) -> void:
	if not _in_fire_cycle:
		return
	_fire_elapsed += dt
	var ap: AnimationPlayer = rig.get("anim_player", null) as AnimationPlayer
	var ph: Node3D = rig.get("pivot_harpoon", null) as Node3D
	var mp := _meshy_props()

	if _fire_elapsed >= RELOAD_SEC:
		_in_fire_cycle = false
		if ph != null:
			ph.visible = true
		if ap != null and ap.has_animation("fire_shot"):
			ap.stop()
		if mp != null and not rig.is_empty():
			mp.call("update_gategun_vfx", rig, -1.0)
			mp.call("set_gategun_aim", rig, aim_yaw, aim_pitch)
		var pb: Node3D = rig.get("pivot_recoil_barrel", null) as Node3D
		if pb != null:
			pb.position = Vector3.ZERO
		if ph != null:
			ph.position = Vector3.ZERO
		return

	# Hide turret's internal harpoon during projectile flight; reveal once winch reload starts!
	if ph != null:
		ph.visible = (_fire_elapsed >= HARPOON_RELOAD_SHOW_SEC)

	var anim_t := minf(_fire_elapsed + 0.11, RELOAD_SEC)
	if ap != null and ap.has_animation("fire_shot"):
		if ap.current_animation != "fire_shot":
			ap.play("fire_shot")
		ap.seek(anim_t, true)
		var pp: Node3D = rig.get("pivot_pitch", null) as Node3D
		if pp != null and absf(aim_pitch) > 1e-4:
			pp.rotation.x += -aim_pitch

	if mp != null and not rig.is_empty():
		mp.call("update_gategun_vfx", rig, anim_t)


func _step_quiver(dt: float) -> void:
	for i in range(_quiver_entries.size() - 1, -1, -1):
		var q: Dictionary = _quiver_entries[i]
		var n: Node3D = q["node"] as Node3D
		if n == null or not is_instance_valid(n):
			_quiver_entries.remove_at(i)
			continue
		var t := float(q["t"]) + dt
		var dur := float(q["dur"])
		q["t"] = t
		var base_b: Basis = q["base_basis"] as Basis
		if t >= dur:
			n.transform = Transform3D(base_b, n.transform.origin)
			_quiver_entries.remove_at(i)
		else:
			var env := (1.0 - t / dur)
			var ang := sin(t * 58.0) * 0.035 * env * env
			n.transform = Transform3D(base_b * Basis(Vector3.RIGHT, ang), n.transform.origin)


func _step_projectile(proj: Dictionary, dt: float, norm_targets: Array[Dictionary], solids: Variant) -> Dictionary:
	var p0: Vector3 = proj["pos"] as Vector3
	var v0: Vector3 = proj["vel"] as Vector3
	var v1 := v0 + Vector3(0.0, -HARPOON_GRAVITY * dt, 0.0)
	var p1 := p0 + v0 * dt + Vector3(0.0, -0.5 * HARPOON_GRAVITY * dt * dt, 0.0)

	proj["prev_pos"] = p0
	proj["age_s"] = float(proj["age_s"]) + dt
	var step_len := p0.distance_to(p1)

	# 1. Check earliest swept intersection against enemies, solids (walls/buildings), and terrain
	var best_t := 2.0
	var hit_kind := ""
	var hit_target := {}
	var hit_pos := p1
	var hit_normal := Vector3.UP

	var op_node: Node3D = proj.get("operator_node", null) as Node3D
	var op_side := String(proj.get("operator_side", ""))

	for tgt in norm_targets:
		var tn: Node3D = tgt["node"] as Node3D
		if tn == null or not is_instance_valid(tn) or tn == op_node:
			continue
		var st: KCombatStats = tgt.get("stats", null) as KCombatStats
		if st != null and st.is_incapacitated():
			continue
		var tside := String(tgt.get("side", ""))
		if tside != "" and op_side != "" and tside == op_side:
			continue

		var feet := _world_pos(tn)
		var r := float(tgt.get("radius", 0.42))
		var h := float(tgt.get("height", 1.78))
		var hit_t := _segment_cylinder_hit(p0, p1, feet, r, h)
		if hit_t >= 0.0 and hit_t < best_t:
			best_t = hit_t
			hit_kind = "target"
			hit_target = tgt
			hit_pos = p0.lerp(p1, hit_t)
			var rad_out := Vector3(hit_pos.x - feet.x, 0.0, hit_pos.z - feet.z)
			hit_normal = rad_out.normalized() if rad_out.length_squared() > 1e-5 else -v0.normalized()

	# Check KTownSolids (or any object implementing segment_hit(a, b, pad) -> float)
	if solids != null and solids.has_method("segment_hit"):
		var s_t := float(solids.call("segment_hit", p0, p1, 0.02))
		if s_t >= 0.0 and s_t <= 1.0 and s_t < best_t:
			best_t = s_t
			hit_kind = "wall"
			hit_pos = p0.lerp(p1, s_t)
			var hdir := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
			hit_normal = -hdir.normalized() if hdir.length_squared() > 1e-5 else Vector3.BACK

	# Check ground plane / height callback
	var gy0 := float(ground_y.call(p0.x, p0.z)) if ground_y.is_valid() else default_ground_y
	var gy1 := float(ground_y.call(p1.x, p1.z)) if ground_y.is_valid() else default_ground_y
	if p1.y <= gy1:
		var denom := (p0.y - gy0) - (p1.y - gy1)
		var g_t := clampf((p0.y - gy0) / denom, 0.0, 1.0) if absf(denom) > 1e-5 else 1.0
		if g_t < best_t:
			best_t = g_t
			hit_kind = "ground"
			hit_pos = p0.lerp(p1, g_t)
			hit_pos.y = float(ground_y.call(hit_pos.x, hit_pos.z)) if ground_y.is_valid() else default_ground_y
			hit_normal = Vector3.UP

	# 2. Resolve impact or continue flight
	if hit_kind == "target":
		var impact_vel := v0.lerp(v1, best_t)
		proj["pos"] = hit_pos
		proj["vel"] = impact_vel
		proj["active"] = false
		return _resolve_target_impact(proj, hit_target, hit_pos, impact_vel)

	if hit_kind == "wall" or hit_kind == "ground":
		var impact_vel := v0.lerp(v1, best_t)
		proj["pos"] = hit_pos
		proj["vel"] = impact_vel
		proj["active"] = false
		return _resolve_world_impact(proj, hit_pos, hit_normal, impact_vel, hit_kind)

	# Continue ballistic flight
	proj["pos"] = p1
	proj["vel"] = v1
	proj["dist_traveled"] = float(proj["dist_traveled"]) + step_len

	var h_node: Node3D = proj.get("node", null) as Node3D
	if h_node != null and is_instance_valid(h_node):
		var xf := Transform3D(_basis_along_z(v1), p1)
		if h_node.is_inside_tree():
			h_node.global_transform = xf
		else:
			var par := h_node.get_parent() as Node3D
			h_node.transform = (_world_xform(par).affine_inverse() * xf) if par != null else xf

	if float(proj["dist_traveled"]) >= HARPOON_MAX_FLIGHT_M or float(proj["age_s"]) >= HARPOON_MAX_FLIGHT_S:
		proj["active"] = false
		if h_node != null and is_instance_valid(h_node):
			if h_node.get_parent() != null:
				h_node.get_parent().remove_child(h_node)
			h_node.free()
		return {"kind": "expired", "projectile_id": int(proj["id"]), "pos": p1}

	return {}


static func _segment_cylinder_hit(p0: Vector3, p1: Vector3, feet: Vector3, radius: float, height: float) -> float:
	# Swept segment p0 -> p1 against vertical cylinder centered at feet.xz, y in [feet.y, feet.y + height]
	var d := p1 - p0
	var ox := p0.x - feet.x
	var oz := p0.z - feet.z
	var a := d.x * d.x + d.z * d.z
	var r2 := radius * radius

	var t_enter := 0.0
	var t_exit := 1.0
	if a < 1e-9:
		if ox * ox + oz * oz > r2:
			return -1.0
	else:
		var b := 2.0 * (ox * d.x + oz * d.z)
		var c := ox * ox + oz * oz - r2
		var disc := b * b - 4.0 * a * c
		if disc < 0.0:
			return -1.0
		var sq := sqrt(disc)
		t_enter = (-b - sq) / (2.0 * a)
		t_exit = (-b + sq) / (2.0 * a)
		if t_exit < 0.0 or t_enter > 1.0:
			return -1.0

	var y_lo := feet.y
	var y_hi := feet.y + height
	var ty0 := 0.0
	var ty1 := 1.0
	if absf(d.y) < 1e-9:
		if p0.y < y_lo or p0.y > y_hi:
			return -1.0
	else:
		var ya := (y_lo - p0.y) / d.y
		var yb := (y_hi - p0.y) / d.y
		ty0 = minf(ya, yb)
		ty1 = maxf(ya, yb)

	var t0 := maxf(0.0, maxf(t_enter, ty0))
	var t1 := minf(1.0, minf(t_exit, ty1))
	if t0 <= t1:
		return t0
	return -1.0


static func _pick_hit_zone(target_node: Node3D, impact_pos: Vector3, radius: float, height: float) -> String:
	var feet := _world_pos(target_node)
	var rel_y := impact_pos.y - feet.y
	var frac_y := clampf(rel_y / maxf(height, 0.5), 0.0, 1.0)

	# In Godot +Z forward / +Y up character frame, +X (basis.x) is character LEFT, -X is character RIGHT
	var left_axis := _world_xform(target_node).basis.x
	left_axis.y = 0.0
	if left_axis.length_squared() > 1e-6:
		left_axis = left_axis.normalized()
	else:
		left_axis = Vector3.RIGHT
	var lat := (impact_pos - feet).dot(left_axis)

	if frac_y >= 0.84:
		return "head"
	if frac_y >= 0.56:
		if lat > radius * 0.62:
			return "left_arm"
		if lat < -radius * 0.62:
			return "right_arm"
		return "chest"
	if frac_y >= 0.40:
		return "stomach"
	return "left_leg" if lat >= 0.0 else "right_leg"


func _resolve_target_impact(proj: Dictionary, tgt: Dictionary, impact_pos: Vector3, impact_vel: Vector3) -> Dictionary:
	hits_landed += 1
	var target_node: Node3D = tgt["node"] as Node3D
	var target_stats: KCombatStats = tgt.get("stats", null) as KCombatStats
	var target_brain: KCombatBrain = tgt.get("brain", null) as KCombatBrain
	var radius := float(tgt.get("radius", 0.42))
	var height := float(tgt.get("height", 1.78))

	var hit_zone := _pick_hit_zone(target_node, impact_pos, radius, height)
	var prof := stalker_harpoon_profile(links)
	var base_dmg := float(prof["base_dmg"])
	var poise_dmg := float(prof["poise_dmg"])
	var dmg_type := String(prof["dmg_type"])
	var armor_pen := float(prof["armor_pen"])

	var limb_report := {}
	var guard_broken := false
	if target_stats != null:
		limb_report = target_stats.apply_limb_damage(hit_zone, base_dmg, dmg_type, true, armor_pen)
		guard_broken = target_stats.apply_block_poise(poise_dmg)

	if target_brain != null and is_instance_valid(target_brain):
		target_brain.enter_stagger("ual_knockback", 0.55)

	# Grant operator ranged + perception XP (and defender toughness XP)
	var op_stats: KCombatStats = proj.get("operator_stats", null) as KCombatStats
	var ranged_xp_delta := 0.0
	var perception_xp_delta := 0.0
	var opp_dodge := target_stats.dodge if target_stats != null else 20.0
	var xp_base := maxf(KCombatStats.use_per_s() * RELOAD_SEC, 0.0005)
	if op_stats != null:
		ranged_xp_delta = op_stats.grant_combat_xp("ranged", 1.2 * xp_base, opp_dodge, 1.0)
		perception_xp_delta = op_stats.grant_combat_xp("perception", 0.8 * xp_base, opp_dodge, 1.0)
	if target_stats != null:
		var atk_ranged := op_stats.ranged if op_stats != null else 40.0
		target_stats.grant_combat_xp("toughness", 0.9 * xp_base, atk_ranged, 1.0)

	# Lodge the 3D barbed harpoon persistently into the struck enemy via KLodgedProjectiles!
	var harpoon_node: Node3D = proj.get("node", null) as Node3D
	var lodged := _lodge_harpoon_in_target(harpoon_node, target_node, target_stats, hit_zone, impact_pos, impact_vel.normalized(), int(proj["id"]))

	var hit_report := {
		"kind": "target_hit",
		"projectile_id": int(proj["id"]),
		"target_node": target_node,
		"zone": hit_zone,
		"base_dmg": base_dmg,
		"poise_dmg": poise_dmg,
		"dmg_type": dmg_type,
		"armor_pen": armor_pen,
		"damage": float(limb_report.get("damage", 0.0)),
		"guard_broken": guard_broken,
		"staggered": (target_brain != null and is_instance_valid(target_brain)),
		"limb_report": limb_report,
		"impact_pos": impact_pos,
		"impact_dir": impact_vel.normalized(),
		"ranged_xp_delta": ranged_xp_delta,
		"perception_xp_delta": perception_xp_delta,
		"lodged_harpoon": lodged,
		"impale_bone": String(lodged.get_meta("impale_bone", "")) if lodged != null else "",
		"hit_chance": float(proj.get("hit_chance", 0.0)),
	}
	harpoon_hit.emit(self, target_node, hit_report, lodged)
	return hit_report


func _resolve_world_impact(proj: Dictionary, impact_pos: Vector3, impact_normal: Vector3, impact_vel: Vector3, surface_kind: String) -> Dictionary:
	var harpoon_node: Node3D = proj.get("node", null) as Node3D
	var lodged := _lodge_harpoon_in_world(harpoon_node, impact_pos, impact_vel.normalized())
	harpoon_lodged_world.emit(self, impact_pos, impact_normal, lodged)
	return {
		"kind": "world_lodged",
		"surface": surface_kind,
		"projectile_id": int(proj["id"]),
		"impact_pos": impact_pos,
		"impact_normal": impact_normal,
		"lodged_harpoon": lodged,
	}


# ---------------------------------------------------------------------------
# 8. Persistent Enemy Impaling & World Lodging (backed by KLodgedProjectiles)
# ---------------------------------------------------------------------------

func _lodge_harpoon_in_target(
	harpoon_node: Node3D,
	target_node: Node3D,
	target_stats: KCombatStats,
	hit_zone: String,
	entry_pos: Vector3,
	flight_dir: Vector3,
	_proj_id: int
) -> Node3D:
	if harpoon_node == null or not is_instance_valid(harpoon_node) or target_node == null or not is_instance_valid(target_node):
		return null
	var rec := KLodgedProjectiles.attach_to_target(
		harpoon_node,
		"harpoon",
		target_node,
		target_stats,
		hit_zone,
		entry_pos,
		flight_dir,
		HARPOON_IMPALE_DEPTH_M,
		_sim_clock_s,
		_sim_game_hours
	)
	if rec.is_empty():
		return null
	harpoon_node.set_meta("impale_protrusion_m", HARPOON_LENGTH_M - HARPOON_IMPALE_DEPTH_M)
	return harpoon_node


func _lodge_harpoon_in_world(harpoon_node: Node3D, impact_pos: Vector3, flight_dir: Vector3) -> Node3D:
	if harpoon_node == null or not is_instance_valid(harpoon_node):
		return null
	var p_parent := _resolve_projectile_parent()
	var rec := KLodgedProjectiles.attach_to_world(
		harpoon_node,
		"harpoon",
		p_parent,
		impact_pos,
		flight_dir,
		HARPOON_WORLD_DEPTH_M,
		_sim_clock_s,
		_sim_game_hours
	)
	if rec.is_empty():
		return null
	_quiver_entries.append({
		"node": harpoon_node,
		"base_basis": harpoon_node.transform.basis,
		"t": 0.0,
		"dur": 0.35,
	})
	for i in range(world_lodged_harpoons.size() - 1, -1, -1):
		if not is_instance_valid(world_lodged_harpoons[i]):
			world_lodged_harpoons.remove_at(i)
	while world_lodged_harpoons.size() >= MAX_WORLD_LODGED:
		var old_w: Node3D = world_lodged_harpoons.pop_front()
		if is_instance_valid(old_w):
			if old_w.get_parent() != null:
				old_w.get_parent().remove_child(old_w)
			old_w.free()
	world_lodged_harpoons.append(harpoon_node)
	return harpoon_node


static func get_stuck_harpoons(target_node: Node) -> Array:
	return KLodgedProjectiles.get_for_target(target_node, "harpoon")


static func clear_stuck_harpoons(target_node: Node) -> void:
	if target_node != null and target_node is Node3D:
		KLodgedProjectiles.on_healed(target_node as Node3D)


# ---------------------------------------------------------------------------
# 9. Procedural 1.0 m Barbed Steel Harpoon Visual (+Z forward, tip +0.50 m, tail -0.50 m)
# ---------------------------------------------------------------------------

static func _build_harpoon_visual(p_name: String = "BarbedHarpoon", p_layers: int = 1) -> Node3D:
	var root := Node3D.new()
	root.name = p_name
	root.set_meta("proj_tip_z", HARPOON_LENGTH_M * 0.5)

	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color(0.68, 0.71, 0.75)
	steel_mat.metallic = 0.94
	steel_mat.roughness = 0.22

	var tip_mat := StandardMaterial3D.new()
	tip_mat.albedo_color = Color(0.82, 0.85, 0.89)
	tip_mat.metallic = 0.96
	tip_mat.roughness = 0.16

	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.20, 0.19, 0.18)
	iron_mat.metallic = 0.86
	iron_mat.roughness = 0.40

	var brass_mat := StandardMaterial3D.new()
	brass_mat.albedo_color = Color(0.76, 0.56, 0.24)
	brass_mat.metallic = 0.92
	brass_mat.roughness = 0.28

	# 1. Machined steel main shaft (z = -0.45 .. +0.34, length 0.79 m)
	var shaft_mi := MeshInstance3D.new()
	shaft_mi.name = "HarpoonShaft"
	var shaft_cyl := CylinderMesh.new()
	shaft_cyl.top_radius = 0.022
	shaft_cyl.bottom_radius = 0.017
	shaft_cyl.height = 0.79
	shaft_cyl.radial_segments = 16
	shaft_mi.mesh = shaft_cyl
	shaft_mi.position = Vector3(0.0, 0.0, -0.055)
	shaft_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	shaft_mi.material_override = steel_mat
	shaft_mi.layers = p_layers
	root.add_child(shaft_mi)

	# 2. Four-faceted armor-piercing bodkin spearhead (z = +0.31 .. +0.50)
	var head_mi := MeshInstance3D.new()
	head_mi.name = "HarpoonSpearhead"
	var head_cone := CylinderMesh.new()
	head_cone.top_radius = 0.002
	head_cone.bottom_radius = 0.044
	head_cone.height = 0.20
	head_cone.radial_segments = 4
	head_mi.mesh = head_cone
	head_mi.position = Vector3(0.0, 0.0, 0.40)
	head_mi.rotation_degrees = Vector3(90.0, 0.0, 45.0)
	head_mi.material_override = tip_mat
	head_mi.layers = p_layers
	root.add_child(head_mi)

	# 3. Recurved twin armor-piercing barbs (swept back along -Z, flared along +-X)
	for side in [-1.0, 1.0]:
		var barb_mi := MeshInstance3D.new()
		barb_mi.name = "HarpoonBarb_%s" % ("L" if side > 0.0 else "R")
		var barb_box := BoxMesh.new()
		barb_box.size = Vector3(0.014, 0.026, 0.19)
		barb_mi.mesh = barb_box
		barb_mi.position = Vector3(side * 0.052, 0.0, 0.245)
		barb_mi.rotation_degrees = Vector3(0.0, -side * 25.0, 0.0)
		barb_mi.material_override = tip_mat
		barb_mi.layers = p_layers
		root.add_child(barb_mi)

	# 4. Dark forged-iron shoulder collar behind barbs (z = +0.16)
	var collar_mi := MeshInstance3D.new()
	collar_mi.name = "BarbCollar"
	var collar_cyl := CylinderMesh.new()
	collar_cyl.top_radius = 0.030
	collar_cyl.bottom_radius = 0.027
	collar_cyl.height = 0.055
	collar_cyl.radial_segments = 16
	collar_mi.mesh = collar_cyl
	collar_mi.position = Vector3(0.0, 0.0, 0.165)
	collar_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	collar_mi.material_override = iron_mat
	collar_mi.layers = p_layers
	root.add_child(collar_mi)

	# 5. Three antique brass pneumatic pressure-cup piston collars along the shaft
	var z_rings: Array[float] = [-0.04, -0.24, -0.36]
	var r_rings: Array[float] = [0.029, 0.028, 0.031]
	for bi in range(3):
		var z_ring: float = z_rings[bi]
		var r_ring: float = r_rings[bi]
		var ring_mi := MeshInstance3D.new()
		ring_mi.name = "BrassPistonCollar_%d" % bi
		var rcyl := CylinderMesh.new()
		rcyl.top_radius = r_ring
		rcyl.bottom_radius = r_ring
		rcyl.height = 0.036
		rcyl.radial_segments = 16
		ring_mi.mesh = rcyl
		ring_mi.position = Vector3(0.0, 0.0, z_ring)
		ring_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		ring_mi.material_override = brass_mat
		ring_mi.layers = p_layers
		root.add_child(ring_mi)

	# 6. Cruciform stabilizing tail vanes (z = -0.38)
	for fi in range(2):
		var fin_mi := MeshInstance3D.new()
		fin_mi.name = "TailFin_%d" % fi
		var fin_box := BoxMesh.new()
		fin_box.size = Vector3(0.115, 0.010, 0.12)
		fin_mi.mesh = fin_box
		fin_mi.position = Vector3(0.0, 0.0, -0.39)
		fin_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0 * float(fi))
		fin_mi.material_override = iron_mat
		fin_mi.layers = p_layers
		root.add_child(fin_mi)

	# 7. Heavy brass rear tether eye ring (z = -0.475)
	var eye_mi := MeshInstance3D.new()
	eye_mi.name = "TetherEyeRing"
	var eye_tor := TorusMesh.new()
	eye_tor.inner_radius = 0.022
	eye_tor.outer_radius = 0.040
	eye_tor.rings = 20
	eye_tor.ring_segments = 12
	eye_mi.mesh = eye_tor
	eye_mi.position = Vector3(0.0, 0.0, -0.475)
	eye_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	eye_mi.material_override = brass_mat
	eye_mi.layers = p_layers
	root.add_child(eye_mi)

	# 8. Translucent compressed-air flight wake streak (hidden automatically on impact/impale!)
	var trail_mi := MeshInstance3D.new()
	trail_mi.name = "FlightTrail"
	var trail_mat := StandardMaterial3D.new()
	trail_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	trail_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	trail_mat.albedo_color = Color(0.74, 0.94, 1.0, 0.42)
	trail_mat.emission_enabled = true
	trail_mat.emission = Color(0.45, 0.88, 1.0)
	trail_mat.emission_energy_multiplier = 1.15
	trail_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var trail_cyl := CylinderMesh.new()
	trail_cyl.top_radius = 0.026
	trail_cyl.bottom_radius = 0.004
	trail_cyl.height = 0.72
	trail_cyl.radial_segments = 10
	trail_mi.mesh = trail_cyl
	trail_mi.position = Vector3(0.0, 0.0, -0.84)
	trail_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	trail_mi.material_override = trail_mat
	trail_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail_mi.layers = p_layers
	root.add_child(trail_mi)

	return root
