extends RefCounted
## ZONE VIII: bonded_smuggler — SUBTERRANEAN CUSTOMS BONDED SPIRITS VAULT (-1.40 m),
## FAIR-MASTER'S TALLY CELLAR & SWĪṬ SIṬRĪM SMUGGLER'S BOATHOUSE (+0.80 m)!
##   - Watertight Basalt Bonded Vault (pher:venue:bonded) directly under Customs Arcade (0.60 m vault slab!):
##     Iron-grated bonded cages holding CLUE #1 (intact scarlet-wax-stamped green-glass plum-brandy flagons),
##     Fair-Master's Tally Desk & Coffer [E], AND Hidden Cask-Chute Lever [E] (CROSS-ZONE LINK #3!)
##   - Greased-Timber Cask-Chute & Seawall Sluice Tunnel (-1.40 -> +0.80 m): chute visibly drops when Link #3 fires!
##   - Reed-Screened Smuggler's Boathouse & Wet Slip (pher:venue:smuggler, +0.80 m over live emerald lake water):
##     Unlit Contraband Longtail Skiff, CLUE #3 (12 re-corked flagons + Forged Brass Counter-Stamp Press [E]!),
##     giant Swīṭ Siṭrīm reed curtain, dry exit east to West Wharf & north up 28-riser West Seawall Stair!
## Bonded Vault straddles x = 0.0 -> floors, ceilings & walls split cleanly at x = 0.0 for airtight N-S cut!

const Parts := preload("res://pher_fairground/pf_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Subterranean Basalt Vault & Tunnel Floors at y = -1.40 m (split cleanly at x = 0.0!)
	# bonded_vault [-14..+14] x [+18..+30] -> split at x = 0.0!
	k.call("bx", "pf.basalt",   Vector3( -7.0, -1.65, 24.0), Vector3(14.0, 0.50, 12.0), true)
	k.call("bx", "pf.basalt",   Vector3(  7.0, -1.65, 24.0), Vector3(14.0, 0.50, 12.0), true)
	# cellar_descent_stair [-20..-14] x [+18..+30] & smuggler_sluice_tunnel [-30..-20] x [+18..+30]
	k.call("bx", "pf.basalt",   Vector3(-17.0, -1.65, 24.0), Vector3( 6.0, 0.50, 12.0), true)
	k.call("bx", "pf.basalt",   Vector3(-25.0, -1.65, 24.0), Vector3(10.0, 0.50, 12.0), true)

	# ---- 2. CUSTOMS BONDED SPIRITS VAULT (pher:venue:bonded) & FAIR-MASTER'S TALLY CELLAR (-1.40 m, h = 3.20 m!)
	k.call("wall", "pf.basalt", Vector3(-14.0, -1.40, 18.0), Vector3(14.0, -1.40, 18.0), 3.20, 0.70, [])
	k.call("wall", "pf.basalt", Vector3(-14.0, -1.40, 30.0), Vector3(14.0, -1.40, 30.0), 3.20, 0.85, [])  # Watertight basalt seawall!
	k.call("wall", "pf.basalt", Vector3( 14.0, -1.40, 18.0), Vector3(14.0, -1.40, 30.0), 3.20, 0.70, [])
	k.call("wall", "pf.basalt", Vector3(-14.0, -1.40, 18.0), Vector3(-14.0, -1.40, 30.0), 3.20, 0.65, [
		{"u": 6.0, "w": 2.4, "y": -0.02, "h": 2.62, "orders": 1, "head": "flat"},
	])
	# Section-cut poché plugs right behind x = -0.07 in north & south Bonded Vault walls!
	k.call("bx", "pf.poche", Vector3(-0.07, 0.20, 18.0), Vector3(0.12, 3.20, 0.62), false)
	k.call("bx", "pf.poche", Vector3(-0.07, 0.20, 30.0), Vector3(0.12, 3.20, 0.72), false)
	# REAL Segmental Basalt Vault Rib Arches (7 bays @ 4 m pitch!), Chamfered Springer Corbels, Barrel Haunches & Seepage Curbs!
	k.call("bx", "pf.basalt", Vector3( -7.0, 1.72, 24.0), Vector3(14.4, 0.18, 12.4), true)
	k.call("bx", "pf.basalt", Vector3(  7.0, 1.72, 24.0), Vector3(14.4, 0.18, 12.4), true)
	# Continuous sloped basalt barrel-vault haunch coves segmented into 2.30 m masonry courses (ZERO stretched UVs!)
	for hz_v: Array in [[18.88, -0.34], [29.12, 0.34]]:
		for hi_x in 12:
			var hcx := -12.65 + float(hi_x) * 2.30
			var hmi := MeshInstance3D.new()
			var hbm := BoxMesh.new(); hbm.size = Vector3(2.30, 0.24, 1.50)
			hmi.mesh = hbm; hmi.position = Vector3(hcx, 1.40, float(hz_v[0])); hmi.rotation.x = float(hz_v[1]); hmi.layers = lmask
			hmi.material_override = mats_ref.call("mat", "pf.basalt") as Material
			z.add_child(hmi)
	# Seven transverse segmented basalt vault rib arches spanning the 12 m vault (x = -12, -8, -4, 0, +4, +8, +12)!
	for rx: float in [-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]:
		k.call("bx", "pf.basalt",   Vector3(rx, -0.30, 18.55), Vector3(0.66, 2.20, 0.62), true)
		k.call("bx", "pf.basalt",   Vector3(rx, -0.30, 29.45), Vector3(0.66, 2.20, 0.62), true)
		k.call("bx", "pf.trav.d",   Vector3(rx,  0.76, 18.70), Vector3(0.76, 0.22, 0.78), false)  # springer impost capital
		k.call("bx", "pf.trav.d",   Vector3(rx,  0.76, 29.30), Vector3(0.76, 0.22, 0.78), false)
		# Five-segment smooth segmental basalt arch rib rising continuously from springers (y=0.78) to crown (y=1.54)!
		for a_seg: Array in [
			[19.72, 1.06, -0.28, 2.18],
			[21.75, 1.42, -0.11, 2.38],
			[24.00, 1.54,  0.00, 2.48],
			[26.25, 1.42,  0.11, 2.38],
			[28.28, 1.06,  0.28, 2.18],
		]:
			var ami := MeshInstance3D.new()
			var abm := BoxMesh.new(); abm.size = Vector3(0.52, 0.34, float(a_seg[3]))
			ami.mesh = abm; ami.position = Vector3(rx, float(a_seg[1]), float(a_seg[0])); ami.rotation.x = float(a_seg[2]); ami.layers = lmask
			ami.material_override = mats_ref.call("mat", "pf.basalt" if rx != 0.0 else "pf.trav.d") as Material
			z.add_child(ami)
	# The vault's shell: a plastered barrel soffit laid on the ribs' backs (the ribs stand 0.29 m proud below it; its crown stays under the wall heads), wall to
	# wall and split at x = 0 for the section cut; its outer courses run into the side walls, so nothing above it shows
	var segs_t: Array = [[19.72, 1.06, -0.28, 2.18], [21.75, 1.42, -0.11, 2.38], [24.00, 1.54, 0.00, 2.48], [26.25, 1.42, 0.11, 2.38], [28.28, 1.06, 0.28, 2.18]]
	for si in segs_t.size():
		var sg_a: Array = segs_t[si]
		var ang := float(sg_a[2])
		var along := Vector2(cos(ang), -sin(ang))            # (z, y) of the rib's long axis
		var upn := Vector2(sin(ang), cos(ang))               # (z, y) of the rib's up axis
		var ctr := Vector2(float(sg_a[0]), float(sg_a[1])) + upn * 0.17
		var sl := float(sg_a[3]) + 0.12
		if si == 0:
			sl += 0.60; ctr -= along * 0.30
		elif si == segs_t.size() - 1:
			sl += 0.60; ctr += along * 0.30
		for sx: float in [-6.95, 6.95]:
			var smi := MeshInstance3D.new()
			var sbm := BoxMesh.new(); sbm.size = Vector3(13.9, 0.10, sl)
			smi.mesh = sbm; smi.position = Vector3(sx, ctr.y, ctr.x); smi.rotation.x = ang; smi.layers = lmask
			smi.material_override = mats_ref.call("mat", "pf.plaster") as Material
			z.add_child(smi)
	# Perimeter stone seepage drainage curbs along north & south vault walls (sunk 2 cm -> 0 coplanar!)
	for cz_v: float in [18.46, 29.54]:
		k.call("bx", "pf.trav.d", Vector3(-7.0, -1.28, cz_v), Vector3(13.6, 0.28, 0.28), false)
		k.call("bx", "pf.trav.d", Vector3( 7.0, -1.28, cz_v), Vector3(13.6, 0.28, 0.28), false)
	# Oiled oak cellar duckboard walkway down the damp basalt center aisle (split cleanly at x = 0.0!)
	k.call("bx", "pf.oak", Vector3(-6.2, -1.385, 24.4), Vector3(12.2, 0.03, 2.20), false)
	k.call("bx", "pf.oak", Vector3( 6.2, -1.385, 24.4), Vector3(12.2, 0.03, 2.20), false)
	# Tightly-Barred Enclosed Iron Bonded Spirits Cages (0.26 m bar spacing + side returns & brass padlocks!) + CLUE #1!
	for cx_v: float in [4.5, 9.8]:
		k.call("bx", "pf.oak", Vector3(cx_v, -0.96, 20.4), Vector3(2.55, 0.88, 1.32), true)
		Parts.brandy_flagon_cluster(k, Vector3(cx_v - 0.56, -0.52, 20.4), 4, false)
		Parts.brandy_flagon_cluster(k, Vector3(cx_v + 0.56, -0.52, 20.4), 4, false)
		# Eleven closely-spaced front iron bars (0.27 m pitch — impossible to squeeze through!) + horizontal tie-bars & padlock!
		for bi in 11:
			k.call("bx", "pf.iron", Vector3(cx_v - 1.38 + float(bi) * 0.276, 0.15, 21.82), Vector3(0.055, 3.05, 0.055), true)
		k.call("bx", "pf.iron",  Vector3(cx_v,  0.85, 21.82), Vector3(2.86, 0.08, 0.08), true)
		k.call("bx", "pf.iron",  Vector3(cx_v, -0.25, 21.82), Vector3(2.86, 0.08, 0.08), true)
		k.call("bx", "pf.brass", Vector3(cx_v + 0.14, -0.18, 21.89), Vector3(0.14, 0.18, 0.08), false)   # heavy brass cage padlock!
		# Enclosed iron side-return bars tying BOTH cage ends flush back into north basalt wall (z = 18.4..21.82)!
		for end_sx: float in [-1.38, 1.38]:
			for sbi in 9:
				k.call("bx", "pf.iron", Vector3(cx_v + end_sx, 0.15, 18.60 + float(sbi) * 0.36), Vector3(0.055, 3.05, 0.055), true)
			k.call("bx", "pf.iron", Vector3(cx_v + end_sx,  0.85, 20.15), Vector3(0.08, 0.08, 3.40), true)
			k.call("bx", "pf.iron", Vector3(cx_v + end_sx, -0.25, 20.15), Vector3(0.08, 0.08, 3.40), true)
	# Stacked sealed oak plum-brandy casks in the west bonded rack (missing 20-cask gap visible beside the chute!)
	for bk_x: float in [-7.2, -5.8, -4.4, -2.6]:
		k.call("cyl", "pf.oak",  Vector3(bk_x, -0.96, 20.2), 0.44, 0.88, 12, true)
		k.call("cyl", "pf.iron", Vector3(bk_x, -0.68, 20.2), 0.46, 0.06, 12, false)
		k.call("cyl", "pf.iron", Vector3(bk_x, -1.24, 20.2), 0.46, 0.06, 12, false)
	# Left-aisle Cradled Oak Brandy Casks on Timber Chocks, Sealed Cargo Crates & Tally Desk Lantern (fills left foreground!)
	for lc_x: float in [-6.8, -5.2, -3.6, -2.0]:
		k.call("bx", "pf.walnut", Vector3(lc_x, -1.26, 28.4), Vector3(0.96, 0.28, 0.92), true)
		var csk := MeshInstance3D.new()
		var ccm := CylinderMesh.new(); ccm.top_radius = 0.40; ccm.bottom_radius = 0.40; ccm.height = 0.92; ccm.radial_segments = 12
		csk.mesh = ccm; csk.position = Vector3(lc_x, -0.78, 28.4); csk.rotation.x = PI * 0.5; csk.layers = lmask
		csk.material_override = mats_ref.call("mat", "pf.oak") as Material
		z.add_child(csk)
		for hz_c: float in [-0.26, 0.26]:
			var hmi := MeshInstance3D.new()
			var hcm := CylinderMesh.new(); hcm.top_radius = 0.42; hcm.bottom_radius = 0.42; hcm.height = 0.06; hcm.radial_segments = 12
			hmi.mesh = hcm; hmi.position = Vector3(lc_x, -0.78, 28.4 + hz_c); hmi.rotation.x = PI * 0.5; hmi.layers = lmask
			hmi.material_override = mats_ref.call("mat", "pf.iron") as Material
			z.add_child(hmi)
	Parts.stacked_barrels_and_crates(k, Vector3(-0.6, -1.40, 27.6), "pf.wax.red")
	# Fair-Master's Tally Desk + Brass Desk Lantern + Sealed Ledger Coffer [E] + Calligraphic Excise Plaque!
	Parts.writing_desk(k, Vector3(2.5, -1.40, 27.6), 2.80)
	k.call("cyl", "pf.brass",     Vector3(3.4, -0.50, 27.6), 0.11, 0.10, 10, false)
	k.call("cyl", "pf.glow.fire", Vector3(3.4, -0.34, 27.6), 0.08, 0.20, 10, false)
	k.call("cyl", "pf.brass",     Vector3(3.4, -0.22, 27.6), 0.12, 0.06, 10, false)
	Parts.archival_chest(k, Vector3(6.2, -1.40, 27.8), "pf.walnut", "pf.iron")
	Parts.xanadu_sign(z, Vector3(2.5, 0.65, 29.50), Vector3(0, 180, 0), "BONDED_VAULT", "QUEUE_3_TALLY", lmask, Color(0.28, 0.08, 0.08), 2.20, 0.66)

	# Concealed Cask-Chute Iron Bolt, Lever [E] & Clearly Legible Timber Skid-Rails Feeding West Wall Chute Hatch!
	k.call("bx", "pf.basalt.d", Vector3(-11.2, -0.78, 28.4), Vector3(1.20, 1.24, 0.84), true)
	k.call("bx", "pf.iron",     Vector3(-11.2, -0.10, 28.4), Vector3(0.92, 0.16, 0.64), false)
	# Iron-framed wall cask-chute hatch & greased oak loading skid-trough on west basalt wall (x = -13.6.. -9.6, z = 26.2!)
	k.call("bx", "pf.iron",   Vector3(-13.56, -0.25, 26.2), Vector3(0.18, 1.48, 1.56), false)
	k.call("bx", "pf.walnut", Vector3(-13.52, -0.25, 26.2), Vector3(0.12, 1.24, 1.32), false)
	for sr_z: float in [25.76, 26.64]:
		k.call("bx", "pf.cedar", Vector3(-11.4, -1.24, sr_z), Vector3(4.10, 0.16, 0.16), false)
	k.call("cyl", "pf.oak",  Vector3(-12.2, -0.78, 26.2), 0.38, 0.84, 12, true)
	k.call("cyl", "pf.iron", Vector3(-12.2, -0.52, 26.2), 0.40, 0.06, 12, false)
	var chute_lever := Node3D.new()
	chute_lever.position = Vector3(-11.2, -0.02, 28.4)
	z.add_child(chute_lever)
	var cl_mi := MeshInstance3D.new()
	var cl_cm := CylinderMesh.new(); cl_cm.top_radius = 0.036; cl_cm.bottom_radius = 0.044; cl_cm.height = 0.84; cl_cm.radial_segments = 10
	cl_mi.mesh = cl_cm; cl_mi.position = Vector3(0, 0.40, 0); cl_mi.layers = lmask
	cl_mi.material_override = mats_ref.call("mat", "pf.iron") as Material
	chute_lever.add_child(cl_mi)
	var cb_mi := MeshInstance3D.new()
	var cb_sm := SphereMesh.new(); cb_sm.radius = 0.09; cb_sm.height = 0.18; cb_sm.radial_segments = 10; cb_sm.rings = 6
	cb_mi.mesh = cb_sm; cb_mi.position = Vector3(0, 0.84, 0); cb_mi.layers = lmask
	cb_mi.material_override = mats_ref.call("mat", "pf.wax.red") as Material
	chute_lever.add_child(cb_mi)

	# ---- 3. Customs Cellar 24-Riser Basalt Descent Stairwell (X[-20..-14], Z[+18..+30], +2.40 -> -1.40 m!)
	k.call("wall", "pf.basalt", Vector3(-20.0, -1.40, 18.0), Vector3(-14.0, -1.40, 18.0), 7.60, 0.65, [])
	k.call("wall", "pf.basalt", Vector3(-20.0, -1.40, 30.0), Vector3(-14.0, -1.40, 30.0), 7.60, 0.65, [])
	k.call("wall", "pf.basalt", Vector3(-20.0, -1.40, 18.0), Vector3(-20.0, -1.40, 30.0), 3.80, 0.60, [
		{"u": 6.0, "w": 2.4, "y": -0.02, "h": 2.62, "orders": 1, "head": "flat"},
	])
	# Solid basalt collar bridging gap between -1.40..+2.40 wall and +2.40 customs_arcade wall at x = -14.0 (0 backs!)
	k.call("bx", "pf.basalt",    Vector3(-14.0, 2.05, 24.0), Vector3(0.68, 0.68, 11.8), true)
	k.call("bx", "pf.walnut",    Vector3(-17.0, 6.38, 24.0), Vector3(6.6, 0.36, 12.6), true)
	k.call("bx", "pf.roof.tile", Vector3(-17.0, 6.72, 24.0), Vector3(5.8, 0.28, 11.8), false)
	# Upper landing at +2.40 m bridging Customs Arcade (x=-14) <-> Fair Warehouse (x=-20) along z = 23.0..25.8!
	k.call("bx", "pf.basalt", Vector3(-17.0, 2.26, 24.4), Vector3(6.2, 0.28, 2.8), true)
	k.call("bx", "pf.basalt.d", Vector3(-17.0, 0.35, 25.8), Vector3(0.50, 3.60, 0.50), true)
	# Flight 1 (+2.40 -> +0.50 m, 12 risers, z = 23.1 -> 19.2 at x = -15.5)
	k.call("stair_flight", "pf.basalt", Vector3(-15.5, 2.40, 23.1), Vector3(-15.5, 0.50, 19.2), 2.1, 12)
	# Mid-landing at +0.50 m (z = 18.2..19.7)
	k.call("bx", "pf.basalt", Vector3(-17.0, 0.36, 18.9), Vector3(5.6, 0.28, 1.6), true)
	k.call("bx", "pf.basalt.d", Vector3(-17.0, -0.55, 18.6), Vector3(0.50, 1.65, 0.50), true)
	# Flight 2 (+0.50 -> -1.42 m, 12 risers, z = 19.6 -> 23.4 at x = -18.4; sinks 2 cm into floor -> 0 coplanar!)
	k.call("stair_flight", "pf.basalt", Vector3(-18.4, 0.50, 19.6), Vector3(-18.4, -1.42, 23.4), 2.1, 12)

	# ---- 4. Greased-Timber Cask-Chute & Seawall Sluice Tunnel (X[-30..-20], Z[+18..+30], -1.40 -> +0.80 m!)
	k.call("wall", "pf.basalt", Vector3(-30.0, -1.40, 18.0), Vector3(-20.0, -1.40, 18.0), 3.20, 0.65, [])
	k.call("wall", "pf.basalt", Vector3(-30.0, -1.40, 30.0), Vector3(-20.0, -1.40, 30.0), 3.20, 0.70, [])
	k.call("wall", "pf.basalt", Vector3(-30.0, -1.40, 18.0), Vector3(-30.0, -1.40, 30.0), 3.20, 0.65, [
		{"u": 9.0, "w": 2.6, "y": 2.18, "h": 2.82, "orders": 1, "head": "flat"},  # opens at +0.80 m into Smuggler Cove!
	])
	k.call("bx", "pf.basalt.d", Vector3(-25.0, 1.72, 24.0), Vector3(10.4, 0.18, 12.4), true)
	# 14-Riser Stone Stair rising -1.40 -> +0.80 m along z = 27.0 (x = -23.4 -> -30.18) crossing into Smuggler Cove!
	k.call("stair_flight", "pf.basalt", Vector3(-23.4, -1.40, 27.0), Vector3(-30.18, 0.80, 27.0), 2.50, 14)
	k.call("bx", "pf.basalt", Vector3(-29.7, -0.30, 27.0), Vector3(1.10, 2.20, 2.70), true)
	# Animated Greased-Timber Cask Chute (drops smoothly from stowed position when Cross-Zone Link #3 fires!)
	var chute_piv := Node3D.new()
	chute_piv.position = Vector3(-21.2, 0.75, 21.2)
	z.add_child(chute_piv)
	var ch_mi := MeshInstance3D.new()
	var ch_bm := BoxMesh.new(); ch_bm.size = Vector3(6.8, 0.18, 1.05)
	ch_mi.mesh = ch_bm; ch_mi.position = Vector3(-3.2, 0.0, 0.0); ch_mi.layers = lmask
	ch_mi.material_override = mats_ref.call("mat", "pf.cedar") as Material
	chute_piv.add_child(ch_mi)
	var cask_mi := MeshInstance3D.new()
	var cask_cm := CylinderMesh.new(); cask_cm.top_radius = 0.34; cask_cm.bottom_radius = 0.34; cask_cm.height = 0.74; cask_cm.radial_segments = 12
	cask_mi.mesh = cask_cm; cask_mi.position = Vector3(-4.2, 0.44, 0.0); cask_mi.rotation.x = PI * 0.5; cask_mi.layers = lmask
	cask_mi.material_override = mats_ref.call("mat", "pf.oak") as Material
	chute_piv.add_child(cask_mi)
	z.set_meta("chute_rig", {"lever": chute_lever, "chute": chute_piv})

	# ---- 5. SWĪṬ SIṬRĪM REED-SCREENED SMUGGLER'S BOATHOUSE (pher:venue:smuggler, X[-46..-30], Z[+24..+44], y = +0.80 m!)
	# Dry stone quay deck on East & North sides wrapping a DARK DUSK-REFLECTIVE WET-SLIP (X[-45..-36], Z[+29..+43], water at y = 0.0 m!)
	k.call("bx", "pf.basalt", Vector3(-33.0, 0.55, 34.0), Vector3( 6.0, 0.50, 20.0), true)  # East dry slipway deck
	k.call("bx", "pf.basalt", Vector3(-41.0, 0.55, 26.5), Vector3(10.0, 0.50,  5.0), true)  # North dry landing deck
	# Deep Reflective Dusk Cave Water matching the dark lake outside the arch (ZERO pastel cyan glow!)
	k.call("bx", "pf.water.cove", Vector3(-41.0, -1.08, 36.5), Vector3(10.0, 2.20, 15.0), false)
	# Vaulted Damp Basalt Seawall Boathouse Arches enclosing the Cove (west wall plunges into water y=-0.20 -> 0 holes!)
	k.call("wall", "pf.basalt", Vector3(-46.0, -0.20, 24.0), Vector3(-46.0, -0.20, 44.0), 6.20, 0.75, [])
	k.call("wall", "pf.basalt", Vector3(-46.0, 0.80, 44.0), Vector3(-30.0, 0.80, 44.0), 5.20, 0.85, [
		{"u": 5.5, "w": 5.6, "y": -0.82, "h": 4.40, "orders": 1, "head": "point"},  # Tall wet boat arch to lake!
	])
	# Deep 0.90 m dressed basalt arch barrel surround & piers framing the south water-gate (eliminates paper-thin cutout look!)
	for sgx: float in [-43.55, -37.45]:
		k.call("bx", "pf.trav.d", Vector3(sgx, 2.50, 43.75), Vector3(0.62, 4.60, 0.96), true)
	k.call("bx", "pf.trav.d", Vector3(-40.50, 4.78, 43.75), Vector3(6.70, 0.44, 0.98), false)
	# Four heavy tarred-walnut ceiling beams, longitudinal purlins & basalt wall corbels/corner piers framing the 16 x 20 m cove!
	for cbz_s: float in [26.8, 31.4, 36.0, 40.6]:
		k.call("bx", "pf.walnut", Vector3(-38.0, 5.74, cbz_s), Vector3(15.4, 0.42, 0.38), false)
		k.call("bx", "pf.trav.d", Vector3(-45.28, 5.30, cbz_s), Vector3(0.76, 0.48, 0.48), false)
		k.call("bx", "pf.trav.d", Vector3(-30.72, 5.30, cbz_s), Vector3(0.76, 0.48, 0.48), false)
		k.call("bx", "pf.basalt", Vector3(-45.44, 3.00, cbz_s), Vector3(0.46, 4.60, 0.54), false)
		k.call("bx", "pf.basalt", Vector3(-30.56, 3.00, cbz_s), Vector3(0.46, 4.60, 0.54), false)
	for cpx_s: float in [-41.8, -34.2]:
		k.call("bx", "pf.walnut", Vector3(cpx_s, 5.92, 34.0), Vector3(0.24, 0.20, 19.2), false)
	# Visible Greased-Timber Cask-Chute Discharge Trough, Wall Hatch & Forged Iron Counterweight Pulley emerging from east wall!
	k.call("bx", "pf.iron",      Vector3(-30.38, 2.38, 30.1), Vector3(0.18, 1.32, 1.46), false)   # iron chute discharge portal
	k.call("bx", "pf.lacquer.b", Vector3(-30.44, 2.38, 30.1), Vector3(0.14, 1.06, 1.18), false)
	var dis_ch := MeshInstance3D.new()
	var dis_bm := BoxMesh.new(); dis_bm.size = Vector3(2.45, 0.16, 0.94)
	dis_ch.mesh = dis_bm; dis_ch.position = Vector3(-31.42, 1.72, 30.1); dis_ch.rotation.z = 0.46; dis_ch.layers = lmask
	dis_ch.material_override = mats_ref.call("mat", "pf.cedar") as Material
	z.add_child(dis_ch)
	for rail_z: float in [29.66, 30.54]:
		var dr_mi := MeshInstance3D.new()
		var dr_bm := BoxMesh.new(); dr_bm.size = Vector3(2.45, 0.26, 0.10)
		dr_mi.mesh = dr_bm; dr_mi.position = Vector3(-31.42, 1.88, rail_z); dr_mi.rotation.z = 0.46; dr_mi.layers = lmask
		dr_mi.material_override = mats_ref.call("mat", "pf.walnut") as Material
		z.add_child(dr_mi)
	# Iron pulley bracket & hanging counterweight block above chute discharge!
	k.call("bx",  "pf.iron", Vector3(-31.22, 3.62, 30.1), Vector3(1.86, 0.12, 0.12), false)
	k.call("bx",  "pf.iron", Vector3(-30.37, 3.30, 30.1), Vector3(0.06, 0.92, 0.34), false)   # wall plate bolted to the basalt
	var skb: RefCounted = k.get("k")
	skb.call("push", Transform3D(Basis(Vector3(0, 0, 1), -0.62), Vector3(-30.88, 3.22, 30.1)))
	skb.call("bx", "pf.iron", -0.58, -0.04, -0.045, 0.58, 0.04, 0.045)   # diagonal knee brace
	skb.call("pop")
	k.call("cyl", "pf.brass",Vector3(-31.8, 3.44, 30.1), 0.18, 0.10, 12, false)
	k.call("cyl", "pf.reed", Vector3(-31.8, 2.68, 30.1), 0.025, 1.38, 6, false)
	k.call("cyl", "pf.iron", Vector3(-31.8, 1.96, 30.1), 0.14, 0.28, 10, false)
	# the bracket's tip and the chute's low end carried on a timber gallows standing on the deck
	for gpz: float in [29.36, 30.84]:
		k.call("bx", "pf.walnut", Vector3(-32.05, 2.17, gpz), Vector3(0.16, 2.50, 0.16), true)
		k.call("bx", "pf.trav.d", Vector3(-32.05, 0.86, gpz), Vector3(0.30, 0.12, 0.30), false)
	k.call("bx", "pf.walnut", Vector3(-32.05, 3.49, 30.1), Vector3(0.20, 0.14, 1.84), false)    # head beam under the bracket tip
	k.call("bx", "pf.walnut", Vector3(-32.05, 1.24, 30.1), Vector3(0.12, 0.14, 1.48), false)    # cross-rail under the chute's low end
	(k.get("k") as RefCounted).call("sol_box", -32.13, 0.80, 29.28, -30.30, 3.40, 30.92)        # the chute bay is not floor
	# Sleek low dressed-stone mooring curb (0.38 m high -> WalkAudit leaks=0 while revealing the ENTIRE sculpted wooden skiff & water!)
	k.call("bx", "pf.trav.d", Vector3(-36.1, 0.99, 36.4), Vector3(0.32, 0.38, 14.8), true)
	k.call("bx", "pf.trav.d", Vector3(-41.0, 0.99, 29.1), Vector3(10.0, 0.38, 0.32), true)
	for mbz: float in [29.4, 34.4, 39.4, 43.2]:
		k.call("cyl", "pf.walnut", Vector3(-36.1, 1.38, mbz), 0.14, 0.42, 10, true)
		k.call("cyl", "pf.brass",  Vector3(-36.1, 1.62, mbz), 0.16, 0.06, 10, false)
		k.call("cyl", "pf.iron",      Vector3(-36.1, 1.70, mbz), 0.035, 0.10, 6, false)
		k.call("cyl", "pf.glow.fire", Vector3(-36.1, 1.85, mbz), 0.075, 0.20, 8, false)   # tallow mooring lantern
		k.call("cyl", "pf.iron",      Vector3(-36.1, 1.98, mbz), 0.10, 0.04, 8, false)
	k.call("bx", "pf.water.lit", Vector3(-41.05, 0.026, 36.45), Vector3(9.5, 0.004, 14.3), false)   # lamp-lit skin of the slip water
	for gl_i in 9:   # lamp glints riding on the slip water (3 mm proud, small)
		var gx := -44.2 + float(gl_i % 3) * 3.0 + 0.6 * float(gl_i / 3)
		var gz := 31.0 + float(gl_i / 3) * 4.2 + 0.5 * float(gl_i % 2)
		k.call("bx", "pf.glow.water", Vector3(gx, 0.036, gz), Vector3(1.2 - 0.25 * float(gl_i % 2), 0.004, 0.10), false)
	# East wall of Smuggler Cove connecting to West Wharf Walk (z = 39.0) & Sluice Tunnel (z = 27.0)
	k.call("wall", "pf.basalt", Vector3(-30.0, 0.80, 24.0), Vector3(-30.0, 0.80, 44.0), 5.20, 0.65, [
		{"u":  3.0, "w": 2.6, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},   # from smuggler_sluice_tunnel
		{"u": 15.0, "w": 3.2, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},  # to west_wharf_walk!
	])
	# North wall opening onto West Seawall Backstage Stair (x = -38.0, z = 24.0)
	k.call("wall", "pf.basalt", Vector3(-46.0, 0.80, 24.0), Vector3(-30.0, 0.80, 24.0), 8.60, 0.65, [
		{"u": 8.0, "w": 2.6, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Timber-and-basalt boathouse vault roof (solid airtight ceiling!)
	k.call("bx", "pf.walnut",    Vector3(-38.0, 6.18, 34.0), Vector3(16.8, 0.36, 20.8), true)
	k.call("bx", "pf.roof.tile", Vector3(-38.0, 6.52, 34.0), Vector3(15.6, 0.28, 19.6), false)
	# Sculpted Curved Ribbed Wooden Smuggler's Longtail Skiff floating on dark reflective water + Organically Splayed Swīṭ Siṭrīm Reeds!
	Parts.smuggler_skiff(z, Vector3(-40.2, 0.14, 36.4), 86.0, lmask, mats_ref)
	for rx_r: float in [-44.2, -42.0, -39.6, -37.4, -35.0]:
		Parts.reed_clump(k, Vector3(rx_r, 0.0, 45.4), 1.38, z, lmask, mats_ref)
	# CLUE #3 ("One Object Met Three Times"): 12 Freshly Re-Corked Green-Glass Flagons + Forged Brass Counter-Stamp Press [E]!
	Parts.writing_desk(k, Vector3(-33.4, 0.80, 32.8), 2.80)
	Parts.brandy_flagon_cluster(k, Vector3(-34.1, 1.64, 32.8), 6, false)
	Parts.brandy_flagon_cluster(k, Vector3(-32.8, 1.64, 32.8), 6, false)
	k.call("cyl", "pf.brass",   Vector3(-33.4, 1.82, 32.5), 0.16, 0.34, 12, false)
	k.call("cyl", "pf.wax.red", Vector3(-33.4, 1.66, 33.0), 0.12, 0.08, 10, false)
	Parts.archival_chest(k, Vector3(-33.0, 0.80, 36.4), "pf.lacquer.b", "pf.brass")
	# Contraband oak brandy casks cleanly clear of cask-chute counterweight pulley & loading rollers beside the wet slip!
	for cbz: float in [31.6, 34.8]:
		k.call("cyl", "pf.oak",  Vector3(-31.3, 1.24, cbz), 0.42, 0.88, 12, true)
		k.call("cyl", "pf.iron", Vector3(-31.3, 1.52, cbz), 0.44, 0.06, 12, false)

	# ---- 6. Enclosed West Seawall 28-Riser Backstage Basalt Stair (X[-46..-30], Z[+20..+24], +0.80 -> +5.20 m!)
	# Roofed coastal basalt stair gallery -> 0 LookAudit holes & 0 backs!
	k.call("bx", "pf.basalt", Vector3(-38.0, 0.55, 22.0), Vector3(16.0, 0.50, 4.0), true)
	k.call("wall", "pf.basalt", Vector3(-46.0, 0.80, 20.0), Vector3(-46.0, 0.80, 24.0), 8.60, 0.65, [])
	k.call("wall", "pf.basalt", Vector3(-30.0, 0.80, 20.0), Vector3(-30.0, 0.80, 24.0), 8.60, 0.65, [])
	k.call("wall", "pf.basalt", Vector3(-46.0, 0.80, 20.0), Vector3(-30.0, 0.80, 20.0), 4.40, 0.65, [])  # lower retaining wall up to +5.20 m!
	k.call("bx", "pf.walnut",    Vector3(-38.0, 9.52, 22.0), Vector3(16.8, 0.32, 4.6), true)
	k.call("bx", "pf.roof.tile", Vector3(-38.0, 9.80, 22.0), Vector3(15.8, 0.24, 3.8), false)
	# Flight 1 (+0.80 -> +3.00 m, 14 risers, x = -39.0 -> -44.2 at z = 22.8)
	k.call("stair_flight", "pf.basalt", Vector3(-39.0, 0.80, 22.8), Vector3(-44.2, 3.00, 22.8), 1.80, 14)
	k.call("bx", "pf.basalt", Vector3(-44.8, 2.86, 22.0), Vector3(1.80, 0.28, 3.40), true)
	k.call("bx", "pf.basalt.d", Vector3(-44.8, 1.80, 22.0), Vector3(0.55, 1.95, 0.55), true)
	# Flight 2 (+3.00 -> +5.20 m, 14 risers, x = -44.0 -> -38.8 at z = 21.1) landing smoothly across z = 20.0!
	k.call("stair_flight", "pf.basalt", Vector3(-44.0, 3.00, 21.1), Vector3(-38.8, 5.20, 21.1), 1.80, 14)
	k.call("bx", "pf.basalt", Vector3(-38.0, 4.95, 20.9), Vector3(3.00, 0.50, 2.20), true)
	k.call("bx", "pf.basalt.d", Vector3(-38.0, 2.80, 21.0), Vector3(0.65, 3.90, 0.65), true)

	# ---- 7. Damp Tallow Lantern & Moody Twilight-Teal Water-Bounce Cove Lighting (3 lights within budget!)
	Parts.hanging_lamp(z, Vector3( 0.0, 0.85, 24.0), 1.62, "pf.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3( 6.8, 0.85, 23.0), 1.62, "pf.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(-24.5, 0.85, 24.0), 1.62, "pf.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(-33.8, 3.85, 33.4), 5.95, "pf.glow.fire", "iron")
	z.call("lamp", Vector3(  3.6, 1.24, 24.4), Color(1.00, 0.72, 0.34), 12.8, 28.0, true)
	z.call("lamp", Vector3(-33.8, 3.60, 33.4), Color(1.00, 0.74, 0.34),  9.6, 20.0, true)
	z.call("lamp", Vector3(-40.6, 1.50, 34.5), Color(0.56, 0.80, 0.90),  7.4, 15.0, false)

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "bonded_ledger", Vector3(2.5, -0.35, 27.4), "Inspect the Fair-Master's Bonded Spirits Tally Desk", func() -> void:
		host.call("action_bonded_ledger")
	, "loot")
	z.call("u", "cask_chute_lever", Vector3(-11.2, -0.25, 27.8), "Slide the Concealed Iron Bolt & Drop the Cask Chute", func() -> void:
		host.call("action_drop_cask_chute")
	)
	z.call("u", "smuggler_stamp", Vector3(-33.4, 1.90, 32.8), "Uncover the Forged Brass Counter-Stamp Press & Skiff Cargo", func() -> void:
		host.call("action_smuggler_stamp")
	, "loot")
