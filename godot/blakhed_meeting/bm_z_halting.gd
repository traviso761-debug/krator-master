extends RefCounted
## ZONE 6: bm_halting — HALTING HOUSE, TRAVELLER COPPERSMITH & KRADZ CARTOGRAPHY ALCOVE (0.0 m).
##   - Strangers' Common Hearth & Broth Cauldron (X[-46..-18], Z[+36..+52]): warm amber peat fire,
##     hung cauldron, shared trestle tables & benches, opening north to Square & east to Ice-House!
##   - Bunk Alcoves (X[-46..-18], Z[+52..+68]): fur-and-hide sleeping platforms on salvaged plate frames,
##     woven wool blankets, and 4 stone steps rising 0.0 -> +0.6 m onto Fairfell!
##   - Traveller Coppersmith Anvil Shed (X[-68..-46], Z[+36..+52]): hammering block, burnished copper
##     kettles, tinware rack & 5-notch shepherds'-score cant tally board!
##   - Kradz Cavers' Vent-Tripod Cartography Alcove (X[-68..-46], Z[+52..+68]): bolted iron Vent-Tripod Rig
##     (fg_kradz_vent_shaft_tripod_rig), pale cyan-green fungus-lamp spot & rim-adit cave maps!
##   - 3 active lamps (Common Hearth amber, Traveller Coppersmith glow, Kradz pale fungus-lamp).

const Parts := preload("res://blakhed_meeting/bm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Floors (y = 0.0, X[-68..-18], Z[+36..+68]) & Bedrock Poché
	k.call("bx", "bm.flag",      Vector3(-32.0, -0.25, 52.0), Vector3(28.0, 0.50, 32.0), true)
	k.call("bx", "bm.slate.d",   Vector3(-57.0, -0.25, 52.0), Vector3(22.0, 0.50, 32.0), true)
	k.call("bx", "bm.poche",     Vector3(-43.0, -2.65, 52.0), Vector3(49.6, 4.24, 31.6), false)

	# ---- 2. Battered Drystone Walls & Face-Aligned Portals
	# North Wall (z = +36.0, X[-68..-18]): doorway 4.0 m W at X = -32 (u = 36.0) into Truce Square!
	k.call("wall", "bm.drystone", Vector3(-68.0, 0.0, 36.0), Vector3(-18.0, 0.0, 36.0), 4.4, 0.72, [
		{"u": 36.0, "w": 4.0, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("bx", "bm.rail.steel", Vector3(-32.0, 3.18, 36.0), Vector3(5.2, 0.34, 0.86), false)
	# Sloped battered exterior drystone plinths hugging North (Truce Square) & South (Fairfell) facades!
	k.call("battered_plinth", "bm.drystone", Vector3(-67.4, 0.0, 35.64), Vector3(-34.4, 0.0, 35.64), Vector3(0, 0, -1), 1.32, 0.44, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(-29.6, 0.0, 35.64), Vector3(-18.6, 0.0, 35.64), Vector3(0, 0, -1), 1.32, 0.44, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(-67.4, 0.6, 68.36), Vector3(-58.4, 0.6, 68.36), Vector3(0, 0,  1), 1.15, 0.40, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(-53.6, 0.6, 68.36), Vector3(-28.4, 0.6, 68.36), Vector3(0, 0,  1), 1.15, 0.40, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(-23.6, 0.6, 68.36), Vector3(-18.6, 0.6, 68.36), Vector3(0, 0,  1), 1.15, 0.40, 0.08)

	# East Wall (x = -18.0, Z[+36..+68]): doorway 3.4 m W at Z = +40 (u = 4.0) into Ice-House Loading Bay!
	k.call("wall", "bm.drystone", Vector3(-18.0, 0.0, 36.0), Vector3(-18.0, 0.0, 68.0), 4.4, 0.72, [
		{"u": 4.0, "w": 3.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	# Solid battered slate corner quoins sealing NE (-18,36) & NW (-68,36) wall ends cleanly!
	k.call("bx", "bm.slate.d", Vector3(-18.0, 2.20, 36.0), Vector3(0.94, 4.44, 0.94), true)
	k.call("bx", "bm.slate.d", Vector3(-68.0, 2.20, 36.0), Vector3(0.94, 4.44, 0.94), true)
	# West Wall (x = -68.0, Z[+36..+68])
	k.call("wall", "bm.drystone", Vector3(-68.0, 0.0, 36.0), Vector3(-68.0, 0.0, 68.0), 4.4, 0.74)
	# South Wall onto Fairfell (z = +68.0, X[-68..-18]): two 4.2 m exits at X = -56 (u=12) & X = -26 (u=42)!
	k.call("wall", "bm.drystone", Vector3(-68.0, 0.0, 68.0), Vector3(-18.0, 0.0, 68.0), 4.4, 0.74, [
		{"u": 12.0, "w": 4.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "flat"},
		{"u": 42.0, "w": 4.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "flat"},
	])
	# Heavy projecting salvaged riveted mine-rail lintels & dressed slate jamb blocks framing BOTH South Fairfell exits (visible in Shot 15!)
	for exit_x: float in [-56.0, -26.0]:
		k.call("bx", "bm.rail.steel", Vector3(exit_x, 3.44, 68.0), Vector3(5.6, 0.40, 0.98), false)
		k.call("bx", "bm.bronze",     Vector3(exit_x, 3.44, 67.50), Vector3(5.2, 0.08, 0.06), false)
		k.call("bx", "bm.slate.d",    Vector3(exit_x - 2.34, 1.62, 68.0), Vector3(0.46, 3.24, 0.88), true)
		k.call("bx", "bm.slate.d",    Vector3(exit_x + 2.34, 1.62, 68.0), Vector3(0.46, 3.24, 0.88), true)
	# 4-riser rim-slate steps rising smoothly from Halting House (0.0 m) up to Fairfell (+0.60 m at Z=+68.0) with stone side cheeks!
	k.call("stair_flight", "bm.slate", Vector3(-26.0, 0.00, 66.2), Vector3(-26.0, 0.60, 68.05), 3.8, 4)
	k.call("stair_flight", "bm.slate", Vector3(-56.0, 0.00, 66.2), Vector3(-56.0, 0.60, 68.05), 3.8, 4)
	for st_x: float in [-58.04, -53.96, -28.04, -23.96]:
		k.call("bx", "bm.kerb", Vector3(st_x, 0.34, 67.12), Vector3(0.28, 0.68, 1.85), true)

	# Internal Partitions dividing the 4 Halting House rooms cleanly!
	# N-S wall x = -46.0 (Z[+36..+68]): doorways at Z=+44 (u=8.0, w=3.4) & Z=+60 (u=24.0, w=3.2)
	k.call("wall", "bm.drystone", Vector3(-46.0, 0.0, 36.0), Vector3(-46.0, 0.0, 68.0), 4.4, 0.62, [
		{"u":  8.0, "w": 3.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
		{"u": 24.0, "w": 3.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("bx", "bm.rail.steel", Vector3(-46.0, 3.22, 44.0), Vector3(0.80, 0.34, 4.4), false)
	k.call("bx", "bm.rail.steel", Vector3(-46.0, 3.22, 60.0), Vector3(0.80, 0.34, 4.2), false)
	# E-W wall z = +52.0 (X[-68..-18]): doorways at X=-56 (u=12.0, w=3.2) & X=-32 (u=36.0, w=3.6)
	k.call("wall", "bm.drystone", Vector3(-68.0, 0.0, 52.0), Vector3(-18.0, 0.0, 52.0), 4.4, 0.62, [
		{"u": 12.0, "w": 3.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
		{"u": 36.0, "w": 3.6, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("bx", "bm.rail.steel", Vector3(-56.0, 3.22, 52.0), Vector3(4.2, 0.34, 0.80), false)
	k.call("bx", "bm.rail.steel", Vector3(-32.0, 3.22, 52.0), Vector3(4.6, 0.34, 0.80), false)
	# Airtight drystone gable attic tympana sealing z = +52.0 all the way up to the roof ridge (ZERO cross-room ceiling light bleed!)
	for gt: Array in [[-68.0, -46.0, 4.32, 6.62], [-46.0, -18.0, 4.32, 6.92]]:
		var xa_g: float = gt[0]; var xb_g: float = gt[1]; var ye_g: float = gt[2]; var yr_g: float = gt[3]
		var xm_g := (xa_g + xb_g) * 0.5
		k.call("face", "bm.drystone", PackedVector3Array([Vector3(xa_g, ye_g, 51.70), Vector3(xb_g, ye_g, 51.70), Vector3(xm_g, yr_g, 51.70)]), Vector3(0, 0, -1))
		k.call("face", "bm.drystone", PackedVector3Array([Vector3(xb_g, ye_g, 52.30), Vector3(xa_g, ye_g, 52.30), Vector3(xm_g, yr_g, 52.30)]), Vector3(0, 0,  1))

	# ---- 3. Boulder-Weighted Mossy Turf Gable Roofs (gale-cables strictly on TRUE EXTERIOR West facade!)
	k.call("gable_turf_roof", "bm.turf.moss", "bm.timber.smoke", "bm.drystone",
		-46.0, -18.0, 36.0, 68.0, 4.35, 6.80, true, 0.0, false, 0, 0.0, 0, false)
	k.call("gable_turf_roof", "bm.turf", "bm.timber.smoke", "bm.drystone",
		-68.0, -46.0, 36.0, 68.0, 4.35, 6.50, true, 0.0, true, 4, 0.0, 1, false)

	# Structural interior smoked-timber pilasters framing Coppersmith & Kradz walls cleanly under the trusses!
	for h_pz: float in [39.5, 48.5, 55.5, 64.5]:
		k.call("bx", "bm.timber.smoke", Vector3(-67.48, 2.15, h_pz), Vector3(0.28, 4.30, 0.28), true)
		k.call("bx", "bm.timber.smoke", Vector3(-46.48, 2.15, h_pz), Vector3(0.26, 4.30, 0.26), true)

	# ---- 4. Room A: Strangers' Common Hearth & Broth Cauldron (X[-46..-18], Z[+36..+52])
	Parts.perpetual_hearth(k, Vector3(-25.5, 0.0, 45.5))
	# Two shared trestle feasting tables & timber benches
	for tz: float in [41.8, 48.2]:
		k.call("bx", "bm.oak", Vector3(-37.5, 0.78, tz), Vector3(5.6, 0.12, 1.15), true)
		k.call("bx", "bm.timber.smoke", Vector3(-39.6, 0.38, tz), Vector3(0.24, 0.76, 0.95), true)
		k.call("bx", "bm.timber.smoke", Vector3(-35.4, 0.38, tz), Vector3(0.24, 0.76, 0.95), true)
		# Tin mugs & cheese loaves along tables
		k.call("cyl", "bm.tin",    Vector3(-38.6, 0.92, tz - 0.2), 0.07, 0.16, 8, false)
		k.call("cyl", "bm.cheese", Vector3(-36.8, 0.92, tz + 0.1), 0.18, 0.14, 10, false)
		k.call("bx", "bm.oak", Vector3(-37.5, 0.44, tz - 1.05), Vector3(5.2, 0.10, 0.44), true)
		k.call("bx", "bm.oak", Vector3(-37.5, 0.44, tz + 1.05), Vector3(5.2, 0.10, 0.44), true)

	# ---- 5. Room B: Bunk Alcoves (X[-46..-18], Z[+52..+68])
	# 6 Fellgang sleeping platforms of salvaged plate on drystone with fur & wool blankets!
	for bx_i: float in [-42.8, -21.2]:
		for bz_i: float in [55.5, 59.8, 64.0]:
			k.call("bx", "bm.drystone",  Vector3(bx_i, 0.24, bz_i), Vector3(2.40, 0.48, 1.45), true)
			k.call("bx", "bm.rail.steel",Vector3(bx_i, 0.52, bz_i), Vector3(2.46, 0.08, 1.50), false)
			k.call("bx", "bm.hide",      Vector3(bx_i, 0.62, bz_i), Vector3(2.15, 0.14, 1.28), false)
			var wkey := "bm.wool.red" if int(bz_i) % 2 == 0 else "bm.wool.teal"
			k.call("bx", wkey,           Vector3(bx_i + 0.25, 0.72, bz_i), Vector3(1.35, 0.08, 1.24), false)

	# ---- 6. Room C: Traveller Coppersmith Anvil Shed (X[-68..-46], Z[+36..+52])
	# Coppersmith hammering block & tapered bickiron stake anvil at (-56.5, 0, +43.5)
	k.call("cyl", "bm.timber.smoke", Vector3(-56.5, 0.44, 43.5), 0.48, 0.88, 12, true)
	k.call("cyl", "bm.iron.dark",    Vector3(-56.5, 0.68, 43.5), 0.50, 0.07, 12, false)
	k.call("bx",  "bm.iron.dark",    Vector3(-56.5, 0.98, 43.5), Vector3(0.92, 0.22, 0.34), true)
	k.call("rod", "bm.rail.steel",   Vector3(-56.96, 1.00, 43.5), Vector3(-57.58, 1.02, 43.5), 0.10, 0.03, 8, true)
	# Half-planished burnished copper kettle body + arched bronze handle + planishing mallet on anvil!
	k.call("cyl", "bm.copper",       Vector3(-56.42, 1.24, 43.5), 0.24, 0.32, 12, false)
	k.call("cyl", "bm.bronze",       Vector3(-56.42, 1.42, 43.5), 0.16, 0.06, 10, false)
	k.call("rod", "bm.oak",          Vector3(-56.05, 1.12, 43.65), Vector3(-55.70, 1.12, 43.30), 0.022, 0.020, 6, true)
	k.call("cyl", "bm.oak",          Vector3(-55.66, 1.14, 43.26), 0.07, 0.18, 8, false)
	# TRUE BATTERED DRYSTONE BRAZING HEARTH, TAPERED IRON CANOPY & RISING CHIMNEY STACK on West Wall (-66.0, 0, +44.0)!
	k.call("bx", "bm.drystone",   Vector3(-66.0, 0.58, 44.0), Vector3(2.4, 1.16, 3.6), true)
	k.call("bx", "bm.kerb",       Vector3(-66.0, 1.20, 44.0), Vector3(2.56, 0.12, 3.76), false)
	for cpz: float in [42.45, 45.55]:
		k.call("bx", "bm.drystone", Vector3(-66.2, 1.62, cpz), Vector3(1.90, 0.92, 0.68), true)
	Parts.peat_fire_cluster(k, Vector3(-65.55, 1.24, 44.0), 0.78)
	# Tapered 4-sided riveted iron brazing canopy (y = 2.08 -> 3.40) + bronze lip + drystone chimney flue up through turf roof!
	var cy0 := 2.08; var cy1 := 3.40
	var cb00 := Vector3(-67.18, cy0, 42.15); var cb10 := Vector3(-64.78, cy0, 42.15)
	var cb11 := Vector3(-64.78, cy0, 45.85); var cb01 := Vector3(-67.18, cy0, 45.85)
	var ct00 := Vector3(-67.15, cy1, 43.10); var ct10 := Vector3(-65.75, cy1, 43.10)
	var ct11 := Vector3(-65.75, cy1, 44.90); var ct01 := Vector3(-67.15, cy1, 44.90)
	for qch: Array in [
		[cb10, cb11, ct11, ct10, Vector3(0.85, 0.52, 0)],
		[cb00, cb10, ct10, ct00, Vector3(0, 0.52, -0.85)],
		[cb11, cb01, ct01, ct11, Vector3(0, 0.52,  0.85)],
		[cb01, cb00, ct00, ct01, Vector3(-0.85, 0.52, 0)],
	]:
		var n_ch: Vector3 = (qch[4] as Vector3).normalized()
		var oh_c := n_ch * 0.035
		k.call("quad", "bm.rail.steel", (qch[0] as Vector3) + oh_c, (qch[1] as Vector3) + oh_c, (qch[2] as Vector3) + oh_c, (qch[3] as Vector3) + oh_c, n_ch)
		k.call("quad", "bm.iron.rust",  (qch[1] as Vector3) - oh_c, (qch[0] as Vector3) - oh_c, (qch[3] as Vector3) - oh_c, (qch[2] as Vector3) - oh_c, -n_ch)
	k.call("bx", "bm.bronze",   Vector3(-64.78, cy0, 44.0),  Vector3(0.14, 0.16, 3.82), false)
	k.call("bx", "bm.bronze",   Vector3(-65.98, cy0, 42.15), Vector3(2.48, 0.16, 0.14), false)
	k.call("bx", "bm.bronze",   Vector3(-65.98, cy0, 45.85), Vector3(2.48, 0.16, 0.14), false)
	k.call("bx", "bm.drystone", Vector3(-66.48, 5.20, 44.0), Vector3(1.42, 3.65, 1.85), true)
	k.call("bx", "bm.kerb",     Vector3(-66.48, 7.12, 44.0), Vector3(1.64, 0.22, 2.08), false)
	# Standing leather brazing bellows, rolled copper sheet rack, coal tub & bright Traveller wool wall hanging!
	k.call("bx",  "bm.timber.smoke", Vector3(-65.6, 0.48, 46.8), Vector3(1.20, 0.96, 1.35), true)
	k.call("bx",  "bm.hide.dark",    Vector3(-65.6, 1.12, 46.8), Vector3(1.02, 0.34, 1.15), false)
	k.call("rod", "bm.iron.dark",    Vector3(-65.6, 1.12, 46.2), Vector3(-65.6, 1.24, 45.0), 0.09, 0.05, 8, true)
	k.call("bx",  "bm.oak",          Vector3(-63.4, 0.44, 49.0), Vector3(2.6, 0.88, 1.2), true)
	k.call("bx",  "bm.copper",       Vector3(-63.4, 0.94, 49.0), Vector3(1.8, 0.08, 0.82), false)
	for cr_i in 3:
		k.call("cyl", "bm.copper",   Vector3(-62.4 + float(cr_i) * 0.32, 1.22, 49.0), 0.12, 0.50, 10, false)
	k.call("bx",  "bm.wool.ochre",   Vector3(-59.2, 0.36, 46.8), Vector3(0.76, 0.72, 0.76), true)
	k.call("bx",  "bm.wool.red",     Vector3(-46.55, 2.15, 48.8), Vector3(0.08, 1.85, 2.8), false)
	k.call("bx",  "bm.wool.ochre",   Vector3(-46.60, 2.15, 48.8), Vector3(0.04, 1.45, 2.3), false)
	# Lived-in foreground Coppersmith floor dressing: woven Traveller rug, quench & charcoal tubs, ingot crates & tinning bench!
	k.call("bx",  "bm.wool.red",     Vector3(-56.2, 0.020, 44.8), Vector3(5.6, 0.02, 4.4), false)
	k.call("bx",  "bm.wool.ochre",   Vector3(-56.2, 0.036, 44.8), Vector3(4.6, 0.015, 3.4), false)
	k.call("cyl", "bm.oak",          Vector3(-53.2, 0.44, 46.4), 0.40, 0.88, 10, true)
	k.call("cyl", "bm.iron.dark",    Vector3(-53.2, 0.68, 46.4), 0.415, 0.06, 10, false)
	k.call("cyl", "bm.water",        Vector3(-53.2, 0.84, 46.4), 0.34, 0.06, 10, false)
	k.call("cyl", "bm.oak",          Vector3(-54.4, 0.38, 47.4), 0.36, 0.76, 10, true)
	k.call("cyl", "bm.peat.brick",   Vector3(-54.4, 0.74, 47.4), 0.30, 0.14, 8, false)
	k.call("bx",  "bm.oak",          Vector3(-58.8, 0.38, 49.4), Vector3(2.8, 0.76, 1.08), true)
	k.call("bx",  "bm.copper",       Vector3(-59.3, 0.84, 49.4), Vector3(0.84, 0.16, 0.62), false)
	k.call("cyl", "bm.copper",       Vector3(-58.1, 0.94, 49.4), 0.22, 0.34, 10, false)
	k.call("bx",  "bm.timber",       Vector3(-51.6, 0.36, 49.5), Vector3(1.15, 0.72, 0.96), true)
	k.call("cyl", "bm.copper",       Vector3(-51.72, 0.88, 49.5), 0.19, 0.28, 12, false)
	k.call("cyl", "bm.bronze",       Vector3(-51.72, 1.05, 49.5), 0.13, 0.06, 10, false)
	k.call("rod", "bm.copper",       Vector3(-51.56, 0.86, 49.5), Vector3(-51.34, 1.04, 49.42), 0.028, 0.016, 6, true)
	k.call("rod", "bm.oak",          Vector3(-51.36, 0.76, 49.72), Vector3(-51.14, 0.76, 49.28), 0.020, 0.018, 6, true)
	k.call("bx",  "bm.timber",       Vector3(-50.2, 0.30, 48.8), Vector3(0.82, 0.60, 0.82), true)
	k.call("bx",  "bm.copper",       Vector3(-50.2, 0.66, 48.8), Vector3(0.62, 0.12, 0.56), false)
	# Varied artisanal Traveller copperware & tinware display counter + asymmetrical hanging kettle/pan rail (ZERO robotic clones!)
	k.call("bx", "bm.oak",          Vector3(-55.6, 0.48, 38.6), Vector3(8.4, 0.96, 1.4), true)
	k.call("bx", "bm.wool.teal",    Vector3(-55.6, 0.98, 38.6), Vector3(8.0, 0.04, 1.44), false)
	for rx_k: float in [-59.5, -51.7]:
		k.call("bx", "bm.timber.smoke", Vector3(rx_k, 1.92, 38.6), Vector3(0.18, 1.96, 0.18), true)
	k.call("rod", "bm.iron.dark", Vector3(-59.55, 2.85, 38.6), Vector3(-51.65, 2.85, 38.6), 0.036, 0.036, 6, true)
	# Counter ware 1: Tall spouted hammered copper water ewer with curved spout & handle
	k.call("cyl", "bm.copper", Vector3(-58.8, 1.24, 38.6), 0.18, 0.46, 12, false)
	k.call("cyl", "bm.bronze", Vector3(-58.8, 1.50, 38.6), 0.11, 0.12, 10, false)
	k.call("rod", "bm.copper", Vector3(-58.65, 1.22, 38.6), Vector3(-58.38, 1.48, 38.6), 0.032, 0.018, 6, true)
	# Counter ware 2: Nested stack of 3 graduated pewter & tin bowls
	k.call("cyl", "bm.tin",    Vector3(-57.4, 1.07, 38.6), 0.28, 0.14, 12, false)
	k.call("cyl", "bm.tin",    Vector3(-57.4, 1.18, 38.6), 0.22, 0.12, 12, false)
	k.call("cyl", "bm.bronze", Vector3(-57.4, 1.28, 38.6), 0.16, 0.10, 10, false)
	# Counter ware 3: Wide shallow copper stewpan with long riveted iron skillet handle
	k.call("cyl", "bm.copper",    Vector3(-55.8, 1.09, 38.6), 0.34, 0.16, 14, false)
	k.call("rod", "bm.iron.dark", Vector3(-55.5, 1.15, 38.6), Vector3(-54.85, 1.26, 38.95), 0.024, 0.020, 6, true)
	# Counter ware 4: Bulbous copper samovar cauldron + rolled trade copper sheet coils + brass balance weights!
	k.call("cyl", "bm.copper", Vector3(-54.1, 1.22, 38.5), 0.24, 0.40, 12, false)
	k.call("cyl", "bm.bronze", Vector3(-54.1, 1.46, 38.5), 0.17, 0.10, 10, false)
	k.call("rod", "bm.copper", Vector3(-53.2, 1.10, 38.3), Vector3(-52.3, 1.10, 38.9), 0.11, 0.11, 10, true)
	k.call("cyl", "bm.bronze", Vector3(-52.1, 1.14, 38.4), 0.13, 0.26, 10, false)
	# Varied asymmetrical hanging vessels along overhead rail (pans, ladles, deep kettle, tin colander at staggered heights!)
	for hv: Array in [
		[-58.6, 2.28, 0.24, 0.10, "bm.copper", true],
		[-57.3, 2.12, 0.19, 0.30, "bm.copper", false],
		[-55.9, 2.38, 0.26, 0.08, "bm.bronze", true],
		[-54.4, 2.18, 0.16, 0.26, "bm.tin",    false],
		[-52.8, 2.32, 0.22, 0.20, "bm.copper", false],
	]:
		var hx: float = hv[0]; var hy: float = hv[1]; var hr: float = hv[2]; var hh: float = hv[3]
		k.call("rod", "bm.bolt", Vector3(hx, 2.85, 38.6), Vector3(hx, hy + hh * 0.5, 38.6), 0.015, 0.015, 5, true)
		k.call("cyl", str(hv[4]), Vector3(hx, hy, 38.6), hr, hh, 12, false)
		if bool(hv[5]):
			k.call("rod", "bm.iron.dark", Vector3(hx + hr * 0.8, hy, 38.6), Vector3(hx + hr + 0.32, hy - 0.14, 38.6), 0.018, 0.016, 5, true)
	# Rich South-wall Coppersmith workshop shelving, hammered copper discs, hanging iron shears & Traveller banner (kills blank left wall in Shot 14!)
	k.call("bx", "bm.timber.smoke", Vector3(-62.2, 1.45, 51.32), Vector3(5.8, 2.90, 0.72), true)
	for sh_c: float in [0.78, 1.56, 2.34]:
		k.call("bx", "bm.oak", Vector3(-62.2, sh_c, 51.10), Vector3(5.5, 0.10, 0.82), false)
	for ci_s in 4:
		var cx_s := -64.2 + float(ci_s) * 1.32
		k.call("cyl", "bm.copper" if ci_s % 2 == 0 else "bm.tin", Vector3(cx_s, 1.00, 51.05), 0.24, 0.32, 10, false)
		k.call("bx",  "bm.copper" if ci_s % 2 == 1 else "bm.bronze", Vector3(cx_s + 0.18, 1.72, 51.05), Vector3(0.56, 0.22, 0.44), false)
		k.call("cyl", "bm.bronze", Vector3(cx_s, 2.54, 51.05), 0.18, 0.28, 10, false)
	# Staked tinsmith's mandrelling workbench, rolled rugs & scrap-copper hod framing Shot 14 foreground!
	k.call("bx",  "bm.wool.teal",  Vector3(-49.6, 2.10, 51.45), Vector3(2.8, 1.90, 0.08), false)
	k.call("bx",  "bm.wool.ochre", Vector3(-49.6, 2.10, 51.40), Vector3(2.2, 1.35, 0.05), false)
	k.call("bx",  "bm.oak",        Vector3(-50.8, 0.76, 46.8), Vector3(2.2, 0.12, 0.96), true)
	k.call("bx",  "bm.timber.smoke", Vector3(-51.6, 0.38, 46.8), Vector3(0.20, 0.76, 0.82), true)
	k.call("bx",  "bm.timber.smoke", Vector3(-50.0, 0.38, 46.8), Vector3(0.20, 0.76, 0.82), true)
	k.call("cyl", "bm.copper",     Vector3(-51.2, 0.98, 46.8), 0.22, 0.30, 10, false)
	k.call("rod", "bm.iron.dark",  Vector3(-50.5, 0.88, 46.6), Vector3(-49.8, 0.88, 47.0), 0.032, 0.018, 6, true)
	k.call("cyl", "bm.wool.red",   Vector3(-58.4, 0.68, 50.6), 0.18, 1.32, 10, true)
	k.call("cyl", "bm.wool.ochre", Vector3(-57.9, 0.64, 50.7), 0.16, 1.24, 10, true)
	# UNOBSTRUCTED 5-Notch Traveller Cant Tally Board mounted prominently on North-West wall (well clear of kettle wires!)
	k.call("bx", "bm.timber.smoke", Vector3(-63.0, 2.18, 36.55), Vector3(3.4, 1.50, 0.16), false)
	k.call("bx", "bm.slate.d",      Vector3(-63.0, 2.18, 36.64), Vector3(3.0, 1.20, 0.06), false)
	Parts.shepherds_score_marks(k, Vector3(-63.9, 1.92, 36.70), Vector3(0, 0, 1), 3)
	Parts.shepherds_score_marks(k, Vector3(-63.0, 1.92, 36.70), Vector3(0, 0, 1), 3)
	Parts.shepherds_score_marks(k, Vector3(-62.1, 1.92, 36.70), Vector3(0, 0, 1), 3)

	# ---- 7. Room D: Kradz Cavers' Vent-Tripod Cartography Alcove (X[-68..-46], Z[+52..+68]) — ZERO FLOATING LAMPS!
	Parts.kradz_vent_tripod(k, Vector3(-58.5, 0.0, 59.5))
	# Varied asymmetrical cave-survey gear along West wall + 2 WALL-BOLTED IRON SCONCE FUNGUS-LAMPS (ZERO uniform museum plinths!)
	for sz_sc: float in [55.2, 61.6]:
		k.call("bx",  "bm.iron.dark",  Vector3(-67.54, 2.52, sz_sc), Vector3(0.16, 0.56, 0.24), false)
		k.call("rod", "bm.iron.dark",  Vector3(-67.52, 2.66, sz_sc), Vector3(-66.35, 2.66, sz_sc), 0.030, 0.026, 6, true)
		k.call("rod", "bm.iron.dark",  Vector3(-67.52, 2.30, sz_sc), Vector3(-66.68, 2.66, sz_sc), 0.024, 0.024, 6, true)
		k.call("rod", "bm.iron.dark",  Vector3(-66.38, 2.66, sz_sc), Vector3(-66.38, 2.34, sz_sc), 0.018, 0.018, 5, true)
		k.call("cyl", "bm.iron.dark",  Vector3(-66.38, 2.32, sz_sc), 0.19, 0.06, 10, false)
		k.call("cyl", "bm.kradz.glow", Vector3(-66.38, 2.12, sz_sc), 0.14, 0.30, 10, false)
		k.call("cyl", "bm.iron.dark",  Vector3(-66.38, 1.94, sz_sc), 0.18, 0.06, 10, false)
	# Station 1 (NW): Iron-strapped caver gear chest, canvas expedition packs & coiled cliff-line on floor
	k.call("bx",  "bm.iron.rust",  Vector3(-66.1, 0.42, 54.8), Vector3(1.25, 0.84, 1.65), true)
	k.call("bx",  "bm.bronze",     Vector3(-66.1, 0.86, 54.8), Vector3(1.28, 0.06, 1.68), false)
	k.call("cyl", "bm.sack",       Vector3(-65.9, 1.18, 54.5), 0.32, 0.56, 10, false)
	k.call("cyl", "bm.hemp",       Vector3(-64.7, 0.22, 55.4), 0.42, 0.36, 12, false)
	# Station 2 (Mid-West): Low duckboard pallet stacked unevenly with double coiled deep-shaft hawsers & leaning brass depth-poles!
	k.call("bx",  "bm.timber",     Vector3(-66.2, 0.10, 58.3), Vector3(1.50, 0.20, 2.10), true)
	k.call("cyl", "bm.hemp",       Vector3(-66.2, 0.40, 57.8), 0.48, 0.38, 12, false)
	k.call("cyl", "bm.hemp",       Vector3(-66.1, 0.74, 57.9), 0.38, 0.30, 12, false)
	k.call("cyl", "bm.plank.pale", Vector3(-66.2, 0.42, 59.0), 0.34, 0.42, 10, false)
	for dp_i in 3:
		var dpz := 57.5 + float(dp_i) * 0.45
		k.call("rod", "bm.oak", Vector3(-65.35, 0.18, dpz), Vector3(-67.22, 2.18, dpz + 0.12), 0.026, 0.022, 6, true)
	# Station 3 (SW): Stepped mineral-core specimen workbench, glowing quartz/slate cores & caving satchel!
	k.call("bx",  "bm.oak",        Vector3(-66.0, 0.78, 62.6), Vector3(1.35, 0.12, 2.60), true)
	k.call("bx",  "bm.timber.smoke", Vector3(-66.0, 0.38, 61.5), Vector3(1.15, 0.76, 0.20), true)
	k.call("bx",  "bm.timber.smoke", Vector3(-66.0, 0.38, 63.7), Vector3(1.15, 0.76, 0.20), true)
	k.call("bx",  "bm.slate.pale", Vector3(-66.0, 0.94, 62.0), Vector3(0.56, 0.20, 0.72), false)
	k.call("bx",  "bm.hide.dark",  Vector3(-66.0, 0.96, 63.2), Vector3(0.62, 0.26, 0.56), false)
	# Foreground Kradz Alcove floor dressing (woven teal runner, oak map-scroll chest, specimen jars & survey basket!)
	k.call("bx",  "bm.wool.teal",  Vector3(-56.2, 0.022, 58.2), Vector3(4.6, 0.02, 3.8), false)
	k.call("bx",  "bm.timber",     Vector3(-54.4, 0.28, 56.0), Vector3(0.92, 0.56, 0.68), true)
	k.call("rod", "bm.parch",      Vector3(-54.6, 0.60, 55.8), Vector3(-54.1, 0.60, 56.2), 0.045, 0.045, 6, true)
	k.call("cyl", "bm.kradz.glow", Vector3(-54.1, 0.70, 55.8), 0.075, 0.20, 8, false)
	k.call("cyl", "bm.hemp",       Vector3(-52.8, 0.18, 57.2), 0.36, 0.32, 10, false)
	k.call("cyl", "bm.sack",       Vector3(-52.2, 0.32, 58.1), 0.28, 0.60, 10, true)
	# Stowed horizontal caver's expedition rope-ladder hanging from two bolted iron wall hooks on North wall (clearly stowed gear, NOT ladder to nowhere!)
	for hk_x: float in [-63.2, -60.4]:
		k.call("bx",  "bm.iron.dark", Vector3(hk_x, 2.02, 52.42), Vector3(0.14, 0.22, 0.16), false)
		k.call("rod", "bm.iron.dark", Vector3(hk_x, 2.02, 52.45), Vector3(hk_x, 2.02, 52.72), 0.028, 0.022, 6, true)
	for ly_r: float in [1.72, 2.26]:
		k.call("rod", "bm.hemp", Vector3(-63.8, ly_r, 52.64), Vector3(-59.8, ly_r, 52.64), 0.026, 0.026, 6, true)
	for rung_i in 7:
		var rx_l := -63.4 + float(rung_i) * 0.54
		k.call("rod", "bm.oak", Vector3(rx_l, 1.66, 52.64), Vector3(rx_l, 2.32, 52.64), 0.030, 0.030, 6, true)
	# Grounded timber rack of iron cliff-picks & cave pitons + geological core-specimen shelves!
	k.call("bx", "bm.timber", Vector3(-62.5, 0.48, 66.8), Vector3(3.4, 0.96, 1.15), true)
	for pi_k in 4:
		var pkx := -63.6 + float(pi_k) * 0.74
		k.call("rod", "bm.oak",       Vector3(pkx, 0.96, 66.8), Vector3(pkx, 1.88, 67.2), 0.028, 0.024, 6, true)
		k.call("rod", "bm.iron.dark", Vector3(pkx - 0.24, 1.82, 67.18), Vector3(pkx + 0.24, 1.86, 67.18), 0.032, 0.018, 6, true)
	k.call("bx", "bm.timber.smoke", Vector3(-47.2, 1.15, 64.2), Vector3(1.15, 2.30, 4.2), true)
	for s_y: float in [0.70, 1.45, 2.15]:
		k.call("bx", "bm.slate.pale", Vector3(-47.55, s_y, 64.2), Vector3(0.46, 0.22, 3.6), false)

	# ---- 8. 3 Active Lamps (Warm Common Hearth, Dramatic Shadow-Casting Coppersmith Brazing Forge, Pale Cyan-Green Kradz Fungus-Lamp — ZERO cross-room bleed!)
	z.call("lamp", Vector3(-28.0, 2.60, 45.5), Color(1.00, 0.62, 0.24), 11.5, 19.0, true)   # Strangers' Common Hearth amber
	z.call("lamp", Vector3(-63.8, 2.15, 43.8), Color(1.00, 0.48, 0.12), 16.5, 16.0, true)   # Dramatic shadow-casting Coppersmith brazing forge (range stops short of Kradz!)
	z.call("lamp", Vector3(-59.2, 2.42, 61.0), Color(0.32, 0.94, 0.80), 11.6, 10.6, true)   # Kradz Cavers' pale fungus-lamp (range stops cleanly at z=52 doorway!)

	# ---- 9. Interactive [E] Gadgets (#15-#16) + Highlight Shapes
	var hl := {}
	var m_hl := StandardMaterial3D.new(); m_hl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_hl.albedo_color = Color(1, 1, 1, 0.0)
	hl["traveller_copper_anvil"] = [Parts.hl_box(z, Vector3(-56.5, 0.9, 43.5), Vector3(1.5, 1.6, 1.5), lmask, m_hl)]
	hl["kradz_vent_tripod"]      = [Parts.hl_box(z, Vector3(-58.5, 1.6, 59.5), Vector3(2.8, 3.2, 2.8), lmask, m_hl)]
	z.set_meta("hl_shapes", hl)

	z.call("u", "traveller_copper_anvil", Vector3(-56.5, 1.15, 45.0), "Trade copper kettles and inspect cant tally", func() -> void: host.call("action_trade_coppersmith"), "use")
	z.call("u", "kradz_vent_tripod",      Vector3(-56.8, 1.25, 58.2), "Examine Kradz Vent-Tripod and cave maps", func() -> void: host.call("action_inspect_kradz_tripod"), "use")
