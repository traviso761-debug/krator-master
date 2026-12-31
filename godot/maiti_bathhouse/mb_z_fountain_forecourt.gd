extends RefCounted
## ZONE II: fountain_forecourt — Complete Ceremonial Opaline Sinter Staircase (0.0 -> +1.2 m,
## ZERO buried stairs or black cliffs!), Cascading Scalloped Rimstone Sinter Pools with Falling
## Water Veils, Monumental Mighty Fountain Court (+1.2 m) with Slender Tapered Timurid Minarets,
## Public Samovar Tea Arbor, and Dark-Cedar Sandal Vestibule with True Recessed Pigeonhole Cubbies!

const Parts := preload("res://maiti_bathhouse/mb_parts.gd")
const CdFlow := preload("res://citadel/cd_flow.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. COMPLETE CEREMONIAL SINTER STAIRCASE (y = 0.0 -> +1.20 m) & SCALLOPED RIMSTONE CASCADES!
	# Broad 8-step ceremonial staircase descending cleanly ALL THE WAY to y = 0.00 m plaza floor!
	k.call("stair_flight", "mb.sinter", Vector3(-3.005, 0.0, 26.0), Vector3(-3.005, 1.20, 22.8), 5.95, 8)
	k.call("stair_flight", "mb.sinter", Vector3( 3.005, 0.0, 26.0), Vector3( 3.005, 1.20, 22.8), 5.95, 8)
	# Carved cream travertine cheek-walls flanking the central ceremonial staircase (y = 0.0..1.35 m)
	for cx_w: float in [-6.12, 6.12]:
		k.call("bx", "mb.trav", Vector3(cx_w, 0.65, 24.4), Vector3(0.36, 1.30, 3.30), true)
		k.call("bx", "mb.gilt", Vector3(cx_w, 1.33, 24.4), Vector3(0.42, 0.06, 3.36), false)
	# Upper cascade terrace apron z:[18,23] at y = +1.20 m (split cleanly across X = -0.005 / +0.005!)
	k.call("bx", "mb.sinter", Vector3(-6.0025, 0.95, 20.5), Vector3(11.995, 0.50, 5.2), true)
	k.call("bx", "mb.sinter", Vector3( 7.0025, 0.95, 20.5), Vector3(13.995, 0.50, 5.2), true)

	# SWEEPING 5-TIER SCALLOPED TRAVERTINE RIMSTONE SINTER CASCADE BASINS (culminating FLUSH at y=+1.20 m -> 0 floating rim bar!)
	var cascade_flow := CdFlow.new()
	var casc_idx := 0
	for side_x: float in [-9.2, 10.0]:
		var sw := 5.6 if side_x < 0.0 else 7.4
		for ti in 5:
			var ty := 0.22 * float(ti + 1)
			var tz := 26.8 - float(ti) * 1.15
			# Solid stepped travertine rimstone terrace wall + recessed pool interior + flush-stepped outer lip!
			k.call("bx", "mb.sinter",     Vector3(side_x, ty * 0.5, tz), Vector3(sw, ty, 1.24), true)
			k.call("bx", "mb.sinter.wet", Vector3(side_x, ty + 0.045, tz + 0.56), Vector3(sw, 0.09, 0.16), false)   # top tier y=1.19 m (flush!)
			k.call("bx", "mb.sinter.wet", Vector3(side_x - sw * 0.48, ty + 0.045, tz), Vector3(0.18, 0.09, 1.20), false)
			k.call("bx", "mb.sinter.wet", Vector3(side_x + sw * 0.48, ty + 0.045, tz), Vector3(0.18, 0.09, 1.20), false)
			k.call("bx", "mb.kashi",      Vector3(side_x, ty + 0.015, tz - 0.04), Vector3(sw - 0.44, 0.03, 0.96), false)
			Parts.fountain_water_surface(z, "RimstonePool_%d" % casc_idx, Vector3(side_x, ty + 0.072, tz - 0.04), (sw - 0.46) * 0.5, lmask, {
				"shape": "rect", "w": sw - 0.46, "d": 0.96, "has_rings": false,
				"colour": Vector3(0.014, 0.096, 0.102), "clarity": 1.6, "caustic_k": 0.65,
			})
			casc_idx += 1
			# Live animated torn water sheet spilling down the travertine weir to the tier below!
			var weir_edge := PackedVector3Array()
			var hw_w := sw * 0.39
			for wi in 7:
				var wx := lerpf(side_x - hw_w, side_x + hw_w, float(wi) / 6.0)
				weir_edge.append(Vector3(wx, ty + 0.082, tz + 0.63))
			var land_y := 0.02 if ti == 0 else (0.22 * float(ti) + 0.072)
			cascade_flow.sheet(weir_edge, Vector3(0.0, 0.03, 0.34), land_y, {"seg": 7, "dense": 0.72, "air": 0.25, "reach": 0.22})
			# Curved scalloped travertine sinter lobes softening the terrace rim (staggered base -> 0 coplanar!)
			for si_l in 3:
				var lx := side_x + (float(si_l) - 1.0) * (sw * 0.28)
				var by_l := 0.015 + float(ti) * 0.022 + float(si_l) * 0.008
				var lh := (ty + 0.04) - by_l
				k.call("cyl", "mb.sinter", Vector3(lx, by_l + lh * 0.5, tz + 0.52), 0.78, lh, 12, false)
	var casc_mi := cascade_flow.build(z, "RimstoneCascadesWater", {"rate": 1.45, "flutter": 0.010, "opacity": 0.86, "far": 220.0})
	if casc_mi != null:
		casc_mi.layers = lmask

	# P0-1 FIX: Solid bedrock poché STRICTLY BELOW stairs under z:[22.8,26.0] (y1 = -0.02 m -> ZERO black cliff!)
	# High substructure poché strictly BEHIND z = 22.8 under the +1.2 m court terrace (inset 4 cm from x=-12 -> 0 coplanar!)
	k.call("bx", "mb.poche", Vector3(-5.985, -3.21, 15.4), Vector3(11.95, 7.80, 14.8), false)  # z:[8.0, 22.8], y:[-7.11,+0.69]
	k.call("bx", "mb.poche", Vector3( 7.005, -3.21, 15.4), Vector3(13.99, 7.80, 14.8), false)
	k.call("bx", "mb.poche", Vector3(-5.985, -3.565, 24.4), Vector3(11.95, 7.09, 3.2), false)  # z:[22.8, 26.0], y:[-7.11,-0.02]!
	k.call("bx", "mb.poche", Vector3( 7.005, -3.565, 24.4), Vector3(13.99, 7.09, 3.2), false)
	k.call("bx", "mb.sinter", Vector3(0.0, 0.92, 15.4), Vector3(0.14, 0.50, 14.8), false)

	# ---- 2. MIGHTY FOUNTAIN GEYSER COURT (x:[-12,+14], z:[+8,+18], y = +1.20 m — clean marble paving, 0 stray strip!)
	k.call("bx", "mb.sinter", Vector3(-6.0025, 0.95, 13.0), Vector3(11.995, 0.50, 10.2), true)
	k.call("bx", "mb.sinter", Vector3( 7.0025, 0.95, 13.0), Vector3(13.995, 0.50, 10.2), true)
	# Warm sandstone plinth fascia hiding foundation band along west & north terrace walls (eliminates black strip in 03/04!)
	k.call("bx", "mb.sandstone", Vector3(-11.68, 1.56, 13.0), Vector3(0.18, 0.72, 10.0), false)
	k.call("bx", "mb.sandstone", Vector3( 21.00, 1.52,  8.24), Vector3(13.6, 0.64,  0.18), false)
	# CENTERPIECE: Sculpted Mighty Fountain Opaline Sinter Basin & Open-Cap Translucent Water Veils!
	Parts.mighty_fountain(k, z, Vector3(0.0, 1.20, 13.4), lmask)
	# Monumental 8-step Marble Stair climbing y=+1.20 -> +2.40 m into the Twin-Minaret Turquoise Pishtaq!
	k.call("stair_flight", "mb.marble", Vector3(-1.35, 1.20, 10.45), Vector3(-1.35, 2.40, 8.05), 2.66, 8)
	k.call("stair_flight", "mb.marble", Vector3( 1.35, 1.20, 10.45), Vector3( 1.35, 2.40, 8.05), 2.66, 8)

	# Monumental Twin-Minaret Glazed Turquoise *Pishtaq* with Tall Tapered Timurid Minarets & Sherefe Balconies!
	for sx: float in [-4.5, 4.5]:
		k.call("bx",  "mb.sandstone", Vector3(sx, 5.20, 8.25), Vector3(2.85, 8.00, 1.65), true)
		k.call("bx",  "mb.turq",      Vector3(sx, 5.20, 9.10), Vector3(2.25, 6.80, 0.14), false)
		k.call("bx",  "mb.kashi",     Vector3(sx, 5.20, 9.20), Vector3(1.55, 5.40, 0.08), false)
		# Tall slender tapered fluted Timurid minaret (y = 9.20..17.8 m!) with projecting sherefe balcony & spire!
		var min_p: Array[Vector2] = [
			Vector2(0.98, 0.00), Vector2(0.92, 0.65), Vector2(0.76, 3.80),
			Vector2(0.72, 4.70), Vector2(1.06, 5.05), Vector2(1.08, 5.55),   # projecting sherefe gallery balcony!
			Vector2(0.60, 5.62), Vector2(0.56, 6.95), Vector2(0.64, 7.25),
		]
		k.call("lathe_at", "mb.bannai", Vector2(sx, 8.25), min_p, 16, 9.20)
		var cap_p: Array[Vector2] = [
			Vector2(0.62, 0.00), Vector2(0.66, 0.36), Vector2(0.42, 0.88), Vector2(0.14, 1.24), Vector2(0.03, 1.55),
		]
		k.call("lathe_at", "mb.verdigris", Vector2(sx, 8.25), cap_p, 14, 16.40)
		k.call("cyl", "mb.gilt", Vector3(sx, 14.55, 8.25), 1.12, 0.16, 16, false)       # gilded balcony cornice
		k.call("cyl", "mb.gilt", Vector3(sx, 18.22, 8.25), 0.09, 0.72, 10, false)       # finial spire
	# High glazed pishtaq spandrel arch spanning between the twin towers (split at X=-0.005/+0.005!)
	k.call("bx", "mb.turq", Vector3(-2.15, 7.20, 8.25), Vector3(4.28, 3.20, 1.35), false)
	k.call("bx", "mb.turq", Vector3( 2.15, 7.20, 8.25), Vector3(4.28, 3.20, 1.35), false)
	k.call("bx", "mb.gilt", Vector3(-2.15, 8.95, 8.25), Vector3(4.28, 0.24, 1.50), false)
	k.call("bx", "mb.gilt", Vector3( 2.15, 8.95, 8.25), Vector3(4.28, 0.24, 1.50), false)
	Parts.fountain_emblem(k, Vector3(0.0, 7.20, 8.96), "z", 1.15, 1.0)
	Parts.cypress_planter(k, Vector3(-10.4, 1.20, 15.8), 1.12)
	Parts.cypress_planter(k, Vector3( 10.4, 1.20, 15.8), 1.12)
	Parts.lamp_tree(k, Vector3(-7.4, 1.20, 9.6))
	Parts.lamp_tree(k, Vector3( 7.4, 1.20, 9.6))

	# ---- 3. PUBLIC SAMOVAR & SPICED-TEA ARBOR (x:[+14,+28], z:[+8,+26], y = +1.20 m!)
	k.call("bx", "mb.sinter",    Vector3(21.0,  0.95, 17.0), Vector3(14.0, 0.50, 18.0), true)
	k.call("bx", "mb.poche",     Vector3(21.0, -3.21, 16.8), Vector3(13.8, 7.80, 17.4), false)
	k.call("bx", "mb.sandstone", Vector3(21.0,  0.35, 25.84), Vector3(14.0, 0.72, 0.36), false)   # warm stone plinth face!
	for cx: float in [15.2, 20.8, 26.8]:
		for cz: float in [9.4, 16.0, 22.8]:
			if absf(cx - 20.8) < 0.2 and absf(cz - 16.0) < 0.2:
				continue
			k.call("bx",  "mb.sandstone", Vector3(cx, 1.38, cz), Vector3(0.46, 0.36, 0.46), false)
			k.call("cyl", "mb.cedar",     Vector3(cx, 3.12, cz), 0.16, 3.40, 10, true)
			k.call("bx",  "mb.rosewood",  Vector3(cx, 4.62, cz), Vector3(0.56, 0.24, 0.56), false)
	k.call("bx", "mb.beam", Vector3(15.2, 4.86, 16.1), Vector3(0.28, 0.32, 13.8), false)
	k.call("bx", "mb.beam", Vector3(26.8, 4.86, 16.1), Vector3(0.28, 0.32, 13.8), false)
	k.call("bx", "mb.beam", Vector3(21.0, 4.86,  9.4), Vector3(12.0, 0.32,  0.28), false)
	k.call("bx", "mb.beam", Vector3(21.0, 4.86, 22.8), Vector3(12.0, 0.32,  0.28), false)
	for rz_a: float in [11.4, 13.7, 16.0, 18.3, 20.6]:
		k.call("bx", "mb.beam", Vector3(21.0, 4.88, rz_a), Vector3(11.4, 0.20, 0.22), false)
	k.call("bx", "mb.cedar",     Vector3(21.0, 5.06, 16.1), Vector3(12.6, 0.16, 14.4), false)
	k.call("bx", "mb.canvas",    Vector3(21.0, 5.22, 16.1), Vector3(13.0, 0.14, 14.8), false)
	k.call("bx", "mb.silk.gold", Vector3(21.0, 4.70, 23.02), Vector3(12.2, 0.24, 0.08), false)
	Parts.samovar_station(k, Vector3(21.0, 1.20, 10.6))
	k.call("bx", "mb.cedar",  Vector3(20.9, 1.56, 16.0), Vector3(2.10, 0.72, 3.60), true)
	k.call("bx", "mb.marble", Vector3(20.9, 1.94, 16.0), Vector3(2.22, 0.06, 3.72), false)
	k.call("cyl", "mb.brass",   Vector3(20.9, 1.99, 16.0), 0.42, 0.04, 14, false)
	k.call("cyl", "mb.copper",  Vector3(20.9, 2.16, 16.0), 0.15, 0.28, 12, false)
	for tz_c: float in [14.8, 17.2]:
		k.call("cyl", "mb.celadon", Vector3(20.4, 2.04, tz_c), 0.09, 0.14, 10, false)
		k.call("cyl", "mb.celadon", Vector3(21.4, 2.04, tz_c), 0.09, 0.14, 10, false)
	Parts.cushioned_bench(k, Vector3(17.9, 1.20, 16.0), 3.4, "z", "mb.silk.gold", -1.0)
	Parts.cushioned_bench(k, Vector3(23.9, 1.20, 16.0), 3.4, "z", "mb.silk.gold",  1.0)
	Parts.hanging_lantern(k, Vector3(20.9, 4.05, 16.0), 4.78, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(20.9, 4.05, 11.4), 4.78, "mb.glow.amber")

	# ---- 4. COMPRESSED DARK-CEDAR SANDAL & JADE-TALLY VESTIBULE (x:[-6,+6], z:[+2,+8], y=+2.4, h=2.60 m!)
	k.call("bx", "mb.trav",      Vector3(-3.005, 2.15, 5.0), Vector3(5.99, 0.50, 6.2), true)
	k.call("bx", "mb.trav",      Vector3( 3.005, 2.15, 5.0), Vector3(5.99, 0.50, 6.2), true)
	k.call("bx", "mb.sinter",    Vector3( 0.000, 2.13, 5.0), Vector3(0.14, 0.50, 6.2), false)
	k.call("bx", "mb.rug",       Vector3(-0.78,  2.415, 5.0), Vector3(1.52, 0.022, 5.5), false)
	k.call("bx", "mb.rug",       Vector3( 0.78,  2.415, 5.0), Vector3(1.52, 0.022, 5.5), false)
	k.call("bx", "mb.silk.gold", Vector3( 0.00,  2.424, 5.0), Vector3(0.16, 0.012, 5.48), false)
	k.call("bx", "mb.brass",     Vector3( 0.00,  2.420, 2.18), Vector3(2.68, 0.024, 0.22), false)
	k.call("bx", "mb.poche",     Vector3(-3.01, -2.61, 5.0), Vector3(5.98, 9.00, 6.0), false)
	k.call("bx", "mb.poche",     Vector3( 3.01, -2.61, 5.0), Vector3(5.98, 9.00, 6.0), false)
	k.call("wall", "mb.sandstone", Vector3(-6.0, 2.4, 8.0), Vector3(6.0, 2.4, 8.0), 2.8, 0.60, [
		{"u": 6.0, "w": 2.60, "y": -0.02, "h": 2.52, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.cedar", Vector3(-6.0, 2.4, 2.0), Vector3(-6.0, 2.4, 8.0), 2.8, 0.45, [
		{"u": 3.0, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "flat"},
	])
	k.call("wall", "mb.cedar", Vector3( 6.0, 2.4, 2.0), Vector3( 6.0, 2.4, 8.0), 2.8, 0.45, [
		{"u": 3.0, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "flat"},
	])
	k.call("bx", "mb.cedar",    Vector3(-3.005, 5.16, 5.0), Vector3(6.19, 0.34, 6.2), true)
	k.call("bx", "mb.cedar",    Vector3( 3.005, 5.16, 5.0), Vector3(6.19, 0.34, 6.2), true)
	k.call("bx", "mb.cedar",    Vector3( 0.000, 5.42, 5.0), Vector3(0.42, 0.16, 6.2), false)
	k.call("bx", "mb.verdigris",Vector3(-3.01,  5.48, 5.0), Vector3(6.18, 0.22, 6.4), false)
	k.call("bx", "mb.verdigris",Vector3( 3.01,  5.48, 5.0), Vector3(6.18, 0.22, 6.4), false)
	k.call("bx", "mb.poche", Vector3(-0.08, 5.20, 8.0), Vector3(0.14, 0.56, 0.56), false)

	# TRUE RECESSED OPEN-FRONT SANDAL PIGEONHOLE CUBBIES WITH ROLLED WHITE TOWELS & WOODEN CLOGS (ZERO flat stickers!)
	for sx: float in [-3.45, 3.45]:
		# Dark recessed backboard (z=2.36) + 4 vertical divider stiles + 5 horizontal cubby shelves creating real 3D pockets!
		k.call("bx", "mb.beam", Vector3(sx, 3.56, 2.38), Vector3(2.44, 2.32, 0.08), true)
		for st_x: float in [-1.18, -0.40, 0.40, 1.18]:
			k.call("bx", "mb.rosewood", Vector3(sx + st_x, 3.56, 2.64), Vector3(0.08, 2.30, 0.46), false)
		for sh_y: float in [2.44, 2.94, 3.44, 3.94, 4.44, 4.70]:
			k.call("bx", "mb.rosewood", Vector3(sx, sh_y, 2.64), Vector3(2.44, 0.06, 0.46), false)
		k.call("bx", "mb.gilt", Vector3(sx, 4.74, 2.86), Vector3(2.48, 0.06, 0.06), false)
		# Inside the real 3D open pockets: rolled white linen bath towels (cylinders!) + pairs of wooden clogs with red straps!
		for tx_o: float in [-0.79, 0.0, 0.79]:
			for row_y: float in [4.08, 4.54]:
				for rx_o: float in [-0.14, 0.14]:
					k.call("cyl", "mb.linen", Vector3(sx + tx_o + rx_o, row_y, 2.66), 0.10, 0.24, 10, false)
					k.call("cyl", "mb.gilt",  Vector3(sx + tx_o + rx_o, row_y, 2.66), 0.106, 0.03, 10, false)
			for clog_y: float in [3.02, 3.52]:
				for cl_s: float in [-0.14, 0.14]:
					k.call("bx", "mb.plank",    Vector3(sx + tx_o + cl_s, clog_y, 2.66), Vector3(0.11, 0.07, 0.28), false)
					k.call("bx", "mb.silk.red", Vector3(sx + tx_o + cl_s, clog_y + 0.05, 2.68), Vector3(0.11, 0.04, 0.09), false)
		# Low cushioned cedar shoe-removal bench in front of cubbies
		k.call("bx", "mb.rosewood",  Vector3(sx, 2.68, 3.65), Vector3(1.85, 0.48, 0.56), true)
		k.call("bx", "mb.silk.gold", Vector3(sx, 2.95, 3.65), Vector3(1.72, 0.08, 0.48), false)
	for px_v: float in [-1.42, 1.42]:
		k.call("bx", "mb.rosewood", Vector3(px_v, 3.68, 2.38), Vector3(0.22, 2.56, 0.14), false)
		k.call("bx", "mb.gilt",     Vector3(px_v, 3.68, 2.46), Vector3(0.08, 2.44, 0.04), false)
	Parts.hanging_lantern(k, Vector3(-2.6, 4.35, 5.0), 5.00, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3( 2.6, 4.35, 5.0), 5.00, "mb.glow.amber")

	# ---- 5. Lighting & Sunlit Geyser Shaft (4 lamps <= budget!)
	var geyser_l: Light3D = z.call("lamp", Vector3(0.0, 6.5, 13.4), Color(1.00, 0.88, 0.62), 2.8, 18.0, false)
	z.call("fall", "GeyserSteam", Vector3(0.0, 2.2, 13.4), Vector2(0.0, 0.95), Vector2(6.8, 2.35), geyser_l, {"k": 0.014, "e": 0.72, "dust": 0.55})
	z.call("lamp", Vector3(20.9, 4.0, 15.0), Color(1.00, 0.72, 0.34), 2.4, 15.0, false)
	z.call("lamp", Vector3( 0.0, 4.4,  5.0), Color(1.00, 0.58, 0.22), 1.8,  9.0, false)
	z.call("lamp", Vector3( 0.0, 3.2, 22.0), Color(0.70, 0.92, 0.90), 1.8, 14.0, false)

	# ---- 6. Interactive Prompts (Gadgets #4 & #5)
	z.call("u", "fountain_gauge", Vector3(0.0, 2.4, 17.8), "Read & vent the Mighty Fountain Pressure Gauge", func() -> void:
		host.call("action_fountain_gauge")
	)
	z.call("u", "samovar_tap", Vector3(21.0, 2.3, 11.4), "Pour Spiced Ginger-Mint Tea from Samovar (4 qud)", func() -> void:
		host.call("action_samovar_tea")
	)
