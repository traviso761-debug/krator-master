# A krator-world (core/export, core/export/README.md: world.json beside world.glb, the library maps in tex/) to a Godot
# scene. It reuses the spike's importers rather than forking them: the meshes come through GLTFDocument and
# krator/gltf_instancing.gd (each item a MultiMesh, packed as krator/biome_import.gd packs it), materials are
# KratorBiome._material on the shared shaders, the terrain KratorField (krator/field_import.gd) or KData's grid, the
# atmosphere KratorAtmos.build_from (loaded by path), the stage krator/stage.gd (the caller applies root meta "stage", as spike.gd does).
#   "Items"    a MultiMeshInstance3D per item: meta krator_record (its item set), krator_records (a uid per instance, in
#              instance order), krator_index (each instance's index in its set), krator_set (the set's registry record)
#   "Buckets"  a MeshInstance3D per bucket: meta krator_records and krator_record_ids (the volumes it merges)
#   "Field" or "Terrain" (the ground's layers, a material with role 'ground' and hook 'world-uv', on its material), "Water"
#              (krator/water_import.gd: the water section's open surfaces on the library's water shader), and "Atmos"
#              when the world has one
# Every material's hook is resolved against the shader library (krator/khooks.gd); a hook nothing answers is a gap.
# Root meta: report (counts, ids, the sections' status, the export's own errors, the gaps), tags ({id: record}), stage,
# ground (the terrain node), world (the JSON minus items and buckets), origin ([x, y, z] in doubles: the case's floating
# origin, [0, 0, 0] without one; the node's children stand about it, so a caller puts the node at origin less its own).
class_name KratorWorld
extends RefCounted

const CHUNK := 1200.0   # BIO.LOD.chunk
const KFruit := preload("res://krator/fruit/kfruit.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const ATMOS := "res://krator/atmos_import.gd"


## what build() loads the first time it needs it, held: call this on the main thread before a worker builds a world (kworkers.gd,
## A LOAD THAT WAITS FOR A FRAME)
static func hold_parts() -> void:
	KWorkers.hold(KData.GROUND_SHADERS + [KratorWater.SHADER, ATMOS] + KratorWater.SHADERS.values())


# to_scene false: a page read for its parts (xanadu/xa_opal.gd's library read, on a worker): its atmos presets stay off the
# Atmos autoload, which is the running scene's
static func build(path: String, to_scene := true) -> Node3D:
	var t0 := Time.get_ticks_msec()
	var root := Node3D.new()
	root.name = "World"
	var report := {"route": "krator-world (core/export)", "file": path, "gaps": {}, "counts": {}}
	root.set_meta("report", report)
	var d = KData.read_json(path)
	if not (d is Dictionary) or d.get("format") != "krator-world":
		report["gaps"]["format"] = "not a krator-world file"
		return root
	var dir := path.get_base_dir()
	# a floating origin (core/export README, "origin"): the meshes are written about the case's origin, everything else in
	# the page's frame. The ground is built about it too; the pieces built from page-frame numbers (the water, hazards,
	# records, a field's mesh) go under PageFrame, at -origin (placed right, at float32's precision out there)
	var org := [0.0, 0.0, 0.0]
	if d.get("origin") is Array and (d["origin"] as Array).size() == 3:
		org = [float(d["origin"][0]), float(d["origin"][1]), float(d["origin"][2])]
	var has_org: bool = org[0] != 0.0 or org[1] != 0.0 or org[2] != 0.0
	root.set_meta("origin", org)
	var frame: Node3D = root
	if has_org:
		frame = Node3D.new()
		frame.name = "PageFrame"
		frame.position = Vector3(-org[0], -org[1], -org[2])
		root.add_child(frame)
	report["origin"] = org
	report["sections"] = {}
	for s in d["sections"]:
		report["sections"][s] = d["sections"][s]["status"]
		if d["sections"][s]["status"] == "stub":
			report["gaps"]["section " + s] = "a stub: no module fills it yet (its contract is core/export/README.md's)"
	report["export_errors"] = d.get("errors", [])
	if (d.get("errors", []) as Array).size() > 0:
		report["gaps"]["export errors"] = "%d contributors failed in the page: %s" % [d["errors"].size(), JSON.stringify(d["errors"])]

	# the registry (core/tags): by id, for the side tables
	var by_id := {}
	if d.get("registry") is Dictionary:
		for r in d["registry"]["records"]:
			by_id[r["id"]] = r
		root.set_meta("tags", by_id)

	# textures: a sidecar file in tex/ ("from": "file"), a library map by reference (tex/pack.json), or a legacy PNG data URL
	var mats := {}
	var ground_rec = null
	var tex_role := {}
	for m in d["materials"]:
		mats[m["id"]] = m
		if m.get("role") == "ground" and ground_rec == null:
			ground_rec = m
		if m.get("normalMap") != null:
			tex_role[m["normalMap"]] = "normal"
		if m.get("roughnessMap") != null and not tex_role.has(m["roughnessMap"]):
			tex_role[m["roughnessMap"]] = "data"
		if m.get("layers") is Dictionary:
			for lt in (m["layers"] as Dictionary).get("terms", []):
				for q in (lt as Dictionary).get("maps", []):
					var sl := str((q as Dictionary).get("slot", "map"))
					if sl == "normalMap":
						tex_role[q["map"]] = "normal"
					elif sl == "roughnessMap" and not tex_role.has(q["map"]):
						tex_role[q["map"]] = "data"
	var tex := {}
	var texrec := {}
	var packs := {}
	var tc := {"png": 0, "file": 0, "library": 0, "missing": 0}
	for t in d["textures"]:
		texrec[t["id"]] = t
		var img: Texture2D = null
		if t.get("from") == "library":
			img = _library(dir, t, packs)
			if img:
				tc["library"] += 1
		elif t.get("from") == "file" or t.has("file"):
			img = _file_tex(dir, t, str(tex_role.get(t["id"], "albedo")))
			if img:
				tc["file"] += 1
		elif t.has("png"):
			img = KData.texture_from_data_url(t["png"])
			if img:
				tc["png"] += 1
		if img == null:
			tc["missing"] += 1
		tex[t["id"]] = img
	var hk := KHooks.survey(d["materials"])
	report["hooks"] = hk["hooks"]
	if not (hk["unknown"] as Array).is_empty():
		report["gaps"]["hooks"] = "no library shader answers hook(s) %s (krator/khooks.gd)" % [", ".join(PackedStringArray(hk["unknown"]))]

	# the meshes: world.glb through GLTFDocument with the instancing extension (krator/gltf_instancing.gd)
	var scene: Node = null
	var gp := dir + "/" + str(d.get("glb", {}).get("file", "world.glb"))
	# a case with no meshes (a streamed chunk: its ground and its records, openworld/<region>/tools/godot_case.py) writes
	# a world.glb with no buffer data, which GLTFDocument refuses: there is nothing in it to read
	var meshes: bool = (d.get("items") is Array and (d["items"] as Array).size() > 0) or (d.get("buckets") is Array and (d["buckets"] as Array).size() > 0)
	if not meshes:
		report["counts"]["glb"] = "none: the case has no items and no buckets"
	elif FileAccess.file_exists(gp):
		# parsed once and kept with its levels of detail and shadow meshes where the cook is on (krator/cook.gd)
		var cooked := {}
		scene = KratorCook.scene(gp, cooked)
		if scene == null:
			report["gaps"]["load"] = "GLTFDocument.append_from_file failed on %s: %d" % [gp, int(cooked.get("error", FAILED))]
			return root
		report["cook"] = cooked.get("cook", {})
	else:
		report["gaps"]["load"] = "no %s: this importer reads the split form (tools/harness.py export without --json)" % gp
		return root

	var ids := {"items": 0, "items_with_record": 0, "instances": 0, "instances_with_uid": 0, "sets_resolved": 0,
		"buckets": 0, "buckets_with_records": 0, "bucket_records": 0, "bucket_records_resolved": 0, "materials_resolved": 0, "materials_missing": 0,
		"items_with_labels": 0}
	var items := Node3D.new()
	items.name = "Items"
	root.add_child(items)
	var mat_cache := {}
	var bevel_meshes := {}
	var fruit_meshes := {}
	var fruit_items := 0
	for k in d["items"].size():
		var it: Dictionary = d["items"][k]
		var node := scene.find_child(str(it["glb"]["node"]), true, false) as MultiMeshInstance3D
		if node == null:
			report["gaps"]["item nodes"] = "item %s: no node %s in world.glb" % [it["id"], it["glb"]["node"]]
			continue
		node.get_parent().remove_child(node)
		node.owner = null
		node.name = "item_%d" % k
		items.add_child(node)
		var n: int = node.multimesh.instance_count
		var has_vcol: bool = node.multimesh.mesh != null and node.multimesh.mesh.get_surface_count() > 0 and (int(node.multimesh.mesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_COLOR) != 0
		var has_tan: bool = node.multimesh.mesh != null and node.multimesh.mesh.get_surface_count() > 0 and (int(node.multimesh.mesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_TANGENT) != 0
		var mrec: Dictionary = mats.get(it["material"], {})
		var fspec := KFruit.resolve_kit_item(str(it.get("kit", "")), str(it.get("name", "")), str(it.get("label", "")), mrec)
		if not fspec.is_empty() and node.multimesh != null and node.multimesh.mesh != null:
			var fk_mat := "kfruit|%s|%s" % [str(fspec.get("kit_key", "")), str(it["material"])]
			if not mat_cache.has(fk_mat):
				mat_cache[fk_mat] = KFruit.kit_item_material(fspec, mrec)
			ids["materials_resolved"] += 1
			node.material_override = mat_cache[fk_mat]
			var src_m := node.multimesh.mesh
			var fk_mesh := "%s|%s" % [str(fspec.get("kit_key", "")), str(src_m.get_aabb())]
			if not fruit_meshes.has(fk_mesh):
				fruit_meshes[fk_mesh] = KFruit.build_kit_item_mesh(fspec, src_m, absi(hash(str(fspec.get("kit_key", "")))) + 1)
			node.multimesh.mesh = fruit_meshes[fk_mesh]
			node.set_meta("krator_fruit", str(fspec.get("catalog", "")))
			fruit_items += 1
		else:
			node.material_override = _mat(it["material"], mats, tex, texrec, mat_cache, ids, report, true, has_vcol, has_tan)
			_closed(node, it, report)
			_faces(node, report)
			_bevel_item(node, it, mrec, bevel_meshes, report)
		node.visible = bool(it.get("visible", true))
		if it.get("owners") is Array and (it["owners"] as Array).size() == n:   # a city's: per instance the record it stands in
			node.set_meta("krator_owners", it["owners"])
		_lod(node, it, report)
		node.set_meta("krator", {"id": it["id"], "kit": it["kit"], "name": it["name"], "label": it["label"],
			"material": it["material"], "dynamic": it["dynamic"], "count": n, "wheel": it.get("wheel")})
		# the records whose rows the node draws (one, until _lod_rows merges a chunk's ranges into one node)
		node.set_meta("krator_rows", [{"item": k, "id": it["id"], "from": 0, "count": n,
			"range": float(it["lod"]["range"]) if it.get("lod") is Dictionary else -1.0}])
		if it.get("labels") is Dictionary:   # per-instance labels (BIO.put's extra.label): the table, and a row index into it
			node.set_meta("krator_labels", {"names": PackedStringArray(it["labels"]["names"]), "index": KData.ints(it["labels"]["index"])})
			ids["items_with_labels"] += 1
		ids["items"] += 1
		ids["instances"] += n
		if it.get("records") is Array and (it["records"] as Array).size() == n:
			node.set_meta("krator_record", it["record"])
			node.set_meta("krator_records", PackedStringArray(it["records"]))
			node.set_meta("krator_index", KData.ints(it["recordIndex"]))
			ids["items_with_record"] += 1
			if by_id.has(it["record"]):
				node.set_meta("krator_set", by_id[it["record"]])
				ids["sets_resolved"] += 1
			for u in it["records"]:
				if str(u).length() == 8:
					ids["instances_with_uid"] += 1
		if it["dynamic"] and str((mrec.get("options") if mrec.get("options") is Dictionary else {}).get("mode", "orbit")) == "walk":
			report["gaps"]["fauna walk"] = "walking fauna (anim mode 'walk') are moved by the page's own host tick (a herd's CPU path), which no export carries: they stand at their export pose, wings flapping"
	report["lod_rows"] = _lod_rows(items, d["items"])
	# the rows past their range are not submitted at all (krator/lod_prefix.gd: each row-culled node's visible_instance_count, every
	# frame); KRATOR_ROWPREFIX=0 for the shader's cull alone (an A/B)
	if OS.get_environment("KRATOR_ROWPREFIX") != "0":
		report["lod_rows"]["prefix_nodes"] = KLodPrefix.attach(root, items).nodes.size()
	var buckets := Node3D.new()
	buckets.name = "Buckets"
	root.add_child(buckets)
	var tris := 0
	for k in d["buckets"].size():
		var b: Dictionary = d["buckets"][k]
		var node := scene.find_child(str(b["glb"]["node"]), true, false) as MeshInstance3D
		if node == null:
			report["gaps"]["bucket nodes"] = "bucket %s: no node %s in world.glb" % [b["id"], b["glb"]["node"]]
			continue
		node.get_parent().remove_child(node)
		node.owner = null
		node.name = "bucket_%d" % k
		buckets.add_child(node)
		var has_vcol: bool = node.mesh != null and node.mesh.get_surface_count() > 0 and (int(node.mesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_COLOR) != 0
		var has_tan: bool = node.mesh != null and node.mesh.get_surface_count() > 0 and (int(node.mesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_TANGENT) != 0
		node.material_override = _mat(b["material"], mats, tex, texrec, mat_cache, ids, report, false, has_vcol, has_tan)
		_closed(node, b, report)
		_form(node, b, report)
		_wind(node, b, report)
		_faces(node, report)
		var bmrec: Dictionary = mats.get(b["material"], {})
		_bevel_bucket(node, b, bmrec, bevel_meshes, report)
		_lod(node, b, report)
		if b.get("lod") is Dictionary and _lod_shader(node):
			node.set_meta("krator_rows", [{"item": k, "id": b["id"], "from": 0, "count": 1, "range": float(b["lod"]["range"])}])
			if _lod_uniforms(node, b["lod"]):
				report["lod_rows"]["buckets"] += 1
		node.set_meta("krator", {"id": b["id"], "kit": b["kit"], "name": b["name"], "label": b["label"], "material": b["material"]})
		ids["buckets"] += 1
		if b.get("records") is Array:
			node.set_meta("krator_records", PackedStringArray(b["records"]))
			node.set_meta("krator_record_ids", PackedStringArray(b["recordIds"]))
			node.set_meta("krator_pieces", b.get("pieces", {}))
			ids["bucket_records"] += (b["records"] as Array).size()
			if (b["records"] as Array).size() > 0:
				ids["buckets_with_records"] += 1
			for i in (b["recordIds"] as Array).size():
				if by_id.has(b["recordIds"][i]) and by_id[b["recordIds"][i]]["uid"] == b["records"][i]:
					ids["bucket_records_resolved"] += 1
		tris += int(b["triangles"])
	if scene:
		scene.free()
	if ids["buckets"] > ids["buckets_with_records"]:
		report["gaps"]["bucket records"] = "%d of %d buckets name no record (pieces in no registered volume)" % [ids["buckets"] - ids["buckets_with_records"], ids["buckets"]]

	# the terrain: the page's field where it has one (a mesh on its own grid and a HeightMapShape3D), else the sampled grid
	if d.get("stage") is Dictionary:
		(d["stage"] as Dictionary)["_dir"] = dir
		if (d["stage"] as Dictionary).get("ground") is Dictionary:
			((d["stage"] as Dictionary)["ground"] as Dictionary)["_dir"] = dir
	var look = d["stage"].get("ground") if d.get("stage") is Dictionary else null
	var t = d.get("terrain")
	if t is Dictionary:
		var grid: Dictionary = t["grid"] if t.get("grid") is Dictionary else {}
		var g: Node3D = null
		if t.get("field") is Dictionary:
			var f := KField.from_export(t["field"])
			if f == null:
				report["gaps"]["field"] = "terrain.field is not a readable krator-field"
			else:
				g = KratorField.build(f, look, grid)
				report["field"] = g.get_meta("krator")
				if has_org:
					report["gaps"]["field origin"] = "the field's mesh is built in the page's frame (under PageFrame): KratorField takes no origin yet"
				if t.get("probes") is Dictionary:   # the page's own h at points off the lattice, against KField.h here
					var mx := 0.0
					var pts: Array = t["probes"]["points"]
					for p in pts:
						mx = max(mx, abs(f.h(float(p[0]), float(p[1])) - float(p[2])))
					report["terrain_probes"] = {"points": pts.size(), "max_abs_m": mx}
		elif not grid.is_empty():
			var gg := grid.duplicate()
			gg["_origin"] = org
			if has_org:   # the grid about the origin: x0 and z0 less it in double precision, so the vertices stay small
				gg["x0"] = float(grid["x0"]) - org[0]
				gg["z0"] = float(grid["z0"]) - org[2]
			g = KData.ground(gg, look)
			g.position.y = -org[1]
			report["gaps"]["field"] = "the terrain is the page's h sampled on a grid: the build bakes no core/terrain field"
		if g != null:
			var has_water: bool = d.get("water") is Dictionary and (d["water"].get("surfaces", []) as Array).size() > 0
			if has_water:
				var dup_w: Node = g.get_node_or_null("Water")
				if dup_w != null:
					g.remove_child(dup_w)
					dup_w.free()
			elif not grid.is_empty() and grid.get("water") is Dictionary and t.get("field") is Dictionary:
				var wm := KData.water_sheet(grid)
				if wm:
					g.add_child(wm)
			if ground_rec != null:
				report["ground_layers"] = ground_layers(g, ground_rec, tex, texrec)
				if report["ground_layers"].has("gap"):
					report["gaps"]["ground layers"] = report["ground_layers"]["gap"]
			(frame if t.get("field") is Dictionary else root).add_child(g)
			root.set_meta("ground", g)
	else:
		report["gaps"]["terrain"] = "no terrain section"

	# the water (core/water through core/export's water section): the open surfaces drawn by the library's water shader,
	# and the page's own heights at the probes against KWater here
	if d.get("water") is Dictionary:
		var atm = Engine.get_main_loop().root.get_node_or_null("Atmos") if Engine.get_main_loop() is SceneTree else null
		var w_opts := {}
		var w_parent: Node3D = frame
		if has_org and d.get("box") is Array and (d["box"] as Array).size() == 4:
			w_opts = {"clip_box": d["box"], "local_origin": org}
			w_parent = root
		# the ground under the water, in the water's frame (krator/water_bake.gd: the rivers' shoals, the lakes' shores): the
		# page's heights, about the origin when the water is built about it (a grid's own x0/z0 are less the origin already)
		var g_node: Node3D = root.get_meta("ground") if root.has_meta("ground") else null
		if g_node != null:
			var loc := w_opts.has("local_origin")
			var g_shift: bool = has_org and not g_node.has_meta("field")
			var o0: float = org[0]
			var o1: float = org[1]
			var o2: float = org[2]
			w_opts["ground"] = func(x: float, z: float) -> float:
				var px := x + (o0 if loc else 0.0)
				var pz := z + (o2 if loc else 0.0)
				return KData.height_at(g_node, px - (o0 if g_shift else 0.0), pz - (o2 if g_shift else 0.0)) - (o1 if loc else 0.0)
		# the licensed water add-ons, when here (rendered runs only): the FFT open sea, and the dressing on falls of 8 m or more
		if KSeaFFT.present():
			w_opts["sea_fft"] = {}
		if KFallDress.present():
			w_opts["fall_dress"] = {"min_drop": 8.0}
		var wn := KratorWater.build(d["water"], d.get("box"), atm, 2.0, w_opts)
		w_parent.add_child(wn)
		var wr: Dictionary = wn.get_meta("report")
		wr["probes"] = KratorWater.check_probes(d["water"], wn.get_meta("surfaces", {}))
		report["water"] = wr
		for k in wr["gaps"]:
			report["gaps"]["water " + k] = wr["gaps"][k]
		if not (wr["not_drawn"] as Array).is_empty():
			report["gaps"]["water not drawn"] = "; ".join(PackedStringArray(wr["not_drawn"]))

	if d.get("atmos") is Dictionary and d["atmos"].get("format") == "krator-atmos":
		# loaded by path, not by class name: atmos_import.gd reads the Atmos autoload, which a --script run compiles late
		var a: Node3D = load(ATMOS).build_from(d["atmos"], path + "#atmos", to_scene)
		root.add_child(a)
		report["atmos"] = a.get_meta("report")
	if d.get("hazards") is Dictionary and d["hazards"].get("format") == "krator-hazard":
		var hz := hazards(d["hazards"], by_id)
		frame.add_child(hz)
		report["hazards"] = hz.get_meta("report")
		if int(report["hazards"]["unresolved"]) > 0:
			report["gaps"]["hazard records"] = "%d hazards name no registry record" % report["hazards"]["unresolved"]
		# KHazard is ported (krator/hazard/): a host makes them live with KHazardSet.from_import(hz) and steps each walker's
		# KHazardExposure; what is not: the stateFns (KTRAPS.state, KFIRE.run, Korona's pit, the tunnels'), ambient fields,
		# navigation regions, taboo areas
		report["gaps"]["hazard state"] = "KHazardSet.from_import makes these live; stateFns, ambient, navigation and taboos are not ported yet"
	if d.get("stage") is Dictionary:
		root.set_meta("stage", d["stage"])
	# where smoke rises and where a wall stains (core/export's marks section), in the page's frame: krator/kair.gd's emitters
	# and krator/kdecals.gd's leaks read them from this meta
	if d.get("marks") is Dictionary and d["marks"].get("format") == "krator-marks" and d["marks"].get("records") is Array:
		root.set_meta("marks", d["marks"]["records"])
		report["marks"] = (d["marks"]["records"] as Array).size()
	# a city's buildings, fixtures and furniture slots as nodes (the KRATOR_EXPORT shape)
	if d.get("fixtures") is Dictionary or d.get("furniture") is Dictionary or d.get("interiors") is Dictionary:
		report["records"] = records(frame, d, by_id)
	var meta := {}
	for k in d:
		if not (k in ["items", "buckets", "textures", "stage", "registry", "terrain", "atmos", "water", "hazards", "marks"]):
			meta[k] = d[k]
	root.set_meta("world", meta)
	KratorBiome.cell = KratorBiome.policy_cell(d["convention"])   # the export contract's LOD cell (convention.lod)
	root.set_meta("krator", {"box": d["box"], "build": d["build"], "convention": d["convention"], "origin": org})
	report["counts"] = {"items": d["items"].size(), "instances": ids["instances"], "fruit_items": fruit_items, "buckets": d["buckets"].size(), "triangles": tris,
		"materials": d["materials"].size(), "textures": tc, "records": by_id.size(), "load_ms": Time.get_ticks_msec() - t0}
	report["ids"] = ids
	if tc["missing"] > 0:
		report["gaps"]["textures"] = "%d textures have no image (an export without an encoder, or a library pack not copied to tex/)" % tc["missing"]
	return root


# a ground's layers (core/export's EXPORT.groundLayers: hook 'world-uv', role 'ground') on the terrain's ground.gdshader:
# the maps by texture id, each term's gain, amount and weight channel, the weights on the tile's grid as a texture
# (RGBA8, a name a channel, sampled bilinearly between grid points as the page's per-vertex weights are). Returns what it
# set, or {gap} when it cannot.
static func ground_layers(g: Node3D, rec: Dictionary, tex: Dictionary, texrec: Dictionary) -> Dictionary:
	var mi: MeshInstance3D = g as MeshInstance3D if g is MeshInstance3D and g.name == "Terrain" else g.get_node_or_null("Terrain") as MeshInstance3D
	if mi == null or mi.mesh == null:
		return {"gap": "no Terrain mesh to put the ground's layers on"}
	var mat := mi.mesh.surface_get_material(0) as ShaderMaterial
	if mat == null or mat.shader == null or not mat.shader.resource_path.ends_with("ground.gdshader"):
		return {"gap": "the terrain is not on ground.gdshader (the stage carries no ground look): its layers are not drawn"}
	if not ("world-uv" in KHooks.resolve(rec.get("hook"))["ids"]):
		return {"gap": "the ground record's hook %s is not world-uv" % rec.get("hook")}
	var L: Dictionary = rec.get("layers", {})
	var W = rec.get("weights")
	var names: Array = W["names"] if W is Dictionary else []
	var maps := []
	var terms: Array = L.get("terms", [])
	var out := {"maps": 0, "terms": terms.size(), "weights": names, "missing": []}
	if terms.size() > 3:
		return {"gap": "%d layer terms: ground.gdshader holds 3" % terms.size()}
	var tk := []
	for ti in terms.size():
		var t: Dictionary = terms[ti]
		for q in t["maps"]:
			maps.append([ti, q])
		var ch := names.find(t["weight"]) if t.get("weight") != null else -1
		if t.get("weight") != null and ch < 0:
			out["missing"].append("weight " + str(t["weight"]))
		tk.append(Vector4(float(t.get("gain", 1.0)), float(t.get("amount", 1.0)), float(ch), 0.0))
	while tk.size() < 3:
		tk.append(Vector4(1.0, 0.0, -1.0, 0.0))
	if maps.size() > 4 or names.size() > 4:
		return {"gap": "%d layer maps and %d weights: ground.gdshader holds 4 of each" % [maps.size(), names.size()]}
	var st := []
	var imgs := []
	var term := Vector4i.ZERO
	var flip := Vector4i.ONE
	for i in 4:
		if i < maps.size():
			var q: Dictionary = maps[i][1]
			var img: Texture2D = tex.get(q["map"])
			if img == null:
				out["missing"].append("map " + str(q["map"]))
			imgs.append(img)
			st.append(Vector4(float(q["scale"][0]), float(q["scale"][1]), float(q["offset"][0]), float(q["offset"][1])))
			term[i] = int(maps[i][0])
			flip[i] = 1 if bool(texrec.get(q["map"], {}).get("flipY", true)) else 0
		else:
			st.append(Vector4(1.0, 1.0, 0.0, 0.0))
	if not (out["missing"] as Array).is_empty():
		return {"gap": "the ground's layers name what the export does not hold: %s" % ", ".join(PackedStringArray(out["missing"]))}
	for i in imgs.size():
		mat.set_shader_parameter("layer%d" % i, imgs[i])
	mat.set_shader_parameter("layer_n", maps.size())
	mat.set_shader_parameter("layer_st", st)
	mat.set_shader_parameter("layer_term", term)
	mat.set_shader_parameter("layer_flip", flip)
	mat.set_shader_parameter("term_n", terms.size())
	mat.set_shader_parameter("term_k", tk)
	if W is Dictionary:
		var v := KData.floats(W["values"])
		var nx: int = int(W["nx"])
		var nz: int = int(W["nz"])
		var nn := names.size()
		var bytes := PackedByteArray()
		bytes.resize(nx * nz * 4)
		for s in nx * nz:
			for c in 4:
				bytes[s * 4 + c] = int(round(clampf(v[s * nn + c], 0.0, 1.0) * 255.0)) if c < nn else 0
		var wimg := Image.create_from_data(nx, nz, false, Image.FORMAT_RGBA8, bytes)
		mat.set_shader_parameter("weights_tex", ImageTexture.create_from_image(wimg))
		mat.set_shader_parameter("weights_box", Vector4(float(W["x0"]), float(W["z0"]), 1.0 / float(W["step"]), 0.0))
		mat.set_shader_parameter("weights_n", Vector2(nx, nz))
		out["grid"] = [nx, nz, float(W["step"])]
		mi.set_meta("krator_ground_weights", wimg)
	out["maps"] = maps.size()
	mi.set_meta("krator_ground_layers", rec["id"])
	return out


# a material by id, built once (KratorBiome._material: the foliage and bark shaders, the kits' kinds; a city's three.js
# material records, kind 'standard' or 'basic', on the library shader: _standard). instanced: the mesh is a MultiMesh
# (a world-uv record tiles an instance by its scale, a plain mesh keeps its uv)
static func _mat(id: Variant, mats: Dictionary, tex: Dictionary, texrec: Dictionary, cache: Dictionary, ids: Dictionary, report: Dictionary, instanced := true, has_vcol := false, has_tan := false) -> Material:
	var key := "%s|%s|%s|%s" % [id, instanced, has_vcol, has_tan]
	if cache.has(key):
		ids["materials_resolved"] += 1
		return cache[key]
	if not mats.has(id):
		ids["materials_missing"] += 1
		report["gaps"]["materials"] = "a mesh names material %s, which the world does not hold" % id
		return null
	ids["materials_resolved"] += 1
	var rec: Dictionary = mats[id]
	var m: Material = KDoor.material_for_name(String(rec.get("name", "")))   # core/door's glass ('kglass:<kind>'): KGLASS.SPEC's kind (krator/kdoor.gd)
	if m != null:
		pass
	elif rec.get("kind") in ["standard", "basic", "shader"]:
		m = _standard(rec, tex, texrec, instanced, report, has_tan)
	else:
		var bm := KratorBiome._material(rec, tex, texrec, instanced, report)
		if bm != null:
			if has_vcol and (bm.shader == KratorBiome.FOLIAGE or bm.shader == KratorBiome.BARK):
				bm.set_shader_parameter("srgb_vcol", true)
			if not instanced:
				# Buckets bake world/case positions into VERTEX (e.g. y = -1320 m or +3400 m), so height-proportional swayW must not multiply VERTEX.y
				if bm.shader == KratorBiome.FOLIAGE:
					bm.set_shader_parameter("sway_w", Vector3.ZERO)
					bm.set_shader_parameter("sway_c", 0.16)
				elif bm.shader == KratorBiome.BARK:
					var m_mode = bm.get_shader_parameter("mode")
					if (m_mode is int or m_mode is float) and int(m_mode) == 5:
						bm.set_shader_parameter("hang_a", 0.0)
		m = bm
	cache[key] = m
	return m


# a three.js MeshStandardMaterial or MeshBasicMaterial record (a city's: core/export/README.md, "Iziz") as Godot draws it.
# Opaque ones on the library surface (shaders/library.gdshader, or its two-sided or cut-out variant: KratorKmat.variant),
# its hooks resolved by name (krator/khooks.gd: world-uv, breakup; glass has no
# include of its own yet and draws as the plain surface), the maps by texture id; a transparent one (glass with an opacity,
# the moat) as a StandardMaterial3D with alpha blending. Returns the material; its meta "krator" names the record and the
# hooks it drew.
static func _standard(rec: Dictionary, tex: Dictionary, texrec: Dictionary, instanced: bool, report: Dictionary, has_tan := false) -> Material:
	var hk := KHooks.resolve(rec.get("hook"))
	var col := KData.colour(rec.get("colour", "#ffffff"), false)   # linear already (convention.colours.materials)
	var map_id = rec.get("map")
	var img: Texture2D = tex.get(map_id) if map_id != null else null
	if rec.get("kind") == "shader":
		_gap_once(report, "shader materials", "a ShaderMaterial a city's mesh uses (the vendored biome's own) is drawn plain from its colour")
	if str(rec.get("blending", "")) == "additive":
		var sadd := StandardMaterial3D.new()
		sadd.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sadd.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		sadd.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		sadd.cull_mode = BaseMaterial3D.CULL_DISABLED
		sadd.albedo_color = Color(col.r, col.g, col.b, float(rec.get("opacity", 1.0)))
		sadd.roughness = float(rec.get("roughness", 1.0))
		sadd.metallic = float(rec.get("metal", 0.0))
		if bool(rec.get("unlit", false)):
			sadd.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if img:
			sadd.albedo_texture = img
			if texrec.has(map_id):
				var r_add: Array = texrec[map_id].get("repeat", [1, 1])
				sadd.uv1_scale = Vector3(float(r_add[0]), float(r_add[1]), 1.0)
		sadd.set_meta("krator", {"material": rec["id"], "hooks": hk["ids"], "shader": "StandardMaterial3D (add)"})
		return sadd
	var is_mul_decal := str(rec.get("blending", "")) == "multiply"
	if not is_mul_decal and bool(rec.get("transparent", false)) and float(rec.get("opacity", 1.0)) >= 0.999 and float(rec.get("alphaTest", 0.0)) <= 0.0 and img != null:
		var m_img := img.get_image()
		if m_img != null and m_img.detect_alpha() == Image.ALPHA_NONE:
			is_mul_decal = true
	if is_mul_decal:
		var smul := StandardMaterial3D.new()
		smul.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		smul.blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		smul.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		smul.cull_mode = BaseMaterial3D.CULL_DISABLED
		smul.albedo_color = Color(col.r, col.g, col.b, float(rec.get("opacity", 1.0)))
		smul.roughness = float(rec.get("roughness", 1.0))
		smul.metallic = float(rec.get("metal", 0.0))
		if bool(rec.get("unlit", false)):
			smul.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if img:
			smul.albedo_texture = img
		smul.set_meta("krator", {"material": rec["id"], "hooks": hk["ids"], "shader": "StandardMaterial3D (mul)"})
		return smul
	if bool(rec.get("transparent", false)) and float(rec.get("opacity", 1.0)) < 0.999:
		var s := StandardMaterial3D.new()
		s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		s.albedo_color = Color(col.r, col.g, col.b, float(rec["opacity"]))
		s.roughness = float(rec.get("roughness", 1.0))
		s.metallic = float(rec.get("metal", 0.0))
		s.cull_mode = BaseMaterial3D.CULL_DISABLED
		if img:
			s.albedo_texture = img
		s.set_meta("krator", {"material": rec["id"], "hooks": hk["ids"], "shader": "StandardMaterial3D (alpha)"})
		return s
	var sm := ShaderMaterial.new()
	# one of the library surface's three shaders (KratorKmat.variant): the cut-out only for an alpha test with a map, both
	# faces where three draws both (a record without the field is drawn on both, as every record was before 2026-11-23)
	var at_rec = rec.get("alphaTest")
	# a record three draws from inside only (side "back": section 13) is drawn on both faces here, and the report says so
	if str(rec.get("side", "")) == "back":
		_gap_once(report, "back side", "a material three draws from inside only (side: back) is drawn on both faces: no library shader culls the front")
	sm.shader = KratorKmat.variant(bool(rec.get("doubleSided", true)) or str(rec.get("side", "")) == "back", float(at_rec) if (at_rec is int or at_rec is float) else 0.0, img != null)
	sm.set_shader_parameter("colour", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("has_albedo", img != null)
	if img:
		sm.set_shader_parameter("albedo_tex", img)
		sm.set_shader_parameter("flip_v", bool(texrec.get(map_id, {}).get("flipY", true)))
	elif map_id != null:
		_gap_once(report, "missing images", "a material names a texture the export holds no image for: drawn from its colour")
	for slot in [["normalMap", "normal_tex", "has_normal"], ["roughnessMap", "rough_tex", "has_rough"]]:
		var t = rec.get(slot[0])
		var ti: Texture2D = tex.get(t) if t != null else null
		sm.set_shader_parameter(slot[2], ti != null)
		if ti:
			sm.set_shader_parameter(slot[1], ti)
	sm.set_shader_parameter("normal_scale", float(rec.get("normalScale", 1.0)))
	sm.set_shader_parameter("roughness_k", clampf(float(rec.get("roughness", 1.0)), 0.0, 1.0))
	sm.set_shader_parameter("metal", clampf(float(rec.get("metal", 0.0)), 0.0, 1.0))
	sm.set_shader_parameter("specular_k", clampf(float(rec.get("specular", 0.5)), 0.0, 1.0))
	sm.set_shader_parameter("tint", bool(rec.get("tint", true)))
	sm.set_shader_parameter("unlit", bool(rec.get("unlit", false)))
	# M7, M9, M10: the weathering amounts and the detail layer by the surface's class; the mesh's tangents where it has them
	var w_cls := KratorWeather.class_of(rec.get("lib"), str(rec.get("family", "")))
	var w_amt := KratorWeather.amounts(rec.get("lib"), str(rec.get("family", "")))
	if sm.shader == KratorKmat.LIB_CUTOUT:   # a plant card, a grille, a fringe: it drifts in colour, and takes no run-off, moss or dust
		w_amt = Vector4(minf(w_amt.x, 0.4), 0.0, 0.0, 0.0)
	sm.set_shader_parameter("weather_k", w_amt)
	var d_tile := Vector2(2.0, 2.0)   # the metres one tile of the surface's uv covers: 1 / K of a world-uv record, else its scale
	if rec.get("worldUV") is Dictionary and float((rec["worldUV"] as Dictionary).get("K", 0.0)) > 0.0:
		d_tile = Vector2.ONE / float(rec["worldUV"]["K"])
	elif rec.get("scale") is Array and (rec["scale"] as Array).size() >= 2:
		d_tile = Vector2(float(rec["scale"][0]), float(rec["scale"][1]))
	KratorDetail.set_on(sm, w_cls if img != null else "", d_tile)   # a surface with no map has no uv worth tiling by
	sm.set_shader_parameter("mesh_tangents", has_tan)
	var at_val = rec.get("alphaTest")
	sm.set_shader_parameter("alpha_test", clampf(float(at_val) if (at_val is int or at_val is float) else 0.0, 0.0, 1.0))
	if rec.get("emissive") != null:
		var e := KData.colour(rec["emissive"], false) * float(rec.get("emissiveIntensity", 1.0))
		sm.set_shader_parameter("emission", Vector3(e.r, e.g, e.b))
	# the map's own repeat and offset (three's uvTransform) where no world-uv replaces it
	if img and texrec.has(map_id):
		var r: Array = texrec[map_id].get("repeat", [1, 1])
		var o: Array = texrec[map_id].get("offset", [0, 0])
		sm.set_shader_parameter("uv_scale", Vector3(float(r[0]), float(r[1]), 1.0))
		sm.set_shader_parameter("uv_offset", Vector3(float(o[0]), float(o[1]), 0.0))
	# hook 'world-uv' (vWorldUV): an instance tiles by the two scale axes its face spans times K, with no per-instance
	# start; a plain mesh keeps the uv it carries
	var wuv = rec.get("worldUV")
	if "world-uv" in hk["ids"] and wuv is Dictionary and instanced:
		var k := float(wuv.get("K", 1.0))
		sm.set_shader_parameter("world_uv", true)
		sm.set_shader_parameter("world_uv_offset", false)
		sm.set_shader_parameter("tile_m", Vector2(1.0 / k, 1.0 / k))
	if "breakup" in hk["ids"] and rec.get("breakup") is Dictionary:
		var b: Dictionary = rec["breakup"]
		sm.set_shader_parameter("bu_mix", float(b.get("mix", 0.0)))
		sm.set_shader_parameter("bu_macro", float(b.get("macro", 0.0)))
		sm.set_shader_parameter("bu_cell", float(b.get("cell", 8.0)))
	# hook 'triplanar' (the Iziz court finishes): the map from three sides in the mesh's frame; no UVs, so no normal map
	var tri = rec.get("triplanar")
	if "triplanar" in hk["ids"] and tri is Dictionary and img:
		sm.set_shader_parameter("triplanar", true)
		sm.set_shader_parameter("tri_per_m", 1.0 / max(float(tri.get("tile", 0.5)), 0.01))
		sm.set_shader_parameter("tri_gain", float(tri.get("gain", 1.0)) if bool(tri.get("detail", false)) else 1.0)
		sm.set_shader_parameter("has_normal", false)
		sm.set_shader_parameter("has_rough", false)
	if "glass" in hk["ids"]:
		_gap_once(report, "hook glass", "records with hook 'glass' draw as the library surface: lib/glass.gdshaderinc's Fresnel is not wired into library.gdshader yet")
	sm.set_meta("krator", {"material": rec["id"], "hooks": hk["ids"], "shader": sm.shader.resource_path.get_file(), "world_uv": "world-uv" in hk["ids"] and instanced})
	return sm


# Which of the library surface's shaders a node ended on, counted in report["faces"] {culled, two_sided, cutout,
# moved: [why, ...]}: KratorKmat.fit moves a back-culled node to the two-sided twin when its instances are mirrored or
# its triangles wind against their normals (the export bakes a mirrored mesh's matrix and keeps its index order).
# an item or a bucket the export marks `closed` (a closed solid, GODOT-LOOK-PLAN.md section 13): a double-sided material
# on it culls its back faces, which nothing can see. _faces, next, puts it back on both if its instances are mirrored.
static func _closed(gi: GeometryInstance3D, rec: Dictionary, report: Dictionary) -> void:
	if not bool(rec.get("closed", false)):
		return
	var sm := gi.material_override as ShaderMaterial
	if sm == null or sm.shader != KratorKmat.LIB_TWOSIDED:
		return
	gi.material_override = KratorKmat.onesided(sm)
	report["closed_culled"] = int(report.get("closed_culled", 0)) + 1


# a bucket exported with the form's fields (core/export: its record's `form`, the glb's second UV set): its material's
# twin with form_uv2 on, so the weathering draws the foot band from the height (shaders/lib/weather.gdshaderinc kw_foot)
static func _form(mi: MeshInstance3D, rec: Dictionary, report: Dictionary) -> void:
	if not rec.has("form") or mi.mesh == null or mi.mesh.get_surface_count() == 0:
		return
	if (int((mi.mesh as ArrayMesh).surface_get_format(0)) & Mesh.ARRAY_FORMAT_TEX_UV2) == 0:
		_gap_once(report, "form", "a bucket says it carries the form's fields and its mesh has no second UV set")
		return
	var sm := mi.material_override as ShaderMaterial
	if sm == null or not KratorKmat.is_lib(sm.shader):
		return
	if not sm.has_meta("krator_form"):
		var t := sm.duplicate() as ShaderMaterial
		t.set_shader_parameter("form_uv2", true)
		for k in ["krator_twosided", "krator_onesided"]:
			if t.has_meta(k):
				t.remove_meta(k)
		sm.set_meta("krator_form", t)
	mi.material_override = sm.get_meta("krator_form")
	report["form_buckets"] = int(report.get("form_buckets", 0)) + 1


# a biome bucket exported with the wind fields (its record's `wind`, the glb's second UV set): its bark material's twin
# with wind_uv2 on (shaders/bark.gdshader: a twig gives, a trunk stands)
static func _wind(mi: MeshInstance3D, rec: Dictionary, report: Dictionary) -> void:
	if not rec.has("wind") or mi.mesh == null or mi.mesh.get_surface_count() == 0:
		return
	var sm := mi.material_override as ShaderMaterial
	if sm == null or KratorCells.source_shader(sm.shader) != KratorBiome.BARK or (int((mi.mesh as ArrayMesh).surface_get_format(0)) & Mesh.ARRAY_FORMAT_TEX_UV2) == 0:
		return
	if not sm.has_meta("krator_wind"):
		var t := sm.duplicate() as ShaderMaterial
		t.set_shader_parameter("wind_uv2", true)
		sm.set_meta("krator_wind", t)
	mi.material_override = sm.get_meta("krator_wind")
	report["wind_buckets"] = int(report.get("wind_buckets", 0)) + 1


# Procedural zero-triangle edge beveling on architectural Items and Buckets drawn by the opaque library shaders
# (skipping flora, dynamic fauna, ground, cutout cards, and meshes that already carry `form` or `wind` UV2 channels).
static func _bevel_item(mmi: MultiMeshInstance3D, rec: Dictionary, mrec: Dictionary, mesh_cache: Dictionary, report: Dictionary) -> void:
	if mmi.multimesh == null or mmi.multimesh.mesh == null or mmi.multimesh.mesh.get_surface_count() == 0:
		return
	if str(rec.get("kit", "")) == "flora" or bool(rec.get("dynamic", false)) or rec.has("form") or rec.has("wind") or str(mrec.get("role", "")) == "ground":
		return
	var sm := mmi.material_override as ShaderMaterial
	if sm == null or (sm.shader != KratorKmat.LIB and sm.shader != KratorKmat.LIB_TWOSIDED) or sm.get_shader_parameter("form_uv2") == true or sm.get_shader_parameter("unlit") == true:
		return
	var src := mmi.multimesh.mesh
	if (int(src.surface_get_format(0)) & Mesh.ARRAY_FORMAT_TEX_UV2) != 0:
		return
	var bmesh := KratorKmat.bake_crease_uv2_mesh(src, mesh_cache, 75000)
	if bmesh != src and (int(bmesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_TEX_UV2) != 0:
		mmi.multimesh.mesh = bmesh
		mmi.material_override = KratorKmat.beveled(sm, 0.045)
		report["bevel_items"] = int(report.get("bevel_items", 0)) + 1


static func _bevel_bucket(mi: MeshInstance3D, rec: Dictionary, mrec: Dictionary, mesh_cache: Dictionary, report: Dictionary) -> void:
	if mi.mesh == null or mi.mesh.get_surface_count() == 0:
		return
	if str(rec.get("kit", "")) == "flora" or rec.has("form") or rec.has("wind") or str(mrec.get("role", "")) == "ground":
		return
	var sm := mi.material_override as ShaderMaterial
	if sm == null or (sm.shader != KratorKmat.LIB and sm.shader != KratorKmat.LIB_TWOSIDED) or sm.get_shader_parameter("form_uv2") == true or sm.get_shader_parameter("unlit") == true:
		return
	var src := mi.mesh
	if (int(src.surface_get_format(0)) & Mesh.ARRAY_FORMAT_TEX_UV2) != 0:
		return
	var bmesh := KratorKmat.bake_crease_uv2_mesh(src, mesh_cache, 75000)
	if bmesh != src and (int(bmesh.surface_get_format(0)) & Mesh.ARRAY_FORMAT_TEX_UV2) != 0:
		mi.mesh = bmesh
		mi.material_override = KratorKmat.beveled(sm, 0.045)
		report["bevel_buckets"] = int(report.get("bevel_buckets", 0)) + 1


static func _faces(gi: GeometryInstance3D, report: Dictionary) -> void:
	var sm := gi.material_override as ShaderMaterial
	if sm == null or not KratorKmat.is_lib(sm.shader):
		return
	if not report.has("faces"):
		report["faces"] = {"culled": 0, "two_sided": 0, "cutout": 0, "moved": []}
	var f: Dictionary = report["faces"]
	var why := KratorKmat.fit(gi)
	if why != "":
		if (f["moved"] as Array).size() < 24:
			(f["moved"] as Array).append("%s: %s" % [gi.name, why])
		f["two_sided"] += 1
	elif sm.shader == KratorKmat.LIB:
		f["culled"] += 1
	elif sm.shader == KratorKmat.LIB_CUTOUT:
		f["cutout"] += 1
	else:
		f["two_sided"] += 1


static func _gap_once(report: Dictionary, k: String, msg: String) -> void:
	if not report["gaps"].has(k):
		report["gaps"][k] = msg


# a city's records as nodes, in the KRATOR_EXPORT shape (Yuni's GAME_EXPORT.md; core/export/README.md, "Iziz"): a
# "Records" node holding Building_<id> (Building.<id> as a valid node name) per building record of the registry (at its base centre, turned by ry; meta
# krator the record), each building's fixtures as its children (Door_<id>, Window_<id>, Light_<id>: Marker3D, local +z out,
# meta krator the record and krator_host its host), each building's interior (the interiors section: Interior_<id>, below),
# and Furniture_<record> per furniture placement (meta krator_piece).
# Returns {buildings, fixtures, fixtures_parented, furniture, furniture_resolved} and, with an interiors section,
# {interiors, rooms, walls, links, interiors_unparented}.
static func records(root: Node3D, d: Dictionary, by_id: Dictionary) -> Dictionary:
	var out := {"buildings": 0, "fixtures": 0, "fixtures_parented": 0, "furniture": 0, "furniture_resolved": 0}
	var R := Node3D.new()
	R.name = "Records"
	root.add_child(R)
	var bnodes := {}
	for id in by_id:
		var r: Dictionary = by_id[id]
		if r.get("class") != "building" or r.get("set"):
			continue
		var n := Node3D.new()
		n.name = ("Building.%s" % id).validate_node_name()   # Building_bld_00042: Godot keeps no "." in a node name
		n.transform = _rec_xf(r)
		n.set_meta("krator", r)
		R.add_child(n)
		bnodes[id] = n
		out["buildings"] += 1
	var F = d.get("fixtures")
	if F is Dictionary:
		for r in F.get("records", []):
			out["fixtures"] += 1
			var m := Marker3D.new()
			m.name = ("%s.%s" % [str(r.get("kind", "fixture")).capitalize(), r["id"]]).validate_node_name()
			m.set_meta("krator", r)
			m.set_meta("krator_host", r.get("host"))
			var p = bnodes.get(r.get("parent"))
			if p != null:
				p.add_child(m)
				m.transform = (p as Node3D).transform.affine_inverse() * _rec_xf(r)
				out["fixtures_parented"] += 1
			else:
				R.add_child(m)
				m.transform = _rec_xf(r)
	# the interiors section (krator-interiors, building-local): each building's room graph under its Building node as
	# Interior_<id>, built by the spike's own interior builder (krator/records_import.gd _interior: rooms as floor
	# polygons with their record, walls as StaticBody3D boxes named -col, a NavigationRegion3D per storey and one for
	# the yard, a NavigationLink3D per door, stair and ladder link), plus a Marker3D per link (Links/Link_<id>, meta
	# krator the link, krator_kind its kind) at the threshold
	var I = d.get("interiors")
	var room_defs := []
	if I is Dictionary and I.get("buildings") is Array:
		out["interiors"] = 0
		out["rooms"] = 0
		out["walls"] = 0
		out["links"] = 0
		out["interiors_unparented"] = 0
		var irep := {"gaps": {}}
		for B in I["buildings"]:
			var p = bnodes.get(B.get("id"))
			if p == null:
				out["interiors_unparented"] += 1
				continue
			var b_xf: Transform3D = (p as Node3D).transform
			var b_inv: Transform3D = b_xf.affine_inverse()
			var bid := str(B.get("id", ""))
			var it := {"frame": "building-local", "rooms": [], "walls": B.get("walls", []), "nav": {"nodes": [], "edges": []}}
			if B.get("yard") is Dictionary:
				it["yard"] = B["yard"]
			var local_rooms := []
			for S in B.get("storeys", []):
				var sh := float(S.get("h", 3.0))
				for r in S.get("rooms", []):
					var rr: Dictionary = (r as Dictionary).duplicate()
					rr["lvl"] = int(S.get("k", 0))
					it["rooms"].append(rr)
					var y0 := float(r.get("y", 0.0))
					var rh := float(r.get("h", sh))
					var rpoly: Array = r.get("poly", [])
					var cx := 0.0
					var cz := 0.0
					if not rpoly.is_empty():
						for pt in rpoly:
							cx += float(pt[0])
							cz += float(pt[1])
						cx /= float(rpoly.size())
						cz /= float(rpoly.size())
					var rdef := {
						"id": "%s:%s" % [bid, str(r.get("id", ""))],
						"building": bid,
						"poly": rpoly,
						"y0": y0 - 0.15,
						"y1": y0 + rh + 0.15,
						"inv_xf": b_inv,
						"center": b_xf * Vector3(cx, y0 + rh * 0.5, cz),
						"portals": [],
						"doors": []
					}
					local_rooms.append(rdef)
					room_defs.append(rdef)
			var L := Node3D.new()
			L.name = "Links"
			for l in B.get("links", []):
				var lid := str(l.get("id", ""))
				var m := Marker3D.new()
				m.name = ("Link_%s" % lid).validate_node_name()
				var at: Array = l.get("at", [0, 0, 0])
				m.position = Vector3(float(at[0]), float(at[1]), float(at[2]))
				m.set_meta("krator", l)
				m.set_meta("krator_kind", l.get("kind"))
				L.add_child(m)
				var fa: Array = l.get("from", at)
				var ta: Array = l.get("to", at)
				var wf := b_xf * Vector3(float(fa[0]), float(fa[1]) + 0.5, float(fa[2]))
				var wt := b_xf * Vector3(float(ta[0]), float(ta[1]) + 0.5, float(ta[2]))
				var wa := b_xf * Vector3(float(at[0]), float(at[1]) + 0.5, float(at[2]))
				var ra := KratorLampPool.room_at(local_rooms, wf)
				var rb := KratorLampPool.room_at(local_rooms, wt)
				if ra != "" and rb != "" and ra != rb:
					for rd in local_rooms:
						if rd["id"] == ra and not (rb in rd["portals"]):
							(rd["portals"] as Array).append(rb)
						elif rd["id"] == rb and not (ra in rd["portals"]):
							(rd["portals"] as Array).append(ra)
				elif ra != "" or rb != "":
					var rin := ra if ra != "" else rb
					for rd in local_rooms:
						if rd["id"] == rin:
							(rd["doors"] as Array).append(wa)
				if Vector3(fa[0], fa[1], fa[2]).distance_to(Vector3(ta[0], ta[1], ta[2])) < 0.05:
					continue   # an interior door between two rooms whose floors meet: the regions join by their edges
				it["nav"]["nodes"].append({"id": lid + ".a", "x": fa[0], "y": fa[1], "z": fa[2]})
				it["nav"]["nodes"].append({"id": lid + ".b", "x": ta[0], "y": ta[1], "z": ta[2]})
				it["nav"]["edges"].append({"id": lid, "a": lid + ".a", "b": lid + ".b", "kind": l.get("kind")})
			var n: Node3D = KratorRecords._interior({"building": {"id": B["id"]}, "interior": it}, irep)
			n.add_child(L)
			(p as Node3D).add_child(n)
			out["interiors"] += 1
			out["rooms"] += it["rooms"].size()
			out["walls"] += (it["walls"] as Array).size()
			out["links"] += (B.get("links", []) as Array).size()
		for k in irep["gaps"]:
			if k != "wall openings":   # solid boxes: every build's walls, known (records_import.gd)
				out["interiors_gap_" + str(k)] = irep["gaps"][k]
	if not room_defs.is_empty():
		R.set_meta("rooms", room_defs)
		root.set_meta("rooms", room_defs)
		var indoor_lamps := []
		if F is Dictionary:
			for r in F.get("records", []):
				var kd := str(r.get("kind", ""))
				if kd in ["light", "lamp", "bulb", "hearth", "lantern"]:
					var a: Array = r.get("at", [0, 0, 0])
					var wp := Vector3(float(a[0]), float(a[1]), float(a[2]))
					var rid := KratorLampPool.room_at(room_defs, wp)
					indoor_lamps.append({
						"id": str(r.get("id", "")),
						"kind": "bulb" if rid != "" else "lamp",
						"room": rid,
						"at": [wp.x, wp.y, wp.z],
						"color": str(r.get("color", "#ffd49a")),
						"radius": float(r.get("radius", 9.0 if rid != "" else 20.0)),
						"amp": float(r.get("amp", 1.0)),
						"hours": r.get("hours", [0.0, 24.0] if rid != "" else [17.2, 30.8])
					})
		if not indoor_lamps.is_empty():
			var pool := KratorLampPool.new()
			pool.name = "InteriorLampPool"
			pool.lamps = indoor_lamps
			pool.rooms = room_defs
			pool.hero_shadows = 1
			R.add_child(pool)
			out["interior_lamps"] = indoor_lamps.size()
	var U = d.get("furniture")
	if U is Dictionary:
		var pieces := {}
		for p in U.get("pieces", []):
			pieces[p["id"]] = p
		for pl in U.get("placements", []):
			out["furniture"] += 1
			var m := Marker3D.new()
			m.name = ("Furniture.%s" % str(pl["record"])).validate_node_name()
			m.transform = _rec_xf({"at": pl["at"], "ry": pl.get("ry", 0.0)})
			m.set_meta("krator", by_id.get(pl["record"], {}))
			m.set_meta("krator_piece", pieces.get(pl["piece"], {}))
			R.add_child(m)
			if by_id.has(pl["record"]) and pieces.has(pl["piece"]):
				out["furniture_resolved"] += 1
	return out


static func _rec_xf(r: Dictionary) -> Transform3D:
	var at: Array = r.get("at", [0, 0, 0])
	return Transform3D(Basis(Vector3.UP, float(r.get("ry", 0.0))), Vector3(float(at[0]), float(at[1]), float(at[2])))


# a library map by reference: <dir>/tex/pack.json's family names its file for the slot (tools/textures/pack.py's output);
# an export from several packs (a kit on Iziz's page) holds <pack>.pack.json for each, its files side by side in tex/
static func _library(dir: String, t: Dictionary, packs: Dictionary) -> Texture2D:
	var pj := dir + "/tex/%s.pack.json" % str(t.get("pack", ""))
	if not FileAccess.file_exists(pj):
		pj = dir + "/tex/pack.json"
	if not packs.has(pj):
		packs[pj] = KData.read_json(pj) if FileAccess.file_exists(pj) else {}
	var fams: Dictionary = (packs[pj] as Dictionary).get("families", {})
	var fam: Dictionary = fams.get(t["family"], {})
	var file = fam.get("files", {}).get(t["slot"])
	if file == null:
		return null
	var role := "normal" if t.get("slot") == "normalMap" else ("data" if t.get("slot") == "roughnessMap" else "albedo")
	return KratorCook.texture_file(dir + "/tex/" + str(file), role)   # decoded, mipmapped and compressed once (krator/cook.gd)


# an externalized sidecar image (tools/world_images.py: <dir>/tex/img.<sha16>.webp, "from": "file")
static func _file_tex(dir: String, t: Dictionary, role := "albedo") -> Texture2D:
	var rel := str(t.get("file", ""))
	if rel == "" or "\\" in rel or rel.begins_with("/") or ".." in rel.split("/"):
		return null
	return KData.texture_from_file(dir + "/" + rel, role)


# a LOD-chunked mesh: visibility measured from the chunk's centre, as KratorBiome places it (the node moves to the
# centre and its instances or vertices move back by as much)
static func _lod(gi: GeometryInstance3D, rec: Dictionary, report: Dictionary) -> void:
	var lod = rec.get("lod")
	if lod == null:
		return
	var c: PackedStringArray = str(lod["chunk"]).split(",")
	var C := _chunk_size(lod)
	var o := Vector3((float(c[0]) + 0.5) * C, 0.0, (float(c[1]) + 0.5) * C)
	if gi is MultiMeshInstance3D:
		var mm: MultiMesh = (gi as MultiMeshInstance3D).multimesh
		var buf := mm.buffer   # through the buffer: headless, get_instance_transform answers the identity
		var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
		for i in mm.instance_count:
			buf[i * stride + 3] -= o.x
			buf[i * stride + 7] -= o.y
			buf[i * stride + 11] -= o.z
		mm.buffer = buf
	elif gi is MeshInstance3D:
		var src: Mesh = (gi as MeshInstance3D).mesh
		var out := ArrayMesh.new()
		for s in src.get_surface_count():
			var a := src.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for i in v.size():
				v[i] -= o
			a[Mesh.ARRAY_VERTEX] = v
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			out.surface_set_material(s, src.surface_get_material(s))
		(gi as MeshInstance3D).mesh = out
	gi.position = o
	KratorBiome._apply_lod(gi, rec, report, C * 0.7071)   # a whole chunk at its centre


# THE HAZARDS (core/export's hazards section, krator-hazard; core/hazard/GODOT.md, "One node per record"): an Area3D a
# record, at its `at` turned by `ry` about +Y, its shape in the record's local metres (cyl, sphere, box, poly as a
# CollisionPolygon3D extruded over y0..y1), monitoring on and monitorable off, meta krator_hazard (the record: its filled
# hazard, shape and uid) and krator_record (its registry record, when the registry holds it). The node "Hazards" carries the
# kinds table and the navigation layers. Public so a test can build one from a section alone.
static func hazards(hz: Dictionary, by_id: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "Hazards"
	root.set_meta("kinds", hz.get("kinds", {}))
	if hz.get("areas") is Array:
		root.set_meta("areas", hz["areas"])       # the taboo areas (KHazardSet.from_import reads them)
	root.set_meta("layers", hz.get("layers", {}))
	var rep := {"records": 0, "shapes": {}, "unresolved": 0, "bad": []}
	for h in hz.get("records", []):
		var s: Dictionary = h.get("shape", {})
		var at: Array = h.get("at", [0, 0, 0])
		var a := Area3D.new()
		a.name = "hazard_%d" % int(rep["records"])
		a.position = Vector3(float(at[0]), float(at[1]), float(at[2]))
		a.rotation.y = float(h.get("ry", 0.0))
		a.monitoring = true
		a.monitorable = false
		var t := str(s.get("type", ""))
		var hh := float(s["h"]) if s.get("h") != null else 2.0
		var y0 := float(s["y0"]) if s.get("y0") != null else 0.0
		var y1 := float(s["y1"]) if s.get("y1") != null else hh
		var cs := CollisionShape3D.new()
		match t:
			"cyl":
				var c := CylinderShape3D.new()
				c.radius = float(s.get("r", 1.0))
				c.height = y1 - y0
				cs.shape = c
				cs.position.y = (y0 + y1) * 0.5
			"sphere":
				var q := SphereShape3D.new()
				q.radius = float(s.get("r", 1.0))
				cs.shape = q
				cs.position.y = y0
			"box":
				var b := BoxShape3D.new()
				b.size = Vector3(float(s.get("w", 2.0)), y1 - y0, float(s.get("d", 2.0)))
				cs.shape = b
				cs.position.y = (y0 + y1) * 0.5
			"poly":
				cs.free()
				cs = null
				var pts := PackedVector2Array()
				for v in s.get("pts", []):
					pts.append(Vector2(float(v[0]), float(v[1])))
				var poly_area2 := 0.0
				for pi_a: int in pts.size():
					var p_cur := pts[pi_a]
					var p_nxt := pts[(pi_a + 1) % pts.size()]
					poly_area2 += p_cur.x * p_nxt.y - p_nxt.x * p_cur.y
				var needs_buffer := pts.size() < 3 or absf(poly_area2) < 0.25
				if not needs_buffer and Geometry2D.decompose_polygon_in_convex(pts).is_empty():
					needs_buffer = true
				if pts.size() >= 2 and needs_buffer:
					var half_w := maxf(float(s["edge"]) if s.get("edge") != null else 1.5, 0.75)
					var buffered := Geometry2D.offset_polyline(pts, half_w)
					if not buffered.is_empty():
						pts = buffered[0]
				if pts.size() >= 3 and not Geometry2D.decompose_polygon_in_convex(pts).is_empty():
					var p := CollisionPolygon3D.new()   # its plane is local XY, extruded along z: turned so x, y read the record's dx, dz
					p.polygon = pts
					p.depth = y1 - y0
					p.rotation.x = PI * 0.5
					p.position.y = (y0 + y1) * 0.5
					a.add_child(p)
			_:
				cs.free()
				cs = null
				(rep["bad"] as Array).append(str(h.get("id")))
		if cs != null:
			a.add_child(cs)
		rep["shapes"][t] = int(rep["shapes"].get(t, 0)) + 1
		a.set_meta("krator_hazard", h)
		var rid := str(h.get("id"))
		var r = by_id.get(rid, by_id.get(rid.split("#")[0]))
		if r != null:
			a.set_meta("krator_record", r)
		else:
			rep["unresolved"] += 1
		root.add_child(a)
		rep["records"] += 1
	root.set_meta("report", rep)
	return root


# a chunk's size: the page's BIO.LOD.chunk, or a coarsened item's own (BIO.LOD.minTris: lod.size, its key in those units)
static func _chunk_size(lod: Dictionary) -> float:
	return float(lod["size"]) if lod.get("size") != null else CHUNK


# whether a node draws on a shader that takes the per-row LOD (shaders/lib/lod.gdshaderinc: the leaf and bark shaders)
static func _lod_shader(gi: GeometryInstance3D) -> bool:
	var sm := gi.material_override as ShaderMaterial
	if sm == null:
		return false
	var src := KratorCells.source_shader(sm.shader)
	return src == KratorBiome.FOLIAGE or src == KratorBiome.BARK or src == KFruit.SHADER


# THE ROWS' OWN RANGES (GRAPHIC-LOAD.md, recommendation 3). core/export splits a merged chunk mesh (BIO.LOD.merge) into one
# record per range; here the records of one chunk mesh (kit, name, material, chunk, minRange, loose) are merged back into
# one node, rows longest range first, up to four ranges a node, and the leaf and bark shaders cull each row at its own
# range: from the chunk box, as three's lodTick switches a chunk, or from the instance's own origin when no tree owns any of
# its rows (lod.loose, BIO.LOD.cull), dithering out over lod.fade (lib/lod.gdshaderinc). The node's own visibility range
# stays as a coarse cull at the longest range widened by the chunk's half-diagonal; the shader has emptied the node by
# then, so it no longer fades. Returns {nodes, merged (records folded into another's node), rows (item nodes the shader
# culls by row), loose (of them, measured per instance), buckets (bucket nodes culled at their box)}
static func _lod_rows(items: Node3D, recs: Array) -> Dictionary:
	var groups := {}
	var order := []
	for n in items.get_children():
		var mmi := n as MultiMeshInstance3D
		var it: Dictionary = recs[int(n.get_meta("krator_rows")[0]["item"])]
		var lod = it.get("lod")
		if not (lod is Dictionary) or not _lod_shader(mmi) or bool(it["dynamic"]) or mmi.has_meta("krator_owners") or mmi.has_meta("krator_ap0"):
			continue
		var mm := mmi.multimesh
		var key := "%s|%s|%s|%s|%s|%s|%s|%s|%s|%s" % [it["kit"], it["name"], it["material"], lod["chunk"], _chunk_size(lod), lod["minRange"],
			lod.get("loose", false), lod.get("fade", 0.0), mm.use_colors, mm.use_custom_data]
		if not groups.has(key):
			groups[key] = []
			order.append(key)
		groups[key].append(mmi)
	var out := {"nodes": 0, "merged": 0, "rows": 0, "loose": 0, "buckets": 0}
	for key in order:
		var g: Array = groups[key]
		g.sort_custom(func(a, b): return float(a.get_meta("krator_rows")[0]["range"]) > float(b.get_meta("krator_rows")[0]["range"]))
		var i := 0
		while i < g.size():
			var part := g.slice(i, i + 4)
			i += 4
			var node: MultiMeshInstance3D = part[0] if part.size() == 1 else _merge_rows(part)
			out["merged"] += part.size() - 1
			var lod: Dictionary = recs[int(node.get_meta("krator_rows")[0]["item"])]["lod"]
			if _lod_uniforms(node, lod):
				out["rows"] += 1
				if lod.get("loose", false):
					out["loose"] += 1
	out["nodes"] = items.get_child_count()
	return out


# one node from several of one chunk's records (sorted longest range first): the buffers end to end, the side tables too
static func _merge_rows(part: Array) -> MultiMeshInstance3D:
	var first: MultiMeshInstance3D = part[0]
	var mm0 := first.multimesh
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = mm0.use_colors
	mm.use_custom_data = mm0.use_custom_data
	mm.mesh = mm0.mesh
	var buf := PackedFloat32Array()
	var rows := []
	var uids := PackedStringArray()
	var index := PackedInt32Array()
	var names := PackedStringArray()
	var lab := PackedInt32Array()
	var with_uids := true
	var with_labels := false
	for n in part:
		with_labels = with_labels or n.has_meta("krator_labels")
		with_uids = with_uids and n.has_meta("krator_records")
	var total := 0
	for n in part:
		var m: MultiMesh = n.multimesh
		buf.append_array(m.buffer)
		var r: Dictionary = (n.get_meta("krator_rows")[0] as Dictionary).duplicate()
		r["from"] = total
		rows.append(r)
		if with_uids:
			uids.append_array(n.get_meta("krator_records"))
			index.append_array(n.get_meta("krator_index", PackedInt32Array()))
		if with_labels:   # one table for the node: each record's names joined in, its rows renumbered
			var L: Dictionary = n.get_meta("krator_labels", {"names": PackedStringArray([str(n.get_meta("krator")["label"])]), "index": PackedInt32Array()})
			var LI: PackedInt32Array = L["index"]
			var remap := PackedInt32Array()
			for nm in L["names"]:
				var j := names.find(nm)
				if j < 0:
					j = names.size()
					names.append(nm)
				remap.append(j)
			for q in m.instance_count:
				lab.append(remap[LI[q]] if q < LI.size() else remap[0])
		total += m.instance_count
	mm.instance_count = total
	mm.buffer = buf
	first.multimesh = mm
	first.set_meta("krator_rows", rows)
	first.set_meta("krator_instances", total)
	var meta: Dictionary = first.get_meta("krator")
	meta["count"] = total
	meta["ids"] = rows.map(func(r): return r["id"])
	first.set_meta("krator", meta)
	if with_uids:
		first.set_meta("krator_records", uids)
		first.set_meta("krator_index", index)
	if with_labels:
		first.set_meta("krator_labels", {"names": names, "index": lab})
	for n in part.slice(1):
		n.get_parent().remove_child(n)
		n.free()
	return first


# the CPU twin of lib/lod.gdshaderinc's klod: from a camera at cam, how many of the node's rows are drawn (not collapsed),
# by record id ({id: rows}; a bucket counts 1 when drawn). A node without the uniforms draws every row
static func lod_shown(gi: GeometryInstance3D, cam: Vector3) -> Dictionary:
	var rows: Array = gi.get_meta("krator_rows", [])
	var out := {}
	var ly = gi.get_instance_shader_parameter("lod_y")
	var mode := 0.0 if ly == null else (ly as Vector4).w
	var bx: Vector4 = gi.get_instance_shader_parameter("lod_box") if mode > 0.5 else Vector4.ZERO
	var r: Vector4 = gi.get_instance_shader_parameter("lod_r") if mode > 0.5 else Vector4.ONE * 1e9
	var e: Vector4 = gi.get_instance_shader_parameter("lod_e") if mode > 0.5 else Vector4.ONE * 1e9
	var q := Vector3.ZERO
	if mode > 0.5:
		q = Vector3(max(max(bx.x - cam.x, 0.0), cam.x - bx.z), max(max((ly as Vector4).x - cam.y, 0.0), cam.y - (ly as Vector4).y), max(max(bx.y - cam.z, 0.0), cam.z - bx.w))
	var buf := PackedFloat32Array()
	var stride := 0
	var n := 1
	if gi is MultiMeshInstance3D:
		var mm: MultiMesh = (gi as MultiMeshInstance3D).multimesh
		buf = mm.buffer
		stride = 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
		n = mm.instance_count
	for row in rows:
		out[row["id"]] = 0
	for j in n:
		var k := 0
		while k + 1 < rows.size() and j >= int(rows[k + 1]["from"]):
			k += 1
		var shown := true
		if mode > 0.5:
			var f := float(j)
			var rr := r.x if f < e.x else (r.y if f < e.y else (r.z if f < e.z else r.w))
			var d := q.length()
			if mode > 1.5:
				d = (gi.position + Vector3(buf[j * stride + 3], buf[j * stride + 7], buf[j * stride + 11]) - cam).length()
			shown = d <= rr
		if shown:
			out[rows[k]["id"]] += 1
	return out


# the shader's instance uniforms for one chunk node (lib/lod.gdshaderinc); a stand-in (minRange > 0) keeps the node's own
# range alone, as before. Returns whether the node now culls by row
static func _lod_uniforms(gi: GeometryInstance3D, lod: Dictionary) -> bool:
	if float(lod["minRange"]) > 0.0:
		return false
	var C := _chunk_size(lod)
	var rows: Array = gi.get_meta("krator_rows")
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		gi.visibility_range_end = float(rows[0]["range"]) + C * 0.7071
		gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		return false
	var c: PackedStringArray = str(lod["chunk"]).split(",")
	var x0 := float(c[0]) * C
	var z0 := float(c[1]) * C
	var y0 := INF
	var y1 := -INF
	if gi is MultiMeshInstance3D:
		var mm: MultiMesh = (gi as MultiMeshInstance3D).multimesh
		var buf := mm.buffer
		var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
		for i in mm.instance_count:
			y0 = min(y0, buf[i * stride + 7])
			y1 = max(y1, buf[i * stride + 7])
	else:
		var bb := (gi as MeshInstance3D).mesh.get_aabb()
		y0 = bb.position.y
		y1 = bb.end.y
	y0 += gi.position.y
	y1 += gi.position.y
	var r := [1e9, 1e9, 1e9, 1e9]
	var e := [1e9, 1e9, 1e9, 1e9]
	for i in rows.size():
		r[i] = float(rows[i]["range"])
		if i + 1 < rows.size():
			e[i] = float(rows[i + 1]["from"])
	gi.set_instance_shader_parameter("lod_box", Vector4(x0, z0, x0 + C, z0 + C))
	gi.set_instance_shader_parameter("lod_y", Vector4(y0, y1, float(lod.get("fade", 0.0)), 2.0 if lod.get("loose", false) else 1.0))
	gi.set_instance_shader_parameter("lod_r", Vector4(r[0], r[1], r[2], r[3]))
	gi.set_instance_shader_parameter("lod_e", Vector4(e[0], e[1], e[2], e[3]))
	gi.visibility_range_end = r[0] + C * 0.7071
	gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	return true
