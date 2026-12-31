extends RefCounted
## ZONE III: victory_dukhang — SHADOWED OXBLOOD COMPRESSION NARTHEX (h = 3.1 m) ->
## MONUMENTAL 11.4 m CRIMSON-OCHRE VICTORY DUKHANG ASSEMBLY HALL (CROWNING SINGLE GILT CREST)!
## Houses:
##   - Untouched split dark-basalt Battlefield Oath-Stone of Sekriḍ dead-center at (0.0, +2.4, -22.0),
##     EXACT 0.0000 m plumb over the Resonant Chime Cistern beneath a solid 1.40 m basalt slab!
##   - Four-Armed Flashing Eye Statue Altar in the north apse (STATUES.md:22)
##   - Towering gilded & crimson-lacquer Walls of the Fallen (Xanadu syllabary bands, ZERO English!)
##   - Animated South Clerestory Louver Shutters & Crimson Sun-Shaft Beams (Cross-Zone Link #2!)
##   - Dawn-to-Dusk Eyes-Open Vigil Cushions & flickering butter-lamp candle tiers!
## Split cleanly across BOTH x = 0.0 AND z = -22.0 for airtight orthographic section cuts!

const SkPlan := preload("res://sekrid_monastery/sk_plan.gd")
const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Solid 1.40 m Basalt & Honed-Travertine Dukhang Floor Slab (y = +1.00 .. +2.40 m!)
	# Edge-to-edge quadrants across BOTH x = 0.0 AND z = -22.0 -> ZERO section-cut floor seams!
	k.call("bx", "sk.trav", Vector3( -7.0, 1.70, -19.0), Vector3(14.0, 1.40,  6.0), true)
	k.call("bx", "sk.trav", Vector3(  7.0, 1.70, -19.0), Vector3(14.0, 1.40,  6.0), true)
	k.call("bx", "sk.trav", Vector3( -7.0, 1.70, -27.0), Vector3(14.0, 1.40, 10.0), true)
	k.call("bx", "sk.trav", Vector3(  7.0, 1.70, -27.0), Vector3(14.0, 1.40, 10.0), true)
	# Narthex, Flashing Eye Sanctuary Apse & NW Vestibule floor slabs (edge-to-edge at x = 0.0!)
	k.call("bx", "sk.basalt", Vector3( -2.0, 1.70, -14.0), Vector3( 4.0, 1.40,  4.0), true)
	k.call("bx", "sk.basalt", Vector3(  2.0, 1.70, -14.0), Vector3( 4.0, 1.40,  4.0), true)
	k.call("bx", "sk.trav",   Vector3( -4.0, 1.70, -35.0), Vector3( 8.0, 1.40,  6.0), true)
	k.call("bx", "sk.trav",   Vector3(  4.0, 1.70, -35.0), Vector3( 8.0, 1.40,  6.0), true)
	k.call("bx", "sk.sand",   Vector3(-11.0, 1.70, -35.0), Vector3( 6.0, 1.40,  6.0), true)

	# Continuous section-cut poché strips inside the 1.40 m Dukhang slab behind x = 0.0 & z = -21.98!
	k.call("bx", "sk.poche", Vector3(-0.06, 1.68, -25.0), Vector3(0.14, 1.32, 26.0), false)
	k.call("bx", "sk.poche", Vector3( 0.00, 1.68, -21.98), Vector3(27.8, 1.32, 0.14), false)

	# ---- 2. SHADOWED OXBLOOD COMPRESSION NARTHEX (X[-4..+4], Z[-16..-12], y = 2.4..5.5 m, h = 3.1 m!)
	k.call("wall", "sk.oxblood", Vector3(-4.0, 2.4, -12.0), Vector3( 4.0, 2.4, -12.0), 3.1, 0.65, [
		{"u": 4.0, "w": 4.2, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.oxblood", Vector3(-4.0, 2.4, -16.0), Vector3(-4.0, 2.4, -12.0), 3.1, 0.60, [
		{"u": 2.0, "w": 2.2, "y": -0.02, "h": 2.68, "orders": 1, "head": "flat"},
	])
	k.call("wall", "sk.oxblood", Vector3( 4.0, 2.4, -16.0), Vector3( 4.0, 2.4, -12.0), 3.1, 0.60, [
		{"u": 2.0, "w": 2.2, "y": -0.02, "h": 2.68, "orders": 1, "head": "flat"},
	])
	# Tight low teak coffered ceiling at +5.50 m (+0.26 m roof deck -> +5.76 m!)
	k.call("bx", "sk.teak",     Vector3(-2.0, 5.62, -14.0), Vector3(4.0, 0.24, 4.40), true)
	k.call("bx", "sk.teak",     Vector3( 2.0, 5.62, -14.0), Vector3(4.0, 0.24, 4.40), true)
	k.call("bx", "sk.eave.red", Vector3(-2.0, 5.88, -13.6), Vector3(4.2, 0.26, 5.20), false)
	k.call("bx", "sk.eave.red", Vector3( 2.0, 5.88, -13.6), Vector3(4.2, 0.26, 5.20), false)
	k.call("bx", "sk.poche",    Vector3(-0.06, 5.68, -14.0), Vector3(0.14, 0.34, 4.20), false)

	# ---- 3. MONUMENTAL 11.4 m CRIMSON-OCHRE DUKHANG ASSEMBLY HALL & FLASHING EYE APSE!
	# South wall (owns z = -16.0, x = -14..+14, y = 2.4..13.8 m): Narthex portal + 3 HIGH CLERESTORY LOUVER WINDOWS!
	k.call("wall", "sk.crimson", Vector3(-14.0, 2.4, -16.0), Vector3( 14.0, 2.4, -16.0), 11.4, 0.72, [
		{"u": 14.0, "w": 4.0, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
		{"u":  7.0, "w": 3.4, "y":  5.60, "h": 3.60, "orders": 1, "head": "point"},
		{"u": 14.0, "w": 4.2, "y":  5.60, "h": 3.80, "orders": 1, "head": "point"},
		{"u": 21.0, "w": 3.4, "y":  5.60, "h": 3.60, "orders": 1, "head": "point"},
	])
	# West wall (owns x = -14.0, z = -32..-16): portal to Shang-Bronze Reliquary at z = -22.0!
	k.call("wall", "sk.crimson", Vector3(-14.0, 2.4, -32.0), Vector3(-14.0, 2.4, -16.0), 11.4, 0.72, [
		{"u": 10.0, "w": 3.2, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
	])
	# East wall (owns x = +14.0, z = -32..-16): portals to Mirror Workshop (z=-22) & Refectory (z=-30)!
	k.call("wall", "sk.crimson", Vector3( 14.0, 2.4, -32.0), Vector3( 14.0, 2.4, -16.0), 11.4, 0.72, [
		{"u":  2.0, "w": 2.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
		{"u": 10.0, "w": 3.2, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	# North wall flanking the Flashing Eye Sanctuary Apse (shortened cleanly into corner piers -> ZERO open end-cap backs!)
	k.call("wall", "sk.crimson", Vector3(-13.6, 2.4, -32.0), Vector3( -8.4, 2.4, -32.0), 11.4, 0.70, [
		{"u": 2.6, "w": 2.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(  8.4, 2.4, -32.0), Vector3( 13.6, 2.4, -32.0), 11.4, 0.70, [])
	# Solid corner triumphal archway piers sealing all wall joints at x=+-8 & x=+-14, z=-32!
	for px_c: float in [-13.9, -8.0, 8.0, 13.9]:
		k.call("bx", "sk.crimson", Vector3(px_c, 8.08, -32.0), Vector3(1.16, 11.40, 1.16), true)
		k.call("bx", "sk.oxblood", Vector3(px_c, 2.94, -32.0), Vector3(1.28,  1.08, 1.28), false)
	# North Apse (flashing_eye_sanctuary: X[-8..+8], Z[-38..-32], h = 11.4 m!)
	k.call("wall", "sk.crimson", Vector3( -8.0, 2.4, -38.0), Vector3(  8.0, 2.4, -38.0), 11.4, 0.72, [])
	k.call("wall", "sk.crimson", Vector3( -8.0, 2.4, -38.0), Vector3( -8.0, 2.4, -32.4), 11.4, 0.65, [
		{"u": 2.8, "w": 2.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("wall", "sk.crimson", Vector3(  8.0, 2.4, -38.0), Vector3(  8.0, 2.4, -32.4), 11.4, 0.65, [])
	# NW Vestibule (dukhang_west_vestibule: X[-14..-8], Z[-38..-32], h = 4.6 m -> ceiling +7.0 m!)
	# Owns x=-14.0 postern to Acoustic Archive; Zone VIII owns z=-38.0 doorway into NW Crypt Stair!
	k.call("wall", "sk.oxblood", Vector3(-14.0, 2.4, -38.0), Vector3(-14.0, 2.4, -32.4), 4.6, 0.65, [
		{"u": 2.8, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	k.call("bx", "sk.teak", Vector3(-11.2, 7.12, -35.0), Vector3(6.0, 0.24, 6.2), true)
	k.call("bx", "sk.eave.red", Vector3(-11.3, 7.38, -35.0), Vector3(6.2, 0.26, 6.4), false)

	# Section-cut poché plugs in Dukhang walls & ceilings!
	k.call("bx", "sk.poche", Vector3(-0.06,  6.70, -16.0), Vector3(0.14,  2.40, 0.50), false)
	k.call("bx", "sk.poche", Vector3(-0.06,  8.10, -38.0), Vector3(0.14, 11.20, 0.50), false)
	k.call("bx", "sk.poche", Vector3(-14.0,  9.90, -21.98), Vector3(0.50,  7.60, 0.14), false)
	k.call("bx", "sk.poche", Vector3( 14.0,  9.90, -21.98), Vector3(0.50,  7.60, 0.14), false)

	# ---- 4. DUKHANG MONSOON-TEAK COLONNADE, COFFERED CEILING & MONASTERY'S SINGLE GILT ROOF CROWN!
	# Six soaring dark-teak & crimson-saffron pillars framing the Battlefield Oath-Stone nave!
	for sx: float in [-8.2, 8.2]:
		for pz: float in [-19.2, -25.4, -31.0]:
			k.call("bx",  "sk.oxblood", Vector3(sx, 2.88, pz), Vector3(1.16, 0.96, 1.16), true)
			k.call("cyl", "sk.teak",    Vector3(sx, 8.10, pz), 0.44, 9.60, 12, true)
			k.call("bx",  "sk.saffron", Vector3(sx, 12.60, pz), Vector3(1.24, 0.42, 1.24), false)
			k.call("bx",  "sk.gilt",    Vector3(sx, 12.92, pz), Vector3(1.42, 0.22, 1.42), false)
		# Longitudinal upper crimson-and-teak nave tie-beam carrying ceiling coffers
		k.call("bx", "sk.cedar",   Vector3(sx, 13.32, -24.0), Vector3(0.72, 0.62, 15.8), false)
		k.call("bx", "sk.saffron", Vector3(sx, 12.94, -24.0), Vector3(0.84, 0.12, 15.8), false)
	# Transverse ceiling beams across the 28 m nave + carved timber wall corbels!
	for bz: float in [-19.2, -25.4, -31.0]:
		k.call("bx", "sk.cedar", Vector3(0.0, 13.32, bz), Vector3(27.2, 0.56, 0.64), false)
		k.call("bx", "sk.teak",  Vector3(-13.12, 12.78, bz), Vector3(0.96, 0.52, 0.72), false)
		k.call("bx", "sk.teak",  Vector3( 13.12, 12.78, bz), Vector3(0.96, 0.52, 0.72), false)
	# Coffered ceiling slabs at y = +13.80 m (split cleanly at x = 0.0 & z = -22.0!)
	k.call("bx", "sk.teak", Vector3(-7.0, 13.88, -19.0), Vector3(14.6, 0.28,  6.4), true)
	k.call("bx", "sk.teak", Vector3( 7.0, 13.88, -19.0), Vector3(14.6, 0.28,  6.4), true)
	k.call("bx", "sk.teak", Vector3(-7.0, 13.88, -27.0), Vector3(14.6, 0.28, 10.4), true)
	k.call("bx", "sk.teak", Vector3( 7.0, 13.88, -27.0), Vector3(14.6, 0.28, 10.4), true)
	k.call("bx", "sk.teak", Vector3(-4.0, 13.88, -35.0), Vector3( 8.6, 0.28,  6.4), true)
	k.call("bx", "sk.teak", Vector3( 4.0, 13.88, -35.0), Vector3( 8.6, 0.28,  6.4), true)
	# Deep red-tiled monsoon roof skirt & SINGLE GILDED ROOF CROWN (gilt crest <= +14.48 m -> clears +14.8 m Belfry!)
	k.call("bx", "sk.eave.red", Vector3(-7.2, 14.12, -24.0), Vector3(15.2, 0.24, 17.8), false)
	k.call("bx", "sk.eave.red", Vector3( 7.2, 14.12, -24.0), Vector3(15.2, 0.24, 17.8), false)
	k.call("bx", "sk.eave.red", Vector3(-4.2, 14.12, -35.2), Vector3( 9.0, 0.24,  7.0), false)
	k.call("bx", "sk.eave.red", Vector3( 4.2, 14.12, -35.2), Vector3( 9.0, 0.24,  7.0), false)
	# THE MONASTERY'S SOLE GILDED ASSEMBLY-HALL CROWN (centered directly over the Oath-Stone!)
	k.call("bx", "sk.gilt", Vector3(0.0, 14.28, -22.0), Vector3(11.6, 0.18, 10.4), false)
	k.call("bx", "sk.gilt", Vector3(0.0, 14.42, -22.0), Vector3( 5.8, 0.16,  5.2), false)

	# Upper glazed teal solar-frieze band running around the crimson Dukhang nave (staggered X -> ZERO coplanar!)
	k.call("bx", "sk.teal",    Vector3(-13.60, 7.60, -24.0), Vector3(0.08, 0.52, 15.2), false)
	k.call("bx", "sk.teal",    Vector3( 13.60, 7.60, -24.0), Vector3(0.08, 0.52, 15.2), false)
	k.call("bx", "sk.saffron", Vector3(-13.55, 7.94, -24.0), Vector3(0.12, 0.14, 15.2), false)
	k.call("bx", "sk.saffron", Vector3( 13.55, 7.94, -24.0), Vector3(0.12, 0.14, 15.2), false)

	# Carved Crimson, Teak & Gilt Apse Sanctuary Reredos Backdrop behind Four-Armed Flashing Eye Statue!
	k.call("bx", "sk.oxblood", Vector3( 0.0, 6.40, -37.45), Vector3(9.6, 8.0, 0.36), false)
	k.call("bx", "sk.gilt",    Vector3( 0.0, 10.48, -37.38), Vector3(10.0, 0.24, 0.44), false)
	k.call("bx", "sk.teal",    Vector3( 0.0, 9.95, -37.24), Vector3(8.8, 0.62, 0.12), false)
	for rx_r: float in [-4.5, 4.5]:
		k.call("bx", "sk.gilt", Vector3(rx_r, 6.40, -37.26), Vector3(0.32, 7.8, 0.32), false)
	for rz_r: float in [4.2, 6.2, 8.2]:
		k.call("bx", "sk.band", Vector3(0.0, rz_r, -37.24), Vector3(8.4, 0.32, 0.08), false)

	# ---- 5. HERO CENTERPIECES: BATTLEFIELD OATH-STONE, FOUR-ARMED FLASHING EYE STATUE & WALLS OF THE FALLEN!
	var oath_n: Node3D = Parts.oath_stone(k, z, Vector3(SkPlan.OATH_STONE_XZ.x, 2.40, SkPlan.OATH_STONE_XZ.y), lmask)
	var statue_rig: Dictionary = Parts.flashing_eye_statue(k, z, Vector3(0.0, 2.40, -35.0), lmask)

	# Towering Walls of the Fallen flanking West & East walls (north & south of side portals!)
	Parts.wall_of_the_fallen(k, z, Vector3(-13.45, 2.40, -27.6),  1.0, 6.4, lmask)
	Parts.wall_of_the_fallen(k, z, Vector3( 13.45, 2.40, -26.8), -1.0, 4.8, lmask)
	Parts.wall_of_the_fallen(k, z, Vector3(-13.45, 2.40, -18.2),  1.0, 3.6, lmask)
	Parts.wall_of_the_fallen(k, z, Vector3( 13.45, 2.40, -18.2), -1.0, 3.6, lmask)

	# Crimson-ochre vigil runner carpets & low saffron meditation cushions for Dawn-to-Dusk Eyes-Open Chant Vigil!
	k.call("bx", "sk.rug", Vector3(-4.2, 2.416, -24.0), Vector3(2.8, 0.022, 11.4), false)
	k.call("bx", "sk.rug", Vector3( 4.2, 2.416, -24.0), Vector3(2.8, 0.022, 11.4), false)
	for cz: float in [-19.4, -22.0, -24.6, -27.2]:
		for sx: float in [-4.2, 4.2]:
			k.call("bx", "sk.saffron.c", Vector3(sx, 2.48, cz), Vector3(0.92, 0.12, 0.78), false)
	# Narthex disarmament threshold bronze bowl reminding visitors no steel enters!
	k.call("cyl", "sk.oxblood", Vector3(-2.6, 2.86, -14.0), 0.36, 0.92, 10, true)
	k.call("cyl", "sk.brass",   Vector3(-2.6, 3.38, -14.0), 0.42, 0.12, 12, false)

	# ---- 6. CROSS-ZONE LINK #2: ANIMATED SOUTH CLERESTORY LOUVERS & ADDITIVE VOLUMETRIC SUN-SHAFT BEAMS!
	# Anchored DIRECTLY at the 3 real South Clerestory stained-glass panes (y=9.80, z=-16.05 -> Oath-Stone y=3.1, z=-21.6)!
	var louver_leaves: Array[Node3D] = []
	var sun_beams: Array[MeshInstance3D] = []
	var beam_mat: ShaderMaterial = Parts.volumetric_beam_mat(Color(1.00, 0.74, 0.38), 1.05)

	for wx: float in [-7.0, 0.0, 7.0]:
		# Glowing crimson-stained clerestory glass panes recessed cleanly inside South wall!
		var pane := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(3.2 if wx != 0.0 else 4.0, 3.4, 0.08)
		pane.mesh = pbm; pane.material_override = mats_ref.call("mat", "sk.glass.prism") as Material
		pane.position = Vector3(wx, 9.80, -15.88); pane.layers = lmask
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(pane)
		# Pivoting dark-teak louvered shutters
		var luv := Node3D.new()
		luv.position = Vector3(wx, 9.80, -16.36)
		z.add_child(luv)
		for si in 5:
			var slat := MeshInstance3D.new()
			var sbm := BoxMesh.new(); sbm.size = Vector3(3.1 if wx != 0.0 else 3.9, 0.56, 0.07)
			slat.mesh = sbm; slat.material_override = mats_ref.call("mat", "sk.teak") as Material
			slat.position = Vector3(0.0, (float(si) - 2.0) * 0.62, 0.0); slat.layers = lmask
			luv.add_child(slat)
		louver_leaves.append(luv)
		# Additive Fresnel volumetric sun-shaft anchored flush inside the real clerestory window -> slants cleanly onto Oath-Stone!
		var p_top := Vector3(wx, 9.72, -16.02)
		var p_bot := Vector3(wx * 0.66, 3.10, -21.55)
		var axis_v := p_top - p_bot
		var b_len := axis_v.length()
		var b_y := axis_v.normalized()
		var b_x := Vector3.RIGHT.cross(b_y)
		if b_x.length() < 0.01:
			b_x = Vector3.FORWARD.cross(b_y)
		b_x = b_x.normalized()
		var b_z := b_x.cross(b_y).normalized()
		var bm_mi := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 1.08 if wx == 0.0 else 0.86
		bcm.bottom_radius = 1.82 if wx == 0.0 else 1.46
		bcm.height = b_len
		bcm.radial_segments = 18
		bcm.cap_top = false; bcm.cap_bottom = false
		bm_mi.mesh = bcm; bm_mi.material_override = beam_mat
		bm_mi.transform = Transform3D(Basis(b_x, b_y, b_z), (p_top + p_bot) * 0.5)
		bm_mi.layers = lmask; bm_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(bm_mi); sun_beams.append(bm_mi)

	# ---- 7. Dramatic 3-Tier Dukhang Lighting (6 active lamps within budget!)
	# 1 Shadowed Hero Clerestory Sun-Beam Lamp raking down onto the Battlefield Oath-Stone +
	# 1 Statue Altar Golden Key + 2 Recessed Fallen-Wall Butter-Lamp Warm Washes + 2 Crimson Chandelier Lanterns!
	var clerestory_lamp: OmniLight3D = z.call("lamp", Vector3(0.0, 8.80, -19.2), Color(1.00, 0.68, 0.36), 6.2, 26.0, true)
	var altar_lamp: OmniLight3D = z.call("lamp", Vector3(0.0, 8.60, -32.2), Color(1.00, 0.78, 0.40), 7.4, 22.0, false)
	var west_wall_lamp: OmniLight3D = z.call("lamp", Vector3(-11.2, 5.20, -26.8), Color(1.00, 0.54, 0.20), 4.6, 15.0, false)
	var east_wall_lamp: OmniLight3D = z.call("lamp", Vector3( 11.2, 5.20, -26.8), Color(1.00, 0.54, 0.20), 4.6, 15.0, false)
	Parts.hanging_lamp(z, Vector3(-4.2, 8.60, -22.0), 13.70, "sk.glow.crimson", "crimson")
	var ch_w: OmniLight3D = z.call("lamp", Vector3(-4.2, 8.35, -22.0), Color(1.00, 0.52, 0.22), 5.2, 20.0, false)
	Parts.hanging_lamp(z, Vector3( 4.2, 8.60, -22.0), 13.70, "sk.glow.crimson", "crimson")
	var ch_e: OmniLight3D = z.call("lamp", Vector3( 4.2, 8.35, -22.0), Color(1.00, 0.52, 0.22), 5.2, 20.0, false)
	# Twin flanking Narthex lotus lamps (leaving dead-center x=0 ceremonial sightline to Oath-Stone & Statue crystal clear!)
	Parts.hanging_lamp(z, Vector3(-2.55, 4.92, -14.0), 5.50, "sk.glow.crimson", "crimson")
	Parts.hanging_lamp(z, Vector3( 2.55, 4.92, -14.0), 5.50, "sk.glow.crimson", "crimson")
	Parts.hanging_lamp(z, Vector3(-4.6, 8.40, -34.2), 13.70, "sk.glow.candle", "crimson")
	Parts.hanging_lamp(z, Vector3( 4.6, 8.40, -34.2), 13.70, "sk.glow.candle", "crimson")

	z.set_meta("dukhang_rig", {
		"louvers": louver_leaves,
		"beams": sun_beams,
		"beam_mat": beam_mat,
		"clerestory_lamp": clerestory_lamp,
		"altar_lamp": altar_lamp,
		"vigil_lamps": [west_wall_lamp, east_wall_lamp, ch_w, ch_e],
		"statue": statue_rig,
	})

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "oath_stone", Vector3(0.0, 3.6, -19.8), "Lay palm on the Battlefield Oath-Stone of Sekriḍ", func() -> void:
		host.call("action_touch_oath_stone")
	, "use", {"shapes": [oath_n]})
	z.call("u", "flashing_eye_statue", Vector3(0.0, 3.6, -32.2), "Place a Copper Eye-Disc before the Four-Armed Flashing Eye Statue", func() -> void:
		host.call("action_offer_eye_disc")
	, "use", {"shapes": [statue_rig["root"]]})
	z.call("u", "wall_of_the_fallen", Vector3(-12.2, 3.8, -27.2), "Trace the carved syllabary bands on the Wall of the Fallen", func() -> void:
		host.call("action_read_fallen_wall")
	, "read")
