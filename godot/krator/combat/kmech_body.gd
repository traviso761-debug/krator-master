class_name KMechBody
extends Node3D
## A machine in a party's fight (krator/party/kparty_combat.gd `enlist_mech`): it carries a KCombatStalker (the Ancients'
## Stalker automaton: plated, an `aidol` with no blood, its own brain and clips) and has the walking parts KCombatAI and
## the fight read from a member (feet, go_to, stop, path, moving, yaw, pace, pose_by ...). It walks the stalker along its
## path, plays its walk or idle clip while its brain is not striking, advances its clips (they run by hand), and steps its
## harpoon reel.
##
##   var b := KMechBody.new().take(KCombatStalker.make("st_blade", combat.director, combat.links), "Stalker", ground_y)
##   party_node.add_child(b); b.position = at; combat.enlist_mech(b, "foe")

const WALK := 2.2
const RUN := 3.6
const RUN_OVER := 6.0
const TURN := 6.0

var pid := ""
var who := ""
var mech: KCombatStalker = null
var fig: Node3D = null              # (no character figure: the fight checks for one)
var ground_y: Callable = Callable()
var pose_by: Callable = Callable()
var path: Array = []
var yaw := 0.0
var moving := false
var manual := false
var slaved := false
var carry_clip := false
var pull_clip := false
var pace := 1.0
var holder: Node3D = null
var _run := false


func take(p_mech: KCombatStalker, p_who: String, p_ground: Callable = Callable()) -> KMechBody:
	mech = p_mech
	who = p_who
	pid = p_who
	name = ("Mech_" + p_who).validate_node_name()
	ground_y = p_ground
	if mech.get_parent() != null:
		mech.get_parent().remove_child(mech)
	add_child(mech)
	mech.position = Vector3.ZERO
	mech.brain.actor_3d = self
	holder = self
	# (it has risen: a machine a fight enlists stands and fights; an ambush host lays it buried itself)
	mech.phase = KCombatStalker.AmbushPhase.ACTIVE
	mech.hud_marker_visible = true
	mech.hide_sand_mound()
	if mech.anim_player != null and mech.anim_player.has_animation("idle"):
		mech.anim_player.play("idle")
	return self


func feet() -> Vector3:
	return global_position if is_inside_tree() else position


func go_to(points: Array, _then: Dictionary = {}) -> void:
	path = points.duplicate()
	var far := 0.0
	var from := feet()
	for p_v: Variant in path:
		far += Vector2(from.x, from.z).distance_to(Vector2((p_v as Vector3).x, (p_v as Vector3).z))
		from = p_v
	_run = far > RUN_OVER


func stop() -> void:
	path.clear()
	moving = false


func step(dt: float, _manual_vel: Vector3 = Vector3.ZERO) -> void:
	var vel := Vector3.ZERO
	if not slaved and not path.is_empty():
		var goal: Vector3 = path[0]
		var to := Vector3(goal.x - position.x, 0.0, goal.z - position.z)
		var d := to.length()
		var speed := (RUN if _run else WALK) * pace
		if d <= maxf(speed * dt, 0.06):
			position.x = goal.x
			position.z = goal.z
			path.pop_front()
			moving = not path.is_empty()
		else:
			vel = to / d * speed
			position += vel * dt
			yaw = lerp_angle(yaw, atan2(to.x, to.z), clampf(dt * TURN, 0.0, 1.0))
			moving = true
	elif not slaved:
		moving = false
	if not slaved and ground_y.is_valid():
		position.y = float(ground_y.call(position.x, position.z))
	rotation = Vector3(0.0, yaw, 0.0)
	if mech == null:
		return
	if pose_by.is_valid():
		pose_by.call(self, vel, dt)
	# its clips run by hand (the brain chooses them; nothing else advances them)
	if mech.anim_player != null:
		mech.anim_player.advance(clampf(dt, 0.0, 0.1) * maxf(mech.anim_player.speed_scale, 0.0))
	mech.check_proximity_and_step(dt, feet())
