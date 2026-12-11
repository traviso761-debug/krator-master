extends RefCounted
## OUTLANDS & OUTLAND GATE 1K-PBR GEOLOGICAL LANDFORMS, OROGRAPHIC `ATMOS.fogBelt`,
## AWARE `house` ARCOINDIAN II CIRCUIT COLONY & TURNED-AWAY SHUN-STONE RING,
## ARACHNOID BASALT SINGING ORGAN-BUTTRESS, JÖKULHLAUP ERRATICS, GOLDEN SILK SPANS,
## HYDRATED CULTURAL KITS (`coyote`, `spider-lake`, `ancients`), TRADE CARGO & `KScript` STELES
## (`godot/outlands_region/ol_landforms_and_culture.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const OlFlora := preload("res://outlands_region/ol_flora.gd")

static var _puff_tex: Texture2D = null


static func _soft_puff_tex() -> Texture2D:
	if _puff_tex != null:
		return _puff_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for py: int in range(sz):
		var dy := (float(py) + 0.5) / float(sz) * 2.0 - 1.0
		for px: int in range(sz):
			var dx := (float(px) + 0.5) / float(sz) * 2.0 - 1.0
			var r2 := dx * dx + dy * dy
			var a := pow(clampf(1.0 - r2, 0.0, 1.0), 2.3)
			img.set_pixel(px, py, Color(1.0, 1.0, 1.0, a))
	img.generate_mipmaps()
	_puff_tex = ImageTexture.create_from_image(img)
	return _puff_tex


static func _make_soft_puff_mat(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = tint
	m.albedo_texture = _soft_puff_tex()
	m.roughness = 0.96
	m.metallic = 0.0
	m.metallic_specular = 0.04
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


static func _add_mist_or_smoke_emitter(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	tint: Color,
	amount: int,
	lifetime: float,
	vel_up: float,
	spread_r: float,
	quad_sz: float,
	drift_xz: Vector2 = Vector2(0.18, 0.12)
) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = node_name
	p.position = pos
	p.amount = amount
	p.lifetime = lifetime
	p.preprocess = 2.0
	var qm := QuadMesh.new()
	qm.size = Vector2(quad_sz, quad_sz)
	qm.material = _make_soft_puff_mat(tint)
	p.mesh = qm
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = spread_r
	p.direction = Vector3(drift_xz.x, 1.0, drift_xz.y).normalized()
	p.spread = 24.0
	p.gravity = Vector3(drift_xz.x * 0.4, 0.22, drift_xz.y * 0.4)
	p.initial_velocity_min = vel_up * 0.68
	p.initial_velocity_max = vel_up * 1.25
	p.scale_amount_min = 0.80
	p.scale_amount_max = 1.65
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.24, 0.76, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(1.0, 1.0, 1.0, tint.a),
		Color(0.95, 0.97, 1.0, tint.a * 0.58),
		Color(0.92, 0.95, 1.0, 0.0),
	])
	p.color_ramp = grad
	parent.add_child(p)
	return p


static func _min_footprint_terrain_y(sampler: RefCounted, cx: float, cz: float, radius_m: float) -> float:
	var ymin := float(sampler.call("terrain_h", cx, cz))
	if radius_m <= 0.15:
		return ymin
	for i8: int in range(8):
		var a8 := float(i8) * TAU / 8.0
		var r8 := radius_m * 0.56
		ymin = minf(ymin, float(sampler.call("terrain_h", cx + cos(a8) * r8, cz + sin(a8) * r8)))
	for i12: int in range(12):
		var a12 := float(i12) * TAU / 12.0
		var r12 := radius_m * 1.04
		ymin = minf(ymin, float(sampler.call("terrain_h", cx + cos(a12) * r12, cz + sin(a12) * r12)))
	return ymin


static func _seat_kit(
	parent: Node3D,
	kit: Dictionary,
	proto_key: String,
	node_name: String,
	x: float,
	z: float,
	yaw: float,
	scale_f: float,
	sampler: RefCounted,
	plinth_mat: Material,
	avoid_2d: Array,
	avoid_r: float = 12.5
) -> Node3D:
	if kit.is_empty():
		return null
	var key_use := proto_key
	if not kit.has(key_use):
		var base_prefix := proto_key.split("#")[0].split("__")[0]
		for k_cand: Variant in kit.keys():
			var ks := str(k_cand)
			if ks == base_prefix or ks.begins_with(base_prefix + "__") or ks.begins_with(base_prefix + "#"):
				key_use = ks
				break
	if not kit.has(key_use):
		return null
	var inst := KitPbrHydrator.spawn_seated_kit_proto(
		parent, kit, key_use, node_name, x, z, yaw, scale_f, sampler, plinth_mat, 0.16
	)
	if inst != null:
		inst.set_meta("is_land_building", true)
		inst.set_meta("kit_piece", key_use)
		avoid_2d.append(Vector3(x, z, avoid_r))
	return inst


static func _seat_water_boat(
	parent: Node3D,
	kit: Dictionary,
	proto_key: String,
	node_name: String,
	x: float,
	z: float,
	water_y: float,
	yaw: float,
	scale_f: float,
	sampler: RefCounted,
	avoid_2d: Array
) -> Node3D:
	if kit.is_empty():
		return null
	var key_use := proto_key
	if not kit.has(key_use):
		var base_prefix := proto_key.split("#")[0].split("__")[0]
		for k_cand: Variant in kit.keys():
			var ks := str(k_cand)
			if ks == base_prefix or ks.begins_with(base_prefix + "__") or ks.begins_with(base_prefix + "#"):
				key_use = ks
				break
	if not kit.has(key_use):
		return null
	var src := kit[key_use] as Node3D
	if src == null:
		return null
	var inst := src.duplicate() as Node3D
	inst.name = node_name
	var aabb := KitPbrHydrator.compute_local_aabb(inst)
	var bed_y := float(sampler.call("terrain_h", x, z))
	var eff_wy := maxf(water_y, bed_y + 0.10)
	inst.scale = Vector3.ONE * scale_f
	inst.rotation.y = yaw
	inst.position = Vector3(x, eff_wy - aabb.position.y * scale_f - 0.16, z)
	inst.set_meta("is_vessel", true)
	parent.add_child(inst)
	avoid_2d.append(Vector3(x, z, 7.0))
	return inst


static func _build_rim_collar_mesh(
	r_inner: float,
	r_outer: float,
	lip_h: float,
	skirt_depth: float,
	segs: int,
	mat: Material,
	scallop_amp: float = 0.07
) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prof: Array = [
		[r_inner * 0.90, -0.35, Vector2(-0.8, 0.4)],
		[r_inner, lip_h * 0.88, Vector2(-0.5, 0.85)],
		[lerpf(r_inner, r_outer, 0.46), lip_h, Vector2(0.0, 1.0)],
		[r_outer, lip_h * 0.56, Vector2(0.65, 0.75)],
		[r_outer + skirt_depth * 0.25, -skirt_depth, Vector2(0.92, 0.35)],
	]
	for iseg: int in range(segs):
		var a0 := float(iseg) * TAU / float(segs)
		var a1 := float(iseg + 1) * TAU / float(segs)
		var w0 := 1.0 + scallop_amp * sin(a0 * 5.0)
		var w1 := 1.0 + scallop_amp * sin(a1 * 5.0)
		for ip: int in range(prof.size() - 1):
			var pr0: Array = prof[ip]
			var pr1: Array = prof[ip + 1]
			var q00 := Vector3(cos(a0) * float(pr0[0]) * w0, float(pr0[1]), sin(a0) * float(pr0[0]) * w0)
			var q10 := Vector3(cos(a1) * float(pr0[0]) * w1, float(pr0[1]), sin(a1) * float(pr0[0]) * w1)
			var q01 := Vector3(cos(a0) * float(pr1[0]) * w0, float(pr1[1]), sin(a0) * float(pr1[0]) * w0)
			var q11 := Vector3(cos(a1) * float(pr1[0]) * w1, float(pr1[1]), sin(a1) * float(pr1[0]) * w1)
			var nr0: Vector2 = pr0[2]
			var nr1: Vector2 = pr1[2]
			var n00 := Vector3(cos(a0) * nr0.x, nr0.y, sin(a0) * nr0.x).normalized()
			var n10 := Vector3(cos(a1) * nr0.x, nr0.y, sin(a1) * nr0.x).normalized()
			var n01 := Vector3(cos(a0) * nr1.x, nr1.y, sin(a0) * nr1.x).normalized()
			var n11 := Vector3(cos(a1) * nr1.x, nr1.y, sin(a1) * nr1.x).normalized()
			for tri: Array in [
				[q00, q01, q10, n00, n01, n10],
				[q10, q01, q11, n10, n01, n11],
			]:
				for k: int in range(3):
					st.set_normal(tri[3 + k] as Vector3)
					st.set_uv(Vector2((tri[k] as Vector3).x * 0.3, (tri[k] as Vector3).z * 0.3))
					st.add_vertex(tri[k] as Vector3)
	var m := st.commit()
	if m.get_surface_count() > 0 and mat != null:
		m.surface_set_material(0, mat)
	return m


static func _build_disc_mesh(rad: float, segs: int, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(segs):
		var a0 := float(i) * TAU / float(segs)
		var a1 := float(i + 1) * TAU / float(segs)
		for vp: Array in [[Vector3.ZERO, Vector2(0.5, 0.5)], [Vector3(cos(a1) * rad, 0.0, sin(a1) * rad), Vector2(1.0, 0.5)], [Vector3(cos(a0) * rad, 0.0, sin(a0) * rad), Vector2(0.0, 0.5)]]:
			st.set_normal(Vector3.UP)
			st.set_uv(vp[1] as Vector2)
			st.add_vertex(vp[0] as Vector3)
	var m := st.commit()
	if m.get_surface_count() > 0 and mat != null:
		m.surface_set_material(0, mat)
	return m


static func _place_seam_boundary_stones(
	parent: Node3D,
	vor: RefCounted,
	sampler: RefCounted,
	cy_kit: Dictionary,
	stone_mat: Material,
	band_mat: Material,
	avoid_2d: Array,
	target_n: int,
	seed_salt: int
) -> int:
	## Places Coyote contour-carved boundary stones (`cy_milestone` + carved copper band monoliths)
	## STRICTLY on `vor.at(x, z)["seam"] == true` (`PLAN.md` §4: only wardens & Coyote boundary stones on seams!).
	if vor == null:
		return 0
	var rng := KRand.Stream.new(0x5345414D + seed_salt)
	var placed := 0
	for _i: int in range(1200):
		if placed >= target_n:
			break
		var bx := (float(rng.next()) * 2.0 - 1.0) * 195.0
		var bz := (float(rng.next()) * 2.0 - 1.0) * 195.0
		var by := float(sampler.call("terrain_h", bx, bz))
		if float(sampler.call("water_h", bx, bz)) > by - 0.15:
			continue
		var q: Dictionary = vor.call("at", bx, bz, sampler)
		if not bool(q["has_c"]) or not bool(q["seam"]):
			continue
		var too_close := false
		for av_v: Variant in avoid_2d:
			if av_v is Vector3 and Vector2(bx - (av_v as Vector3).x, bz - (av_v as Vector3).y).length() < 12.0:
				too_close = true
				break
		if too_close:
			continue
		if placed % 2 == 0 and not cy_kit.is_empty():
			var ms := _seat_kit(parent, cy_kit, "cy_milestone", "CoyoteSeamBoundaryStone_%d" % placed, bx, bz, float(rng.next()) * TAU, 0.95, sampler, stone_mat, avoid_2d, 5.5)
			if ms != null:
				ms.set_meta("is_seam_boundary_stone", true)
				placed += 1
				continue
		# Contour-carved Coyote monolith with copper-stained relief band
		var ymin := _min_footprint_terrain_y(sampler, bx, bz, 0.85)
		var st_node := Node3D.new()
		st_node.name = "CoyoteSeamBoundaryMonolith_%d" % placed
		st_node.position = Vector3(bx, ymin - 0.25, bz)
		st_node.rotation.y = float(rng.next()) * TAU
		st_node.set_meta("is_seam_boundary_stone", true)
		var pillar := MeshInstance3D.new()
		pillar.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.76, 1.95, 0.54), 0.08, stone_mat, 7200 + placed, 10, 7)
		pillar.material_override = stone_mat
		pillar.position.y = 0.0
		st_node.add_child(pillar)
		var band := MeshInstance3D.new()
		band.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.84, 0.24, 0.62), 0.04, band_mat, 7300 + placed, 10, 4)
		band.material_override = band_mat
		band.position.y = 1.18
		st_node.add_child(band)
		parent.add_child(st_node)
		avoid_2d.append(Vector3(bx, bz, 5.5))
		placed += 1
	return placed


static func build_station_landforms_and_culture(
	root: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	vor: RefCounted,
	mats: Dictionary,
	pool_water_mat: Material,
	kits: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var cy_kit: Dictionary = kits.get("coyote", {})
	var sl_kit: Dictionary = kits.get("spider-lake", {})
	var an_kit: Dictionary = kits.get("ancients", {})

	var m_red := mats["red_basalt"] as Material
	var m_cop := mats["malachite_rock"] as Material
	var m_tuff := mats["travertine"] as Material
	var m_dark := mats["columnar_basalt"] as Material
	var m_peat := mats["peat_dark"] as Material
	var m_ice := mats["ice_core"] as Material
	var m_silk := mats["golden_silk"] as Material
	var m_circuit := mats["glow_house_circuit"] as Material

	var buildings_placed := 0
	var vessels_placed := 0
	var boundary_stones := 0
	var shun_stones := 0
	var circuit_traces := 0
	var fog_emitters: Array[CPUParticles3D] = []
	var rng := KRand.Stream.new(0x4F4C4C46 + (biome_id + "/" + station_id).hash())
	var trade_anchor := Vector2(18.0, 22.0)

	match biome_id + "/" + station_id:
		"outland-gate/narrows":
			# 1. Derbent Long Wall across the Narrows (`z = -18.0 m`): Toll Gate on God's Road `(-34, -18)`,
			#    Water-Gate over braided Hau-Gel river `(10, -18)`, Wall Runs, Bastion Towers, & West Shoulder Citadel!
			for wb: Array in [
				["cy_toll_gate", "CoyoteSeedLawTollGate", -34.0, -18.0, 0.0, 1.0, 15.0],
				["cy_water_gate", "CoyoteHauGelWaterGate", 10.0, -18.0, 0.0, 1.0, 16.0],
				["cy_wall_run", "DerbentWallWest1", -56.0, -18.0, 0.0, 1.0, 11.0],
				["cy_wall_run", "DerbentWallWest2", -82.0, -19.5, 0.08, 1.0, 11.0],
				["cy_wall_run", "DerbentWallMid", -12.0, -18.0, 0.0, 1.0, 11.0],
				["cy_wall_run", "DerbentWallEast1", 34.0, -18.0, 0.0, 1.0, 11.0],
				["cy_wall_run", "DerbentWallEast2", 60.0, -17.0, -0.06, 1.0, 11.0],
				["cy_wall_tower", "DerbentTowerWest", -70.0, -18.5, 0.0, 1.0, 10.0],
				["cy_wall_tower", "DerbentTowerCenter", -22.0, -18.0, 0.0, 1.0, 10.0],
				["cy_wall_tower", "DerbentTowerEast", 48.0, -17.5, 0.0, 1.0, 10.0],
				["cy_postern", "DerbentEastPostern", 76.0, -16.5, -0.1, 1.0, 10.0],
				["cy_citadel", "WestShoulderGateCitadel", -142.0, -24.0, 0.35, 1.0, 20.0],
				["cy_fodder_pit", "SeedLawQuarantineFodderPit", -48.0, 12.0, 0.2, 1.0, 9.5],
				["cy_phoenix_altar", "RunnerBirdGateShrine", -22.0, 16.0, -0.35, 0.9, 8.5],
				["cy_runners_post", "GodsRoadRunnersPost", -42.0, -46.0, 0.15, 1.0, 11.0],
				["cy_milestone", "GodsRoadMilestoneSouth", -31.0, 32.0, 0.0, 1.0, 5.0],
				["cy_milestone", "GodsRoadMilestoneNorth", -36.0, -56.0, 0.0, 1.0, 5.0],
			]:
				if _seat_kit(root, cy_kit, str(wb[0]), str(wb[1]), float(wb[2]), float(wb[3]), float(wb[4]), float(wb[5]), sampler, m_dark, avoid_2d, float(wb[6])) != null:
					buildings_placed += 1
			# Live smoke rising from the Seed-Law fodder-burning pit (`(-48, 12)`)!
			var fpy := float(sampler.call("terrain_h", -48.0, 12.0))
			_add_mist_or_smoke_emitter(root, "SeedLawFodderSmoke", Vector3(-48.0, fpy + 1.4, 12.0), Color(0.58, 0.56, 0.54, 0.46), 20, 4.2, 1.9, 1.8, 3.8)
			# En-echelon fault-wall basalt buttresses
			for fi: int in range(10):
				var fx := (-104.0 - 12.0 * float(fi % 3)) if fi < 5 else (96.0 + 14.0 * float(fi % 3))
				var fz := lerpf(-85.0, 85.0, float(fi % 5) / 4.0)
				var fym := _min_footprint_terrain_y(sampler, fx, fz, 5.5)
				var butt := MeshInstance3D.new()
				butt.name = "GateFaultButtress_%d" % fi
				butt.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(9.5, 16.0 + 4.0 * float(fi % 3), 8.2), 0.12, m_dark, 8100 + fi, 12, 8)
				butt.material_override = m_dark
				butt.position = Vector3(fx, fym - 0.40, fz)
				butt.rotation.y = float(fi) * 0.45
				root.add_child(butt)
			trade_anchor = Vector2(-24.0, 4.0)

		"outland-gate/west-bench":
			# 1. 5-stepped Cream-and-Ochre Travertine Gour Terraces + Warm Seep Steam!
			for ti: int in range(5):
				var tx := lerpf(-30.0, 10.0, float(ti) / 4.0)
				var tz := lerpf(-18.0, 26.0, float(ti) / 4.0) + 4.0 * sin(float(ti) * 1.3)
				var ty := float(sampler.call("terrain_h", tx, tz))
				var tym := _min_footprint_terrain_y(sampler, tx, tz, 8.2)
				var gour := MeshInstance3D.new()
				gour.name = "WestBenchTravertineGour_%d" % ti
				gour.mesh = _build_rim_collar_mesh(5.6, 8.0, 0.72, maxf(1.8, ty - tym + 1.1), 22, m_tuff, 0.08)
				gour.position = Vector3(tx, ty, tz)
				root.add_child(gour)
				var pw := MeshInstance3D.new()
				pw.name = "WestBenchSeepPool_%d" % ti
				pw.mesh = _build_disc_mesh(5.3, 20, pool_water_mat)
				pw.position = Vector3(tx, ty + 0.52, tz)
				root.add_child(pw)
				_add_mist_or_smoke_emitter(root, "WestBenchSeepSteam_%d" % ti, Vector3(tx, ty + 0.9, tz), Color(0.94, 0.96, 0.99, 0.36), 14, 3.4, 1.3, 3.2, 4.4)
				avoid_2d.append(Vector3(tx, tz, 9.2))
			# 2. Arachnoid Columnar Basalt "Singing Organ-Buttress" Dike Rib (`z ~ -52 + 0.14*x`)!
			for oi: int in range(18):
				var ox := lerpf(-62.0, 46.0, float(oi) / 17.0)
				var oz := -52.0 + 0.14 * ox + 1.6 * sin(float(oi) * 1.9)
				var oym := _min_footprint_terrain_y(sampler, ox, oz, 2.4)
				var col_h := 11.5 + 7.5 * sin(float(oi) * 0.42 + 0.5)
				var org := MeshInstance3D.new()
				org.name = "ArachnoidSingingOrganColumn_%d" % oi
				var st_o := SurfaceTool.new()
				st_o.begin(Mesh.PRIMITIVE_TRIANGLES)
				OlFlora.add_tube(st_o, [Vector3(0, -1.2, 0), Vector3(0.15, col_h * 0.5, 0.1), Vector3(0.28, col_h, 0.18)], [1.65, 1.52, 1.32], [Color.WHITE, Color.WHITE, Color(0.88, 0.90, 0.94)], 6)
				var om := st_o.commit()
				om.surface_set_material(0, m_dark)
				org.mesh = om
				org.position = Vector3(ox, oym, oz)
				org.set_meta("is_organ_buttress", true)
				root.add_child(org)
				avoid_2d.append(Vector3(ox, oz, 3.6))
			# 3. Mineral-Spring Bathhouse & Caravanserai (`coyote` + `spider-lake`)
			for bb: Array in [
				["cy_wash", "CoyoteMineralSpringBath", 32.0, 12.0, -0.8],
				["cy_hall", "CoyoteBenchCouncilHall", 44.0, 22.0, -1.2],
				["cy_runners_post", "WestBenchRunnersPost", 24.0, -16.0, 0.5],
			]:
				if _seat_kit(root, cy_kit, str(bb[0]), str(bb[1]), float(bb[2]), float(bb[3]), float(bb[4]), 1.0, sampler, m_tuff, avoid_2d, 12.0) != null:
					buildings_placed += 1
			if _seat_kit(root, sl_kit, "sl_inn_caravan", "SpiderLakeBenchCaravanserai", 52.0, -2.0, -1.55, 1.0, sampler, m_tuff, avoid_2d, 15.0) != null:
				buildings_placed += 1
			trade_anchor = Vector2(28.0, 0.0)

		"outland-gate/tarn":
			# 1. 22 Jökulhlaup Giant Current-Ripple Flood Erratics across `x > 34` and `z > 56`!
			for ei: int in range(22):
				var ex := lerpf(32.0, 148.0, float(rng.next())) if ei < 14 else lerpf(-68.0, 95.0, float(rng.next()))
				var ez := lerpf(-64.0, 118.0, float(rng.next())) if ei < 14 else lerpf(58.0, 138.0, float(rng.next()))
				var eym := _min_footprint_terrain_y(sampler, ex, ez, 2.6)
				if float(sampler.call("water_h", ex, ez)) > eym + 0.3:
					continue
				var esz := Vector3(2.4 + 2.6 * float(rng.next()), 1.8 + 2.0 * float(rng.next()), 2.0 + 2.2 * float(rng.next()))
				var err := MeshInstance3D.new()
				err.name = "JokulhlaupFloodErratic_%d" % ei
				var emat := m_red if (ei % 2 == 0) else m_dark
				err.mesh = OrganicLoft.build_bevelled_rock_mesh(esz, 0.14, emat, 8300 + ei, 11, 7)
				err.material_override = emat
				err.position = Vector3(ex, eym - 0.28, ez)
				err.rotation = Vector3(0.06 * sin(float(ei)), float(rng.next()) * TAU, 0.06 * cos(float(ei)))
				err.set_meta("is_jokulhlaup_erratic", true)
				root.add_child(err)
				avoid_2d.append(Vector3(ex, ez, maxf(esz.x, esz.z) * 0.85))
			for tb: Array in [
				["cy_runners_post", "UpperTarnWaystation", 48.0, -24.0, -0.6],
				["cy_cairn", "TarnFloodLineCairn1", 38.0, 12.0, 0.2],
				["cy_cairn", "TarnFloodLineCairn2", 22.0, 48.0, 1.1],
				["cy_milestone", "TarnRoadMilestone", 42.0, -44.0, 0.0],
			]:
				if _seat_kit(root, cy_kit, str(tb[0]), str(tb[1]), float(tb[2]), float(tb[3]), float(tb[4]), 1.0, sampler, m_red, avoid_2d, 9.0) != null:
					buildings_placed += 1
			if _seat_water_boat(root, cy_kit, "cy_reed_boat", "UpperTarnReedBoat", -30.0, -18.0, 1521.0, 0.85, 1.0, sampler, avoid_2d) != null:
				vessels_placed += 1
			trade_anchor = Vector2(56.0, -20.0)

		"outland-gate/threshold":
			# 1. Spider Lake Silkhead Quay, Caravanserai, Reeling Market & Weir Dock (`spider-lake.glb`)!
			for sb: Array in [
				["sl_inn_caravan", "SilkheadCaravanserai", -58.0, 30.0, 0.45, 15.0],
				["sl_barge_quay", "SilkheadBargeQuay", -48.0, 22.0, 0.15, 14.0],
				["sl_reeling_market", "SilkheadReelingMarket", -66.0, 48.0, 0.65, 13.0],
				["sl_weaver_hall", "SilkheadWeaverHall", -46.0, 52.0, -0.25, 13.0],
				["sl_weir_dock", "EstuaryEastWeirDock", 44.0, 26.0, -0.45, 13.0],
			]:
				if _seat_kit(root, sl_kit, str(sb[0]), str(sb[1]), float(sb[2]), float(sb[3]), float(sb[4]), 1.0, sampler, m_tuff, avoid_2d, float(sb[5])) != null:
					buildings_placed += 1
			if _seat_kit(root, cy_kit, "cy_milestone", "GodsRoadTerminusMilestone", -42.0, 28.0, 0.2, 1.0, sampler, m_dark, avoid_2d, 5.5) != null:
				buildings_placed += 1
			if _seat_water_boat(root, cy_kit, "cy_reed_boat", "SpiderLakeThresholdSkiff", -18.0, -6.0, 1396.0, 0.4, 1.15, sampler, avoid_2d) != null:
				vessels_placed += 1
			# 2. Golden Canopy Spider-Silk Web Spans strung strictly across dry-bank gallery trees (`y > water + 4.4 m`)!
			var silk_st := SurfaceTool.new()
			silk_st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for wi: int in range(8):
				var wx0 := (-64.0 + 7.5 * float(wi)) if wi < 4 else (40.0 + 7.5 * float(wi - 4))
				var wz0 := 34.0 + 9.0 * float(wi % 4)
				var wy0 := maxf(float(sampler.call("terrain_h", wx0, wz0)), 1397.4)
				var p_a := Vector3(wx0 - 4.2, wy0 + 4.5, wz0 - 2.0)
				var p_b := Vector3(wx0 + 4.2, wy0 + 4.8, wz0 + 2.0)
				var p_m := (p_a + p_b) * 0.5 - Vector3(0.0, 0.85, 0.0)
				OlFlora.add_tube(silk_st, [p_a, p_m, p_b], [0.032, 0.024, 0.032], [Color(1.0, 0.86, 0.42), Color(1.0, 0.92, 0.58), Color(1.0, 0.86, 0.42)], 5)
				for ri2: int in range(3):
					var rr := 0.55 + 0.45 * float(ri2)
					OlFlora.add_tube(silk_st, [p_m + Vector3(-rr, rr * 0.5, 0), p_m + Vector3(0, -rr * 0.6, 0), p_m + Vector3(rr, rr * 0.5, 0)], [0.018, 0.018, 0.018], [Color(1.0, 0.90, 0.52), Color(1.0, 0.90, 0.52), Color(1.0, 0.90, 0.52)], 4)
			var silk_m := silk_st.commit()
			if silk_m.get_surface_count() > 0:
				silk_m.surface_set_material(0, m_silk)
				var silk_mi := MeshInstance3D.new()
				silk_mi.name = "SpiderLakeGoldenSilkWebSpans"
				silk_mi.mesh = silk_m
				silk_mi.set_meta("is_golden_silk_span", true)
				root.add_child(silk_mi)
			trade_anchor = Vector2(-44.0, 22.0)

		"outlands/fog-wall":
			# 1. Orographic `ATMOS.fogBelt` Cloud Band (`z in [-142, -38]`, `y ~ +3,480..+3,610 m`, `0` emission!)
			for fbi: int in range(7):
				var fbx := lerpf(-135.0, 135.0, float(fbi) / 6.0)
				var fbz := -96.0 + 18.0 * sin(float(fbi) * 1.4)
				var fby := float(sampler.call("terrain_h", fbx, fbz))
				var fe := _add_mist_or_smoke_emitter(
					root, "OutlandsOrographicFogBelt_%d" % fbi,
					Vector3(fbx, fby + 6.5, fbz), Color(0.86, 0.89, 0.95, 0.34),
					22, 6.5, 0.65, 22.0, 26.0, Vector2(0.42, 0.14)
				)
				fe.set_meta("is_fog_belt", true)
				fog_emitters.append(fe)
			# 2. Copper-Malachite Mesa Cap & Open-Cast Pit Outcrops + Peak Tribe Tappers' & Prospectors' Camp!
			for mb: Vector3 in [Vector3(104.0, 96.0, 14.0), Vector3(-102.0, 62.0, 9.5), Vector3(-52.0, 108.0, 8.5)]:
				var mym := _min_footprint_terrain_y(sampler, mb.x, mb.y, mb.z * 0.7)
				var mrock := MeshInstance3D.new()
				mrock.name = "FogWallCopperOutcrop"
				mrock.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(mb.z, mb.z * 0.62, mb.z * 0.84), 0.13, m_cop, 8450 + int(absf(mb.x)), 12, 7)
				mrock.material_override = m_cop
				mrock.position = Vector3(mb.x, mym - 0.35, mb.y)
				root.add_child(mrock)
				avoid_2d.append(Vector3(mb.x, mb.y, mb.z * 0.78))
			for fwb: Array in [
				["cy_tappers_camp", "CoyoteVeilTappersCamp", -34.0, -24.0, 0.35],
				["cy_adit", "GemShoulderCopperAdit", -62.0, 68.0, 0.85],
				["cy_ore_bench", "GemShoulderOreBench", -48.0, 60.0, 0.45],
				["cy_cairn", "FogRimWayCairn", -18.0, -78.0, 0.1],
			]:
				if _seat_kit(root, cy_kit, str(fwb[0]), str(fwb[1]), float(fwb[2]), float(fwb[3]), float(fwb[4]), 1.0, sampler, m_red, avoid_2d, 11.5) != null:
					buildings_placed += 1
			boundary_stones += _place_seam_boundary_stones(root, vor, sampler, cy_kit, m_red, m_cop, avoid_2d, 6, 101)
			trade_anchor = Vector2(-22.0, -16.0)

		"outlands/river":
			# Valley Tribe Irrigated Bronze-Age Terrace Village (`x in [-110, -24]`) + `+705 m` Lake Reed-Houses & Boats!
			for rvb: Array in [
				["cy_terrace_wall", "ValleyTerraceWall1", -42.0, -28.0, 1.57, 10.0],
				["cy_terrace_wall", "ValleyTerraceWall2", -62.0, -6.0, 1.57, 10.0],
				["cy_terrace_wall", "ValleyTerraceWall3", -82.0, 14.0, 1.57, 10.0],
				["cy_house_head", "ValleyHeadmanHouse", -54.0, -16.0, 1.48, 13.0],
				["cy_house_mid", "ValleyTerraceHouseN", -68.0, -34.0, 1.55, 11.5],
				["cy_house_mid", "ValleyTerraceHouseS", -48.0, 16.0, 1.42, 11.5],
				["cy_house_poor", "ValleyCottageW", -76.0, 2.0, 1.60, 10.5],
				["cy_granary", "ValleyTerraceGranary", -38.0, -42.0, 1.25, 10.0],
				["cy_loom_house", "ValleyFibreLoomHouse", -58.0, 32.0, 1.35, 11.0],
				["cy_mill", "ValleyStreamMill", -10.0, -18.0, 0.25, 11.0],
				["cy_lake_house", "LakeReedPileHouse1", -22.0, 56.0, 0.45, 11.5],
				["cy_lake_house", "LakeReedPileHouse2", 28.0, 62.0, -0.55, 11.5],
				["cy_fish_weir", "ValleyRiverFishWeir", 12.0, 24.0, 0.20, 10.0],
			]:
				if _seat_kit(root, cy_kit, str(rvb[0]), str(rvb[1]), float(rvb[2]), float(rvb[3]), float(rvb[4]), 1.0, sampler, m_red, avoid_2d, float(rvb[5])) != null:
					buildings_placed += 1
			for rb_boat: Array in [["ValleyLakeReedBoat1", -4.0, 66.0, 0.65], ["ValleyLakeReedBoat2", 14.0, 82.0, -0.85]]:
				if _seat_water_boat(root, cy_kit, "cy_reed_boat", str(rb_boat[0]), float(rb_boat[1]), float(rb_boat[2]), 705.0, float(rb_boat[3]), 1.05, sampler, avoid_2d) != null:
					vessels_placed += 1
			boundary_stones += _place_seam_boundary_stones(root, vor, sampler, cy_kit, m_red, m_cop, avoid_2d, 5, 202)
			trade_anchor = Vector2(-34.0, -4.0)

		"outlands/gems":
			# Muzo-Style Emerald & Persian Turquoise Quarry, Copper-Banded Mesas & Peak Tribe Mining Camp!
			for gmb: Vector3 in [Vector3(-98.0, -102.0, 18.0), Vector3(106.0, -86.0, 16.0), Vector3(112.0, 88.0, 17.0), Vector3(-58.0, 36.0, 8.5), Vector3(64.0, 34.0, 8.0)]:
				var gym := _min_footprint_terrain_y(sampler, gmb.x, gmb.y, gmb.z * 0.68)
				var grock := MeshInstance3D.new()
				grock.name = "GemsMalachiteTurquoiseTor"
				grock.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(gmb.z, gmb.z * 0.56, gmb.z * 0.82), 0.12, m_cop, 8550 + int(absf(gmb.x)), 12, 7)
				grock.material_override = m_cop
				grock.position = Vector3(gmb.x, gym - 0.35, gmb.y)
				root.add_child(grock)
				avoid_2d.append(Vector3(gmb.x, gmb.y, gmb.z * 0.72))
			for gkb: Array in [
				["cy_adit", "PeakTribeEmeraldAditW", -38.0, -16.0, 1.35],
				["cy_adit", "PeakTribeTurquoiseAditE", 44.0, 10.0, -1.75],
				["cy_ore_bench", "QuarryFloorOreBench1", -16.0, 18.0, 0.35],
				["cy_ore_bench", "QuarryFloorOreBench2", 22.0, -24.0, -0.85],
				["cy_wash", "EmeraldSluiceWash", -28.0, 34.0, 0.45],
				["cy_dyehouse", "LacecrustCopperDyehouse", -52.0, 12.0, 1.15],
				["cy_kiln", "TurquoiseCalciningKiln", 50.0, -22.0, -1.15],
				["cy_cliff_house", "PeakMinersCliffHouse", 74.0, -54.0, -0.75],
			]:
				if _seat_kit(root, cy_kit, str(gkb[0]), str(gkb[1]), float(gkb[2]), float(gkb[3]), float(gkb[4]), 1.0, sampler, m_cop, avoid_2d, 11.0) != null:
					buildings_placed += 1
			boundary_stones += _place_seam_boundary_stones(root, vor, sampler, cy_kit, m_red, m_cop, avoid_2d, 5, 303)
			trade_anchor = Vector2(-6.0, 28.0)

		"outlands/plains":
			# Sunrise/Sunset Coyote Tipi Camp, Ostrich Pens, Sacred Phoenix Altar, Granite Tors & 8 Seam Boundary Stones!
			for pkb: Array in [
				["cy_tipi_l", "SunriseChiefTipi", -38.0, -14.0, 0.65, 11.0],
				["cy_tipi_m", "SunriseHerderTipi1", -52.0, -4.0, 0.95, 9.5],
				["cy_tipi_m", "SunriseHerderTipi2", -26.0, -26.0, 0.35, 9.5],
				["cy_tipi_m", "SunriseHerderTipi3", -48.0, -28.0, 1.25, 9.5],
				["cy_ostrich_pen", "CoyoteOstrichPen", -16.0, 8.0, 0.45, 13.5],
				["cy_feather_rack", "OstrichPlumeDryingRack", -32.0, 6.0, 0.55, 8.0],
				["cy_phoenix_altar", "SacredGoldbirdAltar", -6.0, -38.0, 0.15, 9.5],
				["cy_fold", "SteppeGoatFold", -64.0, 16.0, 0.85, 11.0],
			]:
				if _seat_kit(root, cy_kit, str(pkb[0]), str(pkb[1]), float(pkb[2]), float(pkb[3]), float(pkb[4]), 1.0, sampler, m_red, avoid_2d, float(pkb[5])) != null:
					buildings_placed += 1
			for ti2: Vector3 in [Vector3(24.0, -64.0, 12.0), Vector3(-92.0, -58.0, 14.0), Vector3(-76.0, 74.0, 11.0)]:
				var tym2 := _min_footprint_terrain_y(sampler, ti2.x, ti2.y, ti2.z * 0.65)
				var tor := MeshInstance3D.new()
				tor.name = "PlainsInselbergTor"
				tor.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(ti2.z, ti2.z * 0.58, ti2.z * 0.76), 0.14, m_red, 8650 + int(absf(ti2.x)), 12, 7)
				tor.material_override = m_red
				tor.position = Vector3(ti2.x, tym2 - 0.35, ti2.y)
				root.add_child(tor)
				avoid_2d.append(Vector3(ti2.x, ti2.y, ti2.z * 0.72))
			boundary_stones += _place_seam_boundary_stones(root, vor, sampler, cy_kit, m_red, m_cop, avoid_2d, 8, 404)
			trade_anchor = Vector2(-24.0, -8.0)

		"outlands/nursery":
			# 14 Streamlined N22W (`yaw = -0.384 rad`) Wind-Fluted Desert-Varnished Yardang Rock Prows + Taboo Cairns!
			for yi: int in range(14):
				var yx := lerpf(-118.0, 118.0, fmod(float(yi) * 0.37 + 0.14, 1.0))
				var yz := lerpf(-44.0, 128.0, float(yi) / 13.0)
				var yym := _min_footprint_terrain_y(sampler, yx, yz, 4.5)
				var ylen := 13.0 + 7.0 * float(yi % 3)
				var yard := MeshInstance3D.new()
				yard.name = "NurseryN22WYardangProw_%d" % yi
				yard.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.8, 4.4 + 1.4 * float(yi % 2), ylen), 0.14, m_red, 8750 + yi, 12, 7)
				yard.material_override = m_red
				yard.position = Vector3(yx, yym - 0.35, yz)
				yard.rotation.y = -0.384 # N22W Outland-Bore wind bearing!
				yard.set_meta("is_yardang_prow", true)
				root.add_child(yard)
				avoid_2d.append(Vector3(yx, yz, ylen * 0.46))
			for nkb: Array in [
				["cy_egg_cache", "CoyoteNurseryEggCache", -48.0, 42.0, 0.45],
				["cy_cairn", "NurseryTabooCairn1", -22.0, -48.0, 0.1],
				["cy_cairn", "NurseryTabooCairn2", 32.0, -46.0, -0.4],
				["cy_cairn", "NurseryTabooCairn3", 6.0, 26.0, 0.8],
			]:
				if _seat_kit(root, cy_kit, str(nkb[0]), str(nkb[1]), float(nkb[2]), float(nkb[3]), float(nkb[4]), 1.0, sampler, m_red, avoid_2d, 7.5) != null:
					buildings_placed += 1
			boundary_stones += _place_seam_boundary_stones(root, vor, sampler, cy_kit, m_red, m_cop, avoid_2d, 5, 505)
			trade_anchor = Vector2(-36.0, 32.0)

		"outlands/house":
			# 1. TRICKSTER'S HOUSE — Ruined Arcoindian II Half-Cave Arcology (`ancients.glb`) auto-scaled via local AABB
			#    to fit cleanly inside the `(0, -38)` recessed half-cave alcove (`22 m` central comb, `15 m` wings, `11 m` quay gantry)!
			for ahb: Array in [
				["comb", "ArcoindianIIHalfCaveComb", 0.0, -40.0, 0.0, 22.0, 14.0],
				["bellhall", "ArcoindianIIBellHall", -20.0, -34.0, 0.28, 15.0, 10.5],
				["apartments", "ArcoindianIIAlcoveTiers", 20.0, -34.0, -0.28, 15.0, 10.5],
				["gantry", "ArcoindianIIQuayGantry", 0.0, 28.0, 0.0, 11.0, 8.0],
			]:
				var pk := str(ahb[0])
				var sc_an := 0.22
				for k_an: Variant in an_kit.keys():
					var ks_an := str(k_an)
					if ks_an == pk or ks_an.begins_with(pk + "__") or ks_an.begins_with(pk + "#"):
						var an_src := an_kit[ks_an] as Node3D
						if an_src != null:
							var an_bb := KitPbrHydrator.compute_local_aabb(an_src)
							var max_xz := maxf(1.0, maxf(an_bb.size.x, an_bb.size.z))
							sc_an = clampf(float(ahb[5]) / max_xz, 0.06, 0.65)
						break
				var an_inst := _seat_kit(root, an_kit, pk, str(ahb[1]), float(ahb[2]), float(ahb[3]), float(ahb[4]), sc_an, sampler, m_dark, avoid_2d, float(ahb[6]))
				if an_inst != null:
					an_inst.set_meta("is_arcoindian_ruin", true)
					buildings_placed += 1
			# Grounded half-cave cliff shoulders & recessed overhang hood framing the arcology alcove
			for pier_s: float in [-1.0, 1.0]:
				var px_p := pier_s * 38.0
				var pz_p := -44.0
				var pym_p := _min_footprint_terrain_y(sampler, px_p, pz_p, 8.5)
				var pier := MeshInstance3D.new()
				pier.name = "HalfCaveSidePier_%s" % ("W" if pier_s < 0.0 else "E")
				pier.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(24.0, 22.0, 24.0), 0.16, m_red, 8810 + int(pier_s + 2.0), 12, 7)
				pier.material_override = m_red
				pier.position = Vector3(px_p, pym_p - 0.60, pz_p)
				root.add_child(pier)
			for abi: int in range(5):
				var ab_t := float(abi) / 4.0 - 0.5
				var abx := ab_t * 64.0
				var abz := -49.0 + absf(ab_t) * 6.0
				var aby := float(sampler.call("terrain_h", 0.0, -38.0)) + 16.0 - 3.2 * ab_t * ab_t
				var brow := MeshInstance3D.new()
				brow.name = "HalfCaveOverhangArch_%d" % abi
				brow.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(22.5, 8.5, 22.0), 0.16, m_red, 8820 + abi, 12, 7)
				brow.material_override = m_red
				brow.position = Vector3(abx, aby, abz)
				brow.rotation.y = ab_t * 0.40
				root.add_child(brow)

			# 2. AWARE `house` COLONY CIRCUIT-TRACING COPPER `lacecrust` CONDUITS!
			#    Crisp separated right-angle PCB-like turquoise-copper mycelial traces + junction nodes!
			var cst := SurfaceTool.new()
			cst.begin(Mesh.PRIMITIVE_TRIANGLES)
			for ci: int in range(12):
				var x_lane := lerpf(-24.0, 24.0, float(ci) / 11.0)
				var p0_xz := Vector2(x_lane * 0.55, -33.0)
				var z_knee := -21.0 + 4.5 * float(ci % 3)
				var p1_xz := Vector2(p0_xz.x, z_knee)
				var p2_xz := Vector2(x_lane, z_knee)
				var p3_xz := Vector2(x_lane, z_knee + 12.0 + 3.5 * float((ci + 1) % 3))
				var trace_pts: Array[Vector3] = []
				var trace_rads: Array[float] = []
				var trace_cols: Array[Color] = []
				for wp_xz: Vector2 in [p0_xz, p1_xz, p2_xz, p3_xz]:
					var ty_c := float(sampler.call("terrain_h", wp_xz.x, wp_xz.y)) + 0.09
					trace_pts.append(Vector3(wp_xz.x, ty_c, wp_xz.y))
					trace_rads.append(0.085)
					trace_cols.append(Color(0.28, 0.90, 0.82))
				OlFlora.add_tube(cst, trace_pts, trace_rads, trace_cols, 6)
				# Small PCB junction pad at `p2_xz`
				var j_y := float(sampler.call("terrain_h", p2_xz.x, p2_xz.y)) + 0.05
				OlFlora.add_crust_plaque(cst, Vector3(p2_xz.x, j_y, p2_xz.y), 0.26, 0.08, 0.12, Color(0.36, 0.96, 0.88), Color(0.22, 0.78, 0.72), 6, 0.08, 10)
				circuit_traces += 1
			var cm := cst.commit()
			if cm.get_surface_count() > 0:
				cm.surface_set_material(0, m_circuit)
				var cmi := MeshInstance3D.new()
				cmi.name = "AwareHouseCircuitLacecrustConduits"
				cmi.mesh = cm
				cmi.set_meta("is_aware_house_circuit", true)
				cmi.set_meta("colony", "house")
				root.add_child(cmi)

			# 3. TABOO RING OF `10` CANTED OUTWARD-FACING TURNED-AWAY SHUN STONES (`r ~ 44 m` around `(0, -24)`)!
			for si: int in range(10):
				var sa := lerpf(-2.05, 2.05, float(si) / 9.0)
				var sx := sin(sa) * 44.0
				var sz := -24.0 + cos(sa) * 42.0
				var sym := _min_footprint_terrain_y(sampler, sx, sz, 1.1)
				if float(sampler.call("water_h", sx, sz)) > sym - 0.10:
					sz = 19.0
					sym = _min_footprint_terrain_y(sampler, sx, sz, 1.1)
				var shun := Node3D.new()
				shun.name = "CoyoteTurnedAwayShunStone_%d" % si
				shun.position = Vector3(sx, sym - 0.30, sz)
				var out_yaw := atan2(sx, sz + 24.0)
				shun.rotation = Vector3(0.16, out_yaw, 0.05 * sin(float(si)))
				shun.set_meta("is_shun_stone", true)
				shun.set_meta("turned_away_from_house", true)
				var smono := MeshInstance3D.new()
				smono.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.05, 2.85, 0.62), 0.08, m_dark, 8900 + si, 10, 7)
				smono.material_override = m_dark
				smono.position.y = 0.0
				shun.add_child(smono)
				# Carved warning face strictly on the OUTWARD (+Z local) side, turned away from the ruin!
				var sband := MeshInstance3D.new()
				sband.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.82, 0.46, 0.20), 0.04, m_cop, 8950 + si, 8, 5)
				sband.material_override = m_cop
				sband.position = Vector3(0.0, 1.55, 0.28)
				shun.add_child(sband)
				root.add_child(shun)
				avoid_2d.append(Vector3(sx, sz, 4.8))
				shun_stones += 1
			trade_anchor = Vector2(16.0, 30.0)

		"outlands/mires":
			# 5 Frost-Heaved Peat/Ice-Cored Palsa Mounds with Exposed Segregational Ice Lenses + Winter Trapping Camp!
			for pi: int in range(5):
				var pspec: Vector3 = [
					Vector3(-36.0, -24.0, 11.5), Vector3(34.0, -18.0, 10.5),
					Vector3(-12.0, 26.0, 9.5), Vector3(56.0, 28.0, 12.0), Vector3(-68.0, -52.0, 11.0),
				][pi]
				var pym := _min_footprint_terrain_y(sampler, pspec.x, pspec.y, pspec.z * 0.55)
				var palsa_peat := MeshInstance3D.new()
				palsa_peat.name = "MireCutPeatFace_%d" % pi
				palsa_peat.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(pspec.z * 0.85, 2.35, pspec.z * 0.65), 0.14, m_peat, 9010 + pi, 12, 6)
				palsa_peat.material_override = m_peat
				palsa_peat.position = Vector3(pspec.x, pym - 0.35, pspec.y)
				palsa_peat.set_meta("is_palsa_mound", true)
				root.add_child(palsa_peat)
				var ice_lens := MeshInstance3D.new()
				ice_lens.name = "PalsaSegregationalIceCore_%d" % pi
				ice_lens.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(pspec.z * 0.50, 1.35, 1.65), 0.10, m_ice, 9050 + pi, 10, 5)
				ice_lens.material_override = m_ice
				ice_lens.position = Vector3(pspec.x, pym + 0.15, pspec.y + pspec.z * 0.24)
				root.add_child(ice_lens)
				avoid_2d.append(Vector3(pspec.x, pspec.y, pspec.z * 0.60))
			for mkb: Array in [
				["cy_tipi_l", "CoyoteMireWinterTipiChief", -18.0, 26.0, 0.55, 11.0],
				["cy_tipi_m", "CoyoteTrappersWinterTipi1", -28.0, 30.0, 0.25, 9.5],
				["cy_tipi_m", "CoyoteTrappersWinterTipi2", -8.0, 32.0, -0.35, 9.5],
				["cy_kiln", "BogIronRoastingFurnace", -36.0, 22.0, 0.95, 10.0],
			]:
				if _seat_kit(root, cy_kit, str(mkb[0]), str(mkb[1]), float(mkb[2]), float(mkb[3]), float(mkb[4]), 1.0, sampler, m_peat, avoid_2d, float(mkb[5])) != null:
					buildings_placed += 1
			boundary_stones += _place_seam_boundary_stones(root, vor, sampler, cy_kit, m_dark, m_cop, avoid_2d, 4, 707)
			trade_anchor = Vector2(-14.0, 20.0)

	var trade_placed := _spawn_trade_and_stele(root, biome_id, station_id, trade_anchor.x, trade_anchor.y, sampler, mats, avoid_2d)

	return {
		"buildings_placed": buildings_placed,
		"vessels_placed": vessels_placed,
		"boundary_stones": boundary_stones,
		"shun_stones": shun_stones,
		"circuit_traces": circuit_traces,
		"fog_emitters": fog_emitters,
		"trade_goods_placed": trade_placed,
	}


static func _spawn_trade_and_stele(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	tx0: float,
	tz0: float,
	sampler: RefCounted,
	mats: Dictionary,
	avoid_2d: Array
) -> int:
	var goods_specs: Array = [
		["muzo_emerald_crystal_casket", Vector2(-1.5, -0.8), Vector3(0.82, 0.52, 0.62), "malachite_rock"],
		["persian_turquoise_nodule_crate", Vector2(0.0, -1.0), Vector3(0.90, 0.56, 0.66), "malachite_rock"],
		["coyote_ostrich_plume_bundle", Vector2(1.5, -0.7), Vector3(1.06, 0.48, 0.60), "travertine"],
		["combmast_seam_incense_gum", Vector2(-1.2, 0.8), Vector3(0.70, 0.76, 0.70), "amber_gum"],
		["bluegreen_lacecrust_dye_cake", Vector2(0.1, 0.9), Vector3(0.78, 0.44, 0.58), "malachite_rock"],
		["scarlet_ember_warden_dye_jar", Vector2(1.4, 0.8), Vector3(0.64, 0.84, 0.64), "scarlet_dye"],
	]
	if station_id == "mires":
		goods_specs.append(["cut_mire_peat_brick_hod", Vector2(-0.6, 1.8), Vector3(0.96, 0.54, 0.64), "peat_dark"])
		goods_specs.append(["bog_iron_bloom_ingot", Vector2(0.8, 1.8), Vector3(0.80, 0.42, 0.54), "columnar_basalt"])
	elif biome_id == "outland-gate":
		goods_specs.append(["spider_lake_golden_silk_bale", Vector2(0.2, 1.8), Vector3(1.04, 0.58, 0.68), "golden_silk"])

	var grp := Node3D.new()
	grp.name = "OlTradeAndSteleDepot"
	parent.add_child(grp)
	avoid_2d.append(Vector3(tx0, tz0, 7.5))

	var placed := 0
	for si: int in range(goods_specs.size()):
		var sr: Array = goods_specs[si]
		var off: Vector2 = sr[1]
		var sz: Vector3 = sr[2]
		var px := tx0 + off.x
		var pz := tz0 + off.y
		var ymin := _min_footprint_terrain_y(sampler, px, pz, maxf(sz.x, sz.z) * 0.55)
		var m_use := mats.get(str(sr[3]), mats["red_basalt"]) as Material
		var mi := MeshInstance3D.new()
		mi.name = "OlTradeCargo_%s" % str(sr[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.08, m_use, 9101 + si * 17, 10, 6)
		mi.material_override = m_use
		mi.position = Vector3(px, ymin - 0.12, pz)
		mi.set_meta("trade_good", str(sr[0]))
		grp.add_child(mi)
		placed += 1

	var sx := tx0 - 2.3
	var sz_p := tz0 + 0.4
	var sy := _min_footprint_terrain_y(sampler, sx, sz_p, 0.65)
	var stele_m := mats["red_basalt"] as Material
	var stele := MeshInstance3D.new()
	stele.name = "OlKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.86, 1.92, 0.42), 0.06, stele_m, 9199, 10, 8)
	stele.material_override = stele_m
	stele.position = Vector3(sx, sy - 0.18, sz_p)
	grp.add_child(stele)

	var pq := MeshInstance3D.new()
	pq.name = "OlKScriptPlaque"
	var qm := QuadMesh.new()
	qm.size = Vector2(0.60, 0.42)
	pq.mesh = qm
	pq.material_override = KScript.qori_plaque_mat(biome_id + " " + station_id)
	pq.position = Vector3(sx, sy + 1.10, sz_p + 0.24)
	grp.add_child(pq)

	return placed
