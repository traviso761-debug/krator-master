extends RefCounted
## ZONE III: glaziers_tea_hall — SHARED XANADU × GLAZIER SAMOVAR TEA HALL (gz-tea-hall, y = 0.0 m, h = 6.2 m)!
## Heart of Cultural Synthesis:
##   - Battered Potala lime-whitewash south cliff front, alecap-purple parapet (#5a3a5e),
##     stepped-lozenge cholet bands (rose/teal/saffron), cusped cedar arches & 3 glowing trapezoid moonglass windows
##   - Tungang Red home-lamps hanging above Xanadui crimson carpets, teal bolsters & steaming Brass Samovar
##   - Elected Steward's Faded-Orange Sash & Glass "Shine" Bead Niche
##   - Glazed Wet-Slurry Drainage Floor Grating carrying milky silica water safely beneath the floor out to cliff edge!

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Tea Hall & Jharokha Porch Floors (y = 0.00 m) + Massive Cliff Retaining Base Below!
	# tea_hall_main X[+10..+28], Z[-8..+4]
	k.call("bx", "lw.stone", Vector3(19.0, -0.25, -2.0), Vector3(18.0, 0.50, 12.0), true)
	k.call("bx", "lw.poche", Vector3(19.0, -6.86, -2.0), Vector3(18.0, 12.70, 12.0), false)
	# tea_terrace_porch X[+10..+28], Z[+4..+8]
	k.call("bx", "lw.stone",     Vector3(19.0, -0.25, 6.0), Vector3(18.0, 0.50, 4.0), true)
	k.call("bx", "lw.whitewash", Vector3(19.0, -5.36, 6.0), Vector3(17.9, 9.68, 3.9), false)
	k.call("bx", "lw.purple",    Vector3(19.0, -0.68, 8.06), Vector3(18.0, 0.56, 0.24), false)
	Parts.cholet_frieze(k, Vector3(10.6, 0.0, 8.04), Vector3(27.4, 0.0, 8.04), -1.30, Vector3(0, 0, 1))

	# ---- 2. Tea Hall South Potala Facade (z = +4.0, h = 6.2 m) with Cusped Portal & 3 Glowing Moonglass Trapezoids!
	k.call("wall", "lw.whitewash", Vector3(10.0, 0.0, 4.0), Vector3(28.0, 0.0, 4.0), 6.2, 0.62, [
		{"u": 9.0, "w": 4.2, "y": -0.02, "h": 3.50, "orders": 1, "head": "point"},
	])
	# West wall link from band1_landing (x = +10.0, z[+2..+4], open doorway at z = +3.0!) & East solid corner return (x = +28.0, z[+2..+4]!)
	k.call("wall", "lw.whitewash", Vector3(10.0, 0.0, 2.0), Vector3(10.0, 0.0, 4.0), 6.2, 0.58, [
		{"u": 1.0, "w": 1.8, "y": -0.02, "h": 3.00, "orders": 0, "head": "flat"},
	])
	k.call("wall", "lw.whitewash", Vector3(28.0, 0.0, 2.0), Vector3(28.0, 0.0, 4.0), 6.2, 0.58, [])
	Parts.cusped_portal(k, Vector3(19.0, 0.0, 4.0), 4.2, 3.50, 0.62, true)
	Parts.cholet_frieze(k, Vector3(10.5, 0.0, 4.36), Vector3(27.5, 0.0, 4.36), 5.10, Vector3(0, 0, 1))
	# Three glowing trapezoid sliced-potch moonglass windows (both exterior south face & interior north face glow!)
	var dusk_mat := StandardMaterial3D.new()
	dusk_mat.albedo_color = Color(0.94, 0.88, 0.74)
	dusk_mat.roughness = 0.24
	dusk_mat.emission_enabled = true
	dusk_mat.emission = Color(0.96, 0.84, 0.60)
	dusk_mat.emission_energy_multiplier = 1.05
	var win_meshes: Array[MeshInstance3D] = []
	for wx: float in [13.5, 24.5]:
		win_meshes.append(Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 2.85, 4.36), 2.10, 2.40, true, lmask, dusk_mat))
		win_meshes.append(Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 2.85, 3.64), 2.10, 2.40, true, lmask, dusk_mat))
	win_meshes.append(Parts.trapezoid_moonglass_window(k, z, Vector3(19.0, 4.78, 4.36), 2.60, 1.35, true, lmask, dusk_mat))
	win_meshes.append(Parts.trapezoid_moonglass_window(k, z, Vector3(19.0, 4.78, 3.64), 2.60, 1.35, true, lmask, dusk_mat))
	z.set_meta("tea_moonglass_mat", dusk_mat)
	z.set_meta("tea_windows", win_meshes)

	# ---- 3. Cusped Cedar Tea Loggia & Jharokha Porch (z ∈ [+4, +8])
	# Solid parapets along south z = 7.80 & east x = 27.80 (WalkAudit leaks=0!)
	k.call("bx", "lw.whitewash", Vector3(19.0, 0.54, 7.80), Vector3(18.0, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(19.0, 1.14, 7.80), Vector3(18.1, 0.16, 0.50), false)
	k.call("bx", "lw.whitewash", Vector3(27.80, 0.54, 6.0), Vector3(0.44, 1.08, 3.6), true)
	k.call("bx", "lw.purple",    Vector3(27.80, 1.14, 6.0), Vector3(0.50, 0.16, 3.7), false)
	# Carved cedar loggia columns & overhanging alecap-purple porch roof!
	for cx: float in [11.2, 16.2, 21.8, 26.8]:
		k.call("bx", "lw.carv.w", Vector3(cx, 3.10, 7.62), Vector3(0.32, 4.20, 0.32), true)
		k.call("bx", "lw.gilt",   Vector3(cx, 5.24, 7.62), Vector3(0.42, 0.14, 0.42), false)
	k.call("bx", "lw.walnut", Vector3(19.0, 5.56, 6.10), Vector3(18.2, 0.30, 4.30), true)
	k.call("bx", "lw.purple", Vector3(19.0, 5.96, 6.10), Vector3(18.5, 0.50, 4.60), false)
	k.call("bx", "lw.gilt",   Vector3(19.0, 6.25, 6.10), Vector3(18.7, 0.08, 4.75), false)
	# Porch jharokha tea benches (SEATS tea_7 & tea_8!)
	for px: float in [15.2, 22.8]:
		k.call("bx", "lw.carv.w",   Vector3(px, 0.24, 5.6), Vector3(2.4, 0.44, 0.78), true)
		k.call("bx", "lw.rug.teal", Vector3(px, 0.50, 5.6), Vector3(2.3, 0.09, 0.72), false)

	# ---- 4. Tea Hall Interior Ceiling (y = +6.20 m), Carved Cedar Coffered Beams, Dado & Dressed West Wall!
	k.call("bx", "lw.walnut", Vector3(19.0, 6.36, -2.0), Vector3(18.4, 0.32, 12.4), true)
	for bx_t: float in [13.0, 16.0, 19.0, 22.0, 25.0]:
		k.call("bx", "lw.cedar",  Vector3(bx_t, 5.96, -2.0), Vector3(0.32, 0.36, 11.4), false)
		k.call("bx", "lw.gilt",   Vector3(bx_t, 5.76, -2.0), Vector3(0.36, 0.06, 11.4), false)
	# Warm interior wainscoting & cholet frieze along East & North walls!
	k.call("bx", "lw.cedar",    Vector3(27.60, 0.74, -4.4), Vector3(0.10, 1.44, 6.6), false)
	k.call("bx", "lw.cholet.t", Vector3(27.60, 4.80, -4.4), Vector3(0.08, 0.42, 6.6), false)
	Parts.cholet_frieze(k, Vector3(10.8, 0.0, -7.62), Vector3(17.2, 0.0, -7.62), 4.82, Vector3(0, 0, 1))
	Parts.cholet_frieze(k, Vector3(20.8, 0.0, -7.62), Vector3(27.2, 0.0, -7.62), 4.82, Vector3(0, 0, 1))
	# Carved walnut tea-brick & celadon-vessel shelf + crimson Tungang woven tapestry dressing North-West wall (05)!
	k.call("bx", "lw.carv.w", Vector3(14.0, 1.56, -7.50), Vector3(3.40, 0.12, 0.46), false)
	k.call("bx", "lw.carv.w", Vector3(14.0, 2.36, -7.50), Vector3(3.40, 0.12, 0.46), false)
	for ti_s in 5:
		var tx_s := 12.7 + float(ti_s) * 0.65
		k.call("cyl", "lw.celadon" if ti_s % 2 == 0 else "lw.copper", Vector3(tx_s, 1.80, -7.50), 0.13, 0.34, 10, false)
		k.call("bx",  "lw.walnut", Vector3(tx_s, 2.54, -7.50), Vector3(0.32, 0.22, 0.22), false)
	# Woven crimson & gilt highland wall hanging flanking the Register portal on North wall!
	k.call("bx", "lw.gilt", Vector3(23.6, 4.15, -7.58), Vector3(2.20, 0.10, 0.10), false)
	k.call("bx", "lw.rug",  Vector3(23.6, 2.75, -7.60), Vector3(1.96, 2.65, 0.06), false)
	k.call("bx", "lw.gilt", Vector3(23.6, 1.40, -7.58), Vector3(2.04, 0.08, 0.08), false)

	# ---- 5. HERO SYNTHESIS CENTERPIECE: Steaming Xanadui Brass Samovar Hearth + Carpets & Bolsters!
	Parts.samovar_tea_hearth(k, Vector3(19.0, 0.00, -2.4))

	# ---- 6. Elected Steward's Faded-Orange Sash & Glass "Shine" Display Niche (East wall x = +26.9, z = -4.2!)
	k.call("bx", "lw.whitewash",   Vector3(27.10, 1.85, -4.2), Vector3(0.84, 3.60, 2.30), true)
	k.call("bx", "lw.celadon",     Vector3(26.64, 1.85, -4.2), Vector3(0.08, 2.20, 1.46), false)
	k.call("bx", "lw.gilt",        Vector3(26.62, 3.04, -4.2), Vector3(0.16, 0.14, 1.72), false)
	# Hung faded-orange linen sash with 5 hand-blown glowing glass "shine" beads!
	k.call("bx", "lw.sash.orange", Vector3(26.54, 1.92, -4.2), Vector3(0.06, 1.46, 0.44), false)
	for bi in 5:
		k.call("cyl", "lw.opal.fire", Vector3(26.50, 1.38 + float(bi) * 0.24, -4.2), 0.055, 0.09, 10, false)

	# ---- 7. Served × Serving Crossing: Glazed Wet-Slurry Drainage Grating in Floor (z = -6.2)!
	# Milky white silica slurry from Zone VI Moonglass Gangsaw flows visibly under dressed-salvage steel bars!
	k.call("bx", "lw.slurry",     Vector3(14.5, 0.012, -6.2), Vector3(7.6, 0.022, 0.62), false)
	for gi in 12:
		k.call("bx", "lw.rail.steel", Vector3(11.1 + float(gi) * 0.62, 0.032, -6.2), Vector3(0.07, 0.024, 0.66), false)
	k.call("bx", "lw.rail.steel", Vector3(14.5, 0.032, -6.54), Vector3(7.8, 0.030, 0.08), false)
	k.call("bx", "lw.rail.steel", Vector3(14.5, 0.032, -5.86), Vector3(7.8, 0.030, 0.08), false)

	# ---- 8. Tungang RED Home-Lamps + Cozy Crimson-Amber Hearth Glow (3 lamps within Zone III budget!)
	var l1: OmniLight3D = z.call("lamp", Vector3(19.0, 4.1, -2.4), Color(1.00, 0.36, 0.16), 6.8, 18.0, true)
	z.call("lights_too", l1, ["count_wall_temple", "register_monks"])
	z.call("lamp", Vector3(13.5, 4.0, -2.2), Color(1.00, 0.28, 0.14), 4.8, 15.0, false)
	z.call("lamp", Vector3(24.5, 4.0, -3.2), Color(1.00, 0.32, 0.16), 4.8, 15.0, false)
	# Iconic Tungang RED Lamp-Code home-lanterns hanging warmly over the tea tables!
	Parts.lamp_code_lantern(z, Vector3(19.0, 4.45, -2.4), 6.18, "red")
	Parts.lamp_code_lantern(z, Vector3(14.0, 4.45, -2.4), 6.18, "red")
	Parts.lamp_code_lantern(z, Vector3(24.0, 4.45, -2.4), 6.18, "red")

	# ---- 9. Interactive Prompts ([E] & [Alt]) — Gadgets #5 & #6 + Wet Slurry Channel!
	z.call("u", "tea_hall_samovar", Vector3(19.0, 1.25, -2.4), "Pour Spiced Highland Tea from the Brass Samovar", func() -> void:
		host.call("action_pour_samovar_tea")
	)
	z.call("u", "steward_sash_display", Vector3(26.4, 1.90, -4.2), "Inspect the Elected Steward's Faded-Orange Sash & Glass 'Shine'", func() -> void:
		host.call("note", "steward_sash_display")
	)
	z.call("u", "slurry_floor_grate", Vector3(14.5, 0.25, -6.2), "Examine the Wet-Slurry Silica Drainage Grating", func() -> void:
		host.call("note", "slurry_floor_grate")
	)
