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
	var water_st := SurfaceTool.new()
	water_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var n_samples: int = 340
	var s0: float = 1600.0
	var s1: float = layout.river_len - 1600.0
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_v: float = 0.0

	for i: int in range(n_samples + 1):
		var u: float = float(i) / float(n_samples)
		var s: float = lerpf(s0, s1, u)
		var rp: Dictionary = layout.river_at(s)
		var wl: float = layout.river_level(s)
		var hw: float = layout.river_half_at(s) + 1.45
		var nx: float = -float(rp["tz"])
		var nz: float = float(rp["tx"])
		var pl := Vector3(float(rp["x"]) - nx * hw, wl, float(rp["z"]) - nz * hw)
		var pr := Vector3(float(rp["x"]) + nx * hw, wl, float(rp["z"]) + nz * hw)
		var v_uv: float = s * 0.08
		if i > 0:
			_emit_quad_outward(
				water_st,
				prev_l, Vector3.UP, Vector2(0.0, prev_v),
				prev_r, Vector3.UP, Vector2(1.0, prev_v),
				pr, Vector3.UP, Vector2(1.0, v_uv),
				pl, Vector3.UP, Vector2(0.0, v_uv)
			)
		prev_l = pl
		prev_r = pr
		prev_v = v_uv

	river_mat = ShaderMaterial.new()
	river_mat.shader = WATER_STILL_SHADER
	river_mat.set_shader_parameter("shallow_color", Color(0.14, 0.24, 0.18, 0.86))
	river_mat.set_shader_parameter("deep_color", Color(0.05, 0.11, 0.09, 0.95))
	river_mat.set_shader_parameter("flow_speed", 0.55)
	river_mat.set_shader_parameter("wave_strength", 0.18)

	var wm: ArrayMesh = water_st.commit()
	if wm.get_surface_count() > 0:
		var wmi := MeshInstance3D.new()
		wmi.name = "GirderBrookWater"
		wmi.mesh = wm
		wmi.material_override = river_mat
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water_root.add_child(wmi)
		stats["water_meshes"] = 1

	# 3-Step SW Cascade (`CATARACTS[0]` near `(-200, 170)`, `drop = 3.2 m`) + Wet Basalt Ledges & Drift boulders
	var ledge_st := SurfaceTool.new()
	ledge_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var boulder_xf: Array[Transform3D] = []

	for ci: int in range(layout.cataracts.size()):
		var cat: Dictionary = layout.cataracts[ci]
		var cs: float = float(cat["s"])
		var crun: float = float(cat["run"])
		var cdrop: float = float(cat["drop"])
		for step_k: int in range(3):
			var fs: float = cs + (float(step_k) - 1.0) * (crun * 0.30)
			var rp_c: Dictionary = layout.river_at(fs)
			var top_y: float = layout.river_level(fs - 2.2) + 0.08
			var bot_y: float = top_y - (cdrop / 3.0) - 0.22
			var hw_c: float = layout.river_half_at(fs) + 1.2
			var fwd := Vector3(float(rp_c["tx"]), 0.0, float(rp_c["tz"])).normalized()
			var right := Vector3(-fwd.z, 0.0, fwd.x)
			var center := Vector3(float(rp_c["x"]), 0.5 * (top_y + bot_y), float(rp_c["z"]))

			_add_oriented_box_mesh(ledge_st, center - fwd * 0.6, right, fwd, hw_c * 2.4, top_y - bot_y + 0.45, 2.2)

			var fall_m := QuadMesh.new()
			fall_m.size = Vector2(hw_c * 1.85, top_y - bot_y + 0.35)
			var fall_mi := MeshInstance3D.new()
			fall_mi.name = "CascadeStep_%d_%d" % [ci, step_k]
			fall_mi.mesh = fall_m
			fall_mi.global_transform = Transform3D(Basis(right, Vector3.UP, fwd).rotated(right, -0.32), center + fwd * 0.65)
			var fmat := ShaderMaterial.new()
			fmat.shader = WATER_FALL_SHADER
			fall_mi.material_override = fmat
			fall_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			water_root.add_child(fall_mi)
			stats["waterfalls"] = int(stats["waterfalls"]) + 1

		for bi: int in range(28):
			var h1: float = MavsRefugeLayout.hash2_i(bi + 13, 311)
			var h2: float = MavsRefugeLayout.hash2_i(bi + 13, 419)
			var sb: float = cs + lerpf(-22.0, 26.0, h1)
			var rb_d: Dictionary = layout.river_at(sb)
			var lt := Vector2(-float(rb_d["tz"]), float(rb_d["tx"]))
			var sd: float = -1.0 if bi % 2 == 0 else 1.0
			var off_b: float = layout.river_half_at(sb) + lerpf(-0.6, 5.2, h2)
			var bx: float = float(rb_d["x"]) + lt.x * sd * off_b
			var bz: float = float(rb_d["z"]) + lt.y * sd * off_b
			var by: float = minf(layout.terrain_h(bx, bz), layout.river_level(sb) + 0.45)
			var sc_b: float = lerpf(0.9, 2.4, h2)
			boulder_xf.append(Transform3D(Basis(Vector3.UP, h1 * TAU).scaled(Vector3(sc_b, sc_b * 0.68, sc_b * 0.88)), Vector3(bx, by + 0.15, bz)))

	# Brook bank boulders along quiet reaches
	for ri_b: int in range(130):
		var s_q: float = lerpf(1700.0, layout.river_len - 1700.0, float(ri_b) / 130.0)
		var rq: Dictionary = layout.river_at(s_q)
		var rx_q: float = float(rq["x"])
		var rz_q: float = float(rq["z"])
		if absf(rx_q) > 1420.0 or absf(rz_q) > 1420.0:
			continue
		var near_br: bool = false
		for br_d_v: Variant in b_bridges:
			var br_d: Dictionary = br_d_v
			var bp: Vector3 = br_d["pos"]
			if Vector2(rx_q - bp.x, rz_q - bp.z).length() < 16.0:
				near_br = true
				break
		if near_br:
			continue
		var hq1: float = MavsRefugeLayout.hash2_i(ri_b, 719)
		var hq2: float = MavsRefugeLayout.hash2_i(ri_b, 829)
		if hq1 > 0.52:
			continue
		var sd_q: float = -1.0 if ri_b % 2 == 0 else 1.0
		var lt_q := Vector2(-float(rq["tz"]), float(rq["tx"]))
		var off_q: float = layout.river_half_at(s_q) + lerpf(0.2, 3.6, hq2)
		var bx_q: float = rx_q + lt_q.x * sd_q * off_q
		var bz_q: float = rz_q + lt_q.y * sd_q * off_q
		var by_q: float = minf(layout.terrain_h(bx_q, bz_q), layout.river_level(s_q) + 0.35)
		var rk_q: float = lerpf(0.75, 1.95, hq2)
		boulder_xf.append(Transform3D(Basis(Vector3.UP, hq1 * TAU).scaled(Vector3(rk_q, rk_q * 0.65, rk_q * 0.90)), Vector3(bx_q, by_q + 0.12, bz_q)))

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
			var bmid: Vector3 = (p_a + p_b) * 0.5
			var arch_h: float = 0.55

			var n_segs: int = 8
			for si: int in range(n_segs):
				var u0: float = float(si) / float(n_segs)
				var u1: float = float(si + 1) / float(n_segs)
				var um: float = 0.5 * (u0 + u1)
				var y0_b: float = lerpf(p_a.y, p_b.y, u0) + sin(u0 * PI) * arch_h
				var y1_b: float = lerpf(p_a.y, p_b.y, u1) + sin(u1 * PI) * arch_h
				var q0: Vector3 = Vector3(lerpf(p_a.x, p_b.x, u0), y0_b, lerpf(p_a.z, p_b.z, u0))
				var q1: Vector3 = Vector3(lerpf(p_a.x, p_b.x, u1), y1_b, lerpf(p_a.z, p_b.z, u1))
				var seg_v: Vector3 = q1 - q0
				var seg_l: float = seg_v.length()
				_add_oriented_box_mesh(br_plank_st, (q0 + q1) * 0.5 - Vector3(0.0, 0.09, 0.0), seg_v / maxf(0.05, seg_l), bright, seg_l + 0.05, 0.18, bw)
				_add_oriented_box_collider(br_sb, (q0 + q1) * 0.5 - Vector3(0.0, 0.12, 0.0), seg_v / maxf(0.05, seg_l), bright, seg_l + 0.12, 0.24, bw)
				for sgn: float in [-1.0, 1.0]:
					var rail_off: Vector3 = bright * (sgn * (bw * 0.5 - 0.12))
					_add_oriented_box_mesh(br_tim_st, (q0 + q1) * 0.5 + rail_off + Vector3(0.0, 0.96, 0.0), seg_v / maxf(0.05, seg_l), bright, seg_l + 0.04, 0.11, 0.11)
					_add_oriented_box_mesh(br_tim_st, q0 + rail_off + Vector3(0.0, 0.48, 0.0), Vector3.UP, bright, 1.05, 0.14, 0.14)
				if si == 2 or si == 5:
					var gy_p: float = layout.terrain_h(q0.x, q0.z)
					var ph_p: float = maxf(1.2, q0.y - gy_p + 0.6)
					for sgn2: float in [-1.0, 1.0]:
						_add_oriented_box_mesh(br_tim_st, Vector3(q0.x, q0.y - ph_p * 0.5, q0.z) + bright * (sgn2 * (bw * 0.42)), Vector3.UP, bright, ph_p, 0.28, 0.28)
				var _unused_um: float = um

			var _unused_mid := bmid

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
