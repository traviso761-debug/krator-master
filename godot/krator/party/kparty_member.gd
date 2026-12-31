extends Node3D
## One of the player's characters in the world: a figure from a saved character, what it carries (KInventory), where it
## is going, and the marks that show it is the one selected (a ring of black and white at its feet, that reads against
## any ground, and a small arrow over its head). KParty owns and steps its members.

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KCharStride := preload("res://krator/character/kchar_stride.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KItems := preload("res://krator/items/kitems.gd")

## one pace (the owner, 2026-12-04; the Sim master 3d7908894): a body walks travel.walk_ms and runs travel.run_ms's base
## (its own pace, gear and gait multiply it) past movement.run_over metres to go, in a scene as overland; KGamePace
## reads them from the registry, its fallbacks the registry's values until kparams.gd is on this line
static var WALK: float = KGamePace.WALK_MPS                 # m/s, unladen
static var RUN: float = float(KGamePace.RUN["base"])        # a long way to go is run
static var RUN_OVER: float = KGamePace.RUN_OVER_M          # metres (9 until the ruling)
const TURN := 9.0
const TURN_PULL := 2.2                      # between a cart's shafts she comes round slowly, and the cart with her
const HAND_REACH := 3.2                    # walked by hand: an order on a thing this near is done where she stands

signal arrived(member: Node3D, then: Dictionary)

var solids: KTownSolids = null          # a fight in a town: its solids (krator/combat/ktown_solids.gd), never stepped into
var pid := ""
var who := ""
var subtitle := ""
var preset: Dictionary = {}
var fig: KCharFigure = null
var inv: RefCounted = null                  # KInventory
var strength := 15.0
var athletics := 50.0                       # carries more and goes faster (KInventory.athletic_carry, athletic_pace)
var stealth := 50.0                         # going unseen (KCombatStats.stealth while it fights)
var sneaking := false                       # moving quietly: the Sneak use; 60% of its pace
var portrait: Texture2D = null
var selected := false
var manual := false                         # walked by hand (first person): orders do not move it
var look_yaw := NAN                         # walked by hand, the way she looks: her body faces it, whichever way she steps
var path: Array = []                        # Vector3 waypoints still to walk
var then: Dictionary = {}                   # what to do on arriving
var yaw := 0.0
var moving := false
var slaved := false                         # carried along by a haul: the haul places it
var carry_clip := false                     # walks with the arms out for a load
var carry_walk := ""                        # ... or with this clip instead (a body over the shoulder: her hands are put on it)
var pull_clip := false                      # walks leaning into a cart's shafts
var pace := 1.0                             # what a load in the hands costs (a cart pulled near her limit)
var road_pace := 1.0                        # graded road-quality movement speed bonus (1.00 off-road .. 1.22 highway)
var activity := "Idle"
var pose_by: Callable = Callable()          # (member, velocity, dt) -> bool: who poses the figure instead, when it says so (a fight)
var ground_y: Callable = Callable()
var mount: RefCounted = null                # the beast she rides (krator/party/kmount.gd), or null: on foot
var girth := 0.0                            # ridden, how far past a strike's distance a foe on foot stands off (the beast's)
var _run := false
var _dress_dirty := false
var _ring: MeshInstance3D
var _arrow: Sprite3D
var _idle := "idle"
var _once_t := 0.0
var _legs: KCharStride = null               # which clip her legs take at the speed she goes at, and how fast, so her feet hold the ground
var _legs_at := Vector3.ZERO                 # where she was when they were last stepped,
var _went := 0.0                             # and how fast she went then


func setup(p_preset: Dictionary, p_ground: Callable) -> void:
	preset = PlayerAvatar.sanitize_preset(p_preset)
	pid = str(preset.get("id", ""))
	who = str(preset.get("name", "Wayfarer"))
	subtitle = str(preset.get("subtitle", ""))
	ground_y = p_ground
	name = ("Member_" + pid).validate_node_name()
	add_to_group(&"k_trampler")
	var spec := PlayerAvatar.build_combat_spec_from_preset(preset)
	strength = float((spec.get("stats", {}) as Dictionary).get("strength", 15.0))
	athletics = float((spec.get("stats", {}) as Dictionary).get("athletics", 50.0))
	stealth = float((spec.get("stats", {}) as Dictionary).get("stealth", 50.0))
	portrait = PlayerAvatar.get_preset_thumbnail_texture({"id": p_preset["portrait_of"]} if p_preset.has("portrait_of") else preset)      # (portrait_of: another preset's face; sanitize drops it)
	_idle = str(preset.get("idle_clip", "idle"))
	inv = KInventory.new(strength)
	inv.athletics = athletics
	fig = PlayerAvatar.spawn_figure_from_preset(preset, false, true)
	if fig != null and "cloth_steps" in fig:
		fig.set("cloth_steps", 2)            # (real time down to 30 frames a second; under it the cloth slows, the frame does not)
	if fig != null:
		fig.name = "Figure"
		# step() poses the figure, so its own _process stays off. Godot turns processing back on at _ready for a script
		# that overrides _process: set_process(false) before add_child alone left every member's figure posed twice a
		# frame (its IK and cloth run twice, and its clip at double speed)
		fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
		fig.ground = ground_under
		add_child(fig)
		# what the character wears and holds are its items from the start
		inv.wear_from(fig.record, fig.held)
	inv.changed.connect(func(): _dress_dirty = true)
	_build_marks()


func _build_marks() -> void:
	# the ring: white between two black bands, so it reads on sand, grass, stone or snow alike
	_ring = MeshInstance3D.new()
	_ring.name = "SelectRing"
	var q := PlaneMesh.new()
	q.size = Vector2(1.5, 1.5)
	_ring.mesh = q
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;\nuniform float spin = 0.0;\nvoid fragment() {\n\tvec2 p = UV * 2.0 - 1.0;\n\tfloat r = length(p);\n\tfloat a = atan(p.y, p.x) + spin;\n\tfloat band = smoothstep(0.66, 0.69, r) * (1.0 - smoothstep(0.95, 0.98, r));\n\tfloat white = smoothstep(0.745, 0.765, r) * (1.0 - smoothstep(0.875, 0.895, r));\n\tfloat dash = step(0.0, sin(a * 8.0));\n\tALBEDO = vec3(mix(0.0, 1.0, white * mix(1.0, 0.82, dash)));\n\tALPHA = band;\n}\n"
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.render_priority = 4
	_ring.material_override = sm
	_ring.position = Vector3(0.0, 0.04, 0.0)
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.visible = false
	add_child(_ring)
	# the arrow: a white point with a black edge, the same size on the screen at any distance
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(48):
		for x in range(48):
			var half := (40.0 - float(y)) * 0.5        # the triangle narrows downward to a point at y 40
			var dx := absf(float(x) - 23.5)
			if y >= 6 and y <= 40 and dx <= half:
				var edge := minf(half - dx, minf(float(y - 6), 99.0))
				img.set_pixel(x, y, Color(0, 0, 0, 1) if edge < 2.6 or float(40 - y) < 4.0 else Color(1, 1, 1, 1))
	_arrow = Sprite3D.new()
	_arrow.name = "SelectArrow"
	_arrow.texture = ImageTexture.create_from_image(img)
	_arrow.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_arrow.fixed_size = true
	_arrow.pixel_size = 0.0011
	_arrow.no_depth_test = true
	_arrow.shaded = false
	_arrow.render_priority = 6
	_arrow.position = Vector3(0.0, 2.15, 0.0)
	_arrow.visible = false
	add_child(_arrow)


func set_selected(on: bool) -> void:
	selected = on
	if _ring != null:
		_ring.visible = on
	if _arrow != null:
		_arrow.visible = on


func feet() -> Vector3:
	return global_position if is_inside_tree() else position


## the ground under a point of the world, for its figure to lie on (KCharFigure.ground)
func ground_under(p: Vector3) -> float:
	var o := global_position - position
	return (float(ground_y.call(p.x - o.x, p.z - o.z)) if ground_y.is_valid() else position.y) + o.y


func place(at: Vector3, p_yaw: float = NAN) -> void:
	var y: float = float(ground_y.call(at.x, at.z)) if ground_y.is_valid() else at.y
	position = Vector3(at.x, y, at.z)
	if not is_nan(p_yaw):
		yaw = p_yaw
	rotation = Vector3(0.0, yaw, 0.0)


## walk there (by these waypoints, the last the goal), then do `p_then`. One walked by hand is not walked: within
## reach of the goal she does it where she stands (a body picked up, a captive tied); farther, nothing is done
func go_to(points: Array, p_then: Dictionary = {}) -> void:
	if manual and not p_then.is_empty():
		path.clear()
		then = {}
		if not points.is_empty():
			var g: Vector3 = points[points.size() - 1]
			if Vector2(g.x - feet().x, g.z - feet().z).length() <= HAND_REACH:
				_arrive_by_hand.call_deferred(p_then)
		return
	path = points.duplicate()
	then = p_then
	var far := 0.0
	var from := feet()
	for p_v: Variant in path:
		far += Vector2(from.x, from.z).distance_to(Vector2((p_v as Vector3).x, (p_v as Vector3).z))
		from = p_v
	_run = far > RUN_OVER and not pull_clip
	if not pull_clip:
		activity = "Walking" if not _run else "Running"


func _arrive_by_hand(p_then: Dictionary) -> void:
	if p_then.has("yaw") and is_nan(look_yaw):
		yaw = float(p_then["yaw"])
	arrived.emit(self, p_then)


func stop() -> void:
	path.clear()
	then = {}
	moving = false
	activity = "Idle"


## metres a second now: the pace it could make, less what its load costs it
func speed_now() -> float:
	if mount != null:
		# (ridden: the beast's gait, not her legs nor her pack; KMount.speed, the registry's travel.mount)
		return float(mount.call("speed", _run and not sneaking)) * pace * road_pace
	return (WALK if pull_clip else (RUN if _run and not sneaking else WALK)) * float(inv.call("speed")) * pace * road_pace * gait()


## what its athletics and its sneaking make of its pace
func gait() -> float:
	return KInventory.athletic_pace(athletics) * (0.6 if sneaking else 1.0)


## one frame. `manual_vel`: the ground velocity asked for by hand, when it is walked by hand
func step(dt: float, manual_vel: Vector3 = Vector3.ZERO) -> void:
	var _was := position
	var vel := Vector3.ZERO
	if slaved:
		pass                                 # the haul has placed it and set `moving`
	elif manual:
		vel = manual_vel * float(inv.call("speed")) * pace * road_pace * gait()
		if pull_clip and vel.length() > WALK * pace * road_pace:
			vel = vel.normalized() * WALK * pace * road_pace
		moving = vel.length() > 0.2
		if moving:
			position += vel * dt
		if not is_nan(look_yaw) and not pull_clip:
			yaw = look_yaw
		elif moving:
			yaw = lerp_angle(yaw, atan2(vel.x, vel.z), clampf(dt * (TURN_PULL if pull_clip else TURN), 0.0, 1.0))
	elif not path.is_empty():
		var goal: Vector3 = path[0]
		var to := Vector3(goal.x - position.x, 0.0, goal.z - position.z)
		var d := to.length()
		var stride := speed_now() * dt
		if d <= maxf(stride, 0.06):
			position.x = goal.x
			position.z = goal.z
			path.pop_front()
			if path.is_empty():
				moving = false
				if not pull_clip:
					activity = "Idle"
				var t := then
				then = {}
				if t.has("yaw"):
					yaw = float(t["yaw"])
				arrived.emit(self, t)
		else:
			vel = to / d * speed_now()
			position += vel * dt
			yaw = lerp_angle(yaw, atan2(to.x, to.z), clampf(dt * (TURN_PULL if pull_clip else TURN), 0.0, 1.0))
			moving = true
	else:
		moving = false
	var held_up := false                     # by a wall: the legs go by the ground that is left
	if solids != null and not slaved:
		# (the last check: a step never ends inside a town's house, wall or furniture; slid along it, or held)
		var there := position
		position = solids.step_out(_was, position)
		held_up = dt > 0.0 and not position.is_equal_approx(there)
		if held_up:
			vel = Vector3(position.x - _was.x, 0.0, position.z - _was.z) / dt
	if not slaved and ground_y.is_valid():
		position.y = float(ground_y.call(position.x, position.z))
	rotation = Vector3(0.0, yaw, 0.0)
	if _ring != null and _ring.material_override is ShaderMaterial:
		(_ring.material_override as ShaderMaterial).set_shader_parameter("spin", float(Time.get_ticks_msec()) * 0.0006)
	if fig == null:
		return
	if _dress_dirty:
		_dress_dirty = false
		redress()
	if pose_by.is_valid() and bool(pose_by.call(self, vel, dt)):
		return
	if _legs == null or _legs.fig != fig:
		_legs = KCharStride.new(fig)
	var want := _idle
	var rate := 1.0
	var spd := vel.length()
	if slaved and moving and dt > 0.0:           # (as fast as the haul has taken her along)
		spd = Vector2(position.x - _legs_at.x, position.z - _legs_at.z).length() / dt
	_legs_at = position
	var went := _went
	_went = spd
	if moving and spd < 0.5 * went:              # (a point of her path passed: in that frame she goes no farther than it, but her legs go on)
		spd = went
	if mount != null and fig.player.has_animation("sit"):
		want = "sit"                          # (in the saddle, going or standing: the beast's legs do the walking)
	elif _once_t > 0.0:
		_once_t -= dt
		want = fig._clip
	elif moving and not (held_up and spd < 0.2):
		if pull_clip and fig.player.has_animation("pull_handcart"):
			want = "pull_handcart"
			rate = _legs.rate(want, spd)
		elif carry_clip and carry_walk != "" and fig.player.has_animation(carry_walk):
			want = carry_walk
			rate = _legs.rate(want, spd)
		elif carry_clip and fig.player.has_animation("walk_carry"):
			var laden := _legs.gait("walk_carry", spd)   # (a shuffle under it, or a walk, by how fast it goes)
			want = laden[0]
			rate = laden[1]
		elif sneaking and fig.player.has_animation("crouch_walk"):
			want = "crouch_walk"
			rate = _legs.rate(want, spd)
		else:
			var gait_now := _legs.pace(spd)
			want = gait_now[0]
			rate = gait_now[1]
	elif is_talking():
		if fig.player.has_animation("ual_talk"):
			want = "ual_talk"
		elif fig.player.has_animation("talk_open"):
			want = "talk_open"
	if not fig.player.has_animation(want):
		want = "idle"
	if fig._clip != want:
		_legs.change(want)
	# (a hitch's long frame is cut short for the cloth's sake, not for the legs; nor are they for es_heroes.gd's far heroes,
	# stepped every few frames with the time gathered: a foot would slide under a body moved the full step)
	_legs.step(dt, rate)


## speak a line with timed visemes & lip closures (KCharFigure.say), shutting when the sentence finishes
func say(text: String, opts: Dictionary = {}) -> float:
	if fig == null:
		return 0.0
	return fig.say(text, opts)


func stop_say() -> void:
	if fig != null:
		fig.stop_say()
		fig.talking = false


func is_talking() -> bool:
	return fig != null and (fig.talking or fig.is_saying())


## play a clip once (stooping to pick a thing up), then go back to standing or walking
func play_once(clip: String, seconds: float) -> void:
	if fig != null and fig.player.has_animation(clip):
		fig.play(clip)
		_once_t = seconds


## the figure made to match the inventory: what is worn, and what the hands hold (nothing, while they haul)
func redress() -> void:
	if fig == null:
		return
	if bool(inv.call("apply_to", fig.record)):
		fig.hold({})                         # the hands empty while the body is dressed again
		fig.apply(fig.record)
	fig.hold(inv.call("held_want") as Dictionary)


## what the status window shows of this character
func status() -> Dictionary:
	var load: float = inv.call("load_kg")
	var cap: float = inv.call("cap_kg")
	var held := PackedStringArray()
	for hs: String in ["hand_r", "hand_l"]:
		if inv.worn.has(hs):
			held.append(KItems.label(str(inv.worn[hs])))
	return {
		"kind": "npc", "badge": "PARTY", "name": who, "subtitle": subtitle,
		"activity_text": "%s%s" % [activity, ("  ·  holding " + ", ".join(held)) if not held.is_empty() else ""],
		"portrait": portrait,
		"carry": {"cur": load, "max": cap, "speed": inv.call("speed")},
		"equipment": true,
		"need_bars": [{"label": "Strength", "pct": strength}, {"label": "Pace", "pct": float(inv.call("speed")) * pace * gait() * 100.0}],
	}
