extends RefCounted
## KORA SQUARE & CARDINAL / DIAGONAL PROCESSIONAL AVENUES (`godot/qiblai/qb_kora_avenues.gd`).
## Urban-planning heart of Qiblai's Sacred Precinct:
##   - Kora Square (±82 m at Y_KORA): sound-grid mandala stone paving, dedicated circumambulation ring,
##     rainwater drainage runnels & bronze grates, 4 ablution/offering water basins, 4 corner shade pavilions
##     with chortens, 8 Xanadui script Decree steles, continuous covered Kora prayer-wheel arcades with
##     hundreds of copper/gilt prayer drums, 8 rotating Hero Great Prayer Wheels, 4 Grand Kora Gateways,
##     and 2.2 m ashlar retaining terraces with cardinal & diagonal staircases down to Y_PRECINCT.
##   - Cardinal Avenues (N, E, S, W, 20 m wide) & Diagonal Avenues (NE, SE, SW, NW, 12 m wide) + Inner (±94 m)
##     & Outer (±212 m) Sacred Ring Promenades: patterned stone carpets, stepped kerbs, drainage channels,
##     kerbed soil tree planters, Order banner pylons, ceremonial threshold gates, and electrified lamp standards.

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")

const KORA_HALF := 82.0
const ARC_R := 69.5         # Centerline radius of the covered Kora prayer-wheel arcades (r=66..73 m)
const PRECINCT_DROP := 2.20 # Kora terrace height above Sacred Precinct (Monasteries & Gardens)


static func build(parent: Node3D, mats: QbMats, body: StaticBody3D, y_kora: float, y_precinct: float, lights_out: Array, wheels_out: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "KoraAndAvenues"
	root.position = Vector3(0.0, y_kora, 0.0)
	parent.add_child(root)

	var k := Kit.new()
	var drop := y_precinct - y_kora   # -2.20 m in local coordinates
	var pw_cnt := 0

	# 1. Kora Square Sound-Grid Mandala Paving, Retaining Terrace, Drainage Runnels & Ablution Basins
	_build_kora_plaza(k, drop)

	# 2. Continuous Covered Kora Prayer-Wheel Arcades, 4 Kora Gateways & 8 Steles
	pw_cnt += _build_kora_arcades_and_gates(k, drop)

	# 3. Cardinal Avenues, Diagonal Avenues & Sacred Ring Promenades (at y = drop)
	_build_avenues(k, drop)

	var sb := Parts.make_body(root, "KoraCol")
	var st := k.build(root, mats, sb, 1)

	# 4. 8 Rotating Hero Great Prayer Wheels along Kora Square (flanking the 4 Cardinal Kora Gate Courts!)
	var wheel_spots := [
		Vector3(-12.5, 0.0, 61.5), Vector3(12.5, 0.0, 61.5),
		Vector3(-12.5, 0.0, -61.5), Vector3(12.5, 0.0, -61.5),
		Vector3(61.5, 0.0, -12.5), Vector3(61.5, 0.0, 12.5),
		Vector3(-61.5, 0.0, -12.5), Vector3(-61.5, 0.0, 12.5),
	]
	for wi in range(wheel_spots.size()):
		var piv := Parts.make_rotating_great_wheel(root, mats, sb, "KoraHeroWheel_%d" % wi, wheel_spots[wi], 1.18, 3.1)
		wheels_out.append({"node": piv, "speed": 0.28 if wi % 2 == 0 else -0.28})
		pw_cnt += 1

	# 5. Electrified Night Lighting (Kora Arcades, Gateways, Basins & Avenues)
	_build_lights(root, drop, lights_out)

	return {
		"tris": int(st["tris"]),
		"prayer_wheels": pw_cnt,
		"walk_probes": [
			Vector3(0.0, y_kora, 52.0),         # South Kora circumambulation ring
			Vector3(0.0, y_kora, 58.0),         # Exact qiblai_test.gd walker test point!
			Vector3(52.0, y_kora, 0.0),         # East Kora ring
			Vector3(0.0, y_precinct, 100.0),    # South Cardinal Avenue
			Vector3(100.0, y_precinct, 0.0),    # East Cardinal Avenue
			Vector3(96.0, y_precinct, -96.0),   # NE Diagonal Avenue
		],
	}


static func _build_kora_plaza(k: Kit, drop: float) -> void:
	var H := KORA_HALF
	# Main dead-flat Kora Square ashlar slab + thick retaining terrace walls down to below Precinct level
	var sq := Parts.rect2(-H, -H, H, H)
	k.flat("qb.kora.floor", sq, 0.0, true)
	k.sol_floor(sq, 0.0, 2.6)
	# Dressed ashlar retaining cliff faces around all 4 sides of Kora Square (y = drop - 1.2 .. 0.0)
	k.taper("qb.ashlar", Parts.rect2(-H - 0.55, -H - 0.55, H + 0.55, H + 0.55), drop - 1.2, sq, 0.0, {"top": false})
	# Low dressed coping rim along retaining edge (gapped at cardinal & diagonal stairs)
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.plinth", minf(sx * 9.5, sx * (H - 8.0)), 0.0, H - 0.75, maxf(sx * 9.5, sx * (H - 8.0)), 0.78, H, 0.02)
			k.bx("qb.gilt.m", minf(sx * 9.5, sx * (H - 8.0)), 0.78, H - 0.78, maxf(sx * 9.5, sx * (H - 8.0)), 0.86, H + 0.02, 0.01)
			k.sol_box(minf(sx * 9.5, sx * (H - 8.0)), 0.0, H - 0.75, maxf(sx * 9.5, sx * (H - 8.0)), 0.86, H)
		# Cardinal terrace stairway dropping 2.2 m from z = H to z = H + 5.2 (SnKit climbs -Z!)
		k.stair("qb.ashlar", 0.0, drop, H + 5.2, 13.0, -drop / 13.0, 5.2 / 13.0, 13, {"nose": "qb.gilt.m"})
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * 7.0 - 0.55, drop - 0.4, H - 0.2, sx * 7.0 + 0.55, 0.92, H + 5.6, 0.03)
			k.sol_box(sx * 7.0 - 0.55, drop, H - 0.2, sx * 7.0 + 0.55, 0.92, H + 5.6)
			Parts.electric_lamp_post(k, Vector3(sx * 7.0, 0.92, H + 0.35), 0.0, 3.6, false)
		k.pop()

	# Diagonal terrace stairways at the 4 corners of Kora Square (connecting to the 4 Diagonal Avenues!)
	for di in range(4):
		var yaw := float(di) * PI * 0.5 + PI * 0.25
		k.push(k.at(Vector3.ZERO, yaw))
		var r_edge := H * 1.40   # ~114.8 m diagonal corner projection
		k.stair("qb.ashlar", 0.0, drop, r_edge + 5.2, 8.6, -drop / 13.0, 5.2 / 13.0, 13, {"nose": "qb.gilt.m"})
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * 4.8 - 0.45, drop - 0.3, r_edge - 0.8, sx * 4.8 + 0.45, 0.85, r_edge + 5.4, 0.02)
			k.sol_box(sx * 4.8 - 0.45, drop, r_edge - 0.8, sx * 4.8 + 0.45, 0.85, r_edge + 5.4)
		k.pop()

	# --- SOUND-GRID MANDALA INLAID CIRCUMAMBULATION RING & DRAINAGE RUNNELS ---
	# Dedicated Kora walking ring (r = 45..55 m square-octagonal band) in warm pale travertine/marble
	var k_out := Parts.reg_poly(8, 59.0, PI / 8.0)
	var k_in := Parts.reg_poly(8, 48.0, PI / 8.0)
	k.band("qb.marble.w", k_out, k_in, 0.016, true)
	# Twin golden-edged stone alignment curbs + recessed dark basalt drainage runnels & bronze grates
	k.band("qb.basalt", Parts.reg_poly(8, 60.0, PI / 8.0), k_out, 0.008, true)
	k.band("qb.basalt", k_in, Parts.reg_poly(8, 47.0, PI / 8.0), 0.008, true)
	for g_i in range(24):
		var a := float(g_i) * TAU / 24.0
		for rr: float in [44.2, 55.2]:
			var gx := sin(a) * rr
			var gz := cos(a) * rr
			k.bx("qb.iron", gx - 0.42, 0.004, gz - 0.42, gx + 0.42, 0.022, gz + 0.42, 0.0)

	# Radial inlaid alignment ribs along all 8 spokes across Kora Square (r = 34.5 .. 78 m)
	for sp in range(8):
		var oid: String = str(QbMats.ORDERS[sp]["id"])
		var a := float(sp) * PI * 0.25
		var dx := sin(a)
		var dz := -cos(a)
		var yaw := atan2(dx, dz)
		var r1 := 79.0 if sp % 2 == 0 else 92.0
		k.push(k.at(Vector3.ZERO, yaw))
		k.quad("qb.marble.w", Vector3(-3.4, 0.020, 34.8), Vector3(3.4, 0.020, 34.8), Vector3(3.4, 0.020, r1), Vector3(-3.4, 0.020, r1), Vector3.UP)
		k.quad("m." + oid, Vector3(-1.05, 0.024, 35.0), Vector3(1.05, 0.024, 35.0), Vector3(1.05, 0.024, r1), Vector3(-1.05, 0.024, r1), Vector3.UP)
		k.pop()

	# --- 4 ABLUTION & OFFERING WATER BASINS AT OUTER DIAGONALS (±44.5, ±44.5), CLEAR OF CIRCUMAMBULATION RING ---
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var bx := sx * 44.5
			var bz := sz * 44.5
			k.push(Transform3D(Basis.IDENTITY, Vector3(bx, 0.0, bz)))
			# Darkened wet stone splash apron + stepped octagonal basin kerb
			k.flat("qb.wet", Parts.reg_poly(8, 5.4, PI / 8.0), 0.032, true)
			k.taper("qb.ashlar", Parts.reg_poly(8, 4.4, PI / 8.0), 0.0, Parts.reg_poly(8, 4.2, PI / 8.0), 0.68, {"top": false})
			k.band("qb.wet", Parts.reg_poly(8, 4.25, PI / 8.0), Parts.reg_poly(8, 3.65, PI / 8.0), 0.68, true)
			k.flat("qb.water.tq", Parts.reg_poly(8, 3.70, PI / 8.0), 0.56, true)
			# Central carved stone & bronze lotus fountain spout
			k.prism("qb.ashlar", Parts.reg_poly(8, 0.85, PI / 8.0), 0.0, 1.25)
			k.lathe("qb.bronze", PackedVector2Array([Vector2(0.72, 1.25), Vector2(0.32, 1.65), Vector2(0.58, 2.05), Vector2(0.18, 2.35), Vector2(0.0, 2.55)]), 14)
			k.ball("qb.gilt", Vector3(0.0, 2.66, 0.0), 0.16, 10)
			k.sol_cyl(Vector3.ZERO, 4.3, 0.72)
			# 4 carved stone contemplation benches around the basin
			for bi in range(4):
				var ba := float(bi) * PI * 0.5
				Parts.stone_bench(k, Vector3(sin(ba) * 6.2, 0.0, cos(ba) * 6.2), ba + PI, 2.8)
			k.pop()

	# --- 4 CORNER SHADE PAVILIONS & GREAT CHORTENS (±56.5, ±56.5) ---
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var px := sx * 56.5
			var pz := sz * 56.5
			# Grand corner chorten
			Parts.chorten(k, Vector3(px, 0.0, pz), 1.15)
			# Shade pavilion perched slightly inward toward the Kora path
			var vx := sx * 48.0
			var vz := sz * 59.5
			k.push(Transform3D(Basis.IDENTITY, Vector3(vx, 0.0, vz)))
			k.bx("qb.ashlar", -3.8, 0.0, -3.2, 3.8, 0.36, 3.2, 0.03)
			k.sol_box(-3.8, 0.0, -3.2, 3.8, 0.36, 3.2)
			for cx: float in [-3.1, 3.1]:
				for cz: float in [-2.5, 2.5]:
					Parts.bracket_column(k, Vector3(cx, 0.36, cz), 3.6, 0.0, "qb.lacq.r", "qb.gilt", 0.18, true)
			Parts.gilt_hip_roof(k, 0.0, 3.96, 0.0, 7.2, 6.0, 2.1, "qb.roof.tq", 0.85)
			Parts.hanging_lantern(k, Vector3(0.0, 3.94, 0.0), 0.72, 0.95, "qb.lamp")
			Parts.stone_bench(k, Vector3(0.0, 0.36, 0.0), 0.0, 3.6)
			k.pop()


static func _build_kora_arcades_and_gates(k: Kit, _drop: float) -> int:
	var pw_cnt := 0
	var ar := ARC_R   # 69.5 m centerline; inner edge 66.0, outer edge 73.0
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))

		# Two long covered Kora prayer-wheel arcade wings per side (leaving central 18 m cardinal gate + 12 m diagonal corners open!)
		for sx: float in [-1.0, 1.0]:
			var u0 := 15.0
			var u1 := 59.0
			var run_len := u1 - u0   # 44.0 m per wing!
			var mid_u := sx * (u0 + u1) * 0.5
			k.push(Transform3D(Basis.IDENTITY, Vector3(mid_u, 0.0, ar)))
			var hl := run_len * 0.5
			# Raised stone arcade floor (+0.22 m)
			k.bx("qb.ashlar", -hl, 0.0, -3.5, hl, 0.22, 3.5, 0.02)
			k.sol_box(-hl, 0.0, -3.5, hl, 0.22, 3.5)
			# Outer battered white plaster backing wall (z = +2.8 .. +3.5) with maroon twig band & glazed frieze
			k.bx("qb.wash", -hl, 0.22, 2.75, hl, 4.35, 3.50, 0.02)
			k.bx("qb.band", -hl - 0.1, 3.75, 2.68, hl + 0.1, 4.25, 3.62, 0.01)
			k.sol_box(-hl, 0.22, 2.75, hl, 4.35, 3.50)
			# Continuous sheltered prayer-wheel drum banks along the inner face of the backing wall!
			for bi in range(4):
				var bx := -hl + 1.2 + (float(bi) + 0.5) * ((run_len - 2.4) / 4.0)
				pw_cnt += Parts.prayer_wheel_bank(k, Vector3(bx, 0.22, 2.15), PI, (run_len - 3.6) / 4.0, 10, 0.21, 0.72)
			# Front colonnade of red-lacquered Tibetan bracket columns facing inward toward Temple (-Z)
			var cols := 11
			for ci in range(cols + 1):
				var cx := -hl + 0.5 + float(ci) * ((run_len - 1.0) / float(cols))
				Parts.bracket_column(k, Vector3(cx, 0.22, -2.95), 3.85, 0.0, "qb.lacq.r", "qb.gilt", 0.18, true)
				if ci < cols and ci % 2 == 0:
					# Electrified hanging lantern in every second arcade bay!
					var lx := cx + ((run_len - 1.0) / float(cols)) * 0.5
					Parts.hanging_lantern(k, Vector3(lx, 4.05, -0.35), 0.75, 0.92, "qb.lamp")
			# Timber architrave, coffered arcade ceiling, turquoise glazed tile roof parapet & gilt coping!
			k.bx("qb.timber.r", -hl - 0.15, 4.05, -3.35, hl + 0.15, 4.42, 3.55, 0.02)
			k.flat("qb.coffer", Parts.rect2(-hl, -3.1, hl, 2.75), 4.04, false)
			k.bx("qb.band", -hl - 0.22, 4.42, -3.45, hl + 0.22, 4.92, 3.62, 0.02)
			k.bx("qb.roof.tq", -hl - 0.30, 4.92, -3.55, hl + 0.30, 5.26, 3.70, 0.02)
			k.bx("qb.gilt.m", -hl - 0.32, 5.26, -3.58, hl + 0.32, 5.38, 3.72, 0.01)
			k.pop()

		# --- GRAND KORA CARDINAL GATEWAY (z = +74.5 m, spanning the 14 m cardinal avenue!) ---
		var gz := 74.5
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, gz)))
		# Twin battered ashlar & limewash flanking gate towers (x = ±10.4, w = 6.2 m, d = 7.4 m, h = 11.2 m)
		for sx: float in [-1.0, 1.0]:
			var tx := sx * 10.2
			Parts.battered_cube(k, "qb.ashlar", tx, 0.0, 0.0, 6.4, 2.2, 7.6, 0.03)
			var top_sz := Parts.battered_cube(k, "qb.wash", tx, 2.2, 0.0, 6.1, 8.2, 7.3, 0.025)
			var py := Parts.parapet_crown(k, tx, 10.4, 0.0, top_sz.x, top_sz.y, "qb.wash", "qb.band", true, 0.72)
			Parts.gilt_hip_roof(k, tx, py, 0.0, top_sz.x * 0.78, top_sz.y * 0.78, 2.2, "qb.roof.gilt", 0.65)
			Parts.tibetan_window(k, Vector3(tx, 6.2, 3.55), 0.0, 1.0, 1.4, "qb.ochre", "qb.win")
			Parts.tibetan_window(k, Vector3(tx, 6.2, -3.55), PI, 1.0, 1.4, "qb.ochre", "qb.win")
		# Overhead Triumphal Arch Bridge spanning x = -7.2 .. +7.2 at y = 6.4 .. 9.6 m (100% unobstructed sightline below!)
		k.bx("qb.ashlar", -7.4, 6.2, -3.3, 7.4, 7.1, 3.3, 0.04)
		k.bx("qb.redwall", -7.4, 7.1, -3.2, 7.4, 9.5, 3.2, 0.03)
		k.bx("qb.band", -7.6, 9.0, -3.38, 7.6, 9.55, 3.38, 0.02)
		k.bx("qb.gilt", -7.7, 9.55, -3.42, 7.7, 9.72, 3.42, 0.01)
		# Stepped arched corbels under bridge corners
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * 6.4 - 0.85, 4.6, -3.1, sx * 6.4 + 0.85, 6.2, 3.1, 0.03)
			k.bx("qb.gilt.m", sx * 5.8 - 0.45, 5.5, -3.15, sx * 5.8 + 0.45, 6.2, 3.15, 0.02)
		# Canonical Xanadui "Qiblai." plaque on both faces + Golden Roof Pavilion & 8-Spoked Wheel crown!
		k.panel("qb.scr.gate", Vector3(-2.6, 7.45, 3.24), Vector3(2.6, 7.45, 3.24), Vector3(2.6, 8.65, 3.24), Vector3(-2.6, 8.65, 3.24), Vector3.BACK)
		k.panel("qb.scr.gate", Vector3(2.6, 7.45, -3.24), Vector3(-2.6, 7.45, -3.24), Vector3(-2.6, 8.65, -3.24), Vector3(2.6, 8.65, -3.24), Vector3.FORWARD)
		var gtop := Parts.gilt_hip_roof(k, 0.0, 9.72, 0.0, 11.4, 5.8, 2.8, "qb.roof.gilt", 0.95)
		Parts.wheel_finial(k, Vector3(0.0, gtop, 0.0), 0.0, 1.25)
		# Hanging electrified gate lanterns under arch soffit
		for lx: float in [-3.4, 0.0, 3.4]:
			Parts.hanging_lantern(k, Vector3(lx, 6.2, 0.0), 0.9, 1.15, "qb.lamp")
		k.pop()

		# --- PAIR OF CANONICAL XANADUI DECREE STELES FLANKING EACH CARDINAL TEMPLE APPROACH ---
		for sx: float in [-1.0, 1.0]:
			Parts.script_stele(k, Vector3(sx * 9.6, 0.0, 42.5), sx * -0.22, 1.08)
		k.pop()
	return pw_cnt


static func _build_avenues(k: Kit, drop: float) -> void:
	# --- 1. FOUR GRAND CARDINAL PROCESSIONAL AVENUES (N, E, S, W: r = 87..218 m, 20 m wide) ---
	# Mapping from yaw side_i*PI/2 (+Z local) to canonical Spoke index:
	# side 0 (+Z South) -> Spoke 4 (Turquoise)
	# side 1 (+X East)  -> Spoke 2 (Gold)
	# side 2 (-Z North) -> Spoke 0 (Crimson)
	# side 3 (-X West)  -> Spoke 6 (Violet)
	var card_spokes := [4, 2, 0, 6]
	var leaf_by_side := ["lf.green", "lf.ginkgo", "lf.cherry", "lf.violet"]
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var sp: int = card_spokes[side_i]
		var oid: String = str(QbMats.ORDERS[sp]["id"])
		k.push(k.at(Vector3.ZERO, yaw))

		# Continuous patterned stone carriageway (x = -10..+10, z = 86..218 m)
		var r0 := 86.5
		var r1 := 218.0
		k.flat("qb.ave.floor", Parts.rect2(-10.0, r0, 10.0, r1), drop, true)
		k.sol_floor(Parts.rect2(-10.0, r0, 10.0, r1), drop, 1.4)
		# Ceremonial central stone carpet (5.6 m wide) edged in that spoke's Order marble!
		k.quad("qb.marble.w", Vector3(-2.8, drop + 0.018, r0), Vector3(2.8, drop + 0.018, r0), Vector3(2.8, drop + 0.018, r1), Vector3(-2.8, drop + 0.018, r1), Vector3.UP)
		for sx: float in [-1.0, 1.0]:
			k.quad("m." + oid, Vector3(sx * 3.1 - 0.32, drop + 0.022, r0), Vector3(sx * 3.1 + 0.32, drop + 0.022, r0), Vector3(sx * 3.1 + 0.32, drop + 0.022, r1), Vector3(sx * 3.1 - 0.32, drop + 0.022, r1), Vector3.UP)
			# Recessed drainage channel + bronze grates along kerb edge (x = ±6.1)
			k.quad("qb.basalt", Vector3(sx * 6.0 - 0.28, drop + 0.008, r0), Vector3(sx * 6.0 + 0.28, drop + 0.008, r0), Vector3(sx * 6.0 + 0.28, drop + 0.008, r1), Vector3(sx * 6.0 - 0.28, drop + 0.008, r1), Vector3.UP)
			# Raised pedestrian sidewalk kerb (x = ±6.3 .. ±10.2, +0.16 m)
			k.bx("qb.plinth", minf(sx * 6.3, sx * 10.2), drop - 0.2, r0, maxf(sx * 6.3, sx * 10.2), drop + 0.16, r1, 0.01)
			k.sol_box(minf(sx * 6.3, sx * 10.2), drop - 0.2, r0, maxf(sx * 6.3, sx * 10.2), drop + 0.16, r1)

		# Electrified Double-Arm Lamp Standards, Kerbed Avenue Trees & Order Banner Pylons
		# (Avoids r = 117..171 m where the Cardinal Monastery bridges & flanks the avenue!)
		for rz: float in [98.0, 112.0, 178.0, 192.0, 208.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.electric_lamp_post(k, Vector3(sx * 6.9, drop + 0.16, rz), 0.0 if sx < 0.0 else PI, 5.1, true)
		for rz: float in [105.0, 185.0, 202.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.kerbed_tree(k, Vector3(sx * 8.6, drop + 0.16, rz), rz * 0.1, leaf_by_side[side_i], 6.4, 1.35, true, side_i * 10 + int(rz))
		for rz: float in [114.0, 175.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.spoke_banner(k, Vector3(sx * 8.4, drop + 0.16, rz), 0.0, sp, 10.5, 1.8)

		# Outer Ceremonial Threshold Gate Arch at r = 197.0 m (parabolic / Tibetan crowned portal!)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, drop, 197.0)))
		for sx: float in [-1.0, 1.0]:
			Parts.battered_cube(k, "qb.ashlar", sx * 8.4, 0.0, 0.0, 3.4, 9.6, 3.4, 0.025)
			k.bx("b." + oid, sx * 8.4 - 1.75, 4.4, -1.75, sx * 8.4 + 1.75, 5.0, 1.75, 0.02)
			k.bx("b." + oid, sx * 8.4 - 1.70, 8.2, -1.70, sx * 8.4 + 1.70, 8.8, 1.70, 0.02)
			k.ball("qb.gilt", Vector3(sx * 8.4, 10.1, 0.0), 0.44, 12)
		# Graceful parabolic masonry arch springing cleanly from inside the ashlar pylons (x = ±7.4, y = 0.2 -> crown y = 9.2 m!)
		var segs := 16
		var prev_p := Vector3(-7.4, 0.4, 0.0)
		for ai in range(1, segs + 1):
			var u := -1.0 + 2.0 * float(ai) / float(segs)
			var cur_p := Vector3(u * 7.4, 0.4 + 8.8 * (1.0 - u * u), 0.0)
			var mid := (prev_p + cur_p) * 0.5
			var slen := prev_p.distance_to(cur_p) + 0.15
			var ang := atan2(cur_p.y - prev_p.y, cur_p.x - prev_p.x)
			k.push(Transform3D(Basis(Vector3.BACK, ang), mid))
			k.bx("qb.ashlar", -slen * 0.5, -0.45, -1.15, slen * 0.5, 0.45, 1.15, 0.03)
			k.bx("tr." + oid, -slen * 0.5, -0.52, -1.20, slen * 0.5, -0.38, 1.20, 0.01)
			k.pop()
			prev_p = cur_p
		Parts.wheel_finial(k, Vector3(0.0, 9.65, 0.0), 0.0, 1.05)
		Parts.hanging_lantern(k, Vector3(0.0, 8.75, 0.0), 0.85, 1.2, "qb.lamp")
		k.pop()

		# Gentle sloped stone transition ramp from Sacred Precinct (y = drop) down to Outer City (-1900.0) at r = 218..228 m
		k.stair("qb.ashlar", 0.0, drop - 1.60, 226.0, 16.0, 1.60 / 10.0, 8.0 / 10.0, 10, {"nose": "qb.plinth"})
		k.pop()

	# --- 2. FOUR DIAGONAL AVENUES (NE Spoke 1 Saffron, SE Spoke 3 Green, SW Spoke 5 Blue, NW Spoke 7 White) ---
	# Leading from Kora corner stairs (R ~ 116 m) to Diagonal Monastery front gates (R ~ 138 m)!
	var diag_spokes := [1, 3, 5, 7]
	var diag_bearings := [PI * 0.25, PI * 0.75, PI * 1.25, PI * 1.75]  # clockwise from North (-Z)
	for di in range(4):
		var sp: int = diag_spokes[di]
		var oid: String = str(QbMats.ORDERS[sp]["id"])
		var b := float(diag_bearings[di])
		var dx := sin(b)
		var dz := -cos(b)
		var yaw := atan2(dx, dz)
		k.push(k.at(Vector3.ZERO, yaw))
		# Diagonal avenue strip from R = 112 m to R = 142 m (and continuing beyond monastery R = 190..216 m toward Corner Garden!)
		for seg: Array in [[112.0, 141.0], [189.0, 214.0]]:
			var a0: float = seg[0]
			var a1: float = seg[1]
			k.flat("qb.ave.floor", Parts.rect2(-6.2, a0, 6.2, a1), drop, true)
			k.sol_floor(Parts.rect2(-6.2, a0, 6.2, a1), drop, 1.2)
			k.quad("m." + oid, Vector3(-1.4, drop + 0.020, a0), Vector3(1.4, drop + 0.020, a0), Vector3(1.4, drop + 0.020, a1), Vector3(-1.4, drop + 0.020, a1), Vector3.UP)
			for sx: float in [-1.0, 1.0]:
				k.bx("qb.plinth", minf(sx * 4.4, sx * 6.4), drop - 0.35, a0, maxf(sx * 4.4, sx * 6.4), drop + 0.14, a1, 0.01)
		for rz: float in [120.0, 134.0, 198.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.electric_lamp_post(k, Vector3(sx * 5.2, drop + 0.14, rz), 0.0 if sx < 0.0 else PI, 4.6, false)
		for sx: float in [-1.0, 1.0]:
			Parts.spoke_banner(k, Vector3(sx * 5.5, drop + 0.14, 128.0), 0.0, sp, 9.5, 1.6)
		k.pop()

	# --- 3. INNER (±94 m) & OUTER (±211 m) SACRED RING PROMENADES ---
	# Knits all 8 Monasteries, 4 Corner Gardens, and 4 Cardinal Avenues into one continuous mandala walk!
	for ring_spec: Array in [[94.0, 8.0], [211.0, 9.0]]:
		var rr: float = ring_spec[0]
		var rw: float = ring_spec[1]
		var hr := rw * 0.5
		for side_i in range(4):
			var yaw := float(side_i) * PI * 0.5
			k.push(k.at(Vector3.ZERO, yaw))
			# Non-overlapping mitered ends so adjacent ring sides never Z-fight at corners!
			var x_ext := (rr + hr) if (side_i % 2 == 0) else (rr - hr)
			var poly := Parts.rect2(-x_ext, rr - hr, x_ext, rr + hr)
			k.flat("qb.ave.floor", poly, drop - 0.014, true)
			k.sol_floor(poly, drop - 0.014, 1.2)
			# Dressed stone perimeter kerbs broken cleanly across Cardinal Avenues (|u| < 10.6) & Diagonal Corners!
			var k_lim := (rr - 14.0) if rr < 150.0 else (rr - 24.0)
			for ks: float in [-1.0, 1.0]:
				var ka := minf(ks * 10.6, ks * k_lim)
				var kb := maxf(ks * 10.6, ks * k_lim)
				k.bx("qb.plinth", ka, drop - 0.35, rr + hr - 0.45, kb, drop + 0.08, rr + hr + 0.08, 0.01)
				k.bx("qb.plinth", ka, drop - 0.35, rr - hr - 0.08, kb, drop + 0.08, rr - hr + 0.45, 0.01)
			# Periodic ring promenade lamps along outer kerb (clear of avenues)
			for u: float in [-70.0, -40.0, 40.0, 70.0]:
				if rr > 150.0 or absf(u) > 20.0:
					Parts.electric_lamp_post(k, Vector3(u, drop + 0.08, rr + hr - 0.7), PI, 4.5, false)
			if rr > 150.0:
				for u: float in [-140.0, -110.0, 110.0, 140.0]:
					Parts.electric_lamp_post(k, Vector3(u, drop + 0.08, rr + hr - 0.7), PI, 4.5, false)
			k.pop()


static func _build_lights(root: Node3D, drop: float, lights_out: Array) -> void:
	var warm := Color(1.0, 0.76, 0.40)
	var amber := Color(1.0, 0.72, 0.34)
	var pool_tq := Color(0.32, 0.90, 0.86)

	# 1. Kora Covered Prayer-Wheel Arcade warm lantern pools (4 per side = 16 pools)
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var b := Basis(Vector3.UP, yaw)
		for u: float in [-46.0, -24.0, 24.0, 46.0]:
			var p := b * Vector3(u, 3.2, ARC_R - 1.0)
			Parts.add_light(root, lights_out, p, warm, 0.0, 3.6, 22.0, false, 1.6)
		# Grand Kora Cardinal Gateway warm arch pool + gate tower flood (non-shadow for 60 fps RTX!)
		var gp := b * Vector3(0.0, 5.2, 74.5)
		Parts.add_light(root, lights_out, gp, amber, 0.0, 5.6, 26.0, false, 1.45)

	# 2. 4 Inner Ablution Basins subtle turquoise-gold water glow at night
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Parts.add_light(root, lights_out, Vector3(sx * 44.5, 1.6, sz * 44.5), pool_tq.lerp(warm, 0.45), 0.0, 2.2, 16.0, false, 1.6)

	# 3. 4 Cardinal Avenues electrified pools (at inner & outer approaches + outer parabolic threshold gates!)
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for rz: float in [104.0, 184.0, 197.0, 209.0]:
			Parts.add_light(root, lights_out, b * Vector3(0.0, drop + 5.6, rz), warm, 0.0, 4.4, 24.0, false, 1.55)

	# 4. 4 Diagonal Avenues electrified pools
	for di in range(4):
		var a := float(di) * PI * 0.5 + PI * 0.25
		Parts.add_light(root, lights_out, Vector3(sin(a) * 126.0, drop + 4.8, -cos(a) * 126.0), warm, 0.0, 3.8, 22.0, false, 1.6)
