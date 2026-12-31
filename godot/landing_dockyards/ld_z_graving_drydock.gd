extends RefCounted
## ZONE VI: graving_drydock — Sunk Stepped-Masonry Graving Drydock (-1.80 m floor / +2.40 m cope rims),
## Watertight Timber-and-Iron Caisson Sluice Gate, Propped 18 m Xanadui Lake Cargo Barge under repair
## (with exposed curved ribs, stripped garboard strakes & timber bilge-shores!),
## Drydock Sluice & Capstan Bilge-Pump (Cross-Zone Link #3 -> drains Pump-Cellar sump & uncovers
## Smashed Gihon Fifth Coffer #3 + grants event.landing_drydock_assist!),
## and Twin Symmetrical 28-Riser Stone Altar-Stairs descending smoothly from +2.40 m to -1.80 m!
## Split cleanly across BOTH x = -29.0 (N-S Cut B) AND z = -2.0 (E-W Cut A) for razor-clean sections!

const Parts := preload("res://landing_dockyards/ld_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var mats: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))

	# ---- 1. Sunken -1.80 m Drydock Basin Floor (x[-38..-20], z[-10..+14], split in 4 quadrants across x=-29 & z=-2!)
	k.call("bx", "ld.basalt.wet", Vector3(-33.5, -2.05, -6.0), Vector3(9.0, 0.50,  8.0), true)
	k.call("bx", "ld.basalt.wet", Vector3(-24.5, -2.05, -6.0), Vector3(9.0, 0.50,  8.0), true)
	k.call("bx", "ld.basalt.wet", Vector3(-33.5, -2.05,  6.0), Vector3(9.0, 0.50, 16.0), true)
	k.call("bx", "ld.basalt.wet", Vector3(-24.5, -2.05,  6.0), Vector3(9.0, 0.50, 16.0), true)
	# Solid bedrock poché foundation underneath Drydock Basin & South Stair Bay (y = -4.80..-2.32 m)
	k.call("bx", "ld.poche", Vector3(-33.5, -3.56,  4.0), Vector3(8.92, 2.48, 27.90), false)
	k.call("bx", "ld.poche", Vector3(-24.5, -3.56,  4.0), Vector3(8.92, 2.48, 27.90), false)

	# ---- 2. East & West Stone Cope Rims (y = +2.40 m, split at z = -2.0 for E-W Cut A!)
	# East Rim (x[-20..-14], z[-10..14], solid basalt pier foundation underneath!)
	k.call("bx", "ld.flag",  Vector3(-17.0,  2.15, -6.0), Vector3(6.0, 0.50,  8.0), true)
	k.call("bx", "ld.flag",  Vector3(-17.0,  2.15,  6.0), Vector3(6.0, 0.50, 16.0), true)
	k.call("bx", "ld.poche", Vector3(-17.0, -1.35, -6.0), Vector3(5.90, 6.46,  7.90), false)
	k.call("bx", "ld.poche", Vector3(-17.0, -1.35,  6.0), Vector3(5.90, 6.46, 15.90), false)
	# West Rim (x[-44..-38], z[-10..14], y = +2.40 m; north z[-10..-2] solid poché, south z[-2..+14] exact 0.55 m slab over Pump-Cellar!)
	k.call("bx", "ld.flag",  Vector3(-41.0,  2.125, -6.0), Vector3(6.0, 0.55,  8.0), true)
	k.call("bx", "ld.flag",  Vector3(-41.0,  2.125,  6.0), Vector3(6.0, 0.55, 16.0), true)
	k.call("bx", "ld.poche", Vector3(-41.0, -1.35,  -6.0), Vector3(5.90, 6.46,  7.90), false)
	# Outer harbor retaining walls along x = -44.0, z = -10.0, and East/West Rim safety parapets (keeps WalkAudit leak-free!)
	k.call("bx", "ld.basalt.d", Vector3(-43.78, 2.86,  2.0), Vector3(0.44, 0.92, 24.0), true)
	k.call("bx", "ld.basalt.d", Vector3(-41.00, 2.86, -9.78), Vector3(5.60, 0.92, 0.44), true)
	k.call("bx", "ld.basalt.d", Vector3(-17.00, 2.86, -9.78), Vector3(5.60, 0.92, 0.44), true)
	# Carved stone safety coping along the inner edges of East & West Rims overlooking the -1.80 m drydock drop!
	k.call("bx", "ld.lime.d",   Vector3(-20.22, 2.84,  2.0), Vector3(0.44, 0.88, 24.0), true)
	k.call("bx", "ld.lime.d",   Vector3(-37.78, 2.84,  2.0), Vector3(0.44, 0.88, 24.0), true)
	# East Basin retaining wall & stepped naval masonry altar-ledges (-1.80 -> +2.36 m, tucked 4 cm under cope slab!)
	k.call("wall", "ld.basalt", Vector3(-20.0, -1.8, -10.0), Vector3(-20.0, -1.8, 14.0), 4.16, 0.60, [])
	k.call("bx", "ld.basalt.d", Vector3(-20.52, -1.25,  2.0), Vector3(0.54, 1.10, 23.2), true)
	k.call("bx", "ld.basalt.d", Vector3(-20.38,  0.10,  2.0), Vector3(0.32, 1.60, 23.2), true)
	# West Basin retaining wall with vaulted Sump Archway into Pump-Cellar at z = +6.0!
	k.call("wall", "ld.basalt", Vector3(-38.0, -1.8, -10.0), Vector3(-38.0, -1.8, 14.0), 4.16, 0.64, [
		{"u": 16.0, "w": 2.6, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},  # Entry to drydock_pump_cellar (z=+6.0)!
	])
	k.call("bx", "ld.basalt.d", Vector3(-37.48, -1.25, -2.8), Vector3(0.54, 1.10, 13.6), true)
	k.call("bx", "ld.basalt.d", Vector3(-37.48, -1.25, 11.2), Vector3(0.54, 1.10,  5.2), true)
	# Brass Monsoon High-Water Gauge bolted on East Drydock Masonry Face (pure numeric marks!)
	k.call("bx", "ld.bronze.d", Vector3(-20.36, 0.45, -3.5), Vector3(0.08, 4.10, 0.44), false)
	Parts.num_plaque(z, Vector3(-20.42, -1.30, -3.5), Vector3(0, -90, 0), "-1.8", lmask, Color(0.70, 0.94, 0.98), 0.74)
	Parts.num_plaque(z, Vector3(-20.42,  0.00, -3.5), Vector3(0, -90, 0), "0.0",  lmask, Color(0.92, 0.96, 0.98), 0.74)
	Parts.num_plaque(z, Vector3(-20.42,  1.80, -3.5), Vector3(0, -90, 0), "+1.8", lmask, Color(1.00, 0.78, 0.34), 0.74)

	# ---- 3. WATERTIGHT TIMBER-AND-IRON CAISSON SLUICE GATE holding back Lake Qiblai (z = -9.65, x[-38..-20])!
	# Split cleanly at x = -29.0 for N-S Cut B!
	k.call("bx", "ld.tarwood", Vector3(-33.5,  0.35, -9.65), Vector3(9.0, 4.30, 0.74), true)
	k.call("bx", "ld.tarwood", Vector3(-24.5,  0.35, -9.65), Vector3(9.0, 4.30, 0.74), true)
	for gy: float in [-1.1, 0.0, 1.1, 2.2]:
		k.call("bx", "ld.iron", Vector3(-33.5, gy, -9.24), Vector3(8.8, 0.16, 0.14), false)
		k.call("bx", "ld.iron", Vector3(-24.5, gy, -9.24), Vector3(8.8, 0.16, 0.14), false)
	for gx: float in [-35.2, -31.8, -26.2, -22.8]:
		k.call("bx", "ld.timbar", Vector3(gx, 0.35, -9.22), Vector3(0.32, 4.25, 0.24), false)
	k.call("bx", "ld.teak", Vector3(-33.5, 2.54, -9.65), Vector3(9.0, 0.16, 1.05), false)   # Caisson top catwalk beam
	k.call("bx", "ld.teak", Vector3(-24.5, 2.54, -9.65), Vector3(9.0, 0.16, 1.05), false)
	# Twin brass sluice-valve handwheels mounted on the Caisson Gate
	for vx: float in [-32.5, -25.5]:
		k.call("cyl", "ld.brass", Vector3(vx, 2.86, -9.45), 0.34, 0.08, 12, false)
		k.call("cyl", "ld.iron",  Vector3(vx, 2.66, -9.45), 0.05, 0.38,  8, false)

	# ---- 4. HERO CENTERPIECE: FULL-SCALE 18 m XANADUI LAKE CARGO BARGE HULL PROPPED ON TIMBER SHORES (-1.80 m)!
	Parts.xanadu_barge(z, mats, Vector3(-29.0, -1.80, 1.4), lmask, 0.0, true, 17.6)
	# Invisible physics hull collider inside keel-block core -> reveals true oak keel-blocks & diagonal bilge-shores cleanly!
	k.call("sol_box", Vector3(-29.0, -0.35, 1.4), Vector3(3.40, 2.50, 14.2))
	# Real rippling shader drainage gutter running south along the drydock basin floor!
	Parts.water_sheet(z, Vector3(-29.0, -1.785, 2.0), Vector2(0.72, 21.6), lmask, Vector3(0.012, 0.056, 0.068), false, 0.92, 0.05)

	# ---- 5. TWIN SYMMETRICAL 28-RISER STONE ALTAR-STAIRS (drydock_south_stair_bay: x[-38..-20], z[14..18], +2.4 -> -1.8 m!)
	k.call("bx", "ld.basalt.wet", Vector3(-33.5, -2.05, 16.0), Vector3(9.0, 0.50, 4.0), true)
	k.call("bx", "ld.basalt.wet", Vector3(-24.5, -2.05, 16.0), Vector3(9.0, 0.50, 4.0), true)
	k.call("bx", "ld.lime.d",     Vector3(-29.0,  2.15, 17.0), Vector3(3.40, 0.50, 2.20), true)
	k.call("bx", "ld.basalt.d",   Vector3(-29.0,  0.05, 17.0), Vector3(3.20, 3.70, 2.00), true)
	# West symmetrical 28-riser altar-stair (+2.40 -> +0.30 -> -1.80 m, 15.0 cm risers, 30.0 cm treads!)
	k.call("stair_flight", "ld.basalt", Vector3(-30.5,  2.40, 17.0), Vector3(-34.7,  0.30, 17.0), 1.85, 14)
	k.call("bx", "ld.basalt.d", Vector3(-36.2,  0.05, 16.0), Vector3(3.10, 0.50, 3.80), true)
	k.call("bx", "ld.basalt.d", Vector3(-36.2, -1.00, 16.0), Vector3(2.90, 1.60, 3.60), true)
	k.call("stair_flight", "ld.basalt.wet", Vector3(-34.7,  0.30, 15.0), Vector3(-30.5, -1.80, 15.0), 1.85, 14)
	# East symmetrical 28-riser altar-stair (+2.40 -> +0.30 -> -1.80 m!)
	k.call("stair_flight", "ld.basalt", Vector3(-27.5,  2.40, 17.0), Vector3(-23.3,  0.30, 17.0), 1.85, 14)
	k.call("bx", "ld.basalt.d", Vector3(-21.8,  0.05, 16.0), Vector3(3.10, 0.50, 3.80), true)
	k.call("bx", "ld.basalt.d", Vector3(-21.8, -1.00, 16.0), Vector3(2.90, 1.60, 3.60), true)
	k.call("stair_flight", "ld.basalt.wet", Vector3(-23.3,  0.30, 15.0), Vector3(-27.5, -1.80, 15.0), 1.85, 14)
	# Forged-iron stanchions & angled timber safety handrails framing both 28-riser Drydock altar-stairs!
	var m_iron: Material = mats.call("mat", "ld.iron")
	var m_oak: Material = mats.call("mat", "ld.oak")
	for side: float in [-1.0, 1.0]:
		var x_a := -29.0 + side * 1.50
		var x_b := -29.0 + side * 5.70
		var slope_ang := atan2(-2.10, 4.20)
		Parts._mi_box(z, m_oak, Vector3((x_a + x_b) * 0.5, 2.25, 16.08), Vector3(4.70, 0.08, 0.10), lmask, Vector3(0, 0, side * slope_ang), false)
		Parts._mi_box(z, m_oak, Vector3((x_a + x_b) * 0.5, 0.15, 14.12), Vector3(4.70, 0.08, 0.10), lmask, Vector3(0, 0, -side * slope_ang), false)
		for ti in 3:
			var ft := float(ti) / 2.0
			Parts._mi_cyl(z, m_iron, Vector3(lerpf(x_a, x_b, ft), lerpf(2.85, 0.75, ft), 16.08), 0.035, 0.035, 0.90, lmask, Vector3.ZERO, 6, false)
			Parts._mi_cyl(z, m_iron, Vector3(lerpf(x_b, x_a, ft), lerpf(0.75, -1.35, ft), 14.12), 0.035, 0.035, 0.90, lmask, Vector3.ZERO, 6, false)
	# Solid masonry cheek walls flanking the stair bay (x=-38.0 & x=-20.0, z[14..18]) so zero drop off rims!
	k.call("wall", "ld.basalt", Vector3(-38.0, -1.8, 14.0), Vector3(-38.0, -1.8, 18.0), 4.6, 0.58, [])
	k.call("wall", "ld.basalt", Vector3(-20.0, -1.8, 14.0), Vector3(-20.0, -1.8, 18.0), 4.6, 0.58, [])

	# ---- 6. UNDER-RIM BILGE PUMP-CELLAR & HIDDEN SUMP (x[-44..-38], z[-2..+14], y = -1.80 m, h = 3.65 m -> top +1.85 m!)
	k.call("bx", "ld.basalt.wet", Vector3(-41.0, -2.05, 6.0), Vector3(6.0, 0.50, 16.0), true)
	k.call("bx", "ld.poche",      Vector3(-41.0, -3.56, 6.0), Vector3(5.90, 2.48, 15.90), false)
	k.call("wall", "ld.basalt", Vector3(-44.0, -1.8, -2.0), Vector3(-44.0, -1.8, 14.0), 3.65, 0.64, [])
	k.call("wall", "ld.basalt", Vector3(-44.0, -1.8, -2.0), Vector3(-38.0, -1.8, -2.0), 3.65, 0.64, [])
	k.call("wall", "ld.basalt", Vector3(-44.0, -1.8, 14.0), Vector3(-38.0, -1.8, 14.0), 3.65, 0.64, [])
	# Vertical copper bilge-pump suction riser plunging straight down from West Rim Capstan Pump overhead!
	k.call("cyl", "ld.copper", Vector3(-41.6, 0.05, 1.4), 0.24, 3.62, 12, true)
	k.call("cyl", "ld.brass",  Vector3(-41.6, -0.45, 1.4), 0.30, 0.14, 12, false)
	# Stacked Timbar teak planks leaned aside against back west wall (leaving clear sightline straight from archway to Smashed Coffer #3!)
	k.call("bx", "ld.pine", Vector3(-43.1, -1.25, 4.4), Vector3(0.45, 1.08, 2.20), true)
	k.call("bx", "ld.teak", Vector3(-43.1, -1.25, 9.2), Vector3(0.85, 1.05, 3.40), true)
	# ONE OBJECT MET THREE TIMES (#3): Smashed Gihon Fifth Coffer with open lid, opals/gold, snapped hasp & bold chalk 3-claw talisman!
	var coffer3 := Parts.bullion_coffer(z, mats, Vector3(-40.8, -1.78, 2.8), lmask, 0.56, true)
	# Shaded glossy bilge sump water sheet (drops to -1.792 m dark wet-floor puddle around Coffer #3 when Capstan Pump runs!)
	var sump_w := Parts.dark_water_sheet(z, Vector3(-41.0, -1.32, 2.6), Vector2(4.40, 6.40), lmask, Color(0.025, 0.065, 0.080, 0.78))
	sump_w.name = "DrydockSumpWater"

	# ---- 7. HERO GADGET #13 (CROSS-ZONE LINK #3): Capstan Bilge-Pump on West Rim (-41.0, 2.40, 2.0)!
	var pump_rig := Parts.drydock_capstan_pump(k, z, Vector3(-41.0, 2.40, 2.0), lmask)
	pump_rig["sump_water"] = sump_w
	z.set_meta("drydock_pump_rig", pump_rig)
	Parts.pier_bollard(k, Vector3(-16.8, 2.40, -7.8))
	Parts.pier_bollard(k, Vector3(-41.2, 2.40, -7.8))
	Parts.pier_lantern_post(k, Vector3(-16.0, 2.40,  2.0), "ld.glow.fire")
	Parts.hanging_lamp(z, Vector3(-40.6, 1.25, 5.4), 1.84, "ld.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(-40.8, 1.25, 2.4), 1.84, "ld.glow.fire", "iron")

	# ---- 8. Drydock & Pump-Cellar Lighting (2 OmniLight3D within budget!)
	z.call("lamp", Vector3(-40.4,  0.90, 3.2), Color(1.00, 0.72, 0.30), 8.2, 19.0, true)   # Warm Pump-Cellar sump lantern highlighting Coffer #3!
	z.call("lamp", Vector3(-25.0,  2.80, 2.0), Color(1.00, 0.74, 0.36), 4.6, 22.0, false)  # Starboard hull-work flood!

	# ---- 9. Interactive Prompts ([E] & [Alt])
	z.call("u", "drydock_pump", Vector3(-41.0, 3.6, 2.0), "Crank the Drydock Sluice & Capstan Bilge-Pump", func() -> void:
		host.call("action_pump_drydock")
	, "use", {"shapes": [pump_rig["capstan"]]})
	z.call("u", "barge_hull", Vector3(-24.2, -0.5, 1.4), "Caulk the Propped Barge Garboard Strake Seam", func() -> void:
		host.call("action_caulk_barge_hull")
	)
	z.call("u", "sump_coffer", Vector3(-40.8, -1.1, 2.8), "Examine the Smashed Fifth Coffer in the Sump", func() -> void:
		host.call("action_inspect_sump_coffer")
	, "use", {"shapes": [coffer3]})
