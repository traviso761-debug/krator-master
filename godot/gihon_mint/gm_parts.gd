extends RefCounted
## BESPOKE SCULPTED ARCHITECTURE & ANIMATED MACHINERY FOR GIHON FORBIDDEN CITY & MINT (2026-12-30).
## Zero plain boxes, zero vertical cyl() misused horizontally, zero English text in 3D
## (strictly numeric brass plaques "20%", "4.00", "08%", "13" & geometric Solar-Fifth seals!).
## Every animated Mint station returns a Node3D pivot handle driven live in gihon_forbidden_mint.gd.

const MeshyProp := preload("res://xanadu/xa_meshy_prop.gd")


## Sculpted Diegetic Xanadui Bronze/Gold/Turquoise Geometric Relief Metrology Cartouche (ZERO digital ASCII text or % in 3D!).
static func num_plaque(parent: Node3D, pos: Vector3, rot_deg: Vector3, txt: String, layer_mask: int, fg := Color(0.98, 0.86, 0.42), scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)
	var s := scale_k
	var pw := 0.56 * s
	var ph := 0.34 * s
	var bm_base := BoxMesh.new(); bm_base.size = Vector3(pw + 0.06 * s, ph + 0.06 * s, 0.025)
	_dyn(root, bm_base, Color(0.76, 0.56, 0.20), 0.30, 0.88, Vector3(0, 0, -0.008), Vector3.ZERO, layer_mask)
	var bm_in := BoxMesh.new(); bm_in.size = Vector3(pw, ph, 0.032)
	_dyn(root, bm_in, Color(0.14, 0.13, 0.12), 0.56, 0.45, Vector3.ZERO, Vector3.ZERO, layer_mask)
	var bm_en := BoxMesh.new(); bm_en.size = Vector3(pw - 0.06 * s, ph - 0.06 * s, 0.012)
	var en_col := Color(0.10, 0.34, 0.38) if (txt == "4.00" or txt == "20%") else (Color(0.38, 0.12, 0.10) if txt == "13" else Color(0.18, 0.15, 0.12))
	_dyn(root, bm_en, en_col, 0.46, 0.22, Vector3(0, 0, 0.016), Vector3.ZERO, layer_mask)
	# Corner brass rivets
	var cm_rv := CylinderMesh.new(); cm_rv.top_radius = 0.018 * s; cm_rv.bottom_radius = 0.018 * s; cm_rv.height = 0.025; cm_rv.radial_segments = 8
	for rx: float in [-pw * 0.42, pw * 0.42]:
		for ry: float in [-ph * 0.36, ph * 0.36]:
			_dyn(root, cm_rv, Color(0.86, 0.68, 0.28), 0.28, 0.90, Vector3(rx, ry, 0.020), Vector3(PI * 0.5, 0, 0), layer_mask)
	# Bespoke embossed relief metrology symbols (5-ray Fifth wheel, 4-pip Qud stamp, 8-spoke Dynamo rosette, I-V tally bars!)
	if txt == "20%":
		var cm_hub := CylinderMesh.new(); cm_hub.top_radius = 0.045 * s; cm_hub.bottom_radius = 0.045 * s; cm_hub.height = 0.030; cm_hub.radial_segments = 10
		_dyn(root, cm_hub, Color(0.92, 0.74, 0.26), 0.26, 0.92, Vector3(0, 0, 0.024), Vector3(PI * 0.5, 0, 0), layer_mask)
		var bm_ray := BoxMesh.new(); bm_ray.size = Vector3(0.024 * s, 0.11 * s, 0.022)
		for ri in 5:
			var a := TAU * float(ri) / 5.0
			var col_r := Color(0.98, 0.82, 0.28) if ri == 0 else Color(0.56, 0.38, 0.18)
			_dyn(root, bm_ray, col_r, 0.30, 0.88, Vector3(sin(a) * 0.075 * s, cos(a) * 0.075 * s, 0.024), Vector3(0, 0, -a), layer_mask)
	elif txt == "4.00":
		var cm_pip := CylinderMesh.new(); cm_pip.top_radius = 0.038 * s; cm_pip.bottom_radius = 0.038 * s; cm_pip.height = 0.028; cm_pip.radial_segments = 12
		for px: float in [-0.15 * s, -0.05 * s, 0.05 * s, 0.15 * s]:
			_dyn(root, cm_pip, Color(0.96, 0.78, 0.26), 0.22, 0.94, Vector3(px, 0, 0.024), Vector3(PI * 0.5, 0, 0), layer_mask)
		var bm_bar := BoxMesh.new(); bm_bar.size = Vector3(0.38 * s, 0.018 * s, 0.020)
		_dyn(root, bm_bar, fg, 0.28, 0.90, Vector3(0, -0.085 * s, 0.024), Vector3.ZERO, layer_mask)
	elif txt == "08%":
		var tm_g := TorusMesh.new(); tm_g.inner_radius = 0.07 * s; tm_g.outer_radius = 0.11 * s; tm_g.rings = 16; tm_g.ring_segments = 8
		_dyn(root, tm_g, Color(0.88, 0.68, 0.26), 0.26, 0.90, Vector3(0, 0, 0.024), Vector3(PI * 0.5, 0, 0), layer_mask)
		var bm_sp := BoxMesh.new(); bm_sp.size = Vector3(0.020 * s, 0.20 * s, 0.020)
		for si in 4:
			_dyn(root, bm_sp, Color(0.86, 0.66, 0.24), 0.28, 0.88, Vector3(0, 0, 0.024), Vector3(0, 0, float(si) * PI * 0.25), layer_mask)
	elif txt == "13":
		var bm_dm := BoxMesh.new(); bm_dm.size = Vector3(0.14 * s, 0.14 * s, 0.026)
		_dyn(root, bm_dm, Color(0.88, 0.24, 0.18), 0.34, 0.32, Vector3(0, 0, 0.024), Vector3(0, 0, PI * 0.25), layer_mask)
		var bm_in2 := BoxMesh.new(); bm_in2.size = Vector3(0.07 * s, 0.07 * s, 0.030)
		_dyn(root, bm_in2, Color(0.94, 0.76, 0.26), 0.26, 0.90, Vector3(0, 0, 0.028), Vector3(0, 0, PI * 0.25), layer_mask)
	else:
		# Hammered brass foundry station tally bars (1..5 bars for Stages I..V!)
		var n_bars := clampi(int(txt.to_int()), 1, 5)
		var bm_t := BoxMesh.new(); bm_t.size = Vector3(0.032 * s, 0.18 * s, 0.024)
		var span := float(n_bars - 1) * 0.082 * s
		for bi in n_bars:
			var bx_t := -span * 0.5 + float(bi) * 0.082 * s
			_dyn(root, bm_t, fg, 0.26, 0.92, Vector3(bx_t, 0, 0.024), Vector3.ZERO, layer_mask)
	return root


## Helper for dynamic animated MeshInstance3D parts inside Node3D machine pivots.
static func _dyn(parent: Node3D, mesh: Mesh, col: Color, rough: float, metal: float, pos: Vector3, rot := Vector3.ZERO, lmask := 0xFFFFF, emit := Color.BLACK, emit_e := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.layers = lmask
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit_e > 0.01:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	mi.material_override = m
	parent.add_child(mi)
	return mi


## True alpha-transparent crystal glass / cascading water mesh helper (real TRANSPARENCY_ALPHA!).
static func _glass(parent: Node3D, mesh: Mesh, col: Color, pos: Vector3, lmask := 0xFFFFF, rough := 0.08) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = col
	m.roughness = rough
	m.metallic = 0.05
	mi.material_override = m
	parent.add_child(mi)
	return mi


## Imperial Solar-Fifth Xanadui Cartouche Medallion (turquoise kashi octagon + 8 radial gilt petals + crimson core).
static func solar_fifth_seal(k: RefCounted, pos: Vector3, normal_axis := "z", radius := 0.82, face_sign := 1.0) -> void:
	var n := 8
	if normal_axis == "z":
		k.call("bx", "gm.bronze.d",  pos, Vector3(radius * 1.48, radius * 1.48, 0.08), false)
		k.call("bx", "gm.kashi",     pos + Vector3(0, 0, face_sign * 0.05), Vector3(radius * 1.18, radius * 1.18, 0.05), false)
		k.call("bx", "gm.crimson.w", pos + Vector3(0, 0, face_sign * 0.09), Vector3(radius * 0.68, radius * 0.68, 0.04), false)
		k.call("bx", "gm.gold.m",    pos + Vector3(0, 0, face_sign * 0.12), Vector3(radius * 0.34, radius * 0.34, 0.03), false)
		for i in n:
			var a := TAU * float(i) / float(n) + 0.3927
			k.call("bx", "gm.gold.m", pos + Vector3(cos(a) * radius * 0.84, sin(a) * radius * 0.84, face_sign * 0.06), Vector3(0.14, 0.14, 0.05), false)
	else:
		k.call("bx", "gm.bronze.d",  pos, Vector3(0.08, radius * 1.48, radius * 1.48), false)
		k.call("bx", "gm.kashi",     pos + Vector3(face_sign * 0.05, 0, 0), Vector3(0.05, radius * 1.18, radius * 1.18), false)
		k.call("bx", "gm.crimson.w", pos + Vector3(face_sign * 0.09, 0, 0), Vector3(0.04, radius * 0.68, radius * 0.68), false)
		k.call("bx", "gm.gold.m",    pos + Vector3(face_sign * 0.12, 0, 0), Vector3(0.03, radius * 0.34, radius * 0.34), false)
		for i in n:
			var a := TAU * float(i) / float(n) + 0.3927
			k.call("bx", "gm.gold.m", pos + Vector3(face_sign * 0.06, sin(a) * radius * 0.84, cos(a) * radius * 0.84), Vector3(0.05, 0.14, 0.14), false)


## Bold high-contrast hanging pierced-brass lantern (lamp sits cleanly BELOW bottom plate!).
static func hanging_lantern(k: RefCounted, pos: Vector3, ceil_y: float, glow_key := "gm.glow.lamp") -> void:
	var rod_h := maxf(0.35, ceil_y - (pos.y + 0.34))
	k.call("cyl", "gm.bronze.d", Vector3(pos.x, ceil_y - 0.06, pos.z), 0.14, 0.12, 10, false)   # ceiling shackle rose
	k.call("cyl", "gm.brass",    Vector3(pos.x, pos.y + 0.34 + rod_h * 0.5, pos.z), 0.036, rod_h, 8, false)
	k.call("cyl", "gm.brass",    pos + Vector3(0, 0.30, 0), 0.24, 0.10, 8, false)               # top crown
	k.call("cyl", glow_key,      pos + Vector3(0, 0.04, 0), 0.18, 0.42, 8, false)               # glowing core
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.7854
		k.call("bx", "gm.bronze.d", pos + Vector3(cos(a) * 0.21, 0.04, sin(a) * 0.21), Vector3(0.04, 0.46, 0.04), false)
	k.call("cyl", "gm.bronze.d", pos + Vector3(0, -0.20, 0), 0.20, 0.08, 8, false)              # bottom finial cap


## Multi-pane (4x3) carved cedar/brass tracery recessed cleanly inside deep projecting marble stone reveals & turquoise/gold lintel hood!
static func prismatic_window(k: RefCounted, pos: Vector3, normal_axis := "x", w := 2.4, h := 3.2, glow_key := "gm.glass.prism") -> void:
	if normal_axis == "x":
		# Luminous prismatic moonglass recessed 9 cm inside projecting carved marble stone jambs/sill/hood!
		k.call("bx", glow_key,    pos, Vector3(0.10, h - 0.16, w - 0.16), false)
		k.call("bx", "gm.marble", pos + Vector3(0, 0, -w * 0.5 - 0.08), Vector3(0.36, h + 0.18, 0.18), false)
		k.call("bx", "gm.marble", pos + Vector3(0, 0,  w * 0.5 + 0.08), Vector3(0.36, h + 0.18, 0.18), false)
		k.call("bx", "gm.marble", pos + Vector3(0, -h * 0.5 - 0.08, 0), Vector3(0.42, 0.16, w + 0.42), false)
		k.call("bx", "gm.kashi",  pos + Vector3(0,  h * 0.5 + 0.10, 0), Vector3(0.38, 0.24, w + 0.38), false)
		k.call("bx", "gm.gold.m", pos + Vector3(0,  h * 0.5 + 0.25, 0), Vector3(0.42, 0.08, w + 0.44), false)
		# Multi-pane carved cedar & brass tracery mullions cleanly proud of glass
		k.call("bx", "gm.cedar",  pos + Vector3(0,  h * 0.5 - 0.07, 0), Vector3(0.22, 0.14, w), false)
		k.call("bx", "gm.cedar",  pos + Vector3(0, -h * 0.5 + 0.07, 0), Vector3(0.22, 0.14, w), false)
		for i in 5:
			var f := -0.5 + float(i) / 4.0
			k.call("bx", "gm.cedar", pos + Vector3(0, 0, f * (w - 0.14)), Vector3(0.18, h, 0.08), false)
		for j in 2:
			var fy := -0.18 + float(j) * 0.36
			k.call("bx", "gm.brass", pos + Vector3(0, fy * h, 0), Vector3(0.16, 0.07, w - 0.12), false)
	else:
		k.call("bx", glow_key,    pos, Vector3(w - 0.16, h - 0.16, 0.10), false)
		k.call("bx", "gm.marble", pos + Vector3(-w * 0.5 - 0.08, 0, 0), Vector3(0.18, h + 0.18, 0.36), false)
		k.call("bx", "gm.marble", pos + Vector3( w * 0.5 + 0.08, 0, 0), Vector3(0.18, h + 0.18, 0.36), false)
		k.call("bx", "gm.marble", pos + Vector3(0, -h * 0.5 - 0.08, 0), Vector3(w + 0.42, 0.16, 0.42), false)
		k.call("bx", "gm.kashi",  pos + Vector3(0,  h * 0.5 + 0.10, 0), Vector3(w + 0.38, 0.24, 0.38), false)
		k.call("bx", "gm.gold.m", pos + Vector3(0,  h * 0.5 + 0.25, 0), Vector3(w + 0.44, 0.08, 0.42), false)
		k.call("bx", "gm.cedar",  pos + Vector3(0,  h * 0.5 - 0.07, 0), Vector3(w, 0.14, 0.22), false)
		k.call("bx", "gm.cedar",  pos + Vector3(0, -h * 0.5 + 0.07, 0), Vector3(w, 0.14, 0.22), false)
		for i in 5:
			var f := -0.5 + float(i) / 4.0
			k.call("bx", "gm.cedar", pos + Vector3(f * (w - 0.14), 0, 0), Vector3(0.08, h, 0.18), false)
		for j in 2:
			var fy := -0.18 + float(j) * 0.36
			k.call("bx", "gm.brass", pos + Vector3(0, fy * h, 0), Vector3(w - 0.12, 0.07, 0.16), false)


## Ornate Sculpted Persian Hammered-Bronze Tripod Brazier with Ring-Brace, Iron Coal Grate & Glowing Crimson-Orange Charcoals!
static func persian_brazier(k: RefCounted, pos: Vector3, scale_k := 1.0, parent: Node3D = null, lmask := 1) -> void:
	var s := scale_k
	# Stepped octagonal dark-slate & bronze plinth base
	k.call("cyl", "gm.slate.d",  pos + Vector3(0, 0.055 * s, 0), 0.38 * s, 0.09 * s, 8, true)
	if parent != null and MeshyProp.place(parent, "res://data/gihon_mint/props/gm_lion_paw_brazier.glb", pos + Vector3(0.0, 0.10 * s, 0.0), 0.0, 1.36 * s, lmask, {"max_span": 0.96 * s}) != null:
		return
	k.call("cyl", "gm.bronze.d", pos + Vector3(0, 0.115 * s, 0), 0.30 * s, 0.05 * s, 8, false)
	# Three flared sculpted tripod bronze legs + mid-height stabilizer collar ring + claw feet!
	k.call("cyl", "gm.bronze.d", pos + Vector3(0, 0.44 * s, 0), 0.22 * s, 0.05 * s, 12, false)
	k.call("cyl", "gm.gold.m",   pos + Vector3(0, 0.44 * s, 0), 0.24 * s, 0.025 * s, 12, false)
	for i in 3:
		var a := TAU * float(i) / 3.0 + 0.52
		var ca := cos(a); var sa := sin(a)
		k.call("bx", "gm.bronze.d", pos + Vector3(ca * 0.24 * s, 0.26 * s, sa * 0.24 * s), Vector3(0.07 * s, 0.32 * s, 0.07 * s), true)
		k.call("bx", "gm.bronze.d", pos + Vector3(ca * 0.19 * s, 0.62 * s, sa * 0.19 * s), Vector3(0.06 * s, 0.46 * s, 0.06 * s), true)
		k.call("bx", "gm.gold.m",   pos + Vector3(ca * 0.28 * s, 0.14 * s, sa * 0.28 * s), Vector3(0.11 * s, 0.07 * s, 0.11 * s), false)
		k.call("bx", "gm.gold.m",   pos + Vector3(ca * 0.22 * s, 0.84 * s, sa * 0.22 * s), Vector3(0.09 * s, 0.07 * s, 0.09 * s), false)
	# Smooth high-segment fluted hammered-bronze censer basin with overhanging rolled lip!
	var bowl: Array[Vector2] = [
		Vector2(0.06 * s, 0.68 * s), Vector2(0.16 * s, 0.74 * s), Vector2(0.28 * s, 0.86 * s),
		Vector2(0.39 * s, 1.02 * s), Vector2(0.43 * s, 1.12 * s), Vector2(0.45 * s, 1.18 * s),
		Vector2(0.38 * s, 1.20 * s), Vector2(0.32 * s, 1.12 * s),
	]
	k.call("lathe_at", "gm.bronze.d", Vector2(pos.x, pos.z), bowl, 20, pos.y)
	k.call("cyl", "gm.gold.m",    pos + Vector3(0, 1.18 * s, 0), 0.44 * s, 0.045 * s, 20, true)
	# Dark wrought-iron coal bed & saturated glowing crimson-orange charcoal ember mound (ZERO pale beige top!)
	k.call("cyl", "gm.obsidian",  pos + Vector3(0, 1.17 * s, 0), 0.34 * s, 0.05 * s, 16, false)
	var ember_p: Array[Vector2] = [
		Vector2(0.28 * s, 0.00), Vector2(0.24 * s, 0.06 * s), Vector2(0.14 * s, 0.11 * s), Vector2(0.02 * s, 0.13 * s),
	]
	k.call("lathe_at", "gm.glow.ember", Vector2(pos.x, pos.z), ember_p, 14, pos.y + 1.18 * s)
	# Dark charred coal chunks perched across glowing bed + iron grate crossbars for unmistakable fiery depth!
	k.call("bx", "gm.iron", pos + Vector3(0, 1.205 * s, 0), Vector3(0.68 * s, 0.025 * s, 0.035 * s), false)
	k.call("bx", "gm.iron", pos + Vector3(0, 1.205 * s, 0), Vector3(0.035 * s, 0.025 * s, 0.68 * s), false)
	for ci in 6:
		var ca2 := TAU * float(ci) / 6.0 + 0.3
		k.call("bx", "gm.obsidian", pos + Vector3(cos(ca2) * 0.16 * s, 1.24 * s, sin(ca2) * 0.16 * s), Vector3(0.09 * s, 0.07 * s, 0.08 * s), false)


## Monumental Crimson & Hazarbaf Brick Timurid-Xanadui Pishtaq Portal with Recessed Iwan, Tapered Muqarnas Arch Hood & Twin Minarets!
static func crimson_pishtaq(k: RefCounted, x: float, y: float, z: float, w_clear := 4.4, h_clear := 5.2, face_sign := -1.0) -> void:
	var half_w := w_clear * 0.5 + 2.1
	# Massive slate foundation plinths + stepped crimson/hazarbaf piers with recessed lancet blind niches!
	for s: float in [-1.0, 1.0]:
		var px := x + s * (w_clear * 0.5 + 1.90)
		k.call("bx", "gm.slate.d",   Vector3(px, y + 0.87, z), Vector3(3.80, 1.70, 3.60), true)
		k.call("bx", "gm.crimson.w", Vector3(px, y + 6.47, z), Vector3(3.55, 9.54, 3.20), true)
		# Deeply projecting outer pishtaq frame piers creating a true recessed Timurid iwan!
		k.call("bx", "gm.hazarbaf",  Vector3(px + s * 1.15, y + 6.50, z + face_sign * 2.15), Vector3(1.15, 9.60, 1.15), false)
		k.call("bx", "gm.hazarbaf",  Vector3(px - s * 1.25, y + 6.50, z + face_sign * 2.05), Vector3(0.75, 9.60, 0.95), false)
		k.call("bx", "gm.kashi",     Vector3(px, y + 5.80, z + face_sign * 1.66), Vector3(1.55, 6.80, 0.12), false)
		k.call("bx", "gm.crimson.d", Vector3(px, y + 5.65, z + face_sign * 1.74), Vector3(1.10, 5.40, 0.08), false)
		k.call("bx", "gm.muqarnas",  Vector3(px, y + 8.65, z + face_sign * 1.88), Vector3(1.65, 0.65, 0.36), false)
		# Stepped inner arch reveal molding inside the convoy passage
		k.call("bx", "gm.slate",     Vector3(x + s * (w_clear * 0.5 + 0.15), y + h_clear * 0.5, z + face_sign * 1.76), Vector3(0.32, h_clear, 0.52), false)
		# Flanking engaged turret minaret capped with turquoise cupola & gilt spire!
		var tx := x + s * (half_w + 1.95)
		k.call("cyl", "gm.slate.d",  Vector3(tx, y + 1.24, z), 1.25, 2.38, 16, true)
		k.call("cyl", "gm.hazarbaf", Vector3(tx, y + 6.80, z), 1.05, 8.80, 16, true)
		k.call("cyl", "gm.kashi",    Vector3(tx, y + 11.40, z), 1.16, 0.90, 16, false)
		k.call("cyl", "gm.muqarnas", Vector3(tx, y + 12.15, z), 1.26, 0.65, 16, false)
		var dome_p: Array[Vector2] = [
			Vector2(1.12, 0.0), Vector2(1.18, 0.45), Vector2(0.95, 1.15),
			Vector2(0.45, 1.75), Vector2(0.14, 2.15),
		]
		k.call("lathe_at", "gm.bannai", Vector2(tx, z), dome_p, 16, y + 12.45)
		k.call("cyl", "gm.gold.m",   Vector3(tx, y + 14.95, z), 0.08, 0.90, 8, false)
		# Hanging imperial crimson & saffron silk gate banners
		var bx_p := x + s * (w_clear * 0.5 + 1.90)
		k.call("bx", "gm.bronze.d",  Vector3(bx_p, y + 8.35, z + face_sign * 2.42), Vector3(1.25, 0.14, 0.14), false)
		k.call("bx", "gm.silk.crim", Vector3(bx_p, y + 6.45, z + face_sign * 2.44), Vector3(0.96, 3.60, 0.06), false)
		k.call("bx", "gm.silk.saff", Vector3(bx_p, y + 6.45, z + face_sign * 2.48), Vector3(0.42, 3.00, 0.04), false)
	# Overhead pishtaq tympanum + TRUE deeply recessed pointed-arch Timurid iwan vault with stalactite muqarnas niches!
	var top_h := 11.4 - h_clear
	k.call("bx", "gm.crimson.w", Vector3(x, y + h_clear + top_h * 0.5, z), Vector3(w_clear + 7.4, top_h, 3.20), true)
	k.call("bx", "gm.hazarbaf",  Vector3(x, y + 10.75, z + face_sign * 2.15), Vector3(w_clear + 7.8, 0.72, 1.15), false)
	# Fine 10-step lancet-curve corbeled Timurid pointed iwan arch spandrels + carved cellular muqarnas stalactites!
	for step_i in 10:
		var t_s := float(step_i) / 9.0
		var arch_w := (w_clear + 0.08) * sqrt(maxf(0.02, 1.0 - t_s * t_s * 0.96))
		var sy := y + h_clear + 0.08 + float(step_i) * 0.28
		var side_w := (w_clear + 1.40 - arch_w) * 0.5
		if side_w > 0.10:
			# Deep crimson spandrel haunches + gilt chamfered voussoir arch edge!
			k.call("bx", "gm.crimson.d", Vector3(x - arch_w * 0.5 - side_w * 0.5, sy, z + face_sign * 1.90), Vector3(side_w, 0.30, 0.74), false)
			k.call("bx", "gm.crimson.d", Vector3(x + arch_w * 0.5 + side_w * 0.5, sy, z + face_sign * 1.90), Vector3(side_w, 0.30, 0.74), false)
			k.call("bx", "gm.kashi",     Vector3(x - arch_w * 0.5 - 0.10, sy, z + face_sign * 2.02), Vector3(0.22, 0.28, 0.52), false)
			k.call("bx", "gm.kashi",     Vector3(x + arch_w * 0.5 + 0.10, sy, z + face_sign * 2.02), Vector3(0.22, 0.28, 0.52), false)
			if step_i % 2 == 1:
				k.call("bx", "gm.gold.m", Vector3(x - arch_w * 0.5 - 0.06, sy + 0.12, z + face_sign * 2.18), Vector3(0.16, 0.12, 0.22), false)
				k.call("bx", "gm.gold.m", Vector3(x + arch_w * 0.5 + 0.06, sy + 0.12, z + face_sign * 2.18), Vector3(0.16, 0.12, 0.22), false)
	# Gilded crown keystone finial at apex of pointed iwan arch!
	k.call("bx", "gm.gold.m",    Vector3(x, y + h_clear + 2.84, z + face_sign * 2.14), Vector3(0.46, 0.42, 0.40), false)
	# Projecting defensive stone machicolation corbels across the Pishtaq crown!
	for mi in 9:
		var mx := x - 4.8 + float(mi) * 1.20
		k.call("bx", "gm.slate.d", Vector3(mx, y + 11.15, z + face_sign * 2.38), Vector3(0.42, 0.68, 0.56), false)
	k.call("bx", "gm.kashi",     Vector3(x, y + 11.55, z), Vector3(w_clear + 8.4, 0.65, 4.10), false)
	k.call("bx", "gm.gold.m",    Vector3(x, y + 12.02, z), Vector3(w_clear + 8.2, 0.28, 3.85), false)
	# Iron portcullis raised teeth under the arch lintel
	k.call("bx", "gm.iron", Vector3(x, y + h_clear - 0.18, z + face_sign * 0.65), Vector3(w_clear + 0.10, 0.34, 0.18), false)
	for ti in 9:
		var tpx := x - w_clear * 0.44 + float(ti) * (w_clear * 0.11)
		k.call("bx", "gm.iron", Vector3(tpx, y + h_clear - 0.46, z + face_sign * 0.65), Vector3(0.09, 0.38, 0.14), false)
	# Imperial Solar-Fifth cartouches on both faces of the Pishtaq!
	solar_fifth_seal(k, Vector3(x, y + 9.65, z - 1.72), "z", 1.15, -1.0)
	solar_fifth_seal(k, Vector3(x, y + 9.65, z + 1.72), "z", 1.15,  1.0)


## Authentic Persian-Xanadui Badgir Wind-Catcher Cooling Tower!
static func badgir_tower(k: RefCounted, pos: Vector3, h_shaft := 6.0) -> void:
	k.call("bx", "gm.trav",     pos + Vector3(0, h_shaft * 0.5, 0), Vector3(3.40, h_shaft, 3.40), true)
	k.call("bx", "gm.kashi",    pos + Vector3(0, h_shaft + 0.35, 0), Vector3(3.64, 0.68, 3.64), false)
	for sx: float in [-1.45, 1.45]:
		for sz: float in [-1.45, 1.45]:
			k.call("bx", "gm.hazarbaf", pos + Vector3(sx, h_shaft + 2.15, sz), Vector3(0.55, 2.95, 0.55), true)
	for vi in [-0.65, 0.0, 0.65]:
		k.call("bx", "gm.cedar", pos + Vector3(vi, h_shaft + 2.15,  1.52), Vector3(0.14, 2.80, 0.24), false)
		k.call("bx", "gm.cedar", pos + Vector3(vi, h_shaft + 2.15, -1.52), Vector3(0.14, 2.80, 0.24), false)
		k.call("bx", "gm.cedar", pos + Vector3( 1.52, h_shaft + 2.15, vi), Vector3(0.24, 2.80, 0.14), false)
		k.call("bx", "gm.cedar", pos + Vector3(-1.52, h_shaft + 2.15, vi), Vector3(0.24, 2.80, 0.14), false)
	k.call("bx", "gm.slate.d",   pos + Vector3(0, h_shaft + 2.15, 0), Vector3(2.30, 2.75, 2.30), false)
	k.call("bx", "gm.muqarnas",  pos + Vector3(0, h_shaft + 3.78, 0), Vector3(3.84, 0.42, 3.84), false)
	k.call("bx", "gm.verdigris", pos + Vector3(0, h_shaft + 4.18, 0), Vector3(3.20, 0.40, 3.20), false)
	k.call("cyl", "gm.gold.m",   pos + Vector3(0, h_shaft + 4.78, 0), 0.10, 0.85, 8, false)


## Armored Strongwall Bullion Ox-Wagon with True Round Spoked Iron-Rimmed Wheels & Grounded Yoke Stand!
static func bullion_wagon(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> void:
	k.call("bx", "gm.beam",    pos + Vector3(0, 0.86, 0), Vector3(2.10, 0.22, 4.40), true)
	k.call("bx", "gm.oak",     pos + Vector3(0, 1.48, 0), Vector3(1.94, 1.04, 3.90), true)
	k.call("bx", "gm.iron",    pos + Vector3(0, 1.48, 0), Vector3(2.04, 0.16, 4.02), false)
	k.call("bx", "gm.iron",    pos + Vector3(0, 1.94, 0), Vector3(2.04, 0.14, 4.02), false)
	for rz: float in [-1.6, -0.55, 0.55, 1.6]:
		k.call("bx", "gm.bronze.d", pos + Vector3(0, 2.65, rz), Vector3(1.98, 0.12, 0.12), false)
		for sx: float in [-0.94, 0.94]:
			k.call("bx", "gm.bronze.d", pos + Vector3(sx, 2.30, rz), Vector3(0.10, 0.72, 0.10), false)
	k.call("bx", "gm.linen",     pos + Vector3(0, 2.74, 0), Vector3(2.06, 0.14, 3.65), false)
	k.call("bx", "gm.silk.crim", pos + Vector3(0, 2.84, 0), Vector3(1.10, 0.08, 3.55), false)
	k.call("bx", "gm.gold", pos + Vector3(-0.32, 2.12, 1.35), Vector3(0.55, 0.26, 0.75), false)
	k.call("bx", "gm.gold", pos + Vector3( 0.34, 2.12, 1.35), Vector3(0.55, 0.26, 0.75), false)
	# Four true round spoked iron-rimmed wagon wheels (TorusMesh tires + 6 radial oak spokes + brass hubs!)
	var tm_tire := TorusMesh.new(); tm_tire.inner_radius = 0.50; tm_tire.outer_radius = 0.62; tm_tire.rings = 18; tm_tire.ring_segments = 10
	var cm_hub := CylinderMesh.new(); cm_hub.top_radius = 0.14; cm_hub.bottom_radius = 0.14; cm_hub.height = 0.24; cm_hub.radial_segments = 12
	var bm_sp := BoxMesh.new(); bm_sp.size = Vector3(0.08, 1.06, 0.07)
	for wx: float in [-1.14, 1.14]:
		for wz: float in [-1.35, 1.35]:
			var wn := Node3D.new()
			wn.position = pos + Vector3(wx, 0.62, wz)
			parent.add_child(wn)
			_dyn(wn, tm_tire, Color(0.24, 0.26, 0.30), 0.44, 0.84, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
			_dyn(wn, cm_hub,  Color(0.82, 0.62, 0.24), 0.30, 0.88, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
			for si in 3:
				_dyn(wn, bm_sp, Color(0.46, 0.30, 0.18), 0.65, 0.06, Vector3.ZERO, Vector3(float(si) * PI / 3.0, 0, 0), lmask)
	# Forward ox-shafts solidly resting on a grounded carved oak yoke stand (ZERO floating shafts!)
	for sx: float in [-0.45, 0.45]:
		k.call("bx", "gm.beam", pos + Vector3(sx, 0.78, -2.95), Vector3(0.14, 0.14, 1.65), false)
		k.call("bx", "gm.oak",  pos + Vector3(sx, 0.36, -3.55), Vector3(0.16, 0.72, 0.16), true)
	k.call("bx", "gm.oak", pos + Vector3(0, 0.72, -3.55), Vector3(1.22, 0.14, 0.20), false)


## HERO STATION A: Sultan's Fifth (20%) Bullion & Opal Assay Balance (animated beam, chains, needle, arc & nesting weights!).
static func fifth_bullion_scale(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	k.call("bx", "gm.marble.d", pos + Vector3(0, 0.14, 0), Vector3(3.10, 0.28, 1.75), true)
	for lx: float in [-1.18, 1.18]:
		for lz: float in [-0.55, 0.55]:
			k.call("bx", "gm.trav", pos + Vector3(lx, 0.56, lz), Vector3(0.28, 0.60, 0.28), true)
	k.call("bx", "gm.trav",   pos + Vector3(0, 0.90, 0), Vector3(2.85, 0.16, 1.50), true)
	k.call("bx", "gm.velvet.b", pos + Vector3(0, 1.00, 0), Vector3(2.45, 0.04, 1.15), false)
	# Calibrated brass nesting weight set & coin dish on velvet table
	for wi in 4:
		var r := 0.095 - float(wi) * 0.015
		k.call("cyl", "gm.brass", pos + Vector3(-0.78 + float(wi) * 0.22, 1.02 + r * 0.9, 0.36), r, r * 1.8, 10, false)
	# Turned bronze-and-brass fluted column standard + graduated semicircular scale arc!
	var col_p: Array[Vector2] = [
		Vector2(0.36, 1.00), Vector2(0.32, 1.16), Vector2(0.16, 1.28),
		Vector2(0.10, 2.52), Vector2(0.18, 2.66), Vector2(0.12, 2.86), Vector2(0.03, 3.06),
	]
	k.call("lathe_at", "gm.brass", Vector2(pos.x, pos.z), col_p, 16, pos.y)
	k.call("bx", "gm.bronze.d", pos + Vector3(0, 2.34, 0.08), Vector3(0.62, 0.08, 0.04), false) # graduated reference arc!
	for ti in 5:
		k.call("bx", "gm.gold.m", pos + Vector3(-0.24 + float(ti) * 0.12, 2.40, 0.09), Vector3(0.02, 0.08, 0.03), false)
	# Animated rocking brass balance beam + pointer needle + 3-chain suspended twin pans!
	var beam_piv := Node3D.new()
	beam_piv.position = pos + Vector3(0, 2.68, 0)
	parent.add_child(beam_piv)
	var bm_bar := BoxMesh.new(); bm_bar.size = Vector3(2.22, 0.08, 0.08)
	_dyn(beam_piv, bm_bar, Color(0.88, 0.70, 0.28), 0.24, 0.90, Vector3.ZERO, Vector3.ZERO, lmask)
	var bm_ndl := BoxMesh.new(); bm_ndl.size = Vector3(0.03, 0.42, 0.03)
	_dyn(beam_piv, bm_ndl, Color(0.98, 0.82, 0.34), 0.20, 0.94, Vector3(0, -0.22, 0.06), Vector3.ZERO, lmask) # pointer needle!
	var cm_ch := CylinderMesh.new(); cm_ch.top_radius = 0.011; cm_ch.bottom_radius = 0.011; cm_ch.height = 0.98; cm_ch.radial_segments = 6
	var cm_pan := CylinderMesh.new(); cm_pan.top_radius = 0.35; cm_pan.bottom_radius = 0.24; cm_pan.height = 0.06; cm_pan.radial_segments = 16
	for sx: float in [-0.98, 0.98]:
		for ci in 3:
			var ca := TAU * float(ci) / 3.0
			var ox := cos(ca) * 0.14; var oz := sin(ca) * 0.14
			_dyn(beam_piv, cm_ch, Color(0.78, 0.60, 0.24), 0.30, 0.88, Vector3(sx + ox, -0.49, oz), Vector3(oz * 0.26, 0, -ox * 0.26), lmask)
		_dyn(beam_piv, cm_pan, Color(0.88, 0.70, 0.28), 0.24, 0.90, Vector3(sx, -0.96, 0), Vector3.ZERO, lmask)
	# Gleaming gold bullion bar on West pan; faceted fire-opal + calibrated brass weights on East pan!
	var bm_au := BoxMesh.new(); bm_au.size = Vector3(0.34, 0.14, 0.18)
	_dyn(beam_piv, bm_au, Color(1.00, 0.84, 0.26), 0.18, 0.96, Vector3(-0.98, -0.86, 0), Vector3.ZERO, lmask)
	var pm_op := PrismMesh.new(); pm_op.size = Vector3(0.20, 0.18, 0.18)
	_dyn(beam_piv, pm_op, Color(0.32, 0.86, 0.96), 0.16, 0.20, Vector3( 0.98, -0.85, 0), Vector3(0.2, 0.6, 0), lmask, Color(0.26, 0.82, 0.94), 1.35)
	num_plaque(parent, pos + Vector3(0, 0.92, 0.80), Vector3(0, 0, 0), "20%", lmask, Color(0.98, 0.86, 0.38), 1.05)
	num_plaque(parent, pos + Vector3(0, 0.92, -0.80), Vector3(0, 180, 0), "4.00", lmask, Color(0.46, 0.94, 0.96), 0.95)
	return {"beam": beam_piv}


## HERO STATION 1: Stage 1 — Gold Strip Rolling Mill (animated brass rollers & spoked flywheel!).
static func mint_rolling_mill(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	k.call("bx", "gm.slate.d", pos + Vector3(0, 0.18, 0), Vector3(3.40, 0.36, 2.10), true)
	for sx: float in [-1.05, 1.05]:
		k.call("bx", "gm.iron",  pos + Vector3(sx, 1.32, 0), Vector3(0.36, 1.95, 1.10), true)
		k.call("bx", "gm.brass", pos + Vector3(sx, 2.38, 0), Vector3(0.44, 0.24, 1.20), false)
		k.call("cyl","gm.brass", pos + Vector3(sx, 2.70, 0), 0.16, 0.44, 10, false)
	k.call("bx", "gm.oak",  pos + Vector3(0, 0.92, 0.92), Vector3(1.80, 0.12, 0.95), false)
	k.call("bx", "gm.gold", pos + Vector3(0, 1.02, 0.95), Vector3(0.38, 0.04, 1.25), false)
	var wheel := Node3D.new()
	wheel.position = pos + Vector3(1.48, 1.32, 0)
	parent.add_child(wheel)
	var tm_r := TorusMesh.new(); tm_r.inner_radius = 0.58; tm_r.outer_radius = 0.72; tm_r.rings = 18; tm_r.ring_segments = 10
	_dyn(wheel, tm_r, Color(0.76, 0.58, 0.24), 0.30, 0.88, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	var bm_sp := BoxMesh.new(); bm_sp.size = Vector3(0.10, 1.22, 0.09)
	for si in 3:
		_dyn(wheel, bm_sp, Color(0.30, 0.32, 0.36), 0.44, 0.82, Vector3.ZERO, Vector3(float(si) * PI / 3.0, 0, 0), lmask)
	var roll := Node3D.new()
	roll.position = pos + Vector3(0, 1.24, 0)
	parent.add_child(roll)
	var cm_rl := CylinderMesh.new(); cm_rl.top_radius = 0.22; cm_rl.bottom_radius = 0.22; cm_rl.height = 1.72; cm_rl.radial_segments = 14
	_dyn(roll, cm_rl, Color(0.90, 0.72, 0.28), 0.24, 0.90, Vector3(0, 0.20, 0), Vector3(0, 0, PI * 0.5), lmask)
	_dyn(roll, cm_rl, Color(0.90, 0.72, 0.28), 0.24, 0.90, Vector3(0, -0.22, 0), Vector3(0, 0, PI * 0.5), lmask)
	num_plaque(parent, pos + Vector3(0, 2.42, 0.72), Vector3(0, 0, 0), "01", lmask)
	return {"wheel": wheel, "roll": roll}


## HERO STATION 2: Stage 2 — Coin Blank Cutter + Scrap Tray with Clipped 3.7g Blank & Goldclaw Gorget Tooth!
static func mint_blank_cutter(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> void:
	k.call("bx", "gm.slate.d", pos + Vector3(0, 0.18, 0), Vector3(2.80, 0.36, 1.90), true)
	k.call("bx", "gm.iron",    pos + Vector3(0, 0.72, 0), Vector3(2.20, 0.74, 1.40), true)
	k.call("bx", "gm.bronze",  pos + Vector3(-0.65, 1.65, 0), Vector3(0.45, 1.20, 0.85), true)
	k.call("bx", "gm.bronze",  pos + Vector3( 0.00, 2.15, 0), Vector3(1.55, 0.36, 0.75), false)
	k.call("cyl","gm.steel.oil",pos + Vector3( 0.25, 1.55, 0), 0.14, 0.85, 12, false)
	k.call("bx", "gm.brass",   pos + Vector3( 0.25, 2.48, 0), Vector3(1.65, 0.12, 0.12), false)
	k.call("cyl","gm.gold",    pos + Vector3( 0.25, 1.12, 0), 0.22, 0.06, 12, false)
	k.call("bx", "gm.oak",     pos + Vector3(0.85, 1.18, 0.55), Vector3(0.68, 0.16, 0.56), false)
	k.call("bx", "gm.gold",    pos + Vector3(0.75, 1.28, 0.52), Vector3(0.14, 0.03, 0.14), false)
	k.call("bx", "gm.copper",  pos + Vector3(0.96, 1.29, 0.60), Vector3(0.12, 0.05, 0.08), false)
	num_plaque(parent, pos + Vector3(0, 1.72, 0.56), Vector3(0, 0, 0), "02", lmask)


## HERO STATION 3: Stage 3 — Soot-Darkened Refractory Firebrick Annealing Furnace + Iron Tie-Bands + Proud 03 Bracket!
static func mint_annealing_furnace(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	# Heavy basalt hearth, soot-darkened refractory firebrick body & bolted black iron tie-bands!
	k.call("bx", "gm.slate.d",   pos + Vector3(0, 0.35, 0), Vector3(3.80, 0.70, 3.40), true)
	k.call("bx", "gm.firebrick", pos + Vector3(-0.35, 2.15, 0), Vector3(2.90, 2.95, 2.90), true)
	# Bolted iron furnace tie-straps & corner angle-irons (genuine heavy metallurgical kiln!)
	for by: float in [0.95, 2.25, 3.45]:
		k.call("bx", "gm.iron", pos + Vector3(-0.35, by, 0), Vector3(3.04, 0.14, 3.04), false)
	for cz: float in [-1.46, 1.46]:
		k.call("bx", "gm.iron", pos + Vector3(1.10, 2.15, cz), Vector3(0.18, 2.96, 0.18), false)
	# Stepped forged-iron & darkened-copper tapered flue hood rising to trusses!
	k.call("bx", "gm.iron",     pos + Vector3(-0.35, 3.92, 0), Vector3(2.55, 0.62, 2.55), true)
	k.call("bx", "gm.bronze.d", pos + Vector3(-0.35, 4.68, 0), Vector3(1.95, 0.96, 1.95), true)
	k.call("bx", "gm.iron",     pos + Vector3(-0.35, 7.25, 0), Vector3(1.15, 4.20, 1.15), false)
	# Recessed arched iron firebox mouth + glowing charcoal annealing grate + molten gold crucible!
	k.call("bx", "gm.iron",     pos + Vector3(1.14, 1.54, 0), Vector3(0.16, 1.32, 1.78), false)
	k.call("bx", "gm.glow.furn",pos + Vector3(1.22, 1.48, 0), Vector3(0.10, 1.06, 1.44), false)
	for gi in 4:
		k.call("bx", "gm.iron", pos + Vector3(1.30, 1.10 + float(gi) * 0.28, 0), Vector3(0.06, 0.06, 1.52), false)
	k.call("cyl","gm.slate.p",  pos + Vector3(1.56, 0.92, 0.68), 0.36, 0.56, 12, false) # refractory crucible
	k.call("cyl","gm.glow.gold",pos + Vector3(1.56, 1.22, 0.68), 0.28, 0.08, 12, false) # molten gold surface!
	# Proudly offset Zero-Mercury "03" brass plaque (+0.26 m proud on bronze bracket -> ZERO Alt-highlight occlusion!)
	k.call("bx", "gm.bronze.d", pos + Vector3(1.20, 2.86, -0.78), Vector3(0.24, 0.14, 0.14), false)
	num_plaque(parent, pos + Vector3(1.38, 2.86, -0.78), Vector3(0, 90, 0), "03", lmask, Color(1.0, 0.86, 0.38), 1.05)
	# Animated leather & oak forge bellows beside furnace south side!
	var bel_piv := Node3D.new()
	bel_piv.position = pos + Vector3(0.85, 1.05, 1.85)
	parent.add_child(bel_piv)
	var bm_b := BoxMesh.new(); bm_b.size = Vector3(1.15, 0.36, 0.85)
	_dyn(bel_piv, bm_b, Color(0.42, 0.24, 0.15), 0.72, 0.05, Vector3(0.45, 0, 0), Vector3.ZERO, lmask)
	var bm_rim := BoxMesh.new(); bm_rim.size = Vector3(1.20, 0.08, 0.90)
	_dyn(bel_piv, bm_rim, Color(0.76, 0.56, 0.24), 0.34, 0.82, Vector3(0.45, 0.20, 0), Vector3.ZERO, lmask)
	return {"bellows": bel_piv}


## HERO STATION 4: Stage 4 — Citric/Salt Acid-Blanching Vats with Grounded Twin-Post Dipping Gantry & Bronze Basket!
static func mint_blanching_vats(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> void:
	k.call("bx", "gm.slate.d", pos + Vector3(0, 0.28, 0), Vector3(4.20, 0.56, 2.20), true)
	for sx: float in [-1.10, 1.10]:
		k.call("cyl", "gm.oak",        pos + Vector3(sx, 1.12, 0), 0.82, 1.12, 16, true)
		k.call("cyl", "gm.copper",     pos + Vector3(sx, 0.80, 0), 0.86, 0.12, 16, false)
		k.call("cyl", "gm.copper",     pos + Vector3(sx, 1.42, 0), 0.86, 0.12, 16, false)
		k.call("cyl", "gm.water.pool", pos + Vector3(sx, 1.62, 0), 0.72, 0.08, 14, false)
		k.call("cyl", "gm.gold",       pos + Vector3(sx, 1.68, 0), 0.24, 0.10, 10, false)
	# Grounded symmetrical twin-post timber-and-bronze dipping hoist gantry + suspended perforated bronze basket!
	for gx: float in [-1.92, 1.92]:
		k.call("bx", "gm.beam",     pos + Vector3(gx, 1.88, 0), Vector3(0.20, 2.66, 0.20), true)
		k.call("bx", "gm.bronze.d", pos + Vector3(gx, 0.62, 0), Vector3(0.30, 0.16, 0.30), false)
	k.call("bx", "gm.beam",   pos + Vector3(0, 3.16, 0), Vector3(4.12, 0.20, 0.22), false)
	k.call("bx", "gm.brass",  pos + Vector3(-1.10, 3.04, 0), Vector3(0.36, 0.22, 0.28), false) # hoist pulley block
	k.call("cyl","gm.iron",   pos + Vector3(-1.10, 2.48, 0), 0.028, 0.92, 8, false)            # iron hoist chain!
	k.call("cyl","gm.bronze", pos + Vector3(-1.10, 1.96, 0), 0.34, 0.26, 12, false)            # perforated dipping basket!
	num_plaque(parent, pos + Vector3(0, 3.16, -0.18), Vector3(0, 180, 0), "04", lmask)


## HERO STATION 5: Stage 5 — Monumental Sovereign Qud Screw-Press (dark oiled threaded bronze/steel screw!).
static func mint_qud_screw_press(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	k.call("bx",  "gm.slate.d",  pos + Vector3(0, 0.22, 0), Vector3(4.20, 0.44, 4.20), true)
	k.call("bx",  "gm.slate.p",  pos + Vector3(0, 0.56, 0), Vector3(3.10, 0.24, 3.10), true)
	var has_meshy := MeshyProp.place(parent, "res://data/gihon_mint/props/gm_qud_screw_press.glb", pos + Vector3(0.0, 0.68, 0.0), 0.0, 3.12, lmask, {"max_span": 3.10}) != null
	if not has_meshy:
		for sx: float in [-1.05, 1.05]:
			k.call("bx", "gm.bronze.d", pos + Vector3(sx, 1.88, 0), Vector3(0.46, 2.45, 0.78), true)
			k.call("bx", "gm.brass",    pos + Vector3(sx, 2.95, 0), Vector3(0.56, 0.22, 0.88), false)
		k.call("bx", "gm.bronze.d", pos + Vector3(0, 3.22, 0), Vector3(2.80, 0.48, 0.92), true)
		k.call("cyl","gm.brass",    pos + Vector3(0, 3.55, 0), 0.36, 0.24, 14, false)
	k.call("cyl","gm.steel.oil",pos + Vector3(0, 1.08, 0), 0.48, 0.82, 16, true)
	k.call("cyl","gm.gold",     pos + Vector3(0, 1.52, 0), 0.18, 0.08, 12, false)
	k.call("bx", "gm.iron",     pos + Vector3(1.48, 0.72, 1.20), Vector3(0.95, 0.56, 0.95), true)
	k.call("bx", "gm.gold",     pos + Vector3(1.48, 1.04, 1.20), Vector3(0.58, 0.08, 0.58), false)
	# Animated dark oiled threaded bronze/steel screw shaft + helical thread rings + twin weighted fly-bars!
	var fly_piv := Node3D.new()
	fly_piv.position = pos + Vector3(0, 3.85, 0)
	parent.add_child(fly_piv)
	var cm_scr := CylinderMesh.new(); cm_scr.top_radius = 0.13; cm_scr.bottom_radius = 0.13; cm_scr.height = 2.05; cm_scr.radial_segments = 14
	_dyn(fly_piv, cm_scr, Color(0.24, 0.21, 0.17), 0.32, 0.90, Vector3(0, -1.05, 0), Vector3.ZERO, lmask)
	var tm_th := TorusMesh.new(); tm_th.inner_radius = 0.11; tm_th.outer_radius = 0.165; tm_th.rings = 14; tm_th.ring_segments = 6
	for ti in 8:
		_dyn(fly_piv, tm_th, Color(0.46, 0.38, 0.22), 0.30, 0.90, Vector3(0, -0.35 - float(ti) * 0.20, 0), Vector3(0.10, 0, 0), lmask)
	var bm_arm := BoxMesh.new(); bm_arm.size = Vector3(3.60, 0.14, 0.16)
	_dyn(fly_piv, bm_arm, Color(0.86, 0.66, 0.26), 0.28, 0.88, Vector3.ZERO, Vector3.ZERO, lmask)
	var sm_wt := SphereMesh.new(); sm_wt.radius = 0.28; sm_wt.height = 0.56; sm_wt.radial_segments = 14
	_dyn(fly_piv, sm_wt, Color(0.22, 0.24, 0.28), 0.40, 0.86, Vector3(-1.85, 0, 0), Vector3.ZERO, lmask)
	_dyn(fly_piv, sm_wt, Color(0.22, 0.24, 0.28), 0.40, 0.86, Vector3( 1.85, 0, 0), Vector3.ZERO, lmask)
	num_plaque(parent, pos + Vector3(0, 3.22, 0.56), Vector3(0, 0, 0), "4.00", lmask, Color(1.0, 0.88, 0.40), 1.15)
	return {"fly": fly_piv, "base_y": pos.y + 3.85}


## 8% Oil-Licence Riveted Dynamo: Spoked Cast-Iron Flywheel on Real Crankshaft Axle, Full-Height Ceiling Exhaust Flue & Oil Drip-Pan!
static func oil_dynamo_rig(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	k.call("bx", "gm.slate.d", pos + Vector3(0, 0.22, 0), Vector3(5.80, 0.44, 3.30), true)
	k.call("bx", "gm.iron",    pos + Vector3(0, 0.46, 0), Vector3(5.40, 0.05, 2.90), false) # riveted oil drip-pan tray!
	# Riveted teal-iron generator housing + copper armature coils + bronze boiler bands!
	k.call("bx", "gm.dynamo",  pos + Vector3(-1.05, 1.42, 0), Vector3(2.80, 1.88, 1.95), true)
	for bx_b: float in [-2.10, -1.05, 0.0]:
		k.call("bx", "gm.bronze.d", pos + Vector3(bx_b, 1.42, 0), Vector3(0.14, 1.96, 2.04), false)
	k.call("bx", "gm.copper",  pos + Vector3( 1.05, 1.34, 0), Vector3(1.40, 1.56, 1.65), true)
	k.call("bx", "gm.bronze.d",pos + Vector3( 1.88, 1.10, 0), Vector3(0.32, 1.24, 0.56), true) # outboard crankshaft pillow-block bearing!
	# Real forged-steel horizontal crankshaft axle piercing journal bearing & flywheel hub!
	var cm_ax := CylinderMesh.new(); cm_ax.top_radius = 0.11; cm_ax.bottom_radius = 0.11; cm_ax.height = 1.65; cm_ax.radial_segments = 12
	_dyn(parent, cm_ax, Color(0.28, 0.30, 0.34), 0.30, 0.90, pos + Vector3(1.92, 1.44, 0), Vector3(0, 0, PI * 0.5), lmask)
	# Vertical brass piston governor cylinder & steam/oil feed pipes!
	k.call("cyl","gm.brass",   pos + Vector3(-1.60, 2.68, 0), 0.38, 0.72, 12, false) # brass oil-pressure dome
	k.call("cyl","gm.copper",  pos + Vector3(-2.35, 1.90, 0.55), 0.14, 1.25, 10, false) # vertical oil feed riser
	# Full-height bolted cast-iron exhaust stack rising ALL THE WAY into ceiling flue collar (y = 6.60 -> ZERO mid-air pipe!)
	k.call("cyl","gm.iron",    pos + Vector3(-0.35, 4.30, 0), 0.24, 4.10, 12, false)
	k.call("cyl","gm.bronze.d",pos + Vector3(-0.35, 6.16, 0), 0.42, 0.16, 12, false) # bolted ceiling flue collar!
	# Amber glass oil sight-tubes with brass caps & pressure manifold
	for sx: float in [-1.8, -0.8, 0.2]:
		k.call("cyl", "gm.brass",      pos + Vector3(sx, 2.48, -1.18), 0.09, 0.24, 10, false)
		k.call("cyl", "gm.glow.amber", pos + Vector3(sx, 2.86, -1.18), 0.075, 0.54, 10, false)
		k.call("cyl", "gm.brass",      pos + Vector3(sx, 3.18, -1.18), 0.11, 0.12, 10, false)
	# Animated TRUE SPOKED Cast-Iron Flywheel (hollow TorusMesh rim + 6 radial brass spokes + bolted hub!)
	var fly := Node3D.new()
	fly.position = pos + Vector3(2.38, 1.44, 0)
	parent.add_child(fly)
	var tm_fw := TorusMesh.new(); tm_fw.inner_radius = 0.80; tm_fw.outer_radius = 1.04; tm_fw.rings = 22; tm_fw.ring_segments = 12
	_dyn(fly, tm_fw, Color(0.24, 0.30, 0.34), 0.38, 0.86, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	var cm_hub := CylinderMesh.new(); cm_hub.top_radius = 0.24; cm_hub.bottom_radius = 0.24; cm_hub.height = 0.34; cm_hub.radial_segments = 14
	_dyn(fly, cm_hub, Color(0.84, 0.64, 0.26), 0.28, 0.88, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	var bm_s := BoxMesh.new(); bm_s.size = Vector3(0.10, 1.72, 0.10)
	for si in 3:
		_dyn(fly, bm_s, Color(0.76, 0.58, 0.24), 0.32, 0.86, Vector3.ZERO, Vector3(float(si) * PI / 3.0, 0, 0), lmask)
	return {"fly": fly}


## Sultan's Heir's Sovereign Turquoise-and-Gilt Diwan Throne on 3-Step Marble Dais with Draped Baldachin Curtains!
static func heir_throne_diwan(k: RefCounted, pos: Vector3, parent: Node3D = null, lmask := 1) -> void:
	k.call("bx", "gm.marble",   pos + Vector3(0, 0.08, 0), Vector3(5.40, 0.16, 7.60), true)
	k.call("bx", "gm.marble",   pos + Vector3(0.35, 0.24, 0), Vector3(4.50, 0.16, 6.40), true)
	k.call("bx", "gm.marble",   pos + Vector3(0.70, 0.40, 0), Vector3(3.60, 0.16, 5.20), true)
	k.call("bx", "gm.silk.crim",pos + Vector3(0.70, 0.495, 0), Vector3(3.10, 0.025, 4.60), false)
	var tx := pos.x + 1.05; var ty := pos.y + 0.48; var tz := pos.z
	var placed_throne := parent != null and MeshyProp.place(parent, "res://data/gihon_mint/props/gm_heir_throne_diwan.glb", Vector3(tx - 0.08, ty + 0.025, tz), -PI * 0.5, 2.75, lmask, {"max_span": 2.10}) != null
	if placed_throne:
		k.call("bx", "gm.poche", Vector3(tx, ty + 0.22, tz), Vector3(1.10, 0.40, 1.60), true)
	else:
		k.call("bx", "gm.lacquer.r",Vector3(tx, ty + 0.22, tz), Vector3(1.15, 0.44, 1.65), true)
		k.call("bx", "gm.silk.saff",Vector3(tx - 0.04, ty + 0.47, tz), Vector3(1.02, 0.10, 1.48), false)
		k.call("bx", "gm.lacquer.r",Vector3(tx + 0.56, ty + 1.38, tz), Vector3(0.24, 2.75, 1.78), true)
		k.call("bx", "gm.gold.m",   Vector3(tx + 0.42, ty + 1.52, tz), Vector3(0.08, 2.20, 1.42), false)
		k.call("bx", "gm.kashi",    Vector3(tx + 0.36, ty + 1.65, tz), Vector3(0.06, 1.55, 0.96), false)
		for sz: float in [-0.78, 0.78]:
			k.call("bx", "gm.gold.m", Vector3(tx - 0.02, ty + 0.68, tz + sz), Vector3(1.05, 0.24, 0.18), false)
	# Towering four-column turquoise muqarnas baldachin canopy + draped silk tie-back curtains!
	for cx: float in [-0.85, 1.95]:
		for cz: float in [-2.05, 2.05]:
			k.call("cyl", "gm.marble", Vector3(pos.x + cx, ty + 2.40, tz + cz), 0.18, 4.80, 12, true)
			k.call("cyl", "gm.gold.m", Vector3(pos.x + cx, ty + 4.72, tz + cz), 0.24, 0.22, 12, false)
			# Draped crimson-and-saffron baldachin silk tie-backs clinging gracefully to each column!
			var s_z := -1.0 if cz < 0.0 else 1.0
			k.call("bx", "gm.silk.crim", Vector3(pos.x + cx, ty + 3.45, tz + cz - s_z * 0.26), Vector3(0.24, 2.45, 0.42), false)
			k.call("bx", "gm.silk.saff", Vector3(pos.x + cx, ty + 2.15, tz + cz - s_z * 0.18), Vector3(0.30, 0.18, 0.34), false)
			k.call("bx", "gm.silk.crim", Vector3(pos.x + cx, ty + 1.10, tz + cz - s_z * 0.16), Vector3(0.26, 2.05, 0.32), false)
	k.call("bx", "gm.muqarnas",  Vector3(pos.x + 0.55, ty + 5.05, tz), Vector3(3.30, 0.52, 4.65), false)
	k.call("bx", "gm.gold.m",    Vector3(pos.x + 0.55, ty + 5.42, tz), Vector3(3.00, 0.26, 4.35), false)
	k.call("bx", "gm.silk.teal", Vector3(pos.x + 0.55, ty + 4.65, tz + 2.12), Vector3(2.80, 0.52, 0.06), false)
	k.call("bx", "gm.silk.teal", Vector3(pos.x + 0.55, ty + 4.65, tz - 2.12), Vector3(2.80, 0.52, 0.06), false)
	k.call("bx", "gm.silk.crim", Vector3(pos.x - 0.85, ty + 4.58, tz),        Vector3(0.08, 0.56, 3.80), false)
	k.call("bx", "gm.gold.m",    Vector3(pos.x - 0.87, ty + 4.28, tz),        Vector3(0.10, 0.08, 3.82), false)
	# Ornate Persian tripod gilt incense braziers flanking dais!
	persian_brazier(k, Vector3(pos.x - 1.35, pos.y, tz - 2.85), 1.05, parent, lmask)
	persian_brazier(k, Vector3(pos.x - 1.35, pos.y, tz + 2.85), 1.05, parent, lmask)


## Pierced Carved-Cedar Mashrabiya Inner Screen (`heir_inner_screen`) Screened Over REAL Open Archways!
static func carved_lattice_screen(k: RefCounted, parent: Node3D, x: float, y: float, z: float, lmask: int) -> Dictionary:
	# Fixed pierced mashrabiya flanking bays spanning OPEN archways (golden Throne Hall light streams through!)
	var bm_dg := BoxMesh.new(); bm_dg.size = Vector3(0.06, 1.35, 0.06)
	for s: float in [-1.0, 1.0]:
		var bz := z + s * 3.65
		k.call("bx", "gm.marble.w", Vector3(x, y + 0.42, bz), Vector3(0.46, 0.84, 3.45), true)
		k.call("bx", "gm.gold.m",   Vector3(x, y + 0.88, bz), Vector3(0.50, 0.10, 3.50), false)
		# Open-work pierced wooden mullion lattice + crossed gilded filigree diamond ribs (ZERO pasted teal squares!)
		k.call("bx", "gm.cedar",    Vector3(x, y + 2.60, bz - 1.62), Vector3(0.32, 3.55, 0.22), true)
		k.call("bx", "gm.cedar",    Vector3(x, y + 2.60, bz + 1.62), Vector3(0.32, 3.55, 0.22), true)
		for vi in 7:
			var vz := bz - 1.32 + float(vi) * 0.44
			k.call("bx", "gm.cedar", Vector3(x, y + 2.60, vz), Vector3(0.08, 3.35, 0.07), false)
		for hi in 6:
			var hy := y + 1.25 + float(hi) * 0.52
			k.call("bx", "gm.cedar", Vector3(x, hy, bz), Vector3(0.10, 0.07, 3.15), false)
		# Delicate open-work diagonal gilt lattice diamond centerpiece (light passes straight through!)
		_dyn(parent, bm_dg, Color(0.84, 0.66, 0.26), 0.30, 0.86, Vector3(x, y + 2.60, bz), Vector3( 0.7854, 0, 0), lmask)
		_dyn(parent, bm_dg, Color(0.84, 0.66, 0.26), 0.30, 0.86, Vector3(x, y + 2.60, bz), Vector3(-0.7854, 0, 0), lmask)
		k.call("bx", "gm.gold.m",   Vector3(x, y + 4.35, bz), Vector3(0.38, 0.22, 3.50), false)
	# Overhead carved gilded lattice transom
	k.call("bx", "gm.cedar",    Vector3(x, y + 4.72, z), Vector3(0.40, 0.68, 10.90), true)
	k.call("bx", "gm.muqarnas", Vector3(x, y + 5.20, z), Vector3(0.48, 0.34, 10.90), false)
	# Animated sliding pierced-cedar lattice leaves (kept ajar 1.8m for walk audit, open 3.2m on audience flag!)
	var leaf_n := Node3D.new(); leaf_n.position = Vector3(x, y, z - 1.35); parent.add_child(leaf_n)
	var leaf_s := Node3D.new(); leaf_s.position = Vector3(x, y, z + 1.35); parent.add_child(leaf_s)
	var bm_st := BoxMesh.new(); bm_st.size = Vector3(0.12, 4.10, 0.14)
	var bm_rl := BoxMesh.new(); bm_rl.size = Vector3(0.12, 0.16, 0.96)
	var bm_gr := BoxMesh.new(); bm_gr.size = Vector3(0.06, 3.60, 0.06)
	for lf: Node3D in [leaf_n, leaf_s]:
		_dyn(lf, bm_st, Color(0.48, 0.28, 0.15), 0.56, 0.08, Vector3(0, 2.08, -0.42), Vector3.ZERO, lmask)
		_dyn(lf, bm_st, Color(0.48, 0.28, 0.15), 0.56, 0.08, Vector3(0, 2.08,  0.42), Vector3.ZERO, lmask)
		_dyn(lf, bm_rl, Color(0.84, 0.66, 0.26), 0.32, 0.84, Vector3(0, 0.45, 0.0), Vector3.ZERO, lmask)
		_dyn(lf, bm_rl, Color(0.84, 0.66, 0.26), 0.32, 0.84, Vector3(0, 3.98, 0.0), Vector3.ZERO, lmask)
		for gi in 3:
			_dyn(lf, bm_gr, Color(0.58, 0.34, 0.18), 0.52, 0.10, Vector3(0, 2.15, -0.22 + float(gi) * 0.22), Vector3.ZERO, lmask)
	return {"leaf_n": leaf_n, "leaf_s": leaf_s, "z_center": z}


## Octagonal Scalloped-Lotus Marble Cooling Fountain with Translucent Falling Water Sheets!
static func chahar_bagh_fountain(k: RefCounted, parent: Node3D, pos: Vector3, lmask := 0xFFFFF) -> void:
	k.call("cyl", "gm.marble",     pos + Vector3(0, 0.34, 0), 2.85, 0.68, 8, true)
	k.call("cyl", "gm.kashi",      pos + Vector3(0, 0.42, 0), 2.52, 0.56, 8, false)
	k.call("cyl", "gm.water.pool", pos + Vector3(0, 0.64, 0), 2.46, 0.10, 8, false)
	var stem: Array[Vector2] = [
		Vector2(0.58, 0.62), Vector2(0.30, 1.15), Vector2(1.18, 1.56),
		Vector2(1.06, 1.72), Vector2(0.24, 1.80), Vector2(0.70, 2.28),
		Vector2(0.56, 2.42), Vector2(0.14, 2.70), Vector2(0.06, 2.82),
	]
	k.call("lathe_at", "gm.alabaster", Vector2(pos.x, pos.z), stem, 16, pos.y)
	# Radial sculpted lotus petals ringing the lower & upper alabaster fountain bowls!
	for pi in 8:
		var pa := TAU * float(pi) / 8.0
		k.call("bx", "gm.marble", pos + Vector3(cos(pa) * 1.10, 1.62, sin(pa) * 1.10), Vector3(0.22, 0.18, 0.22), false)
		k.call("bx", "gm.gold.m", pos + Vector3(cos(pa) * 0.64, 2.34, sin(pa) * 0.64), Vector3(0.12, 0.12, 0.12), false)
	k.call("cyl", "gm.water.pool",  pos + Vector3(0, 1.66, 0), 0.98, 0.05, 14, false)
	k.call("cyl", "gm.water.pool",  pos + Vector3(0, 2.36, 0), 0.50, 0.05, 12, false)
	# True alpha-transparent cascading water curtains & delicate multi-tiered tapering fluted fountain plume!
	var wc1 := CylinderMesh.new(); wc1.top_radius = 1.04; wc1.bottom_radius = 1.16; wc1.height = 0.94; wc1.cap_top = false; wc1.cap_bottom = false
	var wc2 := CylinderMesh.new(); wc2.top_radius = 0.56; wc2.bottom_radius = 0.66; wc2.height = 0.62; wc2.cap_top = false; wc2.cap_bottom = false
	var jet_core := CylinderMesh.new(); jet_core.top_radius = 0.018; jet_core.bottom_radius = 0.055; jet_core.height = 0.72; jet_core.radial_segments = 12
	var jet_veil := CylinderMesh.new(); jet_veil.top_radius = 0.13;  jet_veil.bottom_radius = 0.042; jet_veil.height = 0.42; jet_veil.cap_top = false; jet_veil.cap_bottom = false; jet_veil.radial_segments = 14
	var jet_mist := CylinderMesh.new(); jet_mist.top_radius = 0.05;  jet_mist.bottom_radius = 0.15;  jet_mist.height = 0.24; jet_mist.cap_top = false; jet_mist.cap_bottom = false; jet_mist.radial_segments = 14
	_glass(parent, wc1,      Color(0.56, 0.88, 0.96, 0.34), pos + Vector3(0, 1.16, 0), lmask, 0.05)
	_glass(parent, wc2,      Color(0.62, 0.92, 0.98, 0.36), pos + Vector3(0, 2.00, 0), lmask, 0.05)
	_glass(parent, jet_core, Color(0.80, 0.97, 1.00, 0.52), pos + Vector3(0, 3.06, 0), lmask, 0.04)
	_glass(parent, jet_veil, Color(0.74, 0.95, 1.00, 0.28), pos + Vector3(0, 3.02, 0), lmask, 0.06)
	_glass(parent, jet_mist, Color(0.86, 0.98, 1.00, 0.22), pos + Vector3(0, 3.30, 0), lmask, 0.08)


## Tropical Date Palm Tree with Graceful Curved Procedural Fronds & Tapered Leaflets (ZERO voxel blocks!).
static func date_palm(k: RefCounted, parent: Node3D, pos: Vector3, h := 6.4, lmask := 0xFFFFF) -> void:
	k.call("cyl", "gm.marble", pos + Vector3(0, 0.24, 0), 0.95, 0.48, 8, true)
	k.call("cyl", "gm.soil",   pos + Vector3(0, 0.50, 0), 0.78, 0.08, 8, false)
	var prof: Array[Vector2] = [
		Vector2(0.32, 0.48), Vector2(0.25, h * 0.35), Vector2(0.21, h * 0.70),
		Vector2(0.27, h * 0.96), Vector2(0.16, h + 0.18),
	]
	k.call("lathe_at", "gm.palm.bark", Vector2(pos.x, pos.z), prof, 10, pos.y)
	k.call("cyl", "gm.palm.bark", pos + Vector3(0, h + 0.08, 0), 0.30, 0.36, 10, false)
	for di in 4:
		var da := TAU * float(di) / 4.0 + 0.4
		k.call("cyl", "gm.gold.m", pos + Vector3(cos(da) * 0.34, h - 0.18, sin(da) * 0.34), 0.10, 0.30, 8, false)
	# 14 smooth curved procedural arching palm fronds built with pitched ribs & tapered V-angled leaflets!
	var crown := Node3D.new()
	crown.position = pos + Vector3(0, h + 0.18, 0)
	parent.add_child(crown)
	var bm_rib := BoxMesh.new(); bm_rib.size = Vector3(0.05, 0.04, 0.58)
	for tier in 2:
		var n_f := 7
		var ang_off := 0.45 * float(tier)
		var base_pitch := 0.38 if tier == 0 else -0.04
		var bend_step := -0.24 if tier == 0 else -0.22
		var col_f := Color(0.24, 0.46, 0.20) if tier == 0 else Color(0.18, 0.38, 0.16)
		for i in n_f:
			var yaw_f := TAU * float(i) / float(n_f) + ang_off
			var fn := Node3D.new()
			fn.rotation = Vector3(0, yaw_f, 0)
			crown.add_child(fn)
			var cur := Vector3(0, 0.12 if tier == 0 else -0.04, 0.14)
			var pitch_a := base_pitch
			for seg in 5:
				var seg_len := 0.52 - float(seg) * 0.03
				var mid := cur + Vector3(0, sin(pitch_a) * seg_len * 0.5, cos(pitch_a) * seg_len * 0.5)
				_dyn(fn, bm_rib, Color(0.32, 0.42, 0.18), 0.72, 0.0, mid, Vector3(-pitch_a, 0, 0), lmask)
				var lf_sc := 1.0 - float(seg) * 0.14
				var leaf_m := BoxMesh.new(); leaf_m.size = Vector3(0.52 * lf_sc, 0.025, seg_len * 0.96)
				_dyn(fn, leaf_m, col_f, 0.68, 0.0, mid + Vector3( 0.24 * lf_sc, -0.04, 0), Vector3(-pitch_a, 0.18, -0.38), lmask)
				_dyn(fn, leaf_m, col_f, 0.68, 0.0, mid + Vector3(-0.24 * lf_sc, -0.04, 0), Vector3(-pitch_a,-0.18,  0.38), lmask)
				cur += Vector3(0, sin(pitch_a) * seg_len, cos(pitch_a) * seg_len)
				pitch_a += bend_step


## Barred Iron Subterranean Vault Cage Holding Gleaming Strongwall Gold Ingots OR Faceted Dark-Matrix Lightwall Fire-Opals!
static func bullion_cage(k: RefCounted, parent: Node3D, pos: Vector3, is_opals := false, lmask := 0xFFFFF) -> void:
	k.call("bx", "gm.slate.p", pos + Vector3(0, 0.22, 0), Vector3(3.80, 0.44, 2.80), true)
	for cx: float in [-1.78, 1.78]:
		for cz: float in [-1.28, 1.28]:
			k.call("bx", "gm.iron", pos + Vector3(cx, 1.62, cz), Vector3(0.14, 2.75, 0.14), true)
	k.call("bx", "gm.iron", pos + Vector3(0, 2.94, 0), Vector3(3.74, 0.14, 2.74), false)
	for bi in 7:
		var bx_v := -1.35 + float(bi) * 0.45
		k.call("bx", "gm.iron", pos + Vector3(bx_v, 1.62, 1.28), Vector3(0.05, 2.60, 0.05), false)
		k.call("bx", "gm.iron", pos + Vector3(bx_v, 1.62,-1.28), Vector3(0.05, 2.60, 0.05), false)
	if not is_opals:
		for sx: float in [-0.95, 0.0, 0.95]:
			k.call("bx", "gm.gold", pos + Vector3(sx, 0.62, 0), Vector3(0.76, 0.34, 1.65), false)
			k.call("bx", "gm.gold", pos + Vector3(sx, 0.96, 0), Vector3(0.60, 0.32, 1.40), false)
			k.call("bx", "gm.gold", pos + Vector3(sx, 1.28, 0), Vector3(0.42, 0.28, 1.10), false)
	else:
		# Crystal-clear alpha glass vitrines on velvet cases showing faceted glowing crimson-amber & cyan Lightwall Fire-Opals!
		var vit_m := BoxMesh.new(); vit_m.size = Vector3(1.18, 0.48, 1.56)
		for sx: float in [-0.95, 0.95]:
			k.call("bx", "gm.oak",      pos + Vector3(sx, 0.72, 0), Vector3(1.28, 0.56, 1.68), true)
			k.call("bx", "gm.velvet.b", pos + Vector3(sx, 1.04, 0), Vector3(1.14, 0.08, 1.52), false)
			# Four thin brass vitrine corner posts + crystal-clear alpha glass hood!
			for vx: float in [-0.57, 0.57]:
				for vz: float in [-0.76, 0.76]:
					k.call("bx", "gm.brass", pos + Vector3(sx + vx, 1.32, vz), Vector3(0.04, 0.48, 0.04), false)
			k.call("bx", "gm.brass",    pos + Vector3(sx, 1.57, 0), Vector3(1.22, 0.035, 1.60), false)
			_glass(parent, vit_m, Color(0.78, 0.94, 1.00, 0.16), pos + Vector3(sx, 1.32, 0), lmask, 0.05)
			var idx := 0
			for oz: float in [-0.46, 0.0, 0.46]:
				for ox: float in [-0.28, 0.28]:
					idx += 1
					var op_c := pos + Vector3(sx + ox, 1.12, oz)
					# Dark obsidian host rock matrix + faceted fire-opal crystal crown (warm crimson fire & cyan iridescence!)
					k.call("cyl", "gm.obsidian", op_c, 0.14, 0.09, 6, false)
					var g_key := "gm.glow.opal.f" if (idx % 2 == 0) else "gm.glow.opal"
					var g_prof: Array[Vector2] = [Vector2(0.12, 0.03), Vector2(0.11, 0.16), Vector2(0.02, 0.26)]
					k.call("lathe_at", g_key, Vector2(op_c.x, op_c.z), g_prof, 6, op_c.y)


## Golden Tears Obsidian Evidence Table: Carved Cedar Apron, Brocade Runner, Missing-Tooth Goldclaw Gorget & Cipher Wheel!
static func tears_evidence_table(k: RefCounted, parent: Node3D, pos: Vector3, lmask: int) -> void:
	for lx: float in [-1.15, 1.15]:
		for lz: float in [-0.52, 0.52]:
			k.call("bx", "gm.cedar",  pos + Vector3(lx, 0.42, lz), Vector3(0.16, 0.84, 0.16), true)
			k.call("bx", "gm.gold.m", pos + Vector3(lx, 0.08, lz), Vector3(0.20, 0.12, 0.20), false) # brass foot sabots!
			k.call("bx", "gm.gold.m", pos + Vector3(lx, 0.78, lz), Vector3(0.20, 0.10, 0.20), false) # brass corner mounts!
	# Carved dark-cedar decorative apron frieze & lower H-stretchers uniting all four legs (ZERO bare box table!)
	k.call("bx", "gm.cedar",     pos + Vector3(0, 0.76, -0.52), Vector3(2.24, 0.16, 0.09), false)
	k.call("bx", "gm.cedar",     pos + Vector3(0, 0.76,  0.52), Vector3(2.24, 0.16, 0.09), false)
	k.call("bx", "gm.cedar",     pos + Vector3(-1.15, 0.76, 0), Vector3(0.09, 0.16, 0.98), false)
	k.call("bx", "gm.cedar",     pos + Vector3( 1.15, 0.76, 0), Vector3(0.09, 0.16, 0.98), false)
	k.call("bx", "gm.cedar",     pos + Vector3(-1.15, 0.24, 0), Vector3(0.10, 0.09, 1.00), false) # end stretchers
	k.call("bx", "gm.cedar",     pos + Vector3( 1.15, 0.24, 0), Vector3(0.10, 0.09, 1.00), false)
	k.call("bx", "gm.cedar",     pos + Vector3(0, 0.24, 0),     Vector3(2.24, 0.09, 0.12), false) # central stretcher!
	k.call("bx", "gm.obsidian",  pos + Vector3(0, 0.88, 0),     Vector3(2.65, 0.10, 1.35), true)
	k.call("bx", "gm.gold.m",    pos + Vector3(0, 0.88, -0.68), Vector3(2.68, 0.04, 0.04), false) # inlaid brass table edging!
	k.call("bx", "gm.gold.m",    pos + Vector3(0, 0.88,  0.68), Vector3(2.68, 0.04, 0.04), false)
	# Draped imperial crimson-and-gold brocade silk table runner across center of obsidian slab!
	k.call("bx", "gm.silk.crim", pos + Vector3(0.06, 0.942, 0.0), Vector3(2.28, 0.024, 0.74), false)
	k.call("bx", "gm.gold.m",    pos + Vector3(0.06, 0.945, -0.35), Vector3(2.26, 0.020, 0.04), false)
	k.call("bx", "gm.gold.m",    pos + Vector3(0.06, 0.945,  0.35), Vector3(2.26, 0.020, 0.04), false)
	if MeshyProp.place(parent, "res://data/gihon_mint/props/gm_goldclaw_gorget_cipher.glb", pos + Vector3(-0.22, 0.955, -0.04), 0.0, 0.32, lmask, {"max_span": 1.36}) == null:
		# Crimson-framed raised velvet evidence tray resting cleanly ON TOP of silk runner (0 coplanar faces!)
		k.call("bx", "gm.lacquer.r",pos + Vector3(-0.52, 1.005, 0.0), Vector3(1.18, 0.10, 0.92), false)
		k.call("bx", "gm.velvet.b", pos + Vector3(-0.52, 1.065, 0.0), Vector3(1.06, 0.04, 0.80), false)
		# Sculpted C-curved hammered bronze gorget collar (5 radial curved links!) + 4 sharp golden fang-teeth & 1 glaring snapped gap!
		var g_root := Node3D.new()
		g_root.position = pos + Vector3(-0.52, 1.115, -0.06)
		parent.add_child(g_root)
		var bm_arc := BoxMesh.new(); bm_arc.size = Vector3(0.22, 0.055, 0.14)
		var pm_tooth := PrismMesh.new(); pm_tooth.size = Vector3(0.085, 0.22, 0.045)
		for ai in 5:
			var ang := -0.78 + float(ai) * 0.39
			var r_c := 0.32
			var ax := sin(ang) * r_c
			var az := cos(ang) * r_c - 0.16
			_dyn(g_root, bm_arc, Color(0.66, 0.46, 0.24), 0.32, 0.86, Vector3(ax, 0, az), Vector3(0, ang, 0), lmask)
			# Index 2 (center fang!) intentionally SNAPPED MISSING — leaving unmistakable jagged gap matching Blank Cutter tooth!
			if ai != 2:
				var tx := sin(ang) * (r_c + 0.15)
				var tz := cos(ang) * (r_c + 0.15) - 0.16
				_dyn(g_root, pm_tooth, Color(0.98, 0.78, 0.26), 0.22, 0.92, Vector3(tx, 0.01, tz), Vector3(PI * 0.5, ang, 0), lmask)
			else:
				# Jagged broken bronze stub marking the missing center fang!
				var bm_stub := BoxMesh.new(); bm_stub.size = Vector3(0.07, 0.04, 0.05)
				_dyn(g_root, bm_stub, Color(0.88, 0.42, 0.22), 0.35, 0.85, Vector3(sin(ang) * (r_c + 0.08), 0.01, cos(ang) * (r_c + 0.08) - 0.16), Vector3.ZERO, lmask)
		# Engraved Concentric Brass Cipher Wheel on right side of tray
		k.call("cyl", "gm.brass",     pos + Vector3(0.62, 0.98, -0.10), 0.34, 0.06, 18, false)
		k.call("cyl", "gm.bronze.d",  pos + Vector3(0.62, 1.02, -0.10), 0.23, 0.05, 16, false)
		k.call("cyl", "gm.gold",      pos + Vector3(0.62, 1.06, -0.10), 0.11, 0.05, 12, false)
	k.call("bx",  "gm.lacquer.r", pos + Vector3(0.64, 0.98,  0.40), Vector3(0.56, 0.07, 0.36), false) # codebook
	k.call("bx",  "gm.parch",     pos + Vector3(0.64, 1.02,  0.40), Vector3(0.48, 0.03, 0.30), false)
	k.call("cyl", "gm.crimson.w", pos + Vector3(0.80, 1.04,  0.44), 0.055, 0.025, 10, false)          # wax seal!
	k.call("cyl", "gm.brass",     pos + Vector3(1.06, 1.00,  0.04), 0.06, 0.12, 10, false)            # inkwell
	num_plaque(parent, pos + Vector3(-0.52, 0.88, 0.72), Vector3(0, 0, 0), "13", lmask, Color(0.96, 0.46, 0.34), 0.98)


## Solid Carved Cushion Divan / Bench with Real Under-Legs (NEVER floats or blocks doorways!).
static func palace_bench(k: RefCounted, pos: Vector3, length := 3.2, along_x := true, face_sign := 1.0, fabric_key := "gm.silk.crim") -> void:
	var half_l := length * 0.5 - 0.28
	if along_x:
		for lx: float in [-half_l, half_l]:
			k.call("bx", "gm.cedar", pos + Vector3(lx, 0.22, 0), Vector3(0.24, 0.44, 0.74), true)
		k.call("bx", "gm.cedar",  pos + Vector3(0, 0.46, 0), Vector3(length, 0.10, 0.82), true)
		k.call("bx", fabric_key,  pos + Vector3(0, 0.56, 0), Vector3(length - 0.14, 0.10, 0.72), false)
		k.call("bx", "gm.cedar",  pos + Vector3(0, 0.82, -face_sign * 0.36), Vector3(length, 0.62, 0.14), true)
		k.call("bx", "gm.gold.m", pos + Vector3(0, 1.15, -face_sign * 0.36), Vector3(length + 0.08, 0.08, 0.18), false)
	else:
		for lz: float in [-half_l, half_l]:
			k.call("bx", "gm.cedar", pos + Vector3(0, 0.22, lz), Vector3(0.74, 0.44, 0.24), true)
		k.call("bx", "gm.cedar",  pos + Vector3(0, 0.46, 0), Vector3(0.82, 0.10, length), true)
		k.call("bx", fabric_key,  pos + Vector3(0, 0.56, 0), Vector3(0.72, 0.10, length - 0.14), false)
		k.call("bx", "gm.cedar",  pos + Vector3(-face_sign * 0.36, 0.82, 0), Vector3(0.14, 0.62, length), true)
		k.call("bx", "gm.gold.m", pos + Vector3(-face_sign * 0.36, 1.15, 0), Vector3(0.18, 0.08, length + 0.08), false)


## Vaulted Chest with Brass Bands & Hinged Lid.
static func treasury_chest(k: RefCounted, pos: Vector3, key := "gm.oak", band_key := "gm.brass") -> void:
	k.call("bx", key,      pos + Vector3(0, 0.34, 0), Vector3(1.24, 0.66, 0.78), true)
	k.call("bx", band_key, pos + Vector3(0, 0.69, 0), Vector3(1.28, 0.08, 0.82), false)
	for sx: float in [-0.46, 0.0, 0.46]:
		k.call("bx", band_key, pos + Vector3(sx, 0.34, 0), Vector3(0.10, 0.58, 0.82), false)
	k.call("bx", "gm.gold.m", pos + Vector3(0, 0.46, 0.42), Vector3(0.24, 0.22, 0.06), false)


## Open-Legged Writing Desk / Assay Table (carved knee space so seated NPCs NEVER clip plinths!).
static func open_desk(k: RefCounted, pos: Vector3, w := 2.2, d := 1.15, wood_key := "gm.wood.carv", top_key := "gm.trav") -> void:
	var hx := w * 0.5 - 0.16; var hz := d * 0.5 - 0.14
	for lx: float in [-hx, hx]:
		for lz: float in [-hz, hz]:
			k.call("bx", wood_key, pos + Vector3(lx, 0.41, lz), Vector3(0.16, 0.82, 0.16), true)
	k.call("bx", top_key,  pos + Vector3(0, 0.86, 0), Vector3(w, 0.10, d), true)
	k.call("bx", "gm.parch", pos + Vector3(-0.35, 0.93, 0), Vector3(0.55, 0.03, 0.42), false)
	k.call("cyl","gm.brass", pos + Vector3( 0.45, 0.97, 0.15), 0.08, 0.12, 8, false)


## Sculpted Continuous Multi-Ridge Stratified Strongwall & Lightwall Alpine Massif (ZERO low-poly pyramid cones!).
## Builds two parallax ridged-multifractal terrain bands across the southern horizon with synchronous rock-strata
## texture, geological elevation/slope vertex colors (sRGB-accurate!), pine foothills, slate/ochre cliffs & haze!
static func strongwall_mountain_range(parent: Node3D, lmask := 0xFFFFF) -> void:
	var fn_ridge := FastNoiseLite.new()
	fn_ridge.seed = 4192
	fn_ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn_ridge.fractal_type = FastNoiseLite.FRACTAL_FBM
	fn_ridge.fractal_octaves = 5
	fn_ridge.frequency = 0.013
	fn_ridge.fractal_lacunarity = 2.15
	fn_ridge.fractal_gain = 0.50

	var fn_detail := FastNoiseLite.new()
	fn_detail.seed = 7331
	fn_detail.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn_detail.fractal_type = FastNoiseLite.FRACTAL_FBM
	fn_detail.fractal_octaves = 4
	fn_detail.frequency = 0.036

	# Synchronous procedural rock-strata albedo grain texture (guaranteed ready immediately on frame 0!)
	var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
	var fn_tex := FastNoiseLite.new()
	fn_tex.seed = 8821
	fn_tex.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn_tex.fractal_type = FastNoiseLite.FRACTAL_FBM
	fn_tex.fractal_octaves = 4
	fn_tex.frequency = 0.09
	for py in 128:
		for px in 128:
			var n_rock := (fn_tex.get_noise_2d(float(px) * 1.1, float(py) * 2.8) + 1.0) * 0.5
			var band := 0.5 + 0.5 * sin(float(py) * 0.28 + n_rock * 4.2)
			var g := clampf(0.66 + 0.22 * n_rock + 0.12 * band, 0.52, 1.0)
			img.set_pixel(px, py, Color(g, g * 0.99, g * 0.97))
	var rock_tex := ImageTexture.create_from_image(img)

	var sky_haze := Color(0.46, 0.60, 0.74)
	var bands := [
		# [r_inner, r_outer, max_h, nu, nv, haze_mix, seed_off]
		[135.0, 218.0, 32.0, 120, 18, 0.16, 0.0],   # Mid-range forested foothills & stratified Strongwall slate/ochre crags
		[210.0, 320.0, 52.0, 108, 16, 0.42, 117.0], # Distant atmospheric high-altitude Strongwall alpine ridge spine
	]
	for b_spec: Array in bands:
		var r0: float = b_spec[0]; var r1: float = b_spec[1]; var mh: float = b_spec[2]
		var nu: int = b_spec[3];   var nv: int = b_spec[4]
		var haze_k: float = b_spec[5]; var soff: float = b_spec[6]
		var grid_p: Array = []
		var grid_c: Array = []
		var grid_uv: Array = []
		for iu in range(nu + 1):
			var u := float(iu) / float(nu)
			# Strictly along South / SE / SW horizon (never wrapping north behind Gate 01 or Palace 02!)
			var ang := lerpf(0.08, PI - 0.08, u)
			var row_p: Array = []
			var row_c: Array = []
			var row_uv: Array = []
			for iv in range(nv + 1):
				var v := float(iv) / float(nv)
				var rad := lerpf(r0, r1, v)
				var wx := cos(ang) * rad
				var wz := sin(ang) * rad
				var env_v := pow(sin(clampf(v, 0.0, 1.0) * PI), 1.35)
				var env_u := smoothstep(0.0, 0.09, u) * smoothstep(1.0, 0.91, u)
				# True ridged multifractal peak shaping (1 - |fbm|) -> organic serrated alpine peaks & passes!
				var r_raw := 1.0 - absf(fn_ridge.get_noise_2d(wx + soff, wz - soff))
				var r_sub := 1.0 - absf(fn_detail.get_noise_2d(wx * 1.15 - soff, wz * 1.15 + soff))
				var f_var := (fn_detail.get_noise_2d(wx * 0.55 + soff * 0.5, wz * 0.55) + 1.0) * 0.5
				var crest := pow(clampf(r_raw * 0.72 + r_sub * 0.28, 0.0, 1.0), 1.65)
				var h := -1.2 + env_v * env_u * mh * (0.24 + 1.12 * crest)
				if iv == 0 or iv == nv:
					h = -1.8
				# Rich deep geological strata & alpine elevation colors (sRGB-accurate!)
				var ht_norm := clampf((h + 1.0) / maxf(mh * 0.95, 1.0), 0.0, 1.0)
				var strata := 0.5 + 0.5 * sin(h * 0.72 + f_var * 3.4)
				var col_foot := Color(0.18, 0.26, 0.16).lerp(Color(0.28, 0.31, 0.19), f_var)
				var col_rock := Color(0.26, 0.29, 0.33).lerp(Color(0.45, 0.38, 0.30), strata)
				var col_high := Color(0.40, 0.43, 0.48).lerp(Color(0.76, 0.80, 0.85), smoothstep(0.76, 0.96, ht_norm + r_sub * 0.10))
				var col := col_foot.lerp(col_rock, smoothstep(0.14, 0.42, ht_norm))
				col = col.lerp(col_high, smoothstep(0.62, 0.92, ht_norm))
				# Atmospheric aerial perspective blend into Krator's alpine horizon sky!
				var dist_haze := clampf(haze_k + v * 0.14 - ht_norm * 0.06, 0.12, 0.58)
				col = col.lerp(sky_haze, dist_haze)
				row_p.append(Vector3(wx, h, wz))
				row_c.append(col)
				row_uv.append(Vector2(u * 32.0, v * 6.0))
			grid_p.append(row_p)
			grid_c.append(row_c)
			grid_uv.append(row_uv)

		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for iu in range(nu):
			for iv in range(nv):
				var p0: Vector3 = grid_p[iu][iv]
				var p1: Vector3 = grid_p[iu + 1][iv]
				var p2: Vector3 = grid_p[iu + 1][iv + 1]
				var p3: Vector3 = grid_p[iu][iv + 1]
				var c0: Color = grid_c[iu][iv]
				var c1: Color = grid_c[iu + 1][iv]
				var c2: Color = grid_c[iu + 1][iv + 1]
				var c3: Color = grid_c[iu][iv + 1]
				var uv0: Vector2 = grid_uv[iu][iv]
				var uv1: Vector2 = grid_uv[iu + 1][iv]
				var uv2: Vector2 = grid_uv[iu + 1][iv + 1]
				var uv3: Vector2 = grid_uv[iu][iv + 1]
				st.set_color(c0); st.set_uv(uv0); st.add_vertex(p0)
				st.set_color(c3); st.set_uv(uv3); st.add_vertex(p3)
				st.set_color(c1); st.set_uv(uv1); st.add_vertex(p1)
				st.set_color(c1); st.set_uv(uv1); st.add_vertex(p1)
				st.set_color(c3); st.set_uv(uv3); st.add_vertex(p3)
				st.set_color(c2); st.set_uv(uv2); st.add_vertex(p2)
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.layers = lmask
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.albedo_texture = rock_tex
		mat.roughness = 0.96
		mat.metallic = 0.0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.material_override = mat
		parent.add_child(mi)
