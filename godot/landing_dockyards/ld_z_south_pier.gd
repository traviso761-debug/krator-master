extends RefCounted
## ZONE I: south_pier — South Monumental Breakwater Pier (+2.4 -> +3.6 m),
## Animated Opal & Bullion Wharf Crane (Cross-Zone Link #1!), Nautical Flag-Hoist Mast,
## Pierhead Mooring Capstan, Moored 22 m Gihon Bullion Barge, Twin North Pier & North Lighthouse,
## Western Cataract Mist, and Distant Qiblai Outer Wall (>= 58 m clear south!).
## Slabs straddling E-W Section Cut A (z = -2.0) split cleanly for solid basalt poché!

const Parts := preload("res://landing_dockyards/ld_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var mats: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))

	# ---- 1. Pier Root Apron (x[6..24], z[-10..4], y = +2.40 m -> rises via 8-riser Breakwater Stair to +3.60 m!)
	# West/Shore half at y = +2.40 m (x[6..19.2], split cleanly at z = -2.0)
	k.call("bx", "ld.flag",   Vector3(12.6,  2.15, -6.0), Vector3(13.2, 0.50, 8.0), true)
	k.call("bx", "ld.flag",   Vector3(12.6,  2.15,  1.0), Vector3(13.2, 0.50, 6.0), true)
	# Massive solid basalt quay foundation poché below Pier Root (y = -3.6..+1.88)
	k.call("bx", "ld.poche",  Vector3(12.6, -0.86, -6.0), Vector3(13.10, 5.48, 7.92), false)
	k.call("bx", "ld.poche",  Vector3(12.6, -0.86,  1.0), Vector3(13.10, 5.48, 5.92), false)
	k.call("bx", "ld.basalt.wet", Vector3(12.6, 0.85, -10.18), Vector3(13.2, 2.70, 0.36), true)
	# Broad 8-riser Granite Breakwater Pier Stair (+2.40 -> +3.60 m, x = 19.2 -> 22.4, width = 13.4 m!)
	k.call("stair_flight", "ld.lime.d", Vector3(19.2, 2.40, -3.0), Vector3(22.4, 3.60, -3.0), 13.2, 8)
	# Solid masonry ramp core (tucked 4 cm below stair base -> zero coplanar!) & upper landing apron (x[22.4..24.0], y = +3.60 m)
	k.call("bx", "ld.basalt", Vector3(20.8, 1.18, -3.0), Vector3(3.2, 2.36, 13.6), false)
	k.call("bx", "ld.flag",   Vector3(23.2, 3.32, -6.0), Vector3(1.6, 0.55, 8.0), true)
	k.call("bx", "ld.flag",   Vector3(23.2, 3.32,  1.0), Vector3(1.6, 0.55, 6.0), true)
	k.call("bx", "ld.poche",  Vector3(23.2, 0.12, -6.0), Vector3(1.52, 5.84, 7.92), false)
	k.call("bx", "ld.poche",  Vector3(23.2, 0.12,  1.0), Vector3(1.52, 5.84, 5.92), false)
	# North seawall curb along pier_root_apron with clean 2.6 m stair portal opening at x = 14.5 -> contraband_quay_stair!
	k.call("bx", "ld.basalt.d", Vector3( 9.6, 2.86, -9.78), Vector3(7.2, 0.92, 0.44), true)
	k.call("bx", "ld.basalt.d", Vector3(17.5, 2.86, -9.78), Vector3(3.4, 0.92, 0.44), true)
	k.call("bx", "ld.lime.d",   Vector3(21.6, 3.45, -9.78), Vector3(4.8, 1.15, 0.46), true)
	k.call("bx", "ld.lime",     Vector3(13.05, 3.45, -9.78), Vector3(0.54, 1.45, 0.54), true)
	k.call("bx", "ld.lime",     Vector3(15.95, 3.45, -9.78), Vector3(0.54, 1.45, 0.54), true)

	# ---- 2. Elevated Monsoon-Safe South Monumental Pier Deck (x[24..52], z[-10..4], y = +3.60 m!)
	# Exact 0.55 m structural basalt deck slab (y = +3.05 .. +3.60 m) spanning cleanly over Under-Pier Arches!
	# Split cleanly at z = -2.0 for crisp E-W Section Cut A!
	k.call("bx", "ld.flag", Vector3(38.0, 3.325, -6.0), Vector3(28.0, 0.55, 8.0), true)
	k.call("bx", "ld.flag", Vector3(38.0, 3.325,  1.0), Vector3(28.0, 0.55, 6.0), true)
	# Cut-stone breakwater deck runner inlay strips leading the eye straight toward the Lighthouse!
	k.call("bx", "ld.lime", Vector3(38.0, 3.612, -3.0), Vector3(27.6, 0.024, 2.80), false)
	k.call("bx", "ld.brass",Vector3(38.0, 3.628, -4.46), Vector3(27.4, 0.016, 0.08), false)
	k.call("bx", "ld.brass",Vector3(38.0, 3.628, -1.54), Vector3(27.4, 0.016, 0.08), false)
	# North harbour-side stone breakwater bollards & safety curbing (z = -9.76, low enough for full vista over Barge #2!)
	k.call("bx", "ld.basalt.d", Vector3(38.0, 4.02, -9.76), Vector3(27.8, 0.84, 0.46), true)
	k.call("bx", "ld.lime",     Vector3(38.0, 4.48, -9.76), Vector3(27.9, 0.10, 0.54), false)
	# South parapet retaining wall along z = +3.76 (tucked cleanly below +3.05 slab underside -> zero coplanar!)
	k.call("bx", "ld.lime.d",   Vector3(38.0, 4.10,  3.76), Vector3(28.0, 1.00, 0.44), true)
	k.call("bx", "ld.kashi",    Vector3(38.0, 4.22,  3.51), Vector3(27.2, 0.24, 0.06), false)
	k.call("bx", "ld.basalt",   Vector3(38.0, 1.98,  3.74), Vector3(28.0, 2.12, 0.44), true)
	# Carved pierhead buttress pilasters along south parapet
	for bx_p: float in [24.5, 31.0, 38.0, 45.0, 51.5]:
		k.call("bx", "ld.lime", Vector3(bx_p, 4.25, 3.74), Vector3(0.72, 1.32, 0.62), true)

	# ---- 3. HERO GADGET #1 (CROSS-ZONE LINK #1): Animated Opal & Bullion Wharf Crane + Customs Hand-Truck!
	var crane_rig := Parts.wharf_crane_rig(k, z, Vector3(34.0, 3.60, -6.4), lmask)
	z.set_meta("crane_rig", crane_rig)
	# Customs iron-wheeled bullion hand-truck staged right on South Pier receiving Coffer #1!
	k.call("bx", "ld.teak", Vector3(39.4, 4.02, -0.8), Vector3(1.85, 0.16, 1.15), true)
	k.call("bx", "ld.iron", Vector3(39.4, 3.78, -0.25), Vector3(1.65, 0.34, 0.12), true)
	k.call("bx", "ld.iron", Vector3(39.4, 3.78, -1.35), Vector3(1.65, 0.34, 0.12), true)
	k.call("bx", "ld.teak", Vector3(40.55, 4.42, -0.8), Vector3(0.14, 0.84, 1.15), false)
	# Shaded timber cargo-inspection awning on the south side of the pier (x[26..30.5], z[+0.6..+3.4])
	for ax: float in [26.4, 30.2]:
		k.call("bx", "ld.timbar", Vector3(ax, 5.20, 0.85), Vector3(0.24, 3.20, 0.24), true)
		k.call("bx", "ld.timbar", Vector3(ax, 5.38, 3.30), Vector3(0.24, 3.56, 0.24), true)
	k.call("bx", "ld.awning", Vector3(28.3, 6.88, 2.08), Vector3(4.50, 0.12, 2.95), false)
	Parts.cargo_stack(k, Vector3(28.3, 3.60, 2.15), "crates")

	# ---- 4. HERO GADGET #2 & #3: Pierhead Mooring Capstan & Nautical Signal-Flag Hoist Mast!
	k.call("cyl", "ld.basalt.d", Vector3(47.6, 3.76, -6.8), 0.92, 0.32, 12, true)
	k.call("cyl", "ld.timbar",   Vector3(47.6, 4.40, -6.8), 0.36, 1.02, 12, true)
	k.call("cyl", "ld.bronze",   Vector3(47.6, 4.98, -6.8), 0.48, 0.18, 12, false)
	k.call("cyl", "ld.rope",     Vector3(47.6, 4.18, -6.8), 0.56, 0.34, 12, false)
	var flag_rig := Parts.flag_hoist_mast(k, z, Vector3(10.5, 2.40, -7.8), lmask)
	z.set_meta("flag_rig", flag_rig)

	# Bronze mooring bollards, pierhead oil-fed lantern posts, canonical KScript harbour plaque & numeric Berth plaques!
	for bpos: Vector3 in [
		Vector3( 8.2, 2.40, -8.8), Vector3(25.8, 3.60, -8.8),
		Vector3(42.4, 3.60, -8.8), Vector3(50.2, 3.60, -8.8),
	]:
		Parts.pier_bollard(k, bpos)
	for lpos: Vector3 in [
		Vector3(18.0, 2.40, -8.8), Vector3(25.5, 3.60,  2.8),
		Vector3(36.0, 3.60,  2.8), Vector3(46.5, 3.60,  2.8),
	]:
		Parts.pier_lantern_post(k, lpos, "ld.glow.fire")
	Parts.num_plaque(z, Vector3(25.8, 4.22, -9.48), Vector3(0, 0, 0), "01", lmask)
	Parts.num_plaque(z, Vector3(34.0, 4.22, -9.48), Vector3(0, 0, 0), "02", lmask)
	Parts.num_plaque(z, Vector3(47.6, 4.22, -9.48), Vector3(0, 0, 0), "03", lmask)
	Parts.script_plaque(z, mats, Vector3(28.3, 6.18, 0.72), Vector3(0, 180, 0), "south_pier_berth", "bullion_quay_tariff", lmask, Vector2(1.90, 0.88), Color(0.10, 0.17, 0.22))

	# ---- 5. PANORAMIC EXTERIOR SCENERY (Lake Qiblai Shader Water, Matched Twin North Lighthouse, Rainforest & Distant Qiblai Wall!)
	# Attached under meta "exterior_scenery" so orthographic section cuts hide it cleanly!
	var ext := Node3D.new()
	ext.name = "ExteriorScenery"
	z.add_child(ext)
	z.set_meta("exterior_scenery", ext)

	var m_lime: Material = mats.call("mat", "ld.lime")
	var m_limed: Material = mats.call("mat", "ld.lime.d")
	var m_bas: Material = mats.call("mat", "ld.basalt")
	var m_kashi: Material = mats.call("mat", "ld.kashi")
	var m_verd: Material = mats.call("mat", "ld.verdigris")
	var m_brz: Material = mats.call("mat", "ld.bronze.d")
	var m_gilt: Material = mats.call("mat", "ld.gilt")
	var m_beac: Material = mats.call("mat", "ld.glow.beacon")
	var m_hill: Material = mats.call("mat", "ld.hill")
	var m_far: Material = mats.call("mat", "ld.hill.far")
	var m_turf: Material = mats.call("mat", "ld.turf")
	var m_sand: Material = mats.call("mat", "ld.sand")
	var m_steam: Material = mats.call("mat", "ld.steam")

	# Strictly DISJOINT real shader-driven Lake Qiblai & xd.river.16 cataract channel water sheets (water_still.gdshader, y = 0.00 m!)
	var lake_col := Vector3(0.012, 0.054, 0.072)
	Parts.water_sheet(ext, Vector3(  50.0, 0.00, -110.2), Vector2(550.0, 200.0), lmask, lake_col, false, 0.98, 0.05)  # North lake & channel (z[-210.2..-10.2])
	Parts.water_sheet(ext, Vector3( 194.6, 0.00,   67.4), Vector2(261.0, 155.2), lmask, lake_col, false, 0.98, 0.05)  # Open Lake Qiblai East (x[64.1..325.1])
	Parts.water_sheet(ext, Vector3(-134.8, 0.00,   27.4), Vector2(181.0,  75.2), lmask, lake_col, false, 0.98, 0.05)  # West cataract cove (x[-225.3..-44.3])

	# TWIN NORTH MONUMENTAL STONE PIER (x[-18..+64], z[-60..-48], y = +3.60 m) & MATCHED OCTAGONAL NORTH LIGHTHOUSE TWIN!
	Parts._mi_box(ext, m_bas,   Vector3(23.0,  1.60, -54.0), Vector3(82.0, 4.00, 12.0), lmask)
	Parts._mi_box(ext, m_limed, Vector3(23.0,  3.95, -48.38), Vector3(82.0, 0.72,  0.60), lmask)
	Parts._mi_box(ext, m_limed, Vector3(23.0,  3.95, -59.62), Vector3(82.0, 0.72,  0.60), lmask)
	# Matched architectural twin of the South Pierhead Lighthouse (chamfered limestone shaft, turquoise bands, 8 bronze cage columns & ribbed verdigris dome!)
	Parts._mi_box(ext, m_lime,  Vector3(58.0, 10.80, -54.0), Vector3(11.4, 14.4, 11.4), lmask)
	for ncx: float in [52.4, 63.6]:
		for ncz: float in [-59.6, -48.4]:
			Parts._mi_box(ext, m_limed, Vector3(ncx, 10.80, ncz), Vector3(1.50, 14.6, 1.50), lmask)
	for nby: float in [8.2, 13.0, 17.4]:
		Parts._mi_box(ext, m_kashi, Vector3(58.0, nby, -54.0), Vector3(11.8, 0.44, 11.8), lmask)
	for wy: float in [9.4, 14.2]:
		Parts._mi_box(ext, m_bas, Vector3(58.0, wy, -48.22), Vector3(1.6, 2.2, 0.18), lmask)
		Parts._mi_box(ext, m_bas, Vector3(52.22, wy, -54.0), Vector3(0.18, 2.2, 1.6), lmask)
	Parts._mi_box(ext, m_limed, Vector3(58.0, 18.25, -54.0), Vector3(12.4, 0.85, 12.4), lmask)
	Parts._mi_box(ext, m_limed, Vector3(58.0, 19.10, -54.0), Vector3(12.2, 0.90, 12.2), lmask)
	for nci in 8:
		var nca := float(nci) * TAU / 8.0 + PI / 8.0
		Parts._mi_cyl(ext, m_brz, Vector3(58.0 + cos(nca) * 3.15, 21.50, -54.0 + sin(nca) * 3.15), 0.18, 0.20, 4.80, lmask, Vector3.ZERO, 10)
	var north_glow := Parts._mi_cyl(ext, m_beac, Vector3(58.0, 21.15, -54.0), 1.35, 1.35, 2.50, lmask, Vector3.ZERO, 14, false)
	z.set_meta("north_beacon_glow", north_glow)
	Parts._mi_cyl(ext, m_brz,  Vector3(58.0, 23.95, -54.0), 3.55, 3.55, 0.36, lmask, Vector3.ZERO, 8)
	Parts._mi_cyl(ext, m_verd, Vector3(58.0, 25.10, -54.0), 2.75, 3.65, 2.00, lmask, Vector3.ZERO, 8)
	Parts._mi_cyl(ext, m_verd, Vector3(58.0, 26.85, -54.0), 0.30, 2.75, 1.90, lmask, Vector3.ZERO, 8)
	Parts._mi_cyl(ext, m_gilt, Vector3(58.0, 28.45, -54.0), 0.10, 0.14, 1.50, lmask, Vector3.ZERO, 8, false)
	# Twin pierhead pitched-gable terracotta storehouses on the North Bank shore + lush tropical shore trees behind!
	for nbx: float in [-36.0, -54.0, -72.0]:
		Parts._mi_box(ext, m_lime, Vector3(nbx, 5.0, -55.0), Vector3(13.4, 7.2, 11.4), lmask)
		Parts._mi_box(ext, mats.call("mat", "ld.roof.tile"), Vector3(nbx, 9.0, -55.0), Vector3(14.4, 0.9, 12.2), lmask)
		Parts._mi_box(ext, mats.call("mat", "ld.roof.tile"), Vector3(nbx, 9.8, -55.0), Vector3(14.0, 0.9,  8.6), lmask)
		Parts._mi_box(ext, mats.call("mat", "ld.roof.tile"), Vector3(nbx, 10.6, -55.0), Vector3(13.6, 0.8, 4.8), lmask)

	# MOORED 22 m GIHON BULLION BARGE RIGHT AT BERTH #2 UNDER THE WHARF CRANE SLING!
	Parts.xanadu_barge(ext, mats, Vector3(36.8, 0.0, -15.4), lmask, PI * 0.5, false, 22.0)
	# Moored Alph/Timbar supply barge at Warehouse Quay Apron + Covert Smuggler Skiff by Contraband Stair!
	Parts.xanadu_barge(ext, mats, Vector3(-4.0, 0.0, -10.8), lmask, PI * 0.5, false, 14.5)
	Parts.framed_fishing_skiff(ext, mats, Vector3(24.0, -0.35, -16.8), lmask, PI * 0.48)
	# Two animated sailing cargo barges gliding across Lake Qiblai in the distance!
	var b1 := Parts.xanadu_barge(ext, mats, Vector3(105.0, 0.0, -28.0), lmask, PI * 0.5, false, 18.0)
	var b2 := Parts.xanadu_barge(ext, mats, Vector3(142.0, 0.0,  34.0), lmask, -PI * 0.35, false, 16.0)
	z.set_meta("sailing_barges", [b1, b2])

	# Western Nahr ash-Shalalat Cataract Gorge — deeply sunk basalt crags (bottom <= -10 m, ZERO floating frustums!) & rainforest canopy!
	for crag: Array in [
		[-134.0,  6.0, -76.0, 20.0, 44.0, 34.0, m_hill],
		[-150.0,  9.3, -52.0, 16.0, 38.0, 39.4, m_hill],
		[-136.0,  4.7,  34.0, 22.0, 48.0, 32.6, m_hill],
		[-154.0,  8.5,  50.0, 18.0, 42.0, 38.0, m_bas],
	]:
		Parts._mi_cyl(ext, crag[6] as Material, Vector3(float(crag[0]), float(crag[1]), float(crag[2])), float(crag[3]), float(crag[4]), float(crag[5]), lmask, Vector3.ZERO, 12, false)
	# Delicate low river-spray mist wisps tucked deep inside the western gorge (never encroaching on Drydock!)
	for mi in 4:
		var sp := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 3.8 + float(mi % 2) * 1.1; sm.height = 1.6; sm.radial_segments = 10; sm.rings = 5
		sp.mesh = sm; sp.material_override = m_steam; sp.layers = lmask; sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sp.position = Vector3(-118.0 - float(mi) * 9.0, 0.85, -28.0 + sin(float(mi) * 1.5) * 6.0)
		ext.add_child(sp)

	# South Treaty Buffer Meadow (>= 58 m clear south of z=+44.0 -> Qiblai Wall pushed back to z=+134 m behind lush Af rainforest!)
	Parts._mi_box(ext, m_turf, Vector3(  6.0, 1.90,  91.0), Vector3(240.0, 1.00, 94.0), lmask, Vector3.ZERO, false)
	Parts._mi_box(ext, m_sand, Vector3( 52.0, 2.42,  91.0), Vector3( 12.0, 0.08, 94.0), lmask, Vector3.ZERO, false)
	# Lush Equatorial Af Rainforest Canopy Belt across the South Treaty Meadow, West Shore & North Headland!
	var tree_spots := [
		# South treaty buffer rainforest belt framing the 22 km Portage Road & softening the distant Qiblai Wall!
		[-46.0, 2.4, 56.0, 1.35], [-34.0, 2.4, 58.0, 1.55], [-22.0, 2.4, 60.0, 1.40], [-8.0, 2.4, 58.0, 1.50],
		[  6.0, 2.4, 62.0, 1.60], [ 18.0, 2.4, 64.0, 1.45], [ 29.0, 2.4, 60.0, 1.30], [64.0, 2.4, 56.0, 1.55],
		[ 76.0, 2.4, 64.0, 1.65], [-38.0, 2.4, 78.0, 1.75], [-16.0, 2.4, 82.0, 1.85], [10.0, 2.4, 86.0, 1.80],
		[ 32.0, 2.4, 84.0, 1.70], [ 66.0, 2.4, 82.0, 1.80], [-28.0, 2.4, 102.0, 1.95], [ 2.0, 2.4, 106.0, 1.90],
		[ 26.0, 2.4, 104.0, 1.85], [ 72.0, 2.4, 102.0, 1.90],
		# Western shore rainforest crowning the cataract headland behind Drydock & Shipwright Yards!
		[-62.0, 1.8, 36.0, 1.50], [-74.0, 2.2, 42.0, 1.75], [-92.0, 4.5, 40.0, 2.10], [-112.0, 14.0, 34.0, 2.60],
		[-126.0, 16.0, 24.0, 2.80], [-124.0, 18.0, -68.0, 2.90], [-108.0, 14.0, -74.0, 2.50],
		# North bank tropical rainforest behind North Pier storehouses & across the channel!
		[-28.0, 2.4, -72.0, 1.60], [-46.0, 2.4, -74.0, 1.75], [-66.0, 2.4, -72.0, 1.85], [-84.0, 2.4, -68.0, 1.95],
		[-56.0, 12.0, -138.0, 3.20], [-18.0, 16.0, -150.0, 3.40], [ 42.0, 12.0, -142.0, 3.00],
	]
	for ti in tree_spots.size():
		var ts: Array = tree_spots[ti]
		Parts.rainforest_tree(ext, mats, Vector3(float(ts[0]), float(ts[1]), float(ts[2])), float(ts[3]), lmask, ti + 1)

	# Distant Cyclopean QIBLAI OUTER WALL curtain, crenelated merlons & stepped bastions (z = +134.0 m -> 90 m clear south!)
	Parts._mi_box(ext, m_limed, Vector3(-12.0, 15.0, 138.0), Vector3(260.0, 26.0, 12.0), lmask, Vector3.ZERO, false)
	for mx in range(-126, 114, 8):
		Parts._mi_box(ext, m_lime, Vector3(float(mx), 29.2, 133.4), Vector3(3.6, 2.8, 2.2), lmask, Vector3.ZERO, false)
	for tx: float in [-82.0, -40.0, 2.0, 44.0, 86.0]:
		Parts._mi_box(ext, m_lime,  Vector3(tx, 18.8, 134.5), Vector3(14.0, 34.0, 13.0), lmask, Vector3.ZERO, false)
		Parts._mi_box(ext, m_kashi, Vector3(tx, 34.2, 134.5), Vector3(14.6,  2.2, 13.6), lmask, Vector3.ZERO, false)
		for bmx: float in [-4.5, 0.0, 4.5]:
			Parts._mi_box(ext, m_limed, Vector3(tx + bmx, 36.8, 129.0), Vector3(2.4, 2.6, 1.8), lmask, Vector3.ZERO, false)

	# Organic deeply-rooted tropical mountain ridges & forested coastal headlands across Lake Qiblai (bottom <= -10 m!)
	var ridges := [
		[-85.0,  6.0, -152.0, 26.0, 74.0, 36.0, m_hill],
		[-18.0,  9.5, -166.0, 30.0, 84.0, 42.0, m_hill],
		[ 58.0,  5.5, -158.0, 22.0, 68.0, 34.0, m_hill],
		[155.0, 12.0, -182.0, 34.0, 96.0, 52.0, m_far],
		[245.0, 18.0, -168.0, 42.0, 114.0, 64.0, m_far],
		[268.0, 11.0,  -45.0, 32.0, 92.0, 46.0, m_far],
		[255.0, 13.5,   72.0, 36.0, 102.0, 52.0, m_far],
	]
	for ri in ridges.size():
		var rg: Array = ridges[ri]
		Parts._mi_cyl(ext, rg[6] as Material, Vector3(float(rg[0]), float(rg[1]) - float(ri) * 0.25, float(rg[2])), float(rg[3]), float(rg[4]), float(rg[5]), lmask, Vector3.ZERO, 12, false)

	# ---- 6. Pierhead Warm Oil-Lantern Lights (3 OmniLight3D within budget; boosted warmly at night!)
	var l_p1: OmniLight3D = z.call("lamp", Vector3(18.0, 6.2, -8.2), Color(1.00, 0.72, 0.34), 3.6, 22.0, false)
	var l_p2: OmniLight3D = z.call("lamp", Vector3(34.0, 7.6, -4.5), Color(1.00, 0.76, 0.38), 5.2, 28.0, true)
	var l_p3: OmniLight3D = z.call("lamp", Vector3(47.0, 6.8, -2.5), Color(1.00, 0.72, 0.34), 3.8, 22.0, false)
	z.set_meta("pier_lamps", [
		{"light": l_p1, "base": 3.6},
		{"light": l_p2, "base": 5.2},
		{"light": l_p3, "base": 3.8},
	])

	# ---- 7. Interactive Prompts ([E] & [Alt] — wired with 3D shapes so [Alt] draws golden outlines!)
	z.call("u", "wharf_crane", Vector3(34.0, 4.9, -4.4), "Operate the Opal & Bullion Wharf Crane Winch", func() -> void:
		host.call("action_operate_crane")
	, "use", {"reach": 4.2, "shapes": [crane_rig["pivot"], crane_rig["load"]]})
	z.call("u", "mooring_capstan", Vector3(47.6, 4.7, -6.8), "Haul the Pierhead Mooring Capstan", func() -> void:
		host.call("action_haul_capstan")
	)
	z.call("u", "flag_hoist", Vector3(10.5, 3.8, -7.8), "Hoist Harbour Signal-Flag Pennants", func() -> void:
		host.call("action_cycle_signal_flags")
	, "use", {"shapes": [flag_rig["flag"], flag_rig["pennant"]]})
	z.call("u", "gihon_barge", Vector3(34.0, 4.2, -9.2), "Inspect the Moored Gihon Bullion Barge", func() -> void:
		host.call("note", "gihon_barge")
	, "look", {"reach": 4.4})
