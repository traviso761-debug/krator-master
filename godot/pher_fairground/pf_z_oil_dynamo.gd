extends RefCounted
## ZONE V: oil_dynamo — 15% SULTAN OIL-LICENCE DYNAMO HALL, FUEL-OIL YARD & ARTISANS' BACKSTAGE (+5.20 m)!
##   - Heavy hazarbaf brick & basalt powerhouse (X[-50..-28], Z[-14..+12], h = 7.60 m)
##   - Houses 12 t/yr Qiblai Fuel-Oil Engine, recessed flywheel pit, live spinning 3.2 m flywheel,
##     crackling pale-blue commutator arc, overhead heavy copper busbar conduits into the Fair Oval,
##     15% Oil-Licence Fuel Flowmeter [E], AND the Main Fairground Lamp Knife-Switch [E]
##     (CROSS-ZONE LINK #2 -> toggles ALL 115 electric streetlamps across the Fair Oval & Quays live!)
##   - Qiblai Fuel-Oil Drum Yard (oil_tank_yard) + Artisans', Lamp-Tenders' & Acrobats' Backstage Yard!
## Straddles z = 0.0 -> floors, roofs & walls split cleanly at z = 0.0 for airtight E-W cross-section poché!

const Parts := preload("res://pher_fairground/pf_parts.gd")
const Dress := preload("res://pher_fairground/pf_dress.gd")


static func build(z: Node3D) -> void:
	Dress.dress_dynamo(z)   # working clutter (pf_dress.gd)
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Walkable Floors at y = +5.20 m (split cleanly at z = +11.2 in dynamo_engine_hall!)
	# dynamo_engine_hall [-50..-28] x [-14..+12] -> split at z = +11.2!
	k.call("bx", "pf.basalt",   Vector3(-39.0, 4.95, -1.40), Vector3(22.0, 0.50, 25.20), true)
	k.call("bx", "pf.basalt",   Vector3(-39.0, 4.95, 11.60), Vector3(22.0, 0.50,  0.80), true)
	# oil_tank_yard [-50..-28] x [-22..-14]
	k.call("bx", "pf.basalt",   Vector3(-39.0, 4.95, -18.0), Vector3(22.0, 0.50,  8.0), true)
	# artisans_backstage_yard [-50..-30] x [+12..+20]
	k.call("bx", "pf.trav.d",   Vector3(-40.0, 4.95,  16.0), Vector3(20.0, 0.50,  8.0), true)

	# ---- 2. Powerhouse Industrial Dark-Brick & Basalt Masonry Walls (h = 7.60 m -> +12.80 m!)
	# East facade facing West Bazaar Arcade (x = -28.0, z = -14..+12) with wide arched engine portal + twin upper clerestories!
	k.call("wall", "pf.brick.ind", Vector3(-28.0, 5.20, -14.0), Vector3(-28.0, 5.20, 12.0), 7.60, 0.70, [
		{"u": 14.0, "w": 4.0, "y": -0.02, "h": 3.82, "orders": 1, "head": "point"},
	])
	# Dressed travertine exterior buttress pilasters, cornice belt course & arched stone blind clerestory bays articulating east facade (fixes P1-7 flat slab!)
	for epz: float in [-13.4, -7.2, -2.4, 2.4, 7.2, 11.4]:
		k.call("bx", "pf.trav.d", Vector3(-27.54, 9.00, epz), Vector3(0.28, 7.56, 0.64), false)
	k.call("bx", "pf.trav.d", Vector3(-27.54, 12.56, -1.0), Vector3(0.34, 0.44, 26.2), false)
	k.call("bx", "pf.trav.d", Vector3(-27.54,  5.66, -1.0), Vector3(0.26, 0.90, 26.0), false)
	for bcz: float in [-10.3, -4.8, 4.8, 9.3]:
		k.call("bx", "pf.trav.d",    Vector3(-27.58, 10.60, bcz), Vector3(0.18, 2.04, 2.40), false)
		k.call("bx", "pf.lacquer.b", Vector3(-27.52, 10.60, bcz), Vector3(0.10, 1.64, 1.96), false)
		k.call("bx", "pf.iron",      Vector3(-27.49, 10.60, bcz), Vector3(0.06, 1.64, 0.08), false)
		k.call("bx", "pf.iron",      Vector3(-27.49, 10.60, bcz), Vector3(0.06, 0.08, 1.96), false)
	# West exterior powerhouse wall (x = -50.0, z = -14..+12) with framed arched clerestory vents
	k.call("wall", "pf.brick.ind", Vector3(-50.0, 5.20, -14.0), Vector3(-50.0, 5.20, 12.0), 7.60, 0.70, [
		{"u":  7.0, "w": 2.8, "y": 4.20, "h": 2.20, "orders": 1, "head": "point"},
		{"u": 19.0, "w": 2.8, "y": 4.20, "h": 2.20, "orders": 1, "head": "point"},
	])
	# Airtight internal masonry backing seals strictly inside x = -50.0 wall core (eliminates 100% of arch-triangulation sky pinhole leaks -> fixes P0-2!)
	k.call("bx", "pf.brick.ind", Vector3(-50.22, 12.22, -1.0), Vector3(0.14, 1.24, 26.2), false)   # continuous upper spandrel header seal (y=11.60..12.84)
	k.call("bx", "pf.brick.ind", Vector3(-50.22,  7.30, -1.0), Vector3(0.14, 4.24, 26.2), false)   # continuous lower wall backing below sills (y=5.18..9.42)
	k.call("bx", "pf.brick.ind", Vector3(-50.22, 10.50, -11.3), Vector3(0.14, 2.40, 5.5), false)   # north pier backing (-14.05..-8.55)
	k.call("bx", "pf.brick.ind", Vector3(-50.22, 10.50,  -1.0), Vector3(0.14, 2.40, 9.1), false)   # center pier backing (-5.55..+3.55)
	k.call("bx", "pf.brick.ind", Vector3(-50.22, 10.50,   9.3), Vector3(0.14, 2.40, 5.5), false)   # south pier backing (+6.55..+12.05)
	# Dressed stone sills & dark wrought-iron factory window mullions framing BOTH west clerestory arches (fixes P1-5!)
	for clz: float in [-7.0, 5.0]:
		k.call("bx", "pf.trav.d", Vector3(-49.68,  9.36, clz), Vector3(0.42, 0.16, 3.04), false)
		k.call("bx", "pf.iron",   Vector3(-49.96, 10.42, clz - 0.68), Vector3(0.08, 2.06, 0.08), false)
		k.call("bx", "pf.iron",   Vector3(-49.96, 10.50, clz),        Vector3(0.08, 2.22, 0.08), false)
		k.call("bx", "pf.iron",   Vector3(-49.96, 10.42, clz + 0.68), Vector3(0.08, 2.06, 0.08), false)
		k.call("bx", "pf.iron",   Vector3(-49.96, 10.22, clz),        Vector3(0.08, 0.08, 2.86), false)
		k.call("bx", "pf.iron",   Vector3(-49.96, 10.92, clz),        Vector3(0.08, 0.08, 2.60), false)
	# North wall (z = -14.0) opening to oil_tank_yard + South wall (z = +12.0) opening to artisans_backstage_yard!
	k.call("wall", "pf.brick.ind", Vector3(-50.0, 5.20, -14.0), Vector3(-28.0, 5.20, -14.0), 7.60, 0.70, [
		{"u": 11.0, "w": 3.4, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
	])
	k.call("wall", "pf.brick.ind", Vector3(-50.0, 5.20,  12.0), Vector3(-28.0, 5.20,  12.0), 7.60, 0.70, [
		{"u": 11.0, "w": 3.6, "y": -0.02, "h": 3.82, "orders": 1, "head": "point"},
	])
	# Heavy basalt oil-splash dado wainscot, iron rail & light travertine upper cornice separating walls from ceiling!
	k.call("bx", "pf.basalt", Vector3(-49.49, 5.95, -1.0), Vector3(0.18, 1.50, 25.0), false)
	k.call("bx", "pf.iron",   Vector3(-49.42, 6.72, -1.0), Vector3(0.24, 0.12, 25.0), false)
	k.call("bx", "pf.trav.d", Vector3(-49.48, 11.88, -1.0), Vector3(0.20, 0.24, 25.0), false)
	k.call("bx", "pf.trav.d", Vector3(-39.00, 11.88, -13.48), Vector3(21.0, 0.24, 0.20), false)
	# Airtight Section-Cut Poché Plugs right behind z = +11.10 in west & east walls (0.68 m wide, full floor-to-roof height!)
	k.call("bx", "pf.poche", Vector3(-50.0,  8.90, 11.10), Vector3(0.68, 8.44, 0.14), false)
	k.call("bx", "pf.poche", Vector3(-28.0,  8.90, 11.10), Vector3(0.68, 8.44, 0.14), false)
	# Solid masonry corner pilasters sealing dynamo NE & SE exterior corners cleanly (0 LookAudit backs!)
	k.call("bx", "pf.brick.ind", Vector3(-28.0, 9.00, -14.0), Vector3(0.92, 7.60, 0.92), true)
	k.call("bx", "pf.brick.ind", Vector3(-28.0, 9.00,  12.0), Vector3(0.92, 7.60, 0.92), true)

	# Riveted Iron Jack-Arch Roof Girders & Continuous Iron Crane Rails grounded on dark masonry pilasters!
	for wx_i: float in [-49.38, -28.62]:
		k.call("bx", "pf.iron", Vector3(wx_i, 11.96, -1.0), Vector3(0.36, 0.30, 25.2), false)
	for gz: float in [-10.8, -2.5, 1.5, 9.2]:
		k.call("bx", "pf.iron",    Vector3(-39.0, 12.15, gz), Vector3(21.4, 0.42, 0.34), false)
		k.call("bx", "pf.trav.d",  Vector3(-49.25, 11.66, gz), Vector3(0.84, 0.56, 0.54), false)
		k.call("bx", "pf.trav.d",  Vector3(-28.75, 11.66, gz), Vector3(0.84, 0.56, 0.54), false)
		k.call("bx", "pf.basalt.d",Vector3(-49.38,  8.30, gz), Vector3(0.50, 6.18, 0.46), false)
		k.call("bx", "pf.basalt.d",Vector3(-28.62,  8.30, gz), Vector3(0.50, 6.18, 0.46), false)
	k.call("bx", "pf.basalt.d",  Vector3(-39.0, 12.98, -1.40), Vector3(22.8, 0.36, 25.20), true)
	k.call("bx", "pf.basalt.d",  Vector3(-39.0, 12.98, 11.60), Vector3(22.8, 0.36,  0.80), true)
	k.call("bx", "pf.poche",     Vector3(-39.0, 12.98, -1.39), Vector3(22.66, 0.32, 25.14), false)
	k.call("bx", "pf.poche",     Vector3(-39.0, 12.98, 11.60), Vector3(22.66, 0.32,  0.74), false)
	k.call("bx", "pf.roof.tile", Vector3(-39.0, 13.32, -1.40), Vector3(21.4, 0.28, 24.40), false)
	k.call("bx", "pf.roof.tile", Vector3(-39.0, 13.32, 11.60), Vector3(21.4, 0.28,  0.60), false)
	# Powerhouse tall riveted brick & iron flue stack rising above the west skyline!
	k.call("bx",  "pf.brick.d", Vector3(-43.6, 15.60, -2.0), Vector3(2.40, 5.20, 2.40), false)
	k.call("cyl", "pf.iron",    Vector3(-43.6, 19.20, -2.0), 0.72, 2.60, 14, false)

	# Exterior Xanadui Seal-Script Plaque & Twin Bolted Switchboard Mechanical Brass Analog Gauges + Seal-Script Nameplate (ZERO ASCII in 3D!)
	Parts.xanadu_sign(z, Vector3(-27.54, 9.65, 0.0), Vector3(0, 90, 0), "OIL_DYNAMO", "15_PCT_LICENCE", lmask, Color(0.14, 0.20, 0.26), 2.80, 0.80)
	k.call("bx", "pf.iron", Vector3(-34.35, 7.66, 2.82), Vector3(1.58, 0.86, 0.16), false)   # solid bolted switchboard gauge hood!
	Parts.num_dial(z, Vector3(-34.74, 7.82, 2.91), Vector3(0, 0, 0), "115", lmask, Color(0.92, 0.24, 0.16), 0.78)
	Parts.num_dial(z, Vector3(-33.96, 7.82, 2.91), Vector3(0, 0, 0), "15%", lmask, Color(0.16, 0.62, 0.78), 0.78)
	Parts.xanadu_sign(z, Vector3(-34.35, 7.40, 2.91), Vector3(0, 0, 0), "LAMP_GRID", "OIL_LICENCE", lmask, Color(0.14, 0.22, 0.28), 1.36, 0.28)

	# ---- 3. HERO ENGINE: 15% SULTAN OIL-LICENCE DYNAMO, SPINNING FLYWHEEL & KNIFE-SWITCH!
	var dyn_rig := Parts.oil_dynamo_engine(k, z, Vector3(-39.0, 5.20, 0.0), lmask, mats_ref)
	# Brass-capped riveted iron safety guardrail around the spinning 3.2 m flywheel bed!
	for rgx: float in [-43.2, -39.2, -35.8]:
		k.call("cyl", "pf.iron",  Vector3(rgx, 5.74, 2.65), 0.05, 1.08, 8, false)
		k.call("cyl", "pf.brass", Vector3(rgx, 6.30, 2.65), 0.07, 0.08, 8, false)
	k.call("bx", "pf.brass", Vector3(-39.5, 6.22, 2.65), Vector3(7.45, 0.06, 0.06), false)
	# 15% Oil-Licence Fuel Flowmeter Brass Stand [E] fed by horizontal copper pipe from north oil tank yard!
	k.call("bx",  "pf.basalt.d", Vector3(-42.8, 5.72, -6.2), Vector3(1.10, 1.04, 0.90), true)
	k.call("cyl", "pf.brass",    Vector3(-42.8, 6.56, -6.2), 0.24, 0.64, 14, false)
	k.call("cyl", "pf.glow.fire",Vector3(-42.8, 6.56, -6.2), 0.14, 0.42, 12, false)
	k.call("bx",  "pf.copper",   Vector3(-42.8, 6.20, -10.2), Vector3(0.18, 0.18, 7.80), false)
	# Operator timber duckboard mat, engineers' tool workbench, copper cable coils & Qiblai oil drums enriching the hall!
	k.call("bx", "pf.oak", Vector3(-39.2, 5.216, 4.4), Vector3(9.4, 0.032, 1.85), false)
	Parts.writing_desk(k, Vector3(-33.5, 5.20, -9.8), 2.40)
	Parts.writing_desk(k, Vector3(-41.8, 5.20,  8.6), 2.60)
	k.call("cyl", "pf.brass",  Vector3(-42.4, 6.18, 8.6), 0.14, 0.34, 10, false)   # brass oil-can!
	k.call("bx",  "pf.iron",   Vector3(-41.2, 6.06, 8.6), Vector3(0.76, 0.06, 0.12), false) # iron spanner!
	for sp_x: float in [-46.8, -45.2]:
		k.call("cyl", "pf.copper", Vector3(sp_x, 5.72, 8.2), 0.48, 1.04, 12, true)
		k.call("cyl", "pf.walnut", Vector3(sp_x, 6.28, 8.2), 0.56, 0.08, 12, false)
	for odf: float in [-37.6, -36.4]:
		k.call("cyl", "pf.engine", Vector3(odf, 5.72, 9.4), 0.38, 1.04, 12, true)
		k.call("cyl", "pf.brass",  Vector3(odf, 6.02, 9.4), 0.40, 0.06, 12, false)
	Parts.stacked_barrels_and_crates(k, Vector3(-46.8, 5.20, -10.4), "pf.copper")
	z.set_meta("dynamo_rig", dyn_rig)

	# ---- 4. Qiblai Fuel-Oil Cistern Yard (X[-50..-28], Z[-22..-14], y = +5.20 m!)
	k.call("wall", "pf.brick", Vector3(-50.0, 5.20, -22.0), Vector3(-50.0, 5.20, -14.0), 4.20, 0.65, [])
	k.call("wall", "pf.brick", Vector3(-50.0, 5.20, -22.0), Vector3(-36.0, 5.20, -22.0), 4.20, 0.65, [])
	# Wide 4-riser ramp/step up +5.20 -> +5.80 m from oil_tank_yard into livestock_assay_yard (x = -32.0, z = -22.0!)
	k.call("stair_flight", "pf.basalt", Vector3(-32.0, 5.20, -20.4), Vector3(-32.0, 5.80, -22.18), 3.60, 4)
	# Riveted cylindrical vertical Qiblai fuel-oil settling tank (vertical cyl!) & stacked oil drums
	k.call("cyl", "pf.engine", Vector3(-45.5, 7.10, -18.0), 2.20, 3.80, 18, true)
	k.call("cyl", "pf.brass",  Vector3(-45.5, 9.06, -18.0), 2.30, 0.16, 18, true)
	k.call("cyl", "pf.copper", Vector3(-45.5, 6.10, -18.0), 2.28, 0.14, 18, true)
	for di in 4:
		k.call("cyl", "pf.engine", Vector3(-39.5 + float(di) * 1.15, 5.72, -19.8), 0.36, 1.04, 12, true)

	# ---- 5. Artisans', Lamp-Tenders' & Acrobats' Backstage Workshop (X[-50..-30], Z[+12..+20], y = +5.20 m!)
	k.call("wall", "pf.trav.d", Vector3(-50.0, 5.20, 12.0), Vector3(-50.0, 5.20, 20.0), 4.20, 0.65, [])
	k.call("wall", "pf.trav.d", Vector3(-50.0, 5.20, 20.0), Vector3(-30.0, 5.20, 20.0), 4.20, 0.65, [
		{"u": 12.0, "w": 2.8, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},  # to west_seawall_stair!
	])
	k.call("wall", "pf.trav.d", Vector3(-30.0, 5.20, 12.0), Vector3(-30.0, 5.20, 20.0), 4.20, 0.60, [
		{"u": 3.0, "w": 3.6, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},   # to roast_tavern_court!
	])
	# Timber workshop roof sheltering spare electric globes & painted silk awnings flush with Roast-Pit pergola!
	k.call("bx", "pf.cedar",     Vector3(-40.0, 9.56, 16.0), Vector3(20.4, 0.32, 8.6), true)
	k.call("bx", "pf.roof.tile", Vector3(-40.0, 9.86, 16.0), Vector3(19.6, 0.26, 7.8), false)
	# Lamp-Tenders' Glass Globe Workbench [E], Acrobats' Painted Hoops, Spare Striped Awning Bolts & Repair Trestles!
	Parts.writing_desk(k, Vector3(-45.8, 5.20, 15.8), 3.40)
	for gi in 4:
		k.call("cyl", "pf.glow.lamp", Vector3(-47.0 + float(gi) * 0.78, 6.24, 15.8), 0.14, 0.28, 12, false)
	Parts.stacked_barrels_and_crates(k, Vector3(-33.4, 5.20, 17.6), "pf.awning.saf")
	# Acrobats' leaning painted balance ring & spare crimson lacquer boat-plank trestle
	var hoop := MeshInstance3D.new()
	var htm := TorusMesh.new(); htm.inner_radius = 0.76; htm.outer_radius = 0.86; htm.rings = 22
	hoop.mesh = htm; hoop.position = Vector3(-48.8, 6.12, 13.8); hoop.rotation = Vector3(0, 0.4, 0.2)
	hoop.layers = lmask; hoop.material_override = mats_ref.call("mat", "pf.gilt") as Material
	z.add_child(hoop)

	# ---- 6. Roaring Amber Oil-Firebox & Crackling Blue Commutator Lights (3 lights within budget!)
	Parts.hanging_lamp(z, Vector3(-38.5, 10.6, -4.5), 12.75, "pf.glow.lamp", "electric")
	Parts.hanging_lamp(z, Vector3(-38.5, 10.6,  5.5), 12.75, "pf.glow.lamp", "electric")
	z.call("lamp", Vector3(-43.6, 8.6, 2.2), Color(1.00, 0.68, 0.32), 12.0, 28.0, true)
	var arc_l: OmniLight3D = z.call("lamp", Vector3(-36.4, 8.0, -2.4), Color(0.58, 0.88, 1.00), 6.0, 22.0, false)   # over the commutator, clear of the switchboard face
	z.call("lamp", Vector3(-40.0, 8.2, 15.8), Color(1.00, 0.78, 0.42), 4.8, 16.0, true)
	z.set_meta("dynamo_arc_light", arc_l)

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "oil_flowmeter", Vector3(-42.2, 6.5, -6.2), "Read the 15% Sultan Oil-Licence Fuel Flowmeter", func() -> void:
		host.call("note", "oil_flowmeter")
	)
	z.call("u", "dynamo_knife_switch", Vector3(-34.2, 6.6, 3.0), "Throw the Main Fairground Lamp Copper Knife-Switch", func() -> void:
		host.call("action_toggle_dynamo_lamps")
	)
	z.call("u", "artisan_workbench", Vector3(-45.2, 6.4, 15.8), "Inspect the Lamp-Tenders' & Acrobats' Workbench", func() -> void:
		host.call("note", "artisan_workbench")
	)
