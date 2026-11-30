# Universal 3D Object, Tag, Ecological Cohort, Door & Material Status Inspector (`godot/krator/object_inspector.gd`).
# Works across all Godot 3D hosts (`biome_testbed`, `kits_inspector`, `walk`, `spike`, `catch_bowl`, `look_lab`, `character_lab`).
# Combines physics raycasting (interactive `KratorKitDoors`, building colliders, hazards, terrain) with fast analytic
# ray-vs-MultiMeshInstance3D and MeshInstance3D cylinder/AABB picking so every tree, understory plant, boulder, hoodoo,
# kit piece, door leaf, lamp fixture, swatch, or character figure under the cursor reports its exact Name, Tags, and Status.
class_name KratorObjectInspector
extends RefCounted


static func shader_label(mat: Material) -> String:
	if mat == null:
		return "default"
	if mat is ShaderMaterial:
		var sm := mat as ShaderMaterial
		if sm.shader != null and sm.shader.resource_path != "":
			return sm.shader.resource_path.get_file()
		return "ShaderMaterial"
	if mat is BaseMaterial3D:
		var bm := mat as BaseMaterial3D
		if bm.resource_name != "":
			return "StandardMaterial3D (%s)" % bm.resource_name
		if bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return "StandardMaterial3D (transparent glass/alpha)"
		return "StandardMaterial3D"
	return mat.get_class()


static func _find_tags_map(start_node: Node) -> Dictionary:
	var cur: Node = start_node
	while cur != null:
		if cur.has_meta("tags") and cur.get_meta("tags") is Dictionary:
			return cur.get_meta("tags") as Dictionary
		cur = cur.get_parent()
	return {}


static func _format_tag_dict(rec: Dictionary) -> String:
	if rec.is_empty():
		return "—"
	var parts := PackedStringArray()
	for k: String in ["class", "kind", "family", "culture", "lineage", "role", "guild", "stage", "biome", "wealth"]:
		if rec.has(k) and rec[k] != null and str(rec[k]) != "":
			parts.append("%s:%s" % [k, str(rec[k])])
	if rec.get("tags") is Dictionary:
		var sub := rec["tags"] as Dictionary
		for sk_v: Variant in sub.keys():
			var sk := str(sk_v)
			var sv: Variant = sub[sk_v]
			if sv is Array:
				var sa := PackedStringArray()
				for item_v: Variant in (sv as Array):
					sa.append(str(item_v))
				if not sa.is_empty():
					parts.append("%s:[%s]" % [sk, ",".join(sa)])
			elif sv != null and str(sv) != "":
				parts.append("%s:%s" % [sk, str(sv)])
	elif rec.get("tags") is Array:
		var ta := PackedStringArray()
		for tv: Variant in (rec["tags"] as Array):
			ta.append(str(tv))
		if not ta.is_empty():
			parts.append("tags:[%s]" % ",".join(ta))
	return " · ".join(parts) if not parts.is_empty() else "—"


static func _pretty_node_label(raw: String) -> String:
	var clean := raw.replace("_bark", "").replace("_leaf", "").replace("_", " ").strip_edges()
	var words := clean.split(" ", false)
	var out := PackedStringArray()
	for w: String in words:
		out.append(w.substr(0, 1).to_upper() + w.substr(1))
	return " ".join(out) if not out.is_empty() else raw


static func pick(viewport: Viewport, cam: Camera3D, screen_pos: Vector2, roots: Array, extra_ctx := {}) -> Dictionary:
	if viewport == null or cam == null or not cam.is_inside_tree():
		return {"hit": false}

	var ro := cam.project_ray_origin(screen_pos)
	var rd := cam.project_ray_normal(screen_pos)
	var max_ray := float(extra_ctx.get("max_dist", 3500.0))
	var exclude_rids: Array[RID] = []
	if extra_ctx.get("exclude_rids") is Array:
		for r_v: Variant in (extra_ctx["exclude_rids"] as Array):
			if r_v is RID:
				exclude_rids.append(r_v as RID)

	# 1. Physics Raycast (catches interactive doors, kit buildings, Buckets, hazards & terrain)
	var phys_hit: Dictionary = {}
	var phys_dist := max_ray
	var w3d := cam.get_world_3d()
	if w3d != null:
		var sp := w3d.direct_space_state
		var q := PhysicsRayQueryParameters3D.create(ro, ro + rd * max_ray)
		q.collide_with_areas = true
		q.collide_with_bodies = true
		if not exclude_rids.is_empty():
			q.exclude = exclude_rids
		phys_hit = sp.intersect_ray(q)
		if not phys_hit.is_empty():
			phys_dist = ro.distance_to(phys_hit["position"] as Vector3)

	# Immediate priority: interactive door collider hit directly!
	if not phys_hit.is_empty():
		var col_d: Object = phys_hit.get("collider", null)
		if col_d is Node and (col_d as Node).has_meta("krator_door_entry"):
			var dent: Dictionary = (col_d as Node).get_meta("krator_door_entry")
			return _build_door_result(dent, phys_hit["position"] as Vector3, phys_dist)

	# 2. Check nearby visible light fixtures (if `placed_lots` passed in `extra_ctx`)
	if extra_ctx.get("placed_lots") is Array:
		var best_fix: Dictionary = {}
		var best_fix_lot: Dictionary = {}
		var best_fd := 0.38
		var limit_f := minf(phys_dist + 0.35, 140.0)
		for lot_v: Variant in (extra_ctx["placed_lots"] as Array):
			var lr := lot_v as Dictionary
			var bset: Dictionary = lr.get("bset", {}) if lr.get("bset") is Dictionary else {}
			if bset.is_empty():
				continue
			for fx_v: Variant in (bset.get("fixtures", []) as Array):
				var fd := fx_v as Dictionary
				var wp: Vector3 = fd["world_pos"]
				var v := wp - ro
				var t := v.dot(rd)
				if t > 0.2 and t <= limit_f:
					var perp := (ro + rd * t).distance_to(wp)
					if perp < best_fd:
						best_fd = perp
						best_fix = fd
						best_fix_lot = lr
		if not best_fix.is_empty():
			return _build_fixture_result(best_fix, best_fix_lot, ro.distance_to(best_fix["world_pos"] as Vector3))

	# 3. Analytic MultiMeshInstance3D & uncollided MeshInstance3D scan across `roots`
	var best_mm: Dictionary = {}
	var best_t := minf(phys_dist + 0.65, max_ray)
	var stack: Array[Node] = []
	for rt_v: Variant in roots:
		if rt_v is Node and is_instance_valid(rt_v):
			stack.append(rt_v as Node)

	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Node3D and not (n as Node3D).visible:
			continue
		var n_name := String(n.name)
		if n_name in ["HostOverlays", "CursorPin", "PolyMeasure", "PolyOverlay", "Placards", "Weather"]:
			continue
		for ch: Node in n.get_children():
			stack.append(ch)

		if n is MultiMeshInstance3D:
			var mmi := n as MultiMeshInstance3D
			if mmi.multimesh == null or mmi.multimesh.mesh == null or mmi.multimesh.instance_count <= 0:
				continue
			if mmi.get_parent() != null and String(mmi.get_parent().name) == "GrassSward":
				continue # Don't let individual grass blades block picking trees/rocks/terrain
			var mm := mmi.multimesh
			var vis_n := mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
			vis_n = mini(vis_n, mm.instance_count)
			if vis_n <= 0:
				continue
			# Coarse distance check if visibility_range_end is set
			if mmi.visibility_range_end > 0.0 and ro.distance_to(mmi.global_position) > mmi.visibility_range_end + 900.0:
				continue
			var aabb := mm.mesh.get_aabb()
			if aabb.size.length_squared() < 1e-5:
				continue
			var buf := mm.buffer
			var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
			if buf.size() < vis_n * stride:
				continue
			var g_xf := mmi.global_transform
			var step_i := 1 if vis_n <= 6000 else maxi(1, int(vis_n / 6000))
			for i: int in range(0, vis_n, step_i):
				var o := i * stride
				var lx := buf[o + 3]
				var ly := buf[o + 7]
				var lz := buf[o + 11]
				var base_w := g_xf * Vector3(lx, ly, lz)
				var approx_t := (base_w - ro).dot(rd)
				if approx_t < -6.0 or approx_t > best_t + 28.0:
					continue
				var sx := sqrt(buf[o] * buf[o] + buf[o + 4] * buf[o + 4] + buf[o + 8] * buf[o + 8])
				var sy := sqrt(buf[o + 1] * buf[o + 1] + buf[o + 5] * buf[o + 5] + buf[o + 9] * buf[o + 9])
				var sz := sqrt(buf[o + 2] * buf[o + 2] + buf[o + 6] * buf[o + 6] + buf[o + 10] * buf[o + 10])
				var sc_xz := maxf(sx, sz)
				var c_w := base_w + Vector3(0.0, (aabb.position.y + aabb.size.y * 0.5) * sy, 0.0)
				var rad := clampf(maxf(aabb.size.x, aabb.size.z) * 0.44 * sc_xz, 0.28, 45.0)
				var half_h := clampf(aabb.size.y * 0.52 * sy, 0.28, 95.0)
				var to_c := c_w - ro
				var proj := to_c.dot(rd)
				if proj < 0.20 or proj > best_t + rad:
					continue
				var closest := ro + rd * proj
				var dxz := Vector2(closest.x - c_w.x, closest.z - c_w.z).length()
				var dy := absf(closest.y - c_w.y)
				if dxz <= rad and dy <= half_h:
					var hit_t := maxf(0.20, proj - rad * 0.35)
					if hit_t < best_t:
						best_t = hit_t
						best_mm = {
							"kind": "mmi",
							"mmi": mmi,
							"idx": i,
							"count": mm.instance_count,
							"pos": base_w,
							"hit_pos": closest,
							"dist": proj,
							"scale": Vector3(sx, sy, sz),
							"height": aabb.size.y * sy,
						}
		elif n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh == null:
				continue
			var mn := String(mi.name)
			if mn in ["Terrain", "FarTerrain", "PlazaGround", "Water"] or mn.begins_with("leaf_") or mn in ["glass", "hardware", "handle"]:
				continue
			if mi.get_parent() != null and (mi.get_parent().has_meta("krator_piece_record") or mi.get_parent().has_meta("krator_door_entry")):
				continue # Handled with exact triangle accuracy by physics raycast
			var maabb := mi.mesh.get_aabb()
			if maabb.size.length() > 350.0 or maabb.size.length() < 0.05:
				continue
			var inv_xf := mi.global_transform.affine_inverse()
			var l_ro := inv_xf * ro
			var l_rd := (inv_xf.basis * rd).normalized()
			var hit_box: Variant = maabb.intersects_ray(l_ro, l_rd)
			if hit_box is Vector3:
				var wp_m := mi.global_transform * (hit_box as Vector3)
				var dt_m := ro.distance_to(wp_m)
				if dt_m > 0.20 and dt_m < best_t:
					best_t = dt_m
					best_mm = {
						"kind": "mi",
						"mi": mi,
						"pos": wp_m,
						"dist": dt_m,
						"aabb": maabb,
					}

	if not best_mm.is_empty():
		if str(best_mm["kind"]) == "mmi":
			return _build_mmi_result(best_mm, extra_ctx)
		else:
			return _build_mi_result(best_mm, extra_ctx)

	# 4. Physics collider result (Kit building, Village building, Hazard, Bucket, or Ground/Water)
	if not phys_hit.is_empty():
		return _build_physics_result(phys_hit, phys_dist, extra_ctx)

	# 5. Fallback height_fn march if host supplied one (`sampler` or `height_fn`)
	if extra_ctx.get("height_fn") is Callable:
		var hfn := extra_ctx["height_fn"] as Callable
		var t_m := 2.0
		for _step: int in 96:
			var p_m := ro + rd * t_m
			var gh_v: Variant = hfn.call(p_m.x, p_m.z)
			var gh := float(gh_v) if (gh_v is float or gh_v is int) else NAN
			if is_finite(gh) and p_m.y <= gh:
				var hit_g := Vector3(p_m.x, gh, p_m.z)
				var dg := ro.distance_to(hit_g)
				var g_name := str(extra_ctx.get("ground_label", "Terrain Surface"))
				var g_tags := str(extra_ctx.get("ground_tags", "role:ground · terrain"))
				var g_status := "Active · %.1f m away · elev %.1f m" % [dg, gh]
				var g_body := "Name:      %s\nTags:      %s\nStatus:    %s\nCoords:    [%.1f, %.1f, %.1f]" % [
					g_name, g_tags, g_status, hit_g.x, hit_g.y, hit_g.z
				]
				return {
					"hit": true,
					"is_ground": true,
					"name": g_name,
					"tags": g_tags,
					"status": g_status,
					"tooltip": "%s\nTags: %s\n%s" % [g_name, g_tags, g_status],
					"title": "TERRAIN INSPECTOR — %s" % g_name.to_upper(),
					"body": g_body,
					"world_pos": hit_g,
					"distance": dg,
				}
			t_m += maxf(2.0, absf(p_m.y - (gh if is_finite(gh) else 0.0)) * 0.45)
			if t_m > max_ray:
				break

	return {
		"hit": false,
		"name": "Sky / Horizon",
		"tags": "atmosphere · sky",
		"status": "No 3D object under cursor",
		"tooltip": "",
		"title": "OBJECT INSPECTOR",
		"body": "Sky / Horizon — move cursor over any building, door, window, tree, plant, landform, or terrain surface.",
	}


static func _build_door_result(entry: Dictionary, hit_pos: Vector3, dist: float) -> Dictionary:
	var rec: Dictionary = entry.get("rec", {})
	var is_open := float(entry.get("target", entry.get("open", 0.0))) > 0.5
	var cur_pct := int(round(float(entry.get("open", 0.0)) * 100.0))
	var dkind := str(rec.get("kind", "swing"))
	var is_pair := bool(rec.get("pair", false))
	var bname := str(entry.get("building_name", entry.get("piece_key", "Building")))
	var kit_id := str(entry.get("kit_id", ""))
	var pkey := str(entry.get("piece_key", ""))
	var state_str := ("OPEN (%d%%)" % cur_pct) if is_open else ("SHUT (%d%%)" % cur_pct)
	var name_s := "%s — %s Door" % [bname, ("Double " if is_pair else "") + dkind.capitalize()]
	var tags_s := "class:fixture · kind:door · mode:%s%s%s%s" % [
		dkind,
		" · pair" if is_pair else " · single",
		(" · glazed" if bool(entry.get("glazed", false)) else ""),
		(" · kit:" + kit_id if kit_id != "" else ""),
	]
	var status_s := "%s · %.2f×%.2f m · %.1f m away · [Click or press E to %s]" % [
		state_str, float(rec.get("w", 1.1)), float(rec.get("h", 2.1)), dist, ("Shut" if is_open else "Open")
	]
	var body := "\n".join([
		"Name:      %s  (id: %s)" % [name_s, str(entry.get("id", "?"))],
		"Tags:      %s" % tags_s,
		"Status:    %s" % status_s,
		"Building:  %s (%s:%s)" % [bname, kit_id, pkey],
		"Coords:    [%.2f, %.2f, %.2f]" % [hit_pos.x, hit_pos.y, hit_pos.z],
	])
	return {
		"hit": true,
		"name": name_s,
		"tags": tags_s,
		"status": status_s,
		"tooltip": "%s\nTags: %s\nStatus: %s" % [name_s, tags_s, status_s],
		"title": "INTERACTIVE DOOR — %s" % state_str,
		"body": body,
		"world_pos": hit_pos,
		"distance": dist,
		"door_entry": entry,
		"json": {"type": "door", "id": entry.get("id", ""), "building": pkey, "kit": kit_id, "open": entry.get("open", 0.0), "kind": dkind, "pair": is_pair},
	}


static func _build_fixture_result(fd: Dictionary, lr: Dictionary, dist: float) -> Dictionary:
	var bset0: Dictionary = lr["bset"]
	var prof0: Dictionary = bset0["profile"]
	var act_m := str(bset0.get("active_mode", "auto"))
	var wp: Vector3 = fd["world_pos"]
	var name_s := "%s — %s Fixture" % [str(lr.get("name", "?")), str(fd.get("kind", "lamp")).capitalize()]
	var tags_s := "class:fixture · kind:%s · %s · kit:%s" % [
		str(fd.get("kind", "lamp")),
		"interior" if bool(fd.get("interior", true)) else "exterior/canopy",
		str(lr.get("kit_id", "")),
	]
	var status_s := "Mode: %s (%s) · range %.1f m · %.1f m away" % [act_m, str(prof0.get("style", "")), float(fd.get("range", 8.0)), dist]
	var body := "\n".join([
		"Name:      %s" % name_s,
		"Tags:      %s" % tags_s,
		"Status:    %s  (amp %.2f)" % [status_s, float(fd.get("amp", 1.0))],
		"Building:  %s (%s:%s)" % [str(lr.get("name", "")), str(lr.get("kit_id", "")), str(lr.get("key", ""))],
		"Coords:    [%.2f, %.2f, %.2f]" % [wp.x, wp.y, wp.z],
	])
	return {
		"hit": true,
		"name": name_s,
		"tags": tags_s,
		"status": status_s,
		"tooltip": "%s\nTags: %s\nStatus: %s" % [name_s, tags_s, status_s],
		"title": "LIGHT FIXTURE — %s:%s" % [str(lr.get("kit_id", "")), str(lr.get("key", ""))],
		"body": body,
		"world_pos": wp,
		"distance": dist,
	}


static func _build_mmi_result(hit_d: Dictionary, extra_ctx: Dictionary) -> Dictionary:
	var mmi: MultiMeshInstance3D = hit_d["mmi"]
	var idx := int(hit_d["idx"])
	var total_n := int(hit_d["count"])
	var pos: Vector3 = hit_d["pos"]
	var dist := float(hit_d["dist"])
	var h_m := float(hit_d["height"])
	var sc: Vector3 = hit_d["scale"]

	var mat: Material = mmi.material_override
	if mat == null and mmi.multimesh.mesh.get_surface_count() > 0:
		mat = mmi.multimesh.mesh.surface_get_material(0)
	var sh_lbl := shader_label(mat)

	# 1. Streamed village MultiMesh (`krator_village_records`)
	if mmi.has_meta("krator_village_records"):
		var vrecs: Array = mmi.get_meta("krator_village_records")
		if idx < vrecs.size() and vrecs[idx] is Dictionary:
			var vr := vrecs[idx] as Dictionary
			var v_name := "%s (%s)" % [str(vr.get("key", "?")), str(vr.get("village", "Village"))]
			var v_tags := "class:building · role:%s · culture:%s · village_kind:%s" % [
				str(vr.get("role", "house")), str(vr.get("culture", "xanadu")), str(vr.get("village_kind", "hamlet"))
			]
			var v_status := "Standing · #%d/%d · %.1f m away · pop %d · %s" % [idx + 1, total_n, dist, int(vr.get("pop", 0)), sh_lbl]
			var v_body := "\n".join([
				"Name:      %s  (id: %s)" % [v_name, str(vr.get("id", "?"))],
				"Tags:      %s" % v_tags,
				"Status:    %s" % v_status,
				"Coords:    [%.1f, %.1f, %.1f]" % [pos.x, pos.y, pos.z],
			])
			return {
				"hit": true, "name": v_name, "tags": v_tags, "status": v_status,
				"tooltip": "%s\nTags: %s\nStatus: %s" % [v_name, v_tags, v_status],
				"title": "VILLAGE BUILDING — %s" % str(vr.get("key", "?")).to_upper(),
				"body": v_body, "world_pos": pos, "distance": dist, "json": vr,
			}

	# 2. Biome Testbed procedural TreeCohorts / Understory / Landforms
	var par_name := String(mmi.get_parent().name) if mmi.get_parent() != null else ""
	if par_name in ["TreeCohorts", "Understory"] or String(mmi.get_parent().name) == "Landforms" or (mmi.get_parent() != null and mmi.get_parent().get_script() != null and str(mmi.get_parent().get_script().resource_path).ends_with("biome_testbed_landforms.gd")):
		var raw_nm := String(mmi.name)
		var cat := "Geological Landform"
		var tags_bt := "layer:landforms · shape:%s" % raw_nm
		if par_name == "TreeCohorts":
			cat = "5-Stage Ecological Tree Cohort"
			var clean_c := raw_nm.replace("_bark", "").replace("_leaf", "")
			tags_bt = "layer:cohorts · cohort:%s · biome:%s" % [clean_c, str(extra_ctx.get("biome_id", "?"))]
		elif par_name == "Understory":
			cat = "Biome Understory Flora"
			var clean_u := raw_nm.replace("_bark", "").replace("_leaf", "")
			tags_bt = "layer:understory · guild:%s · biome:%s" % [clean_u, str(extra_ctx.get("biome_id", "?"))]
		else:
			tags_bt = "layer:landforms · outcrop:%s · beveled_normals:on · biome:%s" % [raw_nm, str(extra_ctx.get("biome_id", "?"))]
		var disp_nm := "%s (%s)" % [_pretty_node_label(raw_nm), cat]
		var st_bt := "Active · #%d/%d · H %.1f m (scale %.2f) · %.1f m away · %s" % [idx + 1, total_n, h_m, sc.y, dist, sh_lbl]
		var body_bt := "\n".join([
			"Name:      %s" % disp_nm,
			"Tags:      %s" % tags_bt,
			"Status:    %s" % st_bt,
			"Coords:    [%.1f, %.1f, %.1f]" % [pos.x, pos.y, pos.z],
		])
		return {
			"hit": true, "name": disp_nm, "tags": tags_bt, "status": st_bt,
			"tooltip": "%s\nTags: %s\nStatus: %s" % [disp_nm, tags_bt, st_bt],
			"title": "BIOME OBJECT — %s" % _pretty_node_label(raw_nm).to_upper(),
			"body": body_bt, "world_pos": pos, "distance": dist,
		}

	# 3. MultikitCity instanced building (`krator_proto`)
	if mmi.has_meta("krator_proto"):
		var proto_id := str(mmi.get_meta("krator_proto"))
		var mc_tags := "class:building · proto:%s · multimesh" % proto_id
		var mc_status := "Active · instance #%d/%d · H %.1f m · %.1f m away · %s" % [idx + 1, total_n, h_m, dist, sh_lbl]
		var mc_body := "Name:      %s\nTags:      %s\nStatus:    %s\nCoords:    [%.1f, %.1f, %.1f]" % [proto_id, mc_tags, mc_status, pos.x, pos.y, pos.z]
		return {
			"hit": true, "name": proto_id, "tags": mc_tags, "status": mc_status,
			"tooltip": "%s\nTags: %s\nStatus: %s" % [proto_id, mc_tags, mc_status],
			"title": "KIT PROTOTYPE — %s" % proto_id,
			"body": mc_body, "world_pos": pos, "distance": dist,
		}

	# 4. Standard `krator-world` / `krator-biome` / `CatchBowl` MultiMesh (`Items`, `Flora`, `Rocks`, `Landforms`)
	var kmeta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") and mmi.get_meta("krator") is Dictionary else {}
	var inst_label := str(kmeta.get("label", kmeta.get("name", _pretty_node_label(String(mmi.name)))))
	if mmi.has_meta("krator_labels") and mmi.get_meta("krator_labels") is Dictionary:
		var ltab := mmi.get_meta("krator_labels") as Dictionary
		var lnames: PackedStringArray = ltab.get("names", PackedStringArray())
		var lidx: PackedInt32Array = ltab.get("index", PackedInt32Array())
		if idx < lidx.size() and lidx[idx] >= 0 and lidx[idx] < lnames.size():
			inst_label = lnames[lidx[idx]]

	var tags_map := _find_tags_map(mmi)
	var set_id := str(mmi.get_meta("krator_record", "")) if mmi.has_meta("krator_record") else ""
	var owners: Array = mmi.get_meta("krator_owners", []) if (mmi.has_meta("krator_owners") and mmi.get_meta("krator_owners") is Array) else []
	var own_id := str(owners[idx]) if idx < owners.size() and owners[idx] != null else ""
	var uids: PackedStringArray = mmi.get_meta("krator_records", PackedStringArray()) if mmi.has_meta("krator_records") else PackedStringArray()
	var uid := uids[idx] if idx < uids.size() else ""
	var rec: Dictionary = {}
	if own_id != "" and tags_map.has(own_id) and tags_map[own_id] is Dictionary:
		rec = tags_map[own_id] as Dictionary
	elif set_id != "" and tags_map.has(set_id) and tags_map[set_id] is Dictionary:
		rec = tags_map[set_id] as Dictionary
	elif mmi.has_meta("krator_set") and mmi.get_meta("krator_set") is Dictionary:
		rec = mmi.get_meta("krator_set") as Dictionary

	var tag_summary := _format_tag_dict(rec)
	if tag_summary == "—":
		var fallback_parts := PackedStringArray()
		if kmeta.has("kit") and str(kmeta["kit"]) != "":
			fallback_parts.append("kit:%s" % str(kmeta["kit"]))
		if kmeta.has("id") and str(kmeta["id"]) != "":
			fallback_parts.append("id:%s" % str(kmeta["id"]))
		if par_name != "":
			fallback_parts.append("group:%s" % par_name)
		tag_summary = " · ".join(fallback_parts) if not fallback_parts.is_empty() else "multimesh_instance"

	var dyn_str := "dynamic" if bool(kmeta.get("dynamic", false)) else "static"
	var lod_str := ("LOD %.0fm" % mmi.visibility_range_end) if mmi.visibility_range_end > 0.0 else "full-range"
	var status_i := "%s · #%d/%d · H %.1f m · %.1f m away · %s (%s)" % [dyn_str, idx + 1, total_n, h_m, dist, sh_lbl, lod_str]
	var lines := PackedStringArray()
	lines.append("Name:      %s%s" % [inst_label, ("  [uid: " + uid + "]" if uid != "" else "")])
	lines.append("Tags:      %s" % tag_summary)
	lines.append("Status:    %s" % status_i)
	if not rec.is_empty() and rec.has("name") and str(rec["name"]) != inst_label:
		lines.append("Record:    %s (id=%s)" % [str(rec["name"]), str(rec.get("id", set_id))])
	lines.append("Coords:    [%.1f, %.1f, %.1f]" % [pos.x, pos.y, pos.z])
	return {
		"hit": true,
		"name": inst_label,
		"tags": tag_summary,
		"status": status_i,
		"tooltip": "%s\nTags: %s\nStatus: %s" % [inst_label, tag_summary, status_i],
		"title": "OBJECT INSPECTOR — %s" % inst_label.to_upper(),
		"body": "\n".join(lines),
		"world_pos": pos,
		"distance": dist,
		"json": {"label": inst_label, "uid": uid, "record": rec, "meta": kmeta},
	}


static func _build_mi_result(hit_d: Dictionary, _extra_ctx: Dictionary) -> Dictionary:
	var mi: MeshInstance3D = hit_d["mi"]
	var pos: Vector3 = hit_d["pos"]
	var dist := float(hit_d["dist"])
	var mat: Material = mi.material_override
	if mat == null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
		mat = mi.mesh.surface_get_material(0)
	var sh_lbl := shader_label(mat)

	var kmeta: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") and mi.get_meta("krator") is Dictionary else {}
	var nm := str(kmeta.get("label", kmeta.get("name", _pretty_node_label(String(mi.name)))))
	var tags_map := _find_tags_map(mi)
	var rec_ids: PackedStringArray = mi.get_meta("krator_record_ids", PackedStringArray()) if mi.has_meta("krator_record_ids") else PackedStringArray()
	var rec: Dictionary = {}
	if not rec_ids.is_empty() and tags_map.has(rec_ids[0]) and tags_map[rec_ids[0]] is Dictionary:
		rec = tags_map[rec_ids[0]] as Dictionary
	var tags_s := _format_tag_dict(rec)
	if tags_s == "—":
		tags_s = "kit:%s · mesh:%s" % [str(kmeta.get("kit", "scene")), String(mi.name)]
	var tris := mi.mesh.get_faces().size() / 3 if mi.mesh != null else 0
	var status_s := "Visible · %d tris · %.1f m away · %s" % [tris, dist, sh_lbl]
	var body := "\n".join([
		"Name:      %s" % nm,
		"Tags:      %s" % tags_s,
		"Status:    %s" % status_s,
		"Coords:    [%.2f, %.2f, %.2f]" % [pos.x, pos.y, pos.z],
	])
	return {
		"hit": true,
		"name": nm,
		"tags": tags_s,
		"status": status_s,
		"tooltip": "%s\nTags: %s\nStatus: %s" % [nm, tags_s, status_s],
		"title": "MESH INSPECTOR — %s" % nm.to_upper(),
		"body": body,
		"world_pos": pos,
		"distance": dist,
	}


static func _build_physics_result(phys_hit: Dictionary, dist: float, extra_ctx: Dictionary) -> Dictionary:
	var hp: Vector3 = phys_hit["position"]
	var col_obj: Object = phys_hit.get("collider", null)
	var col_node := col_obj as Node if col_obj is Node else null

	# 1. Kits Inspector `krator_piece_record`
	if col_node != null and col_node.has_meta("krator_piece_record"):
		var rec: Dictionary = col_node.get_meta("krator_piece_record")
		var lm: Dictionary = rec.get("lighting", {}) if rec.get("lighting") is Dictionary else {}
		var bset2: Dictionary = rec.get("bset", {}) if rec.get("bset") is Dictionary else {}
		var act_mode := str(bset2.get("active_mode", "auto"))
		var enc_str := "enclosed" if bool(lm.get("enclosed", false)) else ("sheltered" if bool(lm.get("sheltered", false)) else "open")
		var name_p := "%s (%s:%s)" % [str(rec.get("name", "?")), str(rec.get("kit_id", "")), str(rec.get("key", ""))]
		var tags_p := "family:%s · culture:%s · lineage:%s · wealth:%s · trades:%s" % [
			str(rec.get("family", "misc")), str(rec.get("culture", "")), str(rec.get("lineage", "")),
			str(rec.get("wealth", 0.5)), str(rec.get("trades", "—")),
		]
		var n_doors := int(rec.get("door_count", (lm.get("portals", []) as Array).size()))
		var status_p := "%s · lighting:%s · %d tris · %d doors · %.1f m away" % [
			enc_str, act_mode, int(rec.get("tris", 0)), n_doors, dist
		]
		var surf_names := PackedStringArray()
		for s_v: Variant in (rec.get("surfaces", []) as Array):
			var sd := s_v as Dictionary
			var tag_s := str(sd.get("lib", "")) if str(sd.get("lib", "")) != "" else str(sd.get("fam", "mat"))
			if surf_names.size() < 6 and not surf_names.has(tag_s):
				surf_names.append(tag_s)
		var body_p := "\n".join([
			"Name:      %s  (variant v%d)" % [name_p, int(rec.get("variant", 0))],
			"Tags:      %s" % tags_p,
			"Status:    %s" % status_p,
			"Footprint: %.1f × %.1f × %.1f m   |   Surfaces: %s" % [
				float(rec.get("w", 0.0)), float(rec.get("d", 0.0)), float(rec.get("h", 0.0)), ", ".join(surf_names)
			],
			"Coords:    [%.2f, %.2f, %.2f]" % [hp.x, hp.y, hp.z],
		])
		return {
			"hit": true, "name": name_p, "tags": tags_p, "status": status_p,
			"tooltip": "%s\nTags: %s\nStatus: %s" % [name_p, tags_p, status_p],
			"title": "KIT PIECE — %s:%s" % [str(rec.get("kit_id", "")), str(rec.get("key", ""))],
			"body": body_p, "world_pos": hp, "distance": dist, "json": rec,
		}

	# 2. Hazard Area3D (`krator_hazard`)
	if col_node != null and col_node.has_meta("krator_hazard"):
		var hz: Dictionary = col_node.get_meta("krator_hazard")
		var h_name := "Hazard Zone — %s" % str(hz.get("id", "?"))
		var h_tags := "class:hazard · kind:%s" % str(hz.get("kind", hz.get("hazard", "?")))
		var h_status := "Active Area3D · %.1f m away" % dist
		var h_body := "Name:      %s\nTags:      %s\nStatus:    %s\nCoords:    [%.1f, %.1f, %.1f]" % [h_name, h_tags, h_status, hp.x, hp.y, hp.z]
		return {
			"hit": true, "name": h_name, "tags": h_tags, "status": h_status,
			"tooltip": "%s\nTags: %s\nStatus: %s" % [h_name, h_tags, h_status],
			"title": "HAZARD INSPECTOR", "body": h_body, "world_pos": hp, "distance": dist, "json": hz,
		}

	# 3. Bucket MeshInstance3D parent of StaticBody3D
	if col_node != null and col_node.get_parent() is MeshInstance3D:
		var p_mi := col_node.get_parent() as MeshInstance3D
		if String(p_mi.name) not in ["Terrain", "FarTerrain", "PlazaGround"]:
			return _build_mi_result({"mi": p_mi, "pos": hp, "dist": dist}, extra_ctx)

	# 4. Ground / Terrain collider
	var g_lbl := str(extra_ctx.get("ground_label", String(col_node.name) if col_node != null else "Terrain"))
	var g_tgs := str(extra_ctx.get("ground_tags", "role:ground · collider"))
	var g_sts := "Solid ground · %.1f m away · elev %.1f m" % [dist, hp.y]
	var g_bdy := "Name:      %s\nTags:      %s\nStatus:    %s\nCoords:    [%.2f, %.2f, %.2f]" % [g_lbl, g_tgs, g_sts, hp.x, hp.y, hp.z]
	return {
		"hit": true,
		"is_ground": true,
		"name": g_lbl,
		"tags": g_tgs,
		"status": g_sts,
		"tooltip": "%s\nTags: %s\nStatus: %s" % [g_lbl, g_tgs, g_sts],
		"title": "SURFACE INSPECTOR — %s" % g_lbl.to_upper(),
		"body": g_bdy,
		"world_pos": hp,
		"distance": dist,
	}
