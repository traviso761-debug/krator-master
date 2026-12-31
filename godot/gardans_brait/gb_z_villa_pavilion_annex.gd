extends RefCounted
## ZONE VII: villa_pavilion_annex — Merchant Summer-Villa Boundary Tea Pavilion (xa_rill_garden wall!),
## Diverted Turquoise Marble Rills (physically shifting with Cross-Zone Link #2 Water-Weir!),
## Gilded Tea Samovar & Sealed Court Letter (Role-Flag Gate: gardans.villa_coded_letter!),
## and Secret Heir-Emissary Parley Room with Private Lake-Launch Iron Postern!
## All slabs & walls straddling z = +3.10 split cleanly at z = +3.09 / +3.11 for airtight Shot 19 cut!

const Parts := preload("res://gardans_brait/gb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Walkable Terraced Floors & Solid Bedrock Poché Underneath (edge-to-edge at z = +3.10!)
	k.call("bx", "gb.trav",   Vector3(21.0,  0.95, -0.45), Vector3( 6.0, 0.50,  7.10), true)
	k.call("bx", "gb.trav",   Vector3(21.0,  0.95,  3.55), Vector3( 6.0, 0.50,  0.90), true)
	k.call("bx", "gb.marble", Vector3(33.0,  0.95, -0.45), Vector3(18.0, 0.50,  7.10), true)
	k.call("bx", "gb.marble", Vector3(33.0,  0.95,  8.55), Vector3(18.0, 0.50, 10.90), true)
	k.call("bx", "gb.marble", Vector3(33.0,  0.95, 23.0),  Vector3(18.0, 0.50, 18.0), true)

	# Solid bluff bedrock poché beneath Zone VII (y = -7.00 .. +1.188 m, continuous right across z = +3.10 -> ZERO Shot 20 east sky slit & 0 coplanar!)
	k.call("bx", "gb.poche",  Vector3(30.0, -2.906,  5.02), Vector3(23.90, 8.188, 17.94), false)
	k.call("bx", "gb.poche",  Vector3(33.0, -2.906, 22.97), Vector3(17.90, 8.188, 17.88), false)

	# ---- 2. East Cloister-to-Villa Rill Terrace Link (8-riser stone stair +2.4 -> +1.2 m!)
	k.call("bx", "gb.trav", Vector3(18.25, 1.80, 0.0), Vector3(0.75, 1.20, 3.70), true)
	k.call("stair_flight", "gb.trav", Vector3(18.5, 2.40, 0.0), Vector3(23.5, 1.20, 0.0), 3.60, 8)
	k.call("bx", "gb.trav", Vector3(23.62, 1.05, 0.0), Vector3(0.76, 0.30, 3.70), true)
	k.call("wall", "gb.trav", Vector3(18.0, 1.2, -4.0), Vector3(24.0, 1.2, -4.0), 4.8, 0.55, [])
	k.call("wall", "gb.trav", Vector3(18.0, 1.2,  4.0), Vector3(24.0, 1.2,  4.0), 4.8, 0.55, [])
	k.call("bx", "gb.walnut", Vector3(21.0, 6.10, -0.56), Vector3(6.4, 0.28, 7.28), true)
	k.call("bx", "gb.walnut", Vector3(21.0, 6.10,  3.66), Vector3(6.4, 0.28, 1.08), true)
	k.call("bx", "gb.walnut", Vector3(21.0, 6.28,  3.10), Vector3(6.4, 0.08, 0.42), false)

	# ---- 3. Secret Heir-Emissary Parley Room & Deep Recessed Lake-Launch Iron Postern (X[+24..+42], Z[-4..+14], h = 4.4 m)
	k.call("wall", "gb.plaster", Vector3(24.0, 1.2, -4.0), Vector3(42.0, 1.2, -4.0), 4.4, 0.60, [])
	k.call("wall", "gb.plaster", Vector3(24.0, 1.2, -4.0), Vector3(24.0, 1.2, 14.0), 4.4, 0.60, [
		{"u": 4.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.plaster", Vector3(42.0, 1.2, -4.0), Vector3(42.0, 1.2, 14.0), 4.4, 0.65, [
		{"u": 13.5, "w": 3.4, "y": 1.00, "h": 2.15, "orders": 1, "head": "point"},
	])
	# Full-height 5.2 m Divider Wall between Emissary Parley Room & taller Villa Tea Pavilion
	k.call("wall", "gb.plaster", Vector3(24.0, 1.2, 14.0), Vector3(42.0, 1.2, 14.0), 5.2, 0.60, [
		{"u": 9.0, "w": 2.6, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
	])
	k.call("bx", "gb.poche", Vector3(24.0, 3.42, 3.02), Vector3(0.42, 4.48, 0.14), false)
	k.call("bx", "gb.poche", Vector3(42.0, 3.42, 3.02), Vector3(0.44, 4.48, 0.14), false)
	# Coffered roof cap over Parley Room (trimmed 16 cm short of z=14.0 divider wall)
	k.call("bx", "gb.walnut", Vector3(33.0, 5.70, -0.56), Vector3(18.48, 0.28,  7.28), true)
	k.call("bx", "gb.walnut", Vector3(33.0, 5.70,  8.48), Vector3(18.48, 0.28, 10.72), true)
	k.call("bx", "gb.roof.tile", Vector3(33.0, 5.90, -0.47), Vector3(18.0, 0.16,  7.06), false)
	k.call("bx", "gb.roof.tile", Vector3(33.0, 5.90,  8.45), Vector3(18.0, 0.16, 10.62), false)
	k.call("bx", "gb.walnut", Vector3(33.0, 5.88,  3.10), Vector3(18.48, 0.08,  0.42), false)
	# Parley Room Architectural Craft: dark smoked-oak coffer beams, walnut dado panelling & indigo tapestries!
	for px_b: float in [27.5, 33.0, 38.5]:
		k.call("bx", "gb.oak.d",  Vector3(px_b, 5.40,  5.0), Vector3(0.32, 0.28, 17.2), false)
		k.call("bx", "gb.gilt",   Vector3(px_b, 5.24,  5.0), Vector3(0.14, 0.04, 17.0), false)
		k.call("bx", "gb.walnut", Vector3(px_b, 5.16, -3.46),Vector3(0.28, 0.24,  0.42), false)
		k.call("bx", "gb.walnut", Vector3(px_b, 5.16, 13.46),Vector3(0.28, 0.24,  0.42), false)
		k.call("bx", "gb.walnut", Vector3(px_b, 3.36, -3.62),Vector3(0.38, 4.30,  0.16), false)
	k.call("bx", "gb.cedar",  Vector3(33.0, 1.78, -3.64), Vector3(16.6, 1.16, 0.10), false)
	k.call("bx", "gb.cedar",  Vector3(41.60, 1.78, -0.4), Vector3(0.10, 1.16, 6.20), false)
	k.call("bx", "gb.kashi",  Vector3(33.0, 4.78, -3.64), Vector3(16.6, 0.36, 0.08), false)
	k.call("bx", "gb.kashi",  Vector3(41.60,4.78,  5.0),  Vector3(0.08, 0.36, 16.6), false)
	for tx: float in [29.8, 36.2]:
		k.call("bx", "gb.indigo.c", Vector3(tx, 3.45, -3.56), Vector3(2.20, 2.05, 0.06), false)
		k.call("bx", "gb.gilt",     Vector3(tx, 4.52, -3.54), Vector3(2.42, 0.08, 0.10), false)

	# GENUINELY RECESSED 0.65 m DEEP STONE-AND-WALNUT IRON POSTERN ALCOVE (thick projecting stone cheeks & hood!)
	k.call("bx", "gb.trav.d",   Vector3(41.22, 2.86, 3.24), Vector3(0.84, 3.34, 0.62), true)
	k.call("bx", "gb.trav.d",   Vector3(41.22, 2.86, 5.76), Vector3(0.84, 3.34, 0.62), true)
	k.call("bx", "gb.trav.d",   Vector3(41.22, 4.52, 4.50), Vector3(0.88, 0.44, 3.16), false)
	k.call("bx", "gb.kashi",    Vector3(40.76, 4.52, 4.50), Vector3(0.08, 0.24, 2.80), false)
	k.call("bx", "gb.walnut",   Vector3(41.58, 2.66, 3.60), Vector3(0.24, 2.94, 0.16), false)
	k.call("bx", "gb.walnut",   Vector3(41.58, 2.66, 5.40), Vector3(0.24, 2.94, 0.16), false)
	k.call("bx", "gb.bronze.d", Vector3(41.60, 2.55, 4.50), Vector3(0.14, 2.68, 1.66), true)
	k.call("bx", "gb.iron",     Vector3(41.52, 2.55, 4.50), Vector3(0.08, 2.46, 1.42), false)
	for sy: float in [1.95, 2.55, 3.15]:
		k.call("bx", "gb.brass", Vector3(41.46, sy, 4.50), Vector3(0.06, 0.07, 1.36), false)
	k.call("cyl", "gb.gilt",    Vector3(41.42, 2.38, 4.92), 0.085, 0.05, 10, false)
	# Maritime dispatch crate, coiled hemp rope & glowing brass ship-lantern beside recessed Postern alcove!
	k.call("bx",  "gb.oak",       Vector3(40.4, 1.52, 2.2), Vector3(0.84, 0.64, 0.72), true)
	k.call("cyl", "gb.reed",      Vector3(40.5, 1.34, 1.2), 0.34, 0.28, 12, false)
	k.call("cyl", "gb.brass",     Vector3(40.4, 1.98, 2.2), 0.11, 0.28, 10, false)
	k.call("cyl", "gb.glow.fire", Vector3(40.4, 1.98, 2.2), 0.08, 0.18, 10, false)

	# CENTERPIECE CONSPIRACY PARLEY TABLE + Floor Cushions (strictly clear of standing emissaries!) + Standing Brass Candelabra!
	k.call("bx", "gb.rug", Vector3(33.0, 1.216, 5.2), Vector3(9.6, 0.020, 8.8), false)
	Parts.parley_table(k, Vector3(33.0, 1.20, 5.2))
	for c_off: Vector3 in [
		Vector3(31.4, 1.20, 4.2), Vector3(34.6, 1.20, 4.2),
		Vector3(31.4, 1.20, 6.2), Vector3(34.6, 1.20, 6.2),
	]:
		k.call("cyl", "gb.brocade",   c_off + Vector3(0, 0.12, 0), 0.42, 0.22, 12, false)
		k.call("cyl", "gb.saffron.c", c_off + Vector3(0, 0.24, 0), 0.34, 0.06, 12, false)
	# Twin tall standing brass floor candelabra & diplomatic map credenza dressing bare Parley Room marble margins!
	for cp_x: float in [26.2, 39.2]:
		k.call("cyl", "gb.bronze.d",  Vector3(cp_x, 1.96, 8.8), 0.055, 1.48, 8, false)
		k.call("cyl", "gb.trav.d",    Vector3(cp_x, 1.28, 8.8), 0.24,  0.14, 10, true)
		k.call("cyl", "gb.gilt",      Vector3(cp_x, 2.72, 8.8), 0.16,  0.06, 10, false)
		k.call("cyl", "gb.glow.fire", Vector3(cp_x, 2.92, 8.8), 0.06,  0.22, 8, false)
	Parts.writing_desk(k, Vector3(36.8, 1.20, 12.6), 2.8)
	# Carved wooden fretwork privacy screen shielding the west doorway
	k.call("bx", "gb.walnut", Vector3(26.8, 2.38, 1.8), Vector3(0.14, 2.36, 3.2), true)
	k.call("bx", "gb.kashi",  Vector3(26.8, 3.58, 1.8), Vector3(0.18, 0.14, 3.2), false)
	# Plush brocade diplomatic divan & gilt-bound maritime map chest along north wall!
	k.call("bx", "gb.walnut",   Vector3(32.5, 1.56, -2.5), Vector3(5.6, 0.72, 1.30), true)
	k.call("bx", "gb.indigo.c", Vector3(32.5, 1.98, -2.5), Vector3(5.3, 0.16, 1.16), false)
	k.call("bx", "gb.saffron.c",Vector3(30.2, 2.12, -2.5), Vector3(0.55, 0.24, 0.92), false)
	k.call("bx", "gb.saffron.c",Vector3(34.8, 2.12, -2.5), Vector3(0.55, 0.24, 0.92), false)
	Parts.archival_chest(k, Vector3(38.6, 1.20, -2.2), "gb.walnut", "gb.gilt")
	Parts.scroll_shelf(k, Vector3(26.5, 1.20, -3.22), 3.4, true)

	# ---- 4. Luxurious Merchant Summer-Villa Rill-Garden Tea Pavilion (X[+24..+42], Z[+14..+32], h = 5.2 m!)
	k.call("wall", "gb.trav", Vector3(24.0, 1.2, 14.0), Vector3(24.0, 1.2, 32.0), 5.2, 0.60, [
		{"u": 12.0, "w": 3.4, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(24.0, 1.2, 32.0), Vector3(42.0, 1.2, 32.0), 5.2, 0.60, [
		{"u":  5.0, "w": 3.6, "y": 0.90, "h": 2.95, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 3.6, "y": 0.90, "h": 2.95, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(42.0, 1.2, 14.0), Vector3(42.0, 1.2, 32.0), 5.2, 0.60, [
		{"u":  5.0, "w": 3.8, "y": 0.90, "h": 3.05, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 3.8, "y": 0.90, "h": 3.05, "orders": 1, "head": "point"},
	])
	# Stepped Pyramidal Turquoise-and-Gilt Xanadu Pavilion Lantern Roof
	k.call("bx", "gb.walnut", Vector3(33.0, 6.52, 23.0), Vector3(18.8, 0.30, 18.8), true)
	k.call("bx", "gb.kashi",  Vector3(33.0, 6.84, 23.0), Vector3(16.8, 0.36, 16.8), false)
	k.call("bx", "gb.kashi",  Vector3(33.0, 7.30, 23.0), Vector3(12.2, 0.44, 12.2), false)
	k.call("bx", "gb.walnut", Vector3(33.0, 7.86, 23.0), Vector3( 6.8, 0.68,  6.8), false)
	k.call("bx", "gb.kashi",  Vector3(33.0, 8.38, 23.0), Vector3( 5.4, 0.38,  5.4), false)
	k.call("cyl", "gb.gilt",  Vector3(33.0, 8.95, 23.0), 0.14, 0.85, 10, false)
	# Turquoise-Inlaid Coffered Walnut Pavilion Ceiling (bespoke aristocratic craft — NOT copy-paste red palace beams!)
	for vx_b: float in [27.5, 33.0, 38.5]:
		k.call("bx", "gb.walnut", Vector3(vx_b, 6.20, 23.0), Vector3(0.36, 0.32, 17.2), false)
		k.call("bx", "gb.gilt",   Vector3(vx_b, 6.02, 23.0), Vector3(0.16, 0.05, 17.0), false)
		k.call("bx", "gb.walnut", Vector3(vx_b, 5.94, 14.56),Vector3(0.32, 0.26,  0.46), false)
		k.call("bx", "gb.walnut", Vector3(vx_b, 5.94, 31.44),Vector3(0.32, 0.26,  0.46), false)
		if absf(vx_b - 33.0) > 0.5:
			k.call("bx", "gb.trav.d", Vector3(vx_b, 3.74, 14.38),Vector3(0.46, 5.08,  0.18), false)
			k.call("bx", "gb.trav",   Vector3(vx_b, 1.36, 14.40),Vector3(0.58, 0.32,  0.26), false)
	for vz_c: float in [18.2, 23.0, 27.8]:
		k.call("bx", "gb.walnut", Vector3(33.0, 6.22, vz_c), Vector3(17.2, 0.26, 0.32), false)
		k.call("bx", "gb.kashi",  Vector3(33.0, 6.34, vz_c), Vector3(16.6, 0.06, 0.20), false)
	k.call("bx", "gb.kashi", Vector3(33.0, 5.54, 14.36), Vector3(16.8, 0.42, 0.08), false)
	k.call("bx", "gb.kashi", Vector3(41.64,5.54, 23.0),  Vector3(0.08, 0.42, 16.8), false)
	# Harmonized Cut-Stone & Glazed-Turquoise Architrave Framing the North Parley Archway (NO clashing wood rectangle over plaster arch!)
	k.call("bx", "gb.trav.d", Vector3(31.50, 2.74, 14.36), Vector3(0.28, 3.08, 0.18), false)
	k.call("bx", "gb.trav.d", Vector3(34.50, 2.74, 14.36), Vector3(0.28, 3.08, 0.18), false)
	k.call("bx", "gb.trav.d", Vector3(33.00, 4.38, 14.38), Vector3(3.36, 0.28, 0.22), false)
	k.call("bx", "gb.kashi",  Vector3(33.00, 4.62, 14.38), Vector3(3.12, 0.20, 0.14), false)

	# Seamless Recessed Marble Rill Channel (RAISED flanking curbs + recessed wet stone bed + overlapping translucent water -> ZERO white hairline seam!)
	k.call("bx", "gb.trav.d",   Vector3(33.0, 1.28, 27.76), Vector3(16.6, 0.18, 0.30), false)   # North raised stone curb (top = 1.37!)
	k.call("bx", "gb.trav.d",   Vector3(33.0, 1.28, 29.04), Vector3(16.6, 0.18, 0.30), false)   # South raised stone curb (top = 1.37!)
	k.call("bx", "gb.basalt.d", Vector3(33.0, 1.245, 28.40), Vector3(16.4, 0.06, 1.06), false)  # Dark wet basalt channel bed (top = 1.275!)
	# Carved Bronze Lotus Fountain Spout Plinth feeding water at west end (x = 24.8) & Pierced Brass Drain Grate at east end (x = 41.1)!
	k.call("bx",  "gb.trav.d",   Vector3(24.92, 1.62, 28.40), Vector3(0.84, 0.86, 1.18), true)
	k.call("cyl", "gb.gilt",     Vector3(24.92, 2.12, 28.40), 0.30, 0.14, 12, false)
	k.call("bx",  "gb.bronze",   Vector3(25.44, 1.68, 28.40), Vector3(0.38, 0.14, 0.20), false)
	k.call("bx",  "gb.brass",    Vector3(41.06, 1.28, 28.40), Vector3(0.46, 0.04, 0.94), false)
	var vr_water := MeshInstance3D.new()
	vr_water.name = "VillaPavilionRillWater"
	var vbm := BoxMesh.new(); vbm.size = Vector3(16.1, 0.06, 1.08)   # Overlaps 5 cm INSIDE both curbs (top = 1.32 < 1.37 curb -> ZERO white gap!)
	vr_water.mesh = vbm; vr_water.position = Vector3(33.0, 1.30, 28.40); vr_water.layers = lmask
	vr_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var vmat := StandardMaterial3D.new()
	vmat.albedo_color = Color(0.04, 0.22, 0.30, 0.82); vmat.roughness = 0.05; vmat.metallic = 0.54
	vmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vmat.emission_enabled = true; vmat.emission = Color(0.05, 0.28, 0.36); vmat.emission_energy_multiplier = 0.18
	vr_water.material_override = vmat
	z.add_child(vr_water)
	z.set_meta("villa_rill_water", vr_water)

	# HERO PROP: Merchant Summer-Villa Tea Samovar Table + 4 Seated Cushioned Stools + Lakeside Window Daybeds & Tea Credenza!
	Parts.villa_samovar_table(k, Vector3(33.0, 1.20, 22.7), z, lmask)
	Parts.low_stool(k, Vector3(31.2, 1.20, 21.1), 1.35, "gb.brocade")
	Parts.low_stool(k, Vector3(34.8, 1.20, 21.1), 1.35, "gb.brocade")
	Parts.low_stool(k, Vector3(31.2, 1.20, 24.3), 1.35, "gb.brocade")
	Parts.low_stool(k, Vector3(34.8, 1.20, 24.3), 1.35, "gb.brocade")
	k.call("bx", "gb.rug", Vector3(33.0, 1.216, 22.7), Vector3(7.6, 0.020, 6.2), false)
	# Cushioned lakeside viewing daybed under east window + carved walnut tea-service credenza along north wall (fills bare marble!)
	k.call("bx", "gb.walnut",   Vector3(40.4, 1.50, 23.0), Vector3(1.18, 0.60, 3.60), true)
	k.call("bx", "gb.brocade",  Vector3(40.4, 1.84, 23.0), Vector3(1.06, 0.14, 3.40), false)
	k.call("bx", "gb.saffron.c",Vector3(40.4, 1.98, 21.6), Vector3(0.84, 0.22, 0.44), false)
	k.call("bx", "gb.saffron.c",Vector3(40.4, 1.98, 24.4), Vector3(0.84, 0.22, 0.44), false)
	k.call("bx",  "gb.walnut",  Vector3(28.0, 1.62, 15.2), Vector3(2.80, 0.84, 0.82), true)
	k.call("cyl", "gb.celadon", Vector3(27.4, 2.22, 15.2), 0.14, 0.34, 12, false)
	k.call("cyl", "gb.gilt",    Vector3(28.5, 2.20, 15.2), 0.16, 0.30, 12, false)
	for pz: float in [17.5, 29.8]:
		k.call("cyl", "gb.celadon", Vector3(39.4, 1.60, pz), 0.56, 0.78, 12, true)
		Parts.apricot_tree(k, Vector3(39.4, 1.96, pz), 0.58, true)

	# ---- 5. Dramatic Warm Chiaroscuro Pavilion & Parley Lamps (3 lamps within budget; hero lamps shadowed!)
	Parts.hanging_lamp(z, Vector3(33.0, 5.40, 22.7), 6.36, "gb.glow.fire", "palace")
	Parts.hanging_lamp(z, Vector3(33.0, 4.65,  5.2), 5.56, "gb.glow.fire", "palace")
	Parts.hanging_lamp(z, Vector3(21.0, 5.10,  0.0), 5.96, "gb.glow.fire", "palace")
	z.call("lamp", Vector3(33.0, 5.25, 22.7), Color(1.00, 0.74, 0.34), 5.2, 18.0, true)
	z.call("lamp", Vector3(33.0, 4.45,  5.2), Color(1.00, 0.64, 0.24), 5.6, 17.5, true)
	z.call("lamp", Vector3(21.0, 4.95,  0.0), Color(1.00, 0.72, 0.34), 2.8, 12.0, false)

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "villa_samovar", Vector3(33.0, 2.3, 22.7), "Examine the Summer-Villa Tea Samovar & Sealed Dispatch", func() -> void:
		host.call("action_inspect_villa_samovar")
	)
	z.call("u", "launch_postern", Vector3(40.2, 2.4, 4.5), "Inspect the Private Launch-Path Iron Postern & Boot-Tracks", func() -> void:
		host.call("note", "launch_postern")
	)
