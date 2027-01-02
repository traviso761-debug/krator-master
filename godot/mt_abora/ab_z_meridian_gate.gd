extends RefCounted
## ZONE I: ab_meridian_gate — SOUTH MERIDIAN ARRIVAL GATE, SWITCHBACK LANDING,
## WALKING-STAVE WIND SHELTER & SE PACK-MULE SUPPLY HOIST DAVIT (y = -3.2 / 0.0 m)!
## Houses:
##   - Terminus of xd.trail.abora switchback trail (-3.2 m) climbing 20 risers to 0.0 m
##   - Monumental South Meridian Arrival Arch (z = +34.5 m) crowned with the Broken Eight-Spoked
##     Wheel basalt relief (Object Met Three Times #1!) aligned straight south on Erehwon!
##   - Climbers' Walking-Stave Rack & 1.174 atm Barometer Stone (Gadget #1)
##   - SE Pack-Mule & Supply Hoist Davit Winch (Gadget #2)
##   - Exterior Scenery: broad matte volcanic caldera rim massifs, sky-coupled 640 m Crater Lake
##     north panorama, continuous descending mountain flank down to Lake Erehwon & distant Erehwon
##     lakeside city / Golden Pleasure Dome, wind-bent alpine volcanic scrub (ZERO glaciers/snow!).

const Parts := preload("res://mt_abora/ab_parts.gd")


static func _build_exterior_scenery(z: Node3D, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var sc := Node3D.new()
	sc.name = "ExteriorScenery"
	z.add_child(sc)
	z.set_meta("exterior_scenery", sc)

	var m_crag := Parts.volcanic_slope_mat(Color(0.12, 0.11, 0.12), Color(0.22, 0.14, 0.11), Color(0.14, 0.20, 0.11), Color(0.16, 0.19, 0.24), 280.0, 880.0)
	var m_scor := Parts.volcanic_slope_mat(Color(0.18, 0.12, 0.10), Color(0.13, 0.11, 0.12), Color(0.14, 0.19, 0.11), Color(0.16, 0.19, 0.24), 280.0, 880.0)
	var m_far  := Parts.volcanic_slope_mat(Color(0.11, 0.12, 0.15), Color(0.16, 0.13, 0.13), Color(0.12, 0.15, 0.12), Color(0.18, 0.21, 0.27), 260.0, 820.0)
	var m_mist := Parts.volcanic_slope_mat(Color(0.13, 0.15, 0.19), Color(0.17, 0.15, 0.16), Color(0.13, 0.16, 0.15), Color(0.20, 0.23, 0.29), 240.0, 780.0)
	var m_lake := mats_ref.call("mat", "ab.lake.far") as Material

	# 1. NORTH 640 m EXTINCT VOLCANIC CALDERA BOWL & SKY-COUPLED CRATER LAKE ("Mirror of the Dome in Air")!
	var far_w_mat := Parts.mirror_lake_mat()
	var lake_mi := MeshInstance3D.new()
	var lake_cm := CylinderMesh.new()
	lake_cm.top_radius = 258.0; lake_cm.bottom_radius = 258.0; lake_cm.height = 0.8; lake_cm.radial_segments = 64
	lake_mi.mesh = lake_cm; lake_mi.material_override = far_w_mat
	lake_mi.position = Vector3(0.0, -9.32, -268.0); lake_mi.layers = lmask
	lake_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sc.add_child(lake_mi)
	z.set_meta("far_lake_mat", far_w_mat)

	# Low jagged volcanic scree & reed-bank shoreline collar breaking up the far caldera water edge!
	Parts.caldera_ridge_ring(sc, Vector3(0.0, 0.0, -268.0), 192.0, 218.0, 255.0, -13.0, 9.5, m_crag, lmask, 48.0, 312.0, 104, 2.3)
	# Broad matte dark volcanic caldera rim massifs wrapping West -> North -> East (ZERO snow, ZERO sharp cones!)
	Parts.caldera_ridge_ring(sc, Vector3(0.0, 0.0, -268.0), 218.0, 276.0, 365.0, -16.0, 56.0, m_crag, lmask, 38.0, 322.0, 96, 1.3)
	Parts.caldera_ridge_ring(sc, Vector3(0.0, 0.0, -268.0), 206.0, 248.0, 305.0, -16.0, 28.0, m_scor, lmask, 44.0, 316.0, 80, 4.7)
	# Distant outer volcanic highland backdrop ring behind the caldera rim
	Parts.caldera_ridge_ring(sc, Vector3(0.0, 0.0, -268.0), 400.0, 490.0, 600.0, -24.0, 102.0, m_far, lmask, 18.0, 342.0, 84, 7.1)

	# Flanking immediate caldera-lip volcanic shoulders left & right of the shrine (crisp dark rock relief, zero smeared slopes!)
	for flank: Array in [
		[Vector3(-92.0, -22.0,  -42.0), 58.0, 28.0, 62.0, 0.3],
		[Vector3( 92.0, -22.0,  -42.0), 58.0, 28.0, 62.0, -0.3],
		[Vector3(-94.0, -26.0,   16.0), 74.0, 30.0, 78.0, 0.6],
		[Vector3( 94.0, -26.0,   16.0), 74.0, 30.0, 78.0, -0.6],
		[Vector3(-128.0,-26.0, -134.0), 74.0, 26.0, 76.0, 0.9],
		[Vector3( 128.0,-26.0, -134.0), 74.0, 26.0, 76.0, -0.9],
	]:
		Parts.volcanic_crag(sc, flank[0] as Vector3, float(flank[1]), float(flank[2]), float(flank[3]), m_crag, float(flank[4]), lmask)

	# 2. SOUTHERN PANORAMA: Sweeping Deep Volcanic Mountain Drop -> Atmospheric Layered Valley Ranges -> Distant Misty Basin!
	# (Replaces toy-scale flat blue plane & white/gold block with authentic +2,480 m alpine verticality!)
	Parts.south_valley_slope(sc, m_crag, lmask)
	for sp: Array in [
		[Vector3(-76.0, -36.0, 126.0), 66.0, 28.0, 68.0, 0.4],
		[Vector3( 88.0, -38.0, 134.0), 68.0, 26.0, 70.0, -0.4],
		[Vector3(-156.0,-64.0, 240.0), 110.0, 48.0, 104.0, 0.7],
		[Vector3( 168.0,-64.0, 248.0), 112.0, 46.0, 106.0, -0.7],
	]:
		Parts.volcanic_crag(sc, sp[0] as Vector3, float(sp[1]), float(sp[2]), float(sp[3]), m_scor, float(sp[4]), lmask)

	# Deep misty valley basin floor far below summit elevation (y = -112 m, z = 590 m — true mile-deep alpine plunge!)
	var er_lake := MeshInstance3D.new()
	var er_bm := BoxMesh.new(); er_bm.size = Vector3(1900.0, 1.0, 760.0)
	er_lake.mesh = er_bm; er_lake.material_override = m_lake
	er_lake.position = Vector3(20.0, -112.0, 590.0); er_lake.layers = lmask
	er_lake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sc.add_child(er_lake)

	# Mid-valley dark-slate volcanic foothills stepping down into the misty basin
	Parts.caldera_ridge_ring(sc, Vector3(15.0, 0.0, 195.0), 210.0, 285.0, 380.0, -124.0, 82.0, m_far, lmask, -68.0, 68.0, 64, 5.4)
	# Far atmospheric-haze volcanic highland range closing the southern horizon cleanly above the misty valley!
	Parts.caldera_ridge_ring(sc, Vector3(20.0, 0.0, 260.0), 460.0, 570.0, 720.0, -130.0, 122.0, m_mist, lmask, -74.0, 74.0, 64, 9.2)

	# Wind-bent high-altitude volcanic scrub & gnarled juniper clinging along switchback ledges, hoist flanks & rim!
	for sb: Array in [
		[Vector3(-9.8,  -3.2, 42.6), 0.92, 11],
		[Vector3( 9.6,  -3.2, 43.2), 0.88, 22],
		[Vector3(-10.2, -3.2, 51.2), 0.86, 77],
		[Vector3( 10.0, -3.2, 51.6), 0.84, 88],
		[Vector3(-14.6, -3.4, 48.0), 1.15, 33],
		[Vector3( 14.8, -3.4, 48.6), 1.10, 44],
		[Vector3(-26.8, -2.0, 36.0), 1.12, 55],
		[Vector3( 26.8, -2.0, 35.0), 1.05, 66],
		[Vector3( 25.4, -0.8, 39.2), 0.96, 91],
		[Vector3( 14.2, -1.2, 41.2), 0.84, 92],
		[Vector3(-14.2, -1.2, 41.2), 0.88, 93],
		[Vector3(-25.6, -0.8, 22.0), 0.94, 94],
		[Vector3( 25.6, -0.8, 22.0), 0.90, 95],
		[Vector3(-22.8, -7.8, -62.0), 0.86, 96],
		[Vector3( 22.8, -7.8, -62.0), 0.86, 97],
	]:
		Parts.wind_bent_scrub(sc, mats_ref, sb[0] as Vector3, float(sb[1]), int(sb[2]), lmask)


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 0. Exterior Volcanic Caldera Rim, Sky-Coupled Crater Lake & Grounded Deep Alpine Valley
	_build_exterior_scenery(z, lmask)

	# ---- 1. Switchback Trail Terminus Apron (-3.2 m, X[-12..+12], Z[+40..+56], split cleanly at x = 0.0!)
	k.call("bx", "ab.andesite", Vector3(-6.0, -3.45, 48.0), Vector3(12.0, 0.50, 16.0), true)
	k.call("bx", "ab.andesite", Vector3( 6.0, -3.45, 48.0), Vector3(12.0, 0.50, 16.0), true)
	# Solid bedrock poché (-16.0..-3.66 m, wide wings inset 8 cm from z = 40.0 & 56.0 -> ZERO coplanar!)
	k.call("bx", "ab.poche", Vector3(-6.0, -9.83, 47.92), Vector3(11.68, 12.34, 15.68), false)
	k.call("bx", "ab.poche", Vector3( 6.0, -9.83, 47.92), Vector3(11.68, 12.34, 15.68), false)
	k.call("bx", "ab.poche", Vector3(-0.06, -9.83, 47.92), Vector3( 0.24, 12.34, 16.08), false)
	k.call("bx", "ab.poche", Vector3(-0.34, -9.83, 47.92), Vector3( 0.22, 12.22, 16.60), false)
	# Descending southern volcanic mountain-flank poché off-frame + monolithic under-stair fill for Shot 19 N-S Meridian Cut!
	Parts.poche_slope(z, mats_ref, Vector3(-16.0, -3.66, 55.80), Vector3(-16.0, -24.0, 108.0), -16.0, Vector3(32.0, 0.0, 0.0), lmask)
	Parts.poche_slope(z, mats_ref, Vector3(-2.60, -0.40, 40.20), Vector3(-2.60, -3.38, 45.80), -3.62, Vector3(5.20, 0.0, 0.0), lmask)

	# Battered 1.24 m safety parapet walls guarding the switchback drop-offs
	k.call("bx", "ab.basalt.d", Vector3(-11.75, -2.58, 48.25), Vector3(0.50, 1.24, 15.50), true)
	k.call("bx", "ab.basalt.d", Vector3( 11.75, -2.58, 48.25), Vector3(0.50, 1.24, 15.50), true)
	k.call("bx", "ab.tuff",     Vector3(-11.75, -1.92, 48.25), Vector3(0.58, 0.10, 15.56), false)
	k.call("bx", "ab.tuff",     Vector3( 11.75, -1.92, 48.25), Vector3(0.58, 0.10, 15.56), false)
	k.call("bx", "ab.basalt.d", Vector3( -7.80, -2.58, 55.75), Vector3(7.40, 1.24, 0.50), true)
	k.call("bx", "ab.basalt.d", Vector3(  7.80, -2.58, 55.75), Vector3(7.40, 1.24, 0.50), true)
	# Graded trail-head entrance cairns & stone trailhead gateposts at z = +55.4
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.basalt.d", Vector3(sx * 3.85, -2.32, 55.4), Vector3(1.10, 1.76, 1.10), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 3.85, -1.32, 55.4), Vector3(0.96, 0.24, 0.96), false)
		k.call("cyl","ab.gilt",     Vector3(sx * 3.85, -1.04, 55.4), 0.16, 0.34, 10, false)
	# 20-riser Basalt Ascent Stair (-3.20 -> 0.00 m, 16.0 cm risers, 30.0 cm treads, z = 46.0 -> 40.0!)
	k.call("stair_flight", "ab.sand", Vector3(0.0, -3.20, 46.0), Vector3(0.0, 0.00, 40.0), 6.2, 20)
	for sx: float in [-1.0, 1.0]:
		# Stepped basalt stair cheek parapets with ruddy-tuff masonry belt courses & sculpted bronze fire braziers!
		k.call("bx", "ab.basalt.d", Vector3(sx * 3.55, -1.00, 43.0), Vector3(0.90, 4.40, 6.20), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 3.55, -1.45, 43.0), Vector3(0.98, 0.16, 6.28), false)
		k.call("bx", "ab.tuff",     Vector3(sx * 3.55,  1.26, 43.0), Vector3(0.98, 0.14, 6.28), false)
		Parts.bronze_brazier(k, z, Vector3(sx * 4.65, -3.20, 47.4), 1.10, lmask, true)
		# Dressed basalt & tuff retaining walls spanning FULL width x = +-4.0..+-24.0 (kills black flank recesses!)
		k.call("bx", "ab.andesite", Vector3(sx * 8.00, -1.60, 40.0), Vector3( 8.00, 3.20, 0.80), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 8.00, -1.55, 40.44), Vector3( 7.90, 0.18, 0.12), false)
		k.call("bx", "ab.basalt.d", Vector3(sx * 8.00,  0.62, 40.0), Vector3( 8.00, 1.24, 0.54), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 8.00,  1.28, 40.0), Vector3( 8.06, 0.10, 0.62), false)
		# Outer wing retaining walls cladding the Stave Shelter (W) & Supply Hoist (E) cliff skirts down to -8 m
		k.call("bx", "ab.andesite", Vector3(sx * 18.00, -4.02, 40.02), Vector3(12.00, 7.96, 0.82), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 18.00, -1.55, 40.46), Vector3(11.90, 0.18, 0.12), false)
		k.call("bx", "ab.tuff",     Vector3(sx * 18.00, -0.14, 40.46), Vector3(11.90, 0.18, 0.12), false)
		# Projecting battered stone buttress ribs & carved rainwater scuppers modulating the long retaining wall!
		for px_r: float in [6.4, 9.8, 13.6, 18.0, 22.8]:
			k.call("bx", "ab.basalt.d", Vector3(sx * px_r, -1.62, 40.46), Vector3(0.76, 3.22, 0.34), false)
			k.call("bx", "ab.tuff",     Vector3(sx * px_r, -0.02, 40.54), Vector3(0.86, 0.18, 0.44), false)
			k.call("bx", "ab.bronze.d", Vector3(sx * (px_r + 1.4), -0.35, 40.54), Vector3(0.16, 0.14, 0.36), false)

	# ---- 2. Main Gate Court, Stave Shelter & SE Hoist Deck Floor Slabs at y = 0.00 m (split at x = 0.0!)
	k.call("bx", "ab.andesite", Vector3( -6.0, -0.25, 32.0), Vector3(12.0, 0.50, 16.0), true)
	k.call("bx", "ab.andesite", Vector3(  6.0, -0.25, 32.0), Vector3(12.0, 0.50, 16.0), true)
	k.call("bx", "ab.basalt",   Vector3(-18.0, -0.25, 32.0), Vector3(12.0, 0.50, 16.0), true)
	k.call("bx", "ab.andesite", Vector3( 18.0, -0.25, 32.0), Vector3(12.0, 0.50, 16.0), true)
	# Solid basalt bedrock foundation poché (-16.0..-0.46 m, inset 8 cm from z = 24.0 & 40.0 -> ZERO coplanar!)
	k.call("bx", "ab.poche", Vector3(-12.0, -8.23, 31.92), Vector3(23.68, 15.54, 15.68), false)
	k.call("bx", "ab.poche", Vector3( 12.0, -8.23, 31.92), Vector3(23.68, 15.54, 15.68), false)
	k.call("bx", "ab.poche", Vector3( -0.06, -8.23, 31.92), Vector3( 0.24, 15.54, 16.08), false)
	k.call("bx", "ab.poche", Vector3( -0.34, -8.23, 31.92), Vector3( 0.22, 15.42, 16.52), false)
	# Refined Dressed Travertine & Hammered-Brass Meridian Axis Runner (replaces oversized orange brick patio!)
	k.call("bx", "ab.trav",  Vector3(-1.12, 0.015, 32.0), Vector3(2.22, 0.030, 15.6), false)
	k.call("bx", "ab.trav",  Vector3( 1.12, 0.015, 32.0), Vector3(2.22, 0.030, 15.6), false)
	k.call("bx", "ab.brass", Vector3(-2.34, 0.020, 32.0), Vector3(0.14, 0.040, 15.6), false)
	k.call("bx", "ab.brass", Vector3( 2.34, 0.020, 32.0), Vector3(0.14, 0.040, 15.6), false)
	for mz: float in [27.5, 31.2, 37.8]:
		k.call("cyl", "ab.azure", Vector3(0.0, 0.034, mz), 0.72, 0.022, 12, false)
		k.call("cyl", "ab.brass", Vector3(0.0, 0.048, mz), 0.42, 0.016, 12, false)

	# ---- 3. MONUMENTAL SOUTH MERIDIAN ARRIVAL ARCH (z = +34.5 m, 4.8 m throat, BROKEN 8-SPOKED WHEEL CROWN!)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.basalt.d", Vector3(sx * 4.40, 0.35, 34.5), Vector3(3.10, 0.70, 2.20), true)
		k.call("bx", "ab.andesite", Vector3(sx * 4.40, 2.85, 34.5), Vector3(2.74, 4.40, 1.88), true)
		k.call("bx", "ab.tuff",     Vector3(sx * 4.40, 1.60, 34.5), Vector3(2.86, 0.22, 1.98), false)
		k.call("bx", "ab.tuff",     Vector3(sx * 4.40, 5.16, 34.5), Vector3(2.96, 0.28, 2.08), false)
		# Carved recessed azure-dream cobalt niche w/ tuff surround frame & gilded lotus medallion!
		k.call("bx", "ab.tuff",     Vector3(sx * 4.40, 3.30, 35.46), Vector3(1.64, 2.34, 0.08), false)
		k.call("bx", "ab.azure",    Vector3(sx * 4.40, 3.30, 35.51), Vector3(1.36, 2.04, 0.06), false)
		k.call("bx", "ab.tuff",     Vector3(sx * 4.40, 2.16, 35.54), Vector3(1.72, 0.14, 0.28), false)
		k.call("cyl","ab.brass",    Vector3(sx * 4.40, 2.34, 35.58), 0.14, 0.20, 10, false)
		k.call("cyl","ab.gilt",     Vector3(sx * 4.40, 3.55, 35.56), 0.32, 0.06, 12, false)
		# Deep smoked-walnut wind-deflecting eaves crowning each gate tower
		k.call("bx", "ab.walnut",   Vector3(sx * 4.40, 5.56, 34.5), Vector3(3.60, 0.34, 2.76), false)
		k.call("bx", "ab.tuff.d",   Vector3(sx * 4.40, 5.84, 34.5), Vector3(3.26, 0.24, 2.40), false)
	# Spanning Meridian Arch Lintel + stepped tuff iwan haunches (split cleanly at x = 0.0 for Shot 19!)
	k.call("bx", "ab.andesite", Vector3(-1.55, 5.36, 34.5), Vector3(3.10, 1.32, 1.56), false)
	k.call("bx", "ab.andesite", Vector3( 1.55, 5.36, 34.5), Vector3(3.10, 1.32, 1.56), false)
	Parts.cut_poche(z, mats_ref, Vector3(-0.06, 5.36, 34.5), Vector3(0.24, 1.24, 1.38), lmask)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.tuff", Vector3(sx * 2.86, 4.18, 34.5), Vector3(0.56, 1.14, 1.72), false)
		k.call("bx", "ab.tuff", Vector3(sx * 2.42, 4.64, 34.5), Vector3(0.68, 0.56, 1.68), false)
	k.call("bx", "ab.band",    Vector3(0.0, 5.34, 35.33), Vector3(5.60, 0.34, 0.08), false)
	k.call("bx", "ab.walnut",  Vector3(-3.00, 6.20, 34.5), Vector3(6.00, 0.36, 2.60), false)
	k.call("bx", "ab.walnut",  Vector3( 3.00, 6.20, 34.5), Vector3(6.00, 0.36, 2.60), false)
	k.call("bx", "ab.tuff.d",  Vector3(-2.60, 6.52, 34.5), Vector3(5.20, 0.28, 2.16), false)
	k.call("bx", "ab.tuff.d",  Vector3( 2.60, 6.52, 34.5), Vector3(5.20, 0.28, 2.16), false)
	# OBJECT MET THREE TIMES #1: Sculpted Broken Eight-Spoked Wheel Relief Medallion on BOTH South & North arch crowns!
	Parts.broken_wheel_relief(z, Vector3(0.0, 6.95, 35.38), 0.86, true, lmask)
	Parts.broken_wheel_relief(z, Vector3(0.0, 6.95, 33.62), 0.86, true, lmask)
	# Horizontal fluttering 8-spoke prayer ribbons strung cleanly from the Meridian Arch to flanking wind walls!
	Parts.prayer_ribbon_line(z, Vector3(-5.8, 5.1, 34.5), Vector3(-12.0, 4.4, 24.4), lmask)
	Parts.prayer_ribbon_line(z, Vector3( 5.8, 5.1, 34.5), Vector3( 12.0, 4.4, 24.4), lmask)

	# ---- 4. WEST WING: Climbers' Walking-Stave Wind Shelter & Porch (X[-24..-12], Z[+24..+40], y=0..4.8 m)
	k.call("wall", "ab.andesite", Vector3(-24.0, 0.0, 40.0), Vector3(-12.0, 0.0, 40.0), 4.4, 0.65, [
		{"u": 6.0, "w": 3.0, "y": 1.25, "h": 1.95, "orders": 1, "head": "point"},
	])
	Parts.window_mullions(k, Vector3(-18.0, 2.22, 40.0), 3.0, 1.95, false, true)
	k.call("bx", "ab.tuff.d", Vector3(-18.0, 3.30, 40.42), Vector3(3.46, 0.22, 0.40), false)
	k.call("wall", "ab.andesite", Vector3(-24.0, 0.0, 28.0), Vector3(-24.0, 0.0, 40.0), 4.4, 0.65, [])
	# Seal upper west passage transom (z=24.44..27.96) & add walnut tie-beams across east porch arches -> ZERO raw sky leaks!
	k.call("bx", "ab.andesite", Vector3(-24.0, 3.80, 26.20), Vector3(0.60, 1.12, 3.52), false)
	k.call("bx", "ab.walnut",   Vector3(-24.0, 3.18, 26.20), Vector3(0.70, 0.14, 3.56), false)
	k.call("wall", "ab.andesite", Vector3(-12.0, 0.0, 24.0), Vector3(-12.0, 0.0, 40.0), 4.4, 0.55, [
		{"u":  6.0, "w": 4.2, "y": -0.02, "h": 3.32, "orders": 1, "head": "point"},
		{"u": 12.0, "w": 3.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("bx", "ab.walnut", Vector3(-12.0, 2.94, 30.0), Vector3(0.36, 0.16, 4.10), false)
	k.call("bx", "ab.walnut", Vector3(-12.0, 2.86, 36.0), Vector3(0.36, 0.16, 3.30), false)
	k.call("bx", "ab.walnut", Vector3(-18.0, 4.52, 32.0), Vector3(12.6, 0.28, 16.6), true)
	k.call("bx", "ab.turf",   Vector3(-18.0, 4.74, 32.0), Vector3(11.8, 0.18, 15.8), false)
	for bz: float in [26.8, 30.8, 34.8, 38.2]:
		Parts.corbelled_beam(k, Vector3(-18.0, 4.18, bz), 11.4, true)
	for qx: float in [-24.0, -12.0]:
		for qz: float in [24.0, 40.0]:
			k.call("bx", "ab.basalt.d", Vector3(qx, 2.25, qz), Vector3(0.84, 4.50, 0.84), true)
	Parts.legged_bench(k, Vector3(-17.5, 0.0, 38.6), 4.6, false)
	Parts.legged_bench(k, Vector3(-22.6, 0.0, 33.5), 4.8, true)
	k.call("bx", "ab.rug",  Vector3(-18.0, 0.015, 32.0), Vector3(6.4, 0.024, 9.6), false)
	k.call("bx", "ab.felt", Vector3(-23.56, 2.15, 33.5), Vector3(0.08, 2.6, 5.2), false)
	k.call("bx", "ab.oak",  Vector3(-22.6, 0.36, 37.8), Vector3(1.1, 0.72, 0.78), true)
	k.call("bx", "ab.wool.b", Vector3(-22.6, 0.78, 37.8), Vector3(0.88, 0.14, 0.62), false)

	# ---- 5. EAST WING: SE Pack-Mule & Supply Hoist Deck (X[+12..+24], Z[+24..+40], Cliffside Loading Bay!)
	# Purpose-built gated South loading bay at x = 16.8..20.4, z = 39.75 so the Hoist Boom projects cleanly PAST the cliff!
	k.call("bx", "ab.basalt.d", Vector3(14.4, 0.65, 39.75), Vector3(4.8, 1.30, 0.54), true)
	k.call("bx", "ab.tuff",     Vector3(14.4, 1.34, 39.75), Vector3(4.88, 0.10, 0.62), false)
	k.call("bx", "ab.basalt.d", Vector3(22.1, 0.65, 39.75), Vector3(3.4, 1.30, 0.54), true)
	k.call("bx", "ab.tuff",     Vector3(22.1, 1.34, 39.75), Vector3(3.48, 0.10, 0.62), false)
	# Heavy dressed masonry loading-bay gateposts & removable walnut safety crossbars + iron loading chains!
	for gx_bay: float in [16.95, 20.25]:
		k.call("bx", "ab.andesite", Vector3(gx_bay, 0.80, 39.75), Vector3(0.68, 1.60, 0.72), true)
		k.call("bx", "ab.tuff",     Vector3(gx_bay, 1.66, 39.75), Vector3(0.76, 0.12, 0.80), false)
	k.call("bx", "ab.walnut", Vector3(18.6, 0.58, 39.75), Vector3(2.90, 0.14, 0.14), true)
	k.call("bx", "ab.walnut", Vector3(18.6, 1.18, 39.75), Vector3(2.90, 0.14, 0.14), true)
	k.call("bx", "ab.iron",   Vector3(18.6, 0.88, 39.75), Vector3(2.90, 0.06, 0.06), false)
	# Solid East cliff parapets (x = 23.75, 1.30 m tall)
	k.call("bx", "ab.basalt.d", Vector3(23.75, 0.65, 28.0), Vector3(0.54, 1.30, 8.0), true)
	k.call("bx", "ab.basalt.d", Vector3(23.75, 0.65, 36.2), Vector3(0.54, 1.30, 7.6), true)
	k.call("bx", "ab.tuff",     Vector3(23.75, 1.34, 28.0), Vector3(0.62, 0.10, 8.06), false)
	k.call("bx", "ab.tuff",     Vector3(23.75, 1.34, 36.2), Vector3(0.62, 0.10, 7.66), false)
	# SE Supply Hoist Davit mounted flush at the South Cliff Loading Bay (z = 38.6 -> boom hangs out over sheer drop at z = 41.7!)
	var hoist_rig := Parts.supply_hoist_davit(k, z, Vector3(18.6, 0.0, 38.6), lmask)
	z.set_meta("hoist_rig", hoist_rig)
	k.call("bx",  "ab.cedar.plank", Vector3(18.2, 0.032, 35.6), Vector3(6.8, 0.036, 7.2), false)
	k.call("bx",  "ab.oak",   Vector3(14.6, 0.42, 37.8), Vector3(1.5, 0.84, 1.1), true)
	k.call("bx",  "ab.reed",  Vector3(14.6, 1.04, 37.8), Vector3(1.1, 0.40, 0.86), false)
	k.call("bx",  "ab.oak",   Vector3(21.4, 0.34, 37.6), Vector3(1.1, 0.68, 0.92), true)
	k.call("bx",  "ab.wool.o",Vector3(21.4, 0.78, 37.6), Vector3(0.92, 0.20, 0.74), false)
	k.call("cyl", "ab.reed",  Vector3(21.0, 0.14, 33.4), 0.52, 0.28, 14, false)
	k.call("cyl", "ab.walnut",Vector3(22.4, 1.50, 33.2), 0.11, 3.00, 10, true)
	k.call("bx",  "ab.walnut",Vector3(21.9, 2.86, 33.2), Vector3(1.1, 0.12, 0.12), false)
	Parts.hanging_lamp(z, Vector3(21.5, 2.38, 33.2), 2.86, "ab.glow.fire", "ab.azure")
	Parts.legged_bench(k, Vector3(21.8, 0.0, 27.6), 3.4, true)

	# ---- 6. OWNED BOUNDARY WALL z = +24.0 (separating Gate Court from Eight-Spoked Kora Court!)
	k.call("wall", "ab.andesite", Vector3(-24.0, 0.0, 24.0), Vector3(24.0, 0.0, 24.0), 3.6, 0.65, [
		{"u":  6.0, "w": 3.6, "y": -0.02, "h": 3.12, "orders": 1, "head": "point"},
		{"u": 24.0, "w": 6.0, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
		{"u": 42.0, "w": 4.8, "y": -0.02, "h": 3.12, "orders": 1, "head": "point"},
	])
	# Continuous dressed ruddy-tuff wall coping spanning cleanly across the ENTIRE z=24 wall + arch flanking piers!
	k.call("bx", "ab.tuff", Vector3(-12.0, 3.68, 24.0), Vector3(24.0, 0.16, 0.78), false)
	k.call("bx", "ab.tuff", Vector3( 12.0, 3.68, 24.0), Vector3(24.0, 0.16, 0.78), false)
	for px_a: float in [-3.62, 3.62, 12.0]:
		k.call("bx", "ab.basalt.d", Vector3(px_a, 1.91, 24.0), Vector3(0.84, 3.82, 0.84), true)
		k.call("bx", "ab.tuff",     Vector3(px_a, 3.91, 24.0), Vector3(0.96, 0.18, 0.96), false)

	# ---- 7. Climbers' Walking-Stave Rack & 1.174 atm Barometer Stone + Dressed Arrival Court Devotional Niche!
	Parts.stave_rack_and_barometer(k, z, Vector3(-6.8, 0.0, 29.5), lmask)
	Parts.sculpted_amphora(k, Vector3(-9.4, 0.0, 29.8), "ab.terra", 0.92, true)
	Parts.sculpted_amphora(k, Vector3(-9.8, 0.0, 28.8), "ab.azure", 0.78, true)
	# Dressed Arrival Court Devotional Pilgrimage Niche (z=24.0 south face at x=-7.8 -> eliminates bare basalt backdrop in Shot 02!)
	k.call("bx", "ab.tuff",    Vector3(-7.8, 1.88, 24.34), Vector3(2.86, 2.36, 0.24), false)
	k.call("bx", "ab.azure.c", Vector3(-7.8, 1.92, 24.47), Vector3(2.36, 1.86, 0.08), false)
	k.call("bx", "ab.tuff",    Vector3(-7.8, 0.72, 24.54), Vector3(3.04, 0.16, 0.44), true)
	k.call("bx", "ab.walnut",  Vector3(-7.8, 3.12, 24.52), Vector3(3.16, 0.18, 0.44), false)
	k.call("cyl","ab.brass",   Vector3(-8.5, 0.88, 24.62), 0.11, 0.16, 10, false)
	k.call("cyl","ab.brass",   Vector3(-7.1, 0.88, 24.62), 0.11, 0.16, 10, false)
	k.call("cyl","ab.copper",  Vector3(-7.8, 0.86, 24.62), 0.15, 0.12, 12, false)
	var m_wax_g := mats_ref.call("mat", "ab.wax") as Material
	var m_flm_g := mats_ref.call("mat", "ab.glow.fire") as Material
	Parts.tapered_flame(z, Vector3(-8.5, 0.96, 24.62), 0.95, m_wax_g, m_flm_g, lmask, false)
	Parts.tapered_flame(z, Vector3(-7.1, 0.96, 24.62), 0.95, m_wax_g, m_flm_g, lmask, false)
	Parts.broken_wheel_relief(z, Vector3(-7.8, 2.02, 24.56), 0.54, false, lmask)
	Parts.wall_sconce(k, z, Vector3(-9.7, 2.35, 24.38), Vector3(0.0, 0.0, 1.0), lmask)
	Parts.wall_sconce(k, z, Vector3(-5.9, 2.35, 24.38), Vector3(0.0, 0.0, 1.0), lmask)
	Parts.legged_bench(k, Vector3( 6.4, 0.0, 29.6), 3.6, false)
	Parts.legged_bench(k, Vector3( 6.4, 0.0, 26.2), 3.2, false)
	Parts.bronze_brazier(k, z, Vector3( 6.8, 0.0, 32.0), 1.05, lmask, true)
	# Monumental Freestanding Broken Eight-Spoked Wheel Andesite Stele (Meshy PBR Hero Centerpiece!)
	var KMeshyG := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")
	if KMeshyG.has_prop("meshy_abora_broken_wheel_relief"):
		k.call("bx", "ab.basalt.d", Vector3(8.6, 0.16, 35.6), Vector3(2.20, 0.32, 1.24), true)
		k.call("bx", "ab.tuff",     Vector3(8.6, 0.36, 35.6), Vector3(2.04, 0.08, 1.10), false)
		KMeshyG.place(z, "meshy_abora_broken_wheel_relief", Vector3(8.6, 0.40, 35.6), -0.35, 2.20, true, true, lmask)

	# ---- 8. Active Lamps (2 lamps within 26-lamp total budget!)
	Parts.hanging_lamp(z, Vector3(  0.0, 4.30, 34.5), 4.86, "ab.glow.fire", "ab.azure")
	var l1: OmniLight3D = z.call("lamp", Vector3(  0.0, 4.10, 34.5), Color(1.00, 0.74, 0.42), 2.4, 15.0, false)
	z.call("lights_too", l1, ["ab_kora_court"])
	Parts.hanging_lamp(z, Vector3(-18.0, 3.62, 31.5), 4.36, "ab.glow.candle", "ab.azure")
	var l2: OmniLight3D = z.call("lamp", Vector3(-18.0, 3.45, 31.5), Color(1.00, 0.68, 0.34), 3.0, 14.0, true)
	z.call("lights_too", l2, ["ab_refuge"])

	# ---- 9. Interactive Prompts (Gadgets #1 & #2)
	z.call("u", "stave_barometer", Vector3(-6.2, 1.1, 29.5),
		"Claim Walking Stave & Read 1.174 atm Barometer Stone",
		func() -> void: host.call("action_stave_barometer"), "use", {"reach": 4.0})
	z.call("u", "supply_hoist", Vector3(18.6, 1.3, 38.2),
		"Crank SE Supply Hoist Davit Winch",
		func() -> void: host.call("action_crank_hoist"), "use", {"reach": 4.2})
