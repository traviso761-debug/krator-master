extends SceneTree
## The nightmare urchin's real head on a person of the extraplanar people (krator/character/kchar_extraplanar.gd, "THE NIGHTMARE URCHIN'S HEAD"; the head
## itself is krator/creature/nightmare_urchin.gd), headless:
##   python3 tools/harness.py lock --desc "..." --lane auto --stall 60 -- godot --headless --path godot --script res://tests/character/urchin_head_test.gd
## What is under test is what takes the old head's place: where it sits, that it goes with the head's bone, that it speaks and looks, that the old one is out of
## sight and comes back when it is asked for, and that nobody else gets one. Where the people's pieces are not on disk (they are not in the repository) a ball
## stands in for the old head, with the kit's own record of it: its aura and its zones. Then it says so.

const X := preload("res://krator/character/kchar_extraplanar.gd")
const DIR := "res://data/characters"
const BODY := "mpfb_male"
const ID := "ext4_m_urchin_head"

var fig: KCharFigure = null
var cam: Camera3D = null
var f := 0
var passes := 0
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _process(_dt: float) -> bool:
	f += 1
	if f < 2:
		return false
	if FileAccess.file_exists("%s/pieces/%s/base.glb" % [DIR, BODY]):
		_run()
		print("urchin_head_test: %d passed, %d failed" % [passes, fails])
	else:
		print("SKIP  no body on disk")
	quit(1 if fails > 0 else 0)
	return true


func _path(id: String) -> String:
	return "%s/pieces/%s/%s.glb" % [DIR, BODY, id]


## a ball where the old head was, for a piece that is not on disk
func _stand_in(id: String) -> bool:
	if FileAccess.file_exists(_path(id)):
		return false
	var g := fig.skeleton.get_bone_global_rest(fig.skeleton.find_bone("Head"))
	var ball := SphereMesh.new()
	ball.radius = 0.14
	ball.height = 0.28
	ball.radial_segments = 40
	ball.rings = 24
	var a := ball.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var c1 := PackedFloat32Array()
	for i in v.size():
		v[i] += g.origin + X.URCHIN_AT
		bones.append_array(PackedInt32Array([0, 0, 0, 0]))
		weights.append_array(PackedFloat32Array([1, 0, 0, 0]))
		c1.append_array(PackedFloat32Array([v[i].y, Vector2(v[i].x, v[i].z).length()]))
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_BONES] = bones
	a[Mesh.ARRAY_WEIGHTS] = weights
	a[Mesh.ARRAY_CUSTOM1] = c1
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	mesh.surface_set_material(0, StandardMaterial3D.new())
	mesh.surface_set_name(0, "ext4_urchin_black")
	var skin := Skin.new()
	skin.add_named_bind("Head", g.affine_inverse())
	var b := {"mesh": mesh, "skin": skin, "shapes": PackedInt32Array(), "regions": [false], "ground": null, "verts0": v, "offs0": [], "whole": false, "cover": [], "cover_items": {},
		"y_lo": g.origin.y - 0.05, "y_hi": g.origin.y + 0.25, "joined": null, "blink": -1, "talk_open": -1, "brow_up": -1}
	KCharFigure._cache[_path(id)] = [b]
	KCharFigure._lite_cache[_path(id)] = [b.duplicate()]
	return true


func _head() -> Dictionary:
	for au_v: Variant in fig._kx.get("auras", []):
		if (au_v as Dictionary).has("urchin"):
			return au_v
	return {}


func _old() -> MeshInstance3D:
	for id: String in fig._live:
		if id.contains(ID) and (fig._live[id] as MeshInstance3D).visible:
			return fig._live[id]
	return null


func _go(seconds: float) -> void:
	var n := roundi(seconds / 0.05)
	for _i in n:
		fig._process(0.05)


static func _tris(u: Node) -> int:
	var n := 0
	for c: Node in u.find_children("*", "GeometryInstance3D", true, false):
		var m: Mesh = null
		var times := 1
		if c is MultiMeshInstance3D:
			m = (c as MultiMeshInstance3D).multimesh.mesh
			times = (c as MultiMeshInstance3D).multimesh.instance_count
		elif c is MeshInstance3D:
			m = (c as MeshInstance3D).mesh
		if m != null:
			for s in m.get_surface_count():
				var ix: Variant = m.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
				n += times * ((ix as PackedInt32Array).size() if ix != null else (m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return n


func _run() -> void:
	cam = Camera3D.new()
	root.add_child(cam)
	cam.position = Vector3(0, 1.7, 30.0)
	cam.make_current()
	fig = KCharFigure.new()
	fig.load_body(DIR, BODY)
	root.add_child(fig)
	var it: Variant = KChar.item({"armour": {"head": ID}}, fig.kit, "head")
	ok("the kit knows the urchin's head, and its aura", it != null and str((it as Dictionary)["vfx"]["auras"][0]["kind"]) == "spiky_dark_array")
	if it == null:
		return
	if _stand_in(ID):
		print("      the piece %s is not on disk: a ball stands in for it" % _path(ID))
	var rec := {"people": "extraplanar", "tier": "nightmare_urchin", "armour": {"head": ID}}

	# as it is now
	fig.apply(rec)
	var au := _head()
	ok("it has the real head", not au.is_empty() and (au["urchin"] as Node3D).is_inside_tree())
	if au.is_empty():
		return
	var u: Node3D = au["urchin"]
	var mi := _old()
	ok("the old one is worn, and drawn on no layer", mi != null and mi.visible and mi.layers == 0)
	ok("no flat starburst with it", fig._kx["auras"].size() == 1, "%d auras" % fig._kx["auras"].size())
	var head := fig.skeleton.find_bone("Head")
	var at := fig.skeleton.global_transform * (fig._gp(head).origin + X.URCHIN_AT)
	ok("it sits where the old one did", u.global_position.distance_to(at) < 0.001, "%.4f m off" % u.global_position.distance_to(at))
	ok("and is as large", absf(float((u.get("o") as Dictionary)["r"]) - 0.146) < 0.001)
	_go(1.0)
	var d: Vector3 = u.call("facing")
	ok("its face looks where the person does", d.dot(Vector3(0, 0, 1)) > 0.93, "%.2f" % d.dot(Vector3(0, 0, 1)))
	var n := _tris(u)
	ok("no more than ninety thousand triangles", n > 20000 and n < 90000, str(n))

	# it goes with the head
	var q0 := u.global_transform.basis.get_rotation_quaternion()
	fig.skeleton.set_bone_pose_rotation(head, fig.skeleton.get_bone_pose_rotation(head) * Quaternion(Vector3.UP, 0.7))
	X.update(fig, 0.0)
	var turned := q0.angle_to(u.global_transform.basis.get_rotation_quaternion())
	ok("it turns as the head's bone does", absf(turned - 0.7) < 0.02, "%.2f" % turned)
	fig.rest_pose()
	X.update(fig, 0.0)

	# somebody looks at it, from the side, near; then from behind
	cam.position = u.global_position + Vector3(2.0, 0, 1.6)
	_go(3.0)
	d = u.call("facing")
	var to := (cam.position - u.global_position).normalized()
	ok("it looks at whoever stands beside it", d.dot(to) > 0.95, "%.2f" % d.dot(to))
	cam.position = u.global_position + Vector3(0.3, 0, -2.0)
	_go(3.0)
	d = u.call("facing")
	ok("and does not look through the back of its own head", d.z > 0.3, "%.2f" % d.z)
	cam.position = Vector3(0, 1.7, 30.0)

	# it speaks
	_go(1.0)
	var shut: float = (u.get("now") as Dictionary)["gape"]
	fig.talk_hold = 0.9
	_go(1.0)
	var open: float = (u.get("now") as Dictionary)["gape"]
	ok("its mouth opens when it speaks", shut < 0.15 and open > 0.6, "%.2f, then %.2f" % [shut, open])
	var own := fig.skeleton.get_node_or_null("MouthBag") as Node3D
	ok("and what is in it is not the person's own teeth", own != null and own.get_child(0).get_child_count() == 3 and not own.is_visible_in_tree())
	fig.talk_hold = null

	# the layers' audit is of what is worn: the old head comes back for it
	fig.set_debug_mode(1)
	ok("in the layers' audit the piece itself is seen", mi.layers != 0 and not (au["holder"] as Node3D).is_visible_in_tree())
	fig.set_debug_mode(0)
	ok("and after it the real one again", mi.layers == 0 and (au["holder"] as Node3D).is_visible_in_tree())

	# the whole figure moved to another layer, as a mirror or an indoor lamp asks
	mi.layers = 4
	X.update(fig, 0.0)
	ok("moved to another layer it goes along", mi.layers == 0 and (u.get_node("Ball") as VisualInstance3D).layers == 4)
	mi.layers = 1
	X.update(fig, 0.0)

	# dressed again: one head, not two
	fig.apply(rec)
	var heads := 0
	for c: Node in fig.skeleton.find_children("UrchinHead*", "Node3D", true, false):
		if not c.is_queued_for_deletion():
			heads += 1
	ok("dressed again it has one head", heads == 1 and not is_instance_valid(u), str(heads))
	ok("and remembers the layer of the old one", int(_head().get("was", 0)) == 1, str(_head().get("was", 0)))

	# without it
	fig.apply({"people": "extraplanar", "armour": {}})
	ok("undressed the person has their own teeth again", own != null and own.visible)
	ok("undressed there is none", _head().is_empty() and fig.skeleton.find_children("UrchinHead*", "Node3D", true, false).is_empty())
	for how: String in ["real_urchin", "the switch"]:
		if how == "real_urchin":
			X.real_urchin = false
		else:
			KFxSwitch.set_on("urchin_head", false)
		fig.apply(rec)
		mi = _old()
		var old: Dictionary = fig._kx["auras"][0]
		ok("off (%s): the old one, with its starburst" % how, _head().is_empty() and mi != null and mi.layers == 1 and str(old["kind"]) == "spiky_dark_array" and (old["holder"] as Node3D).get_child_count() == 3)
		X.real_urchin = true
		KFxSwitch.set_on("urchin_head", true)

	# somebody else's: a head of another name with the same aura is left as it was
	var other := (it as Dictionary).duplicate(true)
	other["id"] = "ext4_m_somebody_head"
	other["glb"] = "pieces/%s/ext4_m_somebody_head.glb" % BODY
	(fig.kit["items"] as Array).append(other)
	_stand_in("ext4_m_somebody_head")
	fig.apply({"people": "extraplanar", "armour": {"head": "ext4_m_somebody_head"}})
	ok("nobody else gets one", _head().is_empty() and fig._kx["auras"].size() == 1)
	(fig.kit["items"] as Array).erase(other)

	# in a crowd
	var one := KCharFigure.new()
	one.crowd_lite = true
	one.load_body(DIR, BODY)
	root.add_child(one)
	one.apply(rec)
	fig.free()
	fig = one
	au = _head()
	var m := _tris(au["urchin"]) if not au.is_empty() else 0
	ok("one of a crowd has a lighter one", m > 2000 and m < 26000, str(m))
	one.free()
