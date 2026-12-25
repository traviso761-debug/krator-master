class_name GirderTerrainTrees
extends MavsRefugeTerrainTrees
## Valley Terrain (`±1,600 m` detailed + `±3,600 m` far rim), Flowing Brook (`~6.8 m` wide),
## 3-Step SW Cascade (`-200, 170`), 3 Walkable Timber Country-Road Bridges, 46 Shorter `150–270 m`
## Hypertrees (`0.58x` Mav's Refuge scale), 220 Far Forest Silhouettes, and Hyperjungle Understory
## for Godot-Native Girder (`Gördar`).


func build_all(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	terrain_root: Node3D,
	water_root: Node3D,
	trees_root: Node3D,
	flora_root: Node3D
) -> void:
	_build_terrain_and_far_skirt(layout, mat_lib, terrain_root)
	_build_girder_brook_cascade_and_bridges(layout, mat_lib, water_root, terrain_root)
	_build_hypertrees_and_boughs(layout, mat_lib, trees_root)
	_build_understory_fungi_and_grass(layout, mat_lib, flora_root)


func _build_girder_brook_cascade_and_bridges(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	water_root: Node3D,
	terrain_root: Node3D
) -> void:
	var b_bridges: Array = layout.get("brook_bridges") if "brook_bridges" in layout else []
	river_mat = _make_flowing_river_shader_mat(mat_lib)

	var water_st := SurfaceTool.new()
	water_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shingle_st := SurfaceTool.new()
	shingle_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var n_samples: int = 380
	var s0: float = 1200.0
	var s1: float = layout.river_len - 1200.0

	for i: int in range(n_samples):
		var sa: float = lerpf(s0, s1, float(i) / float(n_samples))
		var sb_s: float = lerpf(s0, s1, float(i + 1) / float(n_samples))
		var in_chute: bool = false
		for cat_chk: Dictionary in layout.cataracts:
			var cs_chk: float = float(cat_chk["s"])
			var cr_chk: float = float(cat_chk["run"])
			if sb_s > cs_chk - cr_chk * 0.26 and sa < cs_chk + cr_chk * 0.34:
				in_chute = true
				break
		if in_chute:
			continue

		var ra: Dictionary = layout.river_at(sa)
		var rb_d: Dictionary = layout.river_at(sb_s)
		var na := Vector2(-float(ra["tz"]), float(ra["tx"]))
		var nb := Vector2(-float(rb_d["tz"]), float(rb_d["tx"]))
		var hwa: float = layout.river_half_at(sa) + 5.2
		var hwb: float = layout.river_half_at(sb_s) + 5.2
		var wya: float = layout.river_level(sa)
		var wyb: float = layout.river_level(sb_s)

		var p00 := Vector3(float(ra["x"]) - na.x * hwa, wya, float(ra["z"]) - na.y * hwa)
		var p01 := Vector3(float(ra["x"]) + na.x * hwa, wya, float(ra["z"]) + na.y * hwa)
		var p10 := Vector3(float(rb_d["x"]) - nb.x * hwb, wyb, float(rb_d["z"]) - nb.y * hwb)
		var p11 := Vector3(float(rb_d["x"]) + nb.x * hwb, wyb, float(rb_d["z"]) + nb.y * hwb)
		var va_uv: float = sa * 0.06
		var vb_uv: float = sb_s * 0.06
		_emit_quad_outward(
			water_st,
			p00, Vector3.UP, Vector2(0.0, va_uv),
			p10, Vector3.UP, Vector2(0.0, vb_uv),
			p11, Vector3.UP, Vector2(1.0, vb_uv),
			p01, Vector3.UP, Vector2(1.0, va_uv)
		)

		# Wet shingle/pebble bank bars along curving inner reaches (`|x|,|z| < 1,350 m`)
		if absf(p00.x) < 1350.0 and absf(p00.z) < 1350.0 and i % 2 == 0:
			var bend_k: float = sin(sa * 0.017 + 0.8)
			if absf(bend_k) > 0.42:
				var sd_bar: float = 1.0 if bend_k > 0.0 else -1.0
				var bar_in: float = layout.river_half_at(sa) - 0.8
				var bar_out: float = layout.river_half_at(sa) + 4.4
				var b00 := Vector3(float(ra["x"]) + na.x * sd_bar * bar_in, wya - 0.14, float(ra["z"]) + na.y * sd_bar * bar_in)
				var b01 := Vector3(float(ra["x"]) + na.x * sd_bar * bar_out, wya + 0.28, float(ra["z"]) + na.y * sd_bar * bar_out)
				var b10 := Vector3(float(rb_d["x"]) + nb.x * sd_bar * bar_in, wyb - 0.14, float(rb_d["z"]) + nb.y * sd_bar * bar_in)
				var b11 := Vector3(float(rb_d["x"]) + nb.x * sd_bar * bar_out, wyb + 0.28, float(rb_d["z"]) + nb.y * sd_bar * bar_out)
				_emit_quad_outward(shingle_st, b00, Vector3.UP, Vector2(0, 0), b10, Vector3.UP, Vector2(0, 1), b11, Vector3.UP, Vector2(1, 1), b01, Vector3.UP, Vector2(1, 0))
				_emit_quad_outward(shingle_st, b00, Vector3.UP, Vector2(0, 0), b01, Vector3.UP, Vector2(1, 0), b11, Vector3.UP, Vector2(1, 1), b10, Vector3.UP, Vector2(0, 1))

	var wm: ArrayMesh = water_st.commit()
	if wm.get_surface_count() > 0:
		var wmi := MeshInstance3D.new()
		wmi.name = "GirderBrookWater"
		wmi.mesh = wm
		wmi.material_override = river_mat
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water_root.add_child(wmi)
		stats["water_meshes"] = 1

	var shm: ArrayMesh = shingle_st.commit()
	if shm.get_surface_count() > 0:
		var shmi := MeshInstance3D.new()
		shmi.name = "GirderRiverShingleBars"
		shmi.mesh = shm
		shmi.material_override = mat_lib.get_mat("paddy_mud")
		terrain_root.add_child(shmi)

	# 3-Ribbon SW Cascade (`CATARACTS[0]` near `(-200, 170)`, `drop = 4.4 m`) + Arched Waterfall Curtains + Plunge Foam + Spray Mist!
	var ledge_st := SurfaceTool.new()
	ledge_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var boulder_xf: Array[Transform3D] = []

	for ci: int in range(layout.cataracts.size()):
		var cat: Dictionary = layout.cataracts[ci]
		var cs: float = float(cat["s"])
		var crun: float = float(cat["run"])
		var s_lip: float = cs - crun * 0.28
		var s_foot: float = cs + crun * 0.36
		var r_lip: Dictionary = layout.river_at(s_lip)
		var y_lip: float = layout.river_level(s_lip)
		var y_foot: float = layout.river_level(s_foot)
		var drop_h: float = maxf(3.2, y_lip - y_foot)
		var fdir := Vector3(float(r_lip["tx"]), 0.0, float(r_lip["tz"])).normalized()
		var lat := Vector3(-fdir.z, 0.0, fdir.x)
		var hw_cat: float = layout.river_half_at(cs) + 1.8
		var lip_c := Vector3(float(r_lip["x"]), y_lip + 0.08, float(r_lip["z"]))

		for sub_i: int in range(3):
			var lat_off: float = (float(sub_i) - 1.0) * (hw_cat * 0.62)
			var sub_w: float = hw_cat * 0.60
			_spawn_waterfall_curtain(
				water_root,
				"GirderCascade_Ribbon_%d_%d" % [ci, sub_i],
				lip_c + lat * lat_off,
				fdir,
				drop_h,
				s_foot - s_lip,
				sub_w,
				true
			)
			stats["waterfalls"] = int(stats["waterfalls"]) + 1

		# Rising whitewater spray mist plume above the cascade!
		var mist_p := GPUParticles3D.new()
		mist_p.name = "GirderCascade_SprayMist_%d" % ci
		mist_p.position = lip_c + fdir * ((s_foot - s_lip) * 0.55) + Vector3(0.0, -drop_h * 0.45 + 1.4, 0.0)
		mist_p.amount = 48
		mist_p.lifetime = 3.8
		mist_p.preprocess = 3.0
		mist_p.visibility_aabb = AABB(Vector3(-36.0, -10.0, -36.0), Vector3(72.0, 28.0, 72.0))
		mist_p.visibility_range_end = 480.0
		var m_pm := ParticleProcessMaterial.new()
		m_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		m_pm.emission_box_extents = Vector3(hw_cat * 0.72, 1.1, (s_foot - s_lip) * 0.34)
		m_pm.direction = Vector3(fdir.x * 0.35, 1.0, fdir.z * 0.35)
		m_pm.spread = 30.0
		m_pm.initial_velocity_min = 1.2
		m_pm.initial_velocity_max = 2.6
		m_pm.gravity = Vector3(0.0, 0.22, 0.0)
		m_pm.scale_min = 4.5
		m_pm.scale_max = 9.5
		mist_p.process_material = m_pm
		var mist_q := QuadMesh.new()
		mist_q.size = Vector2(1.0, 1.0)
		var mist_sh := Shader.new()
		mist_sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0],
		INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
		vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
		vec4(0.0, 0.0, 0.0, 1.0)
	);
}
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	float soft = pow(clamp(1.0 - r, 0.0, 1.0), 2.2);
	ALBEDO = vec3(0.84, 0.90, 0.88);
	ALPHA = soft * 0.13;
}
"""
		var mist_sm := ShaderMaterial.new()
		mist_sm.shader = mist_sh
		mist_q.material = mist_sm
		mist_p.draw_pass_1 = mist_q
		water_root.add_child(mist_p)

		# Stepped basalt rock shelves across the cataract chute
		for step_k: int in range(3):
			var fs: float = cs + (float(step_k) - 1.0) * (crun * 0.30)
			var rp_c: Dictionary = layout.river_at(fs)
			var wl_c: float = layout.river_level(fs)
			var fwd := Vector3(float(rp_c["tx"]), 0.0, float(rp_c["tz"])).normalized()
			var right := Vector3(-fwd.z, 0.0, fwd.x)
			for si_l: int in range(4):
				var u_v: float = -0.85 + float(si_l) * 0.56
				var hj_l: float = MavsRefugeLayout.hash2_i(ci * 37 + step_k * 11 + si_l, 293)
				var lx_p: float = float(rp_c["x"]) + right.x * (hw_cat * u_v)
				var lz_p: float = float(rp_c["z"]) + right.z * (hw_cat * u_v)
				var top_y: float = wl_c + lerpf(0.25, 1.15, hj_l) + (0.9 if absf(u_v) > 0.7 else 0.0)
				_add_oriented_box_mesh(ledge_st, Vector3(lx_p, top_y - 1.2, lz_p), right, fwd, lerpf(4.2, 7.6, hj_l), 2.4, lerpf(3.2, 5.4, 1.0 - hj_l * 0.5))

		for bi: int in range(42):
			var h1: float = MavsRefugeLayout.hash2_i(bi + 13, 311)
			var h2: float = MavsRefugeLayout.hash2_i(bi + 13, 419)
			var sb: float = cs + lerpf(-28.0, 32.0, h1)
			var rb_b: Dictionary = layout.river_at(sb)
			var lt := Vector2(-float(rb_b["tz"]), float(rb_b["tx"]))
			var sd: float = -1.0 if bi % 2 == 0 else 1.0
			var off_b: float = (lerpf(-0.75, 0.75, h2) * layout.river_half_at(sb)) if bi < 10 else (sd * (layout.river_half_at(sb) + lerpf(0.8, 7.5, h2)))
			var bx: float = float(rb_b["x"]) + lt.x * off_b
			var bz: float = float(rb_b["z"]) + lt.y * off_b
			var by: float = minf(layout.terrain_h(bx, bz), layout.river_level(sb) + 0.40) - 0.25
			var sc_b: float = lerpf(1.2, 3.4, h2)
			boulder_xf.append(Transform3D(Basis(Vector3.UP, h1 * TAU).scaled(Vector3(sc_b, sc_b * 0.65, sc_b * 0.88)), Vector3(bx, by + 0.15, bz)))

	# Riverbank boulders strictly along the true outer bank edge (`half + 1.5 .. half + 5.2 m` — never blocking quiet channel!)
	for ri_b: int in range(150):
		var s_q: float = lerpf(1350.0, layout.river_len - 1350.0, float(ri_b) / 150.0)
		if layout.cataract_k(s_q) > 0.35:
			continue
		var rq: Dictionary = layout.river_at(s_q)
		var rx_q: float = float(rq["x"])
		var rz_q: float = float(rq["z"])
		if absf(rx_q) > 1420.0 or absf(rz_q) > 1420.0:
			continue
		var near_br: bool = false
		for br_d_v: Variant in b_bridges:
			var br_d: Dictionary = br_d_v
			var bp: Vector3 = br_d["pos"]
			if Vector2(rx_q - bp.x, rz_q - bp.z).length() < 24.0:
				near_br = true
				break
		if near_br:
			continue
		var hq1: float = MavsRefugeLayout.hash2_i(ri_b, 719)
		var hq2: float = MavsRefugeLayout.hash2_i(ri_b, 829)
		if hq1 > 0.56:
			continue
		var sd_q: float = -1.0 if ri_b % 2 == 0 else 1.0
		var lt_q := Vector2(-float(rq["tz"]), float(rq["tx"]))
		var off_q: float = layout.river_half_at(s_q) + lerpf(1.6, 5.2, hq2)
		var bx_q: float = rx_q + lt_q.x * sd_q * off_q
		var bz_q: float = rz_q + lt_q.y * sd_q * off_q
		var by_q: float = minf(layout.terrain_h(bx_q, bz_q), layout.river_level(s_q) + 0.35)
		var rk_q: float = lerpf(0.85, 2.25, hq2)
		boulder_xf.append(Transform3D(Basis(Vector3.UP, hq1 * TAU).scaled(Vector3(rk_q, rk_q * 0.62, rk_q * 0.90)), Vector3(bx_q, by_q + 0.12, bz_q)))

	var ledge_m: ArrayMesh = KratorKmat.smooth_and_bevel_rock_mesh(ledge_st.commit(), 0.45)
	if ledge_m.get_surface_count() > 0:
		var lmi := MeshInstance3D.new()
		lmi.name = "CascadeRockLedges"
		lmi.mesh = ledge_m
		lmi.material_override = mat_lib.get_mat("rock_wet")
		terrain_root.add_child(lmi)

	_spawn_boulder_multimesh(terrain_root, mat_lib.get_mat("rock_wet"), boulder_xf)

	# 3 Walkable Country-Road Timber Bridges across Girder Brook (`South Gate`, `West Ranch`, `East Ford`)
	if not b_bridges.is_empty():
		var br_plank_st := SurfaceTool.new()
		br_plank_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var br_tim_st := SurfaceTool.new()
		br_tim_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var br_sb := StaticBody3D.new()
		br_sb.name = "BrookBridgesBody"
		terrain_root.add_child(br_sb)

		for br_d_v2: Variant in b_bridges:
			var br_d: Dictionary = br_d_v2
			var p_a: Vector3 = br_d["a"]
			var p_b: Vector3 = br_d["b"]
			var bw: float = float(br_d.get("w", 4.6))
			var v_ab: Vector3 = p_b - p_a
			var blen: float = v_ab.length()
			if blen < 1.0:
				continue
			var bdir: Vector3 = v_ab / blen
			var bright := Vector3(-bdir.z, 0.0, bdir.x).normalized()
			# (the deck in 8 pieces, and a ramp at either end)
			var cuts: Array[float] = [-MavsRefugeLayout.BRIDGE_RAMP]
			for ci: int in range(9):
				cuts.append(blen * ci / 8.0)
			cuts.append(blen + MavsRefugeLayout.BRIDGE_RAMP)
			for si: int in range(1, cuts.size()):
				var q0: Vector3 = p_a + bdir * cuts[si - 1] + Vector3.UP * MavsRefugeLayout.plank_rise(cuts[si - 1], blen)
				var q1: Vector3 = p_a + bdir * cuts[si] + Vector3.UP * MavsRefugeLayout.plank_rise(cuts[si], blen)
				var seg_v: Vector3 = q1 - q0
				var seg_l: float = seg_v.length()
				_add_oriented_box_mesh(br_plank_st, (q0 + q1) * 0.5 - Vector3(0.0, 0.09, 0.0), seg_v / seg_l, bright, seg_l + 0.05, 0.18, bw)
				_add_oriented_box_collider(br_sb, (q0 + q1) * 0.5 - Vector3(0.0, 0.12, 0.0), seg_v / seg_l, bright, seg_l + 0.12, 0.24, bw)
				if si in [2, 4, 7, 10]:                      # (posts under the deck's ends, and two pairs in the water)
					var gy_p: float = layout.terrain_h(q0.x, q0.z)
					var ph_p: float = maxf(1.2, q0.y - gy_p + 0.6)
					for sgn2: float in [-1.0, 1.0]:
						_add_oriented_box_mesh(br_tim_st, Vector3(q0.x, q0.y - ph_p * 0.5, q0.z) + bright * (sgn2 * (bw * 0.42)), Vector3.UP, bright, ph_p, 0.28, 0.28)
				if si == 1 or si == cuts.size() - 1:
					continue                                  # (a ramp has no rails)
				for sgn: float in [-1.0, 1.0]:
					var rail_off: Vector3 = bright * (sgn * (bw * 0.5 - 0.12))
					_add_oriented_box_mesh(br_tim_st, (q0 + q1) * 0.5 + rail_off + Vector3(0.0, 0.96, 0.0), seg_v / seg_l, bright, seg_l + 0.04, 0.11, 0.11)
					_add_oriented_box_mesh(br_tim_st, q0 + rail_off + Vector3(0.0, 0.48, 0.0), Vector3.UP, bright, 1.05, 0.14, 0.14)

		var bp_m: ArrayMesh = br_plank_st.commit()
		if bp_m.get_surface_count() > 0:
			var bpmi := MeshInstance3D.new()
			bpmi.name = "BrookBridgeDecks"
			bpmi.mesh = bp_m
			bpmi.material_override = mat_lib.get_mat("plank_warm")
			terrain_root.add_child(bpmi)
		var bt_m: ArrayMesh = br_tim_st.commit()
		if bt_m.get_surface_count() > 0:
			var btmi := MeshInstance3D.new()
			btmi.name = "BrookBridgeFrames"
			btmi.mesh = bt_m
			btmi.material_override = mat_lib.get_mat("timber_dark")
			terrain_root.add_child(btmi)
