extends RefCounted
## Chakipunku volumetric KBuild architecture builders (settlements/chakipunku/PLAN.md):
## Routes shared Guari kinds (cancha, hall, shrine, qollqa, spring_house, basin, canal, terraces) to GuArch
## and builds Salt Huaca, East-Gate Dasri Caravan Serai, Lee-Rim Saltpeter Nitre Yards, and Striped Dasri Fair Tents.

const KBuild := preload("res://krator/kbuild.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const Plaques := preload("res://krator/kscript_plaques.gd")


static func draw_into(kind: String, rec: Dictionary, mats: Dictionary, chunk: Node3D, ground: Callable, B: KBuild, origin := Vector3.ZERO) -> void:
	match kind:
		"ck_salt_huaca":
			ck_salt_huaca(rec, mats, chunk, ground, B, origin)
		"ck_dasri_serai":
			ck_dasri_serai(rec, mats, chunk, ground, B, origin)
		"ck_nitre_yard":
			ck_nitre_yard(rec, mats, chunk, ground, B, origin)
		"ck_dasri_tent":
			ck_dasri_tent(rec, mats, chunk, ground, B, origin)
		"ck_camp_tent":
			ck_camp_tent(rec, mats, chunk, ground, B, origin)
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
	var rid := str(rec.get("id", "ck_panel")).replace(".", "_")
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


## Two-tier Oasis Salt-Fair Huaca in pale carbonate limestone with salt-block offering plinth & processional ramp
static func ck_salt_huaca(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 12.0, 10.0)
	var y := span.y + 0.24
	var foot := y - span.x + 0.55
	var B := _begin(into, rec, y, origin)

	B.frustum("ck_oasis_limestone", 0.0, 0.0, -foot, 0.55, 20.4, 16.8, 19.2, 15.8, true, true, false, "flags")
	B.frustum("paint_red", 0.0, 0.0, 0.55, 1.65, 18.6, 15.2, 17.8, 14.5, true, false, false)
	B.box("ck_salt_crust", Vector3(0.0, 1.75, 0.0), Vector3(18.0, 0.20, 14.7), 0.0, false)
	B.frustum("lime_white", 0.0, 0.0, 1.85, 3.2, 15.0, 12.0, 13.8, 11.0, true, true, false, "flags")
	# Walkable processional ramp up +Z
	B.ramp_solid("flags", Vector3(0.0, 0.0, 10.4), Vector3(0.0, 3.2, 5.6), 4.0, true)
	# Summit Salt-Tribute Shrine & Stacked Salt Blocks
	B.frustum("ck_oasis_limestone", 0.0, -1.6, 3.2, 5.5, 6.8, 5.2, 6.4, 4.8, true, false, false)
	B.gable_roof("thatch", "paint_red", 0.0, -1.6, 5.5, 6.4, 4.8, 1.9, 0.42, 0.30)
	B.box("ck_salt_crust", Vector3(-1.4, 3.55, 1.8), Vector3(1.1, 0.70, 0.9), 0.15, true)
	B.box("ck_salt_crust", Vector3(1.4, 3.55, 1.8), Vector3(1.0, 0.70, 0.9), -0.15, true)

	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "chaki punku kachi")))
	var panels: Array = [[pmat, Vector3(0.0, 2.55, 7.2), 2.8, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "SaltHuaca")


## East-Gate Walled Dasri Caravan Serai with arched gatehouse, watering trough, camel bays & stacked salt bales
static func ck_dasri_serai(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 28.0
	var d := 24.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.5, d * 0.5 + 0.5)
	var y := span.y + 0.18
	var foot := y - span.x + 0.55
	var B := _begin(into, rec, y, origin)

	# Courtyard paving
	B.frustum("ck_oasis_limestone", 0.0, 0.0, -foot, 0.0, w + 0.8, d + 0.8, w, d, true, true, false, "flags")
	# Perimeter enclosure walls with wide East/West caravan portals
	B.wall("ashlar", Vector2(-w * 0.5 + 0.35, -d * 0.5 + 0.35), Vector2(w * 0.5 - 0.35, -d * 0.5 + 0.35), 0.0, 3.2, 0.55)
	for s: float in [-1.0, 1.0]:
		B.wall("ashlar", Vector2(s * (w * 0.5 - 0.35), -d * 0.5 + 0.45), Vector2(s * (w * 0.5 - 0.35), d * 0.5 - 0.45), 0.0, 3.2, 0.55)
		B.wall("ashlar", Vector2(s * (w * 0.5 - 0.35), d * 0.5 - 0.35), Vector2(s * 2.8, d * 0.5 - 0.35), 0.0, 3.2, 0.55)
	# Gate lintel & carved bastion piers on +Z front entry
	for s: float in [-1.0, 1.0]:
		B.box("ck_oasis_limestone", Vector3(s * 2.9, 1.9, d * 0.5 - 0.25), Vector3(1.1, 3.8, 1.1), 0.0, true)
	B.box("wood_beam", Vector3(0.0, 3.65, d * 0.5 - 0.25), Vector3(6.8, 0.48, 0.95), 0.0, true)
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, d * 0.5 + 0.25), Vector2(0.0, 1.0), 4.6)

	# Interior Camel Sheds along side walls + Date/Salt Stores
	for s: float in [-1.0, 1.0]:
		B.box("lime_white", Vector3(s * (w * 0.5 - 2.3), 1.4, -2.0), Vector3(3.4, 2.8, 13.0), 0.0, true)
		B.box("wood_beam", Vector3(s * (w * 0.5 - 2.3), 2.95, -2.0), Vector3(3.9, 0.28, 13.4), 0.0, true)
	# Central Oasis Camel Watering Trough & Stacked Pan-Salt Blocks
	B.box("ck_oasis_limestone", Vector3(-3.0, 0.42, 0.5), Vector3(4.6, 0.84, 1.8), 0.0, true)
	B.box("water", Vector3(-3.0, 0.78, 0.5), Vector3(3.8, 0.14, 1.15), 0.0, false)
	B.box("ck_salt_crust", Vector3(4.2, 0.52, 2.6), Vector3(2.4, 1.04, 1.8), 0.08, true)
	B.box("ck_copper_trim", Vector3(4.2, 1.12, 2.6), Vector3(1.0, 0.16, 0.8), 0.08, false)

	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "dasri kachi tanpu")))
	var panels: Array = [[pmat, Vector3(0.0, 4.1, d * 0.5 + 0.28), 3.0, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "DasriSerai")


## Lee-rim terraced saltpeter leaching & solar-evaporation nitre basin yard
static func ck_nitre_yard(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 18.0
	var d := 16.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.5, d * 0.5 + 0.5)
	var y := span.y + 0.16
	var foot := y - span.x + 0.50
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.6, d + 0.6, w, d, true, true, false, "flags")
	B.wall("drystone", Vector2(-w * 0.5 + 0.3, -d * 0.5 + 0.3), Vector2(w * 0.5 - 0.3, -d * 0.5 + 0.3), 0.0, 1.5, 0.45)
	for s: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.3), -d * 0.5 + 0.4), Vector2(s * (w * 0.5 - 0.3), d * 0.5 - 0.3), 0.0, 1.5, 0.45)
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.3), d * 0.5 - 0.3), Vector2(s * 2.2, d * 0.5 - 0.3), 0.0, 1.5, 0.45)

	# Paired shallow saltpeter crystallization pans with pink-tan brine + dried nitre cakes
	for bx: float in [-3.8, 3.8]:
		B.box("ck_oasis_limestone", Vector3(bx, 0.35, -1.8), Vector3(6.2, 0.70, 5.4), 0.0, true)
		B.box("ck_nitre_brine", Vector3(bx, 0.72, -1.8), Vector3(5.3, 0.08, 4.5), 0.0, false)
	B.box("ck_salt_crust", Vector3(-4.2, 0.45, 3.6), Vector3(2.8, 0.90, 2.2), 0.05, true)
	B.box("ck_salt_crust", Vector3(4.2, 0.42, 3.5), Vector3(2.4, 0.84, 2.0), -0.08, true)
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 3.6)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "NitreYard")


## Striped Dasri nomad woven goat-hair beit sha'ar pavilion tent pitched for the Autumn Salt Fair
static func ck_dasri_tent(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var role := str(rec.get("roleKind", "dwelling"))
	var w := float(rec.get("w", 6.2))
	var d := float(rec.get("d", 4.6))
	var h := float(rec.get("h", 3.0))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.12
	var foot := y - span.x + 0.35
	var B := _begin(into, rec, y, origin)

	var canopy := "ck_dasri_black" if role in ["chief", "trade"] else "ck_dasri_ochre"
	var trim := "ck_dasri_ochre" if canopy == "ck_dasri_black" else "ck_dasri_black"
	B.frustum("flags", 0.0, 0.0, -foot, 0.0, w + 0.4, d + 0.4, w, d, true, true, false, "flags")
	for s: float in [-1.0, 1.0]:
		B.box("wood_beam", Vector3(s * (w * 0.5 - 0.24), h * 0.5, 0.0), Vector3(0.16, h, 0.16), 0.0, true)
	var eave_h := maxf(1.20, h * 0.44)
	B.box(canopy, Vector3(0.0, eave_h * 0.5, -d * 0.5 + 0.18), Vector3(w - 0.20, eave_h, 0.08), 0.0, true)
	for s: float in [-1.0, 1.0]:
		B.box(canopy, Vector3(s * (w * 0.5 - 0.18), eave_h * 0.5, 0.0), Vector3(0.08, eave_h, d - 0.32), 0.0, true)
		B.box(trim, Vector3(s * (w * 0.26 + 0.42), eave_h * 0.5, d * 0.5 - 0.18), Vector3(w * 0.48 - 1.1, eave_h, 0.08), 0.0, true)
	B.box("wood_beam", Vector3(0.0, h - 0.08, 0.0), Vector3(w + 0.10, 0.14, 0.14), 0.0, false)
	var ry: float = B.gable_roof(canopy, trim, 0.0, 0.0, eave_h, w - 0.14, d - 0.20, maxf(0.95, h - eave_h), 0.36, 0.30)
	if role in ["chief", "trade", "supply"]:
		B.box("ck_salt_crust", Vector3(-w * 0.22, 0.35, d * 0.5 + 0.65), Vector3(0.95, 0.68, 0.65), 0.08, true)
	if role == "chief":
		B.box("ck_copper_trim", Vector3(0.0, ry + 0.25, 0.0), Vector3(0.22, 0.50, 0.22), 0.0, false)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "DasriFairTent")


## Permanent-feature saltpeter & thorn-gum harvester ridge camp tent
static func ck_camp_tent(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var focus := str(rec.get("focus", "saltpeter"))
	var w := float(rec.get("w", 5.8))
	var d := float(rec.get("d", 4.4))
	var h := float(rec.get("h", 2.9))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.14
	var foot := y - span.x + 0.38
	var B := _begin(into, rec, y, origin)

	var canopy := "ck_dasri_ochre" if focus == "saltpeter" else "thatch"
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.4, d + 0.4, w + 0.1, d + 0.1, true, true, false, "flags")
	for s: float in [-1.0, 1.0]:
		B.box("wood_beam", Vector3(s * (w * 0.5 - 0.22), h * 0.5, 0.0), Vector3(0.15, h, 0.15), 0.0, true)
	var eave_h := maxf(1.10, h * 0.42)
	B.box(canopy, Vector3(0.0, eave_h * 0.5, -d * 0.5 + 0.18), Vector3(w - 0.20, eave_h, 0.08), 0.0, true)
	for s: float in [-1.0, 1.0]:
		B.box(canopy, Vector3(s * (w * 0.5 - 0.18), eave_h * 0.5, 0.0), Vector3(0.08, eave_h, d - 0.32), 0.0, true)
	B.gable_roof(canopy, canopy, 0.0, 0.0, eave_h, w - 0.16, d - 0.22, maxf(0.90, h - eave_h), 0.32, 0.26)
	B.box("ck_salt_crust", Vector3(0.0, 0.36, d * 0.5 + 0.65), Vector3(0.90, 0.60, 0.60), 0.0, true)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "CkCampTent")
