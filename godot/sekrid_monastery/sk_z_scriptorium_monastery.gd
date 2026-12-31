extends RefCounted
## ZONE V: scriptorium_monastery — ABBOT'S TEA CLOISTER, SPECULUM MIRROR-POLISHING WORKSHOP,
## MONASTIC BUTTER-TEA KITCHEN & REFECTORY (+2.4 m), EAST STAIRWELL & UPPER PILGRIM DORMITORY (+7.2 m)!
## Houses:
##   - Abbot's sunlit monsoon Tea Cloister & Audience Verandah (Gate sekrid.oath_stone_night_vigil!)
##   - Speculum Mirror-Polishing Bench (Cross-Zone Link #3 -> burnish silver-tin mirror disc!)
##   - Knotted Tally-Cord Scriptorium & Abbot's Crimson Dispatch Trade Chest (KMoney wares!)
##   - Monastic Kitchen Hearth with copper cauldron, coopered butter-tea churns & teak refectory tables!
##   - Solid 0.50 m slab separating +2.4 m ground floor (ceiling +6.7 m) from +7.2 m Upper Pilgrim Dormitory
##     & Badgir Breeze Gallery overlooking the sunlit Rayed-Eye Quadrangle!
## Split cleanly across z = -22.0 for airtight E-W Transverse Section Cut (Shot 20)!

const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Ground Floor Slabs at y = +2.40 m (split cleanly at z = -22.0 across mirror_workshop!)
	k.call("bx", "sk.trav", Vector3(25.0, 1.70,  -5.0), Vector3(14.0, 1.40, 22.0), true)
	k.call("bx", "sk.trav", Vector3(23.0, 1.70, -19.0), Vector3(18.0, 1.40,  6.0), true)
	k.call("bx", "sk.trav", Vector3(23.0, 1.70, -25.0), Vector3(18.0, 1.40,  6.0), true)
	k.call("bx", "sk.sand", Vector3(23.0, 1.70, -33.0), Vector3(18.0, 1.40, 10.0), true)
	k.call("bx", "sk.sand", Vector3(35.0, 1.70,  -6.0), Vector3( 6.0, 1.40, 20.0), true)
	# Continuous bedrock poché beneath Zone V ground floor (clear of beacon_liaison_alcove X[14..22] Z[-6..+6]!)
	k.call("bx", "sk.poche", Vector3(23.0, -1.70, -22.0), Vector3(18.0, 5.40, 12.4), false)
	k.call("bx", "sk.poche", Vector3(23.0, -1.70, -33.0), Vector3(18.0, 5.40, 10.0), false)
	k.call("bx", "sk.poche", Vector3(27.0, -1.70,  -5.0), Vector3(10.0, 5.40, 22.0), false)
	k.call("bx", "sk.poche", Vector3(35.0, -1.70,  -6.0), Vector3( 6.0, 5.40, 20.0), false)
	k.call("bx", "sk.poche", Vector3(23.0,  1.68, -21.98), Vector3(17.8, 1.32, 0.14), false)

	# ---- 2. Ground Floor Perimeter & Partition Walls (y = 2.4..6.7 m -> h = 4.3 m; 0.50 m slab under +7.2 m!)
	# South wall of abbot_tea_cloister (z = +6.0, x = +18..+32)
	k.call("wall", "sk.lime", Vector3(18.0, 2.4,   6.0), Vector3(32.0, 2.4,   6.0), 4.3, 0.60, [])
	# Upper fascia strip over Zone II Kora East roof (x = +18.0, y = 6.02..6.70)
	k.call("bx",   "sk.lime", Vector3(18.0, 6.36, -5.0), Vector3(0.60, 0.68, 22.0), true)
	# Partition between abbot_tea_cloister & mirror_workshop (owns z = -16.0, x = +14..+32!)
	k.call("wall", "sk.lime", Vector3(14.0, 2.4, -16.0), Vector3(32.0, 2.4, -16.0), 4.3, 0.60, [
		{"u": 10.0, "w": 3.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Partition between mirror_workshop & butter_tea_refectory (z = -28.0, x = +14..+32)
	k.call("wall", "sk.lime", Vector3(14.0, 2.4, -28.0), Vector3(32.0, 2.4, -28.0), 4.3, 0.60, [
		{"u": 10.0, "w": 3.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Close short west side of butter_tea_refectory (x = +14.0, z = -38..-32; Zone III owns z=-32..-16!)
	k.call("wall", "sk.lime", Vector3(14.0, 2.4, -38.0), Vector3(14.0, 2.4, -32.0), 4.3, 0.60, [])
	# North exterior wall of butter_tea_refectory (z = -38.0, x = +14..+32) with monsoon breeze windows!
	k.call("wall", "sk.crimson", Vector3(14.0, 2.4, -38.0), Vector3(32.0, 2.4, -38.0), 4.3, 0.65, [
		{"u":  5.0, "w": 2.4, "y": 1.25, "h": 2.00, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 2.4, "y": 1.25, "h": 2.00, "orders": 1, "head": "point"},
	])
	# Pierced teak lattice screens in the refectory's two north windows (they look straight onto the wadi crag)
	for wx: float in [19.0, 27.0]:
		for bi in 5:
			k.call("bx", "sk.teak", Vector3(wx - 0.80 + float(bi) * 0.40, 4.33, -38.0), Vector3(0.06, 1.46, 0.09), false)
		for hy: float in [4.02, 4.52, 5.00]:
			k.call("bx", "sk.cedar", Vector3(wx, hy, -38.01), Vector3(2.30, 0.05, 0.07), false)
	# East wall separating Tea Cloister & Workshop from East Stairwell & hillside (x = +32.0, z = -38..+6)
	k.call("wall", "sk.crimson", Vector3(32.0, 2.4, -38.0), Vector3(32.0, 2.4, -16.0), 4.3, 0.65, [
		{"u":  5.0, "w": 2.4, "y": 1.25, "h": 2.00, "orders": 1, "head": "point"},
		{"u": 16.0, "w": 2.4, "y": 1.25, "h": 2.00, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.lime", Vector3(32.0, 2.4, -16.0), Vector3(32.0, 2.4, 6.0), 4.3, 0.60, [
		{"u": 10.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("bx", "sk.poche", Vector3(32.0, 4.55, -21.98), Vector3(0.46, 4.20, 0.14), false)

	# ---- 3. Solid 0.50 m Floor/Ceiling Slab at y = +6.70..+7.20 m (supports Upper Pilgrim Dormitory!)
	# Split cleanly at z = -22.0 for airtight E-W section cut (Shot 20)!
	k.call("bx", "sk.teak", Vector3(25.0, 6.95,  -6.0), Vector3(14.4, 0.50, 24.4), true)
	k.call("bx", "sk.teak", Vector3(23.0, 6.95, -19.0), Vector3(18.4, 0.50,  6.0), true)
	k.call("bx", "sk.teak", Vector3(23.0, 6.95, -25.0), Vector3(18.4, 0.50,  6.0), true)
	k.call("bx", "sk.poche", Vector3(23.0, 6.95, -21.98), Vector3(18.0, 0.42, 0.14), false)
	# Refectory roof (single-storey wing north of Dormitory: z = -38..-28, y = +6.70 m + red monsoon eaves!)
	k.call("bx", "sk.teak",     Vector3(23.0, 6.82, -33.0), Vector3(18.4, 0.24, 10.4), true)
	k.call("bx", "sk.eave.red", Vector3(23.2, 7.08, -33.0), Vector3(19.6, 0.26, 11.4), false)
	# Low red-tiled eave skirt covering x = +14..+18 west of Upper Dormitory (z = -28..-16, y = +7.26 m)
	k.call("bx", "sk.eave.red", Vector3(16.0, 7.32, -22.0), Vector3(4.2, 0.22, 12.2), false)

	# ---- 4. EAST MONASTIC SWITCHBACK STAIRWELL (X[32..38], Z[-16..+4], +2.40 -> +7.20 m, 30 risers!)
	k.call("wall", "sk.crimson", Vector3(38.0, 2.4, -16.0), Vector3(38.0, 2.4,  4.0), 9.0, 0.65, [
		{"u": 10.0, "w": 2.2, "y": 4.2, "h": 2.6, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.crimson", Vector3(32.0, 2.4, -16.0), Vector3(38.0, 2.4, -16.0), 9.0, 0.60, [])
	k.call("wall", "sk.crimson", Vector3(32.0, 2.4,   4.0), Vector3(38.0, 2.4,   4.0), 9.0, 0.60, [])
	k.call("bx", "sk.teak",     Vector3(35.0, 11.52, -6.0), Vector3(6.6, 0.24, 20.6), true)
	k.call("bx", "sk.eave.red", Vector3(35.0, 11.78, -6.0), Vector3(7.4, 0.26, 21.4), false)
	# Flight 1 (West lane x=33.5): climbs North z=-7.2 -> z=-11.55 (+2.40 -> +4.80 m, 15 risers @ 16.0 cm!)
	k.call("stair_flight", "sk.sand", Vector3(33.5, 2.40, -7.20), Vector3(33.5, 4.80, -11.55), 2.5, 15)
	# Mid landing at +4.80 m (z = -15.4 .. -11.55) supported by solid timber-cased piers
	k.call("bx", "sk.sand", Vector3(35.0, 4.66, -13.5), Vector3(5.6, 0.28, 4.0), true)
	k.call("bx", "sk.teak", Vector3(33.5, 3.50, -14.2), Vector3(0.50, 2.20, 0.50), true)
	k.call("bx", "sk.teak", Vector3(36.5, 3.50, -14.2), Vector3(0.50, 2.20, 0.50), true)
	# Flight 2 (East lane x=36.5): climbs South z=-11.55 -> z=-7.20 (+4.80 -> +7.20 m, 15 risers @ 16.0 cm!)
	k.call("stair_flight", "sk.sand", Vector3(36.5, 4.80, -11.55), Vector3(36.5, 7.20, -7.20), 2.5, 15)
	# Upper landing at +7.20 m (z = -7.20 .. -3.40) linking cleanly West into Pilgrim Dormitory!
	k.call("bx", "sk.sand", Vector3(35.0, 7.06, -5.30), Vector3(5.8, 0.28, 3.80), true)
	k.call("bx", "sk.teak", Vector3(36.5, 4.70, -4.40), Vector3(0.50, 4.60, 0.50), true)
	# Solid guardrail along open drop of upper landing
	k.call("bx", "sk.teak", Vector3(35.0, 7.72, -3.45), Vector3(5.4, 1.04, 0.22), true)

	# ---- 5. UPPER PILGRIM DORMITORY, MONKS' CELLS & BADGIR BREEZE GALLERY (X[18..32], Z[-28..+4], y=+7.2..+11.4 m!)
	# West arcade wall (x = +18.0) overlooking the sunlit Rayed-Eye Quadrangle & Dukhang Gilded Crown!
	k.call("wall", "sk.crimson", Vector3(18.0, 7.2, -28.0), Vector3(18.0, 7.2, 4.0), 4.2, 0.60, [
		{"u":  5.0, "w": 2.6, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 2.6, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
		{"u": 21.0, "w": 2.6, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
		{"u": 27.5, "w": 2.6, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
	])
	# East wall (x = +32.0): upper doorway from East Stairwell at z = -6.0!
	k.call("wall", "sk.crimson", Vector3(32.0, 7.2, -28.0), Vector3(32.0, 7.2, 4.0), 4.2, 0.60, [
		{"u":  6.0, "w": 2.4, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
		{"u": 22.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	], true) # underside capped: it stands over the gap above the stairwell wall
	# North wall (z = -28.0, x = +18..+32); Zone VI owns south wall z = +4.0 at +7.2 m!
	k.call("wall", "sk.crimson", Vector3(18.0, 7.2, -28.0), Vector3(32.0, 7.2, -28.0), 4.2, 0.60, [
		{"u": 7.0, "w": 2.8, "y": 1.15, "h": 2.10, "orders": 1, "head": "point"},
	])
	# Dormitory ceiling & sweeping red-tiled monsoon roof (top <= +12.1 m -> clears +14.8 m Belfry!)
	k.call("bx", "sk.teak",     Vector3(25.0, 11.52, -12.0), Vector3(14.6, 0.24, 32.4), true)
	k.call("bx", "sk.eave.red", Vector3(25.0, 11.82, -12.0), Vector3(16.6, 0.30, 34.0), false)
	k.call("bx", "sk.poche",    Vector3(18.0,  9.30, -21.98), Vector3(0.46, 4.10, 0.14), false)
	k.call("bx", "sk.poche",    Vector3(32.0,  9.30, -21.98), Vector3(0.46, 4.10, 0.14), false)
	# Passive Badgir monsoon breeze shaft anchored solidly into roof slab (+11.44..+13.94 m -> ZERO gap & ZERO coplanar!)
	Parts.badgir_shaft(k, Vector3(25.0, 0.0, -24.5), 11.44, 13.94, 2.4)

	# Exposed monsoon-teak ceiling tie-beams + carved wooden wall corbels across Workshop, Refectory & Dormitory!
	for rx_w: float in [17.5, 22.5, 27.5]:
		k.call("bx", "sk.cedar", Vector3(rx_w, 6.46, -22.0), Vector3(0.28, 0.26, 11.2), false)
		k.call("bx", "sk.teak",  Vector3(rx_w, 6.24, -16.62), Vector3(0.32, 0.24, 0.52), false)
		k.call("bx", "sk.teak",  Vector3(rx_w, 6.24, -27.38), Vector3(0.32, 0.24, 0.52), false)
		k.call("bx", "sk.cedar", Vector3(rx_w, 6.46, -33.0), Vector3(0.28, 0.26,  9.2), false)
		k.call("bx", "sk.teak",  Vector3(rx_w, 6.24, -28.62), Vector3(0.32, 0.24, 0.52), false)
		k.call("bx", "sk.teak",  Vector3(rx_w, 6.24, -37.38), Vector3(0.32, 0.24, 0.52), false)
	for bz_d: float in [-23.0, -17.0, -11.0, -5.0, 0.5]:
		k.call("bx", "sk.cedar", Vector3(25.0, 11.22, bz_d), Vector3(13.2, 0.28, 0.30), false)
		k.call("bx", "sk.teak",  Vector3(18.62, 10.96, bz_d), Vector3(0.56, 0.28, 0.34), false)
		k.call("bx", "sk.teak",  Vector3(31.38, 10.96, bz_d), Vector3(0.56, 0.28, 0.34), false)

	# ---- 6. INTERIOR FURNISHING: ABBOT'S TEA CLOISTER, MIRROR WORKSHOP, KITCHEN & DORMITORY!
	# (A) Abbot's Tea Cloister & Audience Room (X[18..32], Z[-16..+6], y=+2.4 m)
	k.call("bx", "sk.rug", Vector3(25.0, 2.416, -5.0), Vector3(7.6, 0.022, 11.0), false)
	k.call("bx", "sk.teak", Vector3(25.0, 2.74, -5.0), Vector3(2.8, 0.68, 1.4), true)
	k.call("bx", "sk.oak",  Vector3(25.0, 3.10, -5.0), Vector3(2.9, 0.06, 1.5), false)
	# Steaming brass butter-tea samovar pot & celadon cups on Abbot's low audience table
	k.call("cyl", "sk.brass",   Vector3(25.0, 3.34, -5.0), 0.18, 0.42, 12, false)
	k.call("cyl", "sk.celadon", Vector3(24.3, 3.20, -4.7), 0.07, 0.10, 10, false)
	k.call("cyl", "sk.celadon", Vector3(25.7, 3.20, -5.3), 0.07, 0.10, 10, false)
	for cz: float in [-6.4, -3.6]:
		k.call("bx", "sk.saffron.c", Vector3(24.2, 2.50, cz), Vector3(0.88, 0.14, 0.72), false)
		k.call("bx", "sk.saffron.c", Vector3(25.8, 2.50, cz), Vector3(0.88, 0.14, 0.72), false)
	Parts.writing_desk(k, Vector3(25.0, 2.40, 3.6), 3.0)

	# (B) Speculum Mirror-Polishing Workshop & Tally-Cord Scriptorium (X[14..32], Z[-28..-16], y=+2.4 m)
	var polish_wheel: Node3D = Parts.mirror_polishing_bench(k, z, Vector3(21.5, 2.40, -22.0), lmask)
	Parts.tally_cord_rack(k, Vector3(27.5, 2.40, -16.65), 4.6)
	Parts.writing_desk(k, Vector3(28.5, 2.40, -22.0), 2.2)
	Parts.archival_chest(k, Vector3(17.2, 2.40, -26.2), "sk.carv.w", "sk.gilt") # Abbot's Dispatch & Mirror Trade Chest!
	# Wall Peg-Rack of 4 Gleaming Finished Silvered Speculum Signal Mirrors along North Workshop Wall (clearly visible in Shot 12!)
	k.call("bx", "sk.teak", Vector3(28.2, 4.35, -27.58), Vector3(4.2, 0.14, 0.12), false)
	var mats_ref: RefCounted = z.get("mats")
	var m_sp: Material = mats_ref.call("mat", "sk.speculum") as Material
	var m_gt: Material = mats_ref.call("mat", "sk.gilt") as Material
	for mr_i in 4:
		var mx := 26.7 + float(mr_i) * 1.00
		var mfrm := MeshInstance3D.new()
		var mfcm := CylinderMesh.new(); mfcm.top_radius = 0.34; mfcm.bottom_radius = 0.34; mfcm.height = 0.05; mfcm.radial_segments = 16
		mfrm.mesh = mfcm; mfrm.material_override = m_gt
		mfrm.position = Vector3(mx, 4.35, -27.46); mfrm.rotation = Vector3(PI * 0.5, 0.0, 0.0); mfrm.layers = lmask
		z.add_child(mfrm)
		var mdisc := MeshInstance3D.new()
		var mdcm := CylinderMesh.new(); mdcm.top_radius = 0.28; mdcm.bottom_radius = 0.28; mdcm.height = 0.06; mdcm.radial_segments = 16
		mdisc.mesh = mdcm; mdisc.material_override = m_sp
		mdisc.position = Vector3(mx, 4.35, -27.44); mdisc.rotation = Vector3(PI * 0.5, 0.0, 0.0); mdisc.layers = lmask
		z.add_child(mdisc)
	# Workshop wall cabinet of spare silvered speculum mirror blanks & crimson rouge jars!
	k.call("bx", "sk.teak", Vector3(31.2, 3.65, -25.2), Vector3(0.70, 2.50, 3.40), true)
	for sh_i in 3:
		k.call("bx", "sk.oak", Vector3(31.0, 3.00 + float(sh_i) * 0.72, -25.2), Vector3(0.76, 0.08, 3.20), false)
		k.call("cyl", "sk.speculum", Vector3(30.95, 3.16 + float(sh_i) * 0.72, -24.4), 0.24, 0.06, 14, false)
		k.call("cyl", "sk.crimson",  Vector3(30.95, 3.18 + float(sh_i) * 0.72, -26.0), 0.14, 0.24, 10, false)
	z.set_meta("polish_wheel", polish_wheel)

	# (C) Monastic Kitchen & Butter-Tea Refectory (X[14..32], Z[-38..-28], y=+2.4 m)
	Parts.butter_tea_hearth(k, Vector3(26.5, 2.40, -36.5), z, lmask)
	Parts.refectory_table(k, Vector3(19.5, 2.40, -33.2), 4.2)
	Parts.archival_chest(k, Vector3(16.2, 2.40, -36.4), "sk.oak", "sk.brass")
	# Genuine legged refectory benches aligned cleanly to seated monks' exact positions (ZERO clipping!)
	Parts.legged_bench(k, Vector3(19.5, 2.40, -31.65), 4.0)
	Parts.legged_bench(k, Vector3(19.5, 2.40, -34.75), 4.0)
	# Prominent brass-banded coopered wooden Dongmo butter-tea churn standing ready right beside the Refectory table!
	var dc_p := Vector3(22.45, 2.40, -33.2)
	k.call("cyl", "sk.oak",   dc_p + Vector3(0.0, 0.60, 0.0), 0.22, 1.20, 14, true)
	k.call("cyl", "sk.brass", dc_p + Vector3(0.0, 0.26, 0.0), 0.236, 0.055, 14, false)
	k.call("cyl", "sk.brass", dc_p + Vector3(0.0, 0.64, 0.0), 0.236, 0.055, 14, false)
	k.call("cyl", "sk.brass", dc_p + Vector3(0.0, 1.02, 0.0), 0.236, 0.055, 14, false)
	k.call("cyl", "sk.teak",  dc_p + Vector3(0.0, 1.44, 0.0), 0.036, 0.66, 8, false)
	k.call("bx",  "sk.oak",   dc_p + Vector3(0.0, 1.76, 0.0), Vector3(0.32, 0.06, 0.07), false)
	for cask_z: float in [-30.4, -31.6, -32.8]:
		k.call("cyl", "sk.oak",   Vector3(30.8, 2.84, cask_z), 0.34, 0.88, 12, true)
		k.call("cyl", "sk.brass", Vector3(30.8, 2.60, cask_z), 0.36, 0.05, 12, false)
		k.call("cyl", "sk.brass", Vector3(30.8, 3.08, cask_z), 0.36, 0.05, 12, false)
	k.call("bx", "sk.teak", Vector3(27.8, 3.60, -28.65), Vector3(3.6, 2.20, 0.56), true)
	for pi_k in 4:
		k.call("cyl", "sk.terra", Vector3(26.5 + float(pi_k) * 0.85, 3.62, -28.60), 0.16, 0.32, 10, false)

	# (D) Upper Pilgrim Dormitory & Monks' Cells (X[18..32], Z[-28..+4], y=+7.2 m)
	# Warm travertine deck infill over teak structural slab + full charpoy beds + woven bamboo privacy screens!
	k.call("bx", "sk.sand", Vector3(25.0, 7.212, -12.0), Vector3(12.8, 0.020, 30.8), false)
	for dz: float in [-23.5, -18.5, -13.5, -8.5, -1.5]:
		Parts.dormitory_cot(k, Vector3(20.2, 7.20, dz))
		k.call("cyl", "sk.terra", Vector3(21.4, 7.42, dz - 0.85), 0.13, 0.38, 10, false)
		if dz < -10.0 or dz > -3.0:
			Parts.dormitory_cot(k, Vector3(29.8, 7.20, dz))
			k.call("cyl", "sk.terra", Vector3(28.6, 7.42, dz - 0.85), 0.13, 0.38, 10, false)
	# Woven bamboo & carved teak bay privacy screens dividing the sleeping alcoves gracefully!
	for sz_scr: float in [-21.0, -16.0, -11.0, -4.8]:
		k.call("bx", "sk.teak", Vector3(20.4, 8.15, sz_scr), Vector3(2.40, 1.88, 0.09), true)
		k.call("bx", "sk.reed", Vector3(20.4, 8.15, sz_scr), Vector3(2.16, 1.62, 0.12), false)
		if sz_scr < -10.0 or sz_scr > -6.0:
			k.call("bx", "sk.teak", Vector3(29.6, 8.15, sz_scr), Vector3(2.40, 1.88, 0.09), true)
			k.call("bx", "sk.reed", Vector3(29.6, 8.15, sz_scr), Vector3(2.16, 1.62, 0.12), false)
	# Central Dormitory woven runner & communal pilgrim filtered-water & brass tea-urn stand
	k.call("bx", "sk.reed", Vector3(25.0, 7.232, -12.0), Vector3(3.0, 0.020, 26.0), false)
	k.call("cyl", "sk.teak",  Vector3(25.0, 7.56, -15.8), 0.42, 0.72, 12, true)
	k.call("cyl", "sk.oak",   Vector3(25.0, 7.95, -15.8), 0.48, 0.06, 12, false)
	k.call("cyl", "sk.brass", Vector3(25.0, 8.18, -15.8), 0.18, 0.42, 12, false)
	# Warm brass wall oil-sconces rhythmically lining the dormitory window piers
	for z_sc: float in [-19.0, -11.0, -3.0]:
		k.call("bx",  "sk.brass",       Vector3(18.42, 9.20, z_sc), Vector3(0.24, 0.08, 0.14), false)
		k.call("cyl", "sk.glow.candle", Vector3(18.50, 9.34, z_sc), 0.05, 0.14, 8, false)
		k.call("bx",  "sk.brass",       Vector3(31.58, 9.20, z_sc), Vector3(0.24, 0.08, 0.14), false)
		k.call("cyl", "sk.glow.candle", Vector3(31.50, 9.34, z_sc), 0.05, 0.14, 8, false)

	# ---- 7. Warm Teak-and-Brass Monastery Lanterns (4 lamps within budget!)
	for ls: Array in [
		[Vector3(25.0, 5.85,  -5.0), 6.68, false], # Abbot's Tea Cloister
		[Vector3(21.5, 5.85, -22.0), 6.68, true],  # Speculum Mirror-Polishing Workshop
		[Vector3(23.5, 5.85, -33.5), 6.68, false], # Butter-Tea Kitchen & Refectory
		[Vector3(25.0, 10.55,-12.0), 11.40, false],# Upper Pilgrim Dormitory
	]:
		var lp: Vector3 = ls[0]
		Parts.hanging_lamp(z, lp, float(ls[1]), "sk.glow.candle", "tea")
		z.call("lamp", lp - Vector3(0, 0.16, 0), Color(1.00, 0.72, 0.34), 5.0, 18.0, bool(ls[2]))

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "mirror_bench", Vector3(21.5, 3.5, -20.8), "Burnish a Silver-Tin Speculum Mirror Disc on the Polishing Bench", func() -> void:
		host.call("action_polish_speculum_mirror")
	, "use", {"shapes": [polish_wheel]})
	z.call("u", "abbot_dispatch_chest", Vector3(17.2, 3.2, -25.4), "Open the Abbot's Crimson Dispatch & Mirror Trade Chest", func() -> void:
		host.call("action_open_abbot_trade_chest")
	, "loot")
	z.call("u", "abbot_tea_table", Vector3(25.0, 3.3, -4.0), "Pour Salted Butter-Tea at the Abbot's Tea Cloister Table", func() -> void:
		host.call("action_drink_butter_tea")
	, "use")
	z.call("u", "butter_tea_kitchen", Vector3(26.5, 3.6, -35.2), "Inspect the Monastic Kitchen Hearth & Butter-Tea Churns", func() -> void:
		host.call("open_chest", "refectory_larder_chest")
		host.call("note", "butter_tea_kitchen")
	, "loot")
	z.call("u", "pilgrim_dormitory", Vector3(22.0, 8.2, -13.5), "Rest at the Upper Pilgrim Dormitory & Badgir Breeze Gallery", func() -> void:
		host.call("note", "pilgrim_dormitory")
	, "look")
