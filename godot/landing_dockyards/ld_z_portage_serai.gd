extends RefCounted
## ZONE V: portage_serai — East Waterfront Serai Approach Arcade, Warm Oil-Lit Boatmen's Taproom,
## Open Palm-and-Verandah Portage Caravanserai Courtyard (Convoy Dispatch Bell & Stone Watering Trough),
## Portage Teamsters' Stable Arcade, and 22 km Rift Portage Ox-Wagon Corrals & Iron-Tire Forge!
## Strictly >= 58.0 m clear north of Qiblai's Outer Wall bastion (z1 = +44.0 vs z = +102.0 m!).

const Parts := preload("res://landing_dockyards/ld_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var mats: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Walkable Floors (+2.40 m) & Solid Basalt Poché Base
	k.call("bx", "ld.lime",   Vector3(32.0,  2.15,  9.0), Vector3(16.0, 0.50, 10.0), true)  # serai_waterfront_arcade
	k.call("bx", "ld.timbar", Vector3(47.0,  2.15, 14.0), Vector3(14.0, 0.50, 20.0), true)  # boatmens_taproom
	k.call("bx", "ld.flag",   Vector3(32.0,  2.15, 24.0), Vector3(16.0, 0.50, 20.0), true)  # serai_courtyard
	k.call("bx", "ld.basalt", Vector3(47.0,  2.15, 29.0), Vector3(14.0, 0.50, 10.0), true)  # serai_stable_arcade
	k.call("bx", "ld.sand",   Vector3(39.0,  2.15, 39.0), Vector3(30.0, 0.50, 10.0), true)  # wagon_corral_yard
	k.call("bx", "ld.poche",  Vector3(39.0, -0.86, 24.0), Vector3(29.90, 5.48, 39.90), false)

	# ---- 2. East Waterfront Serai Approach Arcade (x[24..40], z[4..14], y = 2.4, h = 5.4 -> top 7.8 m!)
	# Shaded teak colonnade along north edge z = 4.45 overlooking the South Breakwater Pier & Bullion Crane!
	for cx: float in [27.2, 32.0, 36.8]:
		k.call("bx", "ld.lime.d", Vector3(cx, 2.86, 4.55), Vector3(0.76, 0.92, 0.76), true)
		k.call("bx", "ld.teak",   Vector3(cx, 5.26, 4.55), Vector3(0.38, 3.92, 0.38), true)
		k.call("bx", "ld.carv.w", Vector3(cx, 7.10, 4.55), Vector3(0.96, 0.32, 0.56), false)
		k.call("bx", "ld.lime.d", Vector3(cx, 2.86, 13.70), Vector3(0.76, 0.92, 0.76), true)
		k.call("bx", "ld.teak",   Vector3(cx, 5.26, 13.70), Vector3(0.38, 3.92, 0.38), true)
	k.call("bx", "ld.timbar",    Vector3(32.0, 7.46,  4.55), Vector3(16.0, 0.36, 0.48), false)
	k.call("bx", "ld.timbar",    Vector3(32.0, 7.46, 13.70), Vector3(16.0, 0.36, 0.48), false)
	k.call("bx", "ld.teak",      Vector3(32.0, 7.88,  9.00), Vector3(16.4, 0.32, 10.4), true)
	k.call("bx", "ld.roof.tile", Vector3(32.0, 8.16,  9.00), Vector3(15.6, 0.24,  9.6), false)

	# ---- 3. WATERFRONT SERAI & BOATMEN'S TAPROOM (x[40..54], z[4..24], y = 2.4, h = 4.8 -> top 7.2 m!)
	k.call("wall", "ld.plaster", Vector3(40.0, 2.4,  4.0), Vector3(54.0, 2.4,  4.0), 4.8, 0.60, [
		{"u":  4.2, "w": 2.6, "y": 1.05, "h": 2.15, "orders": 1, "head": "point"},  # Pier view window #1
		{"u":  9.8, "w": 2.6, "y": 1.05, "h": 2.15, "orders": 1, "head": "point"},  # Pier view window #2
	])
	k.call("wall", "ld.plaster", Vector3(54.0, 2.4,  4.0), Vector3(54.0, 2.4, 24.0), 4.8, 0.62, [
		{"u":  4.6, "w": 2.6, "y": 1.05, "h": 2.20, "orders": 1, "head": "point"},  # East Lake Qiblai breeze window #1 (z[7.3..9.9])!
		{"u": 15.4, "w": 2.6, "y": 1.05, "h": 2.20, "orders": 1, "head": "point"},  # East Lake Qiblai breeze window #2 (z[18.1..20.7])!
	])
	k.call("wall", "ld.plaster", Vector3(40.0, 2.4,  4.0), Vector3(40.0, 2.4, 24.0), 4.8, 0.58, [
		{"u":  5.0, "w": 3.0, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # Entry from waterfront arcade (z=9.0)!
		{"u": 15.0, "w": 2.8, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # Entry from serai_courtyard (z=19.0)!
	])
	k.call("wall", "ld.plaster", Vector3(40.0, 2.4, 24.0), Vector3(54.0, 2.4, 24.0), 4.8, 0.58, [
		{"u":  7.0, "w": 2.6, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},  # Door to serai_stable_arcade (x=47.0)!
	])
	# Coffered dark teak taproom ceiling (y = 7.20 m) + TRUE SECOND-STORY ARCADED CARAVANSERAI MERCHANT LODGINGS (y = 7.20 -> 11.20 m!)
	k.call("bx", "ld.timbar", Vector3(47.0, 7.34, 14.0), Vector3(14.6, 0.30, 20.6), true)
	for tz: float in [8.0, 14.0, 20.0]:
		k.call("bx", "ld.timbar", Vector3(47.0, 6.96, tz), Vector3(13.2, 0.28, 0.28), false)
	k.call("bx", "ld.kashi", Vector3(53.62, 6.18, 14.0), Vector3(0.08, 0.36, 18.8), false)
	# Warm carved teak wainscoting dado & chair-rail lining the Taproom walls (eliminates stark white plaster!)
	k.call("bx", "ld.teak",   Vector3(40.36, 3.05, 14.0), Vector3(0.08, 1.30,  5.6), false)
	k.call("bx", "ld.teak",   Vector3(40.36, 3.05, 22.4), Vector3(0.08, 1.30,  2.8), false)
	k.call("bx", "ld.teak",   Vector3(47.00, 3.05,  4.36), Vector3(13.0, 1.30, 0.08), false)
	k.call("bx", "ld.teak",   Vector3(53.64, 3.05, 14.0), Vector3(0.08, 1.30, 19.2), false)
	k.call("bx", "ld.carv.w", Vector3(47.00, 3.77,  4.40), Vector3(13.0, 0.12, 0.12), false)
	k.call("bx", "ld.carv.w", Vector3(53.60, 3.77, 14.0), Vector3(0.12, 0.12, 19.2), false)
	# Decorative crossed lake oars, coiled harbor rope & canonical script tavern tariff plaque on solid taproom west wall!
	var m_oak: Material = mats.call("mat", "ld.oak")
	var m_rope: Material = mats.call("mat", "ld.rope")
	Parts._mi_box(z, m_oak, Vector3(40.38, 4.95, 16.3), Vector3(0.06, 0.12, 2.10), lmask, Vector3( 0.30, 0, 0), false)
	Parts._mi_box(z, m_oak, Vector3(40.38, 4.95, 16.3), Vector3(0.06, 0.12, 2.10), lmask, Vector3(-0.30, 0, 0), false)
	Parts._mi_cyl(z, m_rope, Vector3(40.42, 4.85, 11.6), 0.34, 0.34, 0.14, lmask, Vector3(0, 0, PI * 0.5), 12, false)
	Parts.script_plaque(z, mats, Vector3(40.38, 5.15, 14.0), Vector3(0, 90, 0), "boatmens_taproom", "spiced_tea_arrack", lmask, Vector2(1.90, 0.86), Color(0.18, 0.10, 0.09))
	# Taproom lived-in interior: carved teak tables + benches, copper tea-samovar bar, arched brick hearth & amphora shelves!
	k.call("bx", "ld.rug", Vector3(45.0, 2.416, 13.8), Vector3(5.6, 0.020, 11.4), false)
	Parts.taproom_table(k, Vector3(45.0, 2.40, 10.9))
	Parts.taproom_table(k, Vector3(45.0, 2.40, 18.1))
	Parts.wood_bench(k, Vector3(45.0, 2.40,  9.2), 2.5, "s")
	Parts.wood_bench(k, Vector3(45.0, 2.40, 12.6), 2.5, "n")
	Parts.wood_bench(k, Vector3(45.0, 2.40, 16.4), 2.5, "s")
	Parts.wood_bench(k, Vector3(45.0, 2.40, 19.8), 2.5, "n")
	# East wall Taproom Bar Counter, Copper Samovar, Recessed Arched Brick Hearth (ZERO wall glare!) & Back-Bar Bottle/Bowl Shelves!
	k.call("bx",  "ld.teak",   Vector3(51.4, 2.90, 14.0), Vector3(1.10, 1.00, 6.40), true)
	k.call("bx",  "ld.carv.w", Vector3(51.4, 3.44, 14.0), Vector3(1.22, 0.08, 6.52), false)
	k.call("cyl", "ld.gilt",   Vector3(51.4, 3.84, 13.2), 0.24, 0.72, 12, false)
	k.call("cyl", "ld.copper", Vector3(51.4, 3.74, 15.0), 0.20, 0.54, 12, false)
	# Recessed arched brick fireplace mantel with glowing charcoal tucked strictly INSIDE the dark firebox!
	k.call("bx",  "ld.brick.d", Vector3(53.46, 3.75, 14.0), Vector3(0.46, 2.70, 2.30), false)
	k.call("bx",  "ld.basalt.d",Vector3(53.20, 3.05, 14.0), Vector3(0.18, 0.96, 1.18), false)
	k.call("bx",  "ld.ember",   Vector3(53.18, 2.72, 14.0), Vector3(0.16, 0.22, 0.86), false)
	k.call("bx",  "ld.lime.d",  Vector3(53.30, 4.18, 14.0), Vector3(0.68, 0.16, 2.48), false)   # Carved stone fireplace mantel
	k.call("bx",  "ld.brick.d", Vector3(53.46, 5.65, 14.0), Vector3(0.42, 2.80, 1.45), false)   # Chimney breast up to ceiling
	# Back-bar bracketed shelves anchored strictly on the SOLID plaster bays flanking the chimney (z[10.6..12.2] & z[15.8..17.4])!
	for sh_z: float in [11.4, 16.6]:
		for sh_y: float in [4.10, 4.78]:
			k.call("bx", "ld.teak", Vector3(53.42, sh_y, sh_z), Vector3(0.42, 0.07, 1.60), false)
			for b_dz: float in [-0.62, 0.62]:
				k.call("bx", "ld.timbar", Vector3(53.54, sh_y - 0.16, sh_z + b_dz), Vector3(0.24, 0.22, 0.08), false)
			for ji in 4:
				var jz := sh_z - 0.56 + float(ji) * 0.37
				k.call("cyl", "ld.celadon" if ji % 2 == 0 else "ld.copper", Vector3(53.38, sh_y + 0.20, jz), 0.09, 0.30, 8, false)
	for cz: float in [11.5, 13.0, 15.5, 17.0]:
		Parts._mi_cyl(z, mats.call("mat", "ld.oak"), Vector3(53.05, 3.05, cz), 0.34, 0.34, 0.85, lmask, Vector3(0, 0, PI * 0.5), 12)
	Parts.hanging_lamp(z, Vector3(45.0, 6.05, 10.9), 7.16, "ld.glow.fire", "brass")
	Parts.hanging_lamp(z, Vector3(45.0, 6.05, 18.1), 7.16, "ld.glow.fire", "brass")

	# ---- 3b. TRUE SECOND-STORY ARCADED XANADU CARAVANSERAI UPPER LODGING GALLERY (x[40..54], z[4..34], y = 7.20 -> 11.40 m!)
	# Gives Shot 14 unmistakable grand two-story merchant caravanserai architecture overlooking the palm oasis!
	k.call("bx", "ld.plaster", Vector3(47.0,  9.30, 19.0), Vector3(13.6, 3.80, 29.8), false)
	# Recessed arched merchant-lodging gallery facade facing west onto the Courtyard (x = 40.0)
	for gz_b: float in [6.8, 11.6, 16.4, 21.2, 26.0, 30.8]:
		k.call("bx", "ld.lime.d",    Vector3(40.15, 9.26, gz_b - 2.35), Vector3(0.55, 3.68, 0.55), false)
		k.call("bx", "ld.teak",      Vector3(40.10, 9.05, gz_b), Vector3(0.24, 2.35, 1.85), false)
		k.call("bx", "ld.glow.fire", Vector3(40.04, 9.15, gz_b), Vector3(0.10, 1.65, 1.15), false)
	# Cantilevered carved-teak upper merchant balcony walkway & balustrade along courtyard face (x = 38.6..40.2, y = 7.45 m!)
	k.call("bx", "ld.timbar", Vector3(39.35, 7.42, 19.0), Vector3(1.65, 0.24, 29.8), false)
	k.call("bx", "ld.carv.w", Vector3(38.62, 8.28, 19.0), Vector3(0.12, 0.14, 29.8), false)
	for bal_z in range(5, 34, 2):
		k.call("bx", "ld.teak", Vector3(38.62, 7.88, float(bal_z)), Vector3(0.10, 0.78, 0.10), false)
	for col_z: float in [6.5, 11.5, 16.5, 21.5, 26.5, 31.5]:
		k.call("bx", "ld.timbar", Vector3(38.65, 9.36, col_z), Vector3(0.24, 3.70, 0.24), false)
	# Glazed turquoise kashi cornice band & overhanging pitched terracotta caravanserai eaves (y = 11.2 -> 12.2 m!)
	k.call("bx", "ld.kashi",     Vector3(39.95, 11.08, 19.0), Vector3(0.22, 0.36, 30.2), false)
	k.call("bx", "ld.timbar",    Vector3(46.20, 11.34, 19.0), Vector3(16.6, 0.28, 31.2), false)
	k.call("bx", "ld.roof.tile", Vector3(46.20, 11.66, 19.0), Vector3(16.2, 0.34, 30.6), false)
	k.call("bx", "ld.roof.tile", Vector3(47.00, 12.06, 19.0), Vector3(11.4, 0.36, 29.8), false)
	k.call("bx", "ld.roof.tile", Vector3(47.00, 12.42, 19.0), Vector3( 5.8, 0.30, 29.2), false)

	# ---- 4. Portage Head Caravanserai Courtyard (x[24..40], z[14..34], y = 2.4, open tropical sky!)
	# Hollow carved coral-limestone Ox & Horse Oasis Fountain w/ real rippling water_still.gdshader & tiered lotus spout!
	k.call("bx", "ld.lime.d", Vector3(32.0, 2.86, 22.86), Vector3(4.20, 0.92, 0.32), true)
	k.call("bx", "ld.lime.d", Vector3(32.0, 2.86, 25.14), Vector3(4.20, 0.92, 0.32), true)
	k.call("bx", "ld.lime.d", Vector3(30.06, 2.86, 24.0), Vector3(0.32, 0.92, 1.96), true)
	k.call("bx", "ld.lime.d", Vector3(33.94, 2.86, 24.0), Vector3(0.32, 0.92, 1.96), true)
	k.call("sol_box",         Vector3(32.0, 2.86, 24.0), Vector3(4.20, 0.92, 2.60))
	Parts.water_sheet(z, Vector3(32.0, 3.16, 24.0), Vector2(3.58, 1.98), lmask, Vector3(0.014, 0.088, 0.105), true, 0.96, 0.045)
	k.call("cyl","ld.lime",   Vector3(32.0, 3.36, 24.0), 0.32, 0.88, 12, false)
	k.call("cyl","ld.lime.d", Vector3(32.0, 3.74, 24.0), 0.56, 0.16, 12, false)
	k.call("cyl","ld.bronze", Vector3(32.0, 4.02, 24.0), 0.14, 0.42, 12, false)
	# Four lush 2-tier 14-frond Tropical Lake Qiblai Palms (west pair shifted to x=27.6 so ZERO frond clips Customs Hall wall!)
	for pspec: Array in [
		[Vector3(27.6, 2.40, 16.4), 0.95], [Vector3(37.6, 2.40, 16.4), 1.08],
		[Vector3(27.6, 2.40, 31.8), 1.04], [Vector3(37.6, 2.40, 31.8), 1.08],
	]:
		var ppos: Vector3 = pspec[0]
		var psc: float = float(pspec[1])
		k.call("cyl", "ld.lime.d", ppos + Vector3(0, 0.24, 0), 1.15, 0.48, 12, true)
		k.call("cyl", "ld.foliage.a", ppos + Vector3(0, 0.50, 0), 0.92, 0.22, 10, false)
		Parts.tropical_palm(k, z, ppos + Vector3(0, 0.44, 0), psc, lmask)
	# HERO GADGET #11: Portage Head Convoy Dispatch Bell in a 4-Post Pitched Terracotta-Roofed Cedar Belfry!
	for bx_b: float in [27.35, 28.65]:
		for bz_b: float in [23.25, 24.75]:
			k.call("bx", "ld.lime.d", Vector3(bx_b, 2.64, bz_b), Vector3(0.32, 0.48, 0.32), true)
			k.call("bx", "ld.timbar", Vector3(bx_b, 4.18, bz_b), Vector3(0.18, 2.65, 0.18), true)
	k.call("bx", "ld.teak",      Vector3(28.0, 5.56, 24.0), Vector3(1.85, 0.20, 2.15), false)
	k.call("bx", "ld.roof.tile", Vector3(28.0, 5.82, 24.0), Vector3(2.15, 0.22, 2.45), false)
	k.call("bx", "ld.roof.tile", Vector3(28.0, 6.08, 24.0), Vector3(1.45, 0.24, 1.75), false)
	k.call("bx", "ld.roof.tile", Vector3(28.0, 6.32, 24.0), Vector3(0.75, 0.20, 1.05), false)
	k.call("cyl","ld.gilt",      Vector3(28.0, 6.56, 24.0), 0.08, 0.36, 8, false)
	var bell_piv := Node3D.new()
	bell_piv.position = Vector3(28.0, 5.32, 24.0)
	z.add_child(bell_piv)
	Parts._mi_cyl(bell_piv, mats.call("mat", "ld.bronze"), Vector3(0, -0.45, 0), 0.16, 0.44, 0.68, lmask, Vector3.ZERO, 14)
	Parts._mi_cyl(bell_piv, mats.call("mat", "ld.gilt"),   Vector3(0, -0.82, 0), 0.09, 0.09, 0.14, lmask, Vector3.ZERO, 10)
	z.set_meta("dispatch_bell", bell_piv)

	# ---- 5. Portage Teamsters' Stable & Tack Arcade (x[40..54], z[24..34], y = 2.4, h = 4.8 -> top 7.2 m!)
	k.call("wall", "ld.lime", Vector3(54.0, 2.4, 24.0), Vector3(54.0, 2.4, 34.0), 4.8, 0.62, [
		{"u": 5.0, "w": 3.0, "y": 1.40, "h": 1.80, "orders": 0, "head": "flat"},
	])
	# Structural ground arcade piers supporting the south wing of the 2nd-story Caravanserai gallery cleanly!
	for sz_p: float in [27.0, 30.5]:
		k.call("bx", "ld.lime.d", Vector3(40.2, 2.86, sz_p), Vector3(0.76, 0.92, 0.76), true)
		k.call("bx", "ld.timbar", Vector3(40.2, 5.26, sz_p), Vector3(0.42, 3.88, 0.42), true)
	for cx_s: float in [40.4, 47.0, 53.5]:
		k.call("bx", "ld.lime.d", Vector3(cx_s, 2.86, 33.65), Vector3(0.72, 0.92, 0.72), true)
		k.call("bx", "ld.timbar", Vector3(cx_s, 5.26, 33.65), Vector3(0.38, 3.88, 0.38), true)
	k.call("bx", "ld.timbar", Vector3(47.0, 7.34, 29.0), Vector3(14.6, 0.30, 10.6), true)
	# Timber ox-stalls, hay bales & packed harness crates along east wall
	for sz_st: float in [26.5, 31.2]:
		k.call("bx", "ld.teak", Vector3(51.2, 3.05, sz_st), Vector3(4.20, 1.30, 0.16), true)
	k.call("bx", "ld.ochre", Vector3(51.5, 2.82, 28.8), Vector3(1.50, 0.84, 1.25), true)
	k.call("bx", "ld.ochre", Vector3(51.4, 3.56, 28.7), Vector3(1.25, 0.66, 1.05), false)
	Parts.cargo_stack(k, Vector3(42.2, 2.40, 26.2), "sacks")

	# ---- 6. 22 km RIFT PORTAGE OX-WAGON CORRALS & WHEELWRIGHT IRON-TIRE FORGE (x[24..54], z[34..44], y = 2.4!)
	k.call("wall", "ld.lime.d", Vector3(24.0, 2.4, 38.0), Vector3(24.0, 2.4, 44.0), 3.0, 0.62, [])
	k.call("wall", "ld.lime.d", Vector3(54.0, 2.4, 34.0), Vector3(54.0, 2.4, 44.0), 3.0, 0.62, [])
	k.call("wall", "ld.lime.d", Vector3(24.0, 2.4, 44.0), Vector3(54.0, 2.4, 44.0), 3.2, 0.64, [
		{"u": 15.0, "w": 5.6, "y": -0.02, "h": 2.95, "orders": 1, "head": "point"},  # Monumental 22 km Portage Gate!
	])
	# Glazed turquoise pishtaq header & canonical KScript Portage Plaque crowning the 22 km Portage Road Gate!
	k.call("bx", "ld.lime",  Vector3(39.0, 6.20, 44.0), Vector3(7.4, 1.45, 0.95), true)
	k.call("bx", "ld.kashi", Vector3(39.0, 6.20, 43.48), Vector3(6.6, 0.72, 0.08), false)
	Parts.script_plaque(z, mats, Vector3(39.0, 6.20, 43.40), Vector3(0, 180, 0), "portage_gate_qiblai", "twentytwo_km_convoy", lmask, Vector2(2.60, 0.96), Color(0.11, 0.16, 0.22))
	for gx: float in [36.9, 37.9, 39.0, 40.1, 41.1]:
		k.call("bx", "ld.iron", Vector3(gx, 3.85, 44.0), Vector3(0.09, 2.90, 0.09), true)
	k.call("bx", "ld.iron", Vector3(39.0, 3.60, 44.0), Vector3(5.40, 0.14, 0.14), true)
	# TWO FULL-SCALE SCULPTED 22 km PORTAGE MOUNTAIN OX-WAGONS + TWO SCULPTED MOUNTAIN DRAFT OXEN!
	Parts.ox_wagon(z, mats, Vector3(30.4, 2.40, 39.6), lmask, PI * 0.44)
	Parts.ox_wagon(z, mats, Vector3(44.2, 2.40, 39.8), lmask, -PI * 0.46)
	Parts.draft_ox(z, mats, Vector3(34.6, 2.40, 37.2), lmask, -PI * 0.35)
	Parts.draft_ox(z, mats, Vector3(39.6, 2.40, 37.8), lmask,  PI * 0.45)
	# HERO GADGET #12: Wagon Axle & Iron-Tire Forge at east end of corral (x=51.4, z=39.2)!
	k.call("bx", "ld.brick.d", Vector3(51.8, 3.05, 39.2), Vector3(2.10, 1.30, 2.20), true)
	k.call("bx", "ld.ember",   Vector3(51.5, 3.74, 39.2), Vector3(1.15, 0.18, 1.20), false)
	k.call("bx", "ld.brick.d", Vector3(52.4, 5.10, 39.2), Vector3(0.95, 3.60, 1.20), true)
	k.call("bx", "ld.iron",    Vector3(49.6, 2.86, 39.2), Vector3(0.86, 0.92, 0.48), true)
	k.call("cyl","ld.water.pool", Vector3(50.2, 2.80, 41.2), 0.46, 0.78, 12, true)

	# ---- 7. Warm Taproom, Courtyard & Forge Lighting (4 OmniLight3D within budget!)
	z.call("lamp", Vector3(45.0, 5.80, 11.0), Color(1.00, 0.70, 0.28), 6.0, 18.0, true)   # Taproom north amber hearth
	z.call("lamp", Vector3(46.0, 5.80, 18.0), Color(1.00, 0.68, 0.26), 5.6, 18.0, false)  # Taproom south bar
	z.call("lamp", Vector3(32.0, 6.20, 24.0), Color(1.00, 0.76, 0.40), 4.4, 22.0, false)  # Serai courtyard twilight lantern
	z.call("lamp", Vector3(50.8, 4.40, 39.2), Color(1.00, 0.46, 0.12), 5.4, 16.0, false)  # Iron-tire forge orange glow!

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "dispatch_bell", Vector3(28.0, 3.9, 24.0), "Ring the Portage Convoy Dispatch Bell", func() -> void:
		host.call("action_ring_dispatch_bell")
	, "use", {"shapes": [bell_piv]})
	z.call("u", "wagon_forge", Vector3(50.4, 3.5, 39.2), "Inspect the Portage Wagon Axle & Iron-Tire Forge", func() -> void:
		host.call("action_inspect_wagon_forge")
	)
	z.call("u", "taproom_hearth", Vector3(50.8, 3.7, 13.8), "Pour Spiced Tea at the Boatmen's Taproom Counter", func() -> void:
		host.call("note", "taproom_hearth")
	)
