extends RefCounted
## ZONE II: customs_horns — Vaulted Customs Verification & Silk-Spice Arcade (+2.40 m),
## Two Horns Waterfront Factor House (horns.pher — ONLY X2 Factor House in Phēr!),
## Fair Warehouse with Loose Cedar Plank hiding scraped-seal brandy flagons,
## AND the elevated +6.80 m Vice-Regal & Patrons' Tea-Box Wager Pavilion (crowned by a hollow
## double-sided ribbed turquoise Xanadui dome, judging tea-table, saffron curtain & Spyglass)!
## Cleanly split across x = 0.0 for airtight N-S long-section poché!

const Parts := preload("res://pher_fairground/pf_parts.gd")
const Dress := preload("res://pher_fairground/pf_dress.gd")


static func build(z: Node3D) -> void:
	Dress.dress_warehouse(z)   # working clutter (pf_dress.gd)
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Ground-Level Walkable Floors at y = +2.40 m (0.60 m vault slab above -1.40 m Bonded Vault!)
	# customs_arcade [-14..+14] x [+18..+30], split at x = 0.0!
	k.call("bx", "pf.trav",   Vector3( -7.0, 2.15, 24.0), Vector3(14.0, 0.50, 12.0), true)
	k.call("bx", "pf.trav",   Vector3(  7.0, 2.15, 24.0), Vector3(14.0, 0.50, 12.0), true)
	# two_horns_house [+14..+28] x [+18..+34]
	k.call("bx", "pf.marble", Vector3( 21.0, 2.15, 26.0), Vector3(14.0, 0.50, 16.0), true)
	# fair_warehouse [-30..-20] x [+18..+30]
	k.call("bx", "pf.basalt", Vector3(-25.0, 2.15, 24.0), Vector3(10.0, 0.50, 12.0), true)
	# Section poché core inside structural slab y = 1.81..1.92 + full-thickness cut-plane poché cap strictly at x = -0.07!
	k.call("bx", "pf.poche",  Vector3( -7.0, 1.86, 24.0), Vector3(13.92, 0.10, 11.88), false)
	k.call("bx", "pf.poche",  Vector3(  7.0, 1.86, 24.0), Vector3(13.92, 0.10, 11.88), false)
	k.call("bx", "pf.poche",  Vector3(-0.07, 2.09, 24.0), Vector3( 0.12, 0.54, 12.60), false)

	# ---- 2. Vaulted Customs Verification & Silk-Spice Arcade Walls (h = 3.80 m -> ceiling +6.20 m!)
	# South wall (z = +30.0) opening from quay_entry_portico
	k.call("wall", "pf.plaster", Vector3(-14.0, 2.40, 30.0), Vector3(14.0, 2.40, 30.0), 3.80, 0.65, [
		{"u": 14.0, "w": 5.6, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	# North wall (z = +18.0) opening onto the monumental Fair Oval Ascent Stair!
	k.call("wall", "pf.plaster", Vector3(-14.0, 2.40, 18.0), Vector3(14.0, 2.40, 18.0), 3.80, 0.65, [
		{"u": 14.0, "w": 6.4, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	# East wall (x = +14.0) opening into Two Horns Waterfront Factor House
	k.call("wall", "pf.trav", Vector3(14.0, 2.40, 18.0), Vector3(14.0, 2.40, 30.0), 3.74, 0.60, [
		{"u": 6.0, "w": 3.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# West wall (x = -14.0) opening into Customs Cellar Descent Stairwell & Fair Warehouse
	k.call("wall", "pf.trav", Vector3(-14.0, 2.40, 18.0), Vector3(-14.0, 2.40, 30.0), 3.74, 0.60, [
		{"u": 6.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
	])
	# Section-cut poché wall plugs inside south & north arch headers right behind x = -0.07!
	k.call("bx", "pf.poche", Vector3(-0.07, 6.02, 30.0), Vector3(0.12, 0.36, 0.56), false)
	k.call("bx", "pf.poche", Vector3(-0.07, 6.02, 18.0), Vector3(0.12, 0.36, 0.56), false)
	# Vaulted Arcade Timber Ribs, Transverse Beams, Carved Piers with Flared Stone Bolsters & Engaged Wall Corbels (ZERO floating beam ends!)
	for px: float in [-8.2, -4.4, 4.4, 8.2]:
		k.call("bx", "pf.trav.d", Vector3(px, 4.28, 24.0), Vector3(0.76, 3.76, 0.76), true)
		k.call("bx", "pf.basalt", Vector3(px, 2.51, 24.0), Vector3(0.96, 0.26, 0.96), true)    # carved pier base plinth (sunk 2 cm -> 0 coplanar!)
		k.call("bx", "pf.trav.d", Vector3(px, 5.70, 24.0), Vector3(1.06, 0.22, 1.06), false)   # flared capital bolster!
		k.call("bx", "pf.carv.w", Vector3(px, 5.84, 24.0), Vector3(1.18, 0.14, 1.18), false)   # carved cedar abacus cushion!
		k.call("bx", "pf.kashi",  Vector3(px, 3.40, 24.0), Vector3(0.82, 0.32, 0.82), false)
		k.call("bx", "pf.walnut", Vector3(px, 6.02, 24.0), Vector3(0.36, 0.38, 11.96), false)  # full wall-to-wall span flush into y=6.19 ceiling!
		# Engaged stone wall corbels & shallow pilasters receiving every beam bearing on north (z=18) & south (z=30) walls!
		for wz_c: float in [18.42, 29.58]:
			k.call("bx", "pf.trav.d", Vector3(px, 5.62, wz_c), Vector3(0.54, 0.48, 0.44), false)
			k.call("bx", "pf.trav.d", Vector3(px, 3.92, 18.38 if wz_c < 24.0 else 29.62), Vector3(0.42, 3.06, 0.22), false)
	for az_b: float in [21.0, 24.0, 27.0]:
		k.call("bx", "pf.walnut", Vector3(-7.0, 6.04, az_b), Vector3(14.0, 0.32, 0.30), false)
		k.call("bx", "pf.walnut", Vector3( 7.0, 6.04, az_b), Vector3(14.0, 0.32, 0.30), false)
		for wx_c: float in [-13.56, 13.56]:
			k.call("bx", "pf.trav.d", Vector3(wx_c, 5.62, az_b), Vector3(0.44, 0.48, 0.52), false)
	# Continuous perimeter walnut wall-plate cornice binding beam ends cleanly around all 4 walls!
	for wp_z: float in [18.42, 29.58]:
		k.call("bx", "pf.walnut", Vector3(-7.0, 6.04, wp_z), Vector3(13.9, 0.28, 0.26), false)
		k.call("bx", "pf.walnut", Vector3( 7.0, 6.04, wp_z), Vector3(13.9, 0.28, 0.26), false)
	for wp_x: float in [-13.60, 13.60]:
		k.call("bx", "pf.walnut", Vector3(wp_x, 6.04, 24.0), Vector3(0.26, 0.28, 11.4), false)
	# Customs Arcade Ceiling + 0.60 m Structural Deck directly supporting Patrons' Tea-Box at +6.80 m (full-thickness cut poché at x = -0.07!)
	k.call("bx", "pf.cedar",  Vector3(-7.0, 6.26, 24.0), Vector3(14.0, 0.14, 12.0), false)
	k.call("bx", "pf.cedar",  Vector3( 7.0, 6.26, 24.0), Vector3(14.0, 0.14, 12.0), false)
	k.call("bx", "pf.poche",  Vector3(-7.0, 6.46, 24.0), Vector3(13.92, 0.24, 11.88), false)
	k.call("bx", "pf.poche",  Vector3( 7.0, 6.46, 24.0), Vector3(13.92, 0.24, 11.88), false)
	k.call("bx", "pf.poche",  Vector3(-0.07, 6.50, 25.0), Vector3( 0.12, 0.56, 14.60), false)
	# Customs Arcade Runner Carpet (split at x = 0.0!), Twin Carved Walnut & Brass Customs Duty Booths, Brass Queue Stanchions & Cargo!
	k.call("bx", "pf.gilt", Vector3(-1.35, 2.412, 24.0), Vector3(2.68, 0.020, 10.6), false)
	k.call("bx", "pf.gilt", Vector3( 1.35, 2.412, 24.0), Vector3(2.68, 0.020, 10.6), false)
	k.call("bx", "pf.rug",  Vector3(-1.26, 2.424, 24.0), Vector3(2.50, 0.024, 10.2), false)
	k.call("bx", "pf.rug",  Vector3( 1.26, 2.424, 24.0), Vector3(2.50, 0.024, 10.2), false)
	Parts.customs_duty_booth(k, Vector3(-6.2, 2.40, 21.2),  1.0)
	Parts.customs_duty_booth(k, Vector3( 6.2, 2.40, 21.2),  1.0)
	for stx: float in [-3.1, 3.1]:
		for stz: float in [22.2, 25.4, 28.4]:
			k.call("cyl", "pf.basalt.d", Vector3(stx, 2.44, stz), 0.16, 0.08, 10, false)
			k.call("cyl", "pf.brass",    Vector3(stx, 2.94, stz), 0.036, 0.96, 8, false)
			k.call("cyl", "pf.gilt",     Vector3(stx, 3.45, stz), 0.068, 0.10, 8, false)
		k.call("bx", "pf.velvet", Vector3(stx, 3.24, 25.3), Vector3(0.05, 0.05, 6.20), false)
	# Customs Excise Stamp Bench [E] & Silk/Spice Arcade Display Bays!
	Parts.writing_desk(k, Vector3(-9.6, 2.40, 20.6), 2.8)
	k.call("cyl", "pf.wax.red", Vector3(-10.1, 3.29, 20.6), 0.10, 0.10, 10, false)
	k.call("cyl", "pf.bronze",  Vector3( -9.2, 3.32, 20.5), 0.07, 0.18, 10, false)
	Parts.xanadu_sign(z, Vector3(-9.6, 4.45, 18.42), Vector3(0, 0, 0), "CUSTOMS_SEAL", "QUEUE_3_EXCISE", lmask, Color(0.34, 0.10, 0.10), 2.10, 0.64)
	Parts.xanadu_sign(z, Vector3( 6.2, 4.45, 18.42), Vector3(0, 0, 0), "PHER_TARIFF",  "DUTY_BOOTH_E",   lmask, Color(0.14, 0.24, 0.30), 2.10, 0.64)
	# Strapped trade cargo crates, casks, silk display bench & hammered brass amphorae flanking east & west customs alcoves
	Parts.stacked_barrels_and_crates(k, Vector3( 9.8, 2.40, 27.6), "pf.sulfur")
	Parts.stacked_barrels_and_crates(k, Vector3(-9.8, 2.40, 27.6), "pf.cacao.dark")
	Parts.writing_desk(k, Vector3(9.4, 2.40, 20.6), 2.6)
	k.call("bx",  "pf.velvet",    Vector3(9.0, 3.38, 20.6), Vector3(0.74, 0.24, 0.56), false)
	k.call("bx",  "pf.saffron.c", Vector3(9.8, 3.36, 20.6), Vector3(0.68, 0.20, 0.52), false)
	Parts.archival_chest(k, Vector3(-6.2, 2.40, 27.6), "pf.carv.w", "pf.brass")
	Parts.archival_chest(k, Vector3( 6.4, 2.40, 27.6), "pf.carv.w", "pf.brass")

	# ---- 3. Two Horns Waterfront Factor House (horns.pher — X[+14..+28], Z[+18..+34], y = +2.40 m!)
	k.call("wall", "pf.plaster", Vector3(14.0, 2.40, 34.0), Vector3(28.0, 2.40, 34.0), 3.80, 0.65, [
		{"u": 8.0, "w": 3.2, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "pf.plaster", Vector3(14.0, 2.40, 18.0), Vector3(28.0, 2.40, 18.0), 3.80, 0.65, [
		{"u": 7.0, "w": 3.6, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "pf.plaster", Vector3(28.0, 2.40, 18.0), Vector3(28.0, 2.40, 34.0), 3.80, 0.65, [])
	k.call("wall", "pf.trav",    Vector3(14.0, 2.40, 30.0), Vector3(14.0, 2.40, 34.0), 3.80, 0.60, [])
	# Solid ceiling over Two Horns House (supports Cloister Bridge + Azure Overlook Terrace above!)
	k.call("bx", "pf.cedar",   Vector3(21.0, 6.42, 26.0), Vector3(14.4, 0.44, 16.4), true)
	k.call("bx", "pf.poche",   Vector3(21.0, 6.42, 26.0), Vector3(13.8, 0.24, 15.8), false)
	# Carved dark-walnut ceiling beams & wall pilasters FRAMING (never colliding with!) emblem, plaque & shelves!
	for thz: float in [19.4, 23.8, 28.2, 32.6]:
		k.call("bx", "pf.walnut", Vector3(21.0, 6.02, thz), Vector3(13.2, 0.30, 0.30), false)
		k.call("bx", "pf.walnut", Vector3(27.54, 4.20, thz), Vector3(0.24, 3.60, 0.28), false)
		k.call("bx", "pf.walnut", Vector3(14.44, 4.20, thz), Vector3(0.24, 3.60, 0.28), false)
	# Warm timber dado molding along Two Horns East wall cleanly framing the emblem center bay!
	k.call("bx", "pf.walnut", Vector3(27.58, 3.12, 26.0), Vector3(0.10, 0.14, 4.10), false)
	# Open tiered cedar wall shelving cleanly centered INSIDE north (21.6) & south (30.4) pilaster bays with varied goods!
	for shz: float in [21.6, 30.4]:
		k.call("bx", "pf.carv.w", Vector3(27.58, 3.45, shz), Vector3(0.10, 2.10, 2.80), false)
		k.call("bx", "pf.walnut", Vector3(27.24, 2.66, shz), Vector3(0.68, 0.52, 2.80), true)
		for spz: float in [-1.34, 0.0, 1.34]:
			k.call("bx", "pf.walnut", Vector3(27.24, 3.45, shz + spz), Vector3(0.68, 2.10, 0.10), true)
		for shy: float in [2.95, 3.72, 4.40]:
			k.call("bx", "pf.cedar",  Vector3(27.24, shy, shz), Vector3(0.60, 0.08, 2.56), true)
		# Varied merchandise: brass-banded spice casks, emerald flagons, stacked bound ledgers, rolled silk bolts & gilt bullion!
		k.call("cyl", "pf.oak",        Vector3(27.20, 3.24, shz - 0.72), 0.22, 0.48, 10, false)
		k.call("cyl", "pf.brass",      Vector3(27.20, 3.36, shz - 0.72), 0.23, 0.05, 10, false)
		k.call("bx",  "pf.lacquer",    Vector3(27.20, 3.16, shz + 0.56), Vector3(0.46, 0.14, 0.64), false)
		k.call("bx",  "pf.azure.c",    Vector3(27.20, 3.32, shz + 0.56), Vector3(0.44, 0.14, 0.60), false)
		k.call("cyl", "pf.glass.grn",  Vector3(27.20, 3.96, shz - 0.78), 0.11, 0.36, 10, false)
		k.call("cyl", "pf.glass.grn",  Vector3(27.20, 3.96, shz - 0.44), 0.11, 0.36, 10, false)
		k.call("bx",  "pf.saffron.c",  Vector3(27.20, 3.94, shz + 0.58), Vector3(0.46, 0.28, 0.86), false)
		k.call("bx",  "pf.gilt",       Vector3(27.20, 4.54, shz - 0.62), Vector3(0.36, 0.16, 0.48), false)
		k.call("cyl", "pf.copper",     Vector3(27.20, 4.66, shz + 0.56), 0.20, 0.42, 10, false)
	# Carved Twin-Horns Factor Counter, Live Trade Ledger Desk [E], Grand Client Assay Table & Visitor Benches!
	k.call("bx", "pf.gilt", Vector3(20.6, 2.416, 26.8), Vector3(8.8, 0.022, 11.2), false)
	k.call("bx", "pf.rug",  Vector3(20.6, 2.428, 26.8), Vector3(8.4, 0.026, 10.8), false)
	Parts.writing_desk(k, Vector3(24.6, 2.40, 26.0), 3.4)
	k.call("cyl", "pf.brass",   Vector3(24.6, 3.42, 25.4), 0.04, 0.42, 10, false)
	k.call("bx",  "pf.brass",   Vector3(24.6, 3.60, 25.4), Vector3(0.05, 0.04, 0.62), false)
	k.call("bx",  "pf.lacquer", Vector3(24.6, 3.26, 26.8), Vector3(0.48, 0.10, 0.62), false)
	k.call("bx",  "pf.parch",   Vector3(24.6, 3.33, 26.8), Vector3(0.44, 0.04, 0.56), false)
	Parts.low_stool(k, Vector3(21.8, 2.40, 26.0), 2.20, "pf.velvet")
	# Foreground Client Receiving & Assay Table with brass balance scale, tea service, trade ledgers & twin cushioned benches!
	Parts.writing_desk(k, Vector3(19.6, 2.40, 28.8), 2.80)
	Parts.tea_samovar(k, Vector3(19.2, 3.24, 28.8))
	k.call("bx",  "pf.kashi",   Vector3(20.5, 3.28, 28.8), Vector3(0.42, 0.12, 0.36), false)
	Parts.low_stool(k, Vector3(19.6, 2.40, 27.35), 2.10, "pf.saffron.c")
	Parts.low_stool(k, Vector3(19.6, 2.40, 30.25), 2.10, "pf.saffron.c")
	if Parts.MeshyProp.place(z, "res://data/pher_fairground/props/pf_cacao_tasting_urn.glb", Vector3(16.2, 2.40, 29.8), 0.0, 1.45, lmask, {"max_span": 1.05}) == null:
		Parts.brass_brazier(k, Vector3(16.2, 2.40, 29.8))
	Parts.MeshyProp.place(z, "res://data/pher_fairground/props/pf_two_horns_bull_crest.glb", Vector3(26.85, 2.40, 26.0), -PI * 0.5, 1.95, lmask, {"max_span": 1.15})
	Parts.stacked_barrels_and_crates(k, Vector3(16.6, 2.40, 20.6), "pf.wax")
	Parts.archival_chest(k, Vector3(25.6, 2.40, 20.2), "pf.carv.w", "pf.gilt")
	Parts.twin_horns_emblem(z, Vector3(27.56, 4.78, 26.0), Vector3(0, -90, 0), lmask, 1.32)
	Parts.xanadu_sign(z, Vector3(27.56, 3.62, 26.0), Vector3(0, -90, 0), "HORNS_PHER", "FACTOR_X2", lmask, Color(0.10, 0.26, 0.30), 2.20, 0.68)
	# Exterior Boathouse Medallion raised cleanly ABOVE the 2.82 m arch crown (y = 5.22 -> bottom edge 5.36 > 5.22, ZERO drop into doorway!)
	Parts.twin_horns_emblem(z, Vector3(22.0, 5.76, 34.42), Vector3(0, 0, 0), lmask, 0.68)

	# ---- 4. North-Shore Fair Warehouse (X[-30..-20], Z[+18..+30], y = +2.40 m!)
	# Houses stacked silk bolts, salt blocks & the PRIED-UP LOOSE CEDAR PLANK in raised timber storage decking!
	k.call("wall", "pf.basalt", Vector3(-30.0, 2.40, 18.0), Vector3(-20.0, 2.40, 18.0), 3.80, 0.65, [])
	k.call("wall", "pf.basalt", Vector3(-30.0, 2.40, 30.0), Vector3(-20.0, 2.40, 30.0), 3.80, 0.65, [])
	k.call("wall", "pf.basalt", Vector3(-30.0, 2.40, 18.0), Vector3(-30.0, 2.40, 30.0), 3.80, 0.65, [])
	k.call("wall", "pf.trav",   Vector3(-20.0, 2.40, 18.0), Vector3(-20.0, 2.40, 30.0), 3.80, 0.60, [
		{"u": 6.0, "w": 2.6, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	# Heavy timber roof over Fair Warehouse + 3 structural dark-cedar ceiling girders on stone corbels, dado plinth & barred vent!
	k.call("bx", "pf.walnut",    Vector3(-25.0, 6.38, 24.0), Vector3(10.8, 0.36, 12.8), true)
	k.call("bx", "pf.roof.tile", Vector3(-25.0, 6.72, 24.0), Vector3( 9.8, 0.30, 11.8), false)
	k.call("bx", "pf.roof.tile", Vector3(-25.0, 7.02, 24.0), Vector3( 6.8, 0.26,  8.6), false)
	for wgz: float in [20.5, 24.0, 27.5]:
		k.call("bx", "pf.walnut", Vector3(-25.0, 5.96, wgz), Vector3(9.40, 0.38, 0.34), false)   # heavy warehouse timber girder!
		k.call("bx", "pf.trav.d", Vector3(-29.42, 5.56, wgz), Vector3(0.54, 0.44, 0.44), false)  # west wall stone corbel!
		k.call("bx", "pf.trav.d", Vector3(-20.58, 5.56, wgz), Vector3(0.54, 0.44, 0.44), false)  # east wall stone corbel!
		k.call("bx", "pf.walnut", Vector3(-29.52, 4.10, wgz), Vector3(0.28, 3.30, 0.30), false)  # timber wall post!
	for wpx_r: float in [-27.2, -22.8]:
		k.call("bx", "pf.cedar",  Vector3(wpx_r, 6.12, 24.0), Vector3(0.20, 0.16, 11.86), false) # full wall-to-wall ceiling purlins (ZERO stub ends!)
	# Dressed travertine 0.62 m warehouse wall dado plinth & glazed iron-barred security vent on south wall!
	k.call("bx", "pf.trav.d", Vector3(-29.56, 2.71, 24.0), Vector3(0.22, 0.62, 11.2), false)
	k.call("bx", "pf.trav.d", Vector3(-25.00, 2.71, 29.56), Vector3(9.20, 0.62, 0.22), false)
	k.call("bx", "pf.trav.d", Vector3(-25.00, 2.71, 18.44), Vector3(9.20, 0.62, 0.22), false)
	k.call("bx", "pf.trav.d", Vector3(-25.4, 4.92, 29.56), Vector3(2.40, 1.06, 0.22), false)    # south wall recessed barred daylight vent frame
	k.call("bx", "pf.glass.prism", Vector3(-25.4, 4.92, 29.48), Vector3(2.04, 0.78, 0.08), false)
	for vbx: float in [-26.1, -25.75, -25.4, -25.05, -24.7]:
		k.call("bx", "pf.iron", Vector3(vbx, 4.92, 29.44), Vector3(0.05, 0.80, 0.06), false)
	# Open tiered timber warehouse cargo racks along West wall stocked with crates, sacks & silk bolts!
	for wrz: float in [20.8, 24.6]:
		for wpz: float in [-1.32, 0.0, 1.32]:
			k.call("bx", "pf.walnut", Vector3(-29.05, 3.65, wrz + wpz), Vector3(1.06, 2.50, 0.12), true)
		for wy: float in [3.15, 4.10, 4.78]:
			k.call("bx", "pf.cedar",  Vector3(-29.05, wy, wrz), Vector3(0.96, 0.08, 2.56), false)
		k.call("bx", "pf.oak",        Vector3(-29.00, 3.54, wrz - 0.60), Vector3(0.76, 0.64, 0.84), false)
		k.call("bx", "pf.saffron.c",  Vector3(-29.00, 3.48, wrz + 0.56), Vector3(0.72, 0.52, 0.82), false)
		k.call("bx", "pf.sack",       Vector3(-29.00, 4.42, wrz - 0.52), Vector3(0.74, 0.50, 0.86), false)
		k.call("bx", "pf.azure.c",    Vector3(-29.00, 4.38, wrz + 0.58), Vector3(0.70, 0.44, 0.80), false)
	# Cargo stacks & CLUE #2 ("One Object Met Three Times"): REAL Raised Oiled-Oak Dry-Storage Decking over Sleeper Joists
	# with an authentic recessed dark wooden subfloor cavity (-26.0, 2.40, 27.4), pried cedar plank, forged iron crowbar & 3 emerald flagons!
	Parts.stacked_barrels_and_crates(k, Vector3(-25.2, 2.40, 20.0), "pf.cacao.dark")
	Parts.stacked_barrels_and_crates(k, Vector3(-22.2, 2.40, 27.6), "pf.sack")
	Parts.stacked_barrels_and_crates(k, Vector3(-22.0, 2.40, 20.4), "pf.sulfur")
	# Raised damp-proof timber warehouse decking (y = 2.40..2.58, surrounding the 1.48 x 0.78 m open joist cavity!)
	k.call("bx", "pf.oak", Vector3(-27.82, 2.49, 27.40), Vector3(2.16, 0.18, 3.60), false)   # West decking bay (x = -28.90..-26.74)
	k.call("bx", "pf.oak", Vector3(-24.28, 2.49, 27.40), Vector3(1.96, 0.18, 3.60), false)   # East decking bay (x = -25.26..-23.30)
	k.call("bx", "pf.oak", Vector3(-26.00, 2.49, 26.30), Vector3(1.48, 0.18, 1.40), false)   # North decking strip (z = 25.60..27.00)
	k.call("bx", "pf.oak", Vector3(-26.00, 2.49, 28.50), Vector3(1.48, 0.18, 1.40), false)   # South decking strip (z = 27.80..29.20)
	# Exposed dark walnut floor joists inside the real recessed subfloor cavity!
	k.call("bx", "pf.lacquer.b", Vector3(-26.00, 2.416, 27.40), Vector3(1.46, 0.028, 0.78), false)
	for jx_w: float in [-26.64, -26.00, -25.36]:
		k.call("bx", "pf.walnut", Vector3(jx_w, 2.47, 27.40), Vector3(0.09, 0.12, 0.78), false)
	# Velvet & saffron silk bales stacked cleanly atop the raised west decking!
	k.call("bx", "pf.velvet",    Vector3(-28.0, 3.02, 27.8), Vector3(1.46, 0.88, 1.32), true)
	k.call("bx", "pf.saffron.c", Vector3(-28.0, 3.62, 27.8), Vector3(1.18, 0.34, 1.08), false)
	# Tilted pried-up cedar floorboard resting off the cavity edge + sculpted forged hooked iron crowbar!
	var plank_mi := MeshInstance3D.new()
	var plank_bm := BoxMesh.new(); plank_bm.size = Vector3(1.48, 0.06, 0.42)
	plank_mi.mesh = plank_bm; plank_mi.position = Vector3(-26.02, 2.82, 28.02)
	plank_mi.rotation = Vector3(-0.42, 0.14, 0.16); plank_mi.layers = lmask
	plank_mi.material_override = mats_ref.call("mat", "pf.cedar") as Material
	z.add_child(plank_mi)
	var crow_piv := Node3D.new()
	crow_piv.position = Vector3(-25.12, 2.66, 27.42)
	crow_piv.rotation = Vector3(-0.18, 0.46, 0.24)
	z.add_child(crow_piv)
	var crow_sh := MeshInstance3D.new()
	var crow_cm := CylinderMesh.new(); crow_cm.top_radius = 0.024; crow_cm.bottom_radius = 0.028; crow_cm.height = 1.05; crow_cm.radial_segments = 8
	crow_sh.mesh = crow_cm; crow_sh.position = Vector3(0.0, 0.0, 0.0); crow_sh.rotation.x = PI * 0.5; crow_sh.layers = lmask
	crow_sh.material_override = mats_ref.call("mat", "pf.iron") as Material
	crow_piv.add_child(crow_sh)
	var crow_hk := MeshInstance3D.new()
	var crow_hbm := BoxMesh.new(); crow_hbm.size = Vector3(0.08, 0.16, 0.22)
	crow_hk.mesh = crow_hbm; crow_hk.position = Vector3(0.0, -0.06, 0.52); crow_hk.rotation.x = 0.55; crow_hk.layers = lmask
	crow_hk.material_override = mats_ref.call("mat", "pf.iron") as Material
	crow_piv.add_child(crow_hk)
	# Warm glowing brass floor lantern perched right on the oak decking edge illuminating the 3 emerald scraped-seal flagons!
	k.call("cyl", "pf.brass",     Vector3(-26.94, 2.64, 26.84), 0.14, 0.12, 10, false)
	k.call("cyl", "pf.glow.fire", Vector3(-26.94, 2.82, 26.84), 0.11, 0.24, 10, false)
	k.call("cyl", "pf.brass",     Vector3(-26.94, 2.98, 26.84), 0.15, 0.08, 10, false)
	Parts.brandy_flagon_cluster(k, Vector3(-26.0, 2.44, 27.38), 3, true)
	(k.get("k") as RefCounted).call("sol_box", -26.74, 2.40, 27.0, -25.26, 3.20, 27.8)   # nobody stands in the joist cavity

	# ---- 5. ELEVATED VICE-REGAL & PATRONS' TEA-BOX WAGER PAVILION (X[-14..+14], Z[+18..+32], y = +6.80 m!)
	# Overlooks BOTH the Grand Exhibition Ring & 32 Stalls (North) AND Lake Erehwon (South)!
	# Walkable marble floor at y = +6.80 m (split cleanly at x = 0.0!)
	k.call("bx", "pf.marble", Vector3(-7.0, 6.69, 25.0), Vector3(14.0, 0.22, 14.0), true)
	k.call("bx", "pf.marble", Vector3( 7.0, 6.69, 25.0), Vector3(14.0, 0.22, 14.0), true)
	# Seamless Central Judges' Carpet (halves abut flush at x = 0.0 -> ZERO gold stripe seam!) + Wing Brocade Carpets!
	k.call("bx", "pf.gilt",   Vector3(-3.30, 6.814, 24.4), Vector3( 6.60, 0.022, 7.8), false)
	k.call("bx", "pf.gilt",   Vector3( 3.30, 6.814, 24.4), Vector3( 6.60, 0.022, 7.8), false)
	k.call("bx", "pf.rug",    Vector3(-3.16, 6.826, 24.4), Vector3( 6.32, 0.026, 7.4), false)
	k.call("bx", "pf.rug",    Vector3( 3.16, 6.826, 24.4), Vector3( 6.32, 0.026, 7.4), false)
	for wx_r: float in [-9.8, 9.8]:
		k.call("bx", "pf.gilt",    Vector3(wx_r, 6.814, 26.8), Vector3(5.0, 0.022, 7.6), false)
		k.call("bx", "pf.brocade", Vector3(wx_r, 6.826, 26.8), Vector3(4.6, 0.026, 7.2), false)
	# Carved North & South Jharokha Balustrades & Twin Entry Portals from patron_stair_west / patron_stair_east!
	# North rim facing Exhibition Arena (z = +18.0): open viewing gallery between carved cedar columns + low stone parapet!
	k.call("bx", "pf.trav.d", Vector3(-4.0, 7.30, 18.2), Vector3(8.0, 1.00, 0.42), true)
	k.call("bx", "pf.trav.d", Vector3( 4.0, 7.30, 18.2), Vector3(8.0, 1.00, 0.42), true)
	k.call("bx", "pf.kashi",  Vector3(-4.0, 7.84, 18.2), Vector3(7.9, 0.10, 0.48), false)
	k.call("bx", "pf.kashi",  Vector3( 4.0, 7.84, 18.2), Vector3(7.9, 0.10, 0.48), false)
	# South lakeside balustrade (z = +31.8): panoramic view across Lake Erehwon & Grēṭ-Āil!
	k.call("bx", "pf.trav.d", Vector3(-7.0, 7.32, 31.8), Vector3(14.0, 1.04, 0.44), true)
	k.call("bx", "pf.trav.d", Vector3( 7.0, 7.32, 31.8), Vector3(14.0, 1.04, 0.44), true)
	k.call("bx", "pf.kashi",  Vector3(-7.0, 7.88, 31.8), Vector3(13.9, 0.10, 0.50), false)
	k.call("bx", "pf.kashi",  Vector3( 7.0, 7.88, 31.8), Vector3(13.9, 0.10, 0.50), false)
	# West wall (x = -14.0) with exterior travertine arch surround, carved cedar cornice & lower window lattice (rich facade from Roast Court!)
	k.call("wall", "pf.plaster", Vector3(-14.0, 6.80, 18.0), Vector3(-14.0, 6.80, 32.0), 4.80, 0.55, [
		{"u": 8.4, "w": 3.4, "y": 1.05, "h": 2.6, "orders": 1, "head": "point"},
	])
	k.call("bx", "pf.cedar",   Vector3(-14.34, 11.42, 25.0), Vector3(0.36, 0.28, 14.4), false)   # projecting west eave cornice (0 coplanar!)
	k.call("bx", "pf.trav.d",  Vector3(-14.32,  9.20, 24.5), Vector3(0.24, 4.60, 0.44), false)   # west arch north pilaster
	k.call("bx", "pf.trav.d",  Vector3(-14.32,  9.20, 28.3), Vector3(0.24, 4.60, 0.44), false)   # west arch south pilaster
	k.call("bx", "pf.trav.d",  Vector3(-14.32,  7.74, 26.4), Vector3(0.34, 0.18, 3.80), false)   # protruding window sill
	k.call("bx", "pf.carv.w",  Vector3(-14.08,  8.24, 26.4), Vector3(0.12, 0.80, 3.30), false)   # carved wooden window balustrade
	k.call("wall", "pf.plaster", Vector3( 14.0, 6.80, 18.0), Vector3( 14.0, 6.80, 32.0), 4.80, 0.55, [
		{"u": 7.0, "w": 2.8, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	# Twelve carved walnut & gilt pavilion columns + HEAVY TRANSVERSE SMOKED-WALNUT TIE-BEAMS & ALIGNED LACQUER BRACKETS spanning full 14 m!
	for cx: float in [-13.4, -8.2, -3.8, 3.8, 8.2, 13.4]:
		for cz: float in [18.5, 31.4]:
			k.call("bx", "pf.trav.d", Vector3(cx, 7.20, cz), Vector3(0.56, 0.80, 0.56), true)
			k.call("bx", "pf.walnut", Vector3(cx, 9.45, cz), Vector3(0.32, 3.80, 0.32), true)
			k.call("bx", "pf.gilt",   Vector3(cx, 11.38, cz), Vector3(0.46, 0.14, 0.46), false)
			k.call("bx", "pf.carv.w", Vector3(cx, 11.02, cz + (0.44 if cz < 25.0 else -0.44)), Vector3(0.24, 0.28, 0.72), false)
		# Continuous N-S structural tie-beam spanning cleanly between north & south columns!
		k.call("bx", "pf.walnut", Vector3(cx, 11.34, 24.95), Vector3(0.30, 0.38, 13.20), false)
	for cz_b: float in [18.5, 21.8, 28.2, 31.4]:
		k.call("bx", "pf.walnut", Vector3(-7.0, 11.34, cz_b), Vector3(13.8, 0.32, 0.30), false)
		k.call("bx", "pf.walnut", Vector3( 7.0, 11.34, cz_b), Vector3(13.8, 0.32, 0.30), false)
	# Warm Carved Cedar Coffered Ceiling pierced by a WIDE OPEN 6.4 m x 6.4 m DOME OCULUS opening directly into the turquoise ribbed dome!
	# West wing (x = -14.3..-3.2, z = 17.7..32.3) & East wing (x = +3.2..+14.3)
	k.call("bx", "pf.cedar",  Vector3(-8.75, 11.72, 25.0), Vector3(11.10, 0.44, 14.6), true)
	k.call("bx", "pf.cedar",  Vector3( 8.75, 11.72, 25.0), Vector3(11.10, 0.44, 14.6), true)
	k.call("bx", "pf.poche",  Vector3(-8.75, 11.72, 25.0), Vector3(10.70, 0.26, 14.2), false)
	k.call("bx", "pf.poche",  Vector3( 8.75, 11.72, 25.0), Vector3(10.70, 0.26, 14.2), false)
	# North & South oculus flanking strips (x = -3.2..+3.2, z = 17.7..21.8 & 28.2..32.3, split cleanly at x = 0.0!)
	for sz_oc: float in [19.75, 30.25]:
		k.call("bx", "pf.cedar", Vector3(-1.60, 11.72, sz_oc), Vector3(3.20, 0.44, 4.10), true)
		k.call("bx", "pf.cedar", Vector3( 1.60, 11.72, sz_oc), Vector3(3.20, 0.44, 4.10), true)
		k.call("bx", "pf.poche", Vector3(-1.60, 11.72, sz_oc), Vector3(3.12, 0.26, 3.92), false)
		k.call("bx", "pf.poche", Vector3( 1.60, 11.72, sz_oc), Vector3(3.12, 0.26, 3.92), false)
	# Gilt Oculus Rim Trim framing the open ribbed turquoise dome vault!
	for oc_x: float in [-3.22, 3.22]:
		k.call("bx", "pf.gilt", Vector3(oc_x, 11.46, 25.0), Vector3(0.24, 0.16, 6.64), false)
	for oc_z: float in [21.78, 28.22]:
		k.call("bx", "pf.gilt", Vector3(-1.60, 11.46, oc_z), Vector3(3.16, 0.16, 0.24), false)
		k.call("bx", "pf.gilt", Vector3( 1.60, 11.46, oc_z), Vector3(3.16, 0.16, 0.24), false)
	# Squinch plates in the oculus corners: the square opening turns to the round drum (inner face r = 4.02 m)
	for sqx: float in [-2.79, 2.79]:
		for sqz: float in [-2.79, 2.79]:
			k.call("bx", "pf.cedar", Vector3(sqx, 11.72, 25.0 + sqz), Vector3(0.86, 0.40, 0.86), false)
	# DOUBLE-WALLED RIBBED TURQUOISE XANADUI DOME (+11.88..+17.6 m) — open glazed kashi drum & glowing turquoise-gilt ribbed interior visible from floor!
	var drum_out: Array[Vector2] = [Vector2(4.62, 0.0), Vector2(4.62, 1.15), Vector2(4.74, 1.28), Vector2(4.56, 1.38)]
	var drum_in: Array[Vector2]  = [Vector2(4.02, 0.0), Vector2(4.02, 1.38)]
	k.call("lathe_at", "pf.trav",   Vector2(0.0, 25.0), drum_out, 24, 11.88, false, false)
	k.call("lathe_at", "pf.kashi",  Vector2(0.0, 25.0), drum_in,  24, 11.88, false, true)
	var dome_out: Array[Vector2] = [
		Vector2(4.56, 0.00), Vector2(4.58, 0.72), Vector2(4.20, 1.68),
		Vector2(3.30, 2.60), Vector2(1.98, 3.28), Vector2(0.76, 3.74), Vector2(0.0, 3.98),
	]
	var dome_in: Array[Vector2] = [
		Vector2(4.02, 0.00), Vector2(4.04, 0.56), Vector2(3.76, 1.42),
		Vector2(2.96, 2.26), Vector2(1.80, 2.90), Vector2(0.74, 3.34), Vector2(0.0, 3.58),
	]
	k.call("lathe_at", "pf.bannai",  Vector2(0.0, 25.0), dome_out, 24, 13.20, false, false)
	k.call("lathe_at", "pf.dome.in", Vector2(0.0, 25.0), dome_in,  24, 13.20, false, true)
	# Eight sculpted gilt-and-walnut radial drum pilasters & coffered dome meridian ribs clearly reading inside the oculus!
	for dri in 8:
		var da := float(dri) * TAU / 8.0 + PI * 0.125
		var dr_p := MeshInstance3D.new()
		var dr_bm := BoxMesh.new(); dr_bm.size = Vector3(0.22, 1.42, 0.28)
		dr_p.mesh = dr_bm; dr_p.position = Vector3(cos(da) * 3.88, 12.56, 25.0 + sin(da) * 3.88)
		dr_p.rotation.y = -da; dr_p.layers = lmask; dr_p.material_override = mats_ref.call("mat", "pf.gilt") as Material
		z.add_child(dr_p)
		var dr_r := MeshInstance3D.new()
		var dr_rbm := BoxMesh.new(); dr_rbm.size = Vector3(0.18, 3.80, 0.18)
		dr_r.mesh = dr_rbm; dr_r.position = Vector3(cos(da) * 2.40, 15.10, 25.0 + sin(da) * 2.40)
		dr_r.rotation = Vector3(0.0, -da, 0.72); dr_r.layers = lmask; dr_r.material_override = mats_ref.call("mat", "pf.gilt") as Material
		z.add_child(dr_r)
	# Solid section poché drum cheeks at z = 20.7 & z = 29.3 right behind x = -0.07 so N-S section cuts solid masonry!
	k.call("bx", "pf.poche", Vector3(-0.07, 12.56, 20.72), Vector3(0.12, 1.32, 0.62), false)
	k.call("bx", "pf.poche", Vector3(-0.07, 12.56, 29.28), Vector3(0.12, 1.32, 0.62), false)
	k.call("cyl", "pf.gilt", Vector3(0.0, 17.65, 25.0), 0.14, 1.25, 10, false)
	k.call("cyl", "pf.gilt", Vector3(0.0, 17.45, 25.0), 0.36, 0.28, 12, false)

	# Judges' Tea-Box Carved Long Table (REAL knee space!), 4 Cushioned Stools (SEATS patron_1..4!), Central Dome Wager Table, Bolstered Divans & Tripod Braziers!
	Parts.writing_desk(k, Vector3(0.0, 6.80, 21.80), 9.20)
	Parts.tea_samovar(k, Vector3(0.0, 7.64, 21.80))
	Parts.tea_samovar(k, Vector3(-2.6, 7.64, 21.80))
	for px_s: float in [-3.6, -1.2, 1.2, 3.6]:
		Parts.low_stool(k, Vector3(px_s, 6.80, 23.28), 1.25, "pf.velvet")
	# Central Ceremonial Vice-Regal Wager Table & Low Cushion Dais centered cleanly beneath the Turquoise Dome Oculus (fills empty red carpet!)
	k.call("cyl", "pf.walnut", Vector3(0.0, 6.91, 26.30), 1.56, 0.20, 8, true)
	k.call("cyl", "pf.gilt",   Vector3(0.0, 7.02, 26.30), 1.46, 0.04, 8, false)
	k.call("cyl", "pf.walnut", Vector3(0.0, 7.36, 26.30), 0.26, 0.64, 8, false)
	k.call("cyl", "pf.carv.w", Vector3(0.0, 7.70, 26.30), 1.12, 0.10, 8, true)
	k.call("cyl", "pf.gilt",   Vector3(0.0, 7.71, 26.30), 1.16, 0.04, 8, false)
	k.call("cyl", "pf.kashi",  Vector3(0.0, 7.77, 26.30), 0.84, 0.04, 8, false)
	k.call("bx",  "pf.lacquer",Vector3(-0.34, 7.86, 26.25), Vector3(0.46, 0.12, 0.36), false)   # Vice-Regal lacquer wager coffer
	k.call("bx",  "pf.gilt",   Vector3(-0.34, 7.93, 26.25), Vector3(0.48, 0.03, 0.38), false)
	k.call("cyl", "pf.celadon",Vector3( 0.40, 7.96, 26.35), 0.14, 0.34, 12, false)               # celadon ceremonial wager urn
	Parts.low_stool(k, Vector3(-2.15, 6.80, 26.30), 1.10, "pf.saffron.c")
	Parts.low_stool(k, Vector3( 2.15, 6.80, 26.30), 1.10, "pf.saffron.c")
	# Lakeside bolstered brocade divans, side tea tables & sculpted hammered-bronze tripod incense braziers enriching both marble wings!
	for dvx: float in [-9.6, 9.6]:
		Parts.bolstered_divan(k, z, Vector3(dvx, 6.80, 29.40), 3.10, "pf.saffron.c", "pf.velvet", lmask, mats_ref)
		Parts.writing_desk(k, Vector3(dvx, 6.80, 26.80), 2.10)
		Parts.tea_samovar(k, Vector3(dvx, 7.64, 26.80))
		if Parts.MeshyProp.place(z, "res://data/pher_fairground/props/pf_cacao_tasting_urn.glb", Vector3(dvx - signf(dvx) * 2.2, 6.80, 26.80), 0.0, 1.38, lmask, {"max_span": 1.00}) == null:
			Parts.brass_brazier(k, Vector3(dvx - signf(dvx) * 2.2, 6.80, 26.80))
	Parts.archival_chest(k, Vector3(-12.8, 6.80, 21.0), "pf.carv.w", "pf.gilt")
	Parts.archival_chest(k, Vector3( 12.8, 6.80, 29.6), "pf.carv.w", "pf.gilt")
	# Role-Gated Patron Pavilion Saffron Valance Banners centered STRICTLY IN-BAY on z = 18.50 brass curtain rods (fixes P0-2!)
	# Each bay has its OWN pivot at x = ±6.0 (between columns at ±3.8 & ±8.2) so scaling NEVER shifts a banner into any column!
	var p_curt_bays: Array[Node3D] = []
	for sgn: float in [-1.0, 1.0]:
		k.call("bx", "pf.gilt", Vector3(sgn * 6.0, 11.04, 18.50), Vector3(4.08, 0.06, 0.06), false)   # brass valance rod between columns!
		var bay_piv := Node3D.new()
		bay_piv.name = "PatronCurtainBay_" + ("W" if sgn < 0 else "E")
		bay_piv.position = Vector3(sgn * 6.0, 11.02, 18.50)
		z.add_child(bay_piv)
		var cmi := MeshInstance3D.new()
		var cbm := BoxMesh.new(); cbm.size = Vector3(3.16, 0.78, 0.06)   # 0.46 m clear air gap from BOTH columns at ±3.8 & ±8.2!
		cmi.mesh = cbm; cmi.position = Vector3(0.0, -0.42, 0.0); cmi.layers = lmask
		cmi.material_override = mats_ref.call("mat", "pf.saffron.c") as Material
		bay_piv.add_child(cmi)
		var trim_mi := MeshInstance3D.new()
		var tbm := BoxMesh.new(); tbm.size = Vector3(3.20, 0.09, 0.08)
		trim_mi.mesh = tbm; trim_mi.position = Vector3(0.0, -0.82, 0.0); trim_mi.layers = lmask
		trim_mi.material_override = mats_ref.call("mat", "pf.gilt") as Material
		bay_piv.add_child(trim_mi)
		p_curt_bays.append(bay_piv)
	z.set_meta("patron_curtains", p_curt_bays)
	# Vice-Regal Brass Review Spyglass elevated on carved travertine viewing plinth & sculpted brass tripod overlooking the Exhibition Arena!
	k.call("bx",  "pf.trav.d", Vector3(0.0, 7.96, 18.42), Vector3(0.68, 0.24, 0.62), false)
	k.call("cyl", "pf.brass",  Vector3(0.0, 8.38, 18.48), 0.06, 0.64, 10, false)
	for leg_i in 3:
		var la := float(leg_i) * TAU / 3.0
		var lmi := MeshInstance3D.new()
		var lcm := CylinderMesh.new(); lcm.top_radius = 0.025; lcm.bottom_radius = 0.032; lcm.height = 0.68; lcm.radial_segments = 8
		lmi.mesh = lcm; lmi.position = Vector3(cos(la) * 0.14, 8.36, 18.48 + sin(la) * 0.14)
		lmi.rotation = Vector3(-sin(la) * 0.36, 0.0, cos(la) * 0.36); lmi.layers = lmask
		lmi.material_override = mats_ref.call("mat", "pf.walnut") as Material
		z.add_child(lmi)
	k.call("cyl", "pf.gilt", Vector3(0.0, 8.70, 18.48), 0.09, 0.12, 12, false)
	var sp_mi := MeshInstance3D.new()
	var sp_cm := CylinderMesh.new(); sp_cm.top_radius = 0.062; sp_cm.bottom_radius = 0.115; sp_cm.height = 1.08; sp_cm.radial_segments = 16
	sp_mi.mesh = sp_cm; sp_mi.position = Vector3(0.0, 8.84, 18.44); sp_mi.rotation.x = 1.42; sp_mi.layers = lmask
	sp_mi.material_override = mats_ref.call("mat", "pf.gilt") as Material
	z.add_child(sp_mi)

	# ---- 6. Warm Clerestory & Pierced-Brass Pendant Lighting (4 lamps within budget; shadowed near exterior walls!)
	Parts.hanging_lamp(z, Vector3(-5.0, 5.10, 24.0), 6.18, "pf.glow.fire", "palace")
	Parts.hanging_lamp(z, Vector3( 5.0, 5.10, 24.0), 6.18, "pf.glow.fire", "palace")
	Parts.hanging_lamp(z, Vector3(21.0, 5.10, 25.5), 6.18, "pf.glow.fire", "palace")
	Parts.hanging_lamp(z, Vector3(-25.0, 5.10, 24.0), 6.18, "pf.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3( 0.0, 10.60, 25.0), 16.95, "pf.glow.fire", "palace")
	z.call("lamp", Vector3( 0.0, 4.90, 24.0), Color(1.00, 0.78, 0.42), 5.6, 18.0, true)
	z.call("lamp", Vector3(21.0, 4.90, 25.5), Color(1.00, 0.80, 0.44), 5.6, 16.0, true)
	z.call("lamp", Vector3(-25.0, 4.90, 24.0), Color(1.00, 0.72, 0.34), 5.6, 15.0, true)
	z.call("lamp", Vector3( 0.0, 12.20, 25.0), Color(1.00, 0.84, 0.50), 7.2, 22.0, false)

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "two_horns_desk", Vector3(24.0, 3.4, 26.0), "Trade at the Two Horns Waterfront Factor Desk", func() -> void:
		host.call("action_two_horns_trade")
	)
	z.call("u", "customs_bench", Vector3(-9.6, 3.4, 20.8), "Compare Your Broken Seal at the Customs Stamp Bench", func() -> void:
		host.call("action_customs_stamp")
	)
	z.call("u", "warehouse_plank", Vector3(-26.0, 3.0, 27.2), "Pry Loose the Fair Warehouse Cedar Plank", func() -> void:
		host.call("action_warehouse_plank")
	, "loot")
	z.call("u", "patron_wager_ledger", Vector3(0.0, 7.8, 22.0), "Inspect the Patrons' Tea-Box Wager Ledger", func() -> void:
		host.call("action_patron_wager")
	)
	z.call("u", "vice_regal_spyglass", Vector3(0.0, 8.6, 18.8), "Sight Through the Vice-Regal Pavilion Review Spyglass", func() -> void:
		host.call("note", "vice_regal_spyglass")
	)
