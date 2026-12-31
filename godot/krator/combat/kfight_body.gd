class_name KFightBody
extends Node3D
## A body for a fight that is not a party member: somebody's figure standing in the world under another's care (a sim
## crowd's citizen, a raider), walked and posed by the fight for as long as it lasts. It has what KCombatAI walks and
## what krator/party/kparty_combat.gd enlists (feet, go_to, stop, yaw, path, moving, fig, pose_by ...), as a
## KPartyMember has, and carries its `holder` (the node the figure hangs from) wherever it goes.
##
##   var b := KFightBody.new().take(holder, fig, "Lancer 3", ground_y)     # stands where the holder stands
##   combat.add_body(b, "party", 1.0, {stats})                             # kparty_combat: a brain, an autopilot
##   ... the combat steps it ...
##   b.give_back()                                                         # the holder is its keeper's again

## one pace (the owner, 2026-12-04; the Sim master 3d7908894): a body walks travel.walk_ms and runs travel.run_ms's base
## (its own pace, gear and gait multiply it) past movement.run_over metres to go, in a scene as overland; KGamePace
## reads them from the registry, its fallbacks the registry's values until kparams.gd is on this line
static var WALK: float = KGamePace.WALK_MPS
static var RUN: float = float(KGamePace.RUN["base"])        # (4.2 until the ruling)
static var RUN_OVER: float = KGamePace.RUN_OVER_M
const TURN := 9.0
const KCharStride := preload("res://krator/character/kchar_stride.gd")

var solids: KTownSolids = null          # a fight in a town: its solids (krator/combat/ktown_solids.gd), never stepped into
var _held_n := 0                        # for so many frames one of them has held it up
var pid := ""
var who := ""
var preset: Dictionary = {}
var fig: KCharFigure = null
var holder: Node3D = null
var ground_y: Callable = Callable()
var pose_by: Callable = Callable()
var path: Array = []
var yaw := 0.0
var moving := false
var manual := false
var slaved := false
var carry_clip := false
var pull_clip := false
var activity := "Idle"
var idle := "idle"
var pace := 1.0                       # its statuses and stance (kparty_combat sets it)
var _run := false
var _once_t := 0.0
var skip_pose := false                # fast-forward substeps move the body without re-skinning its figure
var _legs: KCharStride = null         # which clip its legs take at the speed it goes at, and how fast, so its feet hold the ground


## take up a figure where its holder stands
func take(p_holder: Node3D, p_fig: KCharFigure, p_who: String, p_ground: Callable = Callable()) -> KFightBody:
	holder = p_holder
	fig = p_fig
	who = p_who
	pid = p_who
	name = ("Fight_" + p_who).validate_node_name()
	ground_y = p_ground
	if fig != null:
		fig.ground = ground_under
	var at := holder.global_position if holder.is_inside_tree() else holder.position
	position = at
	yaw = holder.rotation.y
	rotation = Vector3(0.0, yaw, 0.0)
	# (whatever moves this node moves the figure's holder with it, at once: a body laid, carried or held by
	# krator/party/kcaptives.gd is posed through this node, and its bones read back in the same call. The engine tells of
	# this node's own move at once, of one it makes with its parent only later in the frame)
	set_notify_transform(true)
	set_notify_local_transform(true)
	# (step() moves its clip on from here, so its own _process stays off. Godot turns that on again when a figure gets ready, as one
	# dressed before it was put on its holder has just done: a gladiator's walk in went twice as fast as his body)
	if fig != null:
		if fig.is_node_ready():
			fig.set_process(false)
		else:
			fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	return self


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED or (what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED and is_inside_tree()):
		sync_holder()


## the holder put where this node is, turned as it is (all the way: a body on its back, over a shoulder)
func sync_holder() -> void:
	if holder == null or not is_instance_valid(holder):
		return
	if holder.is_inside_tree() and is_inside_tree():
		holder.global_transform = global_transform
	else:
		holder.transform = transform


## stood at a spot (on the ground), facing yaw
func place(at: Vector3, p_yaw: float = NAN) -> void:
	position = Vector3(at.x, float(ground_y.call(at.x, at.z)) if ground_y.is_valid() else at.y, at.z)
	if not is_nan(p_yaw):
		yaw = p_yaw
	rotation = Vector3(0.0, yaw, 0.0)


## a clip played once (getting up), then back to standing or walking
func play_once(clip: String, seconds: float) -> void:
	if fig != null and fig.player.has_animation(clip):
		fig.play(clip)
		_once_t = seconds


## the figure is its keeper's again (the holder is left where the fight left it)
func give_back() -> void:
	pose_by = Callable()
	path.clear()
	moving = false


func feet() -> Vector3:
	return global_position if is_inside_tree() else position


## the ground under a point of the world, for its figure to lie on (KCharFigure.ground)
func ground_under(p: Vector3) -> float:
	var o := global_position - position
	return (float(ground_y.call(p.x - o.x, p.z - o.z)) if ground_y.is_valid() else position.y) + o.y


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
	var _was := position
	var vel := Vector3.ZERO
	if slaved:
		# (posed where something else has put it: a haul, a restraint. Its node's turn is the figure's, all of it)
		sync_holder()
		if fig != null and not (pose_by.is_valid() and bool(pose_by.call(self, vel, dt))):
			fig._process(clampf(dt, 0.0, 0.05))
		return
	if has_meta("krator_aboard"):
		# (aboard a walker, kmech_crew.gd: it sits where its seat carries it, every way the walker turns and pitches)
		moving = false
		if holder != null and is_instance_valid(holder) and holder.is_inside_tree() and is_inside_tree():
			holder.global_transform = global_transform
		if fig != null and not (pose_by.is_valid() and bool(pose_by.call(self, vel, dt))):
			fig._process(clampf(dt, 0.0, 0.05))
		return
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
	var held_up := false                     # by a wall: the legs go by the ground that is left
	if solids != null and not slaved:
		# (the last check: a step never ends inside a town's house, wall or furniture; slid along it, or held)
		var there := position
		position = solids.step_out(_was, position)
		held_up = dt > 0.0 and not position.is_equal_approx(there)
		if held_up:
			vel = Vector3(position.x - _was.x, 0.0, position.z - _was.z) / dt
	_held_n = _held_n + 1 if held_up else 0
	if not slaved and ground_y.is_valid():
		position.y = float(ground_y.call(position.x, position.z))
	rotation = Vector3(0.0, yaw, 0.0)
	if holder != null and is_instance_valid(holder):
		if holder.is_inside_tree() and is_inside_tree():
			holder.global_position = global_position
		else:
			holder.position = position
		holder.rotation = Vector3(0.0, yaw, 0.0)
	if fig == null or skip_pose:
		return
	if pose_by.is_valid() and bool(pose_by.call(self, vel, dt)):
		return
	# (no fight on: it stands, or goes at the clip its speed calls for, and the clip is advanced here)
	if _legs == null or _legs.fig != fig:
		_legs = KCharStride.new(fig)
	var want := idle
	var rate := 1.0
	if _once_t > 0.0:
		_once_t -= dt
		want = fig._clip
	elif moving and not (_held_n > 1 and vel.length() < 0.2):
		var gait := _legs.pace(vel.length())
		want = gait[0]
		rate = gait[1]
	if not fig.player.has_animation(want):
		want = "idle"
	if fig._clip != want:
		_legs.change(want)
	_legs.step(dt, rate)
