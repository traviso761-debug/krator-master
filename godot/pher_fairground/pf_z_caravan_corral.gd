extends RefCounted
## ZONE VI: caravan_corral — NORTH VALLEY CARAVAN GATE, TWO HORNS LIVESTOCK & PACK-BEAST ASSAY YARD (+5.80 m)!
##   - Monumental North Valley Caravan Gate Pishtaq (5.20 m W x 5.40 m H unobstructed beast clearance!)
##     receiving the 105 km Qol Siṭrīm mountain caravan road from Thalaba & Dalab
##   - Iron-shod timber Caravan Weigh-Bridge [E] + Open Qualifying Harness & Assay Trial Post [E]
##     (completing the open qualifying trial grants event.pher_champion_badge in-world!)
##   - Two Horns Livestock & Pack-Beast Assay Yard (livestock_assay_yard): sculpted organic domesticated
##     Pack-Glyptodonts & Highland Pack-Mules, cedar lean-to stables, fodder troughs, brass assay scales,
##     and Backstage Assay Postern [E] (pher.two_horns_backstage_tally!)
##   - Thalaba & Dalab Sulfur-Wagon Unloading Yard (thalaba_wagon_yard): spoked highland ox-wagons
##     heaped with yellow brimstone sulfur blocks & amber hearth-wax bricks!
## Cleanly split across x = 0.0 for airtight N-S long-section poché!

const Parts := preload("res://pher_fairground/pf_parts.gd")
const Dress := preload("res://pher_fairground/pf_dress.gd")


static func build(z: Node3D) -> void:
	Dress.dress_caravan(z)   # working clutter (pf_dress.gd)
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Walkable Flagstone & Packed-Earth Caravan Yards at y = +5.80 m (split cleanly at x = 0.0!)
	# caravan_gate_court [-16..+16] x [-44..-22] (split at x = 0.0!)
	k.call("bx", "pf.trav.d", Vector3( -8.0, 5.55, -33.0), Vector3(16.0, 0.50, 22.0), true)
	k.call("bx", "pf.trav.d", Vector3(  8.0, 5.55, -33.0), Vector3(16.0, 0.50, 22.0), true)
	# livestock_assay_yard [-36..-16] x [-44..-22] & thalaba_wagon_yard [+16..+36] x [-44..-22]
	k.call("bx", "pf.sand",   Vector3(-26.0, 5.55, -33.0), Vector3(20.0, 0.50, 22.0), true)
	k.call("bx", "pf.sand",   Vector3( 26.0, 5.55, -33.0), Vector3(20.0, 0.50, 22.0), true)
	# Solid earth poché directly beneath y = +5.28 extending flush to z = -45.20 beneath North Gate Pishtaq (P0-6!)
	k.call("bx", "pf.poche",  Vector3(-18.02, 4.98, -33.60), Vector3(35.86, 0.54, 23.20), false)
	k.call("bx", "pf.poche",  Vector3( 18.02, 4.98, -33.60), Vector3(35.86, 0.54, 23.20), false)

	# Wide 4-Riser Stone Caravan Ramps rising +5.20 -> +5.78 m along z = -22.0 (2 cm below floor -> 0 coplanar!)
	k.call("stair_flight", "pf.trav", Vector3(  0.0, 5.20, -20.4), Vector3(  0.0, 5.78, -22.18), 11.6, 4)
	k.call("stair_flight", "pf.trav", Vector3(-22.0, 5.20, -20.4), Vector3(-22.0, 5.78, -22.18),  6.8, 4)
	k.call("stair_flight", "pf.trav", Vector3( 22.0, 5.20, -20.4), Vector3( 22.0, 5.78, -22.18),  6.8, 4)

	# ---- 2. MONUMENTAL NORTH VALLEY CARAVAN GATE PISHTAQ (z = -44.0, 5.20 m W x 5.40 m H!)
	# Closed perimeter enclosure keeping WalkAudit leaks = 0 while framing the high mountain valley!
	k.call("wall", "pf.plaster", Vector3(-36.0, 5.80, -44.0), Vector3(36.0, 5.80, -44.0), 4.60, 0.75, [
		{"u": 36.0, "w": 5.20, "y": -0.02, "h": 4.20, "orders": 1, "head": "point"},
	])
	# Carved travertine buttress pilasters, recessed blind brick niches & terracotta coping articulating the 72 m north wall!
	for bpx: float in [-30.0, -23.0, -16.0, -9.5, 9.5, 16.0, 23.0, 30.0]:
		k.call("bx", "pf.trav.d", Vector3(bpx, 8.10, -43.52), Vector3(0.76, 4.60, 0.34), false)
	for bnx: float in [-26.5, -19.5, -12.8, 12.8, 19.5, 26.5]:
		k.call("bx", "pf.brick",  Vector3(bnx, 7.80, -43.58), Vector3(3.40, 2.60, 0.14), false)
		k.call("bx", "pf.trav.d", Vector3(bnx, 9.16, -43.52), Vector3(3.68, 0.20, 0.24), false)
		k.call("bx", "pf.trav.d", Vector3(bnx, 6.42, -43.52), Vector3(3.68, 0.20, 0.24), false)
	k.call("bx", "pf.roof.tile", Vector3(-20.4, 10.54, -44.0), Vector3(31.0, 0.28, 1.04), false)
	k.call("bx", "pf.roof.tile", Vector3( 20.4, 10.54, -44.0), Vector3(31.0, 0.28, 1.04), false)
	# Basalt cobble caravan wheel-rut tracks framing the unobstructed central Caravan Gate axis & east wagon yard approach (clears well cleanly!)
	# (laid as raised chamfered setts, worn shell-stone with a basalt sett here and there: a fixed index pattern, no draws)
	var sk_r: RefCounted = k.get("k")
	for wtx: float in [-1.55, 1.55]:
		for si in 61:
			for sj in 2:
				var sx0 := wtx - 0.32 + float(sj) * 0.34
				var sz0 := -43.4 + float(si) * 0.34
				var skey := "pf.basalt" if (si * 7 + sj * 13 + int(wtx * 10.0)) % 5 == 0 else "pf.glypt.shell"
				sk_r.call("bx", skey, sx0, 5.78, sz0, sx0 + 0.30, 5.83 + 0.012 * float((si + sj) % 3), sz0 + 0.30, 0.03)
	for wtz: float in [-31.8, -29.2]:
		for si in 48:
			for sj in 2:
				var sx1 := 1.84 + float(si) * 0.34
				var sz1 := wtz - 0.32 + float(sj) * 0.34
				var skey2 := "pf.basalt" if (si * 11 + sj * 5 + int(absf(wtz))) % 5 == 0 else "pf.glypt.shell"
				sk_r.call("bx", skey2, sx1, 5.78, sz1, sx1 + 0.30, 5.83 + 0.012 * float((si + 2 * sj) % 3), sz1 + 0.30, 0.03)
	# Solid timber iron-studded Caravan Gate Portcullis Grille closing outer north portal cleanly (no walk leak!)
	k.call("bx", "pf.walnut", Vector3(0.0, 7.90, -44.28), Vector3(5.40, 4.20, 0.24), true)
	for gbx: float in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		k.call("bx", "pf.iron", Vector3(gbx, 7.90, -44.12), Vector3(0.14, 4.10, 0.14), false)
	# Twin Tall Battered Xanadui Pishtaq Towers with Stepped Merlons, Seamless Glazed Cobalt Spandrel & Grounded Poché!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "pf.trav.d", Vector3(sx * 3.85, 10.20, -44.0), Vector3(2.20, 8.80, 1.85), true)
		k.call("bx", "pf.kashi",  Vector3(sx * 3.85, 10.20, -43.04), Vector3(1.36, 5.80, 0.08), false)
		k.call("bx", "pf.ochre",  Vector3(sx * 3.85, 14.78, -44.0), Vector3(2.46, 0.38, 2.10), false)
		for mx_m: float in [-0.76, 0.0, 0.76]:
			k.call("bx", "pf.trav.d", Vector3(sx * 3.85 + mx_m, 15.26, -43.36), Vector3(0.46, 0.58, 0.42), false)
	k.call("bx", "pf.plaster", Vector3(-2.10, 11.45, -44.0), Vector3(4.20, 2.90, 1.65), true)
	k.call("bx", "pf.plaster", Vector3( 2.10, 11.45, -44.0), Vector3(4.20, 2.90, 1.65), true)
	k.call("bx", "pf.cobalt",  Vector3(-1.40, 11.75, -43.14), Vector3(2.80, 1.15, 0.08), false)   # halves meet flush at x = 0.0 -> ZERO seam!
	k.call("bx", "pf.cobalt",  Vector3( 1.40, 11.75, -43.14), Vector3(2.80, 1.15, 0.08), false)
	k.call("bx", "pf.poche",   Vector3(-0.08, 11.45, -44.0), Vector3(0.14, 2.86, 1.42), false)
	k.call("bx", "pf.poche",   Vector3(-0.08,  5.50, -44.36), Vector3(0.14, 0.72, 1.32), false)   # ties Pishtaq base flush into earth poché!
	Parts.xanadu_sign(z, Vector3(0.0, 10.65, -43.08), Vector3(0, 0, 0), "QOL_SITRIM", "CARAVAN_GATE", lmask, Color(0.24, 0.14, 0.08), 3.40, 0.92)
	# Side perimeter walls closing West (x = -36.0) & East (x = +36.0) of the Corral Yards + East Wall Articulation!
	k.call("wall", "pf.trav.d", Vector3(-36.0, 5.80, -44.0), Vector3(-36.0, 5.80, -22.0), 4.20, 0.70, [])
	k.call("bx",   "pf.trav.d", Vector3(-36.0, 7.60, -22.0), Vector3(0.92, 4.80, 0.92), true)  # Seals SW wall end cleanly!
	k.call("wall", "pf.trav.d", Vector3( 36.0, 5.80, -44.0), Vector3( 36.0, 5.80, -22.0), 4.20, 0.70, [])
	# Dressed buttress pilasters, blind brick panels & terracotta coping articulating East Corral perimeter wall (x = +36.0)!
	for epz_c: float in [-43.2, -37.2, -31.2, -25.2]:
		k.call("bx", "pf.trav.d", Vector3(35.50, 7.90, epz_c), Vector3(0.32, 4.20, 0.72), false)
	for enz_c: float in [-40.2, -34.2, -28.2]:
		k.call("bx", "pf.brick",  Vector3(35.56, 7.65, enz_c), Vector3(0.14, 2.30, 3.20), false)
		k.call("bx", "pf.trav.d", Vector3(35.52, 8.88, enz_c), Vector3(0.22, 0.18, 3.44), false)
	k.call("bx", "pf.roof.tile", Vector3(36.0, 10.14, -33.0), Vector3(1.04, 0.28, 22.4), false)
	# South retaining wing walls closing outer corral corners cleanly (x: -36..-28 & +28..+36 at z = -22.0)
	k.call("wall", "pf.trav.d", Vector3(28.0, 5.80, -22.0), Vector3(36.0, 5.80, -22.0), 3.80, 0.65, [])

	# ---- 3. ROOFED CARAVAN WEIGH-BRIDGE PAVILION [E] (stone footings, carved brackets, pitched terracotta hood, balance pans & dial!)
	k.call("bx", "pf.basalt.d", Vector3(-6.6, 5.87, -34.2), Vector3(4.80, 0.18, 4.30), true)
	k.call("bx", "pf.oak",      Vector3(-6.6, 6.00, -34.2), Vector3(4.20, 0.10, 3.74), false)
	for wx: float in [-8.9, -4.3]:
		k.call("bx", "pf.trav.d", Vector3(wx, 6.13, -34.2), Vector3(0.64, 0.66, 0.64), true)
		k.call("bx", "pf.walnut", Vector3(wx, 7.98, -34.2), Vector3(0.34, 3.06, 0.34), true)
		k.call("bx", "pf.lacquer",Vector3(wx + (0.42 if wx < -6.6 else -0.42), 9.10, -34.2), Vector3(0.62, 0.28, 0.22), false)
	k.call("bx", "pf.walnut", Vector3(-6.6, 9.52, -34.2), Vector3(5.40, 0.34, 0.38), false)
	k.call("bx", "pf.cedar",  Vector3(-6.6, 9.80, -34.2), Vector3(5.60, 0.16, 0.44), false)
	for wr_s: float in [-1.0, 1.0]:
		var wb_rf := MeshInstance3D.new()
		var wb_bm := BoxMesh.new(); wb_bm.size = Vector3(5.80, 0.14, 1.16)
		wb_rf.mesh = wb_bm; wb_rf.position = Vector3(-6.6, 10.06, -34.2 + wr_s * 0.46)
		wb_rf.rotation.x = wr_s * 0.38; wb_rf.layers = lmask
		wb_rf.material_override = mats_ref.call("mat", "pf.roof.tile") as Material
		z.add_child(wb_rf)
	# Suspended brass steelyard balance beam, twin hanging scale pans & mechanical brass weight dial!
	k.call("bx",  "pf.iron",   Vector3(-6.6, 9.08, -34.2), Vector3(4.10, 0.14, 0.14), false)
	k.call("cyl", "pf.brass",  Vector3(-6.6, 9.26, -34.2), 0.14, 0.32, 12, false)
	Parts.num_dial(z, Vector3(-6.6, 9.52, -33.98), Vector3(0, 0, 0), "80", lmask, Color(0.92, 0.24, 0.16), 0.72)
	for wpx_b: float in [-8.2, -5.0]:
		k.call("bx",  "pf.iron",  Vector3(wpx_b, 8.20, -34.2), Vector3(0.05, 1.66, 0.05), false)
		k.call("cyl", "pf.brass", Vector3(wpx_b, 7.34, -34.2), 0.44, 0.12, 12, false)
	k.call("cyl", "pf.brass", Vector3(-5.0, 7.58, -34.2), 0.28, 0.36, 12, false)   # heavy brass standard counterweight!
	Parts.sculpted_pack_mule(z, Vector3(-6.8, 6.06, -34.2), 14.0, lmask, mats_ref, 1.04)
	Parts.stacked_barrels_and_crates(k, Vector3(-11.4, 5.80, -31.8), "pf.sulfur")
	Parts.stacked_barrels_and_crates(k, Vector3(-14.6, 5.80, -28.0), "pf.wax")
	Parts.archival_chest(k, Vector3(-10.4, 5.80, -25.8), "pf.carv.w", "pf.iron")
	# Stone caravan watering & fodder trough + heaped sulfur sacks + tethered mule hitching posts enriching the forecourt!
	k.call("bx", "pf.trav.d", Vector3(-10.8, 6.14, -37.2), Vector3(2.80, 0.68, 0.96), true)
	k.call("bx", "pf.reed",   Vector3(-10.8, 6.50, -37.2), Vector3(2.40, 0.14, 0.66), false)
	for hpx: float in [-13.2, -9.8]:
		k.call("cyl", "pf.walnut", Vector3(hpx, 6.38, -29.8), 0.11, 1.16, 8, true)
		k.call("cyl", "pf.iron",   Vector3(hpx, 6.72, -29.8), 0.13, 0.08, 8, false)
	k.call("bx", "pf.walnut", Vector3(-11.5, 6.72, -29.8), Vector3(3.40, 0.09, 0.09), false)
	for ssi in 4:
		var ssp := Vector3(-13.6 + float(ssi) * 0.85, 5.80, -35.8 + float(ssi % 2) * 0.45)
		var sh_k := 0.72 + float(ssi % 3) * 0.10
		var sprof: Array[Vector2] = [Vector2(0.30, 0.0), Vector2(0.38, sh_k * 0.34), Vector2(0.35, sh_k * 0.72), Vector2(0.22, sh_k * 0.90), Vector2(0.27, sh_k)]
		k.call("lathe_at", "pf.sack", Vector2(ssp.x, ssp.z), sprof, 10, ssp.y)
		k.call("cyl", "pf.reed",   ssp + Vector3(0.0, sh_k * 0.88, 0.0), 0.24, 0.05, 10, false)
		k.call("cyl", "pf.sulfur", ssp + Vector3(0.0, sh_k + 0.02, 0.0), 0.21, 0.09, 8, false)
	# Open Qualifying Caravan Harness & Assay Trial Banner Post [E] -> grants event.pher_champion_badge!
	k.call("bx",  "pf.trav.d", Vector3(6.8, 6.26, -33.2), Vector3(1.65, 0.92, 1.25), true)
	k.call("bx",  "pf.carv.w", Vector3(6.8, 7.80, -33.6), Vector3(0.24, 3.10, 0.24), true)
	k.call("bx",  "pf.saffron.c", Vector3(6.8, 8.55, -33.2), Vector3(1.60, 0.95, 0.06), false)
	k.call("cyl", "pf.gilt",   Vector3(6.8, 6.82, -33.0), 0.22, 0.24, 12, false)
	Parts.xanadu_sign(z, Vector3(6.8, 8.55, -33.14), Vector3(0, 0, 0), "OPEN_TRIAL", "ROSETTE_PASS", lmask, Color(0.46, 0.14, 0.10), 1.50, 0.62)

	# ---- 4. TWO HORNS LIVESTOCK, GLYPTODONT & PACK-MULE ASSAY YARD (X[-36..-16], Z[-44..-22])!
	# Framed Cedar & Terracotta Lean-To Stable Shelter with stone plinths, fascia beams, cross-rafters & diagonal knee-braces!
	k.call("bx", "pf.walnut", Vector3(-30.0, 9.28, -34.0), Vector3(0.32, 0.30, 17.2), false)   # heavy eave beam
	k.call("bx", "pf.walnut", Vector3(-35.4, 9.72, -34.0), Vector3(0.32, 0.30, 17.2), false)   # wall ledger beam
	for sz_p: float in [-41.5, -36.5, -31.5, -26.5]:
		k.call("bx", "pf.trav.d", Vector3(-30.0, 6.12, sz_p), Vector3(0.56, 0.64, 0.56), true)
		k.call("bx", "pf.walnut", Vector3(-30.0, 7.82, sz_p), Vector3(0.28, 2.86, 0.28), true)
		# Pitched cross-rafter & diagonal walnut knee-brace at every stable bay!
		var ls_r := MeshInstance3D.new()
		var ls_bm := BoxMesh.new(); ls_bm.size = Vector3(6.20, 0.18, 0.20)
		ls_r.mesh = ls_bm; ls_r.position = Vector3(-32.8, 9.52, sz_p); ls_r.rotation.z = -0.09; ls_r.layers = lmask
		ls_r.material_override = mats_ref.call("mat", "pf.cedar") as Material
		z.add_child(ls_r)
		var ls_kb := MeshInstance3D.new()
		var ls_kbm := BoxMesh.new(); ls_kbm.size = Vector3(0.16, 1.25, 0.16)
		ls_kb.mesh = ls_kbm; ls_kb.position = Vector3(-30.52, 8.85, sz_p); ls_kb.rotation.z = 0.72; ls_kb.layers = lmask
		ls_kb.material_override = mats_ref.call("mat", "pf.walnut") as Material
		z.add_child(ls_kb)
	var ls_roof := MeshInstance3D.new()
	var ls_rbm := BoxMesh.new(); ls_rbm.size = Vector3(6.60, 0.22, 17.6)
	ls_roof.mesh = ls_rbm; ls_roof.position = Vector3(-32.7, 9.74, -34.0); ls_roof.rotation.z = -0.09; ls_roof.layers = lmask
	ls_roof.material_override = mats_ref.call("mat", "pf.roof.tile") as Material
	z.add_child(ls_roof)
	# Timber corral split-rail fences with MORTISED VERTICAL POSTS at every bay & end (ZERO floating rails!)
	for fz_c: float in [-40.5, -27.5]:
		k.call("bx", "pf.walnut", Vector3(-23.0, 6.48, fz_c), Vector3(11.0, 0.14, 0.14), true)
		k.call("bx", "pf.walnut", Vector3(-23.0, 7.04, fz_c), Vector3(11.0, 0.14, 0.14), false)
		for fpx: float in [-28.5, -24.8, -21.1, -17.5]:
			k.call("bx", "pf.trav.d", Vector3(fpx, 5.96, fz_c), Vector3(0.32, 0.32, 0.32), true)
			k.call("bx", "pf.walnut", Vector3(fpx, 6.66, fz_c), Vector3(0.20, 1.44, 0.20), true)
			k.call("bx", "pf.brass",  Vector3(fpx, 7.40, fz_c), Vector3(0.24, 0.06, 0.24), false)
	for tz_f: float in [-37.5, -31.0]:
		k.call("bx", "pf.oak",  Vector3(-33.6, 6.18, tz_f), Vector3(1.10, 0.76, 2.80), true)
		k.call("bx", "pf.reed", Vector3(-33.6, 6.58, tz_f), Vector3(0.86, 0.12, 2.50), false)
	# Stone livestock watering trough & stacked golden fodder bales!
	k.call("bx", "pf.trav.d", Vector3(-25.8, 6.14, -29.2), Vector3(2.40, 0.68, 0.96), true)
	k.call("bx", "pf.lake",   Vector3(-25.8, 6.44, -29.2), Vector3(2.04, 0.10, 0.64), false)
	k.call("bx", "pf.reed",   Vector3(-33.4, 6.26, -24.8), Vector3(1.80, 0.92, 1.25), true)
	# SCULPTED ORGANIC DOMESTICATED PACK-GLYPTODONTS (3) & HIGHLAND PACK-MULES (2)!
	Parts.sculpted_glyptodont(z, Vector3(-28.4, 5.80, -37.2),  55.0, lmask, mats_ref, 1.05)
	Parts.sculpted_glyptodont(z, Vector3(-27.8, 5.80, -32.2),  78.0, lmask, mats_ref, 0.96)
	Parts.sculpted_glyptodont(z, Vector3(-29.2, 5.80, -28.6), 110.0, lmask, mats_ref, 0.92)
	Parts.sculpted_pack_mule(z,  Vector3(-23.2, 5.80, -38.4),  22.0, lmask, mats_ref, 1.02)
	Parts.sculpted_pack_mule(z,  Vector3(-19.8, 5.80, -36.8), -18.0, lmask, mats_ref, 0.98)
	# Two Horns Backstage Assay Desk & Grounded Standard Banner Post 2.4 m CLEAR to the West (fixes P0-1!)
	Parts.writing_desk(k, Vector3(-19.2, 5.80, -25.2), 2.60)
	k.call("bx",  "pf.trav.d", Vector3(-21.6, 6.14, -25.2), Vector3(0.68, 0.68, 0.68), true)
	k.call("bx",  "pf.walnut", Vector3(-21.6, 7.66, -25.2), Vector3(0.24, 2.40, 0.24), true)
	k.call("cyl", "pf.gilt",   Vector3(-21.6, 8.94, -25.2), 0.16, 0.18, 10, false)
	Parts.twin_horns_emblem(z, Vector3(-21.6, 8.20, -24.98), Vector3(0, 0, 0), lmask, 0.92)

	# ---- 5. THALABA & DALAB SULFUR-WAGON UNLOADING YARD (X[+16..+36], Z[-44..-22])!
	# Framed Cedar & Terracotta Wagon-Cargo Canopy along East perimeter wall with 4 braced bays & dense rafters!
	k.call("bx", "pf.walnut", Vector3(31.4, 9.28, -35.0), Vector3(0.34, 0.34, 15.0), false)
	k.call("bx", "pf.walnut", Vector3(35.4, 9.68, -35.0), Vector3(0.34, 0.34, 15.0), false)
	k.call("bx", "pf.cedar",  Vector3(31.05, 9.52, -35.0), Vector3(0.14, 0.28, 15.2), false)   # timber eave fascia board!
	for ewz: float in [-41.0, -37.0, -33.0, -29.0]:
		k.call("bx", "pf.trav.d", Vector3(31.4, 6.12, ewz), Vector3(0.54, 0.64, 0.54), true)
		k.call("bx", "pf.walnut", Vector3(31.4, 7.82, ewz), Vector3(0.26, 2.86, 0.26), true)
		var wkb := MeshInstance3D.new()
		var wkb_bm := BoxMesh.new(); wkb_bm.size = Vector3(0.16, 1.30, 0.16)
		wkb.mesh = wkb_bm; wkb.position = Vector3(31.92, 8.82, ewz); wkb.rotation.z = -0.72; wkb.layers = lmask
		wkb.material_override = mats_ref.call("mat", "pf.walnut") as Material
		z.add_child(wkb)
	# Closely-spaced timber rafters every 2.0 m supporting the pitched wagon-shed roof!
	for wrz: float in [-41.0, -39.0, -37.0, -35.0, -33.0, -31.0, -29.0]:
		var wr := MeshInstance3D.new()
		var wr_bm := BoxMesh.new(); wr_bm.size = Vector3(5.00, 0.20, 0.16)
		wr.mesh = wr_bm; wr.position = Vector3(33.4, 9.48, wrz); wr.rotation.z = 0.09; wr.layers = lmask
		wr.material_override = mats_ref.call("mat", "pf.cedar") as Material
		z.add_child(wr)
	var wr_roof := MeshInstance3D.new()
	var wr_rbm := BoxMesh.new(); wr_rbm.size = Vector3(5.30, 0.28, 15.2)
	wr_roof.mesh = wr_rbm; wr_roof.position = Vector3(33.4, 9.74, -35.0); wr_roof.rotation.z = 0.09; wr_roof.layers = lmask
	wr_roof.material_override = mats_ref.call("mat", "pf.roof.tile") as Material
	z.add_child(wr_roof)
	Parts.highland_ox_wagon(k, z, Vector3(24.5, 5.80, -38.2), 18.0, lmask, mats_ref)
	Parts.highland_ox_wagon(k, z, Vector3(28.8, 5.80, -31.8), -26.0, lmask, mats_ref)
	Parts.sculpted_pack_mule(z, Vector3(20.2, 5.80, -37.2), -35.0, lmask, mats_ref, 1.00)
	Parts.stacked_barrels_and_crates(k, Vector3(28.5, 5.80, -25.4), "pf.sulfur")
	Parts.stacked_barrels_and_crates(k, Vector3(21.0, 5.80, -25.6), "pf.wax")
	Parts.stacked_barrels_and_crates(k, Vector3(33.4, 5.80, -39.2), "pf.sulfur")
	# Foreground Wagon Yard dressing: stone fodder trough & organic varied tapered burlap sacks heaped with highland sulfur chunks!
	k.call("bx", "pf.trav.d", Vector3(18.6, 6.14, -32.8), Vector3(2.40, 0.68, 0.92), true)
	k.call("bx", "pf.reed",   Vector3(18.6, 6.50, -32.8), Vector3(2.04, 0.14, 0.62), false)
	for wsi in 4:
		var wsp := Vector3(18.2 + float(wsi) * 0.92, 5.80, -27.4 + float(wsi % 2) * 0.52)
		var wh_k := 0.66 + float((wsi * 2) % 3) * 0.11
		var wprof: Array[Vector2] = [Vector2(0.30, 0.0), Vector2(0.39, wh_k * 0.32), Vector2(0.36, wh_k * 0.70), Vector2(0.22, wh_k * 0.88), Vector2(0.28, wh_k)]
		k.call("lathe_at", "pf.sack", Vector2(wsp.x, wsp.z), wprof, 10, wsp.y)
		k.call("cyl", "pf.reed",   wsp + Vector3(0.0, wh_k * 0.86, 0.0), 0.24, 0.05, 10, false)
		k.call("bx",  "pf.sulfur", wsp + Vector3(0.04, wh_k + 0.02, -0.02), Vector3(0.28, 0.16, 0.24), false)
		k.call("bx",  "pf.sulfur", wsp + Vector3(-0.08, wh_k + 0.05, 0.06), Vector3(0.20, 0.14, 0.18), false)
	# Carved Open Stone Courtyard Windlass Water Well shifted neatly southeast of wagon approach lane (clear wheel track!)
	var well_p := Vector3(25.2, 5.80, -27.2)
	for ws in 8:
		var wa := float(ws) * TAU / 8.0
		var wmi := MeshInstance3D.new()
		var wbm := BoxMesh.new(); wbm.size = Vector3(0.76, 0.86, 0.28)
		wmi.mesh = wbm; wmi.position = well_p + Vector3(cos(wa) * 0.82, 0.43, sin(wa) * 0.82)
		wmi.rotation.y = -wa + PI * 0.5; wmi.layers = lmask
		wmi.material_override = mats_ref.call("mat", "pf.trav.d") as Material
		z.add_child(wmi)
	k.call("cyl", "pf.lake",   well_p + Vector3(0.0, 0.44, 0.0), 0.72, 0.14, 14, true)   # recessed shimmering well-water!
	for wpx: float in [-0.94, 0.94]:
		k.call("bx", "pf.walnut", well_p + Vector3(wpx, 1.28, 0.0), Vector3(0.18, 2.56, 0.18), true)
	k.call("bx",  "pf.cedar", well_p + Vector3(0.0, 2.60, 0.0), Vector3(2.26, 0.20, 0.24), false)
	for roof_s: float in [-1.0, 1.0]:
		var wrm := MeshInstance3D.new()
		var wrb := BoxMesh.new(); wrb.size = Vector3(2.48, 0.12, 1.05)
		wrm.mesh = wrb; wrm.position = well_p + Vector3(0.0, 2.86, roof_s * 0.42)
		wrm.rotation.x = roof_s * 0.42; wrm.layers = lmask
		wrm.material_override = mats_ref.call("mat", "pf.roof.tile") as Material
		z.add_child(wrm)
	# Horizontal cedar windlass roller, iron crank handle, hemp rope & hanging oak bucket!
	var w_rol := MeshInstance3D.new()
	var w_rcm := CylinderMesh.new(); w_rcm.top_radius = 0.09; w_rcm.bottom_radius = 0.09; w_rcm.height = 1.88; w_rcm.radial_segments = 10
	w_rol.mesh = w_rcm; w_rol.position = well_p + Vector3(0.0, 1.88, 0.0); w_rol.rotation.z = PI * 0.5; w_rol.layers = lmask
	w_rol.material_override = mats_ref.call("mat", "pf.cedar") as Material
	z.add_child(w_rol)
	k.call("bx",  "pf.iron", well_p + Vector3(1.12, 1.88, 0.14), Vector3(0.06, 0.06, 0.34), false)
	k.call("cyl", "pf.reed", well_p + Vector3(0.0, 1.48, 0.0), 0.025, 0.72, 6, false)
	k.call("cyl", "pf.oak",  well_p + Vector3(0.0, 1.06, 0.0), 0.20, 0.34, 10, false)
	k.call("cyl", "pf.iron", well_p + Vector3(0.0, 1.18, 0.0), 0.21, 0.04, 10, false)
	Parts.lakeside_tree(k, Vector3( 12.6, 5.80, -39.5), 1.08)
	Parts.lakeside_tree(k, Vector3(-12.6, 5.80, -39.5), 1.08)

	# ---- 6. Warm Caravan Yard Lanterns (2 lamps within budget!)
	z.call("lamp", Vector3(-22.0, 9.2, -31.0), Color(1.00, 0.80, 0.44), 5.2, 24.0, false)
	z.call("lamp", Vector3( 24.0, 8.6, -29.2), Color(1.00, 0.64, 0.24), 5.4, 22.0, false)

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "caravan_weighbridge", Vector3(-6.6, 6.8, -32.2), "Weigh Arriving Thalaba Sulfur & Wax on the Caravan Weigh-Bridge", func() -> void:
		host.call("note", "caravan_weighbridge")
	)
	z.call("u", "qualifying_trial", Vector3(6.8, 7.2, -32.4), "Complete the Open Caravan Harness & Assay Qualifying Trial", func() -> void:
		host.call("action_qualifying_trial")
	)
	z.call("u", "two_horns_assay_postern", Vector3(-19.2, 6.9, -25.2), "Check the Two Horns Livestock Assay Ledger & Postern", func() -> void:
		host.call("action_livestock_assay")
	)
