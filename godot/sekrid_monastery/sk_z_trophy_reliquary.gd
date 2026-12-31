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

	# ---- 3. Coffered Dark-Teak & Basalt Ceilings + Red-Tiled Monsoon Roof Skirts (trimmed cleanly off walls!)
	k.call("bx", "sk.teak",     Vector3(-25.0, 7.92, -19.0), Vector3(22.4, 0.26,  6.2), true)
	k.call("bx", "sk.teak",     Vector3(-25.0, 7.92, -25.0), Vector3(22.4, 0.26,  6.2), true)
	k.call("bx", "sk.eave.red", Vector3(-25.3, 8.18, -22.0), Vector3(23.0, 0.26, 12.6), false)
	k.call("bx", "sk.teak",     Vector3(-25.0, 7.32, -33.0), Vector3(22.4, 0.26, 10.2), true)
	k.call("bx", "sk.eave.red", Vector3(-25.3, 7.58, -33.4), Vector3(23.0, 0.26, 10.2), false)
	k.call("bx", "sk.teak",     Vector3(-27.0, 7.12,  -5.0), Vector3(18.4, 0.26, 22.0), true)
	k.call("bx", "sk.eave.red", Vector3(-27.4, 7.38,  -4.6), Vector3(18.4, 0.26, 22.0), false)
	# Heavy monsoon-teak & bronze-strapped ceiling ribs across the Shang-Bronze Reliquary Hall
	for rx: float in [-32.0, -26.5, -21.0, -16.5]:
		k.call("bx", "sk.teak",     Vector3(rx, 7.64, -22.0), Vector3(0.42, 0.36, 11.4), false)
		k.call("bx", "sk.bronze.c", Vector3(rx, 7.44, -22.0), Vector3(0.46, 0.06, 11.4), false)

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

	# ---- 5. LOCKED ACOUSTIC-RESONANCE ARCHIVE (X[-36..-14], Z[-38..-28]) & SLIDING CAST-BRONZE GRILLE!
	# AnimatableBody3D + meta "moves" -> solid when locked (flags={}), slides open when event.devisers_proven_ally is active,
	# AND cleanly traversed by WalkAudit & LookAudit!
	var grille_body := AnimatableBody3D.new()
	grille_body.name = "AcousticArchiveGrille"
	grille_body.sync_to_physics = false
	grille_body.set_meta("moves", true)
	grille_body.position = Vector3(-24.0, 2.40, -28.0)
	z.add_child(grille_body)
	var m_bd: Material = mats_ref.call("mat", "sk.bronze.d") as Material
	var m_bc: Material = mats_ref.call("mat", "sk.bronze.c") as Material
	var m_gt: Material = mats_ref.call("mat", "sk.gilt") as Material
	for bi in 9:
		var bar := MeshInstance3D.new()
		var bcm := CylinderMesh.new(); bcm.top_radius = 0.034; bcm.bottom_radius = 0.034; bcm.height = 3.12; bcm.radial_segments = 8
		bar.mesh = bcm; bar.material_override = m_bd
		bar.position = Vector3((float(bi) - 4.0) * 0.34, 1.56, 0.0); bar.layers = lmask
		grille_body.add_child(bar)
	for ry: float in [0.42, 1.56, 2.72]:
		var rail := MeshInstance3D.new()
		var rbm := BoxMesh.new(); rbm.size = Vector3(2.96, 0.14, 0.11)
		rail.mesh = rbm; rail.material_override = m_bc
		rail.position = Vector3(0.0, ry, 0.0); rail.layers = lmask
		grille_body.add_child(rail)
	# Prominent Chased Cast-Bronze Sun-Eye Lock Seal Medallion & Horizontal Seal-Bar mounted onto the sliding grille!
	var seal_d := MeshInstance3D.new()
	var sdm := CylinderMesh.new(); sdm.top_radius = 0.28; sdm.bottom_radius = 0.28; sdm.height = 0.08; sdm.radial_segments = 16
	seal_d.mesh = sdm; seal_d.material_override = m_bc
	seal_d.position = Vector3(0.0, 1.56, 0.08); seal_d.rotation = Vector3(PI * 0.5, 0.0, 0.0); seal_d.layers = lmask
	grille_body.add_child(seal_d)
	var seal_ring := MeshInstance3D.new()
	var srm := TorusMesh.new(); srm.inner_radius = 0.15; srm.outer_radius = 0.21; srm.rings = 18
	seal_ring.mesh = srm; seal_ring.material_override = m_gt
	seal_ring.position = Vector3(0.0, 1.56, 0.12); seal_ring.rotation = Vector3(PI * 0.5, 0.0, 0.0); seal_ring.layers = lmask
	grille_body.add_child(seal_ring)
	var gcol := CollisionShape3D.new()
	var gsh := BoxShape3D.new(); gsh.size = Vector3(2.96, 3.12, 0.18)
	gcol.shape = gsh; gcol.position = Vector3(0.0, 1.56, 0.0)
	grille_body.add_child(gcol)
	# Twin Cast-Bronze Brazier Sconces flanking the Locked Archive Portal (100% iron-free!)
	for sx_g: float in [-26.05, -21.95]:
		k.call("bx",  "sk.basalt.d",   Vector3(sx_g, 2.74, -27.55), Vector3(0.46, 0.68, 0.46), true)
		k.call("cyl", "sk.bronze.c",   Vector3(sx_g, 3.22, -27.55), 0.18, 0.28, 12, false)
		k.call("cyl", "sk.glow.amber", Vector3(sx_g, 3.40, -27.55), 0.09, 0.10, 8, false)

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

	# ---- 6. Focused Museum Amber Bronze Pendant Lamps (4 lamps within budget; ZERO iron!)
	var r_lamps := [
		[Vector3(-29.5, 6.45, -22.0), true,  5.8],  # Warm amber museum spot over Shang-Bronze Ding Tripod & Bianzhong
		[Vector3(-21.5, 6.45, -22.0), false, 5.8],  # Spot over Decommissioned Rare Deviser Brass Acoustic Horn
		[Vector3(-23.0, 6.10,  -4.0), false, 5.4],  # Trophy Entry Gallery & Rishtowar Mourning Stele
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
