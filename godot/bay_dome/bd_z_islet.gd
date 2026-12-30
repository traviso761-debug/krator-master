extends RefCounted
## BAY ISLET TERRACES, SEAWALLS, LILY CANALS, FLORA & DISTANT EREHWON SILHOUETTE
## Builds the sculpted crazy-paving courts (ref 04), coin-inlaid ceremonial forecourt (ref 08),
## Greek-key approach runner (ref 06), East Lily Canal, West Lily Cove quay, perimeter belvedere
## balustrades, rocky shoreline boulders, MultiMesh sub-tropical flora, and far Erehwon City backdrop.

const Plan := preload("res://bay_dome/bd_plan.gd")
const Bd := preload("res://bay_dome/bd_kit.gd")


static func build(k: Bd, backdrop_root: Node3D, mats: Object) -> Dictionary:
	var info := {"trees": 0, "boulders": 0}
	_build_plaza_terraces(k)
	_build_seawalls_and_balustrades(k)
	_build_east_lily_canal(k)
	_build_shoreline_boulders(k, info)
	_build_island_flora(k, info)
	_build_distant_erehwon_backdrop(backdrop_root, mats)
	return info


static func _build_plaza_terraces(k: Bd) -> void:
	var yp := Plan.Y_PLAZA

	# 1. Main annular crazy-paving garden ring around Great Podium (R = 27.6..50.0 m)
	# Built in 24 sectors so we cleanly skip the South Forecourt, East Lily Canal, and North Sea-Gate channel!
	var n_sec := 32
	for j in n_sec:
		var a0 := TAU * float(j) / float(n_sec)
		var a1 := TAU * float(j + 1) / float(n_sec)
		var am := (a0 + a1) * 0.5
		var dir := Vector2(cos(am), sin(am))
		# Outer radius expands organically toward West Tea Pavilion and East Baradari
		var r_out := 50.0 + 5.0 * cos(am * 2.0)
		# Skip North Sea-Gate channel cutout (z < 0, |x| < 9.5)
		if dir.y < -0.65 and absf(dir.x) < 0.34:
			continue
		# Skip East Lily Canal gap (we pave up to x = +27.8 on west side and beyond x = +35.2 on east side)
		var r_in := 27.8
		var p0 := Vector2(cos(a0), sin(a0))
		var p1 := Vector2(cos(a1), sin(a1))

		# Check if sector overlaps East Lily Canal (x in [27.8..35.2], z in [-14..+32])
		var mid_pt := dir * 34.0
		if mid_pt.x > 25.5 and mid_pt.y > -16.0 and mid_pt.y < 32.0:
			# Pave inner strip only up to canal west rim
			var r_cap := minf(r_out, 28.0 / maxf(0.2, dir.x))
			if r_cap > r_in + 0.5:
				var q_in := PackedVector2Array([p0 * r_in, p1 * r_in, p1 * r_cap, p0 * r_cap])
				k.flat("crazy", q_in, yp, true)
				k.sol_floor(q_in, yp, 0.5)
			continue

		# Skip South Ceremonial Forecourt wedge (paved in ref 08 coin paving!)
		if dir.y > 0.72 and absf(dir.x) < 0.42:
			continue

		var quad_p := PackedVector2Array([p0 * r_in, p1 * r_in, p1 * r_out, p0 * r_out])
		k.flat("crazy", quad_p, yp, true)
		k.sol_floor(quad_p, yp, 0.55)
		# Dressed outer kerb coping ring
		var kerb := PackedVector2Array([p0 * (r_out - 0.55), p1 * (r_out - 0.55), p1 * (r_out + 0.35), p0 * (r_out + 0.35)])
		k.prism("cal", kerb, yp - 0.35, yp + 0.08)

	# 2. South Ceremonial Forecourt — White Stone & Gold Coin Paving (ref 08!)
	# Bridges from top of Grand Water-Stair (z = +41.2) straight to Great Podium steps (z = +26.5)
	var fc := PackedVector2Array([
		Vector2(-18.0, 23.0), Vector2(18.0, 23.0),
		Vector2(15.0, 41.8), Vector2(-15.0, 41.8)
	])
	k.flat("coin", fc, yp + 0.015, true)
	k.sol_floor(fc, yp + 0.015, 0.65)
	# Gold & black marble border framing the ceremonial forecourt
	k.bx("blk", -15.4, yp - 0.12, 41.5, 15.4, yp + 0.06, 42.1, 0.01)
	k.bx("gilt", -15.4, yp + 0.04, 41.45, 15.4, yp + 0.07, 41.56)

	# Greek-Key Marble Runner (ref 06) down the exact ceremonial South axis from Water-Stair to Podium steps!
	k.runner_strip("runner", Vector2(0.0, 41.4), Vector2(0.0, 27.6), yp + 0.032, 4.4)

	# Flanking Black Marble Orbs on Fluted White Pedestals (ref 08) & Electrified Garden Standards along Forecourt
	var orb_p := k.orb_pedestal(1.22, 0.40, 0.42)
	for sx: float in [-1.0, 1.0]:
		for zz: float in [31.5, 36.2, 40.6]:
			k.put(orb_p, Transform3D(Basis.IDENTITY, Vector3(sx * 4.4, yp + 0.02, zz)))
		_put_garden_lantern(k, Vector3(sx * 11.2, yp, 33.5))
		_put_garden_lantern(k, Vector3(sx * 11.8, yp, 40.2))

	# 3. West Promenade Terrace leading smoothly to West Tea Pavilion (-42, +12)
	var west_court := PackedVector2Array([
		Vector2(-52.0, -4.0), Vector2(-34.0, -6.0),
		Vector2(-32.0, 26.0), Vector2(-48.0, 22.0)
	])
	k.flat("crazy", west_court, yp, true)
	k.sol_floor(west_court, yp, 0.55)
	k.runner_strip("runner", Vector2(-28.4, 12.0), Vector2(-35.2, 12.0), yp + 0.025, 3.0)

	# 4. East Island Terrace beyond Lily Canal supporting East Baradari (+44, +12)
	var east_court := PackedVector2Array([
		Vector2(35.2, -10.0), Vector2(56.5, -6.0),
		Vector2(57.5, 28.0), Vector2(35.2, 30.0)
	])
	k.flat("crazy", east_court, yp, true)
	k.sol_floor(east_court, yp, 0.55)
	k.runner_strip("runner", Vector2(35.6, 12.0), Vector2(38.4, 12.0), yp + 0.025, 3.0)

	# 5. North Belvedere Terraces flanking the Sea-Gate channel & Undercroft Descent Stairs
	for sx: float in [-1.0, 1.0]:
		var n_ter := PackedVector2Array([
			Vector2(sx * 9.8, -46.0), Vector2(sx * 32.0, -42.0),
			Vector2(sx * 34.0, -24.0), Vector2(sx * 9.8, -24.0)
		])
		if sx < 0.0:
			n_ter.reverse()
		k.flat("crazy", n_ter, yp, true)
		k.sol_floor(n_ter, yp, 0.60)
		# Viewing belvedere balcony above the Sea-Gate entrance
		k.put(orb_p, Transform3D(Basis.IDENTITY, Vector3(sx * 10.6, yp + 0.02, -44.2)))
		_put_garden_lantern(k, Vector3(sx * 15.5, yp, -42.5))


static func _build_seawalls_and_balustrades(k: Bd) -> void:
	var yp := Plan.Y_PLAZA
	# Sculpted perimeter marble & basalt retaining seawalls around the islet edge (down to y = -2.2 m)
	# plus pierced white marble belvedere balustrades around public terrace rims!
	var pts_w := PackedVector2Array([
		Vector2(-15.0, 41.8), Vector2(-30.0, 40.5), Vector2(-43.0, 32.0),
		Vector2(-50.0, 21.0), Vector2(-53.5, 8.0), Vector2(-52.5, -5.0),
		Vector2(-44.0, -24.0), Vector2(-32.0, -42.0), Vector2(-10.2, -46.0)
	])
	var pts_e := PackedVector2Array([
		Vector2(15.0, 41.8), Vector2(30.0, 40.5), Vector2(44.0, 34.0),
		Vector2(57.5, 28.0), Vector2(58.5, 11.0), Vector2(56.5, -6.0),
		Vector2(45.0, -26.0), Vector2(32.0, -42.0), Vector2(10.2, -46.0)
	])

	for side_idx in 2:
		var poly: PackedVector2Array = pts_w if side_idx == 0 else pts_e
		var flip := -1.0 if side_idx == 0 else 1.0
		for j in poly.size() - 1:
			var a := poly[j]
			var b := poly[j + 1]
			var d := (b - a).normalized()
			var n := Vector2(-d.y, d.x) * flip
			# Lower wet-stone seawall footing (-2.4..+2.2 m)
			var o0 := a + n * 0.65
			var o1 := b + n * 0.65
			var m0 := a + n * 0.25
			var m1 := b + n * 0.25
			k.quad("ghat.wet", Vector3(o0.x, -2.4, o0.y), Vector3(o1.x, -2.4, o1.y), Vector3(m1.x, 2.2, m1.y), Vector3(m0.x, 2.2, m0.y), Vector3(n.x, 0.12, n.y).normalized())
			# Upper banded white-over-black dressed retaining wall (+2.2..+7.12 m)
			k.quad("cal.w", Vector3(m0.x, 2.2, m0.y), Vector3(m1.x, 2.2, m1.y), Vector3(b.x, yp + 0.10, b.y), Vector3(a.x, yp + 0.10, a.y), Vector3(n.x, 0.05, n.y).normalized())
			# Coping band + gold cornice trim
			k.quad("blk", Vector3(a.x, yp - 0.35, a.y), Vector3(b.x, yp - 0.35, b.y), Vector3(b.x, yp - 0.05, b.y), Vector3(a.x, yp - 0.05, a.y), Vector3(n.x, 0.0, n.y))
			k.tube("gilt", PackedVector3Array([Vector3(a.x + n.x * 0.08, yp + 0.06, a.y + n.y * 0.08), Vector3(b.x + n.x * 0.08, yp + 0.06, b.y + n.y * 0.08)]), 0.045, 6)

			# Skip balustrade right where West Tea Pavilion cantilevers out over the West cove
			var mid := (a + b) * 0.5
			if side_idx == 0 and mid.distance_to(Plan.POS_TEAHOUSE) < 12.5:
				continue
			# Belvedere parapet with posts & gold rail
			var p3 := PackedVector3Array([Vector3(a.x, yp + 0.06, a.y), Vector3(b.x, yp + 0.06, b.y)])
			_belvedere_rail(k, p3[0], p3[1])


static func _belvedere_rail(k: Bd, a: Vector3, b: Vector3) -> void:
	var L := a.distance_to(b)
	if L < 0.8:
		return
	var d := (b - a) / L
	var side := Vector3(-d.z, 0.0, d.x)
	var n_bays := maxi(1, roundi(L / 3.2))
	# Low plinth kerb & top marble coping rail
	k.quad("cal", a - side * 0.16, b - side * 0.16, b + side * 0.16, a + side * 0.16, Vector3.UP)
	k.tube("cal", PackedVector3Array([a + Vector3(0.0, 0.94, 0.0), b + Vector3(0.0, 0.94, 0.0)]), 0.08, 6, true)
	k.tube("gilt", PackedVector3Array([a + Vector3(0.0, 1.03, 0.0), b + Vector3(0.0, 1.03, 0.0)]), 0.028, 6, true)
	for j in n_bays + 1:
		var p := a.lerp(b, float(j) / float(n_bays))
		k.bx("cal", p.x - 0.15, p.y, p.z - 0.15, p.x + 0.15, p.y + 1.06, p.z + 0.15, 0.015)
		k.bx("blk.p", p.x - 0.17, p.y + 1.06, p.z - 0.17, p.x + 0.17, p.y + 1.14, p.z + 0.17, 0.008)
		k.ball("gilt", p + Vector3(0.0, 1.22, 0.0), 0.08, 8)
		if j < n_bays:
			var q := a.lerp(b, (float(j) + 1.0) / float(n_bays))
			for m in range(1, 5):
				var bp := p.lerp(q, float(m) / 5.0)
				k.tube("cal", PackedVector3Array([bp + Vector3(0.0, 0.08, 0.0), bp + Vector3(0.0, 0.92, 0.0)]), 0.042, 6)
	# Solid balustrade collider so walker never walks off the cliff
	var up := Vector3(0.0, 1.15, 0.0)
	k.sol_hull(PackedVector3Array([
		a + side * 0.18, a - side * 0.18, b + side * 0.18, b - side * 0.18,
		a + side * 0.18 + up, a - side * 0.18 + up, b + side * 0.18 + up, b - side * 0.18 + up
	]))


static func _build_east_lily_canal(k: Bd) -> void:
	# Elevated turquoise reflecting canal between Main Plaza (x = 27.8) and East Baradari Island (x = 35.2)
	var x0 := 27.8
	var x1 := 35.2
	var z0 := -12.0
	var z1 := 30.0
	var y_top := Plan.Y_PLAZA
	var y_wa := Plan.Y_CANAL
	var y_bed := y_wa - 0.85

	# Tiled turquoise canal bed & dressed white/black coping walls
	k.flat("turq.muq", Bd.rect2(x0, z0, x1, z1), y_bed, true)
	k.sol_floor(Bd.rect2(x0, z0, x1, z1), y_bed, 0.5)
	k.bx("cal", x0 - 0.45, y_bed, z0 - 0.45, x0 + 0.05, y_top + 0.12, z1 + 0.45, 0.015)
	k.bx("cal", x1 - 0.05, y_bed, z0 - 0.45, x1 + 0.45, y_top + 0.12, z1 + 0.45, 0.015)
	k.bx("cal", x0 - 0.45, y_bed, z0 - 0.45, x1 + 0.45, y_top + 0.12, z0 + 0.05, 0.015)
	k.bx("cal", x0 - 0.45, y_bed, z1 - 0.05, x1 + 0.45, y_top + 0.12, z1 + 0.45, 0.015)
	# Gold water-line coping trim
	k.bx("gilt", x0 - 0.02, y_top + 0.10, z0, x0 + 0.06, y_top + 0.15, z1)
	k.bx("gilt", x1 - 0.06, y_top + 0.10, z0, x1 + 0.02, y_top + 0.15, z1)
	# Glowing turquoise canal water surface
	k.flat("wa.pool", Bd.rect2(x0 + 0.04, z0 + 0.04, x1 - 0.04, z1 - 0.04), y_wa, true)

	# Floating lotus pads & pink lotus blossoms in the canal & West Lily Cove!
	var pad_nm := _lotus_cluster_part(k)
	var rng := RandomNumberGenerator.new()
	rng.seed = 407
	for j in 26:
		var lz := lerpf(z0 + 2.0, z1 - 2.0, float(j) / 25.0)
		if absf(lz - 12.0) < 3.4:
			continue  # clear under water-bridge
		var lx := rng.randf_range(x0 + 1.0, x1 - 1.0)
		k.put(pad_nm, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.75, 1.35)), Vector3(lx, y_wa + 0.03, lz)))

	# Also scatter lotus clusters in West Lily Cove at lake level Y = 0.03
	for j in 22:
		var a := rng.randf() * TAU
		var rr := rng.randf_range(3.5, 12.5)
		var cx := -52.0 + cos(a) * rr
		var cz := 22.0 + sin(a) * rr
		if Plan.islet_height(cx, cz) < -0.25:
			k.put(pad_nm, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.9, 1.6)), Vector3(cx, 0.03, cz)))


static func _lotus_cluster_part(k: Bd) -> String:
	var nm := "lotus_cluster"
	if k.has_part(nm):
		return nm
	var p := k.bd_piece(nm, 110.0)
	for q: Array in [[0.0, 0.0, 0.42], [0.52, 0.24, 0.34], [-0.46, 0.32, 0.30], [0.18, -0.48, 0.32]]:
		var r: float = q[2]
		var poly := PackedVector2Array()
		for i in 12:
			var a := TAU * float(i) / 12.0
			var rr := r * (0.35 if i == 0 else 1.0)  # classic lotus notch!
			poly.append(Vector2(float(q[0]) + cos(a) * rr, float(q[1]) + sin(a) * rr))
		p.flat("lotus.pad", poly, 0.015, true)
	# Layered lotus blossom petals
	p.lathe("lotus.blm", PackedVector2Array([
		Vector2(0.0, 0.02), Vector2(0.18, 0.06), Vector2(0.22, 0.14),
		Vector2(0.14, 0.22), Vector2(0.08, 0.18), Vector2(0.0, 0.12)
	]), 10)
	return nm


static func _put_garden_lantern(k: Bd, pos: Vector3) -> void:
	var nm := "garden_lantern"
	if not k.has_part(nm):
		var p := k.bd_piece(nm, 150.0)
		p.prism("blk.p", Bd.ring(8, 0.32), 0.0, 0.28)
		p.lathe("cal", PackedVector2Array([Vector2(0.24, 0.28), Vector2(0.18, 0.42), Vector2(0.14, 0.65)]), 14)
		p.tube("gilt", PackedVector3Array([Vector3(0.0, 0.62, 0.0), Vector3(0.0, 3.05, 0.0)]), 0.055, 8)
		p.lathe("gilt", PackedVector2Array([Vector2(0.06, 2.95), Vector2(0.28, 3.12), Vector2(0.32, 3.18), Vector2(0.22, 3.22)]), 16)
		p.ball("lamp.amber", Vector3(0.0, 3.48, 0.0), 0.22, 12, 1.35)
		p.lathe("gilt", PackedVector2Array([Vector2(0.28, 3.74), Vector2(0.24, 3.92), Vector2(0.08, 4.14), Vector2(0.0, 4.28)]), 16)
		p.sol_cyl(Vector3.ZERO, 0.28, 3.8)
	k.put(nm, Transform3D(Basis.IDENTITY, pos))


static func _build_shoreline_boulders(k: Bd, info: Dictionary) -> void:
	var rock_nm := _boulder_part(k)
	var rng := RandomNumberGenerator.new()
	rng.seed = 819
	for j in 92:
		var a := TAU * float(j) / 92.0 + rng.randf_range(-0.04, 0.04)
		# Keep South Ghat harbour & North Sea-Gate boat lane cleanly open
		if sin(a) > 0.72 and absf(cos(a)) < 0.36:
			continue
		if sin(a) < -0.78 and absf(cos(a)) < 0.36:
			continue
		var r := rng.randf_range(46.0, 68.0) + 6.0 * absf(cos(a))
		var bx0 := cos(a) * r
		var bz0 := sin(a) * r
		var gy := Plan.islet_height(bx0, bz0)
		if gy < -2.4 or gy > 6.2:
			continue
		var sc := Vector3(rng.randf_range(1.6, 3.8), rng.randf_range(1.0, 2.5), rng.randf_range(1.5, 3.5))
		# Seat firmly into slope (-0.55 m sink so zero floating boulders!)
		k.put(rock_nm, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(sc), Vector3(bx0, gy - 0.55, bz0)))
		info["boulders"] += 1


static func _boulder_part(k: Bd) -> String:
	var nm := "shore_boulder"
	if k.has_part(nm):
		return nm
	var p := k.bd_piece(nm, 260.0)
	var rows: Array = []
	var ny := 6
	var nx := 10
	for j in ny + 1:
		var t := float(j) / float(ny)
		var phi := lerpf(-PI * 0.46, PI * 0.46, t)
		var row := PackedVector3Array()
		for i in nx + 1:
			var th := TAU * float(i % nx) / float(nx)
			var wob := 1.0 + 0.16 * sin(th * 3.0 + t * 4.0) + 0.11 * cos(th * 5.0 - t * 2.0)
			var rr := maxf(0.05, cos(phi)) * wob
			row.append(Vector3(cos(th) * rr, sin(phi) * 0.78 * wob + 0.52, sin(th) * rr))
		rows.append(row)
	p.rock("basalt", rows)
	return nm


static func _build_island_flora(k: Bd, info: Dictionary) -> void:
	var yp := Plan.Y_PLAZA
	var cypress := _cypress_part(k)
	var palm := _palm_part(k)
	var olive_p := k.planter_tree_part("blk.p", 4.6, 23)
	var shrub := _shrub_part(k)

	# 1. Formal Cypress Allee & Framing Groves (tall dark emerald architectural exclamation points!)
	var cypress_pts := [
		# Flanking South Forecourt
		Vector3(-14.0, yp, 37.5), Vector3(14.0, yp, 37.5),
		Vector3(-17.5, yp, 31.0), Vector3(17.5, yp, 31.0),
		Vector3(-24.5, yp, 35.0), Vector3(24.5, yp, 35.0),
		# West Garden & Tea Pavilion framing
		Vector3(-33.5, yp, 22.0), Vector3(-34.5, yp, 2.5),
		Vector3(-49.5, yp, 1.5), Vector3(-46.0, yp, -7.5),
		Vector3(-38.0, yp, -17.5), Vector3(-28.0, yp, -32.0),
		Vector3(-22.0, yp, -38.0),
		# East Canal & Baradari framing
		Vector3(24.5, yp, 24.0), Vector3(24.5, yp, -6.0),
		Vector3(38.0, yp, 25.0), Vector3(53.0, yp, 23.0),
		Vector3(53.5, yp, -1.5), Vector3(41.0, yp, -16.0),
		Vector3(28.0, yp, -33.0), Vector3(21.5, yp, -39.0),
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 314
	for pt: Vector3 in cypress_pts:
		var sc := rng.randf_range(0.85, 1.28)
		k.put(cypress, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.95, 1.18), sc)), pt))
		info["trees"] += 1

	# 2. Sub-Tropical Fan Palms arching gracefully along waterfront edges & coves
	var palm_pts := [
		Vector3(-19.0, yp, 39.0), Vector3(19.0, yp, 39.0),
		Vector3(-38.0, yp, 27.5), Vector3(-46.5, yp, 18.0),
		Vector3(-49.0, yp, 6.0), Vector3(51.0, yp, 26.5),
		Vector3(54.5, yp, 16.0), Vector3(52.5, yp, 3.0),
		Vector3(-14.0, yp, -42.5), Vector3(14.0, yp, -42.5),
		Vector3(-34.0, yp, -29.0), Vector3(34.0, yp, -29.0),
	]
	for pt: Vector3 in palm_pts:
		var outward := atan2(pt.x, pt.z)
		var sc := rng.randf_range(0.88, 1.18)
		k.put(palm, Transform3D(Basis(Vector3.UP, outward + rng.randf_range(-0.35, 0.35)).scaled(Vector3.ONE * sc), pt))
		info["trees"] += 1

	# 3. Sculptural Olive Trees in Stepped Black Marble Planters on Crazy-Paving Quadrants (ref 04)
	for q: Vector2 in [Vector2(-32.0, 18.5), Vector2(-32.0, 5.5), Vector2(-24.0, -24.0), Vector2(24.0, -24.0), Vector2(39.0, 22.0), Vector2(39.0, 2.0)]:
		k.put(olive_p, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(q.x, yp, q.y)))
		info["trees"] += 1

	# 4. Flowering Sub-Tropical Shrubs in low marble curb beds
	for j in 28:
		var a := TAU * float(j) / 28.0 + 0.11
		if sin(a) > 0.72 and absf(cos(a)) < 0.45:
			continue
		if sin(a) < -0.78 and absf(cos(a)) < 0.38:
			continue
		var r := 44.5 + 3.0 * sin(a * 3.0)
		var sx0 := cos(a) * r
		var sz0 := sin(a) * r
		if sx0 > 26.5 and sx0 < 36.5 and sz0 > -14.0 and sz0 < 31.0:
			continue
		k.put(shrub, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.3)), Vector3(sx0, yp, sz0)))


static func _cypress_part(k: Bd) -> String:
	var nm := "tree_cypress"
	if k.has_part(nm):
		return nm
	var p := k.bd_piece(nm, 260.0)
	# Stepped white marble tree collar + soil bed
	p.lathe("cal", PackedVector2Array([Vector2(0.85, 0.0), Vector2(0.85, 0.24), Vector2(0.75, 0.26), Vector2(0.75, 0.16)]), 16)
	p.flat("soil.p", Bd.ring(14, 0.76), 0.18, true)
	# Tapered trunk
	p.tube("bark.cy", PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 2.2, 0.0), Vector3(0.0, 7.5, 0.0)]), [0.22, 0.16, 0.04], 7)
	# Layered sculpted columnar cypress foliage tiers (zero single-cone look!)
	var tiers := [
		[1.45, 0.95, 1.35], [2.55, 1.12, 1.48], [3.85, 1.08, 1.52],
		[5.15, 0.96, 1.50], [6.45, 0.80, 1.45], [7.65, 0.62, 1.40],
		[8.75, 0.42, 1.35], [9.65, 0.24, 1.25],
	]
	for idx in tiers.size():
		var t: Array = tiers[idx]
		var y: float = t[0]
		var r: float = t[1]
		var sy: float = t[2]
		p.ball("fol.cy", Vector3(0.0, y, 0.0), r, 10, sy)
		if idx < 5:
			for sub in 3:
				var a := TAU * float(sub) / 3.0 + float(idx) * 1.1
				p.ball("fol.cy", Vector3(cos(a) * r * 0.45, y - 0.15, sin(a) * r * 0.45), r * 0.58, 8, 1.25)
	p.sol_cyl(Vector3.ZERO, 0.75, 2.5)
	return nm


static func _palm_part(k: Bd) -> String:
	var nm := "tree_palm"
	if k.has_part(nm):
		return nm
	var p := k.bd_piece(nm, 260.0)
	p.lathe("blk.p", PackedVector2Array([Vector2(0.88, 0.0), Vector2(0.88, 0.28), Vector2(0.76, 0.30), Vector2(0.76, 0.18)]), 16)
	p.flat("soil.p", Bd.ring(14, 0.78), 0.20, true)
	# Gracefully arching ringed palm trunk leaning out toward +Z
	var pts := PackedVector3Array()
	var rs := []
	for j in 11:
		var t := float(j) / 10.0
		pts.append(Vector3(sin(t * 2.2) * 0.22, t * 7.6, pow(t, 1.65) * 2.35))
		rs.append(lerpf(0.28, 0.14, t))
	p.tube("bark.pl", pts, rs, 8, true)
	var crown := pts[pts.size() - 1]
	# 11 arching broad fan-palm fronds radiating from crown
	for f in 11:
		var a := TAU * float(f) / 11.0
		var tier_pitch := 0.28 if (f % 2 == 0) else -0.10
		var dir := Vector3(cos(a), 0.0, sin(a))
		var side := Vector3(-sin(a), 0.0, cos(a))
		var fl := PackedVector3Array()
		var fr := PackedVector3Array()
		for s in 7:
			var u := float(s) / 6.0
			var dist := u * 3.1
			var dy := sin(u * PI * 0.72) * 0.85 + u * tier_pitch - u * u * 1.15
			var wid := sin(u * PI) * 0.52 + 0.06
			var center := crown + dir * dist + Vector3(0.0, dy, 0.0)
			fl.append(center - side * wid)
			fr.append(center + side * wid)
		p.strip("fol.pl", fl, fr, Vector3.UP)
	p.sol_cyl(Vector3.ZERO, 0.75, 2.5)
	return nm


static func _shrub_part(k: Bd) -> String:
	var nm := "garden_shrub"
	if k.has_part(nm):
		return nm
	var p := k.bd_piece(nm, 140.0)
	p.lathe("cal", PackedVector2Array([Vector2(0.72, 0.0), Vector2(0.72, 0.34), Vector2(0.64, 0.36)]), 14)
	p.ball("fol.ol", Vector3(0.0, 0.62, 0.0), 0.66, 10, 0.72)
	p.ball("fol.ol", Vector3(0.32, 0.52, 0.22), 0.44, 8, 0.70)
	p.ball("fol.ol", Vector3(-0.28, 0.54, -0.20), 0.46, 8, 0.70)
	for j in 5:
		var a := TAU * float(j) / 5.0
		p.ball("fol.flw", Vector3(cos(a) * 0.42, 0.78 + 0.10 * sin(float(j)), sin(a) * 0.42), 0.16, 7)
	return nm


## Low-cost far architectural backdrop of Erehwon City & the Citadel Bluff across southern Lake Erehwon
## so looking south out of every window, peristyle arch, and terrace frames a real horizon city!
static func _build_distant_erehwon_backdrop(root: Node3D, mats: Object) -> void:
	if root == null:
		return
	var bk := Bd.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1974

	# Distant Lake Gate Harbour Quays & tiered hillside Erehwon houses (z = +360..+640 m)
	for j in 54:
		var x := lerpf(-440.0, 440.0, float(j) / 53.0) + rng.randf_range(-10.0, 10.0)
		var z := rng.randf_range(385.0, 620.0)
		var gy := Plan.islet_height(x, z)
		if gy < 2.0:
			continue
		var w := rng.randf_range(12.0, 28.0)
		var d := rng.randf_range(10.0, 22.0)
		var h := rng.randf_range(8.0, 22.0)
		var mat_k := "cal.w" if (j % 3 != 0) else "limestone"
		bk.bx(mat_k, x - w * 0.5, gy - 4.0, z - d * 0.5, x + w * 0.5, gy + h, z + d * 0.5)
		if j % 5 == 0:
			# Turquoise civic dome punctuating Erehwon's skyline
			bk.ball("turq.dome", Vector3(x, gy + h, z), minf(w, d) * 0.36, 12, 0.85)
		if j % 2 == 0:
			# Distant warm city window glow beads for night vistas across Lake Erehwon!
			bk.bx("lamp.amber", x - w * 0.3, gy + h * 0.45, z - d * 0.52, x + w * 0.3, gy + h * 0.62, z - d * 0.48)

	# Distant Citadel of Erehwon Bluff Silhouette on the south-west heights (-190, +560)
	var cx := -190.0
	var cz := 565.0
	var cy := Plan.islet_height(cx, cz)
	bk.bx("limestone", cx - 95.0, cy - 12.0, cz - 35.0, cx + 95.0, cy + 28.0, cz + 35.0)
	# Citadel Pleasure Dome silhouette (dark dome with gold ribs on the distant hill!)
	bk.ball("blk.p", Vector3(cx - 28.0, cy + 28.0, cz - 4.0), 22.0, 16, 1.05)
	bk.ball("turq.dome", Vector3(cx + 32.0, cy + 28.0, cz + 6.0), 17.0, 14, 1.0)
	bk.tube("gilt", PackedVector3Array([Vector3(cx - 28.0, cy + 50.0, cz - 4.0), Vector3(cx - 28.0, cy + 62.0, cz - 4.0)]), 0.65, 6)
	bk.bx("lamp.amber", cx - 78.0, cy + 12.0, cz - 36.0, cx + 78.0, cy + 16.0, cz - 34.0)

	# Build without colliders (far visual scenery only)
	bk.build(root, mats, null)
