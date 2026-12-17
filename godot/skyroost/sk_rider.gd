extends Node3D
## Skyroost's player: a Beast Rider on foot (a CharacterBody3D with the player avatar) and the flyers of the rookery
## to mount. Mounted flight is Mav's Refuge's (mavs_refuge.gd: mount_host_beast / _step_mounted_beast), lifted out
## and given the valley's bounds: a soft wall at the ring's foot, a hard one short of the crests, and a ceiling.
##
## The walker's origin is its capsule's centre (0.9 m above the feet), as in Mav's Refuge, whose mount code assumes it.
##
## Keys: WASD walk (Shift run), mouse look (right button held, or always when captured), E mount / dismount,
## Space jump / take wing and climb, Q or Ctrl descend, V first / third person.
##
##   var r := SkRider.new(); r.setup(layout, ground, tree, cam); add_child(r)

const SkLayout := preload("res://skyroost/sk_layout.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

const WALK_MPS := 1.65
const RUN_MPS := 4.4
const AIR_MPS := 16.5
const AIR_FAST_MPS := 26.0
const MOUNT_REACH := 5.4

var layout: SkLayout
var ground: RefCounted
var tree: RefCounted
var cam: Camera3D
var walker: CharacterBody3D
var avatar_rig: Node3D
var spawner: Node
var mountable: Array = []     # {root, species, rec, flying, ridden, home_pos, home_yaw}
var mounted: Dictionary = {}
var flying := false
var yaw := 0.0
var pitch := -0.15
var first_person := false
var tp_dist := 5.5
var _vel_y := 0.0
var _bank := 0.0
var _look := false
var active := true
var _anim_frame := 0
## The bounds' last push, for the tests: how hard the wall or the ceiling turned the flyer this frame.
var bound_push := Vector3.ZERO


func setup(l: SkLayout, g: RefCounted, t: RefCounted, c: Camera3D) -> void:
	layout = l
	ground = g
	tree = t
	cam = c


func _ready() -> void:
	walker = CharacterBody3D.new()
	walker.name = "Walker"
	walker.floor_snap_length = 0.45
	walker.floor_max_angle = deg_to_rad(52.0)
	walker.floor_stop_on_slope = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.8
	col.shape = cap
	walker.add_child(col)
	add_child(walker)
	# start on the rookery, by the perches, facing out over the valley
	var rk: Dictionary = tree.get("rookery")
	var base: Vector3 = tree.get("base")
	walker.global_position = Vector3(base.x - 9.0, float(rk["y"]) + 1.0, base.z + 5.0)
	yaw = atan2(base.x - walker.global_position.x, base.z - walker.global_position.z) + PI
	avatar_rig = PlayerAvatar.attach_to_walker(walker, -0.90, null)
	if avatar_rig != null:
		var preset := PlayerAvatar.roll_random_preset(5150, "beast_riders", "female")
		if not preset.is_empty():
			avatar_rig.call("reload_from_preset", preset)
	_spawn_rookery_flyers()


# ------------------------------------------------------------------------------------------------------------------
# The rookery's flyers

func _spawn_rookery_flyers() -> void:
	spawner = KratorCaravanSpawner.new()
	spawner.name = "FlyerSpawner"
	add_child(spawner)
	var rk: Dictionary = tree.get("rookery")
	var perches: Array = rk.get("perches", [])
	var kinds := [["br_wingclaw_archaeopteryx", ["Slot_Tack_PinnacleLance"]], ["br_quetzalcoatlus", ["Slot_Tack_SkyScout"]],
			["br_wingclaw_archaeopteryx", ["Slot_Tack_PinnacleLance"]], ["br_giant_dragonfly", ["Slot_Tack_ReedSkimmer"]]]
	for i in perches.size():
		var p: Dictionary = perches[i]
		var kind: Array = kinds[i % kinds.size()]
		if i == 0:
			kind = ["br_quetzalcoatlus", ["Slot_Tack_MavParamount"]]
		var rec: Dictionary = spawner.call("spawn_fauna", String(kind[0]), kind[1] as Array)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		add_child(root)
		# stand on the deck before the perch bar, facing out
		var at: Vector3 = p["at"]
		var yaw_out: float = p["yaw"]
		var inward := -Vector3(sin(yaw_out), 0, cos(yaw_out))
		root.global_position = at + inward * 2.2 + Vector3(0, 0.02, 0)
		root.rotation = Vector3(0, yaw_out, 0)
		# each idle clip from its own point, so the rookery does not breathe in step
		var ap: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
		if ap != null and ap.current_animation != "":
			ap.seek(fposmod(float(i) * 0.61, maxf(0.01, ap.current_animation_length)), true)
		mountable.append({"root": root, "species": String(kind[0]), "rec": rec, "flying": true, "ridden": false,
				"home_pos": root.global_position, "home_yaw": yaw_out, "i": i})


## The flyers waiting on the rookery stand at their idle: KratorCaravanSpawner leaves their AnimationPlayers manual,
## and _step_mounted steps only the ridden one, so the rest are stepped here (near ones every frame, far ones every
## fourth frame four steps at once, none past 400 m), whether or not the player is in control.
func _process(dt: float) -> void:
	_anim_frame += 1
	var eye := Vector3.ZERO
	var vc := get_viewport().get_camera_3d()
	if vc != null:
		eye = vc.global_position
	elif cam != null:
		eye = cam.global_position
	for mb: Dictionary in mountable:
		if bool(mb["ridden"]):
			continue
		var rec: Dictionary = mb["rec"]
		var ap: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
		if ap == null:
			continue
		var idle := String(rec.get("idle_clip", "idle_perch"))
		if ap.current_animation != idle and ap.has_animation(idle):
			ap.play(idle, 0.3)
		var d := (mb["root"] as Node3D).global_position.distance_to(eye)
		if d > 400.0:
			continue
		if d > 120.0:
			if (_anim_frame + int(mb.get("i", 0))) % 4 != 0:
				continue
			ap.advance(dt * 4.0)
		else:
			ap.advance(dt)


func nearest_mountable(pos: Vector3, reach := MOUNT_REACH) -> Dictionary:
	var best: Dictionary = {}
	var best_d := reach
	for mb: Dictionary in mountable:
		if bool(mb["ridden"]):
			continue
		var d := (mb["root"] as Node3D).global_position.distance_to(pos)
		if d < best_d:
			best_d = d
			best = mb
	return best


func mount(mb: Dictionary) -> bool:
	if mb.is_empty() or not mounted.is_empty():
		return false
	mb["ridden"] = true
	mounted = mb
	flying = false
	_bank = 0.0
	first_person = false
	tp_dist = 8.8
	var root: Node3D = mb["root"]
	walker.global_position = root.global_position + Vector3(0, 0.92, 0)
	walker.velocity = Vector3.ZERO
	yaw = wrapf(root.rotation.y - PI, -PI, PI)
	_step_mounted(0.016, Vector2.ZERO, 0.0, false)
	return true


func dismount() -> bool:
	if mounted.is_empty():
		return false
	var mb := mounted
	mounted = {}
	flying = false
	_bank = 0.0
	mb["ridden"] = false
	tp_dist = 5.5
	var root: Node3D = mb["root"]
	root.rotation = Vector3(0, wrapf(yaw + PI, -PI, PI), 0)
	root.global_position = walker.global_position - Vector3(0, 0.9, 0)
	walker.global_position += Vector3(cos(yaw) * 1.85, 0.2, -sin(yaw) * 1.85)
	walker.velocity = Vector3.ZERO
	if avatar_rig != null and avatar_rig.get("fig") != null:
		avatar_rig.set("current_clip", "")
		avatar_rig.get("fig").call("seat_legs", "")
	return true


# ------------------------------------------------------------------------------------------------------------------
# Input and stepping

func _unhandled_input(e: InputEvent) -> void:
	if not active:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		_look = (e as InputEventMouseButton).pressed
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _look else Input.MOUSE_MODE_VISIBLE
	elif e is InputEventMouseMotion and (_look or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED):
		var mm := e as InputEventMouseMotion
		yaw -= mm.relative.x * 0.0028
		pitch = clampf(pitch - mm.relative.y * 0.0028, -1.35, 1.2)
	elif e is InputEventKey and (e as InputEventKey).pressed and not (e as InputEventKey).echo:
		match (e as InputEventKey).keycode:
			KEY_E:
				if mounted.is_empty():
					mount(nearest_mountable(walker.global_position))
				elif not flying:
					dismount()
			KEY_V:
				first_person = not first_person


func _physics_process(dt: float) -> void:
	if not active or walker == null:
		return
	var in_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): in_vec.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): in_vec.y -= 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): in_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): in_vec.x += 1.0
	if in_vec.length_squared() > 0.01:
		in_vec = in_vec.normalized()
	var run := Input.is_key_pressed(KEY_SHIFT)
	var climb := 0.0
	if Input.is_key_pressed(KEY_SPACE): climb += 1.0
	if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_CTRL): climb -= 1.0
	step(dt, in_vec, climb, run)


## One step of the player, on foot or mounted (public so the tests can fly without a keyboard).
func step(dt: float, in_vec: Vector2, climb: float, run: bool) -> void:
	if not mounted.is_empty():
		_step_mounted(dt, in_vec, climb, run)
	else:
		_step_walk(dt, in_vec, climb > 0.5, run)
	_update_camera()


func _step_walk(dt: float, in_vec: Vector2, jump: bool, run: bool) -> void:
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish := fwd * in_vec.y + rgt * in_vec.x
	var spd := RUN_MPS if run else WALK_MPS
	if walker.is_on_floor():
		_vel_y = -0.6
		if jump:
			_vel_y = 6.8
	else:
		_vel_y = maxf(_vel_y - 19.6 * dt, -42.0)
	walker.velocity = Vector3(wish.x * spd, _vel_y, wish.z * spd)
	walker.move_and_slide()
	# never under the ground (a fall through a seam would drop out of the world)
	var gy: float = ground.call("height_at", walker.global_position.x, walker.global_position.z)
	if walker.global_position.y < gy + 0.4:
		walker.global_position.y = gy + 1.0
	if avatar_rig != null:
		avatar_rig.call("sync_walker", dt, true, first_person, Vector3(walker.velocity.x, 0, walker.velocity.z), yaw, run)


func _step_mounted(dt: float, in_vec: Vector2, climb: float, run: bool) -> void:
	var root: Node3D = mounted["root"]
	var sp: String = mounted["species"]
	var mspec: Dictionary = KMount.SPECIES.get(sp, {})
	var saddle_y := float(mspec.get("saddle_y", 1.55))
	var saddle_z := float(mspec.get("saddle_z", 0.0))
	if absf(in_vec.x) > 0.05:
		yaw -= in_vec.x * 1.55 * dt
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish := fwd * in_vec.y + rgt * (in_vec.x * 0.35)
	var fly_pitch := 0.0
	bound_push = Vector3.ZERO
	if not flying and climb > 0.1:
		flying = true
		walker.global_position.y += 0.75
		_vel_y = 9.5
	if flying:
		var air := AIR_FAST_MPS if run else AIR_MPS
		var look_fwd := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)).normalized()
		var thrust := in_vec.y if absf(in_vec.y) > 0.05 else 0.45
		var v3 := look_fwd * (thrust * air) + rgt * (in_vec.x * air * 0.35)
		v3.y += climb * 11.5
		v3 = _bounded(walker.global_position, v3, dt)
		_vel_y = v3.y
		walker.velocity = v3
		walker.move_and_slide()
		if walker.is_on_floor() and climb <= 0.0 and v3.y <= 0.5:
			flying = false
			_vel_y = -0.5
		_bank = lerpf(_bank, clampf(-in_vec.x * 0.38, -0.40, 0.40), clampf(dt * 6.0, 0.0, 1.0))
		fly_pitch = clampf(-v3.y * 0.018, -0.28, 0.24)
	else:
		var deck := (5.0 if run else 2.8)
		_vel_y = -0.6 if walker.is_on_floor() else maxf(_vel_y - 14.0 * dt, -28.0)
		walker.velocity = Vector3(wish.x * deck, _vel_y, wish.z * deck)
		walker.move_and_slide()
		_bank = lerpf(_bank, 0.0, clampf(dt * 8.0, 0.0, 1.0))
	var gy: float = ground.call("height_at", walker.global_position.x, walker.global_position.z)
	if walker.global_position.y < gy + 0.4:
		walker.global_position.y = gy + 1.0
	var beast_yaw := wrapf(yaw + PI, -PI, PI)
	var rig_fwd := Vector3(sin(beast_yaw), 0.0, cos(beast_yaw))
	root.global_position = walker.global_position - Vector3(0.0, 0.90, 0.0) - rig_fwd * saddle_z
	root.rotation = Vector3(fly_pitch, beast_yaw, _bank)
	var rec: Dictionary = mounted["rec"]
	var ap: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
	if ap != null:
		var h_spd := Vector2(walker.velocity.x, walker.velocity.z).length()
		var want := String(rec.get("idle_clip", "idle_perch"))
		if flying:
			want = "fly_flap" if (climb > 0.1 or run) and ap.has_animation("fly_flap") else ("fly_soar" if ap.has_animation("fly_soar") else "fly_flap")
		elif h_spd > 0.35:
			want = "fly_flap" if ap.has_animation("fly_flap") else String(rec.get("move_clip", "walk"))
		if ap.has_animation(want) and ap.current_animation != want:
			ap.play(want, 0.2)
		ap.speed_scale = 1.25 if (flying and want == "fly_flap") else 1.0
		ap.advance(clampf(dt, 0.0, 0.05))
	if avatar_rig != null:
		avatar_rig.call("sync_mounted", dt, first_person, beast_yaw, saddle_y, fly_pitch, _bank)


## The valley's bounds on a flyer's velocity: past FLY_WALL (on the ring's square-ish distance) an inward push
## growing to cancel all outward speed by the hard wall 90 m further out; above the ceiling, no more climbing and a
## gentle push down. The push is kept in bound_push for the tests.
func _bounded(p: Vector3, v: Vector3, _dt: float) -> Vector3:
	var d := SkLayout.ring_d(p.x, p.z)
	var out_v := v
	if d > SkLayout.FLY_WALL:
		# the outward direction of the superellipse: its gradient
		var g := Vector2(pow(absf(p.x), 3.0) * signf(p.x), pow(absf(p.z), 3.0) * signf(p.z)).normalized()
		var k := clampf((d - SkLayout.FLY_WALL) / 90.0, 0.0, 1.0)
		var outward := v.x * g.x + v.z * g.y
		var push := 0.0
		if outward > 0.0:
			push = outward * k
		push += k * k * 14.0     # and a turn back in, strongest at the hard wall
		out_v.x -= g.x * push
		out_v.z -= g.y * push
		bound_push.x = -g.x * push
		bound_push.z = -g.y * push
	var floor_y: float = ground.call("height_at", p.x, p.z)
	var ceil_y := maxf(floor_y + 150.0, SkLayout.FLY_CEIL)
	if p.y > ceil_y and out_v.y > -2.0:
		bound_push.y = -2.0 - out_v.y
		out_v.y = -2.0
	return out_v


func _update_camera() -> void:
	if cam == null or not active:
		return
	var lift := 0.0
	if not mounted.is_empty():
		lift = maxf(0.0, float((KMount.SPECIES.get(String(mounted["species"]), {}) as Dictionary).get("saddle_y", 1.55)) - 0.55)
	var head := walker.global_position + Vector3(0.0, 1.62 + lift, 0.0)
	if first_person:
		cam.global_position = head
	else:
		var back := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)).normalized()
		var want := head + back * tp_dist
		# keep the camera out of the ground and walls: pull it in along a ray from the head
		var space := get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(head, want)
		q.exclude = [walker.get_rid()]
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			want = head.lerp(hit["position"] as Vector3, 0.9)
		cam.global_position = want
	cam.rotation = Vector3(pitch, yaw, 0.0)
