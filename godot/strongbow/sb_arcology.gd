extends RefCounted
## Strongbow Cliff Arcology, Multi-Stop Girder Lifts, Derelict Rift-Line & Foot/Lip Town (`godot/strongbow/sb_arcology.gd`).
## Canonical `settlements/strongbow/PLAN.md` (`px 1001, 1596`, scarp dropping from +1,400 m lip
## down to +760 m foot plateau). Uses `KBuild` (`box_bevel`, `prism`, `_lathe`, `commit(..., 0.085)`)
## ribbed Ancient ferrocrete drums, battered radial spine buttresses, recessed coffered ring soffits,
## glazed/lit oculus & gallery bands, reusable `KratorCliffLift`, `KratorLineTrainSpline` (derelict),
## `XaPbrMaterials` + `KratorKmat.beveled(..., 0.085)` + `XaInteriorBuilder`, and packed `xanadu.glb` / `xanadu-citadel.glb` kits.

const KBuild := preload("res://krator/kbuild.gd")
const CliffLiftScript := preload("res://krator/cliff_lift.gd")
const LineTrainScript := preload("res://krator/line_train_spline.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")

const FOOT_Y := 760.0
const LIP_Y := 1400.0   # +640 m above foot terrace (strongbow.gd's own ground)
const ARCO_BEVEL_M := 0.085
## the lip's height in this frame: LIP_Y on the scene's own ground; a host that seats this stand-in on another cliff sets sb_lip_y
## (the Xanadu sphere's mount did until 2026-12-22; it stands the full design up now, not this one: strongbow/sb_seat.gd)
var lip_y := LIP_Y

var lifts: Array = []
var primary_lift: Node3D = null
var derelict_train: Node3D = null
## every lot the builder laid (the town's venues among them: their "venue" id), for the sim's places and the tests
var placed_lots: Array = []
var metrics := {"lifts": 0, "spine_drums": 0, "interiors": 0, "props": 0}


## Revolves an axial profile `[[r0, y0], [r1, y1], ...]` around `(cx, cz)` using smooth `KBuild.cone` frusta.
func _lathe(B: RefCounted, key: String, cx: float, cz: float, profile: Array, segs: int, cap_top := true, cap_bottom := false) -> void:
	var n_p := profile.size()
	if n_p < 2:
		return
	for i in range(n_p - 1):
		var p0: Array = profile[i]
		var p1: Array = profile[i + 1]
		var r0 := float(p0[0])
		var y0 := float(p0[1])
		var r1 := float(p1[0])
		var y1 := float(p1[1])
		if absf(y1 - y0) < 0.005:
			if absf(r1 - r0) > 0.01:
				var r_in := minf(r0, r1)
				var r_out := maxf(r0, r1)
				var up_face := r1 < r0
				B.shell(key, cx, cz, y0 - 0.08, y0, r_out, r_out, r_in, r_in, segs, 0.0, 0.0, false, up_face)
			continue
		var is_top := (i == n_p - 2) and cap_top
		var is_bot := (i == 0) and cap_bottom
		B.cone(key, cx, cz, y0, y1, r0, r1, segs, is_top, is_bot, false)


func _regular_poly(cx: float, cz: float, r: float, sides: int, phase := 0.0) -> Array:
	var pts: Array = []
	for i in range(sides):
		var a := phase + TAU * float(i) / float(sides)
		pts.append(Vector2(cx + cos(a) * r, cz + sin(a) * r))
	return pts


func _battered_buttress_prism(B: RefCounted, key: String, cap_key: String, cx: float, cz: float, y0: float, y1: float, r_in: float, r_out_bot: float, r_out_top: float, half_w: float, ang: float) -> void:
	B.push(Transform3D(Basis(Vector3.UP, ang), Vector3(cx, 0.0, cz)))
	var h := y1 - y0
	if h > 0.2:
		# Lower battered plinth fin (prism extruded polygon + sloped top knee)
		var y_mid := y0 + h * 0.62
		var poly_bot: Array = [
			Vector2(r_in - 0.6, -half_w * 1.18),
			Vector2(r_out_bot, -half_w * 0.82),
			Vector2(r_out_bot, half_w * 0.82),
			Vector2(r_in - 0.6, half_w * 1.18),
		]
		B.prism(key, poly_bot, y0, y_mid, true, cap_key)
		var mid_span := r_out_top - (r_in - 0.5)
		if mid_span > 0.6:
			B.box_bevel(key, Vector3(r_in - 0.4 + mid_span * 0.5, (y_mid + y1) * 0.5, 0.0), Vector3(mid_span, y1 - y_mid, half_w * 1.55), 0.11, 0.0, true)
			B.box_bevel(cap_key, Vector3(r_in - 0.3 + mid_span * 0.5, y1 + 0.22, 0.0), Vector3(mid_span + 0.35, 0.44, half_w * 1.75), 0.08, 0.0, false)
	B.pop()


func _build_ribbed_spine_drum(arco: Node3D, arch_mats: Dictionary, idx: int, center: Vector3, rad: float, h: float) -> Node3D:
	var B := KBuild.new()
	var y0 := -h * 0.5
	var y1 := h * 0.5
	var segs := 24

	# 1. Lathed tiered Ancient ferrocrete drum profile (battered base, recessed glazed gallery waists, overhanging cornice collars)
	var prof := [
		[rad * 1.07, y0],
		[rad * 1.02, y0 + h * 0.14],
		[rad * 0.98, y0 + h * 0.15],
		[rad * 0.97, y0 + h * 0.44],
		[rad * 0.91, y0 + h * 0.45],
		[rad * 0.91, y0 + h * 0.53],
		[rad * 1.01, y0 + h * 0.55],
		[rad * 0.96, y0 + h * 0.82],
		[rad * 0.89, y0 + h * 0.83],
		[rad * 0.89, y0 + h * 0.91],
		[rad * 1.03, y0 + h * 0.93],
		[rad * 0.96, y1],
	]
	_lathe(B, "ancient_white", 0.0, 0.0, prof, segs, false, false)

	# Core volumetric CylinderShape3D collider for the drum shaft
	var cyl := CylinderShape3D.new()
	cyl.radius = rad * 0.99
	cyl.height = h
	B.add_shape(cyl, Transform3D.IDENTITY)

	# 2. Glazed/lit gallery bands in the two recessed waist channels + recessed crown oculus well
	var g1_y0 := y0 + h * 0.452
	var g1_y1 := y0 + h * 0.528
	var g2_y0 := y0 + h * 0.832
	var g2_y1 := y0 + h * 0.908
	B.cone("moonglass", 0.0, 0.0, g1_y0, g1_y1, rad * 0.922, rad * 0.922, segs, false, false, false)
	B.cone("moonglass", 0.0, 0.0, g2_y0, g2_y1, rad * 0.902, rad * 0.902, segs, false, false, false)

	# Crown oculus rim & lit glazed oculus dome-disc
	B.shell("ancient_white", 0.0, 0.0, y1 - 1.6, y1 + 1.4, rad * 0.98, rad * 0.96, rad * 0.58, rad * 0.58, segs, 0.0, 0.0, false, true)
	B.shell("bronze_trim", 0.0, 0.0, y1 - 0.6, y1 + 0.5, rad * 0.60, rad * 0.58, rad * 0.48, rad * 0.48, segs, 0.0, 0.0, false, true)
	B.cone("moonglass", 0.0, 0.0, y1 - 0.3, y1 + 0.35, rad * 0.49, 0.08, 16, true, false, false)

	# 3. Recessed coffered ring soffits under the mid-ring and upper cornice overhangs
	for cy_f: float in [y0 + h * 0.545, y0 + h * 0.925]:
		B.shell("bronze_trim", 0.0, 0.0, cy_f - 0.55, cy_f + 0.55, rad * 1.045, rad * 1.045, rad * 0.91, rad * 0.91, segs, 0.0, 0.0, false, true)
		for ci in range(16):
			var ca := TAU * float(ci) / 16.0
			var cr := rad * 0.975
			B.box_bevel("ganch_plaster", Vector3(cos(ca) * cr, cy_f - 0.68, sin(ca) * cr), Vector3(1.5, 0.38, 0.72), 0.06, -ca, false)

	# 4. Twelve vertical beveled Ancient ferrocrete ribs + bronze tie-collars
	var n_ribs := 12
	for ri in range(n_ribs):
		var a := TAU * float(ri) / float(n_ribs) + 0.13
		var rx := cos(a) * (rad * 0.985)
		var rz := sin(a) * (rad * 0.985)
		var yaw_r := -a
		B.box_bevel("ancient_white", Vector3(rx, 0.0, rz), Vector3(1.45, h * 0.94, 1.35), 0.09, yaw_r, false)
		for bf: float in [0.15, 0.54, 0.92]:
			var by := y0 + h * bf
			B.box_bevel("bronze_trim", Vector3(cos(a) * (rad * 1.01), by, sin(a) * (rad * 1.01)), Vector3(1.75, 1.15, 1.65), 0.07, yaw_r, false)

	# 5. Battered radial spine buttresses (6 around base anchoring drum into podium & cliff rock, clear of South L1 bay on Drum 0)
	var n_but := 6
	for bi in range(n_but):
		var ba := TAU * float(bi) / float(n_but) + PI / 6.0
		var r_out_b := rad + (4.2 if idx == 0 else 3.4)
		var r_out_t := rad + 0.7
		_battered_buttress_prism(B, "ancient_white", "bronze_trim", 0.0, 0.0, y0, y0 + h * 0.34, rad * 0.94, r_out_b, r_out_t, 1.35, -ba)

	var node := B.commit(arco, arch_mats, "SpineDrum_%d" % idx, true, ARCO_BEVEL_M)
	node.position = center
	return node


func _build_foot_podium(arco: Node3D, arch_mats: Dictionary) -> void:
	var B := KBuild.new()
	# Stepped Ancient ashlar & white ferrocrete podium (`x in [-38..38], z in [-47..11]`, top = FOOT_Y + 1.0),
	# notched cleanly around Lift L1's boarding forecourt (`x in [-6.2..6.2], z in [-11.5..11.5]`) so L1 is flush at FOOT_Y!
	var py_bot := FOOT_Y - 4.0
	var py_top := FOOT_Y + 1.0
	var ph := py_top - py_bot
	var py_mid := (py_bot + py_top) * 0.5

	# Rear spine plinth (`z in [-47..-11.5]`)
	B.box_bevel("ashlar_plinth", Vector3(0.0, py_mid, -29.25), Vector3(76.0, ph, 35.5), 0.12, 0.0, true)
	# West & East flanking podium wings (`z in [-11.5..11.0]`, leaving `x in [-6.2..6.2]` clear for Lift L1!)
	B.box_bevel("ashlar_plinth", Vector3(-22.1, py_mid, -0.25), Vector3(31.8, ph, 22.5), 0.12, 0.0, true)
	B.box_bevel("ashlar_plinth", Vector3(22.1, py_mid, -0.25), Vector3(31.8, ph, 22.5), 0.12, 0.0, true)

	# Beveled bronze string courses & marble deck paving inlays on both wings
	B.box_bevel("bronze_trim", Vector3(-22.1, py_top - 0.18, 11.05), Vector3(32.0, 0.36, 0.65), 0.06, 0.0, false)
	B.box_bevel("bronze_trim", Vector3(22.1, py_top - 0.18, 11.05), Vector3(32.0, 0.36, 0.65), 0.06, 0.0, false)
	B.box_bevel("ancient_white", Vector3(-22.1, py_top + 0.04, -0.5), Vector3(29.6, 0.12, 20.4), 0.05, 0.0, false)
	B.box_bevel("ancient_white", Vector3(22.1, py_top + 0.04, -0.5), Vector3(29.6, 0.12, 20.4), 0.05, 0.0, false)

	# Recessed Lift L1 boarding court floor & flanking beveled portal pylons (`x = ±7.1, z = 4.5`)
	B.box_bevel("marble_floor", Vector3(0.0, FOOT_Y - 0.18, 1.5), Vector3(12.2, 0.36, 22.0), 0.05, 0.0, false)
	for sx: float in [-1.0, 1.0]:
		B.box_bevel("ancient_white", Vector3(sx * 7.2, FOOT_Y + 3.2, 7.5), Vector3(1.9, 6.4, 2.2), 0.10, 0.0, true)
		B.box_bevel("bronze_trim", Vector3(sx * 7.2, FOOT_Y + 6.55, 7.5), Vector3(2.3, 0.55, 2.6), 0.08, 0.0, false)
		B.box_bevel("moonglass", Vector3(sx * 7.2, FOOT_Y + 4.4, 8.62), Vector3(0.65, 2.8, 0.18), 0.04, 0.0, false)
		# Gentle side ramps from Foot Plaza (`FOOT_Y`) up onto West/East podium decks (`FOOT_Y + 1.0`)
		B.ramp_solid("ashlar_plinth", Vector3(sx * 16.0, FOOT_Y, 14.2), Vector3(sx * 16.0, py_top, 10.9), 5.4, FOOT_Y - 0.6, 0.45, "bronze_trim", true)

	# Four battered polygonal corner bastions on the podium corners
	for cx_s: float in [-37.2, 37.2]:
		for cz_s: float in [-46.2, 10.2]:
			B.prism("ancient_white", _regular_poly(cx_s, cz_s, 3.6, 8, PI / 8.0), py_bot, py_top + 0.55, true, "bronze_trim")

	B.commit(arco, arch_mats, "FootPodium", true, ARCO_BEVEL_M)

	# Terminus ruin walls (`TerminusRuinWallW` & `TerminusRuinWallE`) with battered slate masonry & beveled buttress piers
	for spec: Array in [["TerminusRuinWallW", -62.0], ["TerminusRuinWallE", -34.0]]:
		var bw := KBuild.new()
		var wx := float(spec[1])
		bw.frustum("slate_wall", wx, 42.0, FOOT_Y - 0.5, FOOT_Y + 8.6, 6.4, 34.0, 5.2, 33.2, true, true, false, "ashlar_plinth")
		for bi in range(4):
			var bz := 28.0 + float(bi) * 9.2
			bw.box_bevel("ashlar_plinth", Vector3(wx, FOOT_Y + 3.8, bz), Vector3(7.1, 8.2, 1.8), 0.10, 0.0, false)
		bw.box_bevel("bronze_trim", Vector3(wx, FOOT_Y + 8.75, 42.0), Vector3(5.5, 0.35, 33.4), 0.07, 0.0, false)
		bw.commit(arco, arch_mats, str(spec[0]), true, ARCO_BEVEL_M)


func _build_cantilever_terrace(arco: Node3D, arch_mats: Dictionary, ti: int, rel_y: float) -> void:
	var B := KBuild.new()
	var tw := 52.0 - float(ti) * 4.0
	var tz := -38.0 - float(ti) * 8.0
	var top_y := FOOT_Y + rel_y
	var cx := 10.0

	# Main walkable beveled ferrocrete terrace slab (`top = top_y`)
	B.box_bevel("ancient_white", Vector3(cx, top_y - 1.1, tz), Vector3(tw, 2.2, 34.0), 0.11, 0.0, true)
	B.box_bevel("marble_floor", Vector3(cx, top_y + 0.03, tz), Vector3(tw - 1.8, 0.08, 32.2), 0.04, 0.0, false)

	# Recessed coffered soffit & tapered cantilevered spine brackets underneath
	var n_ribs := 6
	for ri in range(n_ribs):
		var rx := cx - tw * 0.42 + float(ri) * (tw * 0.84 / float(n_ribs - 1))
		B.frustum("ancient_white", rx, tz - 1.5, top_y - 6.4, top_y - 2.15, 1.3, 18.0, 1.9, 30.5, false, false, true)
		B.box_bevel("bronze_trim", Vector3(rx, top_y - 2.3, tz + 4.0), Vector3(2.1, 0.45, 22.0), 0.06, 0.0, false)
	for ci in range(4):
		var cz_c := tz - 11.0 + float(ci) * 7.4
		B.box_bevel("ganch_plaster", Vector3(cx, top_y - 2.28, cz_c), Vector3(tw - 3.0, 0.36, 1.1), 0.06, 0.0, false)

	# Lit glazed edge band & beveled bronze parapet rail (leaving south-west L1 & east L2 lift gates open!)
	B.box_bevel("moonglass", Vector3(cx, top_y - 0.55, tz + 17.02), Vector3(tw - 1.2, 0.48, 0.18), 0.04, 0.0, false)
	# South parapet split around x = 0 (Lift L1) and x = 32 (Lift L2a+L2b)
	var z_rim := tz + 16.55
	var x_min := cx - tw * 0.5
	var x_max := cx + tw * 0.5
	var segs_s := [
		[x_min, -4.5],
		[4.5, 27.5],
		[36.5, x_max],
	]
	for sg: Array in segs_s:
		var s0 := maxf(x_min, float(sg[0]))
		var s1 := minf(x_max, float(sg[1]))
		if s1 - s0 > 1.2:
			var smid := (s0 + s1) * 0.5
			var slen := s1 - s0
			B.box_bevel("ancient_white", Vector3(smid, top_y + 0.42, z_rim), Vector3(slen, 0.84, 0.58), 0.06, 0.0, true)
			B.box_bevel("bronze_trim", Vector3(smid, top_y + 0.94, z_rim), Vector3(slen + 0.16, 0.24, 0.72), 0.05, 0.0, false)

	B.commit(arco, arch_mats, "Terrace_T%d" % (ti + 1), true, ARCO_BEVEL_M)


func _build_nock_and_tower(arco: Node3D, arch_mats: Dictionary, nock_y: float) -> void:
	# 1. The Nock Deck (+520 m above foot) & Octagonal Beveled Balloon Mooring Pad
	var Bn := KBuild.new()
	Bn.box_bevel("ancient_white", Vector3(-78.0, nock_y - 1.5, -18.0), Vector3(62.0, 3.0, 36.0), 0.12, 0.0, true)
	for ri in range(5):
		var rx := -102.0 + float(ri) * 12.0
		Bn.frustum("ancient_white", rx, -20.0, nock_y - 8.5, nock_y - 2.95, 1.5, 18.0, 2.2, 32.0, false, false, true)
	Bn.box_bevel("bronze_trim", Vector3(-78.0, nock_y - 0.35, 0.05), Vector3(62.2, 0.48, 0.45), 0.06, 0.0, false)
	Bn.box_bevel("moonglass", Vector3(-78.0, nock_y - 1.15, 0.06), Vector3(58.0, 0.44, 0.18), 0.04, 0.0, false)
	Bn.commit(arco, arch_mats, "NockDeck", true, ARCO_BEVEL_M)

	var Bp := KBuild.new()
	Bp.prism("gold_trim", _regular_poly(-62.0, -16.0, 13.2, 8, PI / 8.0), nock_y, nock_y + 0.38, true, "gold_trim")
	Bp.prism("bronze_trim", _regular_poly(-62.0, -16.0, 10.6, 8, PI / 8.0), nock_y + 0.38, nock_y + 0.44, false, "marble_floor")
	for mi in range(8):
		var ma := TAU * float(mi) / 8.0
		Bp.box_bevel("bronze_trim", Vector3(-62.0 + cos(ma) * 12.1, nock_y + 0.55, -16.0 + sin(ma) * 12.1), Vector3(1.1, 0.42, 0.65), 0.05, -ma, false)
	Bp.commit(arco, arch_mats, "NockBalloonPad", true, ARCO_BEVEL_M)

	# 2. Leaning Order Tower (`rot_z = 0.065`) & Recessed Oculus Lantern Crown
	var Bt := KBuild.new()
	var tow_pos := Vector3(-52.0, nock_y + 92.0, -34.0)
	var tow_r := 11.5
	var tow_h := 195.0
	Bt.push(Transform3D(Basis(Vector3.FORWARD, 0.065), tow_pos))
	var ty0 := -tow_h * 0.5
	var ty1 := tow_h * 0.5
	var t_prof := [
		[tow_r * 1.12, ty0],
		[tow_r * 1.02, ty0 + tow_h * 0.16],
		[tow_r * 0.96, ty0 + tow_h * 0.52],
		[tow_r * 0.89, ty0 + tow_h * 0.53],
		[tow_r * 0.89, ty0 + tow_h * 0.60],
		[tow_r * 1.00, ty0 + tow_h * 0.62],
		[tow_r * 0.93, ty0 + tow_h * 0.86],
		[tow_r * 0.86, ty0 + tow_h * 0.87],
		[tow_r * 0.86, ty0 + tow_h * 0.94],
		[tow_r * 1.02, ty0 + tow_h * 0.96],
		[tow_r * 0.95, ty1],
	]
	_lathe(Bt, "ancient_white", 0.0, 0.0, t_prof, 20, true, false)
	var tcyl := CylinderShape3D.new()
	tcyl.radius = tow_r * 0.98
	tcyl.height = tow_h
	Bt.add_shape(tcyl, Transform3D.IDENTITY)
	Bt.cone("moonglass", 0.0, 0.0, ty0 + tow_h * 0.532, ty0 + tow_h * 0.598, tow_r * 0.905, tow_r * 0.905, 20, false, false, false)
	Bt.cone("moonglass", 0.0, 0.0, ty0 + tow_h * 0.872, ty0 + tow_h * 0.938, tow_r * 0.875, tow_r * 0.875, 20, false, false, false)
	for ri in range(8):
		var ra := TAU * float(ri) / 8.0
		Bt.box_bevel("ancient_white", Vector3(cos(ra) * (tow_r * 0.97), 0.0, sin(ra) * (tow_r * 0.97)), Vector3(1.15, tow_h * 0.95, 1.05), 0.08, -ra, false)
		_battered_buttress_prism(Bt, "ancient_white", "bronze_trim", 0.0, 0.0, ty0, ty0 + 36.0, tow_r * 0.94, tow_r + 3.4, tow_r + 0.6, 1.05, -ra)
	Bt.pop()
	Bt.commit(arco, arch_mats, "LeaningOrderTower", true, ARCO_BEVEL_M)

	var Bc := KBuild.new()
	var cr_pos := Vector3(-64.0, nock_y + 194.0, -34.0)
	Bc.push(Transform3D(Basis(Vector3.FORWARD, 0.065), cr_pos))
	# Recessed coffered crown soffit + azure tiered lantern dome + lit oculus band
	Bc.shell("bronze_trim", 0.0, 0.0, -6.0, -3.6, 13.4, 13.8, 9.2, 9.2, 20, 0.0, 0.0, false, true)
	for ci in range(12):
		var ca := TAU * float(ci) / 12.0
		Bc.box_bevel("gold_trim", Vector3(cos(ca) * 11.4, -4.8, sin(ca) * 11.4), Vector3(1.8, 0.55, 0.75), 0.06, -ca, false)
	Bc.cone("moonglass", 0.0, 0.0, -3.6, 1.2, 11.2, 10.8, 20, false, false, false)
	_lathe(Bc, "azure_roof", 0.0, 0.0, [[13.2, 1.2], [11.6, 4.2], [7.4, 7.6], [1.6, 10.4], [0.15, 13.0]], 20, true, true)
	var ccyl := CylinderShape3D.new()
	ccyl.radius = 12.8
	ccyl.height = 12.0
	Bc.add_shape(ccyl, Transform3D.IDENTITY)
	Bc.pop()
	Bc.commit(arco, arch_mats, "TowerCrown", true, ARCO_BEVEL_M)


func _build_lip_gallery_and_fallen_hulls(arco: Node3D, arch_mats: Dictionary) -> void:
	# Upper Rim Gallery & Road Bridge on the Scarp Lip (`y = lip_y, z = -210`)
	var Bl := KBuild.new()
	Bl.box_bevel("ashlar_plinth", Vector3(-55.0, lip_y - 1.5, -210.0), Vector3(130.0, 3.0, 32.0), 0.12, 0.0, true)
	Bl.box_bevel("flagstone", Vector3(-55.0, lip_y + 0.04, -210.0), Vector3(127.5, 0.10, 29.6), 0.05, 0.0, false)
	Bl.box_bevel("bronze_trim", Vector3(-55.0, lip_y - 0.35, -193.9), Vector3(130.4, 0.48, 0.55), 0.06, 0.0, false)
	for pi in range(7):
		var px := -112.0 + float(pi) * 19.0
		Bl.frustum("slate_wall", px, -200.0, lip_y - 11.5, lip_y - 2.9, 3.2, 12.0, 4.4, 18.0, false, false, true)
		Bl.box_bevel("ancient_white", Vector3(px, lip_y + 0.65, -194.4), Vector3(1.5, 1.3, 1.1), 0.08, 0.0, true)
	Bl.commit(arco, arch_mats, "ScarpLipGallery", true, ARCO_BEVEL_M)

	# Fallen Lower Hull salvage fragments in scree west of plaza
	var hull_specs := [
		["FallenHull_A", Vector3(-135.0, FOOT_Y + 4.0, -18.0), Vector3(26.0, 11.0, 14.0), 0.24, "ancient_white"],
		["FallenHull_B", Vector3(-156.0, FOOT_Y + 2.5, 12.0), Vector3(22.0, 8.0, 12.0), -0.18, "bronze_trim"],
	]
	for hs: Array in hull_specs:
		var Bh := KBuild.new()
		var hpos: Vector3 = hs[1]
		var hsz: Vector3 = hs[2]
		var hrot := float(hs[3])
		var main_k := str(hs[4])
		Bh.push(Transform3D(Basis(Vector3.FORWARD, hrot), hpos))
		Bh.box_bevel(main_k, Vector3.ZERO, hsz, 0.14, 0.0, true)
		Bh.box_bevel("slate_wall", Vector3(0.0, 0.35, 0.0), Vector3(hsz.x * 0.82, hsz.y * 0.72, hsz.z + 0.24), 0.08, 0.0, false)
		for ri in range(4):
			var rx := -hsz.x * 0.36 + float(ri) * (hsz.x * 0.24)
			Bh.box_bevel("bronze_trim", Vector3(rx, 0.0, 0.0), Vector3(0.95, hsz.y + 0.35, hsz.z + 0.45), 0.07, 0.0, false)
		Bh.pop()
		Bh.commit(arco, arch_mats, str(hs[0]), true, ARCO_BEVEL_M)


func build(host: Node3D) -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var arch_mats := {}
	for mk: Variant in mats.keys():
		var m_val: Variant = mats[mk]
		if m_val is Material:
			arch_mats[str(mk)] = KratorKmat.beveled(m_val as Material, ARCO_BEVEL_M)
	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var static_body: StaticBody3D = host.get("static_body")
	if host.get("sb_lip_y") != null:
		lip_y = float(host.get("sb_lip_y"))

	var arco := Node3D.new()
	arco.name = "StrongbowArcology"
	town_root.add_child(arco)

	# 1. Beveled Ancients' Foot Podium & Ribbed Spine of Stacked Ferrocrete Drums rising solidly from +760 m floor toward scarp
	_build_foot_podium(arco, arch_mats)

	var drum_levels := [
		{"y": FOOT_Y + 56.0, "r": 22.0, "h": 116.0, "z": -32.0},
		{"y": FOOT_Y + 138.0, "r": 18.0, "h": 92.0, "z": -48.0},
		{"y": FOOT_Y + 215.0, "r": 16.0, "h": 76.0, "z": -64.0},
		{"y": FOOT_Y + 320.0, "r": 14.0, "h": 140.0, "z": -80.0},
	]
	for dl: Dictionary in drum_levels:
		var idx := int(metrics["spine_drums"])
		_build_ribbed_spine_drum(arco, arch_mats, idx, Vector3(0.0, float(dl["y"]), float(dl["z"])), float(dl["r"]), float(dl["h"]))
		metrics["spine_drums"] = idx + 1

	# Terrace Cantilevered Decks (T1 = +109.6 m, T2 = +171.6 m, T3 = +231.6 m above FOOT_Y)
	var t_elevs: Array[float] = [109.6, 171.6, 231.6]
	for ti: int in range(3):
		_build_cantilever_terrace(arco, arch_mats, ti, t_elevs[ti])

	# The Nock Deck (+520 m above foot = 1,280 m) & Leaning Order Tower rising above (+498..+700 rel)
	var nock_y := FOOT_Y + 520.0
	_build_nock_and_tower(arco, arch_mats, nock_y)
	# Moored signal balloon on the pad (ASSETS-NEEDED A: godot/tools/build_xanadu_frontier_assets.py)
	var balloon: Node3D = KratorHeroStationRig.make("strongbow_nock_balloon_rig",
		Transform3D(Basis(Vector3.UP, 0.4), Vector3(-62.0, nock_y + 0.44, -16.0)))
	if balloon != null:
		arco.add_child(balloon)

	# Upper Rim Gallery on the +1,400 m Scarp Lip & Fallen Lower Hull salvage fragments
	_build_lip_gallery_and_fallen_hulls(arco, arch_mats)

	# 2. Live Multi-Stop Cliff-Lifts seeded from res://data/strongbow/lifts.json
	var lift_specs: Array = []
	var ldoc: Variant = KData.read_json("res://data/strongbow/lifts.json")
	if ldoc is Dictionary and (ldoc as Dictionary).get("lifts") is Array:
		lift_specs = (ldoc as Dictionary)["lifts"] as Array

	# Place the 3 main scenic lifts (L1 Foot->T1, L2a+L2b T1->T2->T3, W1 T3->Upper Wall + W2->Nock/Lip)
	var placed_offsets := {
		"L1": Vector3(0.0, FOOT_Y, -6.0),
		"L2a+L2b": Vector3(32.0, FOOT_Y, -34.0),
		"W1": Vector3(-78.0, FOOT_Y, -12.0),
	}
	for ls_v: Variant in lift_specs:
		var ls: Dictionary = ls_v
		var lid := str(ls.get("id", ""))
		if not placed_offsets.has(lid):
			continue
		var base_p: Vector3 = placed_offsets[lid]
		var stops_cfg: Array = []
		for st_v: Variant in (ls.get("stops", []) as Array):
			var sd: Dictionary = st_v
			var sy := float(sd.get("y", 0.0))
			if lid == "L1" and sy < 1.0:
				sy = 0.25
			stops_cfg.append({"y": sy, "label": str(sd.get("gate", lid))})
		var lift := CliffLiftScript.new()
		lift.name = "CliffLift_%s" % lid.replace("+", "_")
		lift.position = Vector3(base_p.x, FOOT_Y, base_p.z)
		arco.add_child(lift)
		lift.setup({
			"id": lid,
			"stops": stops_cfg,
			"deck_size": Vector3(7.0, 0.36, 6.0),
			"speed_mps": 16.0,
			"dwell_s": 3.0,
			"initial_dwell_s": 0.4,
			"gate_side": 1,
		}, mats)
		lifts.append(lift)
		if lid == "L1":
			primary_lift = lift
		metrics["lifts"] += 1

	# 3. Abandoned Rift-Line Terminus Bay (`state = "derelict"`) coming in from south upland road
	derelict_train = LineTrainScript.new()
	derelict_train.name = "AbandonedRiftLine"
	derelict_train.auto_step = false
	arco.add_child(derelict_train)
	derelict_train.setup({
		"state": "derelict",
		"closed": false,
		"build_track": true,
		"car_count": 2,
		"start_dist_m": 92.0,
		"waypoints": [
			Vector3(-48.0, FOOT_Y + 0.45, 220.0),
			Vector3(-48.0, FOOT_Y + 0.45, 130.0),
			Vector3(-48.0, FOOT_Y + 0.45, 58.0),
		],
		"stations": [{"dist_m": 92.0, "dwell_s": 999.0, "name": "Foot Terminus"}],
	})

	# 4. Xanadu Town at the Foot & Customs Fort on the +1,400 m Scarp Lip
	var lots: Array = []
	var kit_dirs := {
		"xanadu": "res://data/erewhon/kits",
		"xanadu-citadel": "res://data/xanadu-marches/kits",
	}
	var add_lot := func(kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		var hy := float(host.call("height_at", x, z)) - 0.1
		lots.append({
			"id": "sb.lot.%d" % lots.size(),
			"kit": kit, "key": key, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})

	# Radial bazaar & foot town rings in front of the Spine podium (z = +55..+190)
	add_lot.call("xanadu", "xa_caravanserai", 56.0, 96.0, -PI * 0.5, 24.0, 20.0, 9.0)
	add_lot.call("xanadu", "xa_shops", -4.0, 128.0, 0.0, 22.0, 18.0, 8.0)
	add_lot.call("xanadu", "xa_palace_gate", 0.0, 185.0, PI, 16.0, 8.0, 11.0)
	var foot_keys := ["xa_mid_a", "xa_mid_b", "xa_poor_a", "xa_poor_b", "xa_shop_turk_b", "xa_house_turk_a"]
	for ri in range(14):
		var ang := -0.85 * PI + float(ri) * (1.70 * PI / 13.0)
		var rad := 82.0 + float(ri % 2) * 34.0
		var lx := cos(ang) * rad
		var lz := 92.0 + sin(ang) * rad * 0.72
		if lz < 32.0 or absf(lx + 48.0) < 18.0:
			continue
		add_lot.call("xanadu", foot_keys[ri % foot_keys.size()], lx, lz, -ang + PI * 0.5, 11.0, 10.0, 7.0)

	# Upper Scarp Lip Customs Post & Caravan Yard (z = -245, y = 1400 m)
	add_lot.call("xanadu-citadel", "xa_fort_watch", -25.0, -250.0, 0.0, 18.0, 18.0, 12.0)
	add_lot.call("xanadu-citadel", "xa_fort_gate", 18.0, -242.0, 0.0, 14.0, 10.0, 10.0)
	add_lot.call("xanadu-citadel", "xa_slate_wall", -68.0, -244.0, 0.0, 18.0, 4.0, 7.0)
	add_lot.call("xanadu-citadel", "xa_slate_wall", 60.0, -244.0, 0.0, 18.0, 4.0, 7.0)
	# Systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3; their sim places: strongbow/sb_sim.gd VENUE_PLACES).
	for L_v: Variant in lots:
		if str((L_v as Dictionary)["key"]) == "xa_fort_watch":
			(L_v as Dictionary)["venue"] = "lift_head_customs"
	add_lot.call("highlands-rustic", "hl_rus_mercenary_bourse", 40.0, 146.0, PI, 19.0, 16.0, 23.0)
	var bourse: Dictionary = lots.pop_back()
	bourse["id"] = "sb.venue.mercenary_bourse"
	bourse["venue"] = "mercenary_bourse"

	host.call("place_multidir_kit_lots", kit_dirs, lots, "StrongbowTown")
	host.call("place_multidir_kit_lots", {"highlands-rustic": "res://data/kits"}, [bourse], "StrongbowVenues")
	placed_lots = lots + [bourse]

	# 5. Gap-Free World-PBR Interiors (Grand Arcology Lobby + Lip Customs Hall)
	var ibody := StaticBody3D.new()
	ibody.name = "StrongbowInteriorColliders"
	interiors_root.add_child(ibody)

	# Foot Grand Arcology Lobby directly facing Lift L1 boarding apron (z = +26)
	var lobby_y := FOOT_Y + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "ArcologyGrandLobby",
		"origin": Vector3(0.0, lobby_y, 28.0),
		"w": 24.0, "d": 16.0, "h": 6.8, "plinth_depth": 4.8,
		"cols_x": 5, "cols_z": 4,
		"back_wall": "west", "step_sides": ["south", "north"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "ancient_white",
		"wall_mat": "marble_wall", "mural_mat": "temple_mural", "beam_mat": "bronze_trim",
		"soffit_mat": "temple_coffer", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "temple_tile_turquoise", "carpet_mat": "crimson_carpet",
	}, mats)
	metrics["interiors"] += 1

	# Upper Scarp Lip Customs & Lift Dispatch Hall (y = 1400.42, z = -275)
	var lip_hall_y := lip_y + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "ScarpLipCustomsHall",
		"origin": Vector3(0.0, lip_hall_y, -276.0),
		"w": 16.0, "d": 12.0, "h": 5.0, "plinth_depth": 5.2,
		"cols_x": 4, "cols_z": 3,
		"back_wall": "north", "step_sides": ["south"], "side_wainscot": true, "roof_tiers": 1,
		"floor_mat": "flagstone", "plinth_mat": "slate_wall", "pillar_mat": "sandstone_ashlar",
		"wall_mat": "slate_wall", "mural_mat": "yeseria_trim", "beam_mat": "raw_beam",
		"soffit_mat": "timber_beam", "roof_mat": "celadon_roof", "trim_mat": "bronze_trim",
		"dado_mat": "sandstone_ashlar",
	}, mats)
	metrics["interiors"] += 1

	# Place catalog props inside Lobby & Customs Hall
	var pkeys := [
		"xanadu_court_council_table", "xanadu_court_great_wheel", "dasri_qishr_brazier_hearth",
		"generic_trade_display", "generic_trade_barrel", "generic_trade_bin",
	]
	var prop_recs := [
		{"key": "xanadu_court_council_table", "x": -3.2, "y": lobby_y + 0.03, "z": 28.0, "ry": 0.0},
		{"key": "xanadu_court_great_wheel", "x": -7.8, "y": lobby_y + 0.03, "z": 24.5, "ry": 0.4},
		{"key": "dasri_qishr_brazier_hearth", "x": 6.5, "y": lobby_y + 0.03, "z": 24.5, "ry": 0.0},
		{"key": "generic_trade_display", "x": 7.4, "y": lobby_y + 0.03, "z": 31.2, "ry": -1.57},
		{"key": "generic_trade_barrel", "x": -4.6, "y": lip_hall_y + 0.03, "z": -277.0, "ry": 0.3},
		{"key": "generic_trade_bin", "x": 4.2, "y": lip_hall_y + 0.03, "z": -278.0, "ry": 0.0},
		{"key": "xanadu_court_council_table", "x": 0.0, "y": lip_hall_y + 0.03, "z": -275.5, "ry": 0.0},
	]
	metrics["props"] = int(host.call("place_catalog_props", interiors_root, prop_recs, pkeys, ibody))
	host.call("place_runtime_glb", interiors_root, "res://data/xanadu/gihon_fifth_bullion_scale.glb",
		"LipTollScale", Vector3(4.5, lip_hall_y + 0.03, -273.5), 0.0, 1.0, Vector3(2.0, 2.0, 1.6), ibody)

	# Wire existing Oidong courier relay stele & regional trade cargo props
	host.call("place_runtime_glb_node", town_root, "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"Oidong_CourierRelayStele", "LipCourierRelayStele", Vector3(-16.0, lip_y, -258.0), 0.25, 1.0, Vector3(1.8, 2.8, 1.8), static_body)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/ancient_salvage_crate.glb",
		"LobbySalvageCrate", Vector3(-7.6, lobby_y + 0.03, 30.8), 0.3, 1.0, Vector3(1.1, 0.9, 1.0), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/container_slatted_crate.glb",
		"LobbySlattedCrate", Vector3(7.4, lobby_y + 0.03, 25.4), -0.2, 1.0, Vector3(1.0, 0.9, 1.0), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/spiced_arrack_keg.glb",
		"LipArrackKeg", Vector3(-4.6, lip_hall_y + 0.03, -273.5), 0.4, 1.0, Vector3(0.8, 0.9, 0.8), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/birch_tar_cask.glb",
		"LipTarCask", Vector3(-3.4, lip_hall_y + 0.03, -273.5), -0.2, 1.0, Vector3(0.8, 0.9, 0.8), ibody)

	# Wire rigged yak & mule pack-train along Foot Plaza -> Caravanserai road
	var sb_pts := PackedVector3Array([
		Vector3(-90.0, FOOT_Y, 152.0),
		Vector3(-25.0, FOOT_Y, 108.0),
		Vector3(38.0, FOOT_Y, 96.0),
		Vector3(88.0, FOOT_Y, 138.0),
	])
	host.call("add_caravan_train", "yak", 3, 5.2, sb_pts, 1.15, ["Slot_Tack_Oidong"])

	# Trees scattered on lower foot amphitheatre and lip rim
	var tree_pts := []
	for ti in range(48):
		var a := float(ti) * 2.39996
		var r := 125.0 + float(ti % 9) * 22.0
		var tx := cos(a) * r
		var tz := 85.0 + sin(a) * r
		var ty := float(host.call("height_at", tx, tz))
		if ty < FOOT_Y + 45.0:
			tree_pts.append({"pos": Vector3(tx, ty - 0.1, tz), "scale": 0.9 + float(ti % 3) * 0.25, "ry": a})
	host.call("build_simple_trees", tree_pts)
