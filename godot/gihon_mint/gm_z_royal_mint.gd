extends RefCounted
## ZONE III: royal_mint — Crucible Smeltery & 5-Stage Screw-Press Coin-Striking Foundry
## + 8% Oil-Licence Dynamo Bay!
## Wires ALL 5 animated sculpted Minting Stations in true industrial assembly sequence:
##   1. Rolling Mill -> 2. Blank Cutter (hidden Goldclaw tooth & 3.7g blank!) ->
##   3. Clean-Smelt Annealing Furnace & Bellows (Zero-Mercury Seal!) ->
##   4. Citric/Salt Blanching Vats -> 5. Monumental Sovereign Qud Screw-Press over Armored Vault Chute!
## Every floor, ceiling & roof slab is split across BOTH x = -32.0 AND z = 0.0!

const Parts := preload("res://gihon_mint/gm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Massive 1.00 m Solid Vaulted Slate Floor Slab ABOVE Subterranean Bullion Vault (y: -0.60 -> +0.40)!
	# Split cleanly across BOTH x=-32.0 AND z=0.0 with non-coplanar backing cap for LookAudit holes=0!
	k.call("slab_cut", "gm.slate.d", -44.0, -24.0, -0.60, 0.40, -14.0, 24.0, true,  true,  true, -0.04)
	# Mint Vestibule floor (x in [-24, -18], z in [-4, +14], solid bedrock below!)
	k.call("slab_cut", "gm.slate",   -24.0, -18.0, -0.60, 0.40,  -4.0, 14.0, true,  false, true, -0.04)
	k.call("slab_cut", "gm.poche",   -24.0, -18.0, -7.40,-0.62,  -4.0, 14.0, false, false, true,  0.0)
	# 3-step convoy bullion ramp/steps from Parade Court (0.0 -> +0.40) at x=-18.0, z=+4.0
	k.call("stair_flight", "gm.slate", Vector3(-16.6, 0.0, 4.0), Vector3(-18.2, 0.40, 4.0), 3.1, 3)

	# ---- 2. Industrial Fortified Slate & Brick Walls (single-owner boundaries!)
	# East facade of mint_vestibule facing Parade Court (x = -18.0, z: -4 -> +14, h = 6.2)
	k.call("wall", "gm.slate", Vector3(-18.0, 0.4, -4.0), Vector3(-18.0, 0.4, 14.0), 6.20, 0.76, [
		{"u": 8.0, "w": 3.20, "y": -0.02, "h": 4.62, "orders": 1, "head": "point"}, # z=+4 convoy portal!
	])
	# Exterior Mint portal brass hood & Solar-Fifth seal facing Parade Court
	k.call("bx", "gm.crimson.w", Vector3(-17.52, 5.55, 4.0), Vector3(0.24, 1.35, 4.80), false)
	Parts.solar_fifth_seal(k, Vector3(-17.38, 5.55, 4.0), "x", 0.54, 1.0)
	# North wall of mint_vestibule (z = -4.0, x: -24 -> -18) opening into vault_stairwell at x = -19.4!
	k.call("wall", "gm.slate", Vector3(-24.0, 0.4, -4.0), Vector3(-18.0, 0.4, -4.0), 6.20, 0.64, [
		{"u": 4.6, "w": 2.00, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	# South wall of mint_vestibule (z = +14.0, x: -24 -> -18, solid!)
	k.call("wall", "gm.slate", Vector3(-24.0, 0.4, 14.0), Vector3(-18.0, 0.4, 14.0), 6.20, 0.64, [])
	# East wall of smeltery_foundry (x = -24.0, z: -14 -> +14, h = 9.4):
	#   - Convoy portal at z=+4.0 (u=18.0)
	#   - High louvered viewing window at z=-7.0 (u=7.0, y=7.3, h=1.85) so Heir's Mint Overlook looks straight down onto Screw-Press!
	k.call("wall", "gm.hazarbaf", Vector3(-24.0, 0.4, -14.0), Vector3(-24.0, 0.4, 14.0), 9.40, 0.72, [
		{"u": 18.0, "w": 3.20, "y": -0.02, "h": 4.62, "orders": 1, "head": "point"},
		{"u":  7.0, "w": 4.60, "y":  7.25, "h": 2.05, "orders": 1, "head": "flat"},
	])
	# Delicate pierced gilded-brass Timurid triple-arch frieze hugging top 0.42 m of Overlook opening (panoramic view down onto Furnace & Screw-Press!)
	k.call("bx", "gm.gold.m", Vector3(-24.0, 9.60, -7.0), Vector3(0.18, 0.12, 4.56), false)
	for ax_o: float in [-8.50, -7.00, -5.50]:
		k.call("bx", "gm.gold.m", Vector3(-24.0, 9.46, ax_o), Vector3(0.14, 0.32, 0.12), false)
		k.call("bx", "gm.cedar",  Vector3(-24.0, 9.38, ax_o - 0.35), Vector3(0.12, 0.14, 0.62), false)
	k.call("bx", "gm.cedar", Vector3(-24.0, 7.62, -7.0), Vector3(0.84, 0.16, 4.70), true)
	# Outer West wall of Mint & Dynamo (x = -44.0, z: -14 -> +24)
	k.call("wall", "gm.slate", Vector3(-44.0, 0.4, -14.0), Vector3(-44.0, 0.4, 14.0), 9.40, 0.76, [])
	k.call("wall", "gm.slate", Vector3(-44.0, 0.4,  14.0), Vector3(-44.0, 0.4, 24.0), 6.20, 0.76, [])
	# East wall of oil_dynamo_bay (x = -24.0, z: +14 -> +24, solid dividing Dynamo from tears_secret_stair!)
	k.call("wall", "gm.slate", Vector3(-24.0, 0.4, 14.0), Vector3(-24.0, 0.4, 24.0), 6.20, 0.72, [])
	# Partition between Foundry & Oil Dynamo Bay (z = +14.0, x: -44 -> -24, h = 9.4!)
	k.call("wall", "gm.slate", Vector3(-44.0, 0.4, 14.0), Vector3(-24.0, 0.4, 14.0), 9.40, 0.68, [
		{"u": 10.0, "w": 2.60, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	# South wall of Oil Dynamo Bay (z = +24.0, x: -44 -> -24, solid dividing loud Dynamo from hushed Golden Tears HQ!)
	k.call("wall", "gm.slate", Vector3(-44.0, 0.4, 24.0), Vector3(-24.0, 0.4, 24.0), 6.20, 0.76, [])
	# Upper spandrel north wall closing high foundry roof over lower Magistrate Tribunal (z=-14, y=6.6..9.8)
	k.call("slab_cut", "gm.slate", -44.3, -23.7, 6.58, 9.80, -14.36, -13.64, true, true, false, 0.0)
	# Solid wall-core section-cut poche plugs right behind BOTH z = 0.0 AND x = -32.0 cut planes!
	k.call("bx", "gm.poche", Vector3(-44.0, 5.10, -0.10), Vector3(0.58, 9.32, 0.14), false)
	k.call("bx", "gm.poche", Vector3(-24.0, 5.10, -0.10), Vector3(0.54, 9.32, 0.14), false)
	k.call("bx", "gm.poche", Vector3(-18.0, 3.50, -0.10), Vector3(0.58, 6.12, 0.14), false)
	k.call("bx", "gm.poche", Vector3(-32.10, 5.10, 14.0), Vector3(0.14, 9.32, 0.50), false)
	k.call("bx", "gm.poche", Vector3(-32.10, 3.50, 24.0), Vector3(0.14, 6.12, 0.58), false)

	# ---- 3. Heavy Timber Industrial Roof Trusses (full wall-to-wall span + king/queen struts — ZERO truncated beam ends!), Grounded Powertrain & Machine Belts!
	for tz: float in [-10.5, -3.2, 1.8, 6.8, 11.2]:
		k.call("bx", "gm.slate.d", Vector3(-43.2, 4.80, tz), Vector3(0.82, 8.80, 0.82), true)
		k.call("bx", "gm.slate.d", Vector3(-24.8, 4.80, tz), Vector3(0.82, 8.80, 0.82), true)
		k.call("bx", "gm.beam",    Vector3(-34.0, 8.92, tz), Vector3(19.2, 0.44, 0.36), false)
		k.call("bx", "gm.beam",    Vector3(-34.0, 9.52, tz), Vector3(19.2, 0.36, 0.32), false) # FULL wall-to-wall upper chord!
		for sx_t: float in [-38.5, -34.0, -29.5]:
			k.call("bx", "gm.beam", Vector3(sx_t, 9.26, tz), Vector3(0.26, 0.72, 0.24), false) # solid king/queen truss struts!
	# Continuous overhead iron line-shaft anchored solidly into North Wall pillow-block (z=-13.6) -> Wall Collars (z=14.0) -> Dynamo (z=19.5)!
	k.call("bx", "gm.iron", Vector3(-34.0, 5.45, 2.95), Vector3(0.18, 0.18, 33.1), false)
	# Bolted bronze wall-mount pillow-block at North Foundry wall (z=-13.56) & pass-through bearing collars on BOTH faces of z=14.0!
	k.call("bx", "gm.bronze.d", Vector3(-34.0, 5.45, -13.56), Vector3(0.76, 0.76, 0.28), false)
	k.call("bx", "gm.brass",    Vector3(-34.0, 5.45, -13.38), Vector3(0.46, 0.46, 0.18), false)
	k.call("bx", "gm.bronze.d", Vector3(-34.0, 5.45,  13.58), Vector3(0.78, 0.78, 0.24), false)
	k.call("bx", "gm.brass",    Vector3(-34.0, 5.45,  13.42), Vector3(0.48, 0.48, 0.16), false)
	k.call("bx", "gm.bronze.d", Vector3(-34.0, 5.45,  14.42), Vector3(0.78, 0.78, 0.24), false)
	k.call("bx", "gm.brass",    Vector3(-34.0, 5.45,  14.58), Vector3(0.48, 0.48, 0.16), false)
	for pz: float in [-10.5, 1.8, 11.2]:
		k.call("bx", "gm.brass", Vector3(-34.0, 5.45, pz), Vector3(0.56, 0.56, 0.28), false)
		# Twin vertical steel ceiling drop-hanger struts bolting every bearing collar solidly into timber truss above!
		k.call("bx", "gm.iron",  Vector3(-34.26, 7.20, pz), Vector3(0.12, 3.50, 0.14), false)
		k.call("bx", "gm.iron",  Vector3(-33.74, 7.20, pz), Vector3(0.12, 3.50, 0.14), false)
		k.call("bx", "gm.iron",  Vector3(-34.00, 8.88, pz), Vector3(0.76, 0.14, 0.44), false)
	# Overhead belt-drive pulley & angled twin leather drive belt dropping cleanly from shaft to Rolling Mill (-38.0, -9.5)!
	k.call("bx", "gm.brass", Vector3(-34.0, 5.45, -9.5), Vector3(0.62, 0.62, 0.34), false)
	var bm_belt := BoxMesh.new(); bm_belt.size = Vector3(0.06, 4.95, 0.22)
	Parts._dyn(z, bm_belt, Color(0.32, 0.20, 0.12), 0.76, 0.05, Vector3(-35.65, 3.65, -9.5), Vector3(0, 0, -0.76), lmask)
	Parts._dyn(z, bm_belt, Color(0.32, 0.20, 0.12), 0.76, 0.05, Vector3(-36.05, 3.45, -9.5), Vector3(0, 0, -0.76), lmask)
	# Dynamo Bay overhead shaft bearing + ceiling hanger + vertical leather drive-belt coupling down to Dynamo pulley!
	k.call("bx", "gm.brass",   Vector3(-34.0, 5.45, 19.5), Vector3(0.62, 0.62, 0.36), false)
	k.call("bx", "gm.iron",    Vector3(-34.26, 6.08, 19.5), Vector3(0.12, 1.18, 0.14), false)
	k.call("bx", "gm.iron",    Vector3(-33.74, 6.08, 19.5), Vector3(0.12, 1.18, 0.14), false)
	k.call("bx", "gm.brass",   Vector3(-34.0, 2.48, 19.5), Vector3(0.52, 0.52, 0.32), false) # lower dynamo drive pulley!
	k.call("bx", "gm.leather", Vector3(-34.26, 3.96, 19.5), Vector3(0.06, 3.00, 0.26), false) # vertical leather drive belt W!
	k.call("bx", "gm.leather", Vector3(-33.74, 3.96, 19.5), Vector3(0.06, 3.00, 0.26), false) # vertical leather drive belt E!
	# Split Foundry roof (y=9.8..10.35), Mint Vestibule roof (y=6.6..7.1) & Dynamo roof (y=6.6..7.1)
	k.call("slab_cut", "gm.beam",    -44.4, -23.6, 9.80, 10.32, -14.4, 14.4, true,  true,  true,  0.04)
	k.call("slab_cut", "gm.slate.d", -24.3, -17.7, 6.60,  7.10,  -4.3, 14.3, true,  false, true,  0.04)
	k.call("slab_cut", "gm.slate.d", -44.3, -23.7, 6.60,  7.10,  14.2, 24.3, true,  true,  false, 0.04)

	# ---- 4. ALL FIVE ANIMATED SCULPTED MINTING STATIONS + 8% OIL-LICENCE DYNAMO!
	var rig_roll := Parts.mint_rolling_mill(k, z, Vector3(-38.0, 0.40, -9.5), lmask)
	Parts.mint_blank_cutter(k, z, Vector3(-38.0, 0.40, -2.5), lmask)
	var rig_furn := Parts.mint_annealing_furnace(k, z, Vector3(-41.2, 0.40, 5.5), lmask)
	Parts.mint_blanching_vats(k, z, Vector3(-32.0, 0.40, 11.2), lmask)
	var rig_press := Parts.mint_qud_screw_press(k, z, Vector3(-30.5, 0.40, 0.0), lmask)
	var rig_dyn := Parts.oil_dynamo_rig(k, z, Vector3(-34.0, 0.40, 19.5), lmask)
	z.set_meta("mint_rigs", {
		"wheel": rig_roll["wheel"],
		"roll": rig_roll["roll"],
		"bellows": rig_furn["bellows"],
		"fly": rig_press["fly"],
		"fly_base_y": rig_press["base_y"],
		"dynamo_fly": rig_dyn["fly"],
	})
	# Lived-In Industrial Foundry Floor Storytelling: Coal/Coke Bin, Quench Bucket, Ingot Molds & Blacksmith Tongs Rack!
	k.call("bx",  "gm.iron",      Vector3(-42.0, 0.78,  9.2), Vector3(1.50, 0.76, 1.30), true)  # charcoal/coke bin!
	k.call("bx",  "gm.obsidian",  Vector3(-42.0, 1.18,  9.2), Vector3(1.30, 0.14, 1.10), false) # dark coal mound!
	k.call("cyl", "gm.oak",       Vector3(-38.6, 0.78,  8.6), 0.36, 0.74, 12, true)             # water quench barrel!
	k.call("cyl", "gm.iron",      Vector3(-38.6, 0.96,  8.6), 0.37, 0.06, 12, false)
	k.call("bx",  "gm.slate.p",   Vector3(-42.4, 0.76,  1.2), Vector3(0.95, 0.72, 2.20), true)  # ingot casting mold bench!
	for im_z: float in [0.55, 1.20, 1.85]:
		k.call("bx", "gm.iron", Vector3(-42.3, 1.18, im_z), Vector3(0.54, 0.12, 0.34), false)
		k.call("bx", "gm.gold", Vector3(-42.3, 1.24, im_z), Vector3(0.38, 0.06, 0.20), false)
	k.call("bx",  "gm.iron",      Vector3(-27.2, 0.92, -3.5), Vector3(0.56, 1.04, 1.65), true)  # forged tongs & die rack!
	for ti_r in 4:
		k.call("cyl", "gm.steel.oil", Vector3(-27.2, 1.15, -4.0 + float(ti_r) * 0.34), 0.024, 1.35, 6, false)
	# Industrial Oil Storage Drums, Copper Feed Manifold & Riveted Gauge Switchboard (soot-stained firebrick wall — ZERO parlor wallpaper!)
	for dx: float in [-41.8, -40.2]:
		k.call("cyl", "gm.dynamo", Vector3(dx, 1.15, 22.0), 0.56, 1.50, 12, true)
		k.call("cyl", "gm.brass",  Vector3(dx, 1.92, 22.0), 0.58, 0.08, 12, false)
	k.call("bx", "gm.copper",    Vector3(-38.4, 1.58, 22.0), Vector3(6.60, 0.14, 0.14), false)
	k.call("bx", "gm.copper",    Vector3(-34.0, 2.15, 21.5), Vector3(0.14, 0.14, 3.60), false) # pipe coupling dynamo to switchboard!
	k.call("bx", "gm.firebrick", Vector3(-34.0, 2.35, 23.48), Vector3(14.0, 3.60, 0.16), false) # soot-darkened industrial brick!
	# Full-height floor-to-ceiling basalt pilasters with carved bronze corbel capitals + transverse ceiling tie-beams!
	for dpil: float in [-40.6, -37.2, -30.8, -27.4]:
		k.call("bx", "gm.slate.d",  Vector3(dpil, 3.50, 23.40), Vector3(0.54, 6.20, 0.36), false) # floor y=0.40 -> ceiling y=6.60!
		k.call("bx", "gm.bronze.d", Vector3(dpil, 6.30, 23.36), Vector3(0.72, 0.24, 0.48), false) # bolted iron/bronze capital corbel!
		k.call("bx", "gm.beam",     Vector3(dpil, 6.44, 18.85), Vector3(0.36, 0.30, 9.10), false) # transverse N-S ceiling tie-beam!
	k.call("bx", "gm.dynamo",    Vector3(-34.0, 2.65, 23.36), Vector3( 5.4, 2.40, 0.14), false)
	# Three Sculpted Circular Brass Pressure Dial Gauges (dark slate face + brass bezel + golden pointer needles + shutoff valves — ZERO blank white squares!)
	var cm_bez := CylinderMesh.new(); cm_bez.top_radius = 0.34; cm_bez.bottom_radius = 0.34; cm_bez.height = 0.08; cm_bez.radial_segments = 16
	var cm_dl  := CylinderMesh.new(); cm_dl.top_radius = 0.27;  cm_dl.bottom_radius = 0.27;  cm_dl.height = 0.09;  cm_dl.radial_segments = 16
	var bm_nd  := BoxMesh.new();      bm_nd.size = Vector3(0.03, 0.24, 0.03)
	var tm_vl  := TorusMesh.new();    tm_vl.inner_radius = 0.16; tm_vl.outer_radius = 0.21; tm_vl.rings = 14; tm_vl.ring_segments = 8
	var g_angs := [-0.65, 0.42, 0.95]
	for gi in 3:
		var gx := -35.6 + float(gi) * 1.60
		Parts._dyn(z, cm_bez, Color(0.84, 0.64, 0.24), 0.26, 0.90, Vector3(gx, 2.78, 23.26), Vector3(PI * 0.5, 0, 0), lmask)
		Parts._dyn(z, cm_dl,  Color(0.10, 0.13, 0.14), 0.50, 0.20, Vector3(gx, 2.78, 23.24), Vector3(PI * 0.5, 0, 0), lmask)
		Parts._dyn(z, bm_nd,  Color(0.96, 0.78, 0.26), 0.24, 0.92, Vector3(gx, 2.82, 23.18), Vector3(0, 0, g_angs[gi]), lmask)
		Parts._dyn(z, tm_vl,  Color(0.76, 0.20, 0.14), 0.36, 0.60, Vector3(gx, 1.98, 23.20), Vector3(PI * 0.5, 0, 0), lmask)
	# Stationary bolted embossed 8-spoke brass Dynamo Medallion mounted atop riveted switchboard!
	Parts.num_plaque(z, Vector3(-34.0, 3.52, 23.24), Vector3(0, 180, 0), "08%", lmask, Color(0.96, 0.78, 0.28), 1.30)

	# Foundry Die Strongbox (blue store), Planchet Tray (orange pickup) & Metallurgy Ledger Lectern (green read)!
	Parts.treasury_chest(k, Vector3(-27.2, 0.40, 5.2), "gm.iron", "gm.brass")
	Parts.treasury_chest(k, Vector3(-21.2, 0.40, 11.2), "gm.iron", "gm.brass", z, lmask, PI)
	var bm_ch := BoxMesh.new(); bm_ch.size = Vector3(1.26, 0.12, 0.80)
	var hi_chest := Parts._dyn(z, bm_ch, Color(0.22, 0.24, 0.28), 0.42, 0.78, Vector3(-27.2, 1.14, 5.2), Vector3.ZERO, lmask)
	k.call("bx", "gm.cedar",   Vector3(-34.2, 0.96, 3.6), Vector3(0.72, 1.12, 0.62), true)
	var bm_bk := BoxMesh.new(); bm_bk.size = Vector3(0.58, 0.10, 0.48)
	var hi_book := Parts._dyn(z, bm_bk, Color(0.86, 0.78, 0.58), 0.72, 0.05, Vector3(-34.2, 1.56, 3.6), Vector3.ZERO, lmask)
	k.call("bx", "gm.oak",     Vector3(-32.8, 0.68, 2.2), Vector3(0.84, 0.56, 0.68), true)
	var cm_pl := CylinderMesh.new(); cm_pl.top_radius = 0.28; cm_pl.bottom_radius = 0.28; cm_pl.height = 0.18
	var hi_planchet := Parts._dyn(z, cm_pl, Color(0.96, 0.78, 0.24), 0.20, 0.94, Vector3(-32.8, 1.05, 2.2), Vector3.ZERO, lmask)
	for az: float in [-8.0, 0.0, 8.0]:
		Parts.hanging_lantern(k, Vector3(-31.0, 6.80, az), 9.80, "gm.glow.arc")
		Parts.hanging_lantern(k, Vector3(-38.0, 6.80, az), 9.80, "gm.glow.arc")
	Parts.hanging_lantern(k, Vector3(-21.0, 4.95, 4.0), 6.60, "gm.glow.arc")
	Parts.hanging_lantern(k, Vector3(-34.0, 5.25, 19.5), 6.60, "gm.glow.arc")
	Parts.hanging_lantern(k, Vector3(-29.0, 5.25, 19.5), 6.60, "gm.glow.lamp")

	# ---- 5. Tier 2 Lighting: Roaring Molten Amber Furnace + Bright 8% Oil-Generator Electric Arc-Lamps (11 total!)
	z.call("lamp", Vector3(-39.2, 2.20,  5.5), Color(1.00, 0.42, 0.10), 6.4, 18.0, true)  # Roaring Annealing Furnace!
	z.call("lamp", Vector3(-39.2, 1.80,  6.2), Color(1.00, 0.68, 0.18), 3.6, 12.0, false) # Molten Gold Crucible!
	z.call("lamp", Vector3(-30.5, 7.60, -1.6), Color(1.00, 0.90, 0.66), 5.4, 19.0, true)  # Hero Screw-Press Key (ABOVE lanterns -> 0 ceiling shadow blob!)
	z.call("lamp", Vector3(-37.5, 5.40, -8.5), Color(0.98, 0.88, 0.68), 3.4, 15.5, false) # Rolling Mill Arc-Lamp!
	z.call("lamp", Vector3(-37.5, 5.40, -2.0), Color(0.98, 0.88, 0.68), 3.0, 14.5, false) # Blank Cutter Arc-Lamp!
	z.call("lamp", Vector3(-32.0, 5.20, 10.5), Color(0.92, 0.92, 0.80), 3.0, 14.5, false) # Blanching Vats Arc-Lamp!
	z.call("lamp", Vector3(-26.8, 3.60, -6.5), Color(1.00, 0.78, 0.48), 2.4, 15.5, false) # Subtle warm bounce fill lifting back-right wall!
	z.call("lamp", Vector3(-21.0, 4.30,  4.0), Color(1.00, 0.84, 0.56), 2.8, 13.5, true)
	z.call("lamp", Vector3(-31.2, 4.20, 18.2), Color(0.90, 0.96, 0.94), 4.6, 17.5, false) # Bright 8% Dynamo Bay Arc-Lamp!
	z.call("lamp", Vector3(-36.8, 3.60, 21.0), Color(1.00, 0.78, 0.42), 3.8, 15.5, false) # Warm Dynamo Manifold Key!
	z.call("lamp", Vector3(-28.0, 7.60, -7.0), Color(1.00, 0.80, 0.46), 2.6, 13.5, false) # Warm Mint Overlook spill!

	# ---- 6. Interactive Prompts (All 5 Semantic Alt-Highlight Categories + Cross-Zone Links #1, #2 & #4!)
	z.call("u", "rolling_mill", Vector3(-36.2, 1.5, -9.5), "Roll Strongwall Gold Bar into Coin Ribbon", func() -> void:
		host.call("action_rolling_mill")
	)
	z.call("u", "blank_cutter", Vector3(-36.2, 1.5, -2.5), "Inspect Blank Cutter & Scrap Waste Tray", func() -> void:
		host.call("action_blank_cutter")
	)
	z.call("u", "annealing_furnace", Vector3(-38.8, 1.5, 5.5), "Pump Smeltery Bellows & Stoke Annealing Furnace", func() -> void:
		host.call("action_annealing_bellows")
	)
	z.call("u", "blanching_vats", Vector3(-32.0, 1.5, 9.6), "Dip Gold Planchets in Citric Blanching Vats", func() -> void:
		host.call("sound", "fountain", Vector3(-32.0, 1.5, 11.2), 0.75)
		host.call("note", "blanching_vats")
	)
	z.call("u", "qud_screw_press", Vector3(-28.4, 1.6, 0.0), "Strike Sovereign 4 g Gold Qud on Screw-Press", func() -> void:
		host.call("action_strike_qud")
	)
	z.call("u", "oil_dynamo", Vector3(-34.0, 1.6, 17.5), "Regulate Eight-Percent Oil-Licence Dynamo", func() -> void:
		host.call("action_oil_dynamo")
	)
	z.call("u", "chest_foundry_dies", Vector3(-27.2, 1.0, 5.2), "Open Foundry Coining Die Strongbox", func() -> void:
		host.call("open_chest", "mint_die_chest")
	, "store", [hi_chest])
	z.call("u", "foundry_assay_ledger", Vector3(-34.2, 1.5, 3.6), "Read Foundry Metallurgical Purity Register", func() -> void:
		host.call("note", "qud_screw_press")
	, "read", [hi_book])
	z.call("u", "mint_planchet_stack", Vector3(-32.8, 1.0, 2.2), "Take Unstamped Gold Test Planchet", func() -> void:
		host.call("action_blank_cutter")
	, "pick", [hi_planchet])
	z.call("u", "chest_mint_dies", Vector3(-21.2, 1.0, 10.2), "Open Vestibule Planchet Strongbox", func() -> void:
		host.call("open_chest", "mint_die_chest")
	, "store")
