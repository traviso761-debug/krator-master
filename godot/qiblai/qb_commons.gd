extends RefCounted
## SACRED PRECINCT CLERGY BLOCKS, WALLED CHAHAR-BAGH GROVES, CONCENTRIC INNER MANDALA WALL & PARKLANDS (`godot/qiblai/qb_commons.gd`).
## Restores HTML Qiblai's iconic nested-squares silhouette & lush Vale greenery inside the ±218 m Sacred Precinct:
##   1. Lush emerald Vale park lawns (`qb.lawn`) filling the inter-spoke precinct sectors (replacing sterile stone expanses!),
##      rimmed by dressed ashlar retaining terraces (±218.2 m) and calm travertine/flagstone pilgrim cross-streets.
##   2. CONTINUOUS CONCENTRIC SACRED PRECINCT RING WALL (±216.8 m): whitewashed maroon-banded Tibetan wall with 4 Corner
##      Watch-Bastions and 4 Grand Arched Cardinal Ring Gate Towers — creating an unmistakable Box-Within-Box mandala!
##   3. Low whitewashed maroon-banded avenue enclosure walls with arched wickets & vibrant woven silk pilgrim market awnings.
##   4. 8 Bespoke Sector-Colored CLERGY CLOISTER COMPLEXES (`(±58, ±144)` & `(±144, ±58)`): Grammarians' Colleges,
##      Temple Granaries, Pilgrims' Hostels & Scribes' Courts matching the 8 Orders.
##   5. 8 Walled CHAHAR-BAGH SACRED GROVES (`(±96, ±186)` & `(±186, ±96)`) & 8 Inner-Ring WAYSIDE WHEEL SHRINE COURTS.

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")


static func build(parent: Node3D, mats: QbMats, _body: StaticBody3D, y_precinct: float, lights_out: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "SacredPrecinctCommons"
	root.position = Vector3(0.0, y_precinct, 0.0)
	parent.add_child(root)

	var k := Kit.new()

	# 1. Lush Verdant Vale Park Lawn Base across the ±217.5 m Sacred Precinct (avenues, rings, monasteries & gardens sit cleanly proud on top!)
	#    Turns the barren sterile stone desert back into lush terraced sacred monastery parklands!
	var apron_sq := Parts.rect2(-217.5, -217.5, 217.5, 217.5)
	k.flat("qb.lawn", apron_sq, -0.048, true)
	# Dressed ashlar retaining face stepping down smoothly from Precinct (±217.5) toward Outer Lay City (-1.6 m)
	k.taper("qb.ashlar", Parts.rect2(-218.2, -218.2, 218.2, 218.2), -2.2, apron_sq, -0.048, {"top": false})
	k.sol_floor(apron_sq, -0.048, 1.8)

	# 2. CONTINUOUS CONCENTRIC SACRED PRECINCT INNER RING WALL (±216.6 m) + 4 Corner Bastions + 4 Cardinal Ring Gate Towers!
	_build_precinct_ring_wall(k, root, lights_out)

	# 3. Low Whitewashed Avenue Enclosure Walls with Maroon Bands, Arched Wickets & Woven Market/Pilgrim Shade Awnings!
	_build_avenue_enclosure_walls(k)

	# 4. 8 Sector-Colored Clergy-Ring Cloister Complexes (`(±58, ±144)` & `(±144, ±58)`)
	var clergy_specs := [
		[58.0,  -144.0, -PI * 0.5, 0, "qb.roof.gilt",  "lf.cherry"],
		[-58.0, -144.0,  PI * 0.5, 7, "qb.roof.cel",   "lf.white"],
		[144.0,  -58.0,  0.0,      1, "qb.roof.slate", "lf.ginkgo"],
		[144.0,   58.0,  PI,       2, "qb.roof.gilt",  "lf.ginkgo"],
		[58.0,   144.0, -PI * 0.5, 3, "qb.roof.cel",   "lf.green"],
		[-58.0,  144.0,  PI * 0.5, 4, "qb.roof.tq",    "lf.green"],
		[-144.0,  58.0,  PI,       5, "qb.roof.tq",    "lf.violet"],
		[-144.0, -58.0,  0.0,      6, "qb.roof.slate", "lf.violet"],
	]
	for ci in range(clergy_specs.size()):
		var cs: Array = clergy_specs[ci]
		var cx := float(cs[0])
		var cz := float(cs[1])
		var yaw := float(cs[2])
		var sp := int(cs[3])
		_build_clergy_cloister(k, Vector3(cx, 0.0, cz), yaw, sp, str(cs[4]), str(cs[5]), ci)
		var gv: Vector3 = QbMats.ORDERS[sp]["glow"]
		var col := Color(gv.x, gv.y, gv.z).lerp(Color(1.0, 0.78, 0.42), 0.65)
		Parts.add_light(root, lights_out, Vector3(cx, 5.2, cz), col, 0.0, 4.4, 26.0, false, 1.52)

	# 5. 8 Walled Chahar-Bagh Sacred Groves & Octagonal Pilgrim Tea/Rest Pavilions (`(±96, ±186)` & `(±186, ±96)`)
	#    (Lush multi-species canopies planted inside by `qb_flora.gd` MultiMesh!)
	var grove_specs := [
		[96.0,  -186.0, 0.0,       0], [-96.0, -186.0, 0.0,       7],
		[186.0,  -96.0, PI * 0.5,  1], [186.0,   96.0, PI * 0.5,  2],
		[96.0,   186.0, PI,        3], [-96.0,  186.0, PI,        4],
		[-186.0,  96.0, -PI * 0.5, 5], [-186.0, -96.0, -PI * 0.5, 6],
	]
	for gi in range(grove_specs.size()):
		var gs: Array = grove_specs[gi]
		var gx := float(gs[0])
		var gz := float(gs[1])
		_build_sacred_grove(k, Vector3(gx, 0.0, gz), float(gs[2]), int(gs[3]), gi)
		Parts.add_light(root, lights_out, Vector3(gx, 4.4, gz), Color(1.0, 0.80, 0.44), 0.0, 4.0, 24.0, false, 1.52)

	# 6. 8 Inner-Ring Wayside Wheel Shrines & Pilgrim Courts (`(±58, ±108)` & `(±108, ±58)`)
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

	# 7. Secondary Stone Pilgrim Cross-Footpaths & Woven Market Shade Stalls
	_build_secondary_paths_and_stalls(k)

	var sb := Parts.make_body(root, "CommonsCol")
	var st := k.build(root, mats, sb, 1)
	return {"tris": int(st["tris"]), "prayer_wheels": pw_cnt, "clergy_cloisters": 8, "sacred_groves": 8, "shrine_pockets": 8}


## Concentric Whitewashed Maroon-Banded Sacred Precinct Ring Wall (`half = 216.6 m`) with 4 Corner Watch Bastions
## and 4 Monumental Arched Cardinal Ring Gate Towers — restores Qiblai's unmistakable nested-squares mandala silhouette!
static func _build_precinct_ring_wall(k: Kit, root: Node3D, lights_out: Array) -> void:
	var R := 216.6
	var card_spokes := [4, 2, 0, 6]
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var oid: String = str(QbMats.ORDERS[card_spokes[side_i]]["id"])
		k.push(k.at(Vector3.ZERO, yaw))
		# Continuous whitewashed Tibetan precinct ring wall on both sides of the 20 m Cardinal Avenue Gate (`u = 12.5..212.5`)!
		for sx: float in [-1.0, 1.0]:
			var xa := minf(sx * 12.6, sx * (R - 4.0))
			var xb := maxf(sx * 12.6, sx * (R - 4.0))
			# Ashlar base plinth + battered limewash wall + crisp maroon twig-band + gilt cornice coping
			k.bx("qb.ashlar", xa, -0.15, R - 0.85, xb, 0.95, R + 0.85, 0.02)
			k.bx("qb.wash", xa, 0.95, R - 0.72, xb, 3.35, R + 0.72, 0.02)
			k.bx("qb.band", xa, 2.75, R - 0.78, xb, 3.22, R + 0.78, 0.01)
			k.bx("qb.ashlar", xa, 3.35, R - 0.84, xb, 3.62, R + 0.84, 0.01)
			k.sol_box(xa, 0.0, R - 0.80, xb, 3.62, R + 0.80)
			# Rhythmic stone buttress pilasters & golden finial bosses every 22 m along the ring wall!
			var u := 26.0
			while u <= R - 16.0:
				var px := sx * u
				k.bx("qb.ashlar", px - 0.58, -0.1, R - 0.96, px + 0.58, 3.88, R + 0.96, 0.02)
				k.ball("qb.gilt", Vector3(px, 4.12, R), 0.22, 8)
				u += 22.0
		# Grand Arched Precinct Ring Gate Tower spanning the Cardinal Avenue at z = +R!
		for sx: float in [-1.0, 1.0]:
			var tx := sx * 12.0
			Parts.battered_cube(k, "qb.ashlar", tx, -0.1, R, 4.4, 2.2, 5.2, 0.025)
			var ttop := Parts.battered_cube(k, "qb.wash", tx, 2.1, R, 4.2, 6.2, 5.0, 0.025)
			var py := Parts.parapet_crown(k, tx, 8.3, R, ttop.x, ttop.y, "qb.wash", "qb.band", true, 0.65)
			Parts.gilt_hip_roof(k, tx, py, R, ttop.x * 0.85, ttop.y * 0.85, 1.9, "qb.roof.gilt", 0.55)
			Parts.tibetan_window(k, Vector3(tx, 4.8, R + 2.45), 0.0, 0.95, 1.35, "tr." + oid, "qb.win")
			Parts.tibetan_window(k, Vector3(tx, 4.8, R - 2.45), PI, 0.95, 1.35, "tr." + oid, "qb.win")
		# Connecting upper gate lintel hall & radial stone arch framing the avenue cleanly!
		Parts.parabolic_voussoir_arch(k, Vector3(0.0, 0.0, R), 0.0, 9.6, 7.6, 3.6, oid, 0.2, 16)
		k.bx("qb.wash", -9.8, 7.6, R - 1.9, 9.8, 9.8, R + 1.9, 0.02)
		k.bx("qb.band", -10.0, 9.2, R - 2.0, 10.0, 9.82, R + 2.0, 0.01)
		var gtop := Parts.gilt_hip_roof(k, 0.0, 9.82, R, 14.5, 4.2, 2.2, "qb.roof.gilt", 0.72)
		Parts.wheel_finial(k, Vector3(0.0, gtop, R), 0.0, 0.92)
		Parts.hanging_lantern(k, Vector3(0.0, 7.55, R), 0.85, 1.10, "qb.lamp")
		k.pop()

		# Corner Square Watch-Pavilion Bastion at (+R, +R) rotated per quadrant!
		var ca := yaw + PI * 0.25
		var cx := signf(sin(ca)) * R
		var cz := signf(cos(ca)) * R
		Parts.battered_cube(k, "qb.ashlar", cx, -0.15, cz, 7.8, 2.2, 7.8, 0.03)
		var ct := Parts.battered_cube(k, "qb.wash", cx, 2.05, cz, 7.4, 4.8, 7.4, 0.025)
		var cpy := Parts.parapet_crown(k, cx, 6.85, cz, ct.x, ct.y, "qb.wash", "qb.band", true, 0.65)
		Parts.gilt_hip_roof(k, cx, cpy, cz, 5.8, 5.8, 2.1, "qb.roof.tq", 0.65)
		Parts.add_light(root, lights_out, Vector3(cx, 8.8, cz), Color(1.0, 0.78, 0.42), 0.0, 4.2, 24.0, false, 1.50)


static func _build_avenue_enclosure_walls(k: Kit) -> void:
	var card_spokes := [4, 2, 0, 6]
	var cloth_keys := ["qb.rug.cr", "qb.rug.go", "qb.azure.cloth", "qb.jade.cloth"]
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var oid: String = str(QbMats.ORDERS[card_spokes[side_i]]["id"])
		k.push(k.at(Vector3.ZERO, yaw))
		for sx: float in [-1.0, 1.0]:
			var wx := sx * 10.75
			for seg: Array in [[99.0, 116.5], [172.0, 193.5]]:
				var z0: float = seg[0]
				var z1: float = seg[1]
				var zm := (z0 + z1) * 0.5
				for ez: float in [-1.0, 1.0]:
					var za := (zm + 1.4) if ez > 0.0 else z0
					var zb := z1 if ez > 0.0 else (zm - 1.4)
					k.bx("qb.wash", wx - 0.36, -0.05, za, wx + 0.36, 2.05, zb, 0.02)
					k.bx("b." + oid, wx - 0.40, 1.48, za, wx + 0.40, 1.84, zb, 0.01)
					k.bx("qb.ashlar", wx - 0.46, 2.05, za - 0.05, wx + 0.46, 2.22, zb + 0.05, 0.01)
					k.sol_box(wx - 0.36, 0.0, za, wx + 0.36, 2.22, zb)
				for ez: float in [-1.0, 1.0]:
					k.bx("qb.ashlar", wx - 0.52, -0.05, zm + ez * 1.68 - 0.34, wx + 0.52, 2.75, zm + ez * 1.68 + 0.34, 0.02)
					k.ball("qb.gilt", Vector3(wx, 2.98, zm + ez * 1.68), 0.16, 8)
				Parts.gilt_hip_roof(k, wx, 2.76, zm, 1.55, 4.1, 0.95, "qb.roof.gilt", 0.35)
				Parts.hanging_lantern(k, Vector3(wx, 2.72, zm), 0.42, 0.68, "qb.lamp")
				for ez_end: float in [z0, z1]:
					k.bx("qb.ashlar", wx - 0.52, -0.05, ez_end - 0.42, wx + 0.52, 2.55, ez_end + 0.42, 0.02)
					k.ball("qb.gilt", Vector3(wx, 2.78, ez_end), 0.18, 8)
			# Lived-in woven silk pilgrim tea & incense shade stall right beside the outer avenue walk!
			Parts.market_awning(k, Vector3(sx * 13.6, 0.0, 182.0), -PI * 0.5 * sx, 4.2, 2.6, cloth_keys[(side_i + int(sx > 0.0)) % cloth_keys.size()])
		k.pop()


static func _build_clergy_cloister(k: Kit, origin: Vector3, yaw: float, sp: int, roof_key: String, leaf_key: String, idx: int) -> void:
	var oid: String = str(QbMats.ORDERS[sp]["id"])
	k.push(k.at(origin, yaw))
	var hw := 21.0
	var hd := 14.0
	var py := 0.34
	k.bx("qb.ashlar", -hw, -0.08, -hd, hw, py, hd, 0.02)
	k.flat("qb.court.floor", Parts.rect2(-hw + 0.4, -hd + 0.4, hw - 0.4, hd - 0.4), py + 0.01, true)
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
	for sx: float in [-1.0, 1.0]:
		Parts.battered_cube(k, "w." + oid, sx * 3.9, py, hd - 1.2, 2.2, 5.4, 2.8, 0.02)
		Parts.wall_sconce(k, Vector3(sx * 3.9, py + 3.2, hd + 0.25), 0.0, "qb.lamp")
	k.bx("qb.timber.r", -4.8, py + 4.4, hd - 2.6, 4.8, py + 5.2, hd + 0.2, 0.02)
	var gt := Parts.gilt_hip_roof(k, 0.0, py + 5.2, hd - 1.2, 8.8, 3.4, 1.8, roof_key, 0.55)
	Parts.wheel_finial(k, Vector3(0.0, gt, hd - 1.2), 0.0, 0.65)
	Parts.hanging_lantern(k, Vector3(0.0, py + 4.38, hd - 1.2), 0.65, 0.92, "qb.lamp")
	Parts.spoke_banner(k, Vector3(-6.2, 0.0, hd + 1.2), 0.0, sp, 7.6, 1.35)
	Parts.spoke_banner(k, Vector3(6.2, 0.0, hd + 1.2), 0.0, sp, 7.6, 1.35)

	# Back (-Z) Tall 2-Storey Clergy Main Hall
	Parts.battered_cube(k, "qb.wash", 0.0, py, -hd + 5.0, 24.0, 7.4, 9.6, 0.025)
	Parts.articulate_wall_run(k, Vector3(0.0, py, -hd + 9.85), 0.0, 22.8, 7.4, oid, true)
	Parts.articulate_wall_run(k, Vector3(0.0, py, -hd + 0.15), PI, 22.8, 7.4, oid, true)
	var mh_top := Parts.parapet_crown(k, 0.0, py + 7.4, -hd + 5.0, 23.6, 9.2, "w." + oid, "b." + oid, true, 0.68)
	var mr_top := Parts.gilt_hip_roof(k, 0.0, mh_top, -hd + 5.0, 17.5, 6.8, 2.5, roof_key, 0.85)
	Parts.wheel_finial(k, Vector3(0.0, mr_top, -hd + 5.0), 0.0, 0.78)
	for px: float in [-5.6, -2.0, 2.0, 5.6]:
		Parts.bracket_column(k, Vector3(px, py, -hd + 12.2), 4.0, 0.0, "qb.lacq.r", "qb.gilt", 0.16, true)
	k.bx("qb.timber.r", -6.2, py + 4.0, -hd + 9.6, 6.2, py + 4.45, -hd + 12.6, 0.02)
	Parts.gilt_hip_roof(k, 0.0, py + 4.45, -hd + 11.1, 12.6, 3.0, 1.25, roof_key, 0.45)
	k.panel("qb.scr.gate", Vector3(-1.9, py + 5.2, -hd + 9.90), Vector3(1.9, py + 5.2, -hd + 9.90), Vector3(1.9, py + 6.1, -hd + 9.90), Vector3(-1.9, py + 6.1, -hd + 9.90), Vector3.BACK)
	Parts.hanging_lantern(k, Vector3(0.0, py + 3.98, -hd + 11.2), 0.62, 0.88, "qb.lamp")

	# Left & Right 2-Storey Scholars' / Pilgrims' Cloister Wings
	for sx: float in [-1.0, 1.0]:
		var wx := sx * (hw - 3.8)
		Parts.battered_cube(k, "qb.wash", wx, py, 0.6, 7.2, 5.6, 24.2, 0.02)
		var wt_y := Parts.parapet_crown(k, wx, py + 5.6, 0.6, 7.0, 23.8, "w." + oid, "b." + oid, true, 0.52)
		if (idx + int(sx > 0.0)) % 2 == 0:
			Parts.gilt_hip_roof(k, wx, wt_y, 0.6, 5.6, 12.0, 1.65, roof_key, 0.55)
		Parts.articulate_wall_run(k, Vector3(wx + sx * 3.64, py, 0.6), PI * 0.5 * sx, 23.0, 5.6, oid, true)
		Parts.articulate_wall_run(k, Vector3(wx - sx * 3.64, py, 0.6), -PI * 0.5 * sx, 22.0, 5.6, oid, true)
		for cz_c: float in [-8.0, -3.5, 1.0, 5.5, 10.0]:
			Parts.bracket_column(k, Vector3(wx - sx * 5.8, py, cz_c), 3.3, 0.0, "qb.lacq.r", "qb.gilt", 0.14, true)
		k.bx("qb.timber.r", minf(wx - sx * 3.6, wx - sx * 6.0), py + 3.3, -9.8, maxf(wx - sx * 3.6, wx - sx * 6.0), py + 3.65, 11.4, 0.02)
		k.bx("b." + oid, minf(wx - sx * 3.6, wx - sx * 6.1), py + 3.65, -9.9, maxf(wx - sx * 3.6, wx - sx * 6.1), py + 4.02, 11.5, 0.01)
		Parts.hanging_lantern(k, Vector3(wx - sx * 4.8, py + 3.28, 1.0), 0.56, 0.80, "qb.lamp")

	# Courtyard Centerpiece: alternating Chorten / Water Basin + Lush Planted Garden Beds!
	if idx % 2 == 0:
		Parts.chorten(k, Vector3(0.0, py, 3.8), 0.78, "b." + oid)
	else:
		k.taper("qb.wet", Parts.reg_poly(8, 2.8, PI / 8.0, Vector2(0.0, 3.8)), py, Parts.reg_poly(8, 2.6, PI / 8.0, Vector2(0.0, 3.8)), py + 0.56, {"top": false})
		k.flat("qb.water.tq", Parts.reg_poly(8, 2.25, PI / 8.0, Vector2(0.0, 3.8)), py + 0.48, true)
		k.sol_cyl(Vector3(0.0, py, 3.8), 2.7, 0.6)
	for sx: float in [-1.0, 1.0]:
		Parts.kerbed_tree(k, Vector3(sx * 7.8, py, 4.2), float(idx) + sx, leaf_key, 6.8, 1.55, true, idx * 9 + int(sx + 2.0))
		Parts.stone_bench(k, Vector3(sx * 4.2, py, 8.6), PI, 2.6)
		Parts.garden_bollard_lamp(k, Vector3(sx * 3.6, py, 1.0), 0.0, "qb.lamp")
	k.pop()


## Walled 44 x 24 m Chahar-Bagh Sacred Grove & Octagonal Pilgrim Tea/Rest Pavilion (`(±96, ±186)` & `(±186, ±96)`).
## Dense multi-species canopies are planted cleanly inside all 4 quadrants by `qb_flora.gd` MultiMesh!
static func _build_sacred_grove(k: Kit, origin: Vector3, yaw: float, sp: int, idx: int) -> void:
	var oid: String = str(QbMats.ORDERS[sp]["id"])
	k.push(k.at(origin, yaw))
	var hw := 22.0
	var hd := 12.0
	k.flat("qb.lawn", Parts.rect2(-hw + 0.4, -hd + 0.4, hw - 0.4, hd - 0.4), 0.015, true)
	# Cruciform calm travertine footpaths + narrow turquoise water rill running lengthwise!
	k.quad("qb.court.floor", Vector3(-hw, 0.025, -1.8), Vector3(hw, 0.025, -1.8), Vector3(hw, 0.025, 1.8), Vector3(-hw, 0.025, 1.8), Vector3.UP)
	k.quad("qb.court.floor", Vector3(-1.8, 0.025, -hd), Vector3(1.8, 0.025, -hd), Vector3(1.8, 0.025, hd), Vector3(-1.8, 0.025, hd), Vector3.UP)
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
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Parts.garden_bollard_lamp(k, Vector3(sx * 6.0, 0.0, sz * 2.4), 0.0, "qb.lamp")
	k.pop()


static func _build_inner_shrine_pocket(k: Kit, origin: Vector3, yaw: float, sp: int, idx: int) -> int:
	var oid: String = str(QbMats.ORDERS[sp]["id"])
	k.push(k.at(origin, yaw))
	k.bx("qb.ashlar", -11.5, -0.06, -5.8, 11.5, 0.22, 5.8, 0.02)
	k.sol_floor(Parts.rect2(-11.5, -5.8, 11.5, 5.8), 0.22, 0.8)
	k.bx("qb.wash", -11.2, 0.22, 4.8, 11.2, 2.55, 5.5, 0.02)
	k.bx("b." + oid, -11.25, 2.02, 4.76, 11.25, 2.40, 5.54, 0.01)
	k.bx("qb.ashlar", -11.35, 2.55, 4.70, 11.35, 2.74, 5.60, 0.01)
	k.sol_box(-11.2, 0.22, 4.8, 11.2, 2.74, 5.5)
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


static func _build_secondary_paths_and_stalls(k: Kit) -> void:
	for sx: float in [-1.0, 1.0]:
		k.quad("qb.ave.floor", Vector3(sx * 38.0 - 2.6, -0.025, -206.0), Vector3(sx * 38.0 + 2.6, -0.025, -206.0),
			Vector3(sx * 38.0 + 2.6, -0.025, -98.0), Vector3(sx * 38.0 - 2.6, -0.025, -98.0), Vector3.UP)
		k.quad("qb.ave.floor", Vector3(sx * 38.0 - 2.6, -0.025, 98.0), Vector3(sx * 38.0 + 2.6, -0.025, 98.0),
			Vector3(sx * 38.0 + 2.6, -0.025, 206.0), Vector3(sx * 38.0 - 2.6, -0.025, 206.0), Vector3.UP)
		k.quad("qb.ave.floor", Vector3(-206.0, -0.025, sx * 38.0 - 2.6), Vector3(-98.0, -0.025, sx * 38.0 - 2.6),
			Vector3(-98.0, -0.025, sx * 38.0 + 2.6), Vector3(-206.0, -0.025, sx * 38.0 + 2.6), Vector3.UP)
		k.quad("qb.ave.floor", Vector3(98.0, -0.025, sx * 38.0 - 2.6), Vector3(206.0, -0.025, sx * 38.0 - 2.6),
			Vector3(206.0, -0.025, sx * 38.0 + 2.6), Vector3(98.0, -0.025, sx * 38.0 + 2.6), Vector3.UP)
		for sz: float in [-1.0, 1.0]:
			Parts.chorten(k, Vector3(sx * 38.0, 0.0, sz * 186.0), 0.72)
			Parts.chorten(k, Vector3(sx * 186.0, 0.0, sz * 38.0), 0.72)
			Parts.electric_lamp_post(k, Vector3(sx * 43.0, 0.0, sz * 186.0), 0.0, 4.4, false)
			Parts.electric_lamp_post(k, Vector3(sx * 186.0, 0.0, sz * 43.0), 0.0, 4.4, false)
			# Weaving stone pilgrim footpaths & shimmering turquoise stone water-rills connecting Sacred Groves, Clergy Courts & Corner Gardens (eliminates bare green turf voids in `01`/`31`!)
			var gx_a := sx * 38.0
			var gx_b := sx * 149.0
			var gz_p := sz * 186.0
			k.quad("qb.ave.floor", Vector3(minf(gx_a, gx_b), -0.022, gz_p - 2.1), Vector3(maxf(gx_a, gx_b), -0.022, gz_p - 2.1),
				Vector3(maxf(gx_a, gx_b), -0.022, gz_p + 2.1), Vector3(minf(gx_a, gx_b), -0.022, gz_p + 2.1), Vector3.UP)
			k.quad("qb.ave.floor", Vector3(sz * 186.0 - 2.1, -0.022, minf(gx_a, gx_b)), Vector3(sz * 186.0 + 2.1, -0.022, minf(gx_a, gx_b)),
				Vector3(sz * 186.0 + 2.1, -0.022, maxf(gx_a, gx_b)), Vector3(sz * 186.0 - 2.1, -0.022, maxf(gx_a, gx_b)), Vector3.UP)
			# Narrow stone-kerbed sparkling irrigation rills running parallel alongside the inner park garden paths!
			k.bx("qb.wet", minf(sx * 42.0, sx * 144.0), -0.04, sz * 165.0 - 0.85, maxf(sx * 42.0, sx * 144.0), 0.08, sz * 165.0 + 0.85, 0.01)
			k.flat("qb.water.clear", Parts.rect2(minf(sx * 42.5, sx * 143.5), sz * 165.0 - 0.55, maxf(sx * 42.5, sx * 143.5), sz * 165.0 + 0.55), 0.05, true)
			k.bx("qb.wet", sz * 165.0 - 0.85, -0.04, minf(sx * 42.0, sx * 144.0), sz * 165.0 + 0.85, 0.08, maxf(sx * 42.0, sx * 144.0), 0.01)
			k.flat("qb.water.clear", Parts.rect2(sz * 165.0 - 0.55, minf(sx * 42.5, sx * 143.5), sz * 165.0 + 0.55, maxf(sx * 42.5, sx * 143.5)), 0.05, true)
