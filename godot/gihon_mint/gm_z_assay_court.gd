extends RefCounted
## ZONE II: assay_court — Public Coin-Exchange Cloister, Sultan's Fifth (20%) Assessors' Hall,
## Twin Badgir Wind-Catcher Towers & Mint Magistrate's Penal Sentencing Tribunal.
## Every floor, ceiling, roof & poche slab is cleanly split across x = -32.0 for N-S section cut!

const Parts := preload("res://gihon_mint/gm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Elevated +0.40 m Travertine Floor & Subterranean Slate Poche (split across x=-32.0!)
	k.call("slab_cut", "gm.trav",  -44.0, -18.0,  0.00,  0.40, -34.0, -14.0, true,  true, false, -0.04)
	k.call("slab_cut", "gm.poche", -44.0, -18.0, -7.40, -0.02, -34.0, -14.0, false, true, false,  0.0)
	# 3-step travertine entrance from Parade Court (0.0 -> +0.40 m) at x=-18.0, z=-24.0
	k.call("stair_flight", "gm.trav", Vector3(-16.6, 0.0, -24.0), Vector3(-18.2, 0.40, -24.0), 3.1, 3)

	# ---- 2. Travertine & Turquoise-Kashi Perimeter and Partition Walls (single-owner boundaries!)
	# East Cloister Facade facing Parade Court (x = -18.0, z: -34 -> -14, h = 6.2)
	k.call("wall", "gm.trav", Vector3(-18.0, 0.4, -34.0), Vector3(-18.0, 0.4, -14.0), 6.20, 0.72, [
		{"u": 10.0, "w": 3.20, "y": -0.02, "h": 4.22, "orders": 1, "head": "point"},
	])
	# Exterior turquoise kashi frieze & crimson pishtaq frame on Assay Court facade
	k.call("bx", "gm.kashi",     Vector3(-17.56, 6.25, -24.0), Vector3(0.18, 0.62, 20.2), false)
	k.call("bx", "gm.crimson.w", Vector3(-17.54, 5.25, -24.0), Vector3(0.22, 1.30,  4.8), false)
	Parts.solar_fifth_seal(k, Vector3(-17.42, 5.25, -24.0), "x", 0.56, 1.0)
	for ez: float in [-32.5, -27.5, -20.5, -15.5]:
		k.call("bx", "gm.trav", Vector3(-17.56, 3.40, ez), Vector3(0.32, 6.00, 0.68), false)
	# Partition between Cloister and Halls (x = -24.0, z: -34 -> -14, h = 6.2)
	k.call("wall", "gm.trav", Vector3(-24.0, 0.4, -34.0), Vector3(-24.0, 0.4, -14.0), 6.20, 0.64, [
		{"u":  7.0, "w": 2.80, "y": -0.02, "h": 3.82, "orders": 1, "head": "point"}, # -> fifth_assay_hall
		{"u": 17.0, "w": 2.20, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"}, # -> magistrate_tribunal
	])
	# Upper spandrel wall above Cloister roof closing east end of taller Fifth Assay Hall (x=-24, y=6.6..8.2)
	k.call("bx", "gm.trav", Vector3(-24.0, 7.40, -27.0), Vector3(0.66, 1.64, 14.4), true)
	# North perimeter wall (z = -34.0, x: -44 -> -18) + West perimeter wall (x = -44.0)
	k.call("wall", "gm.slate", Vector3(-44.0, 0.4, -34.0), Vector3(-24.0, 0.4, -34.0), 7.80, 0.72, [])
	k.call("wall", "gm.slate", Vector3(-24.0, 0.4, -34.0), Vector3(-18.0, 0.4, -34.0), 6.20, 0.72, [])
	k.call("wall", "gm.slate", Vector3(-44.0, 0.4, -34.0), Vector3(-44.0, 0.4, -20.0), 7.80, 0.72, [])
	k.call("wall", "gm.slate", Vector3(-44.0, 0.4, -20.0), Vector3(-44.0, 0.4, -14.0), 6.20, 0.72, [])
	# Partition between Fifth Assay Hall & Magistrate's Tribunal (z = -20.0, x: -44 -> -24, h = 7.8!)
	k.call("wall", "gm.trav", Vector3(-44.0, 0.4, -20.0), Vector3(-24.0, 0.4, -20.0), 7.80, 0.64, [
		{"u": 10.0, "w": 2.60, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
	])
	# South wall dividing Assay Court from Royal Mint & Vault Stairwell (z = -14.0, x: -44 -> -18, h = 6.22)
	k.call("wall", "gm.slate", Vector3(-44.0, 0.4, -14.0), Vector3(-18.0, 0.4, -14.0), 6.22, 0.72, [
		{"u": 10.0, "w": 2.20, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"}, # x=-34 -> smeltery_foundry
		{"u": 24.6, "w": 2.00, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},  # x=-19.4 -> vault_stairwell!
	])
	# Solid wall-core section-cut poche plugs right behind x = -32.0 N-S cut plane!
	k.call("bx", "gm.poche", Vector3(-32.10, 4.30, -34.0), Vector3(0.14, 7.72, 0.56), false)
	k.call("bx", "gm.poche", Vector3(-32.10, 4.30, -20.0), Vector3(0.14, 7.72, 0.48), false)
	k.call("bx", "gm.poche", Vector3(-32.10, 3.50, -14.0), Vector3(0.14, 6.12, 0.56), false)

	# ---- 3. Vaulted Ceilings, Sunlit Assay Oculus & Twin Badgir Wind-Catcher Towers (split at x=-32.0!)
	# Cloister ceiling: rich warm carved-cedar coffered ceiling grid (breaks flat charcoal slab in shot 03!)
	k.call("bx", "gm.beam",  Vector3(-20.80, 6.84, -24.0), Vector3(6.2, 0.44, 20.6), true)
	for bz_c: float in [-32.0, -28.0, -24.0, -20.0, -16.0]:
		k.call("bx", "gm.cedar",  Vector3(-21.0, 6.46, bz_c), Vector3(5.6, 0.30, 0.30), false)
		k.call("bx", "gm.gold.m", Vector3(-21.0, 6.30, bz_c), Vector3(5.4, 0.05, 0.34), false)
	for bx_c: float in [-22.6, -21.0, -19.4]:
		k.call("bx", "gm.cedar",  Vector3(bx_c, 6.50, -24.0), Vector3(0.24, 0.22, 19.2), false)
	# Fifth Assay Hall ceiling (y=8.2..8.7, split at x=-32.0!) + non-overlapping stepped skylight oculus (ZERO corner clipping!)
	k.call("slab_cut", "gm.stucco", -44.3, -23.7, 8.20, 8.70, -34.3, -19.7, true, true, false, 0.04)
	k.call("bx", "gm.kashi",    Vector3(-34.0, 8.08, -27.0), Vector3(5.0, 0.22, 5.0), false)
	k.call("bx", "gm.gold.m",   Vector3(-34.0, 7.95, -27.0), Vector3(4.1, 0.06, 4.1), false)
	k.call("bx", "gm.glow.arc", Vector3(-34.0, 7.91, -27.0), Vector3(3.4, 0.05, 3.4), false) # cleanly below coffer -> 0 overlap!
	for rx: float in [-40.0, -28.0]:
		k.call("bx", "gm.trav", Vector3(rx, 7.98, -27.0), Vector3(0.42, 0.42, 13.6), false)
	# Magistrate's Tribunal ceiling (y=6.6..7.1, split at x=-32.0!)
	k.call("slab_cut", "gm.beam", -44.3, -23.7, 6.60, 7.10, -20.3, -13.7, true, true, false, 0.04)
	# Twin Persian Badgir Cooling Towers crowning Fifth Assay Hall roof!
	Parts.badgir_tower(k, Vector3(-39.0, 8.70, -27.0), 4.2)
	Parts.badgir_tower(k, Vector3(-28.0, 8.70, -27.0), 4.2)

	# ---- 4. PUBLIC COIN-EXCHANGE CLOISTER (x in [-24, -18], z in [-34, -14])
	# Dark slate perimeter floor border + crimson Persian runner + grounded full-height cedar pilasters!
	k.call("bx", "gm.slate.d", Vector3(-21.0, 0.410, -24.0), Vector3(4.80, 0.016, 17.6), false)
	k.call("bx", "gm.rug",     Vector3(-21.0, 0.424, -24.0), Vector3(2.40, 0.018, 12.2), false)
	for cz: float in [-32.0, -28.0, -20.0, -16.0]:
		k.call("bx", "gm.cedar",  Vector3(-18.52, 3.45, cz), Vector3(0.24, 6.10, 0.36), false)
		k.call("bx", "gm.gold.m", Vector3(-18.48, 6.20, cz), Vector3(0.32, 0.20, 0.44), false)
	# Grounded waiting bench & clerk's ledger cabinet along east Cloister wall (clear of doorway at z=-24!)
	Parts.palace_bench(k, Vector3(-19.1, 0.40, -18.2), 2.8, false, -1.0, "gm.silk.teal")
	k.call("bx", "gm.cedar", Vector3(-18.85, 1.30, -29.0), Vector3(0.56, 1.80, 1.80), true) # exchange archive rack!
	for r_i in 3:
		k.call("bx", "gm.parch", Vector3(-19.14, 0.85 + float(r_i) * 0.46, -29.0), Vector3(0.16, 0.24, 1.35), false)
	# Public Moneychanger Counter along north bay (z = -30.5) + coin trays, ledgers, inkwell & bullion pouches
	k.call("bx", "gm.trav",   Vector3(-21.0, 0.90, -30.5), Vector3(4.20, 1.00, 0.95), true)
	k.call("bx", "gm.cedar",  Vector3(-21.0, 1.43, -30.5), Vector3(4.32, 0.08, 1.06), false)
	k.call("bx", "gm.brass",  Vector3(-21.0, 2.02, -30.5), Vector3(4.20, 0.08, 0.12), false)
	for bi in 11:
		k.call("bx", "gm.brass", Vector3(-22.9 + float(bi) * 0.38, 1.72, -30.5), Vector3(0.05, 0.58, 0.05), false)
	k.call("bx", "gm.wood.carv", Vector3(-20.1, 1.50, -30.32), Vector3(0.58, 0.05, 0.42), false) # coin counting tray!
	k.call("cyl","gm.gold",      Vector3(-20.0, 1.56, -30.34), 0.10, 0.10, 10, false)
	k.call("cyl","gm.gold",      Vector3(-20.24,1.55, -30.28), 0.08, 0.08, 10, false)
	k.call("bx", "gm.parch",     Vector3(-21.05,1.50, -30.30), Vector3(0.52, 0.06, 0.38), false) # exchange ledger!
	k.call("cyl","gm.brass",     Vector3(-21.8, 1.62, -30.4),  0.18, 0.26, 10, false)
	k.call("cyl","gm.leather",   Vector3(-22.4, 1.58, -30.4),  0.16, 0.22, 10, false)
	# Framed Exchange Rate & Purity Seal Cartouche on north slate wall behind counter!
	k.call("bx", "gm.cedar",     Vector3(-21.0, 3.05, -33.48), Vector3(3.60, 2.20, 0.14), false)
	k.call("bx", "gm.kashi",     Vector3(-21.0, 3.05, -33.38), Vector3(3.20, 1.80, 0.08), false)
	Parts.solar_fifth_seal(k, Vector3(-21.0, 3.25, -33.30), "z", 0.52, 1.0)
	Parts.num_plaque(z, Vector3(-21.0, 2.38, -33.28), Vector3(0, 0, 0), "4.00", lmask, Color(1.0, 0.88, 0.42), 1.05)
	Parts.treasury_chest(k, Vector3(-22.8, 0.40, -32.6), "gm.oak", "gm.brass")
	Parts.treasury_chest(k, Vector3(-19.2, 0.40, -15.6), "gm.oak", "gm.brass")
	Parts.hanging_lantern(k, Vector3(-21.0, 4.95, -24.0), 6.60, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(-21.0, 4.95, -30.0), 6.60, "gm.glow.lamp")

	# ---- 5. SULTAN'S FIFTH (20%) ASSESSORS' HALL (x in [-44, -24], z in [-34, -20])
	# Matte woven turquoise-and-indigo Persian carpet framing the central Fifth Bullion Balance (ZERO glossy plastic sheen!)
	k.call("bx", "gm.marble.d", Vector3(-34.0, 0.415, -27.0), Vector3(7.4, 0.020, 5.4), false)
	k.call("bx", "gm.rug.teal", Vector3(-34.0, 0.432, -27.0), Vector3(6.6, 0.016, 4.6), false)
	# HERO: Wired Animated Sultan's Fifth (20%) Bullion & Opal Assay Balance!
	var scale_rig := Parts.fifth_bullion_scale(k, z, Vector3(-34.0, 0.40, -27.0), lmask)
	z.set_meta("scale_rig", scale_rig)
	# Two Assessor Seating Stools clearly north of balance table (matches assay_1 & assay_2 seats!)
	for sx: float in [-34.8, -33.2]:
		k.call("cyl", "gm.wood.carv", Vector3(sx, 0.64, -28.45), 0.26, 0.48, 10, true)
		k.call("cyl", "gm.silk.teal", Vector3(sx, 0.90, -28.45), 0.24, 0.06, 10, false)
	# Carved cedar wainscot dado, travertine pilasters, ornate gilded arabesque wall medallions, bullion racks & ledger desks!
	k.call("bx", "gm.cedar", Vector3(-43.46, 1.05, -27.0), Vector3(0.18, 1.30, 13.0), false)
	k.call("bx", "gm.cedar", Vector3(-34.0,  1.05, -33.46), Vector3(19.0, 1.30, 0.18), false)
	for px_a: float in [-41.0, -37.2, -30.8, -27.0]:
		k.call("bx", "gm.trav",   Vector3(px_a, 4.30, -33.40), Vector3(0.54, 7.60, 0.34), false)
		k.call("bx", "gm.gold.m", Vector3(px_a, 7.80, -33.32), Vector3(0.68, 0.24, 0.42), false)
	for nz: float in [-31.0, -23.0]:
		k.call("bx", "gm.cedar",  Vector3(-43.52, 4.20, nz), Vector3(0.18, 4.80, 3.80), false)
		k.call("bx", "gm.kashi",  Vector3(-43.42, 4.20, nz), Vector3(0.12, 4.30, 3.30), false)
		# Ornate gilded Timurid geometric lattice & crimson medallion inside each turquoise wall frame (ZERO blank teal slabs!)
		k.call("bx", "gm.gold.m",    Vector3(-43.34, 4.20, nz), Vector3(0.06, 3.40, 0.12), false)
		k.call("bx", "gm.gold.m",    Vector3(-43.34, 4.20, nz), Vector3(0.06, 0.12, 2.50), false)
		k.call("bx", "gm.crimson.w", Vector3(-43.32, 4.20, nz), Vector3(0.08, 1.45, 1.45), false)
		k.call("bx", "gm.gold.m",    Vector3(-43.28, 4.20, nz), Vector3(0.06, 0.90, 0.90), false)
		k.call("bx", "gm.trav",      Vector3(-43.42, 4.30, nz + (2.4 if nz < -27.0 else -2.4)), Vector3(0.36, 7.60, 0.56), false)
		Parts.open_desk(k, Vector3(-41.2, 0.40, nz), 1.4, 2.6, "gm.wood.carv", "gm.trav")
		k.call("bx",  "gm.gold",    Vector3(-41.1, 1.42, nz - 0.55), Vector3(0.38, 0.16, 0.24), false) # sample gold ingot!
		k.call("cyl", "gm.bronze",  Vector3(-41.2, 1.44, nz + 0.55), 0.16, 0.22, 10, false)            # assay crucible!
		k.call("bx",  "gm.parch",   Vector3(-41.0, 1.38, nz + 0.05), Vector3(0.45, 0.08, 0.52), false) # ledger stack!
	# Bullion sample & law-weight archive racks flanking north wall + Persian tripod braziers!
	for rx_s: float in [-39.0, -29.0]:
		k.call("bx", "gm.cedar", Vector3(rx_s, 1.65, -32.6), Vector3(1.90, 2.50, 0.65), true)
		for sh_i in 3:
			k.call("bx", "gm.gold" if sh_i == 1 else "gm.parch", Vector3(rx_s, 0.98 + float(sh_i) * 0.66, -32.35), Vector3(1.45, 0.22, 0.28), false)
	Parts.treasury_chest(k, Vector3(-26.8, 0.40, -32.2), "gm.oak", "gm.brass", z, lmask, 0.0)
	Parts.treasury_chest(k, Vector3(-26.8, 0.40, -22.2), "gm.oak", "gm.brass", z, lmask, PI)
	Parts.persian_brazier(k, Vector3(-37.6, 0.40, -24.0), 0.95)
	Parts.persian_brazier(k, Vector3(-30.4, 0.40, -24.0), 0.95)
	Parts.solar_fifth_seal(k, Vector3(-43.42, 5.20, -27.0), "x", 0.78, 1.0)
	Parts.prismatic_window(k, Vector3(-34.0, 5.20, -33.54), "z", 4.4, 2.6, "gm.glass.prism")
	Parts.hanging_lantern(k, Vector3(-39.0, 5.80, -27.0), 8.20, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(-29.0, 5.80, -27.0), 8.20, "gm.glow.lamp")

	# ---- 6. MINT MAGISTRATE'S PENAL TRIBUNAL (x in [-44, -24], z in [-20, -14])
	# Cedar wainscot dado & crimson judicial tapestry with Solar-Fifth seal behind Magistrate's Bench!
	k.call("bx", "gm.cedar",     Vector3(-34.0, 1.05, -14.52), Vector3(19.0, 1.30, 0.16), false)
	k.call("bx", "gm.silk.crim", Vector3(-43.46, 3.85, -17.0), Vector3(0.14, 4.20, 3.40), false)
	Parts.solar_fifth_seal(k, Vector3(-43.36, 4.45, -17.0), "x", 0.72, 1.0)
	# Ornate carved cedar & wrought-iron foundry-link grille framing the South Mint archway (z = -14.0, x = -34.0)!
	for gx_t: float in [-34.85, -33.15]:
		k.call("bx", "gm.iron", Vector3(gx_t, 1.95, -14.0), Vector3(0.08, 3.10, 0.12), false)
	k.call("bx", "gm.cedar", Vector3(-34.0, 3.22, -14.0), Vector3(2.26, 0.22, 0.26), false)
	for tz_p: float in [-41.0, -36.5, -31.5, -26.5]:
		k.call("bx", "gm.cedar", Vector3(tz_p, 3.50, -14.48), Vector3(0.38, 6.00, 0.24), false)
		k.call("bx", "gm.beam",  Vector3(tz_p, 6.38, -17.0),  Vector3(0.34, 0.34, 5.60), false)
	k.call("bx", "gm.rug",       Vector3(-34.5, 0.416, -17.0), Vector3(11.4, 0.024, 2.40), false)
	# Elevated dark-cedar Magistrate's Sentencing Bench + raised judicial dais so the seated Magistrate rises prominently!
	k.call("bx", "gm.slate.p",   Vector3(-41.4, 0.56, -17.0), Vector3(3.40, 0.32, 4.80), true)
	k.call("bx", "gm.slate.d",   Vector3(-41.5, 0.90, -17.0), Vector3(1.90, 0.36, 2.40), true) # raised judicial seat step (top y=1.08)!
	k.call("bx", "gm.wood.carv", Vector3(-40.1, 1.18, -17.0), Vector3(0.68, 0.92, 4.20), true) # bench top y=1.64!
	k.call("bx", "gm.gold.m",    Vector3(-39.72, 1.24, -17.0), Vector3(0.06, 0.56, 3.60), false)
	k.call("bx", "gm.brass",     Vector3(-40.1, 1.68, -16.45), Vector3(0.26, 0.08, 0.42), false) # brass seal stand off-center!
	k.call("bx", "gm.lacquer.r", Vector3(-40.1, 1.72, -15.65), Vector3(0.36, 0.16, 0.44), false) # stacked law codices!
	k.call("bx", "gm.parch",     Vector3(-40.1, 1.68, -18.05), Vector3(0.42, 0.06, 0.56), false) # sentencing scroll!
	# High-backed carved Magistrate throne chair behind bench (matches elevated mag_1 seat at (-40.85, 1.08, -17.0)!)
	k.call("bx", "gm.cedar",     Vector3(-41.45, 1.78, -17.0), Vector3(0.22, 1.40, 0.92), true)
	k.call("bx", "gm.gold.m",    Vector3(-41.38, 2.46, -17.0), Vector3(0.26, 0.10, 0.96), false)
	k.call("bx", "gm.cedar",     Vector3(-40.90, 1.28, -17.0), Vector3(0.76, 0.40, 0.84), true)
	# Solid Carved Cedar & Turned Bronze Penal Accused Dock (replaces crude thin wireframe box!)
	k.call("bx", "gm.slate.p",   Vector3(-36.4, 0.54, -17.0), Vector3(1.50, 0.28, 1.56), true)
	k.call("bx", "gm.cedar",     Vector3(-36.4, 0.92, -17.72), Vector3(1.46, 0.52, 0.14), true)
	k.call("bx", "gm.cedar",     Vector3(-36.4, 0.92, -16.28), Vector3(1.46, 0.52, 0.14), true)
	k.call("bx", "gm.cedar",     Vector3(-37.08,0.92, -17.00), Vector3(0.14, 0.52, 1.34), true)
	for px_d: float in [-37.08, -36.40, -35.72]:
		for pz_d: float in [-17.72, -16.28]:
			k.call("cyl", "gm.bronze.d", Vector3(px_d, 1.40, pz_d), 0.055, 0.48, 8, false)
	k.call("bx", "gm.gold.m",    Vector3(-36.4, 1.66, -17.72), Vector3(1.52, 0.08, 0.16), false)
	k.call("bx", "gm.gold.m",    Vector3(-36.4, 1.66, -16.28), Vector3(1.52, 0.08, 0.16), false)
	# Carved cedar witness & clerk bench against north Tribunal wall (clear of doorway!)
	Parts.palace_bench(k, Vector3(-29.2, 0.40, -19.25), 2.8, true, 1.0, "gm.silk.crim")
	Parts.hanging_lantern(k, Vector3(-39.2, 4.90, -17.0), 6.60, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(-31.5, 4.90, -17.0), 6.60, "gm.glow.lamp")

	# ---- 7. Lighting: Crisp Sunlit Shaft over Fifth Balance + Warm Cloister & Severe Tribunal Lamps (7 total!)
	z.call("lamp", Vector3(-34.0, 6.80, -27.0), Color(1.00, 0.94, 0.82), 5.2, 18.0, true)   # Sunlit Assay Oculus!
	z.call("lamp", Vector3(-39.0, 5.20, -27.0), Color(1.00, 0.74, 0.38), 2.4, 14.0, false)
	z.call("lamp", Vector3(-29.0, 5.20, -27.0), Color(1.00, 0.74, 0.38), 2.4, 14.0, false)
	z.call("lamp", Vector3(-21.0, 4.40, -24.0), Color(1.00, 0.86, 0.62), 2.8, 14.0, true)
	z.call("lamp", Vector3(-21.0, 4.40, -30.5), Color(1.00, 0.74, 0.40), 2.2, 12.0, false)
	z.call("lamp", Vector3(-37.5, 4.30, -17.0), Color(0.96, 0.68, 0.34), 2.6, 13.0, false)
	z.call("lamp", Vector3(-28.5, 4.30, -17.0), Color(0.96, 0.68, 0.34), 2.0, 12.0, false)

	# ---- 8. Interactive Prompts (incl. Public Exchange Window & Cross-Zone Link #2 Step 1!)
	z.call("u", "coin_exchange_counter", Vector3(-21.0, 1.5, -29.6), "Trade at Public Coin-Exchange Counter", func() -> void:
		host.call("open_coin_exchange")
	)
	z.call("u", "chest_assay_exchange", Vector3(-19.8, 0.9, -17.8), "Open Public Assay Counter Box", func() -> void:
		host.call("open_chest", "assay_exchange_box")
	, "store")
	z.call("u", "fifth_bullion_scale", Vector3(-34.0, 1.6, -25.8), "Test 4.00 g Weight on Sultan's Fifth Assay Balance", func() -> void:
		host.call("action_fifth_scale")
	)
	z.call("u", "magistrate_tribunal", Vector3(-39.2, 1.5, -17.0), "Read Mint Magistrate's Sentencing Docket", func() -> void:
		host.call("note", "magistrate_tribunal")
	)
