extends RefCounted
## ZONE VII: potch_vein_gallery — GREAT POTCH VEIN GALLERY (gz-vein-gallery) & RAIL ADIT (gz-adit, -1.80 m)!
## Carved deep beneath >= 6.2 m solid cliff rock overburden:
##   - West 12-riser Green-Lamp Rail Adit Stair (from mirror_silvering_hall) catching the bounced Seeing-Mirror Sunbeam!
##   - East 12-riser Rock-Cut Descent Stair (from timetable_back_passage behind the Timetable Shrine!)
##   - Dressed-salvage steel railway tie-plates flush in polished basalt floor + carved acoustic click-ribs
##   - Raw shimmering Great Potch Line (opal = 235) iridescent veins glittering along both rock walls
##   - Strict 5-Color Lamp Code progression: GREEN way-lamps -> Bioluminescent GLOW-CAP (#4ce296) lanterns!
##   - Interactive Lamp-Code Five-Color Junction Rack [E] (switches gallery signal color live!)

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Subterranean Basalt Gallery Floors (y = -1.80 m, split cleanly at x = 0.0 for N-S section cut!)
	# vein_gallery_main X[-24..+14], Z[-40..-30]
	k.call("bx", "lw.basalt.d", Vector3(-12.0, -2.05, -35.0), Vector3(24.0, 0.50, 10.0), true)
	k.call("bx", "lw.basalt.d", Vector3(  7.0, -2.05, -35.0), Vector3(14.0, 0.50, 10.0), true)
	# Solid bedrock poché under Gallery (-13.21 .. -2.31 m, flush split at x = 0.0!)
	k.call("bx", "lw.poche", Vector3(-12.00, -7.76, -35.0), Vector3(24.00, 10.90, 10.0), false)
	k.call("bx", "lw.poche", Vector3(  7.00, -7.76, -35.0), Vector3(14.00, 10.90, 10.0), false)

	# Dressed-salvage pre-Cataclysm timber sleepers & steel rail tie-plates inlaid cleanly along the gallery axis!
	for rx: float in [-21.0, -18.0, -15.0, -12.0, -9.0, -6.0, -3.0, 0.0, 3.0, 6.0, 9.0, 12.0]:
		k.call("bx", "lw.oak",        Vector3(rx, -1.785, -35.0), Vector3(0.28, 0.035, 2.05), false)
		k.call("bx", "lw.rail.steel", Vector3(rx, -1.762, -35.82), Vector3(0.32, 0.020, 0.16), false)
		k.call("bx", "lw.rail.steel", Vector3(rx, -1.762, -34.18), Vector3(0.32, 0.020, 0.16), false)
	# Twin parallel dressed-salvage guide rails embedded neatly on both sides of tie-plates
	k.call("bx", "lw.rail.steel", Vector3(-12.0, -1.750, -35.82), Vector3(23.6, 0.05, 0.09), false)
	k.call("bx", "lw.rail.steel", Vector3(  7.0, -1.750, -35.82), Vector3(13.6, 0.05, 0.09), false)
	k.call("bx", "lw.rail.steel", Vector3(-12.0, -1.750, -34.18), Vector3(23.6, 0.05, 0.09), false)
	k.call("bx", "lw.rail.steel", Vector3(  7.0, -1.750, -34.18), Vector3(13.6, 0.05, 0.09), false)

	# ---- 2. Vein Gallery Perimeter Rock Walls (h = 4.60 m -> ceiling +2.80 m!)
	# South wall z = -30.0 (portals at x = -19.0 from adit_west_stair & x = +6.0 from adit_east_stair!)
	k.call("wall", "lw.cliff.d", Vector3(-24.0, -1.8, -30.0), Vector3(14.0, -1.8, -30.0), 4.6, 0.70, [
		{"u":  5.0, "w": 3.4, "y": -0.02, "h": 3.25, "orders": 1, "head": "point"},
		{"u": 30.0, "w": 2.6, "y": -0.02, "h": 3.05, "orders": 1, "head": "flat"},
	])
	# North wall z = -40.0 (twin portals at x = -7.0 & x = -1.0 into dark_adit_stair!)
	k.call("wall", "lw.cliff.d", Vector3(-24.0, -1.8, -40.0), Vector3(14.0, -1.8, -40.0), 4.6, 0.70, [
		{"u": 17.0, "w": 2.4, "y": -0.02, "h": 2.85, "orders": 1, "head": "flat"},
		{"u": 23.0, "w": 2.4, "y": -0.02, "h": 2.85, "orders": 1, "head": "flat"},
	])
	k.call("wall", "lw.cliff.d", Vector3(-24.0, -1.8, -40.0), Vector3(-24.0, -1.8, -30.0), 4.6, 0.70, [])
	k.call("wall", "lw.cliff.d", Vector3( 14.0, -1.8, -40.0), Vector3( 14.0, -1.8, -30.0), 4.6, 0.70, [])
	# Section-cut poché plugs right behind x = -0.08 in south/north gallery walls!
	k.call("bx", "lw.poche", Vector3(-0.08, 0.50, -30.0), Vector3(0.14, 4.50, 0.48), false)
	k.call("bx", "lw.poche", Vector3(-0.08, 0.50, -40.0), Vector3(0.14, 4.50, 0.48), false)

	# Solid Rock Ceiling & Massive Opal-Cliff Overburden Mass above vein_gallery_main (flush split at x = 0.0!)
	k.call("bx", "lw.cliff.d", Vector3(-12.0, 2.95, -35.0), Vector3(24.6, 0.30, 10.6), true)
	k.call("bx", "lw.cliff.d", Vector3(  7.0, 2.95, -35.0), Vector3(14.6, 0.30, 10.6), true)
	k.call("bx", "lw.poche",   Vector3(-12.00, 11.60, -35.0), Vector3(24.00, 16.90, 10.0), false)
	k.call("bx", "lw.poche",   Vector3(  7.00, 11.60, -35.0), Vector3(14.00, 16.90, 10.0), false)

	# Carved Acoustic Click-Ribs & Organic Fractured Opal-Vein Rock Niches (ZERO sterile white fluorescent wall bars!)
	for rx_rib: float in [-21.0, -15.0, -10.5, -4.0, 2.5, 9.5]:
		k.call("bx", "lw.cliff",    Vector3(rx_rib, 0.50, -30.68), Vector3(0.72, 4.52, 0.72), true)
		k.call("bx", "lw.cliff",    Vector3(rx_rib, 0.50, -39.32), Vector3(0.72, 4.52, 0.72), true)
		k.call("bx", "lw.cliff",    Vector3(rx_rib, 2.56, -35.00), Vector3(0.64, 0.48, 8.60), false)
		# Haunch corbels giving the carved basalt tunnel a monumental ribbed subterranean arch!
		k.call("bx", "lw.cliff.d",  Vector3(rx_rib, 2.02, -31.28), Vector3(0.58, 0.68, 0.58), false)
		k.call("bx", "lw.cliff.d",  Vector3(rx_rib, 2.02, -38.72), Vector3(0.58, 0.68, 0.58), false)
	# Organic craggy Great Potch Line opal exposures at West & East gallery faces (NO flat white drywall panels!)
	var mats_ref: RefCounted = z.get("mats")
	var m_cl: Material = mats_ref.call("mat", "lw.cliff") as Material
	var m_op: Material = mats_ref.call("mat", "lw.opal.seam") as Material
	var m_fi: Material = mats_ref.call("mat", "lw.opal.fire") as Material
	for end_x: float in [-23.4, 13.4]:
		var sgn := 1.0 if end_x < 0.0 else -1.0
		for ri_e in 4:
			var ez := -37.2 + float(ri_e) * 1.45
			var crg := MeshInstance3D.new()
			var cbm := BoxMesh.new(); cbm.size = Vector3(0.85, 2.40 + float(ri_e % 2) * 0.75, 1.35)
			crg.mesh = cbm; crg.position = Vector3(end_x + sgn * 0.20, -0.35 + float(ri_e % 2) * 0.28, ez)
			crg.rotation = Vector3(0.12 * float(ri_e - 1), 0.14 * sgn, 0.08 * sgn)
			crg.material_override = m_cl; crg.layers = lmask; z.add_child(crg)
		# Natural angled iridescent potch & ember-opal crystal seams glinting from within the dark rock crags!
		for vi in 3:
			var vm := MeshInstance3D.new()
			var vbm := CylinderMesh.new(); vbm.top_radius = 0.04; vbm.bottom_radius = 0.14; vbm.height = 1.45; vbm.radial_segments = 5
			vm.mesh = vbm; vm.position = Vector3(end_x + sgn * 0.56, -0.10 + float(vi) * 0.45, -36.2 + float(vi) * 1.25)
			vm.rotation = Vector3(0.32, 0.15 * float(vi), 0.42 * sgn)
			vm.material_override = m_fi if vi == 1 else m_op; vm.layers = lmask
			vm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.add_child(vm)

	# SIX SCULPTED BIOLUMINESCENT EMERALD-TEAL GLOW-CAP MUSHROOM CLUSTERS thriving along damp gallery ledges!
	for gc: Array in [
		[Vector3(-18.2, -1.80, -30.92), 1.05],
		[Vector3(-11.8, -1.80, -39.02), 1.18],
		[Vector3( -6.4, -1.80, -30.92), 0.96],
		[Vector3(  0.6, -1.80, -39.02), 1.12],
		[Vector3(  5.8, -1.80, -30.92), 1.00],
		[Vector3(-22.2, -1.80, -37.20), 1.25],
	]:
		Parts.glowcap_cluster(z, gc[0] as Vector3, lmask, float(gc[1]))

	# LOADED TIMBER & IRON MINE ORE CART sitting squarely on the twin steel rails (adds strong industrial storytelling!)
	var cart_x := -12.6
	k.call("bx", "lw.oak",        Vector3(cart_x, -1.16, -35.0), Vector3(1.85, 0.72, 1.38), true)
	k.call("bx", "lw.rail.steel", Vector3(cart_x, -0.78, -35.0), Vector3(1.94, 0.08, 1.46), false)
	k.call("bx", "lw.rail.steel", Vector3(cart_x, -1.56, -35.0), Vector3(1.62, 0.14, 1.52), false)
	for wx_c: float in [-0.58, 0.58]:
		for wz_c: float in [-0.80, 0.80]:
			k.call("bx", "lw.iron", Vector3(cart_x + wx_c, -1.62, -35.0 + wz_c), Vector3(0.32, 0.32, 0.10), false)
	k.call("bx", "lw.potch",      Vector3(cart_x - 0.25, -0.72, -35.0), Vector3(0.82, 0.36, 0.94), false)
	k.call("bx", "lw.opal.ember", Vector3(cart_x + 0.36, -0.74, -34.86), Vector3(0.46, 0.28, 0.52), false)
	k.call("bx", "lw.oak",        Vector3(-12.8, -1.42, -38.4), Vector3(1.50, 0.74, 0.96), true)
	k.call("bx", "lw.potch",      Vector3(-12.8, -0.94, -38.4), Vector3(0.95, 0.32, 0.64), false)

	# ---- 3. West Green-Lamp Rail Adit Stair (adit_west_stair: X[-24..-14], Z[-30..-22], 0.0 -> -1.80 m!)
	k.call("bx", "lw.basalt.d", Vector3(-19.0, -2.05, -26.0), Vector3(10.0, 0.50, 8.0), true)
	k.call("bx", "lw.poche",    Vector3(-19.0, -7.76, -26.0), Vector3(10.0, 10.90, 8.0), false)
	k.call("wall", "lw.cliff.d", Vector3(-24.0, -1.8, -30.0), Vector3(-24.0, -1.8, -22.0), 5.8, 0.65, [])
	k.call("wall", "lw.cliff.d", Vector3(-14.0, -1.8, -30.0), Vector3(-14.0, -1.8, -22.0), 5.8, 0.65, [])
	k.call("bx", "lw.cliff.d",   Vector3(-19.0,  4.15, -26.0), Vector3(10.6, 0.30, 8.6), true)
	# Upper landing (-22..-24.1 at y=0.0) + 12-riser flight (15.0 cm rise, 30.0 cm tread) down to -1.80 m!
	k.call("bx", "lw.basalt", Vector3(-19.0, -0.25, -23.05), Vector3(9.4, 0.50, 2.1), true)
	k.call("bx", "lw.cliff",  Vector3(-19.0, -1.15, -23.05), Vector3(9.3, 1.30, 2.0), true)
	k.call("stair_flight", "lw.basalt", Vector3(-19.0, 0.00, -24.1), Vector3(-19.0, -1.82, -27.7), 3.6, 12)
	# Side curbs flanking stair so zero drops off sides of upper landing!
	k.call("bx", "lw.cliff", Vector3(-22.4, -0.75, -26.0), Vector3(3.0, 2.10, 4.2), true)
	k.call("bx", "lw.cliff", Vector3(-15.6, -0.75, -26.0), Vector3(3.0, 2.10, 4.2), true)

	# ---- 4. East Timetable-to-Vein Descent Stair (adit_east_stair: X[+2..+10], Z[-30..-26], 0.0 -> -1.80 m!)
	k.call("bx", "lw.basalt.d", Vector3(6.0, -2.05, -28.0), Vector3(8.0, 0.50, 4.0), true)
	k.call("bx", "lw.poche",    Vector3(6.0, -7.76, -28.0), Vector3(8.0, 10.90, 4.0), false)
	k.call("wall", "lw.cliff.d", Vector3( 2.0, -1.8, -30.0), Vector3( 2.0, -1.8, -26.0), 5.8, 0.65, [])
	k.call("wall", "lw.cliff.d", Vector3(10.0, -1.8, -30.0), Vector3(10.0, -1.8, -26.0), 5.8, 0.65, [])
	k.call("bx", "lw.cliff.d",   Vector3( 6.0,  4.15, -28.0), Vector3(8.6, 0.30, 4.6), true)
	k.call("stair_flight", "lw.basalt", Vector3(6.0, 0.00, -25.96), Vector3(6.0, -1.82, -29.88), 2.8, 12)
	k.call("bx", "lw.cliff", Vector3(3.4, -0.75, -28.0), Vector3(2.2, 2.10, 3.6), true)
	k.call("bx", "lw.cliff", Vector3(8.6, -0.75, -28.0), Vector3(2.2, 2.10, 3.6), true)

	# ---- 5. FIVE-COLOR LAMP CODE JUNCTION RACK (Central Junction x = -4.0, z = -30.62)!
	# Displays all 5 sacred Lamp-Code lanterns side-by-side on a dressed-salvage bronze crossbar (2.0 m headroom!)
	k.call("bx", "lw.bronze.d", Vector3(-4.0, 0.22, -30.62), Vector3(3.60, 0.14, 0.20), false)
	for px_r: float in [-5.65, -2.35]:
		k.call("bx", "lw.bronze.d", Vector3(px_r, -0.78, -30.62), Vector3(0.18, 2.00, 0.18), true)
	var codes := ["red", "green", "amber", "glowcap", "white_hooded"]
	for ci in 5:
		Parts.lamp_code_lantern(z, Vector3(-5.2 + float(ci) * 0.60, -0.18, -30.62), 0.16, codes[ci])

	# ---- 6. 5-COLOR PROGRESSION LIGHTING: GREEN Way-Lamps -> Bioluminescent GLOW-CAP (#4ce296) Lanterns (3 lamps!)
	var green_l: OmniLight3D = z.call("lamp", Vector3(-19.0, 1.9, -29.5), Color(0.24, 0.92, 0.44), 5.2, 18.0, false)
	var glow_l1: OmniLight3D = z.call("lamp", Vector3( -5.0, 1.6, -35.0), Color(0.26, 0.94, 0.62), 5.6, 19.0, true)
	var glow_l2: OmniLight3D = z.call("lamp", Vector3(  6.5, 1.6, -34.2), Color(0.26, 0.94, 0.62), 4.8, 17.0, false)
	z.call("lights_too", glow_l1, ["dark_adit_face"])
	z.call("lights_too", green_l, ["moonglass_glassworks"])
	Parts.lamp_code_lantern(z, Vector3(-19.0, 2.2, -28.6), 3.98, "green")
	Parts.lamp_code_lantern(z, Vector3(  6.0, 2.2, -28.8), 3.98, "green")
	Parts.lamp_code_lantern(z, Vector3(-10.5, 1.85, -35.0), 2.78, "glowcap")
	Parts.lamp_code_lantern(z, Vector3( -4.0, 1.85, -38.6), 2.78, "glowcap")
	Parts.lamp_code_lantern(z, Vector3(  6.5, 1.85, -35.0), 2.78, "glowcap")

	# Soft additive bounced sunlight pool on floor when Cross-Zone Link #3 Seeing-Mirror tilts! (Zero stark white circle!)
	var pool_m := MeshInstance3D.new()
	var pcm := CylinderMesh.new(); pcm.top_radius = 1.95; pcm.bottom_radius = 1.95; pcm.height = 0.02; pcm.radial_segments = 18
	pool_m.mesh = pcm
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.76, 0.90, 1.00, 0.24)
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pool_m.material_override = pmat
	pool_m.position = Vector3(-19.0, -1.78, -33.2)
	pool_m.layers = lmask
	pool_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool_m.visible = false
	z.add_child(pool_m)

	z.set_meta("vein_rig", {
		"green_light": green_l,
		"glow_lights": [glow_l1, glow_l2],
		"mirror_pool": pool_m,
	})

	# ---- 7. Interactive Prompts ([E] & [Alt]) — Gadget #18 + Potch Vein Seam!
	z.call("u", "lamp_code_rack", Vector3(-4.0, -0.55, -31.1), "Switch the Five-Color Lamp Code Junction Rack", func() -> void:
		host.call("action_cycle_lamp_code")
	)
	z.call("u", "potch_vein_seam", Vector3(-22.5, -0.35, -35.0), "Inspect the Raw Great Potch Line Opal Seam", func() -> void:
		host.call("note", "potch_vein_seam")
	)
