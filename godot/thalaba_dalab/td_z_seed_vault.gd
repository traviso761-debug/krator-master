extends RefCounted
## ZONE VII: seed_vault — Thracian Turf-Mound Dromos Stair (0.0 -> -3.6 m),
## Highland Seed Amphora Vault (unobstructed nave to frost-rimmed Cryo-Dewars + hero
## Sprouting Jar #217 plinth with creeping vine & brass "217" tag!),
## and the Sunken Pre-Cataclysm Relic Prompt-Shrine (ONLY smooth white Ancient alloy +
## dark-basalt west shield keeping Seed Vault dark + solid split z=-24 section slabs!).

const Parts := preload("res://thalaba_dalab/td_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. Subterranean Floor Slabs at y = -3.60 m & Flush Bedrock Poche (split across z=-24.01/-23.99!)
	# Amphora vault [22,38] x [-40,-16], Relic Shrine [38,50] x [-40,-16]
	k.call("bx", "td.andesite.d", Vector3(30.0, -3.85, -19.995), Vector3(16.0, 0.50,  7.99), true)
	k.call("bx", "td.andesite.d", Vector3(30.0, -3.85, -32.005), Vector3(16.0, 0.50, 15.99), true)
	k.call("bx", "td.anc.floor",  Vector3(44.0, -3.85, -19.995), Vector3(12.0, 0.50,  7.99), true)
	k.call("bx", "td.anc.floor",  Vector3(44.0, -3.85, -32.005), Vector3(12.0, 0.50, 15.99), true)
	# Solid bedrock poche flush under floor bottom & eastern apron (y = -4.11 down to -7.11, split across z=-24.02/-23.98!)
	k.call("bx", "td.poche", Vector3(38.5, -5.61, -19.89), Vector3(35.0, 3.00,  8.18), false)
	k.call("bx", "td.poche", Vector3(38.5, -5.61, -32.11), Vector3(35.0, 3.00, 16.18), false)
	k.call("bx", "td.poche", Vector3(53.06, -2.16, -19.89), Vector3( 6.04, 3.80,  8.18), false)
	k.call("bx", "td.poche", Vector3(53.06, -2.16, -32.11), Vector3( 6.04, 3.80, 16.18), false)

	# ---- 2. Thracian Turf-Mound Descending Dromos Stair (x:[21.5,25.5], z:-8.0 -> -16.0, y:0.0 -> -3.60!)
	k.call("wall", "td.andesite", Vector3(21.5, -3.6, -16.0), Vector3(21.5, -3.6, -8.0), 6.6, 0.45, [])
	k.call("wall", "td.andesite", Vector3(25.5, -3.6, -16.0), Vector3(25.5, -3.6, -8.0), 6.6, 0.45, [])
	k.call("stair_flight", "td.andesite.d", Vector3(23.5, 0.0, -7.9), Vector3(23.5, -3.60, -15.3), 3.60, 24)
	k.call("bx", "td.andesite.d", Vector3(23.5, -3.85, -15.7), Vector3(3.90, 0.50, 1.20), true)
	k.call("bx", "td.andesite",   Vector3(23.5,  2.80, -10.5), Vector3(4.40, 0.42, 5.20), true)
	k.call("bx", "td.andesite",   Vector3(23.5,  0.85, -14.2), Vector3(4.40, 0.42, 4.00), true)

	# ---- 3. Highland Seed Amphora Vault (x in [22, 38], z in [-40, -16], y = -3.60, h = 4.00)
	k.call("wall", "td.andesite", Vector3(22.0, -3.6, -16.0), Vector3(38.0, -3.6, -16.0), 4.0, 0.55, [
		{"u": 1.50, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "flat"},
		{"u": 5.75, "w": 1.35, "y": -0.02, "h": 2.27, "orders": 1, "head": "flat"},
	])
	k.call("wall", "td.andesite", Vector3(22.0, -3.6, -40.0), Vector3(22.0, -3.6, -16.0), 4.0, 0.65, [])
	k.call("wall", "td.andesite", Vector3(22.0, -3.6, -40.0), Vector3(38.0, -3.6, -40.0), 4.0, 0.65, [])
	# Dark basalt west lining on the x=38.0 airlock wall so ZERO white enamel bleeds into the Seed Vault!
	k.call("bx", "td.andesite.d", Vector3(37.54, -1.60, -21.75), Vector3(0.18, 3.98, 10.90), true)
	k.call("bx", "td.andesite.d", Vector3(37.54, -1.60, -34.25), Vector3(0.18, 3.98, 10.90), true)
	k.call("bx", "td.andesite.d", Vector3(37.54, -0.42, -28.00), Vector3(0.18, 1.62,  1.62), true)
	# Vaulted ribbed stone ceiling (split across z=-24.01/-23.99 + narrow upper seam cap for holes=0!)
	k.call("bx", "td.andesite.d", Vector3(30.0, 0.48, -19.895), Vector3(16.4, 0.42,  8.19), true)
	k.call("bx", "td.andesite.d", Vector3(30.0, 0.48, -32.105), Vector3(16.4, 0.42, 16.19), true)
	k.call("bx", "td.andesite.d", Vector3(30.0, 0.72, -24.000), Vector3(16.4, 0.14,  0.40), false)
	for vz: float in [-36.0, -32.0, -28.0, -24.8, -20.0]:
		k.call("bx", "td.shumar.d", Vector3(30.0, 0.14, vz), Vector3(15.6, 0.34, 0.38), false)
	k.call("bx", "td.iron", Vector3(27.75, -1.25, -16.0), Vector3(1.56, 0.14, 0.64), false)

	# Sculpted Seed Amphora Racks flanking an UNOBSTRUCTED central nave directly to the glowing Cryo-Dewars!
	Parts.amphora_rack(k, Vector3(23.8, -3.60, -21.8), true, false)
	Parts.amphora_rack(k, Vector3(23.8, -3.60, -28.5), true, false)
	Parts.amphora_rack(k, Vector3(23.8, -3.60, -35.0), true, false)
	Parts.amphora_rack(k, Vector3(35.2, -3.60, -22.2), true, false)
	Parts.amphora_rack(k, Vector3(35.2, -3.60, -34.6), true, false)
	# HERO FOCAL PROP: Cracked Sprouting Jar #217 on basalt plinth with creeping ember-vine & brass "217" tag!
	var lmask := int(z.call("layers"))
	Parts.sprouting_jar_217_plinth(k, z, Vector3(26.6, -3.60, -26.4), lmask)
	# Seed-Archivist's stone sorting & wax-sealing table on right mid-floor (clear of central Cryo-Dewars nave!)
	k.call("bx",  "td.andesite.d", Vector3(33.2, -3.14, -27.2), Vector3(1.50, 0.92, 2.20), true)
	k.call("bx",  "td.trav",       Vector3(33.2, -2.64, -27.2), Vector3(1.62, 0.10, 2.32), false)
	k.call("bx",  "td.banner.eye", Vector3(33.2, -2.56, -26.9), Vector3(0.56, 0.05, 0.42), false)
	k.call("cyl", "td.copper",     Vector3(33.1, -2.44, -27.7), 0.14, 0.28, 10, false)  # wax-melting pot
	k.call("cyl", "td.wax",        Vector3(33.4, -2.50, -26.4), 0.12, 0.14, 10, false)
	# Frost-rimmed bronze cage holding 3 sealed Pre-Cataclysm white-alloy Cryo-Dewars (clear straight ahead!)
	Parts.cryo_dewar_cage(k, Vector3(30.5, -3.60, -37.8))

	# ---- 4. PRE-CATACLYSM RELIC PROMPT-SHRINE (x in [38, 50], z in [-40, -16], y = -3.60, h = 5.20!)
	# THE ONLY SMOOTH WHITE ANCIENT ENAMEL IN THE ENTIRE MISSION — zero brick seams!
	k.call("wall", "td.anc.white", Vector3(38.0, -3.6, -40.0), Vector3(38.0, -3.6, -16.0), 5.2, 0.72, [
		{"u": 12.0, "w": 1.60, "y": -0.02, "h": 2.37, "orders": 1, "head": "flat"},
	])
	k.call("wall", "td.anc.white", Vector3(38.0, -3.6, -40.0), Vector3(50.0, -3.6, -40.0), 5.2, 0.65, [])
	k.call("wall", "td.anc.white", Vector3(50.0, -3.6, -40.0), Vector3(50.0, -3.6, -16.0), 5.2, 0.65, [])
	k.call("wall", "td.anc.white", Vector3(38.0, -3.6, -16.0), Vector3(50.0, -3.6, -16.0), 5.2, 0.65, [])
	# Solid wall-core section-cut plugs behind z=-24.0 cut plane (Shot 19 -> ZERO hollow-wall sky slits!)
	k.call("bx", "td.poche", Vector3(22.0, -1.60, -24.08), Vector3(0.51, 3.94, 0.14), false)
	k.call("bx", "td.poche", Vector3(38.0, -1.00, -24.08), Vector3(0.58, 5.14, 0.14), false)
	k.call("bx", "td.poche", Vector3(50.0, -1.00, -24.08), Vector3(0.51, 5.14, 0.14), false)
	# Split white enamel ceiling across z=-24.01/-23.99 (+ narrow upper seam cap for holes=0!)
	k.call("bx", "td.anc.white", Vector3(44.0, 1.68, -19.895), Vector3(12.4, 0.44,  8.19), true)
	k.call("bx", "td.anc.white", Vector3(44.0, 1.68, -32.105), Vector3(12.4, 0.44, 16.19), true)
	k.call("bx", "td.anc.white", Vector3(44.0, 1.94, -24.000), Vector3(12.4, 0.14,  0.40), false)
	for sz: float in [-35.0, -31.5, -28.0, -24.8, -21.0]:
		k.call("bx", "td.anc.trim", Vector3(44.0, 1.38, sz), Vector3(11.4, 0.16, 0.40), false)
		k.call("bx", "td.glow.god", Vector3(44.0, 1.40, sz + 1.5), Vector3(9.4, 0.06, 0.18), false)
	for pz: float in [-34.0, -22.0]:
		k.call("bx", "td.anc.trim",   Vector3(49.45, -1.0, pz), Vector3(0.32, 5.0, 0.52), false)
		k.call("bx", "td.glow.god",   Vector3(49.26, -1.0, pz), Vector3(0.06, 4.4, 0.12), false)
		k.call("bx", "td.anc.trim",   Vector3(48.2, -2.05, pz), Vector3(1.10, 3.10, 2.20), true)
		k.call("bx", "td.andesite.d", Vector3(47.62, -2.05, pz), Vector3(0.08, 2.40, 1.65), false)
		for row_i in 4:
			k.call("bx", "td.glow.god", Vector3(47.56, -2.85 + float(row_i) * 0.56, pz), Vector3(0.04, 0.08, 1.40), false)
	k.call("bx", "td.anc.trim", Vector3(41.55, -3.588, -28.0), Vector3(6.40, 0.024, 1.25), false)
	k.call("bx", "td.glow.god", Vector3(41.55, -3.574, -28.0), Vector3(6.10, 0.014, 0.16), false)

	var rig: Dictionary = Parts.god_terminal_shrine(k, z, Vector3(47.2, -3.60, -28.0), lmask)
	z.set_meta("terminal_rig", rig)
	k.call("bx", "td.anc.trim",   Vector3(43.8, -3.32, -28.0), Vector3(0.65, 0.56, 2.40), true)
	k.call("bx", "td.banner.eye", Vector3(43.5, -3.54, -28.0), Vector3(1.20, 0.06, 2.60), false)

	# ---- 5. Lighting: Warm Ember Accent on Jar #217 + Frost Glow on Cryo-Dewars -> Pure Cold Teal Shrine!
	z.call("lamp", Vector3(23.5, -1.6, -12.0), Color(0.84, 0.72, 0.54), 1.4, 10.0, false)
	z.call("lamp", Vector3(27.0, -1.8, -25.4), Color(1.00, 0.58, 0.22), 2.8, 10.5, false) # warm spotlight on Jar #217!
	z.call("lamp", Vector3(30.5, -1.2, -35.8), Color(0.36, 0.94, 0.98), 3.4, 14.0, false) # frost Cryo-Dewars glow!
	z.call("lamp", Vector3(32.5, -1.2, -22.5), Color(0.60, 0.74, 0.78), 1.6, 12.0, false)
	# Pure cold teal-white optical ceiling illumination inside Relic Shrine (mounted up under optical strips — 0 bare-wall blobs!)
	z.call("lamp", Vector3(43.2,  0.85, -28.0), Color(0.56, 0.96, 1.00), 4.6, 19.0, false)
	z.call("lamp", Vector3(43.2,  0.85, -21.5), Color(0.48, 0.92, 0.98), 2.2, 14.0, false)
	z.call("lamp", Vector3(43.2,  0.85, -34.5), Color(0.48, 0.92, 0.98), 2.2, 14.0, false)

	# ---- 6. Interactive Prompts & Cross-Zone Link #3!
	z.call("u", "turf_dromos", Vector3(23.5, -2.2, -14.2), "Examine the Thracian Turf-Mound Dromos", func() -> void:
		host.call("note", "turf_dromos")
	)
	z.call("u", "sprouting_jar_217", Vector3(27.2, -2.2, -26.4), "Touch warm unstoppered Seed Amphora #217", func() -> void:
		host.call("note", "sprouting_jar_217")
	)
	z.call("u", "cryo_dewars", Vector3(30.5, -2.2, -36.2), "Peer through bronze bars at Ancient-Biogel Cryo-Dewars", func() -> void:
		host.call("note", "cryo_dewars")
	)
	z.call("u", "god_terminal", Vector3(45.5, -2.1, -28.0), "Submit High-Tongue Query Card to God-Terminal Relay Shrine", func() -> void:
		host.call("action_god_terminal")
	)
