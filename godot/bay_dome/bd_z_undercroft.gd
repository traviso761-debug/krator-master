extends RefCounted
## THE SUBMERGED WATER-GROTTO, STACKED-SLAT SEA-GATE (ref 11),
## SULTAN'S OIL-DYNAMO ELECTRIC GENERATOR ROOM (LORE.md:193),
## ROYAL FEAST SERVERY & ICE/WINE VAULT, AND SERVANTS' SPIRAL STAIR!
## Occupies Y = 0.0 -> +6.45 m cleanly beneath the Great Rotunda & Podium,
## accessible via twin North outdoor descent stairs from Y_PLAZA (+7.05 m) AND
## linked straight up into the Rotunda & Upper Gallery via the North-East Servants' Spiral Stair!

const Plan := preload("res://bay_dome/bd_plan.gd")
const Bd := preload("res://bay_dome/bd_kit.gd")


## Returns animated flywheel nodes so bay_dome.gd can smoothly spin the Sultan's Oil-Dynamos!
static func build(k: Bd, anim_parent: Node3D, mats: Object) -> Dictionary:
	_build_north_descent_stairs(k)
	_build_seagate_and_banquet_grotto(k)
	var flywheels := _build_oil_dynamo_room(k, anim_parent, mats)
	_build_feast_servery_and_spiral_stair(k)
	return {"flywheels": flywheels}


static func _build_north_descent_stairs(k: Bd) -> void:
	# Twin broad ceremonial marble descent stairs flanking the North Sea-Gate channel
	# Descending from North Belvedere Terrace (z = -38.0, Y = +7.05) -> Undercroft Portals (z = -24.0, Y = +1.05)!
	var yp := Plan.Y_PLAZA
	var yu := Plan.Y_UNDERCROFT
	var z_top := -38.0
	var z_bot := -24.0
	var n_steps := 32
	var run := (z_bot - z_top) / float(n_steps)
	var drop := (yp - yu) / float(n_steps)

	for sx: float in [-1.0, 1.0]:
		var xc := sx * 13.5
		var hw := 2.15
		# Retaining side walls framing each stair trench down into the podium undercroft
		k.bx("band.fine", xc - hw - 0.55, yu - 0.5, z_top - 0.5, xc - hw, yp + 0.95, z_bot + 0.5, 0.015)
		k.bx("band.fine", xc + hw, yu - 0.5, z_top - 0.5, xc + hw + 0.55, yp + 0.95, z_bot + 0.5, 0.015)
		k.sol_box(xc - hw - 0.55, yu, z_top - 0.5, xc - hw, yp + 1.1, z_bot + 0.5)
		k.sol_box(xc + hw, yu, z_top - 0.5, xc + hw + 0.55, yp + 1.1, z_bot + 0.5)
		# Gilded handrails along stair walls
		for side_x: float in [xc - hw + 0.08, xc + hw - 0.08]:
			k.tube("gilt", PackedVector3Array([Vector3(side_x, yp + 0.96, z_top), Vector3(side_x, yu + 0.96, z_bot)]), 0.036, 6, true)

		# Individual veined marble treads descending cleanly from +7.05 down to +1.05 m
		for j in n_steps:
			var za := z_top + float(j) * run
			var zb := za + run + 0.04
			var yt := yp - float(j) * drop
			var mat_k := "cal.p" if (j % 3 != 2) else "blk.p"
			k.bx(mat_k, xc - hw, yt - 0.35, za, xc + hw, yt, zb, 0.008)
			k.bx("gilt", xc - hw, yt - 0.02, zb - 0.02, xc + hw, yt + 0.005, zb + 0.01)

		# Smooth convex-hull ramp collider for frictionless walking into the undercroft!
		k.sol_hull(PackedVector3Array([
			Vector3(xc - hw, yp + 0.02, z_top - 0.1), Vector3(xc + hw, yp + 0.02, z_top - 0.1),
			Vector3(xc - hw, yu + 0.02, z_bot + 0.1), Vector3(xc + hw, yu + 0.02, z_bot + 0.1),
			Vector3(xc - hw, yp - 0.55, z_top - 0.1), Vector3(xc + hw, yp - 0.55, z_top - 0.1),
			Vector3(xc - hw, yu - 0.55, z_bot + 0.1), Vector3(xc + hw, yu - 0.55, z_bot + 0.1),
		]))

		# Lower vestibule landing & vaulted stone entrance arch into West Dynamo / East Servery + Grotto!
		# Extended fully across |x| = 8.8..17.8 and z = -24.6..-10.5 so ZERO floor/sky/lake gaps leak behind the spiral stair!
		var vx0 := minf(sx * 8.75, sx * 17.8)
		var vx1 := maxf(sx * 8.75, sx * 17.8)
		k.flat("crazy", Bd.rect2(vx0, z_bot - 0.6, vx1, -10.5), yu, true)
		k.bx("blk.m", vx0, -2.0, z_bot - 0.6, vx1, yu - 0.01, -10.5)
		k.sol_floor(Bd.rect2(vx0, z_bot - 0.6, vx1, -10.5), yu, 0.6)
		# Outer north vestibule closure walls flanking the descent stair portal (seals sky leaks cleanly!)
		var ox_in := minf(sx * 8.8, sx * (absf(xc) - hw))
		var ox_out := maxf(sx * 8.8, sx * (absf(xc) - hw))
		k.bx("band.fine", ox_in, yu, z_bot - 0.4, ox_out, yp + 0.1, z_bot + 0.55)
		var ox2_in := minf(sx * (absf(xc) + hw), sx * 17.8)
		var ox2_out := maxf(sx * (absf(xc) + hw), sx * 17.8)
		k.bx("band.fine", ox2_in, yu, z_bot - 0.4, ox2_out, yp + 0.1, z_bot + 0.55)
		# Outer side closure wall of vestibule (x = ±17.4..±18.2) sealing east/west edges
		var sw0 := minf(sx * 17.2, sx * 18.2)
		var sw1 := maxf(sx * 17.2, sx * 18.2)
		k.bx("band.fine", sw0, yu, z_bot - 0.4, sw1, yp + 0.1, -11.5)
		k.push(Transform3D(Basis.IDENTITY, Vector3(xc, yu, z_bot + 0.25)))
		k.wedge_voussoirs(["cal.p", "blk.p"], 0.0, 2.85, 2.10, 2.65, 0.45, -0.45, 13, 0.16, "gilt")
		k.pop()
		# Vestibule ceiling vault extending seamlessly into Dynamo / Servery ceiling
		k.bx("band.fine", vx0, yu + 5.05, z_bot - 0.4, vx1, yp + 0.15, -10.5)
		# Cross-passage connecting vestibule cleanly to the Grotto ledges (z = -18..-13)
		var px0 := minf(xc, sx * 7.8)
		var px1 := maxf(xc, sx * 7.8)
		k.flat("crazy", Bd.rect2(px0, -18.5, px1, -13.0), yu, true)
		k.sol_floor(Bd.rect2(px0, -18.5, px1, -13.0), yu, 0.5)


static func _build_seagate_and_banquet_grotto(k: Bd) -> void:
	# 1. NORTH STACKED-SLAT SEA-GATE ARCH TUNNEL (ref 11!) — z = -23.5 -> -36.5 m over turquoise lake water!
	# 9 freestanding stepped see-through marble slat arches framing the boat entry straight off Lake Erehwon!
	var slat_part := k.slat_arch_frame(11.6, 7.6, 3.25, 6.45, 0.42, 24)
	for j in 9:
		var zz := lerpf(-23.8, -36.2, float(j) / 8.0)
		k.put(slat_part, Transform3D(Basis.IDENTITY, Vector3(0.0, -0.45, zz)))
	# Dressed marble canal quay walls lining the Sea-Gate boat approach
	for sx: float in [-1.0, 1.0]:
		var x0 := minf(sx * 5.6, sx * 9.8)
		var x1 := maxf(sx * 5.6, sx * 9.8)
		k.bx("ghat.wet", x0, -2.5, -39.0, x1, 0.65, -22.5)
		k.bx("cal.w", x0, 0.65, -39.0, x1, Plan.Y_PLAZA + 0.05, -22.5)
		k.sol_box(x0, -1.0, -39.0, x1, Plan.Y_PLAZA, -22.5)
		# Sea-gate water-level turquoise underwater light strips welcoming boats
		k.bx("lamp.cyan", sx * 5.55 - 0.08, -0.05, -36.5, sx * 5.55 + 0.08, 0.16, -23.0)

	# 2. SUBMERGED LAKE-COOLED BANQUET GROTTO & INDOOR BOAT-SLIP (x in [-9.0..+9.0], z in [-23.5..+13.5])
	var yu := Plan.Y_UNDERCROFT
	var yd := Plan.Y_PODIUM
	var y_ceil := 6.35
	var canal_hw := 3.85

	# Lapping luminous turquoise Lake Erehwon water running right inside the vaulted grotto (Y = +0.02 m)
	k.flat("wa.grotto", Bd.rect2(-canal_hw, -38.0, canal_hw, 12.8), Plan.Y_LAKE + 0.02, true)
	k.flat("turq.muq", Bd.rect2(-canal_hw - 0.2, -24.0, canal_hw + 0.2, 13.0), -1.85, true)
	k.sol_floor(Bd.rect2(-canal_hw, -24.0, canal_hw, 13.0), -1.85, 0.5)

	# Underwater turquoise caustic light ribbons recessed along both interior boat-slip walls!
	for sx: float in [-1.0, 1.0]:
		k.bx("lamp.cyan", sx * (canal_hw - 0.04) - 0.06, -0.08, -23.0, sx * (canal_hw - 0.04) + 0.06, 0.18, 12.2)

	# Raised Marble Banquet Grotto Ledges flanking the water canal on West & East (Y = +1.05 m) + South cross-quay (z = +8.5..+13.5)
	for sx: float in [-1.0, 1.0]:
		var x_in := sx * canal_hw
		var x_out := sx * 9.0
		var x0 := minf(x_in, x_out)
		var x1 := maxf(x_in, x_out)
		# Lower boat-dock ledge at Y = +0.55 m along canal edge
		var dx0 := minf(x_in, sx * (canal_hw + 0.85))
		var dx1 := maxf(x_in, sx * (canal_hw + 0.85))
		k.bx("ghat.wet", dx0, -2.0, -23.0, dx1, Plan.Y_GHAT, 11.5)
		k.bx("gilt", sx * canal_hw - 0.03, Plan.Y_GHAT - 0.02, -23.0, sx * canal_hw + 0.03, Plan.Y_GHAT + 0.03, 11.5)
		# Main marble banquet gallery floor at Y = +1.05 m
		k.bx("blk.m", x0, -1.8, -23.5, x1, yu, 13.5)
		k.flat("crazy", Bd.rect2(x0 + 0.05, -23.2, x1 - 0.05, 13.2), yu + 0.015, true)
		k.sol_floor(Bd.rect2(x0, -23.5, x1, 13.5), yu + 0.015, 0.6)

	# South Marble Cross-Quay & Arched Grotto Bridge at z = +8.8..+13.5 (connects West & East Grotto ledges!)
	k.bx("band.fine", -canal_hw - 0.2, -1.8, 9.2, canal_hw + 0.2, yu, 13.6)
	k.flat("coin", Bd.rect2(-canal_hw - 0.2, 9.2, canal_hw + 0.2, 13.5), yu + 0.018, true)
	k.sol_floor(Bd.rect2(-canal_hw - 0.2, 9.2, canal_hw + 0.2, 13.5), yu + 0.018, 0.6)
	# Back South Grotto apse wall in dramatic Chevron & Banded marble with recessed niche fountain!
	k.bx("band.fine", -9.4, yu, 13.4, 9.4, y_ceil + 1.2, 14.6)
	k.sol_box(-9.4, yu, 13.4, 9.4, y_ceil, 14.6)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, yu, 13.35)))
	k.wedge_voussoirs(["cal.p", "blk.p"], 0.0, 2.55, 2.45, 3.15, 0.0, -0.45, 15, 0.16, "gilt")
	k.pop()

	# Massive Banded Piers + TRUE CONTINUOUS Arched Transverse Vault Ribs hugging the exact chevron barrel vault (press = 0.65)!
	var grotto_zs := [-22.0, -16.4, -10.8, -5.2, 0.4, 6.0, 11.6]
	for zz: float in grotto_zs:
		# Twin massive banded piers flanking the water canal, rising cleanly to vault springing y = 3.65 m
		for sx: float in [-1.0, 1.0]:
			var px := sx * (canal_hw + 0.85)
			k.bx("band.fine", px - 0.65, yu, zz - 0.65, px + 0.65, 3.55, zz + 0.65, 0.02)
			k.bx("gilt", px - 0.72, 3.52, zz - 0.72, px + 0.72, 3.68, zz + 0.72)
			k.sol_box(px - 0.65, yu, zz - 0.65, px + 0.65, 3.68, zz + 0.65)
		# Continuous arched alternating-voussoir transverse rib matching the barrel vault's exact y_scale = 0.65 curve!
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, zz)))
		k.wedge_voussoirs(["cal.p", "blk.p"], 0.0, 3.64, canal_hw + 0.32, canal_hw + 0.86, 0.44, -0.44, 19, 0.0, "gilt", 0, 0.65)
		k.pop()

	# Vaulted Barrel Ceiling over the Grotto with Pierced Gilded Cold-Air Vent Grilles rising to the Rotunda!
	k.barrel("chevron", "round", canal_hw + 0.85, 3.65, -23.5, 13.5, {"n": 18, "press": 0.65, "sg": 1.0})
	# Flat side aisle ceilings over West & East ledges (sealing cleanly under the Rotunda floor!)
	for sx: float in [-1.0, 1.0]:
		var x0 := minf(sx * (canal_hw + 0.6), sx * 9.3)
		var x1 := maxf(sx * (canal_hw + 0.6), sx * 9.3)
		k.flat("band.fine", Bd.rect2(x0, -23.5, x1, 13.5), 5.65, false)
	# Pierced brass cold-air ceiling vent grilles along the grotto vault crown
	for vz: float in [-13.5, -2.4, 3.2]:
		k.bx("brass", -0.85, 6.20, vz - 0.85, 0.85, 6.42, vz + 0.85)
		k.bx("lamp.cyan", -0.62, 6.18, vz - 0.62, 0.62, 6.26, vz + 0.62)

	# Sleek Watertight Gilded Royal Skiff moored inside the Grotto Boat-Slip (closed solid bow stempost + prow finial + mooring rope!)
	var skiff_pos := Vector3(-1.35, 0.04, -7.2)
	var skiff_rot := deg_to_rad(5.0)
	k.push(Transform3D(Basis(Vector3.UP, skiff_rot), skiff_pos))
	var sk_rows_l: Array = []
	var sk_rows_r: Array = []
	for j in 13:
		var t := float(j) / 12.0
		var sz := lerpf(-4.2, 4.2, t)
		# Closes cleanly to hw = 0.0 at bow (t=1) & stern (t=0) — ZERO bow slit!
		var hw := 1.08 * pow(maxf(0.0, sin(t * PI)), 0.56)
		var sh := 0.40 * pow(absf(t * 2.0 - 1.0), 2.1)
		sk_rows_l.append(PackedVector3Array([Vector3(0.0, -0.36, sz), Vector3(-hw * 0.78, 0.08, sz), Vector3(-hw, 0.54 + sh, sz)]))
		sk_rows_r.append(PackedVector3Array([Vector3(0.0, -0.36, sz), Vector3(hw * 0.78, 0.08, sz), Vector3(hw, 0.54 + sh, sz)]))
	k.sheet("lacq.k", sk_rows_l, false, 1.0, true)
	k.sheet("lacq.k", sk_rows_r, false, -1.0, true)
	# Solid carved keel, bow stempost & gilded swan-neck prow finial + stern post!
	k.tube("gilt", PackedVector3Array([
		Vector3(0.0, -0.34, -4.15), Vector3(0.0, -0.36, 0.0), Vector3(0.0, -0.34, 4.15),
		Vector3(0.0, 0.94, 4.24), Vector3(0.0, 1.42, 4.52), Vector3(0.0, 1.62, 4.30)
	]), [0.06, 0.06, 0.06, 0.075, 0.055, 0.032], 8, true)
	k.tube("gilt", PackedVector3Array([
		Vector3(0.0, -0.34, -4.15), Vector3(0.0, 0.94, -4.24), Vector3(0.0, 1.24, -4.38)
	]), [0.06, 0.065, 0.036], 8, true)
	# Gilded gunwale rub-rails along both hull rims
	for sx_g: float in [-1.0, 1.0]:
		var gr := PackedVector3Array()
		for j in 13:
			var t := float(j) / 12.0
			var sz := lerpf(-4.2, 4.2, t)
			var hw := 1.08 * pow(maxf(0.0, sin(t * PI)), 0.56)
			var sh := 0.40 * pow(absf(t * 2.0 - 1.0), 2.1)
			gr.append(Vector3(sx_g * hw, 0.56 + sh, sz))
		k.tube("gilt", gr, 0.032, 6, true)
	k.flat("walnut", Bd.rect2(-0.72, -2.6, 0.72, 2.6), 0.34, true)
	k.put(k.royal_divan(1.3, 0.75, 0.38, "silk.tq", "silk.go"), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.35, -0.5)))
	k.ball("lamp.under.amber", Vector3(0.0, 1.38, 4.56), 0.14, 10)
	k.pop()

	# Brass Mooring Bollard on West Grotto Quay & Catenary Mooring Rope tied cleanly to the Skiff's prow cleat!
	var bollard_p := Vector3(-canal_hw - 0.38, Plan.Y_GHAT, -3.2)
	k.push(Transform3D(Basis.IDENTITY, bollard_p))
	k.lathe("brass", PackedVector2Array([Vector2(0.16, 0.0), Vector2(0.14, 0.12), Vector2(0.10, 0.16), Vector2(0.095, 0.42), Vector2(0.14, 0.48), Vector2(0.0, 0.52)]), 12)
	k.pop()
	var prow_world := skiff_pos + Basis(Vector3.UP, skiff_rot) * Vector3(0.0, 0.94, 4.18)
	var rope_pts := PackedVector3Array()
	for rj in 9:
		var rt := float(rj) / 8.0
		var rp := prow_world.lerp(bollard_p + Vector3(0.0, 0.38, 0.0), rt)
		rp.y -= sin(rt * PI) * 0.24
		rope_pts.append(rp)
	k.tube("brass", rope_pts, 0.024, 6, true)

	# Reclining Grotto Stone Divans, Low Marble Tables & Hanging Amber Lanterns along both Ledges
	# Placed cleanly on solid pier bays (-13.2 and -2.4) so BOTH Dynamo/Servery archways at z=-8.0 and z=+3.2 stay wide open!
	var g_div := k.royal_divan(2.3, 0.95, 0.48, "silk.wh", "silk.tq")
	var g_tbl := k.feast_table(1.4, 0.80, 0.56, true)
	for sx: float in [-1.0, 1.0]:
		for gz: float in [-13.2, -2.4]:
			k.put(g_div, Transform3D(Basis(Vector3.UP, -sx * PI * 0.5), Vector3(sx * 7.6, yu, gz)))
			k.put(g_tbl, Transform3D(Basis(Vector3.UP, -sx * PI * 0.5), Vector3(sx * 6.2, yu, gz)))
			# Hanging brass-and-alabaster grotto lantern
			k.tube("gilt", PackedVector3Array([Vector3(sx * 6.3, 5.65, gz), Vector3(sx * 6.3, 3.95, gz)]), 0.025, 6)
			k.ball("lamp.under.amber", Vector3(sx * 6.3, 3.72, gz), 0.22, 10, 1.3)

	# Partition Walls between Grotto (|x| = 9.0) and West Oil-Dynamo / East Feast Servery with TWO wide Walkable Arches each!
	for sx: float in [-1.0, 1.0]:
		var wx := sx * 9.0
		# Three solid pier segments leaving two generous 3.6 m walkable archways at z = -8.0 and z = +3.2!
		k.bx("band.fine", wx - 0.45, yu, -23.5, wx + 0.45, 5.75, -10.0)
		k.bx("band.fine", wx - 0.45, yu, -6.0, wx + 0.45, 5.75, 1.2)
		k.bx("band.fine", wx - 0.45, yu, 5.2, wx + 0.45, 5.75, 13.5)
		k.bx("band.fine", wx - 0.45, 4.35, -10.0, wx + 0.45, 5.75, 5.2)
		k.sol_box(wx - 0.48, yu, -23.5, wx + 0.48, 5.6, -10.0)
		k.sol_box(wx - 0.48, yu, -6.0, wx + 0.48, 5.6, 1.2)
		k.sol_box(wx - 0.48, yu, 5.2, wx + 0.48, 5.6, 13.5)
		for az: float in [-8.0, 3.2]:
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(wx, yu, az)))
			k.wedge_voussoirs(["cal.p", "blk.p"], 0.0, 2.25, 1.85, 2.35, 0.50, -0.50, 13, 0.14, "gilt")
			k.pop()
	if yd < 0.0:
		pass


static func _build_oil_dynamo_room(k: Bd, anim_parent: Node3D, mats: Object) -> Array:
	# THE SULTAN'S OIL-DYNAMO ELECTRIC GENERATOR ROOM (West Undercroft: x in [-22.4..-9.4], z in [-12.0..+12.0])
	# LORE.md:193: Electric light in Xanadu is jealously guarded by the Sultan for his Pleasure Dome!
	var yu := Plan.Y_UNDERCROFT
	var y_ceil := 6.05
	var flywheels: Array = []

	# Floor with Recessed Oil-Drainage Trench & Slotted Brass/Iron Floor Grate!
	k.flat("blk.m", Bd.rect2(-22.5, -12.5, -14.2, 12.5), yu, true)
	k.flat("blk.m", Bd.rect2(-12.6, -12.5, -9.0, 12.5), yu, true)
	k.flat("blk.m", Bd.rect2(-14.2, -12.5, -12.6, -9.5), yu, true)
	k.flat("blk.m", Bd.rect2(-14.2, 9.5, -12.6, 12.5), yu, true)
	# Recessed oiled sump channel (-14.2..-12.6, z = -9.5..+9.5) with gilded curb rim, sunken copper drain pipes & slatted grate bars!
	k.flat("blk.p", Bd.rect2(-14.2, -9.5, -12.6, 9.5), yu - 0.34, true)
	k.bx("brass", -14.28, yu - 0.35, -9.58, -14.16, yu + 0.02, 9.58)
	k.bx("brass", -12.64, yu - 0.35, -9.58, -12.52, yu + 0.02, 9.58)
	k.bx("brass", -14.28, yu - 0.35, -9.58, -12.52, yu + 0.02, -9.46)
	k.bx("brass", -14.28, yu - 0.35, 9.46, -12.52, yu + 0.02, 9.58)
	k.tube("copper", PackedVector3Array([Vector3(-13.65, yu - 0.22, -9.4), Vector3(-13.65, yu - 0.22, 9.4)]), 0.065, 8)
	k.tube("copper", PackedVector3Array([Vector3(-13.15, yu - 0.22, -9.4), Vector3(-13.15, yu - 0.22, 9.4)]), 0.065, 8)
	for gj in 48:
		var gz_bar := lerpf(-9.3, 9.3, float(gj) / 47.0)
		k.bx("iron.k", -14.18, yu - 0.04, gz_bar - 0.045, -12.62, yu + 0.008, gz_bar + 0.045)
	k.bx("brass", -13.45, yu - 0.04, -9.45, -13.35, yu + 0.01, 9.45)
	k.sol_floor(Bd.rect2(-22.5, -12.5, -9.0, 12.5), yu, 0.6)

	# Outer West, South, and North enclosing masonry walls (leaving North vestibule open at x in [-16.5..-10.5])
	k.bx("band.fine", -23.2, yu, -12.8, -22.2, y_ceil + 1.2, 12.8)
	k.bx("band.fine", -23.2, yu, 12.0, -9.0, y_ceil + 1.2, 13.0)
	k.bx("band.fine", -23.2, yu, -13.0, -16.2, y_ceil + 1.2, -12.0)
	k.sol_box(-23.2, yu, -12.8, -22.2, y_ceil, 12.8)
	k.sol_box(-23.2, yu, 12.0, -9.0, y_ceil, 13.0)
	k.sol_box(-23.2, yu, -13.0, -16.2, y_ceil, -12.0)

	# RIBBED STONE BARREL-VAULTED CEILING (replaces flat black slab!) + Brass Conduit Trays!
	k.push(Transform3D(Basis.IDENTITY, Vector3(-15.7, 0.0, 0.0)))
	k.barrel("cal", "round", 6.65, 4.95, -12.5, 12.5, {"n": 16, "press": 0.34, "sg": 1.0})
	k.pop()
	for zz: float in [-11.5, -6.0, 0.0, 6.0, 11.5]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-15.7, 0.0, zz)))
		k.wedge_voussoirs(["cal.p", "blk.p"], 0.0, 4.92, 6.18, 6.68, 0.34, -0.34, 15, 0.0, "gilt", 0, 0.34)
		k.pop()
		# Wall corbel pilasters carrying every stone vault rib cleanly!
		k.bx("cal", -22.25, yu, zz - 0.38, -21.75, 4.96, zz + 0.38, 0.015)
		k.bx("gilt", -22.28, 4.86, zz - 0.44, -21.68, 5.00, zz + 0.44)
	for zz: float in [-8.0, 0.0, 8.0]:
		k.tube("copper", PackedVector3Array([Vector3(-21.8, y_ceil - 0.55, zz - 0.24), Vector3(-9.5, y_ceil - 0.55, zz - 0.24)]), 0.075, 8)
		k.tube("brass", PackedVector3Array([Vector3(-21.8, y_ceil - 0.55, zz + 0.24), Vector3(-9.5, y_ceil - 0.55, zz + 0.24)]), 0.055, 8)

	# ---- TWIN MASSIVE OIL-FIRED COPPER & BRASS DYNAMO GENERATORS (z = -4.2 and z = +4.2, x = -17.2) ----
	for gz: float in [-4.2, 4.2]:
		var gx := -17.2
		# Raised black basalt & gold-trimmed machine foundation plinth
		k.bx("blk.p", gx - 2.6, yu, gz - 2.1, gx + 2.6, yu + 0.55, gz + 2.1, 0.02)
		k.bx("gilt", gx - 2.65, yu + 0.52, gz - 2.15, gx + 2.65, yu + 0.58, gz + 2.15)
		k.sol_box(gx - 2.6, yu, gz - 2.1, gx + 2.6, yu + 2.8, gz + 2.1)

		# Cast-iron & bronze dynamo stator housing + glowing wound-copper armature coils (`dyn.coil`)!
		k.bx("iron.k", gx - 1.9, yu + 0.55, gz - 1.25, gx + 0.4, yu + 2.25, gz + 1.25, 0.05)
		k.push(Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(gx - 0.75, yu + 2.05, gz)))
		k.lathe("dyn.coil", PackedVector2Array([
			Vector2(0.0, -1.2), Vector2(0.95, -1.15), Vector2(1.02, -0.75),
			Vector2(0.96, 0.0), Vector2(1.02, 0.75), Vector2(0.95, 1.15), Vector2(0.0, 1.2)
		]), 24)
		k.pop()

		# Glowing electric-blue glass filament regulator tubes mounted atop each dynamo in brass cages!
		for rx_off: float in [-1.35, -0.75, -0.15]:
			k.tube("brass", PackedVector3Array([Vector3(gx + rx_off, yu + 2.25, gz), Vector3(gx + rx_off, yu + 3.45, gz)]), 0.06, 8)
			k.ball("lamp.dyn", Vector3(gx + rx_off, yu + 3.55, gz), 0.24, 12, 1.65)
			# Brass protective cage hoops
			k.lathe_at("brass", Vector2(gx + rx_off, gz), PackedVector2Array([Vector2(0.32, yu + 3.30), Vector2(0.36, yu + 3.35), Vector2(0.32, yu + 3.40)]), 16)

		# Pressurized copper oil-feed tank beside the generator with curved brass delivery pipes
		k.lathe_at("copper", Vector2(gx - 3.6, gz), PackedVector2Array([
			Vector2(0.0, yu), Vector2(0.92, yu + 0.05), Vector2(0.96, yu + 2.65),
			Vector2(0.72, yu + 3.15), Vector2(0.24, yu + 3.35), Vector2(0.0, yu + 3.42)
		]), 20)
		k.tube("brass", PackedVector3Array([
			Vector3(gx - 3.6, yu + 2.85, gz), Vector3(gx - 2.6, yu + 2.85, gz),
			Vector3(gx - 1.8, yu + 2.15, gz)
		]), 0.09, 8, true)
		k.sol_cyl(Vector3(gx - 3.6, yu, gz), 1.0, 3.4)

		# ANIMATED SPINNING SPOKED BRASS FLYWHEEL (mounted at x = gx + 1.45, rotating around X-axis!)
		var fw_node := Node3D.new()
		fw_node.name = "DynamoFlywheel_%s" % ("N" if gz < 0.0 else "S")
		fw_node.position = Vector3(gx + 1.45, yu + 2.05, gz)
		anim_parent.add_child(fw_node)
		var fk := Bd.new()
		# Heavy brass rim + bronze hub + 8 spokes
		fk.push(Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3.ZERO))
		fk.lathe("brass", PackedVector2Array([
			Vector2(1.32, -0.22), Vector2(1.62, -0.22), Vector2(1.62, 0.22),
			Vector2(1.32, 0.22), Vector2(1.32, -0.22)
		]), 32)
		fk.lathe("gilt", PackedVector2Array([
			Vector2(1.58, -0.24), Vector2(1.65, -0.24), Vector2(1.65, 0.24), Vector2(1.58, 0.24)
		]), 32)
		fk.lathe("bronze", PackedVector2Array([Vector2(0.0, -0.35), Vector2(0.36, -0.35), Vector2(0.36, 0.35), Vector2(0.0, 0.35)]), 16)
		fk.pop()
		for sp in 8:
			var sa := TAU * float(sp) / 8.0
			fk.tube("brass", PackedVector3Array([Vector3.ZERO, Vector3(0.0, cos(sa) * 1.42, sin(sa) * 1.42)]), 0.065, 6)
		fk.build(fw_node, mats, null)
		flywheels.append(fw_node)

	# ---- DETAILED BRASS-AND-SLATE MASTER CONTROL SWITCHBOARD + VERTICAL COPPER RISER CONDUITS ----
	# Positioned along east bay (x = -10.95..-9.65, z = -4.8..+0.4) with full instrument faces on BOTH West & South sides!
	k.bx("blk.p", -10.95, yu, -4.85, -9.62, yu + 0.35, 0.45, 0.02)
	k.bx("slate", -10.88, yu + 0.35, -4.78, -9.68, yu + 3.45, 0.38, 0.015)
	# Heavy beveled brass framing stiles, cornice & control desk ledge
	k.bx("brass", -10.98, yu + 3.42, -4.88, -9.58, yu + 3.60, 0.48, 0.01)
	k.bx("brass", -11.12, yu + 1.05, -4.82, -10.86, yu + 1.18, 0.42, 0.01)
	k.bx("brass", -10.95, yu + 1.05, 0.36, -9.65, yu + 1.18, 0.64, 0.01)
	k.sol_box(-11.12, yu, -4.88, -9.58, yu + 3.6, 0.64)

	# West Main Instrument Face: 6 circular glass-faced brass voltmeters/pressure dials, pilot lamps, copper knife switches & busbars!
	for j in 6:
		var sz := lerpf(-4.25, -0.15, float(j) / 5.0)
		# Brass panel divider strips
		k.bx("brass", -10.92, yu + 1.22, sz - 0.38, -10.87, yu + 3.38, sz - 0.34)
		# Circular brass-bezel glass voltmeter dial (facing -X, explicit front disk + black needle!)
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-10.89, yu + 2.68, sz)))
		k.lathe_z("brass", Vector3.ZERO, 0.24, 0.07, 18)
		k.bx("dial.face", -0.17, -0.17, 0.04, 0.17, 0.17, 0.075, 0.02)
		k.bx("iron.k", -0.014, -0.02, 0.075, 0.014, 0.14, 0.095)  # crisp instrument needle!
		k.ball("brass", Vector3(0.0, 0.0, 0.095), 0.032, 8)
		k.pop()
		# Glowing amber & teal pilot indicator lamps below every dial!
		k.ball("lamp.dyn" if j % 2 == 0 else "lamp.under.amber", Vector3(-10.92, yu + 2.18, sz - 0.10), 0.075, 8)
		k.ball("lamp.under.amber" if j % 2 == 0 else "lamp.dyn", Vector3(-10.92, yu + 2.18, sz + 0.10), 0.075, 8)
		# Twin-pole copper knife switch on white porcelain block (angled handle!)
		k.bx("cal.p", -10.94, yu + 1.42, sz - 0.16, -10.87, yu + 1.88, sz + 0.16, 0.008)
		k.bx("copper", -11.06, yu + 1.50, sz - 0.09, -10.92, yu + 1.82, sz - 0.04)
		k.bx("copper", -11.06, yu + 1.50, sz + 0.04, -10.92, yu + 1.82, sz + 0.09)
		k.bx("lacq.k", -11.12, yu + 1.74, sz - 0.14, -11.04, yu + 1.82, sz + 0.14)
		# Heavy insulated copper riser conduits ascending STRAIGHT UP through the vaulted ceiling into the Rotunda piers!
		k.tube("copper", PackedVector3Array([
			Vector3(-10.35, yu + 3.55, sz), Vector3(-10.35, y_ceil + 0.85, sz)
		]), 0.085, 8)
		k.lathe_at("gilt", Vector2(-10.35, sz), PackedVector2Array([Vector2(0.14, y_ceil - 0.28), Vector2(0.20, y_ceil - 0.10)]), 12)

	# South Front Control Console Face (directly facing the Dynamo camera in Shot 23!!):
	# Large master oil-pressure & main-bus voltmeter dials, twin amber/cyan pilot lamps & master breaker lever!
	for sx_d: float in [-10.52, -10.02]:
		k.lathe_z("brass", Vector3(sx_d, yu + 2.68, 0.39), 0.24, 0.07, 18)
		# Explicit proud ivory dial face + dark graduated ticks & needle facing +Z toward viewer!
		k.bx("dial.face", sx_d - 0.17, yu + 2.51, 0.41, sx_d + 0.17, yu + 2.85, 0.465, 0.025)
		k.bx("iron.k", sx_d - 0.016, yu + 2.66, 0.465, sx_d + 0.016, yu + 2.83, 0.485)
		k.ball("brass", Vector3(sx_d, yu + 2.68, 0.485), 0.032, 8)
		k.ball("lamp.dyn" if sx_d < -10.2 else "lamp.under.amber", Vector3(sx_d, yu + 2.22, 0.42), 0.085, 8)
		# Heavy master knife switch & porcelain block
		k.bx("cal.p", sx_d - 0.15, yu + 1.44, 0.37, sx_d + 0.15, yu + 1.92, 0.44, 0.008)
		k.bx("copper", sx_d - 0.09, yu + 1.54, 0.43, sx_d - 0.04, yu + 1.84, 0.56)
		k.bx("copper", sx_d + 0.04, yu + 1.54, 0.43, sx_d + 0.09, yu + 1.84, 0.56)
		k.bx("lacq.k", sx_d - 0.13, yu + 1.76, 0.54, sx_d + 0.13, yu + 1.84, 0.62)
	# Brass horizontal busbars across the switchboard face
	k.bx("brass", -10.86, yu + 3.12, 0.37, -9.70, yu + 3.20, 0.42)
	k.bx("brass", -10.86, yu + 1.24, 0.37, -9.70, yu + 1.30, 0.42)

	# Heavy twin overhead copper power trunk feeding from both dynamos straight to the Master Switchboard!
	for gz: float in [-4.2, 4.2]:
		k.tube("copper", PackedVector3Array([
			Vector3(-17.2, yu + 3.85, gz), Vector3(-17.2, y_ceil - 0.65, gz),
			Vector3(-10.55, y_ceil - 0.65, gz * 0.45), Vector3(-10.55, yu + 3.55, gz * 0.45)
		]), 0.10, 8, true)

	return flywheels


static func _build_feast_servery_and_spiral_stair(k: Bd) -> void:
	# ROYAL FEAST SERVERY, ICE & WINE VAULT (East Undercroft: x in [+9.4..+22.4], z in [-12.0..+12.0])
	# Plus the SERVANTS' SPIRAL STAIR rising cleanly from Y = +1.05 -> +9.05 -> +17.05 m!
	var yu := Plan.Y_UNDERCROFT
	var yd := Plan.Y_PODIUM
	var y_gal := Plan.Y_GALLERY
	var y_ceil := 6.05

	# Floor & Enclosing Masonry Shell
	k.flat("cal.w", Bd.rect2(9.0, -12.5, 22.5, 12.5), yu, true)
	k.sol_floor(Bd.rect2(9.0, -12.5, 22.5, 12.5), yu, 0.6)
	k.bx("band.fine", 22.2, yu, -12.8, 23.2, y_ceil + 1.2, 12.8)
	k.bx("band.fine", 9.0, yu, 12.0, 23.2, y_ceil + 1.2, 13.0)
	k.bx("band.fine", 16.2, yu, -13.0, 23.2, y_ceil + 1.2, -12.0)
	k.sol_box(22.2, yu, -12.8, 23.2, y_ceil, 12.8)
	k.sol_box(9.0, yu, 12.0, 23.2, y_ceil, 13.0)
	k.sol_box(16.2, yu, -13.0, 23.2, y_ceil, -12.0)

	# RIBBED STONE BARREL-VAULTED CEILING (replaces flat black ceiling slab!) + Warm Hanging Brass Lamps!
	k.push(Transform3D(Basis.IDENTITY, Vector3(15.7, 0.0, 0.0)))
	k.barrel("cal", "round", 6.65, 4.95, -12.5, 12.5, {"n": 16, "press": 0.34, "sg": 1.0})
	k.pop()
	for zz: float in [-11.5, -6.0, 0.0, 6.0, 11.5]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(15.7, 0.0, zz)))
		k.wedge_voussoirs(["cal.p", "blk.p"], 0.0, 4.92, 6.18, 6.68, 0.34, -0.34, 15, 0.0, "gilt", 0, 0.34)
		k.pop()
		k.bx("cal", 21.75, yu, zz - 0.38, 22.25, 4.96, zz + 0.38, 0.015)
		k.bx("gilt", 21.68, 4.86, zz - 0.44, 22.28, 5.00, zz + 0.44)
	for zz: float in [-6.5, 0.0, 6.5]:
		k.tube("brass", PackedVector3Array([Vector3(15.6, y_ceil + 0.85, zz), Vector3(15.6, y_ceil - 1.55, zz)]), 0.024, 6)
		k.lathe_at("brass", Vector2(15.6, zz), PackedVector2Array([Vector2(0.04, y_ceil - 1.50), Vector2(0.24, y_ceil - 1.62), Vector2(0.18, y_ceil - 1.68)]), 14)
		k.ball("lamp.under.amber", Vector3(15.6, y_ceil - 1.88, zz), 0.22, 10, 1.25)

	# ---- LONG WHITE CALACATTA MARBLE FEAST SERVERY SLABS WITH CARVED DRIP-TROUGHS, TRANSLUCENT CRYSTAL ICE & SILVER CLOCHES ----
	var sx_tbl := 15.2
	k.bx("blk.p", sx_tbl - 1.05, yu, -4.6, sx_tbl + 1.05, yu + 0.84, 5.6, 0.015)
	k.bx("gilt", sx_tbl - 1.08, yu + 0.81, -4.63, sx_tbl + 1.08, yu + 0.85, 5.63)
	k.bx("cal.p", sx_tbl - 1.18, yu + 0.84, -4.72, sx_tbl + 1.18, yu + 0.98, 5.72, 0.014)
	k.sol_box(sx_tbl - 1.18, yu, -4.72, sx_tbl + 1.18, yu + 1.0, 5.72)

	# Carved dark-marble drip-troughs holding translucent crystalline blue-white ice blocks, silver cloches & banquet bowls!
	for idx in 5:
		var iz := lerpf(-3.6, 4.4, float(idx) / 4.0)
		# Carved dark-marble drip trough with gilt drainage spout on left half of marble counter
		k.bx("blk.p", sx_tbl - 0.92, yu + 0.98, iz - 0.56, sx_tbl + 0.16, yu + 1.08, iz + 0.56, 0.012)
		k.bx("blk.m", sx_tbl - 0.84, yu + 1.02, iz - 0.48, sx_tbl + 0.08, yu + 1.09, iz + 0.48)
		# Sculpted translucent blue-white glacier ice block (faceted beveled crystal block + smaller chipped ice chunk!)
		k.bx("ice.crystal", sx_tbl - 0.78, yu + 1.06, iz - 0.42, sx_tbl + 0.02, yu + 1.48, iz + 0.36, 0.055)
		k.bx("ice.crystal", sx_tbl - 0.68, yu + 1.46, iz - 0.26, sx_tbl - 0.14, yu + 1.64, iz + 0.22, 0.04)
		# Right half of counter: alternating gleaming polished silver serving cloches & heaped fruit/sweetmeat bowls + copper ewers!
		if idx % 2 == 0:
			# Gleaming silver serving platter + domed silver cloche with spun-gold finial knob!
			k.lathe_at("silver", Vector2(sx_tbl + 0.62, iz), PackedVector2Array([
				Vector2(0.0, yu + 0.98), Vector2(0.42, yu + 0.99), Vector2(0.46, yu + 1.04),
				Vector2(0.36, yu + 1.04), Vector2(0.35, yu + 1.24), Vector2(0.24, yu + 1.38), Vector2(0.0, yu + 1.44)
			]), 20)
			k.ball("gilt", Vector3(sx_tbl + 0.62, yu + 1.48, iz), 0.052, 10)
		else:
			# Tiered gilt & celadon fruit/sweetmeat bowl + tall copper wine flagon!
			k.lathe_at("gilt", Vector2(sx_tbl + 0.62, iz - 0.12), PackedVector2Array([
				Vector2(0.0, yu + 0.98), Vector2(0.16, yu + 1.00), Vector2(0.08, yu + 1.12),
				Vector2(0.34, yu + 1.22), Vector2(0.32, yu + 1.26), Vector2(0.0, yu + 1.16)
			]), 16)
			for fi in 6:
				var fa := TAU * float(fi) / 6.0
				k.ball("fruit.ruby" if fi % 2 == 0 else "fruit.gold", Vector3(sx_tbl + 0.62 + cos(fa) * 0.14, yu + 1.26, iz - 0.12 + sin(fa) * 0.14), 0.06, 8)
			k.ball("fruit.gold", Vector3(sx_tbl + 0.62, yu + 1.33, iz - 0.12), 0.062, 8)
			k.lathe_at("copper", Vector2(sx_tbl + 0.72, iz + 0.36), PackedVector2Array([
				Vector2(0.0, yu + 0.98), Vector2(0.09, yu + 0.99), Vector2(0.14, yu + 1.16),
				Vector2(0.06, yu + 1.32), Vector2(0.08, yu + 1.42), Vector2(0.05, yu + 1.44)
			]), 12)

	# ---- CLEAN DARK WALNUT TIMBER WINE & VESSEL RACKS ALONG EAST WALL (x = 20.4..22.1) ----
	var amph_tc := _amphora_part(k, "terracotta", "tc")
	var amph_tq := _amphora_part(k, "turq.glaze", "tq")
	var ewer_gl := _ewer_part(k)
	for r_idx in 4:
		var rz: float = [-6.8, -2.2, 2.4, 7.0][r_idx]
		# Clean dark walnut uprights, back rail & brass corner brackets (ZERO busy orange tile pattern!)
		k.bx("walnut", 20.4, yu, rz - 1.9, 22.08, yu + 3.65, rz - 1.74, 0.012)
		k.bx("walnut", 20.4, yu, rz + 1.74, 22.08, yu + 3.65, rz + 1.9, 0.012)
		k.bx("walnut", 20.4, yu + 3.55, rz - 1.9, 22.08, yu + 3.72, rz + 1.9, 0.012)
		k.bx("brass", 20.38, yu + 3.68, rz - 1.92, 20.48, yu + 3.74, rz + 1.92)
		for sh_idx in 3:
			var sh_y: float = [0.22, 1.38, 2.52][sh_idx]
			k.bx("walnut", 20.4, yu + sh_y, rz - 1.85, 22.08, yu + sh_y + 0.11, rz + 1.85, 0.01)
			k.bx("brass", 20.38, yu + sh_y + 0.08, rz - 1.85, 20.44, yu + sh_y + 0.12, rz + 1.85)
			for m in 4:
				var az := lerpf(rz - 1.35, rz + 1.35, float(m) / 3.0)
				if sh_idx == 2 and (m + r_idx) % 2 == 0:
					# Stacked gilded feast platters + tall copper/gilt ewer on top shelf!
					for st_p in 3:
						k.lathe_at("gilt" if st_p % 2 == 0 else "silver", Vector2(21.12, az), PackedVector2Array([
							Vector2(0.0, yu + sh_y + 0.11 + float(st_p) * 0.07),
							Vector2(0.32, yu + sh_y + 0.13 + float(st_p) * 0.07),
							Vector2(0.36, yu + sh_y + 0.18 + float(st_p) * 0.07),
							Vector2(0.0, yu + sh_y + 0.15 + float(st_p) * 0.07)
						]), 16)
				elif (m + sh_idx + r_idx) % 3 == 0:
					k.put(amph_tq, Transform3D(Basis(Vector3.UP, float(m) * 1.1), Vector3(21.15, yu + sh_y + 0.11, az)))
				elif (m + sh_idx + r_idx) % 3 == 1:
					k.put(ewer_gl, Transform3D(Basis(Vector3.UP, float(m) * 1.3), Vector3(21.15, yu + sh_y + 0.11, az)))
				else:
					k.put(amph_tc, Transform3D(Basis(Vector3.UP, float(m) * 0.9), Vector3(21.15, yu + sh_y + 0.11, az)))
		k.sol_box(20.4, yu, rz - 1.9, 22.1, yu + 3.7, rz + 1.9)

	# ---- BRASS & IRON FEAST DUMBWAITER HOIST SHAFT (x = 18.8, z = -8.8) ----
	k.bx("iron.k", 17.6, yu, -9.8, 19.6, y_ceil + 0.8, -7.8)
	k.bx("walnut", 17.85, yu + 0.95, -9.55, 19.35, yu + 2.45, -8.05)
	k.tube("brass", PackedVector3Array([Vector3(18.6, yu + 2.45, -8.8), Vector3(18.6, y_ceil + 0.6, -8.8)]), 0.04, 6)
	k.sol_box(17.6, yu, -9.8, 19.6, y_ceil, -7.8)

	# ---- SERVANTS' SPIRAL STAIR LINKING SERVERY (+1.05) -> ROTUNDA (+9.05) -> UPPER GALLERY (+17.05)! ----
	var sc := Plan.POS_SERVANT_STAIR  # (13.6, -11.4)
	var r_s := 1.85
	var r_newel := 0.34
	# Cylindrical stone stair enclosure wall up from +1.05 to +19.5 m with clean door openings at +1.05, +9.05, +17.05
	for i in 16:
		var a0 := TAU * float(i) / 16.0
		var a1 := TAU * float(i + 1) / 16.0
		var am := (a0 + a1) * 0.5
		var p0 := sc + Vector2(cos(a0), sin(a0)) * r_s
		var p1 := sc + Vector2(cos(a1), sin(a1)) * r_s
		var n_out := Vector3(cos(am), 0.0, sin(am))
		# Leave south-east side open at Servery (+1.05..+3.8) and south-west side open into Rotunda (+9.05..+11.6) & Gallery (+17.05..+19.5)
		var is_srv_door := sin(am) > 0.55
		var is_rot_door := cos(am) < -0.45 and sin(am) > -0.2
		var y_bot := yu + (2.8 if is_srv_door else 0.0)
		k.quad("band.fine", Vector3(p0.x, y_bot, p0.y), Vector3(p1.x, y_bot, p1.y), Vector3(p1.x, yd, p1.y), Vector3(p0.x, yd, p0.y), n_out)
		k.quad("band.fine", Vector3(p1.x, y_bot, p1.y), Vector3(p0.x, y_bot, p0.y), Vector3(p0.x, yd, p0.y), Vector3(p1.x, yd, p1.y), -n_out)
		if not is_rot_door:
			k.quad("band.fine", Vector3(p0.x, yd, p0.y), Vector3(p1.x, yd, p1.y), Vector3(p1.x, y_gal + 2.8, p1.y), Vector3(p0.x, y_gal + 2.8, p0.y), n_out)
			k.quad("band.fine", Vector3(p1.x, yd, p1.y), Vector3(p0.x, yd, p0.y), Vector3(p0.x, y_gal + 2.8, p0.y), Vector3(p1.x, y_gal + 2.8, p1.y), -n_out)

	# Central turned marble & brass newel post
	k.tube("cal", PackedVector3Array([Vector3(sc.x, yu, sc.y), Vector3(sc.x, y_gal + 2.8, sc.y)]), r_newel, 12)
	k.sol_cyl(Vector3(sc.x, yu, sc.y), r_newel, y_gal - yu + 2.8)
	# Walkable helical treads rising cleanly 16.0 m (92 treads of 0.174 m rise, 3.5 full turns!)
	k.helix("blk.p", sc, r_newel + 0.02, r_s - 0.06, yu, PI * 0.5, TAU / 24.0, (y_gal - yu) / 92.0, 92, {"thick": 0.14, "nose": "gilt"})
	k.helix_rail("gilt", sc, r_newel + 0.12, yu, PI * 0.5, TAU / 24.0, (y_gal - yu) / 92.0, 0, 92, 0.92, 2, 0.02)


static func _amphora_part(k: Bd, body_key := "terracotta", tag := "tc") -> String:
	var nm := "royal_amphora_%s" % tag
	if k.has_part(nm):
		return nm
	var p := k.bd_piece(nm, 80.0)
	p.lathe(body_key, PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(0.14, 0.02), Vector2(0.25, 0.34),
		Vector2(0.22, 0.62), Vector2(0.09, 0.78), Vector2(0.13, 0.92), Vector2(0.09, 0.95)
	]), 14)
	p.lathe("gilt", PackedVector2Array([Vector2(0.11, 0.88), Vector2(0.14, 0.91), Vector2(0.11, 0.95)]), 14)
	p.lathe("gilt", PackedVector2Array([Vector2(0.23, 0.56), Vector2(0.245, 0.59), Vector2(0.23, 0.62)]), 14)
	return nm


static func _ewer_part(k: Bd) -> String:
	var nm := "royal_ewer_gilt"
	if k.has_part(nm):
		return nm
	var p := k.bd_piece(nm, 80.0)
	p.lathe("copper", PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(0.15, 0.02), Vector2(0.10, 0.14), Vector2(0.23, 0.38),
		Vector2(0.18, 0.58), Vector2(0.07, 0.72), Vector2(0.12, 0.88), Vector2(0.06, 0.92)
	]), 14)
	p.tube("gilt", PackedVector3Array([
		Vector3(0.08, 0.84, 0.0), Vector3(0.24, 0.74, 0.0), Vector3(0.26, 0.46, 0.0), Vector3(0.20, 0.34, 0.0)
	]), 0.022, 6, true)
	p.tube("gilt", PackedVector3Array([
		Vector3(-0.18, 0.44, 0.0), Vector3(-0.30, 0.62, 0.0), Vector3(-0.34, 0.80, 0.0)
	]), [0.036, 0.024, 0.015], 6, true)
	return nm
