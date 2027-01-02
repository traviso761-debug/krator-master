extends RefCounted
## ZONE IV: ab_wheel_tunnel — ROCK-CUT BASALT PRAYER-WHEEL & WHISPER TUNNEL (y = -2.4 m)!
## Bored directly beneath the +5.6 m Volcanic Caldera Crest Ridge (4.0 m solid basalt overhead!):
##   - Twin West & East Stepped Basalt Descent Portals (0.0 -> -2.4 m, 15 risers @ 16 cm)
##   - Clean Concentric Multi-Segment Basalt Barrel Vault (+1.26 m crown — ZERO ceiling-rib clipping!)
##   - 16 Spinning Brass Gīt Prayer-Wheel Gallery (8 west + 8 east — Gadget #9) w/ carved tuff blind niches
##   - Rock-Cut Great Gīt Prayer Wheel Centerpiece (Gadget #8 — vibrates in sympathy with Grand Dulcimer!)
##   - North Acoustic Whisper Alcoves & Ascent Stair (-2.4 -> 0.0 m) bursting into the Cantilevered Rotunda!
## Split cleanly across x = 0.0 for iconic Shot 19 N-S Meridian Caldera-Lip Slice!

const Parts := preload("res://mt_abora/ab_parts.gd")


static func _build_barrel_vault_ribs(k: RefCounted, z: Node3D, lmask: int) -> void:
	# Clean concentric multi-segment rock-cut basalt barrel vault (spring_y = -0.10, crown_y = +1.26 m)!
	# Vault stone shell split into 5 clean architectural bays along Z (crisp stone scale, ZERO 16 m stretching!)
	# Transverse arch ribs use cohesive dressed ruddy tuff + gilded crown keystones (ZERO zebra striping!)
	var mats_ref: RefCounted = z.get("mats")
	var m_bas := mats_ref.call("mat", "ab.andesite") as Material
	var m_tuf := mats_ref.call("mat", "ab.tuff") as Material
	var m_glt := mats_ref.call("mat", "ab.gilt") as Material
	var half_span := 9.82
	var spring_y := -0.10
	var crown_y := 1.26
	var segs := 16  # 8 west + 8 east -> silky curved barrel vault with clean seam at x = 0.0 for Shot 19!
	var bay_zs := [-17.6, -20.8, -24.0, -27.2, -30.4]
	for bz_sh: float in bay_zs:
		for si in segs:
			var u0 := -1.0 + 2.0 * float(si) / float(segs)
			var u1 := -1.0 + 2.0 * float(si + 1) / float(segs)
			var p0 := Vector2(u0 * half_span, spring_y + (crown_y - spring_y) * (1.0 - u0 * u0))
			var p1 := Vector2(u1 * half_span, spring_y + (crown_y - spring_y) * (1.0 - u1 * u1))
			var pm := (p0 + p1) * 0.5
			var dv := p1 - p0
			var ang := atan2(dv.y, dv.x)
			var n_out := Vector2(-dv.y, dv.x).normalized()
			var shell := MeshInstance3D.new()
			var sbm := BoxMesh.new(); sbm.size = Vector3(dv.length() + 0.14, 0.22, 3.16)
			shell.mesh = sbm; shell.material_override = m_bas
			var sp := pm + n_out * 0.20
			shell.position = Vector3(sp.x, sp.y, bz_sh); shell.rotation.z = ang; shell.layers = lmask
			z.add_child(shell)
	# Projecting cohesive dressed ruddy-tuff transverse arch ribs, gilded keystones & full-height springing pilasters!
	for bz: float in [-17.4, -20.7, -24.0, -27.3, -30.6]:
		for sx: float in [-1.0, 1.0]:
			k.call("bx", "ab.basalt.d", Vector3(sx * 9.52, -1.24, bz), Vector3(0.68, 2.34, 0.58), true)
			k.call("bx", "ab.tuff",     Vector3(sx * 9.48,  0.00, bz), Vector3(0.84, 0.22, 0.68), false)
		for si in segs:
			var u0 := -1.0 + 2.0 * float(si) / float(segs)
			var u1 := -1.0 + 2.0 * float(si + 1) / float(segs)
			var p0 := Vector2(u0 * half_span, spring_y + (crown_y - spring_y) * (1.0 - u0 * u0))
			var p1 := Vector2(u1 * half_span, spring_y + (crown_y - spring_y) * (1.0 - u1 * u1))
			var pm := (p0 + p1) * 0.5
			var dv := p1 - p0
			var ang := atan2(dv.y, dv.x)
			var rib := MeshInstance3D.new()
			var rbm := BoxMesh.new(); rbm.size = Vector3(dv.length() + 0.08, 0.22, 0.46)
			rib.mesh = rbm; rib.material_override = m_tuf
			rib.position = Vector3(pm.x, pm.y, bz); rib.rotation.z = ang; rib.layers = lmask
			z.add_child(rib)
		var key_mi := MeshInstance3D.new()
		var kbm := BoxMesh.new(); kbm.size = Vector3(0.44, 0.26, 0.50)
		key_mi.mesh = kbm; key_mi.material_override = m_glt
		key_mi.position = Vector3(0.0, crown_y - 0.01, bz); key_mi.layers = lmask
		z.add_child(key_mi)


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Subterranean Basalt Tunnel Floors at y = -2.40 m (split cleanly at x = 0.0 for Shot 19!)
	k.call("bx", "ab.basalt", Vector3( -5.0, -2.65, -24.0), Vector3(10.0, 0.50, 16.0), true)
	k.call("bx", "ab.basalt", Vector3(  5.0, -2.65, -24.0), Vector3(10.0, 0.50, 16.0), true)
	k.call("bx", "ab.basalt", Vector3( -5.0, -2.65, -34.0), Vector3(10.0, 0.50,  4.0), true)
	k.call("bx", "ab.basalt", Vector3(  5.0, -2.65, -34.0), Vector3(10.0, 0.50,  4.0), true)
	k.call("bx", "ab.basalt", Vector3(-14.0, -2.65, -22.0), Vector3( 8.0, 0.50, 12.0), true)
	k.call("bx", "ab.basalt", Vector3( 14.0, -2.65, -22.0), Vector3( 8.0, 0.50, 12.0), true)
	# Deep volcanic bedrock poché (-16.0..-2.86 m, inset 8 cm from z=-16 & -36 -> ZERO coplanar!)
	k.call("bx", "ab.poche", Vector3( -9.0, -9.43, -26.0), Vector3(17.80, 13.14, 19.84), false)
	k.call("bx", "ab.poche", Vector3(  9.0, -9.43, -26.0), Vector3(17.80, 13.14, 19.84), false)
	k.call("bx", "ab.poche", Vector3( -0.06,-9.43, -26.0), Vector3( 0.24, 13.14, 20.24), false)
	k.call("bx", "ab.poche", Vector3( -0.34,-9.43, -26.0), Vector3( 0.22, 13.02, 20.80), false)

	# ---- 2. MASSIVE VOLCANIC CREST FACADE AT z = -16.0 (Owned by Z4 for X[-18..+18], y = -2.4..+5.6 m!)
	k.call("wall", "ab.andesite", Vector3(-18.0, -2.4, -16.0), Vector3(18.0, -2.4, -16.0), 8.0, 0.72, [
		{"u":  4.0, "w": 3.0, "y": 2.38, "h": 2.92, "orders": 1, "head": "point"},
		{"u": 32.0, "w": 3.0, "y": 2.38, "h": 2.92, "orders": 1, "head": "point"},
	])
	k.call("bx", "ab.tuff", Vector3(-9.0, 5.42, -15.62), Vector3(17.9, 0.28, 0.14), false)
	k.call("bx", "ab.tuff", Vector3( 9.0, 5.42, -15.62), Vector3(17.9, 0.28, 0.14), false)
	k.call("bx", "ab.band", Vector3( 0.0, 3.60, -15.60), Vector3(16.0, 0.44, 0.10), false)
	# Cut-only wall poché core (strictly invisible in perspective Shot 08 -> ZERO pitch-black void slot!)
	Parts.cut_poche(z, mats_ref, Vector3(-0.06, 2.20, -16.0), Vector3(0.24, 7.60, 0.56), lmask)

	# ---- 3. Side & Portal Enclosure Walls
	k.call("wall", "ab.basalt", Vector3(-18.0, -2.4, -28.0), Vector3(-18.0, -2.4, -16.0), 8.0, 0.65, [])
	k.call("wall", "ab.basalt", Vector3( 18.0, -2.4, -28.0), Vector3( 18.0, -2.4, -16.0), 8.0, 0.65, [])
	k.call("wall", "ab.basalt", Vector3(-18.0, -2.4, -28.0), Vector3(-10.0, -2.4, -28.0), 8.0, 0.65, [])
	k.call("wall", "ab.basalt", Vector3( 10.0, -2.4, -28.0), Vector3( 18.0, -2.4, -28.0), 8.0, 0.65, [])
	k.call("wall", "ab.basalt", Vector3(-10.0, -2.4, -36.0), Vector3(-10.0, -2.4, -16.0), 6.2, 0.60, [
		{"u": 12.0, "w": 3.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.basalt", Vector3( 10.0, -2.4, -36.0), Vector3( 10.0, -2.4, -16.0), 6.2, 0.60, [
		{"u": 12.0, "w": 3.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.basalt", Vector3(-10.0, -2.4, -32.0), Vector3(10.0, -2.4, -32.0), 6.2, 0.60, [
		{"u": 10.0, "w": 4.4, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])

	# ---- 4. SOLID 3.92 m VOLCANIC BASALT RIDGE OVER TUNNEL (+1.42 -> +5.34 m cleanly ABOVE +1.26 m vault crown!)
	k.call("bx", "ab.basalt.d", Vector3( -5.0,  1.56, -24.0), Vector3(10.0, 0.28, 16.0), true)
	k.call("bx", "ab.basalt.d", Vector3(  5.0,  1.56, -24.0), Vector3(10.0, 0.28, 16.0), true)
	k.call("bx", "ab.poche",    Vector3( -5.0,  3.52, -24.0), Vector3( 9.8, 3.68, 15.8), false)
	k.call("bx", "ab.poche",    Vector3(  5.0,  3.52, -24.0), Vector3( 9.8, 3.68, 15.8), false)
	k.call("bx", "ab.poche",    Vector3( -0.06, 3.52, -24.0), Vector3( 0.24, 3.68, 15.8), false)
	k.call("bx", "ab.basalt.d", Vector3(-14.0,  3.14, -22.0), Vector3( 8.0, 0.28, 12.0), true)
	k.call("bx", "ab.basalt.d", Vector3( 14.0,  3.14, -22.0), Vector3( 8.0, 0.28, 12.0), true)
	k.call("bx", "ab.poche",    Vector3(-14.0,  4.30, -22.0), Vector3( 7.8, 2.04, 11.8), false)
	k.call("bx", "ab.poche",    Vector3( 14.0,  4.30, -22.0), Vector3( 7.8, 2.04, 11.8), false)
	# Bridge roof hood over Whisper Alcove (z = -32..-36, y = +3.54..+5.52 m) linking cleanly into Rotunda south gable!
	k.call("bx", "ab.basalt.d", Vector3( -5.0,  3.54, -34.0), Vector3(10.0, 0.28,  4.0), true)
	k.call("bx", "ab.basalt.d", Vector3(  5.0,  3.54, -34.0), Vector3(10.0, 0.28,  4.0), true)
	k.call("bx", "ab.poche",    Vector3( -5.0,  4.64, -34.0), Vector3( 9.8, 1.94,  3.9), false)
	k.call("bx", "ab.poche",    Vector3(  5.0,  4.64, -34.0), Vector3( 9.8, 1.94,  3.9), false)
	k.call("bx", "ab.poche",    Vector3( -0.06, 4.64, -34.0), Vector3( 0.24, 1.94,  3.9), false)
	k.call("bx", "ab.copper.w", Vector3( -5.0,  5.68, -34.0), Vector3(10.0, 0.16,  4.1), false)
	k.call("bx", "ab.copper.w", Vector3(  5.0,  5.68, -34.0), Vector3(10.0, 0.16,  4.1), false)

	# Continuous Clean Concentric Curved Basalt Barrel-Vault Ceiling + Ruddy-Tuff Arch Ribs!
	_build_barrel_vault_ribs(k, z, lmask)

	# ---- 5. Stepped Rock-Cut Basalt Portals (0.0 -> -2.4 m) & Central North Emergence Stair (-2.4 -> 0.0 m)!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.basalt", Vector3(sx * 14.0, -0.258, -16.90), Vector3(7.4, 0.50, 1.80), true)
		k.call("stair_flight", "ab.basalt.d", Vector3(sx * 14.0, 0.00, -17.80), Vector3(sx * 14.0, -2.40, -22.45), 3.2, 15)
		k.call("bx", "ab.basalt.d", Vector3(sx * 14.0, -1.66, -18.25), Vector3(3.16, 1.48, 2.50), true)
		k.call("bx", "ab.basalt.d", Vector3(sx * 12.15, -0.90, -20.2), Vector3(0.45, 2.80, 5.20), true)
		k.call("bx", "ab.basalt.d", Vector3(sx * 15.85, -0.90, -20.2), Vector3(0.45, 2.80, 5.20), true)
	k.call("stair_flight", "ab.tuff.d", Vector3(0.0, -2.40, -31.50), Vector3(0.0, 0.00, -36.00), 4.2, 15)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.basalt.d", Vector3(sx * 2.40, -1.10, -33.75), Vector3(0.54, 2.60, 4.50), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 2.40,  0.24, -33.75), Vector3(0.62, 0.10, 4.58), false)
		k.call("bx", "ab.tuff.d",   Vector3(sx * 6.40, -1.10, -35.48), Vector3(4.6, 2.60, 0.24), false)
		k.call("bx", "ab.azure",    Vector3(sx * 6.40, -1.10, -35.34), Vector3(2.8, 1.90, 0.06), false)
		Parts.legged_bench(k, Vector3(sx * 6.40, -2.40, -34.2), 2.8, false)

	# ---- 6. SIXTEEN SPINNING BRASS GĪT PRAYER DRUMS (Gadget #9) + GREAT PRAYER WHEEL (Gadget #8)!
	var all_wheels: Array[Node3D] = []
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3(-5.8, -2.40, -17.15), true, 8, lmask))
	all_wheels.append_array(Parts.prayer_wheel_bank(k, z, Vector3( 5.8, -2.40, -17.15), true, 8, lmask))
	# Full-height dressed central basalt & ruddy-tuff pilaster rising straight to the +1.26 m vault crown (Shot 08 load path!)
	k.call("bx", "ab.basalt.d", Vector3(0.0, -0.61, -16.52), Vector3(1.12, 3.58, 0.36), true)
	k.call("bx", "ab.tuff",     Vector3(0.0,  1.20, -16.52), Vector3(1.26, 0.18, 0.44), false)
	for sx_p: float in [-1.0, 1.0]:
		k.call("bx", "ab.basalt.d", Vector3(sx_p * 8.95, -1.22, -16.52), Vector3(0.76, 2.36, 0.34), true)
		k.call("bx", "ab.tuff",     Vector3(sx_p * 8.95,  0.02, -16.52), Vector3(0.88, 0.18, 0.42), false)
	Parts.wall_sconce(k, z, Vector3(0.0, -0.75, -16.68), Vector3(0.0, 0.0, -1.0), lmask)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.tuff",  Vector3(sx * 5.8, -1.10, -16.46), Vector3(5.8, 1.85, 0.16), false)
		k.call("bx", "ab.azure", Vector3(sx * 5.8, -1.10, -16.56), Vector3(5.2, 1.25, 0.06), false)
		k.call("bx", "ab.tuff",  Vector3(sx * 5.8, -1.10, -31.54), Vector3(4.8, 1.85, 0.16), false)
		k.call("bx", "ab.azure", Vector3(sx * 5.8, -1.10, -31.44), Vector3(4.2, 1.25, 0.06), false)
		Parts.legged_bench(k, Vector3(sx * 5.8, -2.40, -30.5), 3.4, false)
		Parts.bronze_brazier(k, z, Vector3(sx * 4.8, -2.40, -27.2), 0.90, lmask)
	var great_w := Parts.great_prayer_wheel(k, z, Vector3(0.0, -2.40, -24.0), lmask)
	all_wheels.append(great_w)
	z.set_meta("prayer_wheels", all_wheels)

	# Warm sandstone cross-gallery paving & crimson pilgrim runners
	k.call("bx", "ab.sand", Vector3( 0.0, -2.382, -24.0), Vector3(17.8, 0.022, 3.6), false)
	k.call("bx", "ab.rug",  Vector3( 0.0, -2.365, -24.0), Vector3(16.6, 0.018, 2.2), false)
	k.call("bx", "ab.rug",  Vector3( 0.0, -2.360, -27.8), Vector3( 2.8, 0.020, 6.4), false)
	k.call("bx", "ab.ember",Vector3(-4.5, -2.382, -28.6), Vector3(1.6, 0.016, 1.0), false)
	k.call("bx", "ab.iron", Vector3(-4.5, -2.356, -28.6), Vector3(1.9, 0.024, 1.3), false)
	k.call("bx", "ab.ember",Vector3( 4.5, -2.382, -28.6), Vector3(1.6, 0.016, 1.0), false)
	k.call("bx", "ab.iron", Vector3( 4.5, -2.356, -28.6), Vector3(1.9, 0.024, 1.3), false)
	for sx: float in [-8.4, -5.8, -3.2, 3.2, 5.8, 8.4]:
		Parts.wall_sconce(k, z, Vector3(sx, -0.75, -16.45), Vector3(0.0, 0.0, -1.0), lmask)
		Parts.wall_sconce(k, z, Vector3(sx, -0.75, -31.55), Vector3(0.0, 0.0,  1.0), lmask)
	for lx: float in [-5.6, 5.6]:
		Parts.hanging_lamp(z, Vector3(lx, 0.16, -21.2), 1.08, "ab.glow.fire", "ab.azure")
		Parts.hanging_lamp(z, Vector3(lx, 0.16, -26.8), 1.08, "ab.glow.candle", "ab.azure")

	# ---- 7. Warm Rhythmic Beeswax Lights (4 active lamps within 26-lamp total budget!)
	var tl1: OmniLight3D = z.call("lamp", Vector3(-6.2,  0.15, -20.5), Color(1.00, 0.70, 0.30), 4.8, 18.0, false)
	var tl2: OmniLight3D = z.call("lamp", Vector3( 0.0,  0.42, -24.0), Color(1.00, 0.72, 0.32), 5.2, 20.0, true)
	var tl3: OmniLight3D = z.call("lamp", Vector3( 6.2,  0.15, -20.5), Color(1.00, 0.70, 0.30), 4.8, 18.0, false)
	var tl4: OmniLight3D = z.call("lamp", Vector3( 0.0,  1.45, -34.2), Color(1.00, 0.74, 0.38), 3.6, 15.0, false)
	z.call("lights_too", tl4, ["ab_dulcimer_rotunda"])
	z.set_meta("tunnel_lights", [tl1, tl2, tl3, tl4])

	# ---- 8. Interactive Prompts (Gadgets #8 & #9)
	z.call("u", "great_prayer_wheel", Vector3(0.0, -1.2, -24.0),
		"Spin Rock-Cut Great Gīt Prayer Wheel",
		func() -> void: host.call("action_great_prayer_wheel"), "use", {"reach": 4.2})
	z.call("u", "tunnel_wheel_row_w", Vector3(-5.8, -1.2, -18.0),
		"Sweep Palm Along West Brass Prayer Drums (8/16)",
		func() -> void: host.call("action_tunnel_wheels"), "use", {"reach": 4.2})
	z.call("u", "tunnel_wheel_row_e", Vector3( 5.8, -1.2, -18.0),
		"Sweep Palm Along East Brass Prayer Drums (16/16)",
		func() -> void: host.call("action_tunnel_wheels"), "use", {"reach": 4.2})
