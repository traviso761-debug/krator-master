extends RefCounted
## Qoripata volumetric KBuild architecture builders (settlements/qoripata/PLAN.md):
## Routes shared Guari kinds to GuArch.draw_into and builds Qoripata's Silver Huaca, Blowpipe Smelter Yards,
## Rock-Cut Silver Mine Adits, and Prospector/Charcoal Camp Tents natively with 100% volumetric collision.

const KBuild := preload("res://krator/kbuild.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const Plaques := preload("res://krator/kscript_plaques.gd")


static func draw_into(kind: String, rec: Dictionary, mats: Dictionary, chunk: Node3D, ground: Callable, B: KBuild, origin := Vector3.ZERO) -> void:
	match kind:
		"qp_silver_huaca":
			qp_silver_huaca(rec, mats, chunk, ground, B, origin)
		"qp_smelter_yard":
			qp_smelter_yard(rec, mats, chunk, ground, B, origin)
		"qp_mine_adit":
			qp_mine_adit(rec, mats, chunk, ground, B, origin)
		"qp_camp_tent":
			qp_camp_tent(rec, mats, chunk, ground, B, origin)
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
	var rid := str(rec.get("id", "qp_panel")).replace(".", "_")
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


## Two-tier Apu's Sweat Silver Huaca with inlaid silver band, processional ramp & summit shrine
static func qp_silver_huaca(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 13.0, 11.0)
	var y := span.y + 0.25
	var foot := y - span.x + 0.55
	var B := _begin(into, rec, y, origin)

	# Battered lower tier, crimson dado, burnished silver tribute course, upper lime terrace
	B.frustum("ashlar", 0.0, 0.0, -foot, 0.6, 22.0, 18.0, 20.6, 16.8, true, true, false, "flags")
	B.frustum("paint_red", 0.0, 0.0, 0.6, 1.85, 20.0, 16.2, 19.2, 15.6, true, false, false)
	B.box("qp_silver_inlay", Vector3(0.0, 1.95, 0.0), Vector3(19.5, 0.22, 15.9), 0.0, false)
	B.frustum("lime_white", 0.0, 0.0, 2.05, 3.6, 16.4, 13.0, 15.2, 12.0, true, true, false, "flags")
	# Walkable front processional ramp rising up +Z onto upper terrace
	B.ramp_solid("flags", Vector3(0.0, 0.0, 11.2), Vector3(0.0, 3.6, 6.2), 4.2, true)
	# Summit Apu Sweat Shrine
	B.frustum("lime_white", 0.0, -1.8, 3.6, 6.1, 7.6, 5.8, 7.2, 5.4, true, false, false)
	B.gable_roof("thatch", "paint_red", 0.0, -1.8, 6.1, 7.2, 5.4, 2.2, 0.45, 0.35)
	B.box("qp_silver_inlay", Vector3(0.0, 5.85, 1.0), Vector3(1.8, 0.35, 0.14), 0.0, false)

	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "apu humpin qoripata")))
	var panels: Array = [[pmat, Vector3(0.0, 2.8, 7.8), 3.0, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "SilverHuaca")


## Downwind walled blowpipe / huayra wind-furnace smelter yard with charcoal & crucible benches
static func qp_smelter_yard(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 18.0
	var d := 16.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.5, d * 0.5 + 0.5)
	var y := span.y + 0.16
	var foot := y - span.x + 0.5
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.8, d + 0.8, w, d, true, true, false, "flags")
	# Perimeter wind-walls (opening on +Z front)
	B.wall("drystone", Vector2(-w * 0.5 + 0.3, -d * 0.5 + 0.3), Vector2(w * 0.5 - 0.3, -d * 0.5 + 0.3), 0.0, 2.1, 0.5)
	for s: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.3), -d * 0.5 + 0.5), Vector2(s * (w * 0.5 - 0.3), d * 0.5 - 0.3), 0.0, 2.1, 0.5)
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.3), d * 0.5 - 0.3), Vector2(s * 2.2, d * 0.5 - 0.3), 0.0, 2.1, 0.5)

	# Twin tapered huayra wind-furnace stacks with glowing blowpipe tuyeres
	for fx: float in [-3.4, 3.4]:
		B.frustum("ashlar", fx, -2.4, 0.0, 2.6, 2.8, 2.8, 2.0, 2.0, true, true, false)
		B.frustum("qp_slag_dark", fx, -2.4, 2.6, 4.1, 2.0, 2.0, 1.35, 1.35, true, false, false)
		B.box("qp_ember_glow", Vector3(fx, 0.72, -1.02), Vector3(0.72, 0.52, 0.22), 0.0, false)

	# Charcoal/galena ore heap & stone ingot crucible bench
	B.frustum("qp_slag_dark", -5.2, 2.6, 0.0, 1.05, 3.6, 3.2, 1.8, 1.6, true, false, false)
	B.box("ashlar", Vector3(5.0, 0.55, 2.4), Vector3(3.4, 1.1, 1.6), 0.0, true)
	B.box("qp_silver_inlay", Vector3(5.0, 1.16, 2.4), Vector3(1.1, 0.14, 0.65), 0.0, false)
	B.door_ramp("drystone", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 3.6)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "SmelterYard")


## Rock-cut silver mine adit portal braced in heavy timbers on perimeter slopes
static func qp_mine_adit(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 7.0, 6.0)
	var y := span.y + 0.16
	var foot := y - span.x + 0.55
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, 12.6, 10.6, 12.0, 10.0, true, true, false, "flags")
	# Battered rear retaining headwall + recessed dark drift mouth
	B.frustum("drystone", 0.0, -2.6, 0.0, 3.9, 10.4, 3.8, 9.2, 3.2, true, true, false)
	B.box("qp_slag_dark", Vector3(0.0, 1.45, -0.82), Vector3(2.8, 2.8, 0.55), 0.0, true)
	# Heavy shored wood_beam frame around adit mouth
	for sx: float in [-1.55, 1.55]:
		B.box("wood_beam", Vector3(sx, 1.55, -0.45), Vector3(0.42, 3.1, 0.48), 0.0, true)
	B.box("wood_beam", Vector3(0.0, 3.15, -0.45), Vector3(3.8, 0.45, 0.55), 0.0, true)
	# Ore-sorting table & slag retaining crib
	B.box("ashlar", Vector3(3.6, 0.52, 2.0), Vector3(2.8, 1.04, 1.6), 0.0, true)
	B.frustum("qp_slag_dark", -3.6, 2.2, 0.0, 0.95, 3.0, 2.6, 1.8, 1.5, true, false, false)
	B.door_ramp("drystone", ground, rec, y, Vector2(0.0, 5.2), Vector2(0.0, 1.0), 3.4)

	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "qoripata qollqe uchku")))
	var panels: Array = [[pmat, Vector3(0.0, 3.65, -0.15), 2.4, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "MineAdit")


## Charcoal-burner & silver-prospector seasonal camp ridge tent over drystone wind-kerb
static func qp_camp_tent(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var focus := str(rec.get("focus", "charcoal"))
	var role := str(rec.get("roleKind", "dwelling"))
	var w := float(rec.get("w", 6.0))
	var d := float(rec.get("d", 4.6))
	var h := float(rec.get("h", 3.0))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.14
	var foot := y - span.x + 0.40
	var B := _begin(into, rec, y, origin)

	var canopy := "qp_tent_charcoal" if focus == "charcoal" else "qp_tent_ochre"
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.55, d + 0.55, w + 0.15, d + 0.15, true, true, false, "flags")
	B.wall("drystone", Vector2(-w * 0.5 + 0.18, -d * 0.5 + 0.18), Vector2(w * 0.5 - 0.18, -d * 0.5 + 0.18), 0.0, 0.58, 0.34)
	for s: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.18), -d * 0.5 + 0.34), Vector2(s * (w * 0.5 - 0.18), d * 0.5 - 0.20), 0.0, 0.58, 0.34)
		B.box("wood_beam", Vector3(s * (w * 0.5 - 0.26), h * 0.5, 0.0), Vector3(0.16, h, 0.16), 0.0, true)

	var eave_h := maxf(1.15, h * 0.42)
	B.box(canopy, Vector3(0.0, (0.55 + eave_h) * 0.5, -d * 0.5 + 0.20), Vector3(w - 0.24, eave_h - 0.50, 0.08), 0.0, true)
	for s: float in [-1.0, 1.0]:
		B.box(canopy, Vector3(s * (w * 0.5 - 0.20), (0.55 + eave_h) * 0.5, 0.0), Vector3(0.08, eave_h - 0.50, d - 0.36), 0.0, true)
		B.box(canopy, Vector3(s * (w * 0.25 + 0.45), (0.50 + eave_h) * 0.5, d * 0.5 - 0.20), Vector3(w * 0.5 - 1.15, eave_h - 0.45, 0.08), 0.0, true)
	B.box("wood_beam", Vector3(0.0, h - 0.08, 0.0), Vector3(w + 0.10, 0.14, 0.14), 0.0, false)
	var ry: float = B.gable_roof(canopy, canopy, 0.0, 0.0, eave_h, w - 0.16, d - 0.24, maxf(0.95, h - eave_h), 0.36, 0.30)
	if role == "chief":
		B.box("qp_silver_inlay", Vector3(0.0, ry + 0.26, 0.0), Vector3(0.22, 0.52, 0.22), 0.0, false)
		B.box("qp_ember_glow", Vector3(0.0, 0.35, d * 0.5 + 0.70), Vector3(0.55, 0.40, 0.55), 0.0, true)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "QpCampTent")
