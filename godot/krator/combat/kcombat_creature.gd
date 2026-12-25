class_name KCombatCreature
extends Node3D
## An animal or a machine in a fight: a fauna rig (krator/caravan_spawner.gd's packs) or a walker of the Mechs kit
## (mechs.glb, by KratorVehiclesLoader), with the walking parts KCombatAI drives (feet, go_to, stop, yaw, path, moving),
## its fighting record from KCombatBestiary, and the clips its strikes play.
##
##   var c := KCombatCreature.fauna(spawner, "horse", ground_y)        # or KCombatCreature.mech(loader, "iz_lictor", 0, ground_y)
##   combat.add_creature(c, "foe")                                     # kparty_combat: its brain, stats, strikes, autopilot
##
## The rigs have walk and idle clips but no strikes (the rift pack's beasts a charge), and the Mechs kit's walkers are
## static meshes in Godot. So each strike is a clip made here: the rig's own trot or walk under it (a fauna rig), and a
## motion of the whole body (KCombatBestiary.MOVES `motion`: a low lunge, a rear and slam, a buck, a snap, a sweep, a
## swipe, a leap) on a pivot, `Pose`, between the body and the rig. The hit flinch, the fall (onto its side, where it
## stays) and the get-up are made the same way, under the names the brain asks for (hit_body, knock_down, ual_get_up).

const WALK := 1.6
const RUN := 3.8
const RUN_OVER := 6.0
const TURN := 6.0

var spec: Dictionary = {}
var pid := ""
var who := ""
var preset: Dictionary = {}
var ground_y: Callable = Callable()
var path: Array = []
var yaw := 0.0
var moving := false
var manual := false
var slaved := false
var carry_clip := false
var pull_clip := false
var activity := "Idle"
var pace := 1.0
var stride := 1.4                  # m/s its walk clip is made for
var pose: Node3D = null            # the pivot the strike clips move
var rig: Node3D = null
var ap: AnimationPlayer = null
var idle_clip := "idle"
var move_clip := "walk"
var brain: KCombatBrain = null     # kparty_combat's, once it is in a fight
var crew: KMechCrew = null         # a walker's places aboard (KMechCrew); null for an animal or a machine no one rides
var powered := true                # false: a walker whose pilot's seat is empty or whose pilot is out stands dead
var girth := 0.0                   # how far past a strike's own distance a foe on foot stands off it (a ridden beast's: KMount)
var _slump := 0.0
var _run := false


static func fauna(spawner: Object, key: String, p_ground: Callable = Callable()) -> KCombatCreature:
	var spec := KCombatBestiary.fauna(key)
	if spec.is_empty():
		return null
	var f: Dictionary = spawner.call("spawn_fauna", key, [])
	if f.is_empty():
		return null
	var c := KCombatCreature.new()
	c._take(spec, f["root"] as Node3D, f["anim_player"] as AnimationPlayer, String(f["idle_clip"]), String(f["move_clip"]), p_ground)
	c.stride = float(f.get("stride_mps", 1.4))
	return c


## a stationary predatory carnivorous plant (`KCombatBestiary.flora`): rooted in place (`slaved = true`) while executing strikes
static func flora(key: String, rig_node: Node3D, p_ground: Callable = Callable()) -> KCombatCreature:
	var spec := KCombatBestiary.flora(key)
	if spec.is_empty() or rig_node == null:
		return null
	if rig_node.get_parent() != null:
		rig_node.get_parent().remove_child(rig_node)
	var c := KCombatCreature.new()
	c._take(spec, rig_node, null, "idle", "walk", p_ground)
	c.slaved = true
	c.stride = 0.0
	return c


## a walker of the Mechs kit: its prototype's meshes, feet at the origin
static func mech(loader: KratorVehiclesLoader, key: String, variant: int = 0, p_ground: Callable = Callable()) -> KCombatCreature:
	var P := loader.get_proto("mechs", key, variant)
	if P.is_empty():
		return null
	var meta: Dictionary = P["meta"]
	var spec := KCombatBestiary.mech(key, meta)
	var root := Node3D.new()
	root.name = "Mech_" + key
	var b: Array = meta.get("bounds", [0, 0, 0, 0, 0, 0])
	var off := Vector3(-(float(b[0]) + float(b[3])) * 0.5, -float(b[1]), -(float(b[2]) + float(b[5])) * 0.5)
	for s_v: Variant in (P["surfaces"] as Array):
		var mi := MeshInstance3D.new()
		mi.mesh = (s_v as Dictionary)["array_mesh"]
		mi.position = off
		root.add_child(mi)
	root.set_meta("krator_piece_record", {"id": key, "name": String(meta.get("variantName", key)), "key": key, "family": "Mech", "culture": key.get_slice("_", 0)})
	var c := KCombatCreature.new()
	c._take(spec, root, null, "idle", "walk", p_ground)
	c.stride = 1.2
	# the places aboard (kits/mechs' seats): a walker with a pilot's seat works only while a pilot sits in it who can act
	var seats_v: Variant = meta.get("seats", [])
	if seats_v is Array and not (seats_v as Array).is_empty():
		c.crew = KMechCrew.attach(c, seats_v, off, root)
		c.powered = not c.crew.has_pilot_seat()
	return c


func _take(p_spec: Dictionary, p_rig: Node3D, p_ap: AnimationPlayer, p_idle: String, p_move: String, p_ground: Callable) -> void:
	spec = p_spec
	pid = String(spec["key"])
	who = pid.replace("_", " ").replace("-", " ").capitalize()
	name = ("Creature_" + pid).validate_node_name()
	ground_y = p_ground
	pose = Node3D.new()
	pose.name = "Pose"
	add_child(pose)
	rig = p_rig
	pose.add_child(rig)
	ap = p_ap
	if ap == null:
		ap = AnimationPlayer.new()
		ap.name = "AnimationPlayer"
		add_child(ap)
		ap.root_node = NodePath("..")
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	idle_clip = p_idle
	move_clip = p_move
	_make_clips()
	if ap.has_animation(idle_clip):
		ap.play(idle_clip)


# ---- the clips ----

## [time s, position (in the body's lengths of `s`), rotation (pitch: + tips the front down, yaw, roll)]
func _motion_keys(motion: String, hit: float, ln: float, s: float, w: float) -> Array:
	match motion:
		"lunge_low":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [hit * 0.6, Vector3(0, 0, -0.5 * s), Vector3(-0.12, 0, 0)],
				[hit, Vector3(0, 0, 1.0 * s), Vector3(0.18, 0, 0)], [hit + 0.15, Vector3(0, 0, 0.8 * s), Vector3(0.10, 0, 0)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"rear_slam":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [hit * 0.7, Vector3(0, 0.5 * s, -0.2 * s), Vector3(-0.38, 0, 0)],
				[hit, Vector3(0, 0, 0.35 * s), Vector3(0.06, 0, 0)], [hit + 0.2, Vector3(0, 0, 0.3 * s), Vector3(0.02, 0, 0)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"buck":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [hit * 0.6, Vector3(0, 0, 0.1 * s), Vector3(-0.06, 0, 0)],
				[hit, Vector3(0, 0.2 * s, 0.25 * s), Vector3(0.30, 0, 0)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"snap":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [hit * 0.5, Vector3(0, 0, -0.2 * s), Vector3(-0.08, 0, 0)],
				[hit, Vector3(0, 0, 0.5 * s), Vector3(0.12, 0, 0)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"sweep":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [hit * 0.6, Vector3(0, 0, -0.1 * s), Vector3(0, 0.5, 0.05)],
				[hit, Vector3(0, 0, 0.2 * s), Vector3(0.05, -0.45, -0.05)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"swipe":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [hit * 0.6, Vector3(0, 0, -0.1 * s), Vector3(-0.05, 0.28, -0.15)],
				[hit, Vector3(0, 0, 0.3 * s), Vector3(0.08, -0.3, 0.12)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"leap":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [hit * 0.5, Vector3(0, -0.05 * s, -0.3 * s), Vector3(-0.1, 0, 0)],
				[hit, Vector3(0, 0.35 * s, 1.4 * s), Vector3(0.12, 0, 0)], [hit + 0.2, Vector3(0, 0, 1.1 * s), Vector3(0.05, 0, 0)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"flinch":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [0.1, Vector3(0, 0, -0.25 * s), Vector3(-0.12, 0, 0.06)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"sidestep":
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [0.2, Vector3(0.6 * s, 0, -0.1 * s), Vector3(0, 0.2, 0.08)], [ln, Vector3.ZERO, Vector3.ZERO]]
		"fall":
			# onto its side about its feet: lifted by half its width (`w`), so the side it falls on lies on the ground
			return [[0.0, Vector3.ZERO, Vector3.ZERO], [ln * 0.4, Vector3(0, 0.15 * w, 0), Vector3(0, 0, 0.7)], [ln, Vector3(0, 0.5 * w, 0), Vector3(0, 0, 1.50)]]
		"rise":
			return [[0.0, Vector3(0, 0.5 * w, 0), Vector3(0, 0, 1.50)], [ln * 0.6, Vector3(0, 0.2 * w, 0), Vector3(0, 0, 0.5)], [ln, Vector3.ZERO, Vector3.ZERO]]
	return [[0.0, Vector3.ZERO, Vector3.ZERO], [ln, Vector3.ZERO, Vector3.ZERO]]


## a clip on the pivot: `base` (a rig clip) under it if given, its tracks kept and cut to the clip's length
func _clip(keys: Array, ln: float, base: String) -> Animation:
	var a: Animation = null
	if base != "" and ap.has_animation(base):
		a = (ap.get_animation(base).duplicate(true)) as Animation
	else:
		a = Animation.new()
	a.length = ln
	a.loop_mode = Animation.LOOP_NONE
	var root_n := ap.get_node_or_null(ap.root_node)
	var p := NodePath(String(root_n.get_path_to(pose))) if root_n != null else NodePath("Pose")
	var tp := a.add_track(Animation.TYPE_POSITION_3D)
	a.track_set_path(tp, p)
	var tr := a.add_track(Animation.TYPE_ROTATION_3D)
	a.track_set_path(tr, p)
	for k_v: Variant in keys:
		var k: Array = k_v
		var t := clampf(float(k[0]), 0.0, ln)
		a.position_track_insert_key(tp, t, k[1] as Vector3)
		var r := k[2] as Vector3
		a.rotation_track_insert_key(tr, t, Basis.from_euler(Vector3(r.x, r.y, r.z)).get_rotation_quaternion())
	return a


## the strikes' clips, the flinch, the fall and the get-up, in the player's own library (the brain looks them up by name)
func _make_clips() -> void:
	var lib := AnimationLibrary.new()
	if ap.has_animation_library(""):
		var old := ap.get_animation_library("")
		for nm: StringName in old.get_animation_list():
			lib.add_animation(nm, old.get_animation(nm))
		ap.remove_animation_library("")
	var body: Vector3 = spec["body"]
	var s := clampf(maxf(body.z, body.x) * 0.18, 0.06, 0.9)
	# what a beast comes down on is its side as it is drawn, its legs too. (A pack beast is listed with its loads on, and fights bare.) A
	# winged one comes down on its body, not on the tip of its wing: that goes into the ground under it
	var w := body.x if spec["kind"] != "fauna" or spec["family"] == "flyer" else drawn_box().size.x
	_box = AABB()                                    # (read again when it is next asked for: it may be saddled by then)
	var base := "trot" if ap.has_animation("trot") else ("walk" if ap.has_animation("walk") else "")
	for mv: String in spec.get("moves", []):
		var m: Dictionary = KCombatBestiary.MOVES[mv]
		var rig_clip := String(m.get("rig_clip", base))
		if not ap.has_animation(rig_clip):
			rig_clip = base
		lib.add_animation("kc_" + mv, _clip(_motion_keys(String(m["motion"]), float(m["hit_t"]), float(m["len"]), s, w), float(m["len"]), rig_clip))
	for nm2: String in ["hit_body", "hit_face"]:
		lib.add_animation(nm2, _clip(_motion_keys("flinch", 0.0, 0.45, s, w), 0.45, ""))
	lib.add_animation("dodge_step", _clip(_motion_keys("sidestep", 0.0, 0.5, s, w), 0.5, base))
	lib.add_animation("block", _clip(_motion_keys("flinch", 0.0, 0.4, s * 0.5, w), 0.4, ""))
	lib.add_animation("knock_down", _clip(_motion_keys("fall", 0.0, 0.7, s, w), 0.7, ""))
	lib.add_animation("ual_get_up", _clip(_motion_keys("rise", 0.0, 0.9, s, w), 0.9, ""))
	# a walker of the Mechs kit has no rig: an idle sway and a stepping bob
	if not lib.has_animation(idle_clip):
		var ai := _clip([[0.0, Vector3.ZERO, Vector3.ZERO], [1.2, Vector3(0, 0.02 * s, 0), Vector3(0, 0, 0.01)], [2.4, Vector3.ZERO, Vector3.ZERO]], 2.4, "")
		ai.loop_mode = Animation.LOOP_LINEAR
		lib.add_animation(idle_clip, ai)
	if not lib.has_animation(move_clip):
		var aw := _clip([[0.0, Vector3.ZERO, Vector3(0, 0, -0.035)], [0.35, Vector3(0, 0.06 * s, 0), Vector3(0.02, 0, 0)], [0.7, Vector3.ZERO, Vector3(0, 0, 0.035)],
			[1.05, Vector3(0, 0.06 * s, 0), Vector3(0.02, 0, 0)], [1.4, Vector3.ZERO, Vector3(0, 0, -0.035)]], 1.4, "")
		aw.loop_mode = Animation.LOOP_LINEAR
		lib.add_animation(move_clip, aw)
	ap.add_animation_library("", lib)


# ---- what KCombatAI walks ----

func feet() -> Vector3:
	return global_position if is_inside_tree() else position


## the room it takes up seen from above (krator/combat/kbody_room.gd): as it is drawn, or as it lies if it is down
func room() -> Dictionary:
	var lies := pose.transform if brain != null and brain.state == KCombatBrain.State.DOWNED else Transform3D.IDENTITY
	return room_at(feet(), yaw, lies)


func room_at(at: Vector3, p_yaw: float, lies: Transform3D = Transform3D.IDENTITY) -> Dictionary:
	var bx := lies * drawn_box()
	var half := Vector2(bx.size.x, bx.size.z) * 0.5
	var mid := Vector2(bx.get_center().x, bx.get_center().z)
	var r := minf(half.x, half.y)
	var line := half - Vector2(r, r)                 # (one wider than it is long: its line runs across it)
	var to_world := Transform2D(Vector2(cos(p_yaw), -sin(p_yaw)), Vector2(sin(p_yaw), cos(p_yaw)), Vector2(at.x, at.z))
	return {"a": to_world * (mid - line), "b": to_world * (mid + line), "r": r}


var _box := AABB()

## the rig's own box, standing: +z ahead of its middle, -z behind. Read off its meshes, as it is dressed: the bestiary lists a pack beast with
## its loads on. (A mesh on a skeleton is where any one of its bones puts it at rest: at rest they all agree)
func drawn_box() -> AABB:
	if _box.has_volume():
		return _box
	var all: Array = rig.find_children("*", "MeshInstance3D", true, false)
	if rig is MeshInstance3D:
		all.append(rig)
	for mi: MeshInstance3D in all:
		var at := Transform3D.IDENTITY
		var shown := mi.mesh != null
		var n: Node = mi
		while n != pose and n != null and shown:
			if n is Node3D:
				shown = (n as Node3D).visible
				at = (n as Node3D).transform * at
			n = n.get_parent()
		if not shown:
			continue
		var bones := mi.get_node_or_null(mi.skeleton) as Skeleton3D
		if bones != null and mi.skin != null and mi.skin.get_bind_count() > 0:
			var b := mi.skin.get_bind_bone(0)
			if b < 0:
				b = bones.find_bone(mi.skin.get_bind_name(0))
			at = _in_pose(bones) * bones.get_bone_global_rest(maxi(b, 0)) * mi.skin.get_bind_pose(0)
		var bx := at * mi.mesh.get_aabb()
		_box = bx if not _box.has_volume() else _box.merge(bx)
	if not _box.has_volume():
		var size: Vector3 = spec["size"]             # (no meshes to read)
		_box = AABB(Vector3(-size.x * 0.5, 0.0, -size.z * 0.5), size)
	return _box


## where a node of the rig is, from its pivot
func _in_pose(n: Node) -> Transform3D:
	var at := Transform3D.IDENTITY
	while n != pose and n != null:
		if n is Node3D:
			at = (n as Node3D).transform * at
		n = n.get_parent()
	return at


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


## the brain is playing one of its clips (a strike, a flinch, a fall): the body leaves the player alone
func _brain_has_it() -> bool:
	return brain != null and not (brain.state in [KCombatBrain.State.IDLE, KCombatBrain.State.APPROACH])


func step(dt: float, _manual_vel: Vector3 = Vector3.ZERO) -> void:
	if crew != null:
		crew.step(dt)
	if not powered:
		# (no pilot: it stops where it is, its clip frozen, and settles a little on its legs)
		path.clear()
		moving = false
		_slump = minf(1.0, _slump + dt * 0.8)
		if pose != null:
			pose.transform = pose.transform.interpolate_with(Transform3D(Basis(Vector3.RIGHT, 0.06 * _slump), Vector3(0.0, -0.04 * _slump, 0.0)), clampf(dt * 3.0, 0.0, 1.0))
		if ground_y.is_valid():
			position.y = float(ground_y.call(position.x, position.z))
		return
	_slump = 0.0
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
			position += to / d * speed * dt
			yaw = lerp_angle(yaw, atan2(to.x, to.z), clampf(dt * TURN, 0.0, 1.0))
			moving = true
	elif not slaved:
		moving = false
	if ground_y.is_valid():
		position.y = float(ground_y.call(position.x, position.z))
	rotation = Vector3(0.0, yaw, 0.0)
	if ap == null:
		return
	if not _brain_has_it():
		var want := move_clip if moving else idle_clip
		if ap.has_animation(want) and ap.current_animation != want:
			ap.play(want, 0.2)
		# (a strike cut short leaves the pivot where it was: it eases home)
		pose.transform = pose.transform.interpolate_with(Transform3D.IDENTITY, clampf(dt * 8.0, 0.0, 1.0))
		ap.speed_scale = clampf(((RUN if _run else WALK) * pace) / maxf(0.3, stride), 0.5, 2.5) if moving else 1.0
	else:
		ap.speed_scale = 1.0
	ap.advance(clampf(dt, 0.0, 0.1))
