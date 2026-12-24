# Headless checks of how Godot 4.7.2's glTF reader names what it reads, and of KratorGltfNames (krator/gltf_names.gd)
# (ASSET-PACK-NOTES.md, "Godot 4.7.2 import"; ASSET-PACK-QUALITY-PLAN.md, findings a and b):
#   godot --headless --path godot --script res://tests/gltf_names_test.gd
# 1. The wrapper: a file whose scene is named as its top node, and an unnamed file whose top node is named as the file,
#    each get a clash. What the reader renames is printed; find_named finds the top node either way.
# 2. Sockets as skin joints: in the rigged fauna a socket (Socket_Halter, HitchSocket, Socket_Rider) is a joint in some
#    animals, so find_child finds no node; N.socket gives a node at the bone, where the bone is.
# Negative: a socket no rig has gives null; "x__v0" is not found as "x__v" (a number in the name is not a rename).
extends SceneTree

const N := preload("res://krator/gltf_names.gd")

var fails := 0
var passes := 0
var _frame := 0


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if pass_:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 1:
		_run()
		return false
	print("gltf_names_test: %s (%d passed, %d failures)" % ["OK" if fails == 0 else "FAILED", passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _gltf_text(scene_name: String, top: String) -> String:
	var sc := {"nodes": [0]}
	if scene_name != "":
		sc["name"] = scene_name
	var js := {"asset": {"version": "2.0"}, "scene": 0, "scenes": [sc],
		"nodes": [{"name": top, "children": [1]}, {"name": "x__v0", "translation": [1.0, 0.0, 0.0]}]}
	return JSON.stringify(js)


func _load_text(path: String, text: String) -> Node:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(path, st) != OK:
		return null
	return doc.generate_scene(st)


func _names(n: Node) -> String:
	var out := String(n.name) + "["
	for c: Node in n.get_children():
		out += _names(c) + " "
	return out.strip_edges() + "]"


func _run() -> void:
	var dir := ProjectSettings.globalize_path("user://gltf_names_test")
	DirAccess.make_dir_recursive_absolute(dir)

	# 1. the wrapper's name against the top node's
	var a := _load_text(dir + "/case_a.gltf", _gltf_text("box", "box"))
	ok("a scene named as its top node reads", a != null)
	if a != null:
		print("  scene 'box', top 'box' -> ", _names(a))
		var top := N.find_named(a, "box")
		ok("find_named finds the top node 'box' under a clashing wrapper", top != null and top != a, _names(a))
		ok("find_named finds the child 'x__v0'", N.find_named(a, "x__v0") != null)
		ok("a number in a name is not a rename: 'x__v' finds nothing", N.find_named(a, "x__v") == null)
		a.free()
	var b := _load_text(dir + "/case_b.gltf", _gltf_text("", "case_b"))
	if b != null:
		print("  unnamed scene, file 'case_b', top 'case_b' -> ", _names(b))
		var top_b := N.find_named(b, "case_b")
		ok("find_named finds the top node named as the file", top_b != null and top_b != b, _names(b))
		b.free()
	var c := _load_text(dir + "/case_c.gltf", _gltf_text("case_c_scene", "case_c"))
	if c != null:
		print("  scene 'case_c_scene', top 'case_c' -> ", _names(c))
		ok("a scene named apart gives a clean pair", String(c.name) == "case_c_scene" and c.get_child(0).name == "case_c", _names(c))
		c.free()

	# the scripts that look names up through KratorGltfNames compile
	for sp: String in ["res://krator/caravan_spawner.gd", "res://krator/ride_cars.gd", "res://skywatch/sw_sim_layer.gd",
			"res://krator/combat/kcombat_stalker.gd", "res://oidong/ov_kit_piece.gd", "res://xanadu/xa_scene_base.gd"]:
		var scr := load(sp) as GDScript
		ok("%s compiles" % sp.get_file(), scr != null and scr.can_instantiate())

	# 2. sockets written as skin joints
	var path := "res://data/vehicles/fauna_rigged.glb"
	if not FileAccess.file_exists(path):
		ok("fauna_rigged.glb is here (git lfs pull it)", false)
		return
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	ok("fauna_rigged.glb reads", doc.append_from_file(path, st) == OK)
	var rig := doc.generate_scene(st)
	root.add_child(rig)
	var donkey := N.find_named(rig, "donkey")
	ok("the donkey is a node", donkey != null)
	if donkey == null:
		return
	var plain := donkey.find_child("Socket_Halter", true, false)
	print("  donkey find_child('Socket_Halter') -> ", plain, " (", plain.get_class() if plain != null else "-", ")")
	var bones := N.socket_bones(donkey, "Socket_")
	print("  donkey socket bones: ", bones)
	var hal := N.socket(donkey, "Socket_Halter")
	ok("socket() gives the donkey's halter", hal != null)
	var head_y := 0.0
	for sk_n: Node in donkey.find_children("*", "Skeleton3D", true, false):
		var sk := sk_n as Skeleton3D
		var hb := sk.find_bone("Head")
		if hb >= 0:
			head_y = (sk.global_transform * sk.get_bone_global_pose(hb)).origin.y
	if hal != null:
		ok("the halter sits at the head, not at the origin", hal.global_position.y > 0.5 and absf(hal.global_position.y - head_y) < 0.6,
			"halter y %.2f, head y %.2f" % [hal.global_position.y, head_y])
	var lead := N.socket(donkey, "Socket_LeadRope")
	ok("socket() gives the donkey's lead rope", lead != null)
	ok("a socket no rig has gives null", N.socket(donkey, "Socket_NoSuchThing") == null)
	var drom := N.find_named(rig, "dromedary")
	if drom != null:
		var rider := N.socket(drom, "Socket_Rider")
		ok("socket() gives the dromedary's saddle, above 1.2 m", rider != null and rider.global_position.y - (drom as Node3D).global_position.y > 1.2,
			("y %.2f" % rider.global_position.y) if rider != null else "null")
	rig.queue_free()
