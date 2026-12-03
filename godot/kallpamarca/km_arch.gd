extends RefCounted
## Kallpamarca volumetric KBuild architecture builders (settlements/kallpamarca/PLAN.md):
## Routes shared Guari kinds (cancha, hall, shrine, qollqa, spring_house, basin, canal, terraces) to GuArch
## and builds Northern Huaca, Pasture Gatehouse, Tower-Honey Jar Vaults, Charcoal/Bloomery Yards & Expedition Tents.

const KBuild := preload("res://krator/kbuild.gd")
const GuArch := preload("res://guari/gu_arch.gd")
const Plaques := preload("res://krator/kscript_plaques.gd")


static func draw_into(kind: String, rec: Dictionary, mats: Dictionary, chunk: Node3D, ground: Callable, B: KBuild, origin := Vector3.ZERO) -> void:
	match kind:
		"km_northern_huaca":
			km_northern_huaca(rec, mats, chunk, ground, B, origin)
		"km_pasture_gate":
			km_pasture_gate(rec, mats, chunk, ground, B, origin)
		"km_honey_store":
			km_honey_store(rec, mats, chunk, ground, B, origin)
		"km_charcoal_yard":
			km_charcoal_yard(rec, mats, chunk, ground, B, origin)
		"km_expedition_tent":
			km_expedition_tent(rec, mats, chunk, ground, B, origin)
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
	var rid := str(rec.get("id", "km_panel")).replace(".", "_")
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


## Two-tier Northern Cloud-Bench Huaca with red-painted battered dado, twin owl plinths & processional ramp
static func km_northern_huaca(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 13.0, 11.0)
	var y := span.y + 0.24
	var foot := y - span.x + 0.55
	var B := _begin(into, rec, y, origin)

	B.frustum("ashlar", 0.0, 0.0, -foot, 0.55, 22.0, 18.0, 20.6, 17.0, true, true, false, "flags")
	B.frustum("paint_red", 0.0, 0.0, 0.55, 1.85, 20.0, 16.4, 19.0, 15.6, true, false, false)
	B.frustum("lime_white", 0.0, 0.0, 1.85, 3.4, 16.0, 13.2, 14.8, 12.2, true, true, false, "flags")
	B.ramp_solid("flags", Vector3(0.0, 0.0, 11.0), Vector3(0.0, 3.4, 6.2), 4.2, true)
	B.frustum("ashlar", 0.0, -1.8, 3.4, 5.8, 7.4, 5.6, 7.0, 5.2, true, false, false)
	B.gable_roof("thatch", "paint_red", 0.0, -1.8, 5.8, 7.0, 5.2, 2.0, 0.44, 0.30)
	for s: float in [-1.0, 1.0]:
		B.box("km_honey_seal", Vector3(s * 2.2, 3.7, 2.0), Vector3(0.95, 0.60, 0.95), 0.0, true)

	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "kallpa marka hanan")))
	var panels: Array = [[pmat, Vector3(0.0, 2.7, 7.8), 2.8, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "NorthernHuaca")


## Monumental North Pasture Warden Gatehouse straddling the pilgrimage trail into Apu's Pasture
static func km_pasture_gate(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 11.5, 9.0)
	var y := span.y + 0.20
	var foot := y - span.x + 0.55
	var B := _begin(into, rec, y, origin)

	# Flank pylons leaving a 4.6 m clear road passage through the centre
	for s: float in [-1.0, 1.0]:
		B.frustum("ashlar", s * 5.2, 0.0, -foot, 3.8, 5.8, 8.2, 4.9, 7.2, true, true, false, "flags")
		B.frustum("paint_red", s * 5.2, 0.0, 3.8, 5.2, 5.0, 7.2, 4.5, 6.6, true, false, false)
	B.box("flags", Vector3(0.0, -foot * 0.5, 0.0), Vector3(5.6, foot, 9.2), 0.0, true, ["top"])
	B.box("wood_beam", Vector3(0.0, 4.2, 0.0), Vector3(11.6, 0.65, 5.6), 0.0, true)
	B.box("lime_white", Vector3(0.0, 5.2, 0.0), Vector3(11.2, 1.35, 5.2), 0.0, true)
	B.gable_roof("thatch", "paint_red", 0.0, 0.0, 5.88, 11.4, 5.4, 1.8, 0.45, 0.28)
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, 4.7), Vector2(0.0, 1.0), 4.6)

	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "apu qhawaq punku")))
	var panels: Array = [[pmat, Vector3(0.0, 4.85, 2.75), 3.0, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "PastureGate")


## Sealed stone tower-honey jar vault with carved plinths & amber-waxed stone storage jars
static func km_honey_store(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 15.0
	var d := 13.0
	var h := 3.6
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.5, d * 0.5 + 0.5)
	var y := span.y + 0.18
	var foot := y - span.x + 0.50
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.5, d + 0.5, w, d, true, true, false, "flags")
	B.wall_openings("lime_white", Vector2(-w * 0.5 + 0.35, d * 0.5 - 0.35), Vector2(w * 0.5 - 0.35, d * 0.5 - 0.35), 0.0, h, 0.55, [[w * 0.5 - 1.3, w * 0.5 + 1.3, 0.0, 2.5]])
	B.wall("ashlar", Vector2(-w * 0.5 + 0.35, -d * 0.5 + 0.35), Vector2(w * 0.5 - 0.35, -d * 0.5 + 0.35), 0.0, h, 0.55)
	for s: float in [-1.0, 1.0]:
		B.wall("ashlar", Vector2(s * (w * 0.5 - 0.35), -d * 0.5 + 0.55), Vector2(s * (w * 0.5 - 0.35), d * 0.5 - 0.55), 0.0, h, 0.55)
	B.gable_roof("thatch", "paint_red", 0.0, 0.0, h, w, d, 2.1, 0.45, 0.28)
	for ix: float in [-3.4, -1.6, 1.6, 3.4]:
		B.cone("km_honey_stone", ix, d * 0.5 + 1.2, 0.0, 1.05, 0.48, 0.34, 12, true, false, true)
		B.box("km_honey_seal", Vector3(ix, 1.08, d * 0.5 + 1.2), Vector3(0.56, 0.16, 0.56), 0.0, false)
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 2.4)

	var pmat := Plaques.qori_plaque_mat(str(rec.get("panel", "wayra miski")))
	var panels: Array = [[pmat, Vector3(0.0, 2.95, d * 0.5 + 0.05), 2.2, 0.0]]
	if into != null:
		_end(into, parent, rec, y, origin, panels)
		return null
	return B.commit(parent, mats, "HoneyStore")


## Downwind ragbark charcoal & bloomery smith yard with charcoal mounds & kiln domes
static func km_charcoal_yard(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 19.0
	var d := 16.0
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, w * 0.5 + 0.5, d * 0.5 + 0.5)
	var y := span.y + 0.16
	var foot := y - span.x + 0.50
	var B := _begin(into, rec, y, origin)

	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.6, d + 0.6, w, d, true, true, false, "flags")
	B.wall("drystone", Vector2(-w * 0.5 + 0.3, -d * 0.5 + 0.3), Vector2(w * 0.5 - 0.3, -d * 0.5 + 0.3), 0.0, 1.6, 0.45)
	for s: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.3), -d * 0.5 + 0.4), Vector2(s * (w * 0.5 - 0.3), d * 0.5 - 0.3), 0.0, 1.6, 0.45)
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.3), d * 0.5 - 0.3), Vector2(s * 2.4, d * 0.5 - 0.3), 0.0, 1.6, 0.45)
	# Twin beehive turf-sealed ragbark charcoal kilns + dark charcoal piles
	for kx: float in [-4.4, 4.4]:
		B.cone("drystone", kx, -2.2, 0.0, 2.7, 2.3, 0.65, 16, true, false, true)
		B.cone("km_charcoal", kx, 2.8, 0.0, 1.35, 1.75, 0.30, 12, true, false, true)
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 3.8)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "CharcoalYard")


## Guari wool & cochineal felt expedition muster tent
static func km_expedition_tent(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var role := str(rec.get("roleKind", "dwelling"))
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

	var canopy := "km_tent_crimson" if role in ["chief", "trade"] else "km_tent_wool"
	var trim := "km_tent_wool" if canopy == "km_tent_crimson" else "km_tent_crimson"
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.4, d + 0.4, w + 0.1, d + 0.1, true, true, false, "flags")
	for s: float in [-1.0, 1.0]:
		B.box("wood_beam", Vector3(s * (w * 0.5 - 0.22), h * 0.5, 0.0), Vector3(0.15, h, 0.15), 0.0, true)
	var eave_h := maxf(1.10, h * 0.42)
	B.box(canopy, Vector3(0.0, eave_h * 0.5, -d * 0.5 + 0.18), Vector3(w - 0.20, eave_h, 0.08), 0.0, true)
	for s: float in [-1.0, 1.0]:
		B.box(canopy, Vector3(s * (w * 0.5 - 0.18), eave_h * 0.5, 0.0), Vector3(0.08, eave_h, d - 0.32), 0.0, true)
	B.gable_roof(canopy, trim, 0.0, 0.0, eave_h, w - 0.16, d - 0.22, maxf(0.90, h - eave_h), 0.32, 0.26)
	if role in ["chief", "trade", "supply"]:
		B.box("km_honey_seal", Vector3(0.0, 0.36, d * 0.5 + 0.65), Vector3(0.95, 0.60, 0.60), 0.0, true)

	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.commit(parent, mats, "KmExpeditionTent")
