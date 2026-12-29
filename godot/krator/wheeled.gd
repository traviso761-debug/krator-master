extends RefCounted
## KWheeled: how a pulled thing on wheels moves. Plain data and static functions, no node of its own, no class_name:
##   const KWheeled := preload("res://krator/wheeled.gd")
##
## A trailer (a cart, a gun, a hand cart) is one axle that follows a hitch point at a fixed drawbar length: the tractrix.
## The axle rolls only along its own heading (no lateral slip), its heading always points at the hitch, each wheel turns
## by the distance it rolled over its radius (backwards when backing), and the wheel on the outside of a turn turns more
## than the one inside (the track width). A wagon is two such links: the front axle turns on its turntable toward the
## hitch, the rear axle follows the front axle's pivot at the wheelbase, and the body lies from the rear axle to the front.
##
##   var cart := KWheeled.new_trailer(length_m, wheel_radius, track_m)       # a state Dictionary
##   var wagon := KWheeled.new_wagon(drawbar_m, wheelbase_m, wheel_radius, track_m, rear_wheel_radius)
##   KWheeled.step(cart, hitch_pos, dt)                # or step(cart, hitch_pos, dt, puller_yaw): see "Backing"
##   KWheeled.pose_node(cart, node, KWheeled.rig_of(node), ground)          # the state on a Node3D, its wheels spun
##
## After step() the state holds (read these; the keys that start with "_" are the model's own):
##   pos            Vector3  the fixed axle's centre (a wagon: its rear axle). x and z are the model's; y is the hitch's
##                           y passed through, because the ground is the caller's (pose_node takes a ground Callable)
##   yaw            float    the heading, radians, Godot's convention: forward is (sin yaw, 0, cos yaw), and +X is LEFT
##   wheel_angle_l / wheel_angle_r   float  each wheel's turn, radians, growing as it rolls forward (never wrapped)
##   roll           float    metres the axle's centre rolled this step, signed (negative: backwards)
##   dyaw           float    how far the heading turned this step
##   slip           float    metres the axle moved sideways this step: about 0 always, except while `jackknifed`
##   speed          float    roll / dt
##   hitch_angle    float    heading minus the puller's heading (when step() was given one), else minus the hitch's
##                           direction of travel
##   jackknifed     bool     the hitch angle is at its limit and was held there this step (the trailer is scrubbing)
##   reseated       bool     this step did not roll: it placed the trailer straight behind the hitch (first step, teleport)
##   hitch          Vector3  the hitch point it was last stepped to
## and a wagon also: front_pos, front_yaw (the front axle's pivot), steer (front_yaw - yaw: the turntable's angle),
## wheel_angle_fl / wheel_angle_fr (the front wheels; wheel_angle_l / _r are the rear pair), and `front` / `rear`, its
## two links, each a trailer state.
##
## Teleports: a first step, or a hitch that jumped more than state["teleport_m"] (4 m), seats the trailer straight
## behind the hitch (along puller_yaw when given, else along its own heading) and rolls nothing. needs_seat() and
## seat() let a caller seat it on a heading of its own choosing.
##
## Backing: a hitch that moves toward the axle pushes it. The push is integrated in pieces of SUB_M, so a trailer never
## flips end for end in one step: it swings round over metres of travel, as a pushed trailer does. Give step() the
## puller's own heading (`puller_yaw`) and the angle between the two is also limited to state["jack_max"] (60 degrees):
## past it the angle may not grow, `jackknifed` is set, and the axle is dragged sideways (`slip` shows how far) until
## the puller draws forward again. Without puller_yaw there is nothing to jack-knife against and no limit is applied.

const SUB_M := 0.02            ## the hitch's move is integrated in pieces no longer than this
const MAX_SUB := 512
const TELEPORT_M := 4.0
const JACK_MAX := 1.0471975512  ## 60 degrees
const WAGON_LOCK := 1.3089969390  ## 75 degrees: how far a wagon's turntable may turn against its body
const STEER_SHOW_MAX := 0.7853981634  ## 45 degrees: the most a rig's front wheels are drawn turned (spin_wheels)
const LEAN_MAX := 0.75                ## the sine of the most an axle leans over ("lean" in a rig)


static func new_trailer(length_m: float, wheel_radius: float = 0.5, track_m: float = 1.4) -> Dictionary:
	return {
		"kind": "trailer",
		"length": maxf(0.05, length_m),
		"radius": maxf(0.01, wheel_radius),
		"track": maxf(0.0, track_m),
		"jack_max": JACK_MAX,
		"teleport_m": TELEPORT_M,
		"seated": false,
		"pos": Vector3.ZERO,
		"yaw": 0.0,
		"hitch": Vector3.ZERO,
		"wheel_angle_l": 0.0,
		"wheel_angle_r": 0.0,
		"roll": 0.0,
		"dyaw": 0.0,
		"slip": 0.0,
		"speed": 0.0,
		"hitch_angle": 0.0,
		"jackknifed": false,
		"reseated": false,
		"odometer": 0.0,
		"_x": 0.0, "_z": 0.0, "_hx": 0.0, "_hz": 0.0,
	}


## A four-wheeled wagon: `drawbar_m` from the hitch to the front axle's pivot, `wheelbase_m` from there to the rear axle.
static func new_wagon(drawbar_m: float, wheelbase_m: float, wheel_radius: float = 0.5, track_m: float = 1.4, rear_wheel_radius: float = -1.0) -> Dictionary:
	var front := new_trailer(drawbar_m, wheel_radius, track_m)
	var rear := new_trailer(wheelbase_m, rear_wheel_radius if rear_wheel_radius > 0.0 else wheel_radius, track_m)
	rear["jack_max"] = WAGON_LOCK
	rear["teleport_m"] = INF
	return {
		"kind": "wagon",
		"front": front,
		"rear": rear,
		"drawbar": float(front["length"]),
		"wheelbase": float(rear["length"]),
		"teleport_m": TELEPORT_M,
		"seated": false,
		"pos": Vector3.ZERO,
		"yaw": 0.0,
		"front_pos": Vector3.ZERO,
		"front_yaw": 0.0,
		"steer": 0.0,
		"hitch": Vector3.ZERO,
		"wheel_angle_l": 0.0,
		"wheel_angle_r": 0.0,
		"wheel_angle_fl": 0.0,
		"wheel_angle_fr": 0.0,
		"roll": 0.0,
		"dyaw": 0.0,
		"slip": 0.0,
		"speed": 0.0,
		"hitch_angle": 0.0,
		"jackknifed": false,
		"reseated": false,
		"odometer": 0.0,
	}


## the unit vector a heading faces
static func forward(yaw: float) -> Vector3:
	return Vector3(sin(yaw), 0.0, cos(yaw))


## true when step() would seat the trailer instead of rolling it: never stepped, or the hitch has jumped
static func needs_seat(state: Dictionary, hitch_pos: Vector3) -> bool:
	if not bool(state.get("seated", false)):
		return true
	var h: Vector3 = state["hitch"]
	return Vector2(hitch_pos.x - h.x, hitch_pos.z - h.z).length() > float(state.get("teleport_m", TELEPORT_M))


## Places the trailer straight behind the hitch on the heading `yaw`, rolling nothing (the wheels keep their angles).
static func seat(state: Dictionary, hitch_pos: Vector3, yaw: float) -> void:
	if str(state.get("kind", "trailer")) == "wagon":
		var front: Dictionary = state["front"]
		var rear: Dictionary = state["rear"]
		seat(front, hitch_pos, yaw)
		seat(rear, front["pos"] as Vector3, yaw)
		state["seated"] = true
		_wagon_out(state, hitch_pos, 0.0)
		state["reseated"] = true
		return
	var len_m: float = float(state["length"])
	var hx: float = float(hitch_pos.x)
	var hz: float = float(hitch_pos.z)
	state["_hx"] = hx
	state["_hz"] = hz
	state["_x"] = hx - len_m * sin(yaw)
	state["_z"] = hz - len_m * cos(yaw)
	state["yaw"] = wrapf(yaw, -PI, PI)
	state["pos"] = Vector3(float(state["_x"]), hitch_pos.y, float(state["_z"]))
	state["hitch"] = hitch_pos
	state["roll"] = 0.0
	state["dyaw"] = 0.0
	state["slip"] = 0.0
	state["speed"] = 0.0
	state["hitch_angle"] = 0.0
	state["jackknifed"] = false
	state["seated"] = true
	state["reseated"] = true


## Moves the trailer (or wagon) for a hitch now at `hitch_pos`. `puller_yaw` is the heading of whatever pulls it, when
## it has one (a beast, a person, a tractor): it seats the trailer after a teleport and limits the jack-knife.
static func step(state: Dictionary, hitch_pos: Vector3, dt: float, puller_yaw: float = NAN) -> void:
	if str(state.get("kind", "trailer")) == "wagon":
		_step_wagon(state, hitch_pos, dt, puller_yaw)
		return
	if needs_seat(state, hitch_pos):
		seat(state, hitch_pos, puller_yaw if is_finite(puller_yaw) else float(state["yaw"]))
		return
	state["reseated"] = false
	var len_m: float = float(state["length"])
	var half_track: float = float(state["track"]) * 0.5
	var radius: float = float(state["radius"])
	var jack: float = float(state.get("jack_max", JACK_MAX))
	var use_jack: bool = is_finite(puller_yaw)
	var ax: float = float(state["_x"])
	var az: float = float(state["_z"])
	var yaw: float = float(state["yaw"])
	var hx0: float = float(state["_hx"])
	var hz0: float = float(state["_hz"])
	var dx: float = float(hitch_pos.x) - hx0
	var dz: float = float(hitch_pos.z) - hz0
	var move: float = sqrt(dx * dx + dz * dz)
	var roll: float = 0.0
	var slip: float = 0.0
	var turned: float = 0.0
	var wl: float = float(state["wheel_angle_l"])
	var wr: float = float(state["wheel_angle_r"])
	if move > 1e-9:
		var n: int = clampi(int(ceil(move / SUB_M)), 1, MAX_SUB)
		var jk: bool = false
		for i: int in range(1, n + 1):
			var hx: float = hx0 + dx * float(i) / float(n)
			var hz: float = hz0 + dz * float(i) / float(n)
			var vx: float = hx - ax
			var vz: float = hz - az
			var dist: float = sqrt(vx * vx + vz * vz)
			if dist < 1e-9:
				continue
			# the axle is drawn (or pushed) along the line to the hitch until the drawbar is its own length again
			var yaw1: float = atan2(vx, vz)
			if use_jack:
				var phi0: float = wrapf(yaw - puller_yaw, -PI, PI)
				var phi1: float = wrapf(yaw1 - puller_yaw, -PI, PI)
				if absf(phi1) > jack and absf(phi1) > absf(phi0) + 1e-12:
					yaw1 = puller_yaw + signf(phi1) * maxf(absf(phi0), jack)
					jk = true
			var nx: float = hx - len_m * sin(yaw1)
			var nz: float = hz - len_m * cos(yaw1)
			var dyaw: float = wrapf(yaw1 - yaw, -PI, PI)
			var mid: float = yaw + dyaw * 0.5
			var ds: float = (nx - ax) * sin(mid) + (nz - az) * cos(mid)
			slip += absf((nx - ax) * cos(mid) - (nz - az) * sin(mid))
			roll += ds
			turned += dyaw
			# turning left (yaw grows) the left wheel is the inner one
			wl += (ds - dyaw * half_track) / radius
			wr += (ds + dyaw * half_track) / radius
			ax = nx
			az = nz
			yaw = wrapf(yaw1, -PI, PI)
		state["jackknifed"] = jk
	state["_x"] = ax
	state["_z"] = az
	state["_hx"] = float(hitch_pos.x)
	state["_hz"] = float(hitch_pos.z)
	state["yaw"] = yaw
	state["pos"] = Vector3(ax, hitch_pos.y, az)
	state["hitch"] = hitch_pos
	state["wheel_angle_l"] = wl
	state["wheel_angle_r"] = wr
	state["roll"] = roll
	state["dyaw"] = turned
	state["slip"] = slip
	state["speed"] = roll / dt if dt > 1e-9 else 0.0
	state["odometer"] = float(state["odometer"]) + roll
	if use_jack:
		state["hitch_angle"] = wrapf(yaw - puller_yaw, -PI, PI)
	elif move > 1e-9:
		state["hitch_angle"] = wrapf(yaw - atan2(dx, dz), -PI, PI)


static func _step_wagon(state: Dictionary, hitch_pos: Vector3, dt: float, puller_yaw: float) -> void:
	var front: Dictionary = state["front"]
	var rear: Dictionary = state["rear"]
	if needs_seat(state, hitch_pos):
		seat(state, hitch_pos, puller_yaw if is_finite(puller_yaw) else float(state["yaw"]))
		return
	step(front, hitch_pos, dt, puller_yaw)
	# the turntable's pivot leads the rear axle; the body may not fold against the turntable past its lock
	step(rear, front["pos"] as Vector3, dt, float(front["yaw"]))
	_wagon_out(state, hitch_pos, dt)


static func _wagon_out(state: Dictionary, hitch_pos: Vector3, dt: float) -> void:
	var front: Dictionary = state["front"]
	var rear: Dictionary = state["rear"]
	state["pos"] = rear["pos"]
	state["yaw"] = rear["yaw"]
	state["front_pos"] = front["pos"]
	state["front_yaw"] = front["yaw"]
	state["steer"] = wrapf(float(front["yaw"]) - float(rear["yaw"]), -PI, PI)
	state["hitch"] = hitch_pos
	state["wheel_angle_l"] = rear["wheel_angle_l"]
	state["wheel_angle_r"] = rear["wheel_angle_r"]
	state["wheel_angle_fl"] = front["wheel_angle_l"]
	state["wheel_angle_fr"] = front["wheel_angle_r"]
	state["roll"] = rear["roll"]
	state["dyaw"] = rear["dyaw"]
	state["slip"] = maxf(float(front["slip"]), float(rear["slip"]))
	state["speed"] = float(rear["roll"]) / dt if dt > 1e-9 else 0.0
	state["odometer"] = rear["odometer"]
	state["hitch_angle"] = front["hitch_angle"]
	state["jackknifed"] = bool(front["jackknifed"]) or bool(rear["jackknifed"])
	state["reseated"] = false


# ---------------------------------------------------------------------------------------------------------------------
# On a Node3D
# ---------------------------------------------------------------------------------------------------------------------

static func _local_to(root: Node3D, leaf: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = leaf
	while cur != null and cur != root:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


## Reads a rig's wheels off its nodes, by the names the trailer packs use (data/vehicles/frontier_barges_wagons_artillery.glb,
## fellgang_sledges_and_vardos.glb): every wheel is its own node `Pivot_Wheel_*` (L / R, or FL FR RL RR; the pack's
## importer may add a digit), turning about its local X at the hub; a front axle that steers as one node is
## `Pivot_Axle_F*`. `yaw_offset` is PI for a model that faces -Z (the mountain gun, towed by its trail).
## Returns {wheels: [{node, side (+1 left, -1 right), front, radius, fwd, rest}], axle_fwd (the fixed axle, metres ahead
## of the root's origin along the rig's forward: negative is behind), front_fwd (NAN with one axle), four, track,
## radius, front_radius, front_node, front_rest, front_pivot, yaw_offset, hitch_fwd, hitch_y (with `hitch_node`)}.
## A wheel's radius is its hub's height over the root's ground plane; `default_radius` where that is not a height.
static func rig_of(root: Node3D, yaw_offset: float = 0.0, default_radius: float = 0.5, hitch_node: Node3D = null) -> Dictionary:
	var flip: float = -1.0 if absf(wrapf(yaw_offset, -PI, PI)) > PI * 0.5 else 1.0
	var wheels: Array = []
	var fwd_min: float = INF
	var fwd_max: float = -INF
	if root != null:
		for n: Node in root.find_children("Pivot_Wheel_*", "Node3D", true, false):
			var wn := n as Node3D
			if wn == null:
				continue
			var lx: Transform3D = _local_to(root, wn)
			var fwd: float = lx.origin.z * flip
			fwd_min = minf(fwd_min, fwd)
			fwd_max = maxf(fwd_max, fwd)
			wheels.append({
				"node": wn,
				"side": (1.0 if lx.origin.x >= 0.0 else -1.0) * flip,
				"front": false,
				"radius": lx.origin.y if lx.origin.y > 0.05 else default_radius,
				"fwd": fwd,
				"half": absf(lx.origin.x),
				"rest": wn.transform,
			})
	var four: bool = wheels.size() >= 4 and fwd_max - fwd_min > 0.6
	var split: float = (fwd_min + fwd_max) * 0.5
	var axle_fwd: float = 0.0
	var front_fwd: float = 0.0
	var half: float = 0.0
	var rad: float = 0.0
	var front_rad: float = 0.0
	var n_rear: int = 0
	var n_front: int = 0
	var front_pivot := Vector3.ZERO
	for w: Dictionary in wheels:
		if four and float(w["fwd"]) > split:
			w["front"] = true
			front_fwd += float(w["fwd"])
			front_rad += float(w["radius"])
			front_pivot += (w["rest"] as Transform3D).origin
			n_front += 1
		else:
			axle_fwd += float(w["fwd"])
			half += float(w["half"])
			rad += float(w["radius"])
			n_rear += 1
	var front_node: Node3D = null
	if four and root != null:
		front_node = root.find_child("Pivot_Axle_F*", true, false) as Node3D
		if front_node != null:
			for w2: Dictionary in wheels:
				if bool(w2["front"]) and not front_node.is_ancestor_of(w2["node"] as Node):
					front_node = null
					break
	var rig := {
		"wheels": wheels,
		"axle_fwd": axle_fwd / float(n_rear) if n_rear > 0 else 0.0,
		"front_fwd": front_fwd / float(n_front) if n_front > 0 else NAN,
		"four": four and n_front > 0 and n_rear > 0,
		"track": 2.0 * half / float(n_rear) if n_rear > 0 else 1.4,
		"radius": rad / float(n_rear) if n_rear > 0 else default_radius,
		"front_radius": front_rad / float(n_front) if n_front > 0 else default_radius,
		"front_node": front_node,
		"front_rest": front_node.transform if front_node != null else Transform3D.IDENTITY,
		"front_pivot": front_pivot / float(n_front) if n_front > 0 else Vector3.ZERO,
		"steer_max": STEER_SHOW_MAX,
		"yaw_offset": yaw_offset,
	}
	if hitch_node != null and root != null:
		var hx: Transform3D = _local_to(root, hitch_node)
		rig["hitch_fwd"] = hx.origin.z * flip
		rig["hitch_y"] = hx.origin.y
	return rig


## Turns a rig's wheel nodes to the state's wheel angles, and a wagon's front axle to its steer (the node
## `Pivot_Axle_F*` when the rig has one; else the front wheels are carried round the axle's centre, as on a turntable).
## A rig with no wheel nodes is left alone: the angles stay in the state as data.
static func spin_wheels(state: Dictionary, rig: Dictionary) -> void:
	var wheels: Array = rig.get("wheels", []) as Array
	if wheels.is_empty():
		return
	var flip: float = -1.0 if absf(wrapf(float(rig.get("yaw_offset", 0.0)), -PI, PI)) > PI * 0.5 else 1.0
	var is_wagon: bool = str(state.get("kind", "trailer")) == "wagon"
	var lim: float = float(rig.get("steer_max", STEER_SHOW_MAX))
	var steer: float = clampf(float(state.get("steer", 0.0)), -lim, lim) if is_wagon else 0.0
	var front_node := rig.get("front_node") as Node3D
	if front_node != null and is_instance_valid(front_node):
		front_node.transform = (rig["front_rest"] as Transform3D) * Transform3D(Basis(Vector3.UP, steer), Vector3.ZERO)
	var turn := Basis(Vector3.UP, steer)
	var pivot: Vector3 = rig.get("front_pivot", Vector3.ZERO)
	for w: Dictionary in wheels:
		var wn := w.get("node") as Node3D
		if wn == null or not is_instance_valid(wn):
			continue
		var left: bool = float(w["side"]) > 0.0
		var ang: float
		if is_wagon and bool(w["front"]):
			ang = float(state["wheel_angle_fl"]) if left else float(state["wheel_angle_fr"])
		else:
			ang = float(state["wheel_angle_l"]) if left else float(state["wheel_angle_r"])
		var rest: Transform3D = w["rest"]
		var spin := Basis(Vector3.RIGHT, wrapf(ang * flip, -PI, PI))
		if is_wagon and bool(w["front"]) and front_node == null:
			wn.transform = Transform3D(turn * rest.basis * spin, pivot + turn * (rest.origin - pivot))
		else:
			wn.transform = Transform3D(rest.basis * spin, rest.origin)


## The node's transform for a state. The node's origin lies rig["axle_fwd"] behind/ahead of the fixed axle. With a
## `ground` Callable (func(x: float, z: float) -> float) the axle's wheels stand on the ground (the hub rig["radius"]
## over it) and the bed is pitched about the hub so the rig's hitch point (rig["hitch_fwd"], rig["hitch_y"]) rises to
## the hitch's height; a wagon, or a rig with no hitch point, lies along the ground between its axle and what leads it.
## Without `ground`, y is the state's and the bed is level. (The model is flat: on a slope the hitch point comes a few
## centimetres short of the hitch along the ground.)
## Two more keys a caller may set in a trailer's rig. "lean" (true): each wheel stands on the ground under itself, looked at
## along its rim, so that it climbs a kerb and does not cut into it, and the bed leans over with the axle; without it the axle
## is level, on the ground under its middle. "pitch_max" (0.6 rad): how far the bed may tip, for streets steeper than that.
static func node_transform(state: Dictionary, rig: Dictionary = {}, ground: Callable = Callable()) -> Transform3D:
	var yaw: float = float(state["yaw"])
	var yaw_off: float = float(rig.get("yaw_offset", 0.0))
	var flip: float = -1.0 if absf(wrapf(yaw_off, -PI, PI)) > PI * 0.5 else 1.0
	var axle_fwd: float = float(rig.get("axle_fwd", 0.0))
	var p: Vector3 = state["pos"]
	var fwd := forward(yaw)
	if not ground.is_valid():
		return Transform3D(Basis(Vector3.UP, yaw + yaw_off), p - fwd * axle_fwd)
	var hub_h: float = float(rig.get("radius", 0.0))
	var lean: float = 0.0
	var gy: float
	if bool(rig.get("lean", false)):
		var half: float = float(rig["track"]) * 0.5
		var left := Vector3(cos(yaw), 0.0, -sin(yaw))
		var hub_l: float = 0.0
		var hub_r: float = 0.0
		# (a leaning axle has its wheels nearer together on the plan, and standing aslant: where they touch depends on the lean)
		for n: int in 4:
			var out := left * half * cos(lean)
			hub_l = _hub_over(p + out, fwd, hub_h, ground, left, lean)
			hub_r = _hub_over(p - out, fwd, hub_h, ground, left, lean)
			var was := lean
			lean = asin(clampf((hub_l - hub_r) / (half * 2.0), -LEAN_MAX, LEAN_MAX))
			if absf(lean - was) < 0.03:
				break
		# (neither wheel is under the ground, whatever the lean came to)
		gy = maxf(hub_l - half * sin(lean), hub_r + half * sin(lean)) - hub_h
	else:
		gy = float(ground.call(p.x, p.z))
	var hitch: Vector3 = state["hitch"]
	var pitch: float = 0.0
	if str(state.get("kind", "trailer")) == "wagon":
		var lead: Vector3 = state["front_pos"]
		pitch = atan2(float(ground.call(lead.x, lead.z)) - gy, maxf(Vector2(lead.x - p.x, lead.z - p.z).length(), 1e-4))
	elif rig.has("hitch_y") and rig.has("hitch_fwd"):
		var reach: float = float(rig["hitch_fwd"]) - axle_fwd
		var rise: float = float(rig["hitch_y"]) - hub_h
		var bar: float = maxf(sqrt(reach * reach + rise * rise), 1e-4)
		pitch = asin(clampf((hitch.y - gy - hub_h) / bar, -1.0, 1.0)) - atan2(rise, reach)
	else:
		pitch = atan2(float(ground.call(hitch.x, hitch.z)) - gy, maxf(Vector2(hitch.x - p.x, hitch.z - p.z).length(), 1e-4))
	var tip: float = float(rig.get("pitch_max", 0.6))
	pitch = clampf(pitch, -tip, tip)
	# +X is the rig's left, so a nose-up pitch is a negative turn about it (positive for a model that faces -Z), and a lean
	# with the left side up a positive one about +Z
	var basis := Basis(Vector3.UP, yaw + yaw_off) * Basis(Vector3.BACK, lean * flip) * Basis(Vector3.RIGHT, -pitch * flip)
	return Transform3D(basis, Vector3(p.x, gy + hub_h, p.z) - basis * Vector3(0.0, hub_h, axle_fwd * flip))


## how high a wheel's hub is with its rim on the ground and nowhere under it: `at` the hub's place on the plan, rolling along `fwd`,
## and leaning over with its axle by `lean`, the `left` side up
static func _hub_over(at: Vector3, fwd: Vector3, radius: float, ground: Callable, left := Vector3.ZERO, lean := 0.0) -> float:
	var y: float = -INF
	for k: int in range(-6, 7):
		var a: float = float(k) * 0.175
		var q: Vector3 = at + fwd * (radius * sin(a)) + left * (radius * cos(a) * sin(lean))
		y = maxf(y, float(ground.call(q.x, q.z)) + radius * cos(a) * cos(lean))
	return y


## Writes a state on a Node3D (its global transform when it is in the tree, else its own) and spins the rig's wheels.
static func pose_node(state: Dictionary, node: Node3D, rig: Dictionary = {}, ground: Callable = Callable()) -> void:
	if node == null:
		return
	var xf := node_transform(state, rig, ground)
	if node.is_inside_tree():
		node.global_transform = xf
	else:
		node.transform = xf
	spin_wheels(state, rig)
