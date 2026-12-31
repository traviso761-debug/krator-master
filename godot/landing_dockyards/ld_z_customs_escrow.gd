extends RefCounted
## ZONE III: customs_escrow — Deep-Shaded Tropical Customs Colonnade Verandah (+2.4 m),
## Badgir-Cooled Harbor Customs & Manifest Hall (Twin +13.8 m Wind-Catcher Towers & Wet Evaporation Basins!),
## Bullion & Opal Assay Balance, Water-Basin Louver Crank, Harbormaster's Counter,
## and Double-Barred Locked Manifest Vault & Treasury Escrow Strongroom (Gihon Fifth Coffer #2!).

const Parts := preload("res://landing_dockyards/ld_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Walkable Floors (+2.40 m) & Solid Basalt Poché Base
	k.call("bx", "ld.lime",     Vector3(15.0,  2.15,  8.0), Vector3(18.0, 0.50,  8.0), true)  # customs_verandah
	k.call("bx", "ld.lime",     Vector3(15.0,  2.15, 20.0), Vector3(18.0, 0.50, 16.0), true)  # customs_manifest_hall
	k.call("bx", "ld.basalt.d", Vector3(20.0,  2.15, 33.0), Vector3( 8.0, 0.50, 10.0), true)  # treasury_manifest_vault
	k.call("bx", "ld.poche",    Vector3(15.0, -0.86, 16.0), Vector3(17.90, 5.48, 23.90), false)
	k.call("bx", "ld.poche",    Vector3(20.0, -0.86, 33.0), Vector3( 7.90, 5.48,  9.90), false)

	# ---- 2. Deep-Shaded Tropical Customs Colonnade Verandah (x[6..24], z[4..12], h = 5.4 m -> top 7.8 m!)
	# Monumental teak & coral-limestone shade colonnade along north edge z = +4.35
	for cx: float in [7.2, 11.4, 18.6, 22.8]:
		k.call("bx", "ld.lime.d", Vector3(cx, 2.86, 4.40), Vector3(0.86, 0.92, 0.86), true)
		k.call("bx", "ld.teak",   Vector3(cx, 5.26, 4.40), Vector3(0.42, 3.92, 0.42), true)
		k.call("bx", "ld.carv.w", Vector3(cx, 7.12, 4.40), Vector3(1.10, 0.34, 0.62), false)
	k.call("bx", "ld.timbar",    Vector3(15.0, 7.46, 4.40), Vector3(18.2, 0.38, 0.54), false)
	# Overhanging slatted tropical veranda roof (extends 2.4 m north past columns for dramatic equatorial shade!)
	k.call("bx", "ld.teak",      Vector3(15.0, 7.88, 7.40), Vector3(18.4, 0.32, 9.60), true)
	k.call("bx", "ld.roof.tile", Vector3(15.0, 8.16, 7.40), Vector3(17.8, 0.24, 8.80), false)
	k.call("bx", "ld.kashi",     Vector3(15.0, 7.56, 3.00), Vector3(17.4, 0.28, 0.14), false)
	# Canonical Krator Non-Latin Customs House Harbour Plaque crowning the Verandah entrance arch!
	Parts.script_plaque(z, z.get("mats"), Vector3(15.0, 6.72, 11.62), Vector3(0, 180, 0), "customs_verandah_gate", "sultanate_harbour_customs", lmask, Vector2(2.40, 1.05), Color(0.11, 0.16, 0.22))
	# Shaded colonnade waiting benches (matching SimPlan ver_1..4!)
	Parts.wood_bench(k, Vector3(10.4, 2.40, 6.2), 2.6, "n")
	Parts.wood_bench(k, Vector3(19.6, 2.40, 6.2), 2.6, "n")

	# ---- 3. Badgir-Cooled Harbor Customs & Manifest Hall (x[6..24], z[12..28], h = 6.4 m -> top 8.8 m!)
	# Owns ALL four boundary walls cleanly (west x=6, east x=24, north z=12, south z=28)
	k.call("wall", "ld.plaster", Vector3( 6.0, 2.4, 12.0), Vector3(24.0, 2.4, 12.0), 6.4, 0.64, [
		{"u":  9.0, "w": 3.8, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},  # Grand entrance from Verandah!
		{"u":  3.2, "w": 2.2, "y":  1.20, "h": 2.40, "orders": 1, "head": "point"},
		{"u": 14.8, "w": 2.2, "y":  1.20, "h": 2.40, "orders": 1, "head": "point"},
	])
	k.call("wall", "ld.plaster", Vector3( 6.0, 2.4, 12.0), Vector3( 6.0, 2.4, 28.0), 6.4, 0.62, [
		{"u":  8.0, "w": 2.8, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # West arch to warehouse_trade_aisle!
	])
	k.call("wall", "ld.plaster", Vector3(24.0, 2.4, 12.0), Vector3(24.0, 2.4, 28.0), 6.4, 0.62, [
		{"u":  8.0, "w": 3.0, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},  # East arch to serai_courtyard!
	])
	k.call("wall", "ld.plaster", Vector3( 6.0, 2.4, 28.0), Vector3(24.0, 2.4, 28.0), 6.4, 0.68, [
		{"u":  5.0, "w": 2.6, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},  # Door to oil_drum_yard (x=11.0)!
		{"u": 14.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},  # Double-barred door to Strongroom (x=20.0)!
	])
	# Cut-stone corner piers closing exposed north corners cleanly against LookAudit!
	k.call("bx", "ld.lime.d", Vector3( 6.0, 5.60, 12.0), Vector3(0.76, 6.42, 0.76), true)
	k.call("bx", "ld.lime.d", Vector3(24.0, 5.60, 12.0), Vector3(0.76, 6.42, 0.76), true)
	# Customs Hall architectural craft: limestone wall pilasters, turquoise frieze & coffered cedar ceiling cleanly framing BOTH Badgir ducts!
	k.call("bx", "ld.kashi", Vector3(15.0, 7.60, 12.36), Vector3(17.2, 0.42, 0.08), false)
	k.call("bx", "ld.kashi", Vector3(15.0, 7.60, 27.62), Vector3(17.2, 0.42, 0.08), false)
	for bz: float in [14.8, 18.2, 21.8, 25.2]:
		k.call("bx", "ld.timbar", Vector3(15.0, 8.54, bz), Vector3(17.2, 0.34, 0.32), false)
		k.call("bx", "ld.carv.w", Vector3( 6.52, 8.26, bz), Vector3(0.46, 0.32, 0.32), false)
		k.call("bx", "ld.carv.w", Vector3(23.48, 8.26, bz), Vector3(0.46, 0.32, 0.32), false)
	# Longitudinal cedar coffer trim beams framing the twin Badgir air-shafts cleanly (ZERO beam cuts through louvers!)
	for lx_c: float in [8.8, 12.4, 17.6, 21.2]:
		k.call("bx", "ld.teak", Vector3(lx_c, 8.62, 20.0), Vector3(0.24, 0.24, 15.2), false)
	# Carved limestone wall pilasters symmetrically flanking the Customs Hall tariff plaque + twin tall teak manifest cabinets!
	for px_p: float in [13.2, 17.8, 22.8]:
		k.call("bx", "ld.lime.d", Vector3(px_p, 5.00, 27.58), Vector3(0.56, 5.20, 0.16), false)
	for cab_x: float in [6.85, 23.15]:
		k.call("bx", "ld.teak",  Vector3(cab_x, 3.70, 24.8), Vector3(0.76, 2.60, 3.20), true)
		for sy: float in [3.10, 3.75, 4.40]:
			k.call("bx", "ld.parch", Vector3(cab_x + (0.28 if cab_x < 10.0 else -0.28), sy, 24.8), Vector3(0.32, 0.18, 2.65), false)
	Parts.script_plaque(z, z.get("mats"), Vector3(15.5, 5.45, 27.56), Vector3(0, 180, 0), "customs_hall_tariff", "fifth_bullion_assay", lmask, Vector2(2.30, 1.00), Color(0.14, 0.11, 0.12))

	# Roof slab over Customs Hall (y = 8.80..9.12 m) + TWO TOWERING Persian-Xanadui BADGIR WIND-CATCHER TOWERS (+16.50 m!)
	k.call("bx", "ld.lime.d", Vector3(15.0, 8.96, 15.2), Vector3(18.6, 0.32,  6.8), true)   # North roof band (z[11.8..18.6])
	k.call("bx", "ld.lime.d", Vector3(15.0, 8.96, 24.8), Vector3(18.6, 0.32,  6.8), true)   # South roof band (z[21.4..28.2])
	k.call("bx", "ld.lime.d", Vector3( 7.2, 8.96, 20.0), Vector3( 3.0, 0.32,  2.8), true)   # West margin
	k.call("bx", "ld.lime.d", Vector3(15.0, 8.96, 20.0), Vector3( 5.0, 0.32,  2.8), true)   # Center bridge between shafts
	k.call("bx", "ld.lime.d", Vector3(22.8, 8.96, 20.0), Vector3( 3.0, 0.32,  2.8), true)   # East margin
	Parts.badgir_tower(k, Vector3(10.6, 9.10, 20.0), 4.0, 3.2, 7.4)
	Parts.badgir_tower(k, Vector3(19.4, 9.10, 20.0), 4.0, 3.2, 7.4)

	# TWO HOLLOW CARVED-LIMESTONE EVAPORATIVE COOLING BASINS w/ real rippling water_still.gdshader!
	var louvers: Array[Node3D] = []
	for bx_w: float in [10.6, 19.4]:
		k.call("bx", "ld.lime.d", Vector3(bx_w, 2.72, 18.85), Vector3(3.40, 0.64, 0.32), true)
		k.call("bx", "ld.lime.d", Vector3(bx_w, 2.72, 21.15), Vector3(3.40, 0.64, 0.32), true)
		k.call("bx", "ld.lime.d", Vector3(bx_w - 1.54, 2.72, 20.0), Vector3(0.32, 0.64, 1.98), true)
		k.call("bx", "ld.lime.d", Vector3(bx_w + 1.54, 2.72, 20.0), Vector3(0.32, 0.64, 1.98), true)
		k.call("sol_box",         Vector3(bx_w, 2.72, 20.0), Vector3(3.40, 0.64, 2.60))
		Parts.water_sheet(z, Vector3(bx_w, 2.90, 20.0), Vector2(2.76, 1.98), lmask, Vector3(0.014, 0.088, 0.105), true, 0.96, 0.045)
		k.call("cyl", "ld.bronze", Vector3(bx_w, 2.98, 20.0), 0.14, 0.36, 10, false)   # Central bronze trickle jet!
		# Adjustable louvered cedar wind-baffle frame cleanly recessed inside each Badgir duct opening!
		var lv := Node3D.new()
		lv.position = Vector3(bx_w, 8.68, 20.0)
		z.add_child(lv)
		var m_teak: Material = (z.get("mats") as RefCounted).call("mat", "ld.teak")
		for si in 4:
			Parts._mi_box(lv, m_teak, Vector3(0, 0, -0.78 + float(si) * 0.52), Vector3(2.80, 0.07, 0.30), lmask, Vector3(0.45, 0, 0), false)
		louvers.append(lv)
	z.set_meta("badgir_louvers", louvers)

	# HERO GADGET #6: Customs Bullion & Opal Assay Balance centered between both cooling basins!
	var assay_rig := Parts.assay_balance(k, z, Vector3(15.0, 2.40, 21.0), lmask)
	k.call("bx", "ld.rug", Vector3(15.0, 2.416, 21.0), Vector3(4.8, 0.020, 4.2), false)
	# HERO GADGET #8: Water-Basin Badgir Louver Crank on east pier!
	k.call("bx",  "ld.bronze.d", Vector3(22.9, 3.30, 15.2), Vector3(0.36, 1.65, 0.64), true)
	k.call("cyl", "ld.brass",    Vector3(22.62, 3.45, 15.2), 0.24, 0.08, 12, false)
	# Harbormaster's Manifest & Ferry Tally Desk (clear of north doorway!)
	k.call("bx", "ld.teak",   Vector3(10.6, 2.90, 14.4), Vector3(3.20, 1.00, 1.00), true)
	k.call("bx", "ld.parch",  Vector3(10.2, 3.44, 14.4), Vector3(0.85, 0.04, 0.62), false)
	k.call("bx", "ld.parch",  Vector3(11.3, 3.44, 14.4), Vector3(0.65, 0.04, 0.54), false)
	k.call("cyl", "ld.brass", Vector3(11.8, 3.52, 14.2), 0.08, 0.14, 10, false)

	# ---- 4. LOCKED MANIFEST VAULT & TREASURY ESCROW STRONGROOM (x[16..24], z[28..38], h = 4.6 m -> top 7.0 m!)
	k.call("wall", "ld.basalt", Vector3(16.0, 2.4, 28.0), Vector3(16.0, 2.4, 38.0), 4.6, 0.74, [])
	k.call("wall", "ld.basalt", Vector3(16.0, 2.4, 38.0), Vector3(24.0, 2.4, 38.0), 4.6, 0.74, [])
	k.call("wall", "ld.basalt", Vector3(24.0, 2.4, 28.0), Vector3(24.0, 2.4, 38.0), 4.6, 0.74, [
		{"u": 3.0, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},  # Guard escort door to serai_courtyard!
	])
	# Heavy masonry vault roof slab + interior stone vault ribs + rooftop musketeer parapet walk (north edge z0 = 28.04 -> ZERO bar in Customs Hall 09!)
	k.call("bx", "ld.basalt.d", Vector3(20.0, 7.20, 33.22), Vector3(8.8, 0.42, 10.36), true)
	k.call("bx", "ld.lime.d",   Vector3(20.0, 7.82, 37.7), Vector3(8.4, 0.85, 0.46), false)
	for vz: float in [30.8, 34.6]:
		k.call("bx", "ld.lime.d", Vector3(16.52, 4.70, vz), Vector3(0.36, 4.56, 0.46), false)
		k.call("bx", "ld.lime.d", Vector3(23.48, 4.70, vz), Vector3(0.36, 4.56, 0.46), false)
		k.call("bx", "ld.timbar", Vector3(20.00, 6.84, vz), Vector3(7.10, 0.30, 0.38), false)
	# FULL FLOOR-TO-LINTEL WROUGHT-IRON TREASURY VAULT GRILLE & TWIN HINGED DOUBLE-BARRED VAULT DOORS (z = 30.80 m!)
	# Fixed left/right iron grille bays (x = 16.7..18.6 & x = 21.4..23.3) + overhead barred transom across entire span!
	for gx: float in [16.95, 17.30, 17.65, 18.00, 18.35, 21.65, 22.00, 22.35, 22.70, 23.05]:
		k.call("bx", "ld.iron", Vector3(gx, 4.60, 30.80), Vector3(0.06, 4.40, 0.06), true)
	for tx_bar: float in [18.75, 19.15, 19.55, 20.00, 20.45, 20.85, 21.25]:
		k.call("bx", "ld.iron", Vector3(tx_bar, 6.18, 30.80), Vector3(0.06, 1.36, 0.06), false)
	for ry_bar: float in [3.20, 4.45, 5.52, 6.68]:
		k.call("bx", "ld.iron", Vector3(17.65, ry_bar, 30.80), Vector3(2.05, 0.10, 0.12), false)
		k.call("bx", "ld.iron", Vector3(22.35, ry_bar, 30.80), Vector3(2.05, 0.10, 0.12), false)
	k.call("bx", "ld.iron", Vector3(20.00, 5.52, 30.80), Vector3(6.85, 0.16, 0.16), false)
	k.call("bx", "ld.iron", Vector3(18.62, 4.60, 30.80), Vector3(0.16, 4.40, 0.16), true)   # Left iron doorpost
	k.call("bx", "ld.iron", Vector3(21.38, 4.60, 30.80), Vector3(0.16, 4.40, 0.16), true)   # Right iron doorpost
	# Twin hinged heavy double-barred wrought-iron vault doors swung inward into Strongroom framing Coffer #2!
	var m_iron: Material = (z.get("mats") as RefCounted).call("mat", "ld.iron")
	var m_brass: Material = (z.get("mats") as RefCounted).call("mat", "ld.brass")
	for side: float in [-1.0, 1.0]:
		var door_piv := Node3D.new()
		door_piv.position = Vector3(20.0 + side * 1.32, 2.40, 30.92)
		door_piv.rotation.y = side * 1.32   # Swung 76 deg inward into Strongroom leaving 2.1 m clear doorway!
		z.add_child(door_piv)
		Parts._mi_box(door_piv, m_iron,  Vector3(-side * 0.56, 1.54, 0), Vector3(1.12, 0.12, 0.10), lmask)
		Parts._mi_box(door_piv, m_iron,  Vector3(-side * 0.56, 0.16, 0), Vector3(1.12, 0.12, 0.10), lmask)
		Parts._mi_box(door_piv, m_iron,  Vector3(-side * 0.56, 2.94, 0), Vector3(1.12, 0.12, 0.10), lmask)
		Parts._mi_box(door_piv, m_iron,  Vector3(-side * 1.08, 1.54, 0), Vector3(0.10, 2.96, 0.10), lmask)
		Parts._mi_box(door_piv, m_brass, Vector3(-side * 0.96, 1.48, 0.06), Vector3(0.18, 0.28, 0.06), lmask)
		for dbi in 4:
			var dx := -side * (0.18 + float(dbi) * 0.24)
			Parts._mi_box(door_piv, m_iron, Vector3(dx, 1.54, 0), Vector3(0.055, 2.86, 0.055), lmask)
		# Invisible solid collider around each swung door wing so human flood clears the bars cleanly!
		k.call("sol_box", Vector3(20.0 + side * 1.18, 3.94, 31.46), Vector3(0.38, 3.04, 1.18))
	# Carved Coral-Limestone Arched Treasury Vault Niche anchored solidly behind the Bullion Plinth (replaces floating strip!)
	k.call("bx", "ld.lime.d", Vector3(17.15, 4.45, 37.38), Vector3(0.54, 4.10, 0.42), false)
	k.call("bx", "ld.lime.d", Vector3(22.05, 4.45, 37.38), Vector3(0.54, 4.10, 0.42), false)
	k.call("bx", "ld.lime.d", Vector3(19.60, 6.26, 37.38), Vector3(5.44, 0.48, 0.44), false)
	k.call("bx", "ld.kashi",  Vector3(19.60, 5.86, 37.46), Vector3(4.36, 0.34, 0.10), false)
	Parts.script_plaque(z, z.get("mats"), Vector3(19.60, 5.10, 37.54), Vector3(0, 180, 0), "strongroom_fifth", "gihon_bullion_escrow", lmask, Vector2(1.90, 0.85), Color(0.12, 0.10, 0.12))
	# Iron-bound ledger & coin-box shelves lining the armored Strongroom side walls (solidified cleanly against masonry!)
	for sw_x: float in [16.58, 23.42]:
		k.call("sol_box", Vector3(sw_x, 4.00, 33.4), Vector3(0.58, 3.20, 2.90))
		for sy_s: float in [3.15, 4.05, 4.95]:
			k.call("bx", "ld.teak", Vector3(sw_x, sy_s, 33.4), Vector3(0.46, 0.08, 2.80), false)
		k.call("bx", "ld.timbar", Vector3(sw_x, 3.42, 32.8), Vector3(0.40, 0.42, 0.72), false)
		k.call("bx", "ld.parch",  Vector3(sw_x, 4.24, 33.6), Vector3(0.36, 0.28, 1.40), false)
	# ONE OBJECT MET THREE TIMES (#2): Iron-Strapped Gihon Fifth Coffer #2 + Newly Struck Qud Coin Chests & Gold Ingots on Basalt Vault Plinth!
	k.call("bx", "ld.lime.d", Vector3(19.6, 2.74, 36.0), Vector3(4.20, 0.68, 1.50), true)
	k.call("bx", "ld.rug",    Vector3(19.6, 2.416, 33.4), Vector3(3.40, 0.020, 3.60), false)
	var coffer2 := Parts.bullion_coffer(z, z.get("mats"), Vector3(19.6, 3.08, 36.0), lmask, 0.0, false)
	k.call("bx", "ld.timbar", Vector3(17.9, 3.36, 36.0), Vector3(0.84, 0.56, 0.72), false)
	k.call("bx", "ld.gilt",   Vector3(17.9, 3.42, 36.38), Vector3(0.20, 0.14, 0.04), false)
	k.call("bx", "ld.timbar", Vector3(21.3, 3.36, 36.0), Vector3(0.84, 0.56, 0.72), false)
	k.call("bx", "ld.gilt",   Vector3(21.3, 3.42, 36.38), Vector3(0.20, 0.14, 0.04), false)
	for gi in 3:
		k.call("bx", "ld.gilt", Vector3(18.65 + float(gi) * 0.22, 3.16, 35.42), Vector3(0.16, 0.12, 0.30), false)
		k.call("bx", "ld.gilt", Vector3(20.55 + float(gi) * 0.22, 3.16, 35.42), Vector3(0.16, 0.12, 0.30), false)
	# Sculpted Slanted Forged-Iron & Brass Sealed Manifest Lectern (replaces plain cube!)
	k.call("bx",  "ld.iron",    Vector3(17.4, 2.52, 32.8), Vector3(0.76, 0.24, 0.68), true)
	k.call("cyl", "ld.bronze.d",Vector3(17.4, 3.04, 32.8), 0.14, 0.86, 10, true)
	Parts._mi_box(z, (z.get("mats") as RefCounted).call("mat", "ld.teak"),  Vector3(17.4, 3.52, 32.8), Vector3(0.92, 0.10, 0.72), lmask, Vector3(0.26, 0, 0))
	Parts._mi_box(z, (z.get("mats") as RefCounted).call("mat", "ld.parch"), Vector3(17.4, 3.60, 32.8), Vector3(0.74, 0.04, 0.54), lmask, Vector3(0.26, 0, 0), false)
	Parts._mi_box(z, (z.get("mats") as RefCounted).call("mat", "ld.crimson"), Vector3(17.58, 3.62, 32.92), Vector3(0.10, 0.04, 0.10), lmask, Vector3(0.26, 0, 0), false)

	# ---- 5. Cool Badgir-Shaft & Warm Oil Strongroom Lighting (4 OmniLight3D within budget!)
	Parts.hanging_lamp(z, Vector3(15.0, 6.40, 21.0), 8.78, "ld.glow.fire", "brass")
	Parts.hanging_lamp(z, Vector3(15.0, 6.10,  8.0), 7.70, "ld.glow.fire", "brass")
	Parts.hanging_lamp(z, Vector3(20.0, 5.80, 33.4), 6.96, "ld.glow.fire", "iron")
	z.call("lamp", Vector3(15.0, 6.15, 21.0), Color(1.00, 0.84, 0.56), 5.8, 22.0, true)
	z.call("lamp", Vector3(10.6, 7.80, 20.0), Color(0.94, 0.96, 0.98), 2.1, 13.0, false)  # Subtle airy Badgir skylight bounce (zero blue bleed!)
	z.call("lamp", Vector3(19.4, 7.80, 20.0), Color(0.94, 0.96, 0.98), 2.1, 13.0, false)
	z.call("lamp", Vector3(20.0, 5.55, 33.4), Color(1.00, 0.72, 0.30), 6.6, 17.0, true)   # Warm gold oil-lantern in armored Strongroom!

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "assay_balance", Vector3(15.0, 3.8, 21.0), "Weigh Gold Bars on the Bullion & Opal Assay Balance", func() -> void:
		host.call("action_use_assay_balance")
	, "use", {"shapes": [assay_rig]})
	z.call("u", "badgir_crank", Vector3(22.4, 3.5, 15.2), "Turn the Water-Basin Wind-Catcher Louver Crank", func() -> void:
		host.call("action_turn_badgir_crank")
	)
	z.call("u", "manifest_vault", Vector3(19.6, 3.7, 35.4), "Inspect the Locked Manifest Vault & Fifth Coffer", func() -> void:
		host.call("action_inspect_manifest_vault")
	, "use", {"shapes": [coffer2]})
	z.call("u", "customs_desk", Vector3(10.6, 3.6, 14.4), "Read the Harbormaster's Wharfage & Ferry Counter", func() -> void:
		host.call("action_read_customs_desk")
	)
