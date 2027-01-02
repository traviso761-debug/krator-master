extends RefCounted
## ZONE VII: ab_cloister — CANTORS' & AZURE-DREAM MONKS' CLIFF CLOISTER (y = 0.0 / -1.6 m)!
## Houses:
##   - Azure-Dream Steward's Parlor (cobalt lotus dado, Blue-Lotus Herbarium w/ sculpted amphorae Gadget #16,
##     Pan-Prismarchy Guest Register & 8-Order Seal Box Gadget #17, council cushions council_1..4!)
##   - Damsel Cantors' Dulcimer Workshop & Stringing Bench (Gadget #15, dulcimer assembly clamp-jig,
##     spindle wire reels, chisel tool rack, wood-shaving basket, varnish flasks, seasoning cedar ribs!)
##   - 4 Pan-Prismarchy Visiting Delegate Guest Cells w/ mullioned east daylight slits!
##   - Vaulted Honey-and-Milk Cellar (-1.6 m, oak milk casks & sculpted terracotta honey amphorae!)
## Split cleanly across z = +3.0 for solid Shot 20 E-W Crest-Ridge Section Cut!

const Parts := preload("res://mt_abora/ab_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Continuous Floor Slabs (split cleanly at z = +3.0 for Shot 20 E-W Cut!)
	# All poché extends uniformly to y = -16.0 m and up +4 cm inside slab bottoms (ZERO hairline cracks!)
	k.call("bx", "ab.andesite", Vector3(34.0, -0.25, 16.0), Vector3(20.0, 0.50, 16.0), true)
	k.call("bx", "ab.poche",    Vector3(34.0, -8.23, 16.0), Vector3(19.80, 15.54, 15.80), false)
	k.call("bx", "ab.andesite", Vector3(34.0, -0.25, -2.5), Vector3(20.0, 0.50, 11.0), true)
	k.call("bx", "ab.andesite", Vector3(34.0, -0.25,  5.5), Vector3(20.0, 0.50,  5.0), true)
	k.call("bx", "ab.poche",    Vector3(34.0, -8.23, -2.5), Vector3(19.80, 15.54, 10.90), false)
	k.call("bx", "ab.poche",    Vector3(34.0, -8.23,  5.5), Vector3(19.80, 15.54,  4.90), false)
	k.call("bx", "ab.poche",    Vector3(34.0, -8.23,  2.94), Vector3(19.80, 15.54, 0.24), false)
	k.call("bx", "ab.andesite", Vector3(34.0, -0.25, -14.0), Vector3(20.0, 0.50, 12.0), true)
	k.call("bx", "ab.poche",    Vector3(34.0, -8.23, -14.0), Vector3(19.80, 15.54, 11.80), false)
	k.call("bx", "ab.basalt.d", Vector3(30.0, -1.85, -24.0), Vector3(12.0, 0.50, 8.0), true)
	k.call("bx", "ab.poche",    Vector3(30.0, -9.03, -24.0), Vector3(11.80, 13.94, 7.80), false)
	# Descending eastern volcanic mountain-flank poché off-frame for Shot 20 E-W Crest-Ridge Cut!
	Parts.poche_slope(z, mats_ref, Vector3(43.90, -0.46, -20.0), Vector3(96.0, -24.0, -20.0), -16.0, Vector3(0.0, 0.0, 44.0), lmask)

	# ---- 2. Cloister Enclosure & Partition Walls (Owns x = +24.0 for Z[-20..+24]!)
	# Walls rise +14 cm into roof soffit (4.14 m) -> ZERO outer eave sky-slits in Shot 20!
	k.call("wall", "ab.andesite", Vector3(24.0, 0.0, -20.0), Vector3(24.0, 0.0, 24.0), 4.14, 0.65, [
		{"u":  7.0, "w": 2.4, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
		{"u": 20.0, "w": 3.0, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
		{"u": 32.0, "w": 2.6, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
		{"u": 39.5, "w": 2.6, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
	])
	# Outer East Cliff Wall (x = +44.0) with focused mullioned daylight windows cleanly BETWEEN beam bays!
	k.call("wall", "ab.andesite", Vector3(44.0, 0.0, -20.0), Vector3(44.0, 0.0, 24.0), 4.14, 0.65, [
		{"u":  4.0, "w": 1.3, "y": 1.25, "h": 1.75, "orders": 1, "head": "point"},   # z = -16.0
		{"u":  9.5, "w": 1.3, "y": 1.25, "h": 1.75, "orders": 1, "head": "point"},   # z = -10.5
		{"u": 17.5, "w": 2.4, "y": 1.15, "h": 1.95, "orders": 1, "head": "point"},   # z =  -2.5
		{"u": 24.5, "w": 2.4, "y": 1.15, "h": 1.95, "orders": 1, "head": "point"},   # z =  +4.5
		{"u": 36.0, "w": 2.8, "y": 1.10, "h": 2.00, "orders": 1, "head": "point"},   # z = +16.0
	])
	Parts.window_mullions(k, Vector3(44.0, 2.12, -16.0), 1.3, 1.75, true, true)
	Parts.window_mullions(k, Vector3(44.0, 2.12, -10.5), 1.3, 1.75, true, true)
	Parts.window_mullions(k, Vector3(44.0, 2.12,  -2.5), 2.4, 1.95, true, true)
	Parts.window_mullions(k, Vector3(44.0, 2.12,   4.5), 2.4, 1.95, true, true)
	Parts.window_mullions(k, Vector3(44.0, 2.10,  16.0), 2.8, 2.00, true, true)
	# South outer wall (z = +24.0, X[+24..+44])
	k.call("wall", "ab.andesite", Vector3(24.0, 0.0, 24.0), Vector3(44.0, 0.0, 24.0), 4.14, 0.65, [
		{"u": 10.0, "w": 2.4, "y": 1.15, "h": 1.95, "orders": 1, "head": "point"},
	])
	Parts.window_mullions(k, Vector3(34.0, 2.12, 24.0), 2.4, 1.95, false, true)
	k.call("wall", "ab.andesite", Vector3(24.0, -1.6, -20.0), Vector3(44.0, -1.6, -20.0), 5.74, 0.60, [
		{"u": 5.0, "w": 2.4, "y": -0.02, "h": 4.52, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.basalt", Vector3(24.0, -1.6, -28.0), Vector3(24.0, -1.6, -20.0), 3.92, 0.60, [])
	k.call("wall", "ab.basalt", Vector3(36.0, -1.6, -28.0), Vector3(36.0, -1.6, -20.0), 3.92, 0.60, [])
	k.call("wall", "ab.basalt", Vector3(24.0, -1.6, -28.0), Vector3(36.0, -1.6, -28.0), 3.92, 0.60, [])
	k.call("wall", "ab.plaster", Vector3(24.0, 0.0,  8.0), Vector3(44.0, 0.0,  8.0), 4.02, 0.50, [
		{"u": 7.0, "w": 2.4, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.plaster", Vector3(24.0, 0.0, -8.0), Vector3(44.0, 0.0, -8.0), 4.02, 0.50, [
		{"u": 7.0, "w": 2.4, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
	])
	# Corner quoins & Section-Cut-Only wall poché cores at z = +2.94!
	for qx: float in [24.0, 44.0]:
		for qz: float in [-20.0, -8.0, 8.0, 24.0]:
			k.call("bx", "ab.basalt.d", Vector3(qx, 2.02, qz), Vector3(0.84, 4.04, 0.84), true)
	Parts.cut_poche(z, mats_ref, Vector3(24.0, 2.02, 2.94), Vector3(0.42, 4.04, 0.24), lmask)
	Parts.cut_poche(z, mats_ref, Vector3(44.0, 2.02, 2.94), Vector3(0.42, 4.04, 0.24), lmask)

	# ---- 3. Timber-Basalt Roof Slabs & FULL COFFERED MONASTERY CEILING GRID (split ONLY at z = 3.0 for E-W cut!)
	k.call("bx", "ab.walnut", Vector3(34.0, 4.14,  13.65), Vector3(20.7, 0.28, 21.3), true)
	k.call("bx", "ab.tuff.d", Vector3(34.0, 4.34,  13.65), Vector3(19.9, 0.14, 20.6), false)
	k.call("bx", "ab.walnut", Vector3(34.0, 4.14,  -2.5), Vector3(20.7, 0.28, 11.0), true)
	k.call("bx", "ab.tuff.d", Vector3(34.0, 4.34,  -2.5), Vector3(19.9, 0.14, 10.6), false)
	Parts.cut_poche(z, mats_ref, Vector3(34.0, 4.22, 2.94), Vector3(20.4, 0.38, 0.24), lmask)
	k.call("bx", "ab.walnut", Vector3(34.0, 4.14, -14.0), Vector3(20.7, 0.28, 12.4), true)
	k.call("bx", "ab.tuff.d", Vector3(34.0, 4.34, -14.0), Vector3(19.9, 0.14, 11.8), false)
	k.call("bx", "ab.basalt.d", Vector3(30.0, 2.34, -24.25), Vector3(12.3, 0.28, 8.20), true)
	k.call("bx", "ab.turf",     Vector3(30.0, 2.56, -24.25), Vector3(11.6, 0.18, 7.60), false)
	# Rhythmic E-W Corbelled Tie-Beams EVERY ~3.4-4.0 m landing strictly on masonry wall pilasters BETWEEN windows!
	# Parlor (win z=16.0): 10.2, 13.4, 18.6, 21.8 | Workshop (wins z=-2.5, +4.5): -5.8, -0.5, +2.0, +6.6 | Cells: -13.2, -18.2
	for bz: float in [10.2, 13.4, 18.6, 21.8, -5.8, -0.5, 2.0, 6.6, -13.2, -18.2]:
		Parts.corbelled_beam(k, Vector3(34.0, 3.74, bz), 19.2, true, "ab.walnut", "ab.cedar")
		k.call("bx", "ab.basalt.d", Vector3(43.52, 1.92, bz), Vector3(0.38, 3.84, 0.38), false)
		k.call("bx", "ab.basalt.d", Vector3(24.48, 1.92, bz), Vector3(0.38, 3.84, 0.38), false)
	# Transverse N-S Coffered Purlin Girders tying Parlor & Workshop partition posts squarely into the E-W beams!
	for px_g: float in [28.4, 34.0, 39.6]:
		Parts.corbelled_beam(k, Vector3(px_g, 3.84, 16.0), 15.2, false, "ab.cedar", "ab.walnut")
		Parts.corbelled_beam(k, Vector3(px_g, 3.84,  0.0), 15.2, false, "ab.cedar", "ab.walnut")

	# ---- 4. AZURE-DREAM STEWARD'S PARLOR (Z[+8..+24] — Gadgets #16 & #17, Rich Diplomatic Hospitality!)
	k.call("bx", "ab.azure", Vector3(43.62, 0.54, 16.0), Vector3(0.08, 1.04, 15.0), false)
	k.call("bx", "ab.gilt",  Vector3(43.60, 1.08, 16.0), Vector3(0.10, 0.06, 15.0), false)
	k.call("bx", "ab.azure", Vector3(34.0,  0.54, 23.62), Vector3(19.0, 1.04, 0.08), false)
	k.call("bx", "ab.gilt",  Vector3(34.0,  1.08, 23.60), Vector3(19.0, 0.06, 0.10), false)
	k.call("bx", "ab.azure", Vector3(37.6,  0.54,  8.34), Vector3(11.6, 1.04, 0.08), false)
	k.call("bx", "ab.gilt",  Vector3(37.6,  1.08,  8.36), Vector3(11.6, 0.06, 0.10), false)
	for px_p: float in [28.4, 34.0, 39.6]:
		k.call("bx", "ab.walnut", Vector3(px_p, 1.94, 8.32), Vector3(0.30, 3.84, 0.18), false)
		k.call("bx", "ab.walnut", Vector3(px_p, 1.94, 23.56), Vector3(0.30, 3.84, 0.18), false)
		Parts.wall_sconce(k, z, Vector3(px_p, 2.25, 23.42), Vector3(0.0, 0.0, -1.0), lmask)
	Parts.wall_sconce(k, z, Vector3(43.35, 2.25, 13.4), Vector3(-1.0, 0.0, 0.0), lmask)
	Parts.wall_sconce(k, z, Vector3(43.35, 2.25, 18.6), Vector3(-1.0, 0.0, 0.0), lmask)
	Parts.scroll_bookcase(k, Vector3(36.8, 0.0,  8.62), false, 3.4, 2.55)
	Parts.scroll_bookcase(k, Vector3(41.45, 0.0, 23.22), false, 3.1, 2.55)
	# Warm diplomatic hospitality chest w/ folded pilgrim cloaks along foreground north-west wall!
	k.call("bx", "ab.oak",    Vector3(27.0, 0.36, 22.8), Vector3(2.2, 0.72, 0.92), true)
	k.call("bx", "ab.wool.b", Vector3(26.5, 0.80, 22.8), Vector3(0.86, 0.18, 0.68), false)
	k.call("bx", "ab.wool.o", Vector3(27.6, 0.80, 22.8), Vector3(0.76, 0.16, 0.64), false)
	for bx_s: float in [30.2, 37.8]:
		k.call("bx", "ab.gilt",      Vector3(bx_s, 3.35, 23.52), Vector3(1.65, 0.08, 0.08), false)
		k.call("bx", "ab.azure.c",   Vector3(bx_s, 2.40, 23.54), Vector3(1.42, 1.82, 0.06), false)
		k.call("bx", "ab.saffron.c", Vector3(bx_s, 2.40, 23.50), Vector3(0.92, 1.24, 0.05), false)
	k.call("bx", "ab.cedar.plank", Vector3(34.0, 0.012, 16.0), Vector3(16.8, 0.018, 13.8), false)
	k.call("bx", "ab.rug",         Vector3(33.2, 0.028, 16.5), Vector3( 9.4, 0.020,  9.2), false)
	k.call("bx", "ab.rug",         Vector3(27.6, 0.024, 14.0), Vector3( 3.2, 0.018,  7.4), false)
	Parts.legged_table(k, Vector3(33.1, 0.0, 16.5), 3.4, 1.6, 0.56)
	k.call("bx",  "ab.azure.c", Vector3(33.1, 0.58, 16.5), Vector3(3.0, 0.025, 1.2), false)
	k.call("cyl", "ab.brass",   Vector3(33.1, 0.74, 16.5), 0.16, 0.28, 12, false)
	k.call("cyl", "ab.gilt",    Vector3(33.1, 0.90, 16.5), 0.09, 0.06, 10, false)
	for cx: float in [31.8, 34.4]:
		for cz: float in [14.2, 18.8]:
			k.call("bx", "ab.azure.c",   Vector3(cx, 0.09, cz), Vector3(0.84, 0.14, 0.84), true)
			k.call("bx", "ab.saffron.c", Vector3(cx, 0.17, cz), Vector3(0.62, 0.04, 0.62), false)
			k.call("cyl","ab.terra",     Vector3(cx, 0.65, 16.5 + (cz - 16.5) * 0.22), 0.07, 0.10, 10, false)
	# Twin low lacquered cedar side tea-stands beside the council cushions!
	for sx_t: float in [30.1, 36.2]:
		Parts.legged_table(k, Vector3(sx_t, 0.0, 16.5), 0.76, 0.76, 0.44, "ab.cedar", "ab.walnut")
		k.call("cyl", "ab.copper", Vector3(sx_t, 0.58, 16.5), 0.12, 0.26, 10, false)
		k.call("cyl", "ab.terra",  Vector3(sx_t, 0.50, 16.22), 0.06, 0.12, 8, false)
	for b_pt: Vector3 in [Vector3(26.4, 0.0, 20.4), Vector3(41.2, 0.0, 11.4), Vector3(36.8, 0.0, 21.2)]:
		Parts.bronze_brazier(k, z, b_pt, 0.92, lmask)
	# Blue-Lotus Herbarium & Tea Chest (Gadget #16) — set cleanly on solid NE wall pier (z = 11.4, CLEAR of z=16.0 window!)
	k.call("bx", "ab.walnut", Vector3(42.5, 1.05, 11.4), Vector3(0.86, 2.10, 2.80), true)
	k.call("bx", "ab.azure",  Vector3(42.02, 1.55, 11.4), Vector3(0.08, 0.88, 2.40), false)
	for hi in 3:
		var hmat := "ab.terra" if hi % 2 == 0 else "ab.azure"
		Parts.sculpted_amphora(k, Vector3(41.5, 0.0, 10.35 + float(hi) * 1.05), hmat, 0.82, true)
	# Pan-Prismarchy Guest Register & 8-Order Seal Box (Gadget #17) w/ rolled scrolls & beeswax taper!
	Parts.legged_table(k, Vector3(28.5, 0.0, 13.5), 2.10, 1.10, 0.82)
	k.call("bx",  "ab.azure.c", Vector3(28.5, 0.835, 13.5), Vector3(1.94, 0.02, 0.94), false)
	k.call("bx",  "ab.parch",   Vector3(28.0, 0.86,  13.5), Vector3(0.78, 0.05, 0.56), false)
	k.call("cyl", "ab.parch",   Vector3(27.6, 0.89,  13.85), 0.05, 0.42, 8, false)
	k.call("cyl", "ab.bronze",  Vector3(29.3, 0.90,  13.20), 0.07, 0.12, 8, false)
	Parts.tapered_flame(z, Vector3(29.3, 0.96, 13.20), 0.90, mats_ref.call("mat", "ab.wax") as Material, mats_ref.call("mat", "ab.glow.candle") as Material, lmask, true)
	var seal_mats := ["ab.spoke.blue", "ab.spoke.saffron", "ab.spoke.gold", "ab.spoke.crimson",
		"ab.spoke.violet", "ab.spoke.turquoise", "ab.spoke.white", "ab.spoke.green"]
	k.call("bx", "ab.walnut", Vector3(28.9, 0.88, 13.55), Vector3(0.56, 0.10, 0.42), false)
	for si in 8:
		var sx := 28.70 + float(si % 4) * 0.13
		var sz := 13.45 + float(si / 4) * 0.18
		k.call("cyl", seal_mats[si], Vector3(sx, 0.96, sz), 0.045, 0.06, 8, false)
	# Overhead task lantern right above Guest Register Desk!
	Parts.hanging_lamp(z, Vector3(28.5, 2.95, 13.5), 3.98, "ab.glow.fire", "ab.azure")

	# ---- 5. DAMSEL CANTORS' DULCIMER WORKSHOP & MASTER-LUTHIER HALL (Z[-8..+8] — Dense Craft Clutter!)
	k.call("bx", "ab.cedar",  Vector3(37.6, 0.62, -7.66), Vector3(11.6, 1.24, 0.08), false)
	k.call("bx", "ab.walnut", Vector3(37.6, 1.26, -7.62), Vector3(11.6, 0.08, 0.12), false)
	k.call("bx", "ab.cedar",  Vector3(37.6, 0.62,  7.66), Vector3(11.6, 1.24, 0.08), false)
	k.call("bx", "ab.walnut", Vector3(37.6, 1.26,  7.62), Vector3(11.6, 0.08, 0.12), false)
	for px_w: float in [28.4, 34.0, 39.6]:
		k.call("bx", "ab.walnut", Vector3(px_w, 1.94, -7.64), Vector3(0.28, 3.84, 0.16), false)
		k.call("bx", "ab.walnut", Vector3(px_w, 1.94,  7.64), Vector3(0.28, 3.84, 0.16), false)
		Parts.wall_sconce(k, z, Vector3(px_w, 2.25, -7.46), Vector3(0.0, 0.0,  1.0), lmask)
	Parts.wall_sconce(k, z, Vector3(43.35, 2.25, -0.5), Vector3(-1.0, 0.0, 0.0), lmask)
	Parts.wall_sconce(k, z, Vector3(43.35, 2.25,  2.0), Vector3(-1.0, 0.0, 0.0), lmask)
	# Wall-mounted finished & unfinished trapezoidal Dulcimer frames strictly on SOLID plaster bays (ZERO door overlap!)
	Parts.wall_dulcimer_display(k, z, Vector3(26.8, 2.28, -7.56), 0.0, lmask)
	Parts.wall_dulcimer_display(k, z, Vector3(37.4, 2.28, -7.56), 0.0, lmask)
	Parts.wall_dulcimer_display(k, z, Vector3(36.8, 2.28,  7.56), PI,  lmask)
	Parts.wall_dulcimer_display(k, z, Vector3(26.8, 2.28,  7.56), PI,  lmask)
	# Master luthier's chisel, mallet & tuning-hammer wall tool-board strictly on SOLID plaster pier x = 34.4 (CLEAR of x=31.0 arch door!)
	k.call("bx", "ab.walnut", Vector3(34.4, 2.12, -7.60), Vector3(2.30, 0.78, 0.08), false)
	for ti in 6:
		var tx := 33.45 + float(ti) * 0.38
		k.call("bx", "ab.cedar.l", Vector3(tx, 2.24, -7.52), Vector3(0.07, 0.26, 0.05), false)
		k.call("bx", "ab.iron",    Vector3(tx, 1.96, -7.52), Vector3(0.05, 0.28, 0.04), false)
	# Luthier's Scroll/Notation Cabinet + East Varnish, Shellac & Glue Trestle (low below window sill!)
	Parts.scroll_bookcase(k, Vector3(36.8, 0.0, 7.26), false, 3.4, 2.40)
	Parts.legged_table(k, Vector3(41.8, 0.0, -2.5), 1.2, 2.6, 0.78, "ab.cedar.plank", "ab.walnut")
	for vi in 4:
		var v_y := 0.78
		k.call("cyl", "ab.honey" if vi % 2 == 0 else "ab.terra", Vector3(41.8, v_y + 0.16, -3.4 + float(vi) * 0.62), 0.11, 0.30, 10, false)
		k.call("cyl", "ab.walnut", Vector3(41.8, v_y + 0.33, -3.4 + float(vi) * 0.62), 0.06, 0.06, 8, false)
	k.call("bx", "ab.cedar.plank", Vector3(34.0, 0.012,  0.0), Vector3(17.2, 0.018, 13.8), false)
	k.call("bx", "ab.rug",         Vector3(34.2, 0.028, -0.6), Vector3(10.2, 0.020,  8.6), false)
	k.call("bx", "ab.rug",         Vector3(28.8, 0.024,  2.6), Vector3( 4.2, 0.018,  4.8), false)

	# PRIMARY HIMALAYAN CEDAR LUTHIERS' STRINGING BENCH (Gadget #15) at (34.0, 0.0, 0.0)!
	Parts.legged_table(k, Vector3(34.0, 0.0, 0.0), 4.40, 1.38, 0.84, "ab.cedar.l", "ab.walnut")
	k.call("bx",  "ab.cedar",  Vector3(33.1, 0.94, 0.0), Vector3(1.66, 0.16, 0.90), false)
	k.call("bx",  "ab.walnut", Vector3(32.20, 0.99, 0.0), Vector3(0.14, 0.22, 1.08), false)
	k.call("bx",  "ab.walnut", Vector3(34.00, 0.99, 0.0), Vector3(0.14, 0.22, 1.08), false)
	for br_i in 5:
		k.call("bx", "ab.gilt", Vector3(33.1, 1.04, -0.28 + float(br_i) * 0.14), Vector3(1.52, 0.014, 0.014), false)
	for rsx: float in [32.72, 33.48]:
		k.call("cyl", "ab.azure", Vector3(rsx, 1.03, 0.0), 0.12, 0.02, 12, false)
	k.call("bx", "ab.walnut", Vector3(35.0, 0.90, -0.32), Vector3(1.26, 0.10, 0.34), false)
	for sp_i in 3:
		var sx_p := 34.56 + float(sp_i) * 0.42
		k.call("cyl", "ab.walnut", Vector3(sx_p, 1.16, -0.32), 0.028, 0.50, 8, false)
		k.call("cyl", "ab.brass" if sp_i % 2 == 0 else "ab.copper", Vector3(sx_p, 1.08, -0.32), 0.14, 0.24, 14, false)
		k.call("cyl", "ab.gilt",   Vector3(sx_p, 1.22, -0.32), 0.16, 0.03, 14, false)
	k.call("bx",  "ab.parch", Vector3(35.2, 0.86, 0.24), Vector3(0.76, 0.03, 0.46), false)

	# SECOND WEST FINISHING & SOUND-CARVING BENCH (28.8, 0.0, 2.8) w/ soundboard, coiled wire, hand plane, mallet & glue-pot!
	Parts.legged_table(k, Vector3(28.8, 0.0, 2.8), 2.80, 1.20, 0.82, "ab.cedar.l", "ab.walnut")
	k.call("bx",  "ab.cedar",   Vector3(28.1, 0.89, 2.82), Vector3(1.18, 0.10, 0.72), false)
	for sb_s in 4:
		k.call("bx", "ab.gilt", Vector3(28.1, 0.95, 2.60 + float(sb_s) * 0.14), Vector3(1.06, 0.014, 0.014), false)
	k.call("cyl", "ab.brass",   Vector3(28.85, 0.90, 3.12), 0.12, 0.16, 12, false)
	k.call("cyl", "ab.copper",  Vector3(29.15, 0.89, 3.14), 0.10, 0.14, 12, false)
	k.call("bx",  "ab.walnut",  Vector3(29.05, 0.89, 2.52), Vector3(0.32, 0.10, 0.12), false)
	k.call("bx",  "ab.iron",    Vector3(29.05, 0.96, 2.52), Vector3(0.06, 0.10, 0.08), false)
	k.call("cyl", "ab.cedar.l", Vector3(29.55, 0.88, 2.48), 0.055, 0.14, 8, false)
	k.call("bx",  "ab.parch",   Vector3(27.95, 0.85, 2.34), Vector3(0.46, 0.02, 0.24), false)
	k.call("cyl", "ab.iron",    Vector3(29.75, 0.89, 3.00), 0.18, 0.12, 10, false)
	k.call("cyl", "ab.ember",   Vector3(29.75, 0.86, 3.00), 0.12, 0.04, 10, false)
	k.call("cyl", "ab.copper",  Vector3(29.75, 1.04, 3.00), 0.14, 0.22, 12, false)
	k.call("cyl", "ab.brass",   Vector3(29.75, 1.18, 3.00), 0.04, 0.14, 8, false)
	# Turned luthier stools & twin woven wood-shaving baskets tucked naturally around BOTH benches!
	for st_p: Vector3 in [Vector3(28.8, 0.0, 1.65), Vector3(32.5, 0.0, -1.25), Vector3(35.4, 0.0, -1.25)]:
		k.call("cyl", "ab.walnut",  st_p + Vector3(0.0, 0.24, 0.0), 0.08, 0.48, 8, false)
		k.call("cyl", "ab.cedar.l", st_p + Vector3(0.0, 0.50, 0.0), 0.24, 0.06, 12, false)
	for bsk_p: Vector3 in [Vector3(31.2, 0.0, 0.72), Vector3(30.4, 0.0, 3.45)]:
		k.call("cyl", "ab.reed",    bsk_p + Vector3(0.0, 0.26, 0.0), 0.34, 0.52, 12, true)
		k.call("cyl", "ab.cedar.l", bsk_p + Vector3(0.0, 0.50, 0.0), 0.28, 0.10, 10, false)
	Parts.legged_bench(k, Vector3(34.0, 0.0, 1.52), 3.60, false)
	# Stacked finished dulcimer travel cases near west entry + Tall Timber Seasoning Rack on SOLID East pier (z=1.0, CLEAR of windows!)
	k.call("bx", "ab.walnut", Vector3(26.6, 0.24, 5.4), Vector3(1.55, 0.48, 0.92), true)
	k.call("bx", "ab.cedar",  Vector3(26.6, 0.66, 5.4), Vector3(1.38, 0.36, 0.80), false)
	k.call("bx", "ab.brass",  Vector3(26.6, 0.66, 4.98), Vector3(0.28, 0.10, 0.06), false)
	k.call("bx", "ab.walnut", Vector3(42.85, 1.12, 1.0), Vector3(0.68, 2.24, 2.60), true)
	for pl_i in 5:
		k.call("bx", "ab.cedar.l", Vector3(42.78, 1.16, 0.0 + float(pl_i) * 0.50), Vector3(0.46, 1.98, 0.14), false)
	# Seasoning Himalayan cedar acoustic rib rack along north wall + warm bronze workshop braziers!
	k.call("bx", "ab.walnut", Vector3(40.2, 1.10, -7.22), Vector3(3.6, 2.20, 0.58), true)
	for ri in 5:
		k.call("bx", "ab.cedar.l", Vector3(38.8 + float(ri) * 0.68, 1.15, -7.08), Vector3(0.14, 1.92, 0.34), false)
	for wb_pt: Vector3 in [Vector3(26.6, 0.0, -5.8), Vector3(41.4, 0.0, 5.2), Vector3(31.2, 0.0, 5.6)]:
		Parts.bronze_brazier(k, z, wb_pt, 0.92, lmask)
	# Extra hanging brass task lantern over West Finishing Bench!
	Parts.hanging_lamp(z, Vector3(28.8, 2.95, 2.8), 3.98, "ab.glow.candle", "ab.azure")

	# ---- 6. FOUR PAN-PRISMARCHY VISITING GUEST CELLS (Z[-20..-8], y = 0.0 m!)
	var cell_colors := ["ab.spoke.saffron", "ab.spoke.crimson", "ab.spoke.turquoise", "ab.spoke.violet"]
	for ci in 4:
		var cx := 34.4 + float(ci % 2) * 6.4
		var cz := -17.6 if ci < 2 else -10.4
		k.call("bx", "ab.walnut",   Vector3(cx - 2.6, 1.35, cz), Vector3(0.16, 2.70, 3.20), true)
		k.call("bx", "ab.cedar",    Vector3(cx, 0.28, cz), Vector3(2.20, 0.34, 1.24), true)
		k.call("bx", "ab.linen",    Vector3(cx, 0.50, cz), Vector3(2.06, 0.12, 1.12), false)
		k.call("bx", cell_colors[ci], Vector3(cx + 0.18, 0.58, cz), Vector3(1.48, 0.08, 1.04), false)
		Parts.legged_table(k, Vector3(cx + 1.85, 0.0, cz), 0.96, 0.72, 0.74)
		k.call("bx", "ab.parch", Vector3(cx + 1.85, 0.76, cz), Vector3(0.52, 0.03, 0.38), false)

	# ---- 7. VAULTED HONEY-AND-MILK CELLAR (-1.6 m, X[+24..+36], Z[-28..-20]!)
	k.call("stair_flight", "ab.sand", Vector3(29.0, 0.00, -19.85), Vector3(29.0, -1.60, -22.95), 2.3, 10)
	for r_i in 4:
		Parts.sculpted_amphora(k, Vector3(25.6 + float(r_i) * 1.20, -1.60, -26.8), "ab.terra", 1.05, true)
	for c_i in 3:
		var cz := -21.8 - float(c_i) * 1.90
		Parts.wood_cask(k, Vector3(34.6, -1.60, cz), 1.12, true)
	k.call("bx", "ab.oak", Vector3(32.2, -1.24, -26.8), Vector3(1.80, 0.72, 0.96), true)
	k.call("bx", "ab.wax", Vector3(32.2, -0.82, -26.8), Vector3(1.36, 0.14, 0.64), false)

	# ---- 8. Warm Cloister Oil Lamps (4 active lamps within 26-lamp total budget — generous warm reach!)
	Parts.hanging_lamp(z, Vector3(33.1, 3.05,  16.5), 3.98, "ab.glow.candle", "ab.azure")
	z.call("lamp", Vector3(33.1, 2.85,  16.5), Color(1.00, 0.78, 0.44), 5.6, 24.0, true)
	Parts.hanging_lamp(z, Vector3(34.0, 3.05,   0.0), 3.98, "ab.glow.fire",   "ab.azure")
	z.call("lamp", Vector3(34.0, 2.85,   0.0), Color(1.00, 0.80, 0.46), 5.8, 24.0, false)
	Parts.hanging_lamp(z, Vector3(34.0, 3.05, -14.0), 3.98, "ab.glow.candle", "ab.azure")
	z.call("lamp", Vector3(34.0, 2.85, -14.0), Color(1.00, 0.74, 0.38), 3.8, 18.0, false)
	Parts.wall_sconce(k, z, Vector3(35.55, 0.25, -24.0), Vector3(-1.0, 0.0, 0.0), lmask)
	z.call("lamp", Vector3(30.0, 1.35, -24.5), Color(1.00, 0.68, 0.30), 3.2, 15.0, false)

	# ---- 9. Interactive Prompts (Gadgets #15, #16, #17 + Council Tea Service!)
	z.call("u", "stringing_bench", Vector3(34.0, 1.1, 0.0),
		"Inspect Damsel Cantors' Dulcimer Stringing Bench",
		func() -> void: host.call("action_stringing_bench"), "use", {"reach": 4.0})
	z.call("u", "lotus_herbarium", Vector3(41.4, 1.2, 11.4),
		"Open Azure-Dream Blue-Lotus Herbarium & Tea Chest",
		func() -> void: host.call("action_lotus_herbarium"), "take", {"reach": 4.4})
	z.call("u", "guest_register", Vector3(28.5, 1.0, 13.5),
		"Read Pan-Prismarchy Guest Register & Eight-Order Seal Box",
		func() -> void: host.call("action_guest_register"), "use", {"reach": 3.8})
	z.call("u", "council_tea_table", Vector3(33.1, 0.8, 16.5),
		"Inspect Pan-Prismarchy Council Tea Service",
		func() -> void: host.call("action_council_table"), "look", {"reach": 4.0})
