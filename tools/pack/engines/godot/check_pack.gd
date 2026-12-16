extends SceneTree
# tools/pack/engines/godot/check_pack.gd: every GLB of a pack, loaded as Godot's glTF reader loads it at run time, held
# against the pack's manifest. Run by tools/pack/godot_check.py (which makes the throwaway project and takes the GPU
# lane), never by hand in the repo:
#   godot --headless --path <project> --script res://check_pack.gd -- <pack folder> [<out.json>]
# Per file: it loads; the prop is the scene root's one child, named as the file; the triangles and the size are the manifest's;
# every surface has a material with base colour, normal and roughness textures; every socket of the manifest is an
# empty node where the manifest says (one on a bone: at the bone's rest). A rig: one skeleton with the manifest's
# bones, its clips by name and length, its parts and wheels as nodes. Exit 1 on any failure.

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
	var camps: Array = man.get("camps", [])
	var camp_fail: int = 0
	if not camps.is_empty():
		var foot: Dictionary = {}
		# the pack's GDScript rule (Tools/camp_layout.gd, copied in by godot_check.py) lays each camp out again
		var rule: Script = load("res://camp_layout.gd") if FileAccess.file_exists("res://camp_layout.gd") else null
		var styles: Variant = JSON.parse_string(FileAccess.get_file_as_string(pack.path_join("Camps/styles.json")))
		if rule == null or typeof(styles) != TYPE_DICTIONARY:
			failed["camp rule"] = ["no Tools/camp_layout.gd or Camps/styles.json to lay the camps out again"]
			print("FAIL camp rule: no Tools/camp_layout.gd or Camps/styles.json")
		for c: Variant in camps:
			var problems: Array = _camp(pack, c, foot)
			if rule != null and typeof(styles) == TYPE_DICTIONARY:
				problems.append_array(_again(pack, c, rule, man, styles))
			if not problems.is_empty():
				camp_fail += 1
				failed["camp " + String(c["name"])] = problems
				for p: Variant in problems:
					print("FAIL camp ", c["name"], ": ", p)
		print("check_pack: %d camps placed from their files, %d failed" % [camps.size(), camp_fail])
		# the scenes: every piece placed from Godot's reading of its file, none within the scene's gap of another
		var scene_fail: int = 0
		for s: Variant in man.get("scenes", []):
			var problems: Array = _camp(pack, s, foot)
			if not problems.is_empty():
				scene_fail += 1
				failed["scene " + String(s["name"])] = problems
				for p: Variant in problems:
					print("FAIL scene ", s["name"], ": ", p)
		print("check_pack: %d scenes placed from their files, %d failed" % [(man.get("scenes", []) as Array).size(), scene_fail])
	var version: String = Engine.get_version_info()["string"]
	print("check_pack: Godot %s, %d files, %d triangles, %d failed" % [version, recs.size(), tris, failed.size()])
	if out_path != "":
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string(JSON.stringify({"godot": version, "files": recs.size(), "camps": camps.size(), "failed": failed}, " "))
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
	# Godot's reader wraps a glTF in a scene root named for the glTF scene, the file's own root under it. The prop is
	# that one child, named as the file; the wrapper is <id>_scene and sits at the origin. (Measured on 4.7.2: a
	# GLTFState set to ROOT_NODE_MODE_SINGLE_ROOT gave the same wrapper for these files. Should a reader give none,
	# the root itself is the prop, which the first test below allows.)
	var id: String = String(rec["id"])
	if not (root is Node3D):
		problems.append("the root is a %s" % root.get_class())
	elif String(root.name) != id:
		if String(root.name) != id + "_scene":
			problems.append("the scene root is named %s, not %s_scene" % [root.name, id])
		# beside the prop the reader puts one AnimationPlayer, when the file has clips
		var props: int = 0
		for ch: Node in root.get_children():
			if ch is AnimationPlayer:
				continue
			props += 1
			if String(ch.name) != id:
				problems.append("the scene root has a child %s, not the prop %s" % [ch.name, id])
		if props != 1:
			problems.append("the scene root has %d children that are not the player" % props)
		if not (root as Node3D).transform.is_equal_approx(Transform3D.IDENTITY):
			problems.append("the scene root is moved")
	var found: Dictionary = {"tris": 0, "meshes": 0, "lo": Vector3(INF, INF, INF), "hi": Vector3(-INF, -INF, -INF),
		"sockets": {}, "bad_mats": [], "bones": 0, "skeletons": 0, "clips": {}, "names": {}, "unskinned": []}
	_walk(root, Transform3D.IDENTITY, true, found)
	# a rig: one skeleton with the manifest's bones, the clips under their names and lengths, every part a node
	if rec.has("bones") and int(rec["bones"]) > 0:
		if int(found["skeletons"]) != 1:
			problems.append("%d skeletons" % found["skeletons"])
		if int(found["bones"]) != int(rec["bones"]):
			problems.append("%d bones, the manifest says %d" % [found["bones"], rec["bones"]])
		for u: Variant in found["unskinned"]:
			problems.append(u)
	elif int(found["skeletons"]) > 0:
		problems.append("a skeleton in a piece the manifest lists without bones")
	var want_clips: Array = rec.get("clips", [])
	for c: Variant in want_clips:
		if not found["clips"].has(c["name"]):
			problems.append("no clip %s" % c["name"])
		elif absf(float(found["clips"][c["name"]]) - float(c["seconds"])) > 0.02:
			problems.append("the clip %s runs %.3f s, the manifest says %.3f" % [c["name"], found["clips"][c["name"]], c["seconds"]])
	if found["clips"].size() != want_clips.size():
		problems.append("%d clips, the manifest lists %d" % [found["clips"].size(), want_clips.size()])
	for part: Variant in rec.get("parts", []):
		if not found["names"].has(String(part)):
			problems.append("no part %s" % part)
	for w: Variant in rec.get("wheels", []):
		if not found["names"].has(String(w["node"])):
			problems.append("no wheel %s" % w["node"])
		elif (found["names"][String(w["node"])] as Vector3).distance_to(Vector3(w["pivot"][0], w["pivot"][1], w["pivot"][2])) > 0.006:
			problems.append("%s turns about %s, the manifest says %s" % [w["node"], found["names"][String(w["node"])], w["pivot"]])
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

# A camp (manifest `camps`, Camps/<name>.json) placed as a buyer would: each record's file at (x, 0, z) turned ry about
# +Y. Its footprint is Godot's own reading of the file (the bounds of its meshes, seen from above); no two footprints may
# come within the camp's gap (an exact test of turned boxes). In a ring or a horseshoe every door must face the hearth
# (the door nearer it than the piece's origin), in a halt the road (nearer the road's line, x = 0).
func _camp(pack: String, c: Dictionary, foot: Dictionary) -> Array:
	var problems: Array = []
	var cj: Variant = JSON.parse_string(FileAccess.get_file_as_string(pack.path_join(String(c["file"]))))
	if typeof(cj) != TYPE_DICTIONARY:
		return ["no camp file %s" % c["file"]]
	var gap: float = float(cj.get("gap", 2.0))
	var form: String = String(cj.get("formation", ""))
	var quads: Array = []
	for r: Variant in cj["records"]:
		var fpath: String = String(r["file"])
		if not foot.has(fpath):
			foot[fpath] = _measure(pack.path_join(fpath))
		var fm: Dictionary = foot[fpath]
		if fm.has("error"):
			problems.append("%s: %s" % [fpath, fm["error"]])
			continue
		var xf: Transform3D = Transform3D(Basis(Vector3.UP, float(r["ry"])), Vector3(float(r["x"]), 0.0, float(r["z"])))
		var lo: Vector3 = fm["lo"]
		var hi: Vector3 = fm["hi"]
		var p: float = (gap - 0.01) / 2.0
		var q: Array = []
		for k: Vector2 in [Vector2(lo.x - p, lo.z - p), Vector2(hi.x + p, lo.z - p), Vector2(hi.x + p, hi.z + p), Vector2(lo.x - p, hi.z + p)]:
			var w: Vector3 = xf * Vector3(k.x, 0.0, k.y)
			q.append(Vector2(w.x, w.z))
		quads.append([String(r["id"]), q])
		var role: String = String(r.get("role", ""))
		if role == "latrine" or role == "pickets":
			continue
		for d: Variant in fm["doors"]:
			var dw: Vector3 = xf * (d as Vector3)
			if form == "ring" or form == "horseshoe":
				if Vector2(dw.x, dw.z).length() >= Vector2(xf.origin.x, xf.origin.z).length():
					problems.append("%s's door faces away from the hearth" % r["id"])
			elif form == "halt":
				if absf(dw.x) >= absf(xf.origin.x):
					problems.append("%s's door faces away from the road" % r["id"])
	for i: int in quads.size():
		for j: int in range(i + 1, quads.size()):
			if not _apart(quads[i][1], quads[j][1]):
				problems.append("%s and %s come within %.1f m" % [quads[i][0], quads[j][0], gap])
	return problems

# The camp laid out again by the shipped GDScript rule: the same pieces in the same order, within 2 mm and 0.0001 rad.
func _again(pack: String, c: Dictionary, rule: Script, man: Dictionary, styles: Dictionary) -> Array:
	var cj: Variant = JSON.parse_string(FileAccess.get_file_as_string(pack.path_join(String(c["file"]))))
	if typeof(cj) != TYPE_DICTIONARY:
		return []
	var got: Dictionary = rule.call("layout", man, styles, int(cj["heads"]), String(cj["style"]),
		String(cj["formation"]), float(cj["gap"]))
	if got.is_empty():
		return ["the GDScript rule gave nothing"]
	var problems: Array = []
	var want: Array = cj["records"]
	var have: Array = got["records"]
	if have.size() != want.size():
		problems.append("the GDScript rule placed %d pieces, the file %d" % [have.size(), want.size()])
	for i: int in mini(have.size(), want.size()):
		var g: Dictionary = have[i]
		var w: Dictionary = want[i]
		if String(g["id"]) != String(w["id"]) or String(g["piece"]) != String(w["piece"]):
			problems.append("the GDScript rule's piece %d is %s %s, the file's %s %s" % [i, g["id"], g["piece"], w["id"], w["piece"]])
			break
		var turn: float = absf(wrapf(float(g["ry"]) - float(w["ry"]), -PI, PI))
		if absf(float(g["x"]) - float(w["x"])) > 0.002 or absf(float(g["z"]) - float(w["z"])) > 0.002 or turn > 1e-4:
			problems.append("the GDScript rule puts %s at %.4f, %.4f, %.5f; the file at %s, %s, %s" % [
				g["id"], g["x"], g["z"], g["ry"], w["x"], w["z"], w["ry"]])
	if (got["short"] as Array).size() != (cj["short"] as Array).size() or int(got["overlaps"]) != 0:
		problems.append("the GDScript rule left out %s, %d overlaps" % [got["short"], got["overlaps"]])
	return problems

func _measure(path: String) -> Dictionary:
	var doc: GLTFDocument = GLTFDocument.new()
	var state: GLTFState = GLTFState.new()
	if doc.append_from_file(path, state) != OK:
		return {"error": "does not load"}
	var root: Node = doc.generate_scene(state)
	var found: Dictionary = {"tris": 0, "meshes": 0, "lo": Vector3(INF, INF, INF), "hi": Vector3(-INF, -INF, -INF),
		"sockets": {}, "bad_mats": [], "bones": 0, "skeletons": 0, "clips": {}, "names": {}, "unskinned": []}
	_walk(root, Transform3D.IDENTITY, true, found)
	root.free()
	var doors: Array = []
	for s: Variant in found["sockets"]:
		if String(s).begins_with("Socket_Door"):
			doors.append(found["sockets"][s])
	return {"lo": found["lo"], "hi": found["hi"], "doors": doors}

func _apart(a: Array, b: Array) -> bool:
	for poly: Array in [a, b]:
		for j: int in 4:
			var e: Vector2 = (poly[(j + 1) % 4] as Vector2) - (poly[j] as Vector2)
			var nrm: Vector2 = Vector2(-e.y, e.x)
			var amin: float = INF
			var amax: float = -INF
			var bmin: float = INF
			var bmax: float = -INF
			for k: int in 4:
				var pa: float = nrm.dot(a[k])
				var pb: float = nrm.dot(b[k])
				amin = minf(amin, pa)
				amax = maxf(amax, pa)
				bmin = minf(bmin, pb)
				bmax = maxf(bmax, pb)
			if amax <= bmin + 1e-6 or bmax <= amin + 1e-6:
				return true
	return false

func _walk(n: Node, parent: Transform3D, is_root: bool, found: Dictionary) -> void:
	var xf: Transform3D = parent
	if n is BoneAttachment3D and n.get_parent() is Skeleton3D:
		# out of the tree an attachment has not taken its bone's place yet: put it at the bone's rest, where the file had it
		var sk: Skeleton3D = n.get_parent() as Skeleton3D
		var ba: BoneAttachment3D = n as BoneAttachment3D
		var bi: int = sk.find_bone(ba.bone_name)
		if bi < 0:
			found["bad_mats"].append("an attachment to %s, which is not a bone" % ba.bone_name)
		else:
			xf = parent * sk.get_bone_global_rest(bi)
	elif n is Node3D and not is_root:
		xf = parent * (n as Node3D).transform
	elif n is Node3D and is_root:
		xf = (n as Node3D).transform
	if n is Node3D:
		found["names"][String(n.name)] = xf.origin
	if n is Skeleton3D:
		found["skeletons"] = int(found["skeletons"]) + 1
		found["bones"] = int(found["bones"]) + (n as Skeleton3D).get_bone_count()
	if n is AnimationPlayer:
		var ap: AnimationPlayer = n as AnimationPlayer
		for an: StringName in ap.get_animation_list():
			found["clips"][String(an)] = ap.get_animation(an).length
	if n is MeshInstance3D:
		var mi: MeshInstance3D = n as MeshInstance3D
		var mesh: Mesh = mi.mesh
		found["meshes"] = int(found["meshes"]) + 1
		if n.get_parent() is Skeleton3D and mi.skin == null:
			found["unskinned"].append("%s is under the skeleton and has no skin" % mi.name)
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
