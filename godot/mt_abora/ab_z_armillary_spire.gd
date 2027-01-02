extends RefCounted
## ZONE VI: ab_armillary_spire — STATION-WATCH ARMILLARY & EPHEMERIS SPIRE (y = +5.6 m)!
## Crowning Mt. Abora's volcanic caldera crest directly above the -2.4 m Prayer-Wheel Tunnel:
##   - Twin Curved Basalt Crest Ascent Stairs (0.0 -> +5.6 m, 36 risers @ 15.56 cm)
##   - Reassuring 1.30 m solid basalt & hammered-brass safety parapets guarding the +5.6 m summit deck!
##   - Live Station-Watch Brass Armillary w/ Glazier Moonglass Vanes (Gadget #12; Cross-Zone Link #1!)
##   - 4 Corner Glazier Moonglass Prism Relay Pylons w/ delicate brass lattice muntins!
##   - Wind-Hooded History Monk Ephemeris Loggia housing Ephemeris Desk & 8th Calibration Vane (Gadget #13!)
##   - 360-deg Horizon Sighting Alidade (Gadget #14)
## Split cleanly across x = 0.0 for iconic Shot 19 N-S Meridian Caldera-Lip Section Cut!

const Parts := preload("res://mt_abora/ab_parts.gd")


static func _build_crest_stair(k: RefCounted, side: float) -> void:
	var x_in := side * 18.0
	var x_out := side * 24.0
	var x_mid := side * 21.0
	var x_f1 := x_in + side * 4.35
	var x_f2 := x_in + side * 1.65

	# Ground entry floor (y = 0.0) + solid bedrock poché (-16.0..-0.46 m)
	k.call("bx", "ab.andesite", Vector3(x_mid, -0.25, -24.0), Vector3(6.0, 0.50, 16.0), true)
	k.call("bx", "ab.poche",    Vector3(x_mid, -8.23, -24.0), Vector3(5.80, 15.54, 15.80), false)

	k.call("wall", "ab.andesite", Vector3(minf(x_in, x_out), 0.0, -16.0), Vector3(maxf(x_in, x_out), 0.0, -16.0), 6.9, 0.65, [
		{"u": 3.0, "w": 3.0, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.andesite", Vector3(x_out, 0.0, -32.0), Vector3(x_out, 0.0, -16.0), 6.9, 0.65, [
		{"u": 6.0, "w": 2.8, "y": 4.0, "h": 1.8, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.andesite", Vector3(minf(x_in, x_out), 0.0, -32.0), Vector3(maxf(x_in, x_out), 0.0, -32.0), 6.9, 0.65, [
		{"u": 3.0, "w": 2.6, "y": 4.0, "h": 1.8, "orders": 1, "head": "point"},
	])
	k.call("stair_flight", "ab.sand", Vector3(x_f1, 0.00, -19.20), Vector3(x_f1, 2.80, -24.80), 2.20, 18)
	k.call("bx", "ab.andesite", Vector3(x_mid, 2.62, -28.20), Vector3(5.40, 0.36, 6.80), true)
	k.call("bx", "ab.basalt.d", Vector3(x_f1,  1.24, -29.80), Vector3(0.76, 2.48, 0.76), true)
	k.call("bx", "ab.basalt.d", Vector3(x_f2,  1.24, -29.80), Vector3(0.76, 2.48, 0.76), true)
	k.call("bx", "ab.basalt.d", Vector3(x_f1,  1.24, -25.40), Vector3(0.76, 2.48, 0.76), true)
	k.call("stair_flight", "ab.sand", Vector3(x_f2, 2.80, -27.80), Vector3(x_f2, 5.60, -22.20), 2.20, 18)
	k.call("bx", "ab.andesite", Vector3(x_f2, 5.42, -19.40), Vector3(2.80, 0.36, 5.60), true)
	k.call("bx", "ab.basalt.d", Vector3(x_f2, 2.66, -21.80), Vector3(0.68, 5.32, 0.68), true)
	k.call("bx", "ab.basalt.d", Vector3(x_in + side * 3.00, 4.10, -22.00), Vector3(0.26, 4.40, 5.80), true)
	k.call("bx", "ab.tuff",     Vector3(x_in + side * 3.00, 6.34, -22.00), Vector3(0.32, 0.10, 5.86), false)


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Twin Basalt Crest Ascent Stairs (West X[-24..-18] & East X[+18..+24], 0.0 -> +5.60 m!)
	_build_crest_stair(k, -1.0)
	_build_crest_stair(k,  1.0)

	# ---- 2. Open-Sky +5.60 m Station-Watch Armillary Deck (X[-18..+18], Z[-28..-16], split cleanly at x = 0.0!)
	k.call("bx", "ab.andesite", Vector3(-9.0, 5.46, -22.0), Vector3(18.0, 0.28, 12.0), true)
	k.call("bx", "ab.andesite", Vector3( 9.0, 5.46, -22.0), Vector3(18.0, 0.28, 12.0), true)
	k.call("bx", "ab.andesite", Vector3(-7.0, 5.46, -30.0), Vector3(14.0, 0.28,  4.0), true)
	k.call("bx", "ab.andesite", Vector3( 7.0, 5.46, -30.0), Vector3(14.0, 0.28,  4.0), true)
	k.call("bx", "ab.poche",    Vector3(-0.06, 5.46, -24.0), Vector3(0.24, 0.22, 15.8), false)
	k.call("cyl", "ab.trav",  Vector3(0.0, 5.622, -22.0), 4.60, 0.024, 24, false)
	k.call("cyl", "ab.brass", Vector3(0.0, 5.628, -22.0), 4.72, 0.018, 24, false)

	# ---- 3. REASSURING 1.30 m (+0.08 m coping = 1.38 m) SAFETY PARAPETS AROUND THE +5.60 m SUMMIT SPIRE!
	k.call("bx", "ab.basalt.d", Vector3(-9.0, 6.25, -16.26), Vector3(18.0, 1.30, 0.54), true)
	k.call("bx", "ab.basalt.d", Vector3( 9.0, 6.25, -16.26), Vector3(18.0, 1.30, 0.54), true)
	k.call("bx", "ab.brass",    Vector3(-9.0, 6.94, -16.26), Vector3(18.0, 0.08, 0.60), false)
	k.call("bx", "ab.brass",    Vector3( 9.0, 6.94, -16.26), Vector3(18.0, 0.08, 0.60), false)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.basalt.d", Vector3(sx * 17.74, 6.25, -25.4), Vector3(0.54, 1.30, 5.2), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 17.74, 6.94, -25.4), Vector3(0.60, 0.08, 5.26), false)
		k.call("bx", "ab.basalt.d", Vector3(sx * 16.00, 6.25, -27.74), Vector3(3.60, 1.30, 0.54), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 16.00, 6.94, -27.74), Vector3(3.66, 0.08, 0.60), false)
	# North Ephemeris Loggia Crater-Overlook Parapet (1.30 m tall, split cleanly at x = 0.0!)
	k.call("bx", "ab.basalt.d", Vector3(-7.0, 6.25, -31.74), Vector3(14.0, 1.30, 0.54), true)
	k.call("bx", "ab.basalt.d", Vector3( 7.0, 6.25, -31.74), Vector3(14.0, 1.30, 0.54), true)
	k.call("bx", "ab.brass",    Vector3(-7.0, 6.94, -31.74), Vector3(14.0, 0.08, 0.60), false)
	k.call("bx", "ab.brass",    Vector3( 7.0, 6.94, -31.74), Vector3(14.0, 0.08, 0.60), false)

	# ---- 4. WIND-HOODED HISTORY MONK EPHEMERIS LOGGIA (X[-14..+14], Z[-32..-28], y = +5.6..+9.8 m!)
	k.call("wall", "ab.andesite", Vector3(-14.0, 5.6, -32.0), Vector3(-14.0, 5.6, -28.0), 4.0, 0.55, [])
	k.call("wall", "ab.andesite", Vector3( 14.0, 5.6, -32.0), Vector3( 14.0, 5.6, -28.0), 4.0, 0.55, [])
	for px: float in [-13.6, -8.5, -2.8, 2.8, 8.5, 13.6]:
		k.call("bx", "ab.basalt.d", Vector3(px, 7.60, -28.15), Vector3(0.54, 4.00, 0.54), true)
		k.call("bx", "ab.tuff",     Vector3(px, 9.38, -28.15), Vector3(0.68, 0.22, 0.68), false)
		k.call("bx", "ab.basalt.d", Vector3(px, 7.60, -31.65), Vector3(0.54, 4.00, 0.54), true)
		k.call("bx", "ab.tuff",     Vector3(px, 9.38, -31.65), Vector3(0.68, 0.22, 0.68), false)
		k.call("bx", "ab.tuff",     Vector3(px, 9.52, -29.90), Vector3(0.46, 0.24, 4.00), false)
		k.call("cyl","ab.gilt",     Vector3(px, 10.22, -28.15), 0.12, 0.42, 10, false)
	k.call("bx", "ab.walnut",   Vector3(-7.2, 9.74, -30.0), Vector3(14.4, 0.26, 4.60), true)
	k.call("bx", "ab.walnut",   Vector3( 7.2, 9.74, -30.0), Vector3(14.4, 0.26, 4.60), true)
	k.call("bx", "ab.copper.w", Vector3(-7.1, 9.94, -30.0), Vector3(14.2, 0.16, 4.20), false)
	k.call("bx", "ab.copper.w", Vector3( 7.1, 9.94, -30.0), Vector3(14.2, 0.16, 4.20), false)
	k.call("bx", "ab.poche",    Vector3(-0.06,9.84, -30.0), Vector3( 0.24, 0.34, 4.40), false)

	# ---- 5. LIVE STATION-WATCH BRASS ARMILLARY (Gadget #12) + 4 LATTICED GLAZIER PRISM PYLONS!
	var arm_rig := Parts.station_watch_armillary(k, z, Vector3(0.0, 5.60, -22.0), lmask)
	var m_vane: Material = arm_rig["vane_mat"]
	for pp: Vector3 in [
		Vector3(-6.4, 5.60, -17.6), Vector3( 6.4, 5.60, -17.6),
		Vector3(-6.4, 5.60, -26.4), Vector3( 6.4, 5.60, -26.4),
	]:
		Parts.glazier_prism_pylon(k, z, pp, m_vane, lmask)
	# Twin sculpted bronze observatory braziers (replaces flat cream butter-pat cylinders!)
	for sx: float in [-1.0, 1.0]:
		Parts.bronze_brazier(k, z, Vector3(sx * 9.8, 5.60, -22.0), 0.96, lmask)

	# ---- 6. HISTORY MONK EPHEMERIS DESK & 8TH CALIBRATION VANE (Gadget #13; Object Met Three Times #3!)
	var dp := Vector3(-4.8, 5.60, -30.0)
	Parts.legged_table(k, dp, 2.50, 1.05, 0.82)
	k.call("bx",  "ab.parch",    dp + Vector3(-0.46, 0.84, 0.0), Vector3(0.92, 0.04, 0.64), false)
	k.call("cyl", "ab.basalt.d", dp + Vector3(-0.88, 0.88, 0.22), 0.06, 0.07, 8, false)
	k.call("cyl", "ab.basalt.d", dp + Vector3(-0.08, 0.88,-0.20), 0.06, 0.07, 8, false)
	k.call("cyl", "ab.brass",    dp + Vector3(-0.98, 0.94,-0.24), 0.09, 0.22, 10, false)
	# Brass astrolabe disc & warm beeswax scholar's desk candle beside the ephemeris ledger!
	k.call("cyl", "ab.gilt",     dp + Vector3( 0.06, 0.85, 0.26), 0.16, 0.03, 14, false)
	Parts.tapered_flame(z, dp + Vector3(-1.04, 0.83, 0.28), 1.15, mats_ref.call("mat", "ab.wax") as Material, mats_ref.call("mat", "ab.glow.candle") as Material, lmask, true)
	# Brass-locked Calibration Case holding the removable miniature 8th sighting-vane (Object Met Three Times #3!)
	k.call("bx",  "ab.bronze.d", dp + Vector3( 0.62, 0.94, 0.0), Vector3(0.62, 0.24, 0.42), true)
	k.call("bx",  "ab.gilt",     dp + Vector3( 0.62, 1.08, 0.0), Vector3(0.66, 0.04, 0.46), false)
	Parts.scroll_bookcase(k, Vector3(-13.32, 5.60, -30.0), true, 2.6, 2.30)
	k.call("bx", "ab.rug", Vector3(-4.8, 5.616, -29.6), Vector3(5.2, 0.020, 2.8), false)
	# Stool pulled comfortably up to the desk (matching SEATS ephem_1 at z = -29.18!)
	k.call("bx", "ab.cedar",  Vector3(-4.8, 6.02, -29.18), Vector3(0.56, 0.07, 0.56), true)
	k.call("bx", "ab.walnut", Vector3(-4.8, 5.80, -29.18), Vector3(0.42, 0.40, 0.42), false)

	# ---- 7. 360-DEGREE HORIZON SIGHTING ALIDADE (Gadget #14) at (+5.2, 5.60, -30.0)!
	var ap := Vector3(5.2, 5.60, -30.0)
	k.call("cyl", "ab.basalt.d", ap + Vector3(0.0, 0.56, 0.0), 0.34, 1.12, 14, true)
	k.call("cyl", "ab.tuff",     ap + Vector3(0.0, 1.06, 0.0), 0.44, 0.10, 14, false)
	k.call("cyl", "ab.brass",    ap + Vector3(0.0, 1.16, 0.0), 0.58, 0.08, 18, false)
	var al_piv := Node3D.new(); al_piv.position = ap + Vector3(0.0, 1.28, 0.0); z.add_child(al_piv)
	var tube := MeshInstance3D.new()
	var tcm := CylinderMesh.new(); tcm.top_radius = 0.055; tcm.bottom_radius = 0.075; tcm.height = 1.24; tcm.radial_segments = 12
	tube.mesh = tcm; tube.material_override = mats_ref.call("mat", "ab.gilt") as Material
	tube.rotation.x = PI * 0.5; tube.layers = lmask
	al_piv.add_child(tube)
	for sy: float in [-0.46, 0.46]:
		var vn := MeshInstance3D.new()
		var vbm := BoxMesh.new(); vbm.size = Vector3(0.04, 0.24, 0.04)
		vn.mesh = vbm; vn.material_override = mats_ref.call("mat", "ab.brass") as Material
		vn.position = Vector3(0.0, 0.14, sy); vn.layers = lmask
		al_piv.add_child(vn)
	Parts.scroll_bookcase(k, Vector3(13.32, 5.60, -30.0), true, 2.6, 2.30)
	Parts.legged_bench(k, Vector3(-11.2, 5.60, -18.2), 3.2, false)
	Parts.legged_bench(k, Vector3( 11.2, 5.60, -18.2), 3.2, false)

	# ---- 8. Active Spire Lights (2 lamps within 26-lamp total budget!)
	var al_pass: OmniLight3D = z.call("lamp", Vector3( 0.0, 8.80, -22.0), Color(0.24, 0.94, 0.98), 3.2, 22.0, false)
	var al_desk: OmniLight3D = z.call("lamp", Vector3(-4.8, 8.20, -29.8), Color(1.00, 0.76, 0.42), 2.4, 14.0, false)
	Parts.hanging_lamp(z, Vector3(-4.8, 8.70, -29.8), 9.60, "ab.glow.candle", "ab.azure")
	Parts.hanging_lamp(z, Vector3( 5.2, 8.70, -29.8), 9.60, "ab.glow.candle", "ab.azure")
	arm_rig["pass_light"] = al_pass
	arm_rig["alidade"] = al_piv
	z.set_meta("armillary_rig", arm_rig)

	# ---- 9. Interactive Prompts (Gadgets #12, #13, #14)
	z.call("u", "station_armillary", Vector3(0.0, 7.0, -22.0),
		"Turn Station-Watch Brass Armillary & Glazier Moonglass Vanes",
		func() -> void: host.call("action_station_armillary"), "use", {"reach": 4.4})
	z.call("u", "ephemeris_desk", Vector3(-4.8, 6.8, -30.0),
		"Inspect History Monk Ephemeris Desk & 8th Calibration Vane",
		func() -> void: host.call("action_ephemeris_desk"), "use", {"reach": 3.8})
	z.call("u", "horizon_alidade", Vector3(5.2, 6.9, -30.0),
		"Sight 360° Horizon Alidade (Erehwon · Phēr · Lāiṭ-Hāus · Grēṭ-Āil)",
		func() -> void: host.call("action_horizon_alidade"), "use", {"reach": 3.8})
