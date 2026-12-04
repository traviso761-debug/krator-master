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
## The figure draws no launcher (there is no prop model yet: an Ancient launcher is asked of a props session), so the
## arm draws two of its own: a view model under the camera in first person, and the tube on her shoulder otherwise.

const KItems := preload("res://krator/items/kitems.gd")
const ITEM := "rocket_launcher"
const RELOAD := 2.4        # s between rounds (one tube, loaded by hand)
const AIM_RANGE := 220.0   # m: a look at nothing nearer aims at a point this far out
const SHOULDER := Vector3(0.2, -0.12, 0.0)   # the tube's axis from the eye: right of it and just below
const MOUTH := 0.75        # m ahead of the eye the rocket leaves the tube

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


func step(dt: float, cam: Camera3D, first_person: bool, inv: Object, eye: Vector3, d: Vector3) -> void:
	cool = maxf(0.0, cool - dt)
	_kick = maxf(0.0, _kick - dt * 3.0)
	var has := held(inv)
	if rockets != null:
		rockets.clear = 8.0 if first_person and has else 3.0
	if cam != null and view == null and rockets != null and rockets.looks:
		view = _tube(true)
		cam.add_child(view)
		carried = _tube(false)
		add_child(carried)
	if view == null:
		return
	view.visible = has and first_person
	carried.visible = has and not first_person
	# first person: on the right shoulder, low in the view, thrown back a little by each round
	# (the tube's back end, 0.45 m behind its middle, sits just ahead of the eye: never behind the near plane)
	view.position = Vector3(0.27, -0.25, -0.6 + 0.1 * _kick)
	view.rotation = Vector3(0.06 * _kick, 0.0, 0.0)
	if carried.visible:
		var f := d.normalized()
		var right := f.cross(Vector3.UP).normalized() if absf(f.y) < 0.98 else Vector3.RIGHT
		var up := right.cross(f)
		carried.global_transform = Transform3D(Basis(right, up, -f), eye + right * SHOULDER.x + up * (SHOULDER.y + 0.04) + f * 0.05)


## the tube: olive, with its grip, sight and the round's nose in its mouth while loaded (a stand-in for the Ancient prop)
func _tube(fp: bool) -> Node3D:
	var root := Node3D.new()
	root.name = "LauncherView" if fp else "LauncherCarried"
	var olive := StandardMaterial3D.new()
	olive.albedo_color = Color(0.2, 0.24, 0.14)
	olive.roughness = 0.6
	olive.metallic = 0.3
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.1, 0.1, 0.09)
	dark.roughness = 0.45
	dark.metallic = 0.6
	var parts := [
		["tube", CylinderMesh, Vector3(0.0, 0.0, -0.15), 0.06, 1.2, olive],
		["ring_f", CylinderMesh, Vector3(0.0, 0.0, -0.74), 0.072, 0.07, dark],
		["ring_b", CylinderMesh, Vector3(0.0, 0.0, 0.44), 0.075, 0.08, dark],
	]
	for p: Array in parts:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = float(p[3])
		cm.bottom_radius = float(p[3])
		cm.height = float(p[4])
		cm.radial_segments = 20
		mi.mesh = cm
		mi.material_override = p[5]
		mi.rotation.x = PI * 0.5
		mi.position = p[2]
		mi.name = str(p[0])
		root.add_child(mi)
	for b: Array in [["grip", Vector3(0.0, -0.11, -0.1), Vector3(0.035, 0.14, 0.05)], ["sight", Vector3(-0.075, 0.05, -0.3), Vector3(0.04, 0.09, 0.12)]]:
		var bi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = b[2]
		bi.mesh = bm
		bi.material_override = dark
		bi.position = b[1]
		bi.name = str(b[0])
		root.add_child(bi)
	var nose := MeshInstance3D.new()
	var nm := CylinderMesh.new()
	nm.top_radius = 0.0
	nm.bottom_radius = 0.055
	nm.height = 0.16
	nose.mesh = nm
	nose.material_override = olive
	nose.rotation.x = -PI * 0.5
	nose.position.z = -0.82
	nose.name = "Round"
	root.add_child(nose)
	if fp:
		for mi2 in root.find_children("*", "MeshInstance3D", true, false):
			(mi2 as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


func _process(_dt: float) -> void:
	# the round shows in the tube's mouth only while it is loaded
	for t: Node3D in [view, carried]:
		if t != null:
			var r := t.get_node_or_null("Round") as Node3D
			if r != null:
				r.visible = cool <= 0.0
