extends RefCounted
## ZONE VI: shrine_rudder_deck (MOVING VESSEL!) — POLE-WARDENS' STERN STEERING CAPSTAN,
## HELM-PIN (prop:shrine_helm_pin, ROLE-GATED!), DEPARTURE BELL, TWIN SUBMERGED WAVE-WHEELS,
## ELEVATED REED WIND-ORGAN CHOIR LOFT (+4.30 m) & +12.8 m WAVE-WHEEL LANTERN SPIRE!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var dy := SrPlan.DECK_Y       # +1.50 m stern deck
	var ly := SrPlan.LOFT_Y       # +4.30 m wind-organ choir loft

	# ---- 1. Solid 0.25 m Stern Cedar Deck Slab (z: [-14.0, -5.5], x: [-7.4, +7.4], split at x=0!)
	var sy := 1.375
	var st := 0.25
	k.call("bx", "sr.cedar", Vector3(-3.70, sy, -9.75), Vector3(7.40, st, 8.50), true)
	k.call("bx", "sr.cedar", Vector3( 3.70, sy, -9.75), Vector3(7.40, st, 8.50), true)
	# Under-stern tapered cedar transom skirt rising gracefully from keel (-0.65 at z=-5.6) to stern chine (+0.35 at z=-13.8) -> ZERO abrupt 90-deg box step in Shot 19!
	for step_i in 4:
		var zc_s := -6.6 - float(step_i) * 2.05
		var bh_s := 1.85 - float(step_i) * 0.28
		var by_s := 1.25 - bh_s * 0.5
		k.call("bx", "sr.cedar.pitch", Vector3(-3.65, by_s, zc_s), Vector3(7.10, bh_s, 2.08), false)
		k.call("bx", "sr.cedar.pitch", Vector3( 3.65, by_s, zc_s), Vector3(7.10, bh_s, 2.08), false)
	k.call("bx", "sr.poche",       Vector3(-0.08, 0.45, -9.60), Vector3(0.12, 1.55, 7.60), false)

	# Open nautical post-and-rail cedar & indigo-rope stern perimeter balustrades (ZERO water-fall leaks!)
	k.call("pier_rail", Vector3(-7.28, dy, -13.88), Vector3( 7.28, dy, -13.88), 1.04)
	k.call("pier_rail", Vector3(-7.28, dy, -13.88), Vector3(-7.28, dy,  -5.50), 1.04)
	k.call("pier_rail", Vector3( 7.28, dy, -13.88), Vector3( 7.28, dy,  -5.50), 1.04)
	# Stern arched timber arcade pillars + carved diagonal knee-brace corbels supporting the Choir Loft (+4.30 m)!
	for px: float in [-4.55, 4.55]:
		for pz: float in [-5.7, -8.8]:
			k.call("cyl", "sr.cedar", Vector3(px, dy + 1.35, pz), 0.17, 2.70, 10, true)
			k.call("cyl", "sr.cedar.pitch", Vector3(px, dy + 0.11, pz), 0.23, 0.26, 10, false)
			k.call("rod", "sr.cedar.carv", Vector3(px, dy + 2.15, pz), Vector3(px * 0.84, dy + 2.66, pz), 0.065, 0.060, 6, true)

	# ---- 2. Elevated Reed Wind-Organ Choir Loft (+4.30 m, x:[-4.6,+4.6], z:[-9.0,-5.5], split at x=0!)
	k.call("bx", "sr.cedar", Vector3(-2.30, ly - 0.125, -7.25), Vector3(4.60, 0.25, 3.50), true)
	k.call("bx", "sr.cedar", Vector3( 2.30, ly - 0.125, -7.25), Vector3(4.60, 0.25, 3.50), true)
	k.call("bx", "sr.poche", Vector3(-0.08, ly - 0.125, -7.25), Vector3(0.12, 0.18, 3.30), false)
	# Top stair landing tucked cleanly INSIDE the parabolic Mudhif arch envelope (x:[+4.6,+6.24] -> ZERO exterior box protrusion in Shot 20!)
	k.call("bx", "sr.cedar", Vector3(5.42, ly - 0.125, -6.10), Vector3(1.66, 0.25, 1.20), true)
	# 18-riser Port-Stern Cedar Stair (rise 2.80 m @ 15.56 cm risers from z=-11.82 up to z=-6.60!) + dual carved handrails, balusters & stringers!
	k.call("stair_flight", "sr.cedar", Vector3(5.42, dy, -11.82), Vector3(5.42, ly, -6.60), 1.62, 18)
	for rx_s: float in [4.62, 6.22]:
		k.call("rod", "sr.cedar.carv", Vector3(rx_s, dy + 0.94, -11.82), Vector3(rx_s, ly + 0.94, -6.60), 0.055, 0.055, 8, true)
		k.call("rod", "sr.lash.ind",   Vector3(rx_s, dy + 0.52, -11.82), Vector3(rx_s, ly + 0.52, -6.60), 0.032, 0.032, 6, true)
		k.call("rod", "sr.cedar.pitch",Vector3(rx_s, dy + 0.02, -11.82), Vector3(rx_s, ly - 0.14, -6.60), 0.088, 0.088, 6, true)
		for ti_s in 6:
			var tu := float(ti_s) / 5.0
			var py_post := lerpf(dy, ly, tu)
			var pz_post := lerpf(-11.82, -6.60, tu)
			k.call("cyl", "sr.cedar", Vector3(rx_s, py_post + 0.47, pz_post), 0.048, 0.96, 8, false)
	# Choir Loft balustrades with refined dark cedar panels, gilt frieze strips & lacquered teal capping rail!
	k.call("bx", "sr.cedar.pitch", Vector3( 0.00, ly + 0.47, -5.62), Vector3(9.2, 0.98, 0.18), true)
	k.call("bx", "sr.cedar.pitch", Vector3( 0.00, ly + 0.47, -8.88), Vector3(9.2, 0.98, 0.18), true)
	k.call("bx", "sr.band",        Vector3( 0.00, ly + 0.52, -8.98), Vector3(8.9, 0.18, 0.04), false)
	k.call("bx", "sr.band",        Vector3( 0.00, ly + 0.52, -5.52), Vector3(8.9, 0.18, 0.04), false)
	k.call("bx", "sr.lacq.teal",   Vector3( 0.00, ly + 0.98, -8.88), Vector3(9.3, 0.08, 0.24), false)
	k.call("bx", "sr.lacq.teal",   Vector3( 0.00, ly + 0.98, -5.62), Vector3(9.3, 0.08, 0.24), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-4.52, ly + 0.47, -7.25), Vector3(0.18, 0.98, 3.4), true)
	# Open sleek cedar balustrades framing the tucked upper stair landing (replaces solid protruding dark wall boxes!)
	k.call("pier_rail", Vector3(4.60, ly, -5.62), Vector3(6.22, ly, -5.62), 0.96)
	k.call("pier_rail", Vector3(6.22, ly, -6.60), Vector3(6.22, ly, -5.62), 0.96)
	# Pitched Woven-Thatch Choir Loft Canopy with Knee-Braced Corner Posts & Central King-Post Spire Support Truss (ZERO flat slab!)
	for px: float in [-4.45, 4.45]:
		for pz: float in [-8.75, -5.75]:
			k.call("cyl", "sr.cedar", Vector3(px, ly + 1.90, pz), 0.14, 3.80, 10, true)
			k.call("rod", "sr.cedar.carv", Vector3(px, ly + 2.95, pz), Vector3(px * 0.82, ly + 3.66, pz), 0.06, 0.055, 6, true)
			k.call("rod", "sr.cedar.carv", Vector3(px, ly + 2.95, pz), Vector3(px, ly + 3.66, pz + (0.72 if pz < -7.0 else -0.72)), 0.06, 0.055, 6, true)
	# Structural king-post roof truss spanning directly beneath the heavy +12.8 m Wave-Wheel Lantern Spire!
	k.call("bx", "sr.cedar.carv", Vector3(0.0, ly + 3.70, -7.25), Vector3(9.10, 0.26, 0.28), false)
	k.call("rod", "sr.cedar.carv", Vector3(-4.40, ly + 3.72, -7.25), Vector3(0.0, ly + 4.76, -7.25), 0.10, 0.10, 6, true)
	k.call("rod", "sr.cedar.carv", Vector3( 4.40, ly + 3.72, -7.25), Vector3(0.0, ly + 4.76, -7.25), 0.10, 0.10, 6, true)
	k.call("cyl", "sr.cedar.carv", Vector3( 0.00, ly + 4.24, -7.25), 0.12, 1.05, 8, false)
	k.call("pitched_open_roof", "sr.reed.thatch", "sr.cedar.carv", Vector3(0.0, ly + 3.84, -7.25), 9.60, 4.10, 1.05, true, 3)

	# ---- 3. HERO PROPS: Wind-Organ Pipes, +12.8 m Lantern Spire, Capstan & Helm-Pin, FOUR Submerged Wave-Wheels!
	var organ_rig := Parts.wind_organ_pipes(k, z, Vector3(0.0, ly, -8.10), lmask)
	var spire_n := Parts.spire_lantern_mast(k, z, Vector3(0.0, ly + 4.82, -7.25), lmask)
	var helm_rig := Parts.steering_capstan_helm(k, z, Vector3(-1.2, dy, -11.4), lmask)
	# Lived-in Stern Nautical Deck Clutter (4-legged mariner's chart desk, sounding lead, water cask, buckets, pole rack & hawsers!)
	Parts.barrel_cask(k, Vector3(-5.6, dy, -12.6), 0.34, 0.78)
	Parts.barrel_cask(k, Vector3(-6.2, dy, -11.8), 0.32, 0.72)
	Parts.wooden_bucket(k, Vector3(-4.7, dy, -12.9), 1.05)
	Parts.coiled_hawser(k, Vector3(-3.8, dy, -12.85), 0.34)
	Parts.wooden_crate(k, Vector3(3.4, dy, -12.6), Vector3(0.86, 0.56, 0.62), 0.0)
	Parts.pole_rack(k, Vector3(-6.45, dy, -9.80), PI * 0.5)
	# Framed 4-legged Mariner's Lagoon Chart & Berth-Tide Desk (replaces boxy solid cube in bottom-left of Shot 14!)
	for clx: float in [-0.46, 0.46]:
		for clz: float in [-0.30, 0.30]:
			k.call("bx", "sr.cedar.carv", Vector3(2.85 + clx, dy + 0.44, -10.55 + clz), Vector3(0.10, 0.88, 0.10), false)
	k.call("bx",  "sr.cedar",      Vector3(2.85, dy + 0.24, -10.55), Vector3(0.96, 0.06, 0.62), false)
	k.call("bx",  "sr.cedar.carv", Vector3(2.85, dy + 0.86, -10.55), Vector3(1.12, 0.10, 0.78), false)
	k.call("bx",  "sr.lacq.teal",  Vector3(2.85, dy + 0.92, -10.55), Vector3(1.06, 0.04, 0.72), false)
	k.call("bx",  "sr.parch",      Vector3(2.74, dy + 0.955, -10.55), Vector3(0.56, 0.02, 0.44), false)
	k.call("rod", "sr.cedar.carv", Vector3(2.44, dy + 0.97, -10.75), Vector3(2.44, dy + 0.97, -10.35), 0.026, 0.026, 6, true)
	k.call("cyl", "sr.bronze",     Vector3(3.16, dy + 0.99, -10.42), 0.09, 0.08, 10, false)
	k.call("lathe_at", "sr.celadon", Vector2(3.16, -10.72), [Vector2(0.05, 0.0), Vector2(0.08, 0.09), Vector2(0.06, 0.16)], 8, dy + 0.94)
	k.k.call("sol_box", 2.28, dy, -10.96, 3.42, dy + 0.98, -10.14)
	# Twin Sweeping Dark-Cedar Stern Rudder Oars pivoted cleanly OVER bronze U-oarlocks, ending well AFT of the steering capstan
	# with bolted bronze deck fairlead sheaves & pale braided manila-hemp tiller tackles running low to the capstan's lower winding barrel!
	for sx: float in [-3.1, 0.7]:
		# Carved U-shaped transom oarlock crutch & bronze pins mounted atop the stern rail cap (y = dy + 1.04..1.26)
		k.call("bx",  "sr.cedar.carv", Vector3(sx, dy + 1.06, -13.88), Vector3(0.38, 0.14, 0.28), false)
		k.call("cyl", "sr.bronze",     Vector3(sx - 0.13, dy + 1.20, -13.88), 0.036, 0.22, 8, false)
		k.call("cyl", "sr.bronze",     Vector3(sx + 0.13, dy + 1.20, -13.88), 0.036, 0.22, 8, false)
		# Cleanly separated steering sweep loom ending 0.80 m inboard (-13.08, 1.68 m clear of capstan at -11.4!) & dipping deep into Lake Erehwon!
		var p_in := Vector3(sx, dy + 1.38, -13.08)
		k.call("rod", "sr.cedar.pitch", p_in, Vector3(sx, dy + 1.18, -13.88), 0.048, 0.068, 8, true)
		k.call("rod", "sr.cedar.pitch", Vector3(sx, dy + 1.18, -13.88), Vector3(sx, -0.36, -16.45), 0.068, 0.095, 8, true)
		# Gleaming brass-ferruled tiller cross-grip + bolted bronze deck fairlead sheave block directly beneath tiller!
		k.call("cyl", "sr.gilt",       p_in, 0.072, 0.12, 8, false)
		k.call("rod", "sr.cedar.carv", p_in + Vector3(-0.26, 0.0, 0.0), p_in + Vector3(0.26, 0.0, 0.0), 0.030, 0.030, 6, true)
		var shv_p := Vector3(sx, dy + 0.14, -13.08)
		k.call("bx",  "sr.iron",   shv_p + Vector3(0.0, -0.06, 0.0), Vector3(0.22, 0.08, 0.26), false)
		k.call("cyl", "sr.bronze", shv_p + Vector3(0.0,  0.04, 0.0), 0.085, 0.10, 10, false)
		# Pale braided manila-hemp tiller tackle dropping cleanly from tiller eye -> deck fairlead sheave -> lower rope-wound capstan barrel!
		var cap_low := Vector3(-1.2 + (0.44 if sx > -1.0 else -0.44), dy + 0.56, -11.42)
		k.call("rod", "sr.reed.gold", p_in + Vector3(0.0, -0.06, 0.0), shv_p + Vector3(0.0, 0.06, 0.0), 0.022, 0.022, 6, true)
		k.call("rod", "sr.reed.gold", shv_p + Vector3(0.0, 0.06, 0.06), cap_low, 0.024, 0.024, 6, true)
		# Wide tapered carved-cedar steering rudder paddle blade submerged cleanly below Lake Erehwon waterline!
		var m_blade := StandardMaterial3D.new(); m_blade.albedo_color = Color(0.26, 0.16, 0.10); m_blade.roughness = 0.68
		var bl := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.08, 0.46, 1.48)
		bl.mesh = bm; bl.material_override = m_blade; bl.position = Vector3(sx, -0.32, -16.38); bl.rotation.x = 0.54
		bl.layers = lmask; bl.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; z.add_child(bl)
	# FOUR Submerged Wave-Wheel Prayer Drums with Heavy Horizontal Cedar & Bronze Hull Drive-Shaft Axles & Bearing Collars!
	var wheel_l := Parts.wave_wheel_drum(z, Vector3(-8.2, 0.42, -10.8), lmask)
	var wheel_r := Parts.wave_wheel_drum(z, Vector3( 8.2, 0.42, -10.8), lmask)
	var wheel_fl := Parts.wave_wheel_drum(z, Vector3(-8.4, 0.42,  5.4), lmask)
	var wheel_fr := Parts.wave_wheel_drum(z, Vector3( 8.4, 0.42,  5.4), lmask)
	for pair_z: Array in [[-12.0, -9.6, -10.8], [4.2, 6.6, 5.4]]:
		var z_ax := float(pair_z[2])
		for sx: float in [-1.0, 1.0]:
			for sz_w: float in [float(pair_z[0]), float(pair_z[1])]:
				k.call("rod", "sr.cedar", Vector3(sx * 7.2, dy + 0.12, sz_w), Vector3(sx * 9.5, 0.46, sz_w), 0.11, 0.11, 8, true)
			k.call("rod", "sr.cedar", Vector3(sx * 9.5, 0.46, float(pair_z[0])), Vector3(sx * 9.5, 0.46, float(pair_z[1])), 0.11, 0.11, 8, true)
			# Heavy horizontal drive-shaft beam + bolted bronze hull journal collar visibly coupling each wave-wheel into the pontoon hull!
			k.call("rod", "sr.cedar.pitch", Vector3(sx * 6.8, 0.44, z_ax), Vector3(sx * 9.6, 0.44, z_ax), 0.12, 0.12, 8, true)
			k.call("bx",  "sr.bronze",      Vector3(sx * 7.45, 0.46, z_ax), Vector3(0.32, 0.34, 0.46), false)
			k.call("bx",  "sr.bronze",      Vector3(sx * 9.50, 0.46, z_ax), Vector3(0.24, 0.28, 0.34), false)

	# Wave-Wheel Clutch Lever (shaded West stern arcade: Continuous Song vs Silent Drift!)
	k.call("bx", "sr.cedar.pitch", Vector3(-5.8, dy + 0.44, -7.2), Vector3(0.95, 0.92, 0.68), true)
	var clutch_piv := Node3D.new(); clutch_piv.name = "WaveWheelClutch"; clutch_piv.position = Vector3(-5.8, dy + 0.90, -7.2); z.add_child(clutch_piv)
	var cm := MeshInstance3D.new(); var cbm := CylinderMesh.new(); cbm.top_radius = 0.035; cbm.bottom_radius = 0.045; cbm.height = 0.92; cbm.radial_segments = 8
	var clm := StandardMaterial3D.new(); clm.albedo_color = Color(0.86, 0.66, 0.24); clm.metallic = 0.84; clm.roughness = 0.30
	cm.mesh = cbm; cm.material_override = clm; cm.position = Vector3(0.0, 0.44, 0.0); cm.layers = lmask; clutch_piv.add_child(cm)

	# ---- 4. Zone VI Lighting (2 lamps within 24-lamp budget: Stern Helm Lantern + Spire Beacon!)
	# Twin grounded carved-cedar stern transom poop-lantern posts (100% grounded on stern deck, ZERO floating lantern!)
	Parts.pier_lantern_post(k, z, Vector3(-5.2, dy, -13.52), Vector3( 0.25, 0.0, 0.96).normalized(), false, lmask, 3.35)
	Parts.pier_lantern_post(k, z, Vector3( 5.2, dy, -13.52), Vector3(-0.25, 0.0, 0.96).normalized(), false, lmask, 3.35)
	var l_st: OmniLight3D = z.call("lamp", Vector3(-1.2, dy + 3.20, -11.4), Color(1.0, 0.78, 0.40), 3.0, 22.0, false)
	var l_sp: OmniLight3D = z.call("lamp", Vector3( 0.0, ly + 5.60,  -7.2), Color(1.0, 0.74, 0.32), 2.8, 26.0, false)
	z.call("lights_too", l_st, ["shrine_mudhif_nave"])
	z.call("lights_too", l_sp, ["shrine_mudhif_nave", "knoll_ghat", "rill_mouth_berths"])

	z.set_meta("rudder_rig", {
		"capstan": helm_rig["capstan"],
		"helm_pin": helm_rig["helm_pin"],
		"bell": helm_rig["bell"],
		"wheel_l": wheel_l,
		"wheel_r": wheel_r,
		"wheel_fl": wheel_fl,
		"wheel_fr": wheel_fr,
		"clutch": clutch_piv,
		"organ_mat": organ_rig["glow_mat"],
		"spire": spire_n,
		"stern_light": l_st,
		"spire_light": l_sp,
	})

	# ---- 5. Interactive Prompts ([E] & [Alt] — Helm-Pin role-gated + Cross-Zone Link #1!)
	z.call("u", "steering_capstan", Vector3(-1.2, dy + 1.4, -11.4), "Turn the Stern Steering Capstan & Helm-Pin", func() -> void:
		host.call("action_use_helm_pin")
	, "use", {"shapes": [helm_rig["capstan"], helm_rig["bell"]]})
	z.call("u", "wave_wheel_clutch", Vector3(-5.8, dy + 1.2, -7.2), "Shift the Submerged Wave-Wheel Clutch", func() -> void:
		host.call("action_toggle_wave_clutch")
	, "use", {"shapes": [clutch_piv]})
	z.call("u", "wind_organ_bellows", Vector3(0.0, ly + 1.1, -7.1), "Pump the Reed Wind-Organ Bellows", func() -> void:
		host.call("action_play_wind_organ")
	, "use")
