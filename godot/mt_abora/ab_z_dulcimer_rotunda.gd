extends RefCounted
## ZONE V: ab_dulcimer_rotunda — CANTILEVERED PARABOLIC CEDAR-RIBBED DULCIMER ROTUNDA (y = 0.0 m)!
## Hovering straight out over Mt. Abora's 640 m extinct volcanic Crater Lake ("Mirror of the Dome in Air"):
##   - Massive stepped basalt cliff corbel buttresses & dressed ruddy-tuff relieving arches carrying the
##     cantilevered floor slab cleanly down to the -8.4 m caldera cliff face!
##   - Weatherproof verdigris copper-slate exterior parabolic roof shell + bronze standing-seam ribs
##     cleanly layered +26 cm OUTSIDE the warm Himalayan cedar interior acoustic vault!
##   - True OPEN FRAMED GLAZIER PRISM ROOF OCULUS in the vault crown directly over the Grand Dulcimer,
##     emitting a capless silky volumetric prism shaft down onto the 7-Bridge Summit Dulcimer!
##   - Bold bronze gong chains, sculpted bronze braziers, solid 1.24 m safety parapets & cantors' steps!
## Split cleanly across x = 0.0 for iconic Shot 19 N-S Meridian Caldera-Lip Section Cut!

const Parts := preload("res://mt_abora/ab_parts.gd")


static func _build_parabolic_acoustic_shell(k: RefCounted, z: Node3D, lmask: int) -> StandardMaterial3D:
	# True parabolic laminated Himalayan cedar acoustic dome ribs arching across X[-14.4..+14.4],
	# topped by a weatherproof verdigris copper-slate exterior roof shell (ab.dome.ext) + bronze standing seams!
	# Bay r_i == 2 (z = -43.0..-45.8), crown segments si == 4, 5 form a REAL OPEN GLAZIER PRISM ROOF OCULUS!
	var mats_ref: RefCounted = z.get("mats")
	var m_ced := mats_ref.call("mat", "ab.cedar") as Material
	var m_wal := mats_ref.call("mat", "ab.walnut") as Material
	var m_shl := mats_ref.call("mat", "ab.cedar.both") as Material
	var m_inl := mats_ref.call("mat", "ab.cedar.inlay") as Material
	var m_ext := mats_ref.call("mat", "ab.dome.ext") as Material
	var m_bzd := mats_ref.call("mat", "ab.bronze.d") as Material
	var m_az  := mats_ref.call("mat", "ab.azure") as Material
	var m_glt := mats_ref.call("mat", "ab.gilt") as Material

	var rib_zs := [-37.4, -40.2, -43.0, -45.8, -48.6, -51.4]
	var half_span := 14.2
	var spring_y := 2.60
	var crown_y := 7.45
	var segs := 10  # 5 west + 5 east -> clean seam at x = 0.0 for Shot 19!

	# Continuous smoked-walnut wall-plate tie-beams & masonry spandrel closure atop side piers (x = +-14.8..+-15.6)!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.walnut",   Vector3(sx * 14.8, 2.74, -44.4), Vector3(0.92, 0.28, 14.8), false)
		k.call("bx", "ab.tuff",     Vector3(sx * 14.8, 2.54, -44.4), Vector3(1.18, 0.14, 14.8), false)
		# Solid wind-screening basalt side sill beneath eaves z = -42.0..-51.8 (top 2.46 < tuff bottom 2.47!)
		k.call("bx", "ab.andesite", Vector3(sx * 15.54, 1.84, -46.9), Vector3(0.46, 1.24, 9.8), true)

	for r_i in rib_zs.size():
		var rz: float = rib_zs[r_i]
		if absf(rz - (-39.0)) > 1.0:
			for sx: float in [-1.0, 1.0]:
				k.call("bx", "ab.basalt.d", Vector3(sx * 14.8, 1.22, rz), Vector3(1.15, 2.44, 0.88), true)
				k.call("bx", "ab.tuff",     Vector3(sx * 14.8, 2.52, rz), Vector3(1.28, 0.14, 0.98), false)
		for si in segs:
			var u0 := -1.0 + 2.0 * float(si) / float(segs)
			var u1 := -1.0 + 2.0 * float(si + 1) / float(segs)
			var p0 := Vector2(u0 * half_span, spring_y + (crown_y - spring_y) * (1.0 - u0 * u0))
			var p1 := Vector2(u1 * half_span, spring_y + (crown_y - spring_y) * (1.0 - u1 * u1))
			var pm := (p0 + p1) * 0.5
			var dv := p1 - p0
			var sl := dv.length() + 0.14
			var ang := atan2(dv.y, dv.x)
			var n_out := Vector2(-dv.y, dv.x).normalized()

			# Primary laminated natural-grained Himalayan cedar acoustic arch rib!
			var rib := MeshInstance3D.new()
			var rbm := BoxMesh.new(); rbm.size = Vector3(sl, 0.42, 0.42)
			rib.mesh = rbm; rib.material_override = m_ced
			rib.position = Vector3(pm.x, pm.y, rz); rib.rotation.z = ang; rib.layers = lmask
			z.add_child(rib)
			# Exterior standing-seam dark-bronze weather rib crowning the copper-slate dome outside!
			var seam := MeshInstance3D.new()
			var sbm := BoxMesh.new(); sbm.size = Vector3(sl + 0.06, 0.18, 0.24)
			seam.mesh = sbm; seam.material_override = m_bzd
			var sp_s := pm + n_out * 0.54
			seam.position = Vector3(sp_s.x, sp_s.y, rz); seam.rotation.z = ang; seam.layers = lmask
			z.add_child(seam)

			# Interior acoustic cedar shell + exterior weatherproof copper-slate dome roof spanning adjacent ribs!
			if r_i < rib_zs.size() - 1:
				var rz_mid := (rz + float(rib_zs[r_i + 1])) * 0.5
				var bay_d := absf(float(rib_zs[r_i + 1]) - rz) - 0.04
				# Leave bay r_i == 2, crown segments si == 4, 5 OPEN for the true Glazier Prism Roof Oculus!
				var is_oculus := (r_i == 2 and (si == 4 or si == 5))
				if not is_oculus:
					# Interior warm grained Himalayan cedar acoustic planking (strictly inside rib span!)
					var plank := MeshInstance3D.new()
					var pbm := BoxMesh.new(); pbm.size = Vector3(sl + 0.06, 0.14, bay_d)
					plank.mesh = pbm; plank.material_override = m_shl
					var sp_in := pm + n_out * 0.20
					plank.position = Vector3(sp_in.x, sp_in.y, rz_mid); plank.rotation.z = ang; plank.layers = lmask
					z.add_child(plank)
					# Exterior weathered verdigris copper-slate roof sheathing (+26 cm above interior, strictly inside seam ribs!)
					var ext_s := MeshInstance3D.new()
					var ebm := BoxMesh.new(); ebm.size = Vector3(sl + 0.08, 0.14, bay_d - 0.04)
					ext_s.mesh = ebm; ext_s.material_override = m_ext
					var sp_ex := pm + n_out * 0.44
					ext_s.position = Vector3(sp_ex.x, sp_ex.y, rz_mid); ext_s.rotation.z = ang; ext_s.layers = lmask
					z.add_child(ext_s)
					# Subtle framed carved-cedar Moorish acoustic inlay panels inside upper coffers!
					if si == 2 or si == 7:
						var inl := MeshInstance3D.new()
						var im := BoxMesh.new(); im.size = Vector3(sl * 0.72, 0.05, bay_d - 0.58)
						inl.mesh = im; inl.material_override = m_inl
						var sp_il := pm + n_out * 0.10
						inl.position = Vector3(sp_il.x, sp_il.y, rz_mid); inl.rotation.z = ang; inl.layers = lmask
						z.add_child(inl)
					elif si == 3 or si == 6:
						var az_s := MeshInstance3D.new()
						var azm := BoxMesh.new(); azm.size = Vector3(sl * 0.58, 0.04, bay_d - 0.68)
						az_s.mesh = azm; az_s.material_override = m_az
						var sp_az := pm + n_out * 0.10
						az_s.position = Vector3(sp_az.x, sp_az.y, rz_mid); az_s.rotation.z = ang; az_s.layers = lmask
						z.add_child(az_s)
		# Gilded harmonic apex pendant at the crown of each rib (skip center of open oculus!)
		var ap := MeshInstance3D.new()
		var apm := CylinderMesh.new(); apm.top_radius = 0.14; apm.bottom_radius = 0.04; apm.height = 0.26; apm.radial_segments = 10
		ap.mesh = apm; ap.material_override = m_glt; ap.position = Vector3(0.0, crown_y - 0.28, rz); ap.layers = lmask
		z.add_child(ap)

	# TRUE ARCHITECTURAL GLAZIER PRISM ROOF OCULUS LANTERN at bay r_i == 2 (x = -2.8..+2.8, z = -43.0..-45.8)!
	var m_oc := StandardMaterial3D.new()
	m_oc.albedo_color = Color(0.24, 0.94, 0.98, 0.85)
	m_oc.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_oc.roughness = 0.12; m_oc.metallic = 0.18
	m_oc.emission_enabled = true; m_oc.emission = Color(0.24, 0.94, 0.98); m_oc.emission_energy_multiplier = 1.65
	# Raised dark-bronze & gilt skylight curb framing the open roof oculus cleanly (inset from seam ribs!)
	for sx: float in [-2.82, 2.82]:
		k.call("bx", "ab.bronze.d", Vector3(sx, 7.62, -44.4), Vector3(0.24, 0.56, 2.66), false)
	for sz: float in [-43.0, -45.8]:
		k.call("bx", "ab.bronze.d", Vector3(0.0, 7.78, sz), Vector3(5.86, 0.34, 0.18), false)
	# Crossed gilded bronze oculus mullions + glowing Glazier moonglass skylight lens!
	for mx: float in [-1.4, 0.0, 1.4]:
		k.call("bx", "ab.gilt", Vector3(mx, 7.66, -44.4), Vector3(0.08, 0.14, 2.60), false)
	k.call("bx", "ab.gilt", Vector3(0.0, 7.66, -44.4), Vector3(5.56, 0.14, 0.08), false)
	var oc_lens := MeshInstance3D.new()
	var olb := BoxMesh.new(); olb.size = Vector3(5.48, 0.05, 2.58)
	oc_lens.mesh = olb; oc_lens.material_override = m_oc
	oc_lens.position = Vector3(0.0, 7.76, -44.4); oc_lens.layers = lmask
	oc_lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(oc_lens)

	# Continuous central acoustic ridge-beam & exterior gilded bronze crest (split cleanly around Oculus & x = 0.0!)
	for rseg: Array in [[-40.2, 5.4], [-48.6, 5.4]]:
		var rzc := float(rseg[0]); var rzl := float(rseg[1])
		k.call("bx", "ab.walnut", Vector3(-0.22, crown_y + 0.18, rzc), Vector3(0.42, 0.34, rzl), false)
		k.call("bx", "ab.walnut", Vector3( 0.22, crown_y + 0.18, rzc), Vector3(0.42, 0.34, rzl), false)
		k.call("bx", "ab.gilt",   Vector3( 0.00, crown_y + 0.62, rzc), Vector3(0.24, 0.22, rzl), false)
		Parts.cut_poche(z, mats_ref, Vector3(-0.06, crown_y + 0.18, rzc), Vector3(0.24, 0.28, rzl - 0.1), lmask)
	return m_oc


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Cantilevered Floor Deck at y = 0.00 m (X[-16..+16], Z[-56..-36], split cleanly at x = 0.0!)
	k.call("bx", "ab.andesite", Vector3(-8.0, -0.25, -46.0), Vector3(16.0, 0.50, 20.0), true)
	k.call("bx", "ab.andesite", Vector3( 8.0, -0.25, -46.0), Vector3(16.0, 0.50, 20.0), true)
	k.call("bx", "ab.cedar.plank", Vector3(-6.4, 0.020, -46.8), Vector3(12.78, 0.024, 9.6), false)
	k.call("bx", "ab.cedar.plank", Vector3( 6.4, 0.020, -46.8), Vector3(12.78, 0.024, 9.6), false)
	k.call("bx", "ab.rug",         Vector3(-3.2, 0.044, -44.6), Vector3( 6.36, 0.018, 7.6), false)
	k.call("bx", "ab.rug",         Vector3( 3.2, 0.044, -44.6), Vector3( 6.36, 0.018, 7.6), false)

	# ---- 2. TRUE STRUCTURAL LOAD PATH: Stepped Basalt Caldera Cliff Corbel Arcade & Sealed Bedrock Poché!
	k.call("bx", "ab.poche",    Vector3(-8.0,  -8.23, -41.0), Vector3(15.80, 15.54,  9.84), false)
	k.call("bx", "ab.poche",    Vector3( 8.0,  -8.23, -41.0), Vector3(15.80, 15.54,  9.84), false)
	k.call("bx", "ab.poche",    Vector3(-0.06, -8.23, -41.0), Vector3( 0.24, 15.54, 10.24), false)
	k.call("bx", "ab.andesite", Vector3(-8.0,  -4.46, -46.2), Vector3(16.0,   7.92, 0.80), true)
	k.call("bx", "ab.andesite", Vector3( 8.0,  -4.46, -46.2), Vector3(16.0,   7.92, 0.80), true)
	for cy: float in [-2.06, -4.20, -6.30]:
		k.call("bx", "ab.tuff", Vector3(-8.0, cy, -46.62), Vector3(15.6, 0.22, 0.16), false)
		k.call("bx", "ab.tuff", Vector3( 8.0, cy, -46.62), Vector3(15.6, 0.22, 0.16), false)
	for bx_c: float in [-13.5, -7.2, -0.50, 0.50, 7.2, 13.5]:
		k.call("bx", "ab.walnut",   Vector3(bx_c, -0.61, -50.8), Vector3(0.50, 0.18, 9.60), false)
		k.call("bx", "ab.andesite", Vector3(bx_c, -1.38, -50.8), Vector3(0.84, 1.32, 9.60), true)
		k.call("bx", "ab.tuff",     Vector3(bx_c, -2.08, -50.8), Vector3(0.92, 0.14, 9.68), false)
		k.call("bx", "ab.andesite", Vector3(bx_c, -2.98, -49.2), Vector3(0.94, 1.66, 6.40), true)
		k.call("bx", "ab.tuff",     Vector3(bx_c, -3.86, -49.2), Vector3(1.02, 0.14, 6.48), false)
		k.call("bx", "ab.andesite", Vector3(bx_c, -5.24, -47.8), Vector3(1.04, 2.66, 3.60), true)
		k.call("bx", "ab.tuff",     Vector3(bx_c, -6.62, -47.8), Vector3(1.12, 0.14, 3.68), false)
		k.call("bx", "ab.basalt.d", Vector3(bx_c, -7.54, -47.2), Vector3(1.18, 1.72, 2.40), true)
	k.call("bx", "ab.tuff", Vector3(-8.0, -0.62, -55.45), Vector3(15.6, 0.24, 0.42), false)
	k.call("bx", "ab.tuff", Vector3( 8.0, -0.62, -55.45), Vector3(15.6, 0.24, 0.42), false)

	# ---- 3. OWNED SOUTH ACOUSTIC BACK-WALL (z = -36.0) & SIDE PORTAL WALLS (x = +-16.0)!
	k.call("wall", "ab.andesite", Vector3(-16.0, 0.0, -36.0), Vector3(16.0, 0.0, -36.0), 7.5, 0.65, [
		{"u": 16.0, "w": 4.4, "y": -0.02, "h": 3.52, "orders": 1, "head": "point"},
		{"u": 16.0, "w": 5.4, "y":  4.60, "h": 2.10, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.andesite", Vector3(-16.0, 0.0, -42.0), Vector3(-16.0, 0.0, -36.0), 4.2, 0.60, [
		{"u": 3.0, "w": 2.6, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.andesite", Vector3( 16.0, 0.0, -42.0), Vector3( 16.0, 0.0, -36.0), 4.2, 0.60, [
		{"u": 3.0, "w": 2.6, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("bx", "ab.basalt.d", Vector3(-15.68, 0.60, -49.0), Vector3(0.56, 1.24, 14.0), true)
	k.call("bx", "ab.basalt.d", Vector3( 15.68, 0.60, -49.0), Vector3(0.56, 1.24, 14.0), true)
	k.call("bx", "ab.tuff",     Vector3(-15.68, 1.26, -49.0), Vector3(0.64, 0.10, 14.06), false)
	k.call("bx", "ab.tuff",     Vector3( 15.68, 1.26, -49.0), Vector3(0.64, 0.10, 14.06), false)
	k.call("bx", "ab.basalt.d", Vector3( -7.84, 0.60, -55.68), Vector3(15.66, 1.24, 0.56), true)
	k.call("bx", "ab.basalt.d", Vector3(  7.84, 0.60, -55.68), Vector3(15.66, 1.24, 0.56), true)
	k.call("bx", "ab.brass",    Vector3( -7.84, 1.26, -55.68), Vector3(15.66, 0.08, 0.62), false)
	k.call("bx", "ab.brass",    Vector3(  7.84, 1.26, -55.68), Vector3(15.66, 0.08, 0.62), false)
	for nx: float in [-15.64, -7.8, 7.8, 15.64]:
		k.call("bx",  "ab.andesite", Vector3(nx, 0.78, -55.68), Vector3(0.84, 1.66, 0.84), true)
		k.call("bx",  "ab.azure",    Vector3(nx, 1.26, -55.68), Vector3(0.90, 0.28, 0.90), false)
		k.call("cyl", "ab.gilt",     Vector3(nx, 1.74, -55.68), 0.16, 0.28, 10, false)

	# ---- 4. SOARING PARABOLIC LAMINATED CEDAR DOME + COPPER EXTERIOR ROOF + GLAZIER ROOF OCULUS!
	var oculus_mat := _build_parabolic_acoustic_shell(k, z, lmask)

	# ---- 5. DAMSEL CANTORS' CHANTING STEPS (warm grained cedar timber!) & ACOUSTIC DRESSING!
	k.call("bx", "ab.cedar",   Vector3(-3.2, 0.14, -40.82), Vector3(6.2, 0.28, 1.12), true)
	k.call("bx", "ab.cedar",   Vector3( 3.2, 0.14, -40.82), Vector3(6.2, 0.28, 1.12), true)
	k.call("bx", "ab.walnut",  Vector3(-3.2, 0.04, -41.40), Vector3(6.2, 0.08, 0.08), false)
	k.call("bx", "ab.walnut",  Vector3( 3.2, 0.04, -41.40), Vector3(6.2, 0.08, 0.08), false)
	for cx: float in [-5.2, -3.0, -1.0, 1.0, 3.0, 5.2]:
		k.call("bx", "ab.azure.c",   Vector3(cx, 0.31, -40.82), Vector3(0.76, 0.08, 0.68), false)
		k.call("bx", "ab.saffron.c", Vector3(cx, 0.35, -40.82), Vector3(0.56, 0.04, 0.48), false)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.gilt",      Vector3(sx * 5.2, 4.55, -36.52), Vector3(1.85, 0.09, 0.09), false)
		k.call("bx", "ab.azure.c",   Vector3(sx * 5.2, 3.20, -36.50), Vector3(1.56, 2.65, 0.06), false)
		k.call("bx", "ab.saffron.c", Vector3(sx * 5.2, 3.20, -36.54), Vector3(1.06, 2.00, 0.05), false)
		k.call("bx", "ab.gilt",      Vector3(sx * 5.2, 1.85, -36.52), Vector3(1.75, 0.08, 0.08), false)
		k.call("cyl", "ab.walnut", Vector3(sx * 8.6, 0.62, -44.2), 0.14, 1.24, 10, true)
		k.call("bx",  "ab.cedar",  Vector3(sx * 8.6, 1.26, -44.2), Vector3(0.68, 0.06, 0.48), false)
		k.call("bx",  "ab.parch",  Vector3(sx * 8.6, 1.31, -44.2), Vector3(0.56, 0.03, 0.38), false)
		var gx := sx * 6.8; var gz := -49.2
		k.call("bx", "ab.walnut", Vector3(gx - 0.72, 1.05, gz), Vector3(0.14, 2.10, 0.18), true)
		k.call("bx", "ab.walnut", Vector3(gx + 0.72, 1.05, gz), Vector3(0.14, 2.10, 0.18), true)
		k.call("bx", "ab.cedar",  Vector3(gx,        2.12, gz), Vector3(1.78, 0.18, 0.24), false)
		for cx_g: float in [-0.30, 0.30]:
			k.call("cyl", "ab.bronze.d", Vector3(gx + cx_g, 1.84, gz), 0.030, 0.48, 8, false)
			k.call("cyl", "ab.gilt",     Vector3(gx + cx_g, 2.04, gz), 0.048, 0.06, 8, false)
		var gong := MeshInstance3D.new()
		var gcm := CylinderMesh.new(); gcm.top_radius = 0.56; gcm.bottom_radius = 0.56; gcm.height = 0.08; gcm.radial_segments = 20
		gong.mesh = gcm; gong.material_override = mats_ref.call("mat", "ab.gilt") as Material
		gong.position = Vector3(gx, 1.22, gz); gong.rotation.x = PI * 0.5; gong.layers = lmask
		z.add_child(gong)
		Parts.bronze_brazier(k, z, Vector3(sx * 3.8, 0.0, -49.2), 0.94, lmask)

	# ---- 6. GRAND 7-BRIDGE SUMMIT DULCIMER WITH BARE 8TH PEG (Gadget #10; Link #2!) + SOUNDBOARD HATCH (Gadget #11!)
	var dulc_rig := Parts.grand_summit_dulcimer(k, z, Vector3(0.0, 0.0, -47.0), lmask)
	var hp := Vector3(5.2, 0.0, -46.0)
	k.call("bx", "ab.brass",   hp + Vector3(0.0, 0.04, 0.0), Vector3(1.66, 0.05, 1.36), false)
	k.call("bx", "ab.walnut",  hp + Vector3(0.0, 0.05, 0.0), Vector3(1.48, 0.04, 1.18), false)
	for ri in 4:
		k.call("bx", "ab.cedar.l", hp + Vector3(-0.48 + float(ri) * 0.32, 0.072, 0.0), Vector3(0.10, 0.03, 1.02), false)
	k.call("cyl", "ab.gilt",   hp + Vector3(0.58, 0.09, 0.0), 0.07, 0.04, 10, false)

	# ---- 7. CAPLESS SILKY VOLUMETRIC STATION BEAM FROM GLAZIER ROOF OCULUS (0, 7.6, -44.4) -> DULCIMER SOUNDBOARD (y >= +1.28 m!)
	var beam_mat := Parts.volumetric_beam_mat(Color(0.24, 0.94, 0.98), 1.0, 5.95)
	var beam := MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 1.10; bcm.bottom_radius = 1.98; bcm.height = 5.95; bcm.radial_segments = 24
	bcm.cap_top = false; bcm.cap_bottom = false
	beam.mesh = bcm; beam.material_override = beam_mat
	beam.position = Vector3(0.0, 4.86, -45.52)
	beam.rotation.x = deg_to_rad(19.5)
	beam.layers = lmask; beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(beam)
	# Crisp section-cut floor poché band at x=0 clearly dividing the y=0.0 Rotunda deck from the y<0 corbel undercroft!
	Parts.cut_poche(z, mats_ref, Vector3(-0.06, -0.25, -46.0), Vector3(0.24, 0.50, 19.6), lmask)

	Parts.hanging_lamp(z, Vector3(-7.6, 4.35, -43.0), 5.95, "ab.glow.fire", "ab.azure")
	Parts.hanging_lamp(z, Vector3( 7.6, 4.35, -43.0), 5.95, "ab.glow.fire", "ab.azure")
	var rl_w: OmniLight3D = z.call("lamp", Vector3(-7.6, 4.10, -43.0), Color(1.00, 0.74, 0.38), 3.2, 18.0, false)
	var rl_e: OmniLight3D = z.call("lamp", Vector3( 7.6, 4.10, -43.0), Color(1.00, 0.74, 0.38), 3.2, 18.0, false)
	var rl_pass1: OmniLight3D = z.call("lamp", Vector3(0.0, 4.40, -46.8), Color(0.24, 0.94, 0.98), 3.8, 20.0, true)
	var rl_pass2: OmniLight3D = z.call("lamp", Vector3(0.0, 2.40, -52.2), Color(0.24, 0.94, 0.98), 2.4, 15.0, false)
	z.set_meta("rotunda_rig", {
		"dulcimer": dulc_rig,
		"beam": beam,
		"beam_mat": beam_mat,
		"oculus_mat": oculus_mat,
		"pass_lights": [rl_pass1, rl_pass2],
		"warm_lights": [rl_w, rl_e],
	})

	# ---- 8. Interactive Prompts (Gadgets #10 & #11 + Resonance Gongs & Twin Cantors' Scroll Lecterns!)
	z.call("u", "grand_dulcimer", Vector3(0.0, 1.2, -47.0),
		"Strike Grand Seven-Bridge Summit Dulcimer (Bare 8th Peg)",
		func() -> void: host.call("action_grand_dulcimer"), "use", {"reach": 4.2})
	z.call("u", "soundboard_hatch", Vector3(5.2, 0.5, -46.0),
		"Lift Cantors' Hollow Cedar Soundboard Hatch",
		func() -> void: host.call("action_soundboard_hatch"), "use", {"reach": 3.8})
	z.call("u", "rotunda_gong_w", Vector3(-6.8, 1.2, -49.2),
		"Strike West Hammered-Brass Resonance Gong",
		func() -> void: host.call("action_strike_gong", -6.8), "use", {"reach": 3.8})
	z.call("u", "rotunda_gong_e", Vector3( 6.8, 1.2, -49.2),
		"Strike East Hammered-Brass Resonance Gong",
		func() -> void: host.call("action_strike_gong", 6.8), "use", {"reach": 3.8})
	z.call("u", "cantors_lectern", Vector3( 8.6, 1.2, -44.2),
		"Read East Cantors' Harmonic Ratio Scroll",
		func() -> void: host.call("action_read_lectern"), "look", {"reach": 3.8})
	z.call("u", "cantors_lectern_w", Vector3(-8.6, 1.2, -44.2),
		"Read West Cantors' Harmonic Ratio Scroll",
		func() -> void: host.call("action_read_lectern"), "look", {"reach": 3.8})
