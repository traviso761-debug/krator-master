extends SceneTree
# tools/pack/engines/godot/check_pack.gd: every GLB of a pack, loaded as Godot's glTF reader loads it at run time, held
# against the pack's manifest. Run by tools/pack/godot_check.py (which makes the throwaway project and takes the GPU
# lane), never by hand in the repo:
#   godot --headless --path <project> --script res://check_pack.gd -- <pack folder> [<out.json>]
# Per file: it loads; the scene's root is the prop (named as the file); the triangles and the size are the manifest's;
# every surface has a material with base colour, normal and roughness textures; every socket of the manifest is an
# empty node where the manifest says. Exit 1 on any failure.

var _ran: bool = false

func _process(_dt: float) -> bool:
	if _ran:
		return true
	_ran = true
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 1:
		print("check_pack: give the pack folder")
		quit(2)
		return true
	var pack: String = args[0]
	var out_path: String = ""
	if args.size() > 1:
		out_path = args[1]
	var man: Variant = JSON.parse_string(FileAccess.get_file_as_string(pack.path_join("manifest.json")))
	if typeof(man) != TYPE_DICTIONARY:
		print("check_pack: no manifest.json in ", pack)
		quit(2)
		return true
	var recs: Array = []
	for pc: Variant in man["pieces"]:
		recs.append(pc)
		for v: Variant in pc.get("variants", []):
			recs.append(v)
	var failed: Dictionary = {}
	var tris: int = 0
	for rec: Variant in recs:
		var problems: Array = _one(pack.path_join(rec["file"]), rec)
		tris += int(rec["tris"])
		if not problems.is_empty():
			failed[rec["id"]] = problems
			for p: Variant in problems:
				print("FAIL ", rec["id"], ": ", p)
	var version: String = Engine.get_version_info()["string"]
	print("check_pack: Godot %s, %d files, %d triangles, %d failed" % [version, recs.size(), tris, failed.size()])
	if out_path != "":
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string(JSON.stringify({"godot": version, "files": recs.size(), "failed": failed}, " "))
		f.close()
	quit(1 if not failed.is_empty() else 0)
	return true

func _one(path: String, rec: Dictionary) -> Array:
	var problems: Array = []
	var doc: GLTFDocument = GLTFDocument.new()
	var state: GLTFState = GLTFState.new()
	var err: int = doc.append_from_file(path, state)
	if err != OK:
		return ["does not load (error %d)" % err]
	var root: Node = doc.generate_scene(state)
	if root == null:
		return ["makes no scene"]
	if String(root.name) != String(rec["id"]):
		problems.append("the root is named %s" % root.name)
	if not (root is Node3D):
		problems.append("the root is a %s" % root.get_class())
	var found: Dictionary = {"tris": 0, "meshes": 0, "lo": Vector3(INF, INF, INF), "hi": Vector3(-INF, -INF, -INF),
		"sockets": {}, "bad_mats": []}
	_walk(root, Transform3D.IDENTITY, true, found)
	if int(found["meshes"]) == 0:
		problems.append("no mesh")
	if int(found["tris"]) != int(rec["tris"]):
		problems.append("%d triangles, the manifest says %d" % [found["tris"], rec["tris"]])
	if int(found["meshes"]) > 0:
		var size: Vector3 = found["hi"] - found["lo"]
		var want: Vector3 = Vector3(rec["size"][0], rec["size"][1], rec["size"][2])
		if maxf(maxf(absf(size.x - want.x), absf(size.y - want.y)), absf(size.z - want.z)) > 0.002:
			problems.append("size %s, the manifest says %s" % [size, want])
	for m: Variant in found["bad_mats"]:
		problems.append(m)
	for s: Variant in rec.get("sockets", []):
		if not found["sockets"].has(s["name"]):
			problems.append("no socket %s" % s["name"])
			continue
		var at: Vector3 = found["sockets"][s["name"]]
		var want_at: Vector3 = Vector3(s["position"][0], s["position"][1], s["position"][2])
		if at.distance_to(want_at) > 0.001:
			problems.append("%s is at %s, the manifest says %s" % [s["name"], at, want_at])
	if found["sockets"].size() != rec.get("sockets", []).size():
		problems.append("%d sockets, the manifest lists %d" % [found["sockets"].size(), rec.get("sockets", []).size()])
	root.free()
	return problems

func _walk(n: Node, parent: Transform3D, is_root: bool, found: Dictionary) -> void:
	var xf: Transform3D = parent
	if n is Node3D and not is_root:
		xf = parent * (n as Node3D).transform
	elif n is Node3D and is_root:
		xf = (n as Node3D).transform
	if n is MeshInstance3D:
		var mi: MeshInstance3D = n as MeshInstance3D
		var mesh: Mesh = mi.mesh
		found["meshes"] = int(found["meshes"]) + 1
		if mesh != null:
			var ab: AABB = xf * mesh.get_aabb()
			var lo: Vector3 = found["lo"]
			var hi: Vector3 = found["hi"]
			found["lo"] = lo.min(ab.position)
			found["hi"] = hi.max(ab.end)
			for i: int in mesh.get_surface_count():
				if mesh is ArrayMesh:
					var am: ArrayMesh = mesh as ArrayMesh
					var idx: int = am.surface_get_array_index_len(i)
					if idx > 0:
						found["tris"] = int(found["tris"]) + idx / 3
					else:
						found["tris"] = int(found["tris"]) + am.surface_get_array_len(i) / 3
				var mat: Material = mesh.surface_get_material(i)
				if mat == null or not (mat is BaseMaterial3D):
					found["bad_mats"].append("surface %d of %s has no standard material" % [i, mi.name])
					continue
				var b: BaseMaterial3D = mat as BaseMaterial3D
				if b.albedo_texture == null:
					found["bad_mats"].append("%s has no base colour texture" % b.resource_name)
				if not b.normal_enabled or b.normal_texture == null:
					found["bad_mats"].append("%s has no normal map" % b.resource_name)
				if b.roughness_texture == null:
					found["bad_mats"].append("%s has no roughness texture" % b.resource_name)
	elif String(n.name).begins_with("Socket_") and n is Node3D:
		found["sockets"][String(n.name)] = xf.origin
		if n.get_child_count() > 0:
			found["bad_mats"].append("%s has children" % n.name)
	for ch: Node in n.get_children():
		_walk(ch, xf, false, found)
