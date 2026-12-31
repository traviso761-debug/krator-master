extends RefCounted
## ZONE VIII: resonator_crypt — THE SUB-MEGALITH INDUCTIVE ROOT VAULT (y = -3.60 m, h = 5.0 m)!
## Separated from the +2.80 m Open-Sky Triplet Sanctum by an EXACT 1.40 m solid bedrock slab!
## Houses:
##   - THREE MONUMENTAL HEXAGONAL COPPER-CERAMIC INDUCTIVE ROOTS plunging vertically straight
##     from the +1.40 m ceiling at the EXACT (x, z) coordinates of the 3 Megaliths above!
##   - Pre-Cataclysm glowing floor Ceramic Coil Conduit triangle binding all 3 roots underground
##   - Oidong History Monk's Brass Galvanometer clamped onto Root #2 (needle tracks live pass_k!)
##   - Resonance-Locked Oidong Historian's Field Chest (unlocked via Cross-Zone Link #3 Baffle!)
##   - Unbroken underground loop: North 38-riser Descent Stair (from kora_north) <-> Vault <->
##     West Cistern Drainage Gallery & 24-riser Ascent Stair (emerging into weir_gatehouse!)
## Floor, ceiling & bedrock poché split cleanly into 4 quadrants across BOTH x = 0.0 & z = +3.10!

const GbPlan := preload("res://gardans_brait/gb_plan.gd")
const Parts := preload("res://gardans_brait/gb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Subterranean Basalt Floor at y = -3.60 m & Massive Bedrock Poché Base (-6.80 .. -4.11 m)!
	# Edge-to-edge quadrants across x = 0.0 & z = +3.10 -> ZERO floor hairline crack in Shot 17 & Shot 20!
	k.call("bx", "gb.basalt.d", Vector3(-7.0, -3.85, -8.45), Vector3(14.0, 0.50, 23.10), true)
	k.call("bx", "gb.basalt.d", Vector3( 7.0, -3.85, -8.45), Vector3(14.0, 0.50, 23.10), true)
	k.call("bx", "gb.basalt.d", Vector3(-7.0, -3.85,  8.55), Vector3(14.0, 0.50, 10.90), true)
	k.call("bx", "gb.basalt.d", Vector3( 7.0, -3.85,  8.55), Vector3(14.0, 0.50, 10.90), true)
	# Solid seamless bedrock poché beneath the entire Crypt floor (continuous across z = 0.0 -> ZERO Shot 19 vertical slit ~52.5% X!)
	k.call("bx", "gb.poche", Vector3(-6.98, -5.32, -3.00), Vector3(13.92, 3.36, 34.40), false)
	k.call("bx", "gb.poche", Vector3( 6.96, -5.32, -3.00), Vector3(13.96, 3.36, 34.40), false)
	k.call("bx", "gb.poche", Vector3( 0.00, -5.32,  3.04), Vector3(27.80, 3.36,  0.14), false)

	# ---- 2. Inductive Root Vault Perimeter Walls (h = 5.00 m -> top +1.40 m!)
	k.call("wall", "gb.basalt", Vector3(-14.0, -3.6, -20.0), Vector3( 14.0, -3.6, -20.0), 5.0, 0.70, [
		{"u": 2.4, "w": 2.0, "y": -0.02, "h": 2.92, "orders": 1, "head": "flat"},
	])
	k.call("wall", "gb.basalt", Vector3(-14.0, -3.6,  14.0), Vector3( 14.0, -3.6,  14.0), 5.0, 0.70, [
		{"u": 2.4, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	k.call("wall", "gb.basalt", Vector3(-14.0, -3.6, -20.0), Vector3(-14.0, -3.6,  14.0), 5.0, 0.70, [])
	k.call("wall", "gb.basalt", Vector3( 14.0, -3.6, -20.0), Vector3( 14.0, -3.6,  14.0), 5.0, 0.70, [])
	# Section-cut poché plugs right behind x = -0.08 (north/south walls) & z = +3.02 (west/east walls)!
	k.call("bx", "gb.poche", Vector3(-0.08, -1.10, -20.0), Vector3(0.14, 4.90, 0.48), false)
	k.call("bx", "gb.poche", Vector3(-0.08, -1.10,  14.0), Vector3(0.14, 4.90, 0.48), false)
	k.call("bx", "gb.poche", Vector3(-14.0, -1.10,  3.02), Vector3(0.48, 4.90, 0.14), false)
	k.call("bx", "gb.poche", Vector3( 14.0, -1.10,  3.02), Vector3(0.48, 4.90, 0.14), false)
	# Vault Ceiling at y = +1.13..+1.37 m (edge-to-edge across x = 0.0 & z = +3.10!)
	k.call("bx", "gb.basalt.d", Vector3(-7.0, 1.25, -8.45), Vector3(14.4, 0.24, 23.50), true)
	k.call("bx", "gb.basalt.d", Vector3( 7.0, 1.25, -8.45), Vector3(14.4, 0.24, 23.50), true)
	k.call("bx", "gb.basalt.d", Vector3(-7.0, 1.25,  8.55), Vector3(14.4, 0.24, 11.30), true)
	k.call("bx", "gb.basalt.d", Vector3( 7.0, 1.25,  8.55), Vector3(14.4, 0.24, 11.30), true)
	# Cyclopean Pre-Cataclysm carved basalt bedrock strata ledges, vault buttresses, haunch corbels & copper busbars!
	for ly: float in [-3.15, -1.95, -0.35]:
		k.call("bx", "gb.basalt.d", Vector3(-13.52, ly, -3.0), Vector3(0.32, 0.24, 33.2), false)
		k.call("bx", "gb.basalt.d", Vector3( 13.52, ly, -3.0), Vector3(0.32, 0.24, 33.2), false)
		k.call("bx", "gb.basalt.d", Vector3(  2.00, ly, -19.52), Vector3(23.0, 0.24, 0.32), false)
	for bz_c: float in [-14.0, -7.0, 0.0, 7.0]:
		k.call("bx", "gb.basalt",    Vector3(-13.28, -1.24, bz_c), Vector3(0.88, 4.74, 1.18), true)
		k.call("bx", "gb.basalt",    Vector3( 13.28, -1.24, bz_c), Vector3(0.88, 4.74, 1.18), true)
		k.call("bx", "gb.basalt",    Vector3(-12.35,  0.42, bz_c), Vector3(1.30, 0.72, 0.92), false)
		k.call("bx", "gb.basalt",    Vector3( 12.35,  0.42, bz_c), Vector3(1.30, 0.72, 0.92), false)
		k.call("bx", "gb.basalt",    Vector3(  0.00,  0.92, bz_c), Vector3(26.6, 0.44, 0.76), false)
		k.call("bx", "gb.copper",    Vector3(-12.88, -0.50, bz_c), Vector3(0.12, 0.16, 6.2), false)
		k.call("bx", "gb.copper",    Vector3( 12.88, -0.50, bz_c), Vector3(0.12, 0.16, 6.2), false)
	for bx_n: float in [-7.0, 0.0, 7.0]:
		k.call("bx", "gb.basalt",   Vector3(bx_n, -1.24, -19.28), Vector3(1.18, 4.74, 0.88), true)
		k.call("bx", "gb.basalt",   Vector3(bx_n,  0.42, -18.45), Vector3(0.92, 0.72, 1.10), false)
	# Pre-Cataclysm wall-mounted copper junction boxes & excavation crates/spools grounding the Crypt in lived maintenance!
	for rz_b: float in [-10.5, -3.5, 3.5]:
		k.call("bx", "gb.anc.metal", Vector3(-13.38, -1.60, rz_b), Vector3(0.46, 1.44, 1.14), true)
		k.call("bx", "gb.copper",    Vector3(-13.12, -1.60, rz_b), Vector3(0.08, 0.98, 0.76), false)
		k.call("bx", "gb.anc.metal", Vector3( 13.38, -1.60, rz_b), Vector3(0.46, 1.44, 1.14), true)
		k.call("bx", "gb.copper",    Vector3( 13.12, -1.60, rz_b), Vector3(0.08, 0.98, 0.76), false)
	# Archivist's spare copper wire spools & timber survey crates flanking the south-west & east bays
	k.call("cyl", "gb.copper", Vector3(-8.8, -3.26, 6.4), 0.34, 0.62, 12, true)
	k.call("cyl", "gb.walnut", Vector3(-8.8, -2.92, 6.4), 0.42, 0.07, 12, false)
	k.call("bx",  "gb.oak",    Vector3( 9.6, -3.28, 5.2), Vector3(1.10, 0.64, 0.82), true)
	k.call("bx",  "gb.oak",    Vector3( 9.4, -2.72, 5.4), Vector3(0.76, 0.48, 0.64), false)

	# ---- 3. THREE PLUMB-ALIGNED SUB-MEGALITH COPPER-CERAMIC INDUCTIVE ROOTS!
	var pulse_mat := StandardMaterial3D.new()
	pulse_mat.albedo_color = Color(0.18, 0.68, 0.74)
	pulse_mat.metallic = 0.45
	pulse_mat.roughness = 0.24
	pulse_mat.emission_enabled = true
	pulse_mat.emission = Color(0.24, 0.94, 0.98)
	pulse_mat.emission_energy_multiplier = 0.35

	for mi in 3:
		Parts.inductive_root_column(k, z, GbPlan.MEGALITH_XZ[mi], -3.60, 1.40, lmask, pulse_mat)

	# Subterranean Ceramic Coil Conduits fusing all three buried roots in a glowing equilateral floor triangle!
	for pair: Array in [[0, 1], [1, 2], [2, 0]]:
		var p0: Vector2 = GbPlan.MEGALITH_XZ[int(pair[0])]
		var p1: Vector2 = GbPlan.MEGALITH_XZ[int(pair[1])]
		var a3 := Vector3(p0.x, -3.48, p0.y)
		var b3 := Vector3(p1.x, -3.48, p1.y)
		var dv := b3 - a3
		var L := dv.length()
		var cond := MeshInstance3D.new()
		var cbm := BoxMesh.new(); cbm.size = Vector3(0.46, 0.22, L - 2.2)
		cond.mesh = cbm
		var cm := StandardMaterial3D.new()
		cm.albedo_color = Color(0.76, 0.80, 0.84); cm.metallic = 0.22; cm.roughness = 0.34
		cond.material_override = cm
		cond.position = (a3 + b3) * 0.5
		cond.rotation.y = atan2(dv.x, dv.z)
		cond.layers = lmask
		z.add_child(cond)
		var strip := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(0.14, 0.06, L - 2.4)
		strip.mesh = sbm; strip.material_override = pulse_mat
		strip.position = (a3 + b3) * 0.5 + Vector3(0, 0.13, 0)
		strip.rotation.y = atan2(dv.x, dv.z)
		strip.layers = lmask
		z.add_child(strip)

	# Central Inductive Hub Pedestal directly beneath the Water-Mirror Dish (0, -3.6, 0)!
	k.call("cyl", "gb.anc.metal", Vector3(0.0, -3.34, 0.0), 1.65, 0.60, 12, true)
	k.call("cyl", "gb.anc.ceram", Vector3(0.0, -2.96, 0.0), 1.12, 0.18, 12, false)
	var hub_core := MeshInstance3D.new()
	var hcm := CylinderMesh.new(); hcm.top_radius = 0.52; hcm.bottom_radius = 0.52; hcm.height = 0.22; hcm.radial_segments = 16
	hub_core.mesh = hcm; hub_core.material_override = pulse_mat; hub_core.position = Vector3(0.0, -2.82, 0.0); hub_core.layers = lmask
	z.add_child(hub_core)

	# ---- 4. Oidong History Monk's Field Measurement Bench, Galvanometer & Resonance-Locked Field Chest!
	Parts.writing_desk(k, Vector3(-5.37, -3.60, 5.45), 2.1)
	k.call("bx",  "gb.brass", Vector3(-5.37, -2.56, 5.45), Vector3(0.56, 0.44, 0.36), false)
	k.call("bx",  "gb.milk",  Vector3(-5.37, -2.56, 5.64), Vector3(0.42, 0.28, 0.04), false)
	var needle := MeshInstance3D.new()
	var nbm := BoxMesh.new(); nbm.size = Vector3(0.03, 0.22, 0.03)
	needle.mesh = nbm
	var nmat := StandardMaterial3D.new(); nmat.albedo_color = Color(0.95, 0.20, 0.14); nmat.emission_enabled = true; nmat.emission = Color(1.0, 0.25, 0.14)
	needle.material_override = nmat
	needle.position = Vector3(-5.37, -2.62, 5.67)
	needle.layers = lmask
	z.add_child(needle)
	k.call("bx", "gb.anc.cable", Vector3(-5.37, -2.85, 4.35), Vector3(0.08, 0.08, 1.85), false)
	Parts.archival_chest(k, Vector3(7.8, -3.60, -7.8), "gb.bronze.d", "gb.gilt")

	# ---- 5. North Crypt Descent Stairwell (X[-18..-10], Z[-34..-20], y = +2.40 -> -3.60 m, 38 risers!)
	k.call("bx", "gb.basalt.d", Vector3(-14.0, -3.85, -27.0), Vector3(8.0, 0.50, 14.0), true)
	k.call("bx", "gb.poche",    Vector3(-14.0, -5.46, -27.0), Vector3(8.0, 2.68, 14.0), false)
	k.call("wall", "gb.basalt", Vector3(-18.0, -3.6, -34.0), Vector3(-18.0, -3.6, -20.0), 9.8, 0.65, [])
	k.call("wall", "gb.basalt", Vector3(-18.0, -3.6, -34.0), Vector3(-10.0, -3.6, -34.0), 9.8, 0.65, [])
	k.call("wall", "gb.basalt", Vector3(-10.0, -3.6, -34.0), Vector3(-10.0, -3.6, -20.0), 6.0, 0.60, [])
	k.call("wall", "gb.basalt", Vector3(-18.0, -3.6, -20.0), Vector3(-14.0, -3.6, -20.0), 6.0, 0.62, [])
	k.call("bx",   "gb.basalt.d", Vector3(-14.0, -0.60, -20.0), Vector3(0.84, 5.96, 0.84), true)
	k.call("bx", "gb.walnut", Vector3(-14.0, 6.32, -27.0), Vector3(8.6, 0.28, 14.6), true)
	k.call("bx", "gb.kashi",  Vector3(-14.0, 6.52, -27.0), Vector3(8.0, 0.14, 14.0), false)
	k.call("bx", "gb.basalt", Vector3(-15.9, 2.26, -21.2), Vector3(3.4, 0.28, 2.4), true)
	k.call("bx", "gb.basalt", Vector3(-15.9, -0.70, -21.2), Vector3(0.65, 5.70, 0.65), true)
	k.call("stair_flight", "gb.basalt", Vector3(-15.9, 2.40, -22.2), Vector3(-15.9, -0.60, -30.2), 3.1, 19)
	k.call("bx", "gb.basalt", Vector3(-14.0, -0.74, -31.9), Vector3(7.2, 0.28, 3.4), true)
	k.call("bx", "gb.basalt", Vector3(-16.0, -2.20, -31.9), Vector3(0.65, 2.80, 0.65), true)
	k.call("bx", "gb.basalt", Vector3(-12.0, -2.20, -31.9), Vector3(0.65, 2.80, 0.65), true)
	k.call("stair_flight", "gb.basalt", Vector3(-12.0, -0.60, -30.2), Vector3(-12.0, -3.62, -22.2), 3.1, 19)
	k.call("bx", "gb.basalt.d", Vector3(-14.0, -0.60, -26.2), Vector3(0.24, 5.80, 7.60), true)

	# ---- 6. South-West Cistern Drainage Gallery & 24-Riser Ascent Stair (-3.60 -> 0.00 m into weir_gatehouse!)
	k.call("bx", "gb.basalt.d", Vector3(-14.0, -3.85, 17.0), Vector3(8.0, 0.50, 6.0), true)
	k.call("bx", "gb.poche",    Vector3(-14.0, -5.46, 17.0), Vector3(8.0, 2.68, 6.0), false)
	k.call("wall", "gb.basalt", Vector3(-18.0, -3.6, 20.0), Vector3(-10.0, -3.6, 20.0), 4.6, 0.60, [])
	k.call("wall", "gb.basalt", Vector3(-10.0, -3.6, 14.0), Vector3(-10.0, -3.6, 20.0), 4.6, 0.60, [])
	k.call("wall", "gb.basalt", Vector3(-18.0, -3.6, 14.0), Vector3(-18.0, -3.6, 20.0), 4.6, 0.60, [
		{"u": 3.0, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	k.call("bx", "gb.basalt.d", Vector3(-14.0, 0.85, 17.0), Vector3(8.4, 0.24, 6.4), true)
	k.call("bx", "gb.basalt.d", Vector3(-21.0, -3.85, 17.0), Vector3(6.0, 0.50, 6.0), true)
	k.call("bx", "gb.poche",    Vector3(-21.0, -5.46, 17.0), Vector3(6.0, 2.68, 6.0), false)
	k.call("wall", "gb.basalt", Vector3(-24.0, -3.6, 14.0), Vector3(-24.0, -3.6, 20.52), 6.6, 0.65, [])
	k.call("wall", "gb.basalt", Vector3(-24.0, -3.6, 14.0), Vector3(-18.0, -3.6, 14.0), 6.6, 0.60, [])
	k.call("bx", "gb.trav.d",   Vector3(-21.0,  3.12, 17.04), Vector3(6.6, 0.28, 6.72), true)
	k.call("bx", "gb.kashi",    Vector3(-21.0,  3.32, 17.04), Vector3(6.0, 0.14, 6.12), false)
	k.call("stair_flight", "gb.basalt", Vector3(-18.5, -3.62, 15.3), Vector3(-22.0, -1.80, 15.3), 2.1, 12)
	k.call("bx", "gb.basalt", Vector3(-21.9, -1.94, 15.4), Vector3(3.4, 0.28, 2.2), true)
	k.call("bx", "gb.basalt", Vector3(-22.8, -2.85, 15.4), Vector3(0.55, 1.60, 0.55), true)
	k.call("stair_flight", "gb.basalt", Vector3(-21.0, -1.80, 16.2), Vector3(-21.0, 0.00, 19.6), 2.1, 12)
	k.call("bx", "gb.basalt", Vector3(-21.0, -0.14, 20.06), Vector3(2.2, 0.28, 1.15), true)

	# ---- 7. Dynamic Pulsing Sub-Megalith Root Lights + Shadowed Warm Archivist Desk Lantern (4 lamps within budget!)
	var crypt_lights: Array[OmniLight3D] = []
	for mi in 3:
		var xz: Vector2 = GbPlan.MEGALITH_XZ[mi]
		var cl: OmniLight3D = z.call("lamp", Vector3(xz.x * 0.65, -0.8, xz.y * 0.65), Color(0.24, 0.94, 0.98), 2.2, 18.0, false)
		crypt_lights.append(cl)
	var bench_lamp: OmniLight3D = z.call("lamp", Vector3(-5.37, 0.15, 5.45), Color(1.00, 0.68, 0.28), 4.8, 15.5, true)
	Parts.hanging_lamp(z, Vector3(-5.37, 0.45, 5.45), 1.18, "gb.glow.fire", "iron")

	z.set_meta("crypt_rig", {
		"pulse_mat": pulse_mat,
		"lights": crypt_lights,
		"needle": needle,
		"bench_lamp": bench_lamp,
	})

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "coil_meter", Vector3(-5.37, -2.3, 5.45), "Read the Oidong History Monk's Inductive Coil Meter", func() -> void:
		host.call("action_read_coil_meter")
	)
	z.call("u", "historian_chest", Vector3(7.8, -2.7, -7.8), "Open the Resonance-Locked Oidong Historian's Field Chest", func() -> void:
		host.call("action_open_historian_chest")
	, "loot")
	z.call("u", "ceramic_conduit", Vector3(0.0, -2.6, 0.0), "Touch the Sub-Megalith Ceramic Coil Conduit Hub", func() -> void:
		host.call("action_touch_conduit")
	)
	z.call("u", "crypt_stair_note", Vector3(-12.0, -2.2, -19.5), "Inspect the Sub-Megalith Excavation Stair", func() -> void:
		host.call("note", "crypt_stair_note")
	)
