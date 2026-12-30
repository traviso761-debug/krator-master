extends RefCounted
## ALL FOUR CORNER MEDITATION GARDENS (`godot/qiblai/qb_gardens.gd`).
## Walkable 54 x 54 m (2,916 m^2) walled sanctuary gardens at the 4 corners of Qiblai's Sacred Precinct `(±176, ±176)`,
## each fusing the colors, stone/tile palettes, waterworks, and color-matched flora (always in proper stone-kerbed
## soil beds!) of its two neighboring cardinal monasteries:
##   0 NE (+176, -176): Stone Garden (Crimson & Gold) — raked mineral gravel (`qb_rake`), standing moss-rimmed rocks,
##                      crimson/gold lanterns, angled elevated contemplation pavilion.
##   1 SE (+176, +176): Lotus Water Garden (Gold & Turquoise) — stepped turquoise-tiled lotus reflecting pools,
##                      2 walkable stone arched footbridges, water spillway with wet splash stone, gold-eaved water pavilion.
##   2 SW (-176, +176): Walking Circle Garden (Turquoise & Violet) — concentric stone meditation labyrinth,
##                      recessed curving stone benches, glazed turquoise/violet ceramic planters, low lantern bollards.
##   3 NW (-176, -176): Grove of Cells (Violet & Crimson) — shaded grove of 8 walkable stone-and-timber hermitage
##                      meditation cells with jali lattice screens, mossy footpaths, spring rill & bell pavilion.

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


## Shared walled perimeter for any corner garden: twin open inward-facing gateways (open sides specified by gate_dirs: ["N","S","E","W"]).
static func _build_garden_wall(k: Kit, oid_a: String, oid_b: String, sp_a: int, sp_b: int, open_sides: Array) -> void:
	var H := GARDEN_HALF
	# Walkable perimeter stone terrace floor under the whole garden + grounded ashlar plinth skirt (-0.40..0.0)
	var sq := Parts.rect2(-H, -H, H, H)
	k.prism("qb.plinth", sq, -0.40, 0.0, {"top": false})
	k.flat("qb.court.floor", sq, 0.0, true)
	k.sol_floor(sq, 0.0, 1.4)

	# 4 walls: N (-Z), E (+X), S (+Z), W (-X)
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
			# Two wall segments leaving a 6.4 m wide ceremonial garden gateway in the middle!
			var half_len := GARDEN_HALF - 3.2
			for e: float in [-1.0, 1.0]:
				var c2 := mid + dir * (e * (3.2 + half_len * 0.5))
				k.push(k.at(Vector3(c2.x, 0.0, c2.y), yaw))
				k.bx("qb.wash", -half_len * 0.5, 0.0, -0.45, half_len * 0.5, 2.25, 0.45, 0.02)
				k.bx("b." + oid, -half_len * 0.5, 1.65, -0.50, half_len * 0.5, 2.02, 0.50, 0.01)
				k.bx("qb.ashlar", -half_len * 0.5 - 0.1, 2.25, -0.56, half_len * 0.5 + 0.1, 2.42, 0.56, 0.02)
				k.sol_box(-half_len * 0.5, 0.0, -0.45, half_len * 0.5, 2.42, 0.45)
				k.pop()
			# Gate piers + gilt finials + pair of neighboring Order banners + gate lanterns!
			k.push(k.at(Vector3(mid.x, 0.0, mid.y), yaw))
			for sx: float in [-1.0, 1.0]:
				k.bx("qb.ashlar", sx * 3.6 - 0.55, 0.0, -0.75, sx * 3.6 + 0.55, 3.25, 0.75, 0.03)
				k.bx("t." + (oid_a if sx < 0.0 else oid_b), sx * 3.6 - 0.58, 2.35, -0.78, sx * 3.6 + 0.58, 2.95, 0.78, 0.01)
				k.ball("qb.gilt", Vector3(sx * 3.6, 3.52, 0.0), 0.28, 10)
				k.sol_box(sx * 3.6 - 0.55, 0.0, -0.75, sx * 3.6 + 0.55, 3.25, 0.75)
				Parts.spoke_banner(k, Vector3(sx * 5.2, 0.0, 1.2), 0.0, sp_a if sx < 0.0 else sp_b, 7.2, 1.4)
			# Timber gate lintel & glazed mini-canopy over garden threshold
			Parts.gilt_hip_roof(k, 0.0, 3.28, 0.0, 8.2, 2.2, 1.35, "qb.roof.gilt", 0.55)
			Parts.hanging_lantern(k, Vector3(0.0, 3.22, 0.0), 0.58, 0.92, "qb.lamp")
			k.pop()
		else:
			k.push(k.at(Vector3(mid.x, 0.0, mid.y), yaw))
			k.bx("qb.wash", -H, 0.0, -0.45, H, 2.25, 0.45, 0.02)
			k.bx("b." + oid, -H, 1.65, -0.50, H, 2.02, 0.50, 0.01)
			k.bx("qb.ashlar", -H - 0.1, 2.25, -0.56, H + 0.1, 2.42, 0.56, 0.02)
			k.sol_box(-H, 0.0, -0.45, H, 2.42, 0.45)
			k.pop()

	# 4 corner stone piers with gilt finials
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", sx * H - 0.8, 0.0, sz * H - 0.8, sx * H + 0.8, 3.1, sz * H + 0.8, 0.04)
			k.ball("qb.gilt", Vector3(sx * H, 3.42, sz * H), 0.30, 10)
			k.sol_box(sx * H - 0.8, 0.0, sz * H - 0.8, sx * H + 0.8, 3.1, sz * H + 0.8)


## ---------------------------------------------------------------- NE: STONE GARDEN (Crimson & Gold)
static func _build_ne_stone(parent: Node3D, mats: QbMats, body: StaticBody3D, origin: Vector3, lights_out: Array) -> int:
	var nd := Node3D.new()
	nd.name = "Garden_NE_Stone"
	nd.position = origin
	parent.add_child(nd)

	var k := Kit.new()
	# NE corner opens inward on South (+Z) and West (-X)
	_build_garden_wall(k, "cr", "go", 0, 2, ["S", "W"])

	# Central Raked Mineral Gravel Basin (30 x 30 m, centered at (-2, 2) so NE pavilion sits in the back corner!)
	var gc := Vector2(-2.0, 2.0)
	var gh := 15.0
	k.bx("qb.ashlar", gc.x - gh - 0.6, 0.0, gc.y - gh - 0.6, gc.x + gh + 0.6, 0.30, gc.y - gh, 0.02)
	k.bx("qb.ashlar", gc.x - gh - 0.6, 0.0, gc.y + gh, gc.x + gh + 0.6, 0.30, gc.y + gh + 0.6, 0.02)
	k.bx("qb.ashlar", gc.x - gh - 0.6, 0.0, gc.y - gh, gc.x - gh, 0.30, gc.y + gh, 0.02)
	k.bx("qb.ashlar", gc.x + gh, 0.0, gc.y - gh, gc.x + gh + 0.6, 0.30, gc.y + gh, 0.02)
	k.flat("qb.raked", Parts.rect2(gc.x - gh, gc.y - gh, gc.x + gh, gc.y + gh), 0.14, true)

	# 5 Sculptural Standing Rock Formations in mossy rings (matched identically to qb_rake.gdshader uniforms!)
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
			r_arr.append(Vector3(rk.x, rk.y, rk.z))   # SnKit.flat assigns UV = (x, +z)
		rake_mat.set_shader_parameter("rocks", r_arr)
		rake_mat.set_shader_parameter("rock_n", r_arr.size())

	for ri in range(rocks.size()):
		var rk: Vector3 = rocks[ri]
		var r_rad := rk.z
		# Mossy collar mound seated cleanly on gravel
		k.taper("qb.moss", Parts.reg_poly(14, r_rad * 1.14, float(ri) * 0.4, Vector2(rk.x, rk.y)), 0.12,
			Parts.reg_poly(14, r_rad * 0.88, float(ri) * 0.4 + 0.2, Vector2(rk.x, rk.y)), 0.36, {"smooth": true})
		# Sculpted asymmetric multi-stone garden triad (tall leaning monolith + 2 companion shoulder stones!)
		var h_rock := r_rad * (1.28 if ri % 2 == 0 else 1.62)
		var lean := Vector2(cos(float(ri) * 1.7) * 0.38, sin(float(ri) * 1.7) * 0.38)
		k.taper("qb.basalt", Parts.reg_poly(7, r_rad * 0.62, float(ri) * 0.9, Vector2(rk.x, rk.y)), 0.14,
			Parts.reg_poly(7, r_rad * 0.22, float(ri) * 0.9 + 0.45, Vector2(rk.x, rk.y) + lean), 0.14 + h_rock, {"top": true})
		# Secondary companion stone leaning off opposite side
		var c1 := Vector2(rk.x, rk.y) - lean * 1.45
		k.taper("qb.sand", Parts.reg_poly(6, r_rad * 0.46, float(ri) * 1.3, c1), 0.14,
			Parts.reg_poly(6, r_rad * 0.20, float(ri) * 1.3 + 0.3, c1 - lean * 0.4), 0.14 + h_rock * 0.56, {"top": true})
		# Third low recumbent anchor stone
		var c2 := Vector2(rk.x - lean.y * 1.35, rk.y + lean.x * 1.35)
		k.taper("qb.basalt", Parts.reg_poly(6, r_rad * 0.38, float(ri) * 2.1, c2), 0.14,
			Parts.reg_poly(6, r_rad * 0.26, float(ri) * 2.1 + 0.2, c2), 0.14 + h_rock * 0.34, {"top": true})
		k.sol_cyl(Vector3(rk.x, 0.14, rk.y), r_rad * 0.85, h_rock)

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
	k.pop()

	# Perimeter Kerbed Soil Beds with Golden Ginkgo & Crimson Blossom Trees + Crimson/Gold Lantern Bollards!
	for ti in range(5):
		var u := -18.0 + float(ti) * 8.5
		Parts.kerbed_tree(k, Vector3(u, 0.0, -22.2), float(ti), "lf.ginkgo" if ti % 2 == 0 else "lf.cherry", 6.8, 1.6, true, ti + 11)
		Parts.kerbed_tree(k, Vector3(22.2, 0.0, -u), float(ti) + 1.2, "lf.cherry" if ti % 2 == 0 else "lf.ginkgo", 6.6, 1.6, true, ti + 23)
	for lx: float in [-18.5, 14.5]:
		for lz: float in [-14.5, 18.5]:
			Parts.garden_bollard_lamp(k, Vector3(lx, 0.0, lz), 0.0, "g.go" if lx > 0.0 else "g.cr")

	var st := k.build(nd, mats, Parts.make_body(nd, "GardenCol"), 1)
	var warm := Color(1.0, 0.78, 0.42)
	Parts.add_light(nd, lights_out, Vector3(17.5, 4.0, -17.5), warm, 0.0, 4.5, 22.0, false, 1.5)
	Parts.add_light(nd, lights_out, Vector3(-8.0, 2.4, -6.0), Color(1.0, 0.56, 0.34), 0.0, 2.6, 18.0, false, 1.6)
	Parts.add_light(nd, lights_out, Vector3(6.0, 2.4, 5.0), Color(1.0, 0.80, 0.38), 0.0, 2.6, 18.0, false, 1.6)
	Parts.add_light(nd, lights_out, Vector3(-16.0, 2.2, 16.0), warm, 0.0, 2.4, 16.0, false, 1.6)
	return int(st["tris"])


## ---------------------------------------------------------------- SE: LOTUS WATER GARDEN (Gold & Turquoise)
static func _build_se_lotus(parent: Node3D, mats: QbMats, body: StaticBody3D, origin: Vector3, lights_out: Array) -> int:
	var nd := Node3D.new()
	nd.name = "Garden_SE_LotusWater"
	nd.position = origin
	parent.add_child(nd)

	var k := Kit.new()
	# SE corner opens inward on North (-Z) and West (-X)
	_build_garden_wall(k, "go", "tq", 2, 4, ["N", "W"])

	# Sweeping Turquoise-Tiled Lotus Reflecting Pool (34 x 34 m) with darkened wet splash kerbs!
	var ph := 17.0
	for sx: float in [-1.0, 1.0]:
		k.bx("qb.wet", -ph - 0.8, 0.0, sx * (ph + 0.4) - 0.4, ph + 0.8, 0.48, sx * (ph + 0.4) + 0.4, 0.03)
		k.bx("qb.wet", sx * (ph + 0.4) - 0.4, 0.0, -ph, sx * (ph + 0.4) + 0.4, 0.48, ph, 0.03)
		k.bx("t.tq", -ph - 0.84, 0.14, sx * (ph + 0.4) - 0.44, ph + 0.84, 0.38, sx * (ph + 0.4) + 0.44, 0.01)
	k.flat("qb.water.tq", Parts.rect2(-ph, -ph, ph, ph), 0.34, true)

	# Stepped Upper Water Spillway Terrace on East edge (+14.5, 0) pouring into the lotus pool over wet stone!
	k.bx("qb.wet", 13.4, 0.0, -5.5, 17.8, 1.35, 5.5, 0.03)
	k.flat("qb.water.flow", Parts.rect2(14.0, -4.8, 17.2, 4.8), 1.28, true)
	# Sloped carved stone water chute cascading into the main basin
	k.quad("qb.water.flow", Vector3(13.4, 1.26, -3.4), Vector3(13.4, 1.26, 3.4), Vector3(12.2, 0.34, 3.4), Vector3(12.2, 0.34, -3.4), Vector3(-0.7, 0.7, 0.0))
	k.bx("qb.wet", 12.1, 0.0, -3.8, 13.5, 1.38, -3.4, 0.02)
	k.bx("qb.wet", 12.1, 0.0, 3.4, 13.5, 1.38, 3.8, 0.02)
	k.sol_box(13.4, 0.0, -5.5, 17.8, 1.38, 5.5)

	# Central Octagonal Island & Gold-Eaved Water Pavilion (walkable!)
	k.prism("qb.ashlar", Parts.reg_poly(8, 6.2, PI / 8.0), 0.0, 0.56)
	k.band("qb.wet", Parts.reg_poly(8, 6.35, PI / 8.0), Parts.reg_poly(8, 5.8, PI / 8.0), 0.58, true)
	k.flat("qb.wave", Parts.reg_poly(8, 5.7, PI / 8.0), 0.58, true)
	k.sol_floor(Parts.reg_poly(8, 6.2, PI / 8.0), 0.56, 0.8)
	for ci in range(8):
		var a := PI / 8.0 + float(ci) * PI * 0.25
		Parts.bracket_column(k, Vector3(cos(a) * 4.8, 0.56, sin(a) * 4.8), 4.1, -a, "qb.lacq.r", "qb.gilt", 0.20, true)
	k.flat("qb.coffer", Parts.reg_poly(8, 5.0, PI / 8.0), 4.64, false)
	# Sweeping octagonal golden pavilion roof!
	k.taper("qb.roof.gilt", Parts.reg_poly(8, 6.4, PI / 8.0), 4.66, Parts.reg_poly(8, 3.4, PI / 8.0), 6.25, {"top": false})
	k.taper("qb.roof.gilt", Parts.reg_poly(8, 3.4, PI / 8.0), 6.25, Parts.reg_poly(8, 0.35, PI / 8.0), 7.65, {"top": true})
	Parts.wheel_finial(k, Vector3(0.0, 7.65, 0.0), 0.0, 0.92)
	Parts.hanging_lantern(k, Vector3(0.0, 4.62, 0.0), 0.92, 1.15, "qb.lamp")
	Parts.incense_brazier(k, Vector3(0.0, 0.56, 0.0), 0.88)

	# 2 Sculpted Walkable Stone Arched Footbridges (from North and West pool banks onto the central island!)
	for br_yaw: float in [0.0, -PI * 0.5]:
		k.push(k.at(Vector3.ZERO, br_yaw))
		# Bridge spans z = -17.6 to z = -5.6 (length 12.0 m, arch crown at z = -11.6, y = 1.45 m)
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
			k.bx("qb.ashlar", -1.45, -0.26, -slen * 0.5, 1.45, 0.02, slen * 0.5, 0.02)
			for sx: float in [-1.0, 1.0]:
				k.bx("qb.plinth", sx * 1.32 - 0.12, 0.02, -slen * 0.5, sx * 1.32 + 0.12, 0.78, slen * 0.5, 0.02)
				k.bx("qb.gilt.m", sx * 1.32 - 0.14, 0.78, -slen * 0.5, sx * 1.32 + 0.14, 0.86, slen * 0.5, 0.01)
			k.sol_box(-1.45, -0.26, -slen * 0.5, 1.45, 0.02, slen * 0.5)
			k.pop()
		# Bridge entry lantern posts
		for sx: float in [-1.0, 1.0]:
			Parts.garden_bollard_lamp(k, Vector3(sx * 1.75, 0.0, -18.2), 0.0, "qb.lamp")
		k.pop()

	# Lush Floating Lotus Pads (`lf.lotus.pad`) & Lotus Blooms (`lf.lotus.blm`) + Reeds (`lf.reed`) around the pool!
	for li in range(52):
		var a := float(li) * 2.39996   # Golden angle distribution across the pool!
		var rr := 7.2 + sqrt(float(li) / 52.0) * 8.6
		var lx := cos(a) * rr
		var lz := sin(a) * rr
		if (absf(lx) < 2.2 and lz < 0.0) or (absf(lz) < 2.2 and lx < 0.0) or lx > 11.4:
			continue
		var pad_r := 0.55 + 0.25 * fposmod(sin(float(li) * 7.3), 1.0)
		k.quad("lf.lotus.pad", Vector3(lx - pad_r, 0.37, lz - pad_r), Vector3(lx + pad_r, 0.37, lz - pad_r),
			Vector3(lx + pad_r, 0.37, lz + pad_r), Vector3(lx - pad_r, 0.37, lz + pad_r), Vector3.UP)
		if li % 2 == 0:
			Parts.shrub_tuft(k, "lf.lotus.blm", Vector3(lx + 0.12, 0.38, lz - 0.08), 0.62, a)
	# Pond-edge reeds rooted in wet border corners
	for ri in range(16):
		var t := -14.5 + float(ri) * 1.9
		Parts.shrub_tuft(k, "lf.reed", Vector3(t, 0.32, 16.1), 1.45, float(ri) * 0.7)
		if absf(t) > 6.0:
			Parts.shrub_tuft(k, "lf.reed", Vector3(16.1, 0.32, t), 1.45, float(ri) * 1.1)

	# 4 Corner Kerbed Soil Planters with Golden Ginkgo & White Blossom Trees + Perimeter Bollard Lamps
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Parts.kerbed_tree(k, Vector3(sx * 21.8, 0.0, sz * 21.8), sx * sz, "lf.ginkgo" if sx * sz > 0.0 else "lf.white", 7.0, 1.65, true, int((sx + 2.0) * 5.0 + sz))
			Parts.garden_bollard_lamp(k, Vector3(sx * 18.2, 0.0, sz * 18.2), 0.0, "g.tq" if sx > 0.0 else "qb.lamp")

	var st := k.build(nd, mats, Parts.make_body(nd, "GardenCol"), 1)
	var warm := Color(1.0, 0.80, 0.44)
	var tq := Color(0.24, 0.88, 0.86)
	Parts.add_light(nd, lights_out, Vector3(0.0, 3.8, 0.0), warm, 0.0, 5.4, 24.0, false, 1.45)
	Parts.add_light(nd, lights_out, Vector3(13.0, 1.8, 0.0), tq, 0.0, 3.6, 18.0, false, 1.55)
	Parts.add_light(nd, lights_out, Vector3(-11.5, 2.2, 0.0), warm, 0.0, 3.2, 18.0, false, 1.6)
	Parts.add_light(nd, lights_out, Vector3(0.0, 2.2, -11.5), warm, 0.0, 3.2, 18.0, false, 1.6)
	return int(st["tris"])


## ---------------------------------------------------------------- SW: WALKING CIRCLE GARDEN (Turquoise & Violet)
static func _build_sw_circle(parent: Node3D, mats: QbMats, body: StaticBody3D, origin: Vector3, lights_out: Array) -> int:
	var nd := Node3D.new()
	nd.name = "Garden_SW_WalkingCircle"
	nd.position = origin
	parent.add_child(nd)

	var k := Kit.new()
	# SW corner opens inward on North (-Z) and East (+X)
	_build_garden_wall(k, "tq", "vi", 4, 6, ["N", "E"])

	# Concentric Stone Meditation Labyrinth (3 kerbed circular planting rings with staggered walkable gaps!)
	k.flat("qb.marble.w", Parts.reg_poly(48, 21.2), 0.018, true)
	var ring_rs := [7.5, 13.0, 18.5]
	var gap_angs := [0.0, PI * 0.85, PI * 1.55]
	for ri in range(3):
		var rr: float = ring_rs[ri]
		var ga: float = gap_angs[ri]
		var segs := 28
		# Inlaid color border ring on the stone path
		var mk := "m.tq" if ri % 2 == 0 else "m.vi"
		k.band(mk, Parts.reg_poly(48, rr - 1.0), Parts.reg_poly(48, rr - 1.45), 0.024, true)
		for si in range(segs):
			var a := float(si) * TAU / float(segs)
			var da := absf(wrapf(a - ga, -PI, PI))
			if da < 2.6 / rr:
				continue
			var cx := sin(a) * rr
			var cz := cos(a) * rr
			var seg_w := (TAU * rr / float(segs)) * 0.96
			k.push(k.at(Vector3(cx, 0.0, cz), a))
			# Kerbed raised stone soil bed + lush clipped hedge & alternating ferns
			k.bx("qb.ashlar", -seg_w * 0.5, 0.0, -0.52, seg_w * 0.5, 0.38, 0.52, 0.02)
			k.bx("qb.soil", -seg_w * 0.45, 0.32, -0.40, seg_w * 0.45, 0.40, 0.40, 0.0, "b")
			k.bx("qb.tea", -seg_w * 0.46, 0.38, -0.40, seg_w * 0.46, 0.96, 0.40, 0.06)
			k.sol_box(-seg_w * 0.5, 0.0, -0.52, seg_w * 0.5, 0.96, 0.52)
			if si % 3 == 0:
				Parts.shrub_tuft(k, "lf.fern", Vector3(0.0, 0.94, 0.0), 0.85, a)
			k.pop()
		# Low pathway lantern bollards flanking each labyrinth ring opening!
		for s: float in [-1.0, 1.0]:
			var ba := ga + s * (2.9 / rr)
			Parts.garden_bollard_lamp(k, Vector3(sin(ba) * rr, 0.0, cos(ba) * rr), ba, "g.tq" if ri % 2 == 0 else "g.vi")

	# Central Sanctuary Chorten on stepped turquoise & violet plinth
	k.prism("qb.ashlar", Parts.reg_poly(12, 3.6), 0.0, 0.36)
	Parts.chorten(k, Vector3(0.0, 0.36, 0.0), 1.05, "b.vi")

	# 4 Recessed Curving Stone Meditation Benches & Glazed Turquoise/Violet Ceramic Planters in corners!
	for ci in range(4):
		var ca := float(ci) * PI * 0.5 + PI * 0.25
		var dist := 22.8
		var bx := sin(ca) * dist
		var bz := cos(ca) * dist
		Parts.stone_bench(k, Vector3(bx, 0.0, bz), ca + PI, 3.4)
		# Glazed ceramic urn planters flanking each bench
		for s: float in [-1.0, 1.0]:
			var ea := ca + s * 0.14
			var ux := sin(ea) * 21.8
			var uz := cos(ea) * 21.8
			var ck := "qb.ceramic.tq" if (ci + int(s > 0.0)) % 2 == 0 else "qb.ceramic.vi"
			k.push(Transform3D(Basis.IDENTITY, Vector3(ux, 0.0, uz)))
			k.lathe(ck, PackedVector2Array([Vector2(0.42, 0.0), Vector2(0.62, 0.45), Vector2(0.56, 0.86), Vector2(0.46, 0.94)]), 14)
			k.prism("qb.soil", Parts.reg_poly(12, 0.46), 0.78, 0.88)
			Parts.shrub_tuft(k, "lf.violet" if ck == "qb.ceramic.vi" else "lf.white", Vector3(0.0, 0.86, 0.0), 1.05, ea)
			k.sol_cyl(Vector3.ZERO, 0.62, 0.96)
			k.pop()
		# Corner shade tree in stone-kerbed soil bed
		Parts.kerbed_tree(k, Vector3(sin(ca) * 28.0 * 0.82, 0.0, cos(ca) * 28.0 * 0.82), ca, "lf.violet" if ci % 2 == 0 else "lf.green", 6.6, 1.45, true, ci + 41)

	var st := k.build(nd, mats, Parts.make_body(nd, "GardenCol"), 1)
	var warm := Color(1.0, 0.78, 0.46)
	Parts.add_light(nd, lights_out, Vector3(0.0, 4.4, 0.0), warm, 0.0, 4.5, 22.0, false, 1.5)
	Parts.add_light(nd, lights_out, Vector3(13.0, 2.2, 0.0), Color(0.24, 0.86, 0.86), 0.0, 2.8, 18.0, false, 1.6)
	Parts.add_light(nd, lights_out, Vector3(-13.0, 2.2, 0.0), Color(0.68, 0.42, 1.0), 0.0, 2.8, 18.0, false, 1.6)
	Parts.add_light(nd, lights_out, Vector3(0.0, 2.2, -14.0), warm, 0.0, 2.8, 18.0, false, 1.6)
	return int(st["tris"])


## ---------------------------------------------------------------- NW: GROVE OF CELLS (Violet & Crimson)
static func _build_nw_grove(parent: Node3D, mats: QbMats, body: StaticBody3D, origin: Vector3, lights_out: Array) -> int:
	var nd := Node3D.new()
	nd.name = "Garden_NW_GroveOfCells"
	nd.position = origin
	parent.add_child(nd)

	var k := Kit.new()
	# NW corner opens inward on South (+Z) and East (+X)
	_build_garden_wall(k, "vi", "cr", 6, 0, ["S", "E"])

	# Mossy garden floor surround & central stone footpaths
	k.flat("qb.moss", Parts.rect2(-25.5, -25.5, 25.5, 25.5), 0.012, true)
	k.flat("qb.court.floor", Parts.reg_poly(24, 11.2), 0.022, true)
	k.quad("qb.court.floor", Vector3(-1.8, 0.024, 10.5), Vector3(1.8, 0.024, 10.5), Vector3(1.8, 0.024, 26.5), Vector3(-1.8, 0.024, 26.5), Vector3.UP)
	k.quad("qb.court.floor", Vector3(10.5, 0.024, -1.8), Vector3(26.5, 0.024, -1.8), Vector3(26.5, 0.024, 1.8), Vector3(10.5, 0.024, 1.8), Vector3.UP)

	# Gentle Stone-Lined Spring Rill feeding a Central Circular Reflecting Basin!
	k.bx("qb.wet", -25.0, 0.0, -1.2, -4.0, 0.24, 1.2, 0.02)
	k.flat("qb.water.clear", Parts.rect2(-24.8, -0.78, -4.0, 0.78), 0.18, true)
	k.taper("qb.ashlar", Parts.reg_poly(20, 4.4), 0.0, Parts.reg_poly(20, 4.2), 0.48, {"top": false})
	k.band("qb.wet", Parts.reg_poly(20, 4.25), Parts.reg_poly(20, 3.65), 0.48, true)
	k.flat("qb.water.clear", Parts.reg_poly(20, 3.72), 0.38, true)
	k.sol_cyl(Vector3.ZERO, 4.25, 0.50)

	# Bronze Bell Pavilion just North of the spring pool (0, -7.2)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -7.2)))
	k.bx("qb.ashlar", -2.5, 0.0, -2.5, 2.5, 0.38, 2.5, 0.03)
	k.sol_box(-2.5, 0.0, -2.5, 2.5, 0.38, 2.5)
	for sx: float in [-1.9, 1.9]:
		for sz: float in [-1.9, 1.9]:
			Parts.bracket_column(k, Vector3(sx, 0.38, sz), 3.3, 0.0, "qb.lacq.r", "qb.gilt", 0.15, true)
	Parts.gilt_hip_roof(k, 0.0, 3.68, 0.0, 4.8, 4.8, 1.75, "qb.roof.gilt", 0.65)
	# Suspended Cast-Bronze Temple Bell
	k.lathe("qb.bronze", PackedVector2Array([Vector2(0.08, 3.45), Vector2(0.28, 3.10), Vector2(0.54, 2.15), Vector2(0.64, 1.85), Vector2(0.56, 1.82)]), 16)
	Parts.hanging_lantern(k, Vector3(0.0, 3.62, 1.55), 0.68, 0.85, "qb.lamp")
	k.pop()

	# 8 Walkable Stone-and-Timber Hermitage Meditation Cells arrayed in a quiet ring (R = 16.5 m)
	for ci in range(8):
		var a := (float(ci) + 0.5) * TAU / 8.0
		var cx := sin(a) * 16.5
		var cz := cos(a) * 16.5
		var cyaw := atan2(-cx, -cz)   # Facing inward toward the central spring pool!
		var oid := "vi" if ci % 2 == 0 else "cr"
		k.push(k.at(Vector3(cx, 0.0, cz), cyaw))
		# Stone floor slab (+0.26 m, 3.8 x 3.8 m)
		k.bx("qb.ashlar", -1.95, 0.0, -1.95, 1.95, 0.26, 1.95, 0.02)
		k.sol_box(-1.95, 0.0, -1.95, 1.95, 0.26, 1.95)
		# Back solid wall + twin side walls with carved timber jali lattice screens!
		k.bx("qb.wash", -1.85, 0.26, -1.85, 1.85, 3.15, -1.50, 0.02)
		k.sol_box(-1.85, 0.26, -1.85, 1.85, 3.15, -1.50)
		for side: float in [-1.0, 1.0]:
			k.bx("qb.wash", side * 1.68 - 0.16, 0.26, -1.55, side * 1.68 + 0.16, 1.15, 1.65, 0.02)
			k.bx("qb.timber", side * 1.68 - 0.14, 1.15, 1.45, side * 1.68 + 0.14, 3.15, 1.72, 0.02)
			k.quad("qb.jali.wood", Vector3(side * 1.68, 1.15, -1.45), Vector3(side * 1.68, 1.15, 1.45), Vector3(side * 1.68, 2.95, 1.45), Vector3(side * 1.68, 2.95, -1.45), Vector3(-side, 0.0, 0.0))
			k.sol_box(side * 1.68 - 0.16, 0.26, -1.55, side * 1.68 + 0.16, 3.15, 1.65)
		# Front open doorway framed by Order-colored band & cedar lintel
		k.bx("b." + oid, -1.92, 2.75, -1.92, 1.92, 3.16, 1.92, 0.01)
		Parts.gilt_hip_roof(k, 0.0, 3.16, 0.0, 4.1, 4.1, 1.35, "qb.roof.slate" if oid == "vi" else "qb.roof.gilt", 0.55)
		# Interior carved stone meditation plinth + warm hanging hermitage lantern!
		k.bx("qb.timber", -0.78, 0.26, -1.25, 0.78, 0.66, -0.35, 0.02)
		k.bx("w." + oid, -0.68, 0.66, -1.18, 0.68, 0.76, -0.42, 0.02)
		Parts.hanging_lantern(k, Vector3(0.0, 3.12, 0.35), 0.72, 0.72, "qb.lamp.in")
		k.pop()

	# 12 Shade Trees in Kerbed Soil Beds creating the Quiet Grove canopy!
	for ti in range(12):
		var ta := float(ti) * TAU / 12.0 + 0.25
		var rr := 22.8 if ti % 2 == 0 else 11.4
		var tx := sin(ta) * rr
		var tz := cos(ta) * rr
		if (absf(tx) < 3.4 and tz > 4.0) or (absf(tz) < 3.4 and tx > 4.0) or (absf(tx) < 4.5 and tz < -4.0 and tz > -10.5):
			continue
		Parts.kerbed_tree(k, Vector3(tx, 0.0, tz), ta, "lf.cherry" if ti % 3 == 0 else ("lf.violet" if ti % 3 == 1 else "lf.green"), 7.4, 1.45, true, ti + 61)
	for bi in range(4):
		var ba := float(bi) * PI * 0.5 + PI * 0.25
		Parts.garden_bollard_lamp(k, Vector3(sin(ba) * 9.6, 0.0, cos(ba) * 9.6), ba, "g.vi" if bi % 2 == 0 else "g.cr")

	var st := k.build(nd, mats, Parts.make_body(nd, "GardenCol"), 1)
	var warm := Color(1.0, 0.78, 0.44)
	Parts.add_light(nd, lights_out, Vector3(0.0, 3.6, -7.2), warm, 0.0, 4.2, 20.0, false, 1.55)
	Parts.add_light(nd, lights_out, Vector3(-14.0, 2.6, -8.0), Color(0.76, 0.46, 1.0), 0.0, 2.8, 18.0, false, 1.6)
	Parts.add_light(nd, lights_out, Vector3(14.0, 2.6, -8.0), Color(1.0, 0.48, 0.36), 0.0, 2.8, 18.0, false, 1.6)
	Parts.add_light(nd, lights_out, Vector3(0.0, 2.4, 14.0), warm, 0.0, 2.8, 18.0, false, 1.6)
	return int(st["tris"])
