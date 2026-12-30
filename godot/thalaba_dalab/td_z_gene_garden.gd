extends RefCounted
## ZONE V: gene_garden — Heated Godshearth Thermosynthetic Gene-Garden,
## Hearthseed Drying Shed & Caldera Flora Potting Alcove.
## Stretched oiled cultured-hide solar roof over king-post timber trusses,
## seamless wall-to-wall glowing emerald mineral rill spanned by curved living root-arch bower,
## smooth caldera canopies, and non-overlapping copper thermal flue manifold!

const Parts := preload("res://thalaba_dalab/td_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. Elevated Garden Floor Slabs & Wall-to-Wall Steaming Mineral Rill (ZERO left-wall sliver!)
	k.call("bx", "td.shumar",     Vector3(10.0, -0.18, 12.6), Vector3(23.6, 0.40,  9.10), true)
	k.call("bx", "td.shumar",     Vector3(10.0, -0.18, 30.4), Vector3(23.6, 0.40, 15.10), true)
	k.call("bx", "td.andesite.d", Vector3(19.0, -0.18, 20.0), Vector3( 5.8, 0.40,  5.66), true)
	# Wall-to-wall solid rill basin extending cleanly into west (-2.1) & east (+16.1) wall thicknesses!
	k.call("bx", "td.andesite.d", Vector3(7.0, -0.52, 20.0), Vector3(18.4, 0.24, 5.90), true)
	k.call("bx", "td.water.rill", Vector3(7.0, -0.14, 20.0), Vector3(18.2, 0.42, 5.66), false)
	k.call("bx", "td.andesite",   Vector3(7.0,  0.015, 8.0), Vector3(2.40, 0.03, 0.90), true)

	# ---- 2. Outer Cyclopean Stone Walls & Pleached Timber Arches
	k.call("wall", "td.shumar", Vector3(-2.0, 0.0, 8.0), Vector3(22.0, 0.0, 8.0), 5.40, 0.60, [
		{"u": 9.0, "w": 2.00, "y": -0.02, "h": 2.52, "orders": 1, "head": "point", "n": 36, "even": true},
	])
	k.call("wall", "td.shumar", Vector3(-2.0, 0.0, 8.0), Vector3(-2.0, 0.0, 38.0), 5.40, 0.60, [
		{"u": 18.0, "w": 1.80, "y": -0.02, "h": 2.50, "orders": 1, "head": "flat"},
	])
	k.call("bx", "td.shumar", Vector3(-3.0, 1.50, 24.65), Vector3(2.10, 3.00, 0.36), true)
	k.call("bx", "td.shumar", Vector3(-3.0, 1.50, 27.35), Vector3(2.10, 3.00, 0.36), true)
	k.call("bx", "td.cedar",  Vector3(-3.0, 3.12, 26.00), Vector3(2.20, 0.28, 3.05), true)
	k.call("wall", "td.shumar", Vector3(-2.0, 0.0, 38.0), Vector3(22.0, 0.0, 38.0), 4.80, 0.60, [
		{"u":  6.0, "w": 3.40, "y": 1.80, "h": 1.80, "orders": 1, "head": "flat"},
		{"u": 14.0, "w": 3.40, "y": 1.80, "h": 1.80, "orders": 1, "head": "flat"},
	])
	for wx: float in [4.0, 12.0]:
		k.call("bx", "td.hide.roof", Vector3(wx, 2.70, 38.0), Vector3(3.30, 1.72, 0.05), false)
		for mi in 3:
			k.call("bx", "td.cedar", Vector3(wx - 1.05 + float(mi) * 1.05, 2.70, 38.0), Vector3(0.08, 1.76, 0.14), false)
	k.call("wall", "td.shumar", Vector3(22.0, 0.0, 8.0), Vector3(22.0, 0.0, 38.0), 5.00, 0.60, [])

	k.call("wall", "td.adobe", Vector3(16.0, 0.0, 8.4), Vector3(16.0, 0.0, 31.8), 5.00, 0.42, [
		{"u": 4.1, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "point", "n": 36, "even": true},
	])
	k.call("wall", "td.adobe", Vector3(-1.6, 0.0, 32.0), Vector3(21.6, 0.0, 32.0), 4.80, 0.42, [
		{"u":  8.6, "w": 2.40, "y": -0.02, "h": 2.52, "orders": 1, "head": "point", "n": 36, "even": true},
		{"u": 20.6, "w": 1.60, "y": -0.02, "h": 2.42, "orders": 1, "head": "flat"},
	])

	# ---- 3. Stretched Oiled Cultured-Hide Solar Roof on Continuous King-Post Timber Trusses
	k.call("bx", "td.beam", Vector3(7.00, 7.26, 20.0), Vector3(0.36, 0.36, 23.6), false)
	for rz: float in [11.0, 15.5, 20.0, 24.5, 29.0]:
		k.call("bx", "td.andesite", Vector3(-1.45, 2.65, rz), Vector3(0.65, 5.30, 0.65), true)
		k.call("bx", "td.andesite", Vector3(15.45, 2.65, rz), Vector3(0.65, 5.30, 0.65), true)
		k.call("bx", "td.beam",     Vector3( 7.00, 5.48, rz), Vector3(17.4, 0.34, 0.30), false)
		k.call("bx", "td.beam",     Vector3( 7.00, 6.40, rz), Vector3(0.28, 1.54, 0.26), false)
		k.call("bx", "td.beam",     Vector3( 2.80, 6.40, rz), Vector3(0.22, 1.54, 0.22), false)
		k.call("bx", "td.beam",     Vector3(11.20, 6.40, rz), Vector3(0.22, 1.54, 0.22), false)
		k.call("bx", "td.beam",     Vector3( 7.00, 7.20, rz), Vector3(16.6, 0.26, 0.24), false)
		k.call("bx", "td.copper",   Vector3( 7.00, 5.48, rz), Vector3(0.46, 0.40, 0.36), false)
	k.call("bx", "td.beam", Vector3(-1.72, 6.46, 20.0), Vector3(0.62, 2.08, 24.2), true)
	k.call("bx", "td.beam", Vector3(15.88, 6.26, 20.0), Vector3(0.62, 2.48, 24.2), true)
	k.call("bx", "td.beam", Vector3( 7.00, 6.46,  8.05), Vector3(18.0, 2.08, 0.50), true)
	k.call("bx", "td.beam", Vector3( 7.00, 6.41, 31.92), Vector3(18.0, 2.18, 0.46), true)
	k.call("bx", "td.hide.roof", Vector3(7.0, 7.58, 20.0), Vector3(18.8, 0.16, 24.8), true)
	k.call("bx", "td.cedar",     Vector3(19.0, 4.98, 20.0), Vector3(6.4, 0.24, 24.4), true)
	k.call("bx", "td.shumar.d",  Vector3(19.0, 5.32, 20.0), Vector3(6.8, 0.36, 24.8), true)
	k.call("bx", "td.cedar",     Vector3(10.0, 4.78, 35.0), Vector3(24.4, 0.24, 6.4), true)
	k.call("bx", "td.shumar.d",  Vector3(10.0, 5.12, 35.0), Vector3(24.8, 0.36, 6.8), true)

	# ---- 4. Curved Living Pleached Root-Arch Footbridge & Full-Span Rill Curbs + Mineral Boulders!
	Parts.root_arch_bridge(k, 7.0, 0.02, 20.0, 5.6, 2.8)
	# Curbs extend flush into both west (-1.75) & east (+15.75) walls — ZERO edge gap!
	k.call("bx", "td.andesite", Vector3( 1.90, 0.14, 17.08), Vector3(7.40, 0.26, 0.30), false)
	k.call("bx", "td.andesite", Vector3( 1.90, 0.14, 22.92), Vector3(7.40, 0.26, 0.30), false)
	k.call("bx", "td.andesite", Vector3(12.10, 0.14, 17.08), Vector3(7.40, 0.26, 0.30), false)
	k.call("bx", "td.andesite", Vector3(12.10, 0.14, 22.92), Vector3(7.40, 0.26, 0.30), false)
	# Sculpted mossy mineral rocks & copper geothermal steam risers in the steaming rill
	for rx: float in [0.4, 3.2, 10.8, 13.6]:
		var rz := 19.3 if int(rx) % 2 == 0 else 20.7
		k.call("cyl", "td.andesite.d", Vector3(rx, -0.02, rz), 0.56, 0.42, 10, false)
		k.call("cyl", "td.leaf",       Vector3(rx,  0.22, rz), 0.44, 0.14, 10, false)
		k.call("cyl", "td.copper.w",   Vector3(rx,  0.48, 17.08 if rx < 7.0 else 22.92), 0.08, 0.62, 8, false)

	# ---- 5. Four Heated Masonry Godshearth Caldera Nursery Beds (smooth organic saplings!)
	var beds := [
		Vector3( 2.2, 0.02, 13.0), Vector3(11.8, 0.02, 13.0),
		Vector3( 2.2, 0.02, 26.8), Vector3(11.8, 0.02, 26.8),
	]
	for bp: Vector3 in beds:
		k.call("bx", "td.shumar.d", bp + Vector3(0, 0.36, 0), Vector3(4.80, 0.72, 3.60), true)
		k.call("bx", "td.soil",     bp + Vector3(0, 0.75, 0), Vector3(4.20, 0.08, 3.00), false)
		k.call("bx", "td.iron",     bp + Vector3(0, 0.34, 1.83), Vector3(1.10, 0.38, 0.06), false)
		k.call("bx", "td.ember",    bp + Vector3(0, 0.34, 1.80), Vector3(0.86, 0.24, 0.04), false)
		Parts.hearth_sapling(k, bp + Vector3(-1.15, 0.78, -0.35), 1.08, true)
		Parts.hearth_sapling(k, bp + Vector3( 1.15, 0.78,  0.30), 0.92, true)
	# Grounded Copper Thermal Flue Manifold & Full-Height Anchored Exhaust Stack (x = 4.8, z = 15.2) [E]
	k.call("bx",  "td.andesite.d", Vector3(4.80, 0.42, 15.20), Vector3(0.96, 0.80, 0.86), true)
	k.call("cyl", "td.copper",     Vector3(4.80, 1.10, 15.20), 0.22, 0.62, 12, false)
	# Full-height bolted flue riser anchored cleanly onto basalt plinth (y=0.82) all the way up into the z=15.5 roof beam (y=5.48)!
	k.call("cyl", "td.copper",     Vector3(4.80, 0.88, 15.46), 0.16, 0.12, 12, false)  # base floor flange on plinth!
	k.call("cyl", "td.copper.w",   Vector3(4.80, 3.16, 15.46), 0.10, 4.56, 12, false)  # continuous 0.88 -> 5.44 into overhead beam!
	k.call("cyl", "td.copper",     Vector3(4.80, 5.36, 15.46), 0.18, 0.16, 12, false)  # ceiling collar flange into z=15.5 tie-beam!
	k.call("bx",  "td.copper",     Vector3(4.80, 1.24, 15.33), Vector3(0.14, 0.14, 0.28), false)  # connecting elbow to boiler drum!
	k.call("bx",  "td.bronze",     Vector3(5.06, 1.16, 15.20), Vector3(0.52, 0.07, 0.07), false)  # side spindle
	# Open sculpted 8-segment circular gilt-bronze valve handwheel with hub & crossed spokes!
	k.call("bx",  "td.copper",     Vector3(5.34, 1.16, 15.20), Vector3(0.11, 0.12, 0.12), false)  # center hub
	for wi in 8:
		var wa := float(wi) * TAU / 8.0
		k.call("bx", "td.gilt", Vector3(5.35, 1.16 + cos(wa) * 0.27, 15.20 + sin(wa) * 0.27), Vector3(0.06, 0.13, 0.13), false)
	k.call("bx",  "td.bronze.d",   Vector3(5.35, 1.16, 15.20), Vector3(0.045, 0.50, 0.045), false)
	k.call("bx",  "td.bronze.d",   Vector3(5.35, 1.16, 15.20), Vector3(0.045, 0.045, 0.50), false)
	k.call("bx",  "td.ember",      Vector3(4.80, 0.46, 15.65), Vector3(0.46, 0.28, 0.06), false)

	# ---- 6. Hearthseed Drying Shed (x in [16, 22], z in [8, 32])
	for dz: float in [12.5, 16.5, 24.5, 28.5]:
		k.call("bx", "td.beam",  Vector3(20.6, 1.25, dz), Vector3(1.30, 2.50, 2.60), true)
		k.call("bx", "td.cedar", Vector3(20.6, 0.85, dz), Vector3(1.22, 0.08, 2.48), false)
		k.call("bx", "td.cedar", Vector3(20.6, 1.65, dz), Vector3(1.22, 0.08, 2.48), false)
		for pi in 4:
			var pz := dz - 0.84 + float(pi) * 0.56
			k.call("cyl", "td.leaf.ember", Vector3(20.4, 1.02, pz), 0.12, 0.26, 8, false)
			k.call("bx",  "td.wax",        Vector3(20.4, 1.78, pz), Vector3(0.32, 0.18, 0.26), false)

	# ---- 7. Caldera Flora Potting Alcove (x in [-2, 22], z in [32, 38])
	k.call("bx", "td.trav", Vector3(7.0, 0.88, 36.2), Vector3(6.20, 0.12, 1.15), true)
	for lx: float in [4.2, 7.0, 9.8]:
		k.call("bx", "td.beam", Vector3(lx, 0.44, 36.2), Vector3(0.14, 0.84, 0.90), false)
	k.call("bx", "td.cloth.ochre", Vector3(7.0, 0.96, 36.2), Vector3(1.20, 0.04, 0.72), false)
	k.call("bx", "td.shumar.d",    Vector3(14.5, 0.44, 35.6), Vector3(2.20, 0.86, 2.10), true)
	k.call("bx", "td.soil",        Vector3(14.5, 0.90, 35.6), Vector3(1.80, 0.08, 1.70), false)
	Parts.hearth_sapling(k, Vector3(14.5, 0.92, 35.6), 0.78, true)

	# ---- 8. Warm Golden Hide-Filtered Daylight + Glowing Emerald Mineral Rill Mist!
	z.call("lamp", Vector3( 7.0, 6.2, 14.0), Color(1.00, 0.82, 0.48), 3.0, 17.5, false)
	z.call("lamp", Vector3( 7.0, 6.2, 26.0), Color(1.00, 0.82, 0.48), 3.0, 17.5, false)
	z.call("lamp", Vector3( 4.0, 1.4, 20.0), Color(0.24, 0.88, 0.50), 2.6, 12.5, false)
	z.call("lamp", Vector3(11.0, 1.4, 20.0), Color(0.24, 0.88, 0.50), 2.6, 12.5, false)
	z.call("lamp", Vector3(19.0, 3.6, 20.0), Color(1.00, 0.70, 0.34), 2.4, 13.0, false)
	z.call("lamp", Vector3( 7.0, 3.6, 35.0), Color(1.00, 0.74, 0.38), 2.2, 12.0, false)

	# ---- 9. Interactive Prompts
	z.call("u", "root_bridge", Vector3(7.0, 1.4, 20.0), "Pause on the Living Pleached Root-Arch Bridge", func() -> void:
		host.call("note", "root_bridge")
	)
	z.call("u", "flue_damper", Vector3(4.8, 1.3, 16.0), "Adjust Heated Bed Thermal Flue Damper (22 °C ↔ 44 °C)", func() -> void:
		host.call("action_flue_damper")
	)
	z.call("u", "hearthseed_rack", Vector3(19.5, 1.3, 16.5), "Collect Dried Hearthseed Pod from Drying Rack", func() -> void:
		host.call("action_take_hearthseed")
	)
	z.call("u", "botanist_bench", Vector3(7.0, 1.3, 35.2), "Examine Grōv-Kāmp caldera botanical sketches", func() -> void:
		host.call("note", "botanist_bench")
	)
