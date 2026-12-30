extends RefCounted
## ALL FOUR CORNER MEDITATION GARDENS (`godot/qiblai/qb_gardens.gd`).
## Walkable 54 x 54 m (2,916 m^2) walled sanctuary gardens at the 4 corners of Qiblai's Sacred Precinct `(±176, ±176)`,
## each fusing the colors, stone/tile palettes, waterworks, and color-matched flora (always in proper stone-kerbed
## soil beds!) of its two neighboring cardinal monasteries:
##   0 NE (+176, -176): Stone Garden (Crimson & Gold) — raked mineral gravel (`qb_rake`), craggy multi-lobe suiseki
##                      mountain boulders in organic moss collars, low garden lanterns, angled contemplation pavilion.
##   1 SE (+176, +176): Lotus Water Garden (Gold & Turquoise) — stepped turquoise-tiled lotus reflecting pools,
##                      clustered circular V-notched lotus pads & blooms, organic marsh reed clusters, 2 walkable
##                      openwork-balustrade stone arched footbridges, wet spillway, gold-eaved water pavilion.
##   2 SW (-176, +176): Walking Circle Garden (Turquoise & Violet) — matte-marble concentric stone meditation
##                      labyrinth with continuous curved hedge rings, carved benches, glazed urns & uplit chorten.
##   3 NW (-176, -176): Grove of Cells (Violet & Crimson) — clear central circular spring & bronze bell pavilion,
##                      8 walkable timber-framed hermitage cells with lotus roof finials, outer perimeter grove.

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")

const GARDEN_W := 54.0
const GARDEN_HALF := 27.0
const GARDEN_POS := 176.0


static func build_all(parent: Node3D, mats: QbMats, body: StaticBody3D, y_precinct: float, lights_out: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "MeditationGardens"
	parent.add_child(root)

	var total_tris := 0
	var walk_probes: Array = []

	# NE Stone Garden (+176, -176): Crimson (0) & Gold (2)
	total_tris += _build_ne_stone(root, mats, body, Vector3(GARDEN_POS, y_precinct, -GARDEN_POS), lights_out)
	walk_probes.append(Vector3(GARDEN_POS - 6.0, y_precinct, -GARDEN_POS + 18.0))

	# SE Lotus Water Garden (+176, +176): Gold (2) & Turquoise (4)
	total_tris += _build_se_lotus(root, mats, body, Vector3(GARDEN_POS, y_precinct, GARDEN_POS), lights_out)
	walk_probes.append(Vector3(GARDEN_POS + 2.4, y_precinct + 0.56, GARDEN_POS))

	# SW Walking Circle Garden (-176, +176): Turquoise (4) & Violet (6)
	total_tris += _build_sw_circle(root, mats, body, Vector3(-GARDEN_POS, y_precinct, GARDEN_POS), lights_out)
	walk_probes.append(Vector3(-GARDEN_POS, y_precinct, GARDEN_POS - 14.0))

	# NW Grove of Cells (-176, -176): Violet (6) & Crimson (0)
	total_tris += _build_nw_grove(root, mats, body, Vector3(-GARDEN_POS, y_precinct, -GARDEN_POS), lights_out)
	walk_probes.append(Vector3(-GARDEN_POS + 8.0, y_precinct, -GARDEN_POS + 8.0))

	return {"tris": total_tris, "count": 4, "area_each_m2": GARDEN_W * GARDEN_W, "walk_probes": walk_probes}


## Shared walled perimeter for any corner garden: twin open inward-facing gateways.
static func _build_garden_wall(k: Kit, oid_a: String, oid_b: String, sp_a: int, sp_b: int, open_sides: Array) -> void:
	var H := GARDEN_HALF
	var sq := Parts.rect2(-H, -H, H, H)
	k.prism("qb.plinth", sq, -0.40, 0.0, {"top": false})
	k.flat("qb.court.floor", sq, 0.0, true)
	k.sol_floor(sq, 0.0, 1.4)

	var sides := [
		["N", Vector2(-H, -H), Vector2(H, -H), Vector2(0.0, -1.0), oid_a],
		["E", Vector2(H, -H), Vector2(H, H), Vector2(1.0, 0.0), oid_b],
		["S", Vector2(H, H), Vector2(-H, H), Vector2(0.0, 1.0), oid_a],
		["W", Vector2(-H, H), Vector2(-H, -H), Vector2(-1.0, 0.0), oid_b],
	]
	for sd_v: Variant in sides:
		var sd: Array = sd_v
		var tag: String = str(sd[0])
		var p0: Vector2 = sd[1]
		var p1: Vector2 = sd[2]
		var out_n: Vector2 = sd[3]
		var oid: String = str(sd[4])
		var is_open := open_sides.has(tag)
		var mid := (p0 + p1) * 0.5
		var dir := (p1 - p0).normalized()
		var yaw := atan2(out_n.x, out_n.y)
		if is_open:
			var half_len := GARDEN_HALF - 3.2
			for e: float in [-1.0, 1.0]:
				var c2 := mid + dir * (e * (3.2 + half_len * 0.5))
				k.push(k.at(Vector3(c2.x, 0.0, c2.y), yaw))
				k.bx("qb.wash", -half_len * 0.5, 0.0, -0.45, half_len * 0.5, 2.25, 0.45, 0.02)
				k.bx("b." + oid, -half_len * 0.5, 1.65, -0.50, half_len * 0.5, 2.02, 0.50, 0.01)
				k.bx("qb.ashlar", -half_len * 0.5 - 0.1, 2.25, -0.56, half_len * 0.5 + 0.1, 2.42, 0.56, 0.02)
				# Articulated wall piers + recessed carved marble jali viewing windows & stone base plinth breaking sterile white garden walls (`12`–`17`!)
				k.bx("qb.ashlar", -half_len * 0.5, 0.0, -0.50, half_len * 0.5, 0.44, 0.50, 0.01)
				for pi: float in [-half_len * 0.25, half_len * 0.25]:
					k.bx("qb.ashlar", pi - 0.30, 0.0, -0.56, pi + 0.30, 2.52, 0.56, 0.02)
				Parts.framed_jali(k, Vector3(0.0, 0.82, -0.48), PI, 2.2, 0.96, "qb.jali", "qb.ashlar", 0.14)
				Parts.framed_jali(k, Vector3(0.0, 0.82, 0.48), 0.0, 2.2, 0.96, "qb.jali", "qb.ashlar", 0.14)
				k.sol_box(-half_len * 0.5, 0.0, -0.45, half_len * 0.5, 2.42, 0.45)
				k.pop()
			k.push(k.at(Vector3(mid.x, 0.0, mid.y), yaw))
			for sx: float in [-1.0, 1.0]:
				k.bx("qb.ashlar", sx * 3.6 - 0.55, 0.0, -0.75, sx * 3.6 + 0.55, 3.25, 0.75, 0.03)
				k.bx("t." + (oid_a if sx < 0.0 else oid_b), sx * 3.6 - 0.58, 2.35, -0.78, sx * 3.6 + 0.58, 2.95, 0.78, 0.01)
				k.ball("qb.gilt", Vector3(sx * 3.6, 3.52, 0.0), 0.28, 10)
				k.sol_box(sx * 3.6 - 0.55, 0.0, -0.75, sx * 3.6 + 0.55, 3.25, 0.75)
				Parts.spoke_banner(k, Vector3(sx * 5.2, 0.0, 1.2), 0.0, sp_a if sx < 0.0 else sp_b, 7.2, 1.4)
			Parts.gilt_hip_roof(k, 0.0, 3.28, 0.0, 8.2, 2.2, 1.35, "qb.roof.gilt", 0.55)
			Parts.hanging_lantern(k, Vector3(0.0, 3.22, 0.0), 0.58, 0.92, "qb.lamp")
			k.pop()
		else:
			k.push(k.at(Vector3(mid.x, 0.0, mid.y), yaw))
			k.bx("qb.wash", -H, 0.0, -0.45, H, 2.25, 0.45, 0.02)
			k.bx("b." + oid, -H, 1.65, -0.50, H, 2.02, 0.50, 0.01)
			k.bx("qb.ashlar", -H - 0.1, 2.25, -0.56, H + 0.1, 2.42, 0.56, 0.02)
			k.bx("qb.ashlar", -H, 0.0, -0.50, H, 0.44, 0.50, 0.01)
			for pi: float in [-18.0, -9.0, 0.0, 9.0, 18.0]:
				k.bx("qb.ashlar", pi - 0.32, 0.0, -0.56, pi + 0.32, 2.52, 0.56, 0.02)
				if absf(pi) < 16.0:
					Parts.framed_jali(k, Vector3(pi + 4.5, 0.82, -0.48), PI, 2.2, 0.96, "qb.jali", "qb.ashlar", 0.14)
					Parts.framed_jali(k, Vector3(pi + 4.5, 0.82, 0.48), 0.0, 2.2, 0.96, "qb.jali", "qb.ashlar", 0.14)
					Parts.shrub_tuft(k, "lf.fern", Vector3(pi, 0.02, -0.75), 0.86, pi)
					Parts.shrub_tuft(k, "lf.green", Vector3(pi + 2.2, 0.02, -0.68), 0.72, pi * 1.4)
				if int(absf(pi)) % 18 == 0:
					Parts.wall_sconce(k, Vector3(pi, 1.55, -0.56), PI, "qb.lamp")
			k.sol_box(-H, 0.0, -0.45, H, 2.42, 0.45)
			k.pop()

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * H - 0.8, 0.0, sz * H - 0.8, sx * H + 0.8, 3.1, sz * H + 0.8, 0.04)
			k.ball("qb.gilt", Vector3(sx * H, 3.42, sz * H), 0.30, 10)
			k.sol_box(sx * H - 0.8, 0.0, sz * H - 0.8, sx * H + 0.8, 3.1, sz * H + 0.8)


## ---------------------------------------------------------------- NE: STONE GARDEN (Crimson & Gold)
static func _build_ne_stone(parent: Node3D, mats: QbMats, _body: StaticBody3D, origin: Vector3, lights_out: Array) -> int:
	var nd := Node3D.new()
	nd.name = "Garden_NE_Stone"
	nd.position = origin
	parent.add_child(nd)

	var k := Kit.new()
	_build_garden_wall(k, "cr", "go", 0, 2, ["S", "W"])

	# Central Raked Mineral Gravel Basin (30 x 30 m, centered at (-2, 2))
	var gc := Vector2(-2.0, 2.0)
	var gh := 15.0
	k.bx("qb.ashlar", gc.x - gh - 0.6, 0.0, gc.y - gh - 0.6, gc.x + gh + 0.6, 0.30, gc.y - gh, 0.02)
	k.bx("qb.ashlar", gc.x - gh - 0.6, 0.0, gc.y + gh, gc.x + gh + 0.6, 0.30, gc.y + gh + 0.6, 0.02)
	k.bx("qb.ashlar", gc.x - gh - 0.6, 0.0, gc.y - gh, gc.x - gh, 0.30, gc.y + gh, 0.02)
	k.bx("qb.ashlar", gc.x + gh, 0.0, gc.y - gh, gc.x + gh + 0.6, 0.30, gc.y + gh, 0.02)
	k.flat("qb.raked", Parts.rect2(gc.x - gh, gc.y - gh, gc.x + gh, gc.y + gh), 0.14, true)

	# 5 Craggy Multi-Lobe Weathered Suiseki Mountain Boulders in organic mossy rings (synced to qb_rake.gdshader!)
	var rocks := [
		Vector3(-9.5, -5.5, 2.3),
		Vector3(-5.2, -9.2, 1.5),
		Vector3(5.8, 3.6, 2.7),
		Vector3(9.4, 7.2, 1.6),
		Vector3(-2.6, 10.4, 1.9),
	]
	var rake_mat: ShaderMaterial = mats.mat("qb.raked") as ShaderMaterial
	if rake_mat != null:
		var r_arr: Array[Vector3] = []
		for rk: Vector3 in rocks:
			r_arr.append(Vector3(rk.x, rk.y, rk.z))
		rake_mat.set_shader_parameter("rocks", r_arr)
		rake_mat.set_shader_parameter("rock_n", r_arr.size())

	for ri in range(rocks.size()):
		var rk: Vector3 = rocks[ri]
		var r_rad := rk.z
		var h_rock := r_rad * (1.15 if ri % 2 == 0 else 1.52)
		Parts.suiseki_boulder(k, Vector3(rk.x, 0.0, rk.y), r_rad, h_rock, ri)

	# Elevated Angled Crimson-and-Gold Contemplation Pavilion in the NE back corner (+17.5, -17.5)
	k.push(k.at(Vector3(17.5, 0.0, -17.5), -PI * 0.25))
	k.bx("qb.ashlar", -5.2, 0.0, -5.2, 5.2, 0.95, 5.2, 0.04)
	k.sol_box(-5.2, 0.0, -5.2, 5.2, 0.95, 5.2)
	k.stair("qb.ashlar", 0.0, 0.0, 7.2, 3.6, 0.95 / 6.0, 2.0 / 6.0, 6, {"nose": "qb.gilt.m"})
	k.quad("qb.rug.cr", Vector3(-3.8, 0.97, -3.8), Vector3(3.8, 0.97, -3.8), Vector3(3.8, 0.97, 3.8), Vector3(-3.8, 0.97, 3.8), Vector3.UP)
	for cx: float in [-4.2, 4.2]:
		for cz: float in [-4.2, 4.2]:
			Parts.bracket_column(k, Vector3(cx, 0.95, cz), 3.8, 0.0, "qb.lacq.r", "qb.gilt", 0.20, true)
	k.flat("qb.coffer", Parts.rect2(-4.4, -4.4, 4.4, 4.4), 4.74, false)
	var ptop := Parts.gilt_hip_roof(k, 0.0, 4.75, 0.0, 9.2, 9.2, 2.8, "qb.roof.gilt", 1.15)
	Parts.wheel_finial(k, Vector3(0.0, ptop, 0.0), 0.0, 0.85)
	Parts.hanging_lantern(k, Vector3(0.0, 4.72, 0.0), 0.88, 1.05, "qb.lamp")
	Parts.stone_bench(k, Vector3(0.0, 0.95, -2.6), 0.0, 4.2)
	# Furnished low carved teak tea & contemplation altar + ceramic tea service & cushions!
	k.bx("qb.timber.r", -1.45, 0.95, -0.65, 1.45, 1.48, 0.65, 0.02)
	k.lathe_at("qb.bronze", Vector2(-0.45, 0.0), PackedVector2Array([Vector2(0.14, 1.48), Vector2(0.24, 1.68), Vector2(0.12, 1.84)]), 10)
	k.lathe_at("qb.ceramic.tq", Vector2(0.45, 0.05), PackedVector2Array([Vector2(0.08, 1.48), Vector2(0.12, 1.60), Vector2(0.09, 1.62)]), 8)
	for sx_c: float in [-2.4, 2.4]:
		k.taper("qb.rug.go", Parts.rect2(sx_c - 0.55, -0.55, sx_c + 0.55, 0.55), 0.96, Parts.rect2(sx_c - 0.45, -0.45, sx_c + 0.45, 0.45), 1.14, {"top": true})
	Parts.incense_brazier(k, Vector3(0.0, 0.95, 2.6), 0.78)
	k.pop()

	# Perimeter Mossy Soil Border Beds (lush MultiMesh golden ginkgos, crimson blossoms & cypresses planted by `qb_flora.gd`!) + Viewing Benches!
	k.flat("qb.moss", Parts.rect2(-23.8, -25.2, 13.5, -19.2), 0.015, true)
	k.flat("qb.moss", Parts.rect2(19.2, -13.5, 25.2, 23.8), 0.015, true)
	Parts.stone_bench(k, Vector3(-19.8, 0.0, 12.0), PI * 0.5, 3.2)
	Parts.stone_bench(k, Vector3(6.0, 0.0, 20.5), PI, 3.2)

	# 8 Low Carved Stone Garden Lanterns grazing the raked mineral gravel waves at night!
	var bollard_pts := [
		Vector3(-18.2, 0.0, -13.6), Vector3(-2.0, 0.0, -14.2), Vector3(14.2, 0.0, -13.6),
		Vector3(-18.2, 0.0, 2.0),   Vector3(14.2, 0.0, 2.0),
		Vector3(-18.2, 0.0, 18.2),  Vector3(-2.0, 0.0, 18.4),  Vector3(14.2, 0.0, 18.2),
	]
	for bi in range(bollard_pts.size()):
		Parts.garden_bollard_lamp(k, bollard_pts[bi], float(bi) * 0.5, "g.go" if bi % 2 == 0 else "g.cr")

	var st := k.build(nd, mats, Parts.make_body(nd, "GardenCol"), 1)
	var warm := Color(1.0, 0.78, 0.44)
	Parts.add_light(nd, lights_out, Vector3(17.5, 4.0, -17.5), warm, 0.0, 4.8, 26.0, false, 1.50)
	# Physically grounded warm lantern lights mounted DIRECTLY AT actual stone perimeter bollard lanterns (ZERO unmotivated orange glow pools inside dry sand in `28`!)
	Parts.add_light(nd, lights_out, Vector3(-18.2, 1.35, -13.6), warm, 0.0, 2.2, 16.0, false, 1.65)
	Parts.add_light(nd, lights_out, Vector3(14.2, 1.35, 2.0), warm, 0.0, 2.2, 16.0, false, 1.65)
	Parts.add_light(nd, lights_out, Vector3(-2.0, 1.35, 18.4), warm, 0.0, 2.2, 16.0, false, 1.65)
	Parts.add_light(nd, lights_out, Vector3(-18.2, 1.35, 18.2), warm, 0.0, 2.4, 16.0, false, 1.60)
	return int(st["tris"])


## ---------------------------------------------------------------- SE: LOTUS WATER GARDEN (Gold & Turquoise)
static func _build_se_lotus(parent: Node3D, mats: QbMats, _body: StaticBody3D, origin: Vector3, lights_out: Array) -> int:
	var nd := Node3D.new()
	nd.name = "Garden_SE_LotusWater"
	nd.position = origin
	parent.add_child(nd)

	var k := Kit.new()
	_build_garden_wall(k, "go", "tq", 2, 4, ["N", "W"])

	# Sweeping Turquoise-Tiled Lotus Reflecting Pool (34 x 34 m) with darkened wet splash kerbs
	var ph := 17.0
	for sx: float in [-1.0, 1.0]:
		k.bx("qb.wet", -ph - 0.8, 0.0, sx * (ph + 0.4) - 0.4, ph + 0.8, 0.48, sx * (ph + 0.4) + 0.4, 0.03)
		k.bx("qb.wet", sx * (ph + 0.4) - 0.4, 0.0, -ph, sx * (ph + 0.4) + 0.4, 0.48, ph, 0.03)
		k.bx("t.tq", -ph - 0.84, 0.14, sx * (ph + 0.4) - 0.44, ph + 0.84, 0.38, sx * (ph + 0.4) + 0.44, 0.01)
	k.flat("qb.water.tq", Parts.rect2(-ph, -ph, ph, ph), 0.34, true)

	# Sculpted Organic Multi-Boulder Mossy Mountain Waterfall Cascade (replaces staircase blocks in `13`/`14`!)
	Parts.suiseki_boulder(k, Vector3(15.6, 0.0, -4.4), 2.65, 2.85, 21)
	Parts.suiseki_boulder(k, Vector3(15.6, 0.0, 4.4), 2.55, 2.50, 33)
	Parts.suiseki_boulder(k, Vector3(16.1, 0.0, 0.0), 2.45, 3.10, 47)
	Parts.suiseki_boulder(k, Vector3(14.4, 0.0, -2.5), 1.95, 1.90, 59)
	Parts.suiseki_boulder(k, Vector3(14.4, 0.0, 2.5), 1.90, 1.80, 71)
	Parts.suiseki_boulder(k, Vector3(13.2, 0.0, -1.6), 1.35, 1.25, 83)
	Parts.suiseki_boulder(k, Vector3(13.3, 0.0, 1.7), 1.40, 1.15, 97)
	# Irregular rock-shelved alpine cascade ribbons tumbling naturally between mossy boulders into foaming plunge pool!
	k.flat("qb.water.flow", Parts.reg_poly(10, 1.45, 0.2, Vector2(14.6, 0.0)), 1.66, true)
	k.flat("qb.water.flow", Parts.reg_poly(10, 1.20, 0.5, Vector2(13.4, 0.1)), 1.02, true)
	for wf_spec: Array in [[-1.15, 1.64, 0.98, 0.52], [-0.20, 1.68, 0.35, 0.62], [0.75, 1.60, 0.98, 0.48], [1.45, 1.32, 0.35, 0.42]]:
		var wz: float = wf_spec[0]
		var yt: float = wf_spec[1]
		var yb: float = wf_spec[2]
		var hw: float = wf_spec[3]
		var xt := 14.22 if yt > 1.5 else 13.45
		var xb := xt - (yt - yb) * 0.55
		k.quad("qb.water.flow", Vector3(xt, yt, wz - hw), Vector3(xt, yt, wz + hw), Vector3(xb, yb, wz + hw * 1.12), Vector3(xb, yb, wz - hw * 1.12), Vector3(-0.92, 0.38, 0.0))
	for wf_low: float in [-0.95, 0.05, 0.95]:
		k.quad("qb.water.flow", Vector3(13.15, 1.00, wf_low - 0.46), Vector3(13.15, 1.00, wf_low + 0.46), Vector3(12.62, 0.34, wf_low + 0.54), Vector3(12.62, 0.34, wf_low - 0.54), Vector3(-0.92, 0.38, 0.0))
	k.band("qb.water.flow", Parts.reg_poly(16, 2.15, 0.0, Vector2(12.0, 0.0)), Parts.reg_poly(16, 0.40, 0.0, Vector2(12.0, 0.0)), 0.354, true)
	k.band("qb.wet", Parts.reg_poly(16, 3.10, 0.0, Vector2(12.4, 0.0)), Parts.reg_poly(16, 2.05, 0.0, Vector2(12.4, 0.0)), 0.350, true)
	for fpt: Vector3 in [Vector3(14.8, 1.55, -2.9), Vector3(14.8, 1.55, 2.9), Vector3(13.4, 1.12, -2.5), Vector3(13.5, 1.12, 2.5), Vector3(15.5, 2.45, -1.5), Vector3(15.5, 2.45, 1.5), Vector3(12.9, 0.92, -1.8), Vector3(12.8, 0.88, 1.9)]:
		Parts.shrub_tuft(k, "lf.fern", fpt, 1.18, fpt.z * 1.4)
	k.sol_box(12.6, 0.0, -5.2, 17.6, 2.2, 5.2)

	# Central Octagonal Island & Gold-Eaved Water Pavilion (FURNISHED with crimson silk carpet, carved benches, cushions & tea altar!)
	k.prism("qb.ashlar", Parts.reg_poly(8, 6.2, PI / 8.0), 0.0, 0.56)
	k.band("qb.wet", Parts.reg_poly(8, 6.35, PI / 8.0), Parts.reg_poly(8, 5.8, PI / 8.0), 0.58, true)
	k.band("t.tq", Parts.reg_poly(8, 5.80, PI / 8.0), Parts.reg_poly(8, 5.15, PI / 8.0), 0.585, true)
	k.flat("qb.cut.stone", Parts.reg_poly(8, 5.18, PI / 8.0), 0.582, true)
	k.flat("qb.rug.cr", Parts.reg_poly(8, 3.65, PI / 8.0), 0.592, true)
	k.sol_floor(Parts.reg_poly(8, 6.2, PI / 8.0), 0.56, 0.8)
	for ci in range(8):
		var a := PI / 8.0 + float(ci) * PI * 0.25
		Parts.bracket_column(k, Vector3(cos(a) * 4.8, 0.56, sin(a) * 4.8), 4.1, -a, "qb.lacq.r", "qb.gilt", 0.20, true)
	# 4 Carved perimeter meditation benches with golden silk cushions facing the central bronze incense altar!
	for bi_p in range(4):
		var ba_p := float(bi_p) * PI * 0.5 + PI * 0.25
		Parts.stone_bench(k, Vector3(sin(ba_p) * 3.1, 0.58, cos(ba_p) * 3.1), ba_p + PI, 2.2)
		k.push(k.at(Vector3(sin(ba_p) * 3.1, 1.19, cos(ba_p) * 3.1), ba_p + PI))
		k.taper("qb.rug.go", Parts.rect2(-0.82, -0.26, 0.82, 0.26), 0.0, Parts.rect2(-0.74, -0.22, 0.74, 0.22), 0.12, {"top": true})
		k.pop()
	# Low octagonal teak offering ring around the central bronze brazier with lotus bowls
	k.prism("qb.timber.r", Parts.reg_poly(8, 1.45, PI / 8.0), 0.58, 0.96)
	k.flat("qb.coffer", Parts.reg_poly(8, 5.0, PI / 8.0), 4.64, false)
	# Sweeping 2-tier octagonal gold-tiled pavilion roof with upturned golden corner hip-ribs & finials (`13`!)
	k.taper("qb.roof.gilt", Parts.reg_poly(8, 6.75, PI / 8.0), 4.66, Parts.reg_poly(8, 3.6, PI / 8.0), 6.20, {"top": false})
	k.taper("qb.roof.gilt", Parts.reg_poly(8, 3.6, PI / 8.0), 6.20, Parts.reg_poly(8, 0.35, PI / 8.0), 7.65, {"top": true})
	for rib_p in range(8):
		var rp_a := PI / 8.0 + float(rib_p) * PI * 0.25
		k.tube("qb.gilt", PackedVector3Array([
			Vector3(cos(rp_a) * 6.85, 4.74, sin(rp_a) * 6.85),
			Vector3(cos(rp_a) * 3.65, 6.24, sin(rp_a) * 3.65),
			Vector3(cos(rp_a) * 0.38, 7.66, sin(rp_a) * 0.38),
		]), [0.11, 0.09, 0.07], 6, false)
		k.ball("qb.gilt", Vector3(cos(rp_a) * 6.92, 4.86, sin(rp_a) * 6.92), 0.14, 8)
	Parts.wheel_finial(k, Vector3(0.0, 7.65, 0.0), 0.0, 0.92)
	Parts.hanging_lantern(k, Vector3(0.0, 4.62, 0.0), 0.92, 1.15, "qb.lamp")
	Parts.incense_brazier(k, Vector3(0.0, 0.58, 0.0), 0.90)

	# 2 Sculpted Walkable Stone Arched Footbridges connecting the North (0.0) & West (+PI*0.5) Gates cleanly to the Island Pavilion
	# (LEAVES THE EAST WATERFALL ROCKERY 100% UNOBSTRUCTED — ZERO bridge crashing into waterfall rocks in `13`/`14`!)
	for br_yaw: float in [0.0, PI * 0.5]:
		k.push(k.at(Vector3.ZERO, br_yaw))
		var segs := 10
		var z0 := -17.6
		var z1 := -5.6
		for si in range(segs):
			var t0 := float(si) / float(segs)
			var t1 := float(si + 1) / float(segs)
			var za := lerpf(z0, z1, t0)
			var zb := lerpf(z0, z1, t1)
			var ya := 0.38 + sin(t0 * PI) * 1.10
			var yb := 0.38 + sin(t1 * PI) * 1.10
			var ym := (ya + yb) * 0.5
			var dz := zb - za
			var pitch := atan2(yb - ya, dz)
			var slen := Vector2(dz, yb - ya).length() + 0.08
			k.push(Transform3D(Basis(Vector3.RIGHT, -pitch), Vector3(0.0, ym, (za + zb) * 0.5)))
			# Arched stone bridge deck
			k.bx("qb.ashlar", -1.45, -0.26, -slen * 0.5, 1.45, 0.02, slen * 0.5, 0.02)
			# Openwork carved stone balustrades: low kerb + slender balusters + curved handrail + gilt lotus-bud finials!
			for sx: float in [-1.0, 1.0]:
				var rx := sx * 1.32
				k.bx("qb.plinth", rx - 0.12, 0.02, -slen * 0.5, rx + 0.12, 0.20, slen * 0.5, 0.01)
				k.bx("qb.ashlar", rx - 0.10, 0.72, -slen * 0.5, rx + 0.10, 0.84, slen * 0.5, 0.01)
				k.bx("qb.gilt.m", rx - 0.12, 0.84, -slen * 0.5, rx + 0.12, 0.89, slen * 0.5, 0.01)
				for bz_off: float in [-slen * 0.26, slen * 0.26]:
					k.bx("qb.ashlar", rx - 0.06, 0.18, bz_off - 0.06, rx + 0.06, 0.74, bz_off + 0.06, 0.01)
				if si == 5:
					# Sculpted Mid-Span Bronze & Frosted-Glass Bridge Post Lantern (physically grounds mid-span bridge lights in `13` Day & `14` Night!)
					k.bx("qb.ashlar", rx - 0.14, 0.02, -slen * 0.14, rx + 0.14, 0.98, slen * 0.14, 0.01)
					k.prism("qb.bronze", Parts.reg_poly(6, 0.14, 0.0, Vector2(rx, 0.0)), 0.98, 1.06)
					k.prism("qb.lamp", Parts.reg_poly(6, 0.11, 0.0, Vector2(rx, 0.0)), 1.06, 1.34)
					k.taper("qb.bronze", Parts.reg_poly(6, 0.19, 0.0, Vector2(rx, 0.0)), 1.34, Parts.reg_poly(6, 0.03, 0.0, Vector2(rx, 0.0)), 1.52)
					k.ball("qb.gilt", Vector3(rx, 1.56, 0.0), 0.055, 8)
				elif si % 2 == 0:
					# Carved newel post with golden lotus-bud finial
					k.bx("qb.ashlar", rx - 0.12, 0.02, -slen * 0.45, rx + 0.12, 0.94, -slen * 0.25, 0.01)
					k.ball("qb.gilt", Vector3(rx, 1.04, -slen * 0.35), 0.095, 8, 1.35)
			k.sol_box(-1.45, -0.26, -slen * 0.5, 1.45, 0.02, slen * 0.5)
			k.pop()
		# Warm bridgehead bollards on both shore and island landings!
		for sx: float in [-1.0, 1.0]:
			Parts.garden_bollard_lamp(k, Vector3(sx * 1.85, 0.0, -18.2), 0.0, "qb.lamp")
			Parts.garden_bollard_lamp(k, Vector3(sx * 1.65, 0.56, -5.5), 0.0, "g.go")
		k.pop()

	# Organic Clusters of Real Flat Circular V-Notched Green Lotus Pads (`Parts.lotus_pad`) & Pink/White Lotus Blooms!
	var lotus_clusters := [
		Vector2(-10.8, 9.5), Vector2(-6.5, 12.8), Vector2(-12.5, 3.8),
		Vector2(6.8, 11.4),  Vector2(10.5, 7.2),  Vector2(2.6, 13.8),
		Vector2(9.2, -9.8),  Vector2(4.8, -12.6), Vector2(-9.6, -10.4),
		Vector2(-13.8, -5.6), Vector2(9.8, 2.2),  Vector2(-4.2, 8.8),
		Vector2(8.4, -4.6),  Vector2(-12.2, 13.0),
	]
	for ci in range(lotus_clusters.size()):
		var cc: Vector2 = lotus_clusters[ci]
		var n_pads := 5 + (ci % 3)
		for pi in range(n_pads):
			var a := float(pi) * 2.39996 + float(ci) * 1.1
			var dist := 0.45 + sqrt(float(pi) / float(n_pads)) * 2.15
			var px := cc.x + cos(a) * dist
			var pz := cc.y + sin(a) * dist
			if absf(px) > 15.8 or absf(pz) > 15.8 or (px > 10.8 and absf(pz) < 5.6):
				continue
			if (absf(px) < 2.2 and pz < -4.8) or (absf(pz) < 2.2 and px < -4.8) or Vector2(px, pz).length() < 6.8:
				continue
			var pad_r := 0.34 + 0.14 * fposmod(sin(float(ci * 13 + pi * 7)) * 43.1, 1.0)
			Parts.lotus_pad(k, Vector3(px, 0.358, pz), pad_r, a * 1.7)
			if pi % 2 == 0 and pi < 4:
				# Cradle EVERY lotus bloom cleanly inside a cozy cluster of 2 overlapping lily pads (ZERO orphan floating blooms!)
				Parts.lotus_pad(k, Vector3(px + cos(a + 1.2) * 0.36, 0.356, pz + sin(a + 1.2) * 0.36), pad_r * 0.84, a + 2.4)
				Parts.lotus_pad(k, Vector3(px + cos(a - 1.4) * 0.32, 0.355, pz + sin(a - 1.4) * 0.32), pad_r * 0.78, a - 1.9)
				Parts.shrub_tuft(k, "lf.lotus.blm", Vector3(px, 0.366, pz), 0.46 + 0.10 * float(pi % 2), a)

	# 6 Organic Asymmetric Marsh Reed Clusters tucked into pool corners & flanking spillway (zero soldier rows!)
	var reed_clusters := [
		[Vector2(-15.6, 15.4), 7, 1.65],
		[Vector2(-6.2, 15.8),  5, 1.35],
		[Vector2(14.8, 15.2),  8, 1.75],
		[Vector2(15.6, 7.6),   6, 1.45],
		[Vector2(15.4, -7.8),  6, 1.50],
		[Vector2(14.4, -15.4), 6, 1.30],
	]
	for rci in range(reed_clusters.size()):
		var rc: Array = reed_clusters[rci]
		var rpos: Vector2 = rc[0]
		var rcnt: int = int(rc[1])
		var base_sz: float = float(rc[2])
		for ri in range(rcnt):
			var ra := float(ri) * 2.1 + float(rci) * 1.3
			var rr := 0.35 + float(ri) * 0.34
			var rx := clampf(rpos.x + cos(ra) * rr, -16.4, 16.4)
			var rz := clampf(rpos.y + sin(ra) * rr, -16.4, 16.4)
			var rsz := base_sz * (0.68 + 0.45 * fposmod(sin(float(rci * 17 + ri * 11)) * 31.7, 1.0))
			Parts.shrub_tuft(k, "lf.reed", Vector3(rx, 0.30, rz), rsz, ra)

	# 4 Corner Mossy Planting Beds (lush MultiMesh trees & fern shrubs planted by `qb_flora.gd`!) + Perimeter Bollard Lamps
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.flat("qb.moss", Parts.reg_poly(12, 3.4, 0.0, Vector2(sx * 21.8, sz * 21.8)), 0.016, true)
			Parts.garden_bollard_lamp(k, Vector3(sx * 18.2, 0.0, sz * 18.2), 0.0, "g.tq" if sx > 0.0 else "qb.lamp")

	var st := k.build(nd, mats, Parts.make_body(nd, "GardenCol"), 1)
	var warm := Color(1.0, 0.80, 0.44)
	# Shadow-casting downward SpotLight inside the octagonal water pavilion (ZERO fiery orange light bleeding up onto the 8 exterior golden hip roof ribs in `14`!)
	Parts.add_spot(nd, lights_out, Vector3(0.0, 4.10, 0.0), Vector3(0.0, 0.58, 0.0), warm, 0.0, 6.8, 15.0, 66.0, true)
	# Subtle warm rockery cascade accent & physically grounded arched bridge lantern pools (`spec = 0.0` -> ZERO floating specular orbs reflecting in the dark foreground water of `14`!)
	Parts.add_light(nd, lights_out, Vector3(12.8, 1.4, 0.0), Color(0.84, 0.74, 0.56), 0.0, 0.65, 11.0, false, 1.75, 0.0)
	Parts.add_light(nd, lights_out, Vector3(-11.5, 1.75, 0.0), warm, 0.0, 2.4, 14.0, false, 1.58, 0.0)
	Parts.add_light(nd, lights_out, Vector3(0.0, 1.75, -11.5), warm, 0.0, 2.4, 14.0, false, 1.58, 0.0)
	Parts.add_light(nd, lights_out, Vector3(-1.85, 1.15, -18.2), warm, 0.0, 1.6, 10.0, false, 1.68, 0.0)
	Parts.add_light(nd, lights_out, Vector3(-18.2, 1.15, -1.85), warm, 0.0, 1.6, 10.0, false, 1.68, 0.0)
	return int(st["tris"])


## ---------------------------------------------------------------- SW: WALKING CIRCLE GARDEN (Turquoise & Violet)
static func _build_sw_circle(parent: Node3D, mats: QbMats, _body: StaticBody3D, origin: Vector3, lights_out: Array) -> int:
	var nd := Node3D.new()
	nd.name = "Garden_SW_WalkingCircle"
	nd.position = origin
	parent.add_child(nd)

	var k := Kit.new()
	_build_garden_wall(k, "tq", "vi", 4, 6, ["N", "E"])

	# TRUE RADIALLY ORIENTED CONCENTRIC CUT-STONE WEDGE SLABS (`15`, `16` — eliminates Cartesian grid seams across circular labyrinth!)
	k.flat("qb.ashlar", Parts.reg_poly(48, 21.8), 0.012, true)
	for rad_r: Array in [[3.6, 7.2, 24], [7.9, 12.6, 36], [13.4, 18.1, 48], [18.9, 21.6, 56]]:
		var r0_w: float = float(rad_r[0])
		var r1_w: float = float(rad_r[1])
		var n_w: int = int(rad_r[2])
		var da_w := TAU / float(n_w)
		for wi in range(n_w):
			var a_mid := (float(wi) + 0.5) * da_w
			var half_a := da_w * 0.486   # Hairline radial masonry joint gap revealing recessed ashlar mortar!
			var w0 := tan(half_a) * r0_w
			var w1 := tan(half_a) * r1_w
			var slab_k := "qb.cut.stone" if wi % 2 == 0 else "qb.plinth"
			k.push(k.at(Vector3.ZERO, a_mid))
			k.quad(slab_k, Vector3(-w0, 0.020, r0_w), Vector3(w0, 0.020, r0_w), Vector3(w1, 0.020, r1_w), Vector3(-w1, 0.020, r1_w), Vector3.UP)
			k.pop()
	var ring_rs := [7.5, 13.0, 18.5]
	var gap_angs := [0.0, PI * 0.85, PI * 1.55]
	for ri in range(3):
		var rr: float = ring_rs[ri]
		var ga: float = gap_angs[ri]
		var segs := 44   # High-density smoothly curved joined rings (zero rectangular brick gaps!)
		var mk := "mp.tq" if ri % 2 == 0 else "mp.vi"
		k.band(mk, Parts.reg_poly(48, rr - 1.0), Parts.reg_poly(48, rr - 1.48), 0.024, true)
		var open_half := 2.45 / rr
		for si in range(segs):
			var a := float(si) * TAU / float(segs)
			var da := absf(wrapf(a - ga, -PI, PI))
			if da < open_half:
				continue
			var cx := sin(a) * rr
			var cz := cos(a) * rr
			var seg_w := (TAU * rr / float(segs)) * 1.12
			k.push(k.at(Vector3(cx, 0.0, cz), a))
			k.bx("qb.ashlar", -seg_w * 0.5, 0.0, -0.50, seg_w * 0.5, 0.34, 0.50, 0.015)
			k.bx("qb.soil", -seg_w * 0.48, 0.28, -0.38, seg_w * 0.48, 0.36, 0.38, 0.0, "b")
			# Densely overlapping organic living boxwood shrubs in carved stone-kerbed soil beds (ZERO blocky extruded green brick walls in `15`/`16`!)
			k.sol_box(-seg_w * 0.5, 0.0, -0.50, seg_w * 0.5, 0.94, 0.50)
			for sub_u: float in [-seg_w * 0.28, seg_w * 0.28]:
				var h_var := 0.88 + 0.26 * sin(a * 7.0 + sub_u * 3.0)
				Parts.shrub_tuft(k, "lf.tea" if (si + int(sub_u > 0.0)) % 2 == 0 else "lf.green", Vector3(sub_u, 0.34, 0.0), h_var, a * 2.3 + sub_u)
			if si % 5 == 0:
				Parts.shrub_tuft(k, "lf.violet" if ri == 1 else "lf.white", Vector3(0.0, 0.52, 0.0), 0.72, a * 3.1)
			k.pop()
		# Crisp stone threshold piers + pathway lantern bollards cleanly terminating each labyrinth ring opening!
		for s: float in [-1.0, 1.0]:
			var pa := ga + s * (open_half + 0.30 / rr)
			k.push(k.at(Vector3(sin(pa) * rr, 0.0, cos(pa) * rr), pa))
			k.bx("qb.ashlar", -0.32, 0.0, -0.56, 0.32, 0.98, 0.56, 0.02)
			k.ball("qb.gilt", Vector3(0.0, 1.12, 0.0), 0.14, 8)
			k.pop()
			# Pull pathway lantern bollards cleanly INWARD onto open stone walk (`rr - 0.98`, ZERO glowing cubes buried inside shrubs in `16`!)
			var ba := ga + s * (open_half + 0.36 / rr)
			Parts.garden_bollard_lamp(k, Vector3(sin(ba) * (rr - 0.98), 0.0, cos(ba) * (rr - 0.98)), ba, "g.tq" if ri % 2 == 0 else "g.vi")

	# 4 Inner-Ring Stone Meditation Benches nestled peacefully inside the labyrinth walk
	for bi in range(4):
		var ba := float(bi) * PI * 0.5 + PI * 0.25
		Parts.stone_bench(k, Vector3(sin(ba) * 10.2, 0.0, cos(ba) * 10.2), ba + PI, 2.4)

	# Central Sanctuary Chorten on stepped turquoise & violet plinth
	k.prism("qb.ashlar", Parts.reg_poly(12, 3.6), 0.0, 0.36)
	k.band("t.tq", Parts.reg_poly(12, 3.65), Parts.reg_poly(12, 3.10), 0.38, true)
	Parts.chorten(k, Vector3(0.0, 0.36, 0.0), 1.08, "b.vi")

	# 4 Recessed Curving Corner Stone Meditation Benches & Glazed Turquoise/Violet Ceramic Planters
	for ci in range(4):
		var ca := float(ci) * PI * 0.5 + PI * 0.25
		var dist := 22.8
		var bx := sin(ca) * dist
		var bz := cos(ca) * dist
		Parts.stone_bench(k, Vector3(bx, 0.0, bz), ca + PI, 3.4)
		for s: float in [-1.0, 1.0]:
			var ea := ca + s * 0.14
			var ux := sin(ea) * 21.8
			var uz := cos(ea) * 21.8
			var ck := "qb.terra" if (ci + int(s > 0.0)) % 2 == 0 else "qb.bronze"
			k.push(Transform3D(Basis.IDENTITY, Vector3(ux, 0.0, uz)))
			k.prism("qb.ashlar", Parts.reg_poly(8, 0.56, PI / 8.0), 0.0, 0.22)
			k.lathe(ck, PackedVector2Array([Vector2(0.36, 0.22), Vector2(0.54, 0.56), Vector2(0.48, 0.88), Vector2(0.56, 0.96), Vector2(0.44, 0.98)]), 14)
			k.prism("qb.soil", Parts.reg_poly(12, 0.44), 0.84, 0.94)
			Parts.shrub_tuft(k, "lf.violet" if ck == "qb.bronze" else "lf.white", Vector3(0.0, 0.92, 0.0), 1.05, ea)
			k.sol_cyl(Vector3.ZERO, 0.58, 0.98)
			k.pop()
		# Natural mossy corner bed (lush MultiMesh canopy planted cleanly in corner by `qb_flora.gd`!)
		k.flat("qb.moss", Parts.reg_poly(12, 2.8, 0.0, Vector2(sin(ca) * 23.4, cos(ca) * 23.4)), 0.016, true)

	var st := k.build(nd, mats, Parts.make_body(nd, "GardenCol"), 1)
	var warm := Color(1.0, 0.80, 0.44)
	# Grounded warm bollard lantern lights placed STRICTLY AT ACTUAL PHYSICAL STONE BOLLARD FIXTURES (`gap_angs = [0.0, PI*0.85, PI*1.55]` -> ZERO orphan light pools in `16`!)
	for ri_l in range(3):
		var rr_l: float = ring_rs[ri_l] - 0.98
		var ga_l: float = gap_angs[ri_l]
		var ba_l: float = ga_l + (2.45 / ring_rs[ri_l] + 0.36 / ring_rs[ri_l])
		Parts.add_light(nd, lights_out, Vector3(sin(ba_l) * rr_l, 1.18, cos(ba_l) * rr_l), warm, 0.0, 2.3, 15.5, false, 1.68, 0.08)
	var ba_l2: float = gap_angs[1] - (2.45 / ring_rs[1] + 0.36 / ring_rs[1])
	Parts.add_light(nd, lights_out, Vector3(sin(ba_l2) * (ring_rs[1] - 0.98), 1.18, cos(ba_l2) * (ring_rs[1] - 0.98)), warm, 0.0, 2.2, 15.0, false, 1.68, 0.08)
	return int(st["tris"])


## ---------------------------------------------------------------- NW: GROVE OF CELLS (Violet & Crimson)
static func _build_nw_grove(parent: Node3D, mats: QbMats, _body: StaticBody3D, origin: Vector3, lights_out: Array) -> int:
	var nd := Node3D.new()
	nd.name = "Garden_NW_GroveOfCells"
	nd.position = origin
	parent.add_child(nd)

	var k := Kit.new()
	_build_garden_wall(k, "vi", "cr", 6, 0, ["S", "E"])

	# Lush Natural Woodland Floor & Organic Irregular Flagstone Stepping Stones (ZERO concrete straight stripes or marble boxes!)
	k.flat("qb.moss", Parts.rect2(-25.8, -25.8, 25.8, 25.8), 0.012, true)
	k.flat("qb.court.floor", Parts.reg_poly(24, 9.6), 0.022, true)
	# Irregular embedded stone stepping pavers nestled gently into woodland moss (ZERO flat white sticker rectangles in `17`/`29`!)
	for step_i in range(10):
		var t := float(step_i) / 9.0
		var z_s := lerpf(9.8, 25.2, t)
		var x_wiggle := sin(t * PI * 2.0) * 0.85
		var sw_s := 0.72 + 0.24 * sin(float(step_i) * 2.7)
		k.taper("qb.cut.stone", Parts.reg_poly(7, sw_s, float(step_i) * 0.6, Vector2(x_wiggle, z_s)), -0.02, Parts.reg_poly(7, sw_s * 0.90, float(step_i) * 0.6, Vector2(x_wiggle, z_s)), 0.036, {"top": true})
		var x_e := lerpf(9.8, 25.2, t)
		var z_wiggle := cos(t * PI * 1.8) * 0.85
		var sw_e := 0.72 + 0.24 * cos(float(step_i) * 2.3)
		k.taper("qb.cut.stone", Parts.reg_poly(7, sw_e, float(step_i) * 0.8, Vector2(x_e, z_wiggle)), -0.02, Parts.reg_poly(7, sw_e * 0.90, float(step_i) * 0.8, Vector2(x_e, z_wiggle)), 0.036, {"top": true})

	# Gentle Stone-Lined Spring Rill feeding a Central Circular Reflecting Basin with Carved Bronze Lotus Fountain (ZERO frosted plastic cone in `17`/`29`!)
	k.bx("qb.wet", -25.0, 0.0, -1.2, -4.0, 0.24, 1.2, 0.02)
	k.flat("qb.water.clear", Parts.rect2(-24.8, -0.78, -4.0, 0.78), 0.18, true)
	k.taper("qb.ashlar", Parts.reg_poly(24, 4.4), 0.0, Parts.reg_poly(24, 4.2), 0.48, {"top": false})
	k.band("qb.cut.stone", Parts.reg_poly(24, 4.25), Parts.reg_poly(24, 3.65), 0.48, true)
	k.flat("qb.water.clear", Parts.reg_poly(24, 3.72), 0.38, true)
	# Ornate carved stone basin + cast-bronze lotus finial with delicate 6-ribbed spilling water streams!
	k.lathe("qb.wet", PackedVector2Array([Vector2(0.88, 0.20), Vector2(0.56, 0.62), Vector2(1.36, 0.92), Vector2(1.28, 1.04), Vector2(1.12, 0.96)]), 18)
	k.flat("qb.water.clear", Parts.reg_poly(16, 1.18), 0.98, true)
	k.lathe("qb.bronze", PackedVector2Array([Vector2(0.32, 0.92), Vector2(0.20, 1.38), Vector2(0.58, 1.62), Vector2(0.16, 1.96), Vector2(0.0, 2.08)]), 16)
	for spi in range(6):
		var sa := float(spi) * TAU / 6.0
		var p_top := Vector3(cos(sa) * 1.16, 0.96, sin(sa) * 1.16)
		var p_mid := Vector3(cos(sa) * 1.48, 0.72, sin(sa) * 1.48)
		var p_bot := Vector3(cos(sa) * 1.62, 0.36, sin(sa) * 1.62)
		k.tube("qb.water.flow", PackedVector3Array([p_top, p_mid, p_bot]), 0.042, 6, false)
	k.sol_cyl(Vector3.ZERO, 4.25, 0.50)

	# Bronze Bell Pavilion just North of the spring pool (0, -7.2) — framed completely unobstructed!
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -7.2)))
	k.bx("qb.ashlar", -2.5, 0.0, -2.5, 2.5, 0.38, 2.5, 0.03)
	k.sol_box(-2.5, 0.0, -2.5, 2.5, 0.38, 2.5)
	for sx: float in [-1.9, 1.9]:
		for sz: float in [-1.9, 1.9]:
			Parts.bracket_column(k, Vector3(sx, 0.38, sz), 3.3, 0.0, "qb.lacq.r", "qb.gilt", 0.15, true)
	var btop := Parts.gilt_hip_roof(k, 0.0, 3.68, 0.0, 4.8, 4.8, 1.85, "qb.roof.gilt", 0.65)
	Parts.wheel_finial(k, Vector3(0.0, btop, 0.0), 0.0, 0.58)
	k.lathe("qb.bronze", PackedVector2Array([Vector2(0.08, 3.45), Vector2(0.28, 3.10), Vector2(0.54, 2.15), Vector2(0.64, 1.85), Vector2(0.56, 1.82)]), 16)
	Parts.hanging_lantern(k, Vector3(0.0, 3.62, 1.55), 0.68, 0.85, "qb.lamp")
	k.pop()

	# 8 Upgraded Walkable Stone-and-Timber Hermitage Meditation Cells arrayed in a quiet ring (R = 16.5 m)
	for ci in range(8):
		var a := (float(ci) + 0.5) * TAU / 8.0
		var cx := sin(a) * 16.5
		var cz := cos(a) * 16.5
		var cyaw := atan2(-cx, -cz)   # Facing inward toward the central spring pool!
		var oid := "vi" if ci % 2 == 0 else "cr"
		k.push(k.at(Vector3(cx, 0.0, cz), cyaw))
		# Stepped stone floor slab sunk -0.35 m deep into mossy soil (SEALS base seam — ZERO night light leaks!)
		k.bx("qb.ashlar", -2.02, -0.35, -2.02, 2.02, 0.28, 2.02, 0.02)
		k.bx("qb.plinth", -1.05, -0.10, 1.95, 1.05, 0.14, 2.38, 0.01)
		k.sol_box(-2.02, 0.0, -2.02, 2.02, 0.28, 2.02)
		# 4 Dark Carved Timber Structural Corner Posts & Stepped Eaves Brackets!
		for px: float in [-1.84, 1.84]:
			for pz: float in [-1.84, 1.84]:
				k.bx("qb.timber", px - 0.13, 0.20, pz - 0.13, px + 0.13, 3.16, pz + 0.13, 0.01)
				k.bx("qb.timber.r", px - 0.22, 2.88, pz - 0.22, px + 0.22, 3.14, pz + 0.22, 0.01)
		# Solid back limewash wall articulated with ashlar stone base, timber battens & carved cedar lattice clerestory (ZERO blank white boxes in `17`!)
		k.bx("qb.wash", -1.80, 0.16, -1.88, 1.80, 3.12, -1.52, 0.02)
		k.bx("qb.ashlar", -1.86, 0.16, -1.94, 1.86, 0.82, -1.84, 0.01)
		k.bx("qb.timber", -1.84, 0.80, -1.94, 1.84, 0.94, -1.82, 0.01)
		for b_x: float in [-0.92, 0.0, 0.92]:
			k.bx("qb.timber", b_x - 0.07, 0.82, -1.94, b_x + 0.07, 2.88, -1.84, 0.01)
		Parts.framed_jali(k, Vector3(0.0, 1.55, -1.90), PI, 1.72, 1.18, "qb.jali.wood", "qb.timber.r", 0.10)
		k.sol_box(-1.80, 0.16, -1.88, 1.80, 3.12, -1.52)
		for side: float in [-1.0, 1.0]:
			k.bx("qb.wash", side * 1.72 - 0.16, 0.16, -1.62, side * 1.72 + 0.16, 1.16, 1.72, 0.02)
			k.bx("qb.ashlar", side * 1.72 - 0.20, 0.16, -1.66, side * 1.72 + 0.20, 0.62, 1.74, 0.01)
			Parts.framed_jali(k, Vector3(side * 1.72, 1.16, 0.05), -PI * 0.5 * side, 3.12, 1.76, "qb.jali.wood", "qb.timber", 0.10)
			k.sol_box(side * 1.72 - 0.16, 0.16, -1.62, side * 1.72 + 0.16, 3.12, 1.72)
		# Framed recessed front doorway with dark timber jambs, lintel beam & Order frieze!
		for sx: float in [-1.0, 1.0]:
			k.bx("qb.wash", sx * 1.38 - 0.38, 0.16, 1.56, sx * 1.38 + 0.38, 2.86, 1.86, 0.01)
			k.bx("qb.timber.r", sx * 0.96 - 0.09, 0.22, 1.52, sx * 0.96 + 0.09, 2.66, 1.90, 0.01)
		k.bx("qb.timber.r", -1.10, 2.62, 1.50, 1.10, 2.86, 1.94, 0.01)
		k.bx("b." + oid, -1.96, 2.86, -1.96, 1.96, 3.18, 1.96, 0.01)
		# Refined overhanging pitched hip roof with delicate turned golden lotus lantern finial (zero chunky roof box!)
		k.bx("qb.timber", -2.35, 3.14, -2.35, 2.35, 3.26, 2.35, 0.01)
		var rmat := "qb.roof.slate" if oid == "vi" else "qb.roof.gilt"
		k.taper(rmat, Parts.rect2(-2.55, -2.55, 2.55, 2.55), 3.24, Parts.rect2(-1.25, -1.25, 1.25, 1.25), 3.92, {"top": false})
		k.taper(rmat, Parts.rect2(-1.25, -1.25, 1.25, 1.25), 3.92, Parts.rect2(-0.18, -0.18, 0.18, 0.18), 4.62, {"top": true})
		k.lathe("qb.gilt", PackedVector2Array([Vector2(0.24, 4.60), Vector2(0.14, 4.82), Vector2(0.22, 4.98), Vector2(0.05, 5.38), Vector2(0.0, 5.45)]), 10)
		# Interior meditation plinth, Order cushion & warm glowing doorway/interior lantern!
		k.bx("qb.timber", -0.82, 0.28, -1.25, 0.82, 0.68, -0.35, 0.02)
		k.bx("w." + oid, -0.70, 0.68, -1.18, 0.70, 0.78, -0.42, 0.02)
		Parts.hanging_lantern(k, Vector3(0.0, 2.62, 1.32), 0.36, 0.72, "qb.lamp")
		Parts.hanging_lantern(k, Vector3(0.0, 3.08, -0.15), 0.65, 0.72, "qb.lamp.in")
		k.pop()

	# Natural Mossy Woodland Perimeter + Lush Fern & Wildflower Undergrowth Clusters around stepping stones (breaks flat turf carpet in `17`/`29`!)
	for fi in range(16):
		var fa := float(fi) * TAU / 16.0 + 0.14
		var fr := 10.8 + float(fi % 3) * 1.4
		var fk_nw := "lf.fern" if fi % 3 == 0 else ("lf.violet" if fi % 3 == 1 else "lf.white")
		Parts.shrub_tuft(k, fk_nw, Vector3(sin(fa) * fr, 0.0, cos(fa) * fr), 0.85 + 0.25 * float(fi % 2), fa)

	# 4 Low Pathway Lantern Bollards ringing the central spring court + benches overlooking the water!
	for bi in range(4):
		var ba := float(bi) * PI * 0.5 + PI * 0.25
		Parts.garden_bollard_lamp(k, Vector3(sin(ba) * 7.8, 0.0, cos(ba) * 7.8), ba, "g.vi" if bi % 2 == 0 else "g.cr")
		Parts.stone_bench(k, Vector3(sin(ba) * 9.8, 0.0, cos(ba) * 9.8), ba + PI, 2.6)

	var st := k.build(nd, mats, Parts.make_body(nd, "GardenCol"), 1)
	var warm := Color(1.0, 0.78, 0.44)
	Parts.add_light(nd, lights_out, Vector3(0.0, 3.4, -7.2), warm, 0.0, 3.4, 18.0, false, 1.62, 0.08)
	Parts.add_light(nd, lights_out, Vector3(5.5, 1.4, 5.5), warm, 0.0, 1.8, 12.0, false, 1.72, 0.05)
	Parts.add_light(nd, lights_out, Vector3(-14.5, 2.6, -7.5), Color(0.95, 0.74, 0.58), 0.0, 2.8, 12.5, false, 1.72, 0.05)
	Parts.add_light(nd, lights_out, Vector3(14.5, 2.6, -7.5), Color(1.0, 0.70, 0.46), 0.0, 2.8, 12.5, false, 1.72, 0.05)
	Parts.add_light(nd, lights_out, Vector3(0.0, 2.6, 14.5), warm, 0.0, 3.0, 14.0, false, 1.68, 0.05)
	Parts.add_light(nd, lights_out, Vector3(10.5, 2.2, 15.5), warm, 0.0, 2.4, 13.0, false, 1.70, 0.05)
	return int(st["tris"])
