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
	# Under-stern cedar pontoon buoyancy skirt down to y = -0.55 m + section poché along x = 0!
	k.call("bx", "sr.cedar.pitch", Vector3(-3.70, 0.35, -9.85), Vector3(7.20, 1.80, 8.10), false)
	k.call("bx", "sr.cedar.pitch", Vector3( 3.70, 0.35, -9.85), Vector3(7.20, 1.80, 8.10), false)
	k.call("bx", "sr.poche",       Vector3(-0.08, 0.38, -9.85), Vector3(0.12, 2.00, 7.80), false)

	# Open nautical post-and-rail cedar & indigo-rope stern perimeter balustrades (ZERO water-fall leaks!)
	k.call("pier_rail", Vector3(-7.28, dy, -13.88), Vector3( 7.28, dy, -13.88), 1.04)
	k.call("pier_rail", Vector3(-7.28, dy, -13.88), Vector3(-7.28, dy,  -5.50), 1.04)
	k.call("pier_rail", Vector3( 7.28, dy, -13.88), Vector3( 7.28, dy,  -5.50), 1.04)
	# Stern arched timber arcade pillars supporting the Choir Loft (+4.30 m)!
	for px: float in [-4.55, 4.55]:
		for pz: float in [-5.7, -8.8]:
			k.call("cyl", "sr.cedar", Vector3(px, dy + 1.35, pz), 0.17, 2.70, 10, true)

	# ---- 2. Elevated Reed Wind-Organ Choir Loft (+4.30 m, x:[-4.6,+4.6], z:[-9.0,-5.5], split at x=0!)
	k.call("bx", "sr.cedar", Vector3(-2.30, ly - 0.125, -7.25), Vector3(4.60, 0.25, 3.50), true)
	k.call("bx", "sr.cedar", Vector3( 2.30, ly - 0.125, -7.25), Vector3(4.60, 0.25, 3.50), true)
	k.call("bx", "sr.poche", Vector3(-0.08, ly - 0.125, -7.25), Vector3(0.12, 0.18, 3.30), false)
	# Top stair landing at East Choir Stair (x:[+4.6,+7.3], z:[-6.7,-5.5], y=+4.30)
	k.call("bx", "sr.cedar", Vector3(5.95, ly - 0.125, -6.10), Vector3(2.70, 0.25, 1.20), true)
	# 18-riser Port-Stern Cedar Stair (rise 2.80 m @ 15.56 cm risers from z=-11.82 up to z=-6.60!) + handrails & stringers!
	k.call("stair_flight", "sr.cedar", Vector3(5.95, dy, -11.82), Vector3(5.95, ly, -6.60), 2.25, 18)
	for rx_s: float in [4.84, 7.06]:
		k.call("rod", "sr.cedar.carv", Vector3(rx_s, dy + 0.92, -11.82), Vector3(rx_s, ly + 0.92, -6.60), 0.055, 0.055, 8, true)
		k.call("rod", "sr.lash.ind",   Vector3(rx_s, dy + 0.50, -11.82), Vector3(rx_s, ly + 0.50, -6.60), 0.032, 0.032, 6, true)
		k.call("rod", "sr.cedar.pitch",Vector3(rx_s, dy + 0.02, -11.82), Vector3(rx_s, ly - 0.14, -6.60), 0.085, 0.085, 6, true)
		for ti_s in 3:
			var tu := float(ti_s) / 2.0
			var py_post := lerpf(dy, ly, tu)
			var pz_post := lerpf(-11.82, -6.60, tu)
			k.call("cyl", "sr.cedar", Vector3(rx_s, py_post + 0.46, pz_post), 0.055, 0.94, 8, false)
	# Choir Loft balustrades (North rail overlooking the Parabolic Mudhif Nave, South & West rails!)
	k.call("bx", "sr.cedar.carv", Vector3( 0.00, ly + 0.50, -5.62), Vector3(9.2, 1.00, 0.18), true)
	k.call("bx", "sr.cedar.carv", Vector3( 0.00, ly + 0.50, -8.88), Vector3(9.2, 1.00, 0.18), true)
	k.call("bx", "sr.cedar.carv", Vector3(-4.52, ly + 0.50, -7.25), Vector3(0.18, 1.00, 3.4), true)
	k.call("bx", "sr.cedar.carv", Vector3( 5.95, ly + 0.50, -5.62), Vector3(2.6, 1.00, 0.18), true)
	k.call("bx", "sr.cedar.carv", Vector3( 7.22, ly + 0.50, -6.10), Vector3(0.18, 1.00, 1.2), true)
	# Woven reed canopy shelter roof over the Wind-Organ Choir Loft (y = +8.10 m, split at x=0!)
	for px: float in [-4.45, 4.45]:
		k.call("cyl", "sr.cedar", Vector3(px, ly + 1.90, -8.75), 0.14, 3.80, 10, true)
		k.call("cyl", "sr.cedar", Vector3(px, ly + 1.90, -5.75), 0.14, 3.80, 10, true)
	k.call("bx", "sr.reed.thatch", Vector3(-2.40, ly + 3.88, -7.25), Vector3(4.80, 0.28, 3.90), false)
	k.call("bx", "sr.reed.thatch", Vector3( 2.40, ly + 3.88, -7.25), Vector3(4.80, 0.28, 3.90), false)
	k.call("bx", "sr.lacq.teal",   Vector3( 0.00, ly + 4.10, -7.25), Vector3(6.80, 0.18, 2.80), false)
	k.call("bx", "sr.poche",       Vector3(-0.08, ly + 3.88, -7.25), Vector3(0.12, 0.22, 3.60), false)

	# ---- 3. HERO PROPS: Wind-Organ Pipes, +12.8 m Lantern Spire, Capstan & Helm-Pin, FOUR Submerged Wave-Wheels!
	var organ_rig := Parts.wind_organ_pipes(k, z, Vector3(0.0, ly, -8.10), lmask)
	var spire_n := Parts.spire_lantern_mast(k, z, Vector3(0.0, ly + 4.16, -7.25), lmask)
	var helm_rig := Parts.steering_capstan_helm(k, z, Vector3(-1.2, dy, -11.4), lmask)
	# Twin Sweeping Dark-Cedar Stern Rudder Oars mounted in carved transom oar-chocks with sculpted paddle blades!
	for sx: float in [-3.1, 0.7]:
		# Carved transom oar-chock crutch mounted cleanly atop the stern rail
		k.call("bx", "sr.cedar.carv", Vector3(sx, dy + 1.04, -13.86), Vector3(0.32, 0.22, 0.26), false)
		k.call("rod", "sr.cedar.pitch", Vector3(sx, dy + 1.24, -13.0), Vector3(sx, 0.12, -15.6), 0.065, 0.095, 8, true)
		# Wide tapered carved-cedar steering rudder paddle blade dipping into Lake Erehwon
		var m_blade := StandardMaterial3D.new(); m_blade.albedo_color = Color(0.28, 0.18, 0.12); m_blade.roughness = 0.68
		var bl := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.08, 0.42, 1.25)
		bl.mesh = bm; bl.material_override = m_blade; bl.position = Vector3(sx, 0.10, -15.55); bl.rotation.x = 0.42
		bl.layers = lmask; bl.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; z.add_child(bl)
	# FOUR Submerged Wave-Wheel Prayer Drums (stern pair + forward-flank pair visible at Berth C & mid-lagoon!)
	var wheel_l := Parts.wave_wheel_drum(z, Vector3(-8.2, 0.42, -10.8), lmask)
	var wheel_r := Parts.wave_wheel_drum(z, Vector3( 8.2, 0.42, -10.8), lmask)
	var wheel_fl := Parts.wave_wheel_drum(z, Vector3(-8.4, 0.42,  5.4), lmask)
	var wheel_fr := Parts.wave_wheel_drum(z, Vector3( 8.4, 0.42,  5.4), lmask)
	for pair_z: Array in [[-12.0, -9.6], [4.2, 6.6]]:
		for sx: float in [-1.0, 1.0]:
			for sz_w: float in [float(pair_z[0]), float(pair_z[1])]:
				k.call("rod", "sr.cedar", Vector3(sx * 7.2, dy + 0.12, sz_w), Vector3(sx * 9.5, 0.50, sz_w), 0.11, 0.11, 8, true)
			k.call("rod", "sr.cedar", Vector3(sx * 9.5, 0.50, float(pair_z[0])), Vector3(sx * 9.5, 0.50, float(pair_z[1])), 0.11, 0.11, 8, true)

	# Wave-Wheel Clutch Lever (shaded West stern arcade: Continuous Song vs Silent Drift!)
	k.call("bx", "sr.cedar.pitch", Vector3(-5.8, dy + 0.45, -7.2), Vector3(0.95, 0.90, 0.68), true)
	var clutch_piv := Node3D.new(); clutch_piv.name = "WaveWheelClutch"; clutch_piv.position = Vector3(-5.8, dy + 0.90, -7.2); z.add_child(clutch_piv)
	var cm := MeshInstance3D.new(); var cbm := CylinderMesh.new(); cbm.top_radius = 0.035; cbm.bottom_radius = 0.045; cbm.height = 0.92; cbm.radial_segments = 8
	var clm := StandardMaterial3D.new(); clm.albedo_color = Color(0.86, 0.66, 0.24); clm.metallic = 0.84; clm.roughness = 0.30
	cm.mesh = cbm; cm.material_override = clm; cm.position = Vector3(0.0, 0.44, 0.0); cm.layers = lmask; clutch_piv.add_child(cm)

	# ---- 4. Zone VI Lighting (2 lamps within 24-lamp budget: Stern Helm Lantern + Spire Beacon!)
	Parts.hanging_wax_lantern(k, z, Vector3(-1.2, dy + 3.45, -13.0), false, lmask)
	var l_st: OmniLight3D = z.call("lamp", Vector3(-1.2, dy + 3.20, -11.4), Color(1.0, 0.78, 0.40), 2.8, 22.0, false)
	var l_sp: OmniLight3D = z.call("lamp", Vector3( 0.0, ly + 5.60,  -7.2), Color(1.0, 0.74, 0.32), 2.4, 24.0, false)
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
