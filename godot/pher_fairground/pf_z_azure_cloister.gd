extends RefCounted
## ZONE VII: azure_cloister — AZURE DREAM PILGRIMS' HOUSE & GRĒṬ-ĀIL OVERLOOK TERRACE (+9.20 m)!
##   - Elevated open timber cloister (azure_overlook_terrace) framed directly South across Lake Erehwon
##     toward the distant island of Grēṭ-Āil, fluttering cerulean-and-ivory prayer cloths,
##     Azure Dream Ferry Bell & Pilgrim Register [E], and 4 seated pilgrim tea benches (azure_1..4)!
##   - Serene Cerulean Pilgrim Meditation & Tea Hall (azure_meditation_hall) with tall lake-facing arches!
##   - Twin ergonomic access loops (zero dead ends!):
##       1. East Pilgrims' 26-riser Switchback Stair (+5.20 -> +9.20 m from cacao_husk_alley)
##       2. Patrons'-to-Cloister 16-riser Sky-Bridge Stair (+6.80 -> +9.20 m from patron_tea_pavilion)
##   - Solid structural masonry piers & retaining podium grounding every elevated room to terrain!

const Parts := preload("res://pher_fairground/pf_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Solid Structural Masonry Podium Supporting Elevated +9.20 m Cloister & Meditation Hall!
	# Beneath azure_overlook_terrace east strip X[28..34] x Z[26..34] & azure_meditation_hall X[34..45.92] x Z[26..34]
	k.call("bx", "pf.trav.d",  Vector3(36.96, 4.38, 30.0), Vector3(17.88, 8.86, 8.08), true)
	k.call("bx", "pf.poche",   Vector3(36.96, 1.50, 30.0), Vector3(17.30, 6.80, 7.50), false)
	# Framed Arched Blind Glazed-Kashi Niches along south podium face (contrasting carved walnut architrave frames!)
	for nx: float in [31.0, 36.0, 41.0]:
		k.call("bx", "pf.kashi",  Vector3(nx, 4.90, 34.08), Vector3(2.10, 3.20, 0.08), false)
		k.call("bx", "pf.walnut", Vector3(nx - 1.18, 4.90, 34.12), Vector3(0.26, 3.60, 0.16), false)
		k.call("bx", "pf.walnut", Vector3(nx + 1.18, 4.90, 34.12), Vector3(0.26, 3.60, 0.16), false)
		k.call("bx", "pf.walnut", Vector3(nx, 6.62, 34.14), Vector3(2.68, 0.28, 0.20), false)
		k.call("bx", "pf.walnut", Vector3(nx, 3.18, 34.14), Vector3(2.68, 0.24, 0.20), false)

	# ---- 2. Walkable Elevated Cloister & Meditation Floors at y = +9.20 m!
	# azure_overlook_terrace [+18..+34] x [+18..+34]
	k.call("bx", "pf.marble",  Vector3(26.0, 9.02, 26.0), Vector3(16.0, 0.36, 16.0), true)
	k.call("bx", "pf.poche",   Vector3(26.0, 8.70, 26.0), Vector3(15.6, 0.24, 15.6), false)
	# azure_meditation_hall [+34..+46] x [+26..+34]
	k.call("bx", "pf.marble",  Vector3(40.0, 9.02, 30.0), Vector3(12.0, 0.36,  8.0), true)
	# Solid landing floor at +5.20 m inside azure_ascent_stair [+38..+46] x [+16..+26]
	k.call("bx", "pf.basalt",  Vector3(42.0, 4.95, 21.0), Vector3( 8.0, 0.50, 10.0), true)
	# Solid sky-bridge deck beneath cloister_bridge_stair [+14..+18] x [+18..+32] at +6.80 m
	k.call("bx", "pf.trav",    Vector3(16.0, 6.66, 25.0), Vector3( 4.0, 0.28, 14.0), true)

	# ---- 3. TWIN ERGONOMIC STAIRS UP TO +9.20 m!
	# (a) East Pilgrims' 26-Riser Switchback Stair (azure_ascent_stair: +5.20 -> +9.20 m!)
	k.call("wall", "pf.plaster", Vector3(46.0, 5.20, 16.0), Vector3(46.0, 5.20, 26.0), 9.60, 0.65, [])
	k.call("wall", "pf.plaster", Vector3(38.0, 5.20, 16.0), Vector3(46.0, 5.20, 16.0), 9.60, 0.65, [])
	k.call("wall", "pf.plaster", Vector3(38.0, 8.60, 16.0), Vector3(38.0, 8.60, 26.0), 6.20, 0.55, [])
	k.call("bx",   "pf.walnut",  Vector3(42.0, 14.88, 20.80), Vector3(8.5, 0.32, 9.80), true)
	k.call("bx",   "pf.roof.tile", Vector3(42.0, 15.18, 20.80), Vector3(7.9, 0.24, 9.20), false)
	# Flight 1 (+5.20 -> +7.20 m, 13 risers, z = 23.8 -> 19.4 at x = 40.0)
	k.call("stair_flight", "pf.trav", Vector3(40.0, 5.20, 23.8), Vector3(40.0, 7.20, 19.4), 2.80, 13)
	# Mid-Landing at +7.20 m (z = 16.4..19.6, x = 38.4..45.6) supported by solid stone piers!
	k.call("bx", "pf.trav",   Vector3(42.0, 7.06, 18.0), Vector3(7.20, 0.28, 3.20), true)
	k.call("bx", "pf.trav.d", Vector3(40.0, 6.10, 18.0), Vector3(0.55, 1.80, 0.55), true)
	k.call("bx", "pf.trav.d", Vector3(44.0, 6.10, 18.0), Vector3(0.55, 1.80, 0.55), true)
	# Flight 2 (+7.20 -> +9.20 m, 13 risers, z = 19.4 -> 26.10 at x = 43.4) landing flush into azure_meditation_hall!
	k.call("stair_flight", "pf.trav", Vector3(43.4, 7.20, 19.4), Vector3(43.4, 9.20, 26.10), 2.60, 13)
	k.call("bx", "pf.trav.d", Vector3(41.8, 7.20, 22.4), Vector3(0.26, 4.00, 5.80), true)

	# (b) Patrons'-to-Cloister 16-Riser Sky-Bridge Stair (cloister_bridge_stair: +6.80 -> +9.20 m!)
	# South & North carved balustrade walls enclosing the bridge safely (zero walk leaks!)
	k.call("bx", "pf.trav.d", Vector3(16.0, 8.20, 18.25), Vector3(4.2, 2.80, 0.45), true)
	k.call("bx", "pf.trav.d", Vector3(16.0, 8.20, 31.75), Vector3(4.2, 2.80, 0.45), true)
	# Smooth 16-riser switchback stair (Flight 1 x=15.0, Flight 2 x=16.9 -> clean parallel runs!)
	k.call("stair_flight", "pf.trav", Vector3(15.0, 6.80, 24.8), Vector3(15.0, 8.00, 29.2), 1.65, 8)
	k.call("bx", "pf.trav",   Vector3(16.0, 7.86, 30.3), Vector3(3.60, 0.28, 2.40), true)
	k.call("bx", "pf.trav.d", Vector3(16.0, 7.30, 30.3), Vector3(0.50, 1.00, 0.50), true)
	k.call("stair_flight", "pf.trav", Vector3(16.9, 8.00, 29.2), Vector3(16.9, 9.18, 24.4), 1.65, 8)
	k.call("bx", "pf.trav",   Vector3(17.00, 8.94, 22.8), Vector3(1.96, 0.48, 3.80), true)
	# Warm travertine & celadon balustrade trim framing the rising Cloister sky-bridge cleanly through the Patrons' east arch!
	k.call("bx", "pf.trav",    Vector3(15.96, 7.62, 25.0), Vector3(0.24, 1.64, 5.20), false)
	k.call("bx", "pf.celadon", Vector3(15.96, 8.48, 25.0), Vector3(0.30, 0.12, 5.30), false)

	# ---- 4. AZURE DREAM PILGRIMS' TIMBER CLOISTER & GRĒṬ-ĀIL OVERLOOK TERRACE (+9.20 m)!
	# Carved open balustrades on South (lake view!), North (Fair Oval view!), East-North (sealing cacao roof edge!) & West (except bridge portal!)
	k.call("bx", "pf.trav.d", Vector3(26.0, 9.76, 33.78), Vector3(16.0, 1.12, 0.44), true)
	k.call("bx", "pf.celadon",Vector3(26.0, 10.36, 33.78), Vector3(16.1, 0.10, 0.50), false)
	k.call("bx", "pf.trav.d", Vector3(26.0, 9.76, 18.22), Vector3(16.0, 1.12, 0.44), true)
	k.call("bx", "pf.celadon",Vector3(26.0, 10.36, 18.22), Vector3(16.1, 0.10, 0.50), false)
	k.call("bx", "pf.trav.d", Vector3(33.78, 9.76, 22.10), Vector3(0.44, 1.12, 7.60), true)
	k.call("bx", "pf.celadon",Vector3(33.78, 10.36, 22.10), Vector3(0.50, 0.10, 7.70), false)
	k.call("bx", "pf.trav.d", Vector3(18.22, 9.76, 20.4), Vector3(0.44, 1.12, 4.40), true)
	k.call("bx", "pf.trav.d", Vector3(18.22, 9.76, 30.8), Vector3(0.44, 1.12, 6.20), true)
	# Twelve slender smoked-indigo timber cloister pillars with flared celadon ceramic corbels & overhanging azure eaves!
	for cx: float in [18.6, 23.5, 28.5, 33.4]:
		for cz: float in [18.6, 33.4]:
			k.call("bx", "pf.trav.d",    Vector3(cx, 9.56, cz), Vector3(0.50, 0.72, 0.50), true)
			k.call("bx", "pf.azure.wood",Vector3(cx, 11.90, cz), Vector3(0.28, 3.98, 0.28), true)
			k.call("bx", "pf.celadon",   Vector3(cx, 13.94, cz), Vector3(0.54, 0.26, 0.54), false)
			k.call("bx", "pf.gilt",      Vector3(cx, 14.10, cz), Vector3(0.60, 0.06, 0.60), false)
	# Serene Celadon-Indigo Coffered Timber Cloister Ceiling with smoked-indigo rafters & overhanging azure eaves!
	k.call("bx", "pf.azure.ceil", Vector3(26.0, 14.34, 26.0), Vector3(16.4, 0.34, 16.4), true)
	k.call("bx", "pf.cobalt",     Vector3(26.0, 14.66, 26.0), Vector3(15.2, 0.28, 15.2), false)
	k.call("bx", "pf.celadon",    Vector3(26.0, 14.94, 26.0), Vector3(11.4, 0.24, 11.4), false)
	for rx_a: float in [18.6, 23.5, 28.5, 33.4]:
		k.call("bx", "pf.azure.wood", Vector3(rx_a, 14.04, 26.0), Vector3(0.24, 0.26, 15.2), false)
	for rz_a: float in [22.2, 26.0, 29.8]:
		k.call("bx", "pf.azure.wood", Vector3(26.0, 14.04, rz_a), Vector3(15.2, 0.22, 0.24), false)
	# Corner travertine pier cleanly terminating the meditation hall west jamb at (34, 26)
	k.call("bx", "pf.trav.d", Vector3(34.0, 12.10, 26.0), Vector3(0.72, 5.80, 0.72), true)
	# Fluttering Cerulean & Ivory Azure Dream Prayer Cloths FRAMING (100% clear of!) the central AZURE_DREAM plaque! (P0-3!)
	var p_xs := [19.8, 21.1, 22.4, 29.6, 30.9, 32.2]
	for pi in p_xs.size():
		var px: float = p_xs[pi]
		var pm := "pf.azure.c" if pi % 2 == 0 else "pf.linen"
		k.call("bx", pm, Vector3(px, 13.45, 33.36), Vector3(0.66, 1.26, 0.04), false)
	# Tranquil Seated Pilgrim Tea Alcove matching SEATS azure_1..4 (wide central gap framing Bronze Bell & Grēṭ-Āil!)
	k.call("bx", "pf.celadon", Vector3(26.0, 9.214, 27.9), Vector3(11.6, 0.022, 4.6), false)
	k.call("bx", "pf.brocade", Vector3(26.0, 9.226, 27.9), Vector3(11.2, 0.026, 4.2), false)
	Parts.writing_desk(k, Vector3(26.0, 9.20, 28.85), 9.60)
	Parts.tea_samovar(k, Vector3(23.0, 10.04, 28.85))
	Parts.tea_samovar(k, Vector3(29.0, 10.04, 28.85))
	for ax_s: float in [21.6, 24.0, 28.0, 30.4]:
		Parts.low_stool(k, Vector3(ax_s, 9.20, 27.25), 1.25, "pf.azure.c")
	# Forecourt contemplative indigo rug, low cedar incense brazier stand & potted lakeside dwarf pines!
	k.call("bx",  "pf.gilt",    Vector3(26.0, 9.214, 22.4), Vector3(7.7, 0.022, 3.6), false)
	k.call("bx",  "pf.azure.c", Vector3(26.0, 9.226, 22.4), Vector3(7.3, 0.026, 3.2), false)
	k.call("bx",  "pf.azure.wood",Vector3(26.0, 9.52, 22.4), Vector3(1.10, 0.64, 1.10), true)
	k.call("cyl", "pf.celadon", Vector3(26.0, 10.12, 22.4), 0.28, 0.56, 12, false)
	k.call("cyl", "pf.ember",   Vector3(26.0, 10.42, 22.4), 0.18, 0.05, 10, false)
	for ppx: float in [20.2, 31.8]:
		k.call("cyl", "pf.celadon", Vector3(ppx, 9.56, 20.4), 0.42, 0.72, 12, true)
		Parts.lakeside_tree(k, Vector3(ppx, 9.75, 20.4), 0.44)
	# Azure Dream Bronze Ferry Bell seated on carved travertine plinth cleanly against south balustrade (solidly suspended from headstock yoke & iron straps -> fixes P0-1!)
	k.call("bx", "pf.trav.d", Vector3(26.0, 9.42, 33.15), Vector3(2.25, 0.44, 0.68), true)
	for bpx: float in [25.2, 26.8]:
		k.call("bx", "pf.azure.wood", Vector3(bpx, 11.12, 33.15), Vector3(0.18, 3.00, 0.18), true)
	k.call("bx", "pf.azure.wood", Vector3(26.0, 12.68, 33.15), Vector3(2.05, 0.22, 0.26), false)
	# Carved walnut headstock yoke beam, twin forged iron suspension straps, vertical iron crown spindle, bronze clapper & pull-rope!
	k.call("bx",  "pf.azure.wood", Vector3(26.0, 12.34, 33.15), Vector3(1.52, 0.16, 0.20), false)
	for asx: float in [25.74, 26.26]:
		k.call("bx", "pf.iron", Vector3(asx, 12.50, 33.15), Vector3(0.06, 0.44, 0.24), false)
	k.call("cyl", "pf.iron",   Vector3(26.0, 12.40, 33.15), 0.055, 0.60, 10, false)   # solid iron rod bridging bell crown (12.18) right into lintel (12.68)!
	k.call("cyl", "pf.bronze", Vector3(26.0, 11.60, 33.15), 0.06,  0.14, 10, false)   # bronze clapper!
	k.call("cyl", "pf.reed",   Vector3(26.28, 11.55, 33.15), 0.02, 1.38,  8, false)   # braided hemp bell-pull rope!
	var ab_prof: Array[Vector2] = [Vector2(0.07, 0.56), Vector2(0.18, 0.36), Vector2(0.28, 0.10), Vector2(0.32, 0.0)]
	k.call("lathe_at", "pf.bronze", Vector2(26.0, 33.15), ab_prof, 16, 11.66)
	# Twin forged iron hanger rods anchoring AZURE_DREAM calligraphic sign cleanly into overhanging eaves!
	for shx: float in [24.95, 27.05]:
		k.call("bx", "pf.iron", Vector3(shx, 14.08, 33.48), Vector3(0.05, 0.36, 0.05), false)
	Parts.xanadu_sign(z, Vector3(26.0, 13.68, 33.48), Vector3(0, 180, 0), "AZURE_DREAM", "GRET_AIL_OVERLOOK", lmask, Color(0.10, 0.28, 0.48), 2.80, 0.72)

	# ---- 5. CERULEAN PILGRIM MEDITATION & TEA HALL (X[+34..+46], Z[+26..+34], y = +9.20 m, h = 5.8 m!)
	k.call("wall", "pf.plaster", Vector3(34.0, 9.20, 34.0), Vector3(46.0, 9.20, 34.0), 5.80, 0.65, [
		{"u": 3.5, "w": 2.6, "y": 1.00, "h": 3.20, "orders": 1, "head": "point"},
		{"u": 8.5, "w": 2.6, "y": 1.00, "h": 3.20, "orders": 1, "head": "point"},
	])
	k.call("wall", "pf.plaster", Vector3(46.0, 9.20, 26.0), Vector3(46.0, 9.20, 34.0), 5.80, 0.65, [
		{"u": 4.0, "w": 2.4, "y": 1.10, "h": 2.80, "orders": 1, "head": "point"},
	])
	k.call("wall", "pf.plaster", Vector3(34.0, 9.20, 26.0), Vector3(46.0, 9.20, 26.0), 5.80, 0.60, [
		{"u": 9.2, "w": 2.6, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # from azure_ascent_stair!
	])
	k.call("wall", "pf.plaster", Vector3(34.0, 9.20, 26.0), Vector3(34.0, 9.20, 34.0), 5.80, 0.55, [
		{"u": 4.0, "w": 4.0, "y": -0.02, "h": 3.82, "orders": 1, "head": "point"},  # into azure_overlook_terrace!
	])
	# Glazed cobalt dome-vaulted meditation hall roof
	k.call("bx", "pf.azure.ceil", Vector3(40.0, 15.16, 30.0), Vector3(12.6, 0.36, 8.6), true)
	k.call("bx", "pf.cobalt",     Vector3(40.0, 15.50, 30.0), Vector3(11.4, 0.30, 7.6), false)
	k.call("bx", "pf.celadon",    Vector3(40.0, 15.80, 30.0), Vector3( 7.6, 0.24, 5.2), false)
	# Serene Meditation Shrine Niche, Silk Prayer Mats & Incense Brazier
	k.call("bx", "pf.azure.c", Vector3(40.0, 9.22, 30.0), Vector3(7.6, 0.03, 4.6), false)
	k.call("bx", "pf.marble",  Vector3(44.8, 9.85, 30.0), Vector3(1.10, 1.30, 2.80), true)
	k.call("cyl", "pf.celadon",Vector3(44.8, 10.85, 30.0), 0.34, 0.66, 14, false)
	k.call("cyl", "pf.ember",  Vector3(44.8, 11.20, 30.0), 0.22, 0.06, 12, false)

	# ---- 6. Serene Pale-Cerulean & Soft Incense Lighting (2 lamps within budget!)
	Parts.hanging_lamp(z, Vector3(26.0, 12.9, 26.0), 14.15, "pf.glow.lamp", "palace")
	Parts.hanging_lamp(z, Vector3(40.0, 13.4, 30.0), 14.95, "pf.glow.lamp", "palace")
	z.call("lamp", Vector3(26.0, 12.6, 26.0), Color(0.74, 0.90, 1.00), 4.6, 18.0, false)
	z.call("lamp", Vector3(40.0, 13.2, 30.0), Color(0.80, 0.92, 1.00), 4.8, 15.0, true)

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "azure_bell", Vector3(26.0, 10.8, 32.4), "Ring the Azure Dream Pilgrims' Bell & Sign the Grēṭ-Āil Register", func() -> void:
		host.call("action_azure_bell")
	)
	z.call("u", "azure_meditation_tea", Vector3(44.2, 10.4, 30.0), "Offer Incense & Pause in the Cerulean Meditation Hall", func() -> void:
		host.call("action_azure_meditate")
	)
