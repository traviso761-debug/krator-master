extends GLTFDocumentExtension
## Parse only the kit protos asked for (perf pass 2026-12-11).
##
## The kit packs are one root node with a child per proto (tools/kit_pack.py); xanadu.glb is ~950 MB with 9,220 meshes and a
## settlement uses a few hundred. GLTFDocument decodes every mesh's vertex data while parsing, before anything can prune the
## state, so the open world spent ~4 minutes and a ~3 GB heap spike parsing packs it then threw mostly away. When a load sets
## the state's additional data "krator_keep_nodes" (a Dictionary of proto node names), this preflight (run on the parsed JSON
## before the nodes and meshes are parsed) keeps only those root children and empties every other mesh's primitives, so
## their accessors are never decoded. Loads that do not set it are untouched.

const KEY := &"krator_keep_nodes"


func _import_preflight(state: GLTFState, _extensions: PackedStringArray) -> Error:
	var keep: Variant = state.get_additional_data(KEY)
	if not (keep is Dictionary) or (keep as Dictionary).is_empty():
		return OK
	var want: Dictionary = keep
	var j: Dictionary = state.json
	var nodes: Array = j.get("nodes", [])
	var scenes: Array = j.get("scenes", [])
	if nodes.is_empty() or scenes.is_empty():
		return OK
	var sc: Dictionary = scenes[clampi(int(j.get("scene", 0)), 0, scenes.size() - 1)]
	var used_mesh := {}
	var kept := 0
	for r_v: Variant in (sc.get("nodes", []) as Array):
		var r := int(r_v)
		if r < 0 or r >= nodes.size():
			continue
		var rn: Dictionary = nodes[r]
		var all_ch: Array = rn.get("children", [])
		var keep_ch: Array = []
		for c_v: Variant in all_ch:
			var c := int(c_v)
			var nm := str((nodes[c] as Dictionary).get("name", ""))
			if want.has(nm) or want.has(nm.validate_node_name()):
				keep_ch.append(c)
		if keep_ch.is_empty():
			return OK   # names did not match this pack's layout: parse it whole, as before
		rn["children"] = keep_ch
		kept += keep_ch.size()
		if rn.has("mesh"):
			used_mesh[int(rn["mesh"])] = true
		var stack: Array = keep_ch.duplicate()
		while not stack.is_empty():
			var n := int(stack.pop_back())
			var nd: Dictionary = nodes[n]
			if nd.has("mesh"):
				used_mesh[int(nd["mesh"])] = true
			for cc: Variant in (nd.get("children", []) as Array):
				stack.append(int(cc))
	var meshes: Array = j.get("meshes", [])
	var emptied := 0
	for i in meshes.size():
		if not used_mesh.has(i):
			(meshes[i] as Dictionary)["primitives"] = []
			emptied += 1
	state.set_additional_data(&"krator_keep_stats", {"kept_protos": kept, "meshes_kept": used_mesh.size(), "meshes_skipped": emptied})
	return OK
