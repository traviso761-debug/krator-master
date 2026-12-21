class_name KDestructLauncherArm
extends Node3D
## The rocket launcher as a thing a character carries (krator/destruct/PLAN.md, "the launcher in hand"): the Ancients'
## shoulder-fired tube (KAncientLauncher.handheld) as a character prop and an item of the same id (ITEM, two-handed),
## equipped in a hand like any weapon. The figure draws it (KCharFigure.hold, from its props row in
## data/characters/godot_native_props.json and its model, PROP_GLB); the arm lays it on her right shoulder each frame
## (KCharFigure.aim_hold: the right hand on its grip, the left on its forend, the pad on the shoulder) and fires it along
## its own axis. In her own eyes a view model of the same tube sits under the camera and fires at what the crosshair is on.
##
##   KDestructLauncherArm.register_item()          once (the item record; the prop's model made if it is missing)
##   var arm := KDestructLauncherArm.new(); add_child(arm); arm.rockets = rk
##   arm.fire(inv, eye, look_dir) -> {ok, why, at, from, kind}   a rocket at what the look meets (a building, the ground)
##   arm.next_warhead() -> String                   "hole" / "heavy" (KDestructRockets.WARHEADS)
##   arm.step(dt, cam, first_person, inv, eye, look_dir, fig, others)   the reload, the view model, the tube laid on her
##       shoulder; `others`: the figures of everyone else holding one, laid on their shoulders too (KCharFigure.hold
##       alone holds it as a rifle at the hip, across her)
##   arm.lay(fig) -> [grip frame, short]             one figure's tube laid on her shoulder (step does it for each)
## The tripod (KDestructRockets.make_launcher, KAncientLauncher.launcher) stays the crew-served one.

const KItems := preload("res://krator/items/kitems.gd")
const ITEM := "ancient_launcher_hand"      # the item's id is the prop's (KInventory.held_want gives KCharFigure.hold ids)
const PROP_GLB := "res://data/characters/pieces/props/ancient_launcher_hand.glb"
const PROP_REV := 2       # the model's revision: raise it when KAncientLauncher.handheld() changes (2: the sight on her eye's side)
const RELOAD := 2.4        # s between rounds (one tube, loaded by hand)
const AIM_RANGE := 220.0   # m: a look at nothing nearer aims at a point this far out
# first person: the view model under the camera, the tube's axis right of the eye and below it, its grip VIEW_Z ahead
# (the venturi behind the eye, out of the view: nothing of it near the camera's near plane is inside the frustum)
const SHOULDER := Vector3(0.25, -0.31, 0.0)   # the grip (the axis H_AXIS_Y above it)
const VIEW_Z := -0.64
const MOUTH := 1.42        # m ahead of the eye the rocket leaves the tube (VIEW_Z and the tube's mouth, 0.78 on)
# third person: the pad's underside (the prop's Shoulder marker) SEAT_UP over the upper arm's head and SEAT_OUT outward
# of it, on the deltoid, so the tube clears her head; level, along her facing
const SEAT_UP := 0.075
const SEAT_OUT := 0.09
const TRUNK := 1.0         # rad her trunk turns, the left shoulder forward (bladed), for the left hand to reach the forend
const SUPPORT_AT := 0.7   # the left hand ahead of the forend's middle (GripL is 0.5), further from her chin
const PAD := Vector3(0.0, -0.014, -0.2)   # the prop's Shoulder marker: the pad's underside, in its grip frame

var rockets: KDestructRockets = null
var kind := "hole"
var cool := 0.0
var shots := 0
var view: Node3D = null     # first person: under the camera
var laid := Transform3D()   # third person: where the arm last laid the tube's grip frame (world); Transform3D() if not
var short := 0.0            # how far her right wrist fell short of the grip, metres (aim_hold)
var drop_elbow := true      # the left elbow dropped under the tube (aim_hold's pole_l); false only to test without it
var _kick := 0.0
var _dressed: Node3D = null # the figure's prop instance this arm last reskinned and loaded
var _props: Array = []      # every holder's prop instance it reskinned (WeakRef), for the round in its mouth


static func register_item() -> void:
	KItems.register(ITEM, {"n": "Ancient shoulder launcher", "kg": 7.5, "mat": "steel", "cat": "weapon", "kind": "rifle",
		"hands": 2})
	ensure_prop()


## the prop's model (git-ignored, as every prop model is): made from KAncientLauncher.handheld() when it is missing, or
## always with `force` (tools/export_ancient_launcher.gd). Plain palette colours, the materials named ancient_<key>;
## the arm puts the library's triplanar materials back on the figure's copy (_dress). Returns OK or an error
static func ensure_prop(force := false) -> int:
	# (a model made before the prop last changed, PROP_REV, is made again: its revision is kept beside it)
	var rev_path := PROP_GLB.get_basename() + ".rev"
	if not force and FileAccess.file_exists(PROP_GLB) and FileAccess.get_file_as_string(rev_path).strip_edges() == str(PROP_REV):
		return OK
	var h := KAncientLauncher.handheld()
	for mi in h.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		for s in mesh.get_surface_count():
			var src := mesh.surface_get_material(s) as StandardMaterial3D
			if src == null:
				continue
			var m := StandardMaterial3D.new()
			m.resource_name = src.resource_name
			var key := src.resource_name.trim_prefix("ancient_")
			m.albedo_color = Color.html(String(KAncientLauncher.COL[String(KAncientLauncher.MATS[key][4])])).srgb_to_linear() \
				if KAncientLauncher.MATS.has(key) else src.albedo_color
			m.metallic = src.metallic
			m.roughness = src.roughness
			if src.emission_enabled:
				m.emission_enabled = true
				m.emission = src.emission
			mesh.surface_set_material(s, m)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PROP_GLB.get_base_dir()))
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_scene(h, st)
	if err == OK:
		err = doc.write_to_filesystem(st, ProjectSettings.globalize_path(PROP_GLB))
	h.free()
	if err == OK:
		var rf := FileAccess.open(rev_path, FileAccess.WRITE)
		if rf != null:
			rf.store_string(str(PROP_REV) + "\n")
	return err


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


## where the rocket leaves the tube in first person: the view model's mouth, ahead of the eye
static func mouth(eye: Vector3, d: Vector3) -> Vector3:
	var f := d.normalized()
	var right := f.cross(Vector3.UP).normalized() if absf(f.y) < 0.98 else Vector3.RIGHT
	var up := right.cross(f)
	return eye + right * SHOULDER.x + up * (SHOULDER.y + KAncientLauncher.H_AXIS_Y) + f * MOUTH


## a rocket from the tube: laid on her shoulder (third person), along the tube's own axis from its mouth; in her own eyes
## at what the look from `eye` along `d` meets. Refused without the launcher in hand or while it is reloaded
func fire(inv: Object, eye: Vector3, d: Vector3) -> Dictionary:
	if not held(inv):
		return {"ok": false, "why": "No launcher in hand."}
	if cool > 0.0:
		return {"ok": false, "why": "Reloading."}
	if rockets == null:
		return {"ok": false, "why": "Nothing to fire."}
	var from := mouth(eye, d)
	var at := aim_point(eye, d)
	if laid != Transform3D():
		var mz := laid * Vector3(0.0, KAncientLauncher.H_AXIS_Y, KAncientLauncher.H_MUZZLE_Z)
		var br := laid * Vector3(0.0, KAncientLauncher.H_AXIS_Y, KAncientLauncher.H_BREECH_Z)
		from = mz
		at = aim_point(mz, mz - br)
	# (aimed from the mouth at the point the ray met, so it strikes under the crosshair, not beside it)
	if not rockets.fire(from, at + (at - from).normalized() * 0.3, kind):
		return {"ok": false, "why": "It will not fire that way."}
	cool = RELOAD
	shots += 1
	_kick = 1.0
	if rockets.fx != null:
		rockets.fx.muzzle(from, at - from, "launcher")
		rockets.fx.spark(from, Color(1.0, 0.7, 0.35))
	return {"ok": true, "at": at, "from": from, "kind": kind}


## where the tube's grip frame goes for the pad to rest on the figure's right shoulder, level along her facing (from her
## shoulders: the right from the left shoulder to the right one, the facing up x right); Transform3D() without a skeleton
static func shoulder_lay(fig: Node3D) -> Transform3D:
	var sk: Skeleton3D = fig.get("skeleton") if fig != null else null
	if sk == null or not sk.is_inside_tree():
		return Transform3D()
	var ra := sk.find_bone("RightArm")
	var la := sk.find_bone("LeftArm")
	if ra < 0 or la < 0:
		return Transform3D()
	var rp := sk.global_transform * sk.get_bone_global_pose(ra).origin
	var lp := sk.global_transform * sk.get_bone_global_pose(la).origin
	# her right from her hips where she has them (the trunk is turned, bladed: TRUNK), else from her shoulders
	var out := rp - lp
	var rl := sk.find_bone("RightUpLeg")
	var ll := sk.find_bone("LeftUpLeg")
	if rl >= 0 and ll >= 0:
		out = sk.global_transform.basis * (sk.get_bone_global_pose(rl).origin - sk.get_bone_global_pose(ll).origin)
	out.y = 0.0
	if out.length() < 1e-3:
		return Transform3D()
	out = out.normalized()
	var fw := Vector3.UP.cross(out).normalized()
	# the grip frame: +Z along the barrel (forward), +Y up the handle, +X = Y x Z (out of the right palm: her left)
	var b := Basis(Vector3.UP.cross(fw), Vector3.UP, fw)
	var pad := rp + Vector3.UP * SEAT_UP + out * SEAT_OUT
	return Transform3D(b, pad - b * PAD)


func step(dt: float, cam: Camera3D, first_person: bool, inv: Object, eye: Vector3, d: Vector3, fig: Node3D = null, others: Array = []) -> void:
	cool = maxf(0.0, cool - dt)
	_kick = maxf(0.0, _kick - dt * 3.0)
	var has := held(inv)
	if rockets != null:
		# (in her own eyes the trail starts far out, or seen down its own axis it whites out the crosshair, and the
		# backblast behind her; on her shoulder from the tube's mouth and its breech, 1.345 m back; the tripod's as it was)
		rockets.clear = (8.0 if first_person else 1.2) if has else 3.0
		rockets.back = (MOUTH + 1.6 if first_person else 1.4) if has else 1.9
	if cam != null and view == null and rockets != null and rockets.looks:
		view = _tube()
		cam.add_child(view)
	# third person: the figure holds it (its hold() from the props row); the arm lays it on her shoulder, after her frame
	laid = Transform3D()
	short = 0.0
	if has and not first_person and fig != null:
		var r := lay(fig)
		laid = r[0]
		short = r[1]
	# everyone else who holds one (not the one walked by hand): laid on the shoulder the same way, or hold() alone would
	# leave it a rifle at the hip, pointing across her (the trigger grip without the pad, the trunk square)
	for o_v: Variant in others:
		var o := o_v as Node3D
		if o != null and o != fig and is_instance_valid(o):
			lay(o)
	if view == null:
		return
	view.visible = has and first_person
	# first person: on the right shoulder, low in the view, thrown back a little by each round
	view.position = Vector3(SHOULDER.x, SHOULDER.y, VIEW_Z + 0.08 * _kick)
	view.rotation = Vector3(0.05 * _kick, PI, 0.0)


## the tube a figure holds laid on her right shoulder (third person, after her frame): her trunk bladed, the grip frame
## where shoulder_lay puts it, the right hand on the grip and the left on the forend (aim_hold), the prop dressed.
## Returns [the grip frame laid (Transform3D() without a skeleton), how far the right wrist fell short]
func lay(fig: Node3D) -> Array:
	if fig == null:
		return [Transform3D(), 0.0]
	if fig.has_method("turn_trunk"):
		fig.call("turn_trunk", TRUNK)
	var xf := shoulder_lay(fig)
	var s := 0.0
	if xf != Transform3D() and fig.has_method("aim_hold"):
		var out := xf.basis.x * -1.0
		# (the right elbow down and out; the left dropped under the tube, so its forearm comes up clear of her chin)
		s = float(fig.call("aim_hold", xf, Vector3.DOWN + out * 0.6, Vector3.DOWN + xf.basis.z * 0.3 - out * 0.2 if drop_elbow else Vector3.ZERO, SUPPORT_AT if drop_elbow else -1.0))
	else:
		xf = Transform3D()
	_dress(fig)
	return [xf, s]


## the figure's copy of the prop (its model plain-coloured) given the library's materials and a round in its mouth
## (once per copy: each holder's has its own)
func _dress(fig: Node3D) -> void:
	var sk: Skeleton3D = fig.get("skeleton")
	var hr := sk.get_node_or_null("HoldR") if sk != null else null
	if hr == null or hr.get_child_count() == 0 or (hr.get_child(0) as Node).get_child_count() == 0:
		return
	var prop := (hr.get_child(0) as Node).get_child(0) as Node3D
	if prop == null or prop.has_meta("klauncher_dressed"):
		return
	prop.set_meta("klauncher_dressed", true)
	_dressed = prop
	_props.append(weakref(prop))
	for mi in prop.find_children("*", "MeshInstance3D", true, false):
		var gm := mi as MeshInstance3D
		for s in gm.mesh.get_surface_count():
			var sm := gm.mesh.surface_get_material(s)
			var key := sm.resource_name.trim_prefix("ancient_") if sm != null else ""
			if KAncientLauncher.MATS.has(key):
				gm.set_surface_override_material(s, KAncientLauncher._mat(key))
	prop.add_child(_round())


## the Ancients' handheld tube, built here (its library materials as they are), with a round in its mouth; the grip
## frame turned to look down the camera's -Z
func _tube() -> Node3D:
	var root := KAncientLauncher.handheld()
	root.name = "LauncherView"
	root.add_child(_round())
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root


## a rocket in the tube's mouth (the grip frame: the barrel along +Z), shown while it is loaded
func _round() -> Node3D:
	var round := KAncientLauncher.rocket()
	round.name = "Round"
	round.rotation.y = PI       # (the rocket's nose is on its -Z)
	round.position = Vector3(0.0, KAncientLauncher.H_AXIS_Y, KAncientLauncher.H_MUZZLE_Z - KAncientLauncher.ROCKET_LEN * 0.5 - 0.03)
	return round


func _process(_dt: float) -> void:
	# the round shows in the tube's mouth only while it is loaded (one arm, one reload: every holder's tube shows it)
	var ts: Array = [view]
	for w_v: Variant in _props:
		ts.append((w_v as WeakRef).get_ref())
	_props = _props.filter(func(w: Variant) -> bool: return (w as WeakRef).get_ref() != null)
	for t_v: Variant in ts:
		var t := t_v as Node3D
		if t != null and is_instance_valid(t):
			var r := t.get_node_or_null("Round") as Node3D
			if r != null:
				r.visible = cool <= 0.0
