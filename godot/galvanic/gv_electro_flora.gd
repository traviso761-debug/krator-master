extends RefCounted
## GALVANIC RIFT BATTERY 5-STAGE ELECTRO-TROPHIC FLORA (`godot/galvanic/gv_electro_flora.gd`).
## Synthesises the 18 electro-trophic native species (`biomes/galvanic/PLAN.md` §1–§7, `src/50-galvanic-species.js`,
## `materials.json`) across all 5 growth stages (`seedling..veteran`, strictly <= 3.15 m canonical stature).
##
## CANONICAL INVARIANT (`PLAN.md` §2 & §16 `noGlow`):
##   "Nothing glows. A spark is not earned either: 0.8 V does not jump a gap."
##   STRICTLY ZERO `emission_enabled`, ZERO self-emission, and ZERO bioluminescence anywhere.
##   All metallic/rainbow sheen is thin-film chalcopyrite/bornite oxide tarnish (`KratorBiome.BARK` `mode = 1`)
##   or wet mineral specular reflection.

const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const ARCHITECTURAL_SPECIES := [
	"cell_reef_colony",      # Millennial cathodic FeOOH Cell Reef + Brass Masts & Frills + Sulfur Runners (0.25..2.95 m)
	"cathode_tower_stack",   # Deep-brine 7-ribbed magnetite/goethite Cathode Tower + Brine Shunt stilts (0.45..3.10 m; marine only!)
	"sulfur_chimney_cluster",# Anode elemental-sulfur sublimation cones, flared collars & Sphalerite Web hubs (0.18..0.85 m)
	"ochre_weir_plume",      # Schwertmannite/jarosite Ochre Weir shelves + meridian Compass Vanes & Copper Plumes (0.18..0.95 m)
]

const CLUSTER_SPECIES := [
	"gv_wire_runner_circuit",   # Printed-circuit dark iron-zinc Wire Crusts + bundled yellow Sulfur Runners
	"gv_store_jar_battery",     # Mixed-valence magnetite Store Jars + amber osmotic Ion Bladders on flood line
	"gv_vitriol_efflorescence", # Blue chalcanthite & white goslarite Vitriol Mats/Crystals + streaming Vitriol Hair
	"gv_tidal_valve_seep",      # Pleated sphincter Tide Valves + rainbow-tarnished turgite Gossan Seep Collars
]

# Exact atlas cell rects from `biomes/galvanic/materials.json`
const WEBLACE_CELL := Rect2(0.329, 0.364, 0.342, 0.256)
const VANEFIN_CELL := Rect2(0.360, 0.352, 0.293, 0.298)
const PLUME_CELL   := Rect2(0.339, 0.026, 0.322, 0.311)
const HAIR_CELL    := Rect2(0.380, 0.015, 0.240, 0.322)


static func _stage_idx(stage: String) -> int:
	var idx := STAGES.find(stage)
	return idx if idx >= 0 else 3


static func build_all_species_prototypes(tex_cache: Dictionary, lib_dir: String) -> Dictionary:
	var mats := dress_materials(tex_cache, lib_dir)
	var stages_out := {}
	for sp: String in ARCHITECTURAL_SPECIES:
		var st_map := {}
		for st: String in STAGES:
			var vars_arr := []
			for v in 2:
				vars_arr.append(_build_arch_variant(sp, st, v))
			st_map[st] = vars_arr
		stages_out[sp] = st_map

	var clusters_out := {}
	for csp: String in CLUSTER_SPECIES:
		var cvars := []
		for v in 2:
			cvars.append(_build_cluster_variant(csp, v))
		clusters_out[csp] = cvars

	return {
		"materials": mats,
		"stages": stages_out,
		"clusters": clusters_out,
	}


static func dress_materials(tex_cache: Dictionary, lib_dir: String) -> Dictionary:
	var M := {}
	var load_t := func(rel: String, role: String) -> Texture2D:
		var p := lib_dir + rel
		if not FileAccess.file_exists(p):
			return null
		return RfGeo._tex(p, role, tex_cache)

	# Note: in `bark.gdshader`, `desat_gain == 0.0` preserves the full native 1K PBR RGB library texture colour;
	# `desat_gain > 0.0` multiplies greyscale luma by `desat_gain` (~1.9..2.2) so vertex colours tint freely.
	var make_solid := func(folder: String, desat: float, r_lift: float, n_sc: float,
			irid: bool, ir_a: Vector3, ir_b: Vector3) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.BARK
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("desat_gain", desat)
		sm.set_shader_parameter("dream_k", 0.0)
		if irid:
			sm.set_shader_parameter("mode", 1)
			sm.set_shader_parameter("irid_a", ir_a)
			sm.set_shader_parameter("irid_b", ir_b)
		var at: Texture2D = load_t.call(folder + "/albedo.jpg", "albedo")
		if at == null:
			at = load_t.call(folder + "/albedo.png", "albedo")
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
			sm.set_shader_parameter("has_tex", true)
		var nt: Texture2D = load_t.call(folder + "/normal.jpg", "normal")
		if nt == null:
			nt = load_t.call(folder + "/normal.png", "normal")
		if nt != null:
			sm.set_shader_parameter("normal_tex", nt)
			sm.set_shader_parameter("has_normal", true)
			sm.set_shader_parameter("normal_scale", n_sc)
		var rt: Texture2D = load_t.call(folder + "/roughness.png", "data")
		if rt == null:
			rt = load_t.call(folder + "/roughness.jpg", "data")
		if rt != null:
			sm.set_shader_parameter("rough_tex", rt)
			sm.set_shader_parameter("has_rough", true)
			sm.set_shader_parameter("rough_lift", r_lift)
		return sm

	var make_card := func(folder: String, a_cut: float, sway: float) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = KratorBiome.FOLIAGE
		sm.set_shader_parameter("srgb_vcol", false)
		sm.set_shader_parameter("desat_gain", 2.0)
		sm.set_shader_parameter("alpha_test", a_cut)
		sm.set_shader_parameter("dream_k", 0.0)
		sm.set_shader_parameter("coupled_tree", true)
		sm.set_shader_parameter("sway_w", Vector3.ZERO)
		sm.set_shader_parameter("sway_c", sway)
		var at: Texture2D = load_t.call(folder + "/albedo.png", "albedo")
		if at == null:
			at = load_t.call(folder + "/albedo.jpg", "albedo")
		if at != null:
			sm.set_shader_parameter("albedo_tex", at)
			sm.set_shader_parameter("has_tex", true)
		var nt: Texture2D = load_t.call(folder + "/normal.png", "normal")
		if nt == null:
			nt = load_t.call(folder + "/normal.jpg", "normal")
		if nt != null:
			sm.set_shader_parameter("normal_tex", nt)
			sm.set_shader_parameter("has_normal", true)
		return sm

	# Exact `materials.json` family mappings — strictly ZERO emission anywhere!
	M["tarnish"]   = make_solid.call("organic.reef.galvanic", 0.0, 0.14, 1.32, true, Vector3(1.26, 1.08, 0.72), Vector3(0.54, 0.82, 1.68))
	M["brine"]     = make_solid.call("mineral.crust.ferromanganese", 0.0, 0.14, 1.28, true, Vector3(1.18, 0.96, 0.72), Vector3(0.52, 0.88, 1.44))
	M["sulfide"]   = make_solid.call("ground.sulfide.oxidised", 0.0, 0.22, 1.26, false, Vector3.ONE, Vector3.ONE)
	M["sulfur"]    = make_solid.call("ground.sulfur.crust", 0.0, 0.18, 1.24, false, Vector3.ONE, Vector3.ONE)
	M["vitriol"]   = make_solid.call("mineral.selenite", 2.1, 0.10, 1.22, false, Vector3.ONE, Vector3.ONE)
	M["amber"]     = make_solid.call("rock.amber.blueearth", 0.0, 0.08, 1.20, false, Vector3.ONE, Vector3.ONE)
	M["ochre"]     = make_solid.call("organic.cap.orange", 0.0, 0.16, 1.24, false, Vector3.ONE, Vector3.ONE)
	M["sponge"]    = make_solid.call("organic.sponge", 0.0, 0.22, 1.26, false, Vector3.ONE, Vector3.ONE)
	M["valve"]     = make_solid.call("organic.pleat.skin", 0.0, 0.18, 1.24, false, Vector3.ONE, Vector3.ONE)
	M["weblace"]   = make_card.call("card.fan.lace", 0.34, 0.02)
	M["vanefin"]   = make_card.call("card.fin.glass", 0.35, 0.04)
	M["plumecard"] = make_card.call("card.reef", 0.35, 0.08)
	M["haircard"]  = make_card.call("card.beard", 0.33, 0.10)
	return M


static func _pack_gv_parts(pairs: Array) -> Array:
	var out: Array = []
	for p_v: Variant in pairs:
		var p: Array = p_v
		var m := p[0] as ArrayMesh
		if m != null:
			out.append({"mesh": m, "gv_mat": str(p[1]), "use_colors": false})
	return out


static func _add_disc_shelf(B: Dictionary, center: Vector3, rad: float, dip_y: float, thick: float,
		segs: int, col_in: Color, col_out: Color, wav_n := 5, wav_a := 0.14) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	V.append(center + Vector3(0.0, dip_y + thick * 0.5, 0.0))
	N.append(Vector3.UP)
	UV0.append(Vector2(0.5, 0.5))
	C.append(col_in)
	for s in range(segs + 1):
		var a := TAU * float(s) / float(segs)
		var r_w := rad * (1.0 + wav_a * sin(a * float(wav_n)))
		var p_top := center + Vector3(cos(a) * r_w, thick * 0.5, sin(a) * r_w)
		var p_bot := center + Vector3(cos(a) * r_w * 0.90, -thick * 0.5, sin(a) * r_w * 0.90)
		V.append(p_top); N.append(Vector3(cos(a) * 0.25, 0.96, sin(a) * 0.25).normalized())
		UV0.append(Vector2(0.5 + 0.5 * cos(a), 0.5 + 0.5 * sin(a))); C.append(col_out)
		V.append(p_bot); N.append(Vector3(cos(a) * 0.45, -0.88, sin(a) * 0.45).normalized())
		UV0.append(Vector2(0.5 + 0.45 * cos(a), 0.5 + 0.45 * sin(a))); C.append(col_out * 0.78)
	for s in segs:
		var t0 := base + 1 + s * 2
		var b0 := t0 + 1
		var t1 := base + 1 + (s + 1) * 2
		var b1 := t1 + 1
		RfGeo._tri(B, base, t1, t0, Vector3.UP)
		RfGeo._tri(B, t0, t1, b1, (V[t0] - center).normalized())
		RfGeo._tri(B, t0, b1, b0, (V[t0] - center).normalized())


static func _add_card_fin(B: Dictionary, origin: Vector3, dir: Vector3, right_hint: Vector3,
		len_m: float, wid_m: float, droop: float, cell: Rect2, col0: Color, col1: Color, phase: float) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var UV2: PackedVector2Array = B["uv2"]
	var C: PackedColorArray = B["c"]
	var fwd := dir.normalized()
	var rgt := fwd.cross(right_hint)
	if rgt.length_squared() < 1e-4:
		rgt = fwd.cross(Vector3.RIGHT)
	rgt = rgt.normalized()
	var up_n := rgt.cross(fwd).normalized()
	var base := V.size()
	var segs := 3
	for k in range(segs + 1):
		var u := float(k) / float(segs)
		var ctr := origin + fwd * (len_m * u) - Vector3.UP * (droop * u * u)
		var hw := wid_m * 0.5 * (0.65 + 0.35 * sin(u * PI))
		for sd in [-1.0, 1.0]:
			V.append(ctr + rgt * (sd * hw))
			N.append(up_n)
			var u_tx := cell.position.x + cell.size.x * (0.0 if sd < 0.0 else 1.0)
			var v_tx := cell.position.y + cell.size.y * (1.0 - u)
			UV0.append(Vector2(u_tx, v_tx))
			UV2.append(Vector2(u, phase))
			C.append(col0.lerp(col1, u))
	for k2 in segs:
		var a0 := base + k2 * 2
		var b0 := a0 + 1
		var c0 := a0 + 2
		var d0 := c0 + 1
		RfGeo._tri(B, a0, c0, b0, up_n)
		RfGeo._tri(B, b0, c0, d0, up_n)


static func _build_arch_variant(sp: String, stage: String, variant_idx: int) -> Array:
	var si := _stage_idx(stage)
	var sc_arr: Array[float] = [0.24, 0.44, 0.68, 0.88, 1.0]
	var sc: float = sc_arr[si]
	var rng := KRand.Stream.new(910400 + sp.hash() % 5000 + si * 97 + variant_idx * 31)

	if sp == "cell_reef_colony":
		var B_reef := RfGeo._new_buf()
		var B_frill := RfGeo._new_buf()
		var B_sulf := RfGeo._new_buf()
		var h_reef := lerpf(0.32, 1.68, sc)
		var r_reef := lerpf(0.36, 1.48, sc)
		var n_lobes := 3 + si * 2
		for li in n_lobes:
			var la := float(li) / float(n_lobes) * TAU + float(variant_idx) * 0.6
			var ld := (0.0 if li == 0 else r_reef * float(rng.call("range_f", 0.32, 0.74)))
			var lh := h_reef * (1.0 if li == 0 else float(rng.call("range_f", 0.50, 0.84)))
			var lr := r_reef * (0.66 if li == 0 else float(rng.call("range_f", 0.36, 0.56)))
			RfGeo._add_ellipsoid(B_reef, Vector3(cos(la) * ld, lh * 0.34, sin(la) * ld),
				Vector3(lr, lh * 0.62, lr * 0.92), Color(0.96, 0.92, 0.88), Color(0.68, 0.64, 0.74), 12, 8, 1.0, 0.0, 6, 0.16)
		var n_masts := 3 + si * 3
		for mi in n_masts:
			var ma := float(mi) / float(n_masts) * TAU + 0.35
			var md := r_reef * float(rng.call("range_f", 0.22, 1.08))
			var mx := cos(ma) * md; var mz := sin(ma) * md
			var mh := lerpf(0.38, 1.48, sc) * float(rng.call("range_f", 0.72, 1.04))
			var bend := 0.09 * mh
			RfGeo._add_tube(B_reef, [Vector3(mx, -0.15, mz), Vector3(mx + cos(ma) * bend * 0.4, mh * 0.55, mz + sin(ma) * bend * 0.4), Vector3(mx + cos(ma) * bend, mh, mz + sin(ma) * bend)],
				[0.054, 0.040, 0.028], [Color(0.84, 0.70, 0.42), Color(1.18, 0.98, 0.52), Color(1.26, 1.06, 0.56)], 7, 1.0, 1.2, 0.9, 0.6, float(mi), 5, 0.16)
			var top_p := Vector3(mx + cos(ma) * bend, mh, mz + sin(ma) * bend)
			_add_disc_shelf(B_frill, top_p, 0.14 + 0.06 * sc, -0.05, 0.035, 10,
				Color(1.12, 1.08, 0.96), Color(0.94, 0.90, 0.80), 6, 0.18)
		if si >= 1:
			for ri in (3 + si):
				var ra := float(ri) / float(3 + si) * TAU + 0.2
				var rlen := r_reef * 1.75
				RfGeo._add_tube(B_sulf, [
					Vector3(cos(ra) * 0.18, 0.03, sin(ra) * 0.18),
					Vector3(cos(ra + 0.14) * rlen * 0.55, 0.04, sin(ra + 0.14) * rlen * 0.55),
					Vector3(cos(ra - 0.08) * rlen, -0.04, sin(ra - 0.08) * rlen),
				], [0.052, 0.044, 0.030], [Color(1.06, 0.98, 0.58), Color(1.14, 1.06, 0.62), Color(0.96, 0.88, 0.50)], 6, 1.0, 1.4, 1.0, 1.0, float(ri))
		return _pack_gv_parts([[RfGeo._commit_mesh(B_reef, false), "tarnish"], [RfGeo._commit_mesh(B_frill, false), "sulfide"], [RfGeo._commit_mesh(B_sulf, false), "sulfur"]])

	elif sp == "cathode_tower_stack":
		var B_stack := RfGeo._new_buf()
		var B_crown := RfGeo._new_buf()
		var B_shunt := RfGeo._new_buf()
		var n_cols := 1 + mini(si, 3)
		for ci in n_cols:
			var ca := float(ci) / float(n_cols) * TAU + float(variant_idx)
			var cd: float = 0.0 if ci == 0 else (0.30 + 0.20 * sc)
			var cx := cos(ca) * cd; var cz := sin(ca) * cd
			var ch := lerpf(0.68, 2.96, sc) * (1.0 if ci == 0 else float(rng.call("range_f", 0.55, 0.84)))
			var cr0 := lerpf(0.13, 0.26, sc) * (1.0 if ci == 0 else 0.76)
			RfGeo._add_tube(B_stack, [Vector3(cx, -0.25, cz), Vector3(cx, ch * 0.5, cz), Vector3(cx + 0.04, ch, cz)],
				[cr0 * 1.28, cr0 * 0.94, cr0 * 0.68], [Color(0.74, 0.70, 0.68), Color(0.92, 0.86, 0.80), Color(1.08, 0.96, 0.76)],
				10, 1.0, 0.9, 1.0, 0.85, float(ci), 7, 0.20)
			for ti in 4:
				var ta := float(ti) * PI * 0.5 + ca
				var tx := cx + 0.04 + cos(ta) * cr0 * 0.38
				var tz := cz + sin(ta) * cr0 * 0.38
				RfGeo._add_tube(B_crown, [Vector3(tx, ch - 0.08, tz), Vector3(tx + cos(ta) * 0.05, ch + 0.20 + 0.10 * sc, tz + sin(ta) * 0.05)],
					[0.060, 0.074], [Color(0.96, 0.86, 0.66), Color(1.16, 1.02, 0.72)], 6, 1.0, 1.0, 1.0, 0.8, float(ti), 0, 0.0, false)
		if si >= 2:
			var arch_l: float = 0.78 + 0.68 * sc
			RfGeo._add_tube(B_shunt, [
				Vector3(0.12, 0.20, 0.0),
				Vector3(arch_l * 0.5, 0.52 + 0.38 * sc, 0.12),
				Vector3(arch_l, 0.16, 0.05),
			], [0.054, 0.048, 0.054], [Color(1.06, 0.98, 0.56), Color(1.16, 1.08, 0.62), Color(1.06, 0.98, 0.56)], 7, 1.0, 1.2, 1.0, 1.0, 1.0, 6, 0.14)
			RfGeo._add_tube(B_stack, [Vector3(arch_l, -0.18, 0.05), Vector3(arch_l, 0.26, 0.05)],
				[0.080, 0.050], [Color(0.82, 0.76, 0.68), Color(1.02, 0.94, 0.78)], 7, 1.0, 1.0, 1.0, 1.0, 2.0)
		return _pack_gv_parts([[RfGeo._commit_mesh(B_stack, false), "brine"], [RfGeo._commit_mesh(B_crown, false), "tarnish"], [RfGeo._commit_mesh(B_shunt, false), "sulfur"]])

	elif sp == "sulfur_chimney_cluster":
		var B_sulf := RfGeo._new_buf()
		var B_amb := RfGeo._new_buf()
		var B_web := RfGeo._new_buf()
		var n_cones := 3 + si
		for ci in n_cones:
			var ca := float(ci) / float(n_cones) * TAU + float(variant_idx) * 0.8
			var cd: float = 0.0 if ci == 0 else (0.20 + 0.26 * sc) * float(rng.call("range_f", 0.7, 1.2))
			var cx := cos(ca) * cd; var cz := sin(ca) * cd
			var ch := lerpf(0.22, 0.85, sc) * float(rng.call("range_f", 0.70, 1.0))
			var cr := lerpf(0.08, 0.18, sc)
			RfGeo._add_tube(B_sulf, [Vector3(cx, -0.12, cz), Vector3(cx, ch * 0.65, cz), Vector3(cx, ch, cz)],
				[cr * 1.38, cr * 0.90, cr * 1.18], [Color(0.96, 0.88, 0.52), Color(1.10, 1.02, 0.58), Color(1.20, 1.12, 0.66)],
				8, 1.0, 1.2, 1.0, 0.9, float(ci), 0, 0.0, false)
			RfGeo._add_ellipsoid(B_amb, Vector3(cx + cos(ca) * cr * 1.4, 0.05, cz + sin(ca) * cr * 1.4),
				Vector3(0.16 + 0.09 * sc, 0.08, 0.14 + 0.09 * sc), Color(1.12, 0.88, 0.56), Color(0.88, 0.64, 0.38), 8, 5)
		if si >= 1:
			for wi in (3 + si):
				var wa := float(wi) / float(3 + si) * TAU
				_add_card_fin(B_web, Vector3(cos(wa) * 0.09, 0.07, sin(wa) * 0.09),
					Vector3(cos(wa), 0.20, sin(wa)).normalized(), Vector3.UP,
					0.36 + 0.38 * sc, 0.26 + 0.24 * sc, 0.06, WEBLACE_CELL,
					Color(0.62, 0.38, 0.10), Color(0.82, 0.54, 0.16), float(wi))
		return _pack_gv_parts([[RfGeo._commit_mesh(B_sulf, false), "sulfur"], [RfGeo._commit_mesh(B_amb, false), "amber"], [RfGeo._commit_mesh(B_web, true), "weblace"]])

	else: # ochre_weir_plume
		var B_weir := RfGeo._new_buf()
		var B_rod := RfGeo._new_buf()
		var B_vane := RfGeo._new_buf()
		var B_plume := RfGeo._new_buf()
		var n_steps := 2 + mini(si, 3)
		for st_i in n_steps:
			var sa := (float(st_i) - 1.0) * 0.75 + float(variant_idx) * 0.4
			var sx := cos(sa) * 0.26 * float(st_i)
			var sz := sin(sa) * 0.26 * float(st_i)
			var sy: float = 0.09 + float(st_i) * 0.10 * sc
			var sr := lerpf(0.28, 0.66, sc) * (1.0 - float(st_i) * 0.13)
			_add_disc_shelf(B_weir, Vector3(sx, sy, sz), sr, 0.03, 0.08, 12,
				Color(1.14, 0.94, 0.74), Color(0.96, 0.72, 0.52), 5, 0.12)
		var n_vanes := 2 + si
		for vi in n_vanes:
			var vx := (float(vi) - float(n_vanes - 1) * 0.5) * 0.19
			var vh := lerpf(0.24, 0.76, sc)
			RfGeo._add_tube(B_rod, [Vector3(vx, -0.10, -0.15), Vector3(vx, vh * 0.75, -0.12)],
				[0.036, 0.022], [Color(0.86, 0.80, 0.72), Color(1.04, 0.96, 0.84)], 6, 1.0, 1.0, 1.0, 0.8, float(vi))
			_add_card_fin(B_vane, Vector3(vx, 0.07, -0.14), Vector3(0.0, 0.96, 0.28).normalized(), Vector3.RIGHT,
				vh, 0.18 + 0.13 * sc, 0.03, VANEFIN_CELL,
				Color(0.42, 0.38, 0.28), Color(0.58, 0.52, 0.38), float(vi))
		for pi in (2 + si):
			var pa := float(pi) / float(2 + si) * TAU + 0.5
			var ph := lerpf(0.28, 0.94, sc)
			var px := cos(pa) * 0.28; var pz := sin(pa) * 0.28 + 0.16
			RfGeo._add_tube(B_rod, [Vector3(px, -0.10, pz), Vector3(px + cos(pa) * 0.06, ph * 0.45, pz + sin(pa) * 0.06)],
				[0.042, 0.024], [Color(0.94, 0.78, 0.56), Color(1.08, 0.90, 0.64)], 6, 1.0, 1.0, 1.0, 0.7, float(pi))
			_add_card_fin(B_plume, Vector3(px + cos(pa) * 0.04, ph * 0.28, pz + sin(pa) * 0.04),
				Vector3(cos(pa) * 0.45, 0.89, sin(pa) * 0.45).normalized(), Vector3.UP,
				ph * 0.80, 0.24 + 0.20 * sc, 0.12, PLUME_CELL,
				Color(0.14, 0.46, 0.54), Color(0.32, 0.28, 0.58), float(pi))
		return _pack_gv_parts([
			[RfGeo._commit_mesh(B_weir, false), "ochre"],
			[RfGeo._commit_mesh(B_rod, false), "tarnish"],
			[RfGeo._commit_mesh(B_vane, true), "vanefin"],
			[RfGeo._commit_mesh(B_plume, true), "plumecard"],
		])


static func _build_cluster_variant(csp: String, variant_idx: int) -> Array:
	var rng := KRand.Stream.new(920800 + csp.hash() % 4000 + variant_idx * 53)

	if csp == "gv_wire_runner_circuit":
		var B_crust := RfGeo._new_buf()
		var B_run := RfGeo._new_buf()
		for ci in 5:
			var ca := float(ci) / 5.0 * TAU + float(variant_idx) * 0.5
			var cd := float(rng.call("range_f", 0.16, 0.82))
			_add_disc_shelf(B_crust, Vector3(cos(ca) * cd, 0.035, sin(ca) * cd),
				float(rng.call("range_f", 0.30, 0.58)), 0.01, 0.03, 9,
				Color(1.02, 0.92, 0.72), Color(0.76, 0.70, 0.64), 5, 0.28)
		for ri in 4:
			var ra := float(ri) / 4.0 * PI + float(variant_idx) * 0.4
			var p0 := Vector3(-cos(ra) * 1.15, 0.03, -sin(ra) * 1.15)
			var pm := Vector3(sin(ra) * 0.26, 0.05, -cos(ra) * 0.26)
			var p1 := Vector3(cos(ra) * 1.15, 0.03, sin(ra) * 1.15)
			RfGeo._add_tube(B_run, [p0, pm, p1], [0.040, 0.052, 0.040],
				[Color(1.06, 0.98, 0.56), Color(1.16, 1.08, 0.62), Color(1.06, 0.98, 0.56)], 6, 1.0, 1.5, 1.0, 1.0, float(ri))
		return _pack_gv_parts([[RfGeo._commit_mesh(B_crust, false), "sulfide"], [RfGeo._commit_mesh(B_run, false), "sulfur"]])

	elif csp == "gv_store_jar_battery":
		var B_jar := RfGeo._new_buf()
		var B_seal := RfGeo._new_buf()
		var B_spg := RfGeo._new_buf()
		for ji in 4:
			var ja := float(ji) / 4.0 * TAU + float(variant_idx) * 0.7
			var jd := float(rng.call("range_f", 0.16, 0.58))
			var jr := float(rng.call("range_f", 0.13, 0.23))
			var jx := cos(ja) * jd; var jz := sin(ja) * jd
			RfGeo._add_ellipsoid(B_jar, Vector3(jx, jr * 0.85, jz), Vector3(jr * 0.94, jr * 1.18, jr * 0.94),
				Color(1.16, 0.92, 0.64), Color(0.88, 0.66, 0.44), 10, 7)
			_add_disc_shelf(B_seal, Vector3(jx, 0.025, jz), jr * 1.28, 0.01, 0.03, 8,
				Color(1.10, 1.02, 0.58), Color(0.96, 0.88, 0.50), 6, 0.15)
		RfGeo._add_ellipsoid(B_spg, Vector3(0.0, 0.16, 0.0), Vector3(0.36, 0.25, 0.32),
			Color(0.94, 0.90, 0.86), Color(0.76, 0.72, 0.68), 10, 6, 1.0, 0.0, 6, 0.22)
		return _pack_gv_parts([
			[RfGeo._commit_mesh(B_jar, false), "amber"],
			[RfGeo._commit_mesh(B_seal, false), "sulfur"],
			[RfGeo._commit_mesh(B_spg, false), "sponge"],
		])

	elif csp == "gv_vitriol_efflorescence":
		var B_vit := RfGeo._new_buf()
		var B_hair := RfGeo._new_buf()
		for vi in 3:
			var va := float(vi) / 3.0 * TAU + float(variant_idx)
			var vd := 0.26 * float(vi)
			var vx := cos(va) * vd; var vz := sin(va) * vd
			var is_chalc := (vi + variant_idx) % 2 == 0
			var c_top := Color(0.18, 0.58, 0.72) if is_chalc else Color(0.84, 0.86, 0.82)
			var c_bot := Color(0.10, 0.42, 0.56) if is_chalc else Color(0.64, 0.66, 0.62)
			RfGeo._add_ellipsoid(B_vit, Vector3(vx, 0.07, vz), Vector3(0.32, 0.11, 0.28),
				c_top, c_bot, 10, 5, 1.0, 0.0, 6, 0.14)
			for ci in 6:
				var ca := float(ci) / 6.0 * TAU + va
				var ch := float(rng.call("range_f", 0.14, 0.28))
				RfGeo._add_tube(B_vit, [Vector3(vx + cos(ca) * 0.12, 0.02, vz + sin(ca) * 0.12), Vector3(vx + cos(ca) * 0.19, ch, vz + sin(ca) * 0.19)],
					[0.032, 0.014], [c_top, Color(0.76, 0.92, 0.94)], 5, 1.0, 1.0, 1.0, 0.9, float(ci))
		for hi in 4:
			var ha := (float(hi) - 1.5) * 0.35
			_add_card_fin(B_hair, Vector3(sin(ha) * 0.15, 0.05, 0.08),
				Vector3(sin(ha) * 0.35, 0.18, 0.92).normalized(), Vector3.UP,
				0.52, 0.20, 0.04, HAIR_CELL,
				Color(0.34, 0.52, 0.16), Color(0.46, 0.64, 0.20), float(hi))
		return _pack_gv_parts([[RfGeo._commit_mesh(B_vit, false), "vitriol"], [RfGeo._commit_mesh(B_hair, true), "haircard"]])

	else: # gv_tidal_valve_seep
		var B_vlv := RfGeo._new_buf()
		var B_lip := RfGeo._new_buf()
		var B_seep := RfGeo._new_buf()
		for bi in 3:
			var ba := float(bi) / 3.0 * TAU + float(variant_idx) * 0.6
			var bx := cos(ba) * 0.28; var bz := sin(ba) * 0.28
			var bh := float(rng.call("range_f", 0.24, 0.48))
			RfGeo._add_ellipsoid(B_vlv, Vector3(bx, bh * 0.45, bz), Vector3(bh * 0.46, bh * 0.58, bh * 0.46),
				Color(1.04, 0.84, 0.72), Color(0.80, 0.62, 0.52), 10, 6, 1.0, 0.0, 7, 0.16)
			_add_disc_shelf(B_lip, Vector3(bx, bh * 0.92, bz), bh * 0.30, -0.04, 0.035, 9,
				Color(1.12, 1.04, 0.58), Color(0.96, 0.88, 0.50), 7, 0.16)
		_add_disc_shelf(B_seep, Vector3(0.0, 0.16, 0.0), 0.52, -0.07, 0.065, 14,
			Color(1.06, 0.86, 0.88), Color(0.82, 0.68, 0.78), 9, 0.20)
		return _pack_gv_parts([
			[RfGeo._commit_mesh(B_vlv, false), "valve"],
			[RfGeo._commit_mesh(B_lip, false), "sulfur"],
			[RfGeo._commit_mesh(B_seep, false), "tarnish"],
		])
