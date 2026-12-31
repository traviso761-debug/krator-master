extends RefCounted
## ZONE VII: shrine_pontoon_hold (MOVING VESSEL, y = -0.85 m!) — UNDER-DECK BUOYANT CEDAR
## PONTOON BILGE, ANCHOR-STONE CRAWL, REED-BUNDLE LASHER, HIDDEN BLUE-LOTUS SEED ARK,
## AND UNDERWATER MOONGLASS VIEWING PORT!
## Tier 3 Dramatic Lighting: dark tarred cedar ribs lit from below by undulating aqua-teal
## Lake Erehwon caustics glowing through the central Reflection-Well shaft & floor moonglass port!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var by := SrPlan.BILGE_Y      # -0.85 m bilge deck
	var dy := SrPlan.DECK_Y       # +1.50 m main deck above

	# ---- 1. Watertight Pitch-Caulked Cedar Keel Floor (y = -0.98 .. -0.85, split at x=0 & z=2.2!)
	# Main Bilge Floor (x: [-5.6, +4.6], z: [-6.0, +8.8]) + Companionway Bottom Landing (x:[+4.6,+7.4], z:[+7.0,+9.0])
	k.call("bx", "sr.cedar.pitch", Vector3(-2.80, by - 0.08, -1.90), Vector3(5.60, 0.16, 8.20), true)
	k.call("bx", "sr.cedar.pitch", Vector3( 2.30, by - 0.08, -1.90), Vector3(4.60, 0.16, 8.20), true)
	k.call("bx", "sr.cedar.pitch", Vector3(-2.80, by - 0.08,  5.50), Vector3(5.60, 0.16, 6.60), true)
	k.call("bx", "sr.cedar.pitch", Vector3( 2.30, by - 0.08,  5.50), Vector3(4.60, 0.16, 6.60), true)
	k.call("bx", "sr.cedar.pitch", Vector3( 6.00, by - 0.08,  7.97), Vector3(2.80, 0.16, 2.26), true)
	# Section-cut poché strips inside the dark cedar keel along x = 0 & z = +2.2!
	k.call("bx", "sr.poche",       Vector3(-0.08, by - 0.08,  1.40), Vector3(0.12, 0.12, 14.4), false)
	k.call("bx", "sr.poche",       Vector3(-0.50, by - 0.08,  2.14), Vector3(9.80, 0.12, 0.10), false)

	# ---- 2. Watertight Perimeter Hull Bulkheads (y = -0.85 .. +1.25 m -> LookAudit 0 holes & 0 water leaks!)
	k.call("wall", "sr.cedar.pitch", Vector3(-5.60, by, -6.0), Vector3(-5.60, by,  8.8), 2.15, 0.32, [])
	k.call("wall", "sr.cedar.pitch", Vector3(-5.60, by, -6.0), Vector3( 4.60, by, -6.0), 2.15, 0.32, [])
	k.call("wall", "sr.cedar.pitch", Vector3(-5.60, by,  8.8), Vector3( 4.60, by,  8.8), 2.15, 0.32, [])
	# East bilge bulkhead at x = +4.60 with wide 2.1 m portal at z in [6.50, 8.60] connecting to Companionway Stair!
	k.call("wall", "sr.cedar.pitch", Vector3( 4.60, by, -6.0), Vector3( 4.60, by,  8.8), 2.15, 0.32, [
		{"u": 13.55, "w": 2.1, "y": 0.0, "h": 2.04},
	])
	# Companionway Stairwell Outer Casing capped STRICTLY at y <= +1.47 m (NEVER pokes outside curved reed shell!)
	k.call("wall", "sr.cedar.pitch", Vector3(7.30, by, 2.0), Vector3(7.30, by, 9.0), 2.32, 0.28, [])
	k.call("wall", "sr.cedar.pitch", Vector3(4.60, by, 9.0), Vector3(7.36, by, 9.0), 2.32, 0.28, [])
	k.call("wall", "sr.cedar.pitch", Vector3(4.60, by, 2.0), Vector3(7.36, by, 2.0), 2.12, 0.28, [])
	# Outer companionway cheek capped flush below deck (+1.47 m); invisible upper collider keeps walkers inside curved ribs!
	k.call("bx", "sr.cedar.pitch", Vector3(6.72, by + 1.16, 4.42), Vector3(0.50, 2.32, 4.86), true)
	k.k.call("sol_box", 6.52, dy, 2.0, 7.52, dy + 3.0, 9.0)
	# 16-riser Cedar Companionway Stair descending 2.35 m (14.69 cm risers) flush from y=+1.50 at z=1.94 down to y=-0.85 at z=6.84!
	k.call("stair_flight", "sr.cedar", Vector3(5.68, dy, 1.94), Vector3(5.68, by, 6.84), 1.72, 16)

	# Dark Tarred-Cedar Bilge Ceiling Soffit Planking (y = +1.21 m, strictly below +1.25 m reed deck -> 0 coplanar!)
	# Partitioned cleanly around Central Reflection Well (x:[-1.4,1.4], z:[0.8,3.6]) -> genuine watertight ship-hull underside!
	var cy_s := 1.21
	k.call("bx", "sr.cedar.pitch", Vector3(-0.50, cy_s,  6.15), Vector3(10.00, 0.06, 5.10), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-0.50, cy_s, -2.55), Vector3(10.00, 0.06, 6.70), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-3.45, cy_s,  2.20), Vector3( 4.10, 0.06, 2.80), false)
	k.call("bx", "sr.cedar.pitch", Vector3( 2.95, cy_s,  2.20), Vector3( 3.10, 0.06, 2.80), false)

	# Continuous Wall-to-Wall Transverse Cedar Hull Beams with Matching Vertical Hull Knees on BOTH West & East Walls!
	for rz: float in [-4.5, -2.0, 0.5, 4.0, 6.5]:
		k.call("bx", "sr.cedar", Vector3(-0.50, by + 1.94, rz), Vector3(10.00, 0.22, 0.24), false)
		k.call("bx", "sr.cedar", Vector3(-5.34, by + 1.00, rz), Vector3(0.24, 1.92, 0.24), false)
		k.call("bx", "sr.cedar", Vector3( 4.34, by + 1.00, rz), Vector3(0.24, 1.92, 0.24), false)
		# Diagonal timber hull knees bracing ceiling beams into both bulkheads!
		k.call("rod", "sr.cedar.carv", Vector3(-5.32, by + 1.38, rz), Vector3(-4.68, by + 1.90, rz), 0.08, 0.08, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3( 4.32, by + 1.38, rz), Vector3( 3.68, by + 1.90, rz), 0.08, 0.08, 6, true)

	# Carved Cedar Bilge Inspection Ladder on x <= 0 side (visible vertical access in N-S longitudinal section Shot 19!)
	for lx: float in [-1.96, -1.34]:
		k.call("cyl", "sr.cedar", Vector3(lx, by + 1.04, 5.45), 0.045, 2.08, 8, false)
	for ri in 7:
		var ry := by + 0.26 + float(ri) * 0.26
		k.call("rod", "sr.cedar.carv", Vector3(-1.96, ry, 5.45), Vector3(-1.34, ry, 5.45), 0.026, 0.026, 6, true)
	k.k.call("sol_box", -2.06, by, 5.30, -1.24, by + 2.06, 5.60)

	# ---- 3. Central Watertight Reflection-Well Aqua-Glass Aquarium Shaft plunging straight through the bilge!
	# Sleek translucent aqua water/glass column (ZERO woven diamond basketry!) with visible swimming koi inside!
	var well_col_mat := StandardMaterial3D.new()
	well_col_mat.albedo_color = Color(0.05, 0.36, 0.44, 0.52)
	well_col_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	well_col_mat.roughness = 0.08
	well_col_mat.metallic = 0.14
	well_col_mat.emission_enabled = true
	well_col_mat.emission = Color(0.06, 0.48, 0.58)
	well_col_mat.emission_energy_multiplier = 0.30
	var well_col := MeshInstance3D.new()
	var wcm := CylinderMesh.new(); wcm.top_radius = 1.12; wcm.bottom_radius = 1.12; wcm.height = 2.02; wcm.radial_segments = 28
	well_col.mesh = wcm; well_col.material_override = well_col_mat
	well_col.position = Vector3(0.0, by + 1.04, 2.20); well_col.layers = lmask; well_col.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(well_col)
	k.k.call("sol_box", -1.28, by, 0.94, 1.28, by + 2.08, 3.46)
	# Visible golden & pearl koi swimming cleanly inside the glowing translucent aqua Reflection-Well column!
	Parts.koi_fish(k, Vector3(-0.45, by + 0.72, 1.48),  0.4, true)
	Parts.koi_fish(k, Vector3( 0.42, by + 1.24, 2.75), -2.2, false)
	Parts.koi_fish(k, Vector3(-0.18, by + 0.42, 2.82),  1.1, true)
	# Chased bronze compression bands & vertical ribs framing the aquatic glass column
	for hy: float in [by + 0.14, by + 1.04, by + 1.94]:
		var ring := PackedVector3Array()
		for ai in 29:
			var ang := float(ai) * TAU / 28.0
			ring.append(Vector3(cos(ang) * 1.17, hy, 2.20 + sin(ang) * 1.17))
		k.call("tube", "sr.bronze", ring, 0.05, 8, false)

	# ---- 4. HERO PROPS: Underwater Moonglass Viewing Port, Reed-Truss Lasher, Bespoke Seed Ark & Basalt Anchor-Stones!
	# Brass-rimmed octagonal Underwater Moonglass Viewing Port set 1.6 cm proud into bilge keel at (-3.4, by, +2.2)!
	var port_prof: Array[Vector2] = [Vector2(1.18, 0.0), Vector2(1.18, 0.07), Vector2(0.96, 0.09), Vector2(0.94, 0.0)]
	k.call("lathe_at", "sr.bronze", Vector2(-3.4, 2.2), port_prof, 16, by - 0.01)
	var port_glass := MeshInstance3D.new()
	var pgm := CylinderMesh.new(); pgm.top_radius = 0.94; pgm.bottom_radius = 0.94; pgm.height = 0.04; pgm.radial_segments = 16
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.14, 0.80, 0.88)
	pmat.emission_enabled = true; pmat.emission = Color(0.12, 0.78, 0.88); pmat.emission_energy_multiplier = 1.65
	pmat.roughness = 0.10; pmat.metallic = 0.18
	port_glass.mesh = pgm; port_glass.material_override = pmat
	port_glass.position = Vector3(-3.4, by + 0.03, 2.2); port_glass.layers = lmask; port_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(port_glass)
	# Xanadu 6-spoke bronze nautical porthole wheel & visible golden koi gliding across clear moonglass!
	for si in 3:
		var a := float(si) * PI / 3.0 + 0.25
		var p0 := Vector3(-3.4 - cos(a) * 0.94, by + 0.055, 2.2 - sin(a) * 0.94)
		var p1 := Vector3(-3.4 + cos(a) * 0.94, by + 0.055, 2.2 + sin(a) * 0.94)
		k.call("rod", "sr.bronze", p0, p1, 0.022, 0.022, 6, true)
	k.call("lathe_at", "sr.bronze", Vector2(-3.4, 2.2), [Vector2(0.14, 0.0), Vector2(0.14, 0.03), Vector2(0.08, 0.03)], 12, by + 0.04)
	Parts.koi_fish(k, Vector3(-3.68, by + 0.025, 2.48), 0.85, true)
	Parts.koi_fish(k, Vector3(-3.08, by + 0.025, 1.92), -2.10, false)

	# Fresh Buoyancy Reed-Bundle Repair Stack along starboard pontoon (x = -4.3, z = +5.6)!
	Parts.reed_truss_bundle(k, Vector3(-4.3, by + 0.34, 5.6), 0.0, 2.8, 0.32)
	Parts.reed_truss_bundle(k, Vector3(-4.3, by + 0.92, 5.6), 0.06, 2.6, 0.30)
	Parts.reed_truss_bundle(k, Vector3(-3.6, by + 0.32, 6.2), 0.12, 2.4, 0.28)
	# Heavy Carved Wet-Basalt Anchor-Stones wrapped in Coiled Hemp Hawsers (including foreground bilge view!)
	Parts.anchor_stone(k, Vector3(-4.2, by, -3.6))
	Parts.anchor_stone(k, Vector3(-4.2, by, -0.4))
	Parts.anchor_stone(k, Vector3( 3.2, by, -4.6))
	# Bespoke Hero Reliquary: The Sealed Blue-Lotus Seed Ark + Glazed Celadon Wax-Sealed Rhizome Amphorae!
	var seed_ark := Parts.seed_ark_hero(k, z, Vector3(2.8, by, -2.0), lmask)
	for jz: float in [-3.15, -0.85]:
		k.call("bx", "sr.cedar", Vector3(3.55, by + 0.08, jz), Vector3(0.56, 0.16, 0.56), true)
		k.call("lathe_at", "sr.celadon", Vector2(3.55, jz),
			[Vector2(0.14, 0.0), Vector2(0.24, 0.24), Vector2(0.20, 0.48), Vector2(0.10, 0.58), Vector2(0.14, 0.64)], 14, by + 0.16)
		k.call("cyl", "sr.wax.gold", Vector3(3.55, by + 0.82, jz), 0.11, 0.06, 10, false)
		k.k.call("sol_cyl", Vector3(3.55, by + 0.44, jz), 0.28, 0.88)

	# ---- 5. Zone VII Lighting (2 lamps within 24-lamp budget: Rich Aqua Caustic Uplight + Warm Cedar Bilge Lantern!)
	Parts.hanging_wax_lantern(k, z, Vector3(2.4, by + 1.68, 5.2), false, lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(1.8, by + 1.68, -1.6), false, lmask)
	z.call("lamp", Vector3(-3.0, by + 1.05, 2.2), Color(0.30, 0.82, 0.92), 3.4, 15.0, false)
	z.call("lamp", Vector3( 1.6, by + 1.55, 0.6), Color(1.00, 0.76, 0.38), 8.0, 20.0, false)

	z.set_meta("hold_rig", {"port_mat": pmat})

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "reed_truss_lasher", Vector3(-3.8, by + 0.8, 5.6), "Lash a Fresh Buoyancy Reed Truss", func() -> void:
		host.call("action_lash_reed_truss")
	, "use")
	z.call("u", "seed_ark", Vector3(2.8, by + 0.8, -2.0), "Inspect the Sealed Blue-Lotus Seed Ark", func() -> void:
		host.call("action_open_seed_ark")
	, "store", {"shapes": [seed_ark]})
	z.call("u", "moonglass_port", Vector3(-3.4, by + 0.5, 2.2), "Peer Through the Underwater Moonglass Port", func() -> void:
		host.call("action_peer_moonglass_port")
	, "look", {"shapes": [port_glass]})
