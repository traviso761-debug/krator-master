extends RefCounted
## ZONE IV: trophy_reliquary — 800 BP VICTORY TROPHY SHRINE, SHANG-BRONZE RELIQUARY
## & LOCKED ACOUSTIC-RESONANCE ARCHIVE (y = +2.4 m)!
##
## STRICT NON-NEGOTIABLE LIZARDMAN CANON LAW (audited automatically by audit_plan.py!):
##   - ZERO iron or steel anywhere in this zone (all vitrines, lamps & archive grilles are CAST BRONZE!)
##   - ZERO cloth, rugs, banners, flags, curtains or tapestries anywhere in this zone!
##   - ZERO drums anywhere in this zone!
##   - ONLY authentic Lizardman craft: Shang-style cast bronze (ding tripod, ge-halberds, bianzhong
##     ritual bell-chimes, scale-plate breastplates), carved dark-green nephrite jade (bi-discs,
##     serrated axe heads), carved basalt & flaked obsidian war-blades/steles, crimson & black
##     lacquered wood shields & palanquin ribs, and carved bone/carapace pauldrons!
##   - PLUS: Decommissioned Rare Deviser Brass Acoustic Horn (Cross-Zone Link #3 -> Crypt Light-Chute!)
##     and Locked Acoustic-Resonance Archive behind the cast-bronze sliding acoustic_archive_grille
##     (KQuestFlags gate sekrid.deviser_acoustic_archive / event.devisers_proven_ally!).

const SkPlan := preload("res://sekrid_monastery/sk_plan.gd")
const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Continuous Honed-Basalt & Sandstone Reliquary Floor Slabs at y = +2.40 m!
	# REAL OPEN 1.50 x 1.50 m LIGHT-CHUTE APERTURE cut cleanly around (-21.5, -22.0) -> X[-22.25..-20.75], Z[-22.75..-21.25]!
	# Split cleanly at z = -22.0 for airtight E-W Transverse Section Cut (Shot 20) slicing straight through the open shaft!
	# West of well: X[-36.0 .. -22.25] (w=13.75, cx=-29.125)
	k.call("bx", "sk.basalt", Vector3(-29.125, 1.70, -19.0), Vector3(13.75, 1.40,  6.0), true)
	k.call("bx", "sk.basalt", Vector3(-29.125, 1.70, -25.0), Vector3(13.75, 1.40,  6.0), true)
	# East of well: X[-20.75 .. -14.0] (w=6.75, cx=-17.375)
	k.call("bx", "sk.basalt", Vector3(-17.375, 1.70, -19.0), Vector3( 6.75, 1.40,  6.0), true)
	k.call("bx", "sk.basalt", Vector3(-17.375, 1.70, -25.0), Vector3( 6.75, 1.40,  6.0), true)
	# South & North strips framing the open 1.50 x 1.50 m light-chute shaft (X[-22.25 .. -20.75])
	k.call("bx", "sk.basalt", Vector3(-21.50,  1.70, -18.625), Vector3(1.50, 1.40, 5.25), true)
	k.call("bx", "sk.basalt", Vector3(-21.50,  1.70, -25.375), Vector3(1.50, 1.40, 5.25), true)
	# Burnished cast-bronze vertical lining plates inside the 1.40 m open light-chute shaft (100% iron-free!)
	k.call("bx", "sk.bronze.c", Vector3(-22.22, 1.70, -22.00), Vector3(0.05, 1.36, 1.38), false)
	k.call("bx", "sk.bronze.c", Vector3(-20.78, 1.70, -22.00), Vector3(0.05, 1.36, 1.38), false)
	k.call("bx", "sk.bronze.c", Vector3(-21.50, 1.70, -22.72), Vector3(1.38, 1.36, 0.05), false)
	k.call("bx", "sk.bronze.c", Vector3(-21.50, 1.70, -21.28), Vector3(1.38, 1.36, 0.05), false)
	# Archive & Entry Gallery floor slabs
	k.call("bx", "sk.basalt", Vector3(-25.0, 1.70, -33.0), Vector3(22.0, 1.40, 10.0), true)
	k.call("bx", "sk.sand",   Vector3(-23.0, 1.70,  -5.0), Vector3(10.0, 1.40, 22.0), true)
	k.call("bx", "sk.sand",   Vector3(-32.0, 1.70,  -5.0), Vector3( 8.0, 1.40, 22.0), true)

	# Continuous bedrock poché beneath Trophy Reliquary (leaving deviser_proof_vault X[-26..-14] AND the 1.50 m shaft OPEN!)
	k.call("bx", "sk.poche", Vector3(-31.0, -1.70, -22.0), Vector3(10.0, 5.40, 12.2), false)
	k.call("bx", "sk.poche", Vector3(-29.10, 1.68, -21.98), Vector3(13.60, 1.32, 0.14), false)
	k.call("bx", "sk.poche", Vector3(-17.38, 1.68, -21.98), Vector3( 6.66, 1.32, 0.14), false)
	k.call("bx", "sk.poche", Vector3(-27.0, -1.70,  -5.0), Vector3(18.0, 5.40, 22.0), false)
	k.call("bx", "sk.poche", Vector3(-25.0, -1.70, -33.0), Vector3(22.0, 5.40, 10.0), false)

	# ---- 2. Reliquary Perimeter & Interior Partition Walls (Zone III owns x=-14; Zone II owns x=-18 y<=6.0!)
	# Outer West wall x = -36.0 (z = -38 .. +6)
	k.call("wall", "sk.oxblood", Vector3(-36.0, 2.4, -38.0), Vector3(-36.0, 2.4, -28.0), 4.8, 0.65, [])
	k.call("wall", "sk.oxblood", Vector3(-36.0, 2.4, -28.0), Vector3(-36.0, 2.4, -16.0), 5.4, 0.65, [])
	k.call("wall", "sk.oxblood", Vector3(-36.0, 2.4, -16.0), Vector3(-36.0, 2.4,   6.0), 4.6, 0.65, [])
	# South wall of Trophy Entry & Study Alcove (z = +6.0, x = -36 .. -18)
	k.call("wall", "sk.oxblood", Vector3(-36.0, 2.4,   6.0), Vector3(-18.0, 2.4,   6.0), 4.6, 0.65, [])
	# Upper fascia strip over Zone II Kora West roof (x = -18.0, y = 6.02 .. 7.00 -> seals trophy_entry_gallery!)
	k.call("bx",   "sk.oxblood", Vector3(-18.0, 6.52, -5.0), Vector3(0.62, 0.98, 22.0), true)
	# Internal partition between trophy_entry_gallery & reliquary_deviser_alcove (x = -28.0, wide 4.0 m arch!)
	k.call("wall", "sk.basalt",  Vector3(-28.0, 2.4, -16.0), Vector3(-28.0, 2.4,   6.0), 4.6, 0.56, [
		{"u": 11.0, "w": 4.0, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	# South wall of shang_bronze_reliquary (owns z = -16.0, x = -36 .. -14; portals to Entry & Study Alcove!)
	k.call("wall", "sk.oxblood", Vector3(-36.0, 2.4, -16.0), Vector3(-14.0, 2.4, -16.0), 5.4, 0.65, [
		{"u":  4.0, "w": 2.8, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 4.0, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},
	])
	# Partition between shang_bronze_reliquary & acoustic_resonance_archive (z = -28.0; houses acoustic_archive_grille!)
	k.call("wall", "sk.basalt",  Vector3(-36.0, 2.4, -28.0), Vector3(-14.0, 2.4, -28.0), 5.4, 0.62, [
		{"u": 12.0, "w": 3.0, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# North exterior wall of acoustic_resonance_archive (z = -38.0, x = -36 .. -14)
	k.call("wall", "sk.oxblood", Vector3(-36.0, 2.4, -38.0), Vector3(-14.0, 2.4, -38.0), 4.8, 0.65, [])
	# Section-cut poché plug on west wall at z = -21.98 (clean E-W transverse section!)
	k.call("bx", "sk.poche", Vector3(-36.0, 5.10, -21.98), Vector3(0.46, 5.30, 0.14), false)

	# Interior ReflectionProbe (warm museum bronze-amber bounce keeping carved basalt stonework legible in Shot 11!)
	z.call("probe", Vector3(-25.0, 5.2, -16.0), Vector3(24.0, 6.2, 46.0), {
		"interior": true, "ambc": Color(0.25, 0.18, 0.12), "ambe": 0.25, "box": true,
	})

	# ---- 3. Coffered Dark-Teak & Basalt Ceilings + Red-Tiled Monsoon Roof Skirts (trimmed cleanly off walls!)
	k.call("bx", "sk.teak",     Vector3(-25.0, 7.92, -19.0), Vector3(22.4, 0.26,  6.2), true)
	k.call("bx", "sk.teak",     Vector3(-25.0, 7.92, -25.0), Vector3(22.4, 0.26,  6.2), true)
	k.call("bx", "sk.eave.red", Vector3(-25.3, 8.18, -22.0), Vector3(23.0, 0.26, 12.6), false)
	k.call("bx", "sk.teak",     Vector3(-25.0, 7.32, -33.0), Vector3(22.4, 0.26, 10.2), true)
	k.call("bx", "sk.eave.red", Vector3(-25.3, 7.58, -33.4), Vector3(23.0, 0.26, 10.2), false)
	k.call("bx", "sk.teak",     Vector3(-27.0, 7.12,  -5.0), Vector3(18.4, 0.26, 22.0), true)
	k.call("bx", "sk.eave.red", Vector3(-27.4, 7.38,  -4.6), Vector3(18.4, 0.26, 22.0), false)
	# Heavy 3-tier corbelled dark-teak & bronze-strapped ceiling ribs across Shang-Bronze Reliquary & Archive!
	for rx: float in [-32.0, -26.5, -21.0, -16.5]:
		Parts.corbelled_beam(k, Vector3(rx, 7.60, -22.0), 11.4, false, "sk.teak", "sk.bronze.d")
		k.call("bx", "sk.bronze.c", Vector3(rx, 7.42, -22.0), Vector3(0.38, 0.06, 10.6), false)
	for rx_ar: float in [-31.0, -25.0, -19.0]:
		Parts.corbelled_beam(k, Vector3(rx_ar, 7.00, -33.0), 9.4, false, "sk.teak", "sk.bronze.d")
	for rz_en: float in [-11.0, -5.0, 1.0]:
		Parts.corbelled_beam(k, Vector3(-23.0, 6.80, rz_en), 9.4, true, "sk.teak", "sk.cedar")

	# Articulated Basalt Dado, Chased Cast-Bronze Frieze, Pilasters & Recessed Votive Niches on North Wall (z=-28.0, Shot 11!)
	# (100% iron-free, cloth-free, drum-free Lizardman trophy-gallery stonework!)
	k.call("bx", "sk.basalt",   Vector3(-30.8, 2.94, -27.60), Vector3( 9.6, 1.08, 0.18), false)
	k.call("bx", "sk.bronze.c", Vector3(-30.8, 3.52, -27.54), Vector3( 9.6, 0.08, 0.22), false)
	k.call("bx", "sk.basalt",   Vector3(-18.2, 2.94, -27.60), Vector3( 7.6, 1.08, 0.18), false)
	k.call("bx", "sk.bronze.c", Vector3(-18.2, 3.52, -27.54), Vector3( 7.6, 0.08, 0.22), false)
	k.call("bx", "sk.bronze.c", Vector3(-18.2, 2.52, -27.54), Vector3( 7.4, 0.07, 0.22), false)
	k.call("bx", "sk.bronze.d", Vector3(-25.0, 6.72, -27.60), Vector3(21.2, 0.20, 0.18), false)
	k.call("bx", "sk.bronze.c", Vector3(-25.0, 6.56, -27.55), Vector3(21.2, 0.07, 0.22), false)
	for px_w: float in [-34.0, -28.0, -20.2, -15.4]:
		k.call("bx", "sk.basalt",   Vector3(px_w, 5.10, -27.56), Vector3(0.74, 5.36, 0.34), true)
		k.call("bx", "sk.bronze.c", Vector3(px_w, 7.22, -27.49), Vector3(0.84, 0.16, 0.40), false)
		k.call("bx", "sk.bronze.c", Vector3(px_w, 3.52, -27.49), Vector3(0.84, 0.10, 0.40), false)
		k.call("bx", "sk.bronze.v", Vector3(px_w, 4.90, -27.38), Vector3(0.32, 1.68, 0.04), false)
	# Recessed Cast-Bronze & Nephrite Wall Relief Panels + Votive Lamp Niches flanking the Archive Archway!
	var m_wax: Material = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material = mats_ref.call("mat", "sk.glow.amber") as Material
	for nx_r: float in [-31.0, -17.8]:
		k.call("bx", "sk.basalt.d", Vector3(nx_r, 5.10, -27.60), Vector3(2.40, 2.30, 0.16), false)
		k.call("bx", "sk.bronze.d", Vector3(nx_r, 5.10, -27.50), Vector3(2.04, 1.94, 0.08), false)
		k.call("bx", "sk.bronze.v", Vector3(nx_r, 5.10, -27.44), Vector3(1.56, 1.46, 0.06), false)
		k.call("bx", "sk.nephrite", Vector3(nx_r, 5.10, -27.40), Vector3(0.78, 0.78, 0.05), false)
		k.call("bx", "sk.bronze.c", Vector3(nx_r, 3.88, -27.42), Vector3(2.24, 0.14, 0.36), false)
		for v_off: float in [-0.62, 0.0, 0.62]:
			k.call("cyl", "sk.bronze.c", Vector3(nx_r + v_off, 4.02, -27.36), 0.08, 0.12, 10, false)
			Parts.tapered_flame(z, Vector3(nx_r + v_off, 4.06, -27.36), 0.90, m_wax, m_flm, lmask, true)
	# Gleaming bronze votive cup pair on the right-hand dado rail brightening the lower-right of Shot 11!
	for rx_v: float in [-21.15, -19.25]:
		k.call("cyl", "sk.bronze.c", Vector3(rx_v, 3.63, -27.45), 0.085, 0.14, 10, false)
		Parts.tapered_flame(z, Vector3(rx_v, 3.70, -27.45), 1.15, m_wax, m_flm, lmask, true)
	# Dressed Basalt Floor Inlay Borders & Cast-Bronze Acoustic Floor Channels (split cleanly AROUND the open Light-Chute well at x=-21.5!)
	k.call("bx", "sk.trav",     Vector3(-26.1, 2.418, -22.0), Vector3(6.4, 0.020, 1.20), false)
	k.call("bx", "sk.bronze.d", Vector3(-26.1, 2.432, -22.58), Vector3(6.3, 0.014, 0.08), false)
	k.call("bx", "sk.bronze.d", Vector3(-26.1, 2.432, -21.42), Vector3(6.3, 0.014, 0.08), false)
	k.call("bx", "sk.trav",     Vector3(-19.0, 2.418, -22.0), Vector3(2.2, 0.020, 1.20), false)
	k.call("bx", "sk.bronze.d", Vector3(-19.0, 2.432, -22.58), Vector3(2.1, 0.014, 0.08), false)
	k.call("bx", "sk.bronze.d", Vector3(-19.0, 2.432, -21.42), Vector3(2.1, 0.014, 0.08), false)
	# Carved Basalt & Teak Acoustic Observation Lectern + Stone Museum Viewing Bench (canon-pure stone/wood/bronze!)
	k.call("bx", "sk.basalt.d", Vector3(-18.6, 2.90, -24.4), Vector3(0.86, 1.00, 0.62), true)
	k.call("bx", "sk.teak",     Vector3(-18.6, 3.44, -24.4), Vector3(0.96, 0.08, 0.72), false)
	k.call("bx", "sk.parch",    Vector3(-18.6, 3.50, -24.4), Vector3(0.68, 0.04, 0.48), false)
	k.call("bx", "sk.brass",    Vector3(-18.2, 3.52, -24.2), Vector3(0.24, 0.03, 0.06), false)
	k.call("bx", "sk.basalt.d", Vector3(-29.8, 2.66, -17.6), Vector3(2.80, 0.52, 0.68), true)
	k.call("bx", "sk.bronze.c", Vector3(-29.8, 2.94, -17.6), Vector3(2.88, 0.06, 0.74), false)

	# ---- 4. AUTHENTIC 800 BP LIZARDMAN TROPHIES (100% ZERO-IRON / ZERO-CLOTH / ZERO-DRUM!)
	# (A) Trophy Entry Gallery: Carved Basalt War-Steles, Crimson/Black Lacquered Wood Shields & Rishtowar VII Mourning Stele!
	Parts.basalt_war_stele(k, Vector3(-23.0, 2.40, 3.2), true)     # Sultan Rishtowar VII 400 BP Mourning Stele!
	Parts.lacquer_shield_rack(k, Vector3(-19.5, 2.40, -9.0), true) # Crimson & black lacquered shields along east wall
	Parts.lacquer_shield_rack(k, Vector3(-26.2, 2.40, -9.0), true)
	Parts.basalt_war_stele(k, Vector3(-32.0, 2.40, 2.8), false)    # Carved basalt Lizardman war-stele in Study Alcove
	Parts.nephrite_bi_and_blades(k, z, Vector3(-32.2, 2.40, -5.2), lmask)

	# (B) Grand Shang-Bronze Reliquary Hall (X[-36..-14], Z[-28..-16]):
	#     1. Cast Shang-Bronze Ding Ritual Tripod Cauldron (verdigris & cast bronze, squared leiwen flanges!)
	Parts.shang_ding_tripod(k, z, Vector3(-29.5, 2.40, -22.0), lmask)
	#     2. Graduated Cast Shang-Bronze Bianzhong Ritual Bell-Chime Rack on crimson/black lacquer frame!
	Parts.shang_bianzhong_rack(k, z, Vector3(-32.6, 2.40, -25.4), lmask)
	#     3. Crimson/Black Lacquered Wood Lizardman Shields along West museum wall (ZERO cloth, ZERO iron!)
	Parts.lacquer_shield_rack(k, Vector3(-34.8, 2.40, -21.2), true)
	#     4. Shang-Bronze Ge-Halberds & Cast Bronze Scale-Plate Breastplate Vitrine!
	Parts.shang_halberd_case(k, z, Vector3(-26.0, 2.40, -18.2), lmask)
	#     5. Dark-Green Nephrite Jade Bi-Discs, Serrated Axe Heads, Obsidian-Basalt Blades & Bone Pauldrons!
	Parts.nephrite_bi_and_blades(k, z, Vector3(-26.0, 2.40, -25.8), lmask)
	#     6. DECOMMISSIONED RARE DEVISER BRASS ACOUSTIC HORN directly plumb over Crypt Light-Chute (-21.5, -22.0)!
	var horn_rig: Dictionary = Parts.deviser_acoustic_horn(k, z, Vector3(SkPlan.LIGHT_CHUTE_XZ.x, 2.40, SkPlan.LIGHT_CHUTE_XZ.y), lmask)

	# ---- 5. LOCKED ACOUSTIC-RESONANCE ARCHIVE (X[-36..-14], Z[-38..-28]) & ARCH-CONFORMING CAST-BRONZE GRILLE!
	# Grounded basalt threshold sill & dressed jamb casings framing the 3.0 m pointed archive portal!
	k.call("bx", "sk.basalt.d", Vector3(-24.0, 2.43, -28.0), Vector3(3.12, 0.08, 0.72), false)
	for jx_a: float in [-25.60, -22.40]:
		k.call("bx", "sk.basalt.d", Vector3(jx_a, 3.80, -27.64), Vector3(0.32, 2.80, 0.24), false)
		k.call("bx", "sk.bronze.c", Vector3(jx_a, 5.22, -27.60), Vector3(0.42, 0.14, 0.30), false)
	# AnimatableBody3D + meta "moves" -> solid when locked (flags={}), slides open when event.devisers_proven_ally is active!
	var grille_body := AnimatableBody3D.new()
	grille_body.name = "AcousticArchiveGrille"
	grille_body.sync_to_physics = false
	grille_body.set_meta("moves", true)
	grille_body.position = Vector3(-24.0, 2.40, -28.0)
	z.add_child(grille_body)
	var m_bd: Material = mats_ref.call("mat", "sk.bronze.d") as Material
	var m_bc: Material = mats_ref.call("mat", "sk.bronze.c") as Material
	var m_gt: Material = mats_ref.call("mat", "sk.gilt") as Material
	# Bottom heavy cast-bronze threshold bar + mid rail + stepped arch-conforming upper transom (ZERO bars poking outside arch!)
	for rail_spec: Array in [
		[0.10, 2.94, 0.12, m_bd],
		[1.48, 2.94, 0.14, m_bc],
		[2.22, 2.62, 0.12, m_bc],
		[2.64, 1.88, 0.10, m_bd],
	]:
		var rail := MeshInstance3D.new()
		var rbm := BoxMesh.new(); rbm.size = Vector3(float(rail_spec[1]), float(rail_spec[2]), 0.11)
		rail.mesh = rbm; rail.material_override = rail_spec[3] as Material
		rail.position = Vector3(0.0, float(rail_spec[0]), 0.0); rail.layers = lmask
		grille_body.add_child(rail)
	var m_bv: Material = mats_ref.call("mat", "sk.bronze.v") as Material
	# 9 graduated vertical warm patinated cast-bronze bars trimmed smoothly to pointed arch + verdigris bronze collars!
	var bar_heights: Array[float] = [2.18, 2.46, 2.74, 2.98, 3.10, 2.98, 2.74, 2.46, 2.18]
	for bi in 9:
		var bx_g := (float(bi) - 4.0) * 0.33
		var bh := bar_heights[bi]
		var bar := MeshInstance3D.new()
		var bcm := CylinderMesh.new(); bcm.top_radius = 0.034; bcm.bottom_radius = 0.034; bcm.height = bh; bcm.radial_segments = 8
		bar.mesh = bcm; bar.material_override = m_bc
		bar.position = Vector3(bx_g, 0.08 + bh * 0.5, 0.0); bar.layers = lmask
		grille_body.add_child(bar)
		var col_n := MeshInstance3D.new()
		var ccm := CylinderMesh.new(); ccm.top_radius = 0.054; ccm.bottom_radius = 0.054; ccm.height = 0.11; ccm.radial_segments = 8
		col_n.mesh = ccm; col_n.material_override = m_bv
		col_n.position = Vector3(bx_g, 1.48, 0.0); col_n.layers = lmask
		grille_body.add_child(col_n)
	# Sculpted Cast-Bronze Sun-Eye Lock Seal Boss, Hinged Hasp, Heavy Bronze Padlock Shackle & Hanging Chain!
	var seal_d := MeshInstance3D.new()
	var sdm := CylinderMesh.new(); sdm.top_radius = 0.28; sdm.bottom_radius = 0.28; sdm.height = 0.09; sdm.radial_segments = 16
	seal_d.mesh = sdm; seal_d.material_override = m_bc
	seal_d.position = Vector3(0.0, 1.48, 0.09); seal_d.rotation = Vector3(PI * 0.5, 0.0, 0.0); seal_d.layers = lmask
	grille_body.add_child(seal_d)
	var seal_ring := MeshInstance3D.new()
	var srm := TorusMesh.new(); srm.inner_radius = 0.15; srm.outer_radius = 0.22; srm.rings = 18
	seal_ring.mesh = srm; seal_ring.material_override = m_gt
	seal_ring.position = Vector3(0.0, 1.48, 0.13); seal_ring.rotation = Vector3(PI * 0.5, 0.0, 0.0); seal_ring.layers = lmask
	grille_body.add_child(seal_ring)
	# Heavy cast-bronze padlock body & U-shackle + short hanging chain links beneath the lock boss
	var pad := MeshInstance3D.new()
	var pbm2 := BoxMesh.new(); pbm2.size = Vector3(0.18, 0.22, 0.09)
	pad.mesh = pbm2; pad.material_override = m_bd; pad.position = Vector3(0.0, 1.06, 0.11); pad.layers = lmask
	grille_body.add_child(pad)
	var shak := MeshInstance3D.new()
	var stm := TorusMesh.new(); stm.inner_radius = 0.055; stm.outer_radius = 0.082; stm.rings = 12
	shak.mesh = stm; shak.material_override = m_bc
	shak.position = Vector3(0.0, 1.20, 0.11); shak.rotation = Vector3(PI * 0.5, 0.0, 0.0); shak.layers = lmask
	grille_body.add_child(shak)
	for ci_k in 4:
		var lnk := MeshInstance3D.new()
		var ltm := TorusMesh.new(); ltm.inner_radius = 0.028; ltm.outer_radius = 0.044; ltm.rings = 10
		lnk.mesh = ltm; lnk.material_override = m_bd
		lnk.position = Vector3(0.24 + float(ci_k) * 0.08, 1.28 - sin(float(ci_k) * 0.85) * 0.14, 0.10)
		lnk.rotation = Vector3(PI * 0.5 if ci_k % 2 == 0 else 0.0, 0.0, 0.2)
		lnk.layers = lmask
		grille_body.add_child(lnk)
	var gcol := CollisionShape3D.new()
	var gsh := BoxShape3D.new(); gsh.size = Vector3(2.96, 3.12, 0.18)
	gcol.shape = gsh; gcol.position = Vector3(0.0, 1.56, 0.0)
	grille_body.add_child(gcol)
	# Twin Cast-Bronze Brazier Sconces with tapered flames flanking the Locked Archive Portal (100% iron-free!)
	for sx_g: float in [-26.05, -21.95]:
		k.call("bx",  "sk.basalt.d", Vector3(sx_g, 2.74, -27.55), Vector3(0.48, 0.68, 0.48), true)
		k.call("bx",  "sk.bronze.c", Vector3(sx_g, 3.10, -27.55), Vector3(0.54, 0.06, 0.54), false)
		k.call("cyl", "sk.bronze.c", Vector3(sx_g, 3.24, -27.55), 0.18, 0.24, 12, false)
		Parts.tapered_flame(z, Vector3(sx_g, 3.36, -27.55), 1.75, m_wax, m_flm, lmask, true)

	# Inside the Acoustic-Resonance Archive: Deviser 800 BP Sonic Resonance Study Tables, Engraved Bronze Acoustic Plates & Scroll Cases!
	k.call("bx", "sk.basalt.d", Vector3(-25.0, 2.90, -33.6), Vector3(5.6, 1.00, 1.60), true)
	k.call("bx", "sk.bronze.c", Vector3(-25.0, 3.44, -33.6), Vector3(5.7, 0.08, 1.68), false)
	for pi in 4:
		var px := -27.0 + float(pi) * 1.32
		k.call("bx", "sk.bronze.v" if pi % 2 == 0 else "sk.nephrite", Vector3(px, 3.52, -33.6), Vector3(0.86, 0.06, 0.96), false)
	# Scroll & acoustic plate cabinets along north archive wall (teak & cast bronze — ZERO iron, ZERO cloth!)
	for cx: float in [-31.0, -25.0, -19.0]:
		k.call("bx", "sk.teak",     Vector3(cx, 4.10, -37.2), Vector3(3.6, 3.40, 0.84), true)
		k.call("bx", "sk.bronze.c", Vector3(cx, 5.84, -37.2), Vector3(3.7, 0.12, 0.90), false)
		k.call("bx", "sk.parch",    Vector3(cx, 4.00, -36.74), Vector3(2.8, 2.10, 0.06), false)

	# ---- 6. Focused Museum Amber Bronze Pendant Lamps (3 active lamps within 25-lamp budget; ZERO iron!)
	Parts.hanging_lamp(z, Vector3(-23.0, 6.10, -4.0), 7.00, "sk.glow.amber", "bronze")
	var r_lamps := [
		[Vector3(-29.5, 6.45, -22.0), true,  5.8],  # Warm amber museum spot over Shang-Bronze Ding Tripod & Bianzhong
		[Vector3(-21.5, 6.45, -22.0), false, 5.8],  # Spot over Decommissioned Rare Deviser Brass Acoustic Horn
		[Vector3(-25.0, 6.15, -33.2), false, 6.8],  # Locked Acoustic-Resonance Archive (glowing behind bronze grille!)
	]
	for ls: Array in r_lamps:
		var lp: Vector3 = ls[0]
		Parts.hanging_lamp(z, lp, 7.75 if lp.z > -28.0 and lp.z < -16.0 else 7.00, "sk.glow.amber", "bronze")
		z.call("lamp", lp - Vector3(0, 0.18, 0), Color(1.00, 0.72, 0.34), float(ls[2]), 18.0, bool(ls[1]))

	z.set_meta("reliquary_rig", {
		"horn": horn_rig,
		"grille": grille_body,
	})

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "shang_bronze_case", Vector3(-28.0, 3.6, -22.0), "Inspect the Shang-Bronze Ding Tripod, Halberds & Bianzhong Chimes", func() -> void:
		host.call("action_inspect_shang_bronze")
	, "look")
	z.call("u", "lacquer_nephrite_case", Vector3(-26.0, 3.6, -24.2), "Examine the Nephrite Discs, Basalt Blades & Lacquered Carapace Shields", func() -> void:
		host.call("action_inspect_lacquer_nephrite")
	, "look")
	z.call("u", "deviser_acoustic_horn", Vector3(-20.2, 3.6, -22.0), "Seat Speculum Mirror on the Cracked Rare Deviser Acoustic Horn", func() -> void:
		host.call("action_use_deviser_horn")
	, "use", {"shapes": [horn_rig["root"]]})
	z.call("u", "rishtowar_stele", Vector3(-23.0, 3.6, 2.0), "Read the Sultan Rishtowar VII Mourning Stele", func() -> void:
		host.call("note", "rishtowar_stele")
	, "read")
	z.call("u", "acoustic_archive_grille", Vector3(-24.0, 3.6, -27.2), "Inspect the Acoustic-Resonance Archive Bronze Grille", func() -> void:
		host.call("action_use_archive_grille")
	, "use", {"shapes": [grille_body]})
