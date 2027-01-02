extends RefCounted
## ZONE 4: `iz_bourse` — Twin-House Factors' Bourse & Watch Musketeer Contract Office.
##   - Columned sandstone & Iziz-orange Bourse Loggia with public 20 quds = 1 Izani Talent exchange!
##   - Rival House Getmastarz (crimson & brass livery) vs. House Goldanda (teal & gilt livery) counters
##     facing each other across a grand arched threshold, competing for rare earths & pouch quota!
##   - Object Met Three Times #1: Freshly cast lead 0.5 t Diplomatic Pouch Seal resting beside Getmastarz scale!
##   - MC-02 Hired-Musketeer Contract Desk posting Izani musketeers for Strongwall & Gihon!

const IzParts := preload("res://erewhon_iziz/iz_parts.gd")


static func build(z: Node3D) -> void:
	var kit: RefCounted = z.get("kit")
	var h: Node = z.get("host")

	# 1. Travertine & Flagstone Bourse Floor (`X in [-44.2, -18.0], Z in [-36.2, +10.2], y = 0.0`, split across CUT_Z = -10.0!)
	kit.call("slab_cut", "iz.trav", -44.2, -18.0, -0.45, 0.0, -36.2, 10.2, true, false, true, -0.04)
	kit.call("bx", "iz.rug", Vector3(-34.0, 0.014, -4.0), Vector3(11.0, 0.02, 14.0), false)
	kit.call("bx", "iz.rug.teal", Vector3(-34.0, 0.014, -27.0), Vector3(11.0, 0.02, 12.0), false)

	# 2. Outer Perimeter Walls (West X = -44, North Z = -36, South Z = +10)
	# West Wall (`X = -44, Z in [-36, +10]`) with warm sand ashlar & tall recessed windows
	kit.call("wall", "iz.sand", Vector3(-44.0, 0.0, -36.0), Vector3(-44.0, 0.0, 10.0), 4.5, 0.52, [
		{"u": 9.0,  "y": 1.2, "w": 2.2, "h": 2.1, "head": "point"},
		{"u": 24.0, "y": 1.2, "w": 2.2, "h": 2.1, "head": "point"},
		{"u": 36.0, "y": 1.2, "w": 2.2, "h": 2.1, "head": "point"},
	], false, "iz.orange.d")
	# Glazed mullioned window panes inside west recessed openings (z = -27, -12, 0)
	for wz: float in [-27.0, -12.0, 0.0]:
		IzParts.add_window_tracery(kit, Vector3(-44.02, 2.2, wz), 2.1, 2.0, false, "iz.hardwood", "iz.glow.win", 2, 2)
	# North Lakefront Wall (`Z = -36, X in [-44, -18]`)
	kit.call("wall", "iz.sand", Vector3(-44.0, 0.0, -36.0), Vector3(-18.0, 0.0, -36.0), 4.5, 0.52, [
		{"u": 9.0,  "y": 1.2, "w": 2.6, "h": 2.2, "head": "point"},
		{"u": 22.0, "y": 1.2, "w": 2.2, "h": 2.1, "head": "point"},
	], false, "iz.orange")
	IzParts.add_window_tracery(kit, Vector3(-35.0, 2.25, -36.0), 2.5, 2.1, true, "iz.hardwood", "iz.glass.clear", 3, 2)
	IzParts.add_window_tracery(kit, Vector3(-22.0, 2.25, -36.0), 2.1, 2.0, true, "iz.hardwood", "iz.glass.clear", 2, 2)
	# South Wall separating Bourse from Dasri Plaza (`Z = +10, X in [-44, -18]`)
	kit.call("wall", "iz.sand", Vector3(-44.0, 0.0, 10.0), Vector3(-18.0, 0.0, 10.0), 4.5, 0.48, [
		{"u": 9.0,  "y": 0.0, "w": 2.8, "h": 3.2, "head": "point"},  # x = -35.0 -> Getmastarz
		{"u": 22.0, "y": 0.0, "w": 3.6, "h": 3.2, "head": "point"},  # x = -22.0 -> Bourse Loggia
	], false, "iz.orange")
	IzParts.add_izani_frieze(kit, Vector3(-31.0, 3.95, 10.30), 10.0, true, 1.0)

	# 3. East Partition Walls where NOT owned by Zone 3 (`X = -18, Z in [+4, +10]` & `Z in [-36, -18]`)
	kit.call("wall", "iz.sand", Vector3(-18.0, 0.0, 4.0), Vector3(-18.0, 0.0, 10.0), 3.95, 0.44, [
		{"u": 3.0, "y": 0.0, "w": 3.0, "h": 3.2, "head": "point"},   # courier_bay <-> bourse_loggia (z=+7)
	], false, "iz.orange")
	kit.call("wall", "iz.sand", Vector3(-18.0, 0.0, -36.0), Vector3(-18.0, 0.0, -18.0), 4.45, 0.44, [
		{"u": 4.0, "y": 0.0, "w": 2.4, "h": 3.0, "head": "point"},   # contract_office <-> perron_stair_north (z=-32)
	], false, "iz.orange.d")

	# 4. Internal Bourse Partitions (`X = -26`, `Z = -18`, `Z = -24`)
	kit.call("wall", "iz.cream", Vector3(-26.0, 0.0, -36.0), Vector3(-26.0, 0.0, 10.0), 3.95, 0.40, [
		{"u": 6.0,  "y": 0.0, "w": 2.4, "h": 3.0, "head": "point"},  # goldanda <-> contract_office (z=-30)
		{"u": 15.0, "y": 0.0, "w": 2.8, "h": 3.2, "head": "point"},  # goldanda <-> bourse_loggia (z=-21)
		{"u": 32.0, "y": 0.0, "w": 3.6, "h": 3.2, "head": "point"},  # getmastarz <-> bourse_loggia (z=-4)
	], false, "iz.orange.d")
	# Grand Arch dividing rival House Getmastarz (South) & House Goldanda (North) at Z = -18!
	kit.call("wall", "iz.cream", Vector3(-44.0, 0.0, -18.0), Vector3(-26.0, 0.0, -18.0), 4.4, 0.42, [
		{"u": 9.0, "y": 0.0, "w": 3.8, "h": 3.4, "head": "point"},   # x = -35.0
	], false, "iz.gilt.m")
	# Partition dividing Bourse Loggia & Musketeer Contract Office at Z = -24 (`X in [-26, -18]`)
	kit.call("wall", "iz.cream", Vector3(-26.0, 0.0, -24.0), Vector3(-18.0, 0.0, -24.0), 3.95, 0.38, [
		{"u": 4.0, "y": 0.0, "w": 2.6, "h": 3.0, "head": "flat"},    # x = -22.0
	], false, "iz.orange.d")

	# 5. Coffered Corbelled Hardwood Ceilings, Dado Trim & Hanging Bourse Chandeliers!
	kit.call("slab_cut", "iz.hardwood", -44.2, -25.8, 4.38, 4.86, -36.2, 10.2, true, false, true, 0.04)
	kit.call("slab_cut", "iz.copper.verd", -44.3, -25.8, 4.88, 5.02, -36.3, 10.3, false, false, true)
	kit.call("slab_cut", "iz.hardwood", -26.0, -17.9, 3.85, 4.38, -36.2, 10.2, true, false, true, 0.04)
	kit.call("slab_cut", "iz.flag", -26.0, -17.9, 4.40, 4.54, -36.2, 10.2, false, false, true)
	for bz: float in [-32.0, -26.0, -22.0, -14.0, -8.0, -2.0, 4.0]:
		IzParts.add_corbelled_beam(kit, Vector3(-35.0, 4.22, bz), 17.4, true, "iz.hardwood.l", "iz.hardwood")
	IzParts.add_room_trim(kit, Vector3(-43.68, 0, -17.6), Vector3(-43.68, 0, 9.6), 0.0, 4.36, "iz.trav", "iz.crimson", 1.0)
	IzParts.add_room_trim(kit, Vector3(-26.25, 0, -17.6), Vector3(-26.25, 0, 9.6), 0.0, 4.36, "iz.trav", "iz.crimson", -1.0, [[-6.05, -1.95]])
	IzParts.add_room_trim(kit, Vector3(-43.68, 0, -35.6), Vector3(-43.68, 0, -18.4), 0.0, 4.36, "iz.trav", "iz.teal", 1.0)
	IzParts.add_room_trim(kit, Vector3(-26.25, 0, -35.6), Vector3(-26.25, 0, -18.4), 0.0, 4.36, "iz.trav", "iz.teal", -1.0, [[-31.45, -28.55], [-22.65, -19.35]])
	# Physical brass Bourse chandeliers hanging directly above l1, l2 & l3 (ZERO phantom ceiling spots!)
	IzParts.add_ceiling_lantern(kit, 3.85, Vector2(-22.0, -6.0),  "diplomat", 0.68)
	IzParts.add_ceiling_lantern(kit, 4.38, Vector2(-35.0, -4.0),  "diplomat", 0.82)
	IzParts.add_ceiling_lantern(kit, 4.38, Vector2(-35.0, -27.0), "diplomat", 0.82)

	# 6. RIVAL NOBLE HOUSE COUNTERS, SCALES, GLASS ASSAY VITRINE, DUAL QUOTATION BOARDS & FRESH LEAD POUCH SEAL (#1)!
	IzParts.add_factor_counter(kit, Vector3(-22.8, 0.0, -6.0), "iz.orange", 4.6, PI * 0.5, false)
	# House Getmastarz Factor Counter (WEST — CRIMSON & GILT LIVERY + FRESH LEAD POUCH SEAL #1 beside balance!)
	IzParts.add_factor_counter(kit, Vector3(-35.8, 0.0, -1.0), "iz.crimson", 7.8, PI * 0.5, true)
	# Rival House Goldanda Trading Desk (EAST — VIVID TEAL SILK & SILVER/BRASS LIVERY facing off across the carpet!)
	IzParts.add_factor_counter(kit, Vector3(-30.0, 0.0, -9.8), "iz.silk.teal", 5.2, -PI * 0.5, false)
	# Foreground Brass-and-Glass Rare-Earth Assay Sample Vitrine (replaces bare cyan box — grounded mercantile craft!)
	kit.call("glass_vitrine", "iz.mahogany", "iz.brass", "iz.glass.clear", Vector3(-32.2, 0.0, 0.2), 1.12, 0.92, 0.76, 0.74, true)
	kit.call("bx",  "iz.crimson",    Vector3(-32.2, 0.84, 0.2), Vector3(0.76, 0.05, 0.62), false)
	kit.call("bx",  "iz.iron",       Vector3(-32.4, 0.94, 0.15), Vector3(0.24, 0.16, 0.22), false) # raw rare-earth iron ore
	kit.call("cyl", "iz.glow.amber", Vector3(-32.0, 0.96, 0.28), 0.09, 0.20, 10, false)            # assayed amber crystal
	kit.call("bx",  "iz.gilt",       Vector3(-32.2, 0.91, -0.02), Vector3(0.28, 0.08, 0.14), false)# gold Izani Talent ingot
	kit.call("bx",  "iz.gilt.m",     Vector3(-32.2, 0.56, 0.67), Vector3(0.40, 0.14, 0.03), false) # front assay placard
	# Richly topped Foreground Imperial Bullion & Talent Exchange Chest (brass balance CLEANLY separated from gold ingots + ledger!)
	kit.call("bx", "iz.mahogany", Vector3(-30.5, 0.34, 1.8), Vector3(1.24, 0.68, 0.80), true)
	kit.call("bx", "iz.crimson",  Vector3(-30.5, 0.70, 1.8), Vector3(1.14, 0.04, 0.70), false) # velvet assay cloth
	kit.call("bx", "iz.iron",     Vector3(-30.5, 0.34, 2.21), Vector3(0.24, 0.68, 0.04), false)
	for ig in 3:
		kit.call("bx", "iz.gilt", Vector3(-30.40 + float(ig) * 0.18, 0.77, 1.66), Vector3(0.14, 0.08, 0.26), false) # gold Izani Talent ingots cleanly RIGHT!
	kit.call("bx", "iz.gilt",     Vector3(-30.31, 0.85, 1.66), Vector3(0.14, 0.08, 0.26), false) # stacked top ingot
	kit.call("bx", "iz.parch",    Vector3(-30.14, 0.74, 1.98), Vector3(0.36, 0.04, 0.24), false) # tariff ledger
	kit.call("cyl", "iz.brass",   Vector3(-30.86, 0.96, 1.96), 0.026, 0.48, 8, false)            # tabletop bullion scale cleanly LEFT!
	kit.call("bx",  "iz.gilt",    Vector3(-30.86, 1.18, 1.96), Vector3(0.42, 0.03, 0.03), false) # tabletop scale beam
	for sx_p: float in [-31.04, -30.68]:
		kit.call("cyl", "iz.brass", Vector3(sx_p, 1.07, 1.96), 0.011, 0.22, 8, false)             # suspension hanger rod (ZERO floating pans!)
		kit.call("cyl", "iz.gilt",  Vector3(sx_p, 0.96, 1.96), 0.075, 0.03, 10, false)
	# Central Twin-House Trade Floor Sample Pedestal & Midground House Goldanda Emerald Bid Podium sharpening left-crimson vs right-teal rivalry!
	kit.call("bx", "iz.mahogany",  Vector3(-33.4, 0.44, -6.2), Vector3(1.50, 0.88, 1.05), true)
	kit.call("bx", "iz.trav",      Vector3(-33.4, 0.90, -6.2), Vector3(1.58, 0.06, 1.12), false)
	kit.call("bx", "iz.crimson",   Vector3(-33.8, 1.00, -6.2), Vector3(0.52, 0.16, 0.42), false) # Getmastarz crimson silk sample bolt
	kit.call("bx", "iz.silk.teal", Vector3(-33.0, 1.00, -6.2), Vector3(0.52, 0.16, 0.42), false) # Goldanda teal silk sample bolt
	kit.call("cyl", "iz.brass",    Vector3(-33.4, 1.02, -5.84), 0.14, 0.18, 12, false)           # rare-earth sample dish
	kit.call("cyl", "iz.glow.ore", Vector3(-33.4, 1.12, -5.84), 0.08, 0.10, 10, false)
	# Midground House Goldanda Emerald Bid Podium (`x = -29.8, z = -3.4`) right across from Getmastarz counter!
	kit.call("bx", "iz.mahogany",  Vector3(-29.8, 0.52, -3.4), Vector3(0.86, 1.04, 1.65), true)
	kit.call("bx", "iz.silk.teal", Vector3(-30.25, 0.54, -3.4), Vector3(0.05, 0.82, 1.48), false)
	kit.call("bx", "iz.gilt",      Vector3(-30.28, 0.54, -3.4), Vector3(0.03, 0.06, 0.62), false) # Goldanda scales emblem bar
	kit.call("bx", "iz.trav",      Vector3(-29.8, 1.06, -3.4), Vector3(0.94, 0.06, 1.74), false)
	kit.call("bx", "iz.parch",     Vector3(-29.8, 1.11, -3.4), Vector3(0.46, 0.04, 0.64), false)
	kit.call("cyl", "iz.brass",    Vector3(-29.8, 1.32, -2.8), 0.03, 0.44, 8, false)
	kit.call("bx",  "iz.gilt",     Vector3(-29.8, 1.52, -2.8), Vector3(0.04, 0.03, 0.48), false)
	for sz_p: float in [-3.02, -2.58]:
		kit.call("cyl", "iz.brass", Vector3(-29.8, 1.41, sz_p), 0.011, 0.22, 8, false)
		kit.call("cyl", "iz.gilt",  Vector3(-29.8, 1.30, sz_p), 0.075, 0.03, 10, false)
	# Twin House Goldanda emerald-teal standard poles flanking East Goldanda counter for bold left-crimson vs right-teal contrast!
	for gz_p: float in [-12.2, -7.4]:
		kit.call("cyl", "iz.brass",     Vector3(-29.2, 1.25, gz_p), 0.032, 2.50, 8, false)
		kit.call("bx",  "iz.silk.teal", Vector3(-29.2, 2.02, gz_p), Vector3(0.06, 0.82, 0.56), false)
		kit.call("cyl", "iz.gilt",      Vector3(-29.2, 2.56, gz_p), 0.06, 0.14, 8, false)
	kit.call("cyl", "iz.awning.c", Vector3(-33.4, 0.38, 4.4), 0.36, 0.76, 10, true)
	kit.call("cyl", "iz.awning.c", Vector3(-34.2, 0.34, 4.9), 0.32, 0.68, 10, true)
	kit.call("cyl", "iz.awning.c", Vector3(-28.6, 0.36, 2.4), 0.34, 0.72, 10, true)
	# Carved hardwood & teal-cushioned merchant waiting benches lining the right pale-wood promenade!
	for bz_w: float in [-10.8, 1.6]:
		kit.call("bx", "iz.mahogany",  Vector3(-27.1, 0.28, bz_w), Vector3(0.76, 0.52, 2.60), true)
		kit.call("bx", "iz.silk.teal", Vector3(-27.1, 0.56, bz_w), Vector3(0.68, 0.07, 2.46), false)
	# Twin Competing House Slate Rare-Earth Quotation Easels (LEFT: Getmastarz Crimson vs RIGHT: Goldanda Teal!)
	kit.call("bx", "iz.mahogany",  Vector3(-38.6, 1.38, -11.5), Vector3(0.14, 1.48, 2.10), true)
	kit.call("bx", "iz.marble.d",  Vector3(-38.50, 1.44, -11.5), Vector3(0.05, 1.18, 1.82), false)
	kit.call("bx", "iz.crimson",   Vector3(-38.52, 2.18, -11.5), Vector3(0.16, 0.16, 2.18), false)
	for li in 4:
		kit.call("bx", "iz.parch", Vector3(-38.46, 1.82 - float(li) * 0.24, -11.5), Vector3(0.02, 0.06, 1.45), false)
	kit.call("bx", "iz.mahogany",  Vector3(-29.2, 1.38, -14.8), Vector3(2.20, 1.48, 0.14), true)
	kit.call("bx", "iz.marble.d",  Vector3(-29.2, 1.44, -14.70), Vector3(1.90, 1.18, 0.05), false)
	kit.call("bx", "iz.silk.teal", Vector3(-29.2, 2.18, -14.72), Vector3(2.28, 0.16, 0.16), false)
	for li in 4:
		kit.call("bx", "iz.gilt",  Vector3(-29.2, 1.82 - float(li) * 0.24, -14.66), Vector3(1.50, 0.06, 0.02), false)
	# House Goldanda teal-framed quotation easel visible straight through the Z=-18 rival arch!
	kit.call("bx", "iz.mahogany",  Vector3(-35.2, 1.38, -22.2), Vector3(2.20, 1.48, 0.14), true)
	kit.call("bx", "iz.marble.d",  Vector3(-35.2, 1.44, -22.10), Vector3(1.90, 1.18, 0.05), false)
	kit.call("bx", "iz.silk.teal", Vector3(-35.2, 2.18, -22.12), Vector3(2.28, 0.16, 0.16), false)
	for li in 4:
		kit.call("bx", "iz.gilt",  Vector3(-35.2, 1.82 - float(li) * 0.24, -22.06), Vector3(1.50, 0.06, 0.02), false)
	# UNMISTAKABLE TWO-HOUSE HERALDIC CONTRAST IN SHOT 10:
	# West piers = CRIMSON House Getmastarz; East wall & Right Arch Pier = TEAL House Goldanda!
	for gz: float in [-16.0, -6.0, 5.5]:
		IzParts.add_arch_banner(kit, Vector3(-43.65, 2.45, gz), Vector3(1, 0, 0), "iz.crimson", "getmastarz")
	IzParts.add_arch_banner(kit, Vector3(-39.6, 2.45, -17.72), Vector3(0, 0, 1), "iz.crimson", "getmastarz")
	IzParts.add_arch_banner(kit, Vector3(-30.4, 2.45, -17.72), Vector3(0, 0, 1), "iz.silk.teal", "goldanda")
	IzParts.add_arch_banner(kit, Vector3(-26.28, 2.45, -13.2), Vector3(-1, 0, 0), "iz.silk.teal", "goldanda")
	IzParts.add_arch_banner(kit, Vector3(-26.28, 2.45,   2.8), Vector3(-1, 0, 0), "iz.silk.teal", "goldanda")
	# Rival House Goldanda teal-and-gilt banners beyond the Z=-18 arch (`z = -18.28`, west piers `z = -21.5, -32.5`)!
	for gx: float in [-39.6, -30.4]:
		IzParts.add_arch_banner(kit, Vector3(gx, 2.45, -18.28), Vector3(0, 0, -1), "iz.silk.teal", "goldanda")
	for gz: float in [-21.5, -32.5]:
		IzParts.add_arch_banner(kit, Vector3(-43.65, 2.45, gz), Vector3(1, 0, 0), "iz.silk.teal", "goldanda")
	IzParts.add_izani_frieze(kit, Vector3(-35.0, 3.82, -17.70), 5.6, true, 1.0)
	IzParts.add_bookshelf(kit, Vector3(-41.2, 0.0, 7.6), 3.6, 2.8, PI) # rotated to face into Getmastarz hall!
	IzParts.add_crate_stack(kit, Vector3(-28.8, 0.0, 5.8), "ore", -0.18)
	# House Goldanda Factor Hall (VIVID TEAL & GILT LIVERY — fierce commercial rival!)
	IzParts.add_factor_counter(kit, Vector3(-35.8, 0.0, -27.2), "iz.silk.teal", 7.4, PI * 0.5, false)
	IzParts.add_bookshelf(kit, Vector3(-41.2, 0.0, -33.6), 3.6, 2.8, 0.0) # faces into Goldanda hall!
	IzParts.add_crate_stack(kit, Vector3(-29.2, 0.0, -33.2), "ore", 0.24)
	# Lootable Bourse Assay Strongbox (`chest_bourse_strongbox`, [Ctrl] highlighted!)
	kit.call("bx", "iz.hardwood", Vector3(-28.4, 0.36, -13.5), Vector3(1.10, 0.72, 0.74), true)
	kit.call("bx", "iz.brass", Vector3(-28.4, 0.74, -13.5), Vector3(1.14, 0.05, 0.78), false)

	# 7. MC-02 Hired-Musketeer Contract Desk (`musketeer_contract_office`: X in [-26, -18], Z in [-36, -24])
	kit.call("bx", "iz.hardwood", Vector3(-22.4, 0.46, -31.0), Vector3(1.05, 0.92, 3.20), true)
	kit.call("bx", "iz.parch", Vector3(-22.3, 0.95, -31.0), Vector3(0.56, 0.06, 0.84), false)
	kit.call("bx", "iz.crimson", Vector3(-22.3, 0.96, -30.2), Vector3(0.12, 0.04, 0.12), false)
	kit.call("bx", "iz.hardwood", Vector3(-20.2, 0.95, -24.5), Vector3(2.20, 1.90, 0.38), true)
	for mi in 5:
		kit.call("cyl", "iz.steel", Vector3(-21.0 + float(mi) * 0.40, 1.05, -24.4), 0.025, 1.48, 8, false)

	# Electric sconces STRICTLY on solid masonry piers well clear of ALL hanging banners (`z = -7.6` is 5.6 m clear of z=-13.2 banner!)
	IzParts.add_electric_sconce(kit, Vector3(-26.3, 2.5, -7.6),  Vector3(-1, 0, 0), 1.0)
	IzParts.add_electric_sconce(kit, Vector3(-26.3, 2.5, -0.2),  Vector3(-1, 0, 0), 1.0)
	IzParts.add_electric_sconce(kit, Vector3(-26.3, 2.5, -27.0), Vector3(-1, 0, 0), 1.0)
	IzParts.add_electric_sconce(kit, Vector3(-25.7, 2.5, -12.0), Vector3(1, 0, 0), 1.0)

	# 8. Interactive Prompts (2 hero gadgets + 1 lootable chest)
	z.call("u", "factors_exchange_scale", Vector3(-34.8, 1.2, -1.0),
		"Trade & Exchange 20 Quds = 1 Izani Talent at Factors' Scale", func() -> void: h.call("action_bourse_exchange"), "use")
	z.call("u", "musketeer_contract_desk", Vector3(-21.6, 1.2, -31.0),
		"Inspect Izani Watch Hired-Musketeer Contract Ledger", func() -> void: h.call("action_musketeer_ledger"), "use")
	z.call("u", "chest_bourse_strongbox", Vector3(-28.4, 0.9, -13.5),
		"Open Twin-House Public Assay Box", func() -> void: h.call("open_chest", "chest_bourse_strongbox"), "loot")

	# 9. Brass Electric Bankers' Lights (3 lights in Z4 — warm bankers'-hall glow!)
	var l1: OmniLight3D = z.call("lamp", Vector3(-22.0, 3.0, -6.0),  Color(1.00, 0.80, 0.50), 6.0, 19.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(-35.0, 3.4, -4.0),  Color(1.00, 0.78, 0.46), 7.8, 22.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(-35.0, 3.4, -27.0), Color(1.00, 0.80, 0.50), 7.8, 22.0, false)
	z.call("lights_too", l1, ["iz_forecourt", "iz_audience", "iz_chancery"])
	z.set_meta("elec_lights", [l1, l2, l3])
