extends Node3D
## A TAME STALKER OF YUNI (2026-12-23; openworld/PLAN-YUNI-CITY.md section 7): one of the dozen captured Stalkers the
## Yuni have crudely reprogrammed. The Yuni methods are crude: what is left of the machine walks a fixed round of patrol
## posts, halts and faces whoever comes near without a handler's pass, folds into its charging cradle when its cells run
## low, and obeys the handler's wand. It does not hunt, plan or path round things (the wild ones' ambush brain is cut out
## with the collar); now and then it stalls mid-step, twitches and walks on.
##   var s := preload("res://krator/yuni/ytame_stalker.gd").new()
##   s.setup(rec)                      # a record of godot/data/yuni/tame_stalkers.json: {id, rig, armed, post, route, cradle}
##   s.observe(pos, has_pass)          # each frame, for the nearest walker
## States: CRADLED (charging, folded), PATROL (walks the route post to post), HALT (faces an intruder; armed ones raise
## the alarm after `warn_s`), RETURN (to the cradle when charge < `low`), COMMAND (a handler's wand order: go to a point,
## hold, or return). The rig is `res://data/mechs/stalker_rigs.glb` (the wild ones' model) with the Yuni retrofit from
## krator/yuni/yuni_props.gd hung on it (the collar `sk_collar__v0`, or `__v1` red-lamped on the Vault pair, the cell
## pack); without the rig file (an LFS pointer) the state machine runs alone, as the test runs it.

const YuniProps := preload("res://krator/yuni/yuni_props.gd")
const RIGS := "res://data/mechs/stalker_rigs.glb"

enum S { CRADLED, PATROL, HALT, RETURN, COMMAND }

signal alarm(stalker: Node3D, at: Vector3)
signal state_changed(stalker: Node3D, state: int)

var rec: Dictionary = {}
var state: int = S.CRADLED
var route: Array[Vector3] = []
var cradle := Vector3.ZERO
var leg := 0                     # the post it walks to
var charge := 1.0
var speed := 1.1                 # m/s: a slow, stiff walk
var turn_rate := 1.6             # rad/s: it turns on the spot before it walks
var drain := 1.0 / 900.0         # charge per second walking (15 min a full charge)
var recharge := 1.0 / 240.0
var low := 0.18
var halt_r := 7.0                # m: an intruder this near is challenged
var warn_s := 4.0
var armed := false
var stall_every := 37.0          # s: the lobotomy's stall
var _stall := 0.0
var _clock := 0.0
var _halt_t := 0.0
var _intruder := Vector3.ZERO
var _cmd := {}
var rig: Node3D = null
var anim: AnimationPlayer = null


func setup(r: Dictionary, with_rig: bool = true) -> void:
	rec = r
	armed = bool(r.get("armed", false))
	route.clear()
	for p: Variant in r.get("route", []):
		var a := p as Array
		route.append(Vector3(float(a[0]), float(a[1]), float(a[2])))
	var c: Array = r.get("cradle", [0.0, 0.0, 0.0])
	cradle = Vector3(float(c[0]), float(c[1]), float(c[2]))
	position = cradle
	name = str(r.get("id", "tame_stalker"))
	stall_every = 29.0 + float(hash(name) % 17)
	if with_rig:
		_load_rig(str(r.get("rig", "st_blade")))


func _load_rig(variant: String) -> void:
	if not FileAccess.file_exists(RIGS) or FileAccess.get_file_as_bytes(RIGS).size() < 512:
		return
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(RIGS), st) != OK:
		return
	var scene := doc.generate_scene(st) as Node3D
	if scene == null:
		return
	var other := "st_harpooner" if variant == "st_blade" else "st_blade"
	for n in scene.find_children(other, "", true, false):
		n.get_parent().remove_child(n)
		n.free()
	rig = scene
	add_child(rig)
	var aps := rig.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		anim = aps[0] as AnimationPlayer
	# the Yuni retrofit hung on the rig: on the neck bone if there is one, else on the body's top
	var sk_list := rig.find_children("*", "Skeleton3D", true, false)
	var collar := YuniProps.instantiate("sk_collar__v1" if armed else "sk_collar__v0", true)
	var pack := YuniProps.instantiate("sk_cell_pack__v0", false)
	if not sk_list.is_empty():
		var sk := sk_list[0] as Skeleton3D
		var bone := -1
		for i in sk.get_bone_count():
			var bn := sk.get_bone_name(i).to_lower()
			if bn.contains("neck") or bn.contains("head"):
				bone = i
				break
		if bone >= 0 and collar != null:
			var ba := BoneAttachment3D.new()
			ba.bone_idx = bone
			sk.add_child(ba)
			ba.add_child(collar)
			collar = null
	var aabb_top := 1.2
	if collar != null:
		collar.position = Vector3(0.0, aabb_top, 0.25)
		add_child(collar)
	if pack != null:
		pack.position = Vector3(0.0, aabb_top - 0.1, -0.2)
		add_child(pack)
	_play("idle")


func _play(clip: String) -> void:
	if anim == null:
		return
	for lib in anim.get_animation_library_list():
		var full := (str(lib) + "/" + clip) if str(lib) != "" else clip
		if anim.has_animation(full):
			if anim.current_animation != full:
				anim.play(full)
			return


func _set_state(s: int) -> void:
	if s == state:
		return
	state = s
	_halt_t = 0.0
	match s:
		S.CRADLED:
			_play("buried_idle")
		S.PATROL, S.RETURN, S.COMMAND:
			_play("walk")
		S.HALT:
			_play("idle")
	state_changed.emit(self, s)


## a walker near it: `has_pass` true for a handler or someone carrying a pass token
func observe(p: Vector3, has_pass: bool) -> void:
	if state == S.CRADLED or state == S.RETURN or has_pass:
		return
	if Vector2(p.x - position.x, p.z - position.z).length() <= halt_r:
		_intruder = p
		if state != S.HALT:
			_set_state(S.HALT)
	elif state == S.HALT:
		_set_state(S.PATROL)


## the handler's wand: {"go": Vector3} | {"hold": true} | {"return": true} | {"release": true} (back to its round)
func command(c: Dictionary) -> void:
	_cmd = c
	if c.has("return"):
		_set_state(S.RETURN)
	elif c.has("release"):
		_cmd = {}
		_set_state(S.PATROL)
	else:
		_set_state(S.COMMAND)


func wake() -> void:
	if state == S.CRADLED and charge > 0.5:
		_set_state(S.PATROL)


func _walk_to(target: Vector3, dt: float) -> bool:
	var to := Vector3(target.x - position.x, 0.0, target.z - position.z)
	var d := to.length()
	if d < 0.25:
		return true
	var want := atan2(to.x, to.z)
	var dy := wrapf(want - rotation.y, -PI, PI)
	if absf(dy) > 0.08:
		rotation.y += clampf(dy, -turn_rate * dt, turn_rate * dt)
		return false
	rotation.y = want
	position += to / d * minf(d, speed * dt)
	charge = maxf(0.0, charge - drain * dt)
	return false


func step(dt: float) -> void:
	_clock += dt
	match state:
		S.CRADLED:
			charge = minf(1.0, charge + recharge * dt)
		S.PATROL:
			if charge < low:
				_set_state(S.RETURN)
				return
			if _stall > 0.0:
				_stall -= dt
				return
			if fmod(_clock, stall_every) < dt:
				_stall = 1.6
				return
			if route.is_empty():
				return
			if _walk_to(route[leg], dt):
				leg = (leg + 1) % route.size()
		S.HALT:
			_halt_t += dt
			var to := _intruder - position
			rotation.y = atan2(to.x, to.z)
			if armed and _halt_t >= warn_s and _halt_t - dt < warn_s:
				alarm.emit(self, _intruder)
		S.RETURN:
			if _walk_to(cradle, dt):
				_set_state(S.CRADLED)
		S.COMMAND:
			if _cmd.has("go"):
				if _walk_to(_cmd["go"] as Vector3, dt):
					_cmd = {"hold": true}


func _process(dt: float) -> void:
	step(dt)
