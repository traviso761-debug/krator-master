extends RefCounted
## ZONE IV: harbour_warehouses — Bonded Quay Loading Apron, Twin Timber-Trussed Bonded Cargo Cathedral
## Aisles (Timbar Hardwood + Trunk Trade Counter with live KMoney/KTrade TradeWindow!),
## and Fire-Sand Walled Qiblai Licence Oil-Drum Yard (+2.40 m, ceiling +6.70 m -> exact 0.50 m slab under +7.20 m Rope-Walk!).

const Parts := preload("res://landing_dockyards/ld_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Walkable Floors (+2.40 m) & Solid Basalt Poché Base (split cleanly at z = -2.0 for Cut A!)
	k.call("bx", "ld.flag",    Vector3(-4.0,  2.15, -3.0), Vector3(20.0, 0.50,  2.0), true)  # warehouse_quay_apron north of z=-2
	k.call("bx", "ld.flag",    Vector3(-4.0,  2.15,  1.0), Vector3(20.0, 0.50,  6.0), true)  # warehouse_quay_apron south of z=-2
	k.call("bx", "ld.basalt",  Vector3(-4.0,  2.15, 16.0), Vector3(20.0, 0.50, 24.0), true)  # both warehouse aisles
	k.call("bx", "ld.basalt.d",Vector3( 1.0,  2.15, 33.0), Vector3(30.0, 0.50, 10.0), true)  # oil_drum_yard (x[-14..+16])
	k.call("bx", "ld.poche",   Vector3(-4.0, -0.86, 12.0), Vector3(19.90, 5.48, 31.90), false)
	k.call("bx", "ld.poche",   Vector3( 1.0, -0.86, 33.0), Vector3(29.90, 5.48,  9.90), false)

	# North harbour-side stone curbing along warehouse_quay_apron (z = -3.82, protecting drop to moored lighter!)
	k.call("bx", "ld.basalt.d", Vector3(-4.0, 2.84, -3.82), Vector3(19.8, 0.88, 0.36), true)
	k.call("bx", "ld.basalt.wet", Vector3(-4.0, 0.85, -4.18), Vector3(20.0, 2.70, 0.36), true)
	Parts.pier_bollard(k, Vector3(-11.0, 2.40, -2.9))
	Parts.pier_bollard(k, Vector3(  3.2, 2.40, -2.9))
	Parts.cargo_stack(k, Vector3(-11.5, 2.40, 1.8), "sacks")
	Parts.cargo_stack(k, Vector3(  3.6, 2.40, 1.8), "crates")

	# ---- 2. Twin Timber-Trussed Bonded Warehouse Aisles (x[-14..+6], z[4..28], h = 7.2 m -> top 9.6 m!)
	# Owns north wall (z=4), west wall (x=-14), central dividing pier arcade (x=-4), and south fire-wall (z=28, x[-14..+6])!
	# (East wall x=+6 belongs to customs_escrow -> ZERO duplicate faces!)
	k.call("wall", "ld.lime", Vector3(-14.0, 2.4, 4.0), Vector3(6.0, 2.4, 4.0), 7.2, 0.64, [
		{"u":  5.0, "w": 3.6, "y": -0.02, "h": 3.82, "orders": 1, "head": "point"},  # West aisle cargo arch (x=-9.0)
		{"u": 15.0, "w": 3.6, "y": -0.02, "h": 3.82, "orders": 1, "head": "point"},  # East aisle trade arch (x=+1.0)
		{"u":  5.0, "w": 3.4, "y":  4.90, "h": 1.45, "orders": 0, "head": "flat"},   # High tropical clerestory louver
		{"u": 15.0, "w": 3.4, "y":  4.90, "h": 1.45, "orders": 0, "head": "flat"},
	])
	k.call("wall", "ld.lime", Vector3(-14.0, 2.4, 4.0), Vector3(-14.0, 2.4, 28.0), 7.2, 0.62, [
		{"u": 18.0, "w": 3.4, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},  # Cart-arch to shipwright_east_bay (z=22.0)!
		{"u":  5.6, "w": 2.8, "y":  4.90, "h": 1.45, "orders": 0, "head": "flat"},   # West clerestory #1 overlooking drydock sky!
		{"u": 11.4, "w": 2.8, "y":  4.90, "h": 1.45, "orders": 0, "head": "flat"},   # West clerestory #2 cleanly north of z=18 Chart Room!
	])
	k.call("wall", "ld.brick.d", Vector3(-14.0, 2.4, 28.0), Vector3(6.0, 2.4, 28.0), 7.2, 0.66, [
		{"u":  5.0, "w": 2.8, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # Fire-wall arch to oil_drum_yard (x=-9.0)!
		{"u": 15.0, "w": 2.8, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # Fire-wall arch to oil_drum_yard (x=+1.0)!
	])
	# Cut-stone corner piers capping exposed north warehouse corners & plaster spandrel sealing east eave gap (y = 8.76..9.64)!
	k.call("bx", "ld.lime.d",  Vector3(  6.0, 6.00, 4.0),  Vector3(0.76, 7.22, 0.76), true)
	k.call("bx", "ld.lime.d",  Vector3(-14.0, 6.00, 4.0),  Vector3(0.76, 7.22, 0.76), true)
	k.call("bx", "ld.plaster", Vector3(  5.74, 9.20, 16.0), Vector3(0.32, 0.96, 23.6), false)
	# Central monumental dividing stone-and-timber pier arcade along x = -4.0 (wide open arches linking both aisles!)
	for pz: float in [8.5, 13.0, 19.5, 24.5]:
		k.call("bx", "ld.lime.d", Vector3(-4.0, 4.40, pz), Vector3(0.76, 4.00, 0.76), true)
		k.call("bx", "ld.timbar", Vector3(-4.0, 7.80, pz), Vector3(0.56, 2.80, 0.56), true)
	k.call("bx", "ld.timbar", Vector3(-4.0, 9.20, 16.0), Vector3(0.64, 0.44, 23.2), false)
	# Exposed Timbar rainforest-hardwood A-frame king-post roof trusses with angled knee braces & pitched terracotta roof!
	var mats: RefCounted = z.get("mats")
	var m_tim: Material = mats.call("mat", "ld.timbar")
	var m_teak: Material = mats.call("mat", "ld.teak")
	var m_iron: Material = mats.call("mat", "ld.iron")
	var m_rope: Material = mats.call("mat", "ld.rope")
	var m_cop: Material = mats.call("mat", "ld.copper")
	var m_brass: Material = mats.call("mat", "ld.brass")
	var m_drum: Material = mats.call("mat", "ld.drum")
	for tz: float in [8.5, 13.0, 17.5, 22.0, 26.0]:
		k.call("bx", "ld.timbar", Vector3(-4.0, 8.72, tz), Vector3(19.2, 0.34, 0.30), false)
		k.call("bx", "ld.teak",   Vector3(-9.0, 9.20, tz), Vector3(0.26, 0.80, 0.24), false)
		k.call("bx", "ld.teak",   Vector3( 1.0, 9.20, tz), Vector3(0.26, 0.80, 0.24), false)
		# Diagonal A-frame knee struts bracing the center arcade & outer walls into the roof tie-beams!
		for ax_s: float in [-9.0, 1.0]:
			Parts._mi_box(z, m_tim, Vector3(ax_s - 2.1, 8.18, tz), Vector3(0.20, 1.75, 0.20), lmask, Vector3(0, 0, -0.78), false)
			Parts._mi_box(z, m_tim, Vector3(ax_s + 2.1, 8.18, tz), Vector3(0.20, 1.75, 0.20), lmask, Vector3(0, 0,  0.78), false)
	# Roof deck trimmed cleanly to x1 = +5.92 (ZERO black slit poking east into Customs Hall!)
	k.call("bx", "ld.timbar",    Vector3(-4.24, 9.74, 16.0), Vector3(20.32, 0.30, 24.8), true)
	k.call("bx", "ld.roof.tile", Vector3(-4.20, 10.08, 16.0), Vector3(19.20, 0.36, 23.8), false)
	k.call("bx", "ld.roof.tile", Vector3(-4.20, 10.48, 16.0), Vector3(12.60, 0.36, 22.8), false)
	# High clerestory tropical louver slats along north & west walls!
	for lx: float in [-9.0, 1.0]:
		for si in 3:
			k.call("bx", "ld.teak", Vector3(lx, 7.65 + float(si) * 0.42, 4.0), Vector3(3.30, 0.10, 0.42), false)
	for lwz: float in [9.6, 15.4]:
		for si in 3:
			k.call("bx", "ld.teak", Vector3(-14.0, 7.65 + float(si) * 0.42, lwz), Vector3(0.42, 0.10, 2.72), false)

	# Four Canonical Trunk Trade Flows displayed richly inside both Warehouse Aisles (tall cargo racks, pulley hoist, silk & spice bales!):
	# West Aisle: Seasoned Timbar Rainforest Hardwood Beams, 2-Tier Timber Cargo Racks & Coiled Hemp Hawsers!
	Parts.cargo_stack(k, Vector3(-11.8, 2.40, 10.0), "timber")
	Parts.cargo_stack(k, Vector3(-11.8, 2.40, 16.5), "timber")
	Parts.cargo_stack(k, Vector3( -6.2, 2.40, 10.5), "sacks")
	Parts.cargo_stack(k, Vector3( -6.2, 2.40, 23.5), "crates")
	k.call("cyl", "ld.rope", Vector3(-11.5, 2.74, 24.8), 0.62, 0.68, 14, true)
	k.call("cyl", "ld.rope", Vector3(-10.1, 2.68, 25.2), 0.54, 0.56, 12, true)
	# Tall 2-Tier Heavy Timber Warehouse Shelving Rack along West & South-West bays loaded with spice chests, silk bolts & amphorae!
	for rz_sh: float in [8.5, 25.8]:
		var rx_sh := -12.6 if rz_sh < 15.0 else -12.2
		if rz_sh > 20.0:
			continue
		k.call("sol_box", Vector3(rx_sh, 4.20, 9.2), Vector3(1.22, 3.60, 5.90))
		for sz_p: float in [6.4, 9.2, 12.0]:
			k.call("bx", "ld.timbar", Vector3(rx_sh, 4.20, sz_p), Vector3(0.20, 3.60, 0.20), false)
		for sy_p: float in [3.65, 5.05]:
			k.call("bx", "ld.teak", Vector3(rx_sh, sy_p, 9.2), Vector3(1.15, 0.10, 5.80), false)
		k.call("bx",  "ld.saffron", Vector3(rx_sh, 4.02, 7.6), Vector3(0.86, 0.62, 1.15), false)
		k.call("bx",  "ld.indigo",  Vector3(rx_sh, 4.02, 9.4), Vector3(0.86, 0.62, 1.15), false)
		k.call("bx",  "ld.crimson", Vector3(rx_sh, 4.02, 11.0), Vector3(0.82, 0.58, 0.96), false)
		k.call("cyl", "ld.terra",   Vector3(rx_sh, 5.48, 7.6), 0.26, 0.74, 10, false)
		k.call("cyl", "ld.terra",   Vector3(rx_sh, 5.48, 8.6), 0.26, 0.74, 10, false)
		k.call("bx",  "ld.oak",     Vector3(rx_sh, 5.48, 10.4), Vector3(0.84, 0.72, 1.45), false)
	# Tall 2-Tier Bonded Cargo Rack along East wall south of Customs doorway (x = 4.95, z[22.4..26.8])!
	k.call("sol_box", Vector3(4.95, 4.20, 24.6), Vector3(1.18, 3.60, 4.75))
	for sz_e: float in [22.4, 24.6, 26.8]:
		k.call("bx", "ld.timbar", Vector3(4.95, 4.20, sz_e), Vector3(0.20, 3.60, 0.20), false)
	for sy_e: float in [3.65, 5.05]:
		k.call("bx", "ld.teak", Vector3(4.95, sy_e, 24.6), Vector3(1.10, 0.10, 4.65), false)
	k.call("bx",  "ld.saffron", Vector3(4.95, 4.02, 23.4), Vector3(0.86, 0.64, 1.25), false)
	k.call("bx",  "ld.crimson", Vector3(4.95, 4.02, 25.4), Vector3(0.86, 0.64, 1.35), false)
	k.call("bx",  "ld.indigo",  Vector3(4.95, 5.46, 23.6), Vector3(0.84, 0.68, 1.30), false)
	k.call("cyl", "ld.terra",   Vector3(4.95, 5.48, 25.5), 0.28, 0.78, 10, false)
	# Hanging Iron & Hemp Block-and-Tackle Cargo Hoist suspended from overhead beam in East Trade Aisle!
	Parts._mi_cyl(z, m_iron, Vector3(-1.4, 8.30, 15.6), 0.22, 0.22, 0.14, lmask, Vector3(0, 0, PI * 0.5), 12, false)
	Parts._mi_cyl(z, m_rope, Vector3(-1.4, 6.70, 15.6), 0.032, 0.032, 3.10, lmask, Vector3.ZERO, 8, false)
	Parts._mi_box(z, mats.call("mat", "ld.oak"), Vector3(-1.4, 4.78, 15.6), Vector3(0.95, 0.74, 0.92), lmask)
	Parts._mi_box(z, m_rope, Vector3(-1.4, 4.78, 15.6), Vector3(1.00, 0.78, 0.08), lmask, Vector3.ZERO, false)
	# East Aisle: Rift Salt, Saffron, Wibhar Silk & HERO GADGET #9: Harbour Board Trade Counter!
	Parts.cargo_stack(k, Vector3(-1.8, 2.40, 10.5), "sacks")
	Parts.cargo_stack(k, Vector3(-1.8, 2.40, 23.5), "crates")
	Parts.cargo_stack(k, Vector3( 3.2, 2.40, 24.5), "sacks")
	# Harbour Board Bonded Cargo Trade Counter (x=+3.5, z=14.6, plenty clear of customs door z=20.0!)
	k.call("bx",  "ld.teak",   Vector3(3.5, 2.90, 14.6), Vector3(1.20, 1.00, 4.40), true)
	k.call("bx",  "ld.lime.d", Vector3(3.5, 3.44, 14.6), Vector3(1.30, 0.08, 4.50), false)
	k.call("bx",  "ld.parch",  Vector3(3.5, 3.50, 14.2), Vector3(0.68, 0.04, 0.90), false)
	k.call("cyl", "ld.brass",  Vector3(3.5, 3.60, 15.4), 0.14, 0.24, 10, false)
	k.call("bx",  "ld.saffron",Vector3(3.5, 3.62, 13.1), Vector3(0.55, 0.30, 0.55), false)
	Parts.num_plaque(z, Vector3(5.60, 5.20, 14.6), Vector3(0, -90, 0), "04", lmask)
	Parts.script_plaque(z, mats, Vector3(5.58, 6.25, 14.6), Vector3(0, -90, 0), "bonded_warehouse_board", "trunk_trade_ledger", lmask, Vector2(2.05, 0.92), Color(0.16, 0.11, 0.10))

	# ---- 3. Qiblai Licence Fuel-Oil Drum Yard (x[-14..+16], z[28..38], y = +2.40 m, h = 4.30 m -> top 6.70 m!)
	k.call("wall", "ld.brick.d", Vector3(-14.0, 2.4, 28.0), Vector3(-14.0, 2.4, 38.0), 4.3, 0.62, [
		{"u": 5.0, "w": 2.8, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},  # West arch to shipwright_east_bay (z=33.0)!
	])
	k.call("wall", "ld.brick.d", Vector3(-14.0, 2.4, 38.0), Vector3( 16.0, 2.4, 38.0), 4.3, 0.66, [
		{"u":  8.0, "w": 3.2, "y": 1.40, "h": 1.80, "orders": 0, "head": "flat"},   # South breeze louver windows
		{"u": 22.0, "w": 3.2, "y": 1.40, "h": 1.80, "orders": 0, "head": "flat"},
	])
	# Slatted timber industrial louvers inside both south windows (diffuses glaring exterior wall & frames tropical light!)
	for slx: float in [-6.0, 8.0]:
		for si in 4:
			k.call("bx", "ld.timbar", Vector3(slx, 4.10 + float(si) * 0.40, 38.0), Vector3(3.12, 0.09, 0.36), false)
	# Unified brick pilasters & dado lining the shared Customs/Strongroom faces so Oil-Drum Yard reads as one industrial room!
	k.call("bx", "ld.brick.d", Vector3( 7.6, 4.54, 28.44), Vector3(3.2, 4.26, 0.16), false)
	k.call("bx", "ld.brick.d", Vector3(14.2, 4.54, 28.44), Vector3(3.2, 4.26, 0.16), false)
	k.call("bx", "ld.brick.d", Vector3(15.52, 4.54, 33.0), Vector3(0.18, 4.26, 9.2), false)
	# Fire-sand containment dwarf walls, heavy Timbar ceiling joists & 3x denser Qiblai Fuel-Oil Drums + Connected Copper Manifold!
	k.call("bx", "ld.brick", Vector3(-5.0, 3.00, 33.5), Vector3(0.42, 1.20, 5.2), true)
	k.call("bx", "ld.brick", Vector3( 5.0, 3.00, 33.5), Vector3(0.42, 1.20, 5.2), true)
	for jx: float in [-10.0, -5.0, 0.0, 5.0, 10.0]:
		k.call("bx", "ld.timbar", Vector3(jx, 6.46, 33.0), Vector3(0.30, 0.36, 9.4), false)
	# Standing clusters of riveted Qiblai Fuel-Oil Drums across all three fire-sand containment bays!
	Parts.cargo_stack(k, Vector3(-10.5, 2.40, 35.8), "oil")
	Parts.cargo_stack(k, Vector3( -7.4, 2.40, 35.8), "oil")
	Parts.cargo_stack(k, Vector3( -1.8, 2.40, 35.8), "oil")
	Parts.cargo_stack(k, Vector3(  8.8, 2.40, 35.8), "oil")
	Parts.cargo_stack(k, Vector3( 12.6, 2.40, 35.8), "oil")
	Parts.cargo_stack(k, Vector3( 13.6, 2.40, 30.8), "oil")
	# Horizontal oil drums chocked on heavy oak timber cradles along the bays!
	for hdx: float in [-7.8, -1.6, 8.6]:
		k.call("bx", "ld.timbar", Vector3(hdx, 2.54, 33.6), Vector3(1.90, 0.28, 0.72), true)
		Parts._mi_cyl(z, m_drum, Vector3(hdx - 0.52, 2.98, 33.6), 0.34, 0.34, 0.92, lmask, Vector3(PI * 0.5, 0, 0), 12)
		Parts._mi_cyl(z, m_drum, Vector3(hdx + 0.52, 2.98, 33.6), 0.34, 0.34, 0.92, lmask, Vector3(PI * 0.5, 0, 0), 12)
	# HERO GADGET #10: Qiblai Licence Oil-Drum Decanting Manifold (twin copper tanks, connected overhead copper pipes, brass valves & sand box!)
	k.call("bx",  "ld.brick",  Vector3(2.0, 2.82, 35.6), Vector3(2.40, 0.84, 1.20), true)
	var man_root := Node3D.new()
	man_root.position = Vector3(2.0, 2.40, 35.6)
	z.add_child(man_root)
	Parts._mi_cyl(man_root, m_cop,   Vector3(-0.60, 1.28, 0), 0.42, 0.44, 0.96, lmask, Vector3.ZERO, 14)
	Parts._mi_cyl(man_root, m_cop,   Vector3( 0.60, 1.28, 0), 0.42, 0.44, 0.96, lmask, Vector3.ZERO, 14)
	Parts._mi_cyl(man_root, m_brass, Vector3(-0.60, 1.80, 0), 0.46, 0.46, 0.08, lmask, Vector3.ZERO, 14)
	Parts._mi_cyl(man_root, m_brass, Vector3( 0.60, 1.80, 0), 0.46, 0.46, 0.08, lmask, Vector3.ZERO, 14)
	# Connected overhead copper header pipe + 3 vertical feed risers + 4 brass hand-valves!
	Parts._mi_cyl(man_root, m_cop,   Vector3( 0.00, 2.45, 0.0), 0.075, 0.075, 6.40, lmask, Vector3(0, 0, PI * 0.5), 10, false)
	for rx_p: float in [-2.60, -0.60, 0.60, 2.60]:
		Parts._mi_cyl(man_root, m_cop,   Vector3(rx_p, 2.12, 0.0), 0.055, 0.055, 0.72, lmask, Vector3.ZERO, 8, false)
		Parts._mi_cyl(man_root, m_brass, Vector3(rx_p, 2.02, -0.14), 0.14, 0.14, 0.05, lmask, Vector3(PI * 0.5, 0, 0), 10, false)
	k.call("bx",  "ld.brass",   Vector3(2.0, 3.50, 35.12), Vector3(1.80, 0.14, 0.14), false)
	k.call("bx",  "ld.sand",    Vector3(4.0, 2.68, 35.8), Vector3(1.10, 0.56, 0.90), true)
	k.call("cyl", "ld.crimson", Vector3(3.9, 3.16, 35.6), 0.18, 0.40, 10, false)   # Red iron fire-sand bucket!
	k.call("cyl", "ld.crimson", Vector3(-4.2, 2.62, 31.2), 0.18, 0.42, 10, false)

	# ---- 4. Warehouse & Oil Yard Lighting (3 OmniLight3D within budget!)
	Parts.hanging_lamp(z, Vector3(-9.0, 6.80, 16.0), 8.60, "ld.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3( 1.0, 6.80, 16.0), 8.60, "ld.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3( 1.0, 5.75, 33.0), 6.64, "ld.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(-7.0, 5.75, 33.0), 6.64, "ld.glow.fire", "iron")
	z.call("lamp", Vector3(-9.0, 6.50, 16.0), Color(1.00, 0.76, 0.40), 5.6, 22.0, false)
	z.call("lamp", Vector3( 1.0, 6.50, 16.0), Color(1.00, 0.78, 0.44), 6.0, 22.0, true)
	z.call("lamp", Vector3( 0.5, 5.50, 33.0), Color(1.00, 0.74, 0.36), 6.8, 24.0, false)

	# ---- 5. Interactive Prompts ([E] & [Alt])
	z.call("u", "warehouse_trade", Vector3(2.6, 3.6, 14.6), "Trade Cargo at the Bonded Harbour Board Counter", func() -> void:
		host.call("action_open_harbour_trade")
	)
	z.call("u", "oil_manifold", Vector3(2.0, 3.6, 35.0), "Inspect the Qiblai Licence Oil-Drum Manifold", func() -> void:
		host.call("action_inspect_oil_manifold")
	, "use", {"shapes": [man_root]})
	z.call("u", "timbar_stacks", Vector3(-11.0, 3.3, 16.5), "Inspect Seasoned Timbar Rainforest Hardwood Stacks", func() -> void:
		host.call("note", "timbar_stacks")
	, "look")
