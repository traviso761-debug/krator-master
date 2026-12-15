extends SceneTree
## A kit's mesh arrays read from its glTF import data (each GLTFMesh's ImporterMesh, on the CPU) against the rendering
## server's copy (ArrayMesh.surface_get_arrays: a readback from the GPU), 2026-12-14. KratorMultikitCity read every
## kit surface back from the renderer twice (KratorKmat.winds_against and the prototype table): about 100 s of the open
## world's city build, and with the rendering on its own thread each read waits for the render thread. Needs a real
## renderer (the headless dummy keeps no mesh data):
##   KRATOR_GL=gpu godot --path godot --script res://tests/kit_cpu_arrays_test.gd [-- --kits=a,b]
## Checks, over every mesh of each kit's generated scene:
##   - the scene's mesh is the import data's own (ImporterMesh.get_mesh() returns it), surface for surface;
##   - KratorMultikitCity.cpu_surface_arrays agrees with the renderer's copy within its compression: indices exactly,
##     positions within 2 mm, UVs within 0.005, normals and tangents within 0.02, colours (clamped to 0-1 as the
##     renderer stores them) within 1/255; it falls back to the renderer's copy where the import data has no tangents;
##   - KratorKmat.winds_against gives the same answer from either;
##   - negative: a changed vertex in the import data is caught by the comparison.

const KitCity := preload("res://krator/multikit_city.gd")

var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


## the largest difference between two arrays of one kind (-1: not comparable, sizes or types differ)
func _diff(a: Variant, b: Variant) -> float:
	if a == null and b == null:
		return 0.0
	if a == null or b == null or typeof(a) != typeof(b):
		# an empty array on one side and none on the other count as the same
		var ea: bool = a == null or (a is Array and (a as Array).is_empty()) or ((a is PackedByteArray or a is PackedFloat32Array or a is PackedInt32Array or a is PackedVector2Array or a is PackedVector3Array or a is PackedColorArray) and a.size() == 0)
		var eb: bool = b == null or (b is Array and (b as Array).is_empty()) or ((b is PackedByteArray or b is PackedFloat32Array or b is PackedInt32Array or b is PackedVector2Array or b is PackedVector3Array or b is PackedColorArray) and b.size() == 0)
		return 0.0 if (ea and eb) else -1.0
	if a.size() != b.size():
		return -1.0
	var m := 0.0
	match typeof(a):
		TYPE_PACKED_VECTOR3_ARRAY:
			for i in a.size():
				m = maxf(m, ((a[i] as Vector3) - (b[i] as Vector3)).length())
		TYPE_PACKED_VECTOR2_ARRAY:
			for i in a.size():
				m = maxf(m, ((a[i] as Vector2) - (b[i] as Vector2)).length())
		TYPE_PACKED_COLOR_ARRAY:
			for i in a.size():
				var ca: Color = a[i]
				var cb: Color = b[i]
				m = maxf(m, maxf(maxf(absf(ca.r - cb.r), absf(ca.g - cb.g)), maxf(absf(ca.b - cb.b), absf(ca.a - cb.a))))
		TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_INT32_ARRAY:
			for i in a.size():
				m = maxf(m, absf(float(a[i]) - float(b[i])))
		TYPE_PACKED_BYTE_ARRAY:
			for i in a.size():
				m = maxf(m, absf(float(a[i]) - float(b[i])))
		_:
			return 0.0 if a == b else -1.0
	return m


func _kit(kit_id: String) -> void:
	var glb := "res://data/kits/%s.glb" % kit_id
	if not FileAccess.file_exists(glb):
		print("  (skipped %s: no pack here)" % kit_id)
		return
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(glb, state) != OK:
		ok(kit_id + " loads", false)
		return
	var scene: Node = doc.generate_scene(state)
	var src := KitCity.importer_meshes(state)
	var meshes := {}
	var stack: Array[Node] = [scene]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			meshes[(n as MeshInstance3D).mesh] = true
		for c in n.get_children():
			stack.append(c)
	var found := 0
	var surf := 0
	var worst := {}   # array kind -> largest difference
	var bad := []
	var winds_same := 0
	var fallback := 0
	var winds_diff := []
	var us_cpu := 0
	var us_gpu := 0
	for m_v: Variant in meshes.keys():
		var am := m_v as ArrayMesh
		if am == null or not src.has(am):
			continue
		var im: ImporterMesh = src[am]
		if im.get_surface_count() != am.get_surface_count():
			bad.append("%s: %d surfaces in the import data, %d in the mesh" % [am.resource_name, im.get_surface_count(), am.get_surface_count()])
			continue
		found += 1
		for s in am.get_surface_count():
			surf += 1
			var t0 := Time.get_ticks_usec()
			var a_cpu: Array = KitCity.cpu_surface_arrays(am, s, im)
			var t1 := Time.get_ticks_usec()
			var raw: Array = im.get_surface_arrays(s)
			if not (raw[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (raw[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() > 0):
				fallback += 1
			var a_gpu: Array = am.surface_get_arrays(s)
			var t2 := Time.get_ticks_usec()
			us_cpu += t1 - t0
			us_gpu += t2 - t1
			if a_cpu[Mesh.ARRAY_COLOR] is PackedColorArray:
				var cc: PackedColorArray = (a_cpu[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
				for ci in cc.size():
					cc[ci] = cc[ci].clamp()
				a_cpu[Mesh.ARRAY_COLOR] = cc
			for k in Mesh.ARRAY_MAX:
				var d := _diff(a_cpu[k] if k < a_cpu.size() else null, a_gpu[k] if k < a_gpu.size() else null)
				var key := str(k)
				if d < 0.0:
					bad.append("%s surface %d array %d: sizes or types differ" % [am.resource_name, s, k])
					worst[key] = INF
				else:
					worst[key] = maxf(float(worst.get(key, 0.0)), d)
		var w_cpu := KratorKmat.winds_against(am, 1500, im)
		var w_gpu := KratorKmat.winds_against(am, 1500)
		if (w_cpu > 0.005) == (w_gpu > 0.005) and absf(w_cpu - w_gpu) < 0.002:
			winds_same += 1
		else:
			winds_diff.append("%s %.4f vs %.4f" % [am.resource_name, w_cpu, w_gpu])
	print("  %s: %d meshes in the scene, %d found in the import data, %d surfaces; reading them %.0f ms from the import data, %.0f ms from the renderer" % [kit_id, meshes.size(), found, surf, us_cpu / 1000.0, us_gpu / 1000.0])
	print("    largest difference by array (0 vertex, 1 normal, 2 tangent, 3 colour, 4 uv, 5 uv2, 6-9 custom, 10 bones, 11 weights, 12 index): ", worst)
	ok(kit_id + ": every scene mesh is its import data's own", found == meshes.size() and found > 0, "%d of %d" % [found, meshes.size()])
	var lim := {"0": 0.002, "1": 0.02, "2": 0.02, "3": 1.0 / 255.0 + 1e-4, "4": 0.005, "5": 0.005, "12": 0.0}
	var over := []
	for k2: String in lim.keys():
		if float(worst.get(k2, 0.0)) > float(lim[k2]):
			over.append("array %s: %s" % [k2, str(worst.get(k2))])
	ok(kit_id + ": the arrays within the renderer's compression", over.is_empty() and bad.is_empty(), str(over + bad.slice(0, 4)) if not (over.is_empty() and bad.is_empty()) else "%d of %d surfaces from the import data, %d read back (no tangents in the import data)" % [surf - fallback, surf, fallback])
	ok(kit_id + ": winds_against gives the same answer from either", winds_diff.is_empty(), str(winds_diff.slice(0, 4)) if not winds_diff.is_empty() else "%d meshes" % winds_same)
	# negative: one vertex of the import data moved
	for m2: Variant in meshes.keys():
		var am2 := m2 as ArrayMesh
		if am2 == null or not src.has(am2):
			continue
		var im2: ImporterMesh = src[am2]
		var arr2: Array = im2.get_surface_arrays(0)
		var v2: PackedVector3Array = arr2[Mesh.ARRAY_VERTEX]
		if v2.is_empty():
			continue
		v2[0] += Vector3(0.5, 0.0, 0.0)
		ok("  negative %s: a moved vertex is caught" % kit_id, _diff(v2, (am2.surface_get_arrays(0))[Mesh.ARRAY_VERTEX]) > 0.4)
		break
	scene.free()


func _initialize() -> void:
	var kits: Array = ["iziz-vernacular", "xanadu-temples", "xanadu-scrap"]
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--kits="):
			kits = Array(a.substr(7).split(",", false))
	for k: String in kits:
		_kit(k)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
