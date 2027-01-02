extends RefCounted
## ZONE V: singers_amphitheater — Stepped Acoustic Semi-Circle Shell,
## Hammered-Bronze Parabolic Acoustic Focus Baffle (Cross-Zone Link #3!),
## and Covert Singers' Song-Scroll Locker & Vestry (linking cleanly to kora_north!).
## All slabs straddling z = +3.10 split cleanly at z = +3.09 / +3.11 for airtight Shot 19 poché!

const Parts := preload("res://gardans_brait/gb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Walkable Floors at y = +2.40 m & Solid Bedrock Poché Underneath
	# acoustic_shell [-36..-18] x [-14..+4] edge-to-edge across z = +3.10!
	k.call("bx", "gb.trav",   Vector3(-27.0, 2.15, -5.45), Vector3(18.0, 0.50, 17.10), true)
	k.call("bx", "gb.trav",   Vector3(-27.0, 2.15,  3.55), Vector3(18.0, 0.50,  0.90), true)
	# baffle_alcove [-41..-36] x [-10..+2] & singers_vestry [-36..-18] x [-20..-14]
	k.call("bx", "gb.basalt", Vector3(-38.5, 2.15,  -4.0), Vector3( 5.0, 0.50, 12.0), true)
	k.call("bx", "gb.trav.d", Vector3(-27.0, 2.15, -17.0), Vector3(18.0, 0.50,  6.0), true)
	# Solid bedrock poché beneath Zone V (y = -6.80 .. +1.89 m, recessed 2 cm behind z = +3.10 -> 100% solid Shot 20!)
	k.call("bx", "gb.poche",  Vector3(-27.0, -2.50, -8.46), Vector3(18.0, 8.78, 23.08), false)
	k.call("bx", "gb.poche",  Vector3(-27.0, -2.50,  3.56), Vector3(18.0, 8.78,  0.88), false)
	k.call("bx", "gb.poche",  Vector3(-38.5, -2.50,  -4.0), Vector3( 5.0, 8.78, 12.0), false)

	# ---- 2. Acoustic Shell Walls (h = 6.40 m -> top +8.80 m) & Curved Cedar Acoustic Coffer Ribs!
	k.call("wall", "gb.trav", Vector3(-36.0, 2.4,  4.0), Vector3(-18.0, 2.4,  4.0), 6.4, 0.60, [])
	k.call("wall", "gb.trav", Vector3(-36.0, 2.4, -14.0), Vector3(-18.0, 2.4, -14.0), 6.4, 0.60, [
		{"u": 9.0, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(-36.0, 2.4, -14.0), Vector3(-36.0, 2.4, 4.0), 6.4, 0.60, [
		{"u": 10.0, "w": 4.8, "y": -0.02, "h": 4.22, "orders": 1, "head": "point"},
	])
	# Upper east clere-wall above kora_west (+6.3 -> +8.8 m) with pierced acoustic louvers toward Triplet!
	k.call("wall", "gb.trav", Vector3(-18.0, 6.3, -14.0), Vector3(-18.0, 6.3, 4.0), 2.5, 0.55, [
		{"u":  4.5, "w": 2.6, "y": 0.35, "h": 1.65, "orders": 1, "head": "point"},
		{"u":  9.5, "w": 3.2, "y": 0.35, "h": 1.75, "orders": 1, "head": "point"},
		{"u": 14.5, "w": 2.6, "y": 0.35, "h": 1.65, "orders": 1, "head": "point"},
	])
	k.call("bx", "gb.poche", Vector3(-36.0, 5.62, 3.02), Vector3(0.42, 6.48, 0.14), false)
	# Acoustic Shell roof cap + STEPPED XANADU TERRACOTTA ACOUSTIC VAULT CROWN (breaks flat shoebox silhouette in Shot 20!)
	k.call("bx", "gb.walnut",    Vector3(-27.0, 8.90, -5.56), Vector3(18.48, 0.28, 17.28), true)
	k.call("bx", "gb.walnut",    Vector3(-27.0, 8.90,  3.66), Vector3(18.48, 0.28,  1.08), true)
	k.call("bx", "gb.kashi",     Vector3(-27.0, 9.09, -5.47), Vector3(18.0, 0.14, 17.06), false)
	k.call("bx", "gb.kashi",     Vector3(-27.0, 9.09,  3.57), Vector3(18.0, 0.14,  0.86), false)
	k.call("bx", "gb.walnut",    Vector3(-27.0, 9.08,  3.10), Vector3(18.48, 0.08,  0.42), false)
	# Stepped pitched acoustic lantern crest rising above the Amphitheater roof (z <= 2.6 -> clean solid in Shot 20!)
	k.call("bx", "gb.roof.tile", Vector3(-27.0, 9.48, -5.20), Vector3(14.6, 0.44, 13.8), false)
	k.call("bx", "gb.roof.tile", Vector3(-27.0, 9.94, -5.20), Vector3(10.6, 0.42, 10.2), false)
	k.call("bx", "gb.kashi",     Vector3(-27.0, 10.30, -5.20), Vector3( 6.4, 0.26,  6.2), false)
	# Stepped Walnut & Deep-Indigo Acoustic Sound-Coffer Ceiling (bespoke acoustic architecture — NOT copy-paste palace red beams!)
	for rx: float in [-21.0, -25.0, -29.0, -33.0]:
		k.call("bx", "gb.walnut", Vector3(rx, 8.58, -5.0),  Vector3(0.38, 0.36, 17.2), false)
		k.call("bx", "gb.gilt",   Vector3(rx, 8.38, -5.0),  Vector3(0.16, 0.06, 17.0), false)
		k.call("bx", "gb.walnut", Vector3(rx, 8.20,  3.46), Vector3(0.36, 0.34,  0.48), false)
		k.call("bx", "gb.walnut", Vector3(rx, 8.20, -13.46),Vector3(0.36, 0.34,  0.48), false)
		k.call("bx", "gb.walnut", Vector3(rx, 5.48,  3.62), Vector3(0.42, 6.18,  0.18), false)
		k.call("bx", "gb.walnut", Vector3(rx, 5.48, -13.62),Vector3(0.42, 6.18,  0.18), false)
	for cz_c: float in [-9.6, -5.0, -0.4]:
		k.call("bx", "gb.indigo.c", Vector3(-27.0, 8.75, cz_c), Vector3(16.4, 0.08, 3.60), false)
		k.call("bx", "gb.cedar",    Vector3(-27.0, 8.64, cz_c), Vector3(16.4, 0.16, 0.24), false)
	k.call("bx", "gb.cedar",  Vector3(-27.0, 2.98,  3.64), Vector3(17.2, 1.18, 0.12), false)
	k.call("bx", "gb.trav.d", Vector3(-27.0, 3.62,  3.64), Vector3(17.2, 0.10, 0.16), false)
	k.call("bx", "gb.kashi",  Vector3(-27.0, 4.10,  3.65), Vector3(16.8, 0.42, 0.08), false)
	k.call("bx", "gb.cedar",  Vector3(-32.2, 2.98, -13.64),Vector3( 6.8, 1.18, 0.12), false)
	k.call("bx", "gb.cedar",  Vector3(-21.8, 2.98, -13.64),Vector3( 6.8, 1.18, 0.12), false)
	k.call("bx", "gb.kashi",  Vector3(-27.0, 6.10, -13.65),Vector3(16.8, 0.46, 0.08), false)
	# Indigo & saffron acoustic sound-baffle banners + warm brass candle sconces along both side walls!
	for tap_x: float in [-31.0, -27.0, -23.0]:
		k.call("bx",  "gb.indigo.c" if int(absf(tap_x)) != 27 else "gb.saffron.c", Vector3(tap_x, 6.05,  3.56), Vector3(2.30, 2.75, 0.06), false)
		k.call("bx",  "gb.gilt",      Vector3(tap_x, 7.46,  3.54), Vector3(2.50, 0.08, 0.10), false)
		k.call("bx",  "gb.bronze",    Vector3(tap_x, 4.65,  3.44), Vector3(0.14, 0.10, 0.28), false)
		k.call("cyl", "gb.linen",     Vector3(tap_x, 4.84,  3.34), 0.04, 0.22, 8, false)
		k.call("cyl", "gb.glow.fire", Vector3(tap_x, 5.00,  3.34), 0.03, 0.12, 8, false)
		if absf(tap_x + 27.0) > 1.0:
			k.call("bx",  "gb.indigo.c",  Vector3(tap_x, 4.95, -13.56), Vector3(2.30, 2.15, 0.06), false)
			k.call("bx",  "gb.gilt",      Vector3(tap_x, 6.06, -13.54), Vector3(2.50, 0.08, 0.10), false)
			k.call("bx",  "gb.bronze",    Vector3(tap_x, 4.65, -13.44), Vector3(0.14, 0.10, 0.28), false)
			k.call("cyl", "gb.linen",     Vector3(tap_x, 4.84, -13.34), 0.04, 0.22, 8, false)
			k.call("cyl", "gb.glow.fire", Vector3(tap_x, 5.00, -13.34), 0.03, 0.12, 8, false)
	# Carved Stone Architrave Surround framing the Baffle Apse Arch + Twin Gilt Resonance Tuning-Fork Standards!
	for tz: float in [-6.8, -1.2]:
		k.call("bx",  "gb.trav.d", Vector3(-35.62, 4.42, tz), Vector3(0.24, 4.04, 0.46), false)
		k.call("cyl", "gb.trav.d", Vector3(-35.1,  2.74, tz + (-0.95 if tz < -4.0 else 0.95)), 0.36, 0.72, 12, true)
		k.call("cyl", "gb.bronze", Vector3(-35.1,  3.65, tz + (-0.95 if tz < -4.0 else 0.95)), 0.06, 1.15, 10, false)
		k.call("bx",  "gb.gilt",   Vector3(-35.1,  4.25, tz + (-0.95 if tz < -4.0 else 0.95)), Vector3(0.10, 0.08, 0.48), false)
		k.call("cyl", "gb.gilt",   Vector3(-35.1,  4.78, tz + (-0.95 if tz < -4.0 else 0.95) - 0.18), 0.035, 1.02, 8, false)
		k.call("cyl", "gb.gilt",   Vector3(-35.1,  4.78, tz + (-0.95 if tz < -4.0 else 0.95) + 0.18), 0.035, 1.02, 8, false)
	k.call("bx", "gb.trav.d", Vector3(-35.62, 6.62, -4.0), Vector3(0.28, 0.42, 6.10), false)
	k.call("bx", "gb.kashi",  Vector3(-35.60, 7.12, -4.0), Vector3(0.12, 0.48, 5.40), false)

	# ---- 3. Parabolic Sound-Baffle Apse Alcove (X[-41..-36], Z[-10..+2], h = 5.20 m — FULL-WIDTH VELVET BACKDROP, ZERO STONE CRESCENT!)
	k.call("wall", "gb.trav", Vector3(-41.0, 2.4, -10.0), Vector3(-41.0, 2.4,  2.0), 5.2, 0.65, [])
	k.call("wall", "gb.trav", Vector3(-41.0, 2.4, -10.0), Vector3(-36.0, 2.4, -10.0), 5.2, 0.60, [])
	k.call("wall", "gb.trav", Vector3(-41.0, 2.4,   2.0), Vector3(-36.0, 2.4,   2.0), 5.2, 0.60, [])
	k.call("bx", "gb.walnut", Vector3(-38.68, 7.70, -4.0), Vector3(5.64, 0.28, 12.78), true)
	k.call("bx", "gb.kashi",  Vector3(-38.60, 7.90, -4.0), Vector3(5.00, 0.14, 12.00), false)
	# Seamless wall-to-wall recessed dark indigo acoustic velvet lining ALL 3 inner alcove walls (fixes P0-6 100%!)
	k.call("bx", "gb.indigo.c", Vector3(-40.58, 5.00, -4.0),  Vector3(0.10, 5.10, 11.40), false)
	k.call("bx", "gb.indigo.c", Vector3(-38.40, 5.00, -9.62), Vector3(4.30, 5.10,  0.10), false)
	k.call("bx", "gb.indigo.c", Vector3(-38.40, 5.00,  1.62), Vector3(4.30, 5.10,  0.10), false)
	k.call("bx", "gb.gilt",     Vector3(-40.52, 7.36, -4.0),  Vector3(0.14, 0.12, 11.40), false)

	# HERO GADGET #6 / CROSS-ZONE LINK #3: Cleanly Suspended Hammered-Bronze Parabolic Acoustic Focus Baffle!
	var baffle_rig: Dictionary = Parts.parabolic_baffle(k, z, Vector3(-38.6, 2.4, -4.0), lmask)
	z.set_meta("baffle_rig", baffle_rig)

	# ---- 4. Stepped Tiered Acoustic Singers' Amphitheater Benches + Brass Music-Scroll Lectern Stands!
	k.call("bx", "gb.trav.d", Vector3(-28.8, 2.44, -4.5), Vector3(2.8, 0.12, 10.6), false)
	Parts.garden_bench(k, Vector3(-28.78, 2.40, -6.8), 3.4, "e")
	Parts.garden_bench(k, Vector3(-28.78, 2.40, -2.2), 3.4, "e")
	k.call("bx", "gb.trav.d", Vector3(-32.2, 2.64, -4.5), Vector3(2.8, 0.52, 8.6), true)
	k.call("stair_flight", "gb.trav", Vector3(-32.2, 2.40, -9.8), Vector3(-32.2, 2.90, -8.8), 2.4, 3)
	k.call("stair_flight", "gb.trav", Vector3(-32.2, 2.40,  0.8), Vector3(-32.2, 2.90, -0.2), 2.4, 3)
	Parts.garden_bench(k, Vector3(-31.98, 2.90, -6.5), 2.8, "e")
	Parts.garden_bench(k, Vector3(-31.98, 2.90, -2.5), 2.8, "e")
	# Brass choir chant-scroll music stands arrayed cleanly in front of the singers (ornate gilt fronts + cream chant sheets)!
	for msp: Vector3 in [Vector3(-26.8, 2.40, -7.2), Vector3(-26.8, 2.40, -4.5), Vector3(-26.8, 2.40, -1.8)]:
		k.call("cyl", "gb.bronze.d", msp + Vector3(0, 0.52, 0), 0.035, 1.04, 8, false)
		k.call("cyl", "gb.bronze.d", msp + Vector3(0, 0.05, 0), 0.22,  0.08, 10, false)
		k.call("cyl", "gb.gilt",     msp + Vector3(0, 0.11, 0), 0.14,  0.05, 10, false)
		k.call("bx",  "gb.walnut",   msp + Vector3(0, 1.06, 0), Vector3(0.06, 0.38, 0.54), false)
		k.call("bx",  "gb.gilt",     msp + Vector3(0.036, 1.06, 0), Vector3(0.02, 0.28, 0.42), false)
		k.call("bx",  "gb.parch",    msp + Vector3(-0.04, 1.07, 0), Vector3(0.03, 0.28, 0.42), false)
		k.call("bx",  "gb.brass",    msp + Vector3(-0.05, 0.89, 0), Vector3(0.06, 0.04, 0.54), false)
	k.call("bx", "gb.rug", Vector3(-23.5, 2.416, -4.5), Vector3(4.8, 0.020, 6.4), false)
	# Ceremonial carved-cedar & mother-of-pearl Xanadui hammered dulcimer accompanying the Singers!
	Parts.KMeshyProps.place(z, "meshy_xanadu_grand_dulcimer", Vector3(-25.0, 2.40, 0.45), PI * 0.5, 0.94, true, true, lmask)

	# ---- 5. Covert Singers' Song-Scroll Vestry (X[-36..-18], Z[-20..-14], h = 3.90 m)
	k.call("wall", "gb.trav", Vector3(-36.0, 2.4, -20.0), Vector3(-36.0, 2.4, -14.0), 3.9, 0.60, [])
	k.call("wall", "gb.trav", Vector3(-36.0, 2.4, -20.0), Vector3(-18.0, 2.4, -20.0), 3.9, 0.60, [])
	k.call("bx", "gb.walnut", Vector3(-27.0, 6.38, -17.0), Vector3(18.48, 0.24, 6.4), true)
	k.call("bx", "gb.roof.tile", Vector3(-27.0, 6.58, -17.0), Vector3(17.8, 0.16, 5.8), false)
	# Rustic smoked-oak Vestry ceiling beams + cut-stone architrave trim framing the left doorway!
	for vx: float in [-33.0, -29.0, -25.0, -21.0]:
		k.call("bx", "gb.oak.d",  Vector3(vx, 6.12, -17.0), Vector3(0.28, 0.24, 5.4), false)
		k.call("bx", "gb.walnut", Vector3(vx, 5.90, -19.46), Vector3(0.26, 0.22, 0.42), false)
		k.call("bx", "gb.walnut", Vector3(vx, 5.90, -14.54), Vector3(0.26, 0.22, 0.42), false)
	k.call("bx", "gb.trav.d", Vector3(-28.18, 3.85, -14.36), Vector3(0.24, 2.90, 0.16), false)
	k.call("bx", "gb.trav.d", Vector3(-25.82, 3.85, -14.36), Vector3(0.24, 2.90, 0.16), false)
	k.call("bx", "gb.trav.d", Vector3(-27.00, 5.38, -14.38), Vector3(2.68, 0.22, 0.18), false)
	k.call("bx", "gb.rug", Vector3(-27.0, 2.416, -17.0), Vector3(12.8, 0.020, 2.8), false)
	Parts.scroll_shelf(k, Vector3(-35.2, 2.40, -17.0), 4.2, false)
	Parts.scroll_shelf(k, Vector3(-28.0, 2.40, -19.2), 3.6, true)
	for bx: float in [-32.4, -23.0]:
		k.call("bx", "gb.saffron.c", Vector3(bx, 4.65, -19.62), Vector3(1.25, 1.90, 0.06), false)
		k.call("bx", "gb.gilt",      Vector3(bx, 5.62, -19.60), Vector3(1.42, 0.08, 0.10), false)
	# Covert Brass-Bound Singers' Song-Scroll Locker elevated prominently on a low stone plinth!
	k.call("bx", "gb.trav.d", Vector3(-31.5, 2.52, -18.4), Vector3(1.56, 0.24, 1.04), true)
	Parts.archival_chest(k, Vector3(-31.5, 2.64, -18.4), "gb.cedar", "gb.gilt", z, lmask, 0.0, false)
	Parts.writing_desk(k, Vector3(-23.0, 2.4, -18.6), 2.4)
	k.call("cyl", "gb.brass", Vector3(-23.7, 3.30, -18.5), 0.09, 0.16, 10, false)
	k.call("cyl", "gb.glow.fire", Vector3(-23.7, 3.44, -18.5), 0.035, 0.10, 8, false)
	Parts.low_stool(k, Vector3(-23.0, 2.4, -17.4), 1.3, "gb.saffron.c")
	Parts.harvest_basket(k, Vector3(-33.4, 2.4, -18.7), 0.78)

	# ---- 6. Dramatic Chiaroscuro Bespoke Acoustic Chandelier & Vestry Iron Lantern (2 lamps within budget)
	Parts.hanging_lamp(z, Vector3(-28.5, 7.25, -4.5), 8.62, "gb.glow.fire", "acoustic")
	Parts.hanging_lamp(z, Vector3(-27.5, 5.45, -17.0), 6.26, "gb.glow.fire", "iron")
	z.call("lamp", Vector3(-28.5, 7.10, -4.5), Color(1.00, 0.72, 0.32), 6.0, 23.0, true)
	z.call("lamp", Vector3(-27.5, 5.30, -17.0), Color(1.00, 0.66, 0.26), 4.8, 16.5, true)

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "acoustic_baffle", Vector3(-37.2, 3.8, -4.0), "Aim & resonate the Brass Parabolic Acoustic Baffle", func() -> void:
		host.call("action_tune_acoustic_baffle")
	, "use", {"shapes": [baffle_rig["pivot"]]})
	z.call("u", "singers_locker", Vector3(-31.5, 3.4, -17.8), "Search the Hidden Singers' Song-Scroll Locker", func() -> void:
		host.call("action_open_singers_locker")
	, "loot")
