extends RefCounted
## ZONE IV: bullion_treasury — Deep Subterranean Bullion Vault (-4.2 m), Lightwall Fire-Opal
## Strongroom, Triple-Lock Descending Stairwell, Concealed Chancellery Inspection Stair,
## Armored Mint Coin-Chute Hopper, Countermark Anvil & Bronze Vault Alarm Bell!
## Directly beneath Royal Mint (1.00 m solid slate slab between -0.60 and +0.40!).
## Split cleanly across BOTH z = 0.0 AND x = -32.0 with airtight bedrock slate poche below!

const Parts := preload("res://gihon_mint/gm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Subterranean Floor Slabs at y = -4.20 m & Solid Bedrock Slate Poche (split at x=-32 & z=0!)
	k.call("slab_cut", "gm.slate.d", -44.0, -24.0, -4.70, -4.20, -14.0, 24.0, true,  true,  true, -0.04)
	k.call("slab_cut", "gm.poche",   -44.5, -23.5, -7.40, -4.72, -14.5, 24.5, false, true,  true,  0.0)
	# Stairwell bottoms at y = -4.20 m (vault_stairwell z:[-14,-4] & tears_secret_stair z:[+14,+24])
	k.call("bx", "gm.slate.d", Vector3(-21.0, -4.45, -9.0), Vector3(6.2, 0.50, 10.2), true)
	k.call("bx", "gm.poche",   Vector3(-21.0, -6.06, -9.0), Vector3(6.4, 2.68, 10.4), false)
	k.call("bx", "gm.slate.d", Vector3(-21.0, -4.45, 19.0), Vector3(6.2, 0.50, 10.2), true)
	k.call("bx", "gm.poche",   Vector3(-21.0, -6.06, 19.0), Vector3(6.4, 2.68, 10.4), false)

	# ---- 2. Cyclopean Subterranean Vault Perimeter Walls (-4.20 -> -0.60, h = 3.60 m!)
	# West, North & South outer rock-cut slate walls
	k.call("wall", "gm.slate.d", Vector3(-44.0, -4.2, -14.0), Vector3(-44.0, -4.2, 24.0), 3.65, 0.78, [])
	k.call("wall", "gm.slate.d", Vector3(-44.0, -4.2, -14.0), Vector3(-24.0, -4.2, -14.0), 3.65, 0.76, [])
	k.call("wall", "gm.slate.d", Vector3(-44.0, -4.2,  24.0), Vector3(-24.0, -4.2,  24.0), 3.65, 0.76, [])
	# East vault wall (x = -24.0, z: -14 -> +24) with triple-lock doorway at z=-5.2 & secret stair door at z=+22.4!
	k.call("wall", "gm.slate.d", Vector3(-24.0, -4.2, -14.0), Vector3(-24.0, -4.2, 24.0), 3.65, 0.74, [
		{"u":  8.8, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "flat"}, # z = -5.2 <- vault_stairwell
		{"u": 36.4, "w": 1.60, "y": -0.02, "h": 2.37, "orders": 1, "head": "flat"}, # z = +22.4 -> tears_secret_stair
	])
	# Heavy iron security partition dividing Bullion Vault & Lightwall Opal Strongroom (z = +10.0, top -0.58!)
	k.call("wall", "gm.slate", Vector3(-44.0, -4.2, 10.0), Vector3(-24.0, -4.2, 10.0), 3.62, 0.62, [
		{"u": 10.0, "w": 2.40, "y": -0.02, "h": 2.57, "orders": 1, "head": "point"},
	])
	# Solid wall-core section-cut poche plugs right behind BOTH z = 0.0 AND x = -32.0 cut planes!
	k.call("bx", "gm.poche", Vector3(-44.0, -2.38, -0.10), Vector3(0.58, 3.56, 0.14), false)
	k.call("bx", "gm.poche", Vector3(-24.0, -2.38, -0.10), Vector3(0.56, 3.56, 0.14), false)
	k.call("bx", "gm.poche", Vector3(-32.10, -2.38, -14.0), Vector3(0.14, 3.56, 0.58), false)
	k.call("bx", "gm.poche", Vector3(-32.10, -2.38,  10.0), Vector3(0.14, 3.56, 0.46), false)
	k.call("bx", "gm.poche", Vector3(-32.10, -2.38,  24.0), Vector3(0.14, 3.56, 0.58), false)

	# Vaulted cyclopean stone ceiling ribs directly under the 1.00 m Mint floor slab (y = -0.60)
	for rz: float in [-10.0, -5.0, 0.5, 5.5, 14.5, 19.5]:
		k.call("bx", "gm.slate", Vector3(-34.0, -0.78, rz), Vector3(19.2, 0.34, 0.46), false)
		k.call("bx", "gm.slate", Vector3(-43.1, -2.40, rz), Vector3(0.85, 3.55, 0.85), true)
		k.call("bx", "gm.slate", Vector3(-24.9, -2.40, rz), Vector3(0.85, 3.55, 0.85), true)

	# ---- 3. TRIPLE-LOCK DESCENDING VAULT STAIRWELL (x in [-24, -18], z in [-14, -4], y: -4.2..+6.4!)
	# East wall facing Parade Court (owned by bullion_treasury up to y=+6.4!)
	k.call("wall", "gm.slate", Vector3(-18.0, -4.2, -14.0), Vector3(-18.0, -4.2, -4.0), 10.60, 0.72, [])
	# North & South lower closures below y = +0.36 (non-coplanar with +0.40 landing!)
	k.call("bx", "gm.slate.d", Vector3(-21.0, -1.92, -14.0), Vector3(6.2, 4.56, 0.64), true)
	k.call("bx", "gm.slate.d", Vector3(-21.0, -1.92,  -4.0), Vector3(6.2, 4.56, 0.64), true)
	# Solid masonry fascia bridging x=-24.0 vault wall (-0.55) to upper Mint wall (+0.40) -> LookAudit backs=0!
	k.call("bx", "gm.slate.d", Vector3(-24.0, -0.06, -9.0), Vector3(0.84, 1.08, 10.2), true)
	# Ceiling slab sealing vault_stairwell top at y = +6.4 (below Mint Overlook at +7.6 -> 1.20 m clearance!)
	k.call("bx", "gm.slate.d", Vector3(-21.0, 6.75, -9.0), Vector3(6.5, 0.70, 10.5), true)
	# Top East Gallery at y = +0.4 connecting Assay Cloister (z=-14, x=-19.4) & Mint Vestibule (z=-4, x=-19.4)!
	k.call("bx", "gm.slate", Vector3(-19.4, 0.16, -9.0), Vector3(2.80, 0.48, 10.0), true)
	# Iron balustrade protecting east gallery drop
	k.call("bx", "gm.iron", Vector3(-20.68, 0.96, -9.8), Vector3(0.10, 1.05, 7.2), true)
	# Flight 1 (+0.40 -> -1.90 over z: -5.2 -> -11.6 at x = -21.2, width 1.65 m, 15 risers!)
	k.call("bx", "gm.slate", Vector3(-21.2, 0.16, -4.8), Vector3(1.80, 0.48, 1.40), true)
	k.call("stair_flight", "gm.slate.d", Vector3(-21.2, 0.40, -5.4), Vector3(-21.2, -1.90, -11.6), 1.65, 15)
	# Wide Mid-Landing at y = -1.90 (x in [-23.8, -20.5], z in [-13.6, -11.6]) + masonry pier support underneath!
	k.call("bx", "gm.slate",   Vector3(-22.15, -2.14, -12.6), Vector3(3.30, 0.48, 2.00), true)
	k.call("bx", "gm.slate.d", Vector3(-22.15, -3.28, -12.8), Vector3(2.80, 1.85, 1.50), true)
	# Flight 2 (-1.90 -> -4.20 over z: -11.6 -> -6.1 at x = -22.85, width 1.65 m, 15 risers!)
	k.call("stair_flight", "gm.slate.d", Vector3(-22.85, -1.90, -11.6), Vector3(-22.85, -4.20, -6.1), 1.65, 15)
	# Heavy iron triple-lock vault arch frame at bottom entrance (-24.0, -4.2, -5.2)
	k.call("bx", "gm.iron", Vector3(-23.62, -2.92, -5.2), Vector3(0.24, 2.52, 2.04), false)

	# ---- 4. CONCEALED CHANCELLERY INSPECTION STAIR (x in [-24, -18], z in [+14, +24], y: -4.2..+6.4!)
	k.call("wall", "gm.slate", Vector3(-18.0, -4.2, 14.0), Vector3(-18.0, -4.2, 24.0), 10.60, 0.72, [])
	k.call("bx", "gm.slate.d", Vector3(-21.0,  1.10, 14.0), Vector3(6.2, 10.60, 0.64), true) # north closure!
	k.call("bx", "gm.slate.d", Vector3(-21.0, -1.92, 24.0), Vector3(6.2,  4.56, 0.64), true) # south lower closure (top +0.36)!
	k.call("bx", "gm.slate.d", Vector3(-24.0, -0.06, 19.0), Vector3(0.84, 1.08, 10.2), true) # west wall underside seal -> backs=0!
	k.call("bx", "gm.slate.d", Vector3(-21.0,  6.75, 19.0), Vector3(6.5,  0.70, 10.5), true) # roof slab!
	# Top South Landing at y = +0.4 (x in [-23.8, -18.2], z in [+21.4, +24.0]) opening into tears_vestibule_stair!
	k.call("bx", "gm.slate", Vector3(-21.0, 0.16, 22.7), Vector3(5.6, 0.48, 2.6), true)
	# Flight 1 (+0.40 -> -1.90 over z: +21.4 -> +15.96 at x = -19.6, width 2.0 m, 15 risers!)
	k.call("stair_flight", "gm.slate.d", Vector3(-19.6, 0.40, 21.4), Vector3(-19.6, -1.90, 15.96), 2.0, 15)
	# Mid-Landing at y = -1.90 (x in [-23.8, -18.4], z in [+14.3, +15.88]) + solid pier support!
	k.call("bx", "gm.slate",   Vector3(-21.1, -2.14, 15.09), Vector3(5.4, 0.48, 1.58), true)
	k.call("bx", "gm.slate.d", Vector3(-21.1, -3.28, 15.00), Vector3(4.8, 1.85, 1.30), true)
	# Flight 2 (-1.90 -> -4.20 over z: +15.92 -> +21.2 at x = -22.5, width 1.9 m, 15 risers!)
	k.call("stair_flight", "gm.slate.d", Vector3(-22.5, -1.90, 15.92), Vector3(-22.5, -4.20, 21.2), 1.9, 15)

	# ---- 5. HERO BULLION VAULT PROPS (Strongwall Gold Cages, Anchored Coin-Chute Hopper, Countermark Anvil & Alarm Bell!)
	Parts.bullion_cage(k, z, Vector3(-39.5, -4.20, -8.5), false, lmask)
	Parts.bullion_cage(k, z, Vector3(-39.5, -4.20,  2.5), false, lmask)
	Parts.bullion_cage(k, z, Vector3(-29.5, -4.20, -9.5), false, lmask)
	# Bolted Floor-to-Ceiling Armored Coin-Chute Receiving Hopper directly beneath Screw-Press at (-30.5, -4.2, 0.0)!
	k.call("bx",  "gm.iron",     Vector3(-30.5, -0.78, 0.0), Vector3(1.56, 0.36, 1.56), false)  # bolted ceiling collar!
	k.call("bx",  "gm.bronze.d", Vector3(-30.5, -1.42, 0.0), Vector3(1.06, 0.96, 1.06), true)   # upper chute shaft!
	var funnel_p: Array[Vector2] = [Vector2(0.46, 0.0), Vector2(0.68, 0.36), Vector2(0.54, 0.92)]
	k.call("lathe_at", "gm.bronze", Vector2(-30.5, 0.0), funnel_p, 12, -2.68)                   # continuous tapered bronze funnel!
	for rx: float in [-0.88, 0.88]:
		for rz: float in [-0.88, 0.88]:
			k.call("bx", "gm.iron", Vector3(-30.5 + rx, -2.40, rz), Vector3(0.11, 3.60, 0.11), false) # 4 floor-to-ceiling guide rails!
	k.call("bx", "gm.iron",   Vector3(-30.5, -3.55, 0.0), Vector3(1.92, 1.30, 1.92), true)      # armored receiving bin
	k.call("bx", "gm.brass",  Vector3(-30.5, -2.86, 0.0), Vector3(2.00, 0.08, 2.00), false)     # brass bin lip
	k.call("bx", "gm.gold",   Vector3(-30.5, -2.78, 0.0), Vector3(1.42, 0.14, 1.42), false)     # seated mound of freshly dropped quds!
	k.call("bx", "gm.gold",   Vector3(-30.5, -2.66, 0.0), Vector3(0.92, 0.12, 0.92), false)
	Parts.num_plaque(z, Vector3(-29.50, -3.45, 0.0), Vector3(0, 90, 0), "05", lmask, Color(1.0, 0.88, 0.36), 1.0)
	# Master Assayer's Countermark Stamping Anvil & Tally Desk at (-28.0, -4.2, +5.2) [E] (rich hero craft station!)
	k.call("bx",  "gm.slate.p",  Vector3(-28.0, -3.72, 5.2), Vector3(1.68, 0.96, 1.24), true)
	k.call("bx",  "gm.gold.m",   Vector3(-28.0, -3.22, 5.2), Vector3(1.74, 0.07, 1.30), false) # brass border bezel!
	k.call("bx",  "gm.bronze.d", Vector3(-28.0, -3.02, 5.2), Vector3(0.76, 0.34, 0.50), false) # anvil die block
	k.call("cyl", "gm.steel.oil",Vector3(-27.7, -2.76, 5.2), 0.06, 0.24, 8, false)             # countermark punch
	k.call("bx",  "gm.oak",      Vector3(-28.5, -3.14, 5.0), Vector3(0.42, 0.08, 0.14), false) # wooden striking mallet
	k.call("cyl", "gm.gold",     Vector3(-28.2, -2.82, 5.2), 0.14, 0.06, 10, false)            # struck gold qud
	k.call("bx",  "gm.parch",    Vector3(-27.45,-3.14, 5.45), Vector3(0.44, 0.04, 0.36), false) # assay tally sheet!
	# Vault Bronze Alarm Bell mounted on slate pier at (-25.5, -4.2, -3.0) [E] CROSS-ZONE LINK #3!
	k.call("bx",  "gm.iron",     Vector3(-25.5, -1.65, -3.0), Vector3(0.78, 0.16, 0.16), false)
	var bell_p: Array[Vector2] = [Vector2(0.36, 0.0), Vector2(0.30, 0.14), Vector2(0.22, 0.42), Vector2(0.10, 0.56)]
	k.call("lathe_at", "gm.bronze", Vector2(-25.5, -3.0), bell_p, 16, -2.30)
	k.call("cyl", "gm.silk.crim",Vector3(-25.5, -2.95, -3.0), 0.032, 1.35, 8, false)

	# ---- 6. LIGHTWALL FIRE-OPAL & TRIPLE-KEY IMPERIAL PYX STRONGROOM (z in [+10, +24])
	Parts.bullion_cage(k, z, Vector3(-39.5, -4.20, 17.0), true, lmask)
	Parts.bullion_cage(k, z, Vector3(-29.5, -4.20, 15.2), true, lmask)
	# Enlarged Ornate Triple-Key Imperial Pyx Chest on Stepped Obsidian & Gold Plinth at (-34.0, -4.2, +20.2) [E]
	k.call("bx", "gm.obsidian",  Vector3(-34.0, -3.92, 20.2), Vector3(3.10, 0.56, 2.20), true)
	k.call("bx", "gm.gold.m",    Vector3(-34.0, -3.61, 20.2), Vector3(2.85, 0.06, 1.95), false)
	k.call("bx", "gm.lacquer.r", Vector3(-34.0, -3.08, 20.2), Vector3(2.10, 1.02, 1.24), true)
	k.call("bx", "gm.gold",      Vector3(-34.0, -2.54, 20.2), Vector3(2.16, 0.10, 1.30), false)
	for kx: float in [-0.62, 0.0, 0.62]:
		k.call("bx", "gm.gold",    Vector3(-34.0 + kx, -3.06, 19.56), Vector3(0.24, 0.28, 0.06), false) # 3 royal keyplates!
		k.call("bx", "gm.obsidian",Vector3(-34.0 + kx, -3.06, 19.52), Vector3(0.06, 0.12, 0.04), false)
		k.call("bx", "gm.gold.m",  Vector3(-34.0 + kx, -3.08, 20.20), Vector3(0.12, 1.06, 1.28), false)
	Parts.num_plaque(z, Vector3(-34.0, -3.86, 19.08), Vector3(0, 180, 0), "4.00", lmask, Color(0.42, 0.94, 0.98), 1.10)
	# Ornate Sculpted Persian Tripod Brass Braziers flanking aisles (ZERO central cylinder bollard blocking Pyx!)
	Parts.persian_brazier(k, Vector3(-34.6, -4.2, -7.2), 1.0)
	Parts.persian_brazier(k, Vector3(-34.6, -4.2,  4.2), 1.0)
	Parts.persian_brazier(k, Vector3(-36.2, -4.2, 20.8), 1.0)
	Parts.persian_brazier(k, Vector3(-31.8, -4.2, 20.8), 1.0)

	# ---- 7. Tier 3 Lighting: Rich Warm Gold & Iridescent Opal Pools + Subtle Warm Masonry Bounce Fill (11 total!)
	z.call("lamp", Vector3(-34.0, -1.70, -7.0), Color(1.00, 0.78, 0.34), 6.2, 17.0, true)  # Gold Cage Brazier North
	z.call("lamp", Vector3(-28.4, -1.60, -1.8), Color(1.00, 0.84, 0.42), 5.8, 16.5, false) # Coin Chute & Hopper Side Key!
	z.call("lamp", Vector3(-31.5, -1.65,  4.8), Color(1.00, 0.80, 0.38), 5.6, 16.0, false) # Countermark Anvil & South Gold!
	z.call("lamp", Vector3(-26.4, -2.55,  6.8), Color(1.00, 0.76, 0.38), 2.6, 13.5, false) # Foreground Anvil & Vault Masonry Fill!
	z.call("lamp", Vector3(-34.0, -1.25, -1.5), Color(1.00, 0.82, 0.46), 2.4, 17.0, false) # Subtle Warm Vault Ceiling Bounce Fill!
	z.call("lamp", Vector3(-39.0, -1.95, 17.0), Color(0.46, 0.90, 0.98), 4.6, 14.0, false) # Backlit Lightwall Fire-Opals!
	z.call("lamp", Vector3(-29.5, -1.95, 15.2), Color(0.98, 0.62, 0.32), 4.2, 13.5, false) # Warm Opal Fire Counter-Key!
	z.call("lamp", Vector3(-34.0, -1.55, 19.6), Color(1.00, 0.84, 0.44), 5.4, 15.0, true)  # Imperial Pyx Chest Spotlight!
	z.call("lamp", Vector3(-21.2,  2.20, -9.0), Color(0.92, 0.74, 0.44), 2.5, 12.0, false) # Vault Stairwell Upper
	z.call("lamp", Vector3(-22.2, -2.00, -9.0), Color(0.92, 0.72, 0.40), 2.5, 11.5, false) # Vault Stairwell Lower
	z.call("lamp", Vector3(-21.0, -1.60, 19.0), Color(0.86, 0.66, 0.38), 2.4, 12.0, false) # Secret Chancellery Stair

	# ---- 8. Interactive Prompts (incl. Countermark Seal Grant & Cross-Zone Link #3 Vault Alarm!)
	z.call("u", "bullion_cages", Vector3(-36.5, -2.8, -5.5), "Audit Strongwall Gold Ingot Cages & Coin Chute", func() -> void:
		host.call("action_audit_bullion_chute")
	)
	z.call("u", "countermark_anvil", Vector3(-28.0, -2.8, 4.0), "Stamp & Countermark Trial-of-the-Pyx Planchet", func() -> void:
		host.call("action_countermark_seal")
	)
	z.call("u", "vault_alarm_bell", Vector3(-25.8, -2.8, -3.0), "Pull Subterranean Vault Bronze Alarm Bell", func() -> void:
		host.call("action_vault_alarm")
	)
	z.call("u", "pyx_opal_chest", Vector3(-34.0, -2.8, 18.8), "Open Triple-Key Imperial Pyx & Opal Chest", func() -> void:
		host.call("open_chest", "pyx_treasury_chest")
	, "store")
