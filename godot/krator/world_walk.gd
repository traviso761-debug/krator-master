# M8 "walk the road" (GODOT-PLAN.md): a walker and host camera on a krator-world-stream. KratorWorldStream (collide and
# auto_places on) round a CharacterBody3D and a dual-mode Camera3D (grounded 1st/3rd-person walk OR KHOST-style free-fly);
# the stream loads round the active focus every half second and rebases its floating origin with it, and the walker and
# camera are carried across each rebase (the stream's `rebased` signal).
#   KratorWorldWalk.make(index_path)   the node (add it to the tree, then start_at)
#   start_at(x, z)                     the region's metres: loads the stream round it and stands the walker on the ground
#   set_walk_mode(on, at_xz)           switches seamlessly between grounded Walk mode and WASD+QE free-fly camera mode
#   set_view_region(eye, target, walk) jumps to any POI overlook or ground view in region metres
#   drive(points, speed)               autopilot along region (x, z) points (the road's), at speed m/s; done when `driving` is false
#   region_xz() -> Vector2             the walker's place in the region's metres (doubles inside, float32 out)
#   cam_region() -> Vector3            the camera's place in the region's metres
#   feet_y() -> float                  the walker's feet in the region's metres
class_name KratorWorldWalk
extends Node3D

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const LOAD_R := 20000.0
const KEEP_R := 28000.0
const START_SYNC_R := 1800.0    # immediate ground & starting 1:1 place built synchronously; outer ring streams off-thread
const UPDATE_EVERY := 0.5       # seconds between stream updates
const RADIUS := 0.4
const HEIGHT := 1.8
const GRAVITY := 9.8
const STEP := 0.6               # metres the walker steps up over (_step_up)
const PITCH_LIMIT := 1.48
# the walker's feel (2026-12-22; tests/feel/feel_gap_test.gd). Top speeds and the jump are what they were: these shape
# only how the walker gets there. Autopilot (drive) and non-interactive runs take none of it.
const KCamFeel := preload("res://krator/feel/kcam_feel.gd")
const KRumble := preload("res://krator/feel/krumble.gd")
const ACCEL_TIME := 0.12        # seconds from rest to the top speed in force
const DECEL_TIME := 0.10        # seconds from it to rest
const TURN_RATE := 14.0         # radians a second the travel direction swings (a half turn brakes and reverses instead)
const TURN_MAX := 2.1           # radians: past this the walker brakes rather than arcs
const COYOTE := 0.14            # seconds after leaving the floor a jump press still counts
const JUMP_BUFFER := 0.12       # seconds before landing a jump press is kept
const JUMP_V := 5.2             # the jump's take-off speed (unchanged)
const LAND_RUMBLE := 2.5        # m/s of fall at landing before the pad is shaken
const LAND_SHAKE := 7.5         # m/s of fall at landing before the camera is

var stream: KratorWorldStream
var walker: CharacterBody3D
var avatar_rig: PlayerAvatar.WalkerAvatarRig = null
var cam: Camera3D
var audio: Node   # the KAudioHost (null with --no-audio-host)
var interactive := false
var keyboard_enabled := true
var walk_mode := true
var first_person := false
var _force_third_person_cli := false
var speed := 6.0                # m/s, a run (the owner, 2026-12-23: "keep 6 m/s as a run"); Shift and Ctrl multiply it
var speed_mul := 1.0
var chase_dist := 9.0
var driving := false
var route: Array = []           # [[x, z], ...] region metres
var route_i := 0
var steps := 0
var step_ups := 0
var floor_rescues := 0
var phys_ms := 0.0               # the last physics frame's time in this script (the stream's update and poll included)
var phys_max := 0.0
var move_max := 0.0
var move_ms := 0.0               # of it, the step-up and move_and_slide (the collision queries)
var updates: Array = []         # [{ms, loaded, unloaded, step}]: every stream update that loaded or freed something, timed
var _t := 0.0
var _anim_t := 0.0
var _grass_t := 0.0
var _yaw := 0.0
var _pitch := -0.22
var _hvel := Vector3.ZERO        # the commanded horizontal velocity, eased (interactive walking only)
var _jump := {"air": 0.0, "buf": 0.0, "jumped": false}
var _lead := Vector3.ZERO        # the chase camera's look-ahead (interactive only)
var _shake_off := Vector3.ZERO   # the shake's offset now in cam.position (taken out before the camera is moved)
var _feel_ready := false


# ---- the feel's decisions, pure (tests/feel/feel_gap_test.gd drives these) ----

## the speed for a move input of this length: a half-pushed stick walks at half the top speed, keys (length 1) at all of it
static func analog_speed(mag: float, top: float) -> float:
	return clampf(mag, 0.0, 1.0) * top


## the wanted horizontal velocity for a move input (x right, y back) seen from this yaw
static func move_velocity(iv: Vector2, yaw: float, top: float) -> Vector3:
	var l := iv.length()
	if l <= 1e-5:
		return Vector3.ZERO
	return (Basis(Vector3.UP, yaw) * Vector3(iv.x, 0.0, iv.y)).normalized() * analog_speed(l, top)


## one step of the commanded velocity toward the wanted one: the speed ramps (ACCEL_TIME up, DECEL_TIME down, against
## the top speed in force), the direction swings at TURN_RATE. Never faster than the faster of the two.
static func hvel_step(cur: Vector3, target: Vector3, top: float, dt: float) -> Vector3:
	var cl := cur.length()
	var tl := target.length()
	var rate := maxf(maxf(top, cl), 0.01) / (ACCEL_TIME if tl >= cl else DECEL_TIME)
	if cl > 0.05 and tl > 0.05:
		var ang := cur.signed_angle_to(target, Vector3.UP)
		if absf(ang) < TURN_MAX:
			var nd := cur.normalized().rotated(Vector3.UP, clampf(ang, -TURN_RATE * dt, TURN_RATE * dt))
			return nd * move_toward(cl, tl, rate * dt)
	return cur.move_toward(target, rate * dt)


## one physics step of the jump rule; true when the walker takes off now. st is {"air", "buf", "jumped"} (kept by the
## caller). On the floor a press or a held key jumps (as before); a press up to JUMP_BUFFER before landing is kept; a
## press up to COYOTE after walking off an edge still jumps, once.
static func jump_step(st: Dictionary, on_floor: bool, pressed: bool, held: bool, dt: float) -> bool:
	if on_floor:
		st["air"] = 0.0
		st["jumped"] = false
	else:
		st["air"] = float(st["air"]) + dt
	st["buf"] = JUMP_BUFFER if pressed else maxf(float(st["buf"]) - dt, 0.0)
	var want := float(st["buf"]) > 0.0
	var fire := false
	if on_floor:
		fire = want or held
	elif want and not bool(st["jumped"]) and float(st["air"]) <= COYOTE:
		fire = true
	if fire:
		st["buf"] = 0.0
		st["jumped"] = true
	return fire


func _feel_setup() -> void:
	_feel_ready = true
	KInput.ensure_once()
	KCamFeel.shake_scale = float(KInput.get_setting("shake_scale"))
	KRumble.intensity = float(KInput.get_setting("rumble"))


func _input(e: InputEvent) -> void:
	if interactive:
		KInput.note(e)   # which device is in use (pad prompts, rumble)


func _unshake() -> void:
	if cam != null and _shake_off != Vector3.ZERO:
		cam.position -= _shake_off
	_shake_off = Vector3.ZERO


static func make(index_path: String, collide := true, threaded := true) -> KratorWorldWalk:
	var w := KratorWorldWalk.new()
	w.name = "WorldWalk"
	w.stream = KratorWorldStream.open(index_path)
	w.stream.collide = collide
	w.stream.auto_places = true
	w.stream.threaded = threaded   # cases built on a worker thread, attached by poll() each frame
	w.add_child(w.stream)
	w.stream.rebased.connect(w._on_rebased)
	w.walker = CharacterBody3D.new()
	w.walker.name = "Walker"
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = RADIUS
	cap.height = HEIGHT
	cs.shape = cap
	w.walker.add_child(cs)
	w.walker.floor_snap_length = 2.0
	w.walker.floor_max_angle = deg_to_rad(50.0)
	w.add_child(w.walker)
	w.avatar_rig = PlayerAvatar.attach_to_walker(w.walker, -HEIGHT * 0.5, null)
	for raw_arg in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var ca := String(raw_arg).strip_edges()
		if ca == "--third-person":
			w.first_person = false
			w._force_third_person_cli = true
		elif ca == "--first-person":
			w.first_person = true
	w.cam = Camera3D.new()
	w.cam.name = "Camera"
	w.cam.far = 80000.0
	w.cam.near = 0.2
	w.cam.fov = 58.0
	w.add_child(w.cam)
	# the audio host (krator/audio/kaudio_host.gd): beds, thunder, footsteps and rooms round this camera
	if not OS.get_cmdline_user_args().has("--no-audio-host"):
		var ah: Node = preload("res://krator/audio/kaudio_host.gd").new()
		ah.name = "KAudioHost"
		w.add_child(ah)
		ah.listener = w.cam
		var st := w.stream
		ah.surface_lookup = func(p: Vector3) -> Variant: return st.sample_grass_ground(p.x, p.z)
		w.audio = ah
	return w


func _ensure_stream_at(x: float, z: float) -> void:
	if absf(x - float(stream.origin[0])) > KratorWorldStream.REBASE or absf(z - float(stream.origin[2])) > KratorWorldStream.REBASE or stream.covering(x, z) == "":
		if absf(x - float(stream.origin[0])) > KratorWorldStream.REBASE or absf(z - float(stream.origin[2])) > KratorWorldStream.REBASE:
			stream.rebase(x, z)
		var was := stream.threaded
		stream.threaded = false
		stream.update(Vector2(x, z), LOAD_R, KEEP_R)
		stream.threaded = was


func _bridge_deck_y_at(x: float, z: float) -> float:
	if stream == null:
		return NAN
	var best_y := NAN
	var groups: Array = [stream.places_open.values(), stream.chunks.values()]
	for grp in groups:
		for w_raw in grp:
			var w := w_raw as Node3D
			if w == null:
				continue
			var d_mi := w.get_node_or_null("Buckets/BridgeDeck") as MeshInstance3D
			if d_mi == null or d_mi.mesh == null:
				continue
			var p_loc := stream.local(x, 0.0, z) - w.position - d_mi.position
			var ab := d_mi.get_aabb()
			if p_loc.x < ab.position.x - 0.25 or p_loc.x > ab.end.x + 0.25 or p_loc.z < ab.position.z - 0.25 or p_loc.z > ab.end.z + 0.25:
				continue
			var faces := d_mi.mesh.get_faces()
			var nf := faces.size()
			var i := 0
			while i + 2 < nf:
				var a := faces[i]
				var b := faces[i + 1]
				var c := faces[i + 2]
				i += 3
				var min_x := minf(a.x, minf(b.x, c.x)) - 0.04
				var max_x := maxf(a.x, maxf(b.x, c.x)) + 0.04
				if p_loc.x < min_x or p_loc.x > max_x:
					continue
				var min_z := minf(a.z, minf(b.z, c.z)) - 0.04
				var max_z := maxf(a.z, maxf(b.z, c.z)) + 0.04
				if p_loc.z < min_z or p_loc.z > max_z:
					continue
				var nrm := (b - a).cross(c - a)
				if absf(nrm.y) < 0.25 * nrm.length():
					continue
				var v0 := Vector2(c.x - a.x, c.z - a.z)
				var v1 := Vector2(b.x - a.x, b.z - a.z)
				var v2 := Vector2(p_loc.x - a.x, p_loc.z - a.z)
				var den := v0.x * v1.y - v1.x * v0.y
				if absf(den) < 1e-5:
					continue
				var inv_d := 1.0 / den
				var u := (v2.x * v1.y - v1.x * v2.y) * inv_d
				var v := (v0.x * v2.y - v2.x * v0.y) * inv_d
				if u >= -0.02 and v >= -0.02 and (u + v) <= 1.02:
					var hit_y_loc := a.y + u * (c.y - a.y) + v * (b.y - a.y) + w.position.y + d_mi.position.y
					var reg_y := float(stream.region(Vector3(p_loc.x, hit_y_loc, p_loc.z))[1])
					if not is_finite(best_y) or reg_y > best_y:
						best_y = reg_y
	return best_y


func _surface_y_at(x: float, z: float) -> float:
	var h := stream.height_at(x, z)
	var base_y := h if is_finite(h) else 0.0
	var bdeck_y := _bridge_deck_y_at(x, z)
	if is_finite(bdeck_y) and bdeck_y > base_y + 0.05:
		return bdeck_y
	if is_inside_tree() and get_world_3d() != null:
		var sp := get_world_3d().direct_space_state
		# First probe near ground height (base_y + 5.2 m) so archways & gatehouses overhead never kidnap ground spawns!
		var top_near := to_global(stream.local(x, base_y + 5.2, z))
		var bot := to_global(stream.local(x, base_y - 24.0, z))
		var q_near := PhysicsRayQueryParameters3D.create(top_near, bot)
		q_near.exclude = [walker.get_rid()]
		q_near.hit_back_faces = false
		var hit := sp.intersect_ray(q_near)
		if hit.is_empty():
			var top_high := to_global(stream.local(x, base_y + 120.0, z))
			var q_high := PhysicsRayQueryParameters3D.create(top_high, bot)
			q_high.exclude = [walker.get_rid()]
			q_high.hit_back_faces = true
			hit = sp.intersect_ray(q_high)
		if not hit.is_empty():
			var lp := to_local(hit["position"] as Vector3)
			return float(stream.region(lp)[1])
	return base_y


static func _wants_fast_start(was_threaded: bool) -> bool:
	if not was_threaded or DisplayServer.get_name() == "headless":
		return false
	var sys_args := OS.get_cmdline_args()
	if sys_args.has("--script") or sys_args.has("-s"):
		return false
	for a: String in OS.get_cmdline_user_args():
		if a == "--full-settle" or a.begins_with("--shot=") or a.begins_with("--shot-batch="):
			return false
	return true


func start_at(x: float, z: float) -> void:
	walk_mode = true
	stream.rebase(x, z)
	var was := stream.threaded   # the first load round the walker before standing; outer ring streams off-thread when interactive
	var fast := _wants_fast_start(was)
	stream.threaded = false
	stream.update(Vector2(x, z), minf(LOAD_R, START_SYNC_R) if fast else LOAD_R, KEEP_R)
	stream.threaded = was
	if fast:
		stream.update(Vector2(x, z), LOAD_R, KEEP_R)
	var sy := _surface_y_at(x, z)
	walker.position = stream.local(x, (sy if is_finite(sy) else 0.0) + HEIGHT * 0.5 + 0.08, z)
	walker.velocity = Vector3.ZERO
	_hvel = Vector3.ZERO
	if avatar_rig != null:
		avatar_rig.snap_yaw(_yaw)
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3.ZERO, _yaw, false)
	_follow(true)
	stream.refresh_flora_at(cam_region())


func walk_at(x: float, z: float, yaw_rad := NAN) -> void:
	driving = false
	walk_mode = true
	_ensure_stream_at(x, z)
	if is_finite(yaw_rad):
		_yaw = yaw_rad
	var sy := _surface_y_at(x, z)
	walker.position = stream.local(x, sy + HEIGHT * 0.5 + 0.08, z)
	walker.velocity = Vector3.ZERO
	_hvel = Vector3.ZERO
	if avatar_rig != null:
		avatar_rig.snap_yaw(_yaw)
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3.ZERO, _yaw, false)
	_follow(true)
	stream.refresh_flora_at(cam_region())


func set_walk_mode(on: bool, at_xz = null) -> void:
	if on == walk_mode and at_xz == null:
		return
	if on:
		var target := Vector2.ZERO
		if at_xz is Vector2:
			target = at_xz
		else:
			var cr := cam_region()
			target = Vector2(cr.x, cr.z)
		walk_at(target.x, target.y, _yaw)
	else:
		_unshake()
		driving = false
		walk_mode = false
		if avatar_rig != null:
			avatar_rig.sync_walker(0.0, false, first_person, Vector3.ZERO, _yaw, false)
		if first_person or cam.position.distance_to(walker.position) < 2.5:
			var back := Basis(Vector3.UP, _yaw) * Vector3(0, 0, 1)
			cam.position = walker.position + back * 14.0 + Vector3(0, 8.0, 0)
			_pitch = clampf(_pitch, -PITCH_LIMIT, -0.15)
		_apply_fly_basis()
		stream.refresh_flora_at(cam_region())


func _min_fly_reg_y(pt_reg: Vector3, clear_m := 1.2) -> float:
	if stream == null:
		return -INF
	var rm := stream.monastery_room_at(pt_reg, 1.4)
	if not rm.is_empty():
		return float(rm["floor_reg_y"]) + 0.45
	var gh := stream.height_at(pt_reg.x, pt_reg.z)
	return (gh + clear_m) if is_finite(gh) else -INF


func set_view_region(eye_reg: Vector3, target_reg: Vector3, as_walk := false, exact_eye := false) -> void:
	driving = false
	var focus := target_reg if as_walk else eye_reg
	_ensure_stream_at(focus.x, focus.z)
	var diff := target_reg - eye_reg
	var hlen := Vector2(diff.x, diff.z).length()
	if hlen > 0.01:
		_yaw = atan2(-diff.x, -diff.z)
		_pitch = clampf(atan2(diff.y, hlen), -PITCH_LIMIT, PITCH_LIMIT)
	if as_walk:
		walk_at(target_reg.x, target_reg.z, _yaw)
	else:
		_unshake()
		walk_mode = false
		var ey := eye_reg.y
		if not exact_eye:
			var min_y := _min_fly_reg_y(eye_reg, 2.0)
			if is_finite(min_y):
				ey = maxf(ey, min_y)
		cam.position = stream.local(eye_reg.x, ey, eye_reg.z)
		var in_rm := not stream.monastery_room_at(eye_reg, 1.4).is_empty()
		var sy := stream.height_at(target_reg.x, target_reg.z)
		var wy := (target_reg.y if (exact_eye or in_rm or not is_finite(sy)) else sy) + HEIGHT
		walker.position = stream.local(target_reg.x, wy, target_reg.z)
		walker.velocity = Vector3.ZERO
		if avatar_rig != null:
			avatar_rig.sync_walker(0.0, false, first_person, Vector3.ZERO, _yaw, false)
		_apply_fly_basis()
		stream.refresh_flora_at(cam_region())


func fly_to_point(pt_reg: Vector3, dist := 85.0) -> void:
	var pitch := -0.42
	var back := Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, pitch) * Vector3(0, 0, dist)
	set_view_region(pt_reg + back, pt_reg, false)


func to_ground() -> void:
	var f := focus_region_xz()
	walk_at(f.x, f.y, _yaw)


func drive(points: Array, v: float) -> void:
	if points.size() > 0 and not walk_mode:
		walk_at(float(points[0][0]), float(points[0][1]), _yaw)
	route = points
	route_i = 0
	speed = v
	driving = route.size() > 0


func region_xz() -> Vector2:
	var r: Array = stream.region(walker.position)
	return Vector2(r[0], r[2])


func cam_region() -> Vector3:
	var r: Array = stream.region(cam.position)
	return Vector3(float(r[0]), float(r[1]), float(r[2]))


func focus_region_xz() -> Vector2:
	if walk_mode:
		return region_xz()
	var c := cam_region()
	return Vector2(c.x, c.z)


func look_dir() -> Vector3:
	return -(Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, _pitch)).z.normalized()


func look_region(dist := 50.0) -> Vector3:
	return cam_region() + look_dir() * dist


func feet_y() -> float:
	return float(stream.region(walker.position)[1]) - HEIGHT * 0.5


func fly_speed_mps() -> float:
	var cr := cam_region()
	var rm := stream.monastery_room_at(cr, 1.4)
	if not rm.is_empty():
		return 6.5 * speed_mul
	var gh := stream.height_at(cr.x, cr.z)
	var agl := maxf(cr.y - gh, 6.0) if is_finite(gh) else maxf(absf(cr.y), 25.0)
	return clampf(agl * 0.9, 14.0, 18000.0) * speed_mul


func _on_rebased(delta: Vector3) -> void:
	walker.position += delta
	cam.position += delta


func _update_cam_near() -> void:
	if cam == null:
		return
	if walk_mode:
		cam.near = 0.2
		return
	var cr := cam_region()
	if stream != null and not stream.monastery_room_at(cr, 1.4).is_empty():
		cam.near = 0.16
		return
	var gh := stream.height_at(cr.x, cr.z) if stream != null else NAN
	var agl := maxf(cr.y - gh, 0.0) if is_finite(gh) else absf(cr.y)
	cam.near = clampf(0.2 + maxf(agl - 30.0, 0.0) * 0.0025, 0.2, 2.0)


func _apply_fly_basis() -> void:
	cam.basis = Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, _pitch)
	_update_cam_near()


func _rescue_under_terrain() -> void:
	if not stream.collide:
		return
	var w_arr: Array = stream.region(walker.position)
	var w_reg := Vector3(float(w_arr[0]), float(w_arr[1]), float(w_arr[2]))
	var rm := stream.monastery_room_at(w_reg, 1.6)
	if bool(rm.get("vault", false)):
		return
	var rxz := Vector2(w_reg.x, w_reg.z)
	var gh := stream.height_at(rxz.x, rxz.y)
	if is_inside_tree() and get_world_3d() != null:
		var sp := get_world_3d().direct_space_state
		var from_p := walker.global_position
		var to_p := from_p + Vector3(0.0, 48.0, 0.0)
		var q := PhysicsRayQueryParameters3D.create(from_p, to_p)
		q.exclude = [walker.get_rid()]
		q.hit_back_faces = true
		var hit := sp.intersect_ray(q)
		if not hit.is_empty():
			var col = hit.get("collider")
			if col is Node and (col as Node).get_parent() != null and (col as Node).get_parent().name == "Terrain":
				walker.global_position.y = (hit["position"] as Vector3).y + HEIGHT * 0.5 + 0.06
				if walker.velocity.y < 0.0:
					walker.velocity.y = 0.0
				floor_rescues += 1
				return
	if not walker.is_on_floor() and is_finite(gh) and feet_y() < gh - 6.0:
		walker.position.y = stream.local(rxz.x, gh + HEIGHT * 0.5 + 0.08, rxz.y).y
		if walker.velocity.y < 0.0:
			walker.velocity.y = 0.0
		floor_rescues += 1


func _physics_process(dt: float) -> void:
	if stream == null:
		return
	var t_phys := Time.get_ticks_usec()
	_unshake()
	var inter := interactive and keyboard_enabled
	if inter:
		if not _feel_ready:
			_feel_setup()
		var lv := KInput.look_vector()   # the pad's right stick (the mouse comes through look_drag from the host)
		if lv != Vector2.ZERO:
			look_drag(lv.x * dt, lv.y * dt)
	if walk_mode:
		var dir := Vector3.ZERO
		var iv := Vector2.ZERO
		if driving:
			var here: Array = stream.region(walker.position)
			while route_i < route.size():
				var p: Array = route[route_i]
				var dx: float = float(p[0]) - here[0]
				var dz: float = float(p[1]) - here[2]
				if sqrt(dx * dx + dz * dz) > maxf(2.0, speed * dt * 1.5):
					dir = Vector3(dx, 0, dz).normalized()
					break
				route_i += 1
			if route_i >= route.size():
				driving = false
		elif inter:
			iv = KInput.move_vector()   # WASD / arrows: length 1; the left stick: its deflection
		var run_mul := 5.0 if inter and Input.is_action_pressed("k_sprint") else (0.35 if inter and Input.is_key_pressed(KEY_CTRL) else 1.0)
		var road_mul := 1.0
		if not driving and stream != null:
			var r_xz := region_xz()
			road_mul = stream.road_speed_at(r_xz.x, r_xz.y)
		var v := speed * speed_mul * run_mul * road_mul
		if inter and not driving:
			_hvel = hvel_step(_hvel, move_velocity(iv, _yaw, v), v, dt)
		else:
			_hvel = dir * v
		walker.velocity.x = _hvel.x
		walker.velocity.z = _hvel.z
		var on_floor := walker.is_on_floor()
		if jump_step(_jump, on_floor, inter and Input.is_action_just_pressed("k_jump"), inter and Input.is_action_pressed("k_jump"), dt):
			walker.velocity.y = JUMP_V
		elif on_floor:
			walker.velocity.y = 0.0
		else:
			walker.velocity.y -= GRAVITY * dt
		var fall_v := -walker.velocity.y
		var t_move := Time.get_ticks_usec()
		_step_up(Vector3(walker.velocity.x, 0, walker.velocity.z) * dt)
		walker.move_and_slide()
		_rescue_under_terrain()
		if interactive and not on_floor and fall_v > LAND_RUMBLE and walker.is_on_floor():   # a landing: felt by how hard
			KRumble.play("land", clampf(fall_v / 10.0, 0.0, 1.0))
			if fall_v > LAND_SHAKE:
				KCamFeel.add_trauma(clampf((fall_v - LAND_SHAKE) / 14.0, 0.0, 0.5))
		move_ms = (Time.get_ticks_usec() - t_move) / 1000.0
		if dir.length() > 0 and not interactive:
			_yaw = atan2(dir.x, dir.z) + PI
		if _force_third_person_cli:
			first_person = false
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, walk_mode, first_person, Vector3(walker.velocity.x, 0.0, walker.velocity.z), _yaw, run_mul > 1.5)
		_follow(false)
	else:
		move_ms = 0.0
		if avatar_rig != null:
			avatar_rig.sync_walker(dt, false, first_person, Vector3.ZERO, _yaw, false)
		if interactive and keyboard_enabled:
			var mv := Vector3.ZERO
			var b := Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, _pitch)
			var fwd := -b.z
			var rgt := b.x
			var fiv := KInput.move_vector()   # keys: length 1 (as before); the left stick: its deflection scales the speed
			mv += fwd * -fiv.y + rgt * fiv.x
			if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE): mv += Vector3.UP
			if Input.is_key_pressed(KEY_Q): mv -= Vector3.UP
			if mv.length_squared() > 1e-6:
				var mul := 4.0 if Input.is_action_pressed("k_sprint") else (0.25 if Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_ALT) else 1.0)
				cam.position += mv.limit_length(1.0) * (fly_speed_mps() * mul * dt)
			var cr := cam_region()
			var min_ry := _min_fly_reg_y(cr, 1.2)
			if is_finite(min_ry):
				var min_local_y := stream.local(cr.x, min_ry, cr.z).y
				if cam.position.y < min_local_y:
					cam.position.y = min_local_y
			walker.position = Vector3(cam.position.x, cam.position.y, cam.position.z)
		_apply_fly_basis()
	if interactive or KCamFeel.trauma > 0.0:
		_shake_off = KCamFeel.apply(cam, dt)   # blasts, thunder, hard landings: KCamFeel.add_trauma from anywhere
	stream.poll()   # attach what the worker finished
	steps += 1
	_t += dt
	_anim_t += dt
	stream.update_monastery_anim(_anim_t)
	_grass_t += dt
	if _grass_t >= 0.25:
		_grass_t = 0.0
		if stream.threaded:
			stream.request_grass_async(cam_region())
		else:
			stream.update_grass_near(cam_region(), false)
	if _t >= UPDATE_EVERY:
		_t = 0.0
		var t0 := Time.get_ticks_usec()
		var r := stream.update(focus_region_xz(), LOAD_R, KEEP_R)
		var cr_now := cam_region()
		if not is_finite(stream._last_flora_cam.x):
			stream.refresh_flora_at(cr_now)
		elif cr_now.distance_squared_to(stream._last_flora_cam) >= 3025.0:
			if stream.threaded:
				stream.request_flora_async(cr_now)
			else:
				stream.refresh_flora_at(cr_now)
		else:
			if stream.threaded:
				stream.request_grass_async(cr_now)
			else:
				stream.update_grass_near(cr_now, false)
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		if (r["loaded"] as Array).size() + (r["unloaded"] as Array).size() > 0:
			updates.append({"ms": ms, "loaded": r["loaded"], "unloaded": r["unloaded"], "step": steps})
	phys_ms = (Time.get_ticks_usec() - t_phys) / 1000.0
	phys_max = maxf(phys_max, phys_ms)   # a caller timing frames reads and resets these (tests/perf/road_perf.gd)
	move_max = maxf(move_max, move_ms)


# a step up: blocked ahead but clear STEP higher, the walker rises onto it (a kerb, a door sill, the seam where a chunk's
# coarse ground meets a place's finer ground a few centimetres higher); floor snapping brings it down after
func _step_up(motion: Vector3) -> void:
	if motion.length_squared() < 1e-6 or not walker.is_on_floor():
		return
	var t := walker.global_transform
	var col := KinematicCollision3D.new()
	if not walker.test_move(t, motion, col):
		return
	var nrm := col.get_normal()
	if nrm.y < -0.5 or nrm.dot(Vector3.UP) > cos(walker.floor_max_angle):   # downward backface or walkable slope ahead, not a step
		return
	var up := Vector3(0, STEP, 0)
	if walker.test_move(t, up):
		return
	if walker.test_move(t.translated(up), motion):
		return
	walker.global_position += up
	step_ups += 1


func turn(dyaw: float) -> void:
	_yaw += dyaw
	if not walk_mode:
		_apply_fly_basis()


func look_drag(dx: float, dy: float) -> void:
	_yaw -= dx
	_pitch = clampf(_pitch - dy, -PITCH_LIMIT, PITCH_LIMIT)
	if not walk_mode:
		_apply_fly_basis()


func pan_drag(dx: float, dy: float) -> void:
	if walk_mode:
		return
	var cr := cam_region()
	var in_rm := not stream.monastery_room_at(cr, 1.4).is_empty()
	var gh := stream.height_at(cr.x, cr.z)
	var scale_m := 0.014 if in_rm else maxf((cr.y - gh) if is_finite(gh) else 60.0, 8.0) * 0.0022
	var b := cam.basis
	cam.position += (-b.x * dx + b.y * dy) * scale_m
	var cr2 := cam_region()
	var min_ry2 := _min_fly_reg_y(cr2, 1.2)
	if is_finite(min_ry2):
		cam.position.y = maxf(cam.position.y, stream.local(cr2.x, min_ry2, cr2.z).y)


func dolly_wheel(hit_local: Variant, zoom_in: bool, fast := false) -> void:
	if walk_mode:
		var step_d := (2.6 if fast else 1.2) * (-1.0 if zoom_in else 1.0)
		if first_person and not zoom_in:
			first_person = false
			chase_dist = 3.2
		else:
			chase_dist = clampf(chase_dist + step_d, 1.6, 28.0)
			if zoom_in and chase_dist <= 1.7:
				first_person = true
		return
	var k := 0.34 if fast else 0.18
	if hit_local is Vector3:
		var delta: Vector3 = (hit_local as Vector3) - cam.position
		var dlen := delta.length()
		if zoom_in:
			if dlen > 1.8:
				cam.position += delta * k
		else:
			cam.position -= delta * k
	else:
		var step_f := maxf(fly_speed_mps() * (0.45 if fast else 0.22), 2.5)
		cam.position += look_dir() * (step_f if zoom_in else -step_f)
	var cr := cam_region()
	var min_ry := _min_fly_reg_y(cr, 1.2)
	if is_finite(min_ry):
		cam.position.y = maxf(cam.position.y, stream.local(cr.x, min_ry, cr.z).y)


# the camera in Walk mode: 1st-person eye height or 3rd-person orbit behind the walker with spring-arm terrain clearance
func _follow(snap: bool) -> void:
	if _force_third_person_cli:
		first_person = false
	if snap and avatar_rig != null:
		avatar_rig.sync_walker(0.0, walk_mode, first_person, Vector3(walker.velocity.x, 0.0, walker.velocity.z), _yaw, false)
	if not cam.is_inside_tree():
		return
	if snap:
		_unshake()
		_lead = Vector3.ZERO
	_update_cam_near()
	if first_person:
		_lead = Vector3.ZERO
		cam.position = walker.position + Vector3(0.0, HEIGHT * 0.42, 0.0)
		cam.basis = Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, _pitch)
		return
	var pivot := walker.position + Vector3(0.0, 1.25, 0.0)
	# the look-ahead (interactive only): the camera's target leads the walker's real motion a little; the spring arm's
	# ray still starts at the walker, so the lead never carries the camera through a wall
	if interactive and not snap:
		_lead = KCamFeel.lead_step(_lead, walker.get_real_velocity(), get_physics_process_delta_time())
	var aim := pivot + _lead
	var arm_pitch := clampf(_pitch, -1.25, 0.45)
	var arm := Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, arm_pitch) * Vector3(0.0, 0.0, chase_dist)
	var want := aim + arm
	if get_world_3d() != null:
		var sp := get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(to_global(pivot), to_global(want))
		q.exclude = [walker.get_rid()]
		var hit := sp.intersect_ray(q)
		if not hit.is_empty():
			var hp := to_local(hit["position"] as Vector3)
			var safe_d := maxf(pivot.distance_to(hp) - 0.35, 0.8)
			want = pivot + (want - pivot).normalized() * safe_d
	var cr: Array = stream.region(want)
	var want_reg := Vector3(float(cr[0]), float(cr[1]), float(cr[2]))
	var min_ry := _min_fly_reg_y(want_reg, 0.65)
	if is_finite(min_ry):
		want.y = maxf(want.y, stream.local(want_reg.x, min_ry, want_reg.z).y)
	cam.position = want if snap else cam.position.lerp(want, 0.24)
	if cam.position.distance_squared_to(aim) > 1e-4:
		cam.look_at(aim, Vector3.UP)
