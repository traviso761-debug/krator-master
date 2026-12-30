# KratorRuinProps: the Ancient ruins' props, furniture, trap and guardian dressing (`res://krator/ruin_props.gd`).
# Reads `res://data/props/ruins/ruin_props.json` (written by `godot/tools/build_ancient_ruins_props.py`) and the kit
# GLBs it names (`ruins_common.glb` for pieces several ruins share, one per site: `gun_prow.glb`, ...), loads them at run time with GLTFDocument, and hands out a
# piece by its dress-record name `<key>__v<n>` (core/delve/22-core-delve-dress.js, KDELVE.DRESS): each instance carries
# its convex `StaticBody3D` (from the `-convcolonly` box), its lamps as OmniLight3D from the manifest, and its
# articulated parts (`Lid_*`) as named child nodes. A GLB still an LFS pointer is skipped (`has_root` is then false).
class_name KratorRuinProps
extends RefCounted

const MANIFEST := "res://data/props/ruins/ruin_props.json"

static var _manifest: Dictionary = {}
static var _protos: Dictionary = {}     # root name -> Node3D prototype
static var _loaded: Dictionary = {}     # glb path -> true


static func manifest() -> Dictionary:
	if _manifest.is_empty() and FileAccess.file_exists(MANIFEST):
		var txt := FileAccess.get_file_as_string(MANIFEST)
		var data: Variant = JSON.parse_string(txt)
		if data is Dictionary:
			_manifest = data
	return _manifest


static func record(root_name: String) -> Dictionary:
	return (manifest().get("pieces", {}) as Dictionary).get(root_name, {}) as Dictionary


static func set_roots(set_name: String) -> PackedStringArray:
	var s: Dictionary = (manifest().get("sets", {}) as Dictionary).get(set_name, {}) as Dictionary
	return PackedStringArray(s.get("roots", []))


static func _is_lfs_pointer(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return true
	var n := f.get_length()
	f.close()
	return n < 512


static func load_glb(glb_path: String) -> int:
	if _loaded.has(glb_path):
		return 0
	_loaded[glb_path] = true
	if not FileAccess.file_exists(glb_path) or _is_lfs_pointer(glb_path):
		push_warning("KratorRuinProps: %s missing or an LFS pointer" % glb_path)
		return 0
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var abs_p := ProjectSettings.globalize_path(glb_path)
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		return 0
	preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
	var scene := doc.generate_scene(st) as Node3D
	if scene == null:
		return 0
	var n := 0
	for ch in scene.get_children():
		if ch is Node3D:
			scene.remove_child(ch)
			var proto := ch as Node3D
			_convert_colliders(proto)
			_protos[String(proto.name)] = proto
			n += 1
	scene.free()
	return n


static func load_set(set_name: String) -> int:
	# A set is a site's view: its pieces may sit in the common file and the site's own, so load every file it names.
	var s: Dictionary = (manifest().get("sets", {}) as Dictionary).get(set_name, {}) as Dictionary
	var n := 0
	for g in s.get("glbs", []):
		n += load_glb(String(g))
	return n


static func has_root(root_name: String) -> bool:
	if not _protos.has(root_name):
		var rec := record(root_name)
		if rec.has("glb"):
			load_glb(String(rec["glb"]))
	return _protos.has(root_name)


static func _convert_colliders(root: Node3D) -> void:
	var meta := {"id": String(root.name), "family": "Ancient ruin prop"}
	root.set_meta("krator_piece_record", meta)
	var to_convert: Array[MeshInstance3D] = []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh != null and String(mi.name).to_lower().ends_with("-convcolonly"):
			to_convert.append(mi)
	for mi in to_convert:
		var sb := StaticBody3D.new()
		sb.name = "Body"
		sb.transform = mi.transform
		var cs := CollisionShape3D.new()
		cs.shape = mi.mesh.create_convex_shape()
		sb.add_child(cs)
		mi.get_parent().add_child(sb)
		mi.get_parent().remove_child(mi)
		mi.free()


## A placed piece: the prototype duplicated, with its lamps lit from the manifest (null if the kit is not loaded).
static func instantiate(root_name: String, with_lights: bool = true) -> Node3D:
	if not has_root(root_name):
		return null
	var inst := (_protos[root_name] as Node3D).duplicate() as Node3D
	if with_lights:
		var i := 0
		for L in (record(root_name).get("lights", []) as Array):
			var d := L as Dictionary
			var p: Array = d.get("pos", [0, 1, 0])
			var c: Array = d.get("color", [1, 1, 1])
			var o := OmniLight3D.new()
			o.name = "Lamp%d" % i
			o.position = Vector3(float(p[0]), float(p[1]), float(p[2]))
			o.light_color = Color(float(c[0]), float(c[1]), float(c[2]))
			o.light_energy = float(d.get("energy", 0.3))
			o.omni_range = float(d.get("range", 2.0))
			o.shadow_enabled = false
			inst.add_child(o)
			i += 1
	return inst


static func clear() -> void:
	for k in _protos.keys():
		var n: Node = _protos[k]
		if is_instance_valid(n):
			n.free()
	_protos.clear()
	_loaded.clear()
	_manifest = {}
