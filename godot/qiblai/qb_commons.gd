extends RefCounted
## SACRED PRECINCT CLERGY BLOCKS, WALLED CHAHAR-BAGH GROVES & PRECINCT WALLS (`godot/qiblai/qb_commons.gd`).
## Eliminates the sparse bare-turf inter-spoke voids inside Qiblai's ±218 m Sacred Precinct, fulfilling BOTH
## HTML Qiblai's dense nested-mandala clergy urbanism (`89zq-qc-site.js` & `90q-qc-world.js`) and Citadel craft:
##   1. Continuous paved limestone/cobble Sacred Precinct apron (±218 m) with zero raw olive-green turf mats.
##   2. Low whitewashed maroon-banded precinct enclosure walls with arched pedestrian wickets & sconces framing
##      all 4 Cardinal Avenues so avenue vistas are hugged by authentic Himalayan-Xanadui sacred urban fabric.
##   3. 8 Bespoke Sector-Colored CLERGY CLOISTER COMPLEXES (`(±58, ±144)` & `(±144, ±58)`, 30 x 44 m each):
##      Grammarians' Colleges, Temple Granaries, Pilgrims' Hostels & Scribes' Courts matching the 8 Orders' colors.
##   4. 8 Walled CHAHAR-BAGH SACRED GROVES & PILGRIM REST PAVILIONS (`(±96, ±186)` & `(±186, ±96)`, 44 x 24 m each):
##      cruciform stone footpaths, narrow turquoise water rills, central octagonal tea/rest pavilions, cypresses,
##      apricot/cherry/ginkgo trees, and warm bollard lanterns.
##   5. 8 Inner-Ring WAYSIDE WHEEL SHRINE COURTS (`(±58, ±108)` & `(±108, ±58)`) framing the Inner Ring Promenade.
## All built into a single merged `SnKit` material batch (~22 draw calls total!) so RTX FPS stays fast.

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")


static func build(parent: Node3D, mats: QbMats, _body: StaticBody3D, y_precinct: float, lights_out: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "SacredPrecinctCommons"
	root.position = Vector3(0.0, y_precinct, 0.0)
	parent.add_child(root)

	var k := Kit.new()

	# 1. Continuous Warm Paved Sacred Precinct Apron (±217.5 m, -0.048 m below avenues/gardens so ZERO Z-fighting
	#    and ZERO bare olive-green model-train turf anywhere inside the Sacred Precinct!)
	var apron_sq := Parts.rect2(-217.5, -217.5, 217.5, 217.5)
	k.flat("qb.court.floor", apron_sq, -0.048, true)
	# Dressed ashlar retaining face stepping down smoothly from Precinct (±217.5) toward Outer Lay City (-1.6 m)
	k.taper("qb.ashlar", Parts.rect2(-218.2, -218.2, 218.2, 218.2), -2.2, apron_sq, -0.048, {"top": false})
	k.sol_floor(apron_sq, -0.048, 1.8)

	# 2. Low Whitewashed Sacred Precinct Wall Runs with Maroon Bands & Arched Wickets Framing All 4 Cardinal Avenues!
	_build_avenue_enclosure_walls(k)

	# 3. 8 Sector-Colored Clergy-Ring Cloister Complexes (Grammarians' Colleges / Hostels / Granaries / Scribes' Courts)
	#    Coordinates verified >= 8 m clear of every Monastery, Avenue, Ring Promenade & Corner Garden!
	#    Sector color mapping (8 spokes clockwise from North -Z):
	#      Spoke 0 Crimson (-Z), Spoke 1 Saffron (+X,-Z), Spoke 2 Gold (+X), Spoke 3 Green (+X,+Z),
	#      Spoke 4 Turquoise (+Z), Spoke 5 Blue (-X,+Z), Spoke 6 Violet (-X), Spoke 7 White (-X,-Z).
	var clergy_specs := [
		# [center_x, center_z, yaw (front +Z faces nearby Cardinal Avenue or Inner Ring), spoke_idx, roof_key, leaf_key]
		[58.0,  -144.0, -PI * 0.5, 0, "qb.roof.gilt",  "lf.cherry"],   # N-East sector (Crimson) facing W toward N Ave
		[-58.0, -144.0,  PI * 0.5, 7, "qb.roof.cel",   "lf.white"],    # N-West sector (White Lily) facing E toward N Ave
		[144.0,  -58.0,  0.0,      1, "qb.roof.slate", "lf.ginkgo"],   # E-North sector (Saffron) facing S toward E Ave
		[144.0,   58.0,  PI,       2, "qb.roof.gilt",  "lf.ginkgo"],   # E-South sector (Gold) facing N toward E Ave
		[58.0,   144.0, -PI * 0.5, 3, "qb.roof.cel",   "lf.green"],    # S-East sector (Green) facing W toward S Ave
		[-58.0,  144.0,  PI * 0.5, 4, "qb.roof.tq",    "lf.green"],    # S-West sector (Turquoise) facing E toward S Ave
		[-144.0,  58.0,  PI,       5, "qb.roof.tq",    "lf.violet"],   # W-South sector (Blue) facing N toward W Ave
		[-144.0, -58.0,  0.0,      6, "qb.roof.slate", "lf.violet"],   # W-North sector (Violet) facing S toward W Ave
	]
	for ci in range(clergy_specs.size()):
		var cs: Array = clergy_specs[ci]
		var cx := float(cs[0])
		var cz := float(cs[1])
		var yaw := float(cs[2])
		var sp := int(cs[3])
		_build_clergy_cloister(k, Vector3(cx, 0.0, cz), yaw, sp, str(cs[4]), str(cs[5]), ci)
		# Warm electrified courtyard light inside every Clergy Cloister (glows richly from above & street!)
		var gv: Vector3 = QbMats.ORDERS[sp]["glow"]
		var col := Color(gv.x, gv.y, gv.z).lerp(Color(1.0, 0.78, 0.42), 0.65)
		Parts.add_light(root, lights_out, Vector3(cx, 5.2, cz), col, 0.0, 5.2, 28.0, false, 1.48)

	# 4. 8 Walled Chahar-Bagh Sacred Groves & Octagonal Pilgrim Tea/Rest Pavilions (`(±96, ±186)` & `(±186, ±96)`)
	var grove_specs := [
		[96.0,  -186.0, 0.0,       0, "lf.cherry", "lf.ginkgo"],
		[-96.0, -186.0, 0.0,       7, "lf.white",  "lf.violet"],
		[186.0,  -96.0, PI * 0.5,  1, "lf.ginkgo", "lf.cherry"],
		[186.0,   96.0, PI * 0.5,  2, "lf.ginkgo", "lf.green"],
		[96.0,   186.0, PI,        3, "lf.green",  "lf.ginkgo"],
		[-96.0,  186.0, PI,        4, "lf.green",  "lf.violet"],
		[-186.0,  96.0, -PI * 0.5, 5, "lf.violet", "lf.white"],
		[-186.0, -96.0, -PI * 0.5, 6, "lf.violet", "lf.cherry"],
	]
	for gi in range(grove_specs.size()):
		var gs: Array = grove_specs[gi]
		var gx := float(gs[0])
		var gz := float(gs[1])
		var gyaw := float(gs[2])
		var gsp := int(gs[3])
		_build_sacred_grove(k, Vector3(gx, 0.0, gz), gyaw, gsp, str(gs[4]), str(gs[5]), gi)
		Parts.add_light(root, lights_out, Vector3(gx, 4.4, gz), Color(1.0, 0.80, 0.44), 0.0, 4.6, 26.0, false, 1.48)

	# 5. 8 Inner-Ring Wayside Wheel Shrines & Pilgrim Courts (`(±58, ±108)` & `(±108, ±58)`), opening toward Inner Ring!
	var pocket_specs := [
		[58.0,  -108.0, PI,        0], [-58.0, -108.0, PI,        7],
		[108.0,  -58.0, PI * 0.5,  1], [108.0,   58.0, PI * 0.5,  2],
		[58.0,   108.0, 0.0,       3], [-58.0,  108.0, 0.0,       4],
		[-108.0,  58.0, -PI * 0.5, 5], [-108.0, -58.0, -PI * 0.5, 6],
	]
	var pw_cnt := 0
	for pi in range(pocket_specs.size()):
		var ps: Array = pocket_specs[pi]
		pw_cnt += _build_inner_shrine_pocket(k, Vector3(float(ps[0]), 0.0, float(ps[1])), float(ps[2]), int(ps[3]), pi)

	# 6. Secondary Stone Pilgrim Cross-Footpaths & Narrow Diagonal Water Rills connecting Kora -> Groves -> Gardens
	_build_secondary_paths_and_rills(k)

	var sb := Parts.make_body(root, "CommonsCol")
	var st := k.build(root, mats, sb, 1)
	return {"tris": int(st["tris"]), "prayer_wheels": pw_cnt, "clergy_cloisters": 8, "sacred_groves": 8, "shrine_pockets": 8}


## Low whitewashed Tibetan precinct walls with maroon bands, pilasters, coping & arched pedestrian wickets
## hugging both sides of every Cardinal Avenue (so avenues read as intimate sacred urban corridors!).
static func _build_avenue_enclosure_walls(k: Kit) -> void:
	var card_spokes := [4, 2, 0, 6]
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var oid: String = str(QbMats.ORDERS[card_spokes[side_i]]["id"])
		k.push(k.at(Vector3.ZERO, yaw))
		for sx: float in [-1.0, 1.0]:
			var wx := sx * 10.75
			# Two enclosure runs along each avenue side: inner (z = 99..116) & outer (z = 172..193)
			for seg: Array in [[99.0, 116.5], [172.0, 193.5]]:
				var z0: float = seg[0]
				var z1: float = seg[1]
				var zm := (z0 + z1) * 0.5
				var half_l := (z1 - z0) * 0.5
				# Leave a 2.8 m arched pedestrian wicket right in the middle of each wall run!
				for ez: float in [-1.0, 1.0]:
					var za := (zm + 1.4) if ez > 0.0 else z0
					var zb := z1 if ez > 0.0 else (zm - 1.4)
					k.bx("qb.wash", wx - 0.36, -0.05, za, wx + 0.36, 2.05, zb, 0.02)
					k.bx("b." + oid, wx - 0.40, 1.48, za, wx + 0.40, 1.84, zb, 0.01)
					k.bx("qb.ashlar", wx - 0.46, 2.05, za - 0.05, wx + 0.46, 2.22, zb + 0.05, 0.01)
					k.sol_box(wx - 0.36, 0.0, za, wx + 0.36, 2.22, zb)
				# Wicket piers, timber canopy roof & warm hanging wicket lantern!
				for ez: float in [-1.0, 1.0]:
					k.bx("qb.ashlar", wx - 0.52, -0.05, zm + ez * 1.68 - 0.34, wx + 0.52, 2.75, zm + ez * 1.68 + 0.34, 0.02)
					k.ball("qb.gilt", Vector3(wx, 2.98, zm + ez * 1.68), 0.16, 8)
				Parts.gilt_hip_roof(k, wx, 2.76, zm, 1.55, 4.1, 0.95, "qb.roof.gilt", 0.35)
				Parts.hanging_lantern(k, Vector3(wx, 2.72, zm), 0.42, 0.68, "qb.lamp")
				# End terminal piers + sacred cypress peeking over wall!
				for ez_end: float in [z0, z1]:
					k.bx("qb.ashlar", wx - 0.52, -0.05, ez_end - 0.42, wx + 0.52, 2.55, ez_end + 0.42, 0.02)
					k.ball("qb.gilt", Vector3(wx, 2.78, ez_end), 0.18, 8)
				if half_l > 9.0:
					Parts.cypress_tree(k, Vector3(sx * 14.2, -0.04, zm - 5.2), 9.4, true, side_i * 7 + int(sx + 2.0))
					Parts.cypress_tree(k, Vector3(sx * 14.2, -0.04, zm + 5.2), 8.6, true, side_i * 11 + int(sx + 3.0))
		k.pop()


## Bespoke 30 x 44 m (local X = 44 m along street, local Z = 30 m deep) Sector-Colored Clergy Cloister Complex:
## Grammarians' College, Temple Granary, Pilgrims' Hostel & Scribes' Court matching its Order's spoke color!
static func _build_clergy_cloister(k: Kit, origin: Vector3, yaw: float, sp: int, roof_key: String, leaf_key: String, idx: int) -> void:
	var oid: String = str(QbMats.ORDERS[sp]["id"])
	k.push(k.at(origin, yaw))
	# Local frame: width W = 42.0 m (-21..+21 along X), depth D = 28.0 m (-14..+14 along Z, front gate on +Z)
	var hw := 21.0
	var hd := 14.0
	var py := 0.34
	# Stepped stone courtyard terrace
	k.bx("qb.ashlar", -hw, -0.08, -hd, hw, py, hd, 0.02)
	k.flat("qb.kora.floor", Parts.rect2(-hw + 0.4, -hd + 0.4, hw - 0.4, hd - 0.4), py + 0.01, true)
	k.sol_floor(Parts.rect2(-hw, -hd, hw, hd), py, 1.0)

	# Front (+Z) whitewashed compound wall with Order band, articulated pilasters & central gated entry pavilion!
	for sx: float in [-1.0, 1.0]:
		var x0 := minf(sx * 3.4, sx * hw)
		var x1 := maxf(sx * 3.4, sx * hw)
		k.bx("qb.wash", x0, py, hd - 1.1, x1, py + 3.2, hd, 0.02)
		k.bx("b." + oid, x0, py + 2.45, hd - 1.16, x1, py + 2.95, hd + 0.06, 0.01)
		k.bx("qb.ashlar", x0, py + 3.2, hd - 1.22, x1, py + 3.42, hd + 0.12, 0.01)
		k.sol_box(x0, py, hd - 1.1, x1, py + 3.42, hd)
		Parts.articulate_wall_run(k, Vector3((x0 + x1) * 0.5, py, hd + 0.04), 0.0, (x1 - x0) - 0.8, 3.2, oid, false)
	# Entry Gatehouse Pavilion over +Z threshold
	for sx: float in [-1.0, 1.0]:
		Parts.battered_cube(k, "w." + oid, sx * 3.9, py, hd - 1.2, 2.2, 5.4, 2.8, 0.02)
		Parts.wall_sconce(k, Vector3(sx * 3.9, py + 3.2, hd + 0.25), 0.0, "qb.lamp")
	k.bx("qb.timber.r", -4.8, py + 4.4, hd - 2.6, 4.8, py + 5.2, hd + 0.2, 0.02)
	var gt := Parts.gilt_hip_roof(k, 0.0, py + 5.2, hd - 1.2, 8.8, 3.4, 1.8, roof_key, 0.55)
	Parts.wheel_finial(k, Vector3(0.0, gt, hd - 1.2), 0.0, 0.65)
	Parts.hanging_lantern(k, Vector3(0.0, py + 4.38, hd - 1.2), 0.65, 0.92, "qb.lamp")
	Parts.spoke_banner(k, Vector3(-6.2, 0.0, hd + 1.2), 0.0, sp, 7.6, 1.35)
	Parts.spoke_banner(k, Vector3(6.2, 0.0, hd + 1.2), 0.0, sp, 7.6, 1.35)

	# Back (-Z) Tall 2-Storey Clergy Main Hall (Grammarians' College / Archive / Granary, 24 x 9.6 m, h = 7.4 m!)
	Parts.battered_cube(k, "qb.wash", 0.0, py, -hd + 5.0, 24.0, 7.4, 9.6, 0.025)
	Parts.articulate_wall_run(k, Vector3(0.0, py, -hd + 9.85), 0.0, 22.8, 7.4, oid, true)
	Parts.articulate_wall_run(k, Vector3(0.0, py, -hd + 0.15), PI, 22.8, 7.4, oid, true)
	var mh_top := Parts.parapet_crown(k, 0.0, py + 7.4, -hd + 5.0, 23.6, 9.2, "w." + oid, "b." + oid, true, 0.68)
	var mr_top := Parts.gilt_hip_roof(k, 0.0, mh_top, -hd + 5.0, 17.5, 6.8, 2.5, roof_key, 0.85)
	Parts.wheel_finial(k, Vector3(0.0, mr_top, -hd + 5.0), 0.0, 0.78)
	# Front colonnade porch + Xanadui Syllabary College Lintel!
	for px: float in [-5.6, -2.0, 2.0, 5.6]:
		Parts.bracket_column(k, Vector3(px, py, -hd + 12.2), 4.0, 0.0, "qb.lacq.r", "qb.gilt", 0.16, true)
	k.bx("qb.timber.r", -6.2, py + 4.0, -hd + 9.6, 6.2, py + 4.45, -hd + 12.6, 0.02)
	Parts.gilt_hip_roof(k, 0.0, py + 4.45, -hd + 11.1, 12.6, 3.0, 1.25, roof_key, 0.45)
	k.panel("qb.scr.gate", Vector3(-1.9, py + 5.2, -hd + 9.90), Vector3(1.9, py + 5.2, -hd + 9.90), Vector3(1.9, py + 6.1, -hd + 9.90), Vector3(-1.9, py + 6.1, -hd + 9.90), Vector3.BACK)
	Parts.hanging_lantern(k, Vector3(0.0, py + 3.98, -hd + 11.2), 0.62, 0.88, "qb.lamp")

	# Left & Right 2-Storey Scholars' / Pilgrims' Cloister Wings (7.2 x 24.5 m, h = 5.6 m)
	for sx: float in [-1.0, 1.0]:
		var wx := sx * (hw - 3.8)
		Parts.battered_cube(k, "qb.wash", wx, py, 0.6, 7.2, 5.6, 24.2, 0.02)
		var wt_y := Parts.parapet_crown(k, wx, py + 5.6, 0.6, 7.0, 23.8, "w." + oid, "b." + oid, true, 0.52)
		# Alternating roofed dormer or glazed pavilion crown so skyline feels organic & layered!
		if (idx + int(sx > 0.0)) % 2 == 0:
			Parts.gilt_hip_roof(k, wx, wt_y, 0.6, 5.6, 12.0, 1.65, roof_key, 0.55)
		Parts.articulate_wall_run(k, Vector3(wx + sx * 3.64, py, 0.6), PI * 0.5 * sx, 23.0, 5.6, oid, true)
		Parts.articulate_wall_run(k, Vector3(wx - sx * 3.64, py, 0.6), -PI * 0.5 * sx, 22.0, 5.6, oid, true)
		# Ground-floor shaded cloister walkway columns facing into courtyard
		for cz_c: float in [-8.0, -3.5, 1.0, 5.5, 10.0]:
			Parts.bracket_column(k, Vector3(wx - sx * 5.8, py, cz_c), 3.3, 0.0, "qb.lacq.r", "qb.gilt", 0.14, true)
		k.bx("qb.timber.r", minf(wx - sx * 3.6, wx - sx * 6.0), py + 3.3, -9.8, maxf(wx - sx * 3.6, wx - sx * 6.0), py + 3.65, 11.4, 0.02)
		k.bx("b." + oid, minf(wx - sx * 3.6, wx - sx * 6.1), py + 3.65, -9.9, maxf(wx - sx * 3.6, wx - sx * 6.1), py + 4.02, 11.5, 0.01)
		Parts.hanging_lantern(k, Vector3(wx - sx * 4.8, py + 3.28, 1.0), 0.56, 0.80, "qb.lamp")

	# Courtyard Centerpiece: alternating Chorten / Offering Water Basin + 2 Kerbed Ornamental Trees + Stone Benches!
	if idx % 2 == 0:
		Parts.chorten(k, Vector3(0.0, py, 3.8), 0.78, "b." + oid)
	else:
		k.taper("qb.wet", Parts.reg_poly(8, 2.8, PI / 8.0, Vector2(0.0, 3.8)), py, Parts.reg_poly(8, 2.6, PI / 8.0, Vector2(0.0, 3.8)), py + 0.56, {"top": false})
		k.flat("qb.water.tq", Parts.reg_poly(8, 2.25, PI / 8.0, Vector2(0.0, 3.8)), py + 0.48, true)
		k.sol_cyl(Vector3(0.0, py, 3.8), 2.7, 0.6)
	for sx: float in [-1.0, 1.0]:
		Parts.kerbed_tree(k, Vector3(sx * 7.8, py, 4.2), float(idx) + sx, leaf_key, 6.2, 1.35, true, idx * 9 + int(sx + 2.0))
		Parts.stone_bench(k, Vector3(sx * 4.2, py, 8.6), PI, 2.6)
		Parts.garden_bollard_lamp(k, Vector3(sx * 3.6, py, 1.0), 0.0, "qb.lamp")
	k.pop()


## Walled 44 x 24 m Chahar-Bagh Sacred Grove & Octagonal Pilgrim Tea/Rest Pavilion (`(±96, ±186)` & `(±186, ±96)`).
static func _build_sacred_grove(k: Kit, origin: Vector3, yaw: float, sp: int, leaf_a: String, leaf_b: String, idx: int) -> void:
	var oid: String = str(QbMats.ORDERS[sp]["id"])
	k.push(k.at(origin, yaw))
	var hw := 22.0
	var hd := 12.0
	# Grounded stone border & lush mossy enclosed chahar-bagh garden floor!
	k.flat("qb.moss", Parts.rect2(-hw + 0.5, -hd + 0.5, hw - 0.5, hd - 0.5), 0.015, true)
	# Cruciform flagstone footpaths + narrow turquoise water rill running lengthwise!
	k.quad("qb.kora.floor", Vector3(-hw, 0.025, -1.8), Vector3(hw, 0.025, -1.8), Vector3(hw, 0.025, 1.8), Vector3(-hw, 0.025, 1.8), Vector3.UP)
	k.quad("qb.kora.floor", Vector3(-1.8, 0.025, -hd), Vector3(1.8, 0.025, -hd), Vector3(1.8, 0.025, hd), Vector3(-1.8, 0.025, hd), Vector3.UP)
	k.bx("qb.wet", -hw + 2.0, 0.0, -0.42, -5.0, 0.14, 0.42, 0.01)
	k.flat("qb.water.tq", Parts.rect2(-hw + 2.2, -0.26, -5.0, 0.26), 0.11, true)
	k.bx("qb.wet", 5.0, 0.0, -0.42, hw - 2.0, 0.14, 0.42, 0.01)
	k.flat("qb.water.tq", Parts.rect2(5.0, -0.26, hw - 2.2, 0.26), 0.11, true)

	# Low whitewashed garden enclosure walls (1.65 m tall) with 4 open cardinal pedestrian gateways!
	for sz: float in [-1.0, 1.0]:
		for sx: float in [-1.0, 1.0]:
			var xa := minf(sx * 2.4, sx * hw)
			var xb := maxf(sx * 2.4, sx * hw)
			k.bx("qb.wash", xa, -0.05, sz * hd - 0.34, xb, 1.62, sz * hd + 0.34, 0.02)
			k.bx("b." + oid, xa, 1.18, sz * hd - 0.38, xb, 1.48, sz * hd + 0.38, 0.01)
			k.bx("qb.ashlar", xa, 1.62, sz * hd - 0.42, xb, 1.76, sz * hd + 0.42, 0.01)
			k.sol_box(xa, 0.0, sz * hd - 0.34, xb, 1.76, sz * hd + 0.34)
		# Gateway stone piers
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * 2.6 - 0.36, -0.05, sz * hd - 0.46, sx * 2.6 + 0.36, 2.35, sz * hd + 0.46, 0.02)
			k.ball("qb.gilt", Vector3(sx * 2.6, 2.55, sz * hd), 0.15, 8)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var za := minf(sz * 2.4, sz * hd)
			var zb := maxf(sz * 2.4, sz * hd)
			k.bx("qb.wash", sx * hw - 0.34, -0.05, za, sx * hw + 0.34, 1.62, zb, 0.02)
			k.bx("b." + oid, sx * hw - 0.38, 1.18, za, sx * hw + 0.38, 1.48, zb, 0.01)
			k.bx("qb.ashlar", sx * hw - 0.42, 1.62, za, sx * hw + 0.42, 1.76, zb, 0.01)
			k.sol_box(sx * hw - 0.34, 0.0, za, sx * hw + 0.34, 1.76, zb)
		# Corner stone piers
		for sz: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * hw - 0.52, -0.05, sz * hd - 0.52, sx * hw + 0.52, 2.25, sz * hd + 0.52, 0.02)
			k.ball("qb.gilt", Vector3(sx * hw, 2.48, sz * hd), 0.16, 8)

	# Central Octagonal Pilgrim Tea & Rest Pavilion (walkable!)
	k.prism("qb.ashlar", Parts.reg_poly(8, 4.6, PI / 8.0), 0.0, 0.42)
	k.sol_floor(Parts.reg_poly(8, 4.6, PI / 8.0), 0.42, 0.8)
	for ci in range(8):
		var a := PI / 8.0 + float(ci) * PI * 0.25
		Parts.bracket_column(k, Vector3(cos(a) * 3.7, 0.42, sin(a) * 3.7), 3.45, -a, "qb.lacq.r", "qb.gilt", 0.15, true)
	k.flat("qb.coffer", Parts.reg_poly(8, 3.9, PI / 8.0), 3.85, false)
	k.taper("qb.roof.gilt" if idx % 2 == 0 else "qb.roof.tq", Parts.reg_poly(8, 5.1, PI / 8.0), 3.86, Parts.reg_poly(8, 0.28, PI / 8.0), 6.2, {"top": true})
	Parts.wheel_finial(k, Vector3(0.0, 6.2, 0.0), 0.0, 0.65)
	Parts.hanging_lantern(k, Vector3(0.0, 3.82, 0.0), 0.72, 0.96, "qb.lamp")
	Parts.stone_bench(k, Vector3(0.0, 0.42, -1.9), 0.0, 2.6)
	Parts.stone_bench(k, Vector3(0.0, 0.42, 1.9), PI, 2.6)

	# Lush Sacred Cypresses & Blossoming Fruit Trees filling all 4 chahar-bagh quadrants!
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Parts.cypress_tree(k, Vector3(sx * 16.2, 0.0, sz * 6.8), 9.2 + float((idx + int(sx + sz)) % 2) * 1.4, true, idx * 13 + int(sx * 3.0 + sz))
			Parts.kerbed_tree(k, Vector3(sx * 9.8, 0.0, sz * 6.6), float(idx) * 0.8 + sx, leaf_a if sx * sz > 0.0 else leaf_b, 6.4, 1.35, true, idx * 17 + int(sx * 5.0 + sz))
			Parts.garden_bollard_lamp(k, Vector3(sx * 6.0, 0.0, sz * 2.4), 0.0, "qb.lamp")
	k.pop()


## Charming 24 x 13 m Inner-Ring Wayside Wheel Shrine & Cypress Pocket Court (`(±58, ±108)` & `(±108, ±58)`).
static func _build_inner_shrine_pocket(k: Kit, origin: Vector3, yaw: float, sp: int, idx: int) -> int:
	var oid: String = str(QbMats.ORDERS[sp]["id"])
	k.push(k.at(origin, yaw))
	# Stone shrine plinth + low rear screen wall + roadside chorten + prayer-wheel bank + pair of tall cypresses!
	k.bx("qb.ashlar", -11.5, -0.06, -5.8, 11.5, 0.22, 5.8, 0.02)
	k.sol_floor(Parts.rect2(-11.5, -5.8, 11.5, 5.8), 0.22, 0.8)
	# Rear whitewashed screen wall with Order tile inset
	k.bx("qb.wash", -11.2, 0.22, 4.8, 11.2, 2.55, 5.5, 0.02)
	k.bx("b." + oid, -11.25, 2.02, 4.76, 11.25, 2.40, 5.54, 0.01)
	k.bx("qb.ashlar", -11.35, 2.55, 4.70, 11.35, 2.74, 5.60, 0.01)
	k.sol_box(-11.2, 0.22, 4.8, 11.2, 2.74, 5.5)
	# Center Chorten flanked by twin prayer-wheel banks & cypresses
	Parts.chorten(k, Vector3(0.0, 0.22, 1.2), 0.86, "b." + oid)
	var pw := 0
	pw += Parts.prayer_wheel_bank(k, Vector3(-5.8, 0.22, 4.1), 0.0, 5.8, 6, 0.19, 0.66)
	pw += Parts.prayer_wheel_bank(k, Vector3(5.8, 0.22, 4.1), 0.0, 5.8, 6, 0.19, 0.66)
	for sx: float in [-1.0, 1.0]:
		Parts.cypress_tree(k, Vector3(sx * 9.2, 0.22, -2.2), 9.6, true, idx * 7 + int(sx + 2.0))
		Parts.stone_bench(k, Vector3(sx * 5.2, 0.22, -3.4), 0.0, 2.6)
		Parts.garden_bollard_lamp(k, Vector3(sx * 3.0, 0.22, -4.4), 0.0, "qb.lamp")
	k.pop()
	return pw


## Secondary paved stone footpaths & narrow turquoise stone water rills knitting the whole Precinct mandala!
static func _build_secondary_paths_and_rills(k: Kit) -> void:
	# Cross-streets at x = ±38 m (between Cardinal Monasteries & Clergy Cloisters) and z = ±38 m
	for sx: float in [-1.0, 1.0]:
		k.quad("qb.ave.floor", Vector3(sx * 38.0 - 2.6, -0.025, -206.0), Vector3(sx * 38.0 + 2.6, -0.025, -206.0),
			Vector3(sx * 38.0 + 2.6, -0.025, -98.0), Vector3(sx * 38.0 - 2.6, -0.025, -98.0), Vector3.UP)
		k.quad("qb.ave.floor", Vector3(sx * 38.0 - 2.6, -0.025, 98.0), Vector3(sx * 38.0 + 2.6, -0.025, 98.0),
			Vector3(sx * 38.0 + 2.6, -0.025, 206.0), Vector3(sx * 38.0 - 2.6, -0.025, 206.0), Vector3.UP)
		k.quad("qb.ave.floor", Vector3(-206.0, -0.025, sx * 38.0 - 2.6), Vector3(-98.0, -0.025, sx * 38.0 - 2.6),
			Vector3(-98.0, -0.025, sx * 38.0 + 2.6), Vector3(-206.0, -0.025, sx * 38.0 + 2.6), Vector3.UP)
		k.quad("qb.ave.floor", Vector3(98.0, -0.025, sx * 38.0 - 2.6), Vector3(206.0, -0.025, sx * 38.0 - 2.6),
			Vector3(206.0, -0.025, sx * 38.0 + 2.6), Vector3(98.0, -0.025, sx * 38.0 + 2.6), Vector3.UP)
		# Roadside chortens & electrified bollards at the 8 outer cross-street junctions (x = ±38, z = ±184) & (±184, ±38)
		for sz: float in [-1.0, 1.0]:
			Parts.chorten(k, Vector3(sx * 38.0, 0.0, sz * 186.0), 0.72)
			Parts.chorten(k, Vector3(sx * 186.0, 0.0, sz * 38.0), 0.72)
			Parts.electric_lamp_post(k, Vector3(sx * 43.0, 0.0, sz * 186.0), 0.0, 4.4, false)
			Parts.electric_lamp_post(k, Vector3(sx * 186.0, 0.0, sz * 43.0), 0.0, 4.4, false)
