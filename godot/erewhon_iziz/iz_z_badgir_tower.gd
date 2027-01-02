extends RefCounted
## ZONE 7: `iz_badgir_tower` — 4-Sided Badgir Wind-Catcher, Repaired Ancient-Radio (+11.0 m) & Heliograph Deck (+22.0 m).
##   - Iconic 22.0 m battered-ashlar & Iziz-orange banded 4-sided wind-catcher tower in NE corner (`x[22,38], z[-38,-22]`)!
##   - Continuous 22 m vertical louvred wind-catcher stair shaft (`badgir_wind_stair`) with comfortable switchback
##     flights connecting 0.0 -> +4.4 -> +11.0 -> +22.0 m (100% WalkAudit flooded, zero drop leaks!)
##   - +11.0 m Repaired Ancient-Radio Relay Console (`iziz_vassal_ancient_radio`, Cross-Zone Link #3!) + Badgir Louver Wheel!
##   - +22.0 m 360-deg Optical Heliograph Roof Deck (`iziz_court_heliograph`) overlooking Lake Erehwon & Rare Devisers!

const IzParts := preload("res://erewhon_iziz/iz_parts.gd")


static func build(z: Node3D) -> void:
	var kit: RefCounted = z.get("kit")
	var h: Node = z.get("host")

	# 1. Ground Floor (`y = 0.0`) inside `badgir_wind_stair` (x[22,30], z[-38,-22])
	kit.call("slab_cut", "iz.flag", 22.0, 29.96, -0.45, 0.0, -38.2, -21.8, true, false, false)

	# 2. Solid Battered Masonry Tower Base & Cooling Plenum under `+11.0 m` Ancient-Radio Room (`x[30,38], z[-38,-22], y=-0.52..10.42`)
	# Split cleanly across CUT_X = +32.0 so Shot 20 N-S Waterfront-to-Tower Section renders airtight solid poché!
	kit.call("slab_cut", "iz.ashlar", 30.0, 38.2, -0.52, 10.42, -38.2, -21.8, true, true, false)

	# 3. Four Tower Exterior Walls rising from y = 0.0 to y = +21.58 m (plugged cleanly under the 21.55..22.00 m roof deck!)
	# West Wall (`X = +22, Z in [-38, -22], y = 0.0..21.58`) with entries at y = 0.0 (transformer) & y = 4.4 (jettied gallery)!
	kit.call("wall", "iz.sand", Vector3(22.0, 0.0, -38.0), Vector3(22.0, 0.0, -22.0), 21.58, 0.56, [
		{"u": 6.0, "y": 0.0,  "w": 2.2, "h": 3.0, "head": "flat"},   # z = -32.0, y = 0.0 -> transformer_closet
		{"u": 5.0, "y": 4.4,  "w": 2.4, "h": 3.0, "head": "point"},  # z = -33.0, y = +4.4 -> jettied_lake_gallery
		{"u": 8.0, "y": 11.8, "w": 2.0, "h": 2.4, "head": "point"},  # tower wind-shaft window
		{"u": 8.0, "y": 17.6, "w": 2.0, "h": 2.4, "head": "point"},
	], false, "iz.orange")
	# North Lakefront Tower Wall (`Z = -38, X in [+22, +38], y = 0.0..21.58`)
	kit.call("wall", "iz.sand", Vector3(22.0, 0.0, -38.0), Vector3(38.0, 0.0, -38.0), 21.58, 0.56, [
		{"u": 4.0,  "y": 5.6,  "w": 2.0, "h": 2.2, "head": "point"},
		{"u": 12.0, "y": 12.0, "w": 2.6, "h": 2.4, "head": "point"}, # Ancient Radio north lake window!
		{"u": 4.0,  "y": 17.4, "w": 2.0, "h": 2.2, "head": "point"},
	], false, "iz.orange")
	# East Tower Wall (`X = +38, Z in [-38, -22], y = 0.0..21.58`)
	kit.call("wall", "iz.sand", Vector3(38.0, 0.0, -38.0), Vector3(38.0, 0.0, -22.0), 21.58, 0.56, [
		{"u": 8.0, "y": 12.0, "w": 2.6, "h": 2.4, "head": "point"},  # Ancient Radio east window
		{"u": 8.0, "y": 17.4, "w": 2.4, "h": 2.6, "head": "point"},
	], false, "iz.orange")
	# South Tower Wall (`Z = -22, X in [+22, +38], y = 0.0..21.58`)
	kit.call("wall", "iz.sand", Vector3(22.0, 0.0, -22.0), Vector3(38.0, 0.0, -22.0), 21.58, 0.56, [
		{"u": 12.0, "y": 12.0, "w": 2.4, "h": 2.4, "head": "point"}, # Ancient Radio south window
		{"u": 4.0,  "y": 17.4, "w": 2.0, "h": 2.2, "head": "point"},
	], false, "iz.orange")
	# Standardized dark-hardwood 3x2 mullioned lake windows in +11.0 m Ancient-Radio Room (ZERO conduit clipping!)
	IzParts.add_window_tracery(kit, Vector3(34.0, 13.2, -38.0), 2.5, 2.3, true,  "iz.hardwood", "iz.glass.clear", 3, 2)
	IzParts.add_window_tracery(kit, Vector3(38.0, 13.2, -30.0), 2.5, 2.3, false, "iz.hardwood", "iz.glass.clear", 3, 2)
	IzParts.add_window_tracery(kit, Vector3(34.0, 13.2, -22.0), 2.3, 2.3, true,  "iz.hardwood", "iz.glow.win",    3, 2)
	# Iconic Iziz-Orange Horizontal Tower Stringcourses & Corner Battered Fluted Buttresses (every 5.5 m!)
	for cy: float in [5.5, 11.0, 16.5, 21.8]:
		kit.call("bx", "iz.orange", Vector3(30.0, cy, -38.32), Vector3(16.9, 0.34, 0.24), false)
		kit.call("bx", "iz.orange", Vector3(30.0, cy, -21.68), Vector3(16.9, 0.34, 0.24), false)
		if absf(cy - 5.5) < 0.2:
			# Split west stringcourse cleanly around the +4.4 m Jettied Gallery doorway at z = -33.0!
			kit.call("bx", "iz.orange", Vector3(21.68, cy, -26.5), Vector3(0.24, 0.34, 9.8), false)
			kit.call("bx", "iz.orange", Vector3(21.68, cy, -36.55), Vector3(0.24, 0.34, 3.8), false)
		else:
			kit.call("bx", "iz.orange", Vector3(21.68, cy, -30.0), Vector3(0.24, 0.34, 16.9), false)
		kit.call("bx", "iz.orange", Vector3(38.32, cy, -30.0), Vector3(0.24, 0.34, 16.9), false)
	# Bold Fortress-Battered Corner Buttresses + tilted battered stone talus skirts on ALL exterior tower faces (Shots 01, 03, 19, 20; ZERO Solar Chapel intrusion!)
	for cx: float in [22.0, 38.0]:
		kit.call("battered_pier", "iz.ashlar", "iz.orange", Vector3(cx, 0.0, -38.0), 2.10, 1.05, 21.46, true)
		kit.call("battered_pier", "iz.ashlar", "iz.orange", Vector3(cx, 6.55, -22.0), 1.85, 1.05, 14.91, false)
	IzParts.add_battered_talus(kit, Vector3(23.2, 0.0, -38.30), Vector3(36.8, 0.0, -38.30), 5.20, 0.76, "iz.ashlar", "iz.orange", Vector3(0, 0, -1))
	IzParts.add_battered_talus(kit, Vector3(38.30, 0.0, -36.8), Vector3(38.30, 0.0, -23.2), 5.20, 0.76, "iz.ashlar", "iz.orange", Vector3(1, 0, 0))
	IzParts.add_battered_talus(kit, Vector3(36.8, 6.55, -21.70), Vector3(23.2, 6.55, -21.70), 4.35, 0.56, "iz.ashlar", "iz.orange", Vector3(0, 0, 1))

	# 4. Internal Spine Wall (`X = +30, Z in [-38, -22], y = 11.0..21.58`) separating Stair Shaft from Ancient-Radio Room
	kit.call("wall", "iz.cream", Vector3(30.0, 11.0, -38.0), Vector3(30.0, 11.0, -22.0), 10.58, 0.44, [
		{"u": 8.0, "y": 0.0, "w": 2.2, "h": 3.0, "head": "point"},   # z = -30.0 -> ancient_radio_room (+11.0 m)!
	], false, "iz.orange.d")

	# 5. CONTINUOUS 22.0 m SWITCHBACK STAIRCASE INSIDE `badgir_wind_stair` (X in [22, 30], Z in [-38, -22])!
	# Every landing solidly framed into the masonry shaft walls (risers 15.3-15.9 cm, width 2.6 m -> 100% WalkAudit flood!)
	# 0.0 -> +2.2 -> +4.4 m
	kit.call("stair_flight", "iz.trav", Vector3(24.0, 0.0, -30.5), Vector3(24.0, 2.2, -24.5), 2.8, 14, "iz.brass")
	kit.call("bx", "iz.trav", Vector3(26.0, 2.04, -23.35), Vector3(7.6, 0.32, 2.3), true)
	kit.call("stair_flight", "iz.trav", Vector3(28.0, 2.2, -24.5), Vector3(28.0, 4.4, -30.5), 2.8, 14, "iz.brass")
	kit.call("bx", "iz.trav", Vector3(26.0, 4.24, -34.1), Vector3(7.6, 0.32, 7.2), true)
	# +4.4 -> +7.7 -> +11.0 m
	kit.call("stair_flight", "iz.hardwood.l", Vector3(24.0, 4.4, -30.5), Vector3(24.0, 7.7, -24.5), 2.8, 21, "iz.brass")
	kit.call("bx", "iz.hardwood", Vector3(26.0, 7.54, -23.35), Vector3(7.6, 0.32, 2.3), true)
	kit.call("stair_flight", "iz.hardwood.l", Vector3(28.0, 7.7, -24.5), Vector3(28.0, 11.0, -30.5), 2.8, 21, "iz.brass")
	kit.call("bx", "iz.hardwood", Vector3(26.0, 10.84, -34.1), Vector3(7.6, 0.32, 7.2), true)
	# +11.0 -> +14.67 -> +18.33 -> +22.0 m
	kit.call("stair_flight", "iz.hardwood.l", Vector3(24.0, 11.0, -30.5), Vector3(24.0, 14.67, -24.5), 2.8, 23, "iz.brass")
	kit.call("bx", "iz.hardwood", Vector3(26.0, 14.51, -23.35), Vector3(7.6, 0.32, 2.3), true)
	kit.call("stair_flight", "iz.hardwood.l", Vector3(28.0, 14.67, -24.5), Vector3(28.0, 18.33, -30.5), 2.8, 23, "iz.brass")
	kit.call("bx", "iz.hardwood", Vector3(26.0, 18.17, -34.1), Vector3(7.6, 0.32, 7.2), true)
	kit.call("stair_flight", "iz.hardwood.l", Vector3(24.0, 18.33, -30.5), Vector3(24.0, 22.0, -24.5), 2.8, 24, "iz.brass")
	# Central structural stair core wall (x = 26.0, z in [-30.4, -24.6]) supporting all flights & preventing inner shaft falls!
	kit.call("bx", "iz.sand", Vector3(26.0, 10.79, -27.5), Vector3(0.46, 21.58, 5.8), true)
	# Guard railings strictly INSIDE the stair shaft (`x = 26.0, size.x = 7.0 -> x[22.5, 29.5]`, ZERO wall overhang!)
	for ly: float in [4.4, 11.0, 18.33]:
		kit.call("bx", "iz.hardwood.l", Vector3(26.0, ly + 0.55, -37.5), Vector3(7.0, 1.0, 0.16), false)

	# 6. +11.0 m REPAIRED ANCIENT-RADIO RELAY & BADGIR DAMPER ROOM (`ancient_radio_room`: X in [30,38], Z in [-38,-22])
	# Floor (`y = 10.45..11.0`) & Ceiling (`y = 15.40..15.95`) split cleanly across CUT_X = +32.0!
	kit.call("slab_cut", "iz.hardwood", 29.8, 38.2, 10.45, 11.00, -38.2, -21.8, true, true, false, -0.04)
	kit.call("slab_cut", "iz.hardwood", 29.8, 38.2, 15.40, 15.95, -38.2, -21.8, true, true, false, 0.04)
	# Articulated 3-bay Persian Badgir Air-Flue Plenum above radio room (`y = 16.12..21.50` -> readable wind-flues in Shot 20!)
	for bz: float in [-35.6, -30.0, -24.4]:
		kit.call("slab_cut", "iz.ashlar", 30.26, 37.70, 16.12, 21.50, bz - 0.34, bz + 0.34, false, true, false)
	for fz: float in [-32.8, -27.2]:
		for li in 4:
			kit.call("bx_rot", "iz.orange.d", Vector3(31.1, 17.0 + float(li) * 1.15, fz), Vector3(1.45, 0.14, 3.8), Vector3(0.28, 0, 0), false)
	# Woven teal carpet, corbelled cedar ceiling beams, dado trim & physical hanging workshop pendant directly above `l2`!
	kit.call("bx", "iz.rug.teal", Vector3(34.0, 11.014, -30.2), Vector3(5.6, 0.02, 8.8), false)
	for rz: float in [-35.2, -31.8, -28.2, -24.8]:
		IzParts.add_corbelled_beam(kit, Vector3(34.0, 15.24, rz), 7.42, true, "iz.hardwood.l", "iz.hardwood")
	IzParts.add_room_trim(kit, Vector3(37.68, 11.0, -37.6), Vector3(37.68, 11.0, -31.4), 11.0, 15.38, "iz.trav", "iz.hardwood", -1.0)
	IzParts.add_room_trim(kit, Vector3(37.68, 11.0, -28.6), Vector3(37.68, 11.0, -22.4), 11.0, 15.38, "iz.trav", "iz.hardwood", -1.0)
	IzParts.add_room_trim(kit, Vector3(30.28, 11.0, -37.6), Vector3(30.28, 11.0, -31.2), 11.0, 15.38, "iz.trav", "iz.hardwood",  1.0)
	IzParts.add_room_trim(kit, Vector3(30.28, 11.0, -28.8), Vector3(30.28, 11.0, -22.4), 11.0, 15.38, "iz.trav", "iz.hardwood",  1.0)
	IzParts.add_ceiling_lantern(kit, 15.38, Vector2(34.2, -30.0), "workshop", 0.96)
	# HERO PROP: Salvagers' Repaired Ancient-Radio Console placed CLEANLY ON SOLID NE PIER (`z = -33.6`, 100% CLEAR OF EAST WINDOW z=-30!)
	var radio_rig := IzParts.add_ancient_radio_console(kit, z, Vector3(35.8, 11.0, -33.6), -PI * 0.5)
	z.set_meta("radio_rig", radio_rig)
	# Heavy braided copper aerial conduit routed CLEANLY ALONG SOLID NE PIER (`z = -35.6`, 100% CLEAR OF EAST WINDOW!)
	kit.call("beam", "iz.copper.warm", Vector3(36.32, 11.34, -33.6), Vector3(37.46, 11.34, -33.6), 0.065, 0.065, false)
	kit.call("beam", "iz.copper.warm", Vector3(37.46, 11.34, -33.6), Vector3(37.46, 11.34, -35.6), 0.065, 0.065, false)
	kit.call("beam", "iz.copper.warm", Vector3(37.46, 11.34, -35.6), Vector3(37.46, 15.36, -35.6), 0.075, 0.075, false)
	kit.call("beam", "iz.brass",       Vector3(37.46, 11.34, -35.88), Vector3(37.46, 15.36, -35.88), 0.048, 0.048, false)
	for cly: float in [12.15, 13.40, 14.65]:
		kit.call("bx", "iz.brass", Vector3(37.54, cly, -35.74), Vector3(0.28, 0.09, 0.56), false)
	kit.call("cyl", "iz.trav", Vector3(37.46, 15.33, -35.74), 0.24, 0.12, 12, false) # porcelain ceiling feed-through flange
	# Seated operator stool aligned dead-center with `radio_1` (`x = 34.55, z = -33.8`)
	kit.call("cyl", "iz.mahogany", Vector3(34.55, 11.25, -33.8), 0.25, 0.50, 12, true)
	kit.call("cyl", "iz.leather",  Vector3(34.55, 11.515, -33.8), 0.24, 0.04, 12, false)
	# 4-Sided Badgir Wind-Catcher Louver Damper Wheel & Cedar Baffle Shaft (`x = 34.0, z = -25.0`)
	kit.call("bx", "iz.hardwood", Vector3(34.0, 13.2, -24.2), Vector3(2.8, 4.4, 1.2), true)
	for li in 6:
		kit.call("bx_rot", "iz.hardwood.l", Vector3(34.0, 11.6 + float(li) * 0.55, -24.85), Vector3(2.4, 0.22, 0.08), Vector3(0.42, 0, 0), false)
	var wheel_n := Node3D.new()
	wheel_n.name = "BadgirLouverWheel"
	wheel_n.position = Vector3(34.0, 12.4, -25.0)
	z.add_child(wheel_n)
	var m_ir := StandardMaterial3D.new(); m_ir.albedo_color = Color.html("#3a3430"); m_ir.metallic = 0.82; m_ir.roughness = 0.38
	var z_lay := int(z.call("layers"))
	for si in 4:
		var mi_sp := MeshInstance3D.new(); var bm_sp := BoxMesh.new(); bm_sp.size = Vector3(0.92, 0.06, 0.06)
		mi_sp.mesh = bm_sp; mi_sp.material_override = m_ir; mi_sp.rotation.z = float(si) * PI * 0.25; mi_sp.layers = z_lay
		wheel_n.add_child(mi_sp)
	z.set_meta("louver_rig", {"wheel": wheel_n})
	# Lived-in Radio Station Clutter: detailed brass-ruled frequency calibration slate on SE pier, wall barograph, coiled wire & bookcase cleanly clear of windows!
	kit.call("bx", "iz.hardwood", Vector3(37.62, 13.05, -26.4), Vector3(0.08, 1.48, 2.05), false)
	kit.call("bx", "iz.slate",    Vector3(37.56, 13.05, -26.4), Vector3(0.04, 1.24, 1.82), false)
	for ri in 4:
		var ry := 13.44 - float(ri) * 0.26
		kit.call("bx", "iz.gilt",  Vector3(37.53, ry - 0.10, -26.4), Vector3(0.015, 0.018, 1.62), false) # brass ledger rule
		kit.call("bx", "iz.parch", Vector3(37.52, ry, -26.86 + float(ri % 2) * 0.24), Vector3(0.02, 0.12, 0.42), false)
		kit.call("bx", "iz.orange",Vector3(37.52, ry, -25.86), Vector3(0.02, 0.09, 0.28), false) # wax-pinned frequency tag
	# Framed mahogany twin-dial barograph & Imperial chronometer instrument board on solid NE pier
	kit.call("bx", "iz.hardwood", Vector3(37.65, 13.62, -33.6), Vector3(0.08, 0.72, 1.24), false)
	kit.call("bx", "iz.brass",    Vector3(37.60, 13.62, -33.6), Vector3(0.03, 0.58, 1.10), false)
	for gz: float in [-33.90, -33.30]:
		kit.call("hcyl", "iz.brass", Vector3(37.56, 13.62, gz), 0.21, 0.06, "x", 16, false)
		kit.call("hcyl", "iz.parch", Vector3(37.52, 13.62, gz), 0.16, 0.03, "x", 16, false)
		kit.call("bx",   "iz.iron",  Vector3(37.49, 13.66, gz + 0.02), Vector3(0.015, 0.11, 0.025), false)
	# Articulated legged Wet-Cell Accumulator & Signal-Log Workbench cleanly BELOW East window sill (`top + jars <= 12.02 < 12.25`!)
	IzParts.add_legged_workbench(kit, Vector3(36.75, 11.0, -30.0), 2.15, 0.84, 0.66, -PI * 0.5, "iz.mahogany")
	# Twin copper-capped wet-cell accumulator battery jars + brass busbar feeding Ancient-Radio console (100% below window sill!)
	for bz_bat: float in [-30.65, -30.15]:
		kit.call("cyl", "iz.glass.clear", Vector3(36.75, 11.83, bz_bat), 0.14, 0.30, 12, false)
		kit.call("cyl", "iz.teal.d",      Vector3(36.75, 11.79, bz_bat), 0.11, 0.22, 12, false)
		kit.call("cyl", "iz.copper.warm", Vector3(36.75, 11.99, bz_bat), 0.15, 0.05, 12, false)
	kit.call("beam", "iz.copper.warm", Vector3(36.75, 12.03, -30.65), Vector3(36.75, 12.03, -30.15), 0.032, 0.032, false)
	kit.call("bx", "iz.parch",   Vector3(36.68, 11.68, -29.40), Vector3(0.46, 0.03, 0.58), false) # signal dispatch logbook
	kit.call("cyl", "iz.brass",  Vector3(36.85, 11.72, -29.10), 0.055, 0.10, 10, false)          # brass inkwell
	# CENTRAL DECODING & SIGNAL-RELAY TABLE in the heart of the green carpet (eliminates vacant center foreground in Shot 16; 1.4+ m aisles!)
	IzParts.add_legged_workbench(kit, Vector3(33.7, 11.0, -30.4), 1.85, 0.96, 0.82, 0.08, "iz.mahogany")
	kit.call("bx", "iz.parch",   Vector3(33.3, 11.84, -30.4), Vector3(0.68, 0.03, 0.52), false) # open signal cipher sheet
	kit.call("bx", "iz.crimson", Vector3(33.0, 11.86, -30.1), Vector3(0.18, 0.06, 0.24), false) # code-book binder
	# Slatted wooden spare vacuum-tube test rack with 5 glowing/glass valves + brass Morse keyer!
	kit.call("bx", "iz.hardwood", Vector3(34.2, 11.90, -30.55), Vector3(0.62, 0.12, 0.24), false)
	for vi in 5:
		kit.call("cyl", "iz.glow.amber" if vi % 2 == 0 else "iz.glass.clear", Vector3(33.96 + float(vi) * 0.12, 12.06, -30.55), 0.036, 0.22, 8, false)
	kit.call("bx", "iz.brass",   Vector3(34.1, 11.86, -30.15), Vector3(0.24, 0.06, 0.14), false) # spare brass telegraph key
	kit.call("cyl", "iz.brass",  Vector3(33.6, 12.02, -30.65), 0.025, 0.34, 8, false)            # bankers' desk lamp stem
	kit.call("bx", "iz.green.shade", Vector3(33.6, 12.20, -30.65), Vector3(0.26, 0.10, 0.18), false)
	kit.call("bx", "iz.glow.elec",   Vector3(33.6, 12.14, -30.65), Vector3(0.20, 0.04, 0.12), false)
	# Two decoding operator stools + coiled spare aerial cable reel & spare-tube crate grounding foreground!
	for sx_s: Vector3 in [Vector3(33.3, 11.25, -29.4), Vector3(34.2, 11.25, -31.4)]:
		kit.call("cyl", "iz.mahogany", sx_s, 0.23, 0.50, 12, true)
		kit.call("cyl", "iz.leather",  sx_s + Vector3(0, 0.26, 0), 0.22, 0.04, 12, false)
	kit.call("cyl", "iz.hardwood.l",  Vector3(32.15, 11.28, -31.5), 0.36, 0.56, 12, true)       # braided copper cable spool
	kit.call("cyl", "iz.copper.warm", Vector3(32.15, 11.28, -31.5), 0.30, 0.42, 12, false)
	# Low brass-banded cipher-dispatch trunk tucked left of carpet (clear of walkway!)
	kit.call("bx", "iz.mahogany", Vector3(31.55, 11.24, -34.2), Vector3(0.88, 0.48, 0.56), true)
	kit.call("bx", "iz.brass",    Vector3(31.55, 11.49, -34.2), Vector3(0.92, 0.04, 0.60), false)
	for str_x: float in [31.26, 31.84]:
		kit.call("bx", "iz.brass", Vector3(str_x, 11.24, -34.2), Vector3(0.06, 0.50, 0.60), false)
	# Coiled copper aerial cable drum & low single-tier spare vacuum-tube crates STRICTLY below North window sill (`y <= 11.68 < 12.0`!)
	kit.call("cyl", "iz.hardwood",    Vector3(36.75, 11.42, -36.8), 0.40, 0.84, 14, true)
	kit.call("cyl", "iz.copper.warm", Vector3(36.75, 11.42, -36.8), 0.33, 0.64, 14, false)
	for cx_n: float in [33.65, 34.72]:
		kit.call("bx", "iz.crate",       Vector3(cx_n, 11.32, -36.9), Vector3(0.88, 0.64, 0.68), true)
		kit.call("bx", "iz.orange.paint",Vector3(cx_n, 11.32, -36.55), Vector3(0.90, 0.08, 0.03), false)
	# North bookcase pulled cleanly left (`x = 31.30, w = 1.88` -> 35 cm clear of North window red arch trim!)
	IzParts.add_bookshelf(kit, Vector3(31.30, 11.0, -37.1), 1.88, 2.35, 0.0)
	IzParts.add_electric_sconce(kit, Vector3(37.65, 13.5, -24.2), Vector3(-1, 0, 0), 1.0)
	IzParts.add_electric_sconce(kit, Vector3(30.30, 13.5, -33.2), Vector3( 1, 0, 0), 1.0)

	# 7. +22.0 m 360-DEG OPTICAL HELIOGRAPH ROOF DECK & 4-SIDED BADGIR WIND-CATCHER CROWN (`x[22,38], z[-38,-22]`)!
	# Roof deck slabs cleanly leaving ONLY the Flight G stair emergence slot (`x[22.4, 25.6], z[-30.8, -24.6]`) open!
	kit.call("slab_cut", "iz.flag", 25.62, 38.2, 21.55, 22.00, -38.2, -21.8, true, true, false)   # East 12.6 m wide deck
	kit.call("slab_cut", "iz.flag", 22.0, 25.58, 21.55, 22.00, -24.6, -21.8, true, false, false)  # South stair landing apron
	kit.call("slab_cut", "iz.flag", 22.0, 25.58, 21.55, 22.00, -38.2, -30.8, true, false, false)  # North deck apron
	# Inlaid sandstone & orange compass-rose paving ring under the central Roof Optical Heliograph!
	kit.call("cyl", "iz.trav",   Vector3(31.2, 22.018, -30.0), 3.15, 0.020, 16, false)
	kit.call("cyl", "iz.orange", Vector3(31.2, 22.026, -30.0), 2.86, 0.016, 16, false)
	kit.call("cyl", "iz.flag",   Vector3(31.2, 22.034, -30.0), 2.52, 0.014, 16, false)
	# Solid coped waist-high sandstone parapet around all 4 edges (`y = 22.005..23.165` -> WalkAudit leaks = 0!)
	kit.call("bx", "iz.sand", Vector3(30.0, 22.585, -37.85), Vector3(16.2, 1.16, 0.48), true)
	kit.call("bx", "iz.sand", Vector3(30.0, 22.585, -22.15), Vector3(16.2, 1.16, 0.48), true)
	kit.call("bx", "iz.sand", Vector3(22.15, 22.585, -30.0), Vector3(0.48, 1.16, 15.2), true)
	kit.call("bx", "iz.sand", Vector3(37.85, 22.585, -30.0), Vector3(0.48, 1.16, 15.2), true)
	kit.call("bx", "iz.orange", Vector3(30.0, 23.24, -37.85), Vector3(16.5, 0.14, 0.56), false)
	kit.call("bx", "iz.orange", Vector3(30.0, 23.24, -22.15), Vector3(16.5, 0.14, 0.56), false)
	kit.call("bx", "iz.orange", Vector3(22.15, 23.24, -30.0), Vector3(0.56, 0.14, 15.8), false)
	kit.call("bx", "iz.orange", Vector3(37.85, 23.24, -30.0), Vector3(0.56, 0.14, 15.8), false)
	# RAIN-SHEDDING SANDSTONE & VERDIGRIS-COPPER STAIR HEADHOUSE over Flight G (`x[22.15..25.85], z[-31.05..-24.6]`, open South portal!)
	kit.call("bx", "iz.sand", Vector3(25.74, 23.56, -27.80), Vector3(0.28, 3.04, 6.46), true)  # East headhouse wall
	# Carved pilasters + TWO BAY-FRAMED Izani plaques cleanly BETWEEN pilasters (ZERO pilaster-vs-frieze clip in Shot 17!)
	for hpz: float in [-30.65, -27.80, -24.95]:
		kit.call("bx", "iz.trav", Vector3(25.92, 23.56, hpz), Vector3(0.14, 2.96, 0.34), false)
	IzParts.add_izani_frieze(kit, Vector3(25.92, 24.46, -29.22), 2.05, false, 1.0)
	IzParts.add_izani_frieze(kit, Vector3(25.92, 24.46, -26.38), 2.05, false, 1.0)
	IzParts.add_sun_orb_medallion(kit, Vector3(25.90, 23.45, -29.22), 0.42, Vector3(1, 0, 0))
	IzParts.add_sun_orb_medallion(kit, Vector3(25.90, 23.45, -26.38), 0.42, Vector3(1, 0, 0))
	kit.call("bx", "iz.trav", Vector3(25.92, 22.18, -27.80), Vector3(0.14, 0.30, 6.32), false)
	kit.call("bx", "iz.sand", Vector3(24.00, 23.56, -30.92), Vector3(3.48, 3.04, 0.28), true)  # North headhouse wall
	kit.call("bx", "iz.sand", Vector3(22.15, 24.20, -27.80), Vector3(0.40, 1.74, 6.46), false) # West upper wall above parapet
	# Open arched south headhouse portal (`y = 22.0..24.62`, `w = 2.48 m` -> 100% WalkAudit clear!)
	kit.call("bx", "iz.orange.d", Vector3(22.58, 23.36, -24.62), Vector3(0.30, 2.68, 0.32), true)
	kit.call("bx", "iz.orange.d", Vector3(25.44, 23.36, -24.62), Vector3(0.30, 2.68, 0.32), true)
	kit.call("bx", "iz.sand",     Vector3(24.00, 24.86, -24.62), Vector3(3.56, 0.44, 0.32), false)
	kit.call("bx", "iz.orange",   Vector3(24.00, 25.16, -27.78), Vector3(4.36, 0.18, 6.84), false)
	kit.call("bx", "iz.copper.verd", Vector3(24.00, 25.42, -27.78), Vector3(4.52, 0.34, 7.00), false)
	kit.call("bx", "iz.copper.verd", Vector3(24.00, 25.72, -27.78), Vector3(3.40, 0.26, 5.80), false)
	kit.call("cyl", "iz.gilt", Vector3(24.00, 26.08, -27.78), 0.09, 0.46, 10, false)
	# Iconic 4-Sided Badgir Wind-Catcher Corner Louver Turrets & Ribbed Verdigris-Copper Hood (`y = 22.06..27.4 m`)!
	for cx: float in [22.6, 37.4]:
		for cz: float in [-37.4, -22.6]:
			kit.call("battered_pier", "iz.sand", "iz.orange", Vector3(cx, 22.06, cz), 1.25, 1.02, 4.6, true)
			kit.call("cyl", "iz.copper.verd", Vector3(cx, 27.01, cz), 0.72, 0.76, 12, false)
			kit.call("cyl", "iz.gilt", Vector3(cx, 27.68, cz), 0.14, 0.56, 10, false)
	# Carved Sandstone & Warm-Cedar Persian Badgir Wind-Catcher Pavilion (grounded on north parapet, sandstone cheek piers -> ZERO black face in Shot 20!)
	kit.call("bx", "iz.ashlar", Vector3(31.2, 22.68, -36.85), Vector3(8.5, 1.24, 1.28), true)
	for fx: float in [27.3, 29.9, 32.5, 35.1]:
		kit.call("bx", "iz.sand",   Vector3(fx, 24.90, -36.85), Vector3(0.46, 3.20, 1.06), false)
		kit.call("bx", "iz.orange", Vector3(fx, 24.90, -36.28), Vector3(0.14, 3.04, 0.08), false)
	for bx_mid: float in [28.6, 31.2, 33.8]:
		for sl in 5:
			var sy := 23.76 + float(sl) * 0.54
			kit.call("bx_rot", "iz.hardwood.l", Vector3(bx_mid, sy, -36.85), Vector3(2.10, 0.14, 0.74), Vector3(0.35, 0, 0), false)
	kit.call("bx", "iz.orange",      Vector3(31.2, 26.58, -36.85), Vector3(8.8, 0.22, 1.38), false)
	kit.call("bx", "iz.copper.verd", Vector3(31.2, 26.86, -36.85), Vector3(9.1, 0.36, 1.54), false)
	kit.call("cyl", "iz.gilt",       Vector3(31.2, 27.32, -36.85), 0.12, 0.58, 10, false)
	# HERO PROP: Gimbaled Roof Optical Heliograph (`iziz_court_heliograph`) overlooking Lake Erehwon & Rare Devisers!
	var helio_rig := IzParts.add_heliograph_rig(kit, z, Vector3(31.2, 22.0, -30.0))
	z.set_meta("helio_rig", helio_rig)
	# Lived-in Signal-Deck Outfitting: Sun-Ray Bronze Lectern, brass lake-survey telescope on tripod, signal-flag barrel, lens chest, lookout bench & wind-vane!
	IzParts.add_sun_ray_lectern(kit, Vector3(34.4, 22.0, -28.0), -0.65)
	# Brass survey telescope aimed north across Lake Erehwon toward Devisers Quarter
	for ti in 3:
		var ta := float(ti) * TAU / 3.0
		kit.call("beam", "iz.hardwood", Vector3(28.4, 23.38, -33.2), Vector3(28.4 + cos(ta) * 0.42, 22.02, -33.2 + sin(ta) * 0.42), 0.045, 0.045, false)
	kit.call("hcyl", "iz.brass", Vector3(28.4, 23.48, -33.2), 0.068, 1.05, "z", 12, false)
	kit.call("cyl",  "iz.gilt",  Vector3(28.4, 23.44, -33.2), 0.08, 0.12, 10, false)
	# Slatted signal-flag barrel with rolled crimson/orange/teal pennants + spare shutter/lens chest + carved lookout bench!
	kit.call("cyl", "iz.hardwood", Vector3(35.8, 22.42, -33.2), 0.34, 0.84, 12, true)
	kit.call("cyl", "iz.iron",     Vector3(35.8, 22.24, -33.2), 0.355, 0.05, 12, false)
	kit.call("cyl", "iz.iron",     Vector3(35.8, 22.64, -33.2), 0.355, 0.05, 12, false)
	for fi in 3:
		var fc: String = ["iz.banner.o", "iz.crimson", "iz.silk.teal"][fi]
		kit.call("cyl", fc, Vector3(35.68 + float(fi) * 0.12, 23.02, -33.24 + float(fi % 2) * 0.08), 0.055, 0.82, 8, false)
	kit.call("bx", "iz.crate",    Vector3(35.8, 22.36, -31.2), Vector3(1.12, 0.72, 0.72), true)
	kit.call("bx", "iz.brass",    Vector3(35.8, 22.74, -31.2), Vector3(1.15, 0.05, 0.76), false)
	kit.call("bx", "iz.hardwood", Vector3(32.0, 22.26, -23.1), Vector3(2.40, 0.52, 0.62), true)
	kit.call("bx", "iz.orange",   Vector3(32.0, 22.54, -23.1), Vector3(2.20, 0.06, 0.52), false)
	# Brass wind-vane & cup-anemometer mast on NW parapet
	kit.call("cyl", "iz.bronze",   Vector3(26.4, 24.4, -35.8), 0.055, 4.8, 10, false)
	kit.call("bx",  "iz.banner.o", Vector3(27.15, 26.1, -35.8), Vector3(1.42, 0.68, 0.04), false)
	for ci in 4:
		var ca := float(ci) * PI * 0.5
		kit.call("beam", "iz.brass", Vector3(26.4, 26.75, -35.8), Vector3(26.4 + cos(ca) * 0.34, 26.75, -35.8 + sin(ca) * 0.34), 0.02, 0.02, false)
		kit.call("cyl",  "iz.gilt",  Vector3(26.4 + cos(ca) * 0.36, 26.75, -35.8 + sin(ca) * 0.36), 0.055, 0.08, 8, false)

	# 8. Interactive Prompts (3 hero gadgets in Z7!)
	z.call("u", "ancient_radio_console", Vector3(34.8, 12.2, -33.6),
		"Tune Repaired Ancient-Radio Relay Console", func() -> void: h.call("action_ancient_radio"), "use")
	z.call("u", "badgir_louver_wheel", Vector3(34.0, 12.4, -25.4),
		"Turn Four-Sided Badgir Wind-Catcher Damper Wheel", func() -> void: h.call("action_badgir_wheel"), "use")
	z.call("u", "roof_heliograph_sight", Vector3(31.2, 23.4, -30.0),
		"Sight Roof Optical Heliograph across Lake Erehwon", func() -> void: h.call("action_heliograph_sight"), "use")

	# 9. Tower Lights (2 lights in Z7 — shadow-casting so ZERO ceiling/floor bleed through solid slabs in Shot 20!)
	var l1: OmniLight3D = z.call("lamp", Vector3(26.0, 8.2, -30.0),  Color(1.00, 0.80, 0.50), 5.2, 13.0, true)
	var l2: OmniLight3D = z.call("lamp", Vector3(34.2, 13.95, -30.0), Color(1.00, 0.62, 0.22), 8.2, 12.5, true)
	z.set_meta("elec_lights", [l1, l2])
