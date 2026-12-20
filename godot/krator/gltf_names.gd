class_name KratorGltfNames
extends RefCounted
## Names in a glTF as Godot's reader (GLTFDocument.generate_scene) leaves them (ASSET-PACK-NOTES.md, "Godot 4.7.2 import").
##
## Two things the reader does that a lookup by name trips on:
##  1. It wraps the file in a scene root named after the glTF scene (after the file when the scene is unnamed or
##     "Scene"). Where that name is also a top node's, one of the two is renamed with a number ("horse" -> "horse2"),
##     so find_child("horse") finds nothing. `find_named` also takes the renamed node.
##  2. A skin's joints become Skeleton3D bones, not nodes. A socket written as a joint (Socket_Rider, Socket_Halter,
##     Socket_LeadRope, HitchSocket, Slot_Tack_* in some rigged fauna) is then no node at all. `socket` returns the
##     node when there is one, or a BoneAttachment3D on the bone of that name, made once and named after it.
##
##   KratorGltfNames.find_named(root, "horse")              the node, or the reader's renamed "horse2"
##   KratorGltfNames.socket(animal, "HitchSocket")           a Node3D at the socket, node or bone


## A node by its name as written in the file: exact, then as `validate_node_name` makes it, then the name with the
## number the reader appends on a clash (only when no node has the exact name). Recursive unless `recursive` is false.
static func find_named(root: Node, name_in_file: String, recursive: bool = true) -> Node:
	if root == null or name_in_file == "":
		return null
	var n := root.find_child(name_in_file, recursive, false)
	if n != null:
		return n
	var valid := name_in_file.validate_node_name()
	if valid != name_in_file:
		n = root.find_child(valid, recursive, false)
		if n != null:
			return n
	var nodes: Array[Node] = root.find_children(valid + "*", "", recursive, false)
	for c: Node in nodes:
		if is_renamed(String(c.name), valid):
			return c
	return null


## True when `nm` is `wanted` with the number the reader appends on a clash, 2 or more ("horse2" of "horse", "x__v02"
## of "x__v0"); "x__v0" is not a rename of "x__v".
static func is_renamed(nm: String, wanted: String) -> bool:
	if nm.length() <= wanted.length() or not nm.begins_with(wanted):
		return false
	var tail := nm.substr(wanted.length())
	return tail.is_valid_int() and not tail.begins_with("0") and not tail.begins_with("-") and tail.to_int() >= 2


## The socket `sock` on an imported rig or prop: its node when the file wrote it as a node (or as an empty under a
## bone), else a BoneAttachment3D on the bone of that name (the socket written as a skin joint). Null when neither.
static func socket(root: Node, sock: String) -> Node3D:
	var n := find_named(root, sock) as Node3D
	if n != null:
		return n
	for sk_n: Node in root.find_children("*", "Skeleton3D", true, false):
		var sk := sk_n as Skeleton3D
		var bi := sk.find_bone(sock)
		if bi < 0:
			for b in sk.get_bone_count():
				if is_renamed(sk.get_bone_name(b), sock):
					bi = b
					break
		if bi < 0:
			continue
		var att := BoneAttachment3D.new()
		att.name = sock
		att.bone_name = sk.get_bone_name(bi)
		att.bone_idx = bi
		sk.add_child(att)
		return att
	return null


## Every bone of the rig that is a socket or slot (its name starts with `prefix`): the names a node lookup cannot
## find. A tack slot written as a joint cannot be hidden by hiding a node; the caller is told rather than left silent.
static func socket_bones(root: Node, prefix: String) -> PackedStringArray:
	var out := PackedStringArray()
	if root == null:
		return out
	for sk_n: Node in root.find_children("*", "Skeleton3D", true, false):
		var sk := sk_n as Skeleton3D
		for b in sk.get_bone_count():
			var bn := sk.get_bone_name(b)
			if bn.begins_with(prefix):
				out.append(bn)
	return out
