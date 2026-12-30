extends RefCounted
## ROYAL LANDING GHAT, HARBOUR BREAKWATERS, SULTAN'S ROYAL BARGE & GRAND WATER-STAIR
## Positioned on the exact southern ceremonial axis (z = +41.2..+88.0 m) aligned with
## Erehwon's xa_ghat (0, +67) and xa_barge (0, +81.5).
## Features twin electrified beacon-lantern pylons, black orbs on fluted pedestals (ref 08),
## a sculpted bobbing Sultan's Royal Barge at lake level, and a double-staged ceremonial stair
## bisected by a stepped turquoise water cascade rising from Y = +0.55 m to Plaza Y = +7.05 m!

const Plan := preload("res://bay_dome/bd_plan.gd")
const Bd := preload("res://bay_dome/bd_kit.gd")


static func build(k: Bd, barge_parent: Node3D, mats: Object) -> Node3D:
	_build_landing_ghat(k)
	_build_breakwaters_and_beacons(k)
	_build_grand_water_stair(k)
	return _build_sultans_barge(barge_parent, mats)


static func _build_landing_ghat(k: Bd) -> void:
	var yg := Plan.Y_GHAT
	# Main Royal Landing Ghat platform (x in [-14..+14], z in [+65.2..+74.5])
	k.bx("cal.w", -14.2, -2.5, 65.0, 14.2, yg, 74.2, 0.02)
	k.flat("coin", Bd.rect2(-13.8, 65.2, 13.8, 73.8), yg + 0.015, true)
	k.sol_floor(Bd.rect2(-14.2, 65.0, 14.2, 74.2), yg + 0.015, 0.6)

	# Ceremonial Greek-key carpet runner stepping off the barge pier to the water-stair foot
	k.runner_strip("runner", Vector2(0.0, 73.6), Vector2(0.0, 67.2), yg + 0.028, 3.8)

	# Broad wet-marble water-steps descending down into Lake Erehwon (z = +74.2..+76.8)
	for j in 4:
		var z0 := 74.2 + float(j) * 0.68
		var z1 := z0 + 0.72
		var yt := yg - float(j + 1) * 0.22
		k.bx("ghat.wet" if j >= 2 else "cal.w", -13.6, -2.5, z0, 13.6, yt, z1, 0.01)
		k.bx("gilt", -13.6, yt - 0.015, z1 - 0.03, 13.6, yt + 0.01, z1 + 0.01)
	# Walkable ramp down onto lowest ghat landing step
	k.sol_box(-13.6, -0.5, 74.2, 13.6, yg - 0.2, 75.5)

	# Mooring bollards in turned gilt & black marble along the quay edge
	for x: float in [-11.5, -5.8, 5.8, 11.5]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, yg, 73.6)))
		k.lathe("blk.p", PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.22, 0.14), Vector2(0.16, 0.18), Vector2(0.15, 0.56), Vector2(0.22, 0.64), Vector2(0.0, 0.70)]), 14)
		k.lathe("gilt", PackedVector2Array([Vector2(0.17, 0.50), Vector2(0.21, 0.54), Vector2(0.17, 0.58)]), 14)
		k.sol_cyl(Vector3.ZERO, 0.24, 0.75)
		k.pop()

	# Flanking Black Orbs on Fluted White Pedestals welcoming arrivals (ref 08)
	var orb_p := k.orb_pedestal(1.30, 0.42, 0.44)
	for sx: float in [-1.0, 1.0]:
		k.put(orb_p, Transform3D(Basis.IDENTITY, Vector3(sx * 9.8, yg + 0.01, 72.4)))
		k.put(orb_p, Transform3D(Basis.IDENTITY, Vector3(sx * 9.8, yg + 0.01, 66.2)))

	# Semicircular Turquoise Catch-Basin at the foot of the central Water Cascade (z = 66.4)
	var rim_out := PackedVector2Array()
	var rim_in := PackedVector2Array()
	for i in 19:
		var a := lerpf(0.0, PI, float(i) / 18.0)
		rim_out.append(Vector2(cos(a) * 2.9, 65.4 + sin(a) * 2.5))
		rim_in.append(Vector2(cos(a) * 2.45, 65.4 + sin(a) * 2.1))
	rim_out.append(Vector2(-2.9, 65.0))
	rim_out.append(Vector2(2.9, 65.0))
	k.prism("cal", rim_out, yg, yg + 0.52, {"top": false})
	k.band("cal.p", rim_out.slice(0, 19), rim_in, yg + 0.52, true)
	k.sweep("gilt", rim_out.slice(0, 19), PackedVector2Array([Vector2(-0.02, yg + 0.46), Vector2(-0.04, yg + 0.52), Vector2(0.04, yg + 0.53)]), 0.0, {"at": Vector2(0.0, 65.4)})
	k.flat("wa.casc", rim_in, yg + 0.42, true)
	k.sol_cyl(Vector3(0.0, yg, 65.8), 2.75, 0.55)


static func _build_breakwaters_and_beacons(k: Bd) -> void:
	var yg := Plan.Y_GHAT
	for sx: float in [-1.0, 1.0]:
		# Sweeping curved marble breakwater arm cradling the Royal Barge harbour
		var pts := [
			Vector2(sx * 14.0, 71.5),
			Vector2(sx * 16.5, 76.5),
			Vector2(sx * 16.8, 82.0),
			Vector2(sx * 14.5, 87.2),
		]
		for j in pts.size() - 1:
			var a: Vector2 = pts[j]
			var b: Vector2 = pts[j + 1]
			var d := (b - a).normalized()
			var n := Vector2(-d.y, d.x)
			var w := 1.65
			var poly := PackedVector2Array([a - n * w, b - n * w, b + n * w, a + n * w])
			k.prism("cal.w", poly, -2.5, yg + 0.45)
			k.prism("blk", poly, yg + 0.45, yg + 0.62)
			k.sol_floor(poly, yg + 0.62, 1.2)
		# Circular bastion pier head at breakwater tip
		var tip := Vector2(sx * 14.0, 88.0)
		k.prism("ghat.wet", Bd.ring(16, 3.2, tip), -2.5, yg + 0.15)
		k.prism("cal", Bd.ring(16, 2.9, tip), yg + 0.15, yg + 0.72)
		k.prism("blk.p", Bd.ring(16, 2.7, tip), yg + 0.72, yg + 0.86)
		k.sol_cyl(Vector3(tip.x, -0.5, tip.y), 2.9, 1.4)

		# Monumental Electrified Harbour Beacon-Lantern Pylon!
		k.push(Transform3D(Basis.IDENTITY, Vector3(tip.x, yg + 0.86, tip.y)))
		# Banded octagonal marble tower shaft
		k.prism("band.fine", Bd.ring(8, 1.25, Vector2.ZERO, PI / 8.0), 0.0, 4.6)
		k.prism("gilt", Bd.ring(8, 1.42, Vector2.ZERO, PI / 8.0), 4.55, 4.82, {"bot": true})
		# Open gilded lantern cage housing blazing electrified Sultan's beacon core!
		for c in 8:
			var ang := TAU * float(c) / 8.0
			var cp := Vector3(cos(ang) * 0.92, 4.80, sin(ang) * 0.92)
			k.tube("gilt", PackedVector3Array([cp, cp + Vector3(0.0, 2.15, 0.0)]), 0.055, 6)
		# Glowing electrified alabaster/crystal lantern cylinder + inner core
		k.lathe("lamp.beacon", PackedVector2Array([
			Vector2(0.0, 4.92), Vector2(0.68, 4.98), Vector2(0.74, 5.85), Vector2(0.68, 6.72), Vector2(0.0, 6.82)
		]), 18)
		# Miniature glazed turquoise onion cupola + gold lotus finial spire
		k.lathe("gilt", PackedVector2Array([Vector2(1.22, 6.88), Vector2(1.36, 7.05), Vector2(1.12, 7.22)]), 16)
		k.dome(["turq.dome"], Vector3(0.0, 7.18, 0.0), Bd.dome_prof("onion", 1.08, 1.85, 10), 12, {"rib": "gilt", "rw": 0.04})
		k.tube("gilt", PackedVector3Array([Vector3(0.0, 8.95, 0.0), Vector3(0.0, 10.25, 0.0)]), [0.06, 0.015], 8, true)
		k.ball("gilt", Vector3(0.0, 9.55, 0.0), 0.16, 10)
		k.sol_cyl(Vector3.ZERO, 1.30, 5.0)
		k.pop()


static func _build_grand_water_stair(k: Bd) -> void:
	# Rises cleanly from Royal Ghat (z = +65.2, Y = +0.55) -> Mid-Belvedere Landing (z = +51.6..+55.8, Y = +3.80)
	# -> Ceremonial Plaza Forecourt (z = +41.2, Y = +7.05)
	var yg := Plan.Y_GHAT
	var ym := Plan.Y_MID_LANDING
	var yp := Plan.Y_PLAZA

	# ---- Stage 1: Lower Twin Ceremonial Stairs (z = +65.2 -> +56.0, y = +0.55 -> +3.80, 18 steps) ----
	_build_twin_flight(k, 65.2, 56.0, yg, ym, 18)

	# ---- Mid-Belvedere Landing Terrace (z = +51.4..+56.0, y = +3.80) ----
	k.bx("cal.w", -11.6, -1.5, 51.2, 11.6, ym, 56.0, 0.02)
	k.flat("coin", Bd.rect2(-11.4, 51.2, 11.4, 56.0), ym + 0.015, true)
	k.sol_floor(Bd.rect2(-11.6, 51.35, 11.6, 55.85), ym + 0.015, 0.6)
	# Stepped landing pool bridging the cascade cleanly under a walking marble foot-slab
	k.bx("cal", -2.3, ym - 0.15, 51.4, 2.3, ym + 0.04, 55.8)
	k.flat("wa.casc", Bd.rect2(-1.85, 51.6, 1.85, 55.6), ym - 0.06, true)
	# Arched marble bridge slab over mid-landing cascade so walkers cross freely east<->west!
	k.bx("cal.p", -2.6, ym + 0.01, 52.4, 2.6, ym + 0.12, 54.8, 0.015)
	k.bx("gilt", -2.6, ym + 0.08, 52.38, 2.6, ym + 0.13, 52.46)
	k.bx("gilt", -2.6, ym + 0.08, 54.74, 2.6, ym + 0.13, 54.82)
	k.sol_box(-2.6, ym - 0.2, 52.4, 2.6, ym + 0.12, 54.8)

	var orb_p := k.orb_pedestal(1.18, 0.38, 0.40)
	for sx: float in [-1.0, 1.0]:
		k.put(orb_p, Transform3D(Basis.IDENTITY, Vector3(sx * 10.4, ym + 0.02, 53.6)))
		# Electrified gilded mid-landing lantern standard
		k.push(Transform3D(Basis.IDENTITY, Vector3(sx * 2.55, ym + 0.02, 55.2)))
		k.tube("gilt", PackedVector3Array([Vector3.ZERO, Vector3(0.0, 2.6, 0.0)]), 0.05, 8)
		k.ball("lamp.amber", Vector3(0.0, 2.86, 0.0), 0.20, 10, 1.3)
		k.pop()

	# ---- Stage 2: Upper Twin Ceremonial Stairs (z = +51.2 -> +41.8, y = +3.80 -> +7.05, 18 steps) ----
	_build_twin_flight(k, 51.2, 41.8, ym, yp, 18)

	# Upper Cascade Head Fountain at plaza brink (z = 41.4, y = +7.05)
	k.bx("cal", -2.5, yp - 0.4, 40.6, 2.5, yp + 0.65, 41.8, 0.02)
	k.bx("blk.p", -2.2, yp + 0.65, 40.8, 2.2, yp + 0.85, 41.6, 0.015)
	k.flat("wa.casc", Bd.rect2(-1.85, 40.95, 1.85, 41.65), yp + 0.72, true)
	k.sol_box(-2.5, yp, 40.6, 2.5, yp + 0.9, 41.8)


static func _build_twin_flight(k: Bd, z_bot: float, z_top: float, y_bot: float, y_top: float, n_steps: int) -> void:
	var run := (z_bot - z_top) / float(n_steps)
	var rise := (y_top - y_bot) / float(n_steps)

	# Solid structural masonry substructure under stair + cascade
	var sub_pts := PackedVector3Array([
		Vector3(-10.8, -1.5, z_bot), Vector3(10.8, -1.5, z_bot),
		Vector3(10.8, -1.5, z_top), Vector3(-10.8, -1.5, z_top),
		Vector3(-10.8, y_bot, z_bot), Vector3(10.8, y_bot, z_bot),
		Vector3(10.8, y_top, z_top), Vector3(-10.8, y_top, z_top)
	])
	# Outer stepped masonry flank walls on West & East (band.fine marble + gold capping!)
	for sx: float in [-1.0, 1.0]:
		var x_in := sx * 9.2
		var x_out := sx * 10.6
		var x0 := minf(x_in, x_out)
		var x1 := maxf(x_in, x_out)
		# Stepped cascading balustrade cheek wall
		for seg in 6:
			var f0 := float(seg) / 6.0
			var f1 := float(seg + 1) / 6.0
			var za := lerpf(z_bot, z_top, f0)
			var zb := lerpf(z_bot, z_top, f1)
			var yy := lerpf(y_bot, y_top, f1) + 0.95
			k.bx("band.fine", x0, -1.2, zb, x1, yy, za, 0.015)
			k.bx("cal.p", x0 - 0.06, yy, zb - 0.04, x1 + 0.06, yy + 0.14, za + 0.04, 0.01)
			k.bx("gilt", x0 - 0.08, yy + 0.12, zb - 0.04, x1 + 0.08, yy + 0.17, za + 0.04)
		# Ramped outer balustrade collider
		k.sol_hull(PackedVector3Array([
			Vector3(x0, y_bot, z_bot), Vector3(x1, y_bot, z_bot),
			Vector3(x0, y_top, z_top), Vector3(x1, y_top, z_top),
			Vector3(x0, y_bot + 1.2, z_bot), Vector3(x1, y_bot + 1.2, z_bot),
			Vector3(x0, y_top + 1.2, z_top), Vector3(x1, y_top + 1.2, z_top),
		]))

		# Inner balustrade kerb separating stair lane from central turquoise cascade (x = ±2.1..±2.65)
		var cx0 := minf(sx * 2.05, sx * 2.65)
		var cx1 := maxf(sx * 2.05, sx * 2.65)
		for seg in 6:
			var f0 := float(seg) / 6.0
			var f1 := float(seg + 1) / 6.0
			var za := lerpf(z_bot, z_top, f0)
			var zb := lerpf(z_bot, z_top, f1)
			var yy := lerpf(y_bot, y_top, f1) + 0.58
			k.bx("cal", cx0, lerpf(y_bot, y_top, f0) - 0.4, zb, cx1, yy, za, 0.01)
			k.bx("gilt", cx0 - 0.03, yy, zb, cx1 + 0.03, yy + 0.06, za)
		k.sol_hull(PackedVector3Array([
			Vector3(cx0, y_bot, z_bot), Vector3(cx1, y_bot, z_bot),
			Vector3(cx0, y_top, z_top), Vector3(cx1, y_top, z_top),
			Vector3(cx0, y_bot + 0.72, z_bot), Vector3(cx1, y_bot + 0.72, z_bot),
			Vector3(cx0, y_top + 0.72, z_top), Vector3(cx1, y_top + 0.72, z_top),
		]))

		# Individual crisp white-over-black marble treads with thin gold nosing lips (x = ±2.65..±9.2)
		var tx0 := minf(sx * 2.65, sx * 9.2)
		var tx1 := maxf(sx * 2.65, sx * 9.2)
		for j in n_steps:
			var za := z_bot - float(j) * run
			var zb := za - run - 0.04
			var ya := y_bot + float(j) * rise
			var yb := ya + rise
			var mat_t := "cal.p" if (j % 3 != 2) else "blk.p"
			k.bx(mat_t, tx0, ya - 0.25, zb, tx1, yb, za, 0.008)
			k.bx("gilt", tx0, yb - 0.025, za - 0.01, tx1, yb + 0.005, za + 0.018)

		# Smooth convex-hull walk ramp collider matching step tops so CharacterBody3D glides effortlessly up & down!
		k.sol_hull(PackedVector3Array([
			Vector3(tx0, y_bot + 0.02, z_bot + 0.08), Vector3(tx1, y_bot + 0.02, z_bot + 0.08),
			Vector3(tx0, y_top + 0.02, z_top - 0.08), Vector3(tx1, y_top + 0.02, z_top - 0.08),
			Vector3(tx0, y_bot - 0.55, z_bot + 0.08), Vector3(tx1, y_bot - 0.55, z_bot + 0.08),
			Vector3(tx0, y_top - 0.55, z_top - 0.08), Vector3(tx1, y_top - 0.55, z_top - 0.08),
		]))

	# Central Stepped Turquoise Water Cascade (x in [-2.05..+2.05])
	var n_casc := 9
	for j in n_casc:
		var f0 := float(j) / float(n_casc)
		var f1 := float(j + 1) / float(n_casc)
		var za := lerpf(z_bot, z_top, f0)
		var zb := lerpf(z_bot, z_top, f1)
		var y_tier := lerpf(y_bot, y_top, f1) - 0.14
		var y_prev := lerpf(y_bot, y_top, f0) - 0.14
		# Tiered turquoise tile basin & gilded spillway lip
		k.bx("turq.muq", -2.05, y_prev - 0.4, zb, 2.05, y_tier - 0.06, za)
		k.flat("wa.casc", Bd.rect2(-2.02, zb, 2.02, za), y_tier, true)
		k.bx("gilt", -2.04, y_tier - 0.04, za - 0.06, 2.04, y_tier + 0.02, za + 0.04)
		# Vertical shimmering spill sheet falling to previous tier
		k.quad("wa.casc", Vector3(-1.98, y_prev, za + 0.03), Vector3(1.98, y_prev, za + 0.03), Vector3(1.98, y_tier, za + 0.03), Vector3(-1.98, y_tier, za + 0.03), Vector3.BACK)
	# Keep reference alive cleanly (sub_pts not needed since hull colliders cover stairs)
	if sub_pts.is_empty():
		pass


## Sculpted 22 m Sultan's Royal Ceremonial Barge moored right off the Royal Ghat at lake level (z = +81.5)!
## Returned as its own Node3D so bay_dome.gd can gently bob it on Lake Erehwon's swells.
static func _build_sultans_barge(parent: Node3D, mats: Object) -> Node3D:
	var barge_node := Node3D.new()
	barge_node.name = "SultansRoyalBarge"
	barge_node.position = Vector3(Plan.POS_BARGE.x, Plan.Y_LAKE + 0.06, Plan.POS_BARGE.y)
	barge_node.rotation.y = deg_to_rad(86.0)  # moored broadside/slightly angled along the ghat steps
	parent.add_child(barge_node)

	var bk := Bd.new()
	# 1. Sweeping double-ended mahogany & gold hull (length 21 m along Z [-10.5..+10.5], beam 5.4 m)
	var n_len := 18
	var rows_l: Array = []
	var rows_r: Array = []
	for j in n_len + 1:
		var t := float(j) / float(n_len)
		var z := lerpf(-10.6, 10.6, t)
		var beam := sin(t * PI)
		var half_w := 2.65 * pow(maxf(0.02, beam), 0.52)
		var sheer := 0.85 * pow(absf(t * 2.0 - 1.0), 2.4)
		var keel_y := -0.78 + 0.65 * pow(absf(t * 2.0 - 1.0), 2.6)
		rows_l.append(PackedVector3Array([
			Vector3(0.0, keel_y, z),
			Vector3(-half_w * 0.72, -0.18 + sheer * 0.25, z),
			Vector3(-half_w, 0.72 + sheer, z),
			Vector3(-half_w * 0.96, 1.05 + sheer, z),
		]))
		rows_r.append(PackedVector3Array([
			Vector3(0.0, keel_y, z),
			Vector3(half_w * 0.72, -0.18 + sheer * 0.25, z),
			Vector3(half_w, 0.72 + sheer, z),
			Vector3(half_w * 0.96, 1.05 + sheer, z),
		]))
	bk.sheet("hull", rows_l, false, 1.0, true)
	bk.sheet("hull", rows_r, false, -1.0, true)

	# Gilded gunwale rub-rails along both flanks
	for sx: float in [-1.0, 1.0]:
		var gun := PackedVector3Array()
		for j in n_len + 1:
			var t := float(j) / float(n_len)
			var z := lerpf(-10.5, 10.5, t)
			var hw := 2.65 * pow(maxf(0.02, sin(t * PI)), 0.52)
			var sheer := 0.85 * pow(absf(t * 2.0 - 1.0), 2.4)
			gun.append(Vector3(sx * (hw + 0.04), 0.96 + sheer, z))
		bk.tube("gilt", gun, 0.065, 6, true)

	# Sweeping gilded prow & stern swan-neck finials with decorative filigree volutes & glowing lanterns!
	for sz: float in [-1.0, 1.0]:
		var stem := PackedVector3Array([
			Vector3(0.0, 0.85, sz * 10.2),
			Vector3(0.0, 1.95, sz * 11.45),
			Vector3(0.0, 3.25, sz * 12.05),
			Vector3(0.0, 3.92, sz * 11.25),
			Vector3(0.0, 3.55, sz * 10.72),
		])
		bk.tube("gilt", stem, [0.18, 0.13, 0.09, 0.055, 0.038], 8, true)
		# Carved lotus crest collar & twin side filigree scroll volutes embracing the prow/stern!
		bk.ball("gilt", Vector3(0.0, 2.38, sz * 11.65), 0.22, 10)
		for sx_v: float in [-1.0, 1.0]:
			bk.tube("gilt", PackedVector3Array([
				Vector3(sx_v * 0.62, 1.12, sz * 9.55),
				Vector3(sx_v * 0.34, 1.78, sz * 10.65),
				Vector3(sx_v * 0.12, 2.55, sz * 11.35),
			]), [0.055, 0.042, 0.025], 6, true)
		bk.tube("gilt", PackedVector3Array([Vector3(0.0, 3.45, sz * 11.95), Vector3(0.0, 3.12, sz * 12.18)]), 0.022, 6)
		bk.ball("lamp.beacon", Vector3(0.0, 2.94, sz * 12.22), 0.24, 10, 1.35)

	# Main white-and-black inlaid deck, fore/aft gilded deck balustrades & royal brocade carpet!
	var deck := PackedVector2Array()
	for j in 24:
		var a := TAU * float(j) / 24.0
		deck.append(Vector2(cos(a) * 2.42, sin(a) * 9.5))
	bk.flat("cal.p", deck, 0.82, true)
	bk.runner_strip("runner", Vector2(0.0, -7.2), Vector2(0.0, 7.2), 0.84, 1.85)
	bk.flat("rug.court", Bd.rect2(-1.75, -3.75, 1.75, 3.75), 0.855, true)

	# Royal Turquoise-and-Gold Baldachin Pavilion Canopy amidships (z = -4.2..+4.2) with scalloped silk fringe,
	# hanging gold tassels & 4 warm glowing corner canopy lanterns!
	for sx: float in [-1.0, 1.0]:
		for zz: float in [-4.0, -1.35, 1.35, 4.0]:
			bk.tube("gilt", PackedVector3Array([Vector3(sx * 1.95, 0.82, zz), Vector3(sx * 1.95, 3.48, zz)]), 0.068, 8)
			bk.ball("gilt", Vector3(sx * 1.95, 3.54, zz), 0.12, 8)
		# Warm glowing corner canopy lanterns suspended from the 4 outer baldachin corner brackets!
		for cz: float in [-4.0, 4.0]:
			var lp := Vector3(sx * 2.22, 3.38, cz + (0.24 if cz > 0.0 else -0.24))
			bk.tube("gilt", PackedVector3Array([Vector3(sx * 1.95, 3.42, cz), lp, lp - Vector3(0.0, 0.34, 0.0)]), 0.022, 6, true)
			bk.ball("lamp.amber", lp - Vector3(0.0, 0.48, 0.0), 0.15, 10, 1.35)

	# Sweeping silk & turquoise vaulted roof canopy + golden silk valance pelmet & hanging gold tassels!
	var roof_poly := Bd.rect2(-2.18, -4.38, 2.18, 4.38)
	bk.tent(["silk.tq", "silk.wh"], roof_poly, 3.42, Vector2.ZERO, 1.38, 0.18, 2, 0.12)
	# Golden brocade valance apron running along all 4 eaves + 36 hanging spun-gold silk fringe tassels!
	for sx: float in [-1.0, 1.0]:
		bk.bx("silk.go", sx * 2.14 - 0.04, 3.12, -4.38, sx * 2.14 + 0.04, 3.44, 4.38)
		for ti in 13:
			var tz := lerpf(-4.15, 4.15, float(ti) / 12.0)
			bk.tube("gilt", PackedVector3Array([Vector3(sx * 2.15, 3.12, tz), Vector3(sx * 2.15, 2.84, tz)]), [0.028, 0.014], 5)
			bk.ball("gilt", Vector3(sx * 2.15, 2.81, tz), 0.042, 6)
	for sz: float in [-1.0, 1.0]:
		bk.bx("silk.go", -2.18, 3.12, sz * 4.34 - 0.04, 2.18, 3.44, sz * 4.34 + 0.04)
		for ti in 7:
			var tx := lerpf(-1.85, 1.85, float(ti) / 6.0)
			bk.tube("gilt", PackedVector3Array([Vector3(tx, 3.12, sz * 4.35), Vector3(tx, 2.84, sz * 4.35)]), [0.028, 0.014], 5)
			bk.ball("gilt", Vector3(tx, 2.81, sz * 4.35), 0.042, 6)
	bk.ball("gilt", Vector3(0.0, 4.92, 0.0), 0.24, 10)
	bk.tube("gilt", PackedVector3Array([Vector3(0.0, 4.74, 0.0), Vector3(0.0, 5.65, 0.0)]), [0.055, 0.012], 6)
	# Hanging golden barge cabin chandelier lantern
	bk.tube("gilt", PackedVector3Array([Vector3(0.0, 4.62, 0.0), Vector3(0.0, 3.12, 0.0)]), 0.025, 6)
	bk.ball("lamp.amber", Vector3(0.0, 2.92, 0.0), 0.22, 10, 1.25)

	# Tiered Cushioned Royal Stern Dais + Imperial Silk Throne Divan & Banquet Table under the Canopy!
	bk.bx("lacq.k", -1.68, 0.82, -3.55, 1.68, 1.04, -0.55, 0.012)
	bk.bx("gilt", -1.70, 1.02, -3.57, 1.70, 1.06, -0.53)
	bk.bx("lacq.r", -1.42, 1.04, -3.35, 1.42, 1.22, -1.15, 0.012)
	bk.bx("gilt", -1.44, 1.20, -3.37, 1.44, 1.24, -1.13)
	bk.put(bk.royal_divan(2.3, 1.05, 0.52, "velv.cr", "silk.go"), Transform3D(Basis.IDENTITY, Vector3(0.0, 1.22, -2.35)))
	bk.put(bk.royal_divan(2.0, 0.88, 0.46, "silk.wh", "silk.tq"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-1.15, 0.84, 1.55)))
	bk.put(bk.feast_table(1.65, 0.88, 0.62, true), Transform3D(Basis.IDENTITY, Vector3(0.15, 0.84, 0.75)))

	# Six pairs of angled ceremonial gilded oars with sculpted broad turquoise-and-gold oar blades dipping toward the water!
	for sx: float in [-1.0, 1.0]:
		for k_oar in 6:
			var oz := lerpf(-6.9, 6.9, float(k_oar) / 5.0)
			if absf(oz) < 2.2:
				continue
			var p0 := Vector3(sx * 1.95, 1.02, oz)
			var p1 := Vector3(sx * 4.85, -0.08, oz - 0.75)
			var dir_o := (p1 - p0).normalized()
			bk.tube("gilt", PackedVector3Array([p0, p1]), [0.046, 0.036], 6, true)
			# Broad sculpted oar blade dipping gracefully to lake surface!
			var bl_c := p0.lerp(p1, 0.88)
			var side_o := dir_o.cross(Vector3.UP).normalized()
			var up_o := side_o.cross(dir_o).normalized()
			var ba := bl_c - dir_o * 0.68 - up_o * 0.16
			var bb := bl_c + dir_o * 0.42 - up_o * 0.22
			var bc := bl_c + dir_o * 0.42 + up_o * 0.22
			var bd := bl_c - dir_o * 0.68 + up_o * 0.16
			bk.quad("turq.glaze", ba, bb, bc, bd, side_o)
			bk.quad("turq.glaze", bd, bc, bb, ba, -side_o)
			bk.tube("gilt", PackedVector3Array([ba, bb, bc, bd, ba]), 0.014, 5)

	bk.build(barge_node, mats, null)
	return barge_node
