extends RefCounted
## ZONE V: register_monks — OIDONG HISTORY MONKS' REGISTER OF THE VEINS (gz-register-room) & PIGMENT MILL!
## Elevated +0.40 m above Band 1 (h = 5.8 m -> ceiling +6.20 m, 4.00 m solid cliff rock cover below Band 2!):
##   - Wall-to-wall Order-Blue (#2a4f8a) gilt-edged enamel Register of the Veins plaques (0% English — KScript!)
##   - Long-Watch contemplation alcoves & crackle-celadon ink/tea benches (SEATS reg_1..4!)
##   - Object Met Three Times #3: Anomalous Fire-Opal Flawed Moonglass Slab laid quietly beside wet enamel brushes
##   - Edge-Runner Opal-Spoil Pigment Mill vault grinding waste potch into luminous Order-Blue & purple wall washes!

const Parts := preload("res://lightwall_temple/lw_parts.gd")
const KScript := preload("res://krator/kscript_plaques.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Elevated Register & Pigment Mill Floors (y = +0.40 m) + Solid Cliff Poché Underneath
	k.call("bx", "lw.stone",    Vector3(19.0, 0.15, -13.0), Vector3(18.0, 0.50, 10.0), true)
	k.call("bx", "lw.basalt",   Vector3(19.0, 0.15, -21.0), Vector3(18.0, 0.50,  6.0), true)
	k.call("bx", "lw.poche",    Vector3(19.0, -6.66, -16.0), Vector3(18.0, 13.10, 16.0), false)

	# ---- 2. Perimeter & Dividing Walls (West x=+10 owned by Zone IV; Zone V owns South, East, North & z=-18!)
	# South wall z = -8.0 (doorway from Glaziers' Tea Hall at x = +19.0 + 3 smooth steps 0.0 -> +0.4 m!)
	k.call("wall", "lw.whitewash", Vector3(10.0, 0.0, -8.0), Vector3(28.0, 0.0, -8.0), 6.2, 0.62, [
		{"u": 9.0, "w": 2.8, "y": -0.02, "h": 3.52, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(19.0, 0.0, -8.0), 2.8, 3.52, 0.62, true)
	k.call("stair_flight", "lw.stone", Vector3(19.0, 0.00, -6.5), Vector3(19.0, 0.40, -8.02), 2.6, 3)

	# East cliff wall (x = +28.0, z[-24..-8]) & North cliff wall (z = -24.0, x[+10..+28])
	k.call("wall", "lw.cliff",   Vector3(28.0, 0.4, -24.0), Vector3(28.0, 0.4,  -8.0), 5.8, 0.68, [])
	k.call("wall", "lw.cliff.d", Vector3(10.0, 0.4, -24.0), Vector3(28.0, 0.4, -24.0), 5.8, 0.68, [])
	# Archive-to-Pigment-Mill dividing wall (z = -18.0, wide 3.2 m portal at x = +19.0!)
	k.call("wall", "lw.stone.d", Vector3(10.0, 0.4, -18.0), Vector3(28.0, 0.4, -18.0), 5.8, 0.58, [
		{"u": 9.0, "w": 3.2, "y": -0.02, "h": 3.40, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(19.0, 0.4, -18.0), 3.2, 3.40, 0.58, true)

	# Solid Ceiling Slab (y = +6.20 m -> 4.00 m rock overburden under Band 2 Heliograph Lookout!)
	k.call("bx", "lw.walnut", Vector3(19.0, 6.36, -16.0), Vector3(18.6, 0.32, 16.6), true)
	for bz: float in [-10.5, -11.6, -14.8, -16.8, -21.0]:
		k.call("bx", "lw.cedar", Vector3(19.0, 5.96, bz), Vector3(17.2, 0.34, 0.32), false)
		k.call("bx", "lw.gilt",  Vector3(19.0, 5.76, bz), Vector3(17.2, 0.06, 0.36), false)
	# Serene celadon-framed zenith light-well above the central Register desk
	k.call("bx", "lw.celadon",   Vector3(19.0, 6.14, -13.2), Vector3(3.40, 0.12, 2.20), false)
	k.call("bx", "lw.moonglass", Vector3(19.0, 6.06, -13.2), Vector3(2.90, 0.06, 1.72), false)

	# ---- 3. WALL-TO-WALL ORDER-BLUE (#2a4f8a) GILT-EDGED ENAMEL REGISTER OF THE VEINS!
	# Pure Krator KScript Order glyphs + symbolic vein-depth enamel plaques using exact [0..1] QuadMesh (ZERO UV cropping!)
	var mats_ref: RefCounted = z.get("mats")
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var register_titles := [
		["Laitwal Band One", "Potch Seam North"],
		["Laitwal Band Two", "Opal Fault Ridge"],
		["Great Potch Line", "Fifth Treaty Tally"],
		["Sinter Cove Weir", "Deep Vein Watch"],
	]
	# East wall monumental enamel gallery (x = +27.54, 2 tiers x 4 wide gilt-framed Order-blue plaques facing -X!)
	k.call("bx", "lw.order.blue", Vector3(27.56, 1.02, -13.0), Vector3(0.12, 1.24, 9.2), false)
	k.call("bx", "lw.gilt",       Vector3(27.52, 1.66, -13.0), Vector3(0.16, 0.08, 9.3), false)
	for pi in 4:
		var pz := -16.3 + float(pi) * 2.20
		var pair: Array = register_titles[pi]
		Parts.enamel_quad(z, KScript.order_sign_mat(str(pair[0]), str(pair[1]), Color(0.165, 0.310, 0.541)), 1.84, 1.26, Vector3(27.54, 2.75, pz), Vector3(0.0, -PI * 0.5, 0.0), lmask, m_gilt)
		Parts.enamel_quad(z, Parts.glazier_enamel_mat("timetable" if pi % 2 == 0 else "treaty"), 1.62, 1.02, Vector3(27.54, 4.28, pz), Vector3(0.0, -PI * 0.5, 0.0), lmask, m_gilt)
	# North archive wall flanking pigment-mill portal (z = -17.58): twin Order-blue vein registers facing +Z!
	for nx: float in [13.8, 24.2]:
		Parts.enamel_quad(z, KScript.order_sign_mat("Register of Veins", str(nx), Color(0.165, 0.310, 0.541)), 2.72, 1.44, Vector3(nx, 2.75, -17.58), Vector3.ZERO, lmask, m_gilt)

	# ---- 4. OBJECT MET THREE TIMES #3: Central Archivist Desk & Anomalous Fire-Opal Flawed Moonglass Slab!
	k.call("bx", "lw.rug.teal", Vector3(19.0, 0.414, -13.2), Vector3(7.4, 0.020, 5.8), false)
	Parts.desk(k, Vector3(18.8, 0.40, -13.2), 3.60, 1.35, true)
	# Crackle-celadon enamel inkpots, rolled parchment tallies & brass stylus tray on desk!
	for iz: float in [-14.2, -12.2]:
		k.call("cyl", "lw.celadon",    Vector3(18.8, 1.28, iz), 0.11, 0.16, 12, false)
		k.call("cyl", "lw.order.blue", Vector3(18.8, 1.37, iz), 0.08, 0.04, 10, false)
		k.call("bx",  "lw.parch",      Vector3(18.4, 1.26, iz + 0.35), Vector3(0.28, 0.06, 0.42), false)
	# THE FLAWED MOONGLASS SLAB CRACKED AROUND AN ANOMALOUS BRIGHT-FIRE CRYSTAL OPAL!
	k.call("bx",  "lw.moonglass",  Vector3(18.8, 1.24, -13.2), Vector3(0.74, 0.06, 0.96), false)
	k.call("bx",  "lw.order.blue", Vector3(18.8, 1.28, -12.74),Vector3(0.74, 0.02, 0.06), false)
	k.call("cyl", "lw.opal.ember", Vector3(18.8, 1.31, -13.2), 0.16, 0.16, 6, false)
	# Long-Watch Reading Benches snug beside the Archivist Desk (aligned cleanly with SEATS reg_1..4!)
	for sz: float in [-12.2, -14.2]:
		k.call("bx", "lw.walnut",     Vector3(17.1, 0.62, sz), Vector3(0.68, 0.44, 1.18), true)
		k.call("bx", "lw.order.blue", Vector3(17.1, 0.86, sz), Vector3(0.64, 0.07, 1.12), false)
		k.call("bx", "lw.walnut",     Vector3(20.5, 0.62, sz), Vector3(0.68, 0.44, 1.18), true)
		k.call("bx", "lw.order.blue", Vector3(20.5, 0.86, sz), Vector3(0.64, 0.07, 1.12), false)
	Parts.archival_chest(k, Vector3(13.2, 0.40, -16.8), "lw.order.blue", "lw.gilt")

	# ---- 5. EDGE-RUNNER OPAL-SPOIL PIGMENT MILL VAULT (Z[-24..-18])!
	var mill_rig := Parts.edge_runner_pigment_mill(k, z, Vector3(19.0, 0.40, -21.0), lmask)
	z.set_meta("pigment_mill_rig", mill_rig)
	# Carved basalt wall pilasters & wooden drying rack holding Order-blue, celadon & alecap-purple mineral pigment jars!
	for px_m: float in [15.2, 22.8]:
		k.call("bx", "lw.cliff", Vector3(px_m, 3.25, -23.56), Vector3(0.54, 5.65, 0.44), false)
	k.call("bx", "lw.walnut", Vector3(19.0, 1.38, -23.42), Vector3(4.60, 0.12, 0.56), false)
	k.call("bx", "lw.walnut", Vector3(19.0, 2.18, -23.42), Vector3(4.60, 0.12, 0.56), false)
	for ji in 6:
		var jx := 17.15 + float(ji) * 0.74
		var jmat: String = ["lw.order.blue", "lw.celadon", "lw.purple"][ji % 3]
		k.call("cyl", "lw.celadon", Vector3(jx, 1.66, -23.42), 0.16, 0.42, 10, false)
		k.call("cyl", jmat,         Vector3(jx, 1.90, -23.42), 0.13, 0.08, 10, false)
		k.call("cyl", jmat,         Vector3(jx, 2.46, -23.42), 0.15, 0.40, 10, false)
	# Hanging mineral-wash linen test swatches on north wall beside shelf
	k.call("bx", "lw.order.blue", Vector3(13.2, 3.05, -23.58), Vector3(0.92, 1.85, 0.06), false)
	k.call("bx", "lw.purple",     Vector3(24.8, 3.05, -23.58), Vector3(0.92, 1.85, 0.06), false)
	# Stacked celadon pigment vats + open mineral-powder tubs + wooden spoil crate (relocated cleanly out of camera foreground!)
	for vx: float in [24.2, 25.4]:
		k.call("cyl", "lw.celadon",    Vector3(vx, 0.88, -22.2), 0.44, 0.94, 14, true)
		k.call("cyl", "lw.order.blue" if vx < 24.8 else "lw.purple", Vector3(vx, 1.37, -22.2), 0.38, 0.05, 14, false)
	k.call("bx", "lw.oak",   Vector3(24.6, 0.74, -19.3), Vector3(1.46, 0.68, 1.12), true)
	k.call("bx", "lw.potch", Vector3(24.6, 1.12, -19.3), Vector3(1.24, 0.16, 0.90), false)
	# Wooden pigment-powder buckets & scoop bowls around the circular grinding trough!
	for pb: Array in [[16.2, -21.8, "lw.order.blue"], [16.5, -19.8, "lw.purple"], [22.2, -20.0, "lw.celadon"]]:
		k.call("cyl", "lw.oak", Vector3(float(pb[0]), 0.68, float(pb[1])), 0.32, 0.56, 12, false)
		k.call("cyl", str(pb[2]), Vector3(float(pb[0]), 0.98, float(pb[1])), 0.28, 0.06, 12, false)

	# ---- 6. Serene Archive & Warm AMBER Pigment Mill Lighting (3 lamps within Zone V budget!)
	var r_l1: OmniLight3D = z.call("lamp", Vector3(19.0, 4.9, -13.2), Color(0.84, 0.92, 1.00), 4.8, 16.0, true)
	z.call("lights_too", r_l1, ["count_wall_temple", "glaziers_tea_hall"])
	z.call("lamp", Vector3(25.2, 3.8, -13.0), Color(1.00, 0.80, 0.42), 3.6, 12.0, false)
	z.call("lamp", Vector3(19.0, 4.3, -21.0), Color(1.00, 0.62, 0.22), 6.2, 15.0, false)
	Parts.lamp_code_lantern(z, Vector3(19.0, 4.6, -21.0), 6.18, "amber")

	# ---- 7. Interactive Prompts ([E] & [Alt]) — Gadgets #10, #11, #12 + Register Chest!
	z.call("u", "register_veins_wall", Vector3(26.8, 2.2, -13.0), "Read the Order-Blue Enamel Register of the Veins", func() -> void:
		host.call("note", "register_veins_wall")
	)
	z.call("u", "pigment_mill", Vector3(19.0, 1.5, -21.0), "Turn the Edge-Runner Opal-Spoil Pigment Mill", func() -> void:
		host.call("action_turn_pigment_mill")
	)
	z.call("u", "flawed_opal_slab", Vector3(18.8, 1.5, -13.2), "Examine the Anomalous Fire-Opal Flawed Moonglass Slab", func() -> void:
		host.call("action_inspect_flawed_opal")
	)
	z.call("u", "register_enamel_chest", Vector3(13.2, 1.1, -16.8), "Open the Register of the Veins Enamel Tally Box", func() -> void:
		host.call("action_open_register_chest")
	, "loot")
