extends RefCounted
## Gap-Free World-PBR Architectural Interior Pavilion & Hall Builder (`godot/xanadu/xa_interior_builder.gd`).
## Builds solid, deeply grounded halls with zero untextured surfaces, zero pillar-to-roof gaps,
## continuous architraves, coffered ceilings, framed mural back walls, side wainscot walls,
## carved approach steps, and volumetric BoxShape3D colliders (0 trimesh, 0 Label3D).


static func sanitize_runtime_gltf(node: Node) -> void:
	if node == null:
		return
	var drop_nodes: Array = []
	for ch in node.find_children("*", "", true, false):
		var nm: String = ch.name
		if nm.ends_with("-convcolonly") or nm.ends_with("-colonly") or nm.ends_with("-col") or nm.contains("Collider"):
			drop_nodes.append(ch)
		elif ch is CollisionShape3D and (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			drop_nodes.append(ch)
	for dn_v: Variant in drop_nodes:
		var dn := dn_v as Node
		if is_instance_valid(dn) and dn.get_parent() != null:
			dn.get_parent().remove_child(dn)
			dn.free()


static func _mat(mats: Dictionary, key: String, fallback: String = "marble_wall") -> Material:
	if mats.has(key) and mats[key] != null:
		return mats[key] as Material
	if mats.has(fallback) and mats[fallback] != null:
		return mats[fallback] as Material
	return null


const XaPbr := preload("res://xanadu/xa_pbr_materials.gd")
static var _uv_mats := {}


## KRATOR_TEXWIRE=0: the halls as they were before the temple sets (the "before" picture)
static func _wired() -> bool:
	return OS.get_environment("KRATOR_TEXWIRE") != "0"


static func _uv_mat(fam: String, uv: Vector2, tint := Color.WHITE) -> Material:
	var k := "%s|%.2f|%.2f|%s" % [fam, uv.x, uv.y, tint.to_html()]
	if not _uv_mats.has(k):
		_uv_mats[k] = XaPbr.get_helper().call("make_uv_material", fam, uv, tint)
	return _uv_mats[k] as Material


## one whole painted panel (a sheet that does not repeat) on a quad, its gilt frame behind it. face: where it looks
static func _add_painting(parent: Node3D, nm: String, pos: Vector3, face: Vector3, h: float, aspect: float, fam: String, m_trim: Material) -> void:
	var w := h * aspect
	var ry := atan2(face.x, face.z)
	var fr := _add_box_mesh(parent, nm + "_PaintingFrame", pos, Vector3(w + 0.24, h + 0.24, 0.06), m_trim)
	fr.rotation.y = ry
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	var mi := MeshInstance3D.new()
	mi.name = nm + "_Painting"
	mi.mesh = qm
	mi.material_override = _uv_mat(fam, Vector2.ONE)
	mi.position = pos + face * 0.036
	mi.rotation.y = ry
	parent.add_child(mi)


static func _add_box_mesh(parent: Node3D, nm: String, pos: Vector3, sz: Vector3, mat: Material, cast := GeometryInstance3D.SHADOW_CASTING_SETTING_ON) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = cast
	parent.add_child(mi)
	return mi


static func _add_box_collider(body: StaticBody3D, pos: Vector3, sz: Vector3) -> void:
	if body == null:
		return
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	body.add_child(cs)


static func build_hall(parent: Node3D, body: StaticBody3D, cfg: Dictionary, mats: Dictionary) -> Dictionary:
	var stats := {"meshes": 0, "box_colliders": 0}
	var nm := str(cfg.get("name", "Hall"))
	var origin: Vector3 = cfg.get("origin", Vector3.ZERO)
	var w := maxf(6.0, float(cfg.get("w", 16.0)))
	var d := maxf(6.0, float(cfg.get("d", 14.0)))
	var h := maxf(3.8, float(cfg.get("h", 6.0)))
	var plinth_depth := maxf(3.0, float(cfg.get("plinth_depth", 5.0)))
	var cols_x := maxi(3, int(cfg.get("cols_x", 4)))
	var cols_z := maxi(3, int(cfg.get("cols_z", 4)))
	var back_wall := str(cfg.get("back_wall", "north"))
	var side_wainscot := bool(cfg.get("side_wainscot", true))
	var step_sides: Array = cfg.get("step_sides", ["south"]) as Array
	var roof_tiers := clampi(int(cfg.get("roof_tiers", 2)), 1, 2)
	var light_energy := float(cfg.get("light_energy", 1.85))
	var pillar_mats: Array = cfg.get("pillar_mats", []) as Array

	var m_floor := _mat(mats, str(cfg.get("floor_mat", "marble_floor")))
	var m_plinth := _mat(mats, str(cfg.get("plinth_mat", "ashlar_plinth")))
	var m_pillar := _mat(mats, str(cfg.get("pillar_mat", "marble_wall")))
	var m_wall := _mat(mats, str(cfg.get("wall_mat", "ganch_plaster")))
	var m_mural := _mat(mats, str(cfg.get("mural_mat", "temple_mural")), "ganch_plaster")
	var m_beam := _mat(mats, str(cfg.get("beam_mat", "timber_beam")))
	var m_soffit := _mat(mats, str(cfg.get("soffit_mat", "ganch_plaster")))
	var m_roof := _mat(mats, str(cfg.get("roof_mat", "azure_roof")))
	var m_trim := _mat(mats, str(cfg.get("trim_mat", "gold_trim")))
	var m_dado := _mat(mats, str(cfg.get("dado_mat", "yeseria_trim")))

	# 1. Deep terrain-embedded plinth (top at origin.y - 0.03) + flush interior mosaic/wood floor (top at origin.y + 0.03)
	var plinth_center := origin + Vector3(0.0, -plinth_depth * 0.5 - 0.03, 0.0)
	_add_box_mesh(parent, nm + "_Plinth", plinth_center, Vector3(w + 0.72, plinth_depth, d + 0.72), m_plinth)
	_add_box_collider(body, origin + Vector3(0.0, -plinth_depth * 0.5, 0.0), Vector3(w + 0.72, plinth_depth + 0.06, d + 0.72))
	stats["meshes"] += 1
	stats["box_colliders"] += 1

	_add_box_mesh(parent, nm + "_Floor", origin + Vector3(0.0, 0.0, 0.0), Vector3(w - 0.04, 0.06, d - 0.04), m_floor)
	stats["meshes"] += 1

	# Optional central ceremonial runner carpet (inset cleanly 3 cm above floor)
	var carpet_k := str(cfg.get("carpet_mat", ""))
	if carpet_k != "":
		var m_rug := _mat(mats, carpet_k, "crimson_carpet")
		_add_box_mesh(parent, nm + "_Carpet", origin + Vector3(0.0, 0.045, 0.0), Vector3(minf(3.6, w * 0.28), 0.03, d - 2.2), m_rug)
		stats["meshes"] += 1

	# Rows of niche rugs either side of the runner (cfg "saf_tint"): one niche a seat, facing the back wall
	if cfg.has("saf_tint") and _wired():
		var rug_w := 1.4
		var rug_x := minf(3.6, w * 0.28) * 0.5 + 0.35 + rug_w
		for sx2: float in [-1.0, 1.0]:
			var pm := PlaneMesh.new()
			var rows := maxi(1, int((d - 6.0) / 1.5))
			pm.size = Vector2(rug_w * 2.0, float(rows) * 1.4)
			var rug := MeshInstance3D.new()
			rug.name = "%s_Saf_%s" % [nm, "W" if sx2 < 0.0 else "E"]
			rug.mesh = pm
			rug.material_override = _uv_mat("cloth.rug.saf", Vector2(2.0, float(rows)), cfg["saf_tint"] as Color)
			rug.position = origin + Vector3(sx2 * rug_x, 0.036, 1.0)
			rug.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if back_wall == "south":
				rug.rotation.y = PI
			parent.add_child(rug)
			stats["meshes"] += 1

	# 2. Carved stone approach steps descending deep into terrain with solid cheek walls (zero gap)
	for side_v: Variant in step_sides:
		var side := str(side_v)
		var dir_v := Vector3.ZERO
		var span := 5.6
		var edge_dist := 0.0
		var along_x := false
		if side == "south":
			dir_v = Vector3(0.0, 0.0, 1.0)
			edge_dist = d * 0.5 + 0.36
			span = minf(6.0, w * 0.42)
			along_x = false
		elif side == "north":
			dir_v = Vector3(0.0, 0.0, -1.0)
			edge_dist = d * 0.5 + 0.36
			span = minf(6.0, w * 0.42)
			along_x = false
		elif side == "east":
			dir_v = Vector3(1.0, 0.0, 0.0)
			edge_dist = w * 0.5 + 0.36
			span = minf(5.6, d * 0.44)
			along_x = true
		else:
			dir_v = Vector3(-1.0, 0.0, 0.0)
			edge_dist = w * 0.5 + 0.36
			span = minf(5.6, d * 0.44)
			along_x = true
		var tan_v := Vector3(-dir_v.z, 0.0, dir_v.x)
		for si in range(4):
			var tread_h := 2.8 + float(3 - si) * 0.22
			var top_y := origin.y - 0.14 - float(si) * 0.22
			var out_d := edge_dist + (float(si) + 0.5) * 0.62
			var cpos := origin + dir_v * out_d + Vector3(0.0, top_y - origin.y - tread_h * 0.5, 0.0)
			var bsz := Vector3(0.68, tread_h, span) if along_x else Vector3(span, tread_h, 0.68)
			_add_box_mesh(parent, "%s_Step_%s_%d" % [nm, side, si], cpos, bsz, m_plinth)
			_add_box_collider(body, cpos, bsz)
			stats["meshes"] += 1
			stats["box_colliders"] += 1
		# Flanking cheek blocks along step run
		for csgn: float in [-1.0, 1.0]:
			var cheek_pos := origin + dir_v * (edge_dist + 1.32) + tan_v * (csgn * (span * 0.5 + 0.26)) + Vector3(0.0, -1.45, 0.0)
			var csz := Vector3(2.84, 3.10, 0.48) if along_x else Vector3(0.48, 3.10, 2.84)
			_add_box_mesh(parent, "%s_StepCheek_%s_%d" % [nm, side, int(csgn > 0.0)], cheek_pos, csz, m_dado)
			_add_box_collider(body, cheek_pos, csz)
			stats["meshes"] += 1
			stats["box_colliders"] += 1

	# 3. Perimeter Colonade with Molded Pedestal Bases, Tapered Shafts & Molded Capitals
	# Columns sit cleanly inside outer roof & overlap architrave beam above so zero seam gaps ever appear!
	var hx := w * 0.5 - 0.72
	var hz := d * 0.5 - 0.72
	var shaft_bot := origin.y + 0.28
	var shaft_top := origin.y + h - 0.48
	var shaft_h := maxf(2.0, shaft_top - shaft_bot)
	var pil := {"n": 0}          # (a Dictionary: the lambda has its own copy of a local int, and a count kept in one stayed at 0)
	var wrap_fam := str(cfg.get("pillar_wrap", "")) if _wired() else ""

	var place_pillar := func(sx: float, sz: float) -> void:
		var pil_idx: int = pil["n"]
		var mat_this: Material = m_pillar
		if not pillar_mats.is_empty():
			mat_this = pillar_mats[pil_idx % pillar_mats.size()] as Material
		var base_pos := origin + Vector3(sx, 0.17, sz)
		_add_box_mesh(parent, "%s_Base_%d" % [nm, pil_idx], base_pos, Vector3(0.80, 0.34, 0.80), m_plinth)
		var cyl := CylinderMesh.new()
		cyl.bottom_radius = 0.30
		cyl.top_radius = 0.25
		cyl.height = shaft_h + 0.12   # 6 cm socketed overlap into base & capital
		cyl.radial_segments = 12
		var pmi := MeshInstance3D.new()
		pmi.name = "%s_Shaft_%d" % [nm, pil_idx]
		pmi.mesh = cyl
		if wrap_fam != "":
			# the painted diaper goes round the shaft three times (0.58 m a tile); a cylinder's side is the top half of its UVs
			pmi.material_override = _uv_mat(wrap_fam, Vector2(3.0, 2.0 * cyl.height / 0.58))
		else:
			pmi.material_override = mat_this
		pmi.position = origin + Vector3(sx, 0.28 + shaft_h * 0.5, sz)
		parent.add_child(pmi)
		var cap_pos := origin + Vector3(sx, h - 0.36, sz)
		_add_box_mesh(parent, "%s_Cap_%d" % [nm, pil_idx], cap_pos, Vector3(0.86, 0.34, 0.86), m_trim)
		_add_box_collider(body, origin + Vector3(sx, h * 0.48, sz), Vector3(0.74, h * 0.96, 0.74))
		pil["n"] = pil_idx + 1
		stats["meshes"] += 3
		stats["box_colliders"] += 1

	for ix in range(cols_x):
		var tx := -1.0 + 2.0 * float(ix) / float(cols_x - 1)
		var px := tx * hx
		for iz in range(cols_z):
			var tz := -1.0 + 2.0 * float(iz) / float(cols_z - 1)
			var is_edge := (ix == 0 or ix == cols_x - 1 or iz == 0 or iz == cols_z - 1)
			if not is_edge:
				continue
			# Leave wide central doorway clear on every step_side
			if iz == cols_z - 1 and step_sides.has("south") and absf(px) < 2.8:
				continue
			if iz == 0 and step_sides.has("north") and absf(px) < 2.8:
				continue
			if ix == cols_x - 1 and step_sides.has("east") and absf(tz * hz) < 2.5:
				continue
			if ix == 0 and step_sides.has("west") and absf(tz * hz) < 2.5:
				continue
			place_pillar.call(px, tz * hz)

	# 4. Continuous Perimeter Architrave Beams + Transverse Tie Beams + Coffered Ceiling Soffit (0 air gap!)
	var beam_y := origin.y + h - 0.14
	var bw := 0.68
	var bh := 0.54
	_add_box_mesh(parent, nm + "_Arch_N", Vector3(origin.x, beam_y, origin.z - hz), Vector3(w - 0.60, bh, bw), m_beam)
	_add_box_mesh(parent, nm + "_Arch_S", Vector3(origin.x, beam_y, origin.z + hz), Vector3(w - 0.60, bh, bw), m_beam)
	_add_box_mesh(parent, nm + "_Arch_W", Vector3(origin.x - hx, beam_y, origin.z), Vector3(bw, bh, d - 1.32), m_beam)
	_add_box_mesh(parent, nm + "_Arch_E", Vector3(origin.x + hx, beam_y, origin.z), Vector3(bw, bh, d - 1.32), m_beam)
	stats["meshes"] += 4

	for ix in range(1, cols_x - 1):
		var tx := -1.0 + 2.0 * float(ix) / float(cols_x - 1)
		_add_box_mesh(parent, "%s_Tie_%d" % [nm, ix], Vector3(origin.x + tx * hx, beam_y + 0.04, origin.z), Vector3(0.34, 0.42, d - 1.30), m_beam)
		stats["meshes"] += 1

	var soffit_y := origin.y + h + 0.18
	_add_box_mesh(parent, nm + "_CeilingSoffit", Vector3(origin.x, soffit_y, origin.z), Vector3(w + 0.36, 0.34, d + 0.36), m_soffit)
	_add_box_collider(body, Vector3(origin.x, soffit_y + 0.25, origin.z), Vector3(w + 1.4, 0.75, d + 1.4))
	stats["meshes"] += 1
	stats["box_colliders"] += 1

	# 5. Overhanging Main Eaves Cornice + Roof Tier(s) (tight overlap with ceiling soffit)
	_add_box_mesh(parent, nm + "_EavesTrim", Vector3(origin.x, origin.y + h + 0.34, origin.z), Vector3(w + 1.15, 0.24, d + 1.15), m_trim)
	_add_box_mesh(parent, nm + "_RoofMain", Vector3(origin.x, origin.y + h + 0.56, origin.z), Vector3(w + 1.85, 0.46, d + 1.85), m_roof)
	stats["meshes"] += 2
	if roof_tiers >= 2:
		_add_box_mesh(parent, nm + "_RoofDrum", Vector3(origin.x, origin.y + h + 1.05, origin.z), Vector3(w * 0.62, 0.72, d * 0.62), m_dado)
		_add_box_mesh(parent, nm + "_RoofCrown", Vector3(origin.x, origin.y + h + 1.48, origin.z), Vector3(w * 0.68, 0.36, d * 0.68), m_roof)
		_add_box_mesh(parent, nm + "_RoofFinial", Vector3(origin.x, origin.y + h + 1.76, origin.z), Vector3(w * 0.16, 0.34, d * 0.16), m_trim)
		stats["meshes"] += 3

	# 6. Full-Height Enclosed Sanctuary Back Wall + Framed Interior Mural (flush top & bottom!)
	if back_wall != "none":
		var wall_h := h - 0.10
		var wall_y := origin.y + wall_h * 0.5 - 0.04
		var wall_t := 0.42
		if back_wall == "north" or back_wall == "south":
			var sgn := -1.0 if back_wall == "north" else 1.0
			var wz := origin.z + sgn * hz
			var span_w := w - 1.88
			_add_box_mesh(parent, nm + "_BackWall", Vector3(origin.x, wall_y, wz), Vector3(span_w, wall_h, wall_t), m_wall)
			_add_box_mesh(parent, nm + "_MuralFrame", Vector3(origin.x, origin.y + wall_h * 0.55, wz - sgn * 0.22), Vector3(span_w - 1.4, wall_h * 0.68, 0.10), m_trim)
			_add_box_mesh(parent, nm + "_MuralPanel", Vector3(origin.x, origin.y + wall_h * 0.55, wz - sgn * 0.26), Vector3(span_w - 1.8, wall_h * 0.60, 0.08), m_mural)
			_add_box_collider(body, Vector3(origin.x, wall_y, wz), Vector3(span_w, wall_h, wall_t))
		else:
			var sgn2 := 1.0 if back_wall == "east" else -1.0
			var wx := origin.x + sgn2 * hx
			var span_d := d - 1.88
			_add_box_mesh(parent, nm + "_BackWall", Vector3(wx, wall_y, origin.z), Vector3(wall_t, wall_h, span_d), m_wall)
			_add_box_mesh(parent, nm + "_MuralFrame", Vector3(wx - sgn2 * 0.22, origin.y + wall_h * 0.55, origin.z), Vector3(0.10, wall_h * 0.68, span_d - 1.4), m_trim)
			_add_box_mesh(parent, nm + "_MuralPanel", Vector3(wx - sgn2 * 0.26, origin.y + wall_h * 0.55, origin.z), Vector3(0.08, wall_h * 0.60, span_d - 1.8), m_mural)
			_add_box_collider(body, Vector3(wx, wall_y, origin.z), Vector3(wall_t, wall_h, span_d))
		stats["meshes"] += 3
		stats["box_colliders"] += 1
		if cfg.has("painting") and _wired():
			var face := {"north": Vector3(0, 0, 1), "south": Vector3(0, 0, -1), "east": Vector3(-1, 0, 0), "west": Vector3(1, 0, 0)}[back_wall] as Vector3
			var on_wall := Vector3(origin.x - face.x * (hx - 0.33), origin.y + wall_h * 0.55, origin.z - face.z * (hz - 0.33))
			_add_painting(parent, nm, on_wall, face, wall_h * 0.60, 0.75, str(cfg["painting"]), m_trim)
			stats["meshes"] += 2

	# 7. Side Wainscot Dado Walls & Entrance Corner Returns (ground architectural bays into plinth & ceiling)
	if side_wainscot:
		var dado_h := 1.15
		var dado_y := origin.y + dado_h * 0.5 - 0.02
		var cope_y := origin.y + dado_h + 0.06
		for side_x: float in [-hx, hx]:
			var sname := "W" if side_x < 0.0 else "E"
			if (sname == "W" and back_wall == "west") or (sname == "E" and back_wall == "east"):
				continue
			if (sname == "W" and step_sides.has("west")) or (sname == "E" and step_sides.has("east")):
				continue
			var d_span := d - 1.88
			_add_box_mesh(parent, "%s_Dado_%s" % [nm, sname], Vector3(origin.x + side_x, dado_y, origin.z), Vector3(0.36, dado_h, d_span), m_dado)
			_add_box_mesh(parent, "%s_Cope_%s" % [nm, sname], Vector3(origin.x + side_x, cope_y, origin.z), Vector3(0.46, 0.14, d_span), m_trim)
			_add_box_collider(body, Vector3(origin.x + side_x, dado_y, origin.z), Vector3(0.42, dado_h + 0.12, d_span))
			stats["meshes"] += 2
			stats["box_colliders"] += 1
		# Entrance wing returns beside front/entry sides
		for eside_v: Variant in step_sides:
			var eside := str(eside_v)
			if eside == "south" or eside == "north":
				var ez := origin.z + (hz if eside == "south" else -hz)
				var wing_w := maxf(1.2, (w - 1.88 - 5.4) * 0.5)
				for sgn_w: float in [-1.0, 1.0]:
					var wx := origin.x + sgn_w * (hx - 0.52 - wing_w * 0.5)
					_add_box_mesh(parent, "%s_Wing_%s_%d" % [nm, eside, int(sgn_w > 0.0)], Vector3(wx, dado_y, ez), Vector3(wing_w, dado_h, 0.36), m_dado)
					_add_box_mesh(parent, "%s_WingCope_%s_%d" % [nm, eside, int(sgn_w > 0.0)], Vector3(wx, cope_y, ez), Vector3(wing_w, 0.14, 0.46), m_trim)
					_add_box_collider(body, Vector3(wx, dado_y, ez), Vector3(wing_w, dado_h + 0.12, 0.42))
					stats["meshes"] += 2
					stats["box_colliders"] += 1

	# 8. Warm interior lantern lights suspended under ceiling soffit (no sharp shadow cost)
	for li: int in [-1, 1]:
		var lt := OmniLight3D.new()
		lt.name = "%s_Light_%d" % [nm, (li + 1) / 2]
		lt.light_color = Color(1.0, 0.80, 0.48)
		lt.light_energy = light_energy
		lt.omni_range = maxf(w, d) * 1.15
		lt.shadow_enabled = false
		lt.position = origin + Vector3(0.0, h - 1.05, float(li) * (d * 0.22))
		parent.add_child(lt)

	return stats
