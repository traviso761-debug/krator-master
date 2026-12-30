extends RefCounted
## KORA SQUARE & CARDINAL / DIAGONAL PROCESSIONAL AVENUES (`godot/qiblai/qb_kora_avenues.gd`).
## Urban-planning heart of Qiblai's Sacred Precinct:
##   - Kora Square (±82 m at Y_KORA): sound-grid mandala stone paving, dedicated circumambulation ring,
##     rainwater drainage runnels with flush octagon-aligned bronze grates, human-scale benches, braziers &
##     electrified Kora lamp posts, 4 ablution water basins, 4 corner shade pavilions with chortens, 8 Xanadui
##     script Decree steles, continuous covered Kora prayer-wheel arcades, 8 illuminated rotating Hero Great
##     Prayer Wheels, 4 Grand Kora Gateways, and 2.2 m ashlar retaining terraces with stairs down to Y_PRECINCT.
##   - Cardinal Avenues (N, E, S, W, 20 m wide) & Diagonal Avenues (NE, SE, SW, NW, 12 m wide) + Inner (±94 m)
##     & Outer (±211 m) Sacred Ring Promenades with dramatic electrified night illumination.

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")

const KORA_HALF := 82.0
const ARC_R := 69.5
const PRECINCT_DROP := 2.20


static func build(parent: Node3D, mats: QbMats, _body: StaticBody3D, y_kora: float, y_precinct: float, lights_out: Array, wheels_out: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "KoraAndAvenues"
	root.position = Vector3(0.0, y_kora, 0.0)
	parent.add_child(root)

	var k := Kit.new()
	var drop := y_precinct - y_kora   # -2.20 m in local coordinates
	var pw_cnt := 0

	_build_kora_plaza(k, drop)
	pw_cnt += _build_kora_arcades_and_gates(k, drop)
	_build_avenues(k, drop)

	var sb := Parts.make_body(root, "KoraCol")
	var st := k.build(root, mats, sb, 1)

	# 8 Rotating Hero Great Prayer Wheels along Kora Square + warm copper-grazing night accent lights!
	var wheel_spots := [
		Vector3(-12.5, 0.0, 61.5), Vector3(12.5, 0.0, 61.5),
		Vector3(-12.5, 0.0, -61.5), Vector3(12.5, 0.0, -61.5),
		Vector3(61.5, 0.0, -12.5), Vector3(61.5, 0.0, 12.5),
		Vector3(-61.5, 0.0, -12.5), Vector3(-61.5, 0.0, 12.5),
	]
	for wi in range(wheel_spots.size()):
		var wp: Vector3 = wheel_spots[wi]
		# Sheltered under its own 4-column lacquered red & gold shrine canopy anchoring visible iron axial spindles & hand-turn ring!
		var piv := Parts.make_rotating_great_wheel(root, mats, sb, "KoraHeroWheel_%d" % wi, wp, 1.16, 3.0, true)
		wheels_out.append({"node": piv, "speed": 0.28 if wi % 2 == 0 else -0.28})
		pw_cnt += 1
		# Warm copper-and-gold calligraphy grazing light right in front of each Hero Prayer Wheel!
		var inward := Vector3(-wp.x, 0.0, -wp.z).normalized()
		Parts.add_light(root, lights_out, wp + inward * 2.5 + Vector3(0.0, 2.6, 0.0), Color(1.0, 0.78, 0.40), 0.0, 4.0, 13.5, false, 1.50)

	_build_lights(root, drop, lights_out)

	return {
		"tris": int(st["tris"]),
		"prayer_wheels": pw_cnt,
		"walk_probes": [
			Vector3(0.0, y_kora, 52.0),
			Vector3(0.0, y_kora, 58.0),
			Vector3(52.0, y_kora, 0.0),
			Vector3(0.0, y_precinct, 100.0),
			Vector3(100.0, y_precinct, 0.0),
			Vector3(96.0, y_precinct, -96.0),
		],
	}


static func _build_kora_plaza(k: Kit, drop: float) -> void:
	var H := KORA_HALF
	var sq := Parts.rect2(-H, -H, H, H)
	k.flat("qb.kora.floor", sq, 0.0, true)
	k.sol_floor(sq, 0.0, 2.6)
	k.taper("qb.ashlar", Parts.rect2(-H - 0.55, -H - 0.55, H + 0.55, H + 0.55), drop - 1.2, sq, 0.0, {"top": false})

	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.plinth", minf(sx * 9.5, sx * (H - 8.0)), 0.0, H - 0.75, maxf(sx * 9.5, sx * (H - 8.0)), 0.78, H, 0.02)
			k.bx("qb.gilt.m", minf(sx * 9.5, sx * (H - 8.0)), 0.78, H - 0.78, maxf(sx * 9.5, sx * (H - 8.0)), 0.86, H + 0.02, 0.01)
			k.sol_box(minf(sx * 9.5, sx * (H - 8.0)), 0.0, H - 0.75, maxf(sx * 9.5, sx * (H - 8.0)), 0.86, H)
		k.stair("qb.ashlar", 0.0, drop, H + 5.2, 13.0, -drop / 13.0, 5.2 / 13.0, 13, {"nose": "qb.gilt.m"})
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * 7.0 - 0.55, drop - 0.4, H - 0.2, sx * 7.0 + 0.55, 0.92, H + 5.6, 0.03)
			k.sol_box(sx * 7.0 - 0.55, drop, H - 0.2, sx * 7.0 + 0.55, 0.92, H + 5.6)
			Parts.electric_lamp_post(k, Vector3(sx * 7.0, 0.92, H + 0.35), 0.0, 3.6, false)
		k.pop()

	for di in range(4):
		var yaw := float(di) * PI * 0.5 + PI * 0.25
		k.push(k.at(Vector3.ZERO, yaw))
		var r_edge := H * 1.40
		k.stair("qb.ashlar", 0.0, drop, r_edge + 5.2, 8.6, -drop / 13.0, 5.2 / 13.0, 13, {"nose": "qb.gilt.m"})
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * 4.8 - 0.45, drop - 0.3, r_edge - 0.8, sx * 4.8 + 0.45, 0.85, r_edge + 5.4, 0.02)
			k.sol_box(sx * 4.8 - 0.45, drop, r_edge - 0.8, sx * 4.8 + 0.45, 0.85, r_edge + 5.4)
		k.pop()

	# --- SOUND-GRID MANDALA INLAID CIRCUMAMBULATION RING & FLUSH OCTAGON DRAINAGE RUNNELS ---
	var k_out := Parts.reg_poly(8, 59.0, PI / 8.0)
	var k_in := Parts.reg_poly(8, 48.0, PI / 8.0)
	k.band("qb.cut.stone", k_out, k_in, 0.016, true)
	k.band("qb.basalt", Parts.reg_poly(8, 60.0, PI / 8.0), k_out, 0.008, true)
	k.band("qb.basalt", k_in, Parts.reg_poly(8, 47.0, PI / 8.0), 0.008, true)
	# Dark cast-iron drainage grates strictly flush INSIDE the octagon basalt runnels (ZERO light-grey misaligned tile artifact in `08`!)
	for r_runnel: float in [47.5, 59.5]:
		var oct := Parts.reg_poly(8, r_runnel, PI / 8.0)
		for ei in range(8):
			var p0 := oct[ei]
			var p1 := oct[(ei + 1) % 8]
			var seg_ang := atan2(p1.x - p0.x, p1.y - p0.y)
			for tf: float in [0.28, 0.72]:
				var gp := p0.lerp(p1, tf)
				k.push(k.at(Vector3(gp.x, 0.0, gp.y), seg_ang))
				for bar_z: float in [-0.36, -0.18, 0.0, 0.18, 0.36]:
					k.bx("qb.iron", -0.32, 0.004, bar_z - 0.03, 0.32, 0.011, bar_z + 0.03, 0.0)
				k.pop()

	# Radial inlaid alignment ribs along all 8 spokes across Kora Square (r = 34.5 .. 79 m)
	for sp in range(8):
		var oid: String = str(QbMats.ORDERS[sp]["id"])
		var a := float(sp) * PI * 0.25
		var dx := sin(a)
		var dz := -cos(a)
		var yaw := atan2(dx, dz)
		var r1 := 79.0 if sp % 2 == 0 else 92.0
		k.push(k.at(Vector3.ZERO, yaw))
		k.quad("qb.cut.stone", Vector3(-3.4, 0.020, 34.8), Vector3(3.4, 0.020, 34.8), Vector3(3.4, 0.020, r1), Vector3(-3.4, 0.020, r1), Vector3.UP)
		k.quad("mp." + oid, Vector3(-1.05, 0.024, 35.0), Vector3(1.05, 0.024, 35.0), Vector3(1.05, 0.024, r1), Vector3(-1.05, 0.024, r1), Vector3.UP)
		k.pop()

	# --- HUMAN-SCALE KORA PROMENADE FURNITURE: CARVED BENCHES, OFFERING TABLES, SILK STANDARDS, BRAZIERS & LAMP POSTS ---
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))
		for sx: float in [-1.0, 1.0]:
			Parts.stone_bench(k, Vector3(sx * 24.5, 0.0, 58.6), PI, 3.2)
			Parts.stone_bench(k, Vector3(sx * 36.5, 0.0, 58.6), PI, 3.2)
			Parts.incense_brazier(k, Vector3(sx * 19.2, 0.0, 58.8), 0.92)
			Parts.electric_lamp_post(k, Vector3(sx * 30.5, 0.0, 59.2), PI, 4.3, false, "qb.lamp")
			Parts.electric_lamp_post(k, Vector3(sx * 16.5, 0.0, 40.5), 0.0 if sx < 0.0 else PI, 4.4, false, "qb.lamp")
			# Carved pilgrim flower & butter-lamp offering table + Order prayer-banner standard breaking up the wide plaza!
			var ox := sx * 13.5
			var oz := 46.5
			k.bx("qb.timber.r", ox - 1.4, 0.0, oz - 0.55, ox + 1.4, 0.88, oz + 0.55, 0.02)
			k.bx("qb.rug.go", ox - 1.25, 0.88, oz - 0.45, ox + 1.25, 0.93, oz + 0.45, 0.01)
			for li in range(3):
				var lxu := ox - 0.8 + float(li) * 0.8
				k.lathe_at("qb.gilt", Vector2(lxu, oz), PackedVector2Array([Vector2(0.08, 0.93), Vector2(0.05, 1.04), Vector2(0.14, 1.12)]), 8)
				k.ball("qb.lamp", Vector3(lxu, 1.15, oz), 0.055, 6)
			k.sol_box(ox - 1.4, 0.0, oz - 0.55, ox + 1.4, 0.95, oz + 0.55)
			Parts.spoke_banner(k, Vector3(sx * 31.5, 0.0, 50.0), PI, (side_i * 2 + (0 if sx < 0.0 else 1)) % 8, 8.8, 1.45)
		k.pop()

	# --- 4 ABLUTION & OFFERING WATER BASINS AT OUTER DIAGONALS (±44.5, ±44.5) ---
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var bx := sx * 44.5
			var bz := sz * 44.5
			k.push(Transform3D(Basis.IDENTITY, Vector3(bx, 0.0, bz)))
			k.flat("qb.wet", Parts.reg_poly(8, 5.4, PI / 8.0), 0.032, true)
			k.taper("qb.ashlar", Parts.reg_poly(8, 4.4, PI / 8.0), 0.0, Parts.reg_poly(8, 4.2, PI / 8.0), 0.68, {"top": false})
			k.band("qb.wet", Parts.reg_poly(8, 4.25, PI / 8.0), Parts.reg_poly(8, 3.65, PI / 8.0), 0.68, true)
			k.flat("qb.water.tq", Parts.reg_poly(8, 3.70, PI / 8.0), 0.56, true)
			k.prism("qb.ashlar", Parts.reg_poly(8, 0.85, PI / 8.0), 0.0, 1.25)
			k.lathe("qb.bronze", PackedVector2Array([Vector2(0.72, 1.25), Vector2(0.32, 1.65), Vector2(0.58, 2.05), Vector2(0.18, 2.35), Vector2(0.0, 2.55)]), 14)
			k.ball("qb.gilt", Vector3(0.0, 2.66, 0.0), 0.16, 10)
			k.sol_cyl(Vector3.ZERO, 4.3, 0.72)
			for bi in range(4):
				var ba := float(bi) * PI * 0.5
				Parts.stone_bench(k, Vector3(sin(ba) * 6.2, 0.0, cos(ba) * 6.2), ba + PI, 2.8)
			k.pop()

	# --- 4 CORNER SHADE PAVILIONS, GREAT CHORTENS & KORA CORNER BASTION TOWERS (closes Ring #1 nested square!) ---
	var k_cloth := ["qb.rug.cr", "qb.rug.go", "qb.azure.cloth", "qb.jade.cloth"]
	var ki := 0
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var px := sx * 56.5
			var pz := sz * 56.5
			Parts.chorten(k, Vector3(px, 0.0, pz), 1.15)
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
			# Crisp 2-storey whitewashed maroon-banded Kora Corner Bastion Tower at (±70.5, ±70.5) uniting the 4 Kora Arcades into a nested square!
			var bx := sx * 70.5
			var bz := sz * 70.5
			Parts.battered_cube(k, "qb.ashlar", bx, 0.0, bz, 8.2, 2.2, 8.2, 0.03)
			var bt := Parts.battered_cube(k, "qb.wash", bx, 2.2, bz, 7.8, 5.4, 7.8, 0.025)
			var bpy := Parts.parapet_crown(k, bx, 7.6, bz, bt.x, bt.y, "qb.wash", "qb.band", true, 0.70)
			var btop := Parts.gilt_hip_roof(k, bx, bpy, bz, 6.4, 6.4, 2.3, "qb.roof.gilt", 0.72)
			k.ball("qb.gilt", Vector3(bx, btop + 0.32, bz), 0.28, 10, 1.3)
			# Woven silk incense & flower offering awning facing into Kora Square!
			Parts.market_awning(k, Vector3(sx * 39.0, 0.0, sz * 64.5), PI if sz > 0.0 else 0.0, 4.4, 2.6, k_cloth[ki % 4])
			ki += 1


static func _build_kora_arcades_and_gates(k: Kit, _drop: float) -> int:
	var pw_cnt := 0
	var ar := ARC_R
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		k.push(k.at(Vector3.ZERO, yaw))

		for sx: float in [-1.0, 1.0]:
			var u0 := 15.0
			var u1 := 59.0
			var run_len := u1 - u0
			var mid_u := sx * (u0 + u1) * 0.5
			k.push(Transform3D(Basis.IDENTITY, Vector3(mid_u, 0.0, ar)))
			var hl := run_len * 0.5
			k.bx("qb.ashlar", -hl, 0.0, -3.5, hl, 0.22, 3.5, 0.02)
			k.sol_box(-hl, 0.0, -3.5, hl, 0.22, 3.5)
			k.bx("qb.wash", -hl, 0.22, 2.75, hl, 4.35, 3.50, 0.02)
			k.bx("qb.band", -hl - 0.1, 3.75, 2.68, hl + 0.1, 4.25, 3.62, 0.01)
			k.sol_box(-hl, 0.22, 2.75, hl, 4.35, 3.50)
			for bi in range(4):
				var bx := -hl + 1.2 + (float(bi) + 0.5) * ((run_len - 2.4) / 4.0)
				pw_cnt += Parts.prayer_wheel_bank(k, Vector3(bx, 0.22, 2.15), PI, (run_len - 3.6) / 4.0, 10, 0.21, 0.72)
			var cols := 11
			for ci in range(cols + 1):
				var cx := -hl + 0.5 + float(ci) * ((run_len - 1.0) / float(cols))
				Parts.bracket_column(k, Vector3(cx, 0.22, -2.95), 3.85, 0.0, "qb.lacq.r", "qb.gilt", 0.18, true)
				if ci < cols and ci % 2 == 0:
					var lx := cx + ((run_len - 1.0) / float(cols)) * 0.5
					# Centered well beneath the coffered arcade soffit (prevents harsh edge highlights!)
					Parts.hanging_lantern(k, Vector3(lx, 4.04, 0.10), 0.72, 0.90, "qb.lamp")
			k.bx("qb.timber.r", -hl - 0.15, 4.05, -3.35, hl + 0.15, 4.42, 3.55, 0.02)
			k.flat("qb.coffer", Parts.rect2(-hl, -3.1, hl, 2.75), 4.04, false)
			k.bx("qb.band", -hl - 0.22, 4.42, -3.45, hl + 0.22, 4.92, 3.62, 0.02)
			k.bx("qb.roof.tq", -hl - 0.28, 4.92, -3.52, hl + 0.28, 5.26, 3.68, 0.02)
			k.bx("qb.gilt.m", -hl - 0.30, 5.26, -3.55, hl + 0.30, 5.38, 3.70, 0.01)
			k.pop()

		# --- GRAND KORA CARDINAL GATEWAY (z = +74.5 m) ---
		var gz := 74.5
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, gz)))
		for sx: float in [-1.0, 1.0]:
			var tx := sx * 10.2
			Parts.battered_cube(k, "qb.ashlar", tx, 0.0, 0.0, 6.4, 2.2, 7.6, 0.03)
			var top_sz := Parts.battered_cube(k, "qb.wash", tx, 2.2, 0.0, 6.1, 8.2, 7.3, 0.025)
			var py := Parts.parapet_crown(k, tx, 10.4, 0.0, top_sz.x, top_sz.y, "qb.wash", "qb.band", true, 0.72)
			Parts.gilt_hip_roof(k, tx, py, 0.0, top_sz.x * 0.78, top_sz.y * 0.78, 2.2, "qb.roof.gilt", 0.65)
			Parts.tibetan_window(k, Vector3(tx, 6.2, 3.55), 0.0, 1.0, 1.4, "qb.ochre", "qb.win")
			Parts.tibetan_window(k, Vector3(tx, 6.2, -3.55), PI, 1.0, 1.4, "qb.ochre", "qb.win")
		k.bx("qb.ashlar", -7.4, 6.2, -3.3, 7.4, 7.1, 3.3, 0.04)
		k.bx("qb.redwall", -7.4, 7.1, -3.2, 7.4, 9.5, 3.2, 0.03)
		k.bx("qb.band", -7.6, 9.0, -3.38, 7.6, 9.55, 3.38, 0.02)
		k.bx("qb.gilt", -7.7, 9.55, -3.42, 7.7, 9.72, 3.42, 0.01)
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * 6.4 - 0.85, 4.6, -3.1, sx * 6.4 + 0.85, 6.2, 3.1, 0.03)
			k.bx("qb.gilt.m", sx * 5.8 - 0.45, 5.5, -3.15, sx * 5.8 + 0.45, 6.2, 3.15, 0.02)
		k.panel("qb.scr.gate", Vector3(-2.6, 7.45, 3.24), Vector3(2.6, 7.45, 3.24), Vector3(2.6, 8.65, 3.24), Vector3(-2.6, 8.65, 3.24), Vector3.BACK)
		k.panel("qb.scr.gate", Vector3(2.6, 7.45, -3.24), Vector3(-2.6, 7.45, -3.24), Vector3(-2.6, 8.65, -3.24), Vector3(2.6, 8.65, -3.24), Vector3.FORWARD)
		var gtop := Parts.gilt_hip_roof(k, 0.0, 9.72, 0.0, 11.4, 5.8, 2.8, "qb.roof.gilt", 0.95)
		Parts.wheel_finial(k, Vector3(0.0, gtop, 0.0), 0.0, 1.25)
		for lx: float in [-3.4, 0.0, 3.4]:
			Parts.hanging_lantern(k, Vector3(lx, 6.2, 0.0), 0.9, 1.15, "qb.lamp")
		k.pop()

		# Graceful 5-color ceremonial prayer-flag catenaries anchored to front arcade columns (ZERO clipping across gateway tower window in `08`/`09`!)
		Parts.prayer_flag_line(k, Vector3(-14.2, 4.8, 61.5), Vector3(-22.8, 4.2, 64.2), 0.72, 11)
		Parts.prayer_flag_line(k, Vector3(14.2, 4.8, 61.5), Vector3(22.8, 4.2, 64.2), 0.72, 11)
		# Move Decree Steles cleanly clear of Kora streetlamps & 22-step ceremonial staircase (ZERO lamp-pole/eave collision in `03`/`04`!)
		for sx: float in [-1.0, 1.0]:
			Parts.script_stele(k, Vector3(sx * 20.2, 0.0, 37.5), sx * -0.22, 1.08)
		k.pop()
	return pw_cnt


static func _build_avenues(k: Kit, drop: float) -> void:
	var card_spokes := [4, 2, 0, 6]
	var leaf_by_side := ["lf.green", "lf.ginkgo", "lf.cherry", "lf.violet"]
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var sp: int = card_spokes[side_i]
		var oid: String = str(QbMats.ORDERS[sp]["id"])
		k.push(k.at(Vector3.ZERO, yaw))

		var r0 := 86.5
		var r1 := 218.0
		k.flat("qb.ave.floor", Parts.rect2(-10.0, r0, 10.0, r1), drop, true)
		k.sol_floor(Parts.rect2(-10.0, r0, 10.0, r1), drop, 1.4)
		k.quad("qb.cut.stone", Vector3(-2.8, drop + 0.018, r0), Vector3(2.8, drop + 0.018, r0), Vector3(2.8, drop + 0.018, r1), Vector3(-2.8, drop + 0.018, r1), Vector3.UP)
		for sx: float in [-1.0, 1.0]:
			k.quad("mp." + oid, Vector3(sx * 3.1 - 0.32, drop + 0.022, r0), Vector3(sx * 3.1 + 0.32, drop + 0.022, r0), Vector3(sx * 3.1 + 0.32, drop + 0.022, r1), Vector3(sx * 3.1 - 0.32, drop + 0.022, r1), Vector3.UP)
			k.quad("qb.basalt", Vector3(sx * 6.0 - 0.28, drop + 0.008, r0), Vector3(sx * 6.0 + 0.28, drop + 0.008, r0), Vector3(sx * 6.0 + 0.28, drop + 0.008, r1), Vector3(sx * 6.0 - 0.28, drop + 0.008, r1), Vector3.UP)
			# Matte rough dressed stone sidewalk (rough 0.72: zero harsh night curb glare!)
			k.bx("qb.plinth", minf(sx * 6.3, sx * 10.2), drop - 0.2, r0, maxf(sx * 6.3, sx * 10.2), drop + 0.14, r1, 0.0)
			k.sol_box(minf(sx * 6.3, sx * 10.2), drop - 0.2, r0, maxf(sx * 6.3, sx * 10.2), drop + 0.14, r1)

		for rz: float in [98.0, 112.0, 178.0, 192.0, 208.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.electric_lamp_post(k, Vector3(sx * 6.9, drop + 0.14, rz), 0.0 if sx < 0.0 else PI, 5.1, true)
		# Avenue trees placed cleanly clear of monumental parabolic arch pylons at r = 197.0 (ZERO foliage clipping stone piers in `10`/`11`!)
		for rz: float in [106.0, 182.0, 207.5]:
			for sx: float in [-1.0, 1.0]:
				Parts.kerbed_tree(k, Vector3(sx * 9.4, drop + 0.14, rz), rz * 0.1, leaf_by_side[side_i], 6.4, 1.25, true, side_i * 10 + int(rz))
		for rz: float in [114.0, 175.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.spoke_banner(k, Vector3(sx * 8.4, drop + 0.14, rz), 0.0, sp, 10.5, 1.8)

		# Outer Ceremonial Parabolic Threshold Gate Arch at r = 197.0 m (pylons set wide at ±9.3 m & raised to 10.8 m -> ZERO eave/arch collision in `10`/`11`!)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, drop, 197.0)))
		for sx: float in [-1.0, 1.0]:
			var px_g := sx * 9.3
			Parts.battered_cube(k, "qb.ashlar", px_g, 0.0, 0.0, 3.8, 10.8, 3.8, 0.03)
			k.bx("qb.plinth", px_g - 2.15, 0.0, -2.15, px_g + 2.15, 0.92, 2.15, 0.02)
			k.bx("b." + oid, px_g - 1.92, 4.6, -1.92, px_g + 1.92, 5.25, 1.92, 0.02)
			k.bx("b." + oid, px_g - 1.84, 9.2, -1.84, px_g + 1.84, 9.95, 1.84, 0.02)
			var r_k := "qb.roof.tq" if side_i % 2 == 0 else "qb.roof.gilt"
			var ptop_1 := Parts.gilt_hip_roof(k, px_g, 10.8, 0.0, 4.4, 4.4, 1.85, r_k, 0.72)
			k.bx("qb.timber.r", px_g - 1.20, ptop_1 - 0.15, -1.20, px_g + 1.20, ptop_1 + 0.72, 1.20, 0.02)
			var ptop_g := Parts.gilt_hip_roof(k, px_g, ptop_1 + 0.70, 0.0, 2.6, 2.6, 1.35, "qb.roof.gilt", 0.56)
			k.lathe("qb.gilt", PackedVector2Array([Vector2(0.28, ptop_g), Vector2(0.15, ptop_g + 0.40), Vector2(0.04, ptop_g + 0.85), Vector2(0.0, ptop_g + 0.92)]), 12)
		Parts.parabolic_voussoir_arch(k, Vector3.ZERO, 0.0, 7.25, 9.1, 2.55, oid, 0.2, 40)
		Parts.wheel_finial(k, Vector3(0.0, 10.05, 0.0), 0.0, 1.08)
		# Monumental civic bronze-and-frosted-glass arch lantern scaled properly to the 10 m span (`10`, `11`!)
		Parts.hanging_lantern(k, Vector3(0.0, 8.95, 0.0), 1.35, 2.15, "qb.lamp")
		k.pop()
		# Ceremonial 5-color prayer-flag catenaries draping gracefully across the Cardinal Avenue lamp standards (`10`, `11`)!
		Parts.prayer_flag_line(k, Vector3(-6.8, drop + 5.1, 178.0), Vector3(6.8, drop + 5.1, 178.0), 0.85, 15)
		Parts.prayer_flag_line(k, Vector3(-6.8, drop + 5.1, 112.0), Vector3(6.8, drop + 5.1, 112.0), 0.85, 15)

		# Stone transition stair/ramp from Sacred Precinct down to Outer Lay Mandala (-1900.0)
		k.stair("qb.ashlar", 0.0, drop - 1.60, 226.0, 16.0, 1.60 / 10.0, 8.0 / 10.0, 10, {"nose": "qb.plinth"})
		k.pop()

	# --- FOUR DIAGONAL AVENUES ---
	var diag_spokes := [1, 3, 5, 7]
	var diag_bearings := [PI * 0.25, PI * 0.75, PI * 1.25, PI * 1.75]
	for di in range(4):
		var sp: int = diag_spokes[di]
		var oid: String = str(QbMats.ORDERS[sp]["id"])
		var b := float(diag_bearings[di])
		var dx := sin(b)
		var dz := -cos(b)
		var yaw := atan2(dx, dz)
		k.push(k.at(Vector3.ZERO, yaw))
		for seg: Array in [[112.0, 141.0], [189.0, 214.0]]:
			var a0: float = seg[0]
			var a1: float = seg[1]
			k.flat("qb.ave.floor", Parts.rect2(-6.2, a0, 6.2, a1), drop, true)
			k.sol_floor(Parts.rect2(-6.2, a0, 6.2, a1), drop, 1.2)
			k.quad("mp." + oid, Vector3(-1.4, drop + 0.020, a0), Vector3(1.4, drop + 0.020, a0), Vector3(1.4, drop + 0.020, a1), Vector3(-1.4, drop + 0.020, a1), Vector3.UP)
			for sx: float in [-1.0, 1.0]:
				k.bx("qb.plinth", minf(sx * 4.4, sx * 6.4), drop - 0.35, a0, maxf(sx * 4.4, sx * 6.4), drop + 0.14, a1, 0.0)
		for rz: float in [120.0, 134.0, 198.0]:
			for sx: float in [-1.0, 1.0]:
				Parts.electric_lamp_post(k, Vector3(sx * 5.2, drop + 0.14, rz), 0.0 if sx < 0.0 else PI, 4.6, false)
		for sx: float in [-1.0, 1.0]:
			Parts.spoke_banner(k, Vector3(sx * 5.5, drop + 0.14, 128.0), 0.0, sp, 9.5, 1.6)
		k.pop()

	# --- INNER (±94 m) & OUTER (±211 m) SACRED RING PROMENADES ---
	for ring_spec: Array in [[94.0, 8.0], [211.0, 9.0]]:
		var rr: float = ring_spec[0]
		var rw: float = ring_spec[1]
		var hr := rw * 0.5
		for side_i in range(4):
			var yaw := float(side_i) * PI * 0.5
			k.push(k.at(Vector3.ZERO, yaw))
			var x_ext := (rr + hr) if (side_i % 2 == 0) else (rr - hr)
			var poly := Parts.rect2(-x_ext, rr - hr, x_ext, rr + hr)
			k.flat("qb.ave.floor", poly, drop - 0.014, true)
			k.sol_floor(poly, drop - 0.014, 1.2)
			var k_lim := (rr - 14.0) if rr < 150.0 else (rr - 24.0)
			for ks: float in [-1.0, 1.0]:
				var ka := minf(ks * 10.6, ks * k_lim)
				var kb := maxf(ks * 10.6, ks * k_lim)
				k.bx("qb.plinth", ka, drop - 0.35, rr + hr - 0.45, kb, drop + 0.08, rr + hr + 0.08, 0.01)
				k.bx("qb.plinth", ka, drop - 0.35, rr - hr - 0.08, kb, drop + 0.08, rr - hr + 0.45, 0.01)
			for u: float in [-70.0, -40.0, 40.0, 70.0]:
				if rr > 150.0 or absf(u) > 20.0:
					Parts.electric_lamp_post(k, Vector3(u, drop + 0.08, rr + hr - 0.7), PI, 4.5, false)
			if rr > 150.0:
				for u: float in [-140.0, -110.0, 110.0, 140.0]:
					Parts.electric_lamp_post(k, Vector3(u, drop + 0.08, rr + hr - 0.7), PI, 4.5, false)
			k.pop()


static func _build_lights(root: Node3D, drop: float, lights_out: Array) -> void:
	var warm := Color(1.0, 0.78, 0.42)
	var amber := Color(1.0, 0.74, 0.36)
	var pool_tq := Color(0.32, 0.90, 0.86)

	# 1. Kora Covered Prayer-Wheel Arcade warm lantern pools & Grand Kora Gateways (radiant from aerial night view!)
	for side_i in range(4):
		var yaw := float(side_i) * PI * 0.5
		var b := Basis(Vector3.UP, yaw)
		for u: float in [-46.0, -24.0, 24.0, 46.0]:
			var p := b * Vector3(u, 3.4, ARC_R - 1.2)
			Parts.add_light(root, lights_out, p, warm, 0.0, 5.4, 28.0, false, 1.48)
		# Grand Kora Cardinal Gateway warm arch pool + upper tower flood
		Parts.add_light(root, lights_out, b * Vector3(0.0, 5.2, 74.5), amber, 0.0, 7.8, 32.0, false, 1.40)
		Parts.add_light(root, lights_out, b * Vector3(0.0, 11.5, 79.0), warm, 0.0, 5.2, 26.0, false, 1.50)

	# 2. 4 Inner Ablution Basins & 4 Kora Corner Shade Pavilions
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Parts.add_light(root, lights_out, Vector3(sx * 44.5, 1.8, sz * 44.5), pool_tq.lerp(warm, 0.45), 0.0, 3.4, 20.0, false, 1.52)
			Parts.add_light(root, lights_out, Vector3(sx * 54.0, 4.2, sz * 56.0), warm, 0.0, 4.4, 24.0, false, 1.50)

	# 3. 4 Cardinal Avenues electrified pools (plus outer ring promenade corners!)
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for rz: float in [104.0, 184.0, 197.0, 211.0]:
			Parts.add_light(root, lights_out, b * Vector3(0.0, drop + 5.8, rz), warm, 0.0, 6.4, 30.0, false, 1.45)
		# Outer Ring Promenade mid-side warm pools (links gardens, monasteries & avenues into a glowing square!)
		for u: float in [-126.0, 126.0]:
			Parts.add_light(root, lights_out, b * Vector3(u, drop + 5.4, 211.0), amber, 0.0, 5.2, 30.0, false, 1.48)

	# 4. 4 Diagonal Avenues electrified pools
	for di in range(4):
		var a := float(di) * PI * 0.5 + PI * 0.25
		Parts.add_light(root, lights_out, Vector3(sin(a) * 124.0, drop + 4.2, -cos(a) * 124.0), warm, 0.0, 3.8, 17.5, false, 1.75, 0.15)
		Parts.add_light(root, lights_out, Vector3(sin(a) * 202.0, drop + 4.4, -cos(a) * 202.0), warm, 0.0, 3.8, 20.0, false, 1.62, 0.18)
