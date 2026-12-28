# core/export's water section (krator-water, core/export/README.md "water") drawn: each open surface a MeshInstance3D on
# shaders/water.gdshader (the library's water include), its uniforms from KWater (krator/water.gd), the mesh a regular
# grid in world space over the part of the surface's extent inside the tile, `spacing` metres between vertices (waves
# finer than the grid are faded out of the displacement and kept in the shading, as on core/water's CDLOD mesh; a
# streamed world will want the CDLOD selection itself: core/water/README.md "Godot"). An open surface on a shore grid
# (Phase 2) discards what its flood never reached and draws its breakers. FLOW (Phase 3) is its ribbon (KWater.ribbon: the
# vertices WATER.ribbon builds) on shaders/water_flow.gdshader; FALL its arcing curtain (KWater.curtain) on
# water_fall.gdshader with a plunge disc on water_plunge.gdshader; STILL (Phase 4) a flat mesh at its level on
# water_still.gdshader. A shore band record has nothing of its own to draw (its open water draws it).
#   "Water"       a Node3D; children "water_<n>" per surface (a fall's plunge pool "water_<n>_plunge"), meta "krator"
#                 (id, name, kind, level, and per kind: waves and spacing; vertices)
# Root meta "report": surfaces, drawn, not_drawn, gaps; "surfaces": {id: KWater}.
# 2026-10-27 (core/water's core pass; godot/tests/water/core_pass_test.gd): CONFLUENCES (the section's group records, ext/55) as their grid on
# shaders/water_confluence.gdshader, each member ribbon fading out inside its disc (cf_disc on water_flow.gdshader); PANS and ICE (ext/54) on
# water_pan / water_ice.gdshader, the ice's drifts their own mesh; and build's `opts`, for what the page passed its drawings but the export
# does not carry as data:
#   keep      {surface id: Callable(x, z) -> 0..1, or a PackedFloat32Array a value per ribbon vertex}: drawFlow's keep. The record says only
#             ribbon.keep (the function is the host's): a port samples its own (the ribbon fades out where other water lies)
#   fall      {surface id: {footK, plungeR, lipK}}: drawFall's options (the curtain held to its foot, the plunge disc sized to its pool)
#   wet       the pans' wetness (the weather's W.wet; set "wet" on their materials each frame to follow it), default the record's or 0
#   breakup   true or a dict (WATER.BREAKUP's numbers over the defaults): every open, still, flow and confluence material takes the breakup
#             (shaders/lib/water_breakup.gdshaderinc), the ribbons and confluences with WATER.BREAKUP_FLOW's numbers and their current
class_name KratorWater
extends RefCounted

const SHADER := "res://shaders/water.gdshader"
const SHADERS := {"flow": "res://shaders/water_flow.gdshader", "fall": "res://shaders/water_fall.gdshader",
	"plunge": "res://shaders/water_plunge.gdshader", "still": "res://shaders/water_still.gdshader",
	"confluence": "res://shaders/water_confluence.gdshader", "pan": "res://shaders/water_pan.gdshader", "ice": "res://shaders/water_ice.gdshader"}


static func build(sec: Dictionary, box = null, atm: Object = null, spacing := 2.0, opts := {}) -> Node3D:
	var root := Node3D.new()
	root.name = "Water"
	var rep := {"surfaces": 0, "drawn": [], "not_drawn": [], "gaps": {}}
	var by_id := {}
	if sec.get("format") != "krator-water":
		rep["gaps"]["format"] = "not a krator-water section"
		root.set_meta("report", rep)
		return root
	if sec.get("field") == "atmos" and atm == null:
		rep["gaps"]["field"] = "the surfaces take a share of the shared wave field, and no Atmos was given: drawn without it"
	if atm != null and absf(float(atm.waves["period"]) - float(sec.get("period", 600))) > 1e-9:
		rep["gaps"]["period"] = "the section's period (%s s) is not Atmos's wave period (%s s): atm_wave_t wraps at the wrong time" % [sec.get("period"), atm.waves["period"]]
	var loc_org: Array = opts["local_origin"] if opts.get("local_origin") is Array and (opts["local_origin"] as Array).size() == 3 else []
	var has_loc := not loc_org.is_empty()
	var clip: Array = opts["clip_box"] if opts.get("clip_box") is Array and (opts["clip_box"] as Array).size() == 4 else []
	var has_clip := not clip.is_empty()
	for r in sec.get("surfaces", []):
		rep["surfaces"] += 1
		if r.get("kind") in ["flow", "fall", "still"]:
			var k := KWater.from_record(r, sec, atm)
			k.set_meta("raw", r)
			by_id[k.id] = k
			var knodes := _kind_nodes(k, opts)
			for mi in knodes:
				root.add_child(mi)
			if not knodes.is_empty():
				rep["drawn"].append(k.id)
			continue
		if r.get("kind") in ["pan", "ice"]:
			if (has_clip or (box is Array and (box as Array).size() == 4)) and r.get("poly") is Array and not (r["poly"] as Array).is_empty():
				var p_min_x := INF; var p_max_x := -INF; var p_min_z := INF; var p_max_z := -INF
				for pt_v in (r["poly"] as Array):
					var px_i := float(pt_v[0]); var pz_i := float(pt_v[1])
					p_min_x = minf(p_min_x, px_i); p_max_x = maxf(p_max_x, px_i)
					p_min_z = minf(p_min_z, pz_i); p_max_z = maxf(p_max_z, pz_i)
				var cb_use: Array = clip if has_clip else (box as Array)
				var pad_m := 2.0 if has_clip else 1600.0
				if p_max_x < float(cb_use[0]) - pad_m or p_min_x > float(cb_use[2]) + pad_m or p_max_z < float(cb_use[1]) - pad_m or p_min_z > float(cb_use[3]) + pad_m:
					continue
			var enodes := _ext_nodes(r, opts)
			for mi in enodes:
				if has_loc:
					(mi as Node3D).position = Vector3(-float(loc_org[0]), -float(loc_org[1]), -float(loc_org[2]))
				root.add_child(mi)
			rep["drawn"].append(str(r.get("id")))
			continue
		if r.get("kind") != "open":
			rep["not_drawn"].append("%s (%s, %s): drawn by its open water" % [r.get("id"), r.get("name"), r.get("kind")])
			continue
		var w := KWater.from_record(r, sec, atm)
		w.set_meta("raw", r)
		by_id[w.id] = w
		var e = w.extent if w.extent is Array else w.bounds
		var rect := _rect(e, box)
		if rect.is_empty():
			rep["not_drawn"].append("%s (%s): unbounded and no tile box: nothing to size its grid by" % [w.id, w.name])
			continue
		var mi := MeshInstance3D.new()
		mi.name = w.id.replace(":", "_")
		mi.mesh = grid(rect, w.level_at(0.0), spacing)
		if has_loc:
			mi.position = Vector3(-float(loc_org[0]), -float(loc_org[1]), -float(loc_org[2]))
		var mat := ShaderMaterial.new()
		mat.shader = load(SHADER)
		apply(mat, w, spacing)
		if opts.get("breakup"):
			_breakup_on(mat, opts["breakup"], false, w.period)
		mi.material_override = mat
		mi.extra_cull_margin = w.amp + 1.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("krator", {"id": w.id, "name": w.name, "level": w.level_at(0.0), "waves": w.waves.size(), "spacing": spacing,
			"rect": rect, "bed": w.bed != null})
		root.add_child(mi)
		rep["drawn"].append(w.id)
	# the confluences (the section's group records): their grids, and each member ribbon faded out inside its disc
	for g in sec.get("groups", []):
		if not (g is Dictionary) or g.get("kind") != "confluence":
			continue
		if has_clip:
			var gx := float(g["at"][0])
			var gz := float(g["at"][1])
			var gr := float(g["r"])
			if gx + gr < float(clip[0]) or gx - gr > float(clip[2]) or gz + gr < float(clip[1]) or gz - gr > float(clip[3]):
				continue
		root.add_child(_confluence_node(g, sec, opts))
		rep["drawn"].append("confluence: " + str(g.get("name")))
		for fid in g.get("flows", []):
			var node := root.get_node_or_null(NodePath(("water:%s" % int(fid)).replace(":", "_")))
			if node == null:
				continue
			var m := (node as MeshInstance3D).material_override as ShaderMaterial
			var n: int = int(m.get_shader_parameter("cf_n")) if m.get_shader_parameter("cf_n") != null else 0
			if n >= 4:
				rep["gaps"]["confluences"] = "a ribbon in more than 4 confluences: the 5th and later do not fade it"
				continue
			var discs: Array = m.get_shader_parameter("cf_disc") if m.get_shader_parameter("cf_disc") is Array else [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]
			var dx := float(g["at"][0])
			var dz := float(g["at"][1])
			if has_loc:
				var ox := float(loc_org[0])
				var oz := float(loc_org[2])
				dx = (dx - ox) + fposmod(ox, 4000.0)
				dz = (dz - oz) + fposmod(oz, 4000.0)
			discs[n] = Vector4(dx, dz, float(g["r"]), float(g["feather"]))
			m.set_shader_parameter("cf_disc", discs)
			m.set_shader_parameter("cf_n", n + 1)
	root.set_meta("report", rep)
	root.set_meta("surfaces", by_id)
	# the open sea by Godot FFT Water, when the host asks and the licensed pack is here (krator/water_fx/ksea_fft.gd)
	if opts.get("sea_fft") is Dictionary:
		var so: Dictionary = (opts["sea_fft"] as Dictionary).duplicate()
		if has_loc and not so.has("origin"):
			so["local_origin"] = loc_org
		var sea := KSeaFFT.replace_open(root, so)
		rep["sea_fft"] = sea != null
	# the hero falls' dressing by Stylized Waterfall, likewise (krator/water_fx/kfall_dress.gd)
	if opts.get("fall_dress") is Dictionary:
		var fo2: Dictionary = (opts["fall_dress"] as Dictionary).duplicate()
		if has_loc and not fo2.has("origin"):
			fo2["local_origin"] = loc_org
		rep["fall_dress"] = KFallDress.dress_falls(root, fo2).size()
	return root


# the breakup's uniforms on a material (KWater.breakup_uniforms): B true or a dict over WATER.BREAKUP (flow: BREAKUP_FLOW's numbers)
static func _breakup_on(mat: ShaderMaterial, B, flow: bool, per: float) -> void:
	var u := KWater.breakup_uniforms(KWater.breakup_opt(B if B is Dictionary else null, flow), per)
	for key in u:
		mat.set_shader_parameter(key, u[key])


# a confluence's grid (KWater.confluence_mesh) on water_confluence.gdshader, shaded as its first flow (the river) is
static func _confluence_node(g: Dictionary, sec: Dictionary, opts: Dictionary) -> MeshInstance3D:
	var M := KWater.confluence_mesh(g)
	var P: PackedFloat64Array = M["pos"]
	var n: int = int(g["n"])
	var loc_org: Array = opts["local_origin"] if opts.get("local_origin") is Array and (opts["local_origin"] as Array).size() == 3 else []
	var ox := float(loc_org[0]) if not loc_org.is_empty() else 0.0
	var oy := float(loc_org[1]) if not loc_org.is_empty() else 0.0
	var oz := float(loc_org[2]) if not loc_org.is_empty() else 0.0
	var v := PackedVector3Array()
	var c0 := PackedFloat32Array()
	var c1 := PackedFloat32Array()
	for i in n * n:
		v.append(Vector3(P[i * 3] - ox, P[i * 3 + 1] - oy, P[i * 3 + 2] - oz))
		c0.append_array([float(g["vx"][i]), float(g["vz"][i]), float(g["slope"][i]), float(g["bank"][i])])
		c1.append_array([float(g["fade"][i]), float(g["meetV"][i]), 0.0, 0.0])
	var mi := MeshInstance3D.new()
	mi.name = "confluence_" + str(g.get("name", "")).validate_node_name()
	mi.mesh = _mesh(v, M["idx"], null, null, c0, true, false, c1)
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADERS["confluence"])
	# the flow uniforms (the ripple, rapids, the clock's phases) from the river's record: a disc is drawn in its river's water
	var river = null
	for r in sec.get("surfaces", []):
		if r.get("kind") == "flow" and (g.get("flows", []) as Array).size() and str(r.get("id")) == "water:%s" % int(g["flows"][0]):
			river = r
	if river != null:
		var k := KWater.from_record(river, sec, null)
		var u := k.kind_uniforms()
		for key in u:
			mat.set_shader_parameter(key, u[key])
		var L: Dictionary = k.look if k.look is Dictionary else {}
		if L.has("shallow"):
			mat.set_shader_parameter("shallow", _lin(L["shallow"]))
		if L.has("deep"):
			mat.set_shader_parameter("deep", _lin(L["deep"]))
	mat.set_shader_parameter("margin", float(g.get("margin", 1.5)))
	mat.set_shader_parameter("meet_k", float(g.get("meet", 0.12)))
	if opts.get("breakup"):
		_breakup_on(mat, opts["breakup"], true, float(sec.get("period", 600.0)))
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("krator", {"kind": "confluence", "name": g.get("name"), "vertices": n * n, "triangles": (M["idx"] as PackedInt32Array).size() / 3, "flows": g.get("flows"), "sum": _sum3(P)})
	return mi


static func _sum3(P: PackedFloat64Array) -> Array:
	var c := [0.0, 0.0, 0.0]
	for i in P.size():
		c[i % 3] += P[i]
	return c


# a pan or an ice record (ext/54) as its flat mesh at its level (+ lift), the ice's drifts as a second mesh
static func _ext_nodes(r: Dictionary, opts: Dictionary) -> Array:
	var out := []
	var kind := str(r["kind"])
	var P: Array = r["poly"]
	var lift := 0.02 if kind == "pan" else 0.01
	var y := float(r["level"]) + lift
	var v := PackedVector3Array()
	var P2 := PackedVector2Array()
	for p in P:
		P2.append(Vector2(float(p[0]), float(p[1])))
		v.append(Vector3(float(p[0]), y, float(p[1])))
	var mi := MeshInstance3D.new()
	mi.name = str(r["id"]).replace(":", "_")
	mi.mesh = _mesh(v, Geometry2D.triangulate_polygon(P2), null, null, null, false, true)
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADERS[kind])
	var K: Dictionary = r["colours"]
	if kind == "pan":
		for key in ["cell", "jitter", "crack", "flood"]:
			mat.set_shader_parameter(key, float(r[key]))
		mat.set_shader_parameter("salt", _v3(KWater.rgb_of(K["salt"])))
		mat.set_shader_parameter("crack_colour", _v3(KWater.rgb_of(K["crack"])))
		mat.set_shader_parameter("damp_k", float(K["damp"]))
		mat.set_shader_parameter("brine", Vector3(float(r["brine"][0]), float(r["brine"][1]), float(r["brine"][2])))
		mat.set_shader_parameter("rough", Vector2(float(r["roughness"][0]), float(r["roughness"][1])))
		var wet = opts.get("wet", r.get("wet"))
		mat.set_shader_parameter("wet", float(wet) if wet != null else 0.0)
	else:
		var ice_cell_m := float(opts.get("ice_cell", 2.0))
		if not opts.has("ice_cell") and P2.size() > 2:
			var ix0 := INF; var ix1 := -INF; var iz0 := INF; var iz1 := -INF
			for p2v: Vector2 in P2:
				ix0 = minf(ix0, p2v.x); ix1 = maxf(ix1, p2v.x)
				iz0 = minf(iz0, p2v.y); iz1 = maxf(iz1, p2v.y)
			ice_cell_m = maxf(2.0, ceilf(maxf(ix1 - ix0, iz1 - iz0) / 120.0))
		var B := KWater.ice_bake(r, ice_cell_m)
		var img := Image.create_from_data(int(B["nx"]), int(B["nz"]), false, Image.FORMAT_RGBA8, B["data"])
		mat.set_shader_parameter("ice_map", ImageTexture.create_from_image(img))
		mat.set_shader_parameter("box", Vector4(float(B["x0"]), float(B["z0"]), float(B["cell"]) * int(B["nx"]), float(B["cell"]) * int(B["nz"])))
		var Kc: Dictionary = r["cracks"]
		mat.set_shader_parameter("crack_cell", float(Kc["cell"]))
		mat.set_shader_parameter("crack_jitter", float(Kc["jitter"]))
		mat.set_shader_parameter("crack_width", float(Kc["width"]))
		mat.set_shader_parameter("salt_rim", bool(r["rim"]["salt"]))
		for key in ["ice", "salt", "snow"]:
			mat.set_shader_parameter(key, _v3(KWater.rgb_of(K[key])))
		mat.set_shader_parameter("crack_colour", _v3(KWater.rgb_of(K["crack"])))
		mi.set_meta("bake", B)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("krator", {"id": r["id"], "name": r.get("name"), "kind": kind, "level": float(r["level"])})
	out.append(mi)
	if kind == "ice" and (r["drifts"] as Array).size():
		var D := KWater.drift_mesh(r, int(opts.get("drift_res", 8)), 0.02)
		var DP: PackedFloat64Array = D["pos"]
		var DN: PackedFloat64Array = D["nrm"]
		var dv := PackedVector3Array()
		var dn := PackedVector3Array()
		for i in int(D["count"]):
			dv.append(Vector3(DP[i * 3], DP[i * 3 + 1], DP[i * 3 + 2]))
			dn.append(Vector3(DN[i * 3], DN[i * 3 + 1], DN[i * 3 + 2]))
		var dm := MeshInstance3D.new()
		dm.name = mi.name + "_drifts"
		dm.mesh = _mesh(dv, D["idx"], dn, null, null)
		var sm := StandardMaterial3D.new()
		var sc := KWater.rgb_of(K["snow"])
		sm.albedo_color = Color(sc[0], sc[1], sc[2])
		sm.roughness = 0.9
		dm.material_override = sm
		dm.set_meta("krator", {"id": r["id"], "kind": "drifts", "vertices": D["count"], "triangles": (D["idx"] as PackedInt32Array).size() / 3, "sum": _sum3(DP)})
		out.append(dm)
	return out


static func _v3(c: PackedFloat64Array) -> Vector3:
	return Vector3(c[0], c[1], c[2])


# a flow, fall or still surface as MeshInstance3Ds on its shader, the uniforms from KWater.kind_uniforms. Godot's front
# faces wind clockwise seen from the front: core/water's meshes wind counter-clockwise (three's), so each triangle turns
static func _kind_nodes(k: KWater, opts := {}) -> Array:
	var out := []
	var L: Dictionary = k.look if k.look is Dictionary else {}
	var u := k.kind_uniforms()
	var loc_org: Array = opts["local_origin"] if opts.get("local_origin") is Array and (opts["local_origin"] as Array).size() == 3 else []
	var has_loc := not loc_org.is_empty()
	var ox := float(loc_org[0]) if has_loc else 0.0
	var oy := float(loc_org[1]) if has_loc else 0.0
	var oz := float(loc_org[2]) if has_loc else 0.0
	var clip: Array = opts["clip_box"] if opts.get("clip_box") is Array and (opts["clip_box"] as Array).size() == 4 else []
	var has_clip := not clip.is_empty()
	var mk := func(mesh: ArrayMesh, shader: String, suffix: String) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.name = k.id.replace(":", "_") + suffix
		mi.mesh = mesh
		var mat := ShaderMaterial.new()
		mat.shader = load(shader)
		for key in u:
			mat.set_shader_parameter(key, u[key])
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return mi
	if k.kind == "flow":
		var R := k.ribbon(k.ribbon_opt)
		var P: PackedFloat64Array = R["pos"]
		var F: PackedFloat64Array = R["flow"]
		var S_arr: PackedFloat64Array = R["slope"]
		var B_arr: PackedFloat64Array = R["bank"]
		var orig_cnt := int(R["count"])
		var same = _same_mesh(k.ribbon_opt, orig_cnt, P)
		# drawFlow's keep: the host's function sampled at each vertex, or its values (opts.keep[id]); the record only says it had one
		var kp = opts.get("keep", {}).get(k.id)
		var raw_idx: PackedInt32Array = R["idx"]
		var idx_use := raw_idx
		# the whole ribbon first (the port's keep sampled at each vertex), baked (krator/water_bake.gd: the current fastest
		# mid-channel, white water on shoals, narrowings, steep and fast reaches; opts.ground (x, z) -> height in the ribbon's
		# frame for the shoals; opts.bake false or --no-water-bake: none), then clipped to the tile
		var vf := PackedVector3Array()
		var cf := PackedFloat32Array()
		var c1f = PackedFloat32Array() if kp != null else null
		for i in orig_cnt:
			vf.append(Vector3(P[i * 3] - ox, P[i * 3 + 1] - oy, P[i * 3 + 2] - oz))
			cf.append_array([F[i * 2], F[i * 2 + 1], S_arr[i], B_arr[i]])
			if c1f != null:
				var kv: float = float(kp.call(P[i * 3], P[i * 3 + 2])) if kp is Callable else float(kp[i])
				c1f.append_array([clampf(kv, 0.0, 1.0), 0.0, 0.0, 0.0])
		var bake_st := {}
		var ft := {}
		var uv2f = null
		if opts.get("bake", true) and KWaterBake.on():
			var gr: Callable = opts["ground"] if opts.get("ground") is Callable else Callable()
			var BK := KWaterBake.bake_arrays(vf, cf, c1f if c1f != null else PackedFloat32Array(), int(R["across"]) + 1, gr)
			if not BK.has("skipped"):
				cf = BK["c0"]
				c1f = BK["c1"]
				# the flow texture (Waterways' bake: round what breaks the surface, wakes behind it), on the whole ribbon too
				if KWaterBake.tex_on():
					ft = KWaterBake.flow_texture(vf, cf, c1f, int(R["across"]) + 1, gr)
					if ft.has("uv2"):
						uv2f = ft["uv2"]
			bake_st = BK.get("stats", BK)
		var v := vf
		var c := cf
		var c1 = c1f
		var uv2 = uv2f
		if has_clip:
			var bx0 := float(clip[0]) - 1.0
			var bz0 := float(clip[1]) - 1.0
			var bx1 := float(clip[2]) + 1.0
			var bz1 := float(clip[3]) + 1.0
			var remap := PackedInt32Array()
			remap.resize(orig_cnt)
			remap.fill(-1)
			idx_use = PackedInt32Array()
			v = PackedVector3Array()
			c = PackedFloat32Array()
			c1 = PackedFloat32Array() if c1f != null else null
			uv2 = PackedVector2Array() if uv2f != null else null
			var next_v := 0
			for ti in range(0, raw_idx.size(), 3):
				var ia := raw_idx[ti]
				var ib := raw_idx[ti + 1]
				var ic := raw_idx[ti + 2]
				var ax := P[ia * 3]; var az := P[ia * 3 + 2]
				var bx := P[ib * 3]; var bz := P[ib * 3 + 2]
				var cx := P[ic * 3]; var cz := P[ic * 3 + 2]
				if ax < bx0 or ax > bx1 or az < bz0 or az > bz1:
					continue
				if bx < bx0 or bx > bx1 or bz < bz0 or bz > bz1:
					continue
				if cx < bx0 or cx > bx1 or cz < bz0 or cz > bz1:
					continue
				for iv in [ia, ib, ic]:
					if remap[iv] < 0:
						remap[iv] = next_v
						next_v += 1
						v.append(vf[iv])
						c.append_array([cf[iv * 4], cf[iv * 4 + 1], cf[iv * 4 + 2], cf[iv * 4 + 3]])
						if c1 != null:
							c1.append_array([c1f[iv * 4], c1f[iv * 4 + 1], c1f[iv * 4 + 2], c1f[iv * 4 + 3]])
						if uv2 != null:
							uv2.append(uv2f[iv])
				idx_use.append_array([remap[ia], remap[ib], remap[ic]])
			if idx_use.is_empty():
				return out
		var mi: MeshInstance3D = mk.call(_mesh(v, idx_use, null, null, c, true, false, c1, uv2), SHADERS["flow"], "")
		var m: ShaderMaterial = mi.material_override
		if has_loc:
			m.set_shader_parameter("use_flow_origin", true)
			m.set_shader_parameter("flow_origin", Vector2(fposmod(ox, 4000.0), fposmod(oz, 4000.0)))
		if kp != null:
			m.set_shader_parameter("use_keep", true)
		if not bake_st.is_empty() and not bake_st.has("skipped"):
			m.set_shader_parameter("use_bake", true)
			bake_st["tex"] = ft.get("stats", ft)
		if ft.has("tex"):
			KWaterBake.flow_tex_material(m, ft["tex"])
		if opts.get("breakup"):
			_breakup_on(m, opts["breakup"], true, k.period)
		if L.has("shallow"):
			m.set_shader_parameter("shallow", _lin(L["shallow"]))
		if L.has("deep"):
			m.set_shader_parameter("deep", _lin(L["deep"]))
		m.set_shader_parameter("margin", float(k.ribbon_opt.get("margin", k.presets["flow"]["margin"])))
		mi.set_meta("krator", {"id": k.id, "name": k.name, "kind": "flow", "vertices": v.size(), "rows": R["rows"], "matches_page": same,
			"keep": kp != null, "keep_noted": bool(k.ribbon_opt.get("keep", false)),
			"across": int(R["across"]), "bake": bake_st})
		out.append(mi)
	elif k.kind == "fall":
		var pl := k.plunge()
		if has_clip and (pl[0] + pl[3] * 3.0 < float(clip[0]) or pl[0] - pl[3] * 3.0 > float(clip[2]) or pl[2] + pl[3] * 3.0 < float(clip[1]) or pl[2] - pl[3] * 3.0 > float(clip[3])):
			return out
		var M := k.curtain(k.curtain_opt)
		var P: PackedFloat64Array = M["pos"]
		var N: PackedFloat64Array = M["nrm"]
		var UV: PackedFloat64Array = M["uv"]
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var t := PackedVector2Array()
		for i in int(M["count"]):
			v.append(Vector3(P[i * 3] - ox, P[i * 3 + 1] - oy, P[i * 3 + 2] - oz))
			n.append(Vector3(N[i * 3], N[i * 3 + 1], N[i * 3 + 2]))
			t.append(Vector2(UV[i * 2], UV[i * 2 + 1]))
		var mi: MeshInstance3D = mk.call(_mesh(v, M["idx"], n, t, null), SHADERS["fall"], "")
		if L.has("colour"):
			(mi.material_override as ShaderMaterial).set_shader_parameter("colour", _lin(L["colour"]))
		# a margin or edge (core/water W1, 2026-10-26): the side fade in metres, as WATER.drawFall's
		if k.curtain_opt.get("margin") != null or k.curtain_opt.get("edge") != null:
			var fm := mi.material_override as ShaderMaterial
			fm.set_shader_parameter("side_margin", float(k.curtain_opt.get("margin", 0.0)))
			fm.set_shader_parameter("side_edge", float(k.curtain_opt["edge"]) if k.curtain_opt.get("edge") != null else 0.08 * k.lip_w)
			fm.set_shader_parameter("lip_w", k.lip_w)
		var fo: Dictionary = opts.get("fall", {}).get(k.id, {})
		var lip_k_val = fo.get("lipK", k.curtain_opt.get("lipK"))
		var foot_k_val = fo.get("footK", k.curtain_opt.get("footK"))
		if lip_k_val != null:
			(mi.material_override as ShaderMaterial).set_shader_parameter("lip_k", float(lip_k_val))
		if foot_k_val != null:
			(mi.material_override as ShaderMaterial).set_shader_parameter("foot_k", float(foot_k_val))
		mi.set_meta("krator", {"id": k.id, "name": k.name, "kind": "fall", "vertices": M["count"], "drop": k.drop, "matches_page": _same_mesh(k.curtain_opt, M["count"], P)})
		out.append(mi)
		# the plunge pool: a disc 2.4 r across at the foot (WATER.drawFall's), or plungeR m with its outer quarter faded
		var pr_opt = fo.get("plungeR", k.curtain_opt.get("plungeR"))
		var pr: float = float(pr_opt) if pr_opt != null else pl[3] * 2.4
		var px0 := pl[0] - ox
		var py0 := pl[1] + 0.06 - oy
		var pz0 := pl[2] - oz
		var dv := PackedVector3Array([Vector3(px0, py0, pz0)])
		var di := PackedInt32Array()
		for a in 48:
			var th := TAU * a / 48.0
			dv.append(Vector3(px0 + cos(th) * pr, py0, pz0 + sin(th) * pr))
		for a in 48:
			di.append_array([0, 1 + (a + 1) % 48, 1 + a])
		var pm: MeshInstance3D = mk.call(_mesh(dv, di, null, null, null), SHADERS["plunge"], "_plunge")
		var pmat := pm.material_override as ShaderMaterial
		if has_loc:
			pmat.set_shader_parameter("plunge_local", true)
			pmat.set_shader_parameter("wk_plunge", Vector4(px0, pz0, pl[3], 0.0))
		if pr_opt != null:
			pmat.set_shader_parameter("plunge_fade", Vector3(px0 if has_loc else pl[0], pz0 if has_loc else pl[2], pr))
		pm.set_meta("krator", {"id": k.id, "name": k.name, "kind": "plunge", "r": pl[3], "disc": pr})
		out.append(pm)
	elif k.kind == "still":
		var v := PackedVector3Array()
		var idx := PackedInt32Array()
		var y := float(k.level)
		if k.poly is Array:
			var sx0 := INF; var sz0 := INF; var sx1 := -INF; var sz1 := -INF
			var P2 := PackedVector2Array()
			for p in k.poly:
				var px := float(p[0])
				var pz := float(p[1])
				sx0 = minf(sx0, px); sz0 = minf(sz0, pz); sx1 = maxf(sx1, px); sz1 = maxf(sz1, pz)
				P2.append(Vector2(px - ox, pz - oz))
				v.append(Vector3(px - ox, y - oy, pz - oz))
			if has_clip and (sx1 < float(clip[0]) or sx0 > float(clip[2]) or sz1 < float(clip[1]) or sz0 > float(clip[3])):
				return out
			idx = Geometry2D.triangulate_polygon(P2)
		else:
			var b: Array = k.bounds
			if has_clip and (float(b[2]) < float(clip[0]) or float(b[0]) > float(clip[2]) or float(b[3]) < float(clip[1]) or float(b[1]) > float(clip[3])):
				return out
			v = PackedVector3Array([Vector3(float(b[0]) - ox, y - oy, float(b[1]) - oz), Vector3(float(b[2]) - ox, y - oy, float(b[1]) - oz),
				Vector3(float(b[2]) - ox, y - oy, float(b[3]) - oz), Vector3(float(b[0]) - ox, y - oy, float(b[3]) - oz)])
			idx = PackedInt32Array([0, 1, 2, 0, 2, 3])
		if idx.is_empty():
			return out
		var mi: MeshInstance3D = mk.call(_mesh(v, idx, null, null, null, false, true), SHADERS["still"], "")
		var smat := mi.material_override as ShaderMaterial
		if L.has("colour"):
			smat.set_shader_parameter("colour", _lin(L["colour"]))
		var raw_d: Dictionary = k.get_meta("raw", {}) if k.has_meta("raw") and k.get_meta("raw") is Dictionary else {}
		if raw_d.get("thermal") is Dictionary:
			var th: Dictionary = raw_d["thermal"]
			var tk := str(th.get("kind", "pool"))
			var tx0 := float(th.get("x", 0.0)) - ox
			var tz0 := float(th.get("z", 0.0)) - oz
			var tr0 := maxf(float(th.get("r", 6.0)), 1.0)
			var t_temp := clampf(float(th.get("temp", 0.65)), 0.0, 1.0)
			smat.set_shader_parameter("thermal_mode", 2 if (tk == "prismatic" or tr0 >= 18.0) else 1)
			smat.set_shader_parameter("thermal_center", Vector4(tx0, tz0, tr0, t_temp))
		if opts.get("breakup"):
			_breakup_on(smat, opts["breakup"], false, k.period)
		# the shore (krator/water_bake.gd) where it lies on ground the host gives (opts.ground, in its frame); its node is placed
		# at the origin, so the mesh's frame is the ground's
		var shore := KWaterBake.shore_still(mi, opts["ground"] if opts.get("ground") is Callable else Callable())
		mi.set_meta("krator", {"id": k.id, "name": k.name, "kind": "still", "level": y, "shore": shore})
		out.append(mi)
	return out


# the mesh built here against the page's own (the record's count and coordinate sums): true, false, or null (not recorded)
static func _same_mesh(rec: Dictionary, count: int, pos: PackedFloat64Array):
	if not rec.has("count") or not rec.has("sum"):
		return null
	var c := [0.0, 0.0, 0.0]
	for i in pos.size():
		c[i % 3] += pos[i]
	var tol := 1e-6 * maxf(1.0, float(count))
	return int(rec["count"]) == count and absf(c[0] - float(rec["sum"][0])) < tol * 1000.0 and absf(c[1] - float(rec["sum"][1])) < tol * 1000.0 and absf(c[2] - float(rec["sum"][2])) < tol * 1000.0


# an ArrayMesh from vertices and core/water's indices (turned for Godot, unless turn is false), with normals, UVs and
# CUSTOM0 (RGBA float) when given; face_up: wind every triangle to face +y (a polygon from Geometry2D comes either way)
static func _mesh(v: PackedVector3Array, idx: PackedInt32Array, n, uv, c, turn := true, face_up := false, c1 = null, uv2 = null) -> ArrayMesh:
	var ix := PackedInt32Array()
	for i in range(0, idx.size(), 3):
		var a := idx[i]
		var b := idx[i + 1]
		var d := idx[i + 2]
		if face_up:
			# Godot's front face is clockwise seen from above: (b - a) x (d - a) must point down
			var ny := (v[b] - v[a]).cross(v[d] - v[a]).y
			if ny > 0.0:
				ix.append_array([a, d, b])
			else:
				ix.append_array([a, b, d])
		elif turn:
			ix.append_array([a, d, b])
		else:
			ix.append_array([a, b, d])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_INDEX] = ix
	if n != null:
		arr[Mesh.ARRAY_NORMAL] = n
	else:
		var up := PackedVector3Array()
		up.resize(v.size())
		up.fill(Vector3.UP)
		arr[Mesh.ARRAY_NORMAL] = up
	if uv != null:
		arr[Mesh.ARRAY_TEX_UV] = uv
	if uv2 != null:
		arr[Mesh.ARRAY_TEX_UV2] = uv2
	var fmt := 0
	if c != null:
		arr[Mesh.ARRAY_CUSTOM0] = c
		fmt = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	if c1 != null:
		arr[Mesh.ARRAY_CUSTOM1] = c1
		fmt |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fmt)
	return m


# the surface's uniforms and look on a material (shaders/water.gdshader)
static func apply(mat: ShaderMaterial, w: KWater, spacing := 2.0) -> void:
	var u := w.uniforms(0.0)
	for k in u:
		mat.set_shader_parameter(k, u[k])
	mat.set_shader_parameter("spacing", spacing)
	mat.set_shader_parameter("period", w.period)
	var L: Dictionary = w.look if w.look is Dictionary else {}
	# WATER.draw's defaults (its colours are three's working values: linear, as the export's convention says)
	mat.set_shader_parameter("colour", _lin(L.get("colour", "#06222e")))
	mat.set_shader_parameter("shallow", _lin(L.get("shallow", "#2a524d")))
	mat.set_shader_parameter("deep", _lin(L.get("deep", "#0d2c30")))
	mat.set_shader_parameter("roughness", float(L.get("roughness", 0.2)))
	mat.set_shader_parameter("metal", float(L.get("metal", 0.2)))
	mat.set_shader_parameter("transparent", bool(L.get("transparent", false)))
	mat.set_shader_parameter("unlit", bool(L.get("unlit", false)))
	if L.get("sky") is Dictionary:   # the page's own flat sky in its water (a page that draws its water itself)
		mat.set_shader_parameter("sky_colour", _lin(L["sky"].get("colour", "#bfccd6")))
		mat.set_shader_parameter("sky_k", Vector2(float(L["sky"].get("base", 0.0)), float(L["sky"].get("grazing", 0.0))))
	var F: Dictionary = w.presets.get("foam", {})
	if F.has("color"):
		mat.set_shader_parameter("foam_colour", Vector3(float(F["color"][0]), float(F["color"][1]), float(F["color"][2])))
	if F.has("noise"):
		mat.set_shader_parameter("foam_noise", Vector2(float(F["noise"][0]), float(F["noise"][1])))
	if w.bounds is Array:
		mat.set_shader_parameter("bounds", Vector4(float(w.bounds[0]), float(w.bounds[1]), float(w.bounds[2]), float(w.bounds[3])))


static func _lin(hex) -> Vector3:
	if hex is Color:
		return Vector3((hex as Color).r, (hex as Color).g, (hex as Color).b)
	if hex is Array and (hex as Array).size() >= 3:
		return Vector3(float(hex[0]), float(hex[1]), float(hex[2]))
	if hex is int or hex is float:
		var iv := int(hex)
		if iv > 255:
			return Vector3(float((iv >> 16) & 0xff) / 255.0, float((iv >> 8) & 0xff) / 255.0, float(iv & 0xff) / 255.0)
		return Vector3(0.08, 0.24, 0.28)
	var s := str(hex).strip_edges()
	if s == "" or s.is_valid_float():
		return Vector3(0.08, 0.24, 0.28)
	var c := Color.from_string(s, Color(0.08, 0.24, 0.28))
	return Vector3(c.r, c.g, c.b)


# the extent clipped to the box ([x0, z0, x1, z1]), or [] when there is nothing to draw
static func _rect(e, box) -> Array:
	var r := [-INF, -INF, INF, INF]
	if e is Array:
		r = [float(e[0]), float(e[1]), float(e[2]), float(e[3])]
	if box is Array:
		r = [maxf(r[0], float(box[0])), maxf(r[1], float(box[1])), minf(r[2], float(box[2])), minf(r[3], float(box[3]))]
	if not (is_finite(r[0]) and is_finite(r[1]) and is_finite(r[2]) and is_finite(r[3])) or r[2] <= r[0] or r[3] <= r[1]:
		return []
	return r


# a flat grid at y over rect, every vertex a rest point (the vertex shader moves it): clockwise from above, Godot's front
static func grid(rect: Array, y: float, spacing: float) -> ArrayMesh:
	var nx := int(ceil((rect[2] - rect[0]) / spacing)) + 1
	var nz := int(ceil((rect[3] - rect[1]) / spacing)) + 1
	var v := PackedVector3Array()
	v.resize(nx * nz)
	var n := PackedVector3Array()
	n.resize(nx * nz)
	for j in nz:
		for i in nx:
			v[j * nx + i] = Vector3(minf(rect[0] + i * spacing, rect[2]), y, minf(rect[1] + j * spacing, rect[3]))
			n[j * nx + i] = Vector3.UP
	var idx := PackedInt32Array()
	idx.resize((nx - 1) * (nz - 1) * 6)
	var k := 0
	for j in nz - 1:
		for i in nx - 1:
			var a := j * nx + i
			idx[k] = a; idx[k + 1] = a + 1; idx[k + 2] = a + nx
			idx[k + 3] = a + 1; idx[k + 4] = a + nx + 1; idx[k + 5] = a + nx
			k += 6
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


# the probes the page wrote (WATER's own heights at fixed (x, z, t)) against KWater here: the largest difference
# (a river's probes carry its current too: [x, z, t, h, id, vx, vz, speed, slope])
static func check_probes(sec: Dictionary, surfaces: Dictionary, dt := 0.0, steps := 5) -> Dictionary:
	var mx := 0.0
	var mf := 0.0
	var n := 0
	var nf := 0
	var missing := 0
	for p in sec.get("probes", []):
		var w: KWater = surfaces.get(str(p[4]))
		if w == null:
			missing += 1
			continue
		if w.kind == "flow":
			mx = maxf(mx, absf(w.flow_height(float(p[0]), float(p[1])) - float(p[3])))
			var fl := w.flow_at(float(p[0]), float(p[1]))
			for k in 4:
				mf = maxf(mf, absf(fl[k] - float(p[5 + k])))
			nf += 1
		else:
			mx = maxf(mx, absf(w.height_at(float(p[0]), float(p[1]), float(p[2]) + dt, steps) - float(p[3])))
		n += 1
	return {"points": n, "missing": missing, "max_abs_m": mx, "flow": nf, "max_flow": mf}
