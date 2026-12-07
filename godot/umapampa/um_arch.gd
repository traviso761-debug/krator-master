extends RefCounted
## Umapampa Stage U2 architecture & landmark builders (settlements/umapampa/PLAN.md §3 & §5):
## - Routes Guari kinds (`cancha`, `hall`, `qollqa`, `shrine`, `basin`, `canal`, `springhouse`, `terraces`, ...)
##   directly to `GuArch.draw_into` and `"megalith"` to `KMegalith.draw_into`.
## - Builds highland-adapted Jimjamite fusion structures (`Umapampa-Pēṭṭai`), Lunar Sanctuary landmarks, Foreign
##   Factor Row, Maidan fair piers, and the North Pasture Warden Gate natively via `KBuild` (100% volumetric
##   collision, zero trimesh, zero English Label3D, clockwise winding verified).

const KBuild := preload("res://krator/kbuild.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const KMegalith := preload("res://krator/kmegalith.gd")
const Plaques := preload("res://krator/kscript_plaques.gd")
const UmMaterials := preload("res://umapampa/um_materials.gd")


static func draw_into(kind: String, rec: Dictionary, mats: Dictionary, chunk: Node3D, ground: Callable, B: KBuild, origin := Vector3.ZERO) -> void:
	match kind:
		"megalith":
			KMegalith.draw_into(rec, mats, chunk, ground, B, origin)
		"jj_puna_house":
			jj_puna_house(rec, mats, chunk, ground, B, origin)
		"jj_dharmashala":
			jj_dharmashala(rec, mats, chunk, ground, B, origin)
		"jj_press_hall":
			jj_press_hall(rec, mats, chunk, ground, B, origin)
		"jj_hearth_tea":
			jj_hearth_tea(rec, mats, chunk, ground, B, origin)
		"jj_vigil_hall":
			jj_vigil_hall(rec, mats, chunk, ground, B, origin)
		"jj_observatory":
			jj_observatory(rec, mats, chunk, ground, B, origin)
		"jj_historians_cell":
			jj_historians_cell(rec, mats, chunk, ground, B, origin)
		"horizon_pylon":
			horizon_pylon(rec, mats, chunk, ground, B, origin)
		"jj_mirror_basin":
			jj_mirror_basin(rec, mats, chunk, ground, B, origin)
		"jj_factor_house":
			jj_factor_house(rec, mats, chunk, ground, B, origin)
		"jj_maidan_pier":
			jj_maidan_pier(rec, mats, chunk, ground, B, origin)
		"gu_warden_gate":
			gu_warden_gate(rec, mats, chunk, ground, B, origin)
		"puna_tent":
			puna_tent(rec, mats, chunk, ground, B, origin)
		"puna_cairn":
			puna_cairn(rec, mats, chunk, ground, B, origin)
		_:
			GuArch.draw_into(kind, rec, mats, chunk, ground, B, origin)


static func _begin(into: KBuild, rec: Dictionary, y: float, origin: Vector3) -> KBuild:
	if into == null:
		return KBuild.new()
	into.push(Transform3D(Basis(Vector3.UP, float(rec.get("yaw", 0.0))), Vector3(float(rec.get("x", 0.0)), y, float(rec.get("z", 0.0))) - origin))
	return into


static func _end(into: KBuild, parent: Node3D, rec: Dictionary, y: float, origin: Vector3, panels: Array) -> void:
	var yaw := float(rec.get("yaw", 0.0))
	var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(float(rec.get("x", 0.0)), y, float(rec.get("z", 0.0))) - origin)
	var rid := str(rec.get("id", "panel")).replace(".", "_")
	for P: Array in panels:
		if P[0] != null:
			_panel(parent, P[0] as StandardMaterial3D, xf * (P[1] as Vector3), float(P[2]), yaw + float(P[3]), rid)
	if into != null:
		into.pop()


static func _panel(parent: Node3D, mat: StandardMaterial3D, pos: Vector3, w: float, yaw: float, tag := "") -> void:
	if mat == null or mat.albedo_texture == null:
		return
	var tex: Texture2D = mat.albedo_texture
	var h := w * float(tex.get_height()) / maxf(1.0, float(tex.get_width()))
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	var mi := MeshInstance3D.new()
	mi.name = "Plaque_" + tag if tag != "" else "Plaque"
	mi.mesh = qm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi, true)


## Alternating horizontal terracotta & sulfur-yellow limewash courses separated by crisp gypsum string courses
static func _banded_walls(B: KBuild, w: float, d: float, h: float, door_cx: float, door_w := 1.4, door_h := 2.2, windows := true, wall_t := 0.50) -> void:
	var n_bands := 3 if h < 3.4 else 5
	var band_h := h / float(n_bands)
	for bi in range(n_bands):
		var y0 := float(bi) * band_h
		var y1 := float(bi + 1) * band_h
		var mat_k := "jj_lime_terracotta" if bi % 2 == 0 else "jj_lime_sulfur"
		var f_ops: Array = []
		if y0 < door_h and y1 > 0.0:
			var lc := w * 0.5 + door_cx
			f_ops.append([lc - door_w * 0.5, lc + door_w * 0.5, maxf(0.0, 0.0 - y0), minf(band_h, door_h - y0)])
		if windows and w >= 7.0 and y0 < 2.25 and y1 > 1.05:
			for wx_off: float in [-w * 0.28, w * 0.28]:
				if absf(wx_off - door_cx) > door_w * 0.9:
					var wc := w * 0.5 + wx_off
					f_ops.append([wc - 0.52, wc + 0.52, maxf(0.0, 1.15 - y0), minf(band_h, 2.15 - y0)])
		if f_ops.is_empty():
			B.wall(mat_k, Vector2(-w * 0.5, d * 0.5 - wall_t * 0.5), Vector2(w * 0.5, d * 0.5 - wall_t * 0.5), y0, y1, wall_t)
		else:
			B.wall_openings(mat_k, Vector2(-w * 0.5, d * 0.5 - wall_t * 0.5), Vector2(w * 0.5, d * 0.5 - wall_t * 0.5), y0, y1, wall_t, f_ops)
		B.wall(mat_k, Vector2(-w * 0.5, -d * 0.5 + wall_t * 0.5), Vector2(w * 0.5, -d * 0.5 + wall_t * 0.5), y0, y1, wall_t)
		for s: float in [-1.0, 1.0]:
			var s_ops: Array = []
			if windows and d >= 5.5 and y0 < 2.25 and y1 > 1.05:
				s_ops.append([d * 0.5 - 0.52, d * 0.5 + 0.52, maxf(0.0, 1.15 - y0), minf(band_h, 2.15 - y0)])
			var p0 := Vector2(s * (w * 0.5 - wall_t * 0.5), -d * 0.5 + wall_t)
			var p1 := Vector2(s * (w * 0.5 - wall_t * 0.5), d * 0.5 - wall_t)
			if s_ops.is_empty():
				B.wall(mat_k, p0, p1, y0, y1, wall_t)
			else:
				B.wall_openings(mat_k, p0, p1, y0, y1, wall_t, s_ops)
		# Projecting gypsum string course at top of each band (proud 0.06 m to avoid Z-fighting)
		if bi < n_bands - 1:
			for fz: float in [-d * 0.5, d * 0.5]:
				B.box("jj_lime_gypsum", Vector3(0.0, y1, fz), Vector3(w + 0.12, 0.12, 0.08), 0.0, false)
			for fx: float in [-w * 0.5, w * 0.5]:
				B.box("jj_lime_gypsum", Vector3(fx, y1, 0.0), Vector3(0.08, 0.12, d + 0.12), 0.0, false)

	# Door lintel & deeply recessed carved timber jali wind-shutters
	B.box("jj_jali_wood", Vector3(door_cx, door_h + 0.11, d * 0.5 - wall_t * 0.5), Vector3(door_w + 0.5, 0.22, wall_t + 0.10), 0.0, false)
	if windows and w >= 7.0:
		for wx_off: float in [-w * 0.28, w * 0.28]:
			if absf(wx_off - door_cx) > door_w * 0.9:
				_jali_window(B, Vector3(wx_off, 1.65, d * 0.5 - 0.16), 0.0)
	if windows and d >= 5.5:
		for s: float in [-1.0, 1.0]:
			_jali_window(B, Vector3(s * (w * 0.5 - 0.16), 1.65, 0.0), s * PI * 0.5)


static func _jali_window(B: KBuild, pos: Vector3, yaw: float) -> void:
	B.push(Transform3D(Basis(Vector3.UP, yaw), pos))
	B.box("jj_window_lit", Vector3(0.0, 0.0, -0.04), Vector3(0.92, 0.88, 0.06), 0.0, false)
	B.box("jj_jali_wood", Vector3(0.0, 0.49, 0.08), Vector3(1.14, 0.10, 0.16), 0.0, false)
	B.box("jj_jali_wood", Vector3(0.0, -0.49, 0.08), Vector3(1.14, 0.10, 0.16), 0.0, false)
	for ex: float in [-0.52, 0.0, 0.52]:
		B.box("jj_jali_wood", Vector3(ex, 0.0, 0.08), Vector3(0.08, 0.92, 0.14), 0.0, false)
	B.pop()


## Highland sheet-copper onion cupola with slender gilded lotus spire & optional wooden chhatri piers
static func _copper_cupola(B: KBuild, cx: float, cz: float, base_y: float, rad: float, mat_dome := "jj_copper", with_chhatri := true) -> void:
	var top_drum := base_y
	if with_chhatri:
		var ph := rad * 1.15
		B.cone("jj_lime_gypsum", cx, cz, base_y, base_y + 0.22, rad * 1.18, rad * 1.12, 8, true, true, false)
		for k in range(4):
			var a := PI * 0.25 + float(k) * PI * 0.5
			B.box("jj_jali_wood", Vector3(cx + cos(a) * rad * 0.82, base_y + 0.22 + ph * 0.5, cz + sin(a) * rad * 0.82), Vector3(0.14, ph, 0.14), 0.0, false)
		top_drum = base_y + 0.22 + ph
		B.cone("jj_copper_patina", cx, cz, top_drum, top_drum + 0.18, rad * 1.24, rad * 0.96, 8, true, true, false)
		top_drum += 0.18
	else:
		B.cone("jj_lime_gypsum", cx, cz, base_y, base_y + rad * 0.55, rad * 1.05, rad * 0.96, 12, true, true, false)
		top_drum = base_y + rad * 0.55
	B.cone(mat_dome, cx, cz, top_drum, top_drum + rad * 0.45, rad * 0.95, rad * 1.08, 12, false, false, false)
	B.cone(mat_dome, cx, cz, top_drum + rad * 0.45, top_drum + rad * 1.05, rad * 1.08, rad * 0.52, 12, false, false, false)
	B.cone("jj_copper_gilt", cx, cz, top_drum + rad * 1.05, top_drum + rad * 1.55, rad * 0.52, 0.04, 12, true, false, false)
	B.cone("jj_copper_gilt", cx, cz, top_drum + rad * 1.55, top_drum + rad * 2.15, 0.08, 0.0, 8, false, false, false)


## Highland-adapted Jimjamite compound in Umapampa-Pēṭṭai (`small`, `mid`, `lord`)
static func jj_puna_house(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var v := str(rec.get("v", "mid"))
	var w := float(rec.get("w", 18.0))
	var d := float(rec.get("d", 14.0))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var lord := v == "lord"
	var mid := v == "mid"
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.18
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	# Heavy Guari carbonate drystone footing & flagged courtyard platform
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.5, d + 0.5, w, d, true, true, false, "flags" if lord else "ashlar")

	# Low banded outer courtyard wall facing street (+z) with central wooden gate gap
	var cwh := 1.85 if lord else 1.55
	var ct := 0.44
	B.wall_openings("jj_lime_terracotta", Vector2(-w * 0.5, d * 0.5 - ct * 0.5), Vector2(w * 0.5, d * 0.5 - ct * 0.5), 0.0, cwh * 0.55, ct,
		[[w * 0.5 - 1.0, w * 0.5 + 1.0, 0.0, 9.0]])
	B.wall_openings("jj_lime_sulfur", Vector2(-w * 0.5, d * 0.5 - ct * 0.5), Vector2(w * 0.5, d * 0.5 - ct * 0.5), cwh * 0.55, cwh, ct,
		[[w * 0.5 - 1.0, w * 0.5 + 1.0, -cwh * 0.55, 9.0]])
	for s: float in [-1.0, 1.0]:
		B.wall("jj_lime_terracotta", Vector2(s * (w * 0.5 - ct * 0.5), -d * 0.5 + ct), Vector2(s * (w * 0.5 - ct * 0.5), d * 0.5 - ct), 0.0, cwh, ct)
	B.box("jj_jali_wood", Vector3(0.0, cwh + 0.12, d * 0.5 - ct * 0.5), Vector3(2.8, 0.24, ct + 0.12), 0.0, false)

	# Main highland-fusion residence at rear of compound
	var mw := w - 1.6
	var md := clampf(d * 0.52, 5.2, 8.2)
	var mz := -d * 0.5 + md * 0.5 + 0.35
	var mh1 := 3.1 if lord else (2.8 if mid else 2.9)
	B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, mz)))
	_banded_walls(B, mw, md, mh1, 0.0, 1.5, 2.2, true, 0.50)

	var top_y := mh1
	if lord or mid:
		# Stepped second story set slightly inward (with walkable dry floor slab + perimeter balustrade ledge)
		var w2 := mw * 0.72
		var d2 := md * 0.80
		var mh2 := 2.45 if lord else 2.15
		B.box("jj_lime_gypsum", Vector3(0.0, mh1 + 0.12, 0.0), Vector3(mw + 0.2, 0.24, md + 0.2), 0.0, true)
		B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, mh1 + 0.24, 0.0)))
		_banded_walls(B, w2, d2, mh2, 0.0, 1.1, 1.8, false, 0.44)
		var ry2: float = B.gable_roof("jj_copper" if lord else "jj_copper_patina", "jj_lime_gypsum", 0.0, 0.0, mh2, w2, d2, d2 * 0.38, 0.45, 0.22)
		_copper_cupola(B, 0.0, 0.0, ry2 - 0.10, 0.85 if lord else 0.65, "jj_copper_gilt" if lord else "jj_copper", lord)
		B.pop()
		# Striped awning veranda across lower courtyard front
		B.ramp("jj_awning_bright", Vector3(0.0, 2.55, md * 0.5 + 0.05), Vector3(0.0, 2.05, md * 0.5 + 2.0), mw * 0.70, 0.08, 0.0, "", false)
		top_y = mh1 + mh2
	else:
		var ry1: float = B.gable_roof("jj_copper_patina", "jj_lime_gypsum", 0.0, 0.0, mh1, mw, md, md * 0.40, 0.42, 0.22)
		if (int(round(x)) + int(round(z))) % 3 == 0:
			_copper_cupola(B, 0.0, 0.0, ry1 - 0.08, 0.52, "jj_copper", false)
	B.pop()

	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 2.0)

	var panels: Array = []
	var pl_txt := str(rec.get("plaque", ""))
	if pl_txt != "":
		var pmat := UmMaterials.jamtokku_plaque(mats, pl_txt, "oxblood")
		panels.append([pmat, Vector3(0.0, cwh + 0.45, d * 0.5 + 0.08), 2.2, 0.0])

	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "UmapampaHouse")


## Pilgrim Dharmashala Hostel: two-story U-shaped banded courtyard with 4 corner chhatris & Three-Wheels banners
static func jj_dharmashala(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 24.0
	var d := 19.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.6, d * 0.5 + 0.6)
	var y := span.y + 0.22
	var foot := y - span.x + 0.5
	var B := _begin(into, rec, y, origin)

	B.frustum("ashlar", 0.0, 0.0, -foot, 0.0, w + 0.8, d + 1.8, w + 0.2, d + 1.2, true, true, false, "flags")
	# Main two-story hall along rear + two side wings framing an open pilgrim reception court
	var bh := 5.6
	B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -d * 0.5 + 4.2)))
	_banded_walls(B, w - 0.6, 8.2, bh, 0.0, 2.2, 2.5, true, 0.52)
	var ry: float = B.gable_roof("jj_copper", "jj_lime_gypsum", 0.0, 0.0, bh, w - 0.6, 8.2, 2.6, 0.55, 0.26)
	_copper_cupola(B, -6.5, 0.0, ry - 0.1, 0.95, "jj_copper_gilt", true)
	_copper_cupola(B, 6.5, 0.0, ry - 0.1, 0.95, "jj_copper_gilt", true)
	B.pop()

	for sx_s: float in [-1.0, 1.0]:
		B.push(Transform3D(Basis.IDENTITY, Vector3(sx_s * (w * 0.5 - 3.0), 0.0, 3.6)))
		_banded_walls(B, 5.4, d - 9.2, 3.4, 0.0, 1.3, 2.1, true, 0.45)
		var wry: float = B.gable_roof("jj_copper_patina", "jj_lime_gypsum", 0.0, 0.0, 3.4, 5.4, d - 9.2, 1.7, 0.40, 0.20)
		_copper_cupola(B, 0.0, (d - 9.2) * 0.25, wry - 0.1, 0.65, "jj_copper", true)
		B.pop()

	# Front arched portico piers + hanging Three-Wheels silk banners
	B.wall_openings("jj_lime_terracotta", Vector2(-w * 0.5, d * 0.5 - 0.35), Vector2(w * 0.5, d * 0.5 - 0.35), 0.0, 2.6, 0.55,
		[[w * 0.5 - 2.4, w * 0.5 + 2.4, 0.0, 9.0]])
	B.box("jj_lime_gypsum", Vector3(0.0, 2.75, d * 0.5 - 0.35), Vector3(w + 0.2, 0.30, 0.72), 0.0, false)
	B.ramp("jj_awning_bright", Vector3(0.0, 2.90, 0.15), Vector3(0.0, 2.35, -2.0), 11.0, 0.08, 0.0, "", false)
	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.25), Vector2(0.0, 1.0), 3.6)

	var pmat := UmMaterials.jamtokku_plaque(mats, str(rec.get("plaque", "Umapampa-Pēttai Daramasālā.")), "oxblood")
	var bmat: Material = mats.get("jj_banner_wheels") as Material
	var panels: Array = [[pmat, Vector3(0.0, 3.35, d * 0.5 + 0.10), 4.0, 0.0]]
	if into != null:
		for bx: float in [-4.2, 4.2]:
			var qp := QuadMesh.new()
			qp.size = Vector2(1.1, 2.0)
			var bm := MeshInstance3D.new()
			bm.name = "WheelsBanner"
			bm.mesh = qp
			bm.material_override = bmat
			var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z) - origin)
			bm.position = xf * Vector3(bx, 2.4, d * 0.5 + 0.14)
			bm.rotation.y = yaw
			parent.add_child(bm)
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "Dharmashala")


## Eastern Almanac Press & Courtyard Library (`um.press`): twin cupolas, portico & woodblock printing racks
static func jj_press_hall(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 22.0
	var d := 15.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.5, d * 0.5 + 1.5)
	var y := span.y + 0.22
	var foot := y - span.x + 0.5
	var B := _begin(into, rec, y, origin)

	B.frustum("ashlar", 0.0, 0.0, -foot, 0.0, w + 0.8, d + 1.8, w + 0.2, d + 1.2, true, true, false, "flags")
	_banded_walls(B, w, d - 3.2, 5.2, 0.0, 2.2, 2.6, true, 0.55)
	var ry: float = B.gable_roof("jj_copper", "jj_lime_gypsum", 0.0, 0.0, 5.2, w, d - 3.2, 3.0, 0.55, 0.26)
	_copper_cupola(B, 0.0, 0.0, ry - 0.1, 1.35, "jj_copper_gilt", true)
	_copper_cupola(B, -7.2, 0.0, ry - 0.2, 0.72, "jj_copper", false)
	_copper_cupola(B, 7.2, 0.0, ry - 0.2, 0.72, "jj_copper", false)

	# Front colonnade porch & carved Jamṭōkku block-press drying racks outside
	for px: float in [-8.5, -4.5, 4.5, 8.5]:
		B.box("ashlar", Vector3(px, 1.65, d * 0.5 + 0.2), Vector3(0.65, 3.3, 0.65), 0.0, true)
	B.ramp("jj_awning_bright", Vector3(0.0, 3.3, (d - 3.2) * 0.5), Vector3(0.0, 2.65, d * 0.5 + 0.6), w - 1.0, 0.08, 0.0, "", false)
	for rx_off: float in [-6.5, 6.5]:
		B.box("jj_jali_wood", Vector3(rx_off, 1.05, d * 0.5 - 0.6), Vector3(2.4, 1.9, 0.22), 0.0, true)
	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.7), Vector2(0.0, 1.0), 3.0)

	var pmat := UmMaterials.jamtokku_plaque(mats, str(rec.get("plaque", "Iru-Velhi Rastu-Piri Pirasu.")), "oxblood")
	var panels: Array = [[pmat, Vector3(0.0, 3.85, (d - 3.2) * 0.5 + 0.10), 4.2, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "AlmanacPress")


## Warm Stone-Stove Tea Hall (plus Eighty-One Heresy Second Hearth fire-dais when `heresy == true`)
static func jj_hearth_tea(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var heresy := bool(rec.get("heresy", false))
	var w := 17.0
	var d := 17.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.5, d * 0.5 + 0.5)
	var y := span.y + 0.2
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.6, d + 0.6, w, d, true, true, false, "flags")
	B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -2.8)))
	_banded_walls(B, w - 1.2, 8.2, 3.4, 0.0, 1.8, 2.3, true, 0.48)
	var ry: float = B.gable_roof("jj_copper_patina" if heresy else "jj_copper", "jj_lime_gypsum", 0.0, 0.0, 3.4, w - 1.2, 8.2, 2.2, 0.45, 0.22)
	_copper_cupola(B, 0.0, 0.0, ry - 0.1, 0.85, "jj_copper_gilt", true)
	B.pop()

	if heresy:
		# Open courtyard stone hearth dais well inside plinth bearing the twin smoky copper brazier of the Eighty-One
		B.frustum("jj_basalt_mirror", 0.0, 4.0, 0.0, 0.60, 4.6, 4.4, 4.0, 3.8, true, true, false, "flags")
		B.cone("jj_copper", -1.0, 4.0, 0.60, 1.38, 0.68, 0.86, 12, true, false, true)
		B.cone("jj_ember_glow", -1.0, 4.0, 1.38, 1.54, 0.58, 0.20, 10, true, false, false)
		B.cone("jj_copper", 1.0, 4.0, 0.60, 1.38, 0.68, 0.86, 12, true, false, true)
		B.cone("jj_ember_glow", 1.0, 4.0, 1.38, 1.54, 0.58, 0.20, 10, true, false, false)
		B.cone("jj_copper_gilt", 0.0, 4.0, 0.60, 3.2, 0.16, 0.10, 8, false, false, false)
		B.cone("jj_brass", 0.0, 4.0, 3.2, 3.55, 0.52, 0.52, 16, true, true, false)
	else:
		B.ramp("jj_awning_bright", Vector3(0.0, 2.75, 1.3), Vector3(0.0, 2.15, 4.2), w - 2.4, 0.08, 0.0, "", false)

	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.15), Vector2(0.0, 1.0), 2.4)

	var pmat := UmMaterials.jamtokku_plaque(mats, str(rec.get("plaque", "Iru-Velhi Thī-Hōlh.")), "slate" if heresy else "oxblood")
	var panels: Array = [[pmat, Vector3(0.0, 2.95, 1.38), 3.0, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "HearthTeaHall")


## Sanctuary Ridge Vigil Hall facing the 13-stone Lunar Megalith Circle, crowned by tall drummed onion dome
static func jj_vigil_hall(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 19.0
	var d := 13.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.6, d * 0.5 + 0.6)
	var y := span.y + 0.25
	var foot := y - span.x + 0.5
	var B := _begin(into, rec, y, origin)

	B.frustum("ashlar", 0.0, 0.0, -foot, 0.0, w + 1.0, d + 1.0, w + 0.2, d + 0.2, true, true, false, "flags")
	_banded_walls(B, w - 1.6, d - 2.4, 4.4, 0.0, 3.0, 3.1, true, 0.55)
	# Tall octagonal sanctuary tambour & soaring copper/gilt onion dome visible across the plateau
	B.cone("jj_lime_gypsum", 0.0, 0.0, 4.4, 7.0, 4.3, 4.0, 8, true, true, true)
	B.cone("jj_lime_turquoise", 0.0, 0.0, 4.9, 6.2, 4.38, 4.32, 8, false, false, false)
	B.cone("jj_copper", 0.0, 0.0, 7.0, 8.8, 3.85, 4.35, 16, false, false, false)
	B.cone("jj_copper", 0.0, 0.0, 8.8, 11.2, 4.35, 1.65, 16, false, false, false)
	B.cone("jj_copper_gilt", 0.0, 0.0, 11.2, 13.0, 1.65, 0.10, 12, true, false, false)
	B.cone("jj_copper_gilt", 0.0, 0.0, 13.0, 15.2, 0.18, 0.0, 8, false, false, false)

	# Side flat copper roofs & front megalith-facing colonnade
	B.box("jj_copper_patina", Vector3(0.0, 4.52, 0.0), Vector3(w - 1.0, 0.24, d - 1.8), 0.0, true)
	for px: float in [-7.5, -3.5, 3.5, 7.5]:
		B.box("ashlar", Vector3(px, 1.9, d * 0.5 - 0.35), Vector3(0.68, 3.8, 0.68), 0.0, true)
	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 3.4)

	var pmat := UmMaterials.jamtokku_plaque(mats, str(rec.get("plaque", "Iru-Velhi Vijil Hōlh.")), "oxblood")
	var panels: Array = [[pmat, Vector3(0.0, 3.7, (d - 2.4) * 0.5 + 0.12), 3.8, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "VigilHall")


## Octagonal Sanctuary Observatory + Companion 13-hr Gnomon, Rust/Cinder Sighting Pillars & Historians' Watch-Cell
static func jj_observatory(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 9.0, 9.0)
	var y := span.y + 0.22
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	# Stepped octagonal observatory plinth
	B.cone("ashlar", 0.0, 0.0, -foot, 0.8, 8.2, 7.8, 8, true, true, true)
	B.cone("jj_lime_gypsum", 0.0, 0.0, 0.8, 1.25, 6.2, 6.0, 8, true, true, true)
	# Companion 13-hour brass gnomon dial in center of upper ring
	B.cone("jj_basalt_mirror", 0.0, 0.0, 1.25, 1.48, 2.2, 2.1, 13, true, true, true)
	B.cone("jj_brass", 0.0, 0.0, 1.48, 3.45, 0.14, 0.04, 8, true, false, false)
	# Twin Rust / Cinder close-approach granite + brass sighting pillars
	for px: float in [-3.4, 3.4]:
		B.box("ashlar", Vector3(px, 2.35, 1.2), Vector3(0.75, 2.2, 0.75), 0.0, true)
		B.cone("jj_brass", px, 1.2, 3.45, 4.15, 0.28, 0.06, 8, true, false, false)
	# Historians' Watch-Cell cabin tucked along rear (-z) edge of plinth
	B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.8, -4.4)))
	_banded_walls(B, 7.2, 4.2, 2.6, 0.0, 1.2, 2.0, false, 0.42)
	B.gable_roof("jj_copper_patina", "jj_lime_gypsum", 0.0, 0.0, 2.6, 7.2, 4.2, 1.4, 0.35, 0.18)
	B.pop()
	B.door_ramp("ashlar", ground, rec, y + 0.0, Vector2(0.0, 7.8), Vector2(0.0, 1.0), 2.8)

	var pmat := UmMaterials.jamtokku_plaque(mats, str(rec.get("plaque", "Rastu Cindar-Piri.")), "slate")
	var panels: Array = [[pmat, Vector3(0.0, 2.4, -2.2), 2.8, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "Observatory")


## Historians' Watch-Cell for rotating Order monks from Tiguantin Viejo overlooking Lunar Sanctuary Ridge
static func jj_historians_cell(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 11.2
	var d := 8.4
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.20
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.6, d + 0.6, w + 0.1, d + 0.1, true, true, false, "flags")
	_banded_walls(B, w - 1.2, d - 1.2, 3.2, 0.0, 1.4, 2.2, true, 0.48)
	B.box("jj_lime_gypsum", Vector3(0.0, 3.28, 0.0), Vector3(w - 0.8, 0.18, d - 0.8), 0.0, false)
	var ry: float = B.gable_roof("thatch", "jj_lime_turquoise", 0.0, 0.0, 3.35, w - 1.0, d - 1.0, 2.2, 0.45, 0.25)
	_copper_cupola(B, 0.0, 0.0, ry - 0.08, 0.62, "jj_copper_patina", false)
	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.1), Vector2(0.0, 1.0), 2.2)

	var pmat := UmMaterials.jamtokku_plaque(mats, str(rec.get("plaque", "Tiguantin Viejo Itihāsa.")), "oxblood")
	var panels: Array = [[pmat, Vector3(0.0, 2.65, (d - 1.2) * 0.5 + 0.08), 2.8, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "HistoriansCell")


## Granite & brass collimation sightline pylon (Gas Giant ring plane / Veil ±50 deg horizon marker)
static func horizon_pylon(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 2.2, 2.2)
	var y := span.y + 0.14
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	B.frustum("ashlar", 0.0, 0.0, -foot, 0.45, 3.8, 3.8, 3.1, 3.1, true, true, false, "flags")
	B.box("jj_basalt_mirror", Vector3(0.0, 0.58, 0.0), Vector3(2.5, 0.26, 2.5), 0.0, true)
	for s: float in [-1.0, 1.0]:
		B.box("ashlar", Vector3(s * 0.72, 2.35, 0.0), Vector3(0.68, 3.3, 0.95), 0.0, true)
	B.box("jj_brass", Vector3(0.0, 3.82, 0.0), Vector3(2.2, 0.18, 0.35), 0.0, false)
	B.cone("jj_brass", 0.0, 0.0, 2.75, 2.95, 0.48, 0.48, 12, false, false, false)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "HorizonPylon")


## Sunken octagonal basalt Moon-Mirror Basin reflecting night skies on Sanctuary Ridge
static func jj_mirror_basin(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 6.8, 6.8)
	var y := span.y + 0.18
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	B.cone("ashlar", 0.0, 0.0, -foot, 0.25, 6.8, 6.5, 8, true, true, true)
	B.shell("jj_basalt_mirror", 0.0, 0.0, 0.25, 0.72, 5.4, 5.2, 4.5, 4.5, 8, 0.0, 0.0, true, true)
	B.cone("water", 0.0, 0.0, 0.48, 0.52, 4.52, 4.52, 16, true, false, false)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "MirrorBasin")


## Foreign Factor Row compounds (Talia, Dasri, Yuni) near plaza border
static func jj_factor_house(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var style := str(rec.get("style", "talia"))
	var w := 18.0
	var d := 13.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.18
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	B.frustum("ashlar", 0.0, 0.0, -foot, 0.0, w + 0.5, d + 0.5, w, d, true, true, false, "flags")
	if style == "talia":
		B.wall_openings("lime_white", Vector2(-w * 0.5, d * 0.5 - 0.28), Vector2(w * 0.5, d * 0.5 - 0.28), 0.0, 3.8, 0.55,
			[[w * 0.5 - 1.1, w * 0.5 + 1.1, 0.0, 2.4]])
		B.wall("lime_white", Vector2(-w * 0.5, -d * 0.5 + 0.28), Vector2(w * 0.5, -d * 0.5 + 0.28), 0.0, 3.8, 0.55)
		for s: float in [-1.0, 1.0]:
			B.wall("lime_white", Vector2(s * (w * 0.5 - 0.28), -d * 0.5 + 0.55), Vector2(s * (w * 0.5 - 0.28), d * 0.5 - 0.55), 0.0, 3.8, 0.55)
		B.box("lime_cream", Vector3(0.0, 3.95, 0.0), Vector3(w + 0.2, 0.30, d + 0.2), 0.0, true)
		_copper_cupola(B, 0.0, 0.0, 4.10, 0.78, "jj_copper", false)
	elif style == "dasri":
		_banded_walls(B, w - 1.0, d - 3.6, 3.0, 0.0, 1.8, 2.2, true, 0.48)
		B.box("jj_lime_gypsum", Vector3(0.0, 3.12, 0.0), Vector3(w - 0.8, 0.24, d - 3.4), 0.0, true)
		B.ramp("jj_tent_dasri", Vector3(0.0, 2.9, d * 0.5 - 1.7), Vector3(0.0, 2.1, d * 0.5 + 0.5), w - 2.0, 0.08, 0.0, "", false)
	else:
		# Yuni turquoise-trimmed Geomancer cloister hall
		_banded_walls(B, w - 1.0, d - 1.0, 3.6, 0.0, 1.8, 2.3, true, 0.50)
		var ry: float = B.gable_roof("jj_lime_turquoise", "jj_lime_gypsum", 0.0, 0.0, 3.6, w - 1.0, d - 1.0, 2.5, 0.45, 0.22)
		_copper_cupola(B, 0.0, 0.0, ry - 0.1, 0.82, "jj_copper_patina", true)

	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 2.4)
	var pmat := UmMaterials.jamtokku_plaque(mats, str(rec.get("plaque", "Umapampa Vānipam.")), "slate")
	var panels: Array = [[pmat, Vector3(0.0, 2.8, d * 0.5 + 0.08), 3.0, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "FactorHouse")


## Permanent stone Maidan stall pier with striped Double-Bright / Rust-Pass or Dasri goat-hair tent awning
static func jj_maidan_pier(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var style := str(rec.get("style", "bright"))
	var w := 8.2
	var d := 5.6
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.16
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.4, d + 0.4, w, d, true, true, false, "flags")
	# Permanent corner stone stall piers + timber rafters + festival awning
	for sx: float in [-w * 0.5 + 0.45, w * 0.5 - 0.45]:
		B.box("ashlar", Vector3(sx, 1.35, -d * 0.5 + 0.45), Vector3(0.65, 2.7, 0.65), 0.0, true)
		B.box("ashlar", Vector3(sx, 1.05, d * 0.5 - 0.45), Vector3(0.55, 2.1, 0.55), 0.0, true)
	B.box("jj_jali_wood", Vector3(0.0, 0.55, d * 0.5 - 0.9), Vector3(w - 1.6, 0.95, 0.75), 0.0, true) # permanent merchant counter
	var ak := "jj_tent_dasri" if style == "dasri" else ("jj_awning_rust" if style == "rust" else "jj_awning_bright")
	B.ramp(ak, Vector3(0.0, 2.75, -d * 0.5 + 0.2), Vector3(0.0, 2.05, d * 0.5 + 0.4), w + 0.6, 0.08, 0.0, "", false)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "MaidanPier")


## Guari North Pasture Warden Gatehouse flanking road to Apu's Pasture
static func gu_warden_gate(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 9.5, 5.0)
	var y := span.y + 0.2
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	for s: float in [-1.0, 1.0]:
		var cx := s * 5.2
		B.frustum("ashlar", cx, 0.0, -foot, 0.0, 5.8, 5.4, 5.4, 5.0, true, true, false, "flags")
		B.frustum("paint_red", cx, 0.0, 0.0, 1.3, 5.2, 4.8, 4.9, 4.5, true, false, false)
		B.frustum("lime_white", cx, 0.0, 1.3, 3.8, 4.9, 4.5, 4.5, 4.1, true, true, false, "flags")
		B.gable_roof("thatch", "lime_white", cx, 0.0, 3.8, 4.5, 4.1, 1.9, 0.4, 0.3)
	# Overhead timber gateway beam & Qori khipu charter plaque
	B.box("wood_beam", Vector3(0.0, 3.7, 0.0), Vector3(7.0, 0.45, 0.65), 0.0, false)

	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "hatun puna apu kancha")))
	var panels: Array = [[pmat, Vector3(-5.2, 2.4, 2.35), 2.4, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "WardenGate")


## High-puna seasonal ridge tent (wormwick / shearing / sulfur camps, Stage U3) over drystone windbreak ring-kerb
static func puna_tent(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var focus := str(rec.get("focus", "shearing"))
	var role := str(rec.get("roleKind", "dwelling"))
	var w := float(rec.get("w", 6.2))
	var d := float(rec.get("d", 4.6))
	var h := float(rec.get("h", 3.0))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.14
	var foot := y - span.x + 0.40
	var B := _begin(into, rec, y, origin)

	var canopy := "jj_tent_dasri"
	if focus == "wormwick":
		canopy = "jj_awning_bright"
	elif focus == "sulfur":
		canopy = "jj_awning_rust"

	# Battered drystone platform & 3-sided wind-kerb against puna gales (+Z doorway gap)
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.55, d + 0.55, w + 0.15, d + 0.15, true, true, false, "flags")
	B.wall("drystone", Vector2(-w * 0.5 + 0.18, -d * 0.5 + 0.18), Vector2(w * 0.5 - 0.18, -d * 0.5 + 0.18), 0.0, 0.60, 0.36)
	for s: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.18), -d * 0.5 + 0.36), Vector2(s * (w * 0.5 - 0.18), d * 0.5 - 0.20), 0.0, 0.60, 0.36)
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.18), d * 0.5 - 0.20), Vector2(s * 0.95, d * 0.5 - 0.20), 0.0, 0.55, 0.34)
		B.box("jj_jali_wood", Vector3(s * (w * 0.5 - 0.26), h * 0.5, 0.0), Vector3(0.16, h, 0.16), 0.0, true)

	var eave_h := maxf(1.15, h * 0.42)
	B.box(canopy, Vector3(0.0, (0.55 + eave_h) * 0.5, -d * 0.5 + 0.20), Vector3(w - 0.24, eave_h - 0.50, 0.08), 0.0, true)
	for s: float in [-1.0, 1.0]:
		B.box(canopy, Vector3(s * (w * 0.5 - 0.20), (0.55 + eave_h) * 0.5, 0.0), Vector3(0.08, eave_h - 0.50, d - 0.36), 0.0, true)
		B.box(canopy, Vector3(s * (w * 0.25 + 0.45), (0.50 + eave_h) * 0.5, d * 0.5 - 0.20), Vector3(w * 0.5 - 1.15, eave_h - 0.45, 0.08), 0.0, true)

	B.box("jj_jali_wood", Vector3(0.0, h - 0.08, 0.0), Vector3(w + 0.10, 0.14, 0.14), 0.0, false)
	var ry := B.gable_roof(canopy, canopy, 0.0, 0.0, eave_h, w - 0.16, d - 0.24, maxf(0.95, h - eave_h), 0.36, 0.30)
	if role == "chief":
		B.box("jj_copper_gilt", Vector3(0.0, ry + 0.28, 0.0), Vector3(0.24, 0.55, 0.24), 0.0, false)
		B.box("jj_ember_glow", Vector3(0.0, 0.35, d * 0.5 + 0.70), Vector3(0.55, 0.40, 0.55), 0.0, true)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "PunaTent")


## Northern Apu's Pasture boundary cairn (Guari apacheta marker with red/white painted courses & staff, Stage U3)
static func puna_cairn(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 2.4, 2.4)
	var y := span.y + 0.08
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.55, 4.2, 4.2, 3.6, 3.6, true, true, false, "flags")
	B.frustum("ashlar", 0.0, 0.0, 0.55, 1.45, 3.0, 3.0, 2.4, 2.4, true, false, false)
	B.frustum("paint_red", 0.0, 0.0, 1.45, 2.15, 2.1, 2.1, 1.7, 1.7, true, false, false)
	B.frustum("lime_white", 0.0, 0.0, 2.15, 2.95, 1.5, 1.5, 1.1, 1.1, true, true, false, "flags")
	B.frustum("drystone", 0.0, 0.0, 2.95, 3.85, 0.85, 0.80, 0.55, 0.50, true, false, false)
	B.box("jj_jali_wood", Vector3(0.32, 3.55, 0.0), Vector3(0.14, 2.8, 0.14), 0.0, false)
	B.box("paint_red", Vector3(0.76, 4.65, 0.0), Vector3(0.86, 0.44, 0.06), 0.0, false)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "PunaCairn")
