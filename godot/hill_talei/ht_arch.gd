extends RefCounted
## The Hill Talei's architecture (kits/hill-talei/PLAN.md section 4; biomes/ehighlands/PLAN-PLATEAU.md G2), drawn natively in
## Godot through krator/kbuild.gd on the kit's materials (hill_talei/ht_materials.gd). Each builder takes a record {x, z, yaw, ...}
## and the ground's height (a Callable (x, z) -> y) and returns the building's root, its floor on the highest ground under it,
## its footing past the lowest (godot/CLAUDE.md rule 2), meta "keep_out" for the flora.
##   baserri    the house: a broad two-storey drystone block under one long low gable of stone slabs, the byre door in the gable
##              front under its carved lintel (the house's name in the old hand, kscript_plaques; the sun-disc over it), the
##              stone bench by the door, the walled garden, the round threshing floor
##   nuraghe    the tower-steading: a truncated cone of cyclopean drystone, the passage through its foot, the corbelled tholos
##              chamber inside; ruined: the vault broken open, the courses fallen round it
##   txabola    the herders' summer hut: a corbelled round of stone slabs, its pen and its cheese-store
##   sanctuary  the ox-hide altar on its stepped base before an Etruscan temple on a podium: a deep porch of painted timber
##              columns, the cella, the low gable of painted boards with its open pediment
##   forge      the forge-house on its leat: the water wheel (turning: group "kspin"), the hearth's stack; the bloomery furnace on
##              the crest with its charcoal stacks and the ore heap
##   tombs      the painted cliffs: chamber tombs cut into the bedded sandstone, carved stepped doorways
##   circle     a stone circle at a fair's edge
## Interiors and furniture are the props session's (kits/hill-talei/PLAN.md section 6): the rooms are left empty and open.

const KBuild := preload("res://krator/kbuild.gd")
const Plaques := preload("res://krator/kscript_plaques.gd")
const KRand := preload("res://tests/rand/krand.gd")
const KMegalith := preload("res://krator/kmegalith.gd")

const WALL_PAINTS := ["drystone_teal", "drystone_red", "drystone_ochre", "drystone_cream"]
const FRIEZE_FOR := {
	"drystone_teal": "frieze_teal",
	"drystone_red": "frieze_red",
	"drystone_ochre": "frieze_ochre",
	"drystone_cream": "frieze_teal",
}

const HOUSE_NAMES := [
	"uintara", "aipastyara", "kultesprina", "plakuta", "lunerritxa",
	"uaiterruka", "tipfalia", "airunila", "uintipasa", "erretklifa",
	"xipfulta", "kutraka", "xepartata", "laitnina", "uripa",
]


static func _house_name(rec: Dictionary) -> String:
	if rec.has("name") and str(rec["name"]) != "":
		return str(rec["name"])
	var id_s := str(rec.get("id", "uintara"))
	var h := 2166136261
	for i in range(id_s.length()):
		h = int(((h ^ id_s.unicode_at(i)) * 16777619) & 0x7FFFFFFF)
	return HOUSE_NAMES[h % HOUSE_NAMES.size()]


static func _wall_mat(rec: Dictionary, mats: Dictionary) -> String:
	var p := str(rec.get("paint", ""))
	if p == "":
		var id_s := str(rec.get("id", "uintara"))
		var h := 2166136261
		for i in range(id_s.length()):
			h = int(((h ^ id_s.unicode_at(i)) * 16777619) & 0x7FFFFFFF)
		p = WALL_PAINTS[h % WALL_PAINTS.size()]
	elif not p.begins_with("drystone_"):
		p = "drystone_" + p
	return p if mats.has(p) else "drystone"


static func _frieze_mat(wmat: String, mats: Dictionary) -> String:
	var fk := str(FRIEZE_FOR.get(wmat, "frieze_teal"))
	return fk if mats.has(fk) else ""


static func _add_frieze_ring(B: KBuild, fk: String, hw: float, hd: float, y0: float, y1: float) -> void:
	if fk == "":
		return
	var o := 0.025
	var uw := maxf(1.0, (hw * 2.0) / 3.0)
	var ud := maxf(1.0, (hd * 2.0) / 3.0)
	# +x, -x, +z, -z perimeter spiral bands
	B.quad_uv(fk, Vector3(hw + o, y0, hd), Vector3(hw + o, y0, -hd), Vector3(hw + o, y1, -hd), Vector3(hw + o, y1, hd), Vector3.RIGHT, 0.0, ud)
	B.quad_uv(fk, Vector3(-hw - o, y0, -hd), Vector3(-hw - o, y0, hd), Vector3(-hw - o, y1, hd), Vector3(-hw - o, y1, -hd), Vector3.LEFT, 0.0, ud)
	B.quad_uv(fk, Vector3(-hw, y0, hd + o), Vector3(hw, y0, hd + o), Vector3(hw, y1, hd + o), Vector3(-hw, y1, hd + o), Vector3.BACK, 0.0, uw)
	B.quad_uv(fk, Vector3(hw, y0, -hd - o), Vector3(-hw, y0, -hd - o), Vector3(-hw, y1, -hd - o), Vector3(hw, y1, -hd - o), Vector3.FORWARD, 0.0, uw)


static func build(kind: String, rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	match kind:
		"baserri":
			return baserri(rec, mats, parent, ground)
		"nuraghe":
			return nuraghe(rec, mats, parent, ground)
		"txabola":
			return txabola(rec, mats, parent, ground)
		"sanctuary":
			return sanctuary(rec, mats, parent, ground)
		"forge":
			return forge(rec, mats, parent, ground)
		"tombs":
			return tombs(rec, mats, parent, ground)
		"circle":
			return circle(rec, mats, parent, ground)
		"council":
			return council(rec, mats, parent, ground)
		"shrine":
			return shrine(rec, mats, parent, ground)
		"store":
			return store(rec, mats, parent, ground)
		"fold":
			return fold(rec, mats, parent, ground)
		"threshing":
			return threshing(rec, mats, parent, ground)
		"stele":
			return stele(rec, mats, parent, ground)
		"megalith":
			return KMegalith.build(rec, mats, parent, ground)
		"wind_bloomery":
			return wind_bloomery(rec, mats, parent, ground)
		"gatehouse":
			return gatehouse(rec, mats, parent, ground)
		"fair_tent":
			return fair_tent(rec, mats, parent, ground)
	return null


static func draw_into(kind: String, rec: Dictionary, mats: Dictionary, chunk: Node3D, ground: Callable, B: KBuild, origin: Vector3) -> void:
	match kind:
		"baserri":
			baserri(rec, mats, chunk, ground, B, origin)
		"nuraghe":
			nuraghe(rec, mats, chunk, ground, B, origin)
		"txabola":
			txabola(rec, mats, chunk, ground, B, origin)
		"sanctuary":
			sanctuary(rec, mats, chunk, ground, B, origin)
		"forge":
			forge(rec, mats, chunk, ground, B, origin)
		"tombs":
			tombs(rec, mats, chunk, ground, B, origin)
		"circle":
			circle(rec, mats, chunk, ground, B, origin)
		"council":
			council(rec, mats, chunk, ground, B, origin)
		"shrine":
			shrine(rec, mats, chunk, ground, B, origin)
		"store":
			store(rec, mats, chunk, ground, B, origin)
		"fold":
			fold(rec, mats, chunk, ground, B, origin)
		"threshing":
			threshing(rec, mats, chunk, ground, B, origin)
		"stele":
			stele(rec, mats, chunk, ground, B, origin)
		"megalith":
			KMegalith.draw_into(rec, mats, chunk, ground, B, origin)
		"wind_bloomery":
			wind_bloomery(rec, mats, chunk, ground, B, origin)
		"gatehouse":
			gatehouse(rec, mats, chunk, ground, B, origin)
		"fair_tent":
			fair_tent(rec, mats, chunk, ground, B, origin)


static func _begin(into: KBuild, rec: Dictionary, y: float, origin: Vector3) -> KBuild:
	if into == null:
		return KBuild.new()
	into.push(Transform3D(Basis(Vector3.UP, float(rec.get("yaw", 0.0))), Vector3(float(rec.get("x", 0.0)), y, float(rec.get("z", 0.0))) - origin))
	return into


static func _end(into: KBuild, parent: Node3D, rec: Dictionary, y: float, origin: Vector3, extras: Array) -> void:
	var yaw := float(rec.get("yaw", 0.0))
	var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(float(rec.get("x", 0.0)), y, float(rec.get("z", 0.0))) - origin)
	for E: Array in extras:
		var etype := str(E[0])
		if etype == "panel":
			_panel(parent, E[1], xf * (E[2] as Vector3), float(E[3]), yaw + float(E[4]))
		elif etype == "node":
			var n: Node3D = E[1]
			n.position = xf * (E[2] as Vector3)
			n.rotation.y += yaw + float(E[3])
			parent.add_child(n)
	into.clear_uv_fn()
	into.pop()


static func _make_hero_uv_fn(wmat: String, rec: Dictionary, x0: float, x1: float, z0: float, z1: float, hero_y: float, hr: float, front_axis := "+x") -> Callable:
	var id_s := str(rec.get("id", "uintara"))
	var h := KRand.hash_ints(5381, [id_s.hash()])
	var u := func(idx: int) -> float: return KRand.unit(KRand.mix32(h + idx * 97))
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	var hx := (x1 - x0) * 0.5
	var hz := (z1 - z0) * 0.5
	var cap_x := 1.4 if hx >= hz else 0.5
	var cap_z := 1.4 if hz >= hx else 0.5
	var max_off_x := clampf(hx - hr * 1.92 - 0.3, 0.0, cap_x)
	var max_off_z := clampf(hz - hr * 1.92 - 0.3, 0.0, cap_z)
	var off_px := 0.0 if front_axis == "+x" else (float(u.call(1)) - 0.5) * 2.0 * max_off_z
	var off_nx := (float(u.call(2)) - 0.5) * 2.0 * max_off_z
	var off_pz := 0.0 if front_axis == "+z" else (float(u.call(3)) - 0.5) * 2.0 * max_off_x
	var off_nz := (float(u.call(4)) - 0.5) * 2.0 * max_off_x
	return func(key: String, p: Vector3, ctr: Vector3, n: Vector3) -> Vector2:
		if key != wmat or absf(n.y) > 0.25:
			return Vector2.ZERO
		if n.x > 0.7 and ctr.x > x1 - 0.35:
			return Vector2((p.z - (cz + off_px)) / hr, (p.y - hero_y) / hr) + Vector2(100.0, 100.0)
		if n.x < -0.7 and ctr.x < x0 + 0.35:
			return Vector2(-(p.z - (cz + off_nx)) / hr, (p.y - hero_y) / hr) + Vector2(100.0, 100.0)
		if n.z > 0.7 and ctr.z > z1 - 0.35:
			return Vector2(-(p.x - (cx + off_pz)) / hr, (p.y - hero_y) / hr) + Vector2(100.0, 100.0)
		if n.z < -0.7 and ctr.z < z0 + 0.35:
			return Vector2((p.x - (cx + off_nz)) / hr, (p.y - hero_y) / hr) + Vector2(100.0, 100.0)
		return Vector2.ZERO


static func _span(rec: Dictionary, ground: Callable, ox: float, oz: float, hx: float, hz: float) -> Vector2:
	var yaw := float(rec.get("yaw", 0.0))
	var c := Basis(Vector3.UP, yaw) * Vector3(ox, 0.0, oz)
	return KBuild.ground_span(ground, float(rec.get("x", 0.0)) + c.x, float(rec.get("z", 0.0)) + c.z, yaw, hx, hz)


## a plaque facing local +x (a gable-front lintel) or +z; its texture's aspect kept
static func _panel(parent: Node3D, mat: StandardMaterial3D, pos: Vector3, w: float, yaw: float) -> void:
	var tex: Texture2D = mat.albedo_texture
	var qm := QuadMesh.new()
	qm.size = Vector2(w, w * float(tex.get_height()) / maxf(1.0, float(tex.get_width())))
	var mi := MeshInstance3D.new()
	mi.name = "Plaque"
	mi.mesh = qm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("talei_plaque", true)
	parent.add_child(mi, true)


# ------------------------------------------------------------------------------------------------------------ the baserri
static func baserri(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var v := str(rec.get("v", "mid"))
	var L := float(rec.get("len", 11.0 if v == "small" else (17.0 if v == "lord" else 14.0)))
	var W := float(rec.get("w", 9.0 if v == "small" else (12.5 if v == "lord" else 11.0)))
	var h := 5.4 if v == "small" else (6.4 if v == "lord" else 6.0)
	var t := 0.65 if v == "small" else 0.7
	var has_yard := v != "small"
	var ox := 5.6 if has_yard else 0.6
	var oz := -1.9 if has_yard else 0.0
	var hx := (L * 0.5 + 6.5 if has_yard else L * 0.5 + 1.5)
	var hz := (W * 0.5 + 8.5 if has_yard else W * 0.5 + 1.2)
	var span := _span(rec, ground, ox, oz, hx, hz)
	var y := span.y + 0.2
	var foot := y - span.x + 0.5
	var B := _begin(into, rec, y, origin)
	var wm := _wall_mat(rec, mats)
	var fm := _frieze_mat(wm, mats)
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, L + 0.6, W + 0.6, L + 0.3, W + 0.3, true, true, false, "flags")
	var fx := L * 0.5 - t * 0.5
	var wu_off := 2.4 if v == "small" else 3.2
	var clear_h := h - 0.72
	var hero_r := minf(2.22, clear_h * 0.40)
	B.set_uv_fn(_make_hero_uv_fn(wm, rec, -L * 0.5, L * 0.5, -W * 0.5, W * 0.5, clear_h * 0.50, hero_r, "+x"))
	# the gable front: the byre door, two windows upstairs (painted pre-Indo-European stone patterns)
	B.wall_openings(wm, Vector2(fx, -W * 0.5), Vector2(fx, W * 0.5), 0.0, h, t,
		[[W * 0.5 - 1.3, W * 0.5 + 1.3, 0.0, 2.8], [W * 0.5 - wu_off, W * 0.5 - wu_off + 0.9, 3.6 if v == "small" else 4.0, 4.6 if v == "small" else 5.0],
		[W * 0.5 + wu_off - 0.9, W * 0.5 + wu_off, 3.6 if v == "small" else 4.0, 4.6 if v == "small" else 5.0]])
	B.wall_openings(wm, Vector2(-fx, -W * 0.5), Vector2(-fx, W * 0.5), 0.0, h, t, [[W * 0.5 - 0.4, W * 0.5 + 0.4, 3.8 if v == "small" else 4.1, 4.6 if v == "small" else 4.9]])
	for e: float in [-1.0, 1.0]:
		B.wall_openings(wm, Vector2(-L * 0.5 + t, e * (W * 0.5 - t * 0.5)), Vector2(L * 0.5 - t, e * (W * 0.5 - t * 0.5)), 0.0, h, t,
			[[2.6, 3.3, 1.2, 2.1], [5.4, 6.1, 3.6 if v == "small" else 4.0, 4.5 if v == "small" else 4.9]])
	B.clear_uv_fn()
	if v == "lord":
		for sx: float in [-L * 0.5 + 0.25, L * 0.5 - 0.25]:
			for sz: float in [-W * 0.5 + 0.25, W * 0.5 - 0.25]:
				B.box("ashlar", Vector3(sx, h * 0.5, sz), Vector3(0.65, h, 0.65), 0.0, false)
	# Painted spiral-and-meander eave frieze wrapping the house
	_add_frieze_ring(B, fm, L * 0.5, W * 0.5, h - 0.72, h - 0.10)
	# the lintel over the byre door: a long ashlar block, the house's name cut in it (the panel below), the sun-disc over it
	B.box("ashlar", Vector3(fx + 0.12, 3.15, 0.0), Vector3(t + 0.24, 0.7, 3.4), 0.0, true)
	var disc_y := h - 1.4
	B.push(Transform3D(Basis(Vector3(0, 0, 1), -PI * 0.5), Vector3(L * 0.5 + 0.0, disc_y, 0.0)))
	B.cone("ashlar", 0.0, 0.0, 0.0, 0.10, 0.48, 0.46, 20, true, false, false)
	B.cone("timber_red", 0.0, 0.0, 0.10, 0.16, 0.30, 0.26, 16, true, false, false)
	B.pop()
	for k in range(4):
		var a := PI * 0.25 + k * PI * 0.5
		B.box("ashlar", Vector3(L * 0.5 + 0.07, disc_y + sin(a) * 0.34, cos(a) * 0.34), Vector3(0.1, 0.07, 0.24), a, false)
	B.gable_roof("slab", wm, 0.0, 0.0, h, L, W, W * 0.27, 0.8, 0.3)
	# the bench by the door
	B.box("ashlar", Vector3(L * 0.5 + 0.3, 0.24, -2.2), Vector3(0.5, 0.48, 1.9), 0.0, true)
	if has_yard:
		var g0 := -W * 0.5 - 1.0
		var g1 := g0 - 8.5
		B.wall("drystone", Vector2(-L * 0.5, g1), Vector2(L * 0.5, g1), -foot, 1.2, 0.5)
		B.wall("drystone", Vector2(-L * 0.5, g1 + 0.25), Vector2(-L * 0.5, g0), -foot, 1.2, 0.5)
		B.wall_openings("drystone", Vector2(L * 0.5, g1 + 0.25), Vector2(L * 0.5, g0), -foot, 1.2, 0.5, [[3.2, 4.8, 0.0, 9.0]])
		B.cone("flags", L * 0.5 + 6.0, 6.5, -foot, 0.18, 4.7, 4.55, 28, true, false, true)
	B.door_ramp("flags", ground, rec, y, Vector2(L * 0.5 + 0.15, 0.0), Vector2(1.0, 0.0), 2.6)
	var pl_mat := Plaques.talei_plaque_mat(_house_name(rec))
	var pl_pos := Vector3(fx + 0.12 + (t + 0.24) * 0.5 + 0.015, 3.15, 0.0)
	if into != null:
		_end(into, parent, rec, y, origin, [["panel", pl_mat, pl_pos, 2.9, PI * 0.5]])
		return null
	var root := _finish(B, parent, mats, "TaleiBaserri", rec, y, hx, hz, ox, oz)
	_panel(root, pl_mat, pl_pos, 2.9, PI * 0.5)
	return root


# ------------------------------------------------------------------------------------------------------------ the nuraghe
static func nuraghe(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var ruined := bool(rec.get("ruined", false))
	var R0 := 7.2
	var R1 := 4.4
	var H := 13.5
	var span := _span(rec, ground, 0.0, 0.0, R0 + 1.0, R0 + 1.0)
	var y := span.y + 0.1
	var foot := y - span.x + 0.6
	var ro := func(yy: float) -> float: return R0 - (R0 - R1) * yy / H
	var ri := func(yy: float) -> float: return 2.8 - 2.0 * yy / 7.5
	var B := _begin(into, rec, y, origin)
	B.cone("flags", 0.0, 0.0, -foot, 0.0, R0 + 0.5, R0 + 0.3, 40, true, false, true)
	var n := 40
	var door := PI * 0.5           # the passage faces local +z
	var pa := 2.6                  # the passage's height: the foot's courses, the ceiling slabs over it at 2.4
	# the foot with a sector open for the passage; then the courses closing over the tholos; then the solid crown
	B.shell("cyclopean", 0.0, 0.0, 0.0, pa, R0, ro.call(pa), 2.8, ri.call(pa), n, door, 0.25, true, false)
	if not ruined:
		B.shell("cyclopean", 0.0, 0.0, pa, 7.5, ro.call(pa), ro.call(7.5), ri.call(pa), ri.call(7.5), n, 0.0, 0.0, true, true)
		# the crown over the tholos, solid; the corbels stepping out under the terrace, its parapet round the top
		B.cone("cyclopean", 0.0, 0.0, 7.5, H, ro.call(7.5), R1, n, false, true, true)
		B.cone("cyclopean", 0.0, 0.0, H - 0.9, H, R1 - 0.05, R1 + 0.7, n, true, true, true)
		B.shell("cyclopean", 0.0, 0.0, H, H + 1.1, R1 + 0.7, R1 + 0.7, R1 + 0.15, R1 + 0.15, n, 0.0, 0.0, true, true)
	else:
		# the broken top: the courses standing to different heights round the ring, eight stretches, seeded
		for k in range(8):
			var hk := KRand.hash_ints(7349, [k])
			var top := 3.6 + KRand.unit(hk) * 3.2
			var ac := TAU * (float(k) + 0.5) / 8.0
			B.shell("cyclopean", 0.0, 0.0, pa, top, ro.call(pa), ro.call(top), ri.call(pa), ri.call(top), n, ac + PI, PI - PI / 8.0 - 0.001, true, true)
	# THE PASSAGE: the open sector walled back to a straight corridor 1.3 m wide, its cheeks set in from the face (the portal's
	# reveal), slabs over it, the lintel stone proud of the face above
	var zo := sqrt(pow(ro.call(pa), 2.0) - 2.3 * 2.3)
	for e: float in [-1.0, 1.0]:
		B.box("cyclopean", Vector3(e * 1.475, pa * 0.5, (2.7 + zo) * 0.5), Vector3(1.65, pa, zo - 2.7), 0.0, true)
	B.box("cyclopean", Vector3(0.0, 2.4 + (pa - 2.4) * 0.5 + 0.01, (2.6 + zo) * 0.5), Vector3(4.6, pa - 2.4 + 0.02, zo - 2.6), 0.0, true, ["top"])
	B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, ro.call(pa + 0.3) - 0.35)))
	B.box("cyclopean", Vector3(0.0, pa + 0.3, 0.0), Vector3(3.2, 0.7, 1.0), 0.0, true)
	B.pop()
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, R0 + 0.3), Vector2(0.0, 1.0), 2.0)
	if ruined:
		# the fallen courses: heaps round the foot, seeded
		for k in range(9):
			var h := KRand.hash_ints(7351, [k])
			var a := KRand.unit(h) * TAU
			if absf(wrapf(a - door, -PI, PI)) < 0.5:
				continue
			var r := R0 + 0.8 + KRand.unit(KRand.mix32(h + 1)) * 2.4
			var s := 0.8 + KRand.unit(KRand.mix32(h + 2)) * 1.6
			B.cone("cyclopean", cos(a) * r, sin(a) * r, -0.4, s * 0.7, s * 1.3, s * 0.25, 7, true, false, true)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiNuraghe" + ("Ruin" if ruined else ""), rec, y, R0 + 1.0, R0 + 1.0)


# ------------------------------------------------------------------------------------------------------------ the summer hut
static func txabola(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var span := _span(rec, ground, 2.5, 0.0, 8.0, 5.5)
	var y := span.y + 0.1
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)
	B.cone("flags", 0.0, 0.0, -foot, 0.0, 2.9, 2.75, 20, true, false, true)
	# the corbelled round: a door's height of upright courses, then the courses stepping in to the cap stone
	B.shell("slab", 0.0, 0.0, 0.0, 1.95, 2.6, 2.05, 1.9, 1.15, 20, PI * 0.5, 0.33, true, false)
	B.shell("slab", 0.0, 0.0, 1.95, 3.0, 2.05, 1.3, 1.15, 0.5, 20, 0.0, 0.0, true, true)
	B.cone("slab", 0.0, 0.0, 3.0, 3.45, 1.35, 0.3, 20, true, true, true)
	B.box("slab", Vector3(0.0, 2.07, 2.0), Vector3(1.6, 0.24, 1.3), 0.0, false)    # the door's lintel slab
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, 2.9), Vector2(0.0, 1.0), 1.3)
	# the pen, a ring of drystone east of the hut, its gate to the south
	B.shell("drystone", 6.0, 0.0, -foot, 1.1, 4.25, 4.15, 3.8, 3.7, 32, PI * 0.5, 0.18, true, true)
	# the cheese-store: a little slab-roofed cell
	B.box("drystone", Vector3(-3.4, (1.5 - foot) * 0.5, 1.2), Vector3(2.0, 1.5 + foot, 1.6), 0.0, true)
	B.box("slab", Vector3(-3.4, 1.6, 1.2), Vector3(2.4, 0.2, 2.0), 0.0, true)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiTxabola", rec, y, 10.5, 5.5)


# ------------------------------------------------------------------------------------------------------------ the sanctuary
static func sanctuary(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var PW := 13.0
	var PD := 19.0
	var ph := 1.6
	var oz := 5.0
	var hx := PW * 0.5 + 1.0
	var hz := 15.0
	var span := _span(rec, ground, 0.0, oz, hx, hz)
	var y := span.y + 0.1
	var foot := y - span.x + 0.5
	var B := _begin(into, rec, y, origin)
	# the podium and its front stair, as many treads as reach the ground at its foot (drawn; the walker on one wedge over them)
	B.frustum("ashlar", 0.0, 0.0, -foot, ph, PW + 0.3, PD + 0.3, PW, PD, true, true, false, "flags")
	var gs := 0.0
	var nst := 8
	for _i in range(3):
		gs = minf(0.0, _span(rec, ground, 0.0, PD * 0.5 + nst * 0.38 + 0.4, 3.2, 0.4).x - y)
		nst = maxi(8, ceili((ph - gs) / 0.2))
	var sr := (ph - gs) / float(nst)
	for i in range(nst):
		var top := ph - i * sr
		var zc := PD * 0.5 + 0.19 + i * 0.38
		B.box("ashlar", Vector3(0.0, (top - foot) * 0.5, zc), Vector3(6.4, top + foot, 0.38), 0.0, false)
	var sf := PD * 0.5 + nst * 0.38
	B.ramp_shape(Vector3(0.0, gs, sf + 0.2), Vector3(0.0, ph, PD * 0.5 - 0.1), 6.4, -foot)
	# the cella at the back, its door to the porch
	var b := ph
	var ch := 5.0
	var t := 0.6
	var cz0 := -PD * 0.5 + 0.5
	var cz1 := -1.0
	var swm := "drystone_red" if mats.has("drystone_red") else "drystone"
	var hr_s := minf(2.05, ch * 0.41)
	B.set_uv_fn(_make_hero_uv_fn(swm, rec, -5.5, 5.5, cz0, cz1, b + ch * 0.50, hr_s, "+z"))
	B.wall_openings(swm, Vector2(-5.5, cz1 - t * 0.5), Vector2(5.5, cz1 - t * 0.5), b, b + ch, t, [[4.4, 6.6, 0.0, 3.2]])
	B.wall(swm, Vector2(-5.5, cz0 + t * 0.5), Vector2(5.5, cz0 + t * 0.5), b, b + ch, t)
	for e: float in [-1.0, 1.0]:
		B.wall(swm, Vector2(e * (5.5 - t * 0.5), cz0 + t), Vector2(e * (5.5 - t * 0.5), cz1 - t), b, b + ch, t)
	B.clear_uv_fn()
	B.box("timber_red", Vector3(0.0, b + 2.95 + 0.15, cz1 - t * 0.5), Vector3(2.8, 0.3, t + 0.1), 0.0, false)
	# the deep porch: two rows of four painted columns on stone bases, their capitals, the beams over them
	var top_y := b + ch
	for zr: float in [PD * 0.5 - 0.9, PD * 0.5 - 5.1]:
		for xc: float in [-4.5, -1.5, 1.5, 4.5]:
			B.box("ashlar", Vector3(xc, b + 0.15, zr), Vector3(0.9, 0.3, 0.9), 0.0, true)
			B.cone("timber_red", xc, zr, b + 0.3, top_y - 0.3, 0.36, 0.29, 14, false, false, true)
			B.box("timber_black", Vector3(xc, top_y - 0.15, zr), Vector3(0.95, 0.3, 0.95), 0.0, false)
		B.box("timber_red", Vector3(0.0, top_y + 0.2, zr), Vector3(PW - 1.4, 0.4, 0.55), 0.0, false)
	# the wall plates on the cella, the side beams the length of the porch
	for e: float in [-1.0, 1.0]:
		B.box("timber_red", Vector3(e * 5.2, top_y + 0.2, 0.0), Vector3(0.5, 0.4, PD - 1.0), 0.0, false)
	B.box("timber_red", Vector3(0.0, top_y + 0.2, cz0 + t * 0.5), Vector3(11.0, 0.4, 0.6), 0.0, false)
	# the roof: a low gable of painted boards along the temple (its ridge along z), the pediment's boards black
	B.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
	B.gable_roof("timber_red", "timber_black", 0.0, 0.0, top_y + 0.4, PD - 0.2, PW - 0.6, 2.0, 1.2, 0.3)
	B.pop()
	# the ox-hide altar before the stair on its own ground, on a two-stepped base: pale stone, its top the red stone (Cancho
	# Roano's was lime-washed clay with a red border)
	var az := sf + 4.7
	var ga := _span(rec, ground, 0.0, az, 3.1, 2.4)
	var ay := ga.y + 0.05 - y
	B.frustum("ashlar", 0.0, az, ga.x - y - 0.4, ay + 0.4, 6.2, 4.8, 6.0, 4.6, true, true, false, "ashlar")
	B.frustum("ashlar", 0.0, az, ay + 0.4, ay + 0.8, 5.0, 3.8, 4.8, 3.6, true, true, false, "ashlar")
	var hide := [Vector2(-1.8, -1.4), Vector2(-1.3, -1.0), Vector2(0.0, -1.1), Vector2(1.3, -1.0), Vector2(1.8, -1.4), Vector2(1.5, -0.7),
		Vector2(1.45, 0.0), Vector2(1.5, 0.7), Vector2(1.8, 1.4), Vector2(1.3, 1.0), Vector2(0.0, 1.1), Vector2(-1.3, 1.0), Vector2(-1.8, 1.4),
		Vector2(-1.5, 0.7), Vector2(-1.45, 0.0), Vector2(-1.5, -0.7)]
	B.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, az)))
	B.prism("ashlar", hide, ay + 0.8, ay + 1.7, true, "tombrock")
	B.pop()
	oz = (az + 2.6 - PD * 0.5 - 0.5) * 0.5
	hz = (az + 2.6 + PD * 0.5 + 0.5) * 0.5
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	var root := _finish(B, parent, mats, "TaleiSanctuary", rec, y, hx, hz, 0.0, oz)
	root.set_meta("walk", [Vector2(5.5, sf + 3.0), Vector2(0.0, sf + 0.8), Vector2(0.0, PD * 0.5 - 1.0), Vector2(0.0, -1.0 - 0.9), Vector2(0.0, -5.0)])
	return root


## place with the keep-out box's centre offset (local ox, oz) from the record's point: a plot that reaches out on one side
static func _finish(B: RefCounted, parent: Node3D, mats: Dictionary, name: String, rec: Dictionary, y: float, hx: float, hz: float, ox: float, oz: float) -> Node3D:
	var root: Node3D = B.call("place", parent, mats, name, rec, y, hx, hz)
	var yaw := float(rec.get("yaw", 0.0))
	var c := Basis(Vector3.UP, yaw) * Vector3(ox, 0.0, oz)
	root.set_meta("keep_out", [float(rec.get("x", 0.0)) + c.x, float(rec.get("z", 0.0)) + c.z, hx, hz, yaw])
	return root


# ------------------------------------------------------------------------------------------------------------ the forge
static func forge(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var L := 9.0
	var W := 7.0
	var h := 3.2
	var t := 0.65
	# the house and its leat on one footing; the bloomery's yard on its own ground (each piece seated where it stands)
	var span := _span(rec, ground, 1.0, 0.0, 6.5, 6.5)
	var y := span.y + 0.25
	var foot := y - span.x + 1.0
	var B := _begin(into, rec, y, origin)
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, L + 0.5, W + 0.5, L + 0.2, W + 0.2, true, true, false, "flags")
	B.wall_openings("drystone", Vector2(-L * 0.5, W * 0.5 - t * 0.5), Vector2(L * 0.5, W * 0.5 - t * 0.5), 0.0, h, t, [[2.2, 4.2, 0.0, 2.5]])
	B.wall("drystone", Vector2(-L * 0.5, -W * 0.5 + t * 0.5), Vector2(L * 0.5, -W * 0.5 + t * 0.5), 0.0, h, t)
	for e: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(e * (L * 0.5 - t * 0.5), -W * 0.5 + t), Vector2(e * (L * 0.5 - t * 0.5), W * 0.5 - t), 0.0, h, t)
	B.box("beam", Vector3(-L * 0.5 + 3.2, 2.62, W * 0.5 - t * 0.5), Vector3(2.6, 0.24, t + 0.08), 0.0, false)
	var ry: float = B.gable_roof("slab", "drystone", 0.0, 0.0, h, L, W, W * 0.3, 0.6, 0.28)
	# the hearth's stack through the back of the roof, standing on the back wall
	B.box("drystone", Vector3(-L * 0.5 + 1.6, (ry + 1.0) * 0.5, -W * 0.5 + 0.7), Vector3(1.2, ry + 1.0, 1.2), 0.0, true)
	# the leat past the east gable (the wheel's water: the stream's, led along the contour) and the wheel turning in it
	var lx := L * 0.5 + 1.1
	var wl := -0.75
	B.box("drystone", Vector3(lx, -foot * 0.5 - 0.6, 0.0), Vector3(2.4, foot - 0.4, 12.0), 0.0, true, ["top"])
	B.box("drystone", Vector3(lx, wl - 0.55, 0.0), Vector3(1.4, 0.3, 12.0), 0.0, true)
	for e: float in [-1.0, 1.0]:
		B.box("drystone", Vector3(lx + e * 0.95, (wl - 0.7 + 0.15) * 0.5, 0.0), Vector3(0.5, 0.85, 12.0), 0.0, true)
	B.box("beam", Vector3(L * 0.5 + 0.55, 1.2, 0.0), Vector3(1.3, 0.24, 0.24), 0.0, false)    # the axle through the wall
	# THE BLOOMERY on its own ground, a few paces off (the crest's furnaces stand in the wind): the stone stack with its mouth,
	# the charcoal stacks, the ore heap
	var bx := -L * 0.5 - 6.5
	var bz := 4.0
	var by := _span(rec, ground, bx, bz, 1.6, 1.6).x - y
	B.shell("drystone", bx, bz, by - 0.4, by + 0.9, 1.5, 1.32, 0.5, 0.47, 16, PI * 0.5, 0.25, true, false)
	B.shell("drystone", bx, bz, by + 0.9, by + 3.4, 1.32, 0.8, 0.47, 0.35, 16, 0.0, 0.0, true, true)
	for hp: Array in [["timber_black", 3.2, -1.0, 1.6, 1.9, 0.35, 12], ["timber_black", 1.0, 3.4, 1.3, 1.4, 0.3, 12], ["tombrock", -2.6, 2.2, 1.2, 1.5, 0.25, 9]]:
		var hxp: float = bx + float(hp[1])
		var hzp: float = bz + float(hp[2])
		var hy := _span(rec, ground, hxp, hzp, float(hp[4]), float(hp[4])).x - y
		B.cone(hp[0], hxp, hzp, hy - 0.3, hy + float(hp[3]) - 0.3, float(hp[4]), float(hp[5]), int(hp[6]), true, false, true)
	B.door_ramp("flags", ground, rec, y, Vector2(-L * 0.5 + 3.2, W * 0.5 + 0.1), Vector2(0.0, 1.0), 2.0)
	var water := MeshInstance3D.new()
	water.name = "Leat"
	var pm := PlaneMesh.new()
	pm.size = Vector2(1.38, 11.95)
	water.mesh = pm
	water.material_override = mats.get("water")
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wheel_node := _wheel(mats, Vector3.ZERO)
	if into != null:
		_end(into, parent, rec, y, origin, [["node", water, Vector3(lx, wl, 0.0), 0.0], ["node", wheel_node, Vector3(lx, 1.2, 0.0), 0.0]])
		return null
	var root := _finish(B, parent, mats, "TaleiForge", rec, y, 11.5, 7.9, -4.2, 1.4)
	water.position = Vector3(lx, wl, 0.0)
	root.add_child(water)
	wheel_node.position = Vector3(lx, 1.2, 0.0)
	root.add_child(wheel_node)
	return root


## the undershot wheel: 2.0 m radius, its axle along local x, its paddles dipping into the leat; turns about x (group kspin)
static func _wheel(mats: Dictionary, hub: Vector3) -> Node3D:
	var B := KBuild.new()
	var r := 1.75
	var n := 16
	var chord := 2.0 * r * sin(PI / n) + 0.04
	for i in range(n):
		var a := TAU * float(i) / float(n)
		B.push(Transform3D(Basis(Vector3.RIGHT, a), Vector3.ZERO))
		for s: float in [-0.3, 0.3]:
			B.box("beam", Vector3(s, r, 0.0), Vector3(0.12, 0.16, chord), 0.0, false)
		B.box("beam", Vector3(0.0, r + 0.22, 0.0), Vector3(0.74, 0.46, 0.07), 0.0, false)
		if i % 2 == 0:
			B.box("beam", Vector3(0.0, r * 0.5, 0.0), Vector3(0.12, r, 0.12), 0.0, false)
		B.pop()
	B.box("beam", Vector3.ZERO, Vector3(0.9, 0.42, 0.42), 0.0, false)
	var holder := Node3D.new()
	holder.name = "WheelPivot"
	holder.position = hub
	var w := B.commit(holder, mats, "Wheel")
	w.add_to_group("kspin")
	w.set_meta("spin_axis", Vector3.RIGHT)
	w.set_meta("spin", -0.85)
	return holder


# ------------------------------------------------------------------------------------------------------------ the tombs
static func tombs(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var BW := 26.0
	var BD := 10.0
	var BH := 9.0
	var span := _span(rec, ground, 0.0, 0.0, BW * 0.5, BD * 0.5)
	var y := span.y + 0.05
	var foot := y - span.x + 0.5
	var zf := BD * 0.5
	var cd := 4.2
	var cw := 3.6
	var chh := 2.6
	var doors := [-7.5, 0.0, 7.5]
	var B := _begin(into, rec, y, origin)
	B.box("tombrock", Vector3(0.0, -foot * 0.5, 0.0), Vector3(BW, foot, BD), 0.0, true)
	# the back of the rock behind the chambers
	var zb := zf - 1.0 - cd
	B.box("tombrock", Vector3(0.0, BH * 0.5, (-BD * 0.5 + zb) * 0.5), Vector3(BW, BH, zb + BD * 0.5), 0.0, true)
	# the piers between the chambers and the rock over them
	var edges := [-BW * 0.5]
	for c: float in doors:
		edges.append(c - cw * 0.5)
		edges.append(c + cw * 0.5)
	edges.append(BW * 0.5)
	for i in range(0, edges.size(), 2):
		var x0: float = edges[i]
		var x1: float = edges[i + 1]
		B.box("tombrock", Vector3((x0 + x1) * 0.5, BH * 0.5, (zb + zf - 1.0) * 0.5), Vector3(x1 - x0, BH, zf - 1.0 - zb), 0.0, true)
	for c: float in doors:
		B.box("tombrock", Vector3(c, (chh + BH) * 0.5, (zb + zf - 1.0) * 0.5), Vector3(cw, BH - chh, zf - 1.0 - zb), 0.0, true)
	# the cut face with its doorways
	var ops: Array = []
	for c: float in doors:
		ops.append([c + BW * 0.5 - 0.7, c + BW * 0.5 + 0.7, 0.0, 2.2])
	B.wall_openings("tombrock", Vector2(-BW * 0.5, zf - 0.5), Vector2(BW * 0.5, zf - 0.5), 0.0, BH, 1.0, ops)
	# the carved doorways: two stepped frames round each, the outer one with a raised crown
	for c: float in doors:
		for f: Array in [[0.3, 0.12, 0.0], [0.62, 0.06, 0.35]]:
			var o: float = f[0]
			var pr: float = f[1]
			var crown: float = f[2]
			var zz := zf + pr * 0.5
			B.box("ashlar", Vector3(c - 0.7 - o * 0.5, 1.1 + o * 0.5, zz), Vector3(o, 2.2 + o, pr), 0.0, false)
			B.box("ashlar", Vector3(c + 0.7 + o * 0.5, 1.1 + o * 0.5, zz), Vector3(o, 2.2 + o, pr), 0.0, false)
			B.box("ashlar", Vector3(c, 2.2 + o * 0.5 + crown * 0.5, zz), Vector3(1.4 + 2.0 * o, o + crown, pr), 0.0, false)
	# the rock's own skyline over the cut: weathered masses, seeded
	for k in range(5):
		var hk := KRand.hash_ints(4411, [k])
		var cx := lerpf(-BW * 0.5 + 3.0, BW * 0.5 - 3.0, float(k) / 4.0) + (KRand.unit(hk) - 0.5) * 3.0
		var wv := 5.0 + KRand.unit(KRand.mix32(hk + 1)) * 4.0
		var hv := 1.2 + KRand.unit(KRand.mix32(hk + 2)) * 2.4
		B.frustum("tombrock", cx, -0.8, BH - 0.2, BH + hv, wv, BD - 1.6, wv * 0.55, (BD - 1.6) * 0.5, true, true)
	for e: float in [-1.0, 1.0]:
		B.frustum("tombrock", e * (BW * 0.5 + 2.0), 0.0, -foot, BH * 0.7, 5.0, BD, 1.2, BD * 0.6, true, true)
	# the hill the tombs are cut into: the rock falling away behind the crest to the ground (its slope ground-seated at the back)
	var gbs := _span(rec, ground, 0.0, -BD * 0.5 - 9.0, BW * 0.5 + 2.0, 9.0)
	var gb := _span(rec, ground, 0.0, -BD * 0.5 - 18.0, BW * 0.5 + 2.0, 0.5).x - y
	B.ramp_solid("tombrock", Vector3(0.0, minf(gb, 0.0) - 0.2, -BD * 0.5 - 18.0), Vector3(0.0, BH, -BD * 0.5 + 0.01), BW + 4.0, minf(-foot, gbs.x - y - 0.5))
	for c: float in doors:
		B.door_ramp("tombrock", ground, rec, y, Vector2(c, zf + 0.02), Vector2(0.0, 1.0), 1.4)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _finish(B, parent, mats, "TaleiTombs", rec, y, BW * 0.5 + 4.5, BD * 0.5 + 10.0, 0.0, -9.0)


# ------------------------------------------------------------------------------------------------------------ the circle
static func circle(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var r := float(rec.get("r", 8.0))
	var n := int(rec.get("n", 13))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var y := float(ground.call(x, z))
	var B := _begin(into, rec, y, origin)
	for k in range(n):
		var hk := KRand.hash_ints(9127, [k])
		var a := TAU * float(k) / float(n) + (KRand.unit(hk) - 0.5) * 0.12
		var lp := Vector3(cos(a) * r, 0.0, sin(a) * r)
		var wp := Basis(Vector3.UP, yaw) * lp
		var gy := float(ground.call(x + wp.x, z + wp.z)) - y
		var hh := 1.6 + KRand.unit(KRand.mix32(hk + 1)) * 1.2
		var tilt := (KRand.unit(KRand.mix32(hk + 2)) - 0.5) * 0.14
		B.push(Transform3D(Basis(Vector3.UP, -a + PI * 0.5) * Basis(Vector3.RIGHT, tilt), lp + Vector3(0.0, gy, 0.0)))
		B.box("cyclopean", Vector3(0.0, hh * 0.5 - 0.45, 0.0), Vector3(0.9 + KRand.unit(KRand.mix32(hk + 3)) * 0.5, hh + 0.9, 0.45), 0.0, true)
		B.pop()
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiCircle", rec, y, r + 1.0, r + 1.0)


# ------------------------------------------------------------------------------------------------------------ the council hall (Lurta & house-heads)
static func council(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := float(rec.get("w", 12.0))
	var d := float(rec.get("d", 10.0))
	var porch := 3.4
	var h := 4.2
	var t := 0.65
	var span := _span(rec, ground, 0.0, porch * 0.5, w * 0.5 + 1.0, (d + porch) * 0.5 + 1.5)
	var y := span.y + 0.25
	var foot := y - span.x + 0.5
	var B := _begin(into, rec, y, origin)
	var cwm := "drystone_teal" if mats.has("drystone_teal") else "drystone"
	var cfm := _frieze_mat(cwm, mats)
	B.frustum("ashlar", 0.0, porch * 0.5, -foot, 0.0, w + 0.8, d + porch + 0.8, w + 0.4, d + porch + 0.4, true, true, false, "flags")
	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + porch + 0.25), Vector2(0.0, 1.0), 2.4)
	var clear_ch := h - 0.72
	var hr_c := minf(2.10, clear_ch * 0.42)
	B.set_uv_fn(_make_hero_uv_fn(cwm, rec, -w * 0.5, w * 0.5, -d * 0.5, d * 0.5, clear_ch * 0.50, hr_c, "+z"))
	B.wall_openings(cwm, Vector2(-w * 0.5, d * 0.5 - t * 0.5), Vector2(w * 0.5, d * 0.5 - t * 0.5), 0.0, h, t, [[w * 0.5 - 1.1, w * 0.5 + 1.1, 0.0, 2.7]])
	B.wall(cwm, Vector2(-w * 0.5, -d * 0.5 + t * 0.5), Vector2(w * 0.5, -d * 0.5 + t * 0.5), 0.0, h, t)
	for e: float in [-1.0, 1.0]:
		B.wall_openings(cwm, Vector2(e * (w * 0.5 - t * 0.5), -d * 0.5 + t), Vector2(e * (w * 0.5 - t * 0.5), d * 0.5 - t), 0.0, h, t,
			[[2.5, 3.6, 1.5, 2.6], [6.2, 7.3, 1.5, 2.6]])
	B.clear_uv_fn()
	_add_frieze_ring(B, cfm, w * 0.5, d * 0.5, h - 0.72, h - 0.08)
	B.box("timber_red", Vector3(0.0, 2.85, d * 0.5 - t * 0.5), Vector3(3.0, 0.32, t + 0.14), 0.0, false)
	var pz := d * 0.5 + porch - 0.45
	for i in range(4):
		var px := lerpf(-w * 0.5 + 0.8, w * 0.5 - 0.8, float(i) / 3.0)
		B.box("ashlar", Vector3(px, 0.15, pz), Vector3(0.7, 0.3, 0.7), 0.0, true)
		B.cone("timber_red", px, pz, 0.3, h - 0.25, 0.24, 0.20, 12, false, false, true)
		B.box("timber_black", Vector3(px, h - 0.12, pz), Vector3(0.7, 0.24, 0.7), 0.0, false)
	B.box("timber_red", Vector3(0.0, h + 0.16, pz), Vector3(w + 0.4, 0.34, 0.45), 0.0, false)
	B.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.0, 0.0, porch * 0.5)))
	B.gable_roof("slab", "timber_black", 0.0, 0.0, h + 0.25, d + porch, w, w * 0.22, 0.8, 0.28)
	B.pop()
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return _finish(B, parent, mats, "TaleiCouncil", rec, y, w * 0.5 + 1.0, (d + porch) * 0.5 + 1.2, 0.0, porch * 0.5)


# ------------------------------------------------------------------------------------------------------------ the wayside shrine (Meri & the Sun)
static func shrine(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := 6.4
	var d := 7.6
	var h := 3.4
	var span := _span(rec, ground, 0.0, 0.0, w * 0.5 + 1.0, d * 0.5 + 1.4)
	var y := span.y + 0.15
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)
	B.frustum("ashlar", 0.0, 0.0, -foot, 0.5, w + 0.6, d + 0.6, w, d, true, true, false, "flags")
	B.door_ramp("ashlar", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 1.8)
	B.wall("drystone", Vector2(-2.6, -3.1), Vector2(2.6, -3.1), 0.5, 0.5 + h, 0.55)
	for e: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(e * 2.35, -2.85), Vector2(e * 2.35, 0.2), 0.5, 0.5 + h, 0.5)
	for cx: float in [-2.2, 2.2]:
		B.cone("timber_red", cx, 2.8, 0.5, 0.5 + h - 0.1, 0.24, 0.20, 12, true, false, true)
	B.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
	B.gable_roof("timber_red", "timber_black", 0.0, 0.0, 0.5 + h, d, w + 0.2, 1.3, 0.6, 0.24)
	B.pop()
	B.box("tombrock", Vector3(0.0, 0.95, 1.4), Vector3(1.6, 0.9, 1.1), 0.0, true)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiShrine", rec, y, w * 0.5 + 0.8, d * 0.5 + 1.0)


# ------------------------------------------------------------------------------------------------------------ the storehouse (iron & grain)
static func store(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := float(rec.get("w", 5.8))
	var d := float(rec.get("d", 4.8))
	var h := 2.7
	var t := 0.55
	var span := _span(rec, ground, 0.0, 0.0, w * 0.5 + 0.8, d * 0.5 + 1.0)
	var y := span.y + 0.15
	var foot := y - span.x + 0.45
	var B := _begin(into, rec, y, origin)
	var stwm := _wall_mat(rec, mats)
	var hr_st := minf(1.10, h * 0.40)
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.4, d + 0.4, w + 0.2, d + 0.2, true, true, false, "flags")
	B.set_uv_fn(_make_hero_uv_fn(stwm, rec, -w * 0.5, w * 0.5, -d * 0.5, d * 0.5, h * 0.50, hr_st, "+z"))
	B.wall_openings(stwm, Vector2(-w * 0.5, d * 0.5 - t * 0.5), Vector2(w * 0.5, d * 0.5 - t * 0.5), 0.0, h, t, [[w * 0.5 - 0.65, w * 0.5 + 0.65, 0.0, 2.05]])
	B.wall(stwm, Vector2(-w * 0.5, -d * 0.5 + t * 0.5), Vector2(w * 0.5, -d * 0.5 + t * 0.5), 0.0, h, t)
	for e: float in [-1.0, 1.0]:
		B.wall(stwm, Vector2(e * (w * 0.5 - t * 0.5), -d * 0.5 + t), Vector2(e * (w * 0.5 - t * 0.5), d * 0.5 - t), 0.0, h, t)
	B.clear_uv_fn()
	B.box("beam", Vector3(0.0, 2.18, d * 0.5 - t * 0.5), Vector3(1.8, 0.24, t + 0.08), 0.0, false)
	B.gable_roof("slab", stwm, 0.0, 0.0, h, w, d, d * 0.28, 0.5, 0.24)
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, d * 0.5 + 0.15), Vector2(0.0, 1.0), 1.4)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiStore", rec, y, w * 0.5 + 0.6, d * 0.5 + 0.8)


# ------------------------------------------------------------------------------------------------------------ the sheep & goat fold
static func fold(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := float(rec.get("w", 12.0))
	var d := float(rec.get("d", 10.0))
	var t := 0.55
	var h := 1.25
	var span := _span(rec, ground, 0.0, 0.0, w * 0.5 + 0.6, d * 0.5 + 0.6)
	var y := span.y + 0.1
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)
	B.wall_openings("drystone", Vector2(-w * 0.5, d * 0.5 - t * 0.5), Vector2(w * 0.5, d * 0.5 - t * 0.5), -foot, h, t, [[w * 0.5 - 1.1, w * 0.5 + 1.1, 0.0, h + 1.0]])
	B.wall("drystone", Vector2(-w * 0.5, -d * 0.5 + t * 0.5), Vector2(w * 0.5, -d * 0.5 + t * 0.5), -foot, h, t)
	for e: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(e * (w * 0.5 - t * 0.5), -d * 0.5 + t), Vector2(e * (w * 0.5 - t * 0.5), d * 0.5 - t), -foot, h, t)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiFold", rec, y, w * 0.5 + 0.4, d * 0.5 + 0.4)


# ------------------------------------------------------------------------------------------------------------ the threshing floor
static func threshing(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var r := float(rec.get("r", 4.8))
	var span := _span(rec, ground, 0.0, 0.0, r + 0.8, r + 0.8)
	var y := span.y + 0.12
	var foot := y - span.x + 0.4
	var B := _begin(into, rec, y, origin)
	B.cone("flags", 0.0, 0.0, -foot, 0.12, r + 0.3, r, 24, true, false, true)
	B.shell("drystone", 0.0, 0.0, 0.1, 0.48, r + 0.2, r + 0.15, r - 0.25, r - 0.25, 24, PI * 0.5, 0.28, true, true)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiThreshing", rec, y, r + 0.5, r + 0.5)


# ------------------------------------------------------------------------------------------------------------ the warrior stele (Uriurestuna)
static func stele(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var y := float(ground.call(x, z))
	var B := _begin(into, rec, y, origin)
	B.frustum("ashlar", 0.0, 0.0, -0.6, 0.35, 2.2, 1.4, 1.9, 1.1, true, true, false, "ashlar")
	B.box("tombrock", Vector3(0.0, 1.55, 0.0), Vector3(1.15, 2.4, 0.38), 0.0, true)
	# carved shield boss & spear rib on +z face
	B.push(Transform3D(Basis(Vector3(1, 0, 0), PI * 0.5), Vector3(0.0, 1.65, 0.19)))
	B.cone("ashlar", 0.0, 0.0, 0.0, 0.08, 0.36, 0.32, 16, true, false, false)
	B.pop()
	B.box("ashlar", Vector3(-0.34, 1.55, 0.21), Vector3(0.07, 1.6, 0.06), 0.0, false)
	var pl_mat := Plaques.talei_plaque_mat(_house_name(rec))
	var pl_pos := Vector3(0.0, 0.72, 0.21)
	if into != null:
		_end(into, parent, rec, y, origin, [["panel", pl_mat, pl_pos, 0.9, 0.0]])
		return null
	var root := B.place(parent, mats, "TaleiStele", rec, y, 1.5, 1.2)
	_panel(root, pl_mat, pl_pos, 0.9, 0.0)
	var _unused := yaw
	return root


# ------------------------------------------------------------------------------------------------------------ the crest wind-bloomery
static func wind_bloomery(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var w := float(rec.get("w", 16.0))
	var d := float(rec.get("d", 14.0))
	var span := _span(rec, ground, 0.0, 0.0, w * 0.5 + 0.8, d * 0.5 + 0.8)
	var y := span.y + 0.18
	var foot := y - span.x + 0.55
	var B := _begin(into, rec, y, origin)
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.6, d + 0.6, w, d, true, true, false, "flags")
	# Windbreak drystone wall behind the twin shaft bloomeries (-Z) & dark slag apron in front (+Z)
	B.wall("cyclopean", Vector2(-w * 0.5 + 0.4, -d * 0.5 + 0.4), Vector2(w * 0.5 - 0.4, -d * 0.5 + 0.4), 0.0, 2.6, 0.65)
	for s: float in [-1.0, 1.0]:
		B.wall("drystone", Vector2(s * (w * 0.5 - 0.4), -d * 0.5 + 0.5), Vector2(s * (w * 0.5 - 0.4), 1.8), 0.0, 2.0, 0.55)
	# Twin wind-drafted crest shaft furnaces
	for sx: float in [-3.4, 3.4]:
		B.shell("drystone", sx, -1.8, 0.0, 1.0, 1.45, 1.28, 0.52, 0.48, 16, PI * 0.5, 0.28, true, false)
		B.shell("drystone", sx, -1.8, 1.0, 3.6, 1.28, 0.78, 0.48, 0.34, 16, 0.0, 0.0, true, true)
		B.cone("timber_black", sx * 1.15, 3.1, 0.0, 1.25, 1.45, 0.30, 12, true, false, true)
	# Ore-crushing slab pad, dark slag heap & red iron-ore mound
	B.box("slab", Vector3(0.0, 0.25, 1.6), Vector3(3.2, 0.5, 2.2), 0.0, true)
	B.cone("tombrock", -5.4, 3.4, 0.0, 1.15, 1.4, 0.28, 10, true, false, true)
	B.cone("timber_black", 0.0, 4.4, 0.0, 0.65, 1.6, 0.45, 12, true, false, true)
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, d * 0.5 + 0.2), Vector2(0.0, 1.0), 3.6)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiWindBloomery", rec, y, w * 0.5 + 0.6, d * 0.5 + 0.6)


# ------------------------------------------------------------------------------------------------------------ the pass gatehouse (Nurzkeita)
static func gatehouse(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var span := _span(rec, ground, 0.0, 0.0, 10.5, 7.5)
	var y := span.y + 0.20
	var foot := y - span.x + 0.55
	var B := _begin(into, rec, y, origin)
	# Twin cyclopean/drystone bastions flanking a 4.6 m clear carriage passage along local Z
	B.box("flags", Vector3(0.0, -foot * 0.5, 0.0), Vector3(16.0, foot, 10.0), 0.0, true, ["top"])
	for s: float in [-1.0, 1.0]:
		B.frustum("cyclopean", s * 5.1, 0.0, 0.0, 3.8, 5.4, 8.6, 4.6, 7.6, true, true, false, "flags")
		B.box("drystone_red", Vector3(s * 5.1, 4.45, 0.0), Vector3(4.5, 1.3, 7.2), 0.0, true)
	# Overhead timber-and-stone tally bridge & gable gallery above passage
	B.box("beam", Vector3(0.0, 4.05, 0.0), Vector3(11.4, 0.55, 5.4), 0.0, true)
	B.box("timber_cream", Vector3(0.0, 5.05, 0.0), Vector3(10.8, 1.45, 5.0), 0.0, true)
	B.gable_roof("slab", "timber_red", 0.0, 0.0, 5.78, 11.2, 5.2, 1.9, 0.48, 0.28)
	B.door_ramp("flags", ground, rec, y, Vector2(0.0, 5.0), Vector2(0.0, 1.0), 4.6)
	var pl_mat := Plaques.talei_plaque_mat(_house_name(rec))
	var pl_pos := Vector3(0.0, 4.75, 2.55)
	if into != null:
		_end(into, parent, rec, y, origin, [["panel", pl_mat, pl_pos, 2.8, 0.0]])
		return null
	var root := B.place(parent, mats, "TaleiGatehouse", rec, y, 10.0, 7.0)
	_panel(root, pl_mat, pl_pos, 2.8, 0.0)
	return root


# ------------------------------------------------------------------------------------------------------------ the Hill Talei felt & hide fair tent
static func fair_tent(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable, into: KBuild = null, origin := Vector3.ZERO) -> Node3D:
	var role := str(rec.get("roleKind", "dwelling"))
	var w := float(rec.get("w", 5.8))
	var d := float(rec.get("d", 4.4))
	var h := float(rec.get("h", 2.9))
	var span := _span(rec, ground, 0.0, 0.0, w * 0.5 + 0.4, d * 0.5 + 0.4)
	var y := span.y + 0.14
	var foot := y - span.x + 0.36
	var B := _begin(into, rec, y, origin)
	var canopy := "timber_red" if role in ["chief", "trade"] else "timber_cream"
	var trim := "timber_cream" if canopy == "timber_red" else "timber_black"
	B.frustum("drystone", 0.0, 0.0, -foot, 0.0, w + 0.4, d + 0.4, w + 0.1, d + 0.1, true, true, false, "flags")
	for s: float in [-1.0, 1.0]:
		B.box("beam", Vector3(s * (w * 0.5 - 0.20), h * 0.5, 0.0), Vector3(0.15, h, 0.15), 0.0, true)
	var eave_h := maxf(1.10, h * 0.42)
	B.box(canopy, Vector3(0.0, eave_h * 0.5, -d * 0.5 + 0.18), Vector3(w - 0.20, eave_h, 0.08), 0.0, true)
	for s: float in [-1.0, 1.0]:
		B.box(canopy, Vector3(s * (w * 0.5 - 0.18), eave_h * 0.5, 0.0), Vector3(0.08, eave_h, d - 0.32), 0.0, true)
	B.gable_roof(canopy, trim, 0.0, 0.0, eave_h, w - 0.16, d - 0.22, maxf(0.90, h - eave_h), 0.32, 0.26)
	if role in ["chief", "trade", "supply"]:
		B.box("beam", Vector3(0.0, 0.42, d * 0.5 + 0.60), Vector3(minf(w * 0.55, 2.2), 0.84, 0.65), 0.0, true)
	if into != null:
		_end(into, parent, rec, y, origin, [])
		return null
	return B.place(parent, mats, "TaleiFairTent", rec, y, w * 0.5 + 0.3, d * 0.5 + 0.3)

