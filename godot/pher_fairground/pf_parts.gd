extends RefCounted
## BESPOKE SCULPTED ARCHITECTURAL, INDUSTRIAL, MARITIME & ZOOLOGICAL PROPS FOR PHĒR (2026-12-30).
## Zero plain boxes & ZERO English prose in 3D!
##   - Calligraphic Xanadui seal-script signs via KScript.order_sign_mat (normal-mapped, 0 English!)
##   - 115-Globe Municipal Electric Streetlamps (live Dynamo Knife-Switch toggle!)
##   - 32 Collapsible Striped Fair Stalls (live Fair-Day Vensḍē/Sa'arḍē awning unfurl!)
##   - Native Lake Erehwon Cargo Ferry, Fishing Boat, Ceremonial Dragon-Boat & Smuggler's Longtail Skiff
##   - Wharf Timber Jib Crane with animated crate hoist
##   - Wired Hydraulic Cacao Screw-Press Rig (auto-loads xg_cacao_press_rig.glb if LFS binary present,
##     else museum-grade articulated sculptural hydraulic screw-press) + Rotating Bronze Cacao Roaster
##   - 15% Oil-Licence Dynamo Engine with recessed pit, spinning 3.2 m flywheel & copper knife-switch
##   - Sculpted organic Domesticated Pack-Glyptodonts, Highland Pack-Mules & Thalaba Sulfur Wagons
##   - One Object Met Three Times: Wax-Stamped Green-Glass Phēr Plum-Brandy Flagons
## INVARIANT: kit.cyl() is ALWAYS vertical Y-axis; horizontal axles/drums/boats use oriented MeshInstance3D!

const KScript := preload("res://krator/kscript_plaques.gd")
const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")


## Calligraphic Xanadui seal-script hanging/mounted sign (ZERO English text in 3D; dark walnut back & iron brackets!).
static func xanadu_sign(parent: Node3D, pos: Vector3, rot_deg: Vector3, title_k: String, line_k: String,
		lmask: int, bg := Color(0.14, 0.10, 0.11), w := 1.85, h := 0.72) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)
	var frame := MeshInstance3D.new()
	var fbm := BoxMesh.new(); fbm.size = Vector3(w + 0.16, h + 0.16, 0.09)
	frame.mesh = fbm; frame.position = Vector3(0.0, 0.0, -0.01); frame.layers = lmask
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.20, 0.12, 0.08); fm.roughness = 0.84; fm.metallic_specular = 0.12
	frame.material_override = fm
	root.add_child(frame)
	# Iron mounting straps on back so reverse view reads as authentic timber & wrought iron!
	var im := StandardMaterial3D.new()
	im.albedo_color = Color(0.16, 0.17, 0.18); im.metallic = 0.78; im.roughness = 0.48
	for bx_s: float in [-w * 0.34, w * 0.34]:
		var st_mi := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(0.09, h + 0.20, 0.03)
		st_mi.mesh = sbm; st_mi.position = Vector3(bx_s, 0.0, -0.062); st_mi.layers = lmask
		st_mi.material_override = im
		root.add_child(st_mi)
	var trim := MeshInstance3D.new()
	var tbm := BoxMesh.new(); tbm.size = Vector3(w + 0.06, h + 0.06, 0.032)
	trim.mesh = tbm; trim.position = Vector3(0.0, 0.0, 0.036); trim.layers = lmask
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color(0.84, 0.64, 0.24); tm.metallic = 0.80; tm.roughness = 0.30
	trim.material_override = tm
	root.add_child(trim)
	var face := MeshInstance3D.new()
	var qm := QuadMesh.new(); qm.size = Vector2(w, h)
	face.mesh = qm; face.position = Vector3(0.0, 0.0, 0.056); face.layers = lmask
	face.material_override = KScript.order_sign_mat(title_k, line_k, bg)
	root.add_child(face)
	return root


## Mechanical brass-bezeled circular analog dial gauge (radial tick marks + brass pointer needle — ZERO ASCII/Latin text in 3D!).
static func num_dial(parent: Node3D, pos: Vector3, rot_deg: Vector3, txt: String, lmask: int,
		fg := Color(0.98, 0.88, 0.46), scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = rot_deg
	parent.add_child(root)
	var r := 0.23 * scale_k
	var m_brass := StandardMaterial3D.new()
	m_brass.albedo_color = Color(0.86, 0.68, 0.28); m_brass.metallic = 0.86; m_brass.roughness = 0.28
	var m_face := StandardMaterial3D.new()
	m_face.albedo_color = Color(0.74, 0.70, 0.60); m_face.roughness = 0.62
	var m_dark := StandardMaterial3D.new()
	m_dark.albedo_color = Color(0.12, 0.14, 0.16); m_dark.metallic = 0.55; m_dark.roughness = 0.36
	var m_needle := StandardMaterial3D.new()
	m_needle.albedo_color = fg.darkened(0.18); m_needle.metallic = 0.65; m_needle.roughness = 0.30
	# Cast brass drum housing + spun brass torus bezel + cream enamel dial plate
	var body := MeshInstance3D.new()
	var bcm := CylinderMesh.new(); bcm.top_radius = r * 1.04; bcm.bottom_radius = r * 1.08; bcm.height = 0.055 * scale_k; bcm.radial_segments = 20
	body.mesh = bcm; body.rotation.x = PI * 0.5; body.layers = lmask; body.material_override = m_dark
	root.add_child(body)
	var face := MeshInstance3D.new()
	var fcm := CylinderMesh.new(); fcm.top_radius = r * 0.90; fcm.bottom_radius = r * 0.90; fcm.height = 0.020 * scale_k; fcm.radial_segments = 20
	face.mesh = fcm; face.rotation.x = PI * 0.5; face.position.z = 0.024 * scale_k; face.layers = lmask; face.material_override = m_face
	root.add_child(face)
	var bezel := MeshInstance3D.new()
	var btm := TorusMesh.new(); btm.inner_radius = r * 0.88; btm.outer_radius = r * 1.08; btm.rings = 20
	bezel.mesh = btm; bezel.rotation.x = PI * 0.5; bezel.position.z = 0.032 * scale_k; bezel.layers = lmask; bezel.material_override = m_brass
	root.add_child(bezel)
	# Nine radial mechanical graduation tick marks sweeping across the upper 240-degree arc
	for ti in 9:
		var ang := deg_to_rad(-120.0 + float(ti) * 30.0)
		var tk := MeshInstance3D.new()
		var tbm := BoxMesh.new(); tbm.size = Vector3(0.014 * scale_k, (0.044 if ti % 2 == 0 else 0.028) * scale_k, 0.008 * scale_k)
		tk.mesh = tbm; tk.position = Vector3(sin(ang) * r * 0.72, cos(ang) * r * 0.72, 0.036 * scale_k)
		tk.rotation.z = -ang; tk.layers = lmask; tk.material_override = m_dark
		root.add_child(tk)
	# Deterministic energized needle angle + central brass spindle cap
	var needle_ang := deg_to_rad(42.0 if txt == "115" else (-28.0 if txt == "15%" else 24.0))
	var ndl := MeshInstance3D.new()
	var nbm := BoxMesh.new(); nbm.size = Vector3(0.018 * scale_k, r * 0.76, 0.010 * scale_k)
	ndl.mesh = nbm; ndl.position = Vector3(sin(needle_ang) * r * 0.28, cos(needle_ang) * r * 0.28, 0.044 * scale_k)
	ndl.rotation.z = -needle_ang; ndl.layers = lmask; ndl.material_override = m_needle
	root.add_child(ndl)
	var cap := MeshInstance3D.new()
	var ccm := CylinderMesh.new(); ccm.top_radius = 0.034 * scale_k; ccm.bottom_radius = 0.038 * scale_k; ccm.height = 0.026 * scale_k; ccm.radial_segments = 12
	cap.mesh = ccm; cap.rotation.x = PI * 0.5; cap.position.z = 0.044 * scale_k; cap.layers = lmask; cap.material_override = m_brass
	root.add_child(cap)
	return root


## Sculpted Twin-Horns Crescent Guild Emblem (Two Horns Factor House horns.pher heraldry!).
static func twin_horns_emblem(parent: Node3D, pos: Vector3, rot_deg: Vector3, lmask: int, scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = rot_deg; root.scale = Vector3.ONE * scale_k
	parent.add_child(root)
	var m_gilt := StandardMaterial3D.new()
	m_gilt.albedo_color = Color(0.92, 0.74, 0.26); m_gilt.metallic = 0.88; m_gilt.roughness = 0.26
	var m_bg := StandardMaterial3D.new()
	m_bg.albedo_color = Color(0.10, 0.28, 0.34); m_bg.roughness = 0.46
	var disc := MeshInstance3D.new()
	var dcm := CylinderMesh.new(); dcm.top_radius = 0.56; dcm.bottom_radius = 0.56; dcm.height = 0.06; dcm.radial_segments = 24
	disc.mesh = dcm; disc.rotation.x = PI * 0.5; disc.layers = lmask; disc.material_override = m_bg
	root.add_child(disc)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = 0.52; tm.outer_radius = 0.60; tm.rings = 24
	ring.mesh = tm; ring.rotation.x = PI * 0.5; ring.position.z = 0.02; ring.layers = lmask; ring.material_override = m_gilt
	root.add_child(ring)
	# Sweeping Twin Horns crescent arcs (left & right horns rising from central boss)
	for sgn: float in [-1.0, 1.0]:
		for seg in 5:
			var t := float(seg) / 4.0
			var hx := sgn * (0.08 + 0.34 * sin(t * PI * 0.62))
			var hy := -0.18 + 0.52 * t
			var r := lerpf(0.068, 0.018, t)
			var hn := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = r; sm.height = r * 2.1; sm.radial_segments = 10; sm.rings = 5
			hn.mesh = sm; hn.position = Vector3(hx, hy, 0.055); hn.layers = lmask; hn.material_override = m_gilt
			root.add_child(hn)
	return root


## Zone-Authentic Non-Shadow-Casting Pendant Fixtures ("palace" | "iron" | "electric").
static func hanging_lamp(z: Node3D, pos: Vector3, ceil_y: float, glow_mat := "pf.glow.fire", style := "palace") -> void:
	var mats_ref: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))
	var root := Node3D.new()
	root.name = "HangingLamp_" + style
	root.position = pos
	z.add_child(root)
	var add_c := func(mkey: String, off: Vector3, r_top: float, r_bot: float, h: float, segs := 12) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var rod_h := maxf(0.28, ceil_y - (pos.y + 0.36))
	if style == "iron":
		add_c.call("pf.iron", Vector3(0.0, 0.34 + rod_h * 0.5, 0.0), 0.028, 0.028, rod_h, 8)
		add_c.call("pf.iron", Vector3(0.0, ceil_y - pos.y - 0.04, 0.0), 0.12, 0.14, 0.08, 10)
		add_c.call("pf.iron", Vector3(0.0, 0.24, 0.0), 0.08, 0.24, 0.14, 8)
		add_c.call(glow_mat,  Vector3(0.0, 0.00, 0.0), 0.14, 0.12, 0.30, 10)
		for ri in 6:
			var ra := float(ri) * TAU / 6.0
			add_c.call("pf.iron", Vector3(cos(ra) * 0.17, 0.0, sin(ra) * 0.17), 0.014, 0.014, 0.36, 6)
		add_c.call("pf.iron", Vector3(0.0, -0.19, 0.0), 0.20, 0.14, 0.06, 8)
	elif style == "electric":
		add_c.call("pf.copper", Vector3(0.0, 0.32 + rod_h * 0.5, 0.0), 0.032, 0.032, rod_h, 8)
		add_c.call("pf.brass",  Vector3(0.0, ceil_y - pos.y - 0.04, 0.0), 0.16, 0.18, 0.09, 12)
		add_c.call("pf.copper", Vector3(0.0, 0.20, 0.0), 0.08, 0.32, 0.14, 14)
		var gmi := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.20; sm.height = 0.40; sm.radial_segments = 14; sm.rings = 8
		gmi.mesh = sm; gmi.position = Vector3(0.0, -0.02, 0.0); gmi.layers = lmask
		gmi.material_override = mats_ref.call("mat", glow_mat) as Material
		gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(gmi)
	else:
		add_c.call("pf.bronze.d", Vector3(0.0, 0.36 + rod_h * 0.5, 0.0), 0.032, 0.032, rod_h, 8)
		add_c.call("pf.gilt",     Vector3(0.0, ceil_y - pos.y - 0.05, 0.0), 0.16, 0.18, 0.10, 12)
		add_c.call("pf.bronze.d", Vector3(0.0, 0.32, 0.0), 0.06, 0.18, 0.16, 14)
		add_c.call("pf.gilt",     Vector3(0.0, 0.18, 0.0), 0.28, 0.28, 0.038, 14)
		add_c.call(glow_mat,      Vector3(0.0, 0.00, 0.0), 0.175, 0.165, 0.34, 14)
		for ri in 4:
			var ra := float(ri) * TAU * 0.25 + PI * 0.25
			add_c.call("pf.bronze.d", Vector3(cos(ra) * 0.19, 0.0, sin(ra) * 0.19), 0.017, 0.017, 0.37, 6)
		add_c.call("pf.bronze.d", Vector3(0.0, -0.20, 0.0), 0.24, 0.18, 0.07, 14)
		add_c.call("pf.gilt",     Vector3(0.0, -0.30, 0.0), 0.07, 0.03, 0.12, 10)


## Municipal Electric Streetlamp Standard (3 glowing globes per post -> 115 globes total toggled by Dynamo Knife-Switch!).
static func electric_lamp_post(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int,
		bulb_mat: Material, globes := 3, height := 4.4) -> int:
	k.call("cyl", "pf.trav.d", pos + Vector3(0, 0.26, 0), 0.28, 0.52, 10, true)
	k.call("cyl", "pf.iron",   pos + Vector3(0, 0.66, 0), 0.14, 0.36, 10, false)
	k.call("cyl", "pf.iron",   pos + Vector3(0, height * 0.5 + 0.35, 0), 0.068, height - 0.5, 10, true)
	k.call("cyl", "pf.copper", pos + Vector3(0, height - 0.10, 0), 0.12, 0.18, 12, false)
	var span := 0.96 if globes >= 3 else 0.72
	k.call("bx", "pf.iron",   pos + Vector3(0, height - 0.12, 0), Vector3(span, 0.07, 0.07), false)
	k.call("bx", "pf.copper", pos + Vector3(0, height - 0.26, 0), Vector3(span * 0.68, 0.05, 0.05), false)
	var offsets: Array[Vector3] = []
	if globes == 3:
		offsets = [Vector3(-0.46, height + 0.08, 0), Vector3(0.0, height + 0.26, 0), Vector3(0.46, height + 0.08, 0)]
	elif globes == 2:
		offsets = [Vector3(-0.34, height + 0.08, 0), Vector3(0.34, height + 0.08, 0)]
	else:
		offsets = [Vector3(0.0, height + 0.18, 0)]
	for o: Vector3 in offsets:
		k.call("cyl", "pf.brass", pos + o - Vector3(0, 0.17, 0), 0.075, 0.09, 10, false)
		var gmi := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.145; sm.height = 0.29; sm.radial_segments = 12; sm.rings = 6
		gmi.mesh = sm; gmi.position = pos + o; gmi.layers = lmask
		gmi.material_override = bulb_mat
		gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(gmi)
	return offsets.size()


## Collapsible Striped Fairground Bazaar Stall (1 of 32! Truly folds down to tarped trestle on off-days!).
static func fair_stall(k: RefCounted, parent: Node3D, pos: Vector3, yaw_deg: float, awning_mat_key: String,
		wares_kind: String, lmask: int, mats_ref: RefCounted) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)

	var add_b := func(par: Node3D, mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		par.add_child(mi)
		return mi

	# Permanent low timber counter base (always stays on plaza!)
	add_b.call(root, "pf.cedar",  Vector3(0.0, 0.44, 0.46), Vector3(2.56, 0.88, 0.52))
	add_b.call(root, "pf.oak",    Vector3(0.0, 0.92, 0.48), Vector3(2.74, 0.08, 0.72))

	# OFF-DAY FOLDED STATE: neatly lashed canvas roll & stacked collapsible poles resting atop bare counter!
	var folded := Node3D.new()
	folded.name = "FoldedStall"
	root.add_child(folded)
	# drab tarpaulin thrown over the whole counter, skirts hanging to the paving (sags a little off true)
	add_b.call(folded, "pf.sack", Vector3(0.0, 0.985, 0.47), Vector3(2.86, 0.05, 0.86), Vector3(0.0, 0.0, 0.012))
	add_b.call(folded, "pf.sack", Vector3(0.0, 0.62, 0.915), Vector3(2.84, 0.70, 0.04), Vector3(0.06, 0.0, 0.0))
	add_b.call(folded, "pf.sack", Vector3(0.0, 0.66, 0.025), Vector3(2.84, 0.62, 0.04), Vector3(-0.05, 0.0, 0.0))
	for s_x: float in [-1.42, 1.42]:
		add_b.call(folded, "pf.sack", Vector3(s_x, 0.66, 0.47), Vector3(0.04, 0.62, 0.84))
	for r_x: float in [-0.95, 0.0, 0.95]:   # ropes lashed over the tarp
		add_b.call(folded, "pf.reed", Vector3(r_x, 0.99, 0.47), Vector3(0.05, 0.08, 0.90))
	# the stall's own striped awning, furled tight in a roll on the tarp
	var f_roll := MeshInstance3D.new()
	var fcm := CylinderMesh.new(); fcm.top_radius = 0.17; fcm.bottom_radius = 0.17; fcm.height = 2.30; fcm.radial_segments = 12
	f_roll.mesh = fcm; f_roll.position = Vector3(0.0, 1.18, 0.62); f_roll.rotation.z = PI * 0.5; f_roll.layers = lmask
	f_roll.material_override = mats_ref.call("mat", awning_mat_key) as Material
	folded.add_child(f_roll)
	for l_x: float in [-0.75, 0.0, 0.75]:
		add_b.call(folded, "pf.leather", Vector3(l_x, 1.18, 0.62), Vector3(0.07, 0.37, 0.37))
	# the knocked-down canopy poles leaning together against the stall's flank
	for p_i in 4:
		add_b.call(folded, "pf.walnut", Vector3(1.52 + 0.03 * float(p_i), 1.06, 0.12 + 0.13 * float(p_i)), Vector3(0.08, 2.20, 0.08), Vector3(0.0, 0.0, 0.16))
	# folding trestles stacked flat in front of the counter
	for t_i in 3:
		add_b.call(folded, "pf.cedar", Vector3(0.0, 0.07 + 0.13 * float(t_i), 1.30), Vector3(1.10, 0.10, 0.46), Vector3(0.0, 0.05 * float(t_i), 0.0))
	folded.visible = false

	# FAIR-DAY OPEN STATE (Vensḍē & Sa'arḍē): full timber canopy frame, striped awning, back-drop & piled trade goods!
	var awning := Node3D.new()
	awning.name = "FairStallAwning"
	awning.set_meta("folded_node", folded)
	root.add_child(awning)

	for sx: float in [-1.32, 1.32]:
		add_b.call(awning, "pf.walnut", Vector3(sx, 1.25, -0.78), Vector3(0.11, 2.50, 0.11))
		add_b.call(awning, "pf.walnut", Vector3(sx, 1.12,  0.74), Vector3(0.11, 2.24, 0.11))
		add_b.call(awning, "pf.cedar",  Vector3(sx, 2.28, -0.02), Vector3(0.09, 0.10, 1.68))
	add_b.call(awning, "pf.walnut", Vector3(0.0, 2.46, -0.78), Vector3(2.86, 0.12, 0.12))
	add_b.call(awning, "pf.walnut", Vector3(0.0, 2.18,  0.74), Vector3(2.86, 0.11, 0.11))
	add_b.call(awning, "pf.walnut", Vector3(0.0, 1.10, -0.62), Vector3(2.48, 0.06, 0.34))

	# Distinct trade goods stacked on the counter (cleared on off-days!)
	match wares_kind:
		"silk":
			for i in 5:
				var m := "pf.saffron.c" if i % 3 == 0 else ("pf.azure.c" if i % 3 == 1 else "pf.velvet")
				var rmi := MeshInstance3D.new()
				var cm := CylinderMesh.new(); cm.top_radius = 0.10; cm.bottom_radius = 0.10; cm.height = 0.54; cm.radial_segments = 10
				rmi.mesh = cm; rmi.position = Vector3(-0.92 + float(i) * 0.44, 1.07, 0.46)
				rmi.rotation.z = PI * 0.5; rmi.layers = lmask; rmi.material_override = mats_ref.call("mat", m) as Material
				awning.add_child(rmi)
		"spice":
			var cols := ["pf.sulfur", "pf.terra", "pf.cacao.dark", "pf.saffron.c", "pf.salt"]
			for i in 5:
				var bx_x := -0.96 + float(i) * 0.48
				add_b.call(awning, "pf.reed", Vector3(bx_x, 1.08, 0.46), Vector3(0.36, 0.24, 0.36))
				var smi := MeshInstance3D.new()
				var cm := CylinderMesh.new(); cm.top_radius = 0.04; cm.bottom_radius = 0.16; cm.height = 0.16; cm.radial_segments = 10
				smi.mesh = cm; smi.position = Vector3(bx_x, 1.24, 0.46); smi.layers = lmask
				smi.material_override = mats_ref.call("mat", cols[i]) as Material
				awning.add_child(smi)
		"cacao":
			for i in 4:
				add_b.call(awning, "pf.cacao.dark", Vector3(-0.82 + float(i) * 0.54, 1.04, 0.46), Vector3(0.38, 0.14, 0.32))
				add_b.call(awning, "pf.cacao.but",  Vector3(-0.82 + float(i) * 0.54, 1.15, 0.46), Vector3(0.24, 0.08, 0.22))
		"salt":
			for i in 4:
				add_b.call(awning, "pf.salt", Vector3(-0.84 + float(i) * 0.56, 1.08, 0.46), Vector3(0.40, 0.24, 0.32))
			add_b.call(awning, "pf.copper", Vector3(0.86, 1.12, 0.46), Vector3(0.22, 0.32, 0.22))
		"lacquer":
			for i in 4:
				var m2 := "pf.lacquer" if i % 2 == 0 else "pf.celadon"
				var vmi := MeshInstance3D.new()
				var cm2 := CylinderMesh.new(); cm2.top_radius = 0.08; cm2.bottom_radius = 0.13; cm2.height = 0.34; cm2.radial_segments = 12
				vmi.mesh = cm2; vmi.position = Vector3(-0.84 + float(i) * 0.56, 1.13, 0.46); vmi.layers = lmask
				vmi.material_override = mats_ref.call("mat", m2) as Material
				awning.add_child(vmi)
		_:
			for i in 4:
				add_b.call(awning, "pf.wax", Vector3(-0.82 + float(i) * 0.54, 1.06, 0.46), Vector3(0.36, 0.18, 0.28))

	var canopy := MeshInstance3D.new()
	var cbm := BoxMesh.new(); cbm.size = Vector3(2.96, 0.06, 2.15)
	canopy.mesh = cbm; canopy.position = Vector3(0.0, 2.38, 0.04); canopy.rotation.x = 0.18
	canopy.layers = lmask; canopy.material_override = mats_ref.call("mat", awning_mat_key) as Material
	awning.add_child(canopy)
	var val := MeshInstance3D.new()
	var vbm := BoxMesh.new(); vbm.size = Vector3(2.94, 0.32, 0.04)
	val.mesh = vbm; val.position = Vector3(0.0, 2.04, 1.06); val.layers = lmask
	val.material_override = mats_ref.call("mat", awning_mat_key) as Material
	awning.add_child(val)
	var bdrop := MeshInstance3D.new()
	var bbm := BoxMesh.new(); bbm.size = Vector3(2.60, 1.88, 0.04)
	bdrop.mesh = bbm; bdrop.position = Vector3(0.0, 1.48, -0.78); bdrop.layers = lmask
	bdrop.material_override = mats_ref.call("mat", awning_mat_key) as Material
	awning.add_child(bdrop)

	# Solid footprint collider in kit (respects yaw!)
	var col_sz := Vector3(2.70, 1.00, 1.56) if (int(absf(yaw_deg)) % 180 < 45 or int(absf(yaw_deg)) % 180 > 135) else Vector3(1.56, 1.00, 2.70)
	k.call("bx", "pf.walnut", pos + Vector3(0, 0.45, 0), Vector3(0.02, 0.02, 0.02), false)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new(); sh.size = col_sz
	cs.shape = sh; cs.position = Vector3(0, 0.50, 0)
	sb.add_child(cs); root.add_child(sb)
	return awning


## Native Lake Erehwon Xanadui Cargo Ferry (15 m hull, upturned bow/stern, lateen spar, strapped cargo crates!).
static func xanadu_cargo_ferry(parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)
	var add_b := func(mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	var add_c := func(mkey: String, off: Vector3, rt: float, rb: float, h: float, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = 14
		mi.mesh = cm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	# Sweeping stepped cedar hull with turquoise sheer band & upturned Xanadui prows
	add_b.call("pf.walnut", Vector3(0, 0.25, 0), Vector3(11.4, 1.35, 3.85))
	add_b.call("pf.cedar",  Vector3(0, 0.96, 0), Vector3(12.2, 0.26, 4.05))
	add_b.call("pf.kashi",  Vector3(0, 0.72, 1.98), Vector3(11.2, 0.22, 0.08))
	add_b.call("pf.kashi",  Vector3(0, 0.72, -1.98), Vector3(11.2, 0.22, 0.08))
	add_b.call("pf.oak",    Vector3(0, 1.12, 0), Vector3(10.8, 0.14, 3.56))
	for sgn: float in [-1.0, 1.0]:
		add_b.call("pf.walnut", Vector3(sgn * 6.55, 0.72, 0), Vector3(2.45, 1.10, 2.35), Vector3(0, 0, sgn * 0.26))
		add_b.call("pf.cedar",  Vector3(sgn * 7.80, 1.48, 0), Vector3(1.40, 0.54, 1.15), Vector3(0, 0, sgn * 0.55))
		add_b.call("pf.gilt",   Vector3(sgn * 8.35, 2.02, 0), Vector3(0.32, 0.48, 0.32))
	# Gunwales, aft shaded helm cabin & striped canopy
	for gz: float in [-1.82, 1.82]:
		add_b.call("pf.cedar", Vector3(0, 1.44, gz), Vector3(11.2, 0.48, 0.18))
	add_b.call("pf.carv.w",     Vector3(-3.4, 2.15, 0), Vector3(3.1, 1.95, 2.85))
	add_b.call("pf.awning.saf", Vector3(-3.4, 3.24, 0), Vector3(3.4, 0.18, 3.25))
	# Mast, lateen spar & furled linen sail
	add_c.call("pf.cedar", Vector3(1.2, 4.90, 0), 0.12, 0.17, 7.60)
	add_c.call("pf.oak",   Vector3(1.4, 6.20, 0), 0.07, 0.07, 8.20, Vector3(0, 0, 1.18))
	add_c.call("pf.linen", Vector3(1.4, 6.08, 0), 0.16, 0.14, 7.60, Vector3(0, 0, 1.18))
	# Rope-bound burlap salt bales, strapped oak crates & spice barrels (NO blank white cubes!)
	for si in 3:
		var sx_c := 2.6 + float(si) * 0.96
		add_b.call("pf.sack",    Vector3(sx_c, 1.46, -0.75), Vector3(0.76, 0.54, 0.72))
		add_b.call("pf.leather", Vector3(sx_c, 1.46, -0.75), Vector3(0.80, 0.10, 0.76))
		add_b.call("pf.leather", Vector3(sx_c, 1.46, -0.75), Vector3(0.10, 0.58, 0.76))
		add_c.call("pf.oak",     Vector3(sx_c, 1.56,  0.80), 0.30, 0.32, 0.78)
		add_c.call("pf.iron",    Vector3(sx_c, 1.38,  0.80), 0.33, 0.33, 0.06)
		add_c.call("pf.iron",    Vector3(sx_c, 1.74,  0.80), 0.33, 0.33, 0.06)
	return root


## Native Lake Erehwon Fishing Boat (8.5 m double-ended skiff with nets & perch baskets).
static func xanadu_fishing_boat(parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)
	var add_b := func(mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	add_b.call("pf.cedar",  Vector3(0, 0.14, 0), Vector3(6.2, 0.78, 2.05))
	add_b.call("pf.kashi",  Vector3(0, 0.44, 1.04), Vector3(6.0, 0.14, 0.06))
	add_b.call("pf.kashi",  Vector3(0, 0.44, -1.04), Vector3(6.0, 0.14, 0.06))
	for sgn: float in [-1.0, 1.0]:
		add_b.call("pf.cedar", Vector3(sgn * 3.65, 0.38, 0), Vector3(1.45, 0.62, 1.15), Vector3(0, 0, sgn * 0.32))
		add_b.call("pf.oak",   Vector3(sgn * 4.35, 0.78, 0), Vector3(0.75, 0.28, 0.42), Vector3(0, 0, sgn * 0.58))
	for tz: float in [-1.5, 0.0, 1.5]:
		add_b.call("pf.oak", Vector3(tz, 0.56, 0), Vector3(0.32, 0.08, 1.88))
	add_b.call("pf.reed", Vector3(0.6, 0.74, 0.2), Vector3(0.72, 0.42, 0.68))
	add_b.call("pf.sack", Vector3(-1.0, 0.72, -0.2), Vector3(0.95, 0.34, 0.75))
	return root


## Ceremonial Xanadui Racing Dragon-Boat (sculpted tapered ribbed hull, open cockpit, gilded dragon head & tail!).
static func dragon_boat(parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)
	var add_b := func(mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	var add_c := func(mkey: String, off: Vector3, rt: float, rb: float, h: float, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = 14
		mi.mesh = cm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	# Oak slipway cradle skids with braced chocks (all four on the dry deck: the bow overhangs the slip, clear of its curb)
	for sx: float in [-4.6, -2.2, 0.0, 1.6]:
		add_b.call("pf.walnut", Vector3(sx, 0.14, 0), Vector3(0.32, 0.60, 2.15))
		for cz: float in [-0.72, 0.72]:
			add_b.call("pf.oak", Vector3(sx, 0.48, cz), Vector3(0.28, 0.22, 0.24), Vector3(cz * 0.45, 0, 0))
	# Tapered hollow crimson-and-black lacquered hull (multi-segment sheer + open interior floor & gunwales!)
	var segs_d := [
		[-5.6, 0.56, 0.66, 0.52, -0.26],
		[-4.0, 0.52, 1.24, 0.58, -0.09],
		[-2.0, 0.48, 1.56, 0.62, -0.02],
		[ 0.0, 0.46, 1.66, 0.64,  0.00],
		[ 2.0, 0.48, 1.56, 0.62,  0.02],
		[ 4.0, 0.52, 1.24, 0.58,  0.09],
		[ 5.6, 0.56, 0.66, 0.52,  0.26],
	]
	for sd: Array in segs_d:
		var sx_s := float(sd[0]); var sy_s := float(sd[1]); var sw_s := float(sd[2]); var sh_s := float(sd[3]); var srot := float(sd[4])
		add_b.call("pf.lacquer.b", Vector3(sx_s, sy_s, 0.0), Vector3(2.15, 0.24, sw_s * 0.78), Vector3(0, 0, srot))
		for sgn_z: float in [-1.0, 1.0]:
			add_b.call("pf.lacquer", Vector3(sx_s, sy_s + sh_s * 0.46, sgn_z * (sw_s * 0.44)), Vector3(2.15, sh_s, 0.14), Vector3(sgn_z * -0.18, 0, srot))
			add_b.call("pf.gilt",    Vector3(sx_s, sy_s + sh_s * 0.90, sgn_z * (sw_s * 0.49)), Vector3(2.15, 0.09, 0.16), Vector3(0, 0, srot))
	# Sculpted Curved Gilded Dragon Neck, Horned Head, Open Jaw & Whiskers at Bow (+X)
	add_c.call("pf.lacquer", Vector3( 6.65, 1.48, 0.0), 0.22, 0.30, 1.25, Vector3(0, 0, -0.32))
	add_b.call("pf.gilt",    Vector3( 7.12, 2.08, 0.0), Vector3(0.86, 0.48, 0.48), Vector3(0, 0, -0.10))
	add_b.call("pf.lacquer", Vector3( 7.56, 2.02, 0.0), Vector3(0.50, 0.22, 0.38))
	add_b.call("pf.lacquer", Vector3( 7.46, 1.76, 0.0), Vector3(0.42, 0.14, 0.30), Vector3(0, 0, -0.28))
	for hz: float in [-0.20, 0.20]:
		add_c.call("pf.gilt", Vector3(6.88, 2.58, hz), 0.022, 0.068, 0.72, Vector3(hz * 0.55, 0, 0.34))
		add_c.call("pf.gilt", Vector3(7.42, 2.02, hz * 1.65), 0.015, 0.022, 0.62, Vector3(hz * 2.2, 0, 0.85))
	# Sweeping Curved Crimson & Gilt Sculpted Dragon Tail Crest at Stern (-X, compact & graceful)
	add_c.call("pf.lacquer", Vector3(-6.10, 1.14, 0.0), 0.12, 0.21, 0.80, Vector3(0, 0, 0.62))
	add_c.call("pf.lacquer", Vector3(-6.42, 1.48, 0.0), 0.06, 0.12, 0.46, Vector3(0, 0, 0.30))
	add_b.call("pf.gilt",    Vector3(-6.50, 1.72, 0.0), Vector3(0.30, 0.30, 0.06), Vector3(0, 0, 0.40))
	add_c.call("pf.gilt",    Vector3(-6.58, 1.92, 0.0), 0.02, 0.05, 0.22, Vector3(0, 0, 0.30))
	# Eight pairs of carved oak rowing benches + interior ribs + Ceremonial Prow Race Drum!
	for ti in 8:
		var rx_t := -3.5 + float(ti) * 1.00
		var w_t := 1.42 - absf(rx_t) * 0.09
		add_b.call("pf.oak",   Vector3(rx_t, 0.88, 0.0), Vector3(0.24, 0.08, w_t))
		add_b.call("pf.cedar", Vector3(rx_t, 0.62, 0.0), Vector3(0.08, 0.10, w_t * 0.88))
	add_b.call("pf.carv.w",  Vector3(4.2, 1.24, 0.0), Vector3(0.62, 0.54, 0.62))
	add_c.call("pf.lacquer", Vector3(4.2, 1.72, 0.0), 0.38, 0.38, 0.52, Vector3(0, 0, PI * 0.5))
	add_c.call("pf.parch",   Vector3(4.2, 1.72, 0.0), 0.35, 0.35, 0.55, Vector3(0, 0, PI * 0.5))
	return root


## Wharf Timber Jib Crane with animated boom & hoistable salt crate!
static func wharf_jib_crane(k: RefCounted, parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted) -> Dictionary:
	k.call("bx", "pf.basalt.d", pos + Vector3(0, 0.42, 0), Vector3(2.20, 0.84, 2.20), true)
	k.call("bx", "pf.trav.d",   pos + Vector3(0, 0.88, 0), Vector3(2.36, 0.12, 2.36), false)
	var piv := Node3D.new()
	piv.position = pos + Vector3(0, 0.94, 0)
	piv.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(piv)
	var add_b := func(mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		piv.add_child(mi)
	# Heavy mast, iron strap collars, diagonal jib boom, backstay & winch wheel
	add_b.call("pf.walnut", Vector3(0, 2.75, 0), Vector3(0.46, 5.50, 0.46))
	for iy: float in [0.6, 2.4, 4.6]:
		add_b.call("pf.iron", Vector3(0, iy, 0), Vector3(0.54, 0.16, 0.54))
	add_b.call("pf.cedar",  Vector3(0, 3.85, 2.35), Vector3(0.34, 0.34, 5.85), Vector3(-0.56, 0, 0))
	add_b.call("pf.walnut", Vector3(0, 1.95, 1.35), Vector3(0.24, 0.24, 3.10), Vector3(-0.78, 0, 0))
	add_b.call("pf.iron",   Vector3(0, 5.25, 2.25), Vector3(0.07, 0.07, 4.95), Vector3(0.08, 0, 0))
	# Winch ratchet wheel
	var wmi := MeshInstance3D.new()
	var wtm := TorusMesh.new(); wtm.inner_radius = 0.46; wtm.outer_radius = 0.56; wtm.rings = 18
	wmi.mesh = wtm; wmi.position = Vector3(0.48, 1.25, 0.0); wmi.rotation.z = PI * 0.5
	wmi.layers = lmask; wmi.material_override = mats_ref.call("mat", "pf.brass") as Material
	piv.add_child(wmi)
	# Hanging hemp rope & Erehwon salt-crate (animates up/down on [E]!)
	var rope := MeshInstance3D.new()
	var rcm := CylinderMesh.new(); rcm.top_radius = 0.035; rcm.bottom_radius = 0.035; rcm.height = 3.60; rcm.radial_segments = 8
	rope.mesh = rcm; rope.position = Vector3(0, 3.55, 4.55); rope.layers = lmask
	rope.material_override = mats_ref.call("mat", "pf.reed") as Material
	piv.add_child(rope)
	var crate := Node3D.new()
	crate.position = Vector3(0, 1.75, 4.55)
	piv.add_child(crate)
	var cmi := MeshInstance3D.new()
	var cbm := BoxMesh.new(); cbm.size = Vector3(1.15, 0.92, 1.15)
	cmi.mesh = cbm; cmi.layers = lmask; cmi.material_override = mats_ref.call("mat", "pf.oak") as Material
	crate.add_child(cmi)
	var smi := MeshInstance3D.new()
	var sbm := BoxMesh.new(); sbm.size = Vector3(0.96, 0.24, 0.96)
	smi.mesh = sbm; smi.position = Vector3(0, 0.52, 0); smi.layers = lmask
	smi.material_override = mats_ref.call("mat", "pf.salt") as Material
	crate.add_child(smi)
	return {"pivot": piv, "crate": crate}


## Wired Hydraulic Cacao Screw-Press Rig (auto-loads real xg_cacao_press_rig.glb when LFS checked out,
## else renders museum-grade sculptural Xanadui Hydraulic Screw-Press with animated capstan & platen!).
static func cacao_press_rig(k: RefCounted, parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted) -> Dictionary:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)

	# Check if real Git LFS binary xg_cacao_press_rig.glb is present (> 1 KB)
	var glb_path := ProjectSettings.globalize_path("res://data/stations/xanadu_guilds/xg_cacao_press_rig.glb")
	if FileAccess.file_exists(glb_path) and FileAccess.get_file_as_bytes(glb_path).size() > 1024:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(glb_path, st) == OK:
			var gnode: Node = doc.generate_scene(st)
			if gnode is Node3D:
				root.add_child(gnode)
				return {"root": root, "wheel": gnode, "platen": gnode, "glb": true}

	# Sculptural Procedural Hydraulic Cacao Screw-Press Rig (high-craft fallback!)
	k.call("bx", "pf.basalt.d", pos + Vector3(0, 0.24, 0), Vector3(3.10, 0.48, 2.70), true)
	k.call("bx", "pf.trav.d",   pos + Vector3(0, 0.52, 0), Vector3(2.90, 0.12, 2.50), false)
	var add_b := func(par: Node3D, mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		par.add_child(mi)
	var add_c := func(par: Node3D, mkey: String, off: Vector3, rt: float, rb: float, h: float, rot := Vector3.ZERO, segs := 16) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		par.add_child(mi)

	# Massive mortised smoked-cedar gantry pillars + iron tie-plates + vaulted crown beam
	for sx: float in [-1.18, 1.18]:
		add_b.call(root, "pf.walnut", Vector3(sx, 2.35, 0), Vector3(0.42, 3.60, 0.56))
		add_b.call(root, "pf.iron",   Vector3(sx, 0.85, 0), Vector3(0.48, 0.24, 0.62))
		add_b.call(root, "pf.iron",   Vector3(sx, 3.85, 0), Vector3(0.48, 0.24, 0.62))
		add_b.call(root, "pf.cedar",  Vector3(sx * 0.78, 3.45, 0), Vector3(0.24, 0.86, 0.36), Vector3(0, 0, sx * 0.52))
	add_b.call(root, "pf.walnut", Vector3(0, 4.18, 0), Vector3(3.15, 0.48, 0.66))
	add_b.call(root, "pf.brass",  Vector3(0, 4.18, 0), Vector3(0.76, 0.56, 0.76))

	# Perforated copper hydraulic press basket sitting over golden cacao-butter drip tray!
	add_b.call(root, "pf.copper",    Vector3(0, 0.72, 0.22), Vector3(1.85, 0.24, 1.95))
	add_b.call(root, "pf.cacao.but", Vector3(0, 0.84, 0.46), Vector3(1.52, 0.06, 1.48))
	add_c.call(root, "pf.copper",    Vector3(0, 1.42, 0), 0.64, 0.68, 1.18)
	for ry: float in [1.02, 1.42, 1.82]:
		add_c.call(root, "pf.iron", Vector3(0, ry, 0), 0.69, 0.69, 0.09)
	# Overflowing dark roasted cacao cake heap inside basket & butter spout running into front bucket!
	add_c.call(root, "pf.cacao.dark", Vector3(0, 1.98, 0), 0.56, 0.60, 0.18)
	add_b.call(root, "pf.copper",     Vector3(0, 0.82, 1.32), Vector3(0.26, 0.14, 0.68), Vector3(0.16, 0, 0))
	add_c.call(root, "pf.copper",     Vector3(0, 0.36, 1.78), 0.34, 0.28, 0.68)
	add_c.call(root, "pf.cacao.but",  Vector3(0, 0.68, 1.78), 0.30, 0.30, 0.06)

	# Animated plunging Hydraulic Platen & Gleaming Threaded Brass Leadscrew + Capstan Wheel!
	var platen := Node3D.new()
	platen.position = Vector3(0, 2.38, 0)
	root.add_child(platen)
	add_c.call(platen, "pf.iron",  Vector3(0, 0.0, 0), 0.58, 0.58, 0.22)
	add_c.call(platen, "pf.brass", Vector3(0, 1.05, 0), 0.16, 0.16, 2.15)
	for ti in 8:
		add_c.call(platen, "pf.gilt", Vector3(0, 0.28 + float(ti) * 0.22, 0), 0.21, 0.21, 0.05)

	var wheel := Node3D.new()
	wheel.position = Vector3(0, 2.86, 0)
	root.add_child(wheel)
	var wtm := TorusMesh.new(); wtm.inner_radius = 0.72; wtm.outer_radius = 0.84; wtm.rings = 24
	var wmi := MeshInstance3D.new(); wmi.mesh = wtm; wmi.layers = lmask
	wmi.material_override = mats_ref.call("mat", "pf.brass") as Material
	wheel.add_child(wmi)
	for sp in 4:
		add_b.call(wheel, "pf.bronze.d", Vector3(0, 0, 0), Vector3(1.56, 0.08, 0.09), Vector3(0, float(sp) * PI * 0.25, 0))
	return {"root": root, "wheel": wheel, "platen": platen, "glb": false}


## Rotating Perforated Bronze Cacao Roasting Drum over Blazing Recessed Brick Firebox!
static func cacao_roasting_drum(k: RefCounted, parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)
	var add_b := func(mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	var add_c := func(mkey: String, off: Vector3, rt: float, rb: float, h: float, rot := Vector3.ZERO, segs := 14) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	# Rotated Masonry Furnace Base with REAL Recessed Roaring Open Firebox Arch & Iron Grate Bars (+Z front!)
	add_b.call("pf.basalt.d", Vector3(0.0, 0.14, 0.0), Vector3(2.96, 0.28, 2.24))
	add_b.call("pf.brick.d",  Vector3(0.0, 0.80, -0.32), Vector3(2.84, 1.08, 1.46))   # rear solid brick firebox mass
	for sx: float in [-1.02, 1.02]:
		add_b.call("pf.brick.d", Vector3(sx, 0.72, 0.72), Vector3(0.80, 0.92, 0.68))  # left & right firebox cheeks
	add_b.call("pf.brick.d",  Vector3(0.0, 1.24, 0.72), Vector3(2.84, 0.24, 0.70))    # brick furnace lintel
	add_b.call("pf.trav.d",   Vector3(0.0, 1.40, 0.00), Vector3(2.94, 0.10, 2.20))    # dressed furnace cap slab
	# Recessed dark ash hearth, heaped molten glowing coal mounds & blackened wrought-iron grate bars silhouetted in front!
	add_b.call("pf.basalt.d",  Vector3(0.0, 0.32, 0.68), Vector3(1.22, 0.14, 0.62))
	add_b.call("pf.lacquer.b", Vector3(0.0, 0.74, 0.44), Vector3(1.24, 0.76, 0.10))   # dark sooty rear firebox wall
	add_b.call("pf.ember",     Vector3(0.0, 0.46, 0.66), Vector3(1.12, 0.22, 0.46))
	for em_x: float in [-0.36, -0.10, 0.18, 0.38]:
		var em_mi := MeshInstance3D.new()
		var em_sm := SphereMesh.new(); em_sm.radius = 0.18; em_sm.height = 0.28; em_sm.radial_segments = 10; em_sm.rings = 5
		em_mi.mesh = em_sm; em_mi.position = Vector3(em_x, 0.56 + absf(em_x) * 0.12, 0.62 + (0.06 if em_x > 0.0 else -0.04))
		em_mi.layers = lmask; em_mi.material_override = mats_ref.call("mat", "pf.ember") as Material
		root.add_child(em_mi)
	# Heavy blackened wrought-iron firebox collar frame, horizontal crossbar & bold vertical grate bars!
	add_b.call("pf.lacquer.b", Vector3(0.0, 1.12, 1.08), Vector3(1.46, 0.14, 0.12))
	add_b.call("pf.lacquer.b", Vector3(0.0, 0.34, 1.08), Vector3(1.46, 0.10, 0.12))
	add_b.call("pf.lacquer.b", Vector3(0.0, 0.72, 1.06), Vector3(1.36, 0.065, 0.07))
	for gx: float in [-0.52, -0.26, 0.0, 0.26, 0.52]:
		add_b.call("pf.lacquer.b", Vector3(gx, 0.73, 1.06), Vector3(0.072, 0.74, 0.065))
	# Heavy iron drum cradle piers
	for sx2: float in [-1.24, 1.24]:
		add_b.call("pf.iron", Vector3(sx2, 1.82, 0.06), Vector3(0.24, 0.84, 0.44))
	# Rotating horizontal perforated bronze drum
	var drum := Node3D.new()
	drum.position = Vector3(0, 2.14, 0.06)
	root.add_child(drum)
	var dmi := MeshInstance3D.new()
	var dcm := CylinderMesh.new(); dcm.top_radius = 0.68; dcm.bottom_radius = 0.68; dcm.height = 2.28; dcm.radial_segments = 20
	dmi.mesh = dcm; dmi.rotation.z = PI * 0.5; dmi.layers = lmask
	dmi.material_override = mats_ref.call("mat", "pf.copper") as Material
	drum.add_child(dmi)
	for ri: float in [-0.95, 0.0, 0.95]:
		var bmi := MeshInstance3D.new()
		var bcm := CylinderMesh.new(); bcm.top_radius = 0.72; bcm.bottom_radius = 0.72; bcm.height = 0.12; bcm.radial_segments = 20
		bmi.mesh = bcm; bmi.position = Vector3(ri, 0, 0); bmi.rotation.z = PI * 0.5; bmi.layers = lmask
		bmi.material_override = mats_ref.call("mat", "pf.brass") as Material
		drum.add_child(bmi)
	# Conical brass bean feed hopper cleanly offset FORWARD (+Z = 0.44) clear of the brick exhaust chimney!
	add_c.call("pf.bronze", Vector3(0.0, 3.24, 0.44), 0.54, 0.16, 0.76)
	add_c.call("pf.brass",  Vector3(0.0, 3.62, 0.44), 0.57, 0.57, 0.07)
	add_b.call("pf.iron",   Vector3(-0.62, 3.16, 0.44), Vector3(0.14, 0.08, 0.08), Vector3(0, 0, -0.35))
	add_b.call("pf.iron",   Vector3( 0.62, 3.16, 0.44), Vector3(0.14, 0.08, 0.08), Vector3(0, 0,  0.35))
	# Fine dark-brick exhaust flue hood & banded square chimney stack rising cleanly into ceiling!
	add_b.call("pf.brick.d", Vector3(0.0, 2.34, -0.88), Vector3(1.56, 1.80, 0.92))
	add_b.call("pf.brick.d", Vector3(0.0, 5.68, -0.92), Vector3(1.22, 5.36, 0.84))
	for by: float in [3.20, 4.60, 6.00, 7.40]:
		add_b.call("pf.iron", Vector3(0.0, by, -0.92), Vector3(1.30, 0.10, 0.92))
	# Solid furnace collider
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(2.96, 1.48, 2.24)
	cs.shape = sh; cs.position = Vector3(0.0, 0.74, 0.0); sb.add_child(cs); root.add_child(sb)
	k.call("bx", "pf.brick.d", pos + Vector3(0, 0.02, 0), Vector3(0.02, 0.02, 0.02), false)
	return drum


## 15% Sultan Oil-Licence Dynamo & Flywheel Engine with Recessed Machine Pit & Copper Knife-Switch!
static func oil_dynamo_engine(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int, mats_ref: RefCounted) -> Dictionary:
	# Stepped masonry bedplate flanking a recessed iron-lined flywheel pit (ZERO flywheel clipping!)
	k.call("bx", "pf.basalt.d", pos + Vector3(-2.4, 0.35, 0), Vector3(3.8, 0.70, 3.4), true)
	k.call("bx", "pf.basalt.d", pos + Vector3( 2.8, 0.35, 0), Vector3(2.8, 0.70, 3.4), true)
	k.call("bx", "pf.iron",     pos + Vector3( 0.4, 0.08, -1.65), Vector3(2.2, 0.16, 0.24), true)
	k.call("bx", "pf.iron",     pos + Vector3( 0.4, 0.08,  1.65), Vector3(2.2, 0.16, 0.24), true)

	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	var add_b := func(par: Node3D, mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		par.add_child(mi)
	var add_c := func(par: Node3D, mkey: String, off: Vector3, rt: float, rb: float, h: float, rot := Vector3.ZERO, segs := 18) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		par.add_child(mi)

	# Horizontal riveted Qiblai Fuel-Oil Cylinder & Glowing Amber Firebox Sight-Port
	add_c.call(root, "pf.engine", Vector3(-2.4, 1.95, 0), 1.08, 1.08, 3.45, Vector3(0, 0, PI * 0.5))
	for rx: float in [-3.6, -2.4, -1.2]:
		add_c.call(root, "pf.brass", Vector3(rx, 1.95, 0), 1.13, 1.13, 0.14, Vector3(0, 0, PI * 0.5))
	add_b.call(root, "pf.iron",  Vector3(-4.22, 1.95, 0), Vector3(0.32, 1.68, 1.68))
	add_b.call(root, "pf.ember", Vector3(-4.39, 1.72, 0), Vector3(0.06, 0.72, 0.88))
	# Overhead riveted exhaust stack rising straight through ceiling truss
	add_c.call(root, "pf.iron",   Vector3(-2.6, 5.10, -0.75), 0.34, 0.42, 4.80)
	add_c.call(root, "pf.copper", Vector3(-1.4, 3.45, 0), 0.24, 0.28, 1.25)

	# Giant 3.2 m Spoked Brass & Iron Spinning Flywheel mounted cleanly above pit!
	var fw := Node3D.new()
	fw.position = Vector3(0.45, 1.95, 0)
	root.add_child(fw)
	var rim := MeshInstance3D.new()
	var rtm := TorusMesh.new(); rtm.inner_radius = 1.38; rtm.outer_radius = 1.64; rtm.rings = 32
	rim.mesh = rtm; rim.rotation.z = PI * 0.5; rim.layers = lmask
	rim.material_override = mats_ref.call("mat", "pf.iron") as Material
	fw.add_child(rim)
	var b_rim := MeshInstance3D.new()
	var btm := TorusMesh.new(); btm.inner_radius = 1.28; btm.outer_radius = 1.40; btm.rings = 28
	b_rim.mesh = btm; b_rim.rotation.z = PI * 0.5; b_rim.layers = lmask
	b_rim.material_override = mats_ref.call("mat", "pf.brass") as Material
	fw.add_child(b_rim)
	for sp in 3:
		add_b.call(fw, "pf.brass", Vector3(0, 0, 0), Vector3(0.14 - float(sp) * 0.012, 2.86, 0.16), Vector3(float(sp) * PI / 3.0, 0, 0))
	add_c.call(fw, "pf.brass", Vector3(0, 0, 0), 0.34, 0.34, 0.56, Vector3(0, 0, PI * 0.5))

	# Twin Copper-Wound Dynamo Armatures & Crackling Blue Commutator Arc!
	add_c.call(root, "pf.copper", Vector3(2.85, 1.95, 0), 0.86, 0.86, 1.95, Vector3(0, 0, PI * 0.5))
	add_c.call(root, "pf.iron",   Vector3(2.85, 1.95, 0), 0.94, 0.94, 0.24, Vector3(0, 0, PI * 0.5))
	add_c.call(root, "pf.brass",  Vector3(0.45, 1.95, 0), 0.18, 0.18, 5.40, Vector3(0, 0, PI * 0.5))
	var arc_mat := StandardMaterial3D.new()
	arc_mat.albedo_color = Color(0.42, 0.88, 1.00)
	arc_mat.emission_enabled = true; arc_mat.emission = Color(0.32, 0.84, 1.00)
	arc_mat.emission_energy_multiplier = 3.20
	var arc_mi := MeshInstance3D.new()
	var asm := SphereMesh.new(); asm.radius = 0.24; asm.height = 0.48; asm.radial_segments = 14; asm.rings = 8
	arc_mi.mesh = asm; arc_mi.position = Vector3(3.96, 1.95, 0); arc_mi.layers = lmask
	arc_mi.material_override = arc_mat
	root.add_child(arc_mi)

	# Heavy Overhead Copper Busbars anchored ALL THE WAY East into the x = -28 brick wall bushing plate!
	# Every celadon porcelain insulator is SUSPENDED by rigid iron cross-yokes & vertical hanger rods straight from ceiling girders (y=7.05)!
	for bz: float in [-0.36, 0.36]:
		add_b.call(root, "pf.copper", Vector3(2.85, 3.85, bz), Vector3(0.14, 2.25, 0.14))
		add_b.call(root, "pf.copper", Vector3(6.75, 4.92, bz), Vector3(7.92, 0.14, 0.14))   # x = +2.79 .. +10.71 (reaches brick wall!)
		# Wall-bushing porcelain sleeve penetrating bolted wall plate at x = +10.58 local (world x = -28.42)
		add_c.call(root, "pf.celadon", Vector3(10.48, 4.92, bz), 0.16, 0.16, 0.34, Vector3(0, 0, PI * 0.5))
		for ix: float in [4.2, 6.4, 8.6]:
			add_c.call(root, "pf.celadon", Vector3(ix, 5.18, bz), 0.12, 0.16, 0.36)
			add_b.call(root, "pf.iron",    Vector3(ix, 5.38, bz), Vector3(0.16, 0.08, 0.16))  # insulator iron cap clamp
	for ix2: float in [4.2, 6.4, 8.6]:
		# Horizontal iron suspension yoke spanning both insulators + rigid twin iron hanger rods up to y = 7.60 ceiling deck!
		add_b.call(root, "pf.iron", Vector3(ix2, 5.44, 0.0), Vector3(0.14, 0.10, 1.06))
		add_b.call(root, "pf.iron", Vector3(ix2, 6.52, -0.44), Vector3(0.08, 2.22, 0.08))
		add_b.call(root, "pf.iron", Vector3(ix2, 6.52,  0.44), Vector3(0.08, 2.22, 0.08))
		add_b.call(root, "pf.iron", Vector3(ix2, 7.56,  0.00), Vector3(0.24, 0.12, 1.24))     # bolted ceiling anchor plate
	# Bolted Iron & Brass Wall Bushing Plate anchoring busbars cleanly into the East Powerhouse wall (x = -28.36 world!)
	add_b.call(root, "pf.basalt.d", Vector3(10.60, 4.92, 0.0), Vector3(0.14, 1.18, 1.56))
	add_b.call(root, "pf.brass",    Vector3(10.52, 4.92, 0.0), Vector3(0.06, 0.96, 1.32))
	# Grounded riveted iron busbar gantry tower on dressed stone footing with steel flange & porcelain clamp saddles (cleanly off aisle!)
	add_b.call(root, "pf.trav.d",  Vector3(6.4, 0.22, -1.25), Vector3(0.68, 0.44, 0.68))
	add_b.call(root, "pf.iron",    Vector3(6.4, 0.48, -1.25), Vector3(0.46, 0.08, 0.46))
	add_b.call(root, "pf.iron",    Vector3(6.4, 2.75, -1.25), Vector3(0.20, 4.50, 0.20))
	add_b.call(root, "pf.brass",   Vector3(6.4, 2.20, -1.25), Vector3(0.26, 0.14, 0.26))
	add_b.call(root, "pf.iron",    Vector3(6.4, 4.78, -0.58), Vector3(0.16, 0.16, 1.56))
	add_b.call(root, "pf.iron",    Vector3(6.4, 4.24, -0.92), Vector3(0.12, 0.12, 1.12), Vector3(0.78, 0, 0))
	for cbz_g: float in [-0.36, 0.36]:
		add_c.call(root, "pf.celadon", Vector3(6.4, 4.86, cbz_g), 0.11, 0.13, 0.18)

	# Main Fairground Lamp Knife-Switch Stand (Cross-Zone Link #2!)
	add_b.call(root, "pf.basalt.d", Vector3(4.65, 1.05, 2.85), Vector3(1.15, 2.10, 0.38))
	add_b.call(root, "pf.lacquer.b", Vector3(4.65, 1.25, 3.06), Vector3(0.92, 1.32, 0.08))
	for sw_r: int in 3:   # rows of brass knife switches over celadon fuse blocks, copper bus bars between
		var sw_y := 0.78 + 0.34 * float(sw_r)
		add_b.call(root, "pf.copper", Vector3(4.65, sw_y + 0.13, 3.11), Vector3(0.80, 0.03, 0.02))
		for sw_c: int in 4:
			var sw_x := 4.36 + 0.19 * float(sw_c)
			add_b.call(root, "pf.celadon", Vector3(sw_x, sw_y - 0.06, 3.125), Vector3(0.11, 0.08, 0.05))
			add_b.call(root, "pf.brass", Vector3(sw_x, sw_y + 0.04, 3.13), Vector3(0.025, 0.14, 0.03), Vector3(0.5, 0.0, 0.0))
	add_b.call(root, "pf.brass",    Vector3(4.65, 2.16, 2.85), Vector3(1.48, 0.10, 0.42))   # twin gauge shelf!
	var lever := Node3D.new()
	lever.position = Vector3(4.65, 1.15, 3.12)
	root.add_child(lever)
	add_b.call(lever, "pf.copper",  Vector3(-0.18, 0.32, 0.12), Vector3(0.08, 0.68, 0.08))
	add_b.call(lever, "pf.copper",  Vector3( 0.18, 0.32, 0.12), Vector3(0.08, 0.68, 0.08))
	add_b.call(lever, "pf.lacquer", Vector3( 0.00, 0.68, 0.16), Vector3(0.56, 0.12, 0.12))
	return {"flywheel": fw, "lever": lever, "arc_mat": arc_mat}


## Sculpted Organic Domesticated Pack-Glyptodont (armored dome carapace, pack-saddle, sulfur panniers!).
static func sculpted_glyptodont(parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted, scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0); root.scale = Vector3.ONE * scale_k
	parent.add_child(root)
	var add_s := func(mkey: String, off: Vector3, sc: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 16; sm.rings = 8
		mi.mesh = sm; mi.position = off; mi.scale = sc; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	var add_c := func(mkey: String, off: Vector3, rt: float, rb: float, h: float, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = 10
		mi.mesh = cm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	# Heavy tessellated domed osteoderm carapace + sculpted girth rim
	add_s.call("pf.glypt.shell", Vector3(0.0, 0.86, 0.0), Vector3(0.74, 0.62, 1.08))
	add_c.call("pf.trav.d",      Vector3(0.0, 0.66, 0.0), 0.78, 0.80, 0.14)
	# Four thick columnar armored legs grounded at y = 0.0
	for lx: float in [-0.42, 0.42]:
		for lz: float in [-0.56, 0.56]:
			add_c.call("pf.mule.hide", Vector3(lx, 0.28, lz), 0.15, 0.18, 0.56)
	# Armored head-shield, blunt snout & ears (+Z forward)
	add_s.call("pf.mule.hide",   Vector3(0.0, 0.66, 1.18), Vector3(0.28, 0.26, 0.36))
	add_s.call("pf.glypt.shell", Vector3(0.0, 0.78, 1.12), Vector3(0.24, 0.12, 0.26))
	# Ringed armored tail (-Z aft)
	for ti in 4:
		var t := float(ti)
		add_s.call("pf.glypt.shell", Vector3(0.0, 0.52 - t * 0.08, -1.06 - t * 0.24), Vector3(0.18 - t * 0.028, 0.16 - t * 0.022, 0.18))
	# Leather harness blanket & twin highland sulfur/wax pack-panniers
	add_s.call("pf.rug", Vector3(0.0, 1.14, 0.0), Vector3(0.68, 0.38, 0.66))
	for px: float in [-0.74, 0.74]:
		var pmi := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(0.32, 0.44, 0.66)
		pmi.mesh = pbm; pmi.position = Vector3(px, 1.02, 0.0); pmi.layers = lmask
		pmi.material_override = mats_ref.call("mat", "pf.leather") as Material
		root.add_child(pmi)
		var smi := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(0.24, 0.16, 0.52)
		smi.mesh = sbm; smi.position = Vector3(px, 1.28, 0.0); smi.layers = lmask
		smi.material_override = mats_ref.call("mat", "pf.sulfur") as Material
		root.add_child(smi)
	return root


## Sculpted Organic Highland Pack-Mule (barrel torso, arched neck, long mule ears, hearth-wax packs!).
static func sculpted_pack_mule(parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted, scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0); root.scale = Vector3.ONE * scale_k
	parent.add_child(root)
	var add_s := func(mkey: String, off: Vector3, sc: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 14; sm.rings = 7
		mi.mesh = sm; mi.position = off; mi.scale = sc; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	var add_c := func(mkey: String, off: Vector3, rt: float, rb: float, h: float, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = 10
		mi.mesh = cm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	# Barrel torso & four slender grounded legs with dark hooves
	add_s.call("pf.mule.hide", Vector3(0.0, 1.08, 0.0), Vector3(0.34, 0.36, 0.78))
	for lx: float in [-0.20, 0.20]:
		for lz: float in [-0.50, 0.50]:
			add_c.call("pf.mule.hide", Vector3(lx, 0.48, lz), 0.068, 0.052, 0.88)
			add_c.call("pf.lacquer.b", Vector3(lx, 0.06, lz), 0.058, 0.066, 0.12)
	# Arched neck, head, muzzle & distinctive tall mule ears!
	add_c.call("pf.mule.hide", Vector3(0.0, 1.44, 0.68), 0.14, 0.20, 0.62, Vector3(0.55, 0, 0))
	add_s.call("pf.mule.hide", Vector3(0.0, 1.66, 0.96), Vector3(0.14, 0.15, 0.28), Vector3(0.38, 0, 0))
	for ez: float in [-0.08, 0.08]:
		add_c.call("pf.mule.hide", Vector3(ez, 1.92, 0.84), 0.015, 0.042, 0.28, Vector3(-0.22, 0, -ez * 1.4))
	# Flowing tail & strapped Dalab hearth-wax saddlebags
	add_c.call("pf.walnut", Vector3(0.0, 0.86, -0.82), 0.04, 0.07, 0.58, Vector3(-0.28, 0, 0))
	add_s.call("pf.awning.saf", Vector3(0.0, 1.24, -0.02), Vector3(0.38, 0.28, 0.48))
	for px: float in [-0.42, 0.42]:
		var pmi := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(0.24, 0.42, 0.54)
		pmi.mesh = pbm; pmi.position = Vector3(px, 1.12, -0.02); pmi.layers = lmask
		pmi.material_override = mats_ref.call("mat", "pf.sack") as Material
		root.add_child(pmi)
	return root


## Spoked Thalaba Highland Sulfur-Wagon!
static func highland_ox_wagon(k: RefCounted, parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)
	var add_b := func(mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	# Slatted wooden cargo bed + sulfur blocks + hearth-wax crates
	add_b.call("pf.walnut", Vector3(0, 0.86, 0), Vector3(1.88, 0.14, 3.60))
	for sx: float in [-0.90, 0.90]:
		add_b.call("pf.cedar", Vector3(sx, 1.32, 0), Vector3(0.10, 0.84, 3.56))
	add_b.call("pf.cedar",  Vector3(0, 1.32, -1.74), Vector3(1.88, 0.84, 0.10))
	add_b.call("pf.sulfur", Vector3(-0.36, 1.24, -0.55), Vector3(0.76, 0.62, 1.15))
	add_b.call("pf.wax",    Vector3( 0.38, 1.22,  0.52), Vector3(0.72, 0.56, 1.10))
	add_b.call("pf.sack",   Vector3(-0.30, 1.24,  0.72), Vector3(0.70, 0.54, 0.95))
	# Four spoked iron-rimmed wagon wheels grounded cleanly at y = 0.0!
	for wx: float in [-1.04, 1.04]:
		for wz: float in [-1.12, 1.12]:
			var w := Node3D.new(); w.position = Vector3(wx, 0.56, wz); root.add_child(w)
			var rmi := MeshInstance3D.new()
			var tm := TorusMesh.new(); tm.inner_radius = 0.48; tm.outer_radius = 0.56; tm.rings = 20
			rmi.mesh = tm; rmi.rotation.z = PI * 0.5; rmi.layers = lmask
			rmi.material_override = mats_ref.call("mat", "pf.iron") as Material
			w.add_child(rmi)
			for sp in 4:
				add_b.call("pf.oak", Vector3(wx, 0.56, wz), Vector3(0.06, 0.98, 0.07), Vector3(float(sp) * PI * 0.25, 0, 0))
	# Shaft poles pitched downward so unhitched tips rest naturally on yard paving (ZERO hovering shafts!)
	for px: float in [-0.46, 0.46]:
		add_b.call("pf.walnut", Vector3(px, 0.42, 2.52), Vector3(0.09, 0.09, 1.98), Vector3(0.38, 0, 0))
	# Solid wagon collider
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(2.2, 1.6, 3.8)
	cs.shape = sh; cs.position = Vector3(0, 0.85, 0); sb.add_child(cs); root.add_child(sb)
	k.call("bx", "pf.walnut", pos + Vector3(0, 0.02, 0), Vector3(0.02, 0.02, 0.02), false)
	return root


## ONE OBJECT MET THREE TIMES: Wax-Stamped Green-Glass Phēr Plum-Brandy Flagon Cluster!
static func brandy_flagon_cluster(k: RefCounted, pos: Vector3, count := 3, scraped := false) -> void:
	var offs: Array[Vector2] = [Vector2(0, 0), Vector2(0.24, 0.12), Vector2(-0.22, 0.16), Vector2(0.08, -0.24), Vector2(-0.26, -0.14), Vector2(0.32, -0.12)]
	for i in mini(count, offs.size()):
		var p := pos + Vector3(offs[i].x, 0.0, offs[i].y)
		var prof: Array[Vector2] = [
			Vector2(0.095, 0.00), Vector2(0.115, 0.16), Vector2(0.105, 0.28),
			Vector2(0.044, 0.36), Vector2(0.040, 0.44), Vector2(0.052, 0.47),
		]
		k.call("lathe_at", "pf.glass.grn", Vector2(p.x, p.z), prof, 12, p.y)
		# Crisp scarlet Sultanate excise wax seal (or smaller half-scraped seal!)
		var seal_r := 0.036 if scraped else 0.054
		k.call("cyl", "pf.wax.red", p + Vector3(0, 0.48, 0), seal_r, 0.06, 10, false)


## Sculpted Sleek Continuous Wooden Smuggler's Longtail Skiff with Hollow Ribbed Hull, Oars & Contraband Cargo!
static func smuggler_skiff(parent: Node3D, pos: Vector3, yaw_deg: float, lmask: int, mats_ref: RefCounted) -> Node3D:
	var root := Node3D.new()
	root.position = pos; root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(root)
	var add_b := func(mkey: String, off: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	var add_c := func(mkey: String, off: Vector3, rt: float, rb: float, h: float, rot := Vector3.ZERO, segs := 12) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		root.add_child(mi)
	# Continuous flush-jointed wooden longtail hull: flat oak sole + unbroken midship strakes + sleek tapered bow/stern cheeks!
	add_b.call("pf.walnut", Vector3(0.0, 0.14, 0.0), Vector3(5.20, 0.16, 1.56))
	add_b.call("pf.oak",    Vector3(0.0, 0.24, 0.0), Vector3(5.05, 0.06, 1.38))
	for side: float in [-1.0, 1.0]:
		# Continuous unbroken midship side strake & varnished cedar gunwale
		add_b.call("pf.walnut", Vector3(0.0, 0.48, side * 0.78), Vector3(5.20, 0.56, 0.10), Vector3(side * -0.10, 0.0, 0.0))
		add_b.call("pf.cedar",  Vector3(0.0, 0.77, side * 0.82), Vector3(5.26, 0.09, 0.14))
		# Sleek inward-converging bow (+X) & stern (-X) strakes meeting cleanly at pointed stemposts!
		for end_s: float in [-1.0, 1.0]:
			add_b.call("pf.walnut", Vector3(end_s * 3.38, 0.52, side * 0.42), Vector3(1.88, 0.56, 0.10), Vector3(side * -0.08, end_s * side * 0.41, end_s * -0.04))
			add_b.call("pf.cedar",  Vector3(end_s * 3.38, 0.80, side * 0.45), Vector3(1.92, 0.09, 0.13), Vector3(0.0, end_s * side * 0.41, end_s * -0.04))
	# Flush triangular-look bow & stern foredecks + curved high dark-cedar stemposts!
	for end_s2: float in [-1.0, 1.0]:
		add_b.call("pf.walnut", Vector3(end_s2 * 3.12, 0.20, 0.0), Vector3(1.30, 0.16, 0.92))
		add_b.call("pf.cedar",  Vector3(end_s2 * 3.42, 0.76, 0.0), Vector3(1.36, 0.07, 0.78))
		add_b.call("pf.walnut", Vector3(end_s2 * 4.24, 0.82, 0.0), Vector3(0.24, 0.86, 0.20), Vector3(0, 0, end_s2 * -0.34))
		add_c.call("pf.brass",  Vector3(end_s2 * 4.40, 1.24, 0.0), 0.08, 0.09, 0.14)
	# Visible Interior Oak Hull Ribs & Three Carved Rowing Bench Thwarts
	for rx_s: float in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		add_b.call("pf.oak", Vector3(rx_s, 0.30, 0.0), Vector3(0.08, 0.10, 1.36))
	for tx_s: float in [-1.95, 0.05, 1.95]:
		add_b.call("pf.cedar", Vector3(tx_s, 0.66, 0.0), Vector3(0.30, 0.07, 1.48))
	# Two Carved Cedar Rowing Oars resting neatly along starboard gunwale!
	for oi in 2:
		var oz := 0.44 - float(oi) * 0.16
		add_c.call("pf.cedar", Vector3(0.15, 0.76, oz), 0.032, 0.032, 3.60, Vector3(0, 0.05, PI * 0.5), 8)
		add_b.call("pf.oak",   Vector3(-1.72, 0.76, oz + 0.09), Vector3(0.76, 0.04, 0.16), Vector3(0.16, 0.05, 0))
	# Coiled Hemp Mooring Rope at Bow + Strapped Contraband Oak Brandy Crates & Emerald Flagon Necks Amidships!
	add_c.call("pf.reed",       Vector3(3.15, 0.88, 0.0), 0.22, 0.26, 0.16)
	add_b.call("pf.oak",        Vector3(-1.05, 0.56, -0.04), Vector3(1.18, 0.56, 0.88))
	add_b.call("pf.iron",       Vector3(-1.05, 0.56, -0.04), Vector3(1.22, 0.10, 0.92))
	add_b.call("pf.oak",        Vector3( 1.05, 0.54,  0.04), Vector3(1.06, 0.50, 0.84))
	add_b.call("pf.sack",       Vector3(-0.98, 0.88, -0.04), Vector3(1.12, 0.12, 0.82), Vector3(0, 0.08, 0.04))
	for fi_s in 3:
		add_c.call("pf.glass.grn", Vector3(0.84 + float(fi_s) * 0.22, 0.92, 0.04), 0.05, 0.09, 0.34)
		add_c.call("pf.wax.red",   Vector3(0.84 + float(fi_s) * 0.22, 1.10, 0.04), 0.048, 0.048, 0.05)
	return root


## Lush Warm-Humid Cfa Branching Lakeside Plane/Fig Tree & Giant Swīṭ Siṭrīm Reed Clump!
static func lakeside_tree(k: RefCounted, pos: Vector3, scale_k := 1.0) -> void:
	# Carved octagonal travertine planter ring & dark soil bed grounding the tree organically
	k.call("cyl", "pf.trav.d", pos + Vector3(0, 0.14 * scale_k, 0), 0.78 * scale_k, 0.28 * scale_k, 8, true)
	k.call("cyl", "pf.bark",   pos + Vector3(0, 0.26 * scale_k, 0), 0.64 * scale_k, 0.08 * scale_k, 8, false)
	# Flared organic gnarled bark trunk rising to multi-limb fork at y = 1.95 m
	var tprof: Array[Vector2] = [
		Vector2(0.36 * scale_k, 0.0), Vector2(0.26 * scale_k, 0.52 * scale_k),
		Vector2(0.20 * scale_k, 1.35 * scale_k), Vector2(0.22 * scale_k, 2.05 * scale_k),
		Vector2(0.12 * scale_k, 2.65 * scale_k),
	]
	k.call("lathe_at", "pf.bark", Vector2(pos.x, pos.z), tprof, 10, pos.y + 0.18 * scale_k)
	k.call("cyl", "pf.bark", pos + Vector3(0, 1.25 * scale_k, 0), 0.19 * scale_k, 2.10 * scale_k, 8, true)
	# Four rising angled upper bark branches feeding into rounded irregular leaf boughs!
	for br: Array in [
		[Vector3( 0.42, 2.38,  0.16), Vector3(0.66, 0.15, 0.16)],
		[Vector3(-0.44, 2.48, -0.22), Vector3(0.68, 0.15, 0.16)],
		[Vector3( 0.16, 2.42, -0.44), Vector3(0.16, 0.15, 0.66)],
		[Vector3(-0.18, 2.52,  0.42), Vector3(0.16, 0.15, 0.64)],
	]:
		k.call("bx", "pf.bark", pos + (br[0] as Vector3) * scale_k, (br[1] as Vector3) * scale_k, false)
	# 13 Asymmetric Rounded Organic Foliage Clusters (spherical-tapered profiles -> zero flat stacked pancakes!)
	for d: Array in [
		[Vector3( 0.08, 3.65, -0.06), 1.05, 1.85, "pf.leaf"],
		[Vector3( 1.08, 3.12,  0.44), 0.92, 1.56, "pf.leaf.d"],
		[Vector3(-1.02, 3.24, -0.42), 0.96, 1.62, "pf.leaf"],
		[Vector3( 0.46, 3.04, -0.98), 0.88, 1.48, "pf.leaf.d"],
		[Vector3(-0.48, 3.16,  0.96), 0.90, 1.52, "pf.leaf"],
		[Vector3(-0.74, 3.92,  0.48), 0.84, 1.44, "pf.leaf.d"],
		[Vector3( 0.78, 3.86, -0.48), 0.82, 1.42, "pf.leaf"],
		[Vector3( 1.24, 2.74, -0.36), 0.68, 1.18, "pf.leaf"],
		[Vector3(-1.14, 2.78,  0.42), 0.70, 1.22, "pf.leaf.d"],
		[Vector3(-0.16, 4.42,  0.08), 0.74, 1.32, "pf.leaf"],
		[Vector3( 0.42, 4.18,  0.56), 0.64, 1.14, "pf.leaf.d"],
		[Vector3(-0.56, 3.56, -0.78), 0.68, 1.18, "pf.leaf.d"],
		[Vector3( 0.88, 3.42,  0.86), 0.62, 1.10, "pf.leaf"],
	]:
		var off: Vector3 = (d[0] as Vector3) * scale_k
		var r: float = float(d[1]) * scale_k; var h: float = float(d[2]) * scale_k
		var prof: Array[Vector2] = [
			Vector2(r * 0.14, 0.00), Vector2(r * 0.70, h * 0.20), Vector2(r * 0.98, h * 0.44),
			Vector2(r * 0.96, h * 0.66), Vector2(r * 0.68, h * 0.86), Vector2(r * 0.12, h),
		]
		k.call("lathe_at", str(d[3]), Vector2(pos.x + off.x, pos.z + off.z), prof, 9, pos.y + off.y - h * 0.50)


static func reed_clump(k: RefCounted, pos: Vector3, scale_k := 1.0, parent: Node3D = null, lmask := 0, mats_ref: RefCounted = null) -> void:
	if parent != null and mats_ref != null:
		for ri in 9:
			var a := float(ri) * TAU / 9.0 + 0.35
			var rr := (0.14 + 0.18 * float(ri % 3)) * scale_k
			var h := (1.55 + 0.36 * float(ri % 4)) * scale_k
			var tilt := deg_to_rad(8.0 + 4.5 * float(ri % 3))
			var stalk := Node3D.new()
			stalk.position = pos + Vector3(cos(a) * rr, 0.0, sin(a) * rr)
			stalk.rotation = Vector3(sin(a) * tilt, a, -cos(a) * tilt)
			parent.add_child(stalk)
			var smi := MeshInstance3D.new()
			var scm := CylinderMesh.new(); scm.top_radius = 0.012 * scale_k; scm.bottom_radius = 0.044 * scale_k; scm.height = h; scm.radial_segments = 6
			smi.mesh = scm; smi.position.y = h * 0.5; smi.layers = lmask
			smi.material_override = mats_ref.call("mat", "pf.reed.grn" if ri % 2 == 0 else "pf.leaf.d") as Material
			stalk.add_child(smi)
			if ri % 2 == 0:
				var cmi := MeshInstance3D.new()
				var ccm := CylinderMesh.new(); ccm.top_radius = 0.042 * scale_k; ccm.bottom_radius = 0.052 * scale_k; ccm.height = 0.24 * scale_k; ccm.radial_segments = 6
				cmi.mesh = ccm; cmi.position.y = h * 0.86; cmi.layers = lmask
				cmi.material_override = mats_ref.call("mat", "pf.bark") as Material
				stalk.add_child(cmi)
		return
	for ri in 7:
		var a := float(ri) * TAU / 7.0
		var rr := (0.18 + 0.16 * float(ri % 2)) * scale_k
		var h := (1.85 + 0.42 * float(ri % 3)) * scale_k
		var rp := pos + Vector3(cos(a) * rr, h * 0.5, sin(a) * rr)
		k.call("cyl", "pf.reed.grn" if ri % 2 == 0 else "pf.leaf.d", rp, 0.044 * scale_k, h, 6, false)
		k.call("cyl", "pf.bark", rp + Vector3(0, h * 0.44, 0), 0.056 * scale_k, 0.26 * scale_k, 6, false)


## Carved Desk / Trestle Table / Stools / Chests (REAL under-table knee space -> ZERO seated clipping!).
static func writing_desk(k: RefCounted, pos: Vector3, length := 2.4) -> void:
	for sx: float in [-length * 0.44, length * 0.44]:
		for sz: float in [-0.36, 0.36]:
			k.call("bx", "pf.walnut", pos + Vector3(sx, 0.38, sz), Vector3(0.10, 0.76, 0.10), false)
	k.call("bx", "pf.cedar", pos + Vector3(0, 0.79, 0), Vector3(length, 0.08, 0.92), true)
	k.call("bx", "pf.brass", pos + Vector3(0, 0.79, 0), Vector3(length + 0.04, 0.03, 0.96), false)
	k.call("bx", "pf.parch", pos + Vector3(-0.32, 0.85, 0.04), Vector3(0.56, 0.03, 0.40), false)
	k.call("cyl", "pf.brass", pos + Vector3( 0.74, 0.92, -0.18), 0.06, 0.16, 10, false)


static func low_stool(k: RefCounted, pos: Vector3, width := 1.25, cushion_mat := "pf.saffron.c") -> void:
	for sx: float in [-width * 0.40, width * 0.40]:
		k.call("bx", "pf.walnut", pos + Vector3(sx, 0.21, 0), Vector3(0.12, 0.42, 0.44), true)
	k.call("bx", "pf.cedar",   pos + Vector3(0, 0.44, 0), Vector3(width, 0.07, 0.48), true)
	k.call("bx", cushion_mat,  pos + Vector3(0, 0.50, 0), Vector3(width - 0.08, 0.07, 0.42), false)


## Sculpted Xanadui Divan with Cylindrical Brocade Bolsters & Gilt End-Tassels (replaces brick pillows!).
static func bolstered_divan(k: RefCounted, parent: Node3D, pos: Vector3, width := 3.0, cushion_mat := "pf.saffron.c",
		bolster_mat := "pf.velvet", lmask := 1 << 19, mats_ref: RefCounted = null) -> void:
	low_stool(k, pos, width, cushion_mat)
	k.call("bx", "pf.carv.w", pos + Vector3(0, 0.36, 0), Vector3(width - 0.16, 0.09, 0.46), false)
	if mats_ref == null:
		return
	for sgn: float in [-1.0, 1.0]:
		var bx := pos.x + sgn * (width * 0.5 - 0.26)
		var bmi := MeshInstance3D.new()
		var bcm := CylinderMesh.new(); bcm.top_radius = 0.115; bcm.bottom_radius = 0.115; bcm.height = 0.42; bcm.radial_segments = 14
		bmi.mesh = bcm; bmi.position = Vector3(bx, pos.y + 0.635, pos.z); bmi.rotation.x = PI * 0.5; bmi.layers = lmask
		bmi.material_override = mats_ref.call("mat", bolster_mat) as Material
		parent.add_child(bmi)
		for ez: float in [-0.22, 0.22]:
			var tmi := MeshInstance3D.new()
			var tsm := SphereMesh.new(); tsm.radius = 0.045; tsm.height = 0.09; tsm.radial_segments = 8; tsm.rings = 4
			tmi.mesh = tsm; tmi.position = Vector3(bx, pos.y + 0.635, pos.z + ez); tmi.layers = lmask
			tmi.material_override = mats_ref.call("mat", "pf.gilt") as Material
			parent.add_child(tmi)


## Sculpted Hammered-Bronze Tripod Pedestal Incense Brazier with Fluted Bowl & Glowing Charcoal Bed!
static func brass_brazier(k: RefCounted, pos: Vector3, z: Node3D = null, lmask := -1) -> void:
	k.call("cyl", "pf.basalt.d", pos + Vector3(0.0, 0.05, 0.0), 0.38, 0.10, 12, true)
	if z != null:
		if KMeshyProps.place(z, "meshy_xanadu_incense_brazier", pos + Vector3(0.0, 0.10, 0.0), 0.0, 1.00, true, false, lmask) != null:
			return
	for li in 3:
		var a := float(li) * TAU / 3.0
		k.call("cyl", "pf.bronze.d", pos + Vector3(cos(a) * 0.24, 0.36, sin(a) * 0.24), 0.036, 0.56, 8, false)
	var bprof: Array[Vector2] = [
		Vector2(0.14, 0.56), Vector2(0.24, 0.62), Vector2(0.42, 0.78),
		Vector2(0.46, 0.88), Vector2(0.38, 0.92), Vector2(0.32, 0.84),
	]
	k.call("lathe_at", "pf.bronze", Vector2(pos.x, pos.z), bprof, 16, pos.y)
	k.call("cyl", "pf.gilt",  pos + Vector3(0.0, 0.89, 0.0), 0.44, 0.04, 16, false)
	k.call("cyl", "pf.ember", pos + Vector3(0.0, 0.84, 0.0), 0.30, 0.08, 12, false)


## Carved Walnut & Brass Customs Verification Duty Booth (counter, bronze teller grille, pitched cedar hood & scales!).
static func customs_duty_booth(k: RefCounted, pos: Vector3, yaw_sign := 1.0) -> void:
	# Stepped travertine plinth & solid carved walnut counter desk
	k.call("bx", "pf.trav.d", pos + Vector3(0, 0.08, 0), Vector3(3.20, 0.16, 2.20), true)
	k.call("bx", "pf.carv.w", pos + Vector3(0, 0.60, 0.68 * yaw_sign), Vector3(3.04, 0.92, 0.62), true)
	k.call("bx", "pf.cedar",  pos + Vector3(0, 1.08, 0.68 * yaw_sign), Vector3(3.20, 0.09, 0.82), true)
	k.call("bx", "pf.brass",  pos + Vector3(0, 1.08, 0.68 * yaw_sign), Vector3(3.24, 0.03, 0.86), false)
	# Four corner turned walnut booth posts + low side wainscot panels
	for px: float in [-1.42, 1.42]:
		for pz: float in [-0.88, 0.88]:
			k.call("bx", "pf.walnut", pos + Vector3(px, 1.48, pz), Vector3(0.16, 2.80, 0.16), true)
		k.call("bx", "pf.carv.w", pos + Vector3(px, 0.60, 0.0), Vector3(0.14, 0.92, 1.66), true)
	# Bronze teller grille bars over the counter window (open pass-through slot below!)
	for gx: float in [-1.10, -0.78, -0.46, 0.46, 0.78, 1.10]:
		k.call("cyl", "pf.brass", pos + Vector3(gx, 1.98, 0.88 * yaw_sign), 0.022, 1.18, 6, false)
	k.call("bx", "pf.walnut", pos + Vector3(0, 1.46, 0.88 * yaw_sign), Vector3(2.96, 0.08, 0.12), false)
	k.call("bx", "pf.walnut", pos + Vector3(0, 2.62, 0.88 * yaw_sign), Vector3(2.96, 0.14, 0.16), false)
	# Carved cedar booth canopy frieze & gilt crest trim
	k.call("bx", "pf.cedar",  pos + Vector3(0, 2.94, 0.0), Vector3(3.36, 0.24, 2.36), false)
	k.call("bx", "pf.gilt",   pos + Vector3(0, 3.08, 0.0), Vector3(3.12, 0.08, 2.12), false)
	# Ledger, wax pot & brass balance scale right on the duty counter!
	k.call("bx",  "pf.lacquer", pos + Vector3(-0.76, 1.16, 0.68 * yaw_sign), Vector3(0.46, 0.07, 0.36), false)
	k.call("bx",  "pf.parch",   pos + Vector3(-0.76, 1.21, 0.68 * yaw_sign), Vector3(0.42, 0.03, 0.32), false)
	k.call("cyl", "pf.brass",   pos + Vector3( 0.74, 1.36, 0.68 * yaw_sign), 0.032, 0.48, 8, false)
	k.call("bx",  "pf.brass",   pos + Vector3( 0.74, 1.56, 0.68 * yaw_sign), Vector3(0.56, 0.03, 0.03), false)
	k.call("cyl", "pf.wax.red", pos + Vector3( 0.10, 1.18, 0.68 * yaw_sign), 0.08, 0.09, 10, false)


static func archival_chest(k: RefCounted, pos: Vector3, wood_m := "pf.oak", trim_m := "pf.bronze", z: Node3D = null, lmask := -1, yaw := 0.0) -> void:
	if z != null:
		if KMeshyProps.place(z, "meshy_xanadu_bullion_coffer", pos, yaw, 0.78, true, true, lmask) != null:
			return
	k.call("bx", wood_m, pos + Vector3(0, 0.34, 0), Vector3(1.16, 0.68, 0.68), true)
	k.call("bx", wood_m, pos + Vector3(0, 0.72, 0), Vector3(1.22, 0.10, 0.74), false)
	for sx: float in [-0.42, 0.0, 0.42]:
		k.call("bx", trim_m, pos + Vector3(sx, 0.38, 0), Vector3(0.08, 0.76, 0.76), false)
	k.call("bx", "pf.gilt", pos + Vector3(0, 0.54, 0.38), Vector3(0.18, 0.16, 0.05), false)


## Realistic 0.44 m Hammered Copper-Brass Xanadui Tea Samovar on Ornate Tray + Celadon Tea Cups & Ceramic Platter!
static func tea_samovar(k: RefCounted, pos: Vector3, z: Node3D = null, lmask := -1) -> void:
	var _meshy_sam: Node3D = null
	if z != null:
		_meshy_sam = KMeshyProps.place(z, "meshy_xanadu_copper_samovar", pos, 0.0, 0.54, true, false, lmask)
	if _meshy_sam == null:
		# Chased brass serving tray resting cleanly on tabletop
		k.call("cyl", "pf.bronze", pos + Vector3(0.0, 0.016, 0.0), 0.32, 0.024, 16, false)
		# Slender waisted copper-and-brass samovar urn (0.44 m tall — realistic tabletop scale!)
		var prof: Array[Vector2] = [
			Vector2(0.105, 0.024), Vector2(0.072, 0.085), Vector2(0.128, 0.190),
			Vector2(0.118, 0.290), Vector2(0.068, 0.355), Vector2(0.092, 0.405), Vector2(0.024, 0.445),
		]
		k.call("lathe_at", "pf.copper", Vector2(pos.x, pos.z), prof, 16, pos.y)
		k.call("cyl", "pf.brass", pos + Vector3(0.0, 0.355, 0.0), 0.082, 0.036, 12, false)   # crown collar
		k.call("bx",  "pf.brass", pos + Vector3(0.0, 0.245, 0.0), Vector3(0.30, 0.028, 0.032), false) # twin loop handles
		k.call("bx",  "pf.brass", pos + Vector3(0.0, 0.165, 0.145), Vector3(0.028, 0.032, 0.10), false) # front pouring tap
	# Four delicate celadon tea cups & glazed ceramic flatbread/roast sharing platter
	for c_off: Vector3 in [Vector3(-0.36, 0.045, 0.16), Vector3(0.36, 0.045, 0.16), Vector3(-0.24, 0.045, -0.18), Vector3(0.28, 0.045, -0.16)]:
		k.call("cyl", "pf.celadon", pos + c_off, 0.048, 0.075, 10, false)
	k.call("cyl", "pf.terra", pos + Vector3(-0.78, 0.024, 0.02), 0.22, 0.036, 14, false)
	k.call("cyl", "pf.ochre", pos + Vector3(-0.78, 0.056, 0.02), 0.16, 0.032, 12, false)
	k.call("cyl", "pf.terra", pos + Vector3( 0.78, 0.024, 0.00), 0.20, 0.036, 14, false)
	k.call("bx",  "pf.cacao.dark", pos + Vector3(0.78, 0.068, 0.00), Vector3(0.24, 0.055, 0.14), false)


static func stacked_barrels_and_crates(k: RefCounted, pos: Vector3, commodity := "pf.salt") -> void:
	k.call("bx",  "pf.oak",    pos + Vector3(0.0, 0.42, 0.0), Vector3(0.92, 0.84, 0.84), true)
	k.call("bx",  "pf.leather",pos + Vector3(0.0, 0.42, 0.0), Vector3(0.96, 0.08, 0.88), false)
	k.call("bx",  "pf.oak",    pos + Vector3(1.02, 0.36, 0.08), Vector3(0.82, 0.72, 0.76), true)
	k.call("bx",  "pf.leather",pos + Vector3(1.02, 0.36, 0.08), Vector3(0.86, 0.08, 0.80), false)
	k.call("bx",  commodity,   pos + Vector3(0.0, 0.96, 0.0), Vector3(0.72, 0.24, 0.68), false)
	k.call("cyl", "pf.oak",    pos + Vector3(-0.92, 0.44, 0.12), 0.32, 0.88, 12, true)
	k.call("cyl", "pf.iron",   pos + Vector3(-0.92, 0.22, 0.12), 0.34, 0.06, 12, false)
	k.call("cyl", "pf.iron",   pos + Vector3(-0.92, 0.66, 0.12), 0.34, 0.06, 12, false)
