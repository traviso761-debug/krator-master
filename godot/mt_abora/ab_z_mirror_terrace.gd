extends RefCounted
## ZONE VIII: ab_mirror_terrace — ANDESITE CRATER STAIR, MIRROR LIBATION TERRACE
## & FLOATING BLUE-LOTUS VIGIL PIER (y = 0.0 -> -8.4 m)!
## Houses:
##   - Symmetrical West & East Parapet-Guarded Zig-Zag Basalt Crater Stairs resting on ONE CONTINUOUS
##     solid battered volcanic basalt cliff substructure wall (ZERO daylight gaps!)
##   - Closed East & West Undercroft Flank Walls sealing the Rotunda cantilever soffit cleanly!
##   - Sky-Coupled Reflective Crater Lake ShaderMaterial (ZERO cyan night glow, ZERO neon torus sticker!)
##   - Carved Basalt Honey-and-Milk Libation Basin flanked by wide-bellied sculpted amphorae (Gadget #18)
##   - Floating Blue-Lotus Vigil Lantern Cradle & Luminous Floral Lotus Fleet (Gadget #19)
## Split cleanly across x = 0.0 for iconic Shot 19 N-S Meridian Caldera-Lip Slice!

const Parts := preload("res://mt_abora/ab_parts.gd")


static func _build_crater_stair(k: RefCounted, side: float) -> void:
	var x_in := side * 16.0
	var x_out := side * 22.0
	var x_mid := side * 19.0

	# Top entry landing (y = 0.00) + south wind-wall capping top of stair (z = -36.26)
	k.call("bx", "ab.andesite", Vector3(x_mid, -0.25, -38.2), Vector3(6.0, 0.50, 4.0), true)
	k.call("bx", "ab.basalt.d", Vector3(x_mid,  0.60, -36.26), Vector3(5.92, 1.26, 0.52), true)
	k.call("bx", "ab.tuff",     Vector3(x_mid,  1.28, -36.26), Vector3(6.00, 0.10, 0.58), false)

	# 3 straight flights descending 0.0 -> -8.40 m (54 risers @ 15.56 cm, 30 cm treads; width 5.12 tucks flush into parapets!)
	k.call("stair_flight", "ab.sand", Vector3(x_mid,  0.00, -40.20), Vector3(x_mid, -2.80, -45.60), 5.12, 18)
	k.call("bx", "ab.andesite", Vector3(x_mid, -3.05, -46.70), Vector3(6.0, 0.50, 2.20), true)
	k.call("bx", "ab.tuff",     Vector3(x_mid, -2.825, -47.74), Vector3(5.12, 0.08, 0.16), false)
	k.call("stair_flight", "ab.sand", Vector3(x_mid, -2.80, -47.80), Vector3(x_mid, -5.60, -53.20), 5.12, 18)
	k.call("bx", "ab.andesite", Vector3(x_mid, -5.85, -54.30), Vector3(6.0, 0.50, 2.20), true)
	k.call("bx", "ab.tuff",     Vector3(x_mid, -5.625, -55.34), Vector3(5.12, 0.08, 0.16), false)
	k.call("stair_flight", "ab.sand", Vector3(x_mid, -5.60, -55.40), Vector3(x_mid, -8.40, -60.80), 5.12, 18)
	k.call("bx", "ab.andesite", Vector3(x_mid, -8.65, -62.30), Vector3(6.0, 0.50, 3.00), true)

	# CONTINUOUS SOLID STEPPED BASALT CLIFF SUBSTRUCTURE strictly BELOW every stair flight & landing (5.96 m full width)!
	k.call("bx", "ab.andesite", Vector3(x_mid, -8.25, -38.2), Vector3(5.96, 15.50, 4.1), true)
	for fi_s in 6:
		var z_a := lerpf(-40.2, -45.6, float(fi_s) / 6.0)
		var z_b := lerpf(-40.2, -45.6, float(fi_s + 1) / 6.0)
		var y_top := lerpf(0.00, -2.80, float(fi_s + 1) / 6.0) - 0.24
		var h_s := y_top - (-16.0)
		k.call("bx", "ab.andesite", Vector3(x_mid, -16.0 + h_s * 0.5, (z_a + z_b) * 0.5), Vector3(5.96, h_s, absf(z_b - z_a) + 0.14), true)
	k.call("bx", "ab.andesite", Vector3(x_mid, -9.65, -46.7), Vector3(5.96, 12.70, 2.3), true)
	for fi_s in 6:
		var z_a := lerpf(-47.8, -53.2, float(fi_s) / 6.0)
		var z_b := lerpf(-47.8, -53.2, float(fi_s + 1) / 6.0)
		var y_top := lerpf(-2.80, -5.60, float(fi_s + 1) / 6.0) - 0.24
		var h_s := y_top - (-16.0)
		k.call("bx", "ab.andesite", Vector3(x_mid, -16.0 + h_s * 0.5, (z_a + z_b) * 0.5), Vector3(5.96, h_s, absf(z_b - z_a) + 0.14), true)
	k.call("bx", "ab.andesite", Vector3(x_mid, -11.05,-54.3), Vector3(5.96,  9.90, 2.3), true)
	for fi_s in 6:
		var z_a := lerpf(-55.4, -60.8, float(fi_s) / 6.0)
		var z_b := lerpf(-55.4, -60.8, float(fi_s + 1) / 6.0)
		var y_top := lerpf(-5.60, -8.40, float(fi_s + 1) / 6.0) - 0.24
		var h_s := y_top - (-16.0)
		k.call("bx", "ab.andesite", Vector3(x_mid, -16.0 + h_s * 0.5, (z_a + z_b) * 0.5), Vector3(5.96, h_s, absf(z_b - z_a) + 0.14), true)
	k.call("bx", "ab.andesite", Vector3(x_mid, -12.45,-62.3), Vector3(5.96,  7.10, 3.1), true)

	# Continuous Stepped 1.24 m Basalt Safety Parapets guarding BOTH outer & inner crater drops!
	for seg: Array in [
		[-38.2,  0.00, 4.0],
		[-42.9, -1.40, 5.4],
		[-46.7, -2.80, 2.2],
		[-50.5, -4.20, 5.4],
		[-54.3, -5.60, 2.2],
		[-58.1, -7.00, 5.4],
		[-62.3, -8.40, 3.0],
	]:
		var sz := float(seg[0]); var sy := float(seg[1]); var sl := float(seg[2])
		k.call("bx", "ab.basalt.d", Vector3(x_out - side * 0.24, sy + 0.14, sz), Vector3(0.56, 2.20, sl - 0.06), true)
		k.call("bx", "ab.tuff",     Vector3(x_out - side * 0.24, sy + 1.28, sz), Vector3(0.64, 0.10, sl), false)
		if sz < -40.5 and sz > -60.5:
			k.call("bx", "ab.basalt.d", Vector3(x_in + side * 0.24, sy + 0.14, sz), Vector3(0.56, 2.20, sl - 0.06), true)
			k.call("bx", "ab.tuff",     Vector3(x_in + side * 0.24, sy + 1.28, sz), Vector3(0.64, 0.10, sl), false)
	k.call("bx", "ab.basalt.d", Vector3(x_mid, -7.80, -63.74), Vector3(5.92, 1.28, 0.52), true)
	k.call("bx", "ab.tuff",     Vector3(x_mid, -7.12, -63.74), Vector3(6.00, 0.10, 0.58), false)

	# Rhythmic warm bronze step-landing lanterns crowning the inner parapet corners along the descent
	for lp_s: Array in [[-46.7, -2.80], [-54.3, -5.60]]:
		var lz := float(lp_s[0]); var ly := float(lp_s[1])
		var lx := x_in + side * 0.24
		k.call("bx",  "ab.andesite",  Vector3(lx, ly + 1.48, lz), Vector3(0.56, 0.34, 0.56), false)
		k.call("cyl", "ab.glow.fire", Vector3(lx, ly + 1.82, lz), 0.13, 0.30, 8, false)
		k.call("cyl", "ab.brass",     Vector3(lx, ly + 2.02, lz), 0.20, 0.08, 8, false)


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Symmetrical West & East Zig-Zag Basalt Crater Stairs (0.0 -> -8.40 m!)
	_build_crater_stair(k, -1.0)
	_build_crater_stair(k,  1.0)

	# ---- 2. Crater-Edge Mirror Terrace (-8.40 m) & Blue-Lotus Vigil Pier (split cleanly at x = 0.0!)
	k.call("bx", "ab.basalt.wet", Vector3(-8.0, -8.65, -63.0), Vector3(16.0, 0.50, 14.0), true)
	k.call("bx", "ab.basalt.wet", Vector3( 8.0, -8.65, -63.0), Vector3(16.0, 0.50, 14.0), true)
	k.call("bx", "ab.basalt.wet", Vector3(-6.0, -8.65, -74.0), Vector3(12.0, 0.50,  8.0), true)
	k.call("bx", "ab.basalt.wet", Vector3( 6.0, -8.65, -74.0), Vector3(12.0, 0.50,  8.0), true)
	k.call("bx", "ab.basalt.d", Vector3(-8.0, -8.65, -51.0), Vector3(16.0, 0.50, 10.0), true)
	k.call("bx", "ab.basalt.d", Vector3( 8.0, -8.65, -51.0), Vector3(16.0, 0.50, 10.0), true)

	# SEALED BEDROCK POCHÉ: wide wings inset 8 cm from z = -46/-70/-78 (ZERO coplanar!), central x=-0.06 bridges seamlessly!
	k.call("bx", "ab.poche", Vector3(-8.0,  -12.43, -58.0), Vector3(15.80, 7.14, 23.84), false)
	k.call("bx", "ab.poche", Vector3( 8.0,  -12.43, -58.0), Vector3(15.80, 7.14, 23.84), false)
	k.call("bx", "ab.poche", Vector3(-6.0,  -12.43, -74.0), Vector3(11.80, 7.14,  7.84), false)
	k.call("bx", "ab.poche", Vector3( 6.0,  -12.43, -74.0), Vector3(11.80, 7.14,  7.84), false)
	k.call("bx", "ab.poche", Vector3(-0.06, -12.43, -62.0), Vector3( 0.24, 7.14, 32.24), false)
	# Continuous crater lakebed poché beneath the Crater Water (z = -78.10..-132.0 -> clear of water z=-78.00!)
	k.call("bx", "ab.poche", Vector3(-16.0, -13.78, -105.05), Vector3(31.8, 4.44, 53.90), false)
	k.call("bx", "ab.poche", Vector3( 16.0, -13.78, -105.05), Vector3(31.8, 4.44, 53.90), false)
	k.call("bx", "ab.poche", Vector3( -0.06,-13.78, -105.05), Vector3( 0.24, 4.44, 53.90), false)

	# CLOSED EAST & WEST CANTILEVER UNDERCROFT FLANK WALLS (x = +-15.62, z = -46.2..-55.6, y = -8.40..-0.42)!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.andesite", Vector3(sx * 15.62, -4.42, -50.9), Vector3(0.64, 7.96, 9.4), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 15.26, -2.06, -50.9), Vector3(0.14, 0.22, 9.2), false)
		k.call("bx", "ab.tuff",     Vector3(sx * 15.26, -4.20, -50.9), Vector3(0.14, 0.22, 9.2), false)

	# Continuous carved basalt & tuff retaining kerb at z = -55.72 anchored into a central Meridian Lotus Pier (ZERO gap!)
	k.call("bx", "ab.basalt.d", Vector3(-7.86, -7.82, -55.72), Vector3(14.82, 1.18, 0.56), true)
	k.call("bx", "ab.basalt.d", Vector3( 7.86, -7.82, -55.72), Vector3(14.82, 1.18, 0.56), true)
	k.call("bx", "ab.tuff",     Vector3(-7.86, -7.18, -55.72), Vector3(14.82, 0.10, 0.64), false)
	k.call("bx", "ab.tuff",     Vector3( 7.86, -7.18, -55.72), Vector3(14.82, 0.10, 0.64), false)
	k.call("bx",  "ab.basalt.d", Vector3(0.0, -7.68, -55.72), Vector3(0.98, 1.46, 0.72), true)
	k.call("bx",  "ab.tuff",     Vector3(0.0, -6.90, -55.72), Vector3(1.08, 0.12, 0.80), false)
	k.call("bx",  "ab.azure",    Vector3(0.0, -7.52, -56.10), Vector3(0.56, 0.56, 0.06), false)
	k.call("cyl", "ab.gilt",     Vector3(0.0, -6.68, -55.72), 0.16, 0.34, 10, false)

	# Inlaid cobalt-blue & travertine mirror-axis walkway + cross-runners tying BOTH crater stairs to the center!
	k.call("bx", "ab.trav",  Vector3(-1.52, -8.378, -67.0), Vector3(3.00, 0.022, 20.4), false)
	k.call("bx", "ab.trav",  Vector3( 1.52, -8.378, -67.0), Vector3(3.00, 0.022, 20.4), false)
	k.call("bx", "ab.azure", Vector3(-3.16, -8.370, -67.0), Vector3(0.22, 0.028, 20.4), false)
	k.call("bx", "ab.azure", Vector3( 3.16, -8.370, -67.0), Vector3(0.22, 0.028, 20.4), false)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.trav",  Vector3(sx * 9.65, -8.384, -62.4), Vector3(12.60, 0.018, 2.50), false)
		k.call("bx", "ab.azure", Vector3(sx * 9.65, -8.376, -61.06), Vector3(12.60, 0.022, 0.16), false)
		k.call("bx", "ab.azure", Vector3(sx * 9.65, -8.376, -63.74), Vector3(12.60, 0.022, 0.16), false)

	# ---- 3. SOLID 1.24 m SAFETY PARAPETS & MONUMENTAL CRATER-STAIR ARRIVAL PORTAL ARCHES!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.basalt.d", Vector3(sx * 15.68, -7.80, -58.38), Vector3(0.56, 1.24, 4.76), true)
		k.call("bx", "ab.basalt.d", Vector3(sx * 15.68, -7.80, -67.02), Vector3(0.56, 1.24, 5.96), true)
		k.call("bx", "ab.basalt.d", Vector3(sx * 13.84, -7.80, -69.68), Vector3(3.68, 1.24, 0.56), true)
		k.call("bx", "ab.basalt.d", Vector3(sx * 11.68, -7.80, -73.98), Vector3(0.56, 1.24, 7.96), true)
		k.call("bx", "ab.brass",    Vector3(sx * 11.68, -7.14, -73.98), Vector3(0.62, 0.08, 8.02), false)
		for pz: float in [-60.76, -64.04]:
			k.call("bx",  "ab.andesite",  Vector3(sx * 15.68, -6.78, pz), Vector3(0.84, 3.24, 0.78), true)
			k.call("bx",  "ab.tuff",      Vector3(sx * 15.68, -5.06, pz), Vector3(0.96, 0.22, 0.90), false)
			k.call("bx",  "ab.azure",     Vector3(sx * 15.22, -6.60, pz), Vector3(0.08, 0.62, 0.44), false)
			k.call("bx",  "ab.brass",     Vector3(sx * 15.10, -5.92, pz), Vector3(0.32, 0.08, 0.14), false)
			k.call("cyl", "ab.glow.fire", Vector3(sx * 14.96, -5.66, pz), 0.13, 0.34, 8, false)
			k.call("cyl", "ab.brass",     Vector3(sx * 14.96, -5.44, pz), 0.20, 0.08, 8, false)
		k.call("bx", "ab.basalt.d", Vector3(sx * 15.68, -4.68, -62.40), Vector3(0.88, 0.56, 4.18), false)
		k.call("bx", "ab.tuff",     Vector3(sx * 15.68, -4.32, -62.40), Vector3(1.02, 0.18, 4.38), false)
		k.call("bx", "ab.azure",    Vector3(sx * 15.20, -4.68, -62.40), Vector3(0.08, 0.22, 2.80), false)
		k.call("cyl","ab.gilt",     Vector3(sx * 15.68, -4.02, -62.40), 0.18, 0.42, 10, false)
	k.call("bx", "ab.basalt.d", Vector3(-5.98, -7.80, -77.68), Vector3(11.94, 1.24, 0.56), true)
	k.call("bx", "ab.basalt.d", Vector3( 5.98, -7.80, -77.68), Vector3(11.94, 1.24, 0.56), true)
	k.call("bx", "ab.brass",    Vector3(-5.98, -7.14, -77.68), Vector3(11.94, 0.08, 0.62), false)
	k.call("bx", "ab.brass",    Vector3( 5.98, -7.14, -77.68), Vector3(11.94, 0.08, 0.62), false)
	for px: float in [-11.64, -5.2, 5.2, 11.64]:
		k.call("bx",  "ab.andesite", Vector3(px, -7.62, -77.68), Vector3(0.84, 1.72, 0.84), true)
		k.call("bx",  "ab.azure",    Vector3(px, -7.08, -77.68), Vector3(0.90, 0.28, 0.90), false)
		k.call("cyl", "ab.glow.lotus", Vector3(px, -6.54, -77.68), 0.18, 0.38, 10, false)
		k.call("cyl", "ab.gilt",     Vector3(px, -6.28, -77.68), 0.24, 0.10, 10, false)

	# ---- 4. SKY-COUPLED REFLECTIVE CRATER LAKE WATER VOLUME (ZERO cyan night glow, ZERO neon torus sticker!)
	var w_mat := Parts.mirror_lake_mat()
	for side_x: float in [-1.0, 1.0]:
		var wm := MeshInstance3D.new()
		var wbm := BoxMesh.new(); wbm.size = Vector3(36.0, 2.72, 42.0)
		wm.mesh = wbm; wm.material_override = w_mat
		wm.position = Vector3(side_x * 18.02, -10.24, -99.0); wm.layers = lmask
		wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(wm)
		var cw := MeshInstance3D.new()
		var cbm := BoxMesh.new(); cbm.size = Vector3(24.0, 2.72, 14.0)
		cw.mesh = cbm; cw.material_override = w_mat
		cw.position = Vector3(side_x * 24.0, -10.24, -71.0); cw.layers = lmask
		cw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(cw)

	# ---- 5. ORGANIC REED-RINGED CRATER SHORELINE BELTS strictly OUTSIDE x=+-12.0 / z=-76.5 stone piers (ZERO floor poke-through!)
	for rc: Array in [
		[Vector3(-15.4, -8.88, -66.2), 34, 101], [Vector3( 15.4, -8.88, -66.2), 34, 104],
		[Vector3(-16.0, -8.88, -70.6), 36, 102], [Vector3( 16.0, -8.88, -70.6), 36, 105],
		[Vector3(-15.4, -8.88, -75.4), 32, 103], [Vector3( 15.4, -8.88, -75.4), 32, 106],
		[Vector3(-12.2, -8.88, -79.4), 28, 109], [Vector3( 12.2, -8.88, -79.4), 28, 110],
		[Vector3(-23.2, -8.88, -64.8), 34, 111], [Vector3( 23.2, -8.88, -64.8), 34, 112],
		[Vector3(-24.8, -8.88, -69.4), 36, 113], [Vector3( 24.8, -8.88, -69.4), 36, 114],
		[Vector3(-21.2, -8.88, -74.0), 34, 115], [Vector3( 21.2, -8.88, -74.0), 34, 116],
		[Vector3(-27.6, -8.88, -62.2), 32, 119], [Vector3( 27.6, -8.88, -62.2), 32, 120],
		[Vector3(-31.0, -8.88, -67.6), 34, 121], [Vector3( 31.0, -8.88, -67.6), 34, 122],
	]:
		Parts.reed_cluster(z, rc[0] as Vector3, int(rc[1]), int(rc[2]), lmask)

	# ---- 6. HONEY-AND-MILK LIBATION BASIN (Gadget #18) flanked by SCULPTED AMPHORAE!
	var lp := Vector3(-6.2, -8.40, -64.0)
	k.call("cyl", "ab.basalt.d", lp + Vector3(0.0, 0.42, 0.0), 1.32, 0.84, 16, true)
	k.call("cyl", "ab.tuff",     lp + Vector3(0.0, 0.88, 0.0), 1.40, 0.12, 16, false)
	k.call("cyl", "ab.azure",    lp + Vector3(0.0, 0.92, 0.0), 1.08, 0.06, 16, false)
	var lib_mat := StandardMaterial3D.new()
	lib_mat.albedo_color = Color(0.95, 0.88, 0.68); lib_mat.roughness = 0.22
	lib_mat.emission_enabled = true; lib_mat.emission = Color(0.94, 0.72, 0.30); lib_mat.emission_energy_multiplier = 0.26
	var lib_mi := MeshInstance3D.new()
	var lcm := CylinderMesh.new(); lcm.top_radius = 0.92; lcm.bottom_radius = 0.92; lcm.height = 0.06; lcm.radial_segments = 16
	lib_mi.mesh = lcm; lib_mi.material_override = lib_mat; lib_mi.position = lp + Vector3(0.0, 0.94, 0.0); lib_mi.layers = lmask
	z.add_child(lib_mi)
	Parts.sculpted_amphora(k, lp + Vector3( 1.68, 0.0, 0.38), "ab.terra", 0.92, true)
	Parts.sculpted_amphora(k, lp + Vector3(-1.68, 0.0, 0.38), "ab.azure", 0.88, true)
	# Twin sculpted bronze vigil braziers + subtle low brass vigil candle bowls gently warming flanking pier wings at dusk!
	for sx: float in [-1.0, 1.0]:
		Parts.bronze_brazier(k, z, Vector3(sx * 9.8, -8.40, -66.2), 1.04, lmask)
		Parts.bronze_brazier(k, z, Vector3(sx * 9.6, -8.40, -73.0), 0.78, lmask)
	Parts.legged_bench(k, Vector3( 6.6, -8.40, -64.0), 3.4, false)
	Parts.legged_bench(k, Vector3(-7.4, -8.40, -73.0), 3.2, true)
	Parts.legged_bench(k, Vector3( 7.4, -8.40, -73.0), 3.2, true)

	# ---- 7. FLOATING BLUE-LOTUS VIGIL LANTERN CRADLE (Gadget #19) + LUMINOUS FLORAL LOTUS FLEET!
	var cp := Vector3(0.0, -8.40, -74.5)
	k.call("bx", "ab.cedar",  cp + Vector3(0.0, 0.34, 0.0), Vector3(1.96, 0.68, 1.04), true)
	k.call("bx", "ab.azure",  cp + Vector3(0.0, 0.70, 0.0), Vector3(2.02, 0.07, 1.10), false)
	for lx: float in [-0.58, 0.0, 0.58]:
		Parts.floating_blue_lotus(z, cp + Vector3(lx, 0.75, 0.0), lmask, 0.90)
	var extra_lotus: Array[Node3D] = []
	for flp: Array in [
		[Vector3(-3.4, -8.84, -80.4), 1.38, true],
		[Vector3( 3.0, -8.84, -81.0), 1.35, true],
		[Vector3(-7.4, -8.84, -83.2), 1.48, true],
		[Vector3( 6.8, -8.84, -84.0), 1.45, true],
		[Vector3( 0.2, -8.84, -82.4), 1.55, true],
		[Vector3(-1.8, -8.84, -85.8), 1.50, true],
		[Vector3( 4.2, -8.84, -87.0), 1.52, true],
		[Vector3(-5.6, -8.84, -88.2), 1.58, false],
		[Vector3( 1.6, -8.84, -89.4), 1.62, false],
		[Vector3(-8.8, -8.84, -90.8), 1.60, false],
		[Vector3( 7.6, -8.84, -91.5), 1.60, false],
		[Vector3(-3.0, -8.84, -93.2), 1.68, false],
		[Vector3( 3.8, -8.84, -94.6), 1.68, false],
		[Vector3( 0.0, -8.84, -96.5), 1.72, false],
	]:
		var ln := Parts.floating_blue_lotus(z, flp[0] as Vector3, lmask, float(flp[1]))
		if not bool(flp[2]):
			ln.visible = false
			extra_lotus.append(ln)

	# ---- 8. Balanced Mirror Terrace, Cantilever Undercroft & Lotus Vigil Lights (3 lamps within 26-lamp budget!)
	var ml_under: OmniLight3D = z.call("lamp", Vector3( 0.0, -4.40, -52.8), Color(1.00, 0.72, 0.36), 4.8, 25.0, false)
	z.call("lights_too", ml_under, ["ab_dulcimer_rotunda"])
	var ml_lib:   OmniLight3D = z.call("lamp", Vector3(-7.6, -5.40, -68.2), Color(1.00, 0.74, 0.38), 4.2, 25.0, false)
	var ml_pier:  OmniLight3D = z.call("lamp", Vector3( 0.0, -4.80, -76.2), Color(1.00, 0.72, 0.36), 4.0, 25.0, false)
	z.set_meta("mirror_rig", {
		"water_mat": w_mat,
		"libation_mat": lib_mat,
		"undercroft_light": ml_under,
		"lib_light": ml_lib,
		"pier_light": ml_pier,
		"extra_lotus": extra_lotus,
	})

	# ---- 9. Interactive Prompts (Gadgets #18 & #19)
	z.call("u", "libation_basin", Vector3(-6.2, -7.2, -64.0),
		"Pour Ceremonial Honey-and-Milk Libation into Crater Runnel",
		func() -> void: host.call("action_libation_basin"), "use", {"reach": 4.2})
	z.call("u", "lotus_lantern_cradle", Vector3(0.0, -7.3, -74.5),
		"Release Floating Blue-Lotus Vigil Lantern onto Mirror Basin",
		func() -> void: host.call("action_release_lotus"), "use", {"reach": 4.2})
