extends RefCounted
## ZONE VIII: azure_hermit_cove — HIDDEN NORTH-WEST REED ISLE FOR GRĒṬ-ĀIL NIGHT-FISHERMONKS!
## Houses:
##   - Night-Fishermonks' Skiff Shed with moored dark-indigo Grēṭ-Āil fishing skiff & locker
##   - Sleeping-Wheel Doctrinal Debate Bench (4/4 seated!) & Azure Dream Lotus-Mortar Hearth
##   - West Reed-Screen Indigo Lantern Gallery linking back toward Pleasure-Dome Pavilion
## Tier 2-3 Mood: quiet indigo-and-amber refuge veiled by tall outer marsh reeds!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var py := SrPlan.PIER_Y       # +0.90 m

	# ---- 1. Night-Fishermonks' Skiff Shed (X in [-36, -22], Z in [-42, -28], y = +0.90 m!)
	# Walkable U-shaped dock wrapping around an open indoor skiff water-slip (x:[-33,-25], z:[-40,-35.5])!
	k.call("bx", "sr.timber", Vector3(-29.0, py - 0.14, -31.75), Vector3(14.0, 0.28, 7.50), true)   # South dock apron
	k.call("bx", "sr.timber", Vector3(-34.5, py - 0.14, -38.75), Vector3( 3.0, 0.28, 6.50), true)   # West dock finger
	k.call("bx", "sr.timber", Vector3(-23.5, py - 0.14, -38.75), Vector3( 3.0, 0.28, 6.50), true)   # East dock finger
	k.call("bx", "sr.timber", Vector3(-29.0, py - 0.14, -41.25), Vector3( 8.0, 0.28, 1.50), true)   # North slip rim
	# Guardrail curbing along open indoor water-slip edge so WalkAudit never leaks into water!
	k.call("bx", "sr.cedar", Vector3(-29.0, py + 0.45, -35.55), Vector3(8.0, 0.90, 0.20), true)
	k.call("bx", "sr.cedar", Vector3(-33.05, py + 0.45, -38.0), Vector3(0.20, 0.90, 5.0), true)
	k.call("bx", "sr.cedar", Vector3(-24.95, py + 0.45, -38.0), Vector3(0.20, 0.90, 5.0), true)
	# Moored dark indigo Grēṭ-Āil Night-Fishermonk Skiff floating inside the sheltered slip!
	Parts.azure_skiff(k, Vector3(-29.0, 0.0, -38.2), PI * 0.5)
	# Skiff Shed Walls (opening East to Berth D at z=-33, West to Debate Hearth at z=-34, South via Channel Blind!)
	k.call("wall", "sr.cedar", Vector3(-36.0, py, -42.0), Vector3(-22.0, py, -42.0), 4.2, 0.34, [
		{"u": 7.0, "w": 3.4, "y": 1.1, "h": 1.9},
	])
	k.call("wall", "sr.cedar", Vector3(-22.0, py - 0.08, -42.0), Vector3(-22.0, py - 0.08, -28.0), 4.28, 0.34, [
		{"u": 9.0, "w": 3.0, "y": 0.0, "h": 3.28},
	])
	k.call("wall", "sr.cedar", Vector3(-36.0, py - 0.08, -42.0), Vector3(-36.0, py - 0.08, -28.0), 4.28, 0.34, [
		{"u": 8.0, "w": 3.2, "y": 0.0, "h": 3.28},
	])
	k.call("bx", "sr.reed.thatch", Vector3(-29.0, py + 4.34, -35.0), Vector3(14.6, 0.28, 14.6), false)
	# Skiff Shed Locker & coiled fishing nets!
	Parts.woven_chest(k, Vector3(-26.8, py, -30.0), 0.0, false)
	Parts.reed_truss_bundle(k, Vector3(-33.8, py + 0.30, -30.2), 0.0, 2.2, 0.28)

	# ---- 2. Sleeping-Wheel Debate Circle & Azure Dream Lotus-Mortar Hearth (X in [-54, -36], Z in [-42, -28]!)
	k.call("bx", "sr.timber", Vector3(-45.0, py - 0.14, -35.0), Vector3(18.0, 0.28, 14.0), true)
	for px: float in [-53.2, -45.0, -36.8]:
		for pz: float in [-41.2, -28.8]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, pz), 0.20, 3.04, 8, false)
	# Enclosed cedar & indigo-curtained sanctuary walls starting at py - 0.12 (ZERO floor-wall light slit!)
	k.call("wall", "sr.cedar", Vector3(-54.0, py - 0.12, -42.0), Vector3(-54.0, py - 0.12, -28.0), 4.66, 0.36, [
		{"u": 7.0, "w": 2.6, "y": 1.32, "h": 1.6},
	])
	for dz_h: float in [-0.65, 0.0, 0.65]:
		k.call("cyl", "sr.cedar.carv", Vector3(-54.0, py + 2.00, -35.0 + dz_h), 0.04, 1.62, 6, false)
	k.call("bx", "sr.cedar.carv", Vector3(-54.0, py + 1.18, -35.0), Vector3(0.46, 0.09, 2.72), false)
	k.call("bx", "sr.cedar.carv", Vector3(-54.0, py + 2.82, -35.0), Vector3(0.46, 0.10, 2.72), false)
	k.call("wall", "sr.cedar", Vector3(-54.0, py - 0.12, -42.0), Vector3(-36.0, py - 0.12, -42.0), 4.66, 0.36, [
		{"u": 5.0, "w": 2.4, "y": 1.32, "h": 1.6},
		{"u": 13.0, "w": 2.4, "y": 1.32, "h": 1.6},
	])
	for wx_h: float in [-49.0, -41.0]:
		for dx_h: float in [-0.6, 0.0, 0.6]:
			k.call("cyl", "sr.cedar.carv", Vector3(wx_h + dx_h, py + 2.00, -42.0), 0.04, 1.62, 6, false)
		k.call("bx", "sr.cedar.carv", Vector3(wx_h, py + 1.18, -42.0), Vector3(2.52, 0.09, 0.46), false)
		k.call("bx", "sr.cedar.carv", Vector3(wx_h, py + 2.82, -42.0), Vector3(2.52, 0.10, 0.46), false)
	k.call("wall", "sr.cedar", Vector3(-54.0, py - 0.12, -28.0), Vector3(-36.0, py - 0.12, -28.0), 4.66, 0.36, [
		{"u": 9.0, "w": 3.2, "y": 0.0, "h": 3.32},
	])
	# Continuous dark carved-cedar floor baseboards sealing all perimeter floor-wall corners cleanly!
	k.call("bx", "sr.cedar.pitch", Vector3(-53.72, py + 0.10, -35.0), Vector3(0.18, 0.20, 13.6), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-45.0,  py + 0.10, -41.72), Vector3(17.4, 0.20, 0.18), false)
	# Exposed cedar ceiling rafters + seated pitched woven-thatch roof above Debate Sanctuary!
	for rx_h: float in [-50.5, -45.0, -39.5]:
		k.call("bx", "sr.cedar.carv", Vector3(rx_h, py + 4.30, -35.0), Vector3(0.24, 0.24, 13.6), false)
	k.call("bx", "sr.reed.thatch", Vector3(-45.0, py + 4.56, -35.0), Vector3(18.8, 0.28, 14.6), false)
	k.call("pitched_thatch_roof", "sr.reed.thatch", "sr.cedar", Vector3(-45.0, py + 4.66, -35.0), 19.2, 14.8, 2.20, true)
	# Indigo woven prayer carpet (raised 1.8 cm -> ZERO coplanar!)
	k.call("bx", "sr.reed.indmat", Vector3(-45.0, py + 0.018, -35.0), Vector3(10.5, 0.020, 8.2), false)
	# Hero Prop: Azure Dream Lotus-Mortar & Dream-Cup Steeping Hearth at (-45.0, py, -37.2)!
	var hearth := Parts.lotus_mortar_hearth(k, z, Vector3(-45.0, py, -37.2), lmask)
	# Intimate Facing Sleeping-Wheel Doctrinal Debate Circle around a Low Carved Cedar Scroll & Tea Table!
	# Low center scroll table at (-44.6, py, -34.2) laden with unrolled parchment scrolls, celadon cups & blue lotus!
	k.call("bx", "sr.cedar.carv", Vector3(-44.6, py + 0.22, -34.2), Vector3(2.80, 0.44, 1.32), true)
	k.call("bx", "sr.lacq.ind",   Vector3(-44.6, py + 0.46, -34.2), Vector3(2.88, 0.05, 1.38), false)
	k.call("bx", "sr.parch",      Vector3(-45.2, py + 0.50, -34.2), Vector3(0.95, 0.03, 0.58), false)
	k.call("bx", "sr.parch",      Vector3(-44.0, py + 0.50, -34.2), Vector3(0.88, 0.03, 0.54), false)
	for cx_t: float in [-45.65, -44.60, -43.55]:
		k.call("lathe_at", "sr.celadon", Vector2(cx_t, -34.55), [Vector2(0.04, 0.0), Vector2(0.08, 0.08), Vector2(0.09, 0.13)], 10, py + 0.48)
	# South low bench facing North across scroll table & hearth (debate_1, debate_2 at z=-32.45!)
	k.call("bx", "sr.cedar.carv", Vector3(-44.6, py + 0.24, -32.35), Vector3(4.2, 0.48, 0.62), true)
	k.call("bx", "sr.curt.ind",   Vector3(-44.6, py + 0.50, -32.35), Vector3(3.9, 0.06, 0.50), false)
	# Facing West & East meditation benches flanking the scroll table (debate_3 at x=-47.4, debate_4 at x=-41.8!)
	for bx_d: float in [-47.45, -41.75]:
		k.call("bx", "sr.cedar.carv", Vector3(bx_d, py + 0.24, -34.3), Vector3(0.64, 0.48, 2.20), true)
		k.call("bx", "sr.curt.ind",   Vector3(bx_d, py + 0.50, -34.3), Vector3(0.52, 0.06, 1.96), false)
	# Tall Carved Cedar Scroll-Archive Shelves packed with parchment doctrine rolls along West & North walls!
	for sh_p: Vector3 in [Vector3(-53.2, py, -38.8), Vector3(-53.2, py, -31.2)]:
		k.call("bx", "sr.cedar.carv", sh_p + Vector3(0.0, 1.15, 0.0), Vector3(0.56, 2.30, 2.40), true)
		for sy_r: float in [0.65, 1.25, 1.85]:
			k.call("bx", "sr.cedar", sh_p + Vector3(0.18, sy_r, 0.0), Vector3(0.32, 0.06, 2.20), false)
			for szi in 4:
				k.call("rod", "sr.parch", sh_p + Vector3(0.16, sy_r + 0.14, -0.78 + float(szi) * 0.52), sh_p + Vector3(0.34, sy_r + 0.14, -0.78 + float(szi) * 0.52), 0.055, 0.055, 8, true)
	# Coiled dark-indigo Grēṭ-Āil fishing net & celadon tea-jar shelf beside North-East corner!
	k.call("bx", "sr.cedar", Vector3(-38.0, py + 0.42, -40.8), Vector3(2.4, 0.84, 0.90), true)
	for jx_h: float in [-38.7, -38.0, -37.3]:
		k.call("lathe_at", "sr.celadon", Vector2(jx_h, -40.8), [Vector2(0.10, 0.0), Vector2(0.18, 0.18), Vector2(0.14, 0.36)], 10, py + 0.84)
	k.call("tube", "sr.lash.ind", PackedVector3Array([Vector3(-51.6, py + 0.24, -40.8), Vector3(-50.8, py + 0.36, -40.6), Vector3(-50.0, py + 0.22, -40.9)]), [0.22, 0.28, 0.20], 10, true)
	# Hanging indigo Decree scroll-banners flanking the hearth!
	for sx: float in [-50.2, -39.8]:
		k.call("bx", "sr.curt.ind", Vector3(sx, py + 2.35, -41.55), Vector3(1.40, 2.80, 0.06), false)
		k.call("bx", "sr.gilt",     Vector3(sx, py + 3.80, -41.55), Vector3(1.52, 0.08, 0.10), false)

	# ---- 3. West Reed-Screen Indigo Lantern Gallery (X in [-54, -36], Z in [-28, -20], y = +0.90 m!)
	k.call("bx", "sr.timber", Vector3(-45.0, py - 0.14, -24.0), Vector3(18.0, 0.28, 8.0), true)
	k.call("wall", "sr.reed.gold", Vector3(-54.0, py - 0.10, -28.0), Vector3(-54.0, py - 0.10, -20.0), 4.42, 0.34, [
		{"u": 4.0, "w": 2.4, "y": 1.20, "h": 1.6},
	])
	k.call("wall", "sr.reed.gold", Vector3(-54.0, py - 0.10, -20.0), Vector3(-36.0, py - 0.10, -20.0), 4.42, 0.34, [
		{"u": 9.0, "w": 2.6, "y": 0.0, "h": 3.2},
	])
	k.call("wall", "sr.reed.gold", Vector3(-36.0, py - 0.10, -28.0), Vector3(-36.0, py - 0.10, -20.0), 4.42, 0.34, [
		{"u": 4.0, "w": 2.6, "y": 0.0, "h": 3.2},
	])
	k.call("bx", "sr.reed.thatch", Vector3(-45.0, py + 4.38, -24.0), Vector3(18.6, 0.28, 8.4), false)

	# ---- 4. Zone VIII Lighting (3 lamps within 24-lamp budget: Indigo Hooded Lamps + Warm Copper Hearth!)
	Parts.hanging_wax_lantern(k, z, Vector3(-29.0, py + 3.4, -34.0), true,  lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-44.6, py + 3.6, -34.2), true,  lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-48.6, py + 3.4, -37.2), true,  lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-40.6, py + 3.4, -37.2), true,  lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-45.0, py + 3.3, -24.0), true,  lmask)
	z.call("lamp", Vector3(-29.0, py + 3.2, -34.0), Color(0.28, 0.60, 1.00), 2.8, 18.0, false)
	z.call("lamp", Vector3(-44.8, py + 1.9, -36.0), Color(1.00, 0.68, 0.28), 3.4, 17.0, false)
	z.call("lamp", Vector3(-45.0, py + 3.2, -24.0), Color(0.32, 0.62, 1.00), 2.4, 16.0, false)

	# ---- 5. Interactive Prompts ([E] & [Alt])
	z.call("u", "lotus_mortar_hearth", Vector3(-44.0, py + 1.1, -36.8), "Steep a Blue-Lotus Dream Cup", func() -> void:
		host.call("action_steep_dream_cup")
	, "use", {"shapes": [hearth]})
	z.call("u", "debate_bench", Vector3(-44.5, py + 1.0, -32.2), "Listen at the Sleeping-Wheel Debate Bench", func() -> void:
		host.call("action_listen_debate")
	, "look")
	z.call("u", "skiff_locker", Vector3(-26.8, py + 0.8, -30.0), "Open the Night-Fishermonks' Skiff Locker", func() -> void:
		host.call("action_open_skiff_locker")
	, "store")
