class_name KDestructLauncherArm
extends Node3D
## The rocket launcher as a thing a character carries (krator/destruct/PLAN.md, "the launcher in hand"): an item in the
## inventory (ITEM, two-handed), equipped in a hand like any weapon, and fired from her own eyes at what the crosshair is
## on. Its rockets are KDestructRockets', so they hole or level the KDestructWorld's buildings as the tripod's do.
##
##   KDestructLauncherArm.register_item()          once (the item record; "host_drawn": the figure's hands stay empty)
##   var arm := KDestructLauncherArm.new(); add_child(arm); arm.rockets = rk
##   arm.fire(inv, eye, look_dir) -> {ok, why, at, from, kind}   a rocket at what the look meets (a building, the ground)
##   arm.next_warhead() -> String                   "hole" / "heavy" (KDestructRockets.WARHEADS)
##   arm.step(dt, cam, first_person, inv, eye, look_dir)   the reload, the view model on the camera, the carried one
## The figure draws no launcher (the item is host_drawn), so the arm draws the Ancients' tube (KAncientLauncher) twice:
## a view model under the camera in first person, and on her shoulder otherwise.

const KItems := preload("res://krator/items/kitems.gd")
const ITEM := "rocket_launcher"
const RELOAD := 2.4        # s between rounds (one tube, loaded by hand)
const AIM_RANGE := 220.0   # m: a look at nothing nearer aims at a point this far out
const SHOULDER := Vector3(0.3, -0.3, 0.0)   # the tube's axis from the eye: right of it and below
const VIEW_Z := -0.9       # the tube's cradle ahead of the eye in first person (its back, 0.74 m behind, stays in view)
const MOUTH := 1.95        # m ahead of the eye the rocket leaves the tube (VIEW_Z and the tube's mouth, 1.05 on)

var rockets: KDestructRockets = null
var kind := "hole"
var cool := 0.0
var shots := 0
var view: Node3D = null     # first person: under the camera
var carried: Node3D = null  # third person: on her shoulder
var _kick := 0.0


static func register_item() -> void:
	KItems.register(ITEM, {"n": "Rocket launcher", "kg": 7.5, "mat": "steel", "cat": "weapon", "kind": "launcher",
		"hands": 2, "host_drawn": true})


## is it in either hand
static func held(inv: Object) -> bool:
	return inv != null and (str(inv.call("in_hand", "hand_r")) == ITEM or str(inv.call("in_hand", "hand_l")) == ITEM)


func next_warhead() -> String:
	var ks: Array = KDestructRockets.WARHEADS.keys()
	kind = str(ks[(ks.find(kind) + 1) % ks.size()])
	return kind


## what a look from `eye` along `d` meets first: a standing piece of a building, else the ground, else a point far out
func aim_point(eye: Vector3, d: Vector3) -> Vector3:
	var far := eye + d.normalized() * AIM_RANGE
	var best_t := INF
	var at := far
	if rockets != null and rockets.dw != null:
		for b: KDestructible in rockets.dw.buildings:
			var h := b.ray(eye, far)
			if bool(h["hit"]) and float(h["t"]) < best_t:
				best_t = float(h["t"])
				at = h["at"]
	var gy := rockets.ground_y if rockets != null else 0.0
	if far.y < gy and eye.y > gy:
		var tg := (eye.y - gy) / (eye.y - far.y)
		if tg < best_t:
			at = eye.lerp(far, tg)
	return at


## where the rocket leaves the tube: on her shoulder, ahead of the eye
static func mouth(eye: Vector3, d: Vector3) -> Vector3:
	var f := d.normalized()
	var right := f.cross(Vector3.UP).normalized() if absf(f.y) < 0.98 else Vector3.RIGHT
	var up := right.cross(f)
	return eye + right * SHOULDER.x + up * SHOULDER.y + f * MOUTH


## a rocket from the tube at what the look meets; refused without the launcher in hand or while it is reloaded
func fire(inv: Object, eye: Vector3, d: Vector3) -> Dictionary:
	if not held(inv):
		return {"ok": false, "why": "No launcher in hand."}
	if cool > 0.0:
		return {"ok": false, "why": "Reloading."}
	if rockets == null:
		return {"ok": false, "why": "Nothing to fire."}
	var at := aim_point(eye, d)
	var from := mouth(eye, d)
	# (aimed from the mouth at the point the eye's ray met, so it strikes under the crosshair, not beside it)
	if not rockets.fire(from, at + (at - from).normalized() * 0.3, kind):
		return {"ok": false, "why": "It will not fire that way."}
	cool = RELOAD
	shots += 1
	_kick = 1.0
	if rockets.fx != null:
		rockets.fx.spark(from, Color(1.0, 0.7, 0.35))
	return {"ok": true, "at": at, "from": from, "kind": kind}


## the carry on her right shoulder (third person), from her skeleton: the tube rests at REST_Z (on the venturi, just
## ahead of its breech) on top of the shoulder, its axis SEAT_UP above the upper arm's head and SEAT_OUT outward of it
## (clear of the head), level and along her facing, so the spade grips hang in front of her chest; her wrists go onto
## them (KCharFigure.hands_on, the arm's two-bone reach), a little below each grip's middle
const REST_Z := 0.68
const SEAT_UP := 0.17
const SEAT_OUT := 0.06
const GRIP_WRIST := [Vector3(0.22, -0.33, 0.47), Vector3(-0.22, -0.33, 0.47)]   # R, L in the tube's frame
var _on_fig: Node3D = null    # the figure whose hands_on this arm set (let go when she stops carrying it)
var _set_at := {}             # the points it set there, "R" / "L" -> Vector3


## the tube's transform on the figure's right shoulder, facing `f` (level); Transform3D() when it has no skeleton
static func seat(fig: Node3D, f: Vector3) -> Transform3D:
	var sk: Skeleton3D = fig.get("skeleton") if fig != null else null
	if sk == null or not sk.is_inside_tree():
		return Transform3D()
	var ra := sk.find_bone("RightArm")
	var la := sk.find_bone("LeftArm")
	if ra < 0 or la < 0:
		return Transform3D()
	var rp := sk.global_transform * sk.get_bone_global_pose(ra).origin
	var lp := sk.global_transform * sk.get_bone_global_pose(la).origin
	# her facing and her right from her own shoulders, not from a yaw (whose sign is the host's): the right is from the
	# left shoulder to the right one, the facing up × right. `f` only when the shoulders give nothing
	var out := (rp - lp)
	out.y = 0.0
	var fw := Vector3(f.x, 0.0, f.z).normalized()
	if out.length() > 1e-3:
		out = out.normalized()
		fw = Vector3.UP.cross(out).normalized()
	else:
		out = fw.cross(Vector3.UP).normalized()
	var right := out
	var axis_at := rp + Vector3.UP * SEAT_UP + out * SEAT_OUT
	return Transform3D(Basis(right, Vector3.UP, -fw), axis_at + fw * REST_Z)


func step(dt: float, cam: Camera3D, first_person: bool, inv: Object, eye: Vector3, d: Vector3, fig: Node3D = null) -> void:
	cool = maxf(0.0, cool - dt)
	_kick = maxf(0.0, _kick - dt * 3.0)
	var has := held(inv)
	if rockets != null:
		rockets.clear = 8.0 if first_person and has else 3.0
		rockets.back = MOUTH + 1.6 if first_person and has else 1.9
	if cam != null and view == null and rockets != null and rockets.looks:
		view = _tube(true)
		cam.add_child(view)
		carried = _tube(false)
		add_child(carried)
	# her hands go onto the grips only while she carries it in third person; the ones this arm set are let go otherwise
	var xf := seat(fig, d) if has and not first_person else Transform3D()
	var carrying := xf != Transform3D()
	if _on_fig != null and (_on_fig != fig or not carrying):
		if is_instance_valid(_on_fig):
			var ho0: Dictionary = _on_fig.get("hands_on")
			for sd: String in _set_at:
				# (a point someone else has put there since, a haul's, is theirs: left as it is)
				if ho0.get(sd) == _set_at[sd]:
					ho0.erase(sd)
		_on_fig = null
		_set_at = {}
	if carrying:
		var ho: Dictionary = fig.get("hands_on")
		_set_at = {"R": xf * (GRIP_WRIST[0] as Vector3), "L": xf * (GRIP_WRIST[1] as Vector3)}
		for sd2: String in _set_at:
			ho[sd2] = _set_at[sd2]
		_on_fig = fig
	if view == null:
		return
	view.visible = has and first_person
	carried.visible = has and not first_person
	# first person: on the right shoulder, low in the view, thrown back a little by each round
	view.position = Vector3(SHOULDER.x, SHOULDER.y, VIEW_Z + 0.1 * _kick)
	view.rotation = Vector3(0.06 * _kick, 0.0, 0.0)
	if carried.visible:
		if carrying:
			carried.global_transform = xf
		else:
			# (no skeleton to seat it by: by the eye)
			var f := d.normalized()
			var right := f.cross(Vector3.UP).normalized() if absf(f.y) < 0.98 else Vector3.RIGHT
			var up := right.cross(f)
			carried.global_transform = Transform3D(Basis(right, up, -f), eye + right * SHOULDER.x + up * (SHOULDER.y + 0.04) + f * 0.05)



## the Ancients' tube (KAncientLauncher: the launcher's Aim, without its column and legs), with a round in its mouth
## while it is loaded. Its origin is the cradle; the mouth is on its -Z
func _tube(fp: bool) -> Node3D:
	var root := Node3D.new()
	root.name = "LauncherView" if fp else "LauncherCarried"
	var l := KAncientLauncher.launcher()
	var tube := l.get_node("Aim/Tube") as Node3D
	tube.get_parent().remove_child(tube)
	root.add_child(tube)
	l.free()
	var round := KAncientLauncher.rocket()
	round.name = "Round"
	# (its nose just inside the bell)
	round.position.z = KAncientLauncher.MUZZLE_Z + KAncientLauncher.ROCKET_LEN * 0.5 + 0.03
	root.add_child(round)
	if fp:
		for mi in root.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


func _process(_dt: float) -> void:
	# the round shows in the tube's mouth only while it is loaded
	for t: Node3D in [view, carried]:
		if t != null:
			var r := t.get_node_or_null("Round") as Node3D
			if r != null:
				r.visible = cool <= 0.0
