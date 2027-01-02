extends RefCounted
## ZONE 6: `iz_chancery` — North Waterfront Arcade, Grand Perron Stair & +4.4 m Legate Salon + Watch Quiet-Copy Attic.
##   - Ground-floor Lake-Facing Sandstone Colonnade Arcade (`y = 0.0`) supporting the upper Chancery cleanly!
##   - Imperial Stone-and-Hardwood Switchback Perron Staircase (`0.0 -> +2.2 -> +4.4 m`, 28 risers @ 15.7 cm)
##   - Dark Oiled Hardwood Jettied Lake-View Gallery (`+4.4 m`, carved corbel brackets overhanging Lake Erehwon!)
##   - Imperial Legate's Crater-Map Salon (`+4.4 m`: inlaid Hook-Voth map table w/ live Catulus telemetry beacon,
##     Brass Armillary Sphere, mahogany diplomat library, Art Deco electric torcheres!)
##   - Art Deco Fan-Screen Secret Latch -> Watch Intelligence "Quiet-Copy" Cipher Attic (`+4.4 m`: focused
##     green-shaded optical desk lamp, disassembled Iron Republic spyglass, Rare Devisers sonic rubbing,
##     Object Met Three Times #2 cracked crescent-nick pouch seal, and live Ancient-Radio cipher ticker!)

const IzParts := preload("res://erewhon_iziz/iz_parts.gd")


static func build(z: Node3D) -> void:
	var kit: RefCounted = z.get("kit")
	var k: RefCounted = z.get("k")
	var h: Node = z.get("host")

	# 1. Ground Floor (`y = 0.0`) for `north_waterfront_arcade` (x[-10,+10], z[-36,-18]) & `perron_stair_north` (x[-18,-10], z[-36,-18])
	kit.call("slab_cut", "iz.trav", -18.0, 10.2, -0.46, 0.0, -36.2, -18.0, true, false, false)
	# North Lakefront Colonnade Wall (`Z = -36, X in [-18, +10], y = 0.0..3.85` under the +4.4 m Chancery slab!)
	# (Note: window sills at y = 1.05 m keep WalkAudit strictly inside the arcade -> leaks = 0!)
	kit.call("wall", "iz.sand", Vector3(-18.0, 0.0, -36.0), Vector3(10.0, 0.0, -36.0), 3.85, 0.50, [
		{"u": 12.0, "y": 1.05, "w": 3.4, "h": 2.4, "head": "point"},
		{"u": 18.0, "y": 1.05, "w": 3.4, "h": 2.4, "head": "point"},
		{"u": 24.0, "y": 1.05, "w": 3.4, "h": 2.4, "head": "point"},
	], false, "iz.orange.d")
	# Partition between `perron_stair_north` and `north_waterfront_arcade` (`X = -10, Z in [-36, -18], y = 0.0..3.85`)
	kit.call("wall", "iz.sand", Vector3(-10.0, 0.0, -36.0), Vector3(-10.0, 0.0, -18.0), 3.85, 0.42, [
		{"u": 4.0, "y": 0.0, "w": 2.8, "h": 3.2, "head": "point"},   # z = -32.0
	], false, "iz.orange.d")
	# East wall of `north_waterfront_arcade` against `strongroom_stairwell` (`X = +10, Z in [-28, -18], y = 0.0..3.85`)
	kit.call("wall", "iz.ashlar", Vector3(10.0, 0.0, -28.0), Vector3(10.0, 0.0, -18.0), 3.85, 0.42, [], false, "iz.orange.d")
	# Richly dressed ground-floor North Waterfront Arcade (visible through Shot 12's left archway!)
	kit.call("bx", "iz.rug.teal", Vector3(0.0, 0.014, -31.8), Vector3(14.5, 0.02, 3.8), false)
	for ax: float in [-4.5, 4.5]:
		kit.call("bx", "iz.trav",      Vector3(ax, 0.28, -34.2), Vector3(3.2, 0.52, 0.78), true)
		kit.call("bx", "iz.silk.teal", Vector3(ax, 0.58, -34.2), Vector3(3.0, 0.08, 0.68), false)
		kit.call("bx", "iz.hardwood",  Vector3(ax, 0.78, -34.56), Vector3(3.2, 0.46, 0.10), false)
		kit.call("cyl", "iz.terra",    Vector3(ax + 2.1, 0.34, -34.2), 0.26, 0.68, 12, true)
		kit.call("cyl", "iz.laurel",   Vector3(ax + 2.1, 0.88, -34.2), 0.32, 0.56, 10, false)
	IzParts.add_crate_stack(kit, Vector3(6.8, 0.0, -22.5), "ore", 0.20)

	# 2. GRAND IMPERIAL STONE-AND-HARDWOOD PERRON SWITCHBACK STAIR (`perron_stair_north`: X in [-18,-10], Z in [-36,-18])
	# Flight 1 (West side x[-17.4,-14.4]): rises South z = -30.5 (y=0.0) -> z = -24.0 (y=+2.2), 14 risers @ 15.7 cm
	kit.call("stair_flight", "iz.trav", Vector3(-15.9, 0.0, -30.5), Vector3(-15.9, 2.2, -24.0), 3.0, 14, "iz.gilt")
	# Mid-landing (`y = +2.2`, supported on solid stone piers so it NEVER floats!)
	kit.call("bx", "iz.trav", Vector3(-14.0, 2.02, -21.1), Vector3(7.6, 0.36, 5.8), true)
	kit.call("bx", "iz.ashlar", Vector3(-14.0, 0.92, -19.2), Vector3(7.4, 1.84, 1.8), true)
	# Flight 2 (East side x[-13.6,-10.4]): rises North z = -24.0 (y=+2.2) -> z = -30.5 (y=+4.4), 14 risers @ 15.7 cm
	kit.call("stair_flight", "iz.trav", Vector3(-12.0, 2.2, -24.0), Vector3(-12.0, 4.4, -30.5), 3.0, 14, "iz.gilt")
	# Upper Stair Landing (`y = +4.4`, x[-17.8,-10.0], z[-35.8,-30.5]) + hardwood central balustrade rail!
	kit.call("bx", "iz.hardwood", Vector3(-13.9, 4.20, -33.15), Vector3(7.8, 0.40, 5.3), true)
	# Guard railing along south edge of upper landing (`z = -30.5`, x[-17.8,-13.8]) so WalkAudit doesn't drop onto Flight 1!
	kit.call("bx", "iz.hardwood", Vector3(-15.8, 4.95, -30.45), Vector3(3.9, 1.05, 0.16), true)
	kit.call("bx", "iz.gilt", Vector3(-15.8, 5.50, -30.45), Vector3(3.95, 0.06, 0.22), false)
	# Central spine wall/balustrade separating Flight 1 & Flight 2 cleanly
	kit.call("bx", "iz.sand", Vector3(-14.0, 2.4, -27.2), Vector3(0.42, 4.8, 6.4), true)
	# Upper Perron Stairwell Enclosure Walls (`y = +4.4..+8.4`)
	kit.call("wall", "iz.sand", Vector3(-18.0, 4.4, -36.0), Vector3(-18.0, 4.4, -18.0), 4.0, 0.48, [
		{"u": 9.0, "y": 1.1, "w": 2.4, "h": 2.0, "head": "point"},
	], false, "iz.orange")
	kit.call("bx", "iz.glow.win", Vector3(-18.02, 6.5, -27.0), Vector3(0.08, 1.9, 2.3), false)
	kit.call("wall", "iz.sand", Vector3(-18.0, 4.4, -36.0), Vector3(-10.0, 4.4, -36.0), 4.0, 0.48, [
		{"u": 4.0, "y": 1.1, "w": 2.6, "h": 2.0, "head": "point"},
	], false, "iz.orange")
	kit.call("bx", "iz.glass.clear", Vector3(-14.0, 6.5, -36.0), Vector3(2.5, 1.9, 0.06), false)
	kit.call("wall", "iz.sand", Vector3(-18.0, 4.4, -18.0), Vector3(-10.0, 4.4, -18.0), 4.0, 0.44, [], false, "iz.orange.d")
	# Partition between Upper Perron Stair (`x=-10`) & Jettied Gallery / Legate Salon (`z in [-36, -18], y=4.4..8.4`)
	kit.call("wall", "iz.cream", Vector3(-10.0, 4.4, -36.0), Vector3(-10.0, 4.4, -18.0), 4.0, 0.42, [
		{"u": 3.0, "y": 0.0, "w": 2.8, "h": 3.0, "head": "point"},   # z = -33.0 -> jettied_lake_gallery!
	], true, "iz.orange")
	# Upper Perron roof cap (`y = 8.4..8.85`)
	kit.call("slab_cut", "iz.hardwood", -18.2, -9.8, 8.35, 8.80, -36.2, -17.8, true, false, false)
	kit.call("slab_cut", "iz.copper.verd", -18.4, -9.8, 8.84, 9.00, -36.4, -17.8, false, false, false)

	# 3. STRUCTURAL +4.4 m CHANCERY FLOOR SLABS (`y = 3.85..4.40 m`, 0.55 m solid masonry + oiled hardwood deck!)
	kit.call("slab_cut", "iz.hardwood", -10.2, 22.2, 3.85, 4.40, -36.5, -30.002, true, false, false)  # jettied_lake_gallery (+0.5 m overhang!)
	kit.call("slab_cut", "iz.hardwood", -10.2, 9.998, 3.85, 4.40, -29.998, -17.9, true, false, false)  # legate_crater_salon
	# Split quiet_copy_attic floor cleanly at z=-18: full 0.55 m over stairwell (z[-30,-18]), raised underside y=4.12..4.40 over Zone 3 ceiling (z[-18,-3.8]) -> ZERO cross-zone ceiling bleed in Shot 09!
	kit.call("slab_cut", "iz.hardwood", 10.002, 18.2, 3.85, 4.40, -29.998, -18.004, true, false, false)
	kit.call("slab_cut", "iz.hardwood", 10.002, 18.2, 4.12, 4.40, -17.996, -3.8, true, false, true)
	# Continuous solid threshold colliders across x=10 secret doorway, z=-30 salon portal & z=-18 quiet_copy seam!
	k.call("sol_box", 9.6, 3.85, -23.4, 10.4, 4.40, -20.6)
	k.call("sol_box", -2.5, 3.85, -30.4, 2.5, 4.40, -29.6)
	k.call("sol_box", 10.0, 4.10, -18.4, 18.2, 4.40, -17.6)
	# Rich diplomatic rugs in Legate's Salon & Jettied Gallery
	kit.call("bx", "iz.rug", Vector3(0.0, 4.414, -24.0), Vector3(11.6, 0.02, 7.6), false)
	kit.call("bx", "iz.rug.teal", Vector3(5.0, 4.414, -33.0), Vector3(24.0, 0.02, 3.2), false)

	# 4. DARK OILED HARDWOOD JETTIED LAKE-VIEW GALLERY (`jettied_lake_gallery`: X in [-10,+22], Z in [-36,-30], y = +4.4 m)
	# Carved hardwood corbel brackets projecting 0.55 m north off the ground arcade wall along Z = -36!
	for ci in 11:
		var cx := -9.0 + float(ci) * 3.0
		kit.call("jettied_corbel", "iz.hardwood", Vector3(cx, 4.05, -36.0), Vector2(0.0, -1.0), 0.62, 0.92, 0.26)
	# North Jettied Timber-Framed Lakefront Facade (`Z = -36.35, X in [-10, +22]`) with 6 wide panoramic lake windows!
	kit.call("wall", "iz.hardwood", Vector3(-10.0, 4.4, -36.35), Vector3(22.0, 4.4, -36.35), 3.85, 0.38, [
		{"u": 3.5,  "y": 0.95, "w": 3.2, "h": 2.2, "head": "point"},
		{"u": 8.5,  "y": 0.95, "w": 3.2, "h": 2.2, "head": "point"},
		{"u": 13.5, "y": 0.95, "w": 3.2, "h": 2.2, "head": "point"},
		{"u": 18.5, "y": 0.95, "w": 3.2, "h": 2.2, "head": "point"},
		{"u": 23.5, "y": 0.95, "w": 3.2, "h": 2.2, "head": "point"},
		{"u": 28.5, "y": 0.95, "w": 3.2, "h": 2.2, "head": "point"},
	], false, "iz.orange")
	for wx: float in [-6.5, -1.5, 3.5, 8.5, 13.5, 18.5]:
		# Standardized dark-hardwood 4x3 mullion grid + crystal-clear lake glazing (ZERO busy patterned mullions!)
		kit.call("bx", "iz.glass.clear", Vector3(wx, 6.45, -36.35), Vector3(3.1, 2.1, 0.04), false)
		kit.call("bx", "iz.trav", Vector3(wx, 5.36, -36.22), Vector3(3.30, 0.12, 0.30), false)
		for mx: float in [-0.75, 0.0, 0.75]:
			kit.call("bx", "iz.hardwood", Vector3(wx + mx, 6.45, -36.35), Vector3(0.06, 2.15, 0.09), false)
		for my: float in [5.95, 6.65]:
			kit.call("bx", "iz.hardwood", Vector3(wx, my, -36.35), Vector3(3.15, 0.06, 0.09), false)
	# Corbelled ceiling beams STRICTLY aligned onto the solid 5.0 m window piers (`-9,-4,+6,+11,+16,+21` -> ZERO window or archway clip!)
	for gx: float in [-9.0, -4.0, 6.0, 11.0, 16.0, 21.0]:
		IzParts.add_corbelled_beam(kit, Vector3(gx, 8.08, -33.2), 6.0, false, "iz.hardwood.l", "iz.hardwood")
	IzParts.add_room_trim(kit, Vector3(-9.6, 0, -30.24), Vector3(21.6, 0, -30.24), 4.4, 8.2, "iz.trav", "iz.mahogany", -1.0, [[-2.45, 2.45]])
	IzParts.add_ceiling_lantern(kit, 8.20, Vector2(4.0, -33.0), "diplomat", 0.78)
	IzParts.add_arch_banner(kit, Vector3(-6.2, 6.55, -30.26), Vector3(0, 0, -1), "iz.silk.teal", "sun")
	IzParts.add_arch_banner(kit, Vector3(13.5, 6.55, -30.26), Vector3(0, 0, -1), "iz.banner.o", "sun")
	for sx: float in [-4.5, 5.5, 14.5]:
		IzParts.add_electric_sconce(kit, Vector3(sx, 6.6, -30.25), Vector3(0, 0, -1), 1.0)
	# Sculpted terracotta urns with layered olive/laurel foliage crowns lining the Lake Gallery (Shot 13!)
	for ux: float in [-4.0, 6.0, 11.0]:
		kit.call("cyl", "iz.terra",    Vector3(ux, 4.66, -35.4), 0.24, 0.52, 12, true)
		kit.call("cyl", "iz.terra",    Vector3(ux, 4.96, -35.4), 0.30, 0.12, 12, false) # flared urn rim
		kit.call("cyl", "iz.hardwood", Vector3(ux, 5.14, -35.4), 0.055, 0.34, 8, false) # slender stem
		kit.call("cyl", "iz.laurel",   Vector3(ux, 5.34, -35.4), 0.38, 0.24, 14, false) # lower bough tier
		kit.call("cyl", "iz.laurel",   Vector3(ux, 5.58, -35.4), 0.30, 0.26, 14, false) # mid crown tier
		kit.call("cyl", "iz.laurel",   Vector3(ux, 5.80, -35.4), 0.19, 0.22, 12, false) # tapered apex tuft
	# Dalab Attaché Courtesy Tea Bench with OPEN LEGROOM / RECESSED TOE-KICK (`dalab_tea_1/2` at x=1.5/4.2, z=-32.22 -> ZERO shin clip!)
	for lx_b: float in [0.95, 2.85, 4.75]:
		for lz_b: float in [-32.42, -31.96]:
			kit.call("cyl", "iz.mahogany", Vector3(lx_b, 4.62, lz_b), 0.048, 0.44, 8, false)
	kit.call("bx", "iz.mahogany",  Vector3(2.85, 4.86, -32.20), Vector3(4.2, 0.12, 0.66), true)
	kit.call("bx", "iz.silk.teal", Vector3(2.85, 4.96, -32.20), Vector3(4.0, 0.08, 0.58), false)
	kit.call("bx", "iz.mahogany",  Vector3(2.85, 5.22, -31.88), Vector3(4.2, 0.56, 0.10), true)
	kit.call("bx", "iz.gilt.m",    Vector3(2.85, 5.51, -31.88), Vector3(4.24, 0.04, 0.12), false)
	kit.call("bx", "iz.marble", Vector3(2.85, 4.92, -33.7), Vector3(2.5, 0.08, 0.82), true)
	for sx_t: float in [-0.96, 0.96]:
		kit.call("bx", "iz.mahogany", Vector3(2.85 + sx_t, 4.65, -33.7), Vector3(0.14, 0.46, 0.64), false)
		kit.call("bx", "iz.brass",    Vector3(2.85 + sx_t, 4.44, -33.7), Vector3(0.18, 0.06, 0.70), false)
	kit.call("bx", "iz.brass", Vector3(2.85, 4.56, -33.7), Vector3(1.92, 0.06, 0.08), false) # lower trestle stretcher!
	# Full hammered brass tea tray, spouted celadon kettle with handle & lid, two gilt-rimmed cups & sweetmeat bowl!
	kit.call("cyl", "iz.brass", Vector3(2.85, 4.98, -33.7), 0.46, 0.03, 16, false)
	kit.call("cyl", "iz.celadon", Vector3(2.74, 5.12, -33.7), 0.14, 0.24, 14, false)
	kit.call("cyl", "iz.gilt", Vector3(2.74, 5.26, -33.7), 0.05, 0.06, 10, false) # teapot lid finial
	kit.call("beam", "iz.celadon", Vector3(2.86, 5.10, -33.7), Vector3(3.02, 5.22, -33.7), 0.038, 0.038, false) # spout!
	kit.call("beam", "iz.brass", Vector3(2.60, 5.18, -33.7), Vector3(2.54, 5.06, -33.7), 0.025, 0.025, false) # handle!
	for cx_cup: float in [2.36, 3.16]:
		kit.call("cyl", "iz.cream", Vector3(cx_cup, 5.04, -33.55), 0.055, 0.09, 10, false)
		kit.call("cyl", "iz.gilt",  Vector3(cx_cup, 5.09, -33.55), 0.058, 0.018, 10, false)
	kit.call("cyl", "iz.orange", Vector3(3.05, 5.03, -33.86), 0.11, 0.06, 12, false) # spiced sweetmeat dish
	# Brass lake-viewing telescope on tripod at East end of Jettied Gallery
	kit.call("cyl", "iz.hardwood", Vector3(16.5, 5.10, -34.6), 0.06, 1.38, 10, true)
	kit.call("hcyl", "iz.brass", Vector3(16.5, 5.84, -34.8), 0.08, 0.92, "z", 12, false)

	# 5. IMPERIAL LEGATE'S CRATER-MAP SALON (`legate_crater_salon`: X in [-10,+10], Z in [-30,-18], y = +4.4..+8.4)
	kit.call("wall", "iz.cream", Vector3(-10.0, 4.4, -30.0), Vector3(22.0, 4.4, -30.0), 4.0, 0.40, [
		{"u": 10.0, "y": 0.0, "w": 4.4, "h": 3.2, "head": "point"},  # x = 0.0 -> grand salon portal!
	], false, "iz.orange")
	# Solid dressed South Wall of Legate Salon (`Z = -18.0` + deep interior wainscoting to `z = -18.54` swallowing ALL dome cornices cleanly!)
	kit.call("wall", "iz.cream", Vector3(-10.0, 4.4, -18.0), Vector3(10.0, 4.4, -18.0), 4.0, 0.44, [], false, "iz.teal")
	kit.call("bx", "iz.cream", Vector3(0.0, 6.38, -18.38), Vector3(19.56, 3.96, 0.34), true)
	# East wall of Legate Salon (`X = +10, Z in [-30, -18]`) with ART DECO FAN-SCREEN SECRET LATCH at z = -22.0!
	kit.call("wall", "iz.cream", Vector3(10.0, 4.4, -30.0), Vector3(10.0, 4.4, -18.0), 4.0, 0.42, [
		{"u": 8.0, "y": 0.0, "w": 1.8, "h": 2.7, "head": "flat"},    # z = -22.0 -> SECRET QUIET-COPY ATTIC!
	], false, "iz.mahogany")
	# Corbelled ceiling beams EMBEDDED SOLIDLY into BOTH North (Z=-29.8) & South (Z=-18.55) walls + engaged stone pilasters receiving every corbel load (ZERO floating corbels in Shots 13 & 14!)
	for sx: float in [-7.6, -3.4, 3.4, 7.6]:
		IzParts.add_corbelled_beam(kit, Vector3(sx, 8.20, -24.15), 11.50, false, "iz.hardwood.l", "iz.hardwood")
		kit.call("bx", "iz.trav", Vector3(sx, 6.02, -18.60), Vector3(0.42, 3.24, 0.16), false) # South wall engaged pilaster under stone pad!
		kit.call("bx", "iz.trav", Vector3(sx, 6.02, -29.74), Vector3(0.42, 3.24, 0.16), false) # North wall engaged pilaster under stone pad!
	for sz: float in [-27.0, -21.0]:
		kit.call("bx", "iz.hardwood.l", Vector3(0.0, 8.20, sz), Vector3(19.8, 0.22, 0.22), false) # embeds 10 cm solidly into both West & East walls!
	IzParts.add_room_trim(kit, Vector3(-9.6, 0, -18.60), Vector3(9.6, 0, -18.60), 4.4, 8.35, "iz.trav", "iz.mahogany", -1.0)
	IzParts.add_room_trim(kit, Vector3( 9.72, 0, -29.6), Vector3( 9.72, 0, -18.6), 4.4, 8.35, "iz.trav", "iz.mahogany", -1.0, [[-23.15, -20.85]])
	IzParts.add_room_trim(kit, Vector3(-9.72, 0, -29.6), Vector3(-9.72, 0, -18.6), 4.4, 8.35, "iz.trav", "iz.mahogany", 1.0)
	IzParts.add_ceiling_lantern(kit, 8.35, Vector2(0.0, -24.0), "diplomat", 0.92) # physical chandelier for l3!
	# Framed teal & gilt imperial tapestry on East wall + cleanly bay-framed Izani plaque & lowered Sun-Orb banner on South wall!
	kit.call("bx", "iz.silk.teal", Vector3(9.72, 6.45, -26.5), Vector3(0.06, 2.30, 3.20), false)
	kit.call("bx", "iz.gilt.m", Vector3(9.70, 7.64, -26.5), Vector3(0.10, 0.10, 3.36), false)
	IzParts.add_sun_orb_medallion(kit, Vector3(9.66, 6.45, -26.5), 0.56, Vector3(-1, 0, 0))
	IzParts.add_izani_frieze(kit, Vector3(0.0, 7.56, -18.62), 3.2, true, -1.0)
	IzParts.add_arch_banner(kit, Vector3(0.0, 5.95, -18.64), Vector3(0, 0, -1), "iz.crimson", "sun")
	# Live Pivoted Art Deco Fan-Screen beside the secret latch
	var fan_piv := Node3D.new()
	fan_piv.name = "ArtDecoFanScreen"
	fan_piv.position = Vector3(9.72, 4.4, -22.88)
	z.add_child(fan_piv)
	var m_mh := StandardMaterial3D.new(); m_mh.albedo_color = Color.html("#582818"); m_mh.roughness = 0.56
	var m_gl := StandardMaterial3D.new(); m_gl.albedo_color = Color.html("#d2a84a"); m_gl.metallic = 0.80; m_gl.roughness = 0.30
	var z_lay := int(z.call("layers"))
	var mi_p := MeshInstance3D.new(); var bm_p := BoxMesh.new(); bm_p.size = Vector3(0.08, 2.55, 1.35)
	mi_p.mesh = bm_p; mi_p.material_override = m_mh; mi_p.position = Vector3(0.0, 1.28, 0.68); mi_p.layers = z_lay
	fan_piv.add_child(mi_p)
	for ri in 5:
		var ang := -0.65 + float(ri) * 0.325
		var mi_r := MeshInstance3D.new(); var bm_r := BoxMesh.new(); bm_r.size = Vector3(0.11, 1.45, 0.06)
		mi_r.mesh = bm_r; mi_r.material_override = m_gl; mi_r.position = Vector3(0.0, 1.35, 0.68); mi_r.rotation.x = ang; mi_r.layers = z_lay
		fan_piv.add_child(mi_r)
	fan_piv.rotation.y = -0.78
	z.set_meta("fan_screen_rig", {"pivot": fan_piv})

	# HERO PROPS INSIDE LEGATE'S CRATER-MAP SALON:
	var map_rig := IzParts.add_crater_map_table(kit, z, Vector3(0.0, 4.4, -24.0))
	z.set_meta("map_rig", map_rig)
	# 4 Carved Mahogany Legged Diplomatic Council Armchairs around the Crater-Map Table (`salon_1/2` at x=±2.65 — ZERO cubes!)
	IzParts.add_council_chair(kit, Vector3(-2.65, 4.4, -24.0),  PI * 0.5, "iz.crimson")
	IzParts.add_council_chair(kit, Vector3( 2.65, 4.4, -24.0), -PI * 0.5, "iz.crimson")
	IzParts.add_council_chair(kit, Vector3( 0.00, 4.4, -25.75), 0.0,      "iz.silk.teal")
	IzParts.add_council_chair(kit, Vector3( 0.00, 4.4, -22.25), PI,       "iz.silk.teal")
	# 2. Imperial Legate's Brass Armillary Sphere (prominently visible in Shot 14!) & OPEN-FACED Diplomatic Library Bookcases (`yaw = PI`!)
	IzParts.add_brass_armillary(kit, Vector3(5.6, 4.4, -20.8))
	IzParts.add_bookshelf(kit, Vector3(-4.4, 4.4, -18.88), 3.4, 2.55, PI)
	IzParts.add_bookshelf(kit, Vector3( 4.4, 4.4, -18.88), 3.4, 2.55, PI)
	# Potted indoor diplomatic laurel urns framing the south library bays
	for ux_s: float in [-7.6, 7.6]:
		kit.call("cyl", "iz.terra", Vector3(ux_s, 4.74, -20.4), 0.30, 0.68, 12, true)
		kit.call("cyl", "iz.laurel", Vector3(ux_s, 5.32, -20.4), 0.38, 0.62, 10, false)
	# 3. Art Deco Standing Electric Torcheres framing the Crater-Map Salon
	IzParts.add_electric_torchere(kit, Vector3(-7.6, 4.4, -28.0), 2.35, true)
	IzParts.add_electric_torchere(kit, Vector3( 7.6, 4.4, -28.0), 2.35, true)
	IzParts.add_electric_torchere(kit, Vector3(-7.6, 4.4, -22.2), 2.35, true)
	# Lootable Chancery Dispatch Chest (`chest_chancery_cipher`, [Ctrl] highlighted!)
	kit.call("bx", "iz.mahogany", Vector3(7.4, 4.76, -24.2), Vector3(1.10, 0.72, 0.72), true)
	kit.call("bx", "iz.gilt", Vector3(7.4, 5.14, -24.2), Vector3(1.14, 0.05, 0.76), false)

	# 6. WATCH INTELLIGENCE "QUIET-COPY" CIPHER ATTIC (`quiet_copy_attic`: X in [+10,+18], Z in [-30,-4], y = +4.4..+7.8)
	kit.call("wall", "iz.hardwood", Vector3(18.0, 4.4, -30.0), Vector3(18.0, 4.4, -4.0), 3.45, 0.42, [
		{"u": 14.0, "y": 1.3, "w": 1.8, "h": 1.4, "head": "flat"},   # louvered shuttered spy slit
	], false, "iz.iron")
	# Louvered dark-timber blackout shutters recessed FLUSH inside the wall (`x = 18.00` -> ZERO floating exterior patch in Shot 19!)
	kit.call("bx", "iz.iron", Vector3(18.00, 6.40, -16.0), Vector3(0.05, 1.42, 1.82), false)
	for li in 7:
		kit.call("bx", "iz.hardwood", Vector3(17.90, 5.82 + float(li) * 0.19, -16.0), Vector3(0.20, 0.13, 1.76), false)
	kit.call("wall", "iz.hardwood", Vector3(10.0, 4.4, -4.0), Vector3(18.0, 4.4, -4.0), 3.45, 0.42, [], false, "iz.iron")
	kit.call("wall", "iz.hardwood", Vector3(10.04, 4.4, -18.0), Vector3(10.04, 4.4, -4.0), 3.45, 0.50, [], false, "iz.iron")
	kit.call("wall", "iz.sand", Vector3(22.0, 4.4, -36.0), Vector3(22.0, 4.4, -30.0), 4.0, 0.44, [
		{"u": 3.0, "y": 0.0, "w": 2.4, "h": 3.0, "head": "point"},   # z = -33.0 -> badgir_wind_stair (+4.4 m)!
	], false, "iz.orange")
	var qc_rig := IzParts.add_quiet_copy_bench(kit, z, Vector3(15.4, 4.4, -15.0))
	z.set_meta("quiet_copy_rig", qc_rig)
	# Wall-mounted Watch Intelligence "Quiet-Copy" Rubbing & Cipher Pinboard CLEANLY ABOVE dado rail (bottom y=5.68 > 5.45 -> ZERO clip!)
	kit.call("bx", "iz.hardwood.l", Vector3(17.72, 6.40, -11.4), Vector3(0.08, 1.40, 3.10), false)
	kit.call("bx", "iz.parch", Vector3(17.66, 6.54, -12.1), Vector3(0.04, 0.68, 0.90), false)
	kit.call("bx", "iz.teal.d", Vector3(17.66, 6.48, -10.8), Vector3(0.04, 0.78, 1.12), false)
	kit.call("bx", "iz.crimson", Vector3(17.64, 5.98, -11.5), Vector3(0.04, 0.34, 0.46), false)
	# Side dossier table on west walnut wall with brass cipher wheel, glowing wax-sealing candle & neatly tucked pouch trunk!
	kit.call("bx", "iz.hardwood", Vector3(11.1, 4.86, -14.8), Vector3(0.98, 0.92, 2.50), true)
	kit.call("cyl", "iz.brass", Vector3(11.1, 5.38, -14.3), 0.24, 0.12, 14, false)
	kit.call("bx", "iz.parch", Vector3(11.1, 5.36, -15.3), Vector3(0.52, 0.08, 0.68), false)
	kit.call("cyl", "iz.cream", Vector3(11.35, 5.44, -13.8), 0.032, 0.22, 8, false)      # warm sealing wax candle!
	kit.call("cyl", "iz.glow.flame", Vector3(11.35, 5.58, -13.8), 0.024, 0.08, 8, false)
	kit.call("bx", "iz.crimson", Vector3(11.32, 5.34, -13.95), Vector3(0.14, 0.02, 0.14), false)
	kit.call("bx", "iz.leather", Vector3(11.15, 4.56, -17.4), Vector3(0.84, 0.34, 0.60), true) # steamed pouch trunk neatly by west wall!
	kit.call("bx", "iz.crimson", Vector3(11.15, 4.75, -17.4), Vector3(0.14, 0.04, 0.14), false)
	# Seated analysts' stools centered DEAD-ON `cipher_1` & `cipher_2` (`x = 14.35, z = -13.2 / -16.8` -> ZERO floating!)
	for cz: float in [-13.2, -16.8]:
		kit.call("cyl", "iz.hardwood", Vector3(14.35, 4.65, cz), 0.24, 0.50, 12, true)
	IzParts.add_bookshelf(kit, Vector3(14.0, 4.4, -5.0), 4.6, 2.5, PI)
	IzParts.add_crate_stack(kit, Vector3(15.8, 4.4, -26.5), "iron", 0.12)
	IzParts.add_crate_stack(kit, Vector3(11.6, 4.4, -9.2), "mech", -0.20)
	# Dark-hardwood corbelled rafters & wall dado trim SPLIT CLEANLY around louvered shutter (-17.1..-14.9) AND pinboard (-13.2..-9.6)!
	IzParts.add_room_trim(kit, Vector3(10.35, 0, -29.6), Vector3(10.35, 0, -4.4), 4.4, 7.75, "iz.hardwood", "iz.brass", 1.0, [[-23.15, -20.85]])
	IzParts.add_room_trim(kit, Vector3(17.72, 0, -29.6), Vector3(17.72, 0, -4.4), 4.4, 7.75, "iz.hardwood", "iz.brass", -1.0, [[-17.10, -14.90], [-13.15, -9.65]])
	IzParts.add_ceiling_lantern(kit, 7.75, Vector2(14.4, -15.2), "emerald", 0.65)
	for rz: float in [-27.0, -23.0, -18.8, -12.8, -8.2]:
		IzParts.add_corbelled_beam(kit, Vector3(14.0, 7.62, rz), 7.5, true, "iz.hardwood.l", "iz.hardwood", "iz.hardwood")

	# 7. Solid Chancery & Quiet-Copy Attic Roof Caps (Attic starts strictly at x=10.14 -> ZERO teal tear in Shot 14 Salon!)
	kit.call("slab_cut", "iz.hardwood", -10.2, 22.2, 8.20, 8.65, -36.6, -29.96, true, false, false)
	kit.call("slab_cut", "iz.copper.verd", -10.4, 22.3, 8.68, 8.84, -36.8, -29.96, false, false, false)
	kit.call("slab_cut", "iz.hardwood", -10.2, 10.12, 8.35, 8.80, -30.04, -17.8, true, false, false)
	kit.call("slab_cut", "iz.copper.verd", -10.4, 10.12, 8.84, 9.00, -30.04, -17.8, false, false, false)
	kit.call("slab_cut", "iz.hardwood", 10.14, 18.2, 7.75, 8.20, -30.02, -3.8, true, false, true, 0.04)
	kit.call("slab_cut", "iz.copper.verd", 10.14, 18.4, 8.38, 8.54, -30.02, -3.8, false, false, true)
	# Close setback corner above East Vitrine (`x[10,18], z[-4,+4], y=4.38..4.88`) with solid parapet terrace!
	kit.call("slab_cut", "iz.flag", 9.8, 18.2, 4.58, 4.72, -3.76, 4.2, false, false, false)
	kit.call("bx", "iz.sand", Vector3(18.0, 5.10, 0.0), Vector3(0.46, 0.78, 8.2), false)

	# 8. Interactive Prompts (3 hero gadgets + 1 lootable chest in Z6!)
	z.call("u", "crater_map_table", Vector3(0.0, 5.5, -24.0),
		"Inspect Hook-Voth Crater & Catch-Road Map Table", func() -> void: h.call("action_crater_map"), "use")
	z.call("u", "legate_armillary_shelves", Vector3(5.6, 5.8, -20.8),
		"Spin Brass Armillary & Read Diplomatic Dispatches", func() -> void: h.call("action_legate_armillary"), "use")
	z.call("u", "quiet_copy_fan_latch", Vector3(14.6, 5.5, -15.0),
		"Inspect Quiet-Copy Optical Bench & Cracked Pouch Seal", func() -> void: h.call("action_quiet_copy_bench"), "use")
	z.call("u", "chest_chancery_cipher", Vector3(7.4, 5.3, -24.2),
		"Open Chancery Diplomatic Dispatch Chest", func() -> void: h.call("open_chest", "chest_chancery_cipher"), "loot")

	# 9. Tiered Chancery & Quiet-Copy Lights (4 lights in Z6 — warm salon vs crisp emerald espionage attic!)
	var l1: OmniLight3D = z.call("lamp", Vector3(-14.0, 5.6, -26.5), Color(1.00, 0.80, 0.48), 5.6, 17.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(4.0, 7.1, -33.0),   Color(1.00, 0.82, 0.52), 6.4, 20.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(0.0, 7.1, -24.0),   Color(1.00, 0.80, 0.48), 8.2, 23.0, false)
	var l4: OmniLight3D = z.call("lamp", Vector3(15.2, 6.6, -15.2),  Color(0.54, 1.00, 0.66), 8.2, 10.4, false)
	z.call("lights_too", l1, ["iz_bourse"])
	z.call("lights_too", l2, ["iz_badgir_tower", "iz_solar_chapel"])
	z.set_meta("elec_lights", [l1, l2, l3])
	z.set_meta("attic_light", l4)
