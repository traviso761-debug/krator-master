extends RefCounted
## ZONE VIII: sulfur_hypocaust — Tier-3 Subterranean Vaulted Volcanic Basalt Hypocaust (y = -3.60 m):
##   - TRUE CURVED STONE VAULT ARCHES springing cleanly from basalt piers & walls (ZERO orphaned hanging capitals!)
##   - FULL WALL-TO-WALL & FLOOR-SEATED COPPER GEOTHERMAL STEAM MAINS (ZERO severed floating pipes in 15 or 19!)
##   - Arched Brick-and-Iron Recessed Volcanic Magma Furnace Hearths with Coal Ash Beds & Faceted Sulfur Spires!
##   - Organic Rock-Cut Arched-Vault Smugglers' Sea-Cave with Smooth Curved-Hull Wooden Skiff & Braided Mooring Line!

const Parts := preload("res://maiti_bathhouse/mb_parts.gd")


## Helper: Sculpted Cluster of Faceted Crystalline Lemon-Yellow Sulfur Stalagmite Spires (staggered Y -> 0 coplanar!)
static func _sulfur_spires(k: RefCounted, base: Vector3, scale_k := 1.0) -> void:
	var offsets := [
		[Vector3( 0.00, 0.0,  0.00), 0.34, 1.08],
		[Vector3( 0.32, 0.0,  0.22), 0.24, 0.78],
		[Vector3(-0.28, 0.0,  0.26), 0.22, 0.66],
		[Vector3( 0.14, 0.0, -0.30), 0.26, 0.84],
	]
	for si in offsets.size():
		var sp: Array = offsets[si]
		var o: Vector3 = sp[0]
		var r: float = float(sp[1]) * scale_k
		var h: float = float(sp[2]) * scale_k
		var prof: Array[Vector2] = [
			Vector2(r, 0.0), Vector2(r * 0.82, h * 0.38), Vector2(r * 0.42, h * 0.78), Vector2(0.04, h),
		]
		k.call("lathe_at", "mb.sulfur", Vector2(base.x + o.x, base.z + o.z), prof, 6, base.y - float(si) * 0.025)
	k.call("cyl", "mb.glow.sulfur", base + Vector3(0.0, 0.10 * scale_k, 0.0), 0.42 * scale_k, 0.16 * scale_k, 8, false)


## Helper: Recessed Arched Brick-and-Iron Volcanic Magma Furnace Hearth with Glowing Coal Bed & Ash Tray!
static func _magma_furnace(k: RefCounted, wall_x: float, inward_sign: float, fz: float) -> void:
	# Projecting stepped brick & basalt hearth apron with glowing ember ash tray at floor!
	k.call("bx", "mb.basalt",    Vector3(wall_x + inward_sign * 0.64, -3.44, fz), Vector3(1.12, 0.32, 3.20), true)
	k.call("bx", "mb.glow.flue", Vector3(wall_x + inward_sign * 0.72, -3.26, fz), Vector3(0.54, 0.06, 1.90), false)  # glowing spilled embers!
	for dz: float in [-1.22, 1.22]:
		k.call("bx", "mb.brick", Vector3(wall_x + inward_sign * 0.46, -1.96, fz + dz), Vector3(0.74, 2.64, 0.56), true)
		k.call("bx", "mb.iron",  Vector3(wall_x + inward_sign * 0.50, -1.96, fz + dz), Vector3(0.80, 0.14, 0.62), false)
	# Curved pointed brick furnace arch spanning cleanly across the hearth opening!
	k.call("vault_arch", "mb.brick", Vector3(wall_x + inward_sign * 0.48, 0.0, fz - 1.05), Vector3(wall_x + inward_sign * 0.48, 0.0, fz + 1.05), -1.35, -0.58, 0.68, 8)
	# Deep molten volcanic ember firebox recessed inside the brick arch
	k.call("bx", "mb.glow.flue", Vector3(wall_x + inward_sign * 0.32, -2.06, fz), Vector3(0.10, 2.18, 1.96), false)
	# 5 heavy vertical cast-iron grate bars + 2 horizontal retaining bands framing the roaring magma!
	for gi in 5:
		var gz := fz - 0.80 + float(gi) * 0.40
		k.call("bx", "mb.iron", Vector3(wall_x + inward_sign * 0.62, -2.06, gz), Vector3(0.08, 2.10, 0.08), false)
	for gy: float in [-2.60, -1.56]:
		k.call("bx", "mb.iron", Vector3(wall_x + inward_sign * 0.66, gy, fz), Vector3(0.08, 0.10, 2.12), false)


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. FOUR-QUADRANT SPLIT FLOOR SLABS AT y = -3.60 m & DEEP VOLCANIC BEDROCK POCHÉ!
	for sx: Array in [[-5.0025, 9.995], [6.0025, 11.995]]:
		for sz: Array in [[-11.5125, 12.975], [-2.5075, 5.015]]:
			k.call("bx", "mb.basalt.d", Vector3(float(sx[0]), -3.85, float(sz[0])), Vector3(float(sx[1]), 0.50, float(sz[1])), true)
			k.call("bx", "mb.poche",    Vector3(float(sx[0]), -5.61, float(sz[0])), Vector3(float(sx[1]), 3.00, float(sz[1])), false)
	for sx: Array in [[-5.0025, 9.995], [6.0025, 11.995]]:
		k.call("bx", "mb.basalt.d", Vector3(float(sx[0]), -3.85, -26.0), Vector3(float(sx[1]), 0.50, 16.0), true)
		k.call("bx", "mb.poche",    Vector3(float(sx[0]), -5.61, -26.0), Vector3(float(sx[1]), 3.00, 16.0), false)
	for sz: Array in [[-9.5125, 8.975], [-2.5075, 5.015]]:
		k.call("bx", "mb.basalt.d", Vector3(23.00, -3.85, float(sz[0])), Vector3(22.00, 0.50, float(sz[1])), true)
		k.call("bx", "mb.poche",    Vector3(23.06, -5.61, float(sz[0])), Vector3(22.12, 3.00, float(sz[1])), false)
	k.call("bx", "mb.poche", Vector3(-11.05, -3.055, -11.5125), Vector3( 2.10, 8.11, 12.975), false)
	k.call("bx", "mb.poche", Vector3(-11.05, -3.055,  -2.5075), Vector3( 2.10, 8.11,  5.015), false)
	k.call("bx", "mb.poche", Vector3( -5.0025, -3.055, -35.00), Vector3( 9.995, 8.11, 2.00), false)
	k.call("bx", "mb.poche", Vector3(  6.0025, -3.055, -35.00), Vector3(11.995, 8.11, 2.00), false)
	k.call("bx", "mb.poche", Vector3(  0.00,   -5.61,  -17.0),  Vector3( 0.16,  2.96, 33.80), false)

	# ---- 2. SETTLING CISTERN & UNDER-POOL TURQUOISE GLASS FLOOR-EYE (x:[-10,+12], z:[-18,0], y=-3.6, h=4.4!)
	k.call("wall", "mb.basalt", Vector3(-10.0, -3.6,   0.0), Vector3( 12.0, -3.6,   0.0), 4.4, 0.65, [])
	k.call("wall", "mb.basalt", Vector3(-10.0, -3.6, -18.0), Vector3(-10.0, -3.6,   0.0), 4.4, 0.65, [])
	k.call("wall", "mb.basalt", Vector3( 12.0, -3.6, -18.0), Vector3( 12.0, -3.6,   0.0), 4.4, 0.60, [
		{"u": 11.0, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.basalt", Vector3(-10.0, -3.6, -18.0), Vector3( 12.0, -3.6, -18.0), 4.4, 0.60, [
		{"u": 10.0, "w": 2.20, "y": -0.02, "h": 2.62, "orders": 1, "head": "point"},
	])
	for sx: Array in [[-5.0025, 9.995], [6.0025, 11.995]]:
		for sz: Array in [[-11.5125, 12.975], [-2.5075, 5.015]]:
			k.call("bx", "mb.basalt.d", Vector3(float(sx[0]), 0.92, float(sz[0])), Vector3(float(sx[1]), 0.44, float(sz[1])), true)

	# P0-4 FIX: TRUE CURVED STONE VAULT ARCHES springing cleanly from piers & walls (ZERO orphaned hanging capitals!)
	for px: float in [-6.8, 7.6]:
		for pz: float in [-14.0, -4.2]:
			k.call("bx", "mb.basalt", Vector3(px, -1.40, pz), Vector3(1.10, 4.40, 1.10), true)
			k.call("bx", "mb.iron",   Vector3(px, -3.46, pz), Vector3(1.24, 0.24, 1.24), false)   # heavy iron base collar
			k.call("bx", "mb.basalt", Vector3(px,  0.42, pz), Vector3(1.24, 0.22, 1.24), false)   # matching dark stone abacus!
	# Vaulted curved stone arches spanning Pier-to-Pier and Pier-to-Wall along z = -14.0 & z = -9.2 & z = -1.6!
	for rz_c: float in [-14.0, -9.2, -1.60]:
		k.call("vault_arch", "mb.basalt", Vector3(-9.70, 0.0, rz_c), Vector3(-0.02, 0.0, rz_c), -0.45, 0.46, 0.56, 8)
		k.call("vault_arch", "mb.basalt", Vector3( 0.02, 0.0, rz_c), Vector3(11.70, 0.0, rz_c), -0.45, 0.46, 0.56, 8)
	# Longitudinal vaulted arches linking the piers N-S at x = -6.8 & x = +7.6!
	for px_a: float in [-6.8, 7.6]:
		k.call("vault_arch", "mb.basalt", Vector3(px_a, 0.0, -14.0), Vector3(px_a, 0.0, -4.2), -0.50, 0.46, 0.52, 8)
	# Real hanging wrought-iron cage lanterns (unmistakable light fixtures!)
	Parts.hanging_lantern(k, Vector3(-3.6, -0.35, -9.2), 0.72, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3( 4.2, -0.35, -9.2), 0.72, "mb.glow.amber")

	# Full-thickness wall-core section-cut poché plugs strictly behind X=0.0 and Z=-5.02!
	k.call("bx", "mb.poche", Vector3(-0.08, -1.40,   0.0), Vector3(0.14, 4.30, 0.62), false)
	k.call("bx", "mb.poche", Vector3(-0.08,  0.00, -18.0), Vector3(0.14, 1.56, 0.58), false)
	k.call("bx", "mb.poche", Vector3(-10.0, -1.40,  -5.08), Vector3(0.62, 4.30, 0.14), false)
	k.call("bx", "mb.poche", Vector3( 12.0, -0.25,  -5.08), Vector3(0.58, 1.96, 0.14), false)

	# HERO SIGHTLINE D: Backlit Turquoise Under-Pool Glass Floor-Eye overhead + Drain Channel & Dropped Signet!
	k.call("cyl", "mb.brass",      Vector3(0.0,  0.64, -4.05), 1.68, 0.24, 18, false)
	k.call("cyl", "mb.glow.eye",   Vector3(0.0,  0.58, -4.05), 1.38, 0.16, 18, false)
	# Recessed Settling Cistern with proper raised basalt coping curb (y=-2.80) enclosing translucent emerald water (-2.94)!
	k.call("bx", "mb.basalt",     Vector3( 0.00, -3.20, -13.66), Vector3(7.40, 0.80, 0.34), true)
	k.call("bx", "mb.basalt",     Vector3( 0.00, -3.20,  -8.74), Vector3(7.40, 0.80, 0.34), true)
	k.call("bx", "mb.basalt",     Vector3(-3.53, -3.20, -11.20), Vector3(0.34, 0.80, 4.58), true)
	k.call("bx", "mb.basalt",     Vector3( 3.53, -3.20, -11.20), Vector3(0.34, 0.80, 4.58), true)
	k.call("bx", "mb.kashi",      Vector3( 0.00, -3.48, -11.20), Vector3(6.72, 0.06, 4.58), false)
	k.call("bx", "mb.water.pool", Vector3( 0.00, -2.96, -11.20), Vector3(6.72, 0.06, 4.58), false)
	# Floor stone drainage channel + bronze overflow grille directly below eye + dropped Gold Signet Ring!
	k.call("bx",  "mb.iron",       Vector3(0.0, -3.56,  -4.05), Vector3(1.50, 0.08, 1.50), false)
	k.call("bx",  "mb.iron",       Vector3(0.0, -3.57,  -6.60), Vector3(0.54, 0.05, 3.80), false)   # floor drainage channel grate!
	k.call("cyl", "mb.gilt",       Vector3(0.24, -3.48, -3.85), 0.10, 0.06, 10, false)
	k.call("cyl", "mb.plank",  Vector3(-8.4, -3.12, -2.2), 0.44, 0.94, 12, true)
	k.call("cyl", "mb.plank",  Vector3(-7.4, -3.12, -1.8), 0.44, 0.94, 12, true)
	# Maintenance wooden coal & lime trough + iron stoking shovel against south wall
	k.call("bx",  "mb.plank",  Vector3(4.2, -3.24, -1.2), Vector3(1.90, 0.72, 0.95), true)
	k.call("bx",  "mb.basalt", Vector3(4.2, -2.92, -1.2), Vector3(1.66, 0.14, 0.72), false)

	# P0-3 FIX: UNOBSTRUCTED WALL-TO-WALL & FLOOR-SEATED COPPER GEOTHERMAL STEAM MAINS (ZERO dead-end pipes!)
	# East-West copper steam main spanning FULL WALL-TO-WALL (-9.95 .. +11.95) with bolted flanges & hanger rods!
	k.call("pipe_h", "mb.copper", Vector3(-9.95, -0.35, -14.0), Vector3(11.95, -0.35, -14.0), 0.22, "mb.brass")
	k.call("bx",  "mb.brass", Vector3(-9.66, -0.35, -14.0), Vector3(0.18, 0.68, 0.68), false)
	k.call("bx",  "mb.brass", Vector3(11.66, -0.35, -14.0), Vector3(0.18, 0.68, 0.68), false)
	for hx_p: float in [-4.0, 2.0, 8.0]:
		k.call("cyl", "mb.iron", Vector3(hx_p, 0.22, -14.0), 0.045, 1.12, 8, false)
	# North-South copper steam main shifted cleanly to x = -8.65 (100% clear of x=-6.8 pillars!), wall-to-wall + floor sump riser!
	k.call("pipe_h", "mb.copper", Vector3(-8.65, -0.35, -17.95), Vector3(-8.65, -0.35, -0.05), 0.20, "mb.brass")
	k.call("bx",  "mb.brass", Vector3(-8.65, -0.35, -17.66), Vector3(0.64, 0.64, 0.18), false)
	k.call("bx",  "mb.brass", Vector3(-8.65, -0.35,  -0.34), Vector3(0.64, 0.64, 0.18), false)
	# Bolted T-junction vertical copper drop riser seated solidly into a floor sump flange at (-8.65, -3.60, -4.2)!
	k.call("cyl", "mb.brass",  Vector3(-8.65, -0.35, -4.20), 0.29, 0.44, 12, false)
	k.call("cyl", "mb.copper", Vector3(-8.65, -1.98, -4.20), 0.18, 3.24, 12, true)
	k.call("cyl", "mb.brass",  Vector3(-8.65, -3.50, -4.20), 0.32, 0.20, 12, false)
	for hz_p: float in [-10.0, -4.2]:
		k.call("cyl", "mb.iron", Vector3(-8.65, 0.22, hz_p), 0.045, 1.12, 8, false)

	# ---- 3. GEOTHERMAL SPRING-HEAD VALVE CHAMBER (x:[-10,+12], z:[-34,-18], y=-3.6, h=4.4!)
	k.call("wall", "mb.basalt", Vector3(-10.0, -3.6, -34.0), Vector3( 12.0, -3.6, -34.0), 4.4, 0.65, [])
	k.call("wall", "mb.basalt", Vector3(-10.0, -3.6, -34.0), Vector3(-10.0, -3.6, -18.0), 4.4, 0.65, [])
	k.call("wall", "mb.basalt", Vector3( 12.0, -3.6, -34.0), Vector3( 12.0, -3.6, -18.0), 4.4, 0.65, [])
	k.call("bx", "mb.poche",    Vector3(-0.08, -1.40, -34.0), Vector3(0.14, 4.30, 0.62), false)
	for sx: Array in [[-5.0025, 9.995], [6.0025, 11.995]]:
		k.call("bx", "mb.basalt.d", Vector3(float(sx[0]), 0.92, -26.0), Vector3(float(sx[1]), 0.44, 16.0), true)
	# P0-4 FIX: Curved Stone Vault Arches across Valve Chamber + hanging iron lanterns (ZERO orphaned hanging capitals!)
	for rz_v: float in [-30.5, -26.0, -21.5]:
		k.call("vault_arch", "mb.basalt", Vector3(-9.70, 0.0, rz_v), Vector3(-0.02, 0.0, rz_v), -0.45, 0.46, 0.56, 8)
		k.call("vault_arch", "mb.basalt", Vector3( 0.02, 0.0, rz_v), Vector3(11.70, 0.0, rz_v), -0.45, 0.46, 0.56, 8)
	Parts.hanging_lantern(k, Vector3(-4.2, -0.35, -26.0), 0.72, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3( 5.8, -0.35, -26.0), 0.72, "mb.glow.amber")
	# HERO CROSS-ZONE LINK #1: Split-Bedplate Floor-Seated Diverter Manifold with Circular Spoked Handwheels!
	Parts.diverter_manifold(k, z, Vector3(1.0, -3.60, -30.5), lmask)
	# Sculpted Recessed Arched Brick-and-Iron Volcanic Magma Furnace Hearths & Faceted Sulfur Spires!
	for fz: float in [-28.5, -22.5]:
		_magma_furnace(k, -10.0,  1.0, fz)
		_sulfur_spires(k, Vector3(-8.20, -3.60, fz), 1.02)
		_magma_furnace(k,  12.0, -1.0, fz)
		_sulfur_spires(k, Vector3(10.20, -3.60, fz), 0.96)
	# Floor drainage grate + iron stoker's tool rack & coal bin grounding the valve vault floor!
	k.call("bx", "mb.iron",  Vector3(1.0, -3.57, -25.8), Vector3(0.60, 0.05, 8.20), false)
	k.call("bx", "mb.plank", Vector3(-5.8, -3.22, -25.5), Vector3(1.40, 0.76, 1.10), true)
	k.call("bx", "mb.basalt",Vector3(-5.8, -2.86, -25.5), Vector3(1.18, 0.14, 0.88), false)
	# Overhead manifold feeder pipe joining T-junction solidly INTO south dividing wall (-18.0)!
	k.call("pipe_h", "mb.copper", Vector3(1.0, -0.35, -30.75), Vector3(1.0, -0.35, -18.02), 0.28, "mb.brass")
	k.call("bx",  "mb.brass", Vector3(1.0, -0.35, -18.34), Vector3(0.76, 0.76, 0.18), false)
	for hz_v: float in [-26.0, -21.5]:
		k.call("cyl", "mb.iron", Vector3(1.0, 0.22, hz_v), 0.05, 1.12, 8, false)

	# ---- 4. CONTRABAND SULFUR SLUICE & WAXED CASK VAULT (x:[+12,+34], z:[-14,0], y=-3.6, h=4.2!)
	k.call("wall", "mb.basalt", Vector3(12.0, -3.6,   0.0), Vector3(34.0, -3.6,   0.0), 4.2, 0.60, [])
	k.call("wall", "mb.basalt", Vector3(12.0, -3.6, -14.0), Vector3(34.0, -3.6, -14.0), 4.2, 0.60, [
		{"u": 19.0, "w": 1.50, "y": -0.02, "h": 2.37, "orders": 1, "head": "flat"},
	])
	k.call("wall", "mb.basalt", Vector3(34.22, -3.6, -14.0), Vector3(34.22, -3.6, 26.0), 7.7, 0.36, [
		{"u":  7.0, "w": 1.60, "y": -0.02, "h": 2.42, "orders": 1, "head": "point"},
	])
	# Monolithic east retaining-wall section-cut poché strictly behind Z=-5.02 bridging x=[33.76..34.34] (0 sky slit in Shot 20!)
	k.call("bx", "mb.poche", Vector3(34.22,  0.25, -5.12), Vector3(0.32,  7.60, 0.14), false)
	k.call("bx", "mb.poche", Vector3(34.05, -1.45, -5.24), Vector3(0.56, 11.24, 0.24), false)
	k.call("bx", "mb.poche", Vector3(34.05, -5.60, -9.52), Vector3(0.64,  2.94, 8.92), false)
	for sz: Array in [[-9.5125, 8.975], [-2.5075, 5.015]]:
		k.call("bx", "mb.basalt.d", Vector3(23.0, 0.72, float(sz[0])), Vector3(22.0, 0.44, float(sz[1])), true)
	k.call("pipe_h", "mb.copper", Vector3(12.02, -1.20, -2.2), Vector3(34.12, -1.20, -2.2), 0.24, "mb.brass")
	k.call("bx",  "mb.brass",  Vector3(12.34, -1.20, -2.2), Vector3(0.18, 0.68, 0.68), false)
	k.call("bx",  "mb.brass",  Vector3(33.86, -1.20, -2.2), Vector3(0.18, 0.68, 0.68), false)
	for hx_s: float in [16.5, 27.5]:
		k.call("cyl", "mb.iron", Vector3(hx_s, -0.22, -2.2), 0.045, 1.85, 8, false)
	k.call("bx",  "mb.iron",   Vector3(22.0, -2.30, -2.2), Vector3(1.85, 2.60, 1.25), true)
	k.call("bx",  "mb.brass",  Vector3(22.0, -2.20, -1.52), Vector3(0.95, 0.18, 0.18), false)
	_sulfur_spires(k, Vector3(22.0, -3.60, -3.5), 1.18)
	for ci in 4:
		var cx_c := 25.5 + float(ci) * 1.45
		k.call("cyl", "mb.plank",  Vector3(cx_c, -3.12, -2.4), 0.46, 0.96, 12, true)
		k.call("cyl", "mb.iron",   Vector3(cx_c, -3.32, -2.4), 0.48, 0.06, 12, false)
		k.call("cyl", "mb.sulfur", Vector3(cx_c, -2.62, -2.4), 0.36, 0.08, 10, false)
	k.call("bx", "mb.plank", Vector3(16.8, -3.24, -12.2), Vector3(1.30, 0.72, 0.80), true)
	k.call("bx", "mb.iron",  Vector3(16.8, -2.86, -12.2), Vector3(1.34, 0.06, 0.84), false)

	# ---- 5. SERVICE COAL & HYPOCAUST SWITCHBACK STAIR (x:[+28,+34], z:[-22,-14], y:+2.4 -> -3.6 m!)
	# L-shaped upper landing at y=+2.40 strictly clear of Flight 1 stairwell (x:[28.0,29.55] + south turn z:[-15.8,-14.1])!
	k.call("bx", "mb.basalt", Vector3(28.775, 2.15, -17.8), Vector3(1.55, 0.50, 7.2), true)
	k.call("bx", "mb.basalt", Vector3(30.60,  2.15, -15.0), Vector3(2.10, 0.50, 1.6), true)
	k.call("stair_flight", "mb.basalt.d", Vector3(30.60, 2.40, -15.8), Vector3(30.60, -0.60, -20.28), 1.85, 19)
	k.call("bx", "mb.basalt", Vector3(31.65, -0.85, -21.1), Vector3(4.30, 0.50, 1.64), true)
	k.call("stair_flight", "mb.basalt.d", Vector3(32.55, -0.60, -20.28), Vector3(32.55, -3.60, -15.4), 1.85, 19)
	k.call("bx", "mb.basalt", Vector3(31.0, -3.85, -14.705), Vector3(5.8, 0.50, 1.37), true)
	k.call("wall", "mb.basalt", Vector3(34.0, -3.6, -22.0), Vector3(34.0, -3.6, -14.0), 9.6, 0.60, [])
	k.call("wall", "mb.basalt", Vector3(28.0, -3.6, -22.0), Vector3(34.0, -3.6, -22.0), 9.6, 0.60, [])
	k.call("wall", "mb.basalt", Vector3(28.0, -3.6, -22.0), Vector3(28.0, -3.6, -14.0), 6.0, 0.55, [])
	k.call("bx", "mb.basalt.d", Vector3(31.0,  6.08, -18.0), Vector3(6.4, 0.44, 8.4), true)
	k.call("bx", "mb.poche",    Vector3(31.0, -5.61, -18.0), Vector3(6.4, 3.00, 8.4), false)

	# ---- 6. ORGANIC ARCHED-VAULT SMUGGLERS' SEA-CAVE & SMOOTH CURVED-HULL SKIFF (Shot 17 Overhaul!)
	k.call("bx", "mb.basalt.d", Vector3(38.0, -3.85, -9.5125), Vector3(8.0, 0.50, 8.975), true)
	k.call("bx", "mb.basalt.d", Vector3(38.0, -3.85, -0.2825), Vector3(8.0, 0.50, 9.465), true)
	k.call("bx", "mb.poche",    Vector3(38.0, -5.61, -9.5125), Vector3(8.0, 3.00, 8.975), false)
	k.call("bx", "mb.poche",    Vector3(38.0, -5.61, -0.2825), Vector3(8.0, 3.00, 9.465), false)
	k.call("stair_flight", "mb.basalt.d", Vector3(36.20, -3.60, -4.15), Vector3(36.20, 0.0, 4.28), 4.08, 24)
	k.call("bx", "mb.basalt",   Vector3(36.175, -0.25, 15.2), Vector3(4.15, 0.50, 21.8), true)
	k.call("bx", "mb.basalt.d", Vector3(40.11,  -1.78, 0.325), Vector3(3.70, 3.60, 8.95), true)
	k.call("bx", "mb.lake", Vector3(40.1, -2.38, 15.5), Vector3(3.8, 4.06, 21.5), false)
	Parts.smugglers_skiff(k, Vector3(39.8, -0.35, 16.5))

	# 5 ORGANIC CURVED ROCK-CUT CAVERN VAULT ARCHES spanning wall-to-wall across the sea-cave roof (NO straight beams/cubes!)
	for rz_s: float in [8.8, 12.6, 16.4, 20.2, 23.6]:
		k.call("vault_arch", "mb.crag", Vector3(34.35, 0.0, rz_s), Vector3(41.75, 0.0, rz_s), 2.15, 3.68, 0.95, 10)
	# Organic stepped basalt rock crags along the flooded east channel edge (natural tapered rock outcrops!)
	for rk_c: Array in [[9.5, 41.45, 0.85, 2.2], [14.2, 41.35, 1.05, 2.6], [19.0, 41.40, 0.95, 2.4], [23.2, 41.30, 1.15, 2.0]]:
		var rprof: Array[Vector2] = [Vector2(float(rk_c[2]), 0.0), Vector2(float(rk_c[2]) * 0.88, 1.10), Vector2(float(rk_c[2]) * 0.54, float(rk_c[3])), Vector2(0.12, float(rk_c[3]) + 0.5)]
		k.call("lathe_at", "mb.crag", Vector2(float(rk_c[1]), float(rk_c[0])), rprof, 7, -0.45)
	# Clustered natural stalactites descending organically from the arched cavern crown (no ice-cream cones on a straight bar!)
	var stal_pts := [
		[39.8, 9.6, 0.68], [40.5, 10.2, 0.92], [35.4, 13.0, 0.55], [39.2, 14.0, 0.78],
		[40.8, 15.8, 0.95], [35.2, 17.6, 0.62], [39.6, 18.8, 0.84], [40.6, 21.8, 0.96],
	]
	for st: Array in stal_pts:
		var sh: float = float(st[2])
		var st_prof: Array[Vector2] = [Vector2(0.02, 0.0), Vector2(0.07, sh * 0.36), Vector2(0.14, sh * 0.74), Vector2(0.24, sh)]
		k.call("lathe_at", "mb.crag", Vector2(float(st[0]), float(st[1])), st_prof, 6, 3.76 - sh)
	# Stave-curved sulfur barrels with iron hoops, burlap tops & jagged sulfur crystal chunks + tied mooring bollard!
	for cz_s: float in [10.4, 11.7]:
		var bp: Array[Vector2] = [Vector2(0.36, 0.0), Vector2(0.45, 0.46), Vector2(0.36, 0.94)]
		k.call("lathe_at", "mb.plank", Vector2(35.05, cz_s), bp, 12, 0.0)
		k.call("sol_cyl", Vector3(35.05, 0.52, cz_s), 0.48, 1.06)
		k.call("cyl", "mb.iron",   Vector3(35.05, 0.24, cz_s), 0.44, 0.05, 12, false)
		k.call("cyl", "mb.iron",   Vector3(35.05, 0.70, cz_s), 0.44, 0.05, 12, false)
		k.call("cyl", "mb.canvas", Vector3(35.05, 0.96, cz_s), 0.35, 0.05, 10, false)
		var sp_c: Array[Vector2] = [Vector2(0.16, 0.0), Vector2(0.11, 0.14), Vector2(0.02, 0.24)]
		k.call("lathe_at", "mb.sulfur", Vector2(35.08, cz_s), sp_c, 5, 0.96)
	k.call("bx",  "mb.plank",  Vector3(35.10, 0.38, 14.8), Vector3(0.95, 0.76, 1.35), true)
	# Heavy timber mooring bollard with taut braided mooring rope running straight to the skiff's cleat (NO floor pancake!)
	k.call("cyl", "mb.beam",   Vector3(37.90, 0.36, 13.8), 0.18, 0.72, 10, true)
	k.call("cyl", "mb.iron",   Vector3(37.90, 0.64, 13.8), 0.20, 0.06, 10, false)
	k.call("quad", "mb.canvas", Vector3(37.90, 0.56, 13.82), Vector3(37.90, 0.50, 13.82), Vector3(39.42, 0.14, 12.82), Vector3(39.42, 0.20, 12.82), Vector3.UP)
	Parts.hanging_lantern(k, Vector3(37.2, 2.75, 14.5), 3.85, "mb.glow.amber")

	# Sea-cave enclosing rock walls + SOARING 4.80 m WIDE MOONLIT LAKE EREHWON SEA-CAVE BOAT ARCH!
	k.call("wall", "mb.basalt", Vector3(42.0, -3.6, -14.0), Vector3(42.0, -3.6, 26.0), 7.6, 0.65, [])
	k.call("wall", "mb.basalt", Vector3(34.2, -3.6, -14.0), Vector3(42.0, -3.6, -14.0), 7.6, 0.65, [])
	k.call("wall", "mb.crag",   Vector3(34.2,  0.0,  26.0), Vector3(42.0,  0.0,  26.0), 4.0, 0.65, [
		{"u": 4.2, "w": 4.80, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("bx", "mb.basalt",   Vector3(34.22, 2.00, 26.0), Vector3(0.46, 4.10, 0.72), true)
	k.call("bx", "mb.poche",    Vector3(42.0,  0.20, -5.12), Vector3(0.58, 7.50, 0.14), false)
	k.call("bx", "mb.basalt.d", Vector3(38.2,  4.10, -9.5125), Vector3(8.0, 0.50,  8.975), true)
	k.call("bx", "mb.basalt.d", Vector3(38.2,  4.10, 10.4925), Vector3(8.0, 0.50, 31.015), true)
	k.call("bx", "mb.poche",    Vector3(38.2,  4.39, -9.5200), Vector3(7.9, 0.05,  8.900), false)
	k.call("bx", "mb.turf",     Vector3(38.30, 4.64, -9.5125), Vector3(7.90, 0.42,  8.975), false)
	k.call("bx", "mb.turf",     Vector3(38.30, 4.64, 10.4925), Vector3(7.90, 0.42, 31.015), false)

	# ---- 7. TIER-3 VOLCANIC FLUE ORANGE + BACKLIT TURQUOISE EYE + ACIDIC SULFUR + MOONLIT SEA-CAVE (8 lamps!)
	z.call("lamp", Vector3( 0.0,  0.15,  -4.05), Color(0.18, 0.90, 0.92), 4.8, 18.0, false)
	z.call("lamp", Vector3( 1.0, -1.55, -27.20), Color(1.00, 0.50, 0.16), 5.0, 20.0, false)
	z.call("lamp", Vector3(-1.2, -1.80,  -8.80), Color(0.32, 0.86, 0.84), 3.4, 16.0, false)
	z.call("lamp", Vector3(22.0, -1.40,  -6.00), Color(0.84, 0.96, 0.24), 3.6, 16.0, false)
	z.call("lamp", Vector3(31.0, -0.40, -18.00), Color(1.00, 0.56, 0.18), 2.4, 12.0, false)
	z.call("lamp", Vector3(37.2,  2.45,  14.50), Color(1.00, 0.78, 0.34), 5.6, 20.0, false)
	z.call("lamp", Vector3(38.8,  2.35,  24.20), Color(0.56, 0.78, 1.00), 4.6, 19.0, false)   # silver moonlight bounce from Lake Erehwon arch!
	z.call("lamp", Vector3(37.5, -1.40,  -5.00), Color(1.00, 0.52, 0.16), 2.2, 12.0, false)

	# ---- 8. Interactive Prompts (Gadgets #17, #18, #19 + Chest #4)
	z.call("u", "diverter_manifold", Vector3(1.0, -2.1, -29.2), "Turn Geothermal Spring-Head Diverter Manifold Wheels", func() -> void:
		host.call("action_diverter_manifold")
	)
	z.call("u", "underpool_eye", Vector3(0.0, -2.4, -4.05), "Peer Up Through Under-Pool Glass Eye & Inspect Grille", func() -> void:
		host.call("action_underpool_eye")
	)
	z.call("u", "contraband_sluice", Vector3(22.0, -2.2, -2.8), "Pull Contraband Sulfur Sluice Damper & Inspect Casks", func() -> void:
		host.call("action_contraband_sluice")
	)
	z.call("u", "chest_smuggler", Vector3(16.8, -2.8, -11.4), "Open Waxed Contraband Sulfur Cask", func() -> void:
		host.call("open_chest", "chest_smuggler")
	, "store")
