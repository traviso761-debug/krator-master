extends RefCounted
## ZONE 7: bm_cairn_hall — THE CAIRN HALL OF DEAD-TALLIES (+1.8 m).
##   - Stepped rim-slate approach stair (0.0 -> +1.80 m, 12 risers) & Silent Slate Vestibule
##   - Monumental 6.0 m CORBELED SLATE DOME rising over X[+32..+52], Z[+38..+58] (+1.80 m floor)
##     with concentric stepped slate masonry courses converging to a hushed zenith oculus!
##   - Central Old-Compact Reading Stone bathed in the cool zenith oculus SpotLight3D beam!
##   - East Memorial Sanctuary: notched black-slate ancestor dead-tallies, TABLET #19 with coiled-rope mark,
##     SOLITARY BRIGHT WILDCAT'S FEATHER on the stone ledge, and quiet tallow vigil dish!
##   - East Rim Overlook Porch (+1.80 m) stepping down cleanly via 8 stone risers (+1.80 -> +0.60 m) to Fairfell!
##   - 2 active lamps (Zenith slate-blue oculus SpotLight3D + quiet warm tallow vigil dish OmniLight3D).

const Parts := preload("res://blakhed_meeting/bm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Stepped Slate Approach (0.0 -> +1.8 m), Dome Vault Floor (+1.8 m) & Overlook Floor (+1.8 -> +0.6 m)
	# Lower approach entry pad at y=0.0 (X[+18..+26], Z[+36..+58])
	k.call("bx", "bm.slate", Vector3(22.0, -0.25, 47.0), Vector3(8.0, 0.50, 22.0), true)
	k.call("bx", "bm.poche", Vector3(22.0, -2.65, 47.0), Vector3(7.8, 4.24, 21.8), false)
	# Smooth 12-riser wide rim-slate stair climbing 0.0 m (X=+25.5) -> +1.80 m (X=+29.5) along Z=+48.0!
	k.call("stair_flight", "bm.slate.pale", Vector3(25.5, 0.00, 48.0), Vector3(29.5, 1.80, 48.0), 4.8, 12)
	# Flanking battered cairn retaining masonry strictly outside Z[44..52] so zero coplanar with landing!
	k.call("bx", "bm.drystone", Vector3(28.8, 0.90, 40.0), Vector3(6.4, 1.80, 8.0), true)
	k.call("bx", "bm.drystone", Vector3(28.8, 0.90, 55.0), Vector3(6.4, 1.80, 6.0), true)
	# Silent Vestibule Landing (+1.80 m, X[+29.5..+32.0], Z[+44..+52], bottom -0.02 -> 0 coplanar!)
	k.call("bx", "bm.slate", Vector3(30.75, 0.89, 48.0), Vector3(2.50, 1.82, 8.0), true)

	# Main Corbeled Dome Vault Terrace Floor (+1.80 m, X[+32..+52], Z[+38..+58]) + solid stone podium & poché!
	k.call("bx", "bm.slate.d", Vector3(42.0,  0.90, 48.0), Vector3(20.0, 1.80, 20.0), true)
	k.call("bx", "bm.poche",   Vector3(42.0, -2.30, 48.0), Vector3(19.6, 4.50, 19.6), false)
	# South retaining masonry skirt filling Z[+58..+68] behind Cairn Hall down to Fairfell (+0.6 m)
	k.call("bx", "bm.drystone", Vector3(42.0, 0.85, 63.0), Vector3(20.0, 2.70, 10.0), true)
	k.call("bx", "bm.drystone", Vector3(25.0, 0.85, 63.0), Vector3(14.0, 2.70, 10.0), true)

	# East Rim Overlook Porch (+1.80 m, X[+52..+64], Z[+38..+61]) + 8-riser South stair down to Fairfell (+0.60 m at Z=+68)!
	k.call("bx", "bm.slate", Vector3(58.0, 0.90, 49.5), Vector3(12.0, 1.80, 23.0), true)
	k.call("stair_flight", "bm.slate.pale", Vector3(58.0, 1.80, 61.0), Vector3(58.0, 0.60, 68.05), 4.4, 8)
	# Flanking low stone curbs beside South descent stair so walker never drops off the side
	k.call("bx", "bm.drystone", Vector3(53.8, 1.35, 64.5), Vector3(3.6, 2.10, 7.0), true)
	k.call("bx", "bm.drystone", Vector3(62.2, 1.35, 64.5), Vector3(3.6, 2.10, 7.0), true)

	# ---- 2. Enclosure Walls & Monumental 6.0 m CORBELED SLATE DOME (Zero LookAudit Holes/Backs!)
	# Approach perimeter low stone walls (sealing X=+18..+32 cleanly with wide entrances at Z=+36 & X=+18!)
	k.call("wall", "bm.drystone", Vector3(18.0, 0.0, 44.0), Vector3(18.0, 0.0, 58.0), 2.4, 0.72)
	k.call("wall", "bm.drystone", Vector3(18.0, 0.0, 58.0), Vector3(32.0, 0.0, 58.0), 2.4, 0.72)
	# Cairn Hall Square Drum Base Walls (X[+32..+52], Z[+38..+58], y = +1.8 .. +5.0 m — supports the Corbeled Dome!)
	# West Wall (x = +32.0): doorway 2.8 m W x 3.0 m H at Z = +48 (u = 10.0)!
	k.call("wall", "bm.slate", Vector3(32.0, 1.8, 38.0), Vector3(32.0, 1.8, 58.0), 3.2, 0.86, [
		{"u": 10.0, "w": 2.8, "y": -0.02, "h": 2.95, "orders": 1, "head": "flat"},
	])
	k.call("bx", "bm.rail.steel", Vector3(32.0, 4.90, 48.0), Vector3(1.04, 0.36, 4.2), false)
	# East Wall (x = +52.0): doorway 2.8 m W x 3.0 m H at Z = +42.5 (u = 4.5) so solid slate masonry backs Tablet #19!
	k.call("wall", "bm.slate", Vector3(52.0, 1.8, 38.0), Vector3(52.0, 1.8, 58.0), 3.2, 0.86, [
		{"u": 4.5, "w": 2.8, "y": -0.02, "h": 2.95, "orders": 1, "head": "flat"},
	])
	# North & South Drum Walls (z = +38.0 & z = +58.0)
	k.call("wall", "bm.slate", Vector3(32.0, 1.8, 38.0), Vector3(52.0, 1.8, 38.0), 3.2, 0.86)
	k.call("wall", "bm.slate", Vector3(32.0, 1.8, 58.0), Vector3(52.0, 1.8, 58.0), 3.2, 0.86)
	# Sloped battered exterior plinth hugging the North cairn drum facade facing Truce Square!
	k.call("battered_plinth", "bm.drystone", Vector3(32.5, 1.8, 37.55), Vector3(51.5, 1.8, 37.55), Vector3(0, 0, -1), 1.35, 0.44, 0.08)
	# Solid battered slate corner quoins sealing all 4 square drum corners cleanly (0 LookAudit back-faces!)
	for qx_c: float in [32.0, 52.0]:
		for qz_c: float in [38.0, 58.0]:
			k.call("bx", "bm.slate.d", Vector3(qx_c, 3.41, qz_c), Vector3(1.08, 3.26, 1.08), true)

	# FIXES P0 #3: Strictly EXTERIOR diagonal stone corner squinch caps sealing square drum corners to the
	# circular corbeled dome! Inner diagonal chord stays at r >= 9.79 m > 9.60 m dome inner radius (ZERO interior intrusion!)
	# while overlapping the dome base ring outer radius (10.52 m) so LookAudit stays 100% holes=0, backs=0!
	var yb_sq := 4.86
	var yt_sq := 5.18
	for sq_c: Array in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
		var sx_q := float(sq_c[0]); var sz_q := float(sq_c[1])
		var a_bot := Vector3(42.0 + sx_q * 10.35, yb_sq, 48.0 + sz_q * 3.50)
		var b_bot := Vector3(42.0 + sx_q * 10.35, yb_sq, 48.0 + sz_q * 10.22)
		var c_bot := Vector3(42.0 + sx_q * 10.22, yb_sq, 48.0 + sz_q * 10.35)
		var d_bot := Vector3(42.0 + sx_q *  3.50, yb_sq, 48.0 + sz_q * 10.35)
		var a_top := Vector3(a_bot.x, yt_sq, a_bot.z)
		var b_top := Vector3(b_bot.x, yt_sq, b_bot.z)
		var c_top := Vector3(c_bot.x, yt_sq, c_bot.z)
		var d_top := Vector3(d_bot.x, yt_sq, d_bot.z)
		# Winding check so top faces +Y and bottom soffit faces -Y cleanly!
		var n_t := (b_top - a_top).cross(c_top - a_top)
		if n_t.y >= 0.0:
			k.call("quad", "bm.slate", a_top, b_top, c_top, d_top, Vector3.UP)
			k.call("quad", "bm.slate", a_bot, d_bot, c_bot, b_bot, Vector3.DOWN)
		else:
			k.call("quad", "bm.slate", a_top, d_top, c_top, b_top, Vector3.UP)
			k.call("quad", "bm.slate", a_bot, b_bot, c_bot, d_bot, Vector3.DOWN)
		# Diagonal inward-facing fascia + two outer vertical faces closing the stone squinch block 100% watertight!
		var n_in := Vector3(-sx_q, 0.0, -sz_q).normalized()
		k.call("quad", "bm.slate", a_bot, d_bot, d_top, a_top, n_in)
		k.call("quad", "bm.slate", a_bot, b_bot, b_top, a_top, Vector3(sx_q, 0.0, 0.0))
		k.call("quad", "bm.slate", c_bot, d_bot, d_top, c_top, Vector3(0.0, 0.0, sz_q))
		k.call("quad", "bm.slate", b_bot, c_bot, c_top, b_top, Vector3(sx_q, 0.0, sz_q).normalized())

	# MONUMENTAL CORBELED SLATE DOME (center (42, 48), base y = 4.65 m, 11 concentric stepped stone rings -> y = 8.8 m!)
	k.call("corbeled_dome", "bm.slate", "bm.kerb", Vector2(42.0, 48.0), 4.65, 9.6, 0.92, 11, 4.15, 1.45, 20)
	# Subtle translucent slate-blue zenith oculus sky-cap sealing LookAudit 100% while glowing softly overhead!
	var oc_m := StandardMaterial3D.new()
	oc_m.albedo_color = Color(0.62, 0.76, 0.90)
	oc_m.roughness = 0.22
	oc_m.emission_enabled = true
	oc_m.emission = Color(0.56, 0.72, 0.88)
	oc_m.emission_energy_multiplier = 1.65
	var oc_mi := MeshInstance3D.new()
	var oc_cm := CylinderMesh.new(); oc_cm.top_radius = 2.48; oc_cm.bottom_radius = 2.48; oc_cm.height = 0.16; oc_cm.radial_segments = 20
	oc_mi.mesh = oc_cm; oc_mi.position = Vector3(42.0, 8.82, 48.0); oc_mi.material_override = oc_m; oc_mi.layers = lmask
	oc_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.add_child(oc_mi)

	# East Rim Overlook Parapets (X=+64, Z=+38) framing the highland rim vista cleanly!
	k.call("bx", "bm.drystone", Vector3(63.6, 2.38, 49.5), Vector3(0.76, 1.16, 23.0), true)
	k.call("bx", "bm.drystone", Vector3(58.0, 2.38, 38.4), Vector3(12.0, 1.16, 0.76), true)

	# ---- 3. HERO INTERIORS: Weathered Rim-Slate Reading Stone, Dead-Tally Shrine, Tablet #19 & Solitary Wildcat's Feather!
	# Central circular slate medallion directly beneath the zenith oculus (42, 1.8, 48) — non-overlapping Y planes!
	k.call("cyl", "bm.slate.pale", Vector3(42.0, 1.84, 48.0), 4.2, 0.06, 24, false)
	k.call("cyl", "bm.slate",      Vector3(42.0, 1.88, 48.0), 3.6, 0.05, 24, false)
	# Old-Compact Reading Stone set cleanly North of the unbroken r=4.2 m circular floor ring (42.0, 42.75; clear of medallion edge z=43.8!)
	k.call("bx", "bm.drystone",   Vector3(42.0, 2.08, 42.75), Vector3(2.90, 0.56, 1.48), true)
	k.call("bx", "bm.kerb",       Vector3(42.0, 2.46, 42.75), Vector3(2.60, 0.20, 1.24), true)
	k.call("bx", "bm.slate",      Vector3(42.0, 2.74, 42.75), Vector3(2.26, 0.36, 0.96), true)
	k.call("bx", "bm.slate.pale", Vector3(42.0, 2.94, 42.75), Vector3(2.04, 0.06, 0.78), false)
	# Carved white/ochre compact tally strokes on the top reading slab & front face!
	for gi_r in 5:
		k.call("bx", "bm.lime.white" if gi_r < 4 else "bm.lime.ochre", Vector3(41.4 + float(gi_r) * 0.30, 2.98, 42.75), Vector3(0.06, 0.02, 0.42), false)
	Parts.pictogram_truce_ring(k, Vector3(42.0, 2.66, 43.25), Vector3(0, 0, 1), 0.74)
	# Flanking small stacked memorial pebble offerings beside the Reading Stone
	for rsx: float in [40.2, 43.8]:
		k.call("boulder", "bm.slate.pale", Vector3(rsx, 2.02, 42.75), 0.26, 0.24, int(rsx), false)
		k.call("boulder", "bm.kerb",       Vector3(rsx, 2.22, 42.75), 0.16, 0.16, int(rsx) + 3, false)

	# HERO Dead-Tally Memorial Rack along East curve (48.2, 1.8, 48.0) with Tablet #19 & Wildcat's Feather!
	Parts.cairn_dead_tally_shrine(k, Vector3(48.2, 1.8, 48.0))
	# Interior carved rim-slate wall pilasters & ancestor dead-tally stone racks flanking North & South walls!
	for px_i: float in [36.2, 47.8]:
		for pz_i: float in [38.62, 57.38]:
			k.call("bx", "bm.kerb", Vector3(px_i, 3.40, pz_i), Vector3(0.42, 3.20, 0.42), true)
	for nz: float in [39.6, 56.4]:
		var inward_z := 1.0 if nz < 48.0 else -1.0
		k.call("bx", "bm.drystone", Vector3(42.0, 2.22, nz), Vector3(9.6, 0.84, 1.2), true)
		k.call("bx", "bm.kerb",     Vector3(42.0, 2.68, nz), Vector3(9.8, 0.10, 1.3), false)
		# Woven crimson & ochre memorial clan cords draped cleanly along the ancestor ledge!
		k.call("rod", "bm.wool.red",   Vector3(37.6, 2.52, nz + inward_z * 0.64), Vector3(46.4, 2.52, nz + inward_z * 0.64), 0.032, 0.032, 6, true)
		k.call("rod", "bm.wool.ochre", Vector3(37.6, 2.34, nz + inward_z * 0.64), Vector3(46.4, 2.34, nz + inward_z * 0.64), 0.024, 0.024, 6, true)
		for ti in 8:
			var tx := 38.2 + float(ti) * 1.08
			k.call("bx", "bm.tablet", Vector3(tx, 3.04, nz), Vector3(0.42, 0.68 + float(ti % 3) * 0.10, 0.12), false)
			k.call("bx", "bm.lime.white", Vector3(tx, 3.08, nz + inward_z * 0.07), Vector3(0.24, 0.03, 0.02), false)
			if ti % 2 == 0:
				k.call("boulder", "bm.slate.pale", Vector3(tx, 2.80, nz + inward_z * 0.36), 0.12, 0.10, ti, false)
		# Glowing amber tallow vigil bowls along North & South ancestor ledges!
		for v_x: float in [39.0, 45.0]:
			k.call("cyl", "bm.slate.d", Vector3(v_x, 2.78, nz + inward_z * 0.42), 0.18, 0.12, 10, false)
			k.call("cyl", "bm.bronze",  Vector3(v_x, 2.85, nz + inward_z * 0.42), 0.20, 0.04, 10, false)
			k.call("cyl", "bm.tallow",  Vector3(v_x, 2.94, nz + inward_z * 0.42), 0.09, 0.16, 8, false)
	# Twin glowing amber vigil bowls flanking the Old-Compact Reading Stone (strictly outside r=4.2 m circle!)
	for rvx: float in [40.0, 44.0]:
		k.call("cyl", "bm.slate.d", Vector3(rvx, 2.04, 43.55), 0.22, 0.44, 10, true)
		k.call("cyl", "bm.bronze",  Vector3(rvx, 2.28, 43.55), 0.24, 0.06, 10, false)
		k.call("cyl", "bm.tallow",  Vector3(rvx, 2.39, 43.55), 0.10, 0.18, 8, false)
	# Stacked memorial stone cairns flanking the West approach stair
	for cz: float in [43.5, 52.5]:
		k.call("boulder", "bm.boulder",    Vector3(24.0, 0.42, cz), 0.84, 0.84, int(cz), true)
		k.call("boulder", "bm.boulder",    Vector3(24.0, 1.06, cz), 0.56, 0.52, int(cz) + 2, false)
		k.call("boulder", "bm.slate.pale", Vector3(24.0, 1.48, cz), 0.34, 0.34, int(cz) + 4, false)

	# ---- 4. 2 Active Lamps: Tight Hushed Zenith Oculus Shaft + Rich Solemn Warm Amber Candlelight Vigil!
	z.call("spot", Vector3(42.0, 8.35, 48.0), Vector3(42.0, 1.80, 48.0), Color(0.76, 0.84, 0.96),  6.2, 16.0, 26.0, {"shadow": true, "att": 0.72})
	z.call("lamp", Vector3(46.2, 3.20, 48.0), Color(1.00, 0.58, 0.18), 18.5, 23.0, true)

	# ---- 5. Interactive [E] Gadgets (#17 Dead-Tallies + #26 Old-Compact Reading Stone) + Highlight Shapes
	var hl := {}
	var m_hl := StandardMaterial3D.new(); m_hl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_hl.albedo_color = Color(1, 1, 1, 0.0)
	hl["cairn_dead_tallies"]  = [Parts.hl_box(z, Vector3(48.2, 3.10, 48.00), Vector3(1.84, 2.20, 5.60), lmask, m_hl)]
	hl["cairn_reading_stone"] = [Parts.hl_box(z, Vector3(42.0, 2.48, 42.75), Vector3(3.10, 1.32, 1.66), lmask, m_hl)]
	z.set_meta("hl_shapes", hl)

	z.call("u", "cairn_dead_tallies",  Vector3(46.5, 3.05, 48.00), "Inspect Dead-Tally Tablet 19 and Wildcat's Feather", func() -> void: host.call("action_inspect_cairn_tallies"), "look")
	z.call("u", "cairn_reading_stone", Vector3(42.0, 2.95, 43.95), "Trace Old-Compact notches on the Reading Stone", func() -> void: host.call("action_read_cairn_stone"), "look")
