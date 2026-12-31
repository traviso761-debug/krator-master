extends RefCounted
## BESPOKE SCULPTED ARCHITECTURAL, GLAZIER & LITURGICAL PROPS FOR LIGHTWALL TEMPLE (2026-12-30).
## Zero plain boxes where crafted geometry belongs; ZERO English in 3D geometry (pure Krator
## Order-blue enamel & symbolic 8-spoke/timetable textures + KScript plaques).
## Houses faithful sculpted animated rigs for ALL 6 Glazier Hero Stations, BOTH Trailside
## Setpieces, Potala trapezoid moonglass windows, cusped cedar arches, stepped cholet bands,
## 5-Color Lamp Code lanterns, 8 Wax Count-Lamps, Samovar Tea Hearth, Edge-Runner Pigment Mill,
## Fault-Scarp Heliograph, and the Dark Adit Buried Signal Rail & Rainbow Fire-Opal Pocket!
## INVARIANT: kit.cyl() is ALWAYS vertical Y-axis (horizontal axles/bars use kit.bx or oriented MeshInstance3D).

const KScript := preload("res://krator/kscript_plaques.gd")

static var _plaque_cache := {}


## Procedural Order-Blue Enamel & Gilt Glazier Timetable / Treaty Plaque (0% English — pure 8-spoke wheel & matrix!).
static func glazier_enamel_mat(variant := "timetable") -> StandardMaterial3D:
	if _plaque_cache.has(variant):
		return _plaque_cache[variant] as StandardMaterial3D
	var S := 256
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	var bg := Color(0.11, 0.28, 0.51) if variant != "treaty" else Color(0.16, 0.26, 0.44)
	var gilt := Color(0.91, 0.72, 0.26)
	var opal := Color(0.62, 0.90, 0.88)
	var rose := Color(0.73, 0.24, 0.35)
	var purp := Color(0.35, 0.23, 0.37)
	img.fill(bg)

	# Double gilt border
	for y in S:
		for x in S:
			var edge := mini(mini(x, S - 1 - x), mini(y, S - 1 - y))
			if edge >= 6 and edge <= 13:
				img.set_pixel(x, y, gilt)
			elif edge >= 17 and edge <= 19:
				img.set_pixel(x, y, opal if variant == "timetable" else rose)

	# Upper 8-spoked Tungang lamp-code wheel emblem (centered at S/2, S*0.23)
	var cx := float(S) * 0.5
	var cy := float(S) * 0.23
	var rw := float(S) * 0.115
	for y in range(int(cy - rw - 6), int(cy + rw + 6)):
		for x in range(int(cx - rw - 6), int(cx + rw + 6)):
			if x < 0 or y < 0 or x >= S or y >= S:
				continue
			var dx := float(x) - cx; var dy := float(y) - cy
			var d := sqrt(dx * dx + dy * dy)
			if absf(d - rw) <= 2.6 or d <= 7.0:
				img.set_pixel(x, y, gilt if absf(d - rw) <= 2.6 else opal)
			elif d < rw:
				var a := fposmod(atan2(dy, dx), TAU / 8.0)
				if minf(a, TAU / 8.0 - a) * d <= 1.8:
					img.set_pixel(x, y, gilt)

	# Lower 5x6 symbolic timetable / vein-depth / Fifth-proportion matrix (0% Latin/English!)
	var x0 := 28; var y0 := 102; var cw := 36; var ch := 19; var gap := 4
	for ri in 6:
		for ci in 5:
			var bx := x0 + ci * (cw + gap)
			var by := y0 + ri * (ch + gap)
			for yy in range(by, by + ch):
				for xx in range(bx, bx + cw):
					if xx == bx or xx == bx + cw - 1 or yy == by or yy == by + ch - 1:
						img.set_pixel(xx, yy, gilt)
			# Lamp-code colored dot + 1..3 symbolic length bars
			var dot_c := opal if ((ri + ci) % 3 == 0) else (rose if ((ri + ci) % 3 == 1) else (gilt if variant == "treaty" else purp))
			if variant == "treaty" and ci == 0:
				dot_c = gilt
			for yy in range(by + 5, by + 13):
				for xx in range(bx + 5, bx + 13):
					img.set_pixel(xx, yy, dot_c)
			var n_bars := ((ri * 3 + ci) % 3) + 1
			for bi in n_bars:
				var yb := by + 4 + bi * 5
				for xx in range(bx + 16, bx + cw - 4):
					if yb < by + ch - 1:
						img.set_pixel(xx, yb, gilt)
						if yb + 1 < by + ch - 1:
							img.set_pixel(xx, yb + 1, gilt)

	var tex := ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.roughness = 0.28
	m.metallic = 0.22
	m.emission_enabled = true
	m.emission_texture = tex
	m.emission_energy_multiplier = 0.14 if variant == "timetable" else 0.08
	_plaque_cache[variant] = m
	return m


static func _add_m(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, lmask := 1, cast := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Exact [0..1] UV-mapped Enamel / KScript Plaque using QuadMesh (NEVER cropped by BoxMesh 3x2 atlas!)
## Faces local +Z by default; pass rot = Vector3(0, PI/2, 0) for +X, Vector3(0, -PI/2, 0) for -X, etc.
static func enamel_quad(parent: Node3D, mat: Material, w: float, h: float, pos: Vector3, rot := Vector3.ZERO, lmask := 1, frame_mat: Material = null) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation = rot
	parent.add_child(root)
	if frame_mat != null:
		_add_m(root, _bm(w + 0.12, h + 0.12, 0.045), frame_mat, Vector3(0, 0, -0.025), Vector3.ZERO, lmask, false)
	var qm := QuadMesh.new()
	qm.size = Vector2(w, h)
	_add_m(root, qm, mat, Vector3(0, 0, 0.004), Vector3.ZERO, lmask, false)
	return root


## Sculpted Bioluminescent Emerald-Teal Glow-Cap Mushroom Cluster (for damp Potch Vein Gallery niches!)
static func glowcap_cluster(z: Node3D, pos: Vector3, lmask: int, scale_k := 1.0) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_stalk: Material = mats_ref.call("mat", "lw.linen") as Material
	var m_cap: Material = mats_ref.call("mat", "lw.lamp.glowcap") as Material
	var m_rock: Material = mats_ref.call("mat", "lw.cliff.d") as Material
	var root := Node3D.new()
	root.name = "GlowCapCluster"
	root.position = pos
	z.add_child(root)
	_add_m(root, _bm(0.68 * scale_k, 0.12 * scale_k, 0.48 * scale_k), m_rock, Vector3(0, 0.06 * scale_k, 0), Vector3.ZERO, lmask, false)
	var specs := [
		[Vector3(-0.18, 0.0,  0.04), 0.34, 0.16,  0.14],
		[Vector3( 0.02, 0.0, -0.06), 0.46, 0.22, -0.06],
		[Vector3( 0.20, 0.0,  0.08), 0.28, 0.13, -0.18],
		[Vector3(-0.06, 0.0,  0.14), 0.22, 0.11,  0.10],
		[Vector3( 0.14, 0.0, -0.14), 0.36, 0.15, -0.12],
	]
	for sp: Array in specs:
		var o: Vector3 = (sp[0] as Vector3) * scale_k
		var sh := float(sp[1]) * scale_k
		var cr := float(sp[2]) * scale_k
		var tilt := float(sp[3])
		var st := CylinderMesh.new(); st.top_radius = cr * 0.18; st.bottom_radius = cr * 0.28; st.height = sh; st.radial_segments = 8
		_add_m(root, st, m_stalk, o + Vector3(0, sh * 0.5, 0), Vector3(tilt * 0.5, 0, tilt), lmask, false)
		var cp := SphereMesh.new(); cp.radius = cr; cp.height = cr * 1.15; cp.radial_segments = 10; cp.rings = 5
		_add_m(root, cp, m_cap, o + Vector3(-sin(tilt) * sh * 0.45, sh + cr * 0.18, 0), Vector3(tilt * 0.5, 0, tilt), lmask, false)
	return root


static func _std_mat(col: Color, rough := 0.55, metal := 0.0, emit := Color.BLACK, emit_e := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit_e > 0.01:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	return m


## Unmistakably Battered Tibetan Trapezoid Moonglass Window (11° splayed jambs, flared purple cornice & opalescent pane!).
## Returns the moonglass MeshInstance3D so host can brighten/dim it for Dusk & Shadow-Vote states!
static func trapezoid_moonglass_window(k: RefCounted, z: Node3D, pos: Vector3, w: float, h: float, facing_z := true, lmask := 1, glass_mat: Material = null) -> MeshInstance3D:
	var mats_ref: RefCounted = z.get("mats")
	var gmat: Material = glass_mat if glass_mat != null else (mats_ref.call("mat", "lw.moonglass") as Material)
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_ced: Material = mats_ref.call("mat", "lw.cedar") as Material
	var root := Node3D.new()
	root.position = pos
	if not facing_z:
		root.rotation.y = PI * 0.5
	z.add_child(root)

	var t_d := 0.18
	# Deep projecting dark sill & iconic stepped flared alecap-purple Tibetan eyebrow hood!
	_add_m(root, _bm(w + 0.56, 0.18, t_d + 0.18), m_wal,  Vector3(0, -h * 0.5 - 0.09, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w + 0.22, 0.18, t_d + 0.14), m_wal,  Vector3(0,  h * 0.5 + 0.09, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w + 0.62, 0.22, t_d + 0.28), m_purp, Vector3(0,  h * 0.5 + 0.28, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w + 0.72, 0.08, t_d + 0.34), m_gilt, Vector3(0,  h * 0.5 + 0.42, 0), Vector3.ZERO, lmask, false)
	# Genuinely sloped 11° inward-battered trapezoidal jambs (unmistakable Potala trapezoid silhouette!)
	var splay := 0.175
	for sx: float in [-1.0, 1.0]:
		_add_m(root, _bm(0.28, h + 0.16, t_d + 0.10), m_wal, Vector3(sx * (w * 0.48), 0.0, 0.0), Vector3(0, 0, sx * splay), lmask, false)
		_add_m(root, _bm(0.10, h + 0.12, t_d + 0.16), m_purp,Vector3(sx * (w * 0.56), 0.0, 0.0), Vector3(0, 0, sx * splay), lmask, false)
	# Delicate carved cedar diamond/cross glazing muntins proud of opalescent moonglass
	_add_m(root, _bm(0.07, h - 0.06, 0.10), m_ced, Vector3(0, 0, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w * 0.78, 0.07, 0.10), m_ced, Vector3(0,  h * 0.14, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w * 0.86, 0.07, 0.10), m_ced, Vector3(0, -h * 0.18, 0), Vector3.ZERO, lmask, false)

	var pane := _add_m(root, _bm(w * 0.84, h * 0.94, 0.05), gmat, Vector3.ZERO, Vector3.ZERO, lmask, false)
	return pane


## Stepped-Lozenge Xanadu Cholet Band (Rose / Teal / Saffron alternating relief blocks proud of wall!).
static func cholet_frieze(k: RefCounted, p0: Vector3, p1: Vector3, y_mid: float, out_n: Vector3) -> void:
	var dv := p1 - p0
	var L := Vector2(dv.x, dv.z).length()
	if L < 0.8:
		return
	var steps := maxi(3, int(L / 1.15))
	var along_x := absf(dv.x) >= absf(dv.z)
	var tile_l := (L / float(steps)) - 0.12
	var cols := ["lw.cholet.r", "lw.cholet.t", "lw.cholet.s"]
	# Upper & lower continuous gilt-and-cedar fillets framing the lozenges
	var mid := (p0 + p1) * 0.5 + Vector3(0.0, y_mid, 0.0) + out_n * 0.05
	var fsz := Vector3(L, 0.08, 0.08) if along_x else Vector3(0.08, 0.08, L)
	k.call("bx", "lw.gilt",  mid + Vector3(0.0,  0.32, 0.0), fsz, false)
	k.call("bx", "lw.cedar", mid + Vector3(0.0, -0.32, 0.0), fsz, false)
	for i in steps:
		var t := (float(i) + 0.5) / float(steps)
		var q := p0.lerp(p1, t) + Vector3(0.0, y_mid, 0.0) + out_n * 0.06
		var sz := Vector3(tile_l, 0.44, 0.08) if along_x else Vector3(0.08, 0.44, tile_l)
		k.call("bx", cols[i % 3], q, sz, false)
		var loz_sz := Vector3(tile_l * 0.46, 0.24, 0.06) if along_x else Vector3(0.06, 0.24, tile_l * 0.46)
		k.call("bx", "lw.gilt", q + out_n * 0.04, loz_sz, false)


## 3- and 5-Lobed Cusped Carved Cedar Arch Portal Surround (framed cleanly proud of wall!).
static func cusped_portal(k: RefCounted, pos: Vector3, w: float, h: float, thick: float, facing_z := true) -> void:
	var half_w := w * 0.5
	var d_out := thick + 0.16
	if facing_z:
		for sx: float in [-1.0, 1.0]:
			k.call("bx", "lw.carv.w", Vector3(pos.x + sx * (half_w + 0.16), pos.y + h * 0.50, pos.z), Vector3(0.28, h, d_out), false)
			k.call("bx", "lw.gilt",   Vector3(pos.x + sx * (half_w + 0.16), pos.y + h - 0.14, pos.z), Vector3(0.36, 0.14, d_out + 0.06), false)
			# Cusped corner spandrel lobes
			k.call("bx", "lw.cedar",  Vector3(pos.x + sx * (half_w - 0.20), pos.y + h - 0.22, pos.z), Vector3(0.42, 0.36, d_out - 0.06), false)
			k.call("bx", "lw.cedar",  Vector3(pos.x + sx * (half_w - 0.54), pos.y + h - 0.06, pos.z), Vector3(0.34, 0.20, d_out - 0.06), false)
		k.call("bx", "lw.carv.w", Vector3(pos.x, pos.y + h + 0.18, pos.z), Vector3(w + 0.72, 0.28, d_out + 0.08), false)
		k.call("bx", "lw.gilt",   Vector3(pos.x, pos.y + h + 0.36, pos.z), Vector3(w + 0.84, 0.08, d_out + 0.12), false)
	else:
		for sz: float in [-1.0, 1.0]:
			k.call("bx", "lw.carv.w", Vector3(pos.x, pos.y + h * 0.50, pos.z + sz * (half_w + 0.16)), Vector3(d_out, h, 0.28), false)
			k.call("bx", "lw.gilt",   Vector3(pos.x, pos.y + h - 0.14, pos.z + sz * (half_w + 0.16)), Vector3(d_out + 0.06, 0.14, 0.36), false)
			k.call("bx", "lw.cedar",  Vector3(pos.x, pos.y + h - 0.22, pos.z + sz * (half_w - 0.20)), Vector3(d_out - 0.06, 0.36, 0.42), false)
			k.call("bx", "lw.cedar",  Vector3(pos.x, pos.y + h - 0.06, pos.z + sz * (half_w - 0.54)), Vector3(d_out - 0.06, 0.20, 0.34), false)
		k.call("bx", "lw.carv.w", Vector3(pos.x, pos.y + h + 0.18, pos.z), Vector3(d_out + 0.08, 0.28, w + 0.72), false)
		k.call("bx", "lw.gilt",   Vector3(pos.x, pos.y + h + 0.36, pos.z), Vector3(d_out + 0.12, 0.08, w + 0.84), false)


## Carved Opal-Cliff Acoustic Click-Rib Arch framing subterranean halls & the Count-Wall vault!
static func acoustic_click_rib(k: RefCounted, z_pos: float, x0: float, x1: float, y_floor: float, y_ceil: float, rock_mat := "lw.cliff.d") -> void:
	var h := y_ceil - y_floor
	var span := x1 - x0
	var cx := (x0 + x1) * 0.5
	# Battered side rock ribs + haunch corbels + stepped acoustic ceiling beam + subtle shimmering potch vein line!
	k.call("bx", rock_mat,   Vector3(x0 + 0.42, y_floor + h * 0.50, z_pos), Vector3(0.76, h - 0.08, 0.74), true)
	k.call("bx", rock_mat,   Vector3(x1 - 0.42, y_floor + h * 0.50, z_pos), Vector3(0.76, h - 0.08, 0.74), true)
	k.call("bx", rock_mat,   Vector3(x0 + 1.15, y_ceil - 0.95,      z_pos), Vector3(1.10, 0.92,     0.64), false)
	k.call("bx", rock_mat,   Vector3(x1 - 1.15, y_ceil - 0.95,      z_pos), Vector3(1.10, 0.92,     0.64), false)
	k.call("bx", rock_mat,   Vector3(cx,        y_ceil - 0.38,      z_pos), Vector3(span - 0.9, 0.56, 0.62), false)
	k.call("bx", "lw.opal.seam", Vector3(x0 + 0.82, y_floor + h * 0.44, z_pos), Vector3(0.08, h * 0.48, 0.24), false)
	k.call("bx", "lw.opal.seam", Vector3(x1 - 0.82, y_floor + h * 0.44, z_pos), Vector3(0.08, h * 0.48, 0.24), false)


## Strict 5-Color Lamp Code Hanging/Bracket Lantern (red | green | amber | glowcap | white_hooded).
static func lamp_code_lantern(z: Node3D, pos: Vector3, ceil_y: float, code := "amber") -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))
	var root := Node3D.new()
	root.name = "LampCode_" + code
	root.position = pos
	z.add_child(root)
	var m_key := "lw.lamp.amber"
	match code:
		"red":          m_key = "lw.lamp.red"
		"green":        m_key = "lw.lamp.green"
		"amber":        m_key = "lw.lamp.amber"
		"glowcap":      m_key = "lw.lamp.glowcap"
		"white_hooded": m_key = "lw.lamp.white"
	var m_metal: Material = mats_ref.call("mat", "lw.bronze.d" if code != "red" else "lw.brass") as Material
	var m_glow: Material = mats_ref.call("mat", m_key) as Material
	var rod_h := maxf(0.24, ceil_y - (pos.y + 0.32))
	var add_c := func(mat: Material, off: Vector3, rt: float, rb: float, h: float, segs := 10) -> void:
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = segs
		_add_m(root, cm, mat, off, Vector3.ZERO, lmask, false)
	add_c.call(m_metal, Vector3(0, 0.30 + rod_h * 0.5, 0), 0.022, 0.022, rod_h, 8)
	add_c.call(m_metal, Vector3(0, ceil_y - pos.y - 0.04, 0), 0.11, 0.12, 0.08, 10)
	add_c.call(m_metal, Vector3(0, 0.22, 0), 0.06, 0.22, 0.14, 10)
	add_c.call(m_glow,  Vector3(0, 0.00, 0), 0.13, 0.11, 0.28, 10)
	for ri in 4:
		var ra := float(ri) * TAU * 0.25
		add_c.call(m_metal, Vector3(cos(ra) * 0.15, 0.0, sin(ra) * 0.15), 0.012, 0.012, 0.34, 6)
	add_c.call(m_metal, Vector3(0, -0.18, 0), 0.18, 0.10, 0.06, 10)
	if code == "white_hooded":
		# Distinct directional brass danger hood shielding three sides!
		var bm_h := BoxMesh.new(); bm_h.size = Vector3(0.32, 0.36, 0.18)
		_add_m(root, bm_h, mats_ref.call("mat", "lw.brass") as Material, Vector3(0, 0.0, 0.10), Vector3.ZERO, lmask, false)
	return root


## Highland Cfb Silvery Frost-Willow Shrub/Tree (with silica-dusted foliage!).
static func frost_willow(k: RefCounted, pos: Vector3, scale_k := 1.0) -> void:
	var t_prof: Array[Vector2] = [
		Vector2(0.24 * scale_k, 0.0), Vector2(0.18 * scale_k, 0.45 * scale_k),
		Vector2(0.14 * scale_k, 1.15 * scale_k), Vector2(0.18 * scale_k, 1.65 * scale_k),
	]
	k.call("lathe_at", "lw.bark", Vector2(pos.x, pos.z), t_prof, 10, pos.y)
	k.call("cyl", "lw.bark", pos + Vector3(0, 0.85 * scale_k, 0), 0.15 * scale_k, 1.65 * scale_k, 8, true)
	for d: Array in [
		[Vector3( 0.00, 2.05,  0.00), 1.12, 1.10],
		[Vector3( 0.72, 1.78,  0.34), 0.84, 0.88],
		[Vector3(-0.74, 1.82, -0.28), 0.86, 0.90],
		[Vector3( 0.22, 2.52, -0.18), 0.72, 0.74],
	]:
		var off: Vector3 = (d[0] as Vector3) * scale_k
		var r := float(d[1]) * scale_k; var h := float(d[2]) * scale_k
		var prof: Array[Vector2] = [
			Vector2(r * 0.22, 0.0), Vector2(r * 0.86, h * 0.24), Vector2(r * 1.0, h * 0.52),
			Vector2(r * 0.72, h * 0.82), Vector2(r * 0.14, h),
		]
		k.call("lathe_at", "lw.leaf", Vector2(pos.x + off.x, pos.z + off.z), prof, 10, pos.y + off.y - h * 0.30)


## ==============================================================================
## ALL 6 ANIMATED GLAZIER HERO STATIONS (Faithful to canonical GLB specs!)
## ==============================================================================

## Hero Station #1: lw_stair_foot_fifth_assay_balance_rig (Stair Foot Fifth Assay Balance!)
static func rig_fifth_assay_balance(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_cel: Material = mats_ref.call("mat", "lw.celadon") as Material
	var m_opal: Material = mats_ref.call("mat", "lw.opal.fire") as Material
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_cholet: Material = mats_ref.call("mat", "lw.cholet.r") as Material
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material

	var root := Node3D.new()
	root.name = "HeroRig_FifthAssayBalance"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	# Solid box collider matching base table footprint
	k.call("bx", "lw.stone.d", pos + Vector3(0, 0.08, 0), Vector3(2.40, 0.16, 1.70), true)

	_add_m(root, _bm(1.80, 0.72, 0.90), m_white,  Vector3(0, 0.52, 0), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.90, 0.10, 0.98), m_cholet, Vector3(0, 0.92, 0), Vector3.ZERO, lmask)
	enamel_quad(root, glazier_enamel_mat("treaty"), 0.62, 0.50, Vector3(0, 0.54, 0.47), Vector3.ZERO, lmask, m_gilt)
	# Opal sorting tray on table front
	_add_m(root, _bm(0.38, 0.04, 0.26), m_gilt, Vector3(0, 0.99, 0.26), Vector3.ZERO, lmask, false)
	for ox: float in [-0.11, 0.0, 0.11]:
		var sp := SphereMesh.new(); sp.radius = 0.038; sp.height = 0.055; sp.radial_segments = 10; sp.rings = 5
		_add_m(root, sp, m_opal, Vector3(ox, 1.03, 0.26), Vector3.ZERO, lmask, false)
	# Central balance pillar & outer gilt assay arch
	_add_m(root, _bm(0.12, 0.88, 0.12), m_brass, Vector3(0, 1.38, -0.02), Vector3.ZERO, lmask)
	for sx: float in [-0.82, 0.82]:
		_add_m(root, _bm(0.12, 1.06, 0.12), m_birch, Vector3(sx, 1.48, -0.02), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.78, 0.10, 0.14), m_gilt, Vector3(0, 2.02, -0.02), Vector3.ZERO, lmask)

	# Animated pivoting balance beam + left/right celadon assay pans!
	var beam := Node3D.new(); beam.position = Vector3(0, 1.80, -0.02); root.add_child(beam)
	_add_m(beam, _bm(1.18, 0.055, 0.045), m_gilt, Vector3.ZERO, Vector3.ZERO, lmask)
	var ptr := CylinderMesh.new(); ptr.top_radius = 0.005; ptr.bottom_radius = 0.020; ptr.height = 0.22; ptr.radial_segments = 8
	_add_m(beam, ptr, m_brass, Vector3(0, 0.12, 0), Vector3.ZERO, lmask, false)

	var make_pan := func(x_off: float, is_opal: bool) -> Node3D:
		var pn := Node3D.new(); pn.position = Vector3(x_off, 1.42, -0.02); root.add_child(pn)
		var rod := CylinderMesh.new(); rod.top_radius = 0.014; rod.bottom_radius = 0.014; rod.height = 0.44; rod.radial_segments = 8
		_add_m(pn, rod, m_brass, Vector3(0, 0.16, 0), Vector3.ZERO, lmask, false)
		var dish := CylinderMesh.new(); dish.top_radius = 0.18; dish.bottom_radius = 0.13; dish.height = 0.05; dish.radial_segments = 14
		_add_m(pn, dish, m_cel, Vector3(0, -0.06, 0), Vector3.ZERO, lmask)
		if is_opal:
			var op := SphereMesh.new(); op.radius = 0.072; op.height = 0.10; op.radial_segments = 10; op.rings = 5
			_add_m(pn, op, m_opal, Vector3(0, 0.01, 0), Vector3.ZERO, lmask, false)
		else:
			var wt := CylinderMesh.new(); wt.top_radius = 0.052; wt.bottom_radius = 0.048; wt.height = 0.09; wt.radial_segments = 12
			_add_m(pn, wt, m_gilt, Vector3(0, 0.01, 0), Vector3.ZERO, lmask)
		return pn
	var pan_l: Node3D = make_pan.call(-0.56, true)
	var pan_r: Node3D = make_pan.call( 0.56, false)
	return {"root": root, "beam": beam, "pan_l": pan_l, "pan_r": pan_r}


## Hero Station #2: lw_ledge_spicule_click_wheel_row_rig (Band 1 Eight-Spoked Gilt Click-Wheels!)
static func rig_spicule_click_wheel_row(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material
	var m_opal: Material = mats_ref.call("mat", "lw.opal.seam") as Material
	var m_amber: Material = mats_ref.call("mat", "lw.lamp.amber") as Material
	var m_slur: Material = mats_ref.call("mat", "lw.slurry") as Material

	var root := Node3D.new()
	root.name = "HeroRig_ClickWheelRow"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	k.call("bx", "lw.stone.d", pos + Vector3(0, 0.09, 0), Vector3(3.10, 0.18, 1.30), true)

	_add_m(root, _bm(2.80, 0.62, 0.68), m_white, Vector3(0, 0.49, -0.06), Vector3.ZERO, lmask)
	for sx: float in [-1.26, -0.42, 0.42, 1.26]:
		_add_m(root, _bm(0.16, 1.08, 0.18), m_birch, Vector3(sx, 1.34, -0.06), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.96, 0.24, 0.80), m_purp, Vector3(0, 1.98, -0.06), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.08, 0.09, 0.88), m_gilt, Vector3(0, 2.14, -0.06), Vector3.ZERO, lmask)
	enamel_quad(root, glazier_enamel_mat("timetable"), 0.58, 0.44, Vector3(0, 0.49, 0.30), Vector3.ZERO, lmask, m_gilt)
	# Twin delicate brass-caged amber eaves lanterns (capped top & bottom, warm amber core!)
	for sx_l: float in [-1.36, 1.36]:
		_add_m(root, _bm(0.24, 0.05, 0.06), m_brass, Vector3(sx_l, 1.98, 0.26), Vector3.ZERO, lmask, false)
		var lcap := CylinderMesh.new(); lcap.top_radius = 0.03; lcap.bottom_radius = 0.12; lcap.height = 0.08; lcap.radial_segments = 8
		_add_m(root, lcap, m_brass, Vector3(sx_l, 1.92, 0.30), Vector3.ZERO, lmask, false)
		var lcm := CylinderMesh.new(); lcm.top_radius = 0.08; lcm.bottom_radius = 0.07; lcm.height = 0.20; lcm.radial_segments = 8
		_add_m(root, lcm, m_amber, Vector3(sx_l, 1.78, 0.30), Vector3.ZERO, lmask, false)
		var lbot := CylinderMesh.new(); lbot.top_radius = 0.10; lbot.bottom_radius = 0.04; lbot.height = 0.05; lbot.radial_segments = 8
		_add_m(root, lbot, m_brass, Vector3(sx_l, 1.66, 0.30), Vector3.ZERO, lmask, false)

	var wheels: Array[Node3D] = []
	for wx: float in [-0.84, 0.0, 0.84]:
		var wn := Node3D.new(); wn.position = Vector3(wx, 1.34, -0.06); root.add_child(wn)
		var ax := CylinderMesh.new(); ax.top_radius = 0.032; ax.bottom_radius = 0.032; ax.height = 1.04; ax.radial_segments = 10
		_add_m(wn, ax, m_brass, Vector3.ZERO, Vector3.ZERO, lmask)
		var drm := CylinderMesh.new(); drm.top_radius = 0.24; drm.bottom_radius = 0.24; drm.height = 0.56; drm.radial_segments = 8
		_add_m(wn, drm, m_gilt, Vector3.ZERO, Vector3.ZERO, lmask)
		var bnd := CylinderMesh.new(); bnd.top_radius = 0.256; bnd.bottom_radius = 0.256; bnd.height = 0.16; bnd.radial_segments = 8
		_add_m(wn, bnd, m_opal, Vector3.ZERO, Vector3.ZERO, lmask, false)
		# Eight radial spokes + hanging frost-willow silica spicules!
		for si in 8:
			var a := float(si) * TAU / 8.0
			_add_m(wn, _bm(0.32, 0.025, 0.025), m_gilt, Vector3(cos(a) * 0.22, -0.32, sin(a) * 0.22), Vector3(0, -a, 0), lmask, false)
			var spc := CylinderMesh.new(); spc.top_radius = 0.012; spc.bottom_radius = 0.005; spc.height = 0.18; spc.radial_segments = 6
			_add_m(wn, spc, m_slur, Vector3(cos(a) * 0.34, -0.41, sin(a) * 0.34), Vector3.ZERO, lmask, false)
		wheels.append(wn)
	return {"root": root, "wheels": wheels}


## Hero Station #3: lw_cullet_glassblowing_gloryhole_rig (Cholet-Brick Gloryhole Furnace!)
static func rig_cullet_gloryhole(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_brick: Material = mats_ref.call("mat", "lw.kiln.brick") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material
	var m_mirror: Material = mats_ref.call("mat", "lw.mirror") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_ember := _std_mat(Color(1.0, 0.45, 0.08), 0.30, 0.0, Color(1.0, 0.42, 0.06), 3.6)

	var root := Node3D.new()
	root.name = "HeroRig_CulletGloryhole"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	k.call("bx", "lw.basalt.d", pos + Vector3(0, 0.08, 0), Vector3(3.00, 0.16, 2.40), true)

	# Beehive cholet-whitewashed gloryhole furnace + domed kiln crown + blazing molten throat!
	var base_c := CylinderMesh.new(); base_c.top_radius = 0.78; base_c.bottom_radius = 0.84; base_c.height = 0.96; base_c.radial_segments = 16
	_add_m(root, base_c, m_white, Vector3(-0.44, 0.64, -0.10), Vector3.ZERO, lmask)
	var dome_c := CylinderMesh.new(); dome_c.top_radius = 0.34; dome_c.bottom_radius = 0.78; dome_c.height = 0.86; dome_c.radial_segments = 16
	_add_m(root, dome_c, m_brick, Vector3(-0.44, 1.54, -0.10), Vector3.ZERO, lmask)
	var flue_c := CylinderMesh.new(); flue_c.top_radius = 0.28; flue_c.bottom_radius = 0.32; flue_c.height = 1.60; flue_c.radial_segments = 14
	_add_m(root, flue_c, m_white, Vector3(-0.44, 2.75, -0.10), Vector3.ZERO, lmask)
	# Gilt furnace throat collar + glowing molten glass interior
	var throat := CylinderMesh.new(); throat.top_radius = 0.32; throat.bottom_radius = 0.32; throat.height = 0.14; throat.radial_segments = 14
	_add_m(root, throat, m_gilt, Vector3(-0.44, 1.12, 0.68), Vector3(PI * 0.5, 0, 0), lmask)
	var core := CylinderMesh.new(); core.top_radius = 0.24; core.bottom_radius = 0.24; core.height = 0.10; core.radial_segments = 14
	_add_m(root, core, m_ember, Vector3(-0.44, 1.12, 0.72), Vector3(PI * 0.5, 0, 0), lmask, false)

	# Hinged brass gloryhole baffle door (animated!)
	var door := Node3D.new(); door.position = Vector3(-0.08, 1.12, 0.78); root.add_child(door)
	_add_m(door, _bm(0.42, 0.40, 0.04), m_brass, Vector3(-0.22, 0.0, 0.02), Vector3.ZERO, lmask)
	door.rotation.y = 0.72   # Half-ajar showing molten blaze!

	# Steel marvering bench + rotating glassblower pipe with glowing gather!
	_add_m(root, _bm(0.84, 0.78, 1.04), m_birch,  Vector3(0.92, 0.55, 0.16), Vector3.ZERO, lmask)
	_add_m(root, _bm(0.80, 0.06, 0.98), m_mirror, Vector3(0.92, 0.98, 0.16), Vector3.ZERO, lmask)
	var gather := Node3D.new(); gather.position = Vector3(0.18, 1.14, 0.88); root.add_child(gather)
	var pipe := CylinderMesh.new(); pipe.top_radius = 0.018; pipe.bottom_radius = 0.018; pipe.height = 1.45; pipe.radial_segments = 8
	_add_m(gather, pipe, m_brass, Vector3(0.24, 0, 0), Vector3(0, 0, PI * 0.5), lmask)
	var glob := SphereMesh.new(); glob.radius = 0.12; glob.height = 0.24; glob.radial_segments = 10; glob.rings = 5
	_add_m(gather, glob, m_ember, Vector3(-0.48, 0, 0), Vector3.ZERO, lmask, false)

	# Rear bellows + animated pump arm
	_add_m(root, _bm(0.56, 0.34, 0.42), m_wal, Vector3(-0.44, 0.82, -0.92), Vector3.ZERO, lmask)
	var bellows := Node3D.new(); bellows.position = Vector3(-0.44, 1.40, -1.04); root.add_child(bellows)
	_add_m(bellows, _bm(0.08, 0.08, 0.88), m_birch, Vector3(0, 0, -0.28), Vector3.ZERO, lmask)
	return {"root": root, "door": door, "bellows": bellows, "gather": gather, "ember_mat": m_ember}


## Hero Station #4: lw_potch_moonglass_wet_gangsaw_rig (Potch Wet Gang-Saw — Object Met Three Times #1!)
static func rig_potch_wet_gangsaw(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_slur: Material = mats_ref.call("mat", "lw.slurry") as Material
	var m_potch: Material = mats_ref.call("mat", "lw.potch") as Material
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_cop: Material = mats_ref.call("mat", "lw.copper") as Material
	var m_cel: Material = mats_ref.call("mat", "lw.celadon") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material

	var root := Node3D.new()
	root.name = "HeroRig_PotchWetGangsaw"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	k.call("bx", "lw.basalt.d", pos + Vector3(0, 0.08, 0), Vector3(3.10, 0.16, 2.20), true)

	# Opaline wet-slurry trough + clamped raw Band-1 Potch core boulder (Object Met Three Times #1!)
	_add_m(root, _bm(1.86, 0.64, 1.08), m_white, Vector3(-0.22, 0.48, 0), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.68, 0.05, 0.90), m_slur,  Vector3(-0.22, 0.82, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(0.68, 0.34, 0.52), m_potch, Vector3(-0.22, 0.98, 0), Vector3.ZERO, lmask)
	# Twin bronze horizontal slide ways + overhead celadon milky-water drip cistern!
	for sz: float in [-0.48, 0.48]:
		_add_m(root, _bm(1.82, 0.24, 0.12), m_birch, Vector3(-0.22, 0.88, sz), Vector3.ZERO, lmask)
		_add_m(root, _bm(1.78, 0.05, 0.09), m_brass, Vector3(-0.22, 1.03, sz), Vector3.ZERO, lmask)
	for sx: float in [-1.06, 0.62]:
		_add_m(root, _bm(0.12, 0.92, 0.12), m_birch, Vector3(sx, 1.48, -0.48), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.84, 0.12, 0.16), m_birch, Vector3(-0.22, 1.94, -0.48), Vector3.ZERO, lmask)
	var cist := CylinderMesh.new(); cist.top_radius = 0.20; cist.bottom_radius = 0.17; cist.height = 0.34; cist.radial_segments = 14
	_add_m(root, cist, m_cel, Vector3(-0.22, 2.16, -0.48), Vector3.ZERO, lmask)

	# Animated reciprocating copper blade gangsaw carriage!
	var carriage := Node3D.new(); carriage.position = Vector3(-0.22, 1.06, 0); root.add_child(carriage)
	for sz: float in [-0.48, 0.48]:
		_add_m(carriage, _bm(0.96, 0.07, 0.12), m_brass, Vector3(0, 0.04, sz), Vector3.ZERO, lmask)
		_add_m(carriage, _bm(0.10, 0.38, 0.10), m_birch, Vector3(-0.42, 0.24, sz), Vector3.ZERO, lmask)
		_add_m(carriage, _bm(0.10, 0.38, 0.10), m_birch, Vector3( 0.42, 0.24, sz), Vector3.ZERO, lmask)
	for sx: float in [-0.42, 0.42]:
		_add_m(carriage, _bm(0.10, 0.10, 1.06), m_birch, Vector3(sx, 0.42, 0), Vector3.ZERO, lmask)
	for wz: float in [-0.18, -0.09, 0.0, 0.09, 0.18]:
		_add_m(carriage, _bm(0.82, 0.025, 0.014), m_cop, Vector3(0, 0.20, wz), Vector3.ZERO, lmask, false)

	# Animated spoked brass flywheel on right!
	for sx: float in [0.92, 1.38]:
		_add_m(root, _bm(0.12, 1.06, 0.20), m_birch, Vector3(sx, 0.68, 0), Vector3.ZERO, lmask)
	var fw := Node3D.new(); fw.position = Vector3(1.15, 1.04, 0); root.add_child(fw)
	var tm := TorusMesh.new(); tm.inner_radius = 0.28; tm.outer_radius = 0.36; tm.rings = 20
	_add_m(fw, tm, m_gilt, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	for si in 4:
		var a := float(si) * PI * 0.25
		_add_m(fw, _bm(0.05, 0.62, 0.05), m_cop, Vector3.ZERO, Vector3(a, 0, 0), lmask, false)
	return {"root": root, "carriage": carriage, "flywheel": fw, "base_x": -0.22}


## Hero Station #5: lw_crystal_opal_lens_lapidary_rig (0.94x Ergonomic Opal Lens Lapidary!)
static func rig_opal_lens_lapidary(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material
	var m_cholet: Material = mats_ref.call("mat", "lw.cholet.t") as Material
	var m_cop: Material = mats_ref.call("mat", "lw.copper") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_opal: Material = mats_ref.call("mat", "lw.opal.fire") as Material
	var m_moon: Material = mats_ref.call("mat", "lw.moonglass.w") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material

	var root := Node3D.new()
	root.name = "HeroRig_OpalLensLapidary"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	k.call("bx", "lw.basalt.d", pos + Vector3(0, 0.08, 0), Vector3(2.40, 0.16, 1.80), true)

	for sx: float in [-0.82, 0.82]:
		for sz: float in [-0.48, 0.48]:
			_add_m(root, _bm(0.14, 0.72, 0.14), m_birch, Vector3(sx, 0.52, sz), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.82, 0.12, 1.12), m_cholet, Vector3(0, 0.90, 0), Vector3.ZERO, lmask)
	# Copper splash rim + warm AMBER-shaded workshop lamp + 3 glowing fire-opal prisms + wet polishing trough!
	var rim := TorusMesh.new(); rim.inner_radius = 0.32; rim.outer_radius = 0.40; rim.rings = 20
	_add_m(root, rim, m_cop, Vector3(-0.30, 1.00, 0.04), Vector3.ZERO, lmask)
	_add_m(root, _bm(0.10, 0.68, 0.10), m_birch, Vector3(0.62, 1.28, -0.36), Vector3.ZERO, lmask)
	_add_m(root, _bm(0.08, 0.08, 0.24), m_brass, Vector3(0.62, 1.64, -0.28), Vector3.ZERO, lmask)
	var shade := CylinderMesh.new(); shade.top_radius = 0.07; shade.bottom_radius = 0.20; shade.height = 0.14; shade.radial_segments = 12
	_add_m(root, shade, m_cop, Vector3(0.62, 1.60, -0.18), Vector3.ZERO, lmask, false)
	var imp := CylinderMesh.new(); imp.top_radius = 0.08; imp.bottom_radius = 0.09; imp.height = 0.16; imp.radial_segments = 10
	_add_m(root, imp, mats_ref.call("mat", "lw.lamp.amber") as Material, Vector3(0.62, 1.48, -0.18), Vector3.ZERO, lmask, false)
	for px: float in [0.34, 0.52, 0.70]:
		var prm := CylinderMesh.new(); prm.top_radius = 0.045; prm.bottom_radius = 0.055; prm.height = 0.18; prm.radial_segments = 6
		_add_m(root, prm, m_opal, Vector3(px, 1.05, 0.20), Vector3.ZERO, lmask, false)

	# Animated spinning vertical lap wheel + under-bench treadle flywheel!
	var lap := Node3D.new(); lap.position = Vector3(-0.30, 1.04, 0.04); root.add_child(lap)
	var ldisc := CylinderMesh.new(); ldisc.top_radius = 0.28; ldisc.bottom_radius = 0.28; ldisc.height = 0.05; ldisc.radial_segments = 18
	_add_m(lap, ldisc, m_cop, Vector3.ZERO, Vector3.ZERO, lmask)
	var olens := CylinderMesh.new(); olens.top_radius = 0.14; olens.bottom_radius = 0.14; olens.height = 0.03; olens.radial_segments = 14
	_add_m(lap, olens, m_opal, Vector3(0, 0.04, 0), Vector3.ZERO, lmask, false)

	var fw := Node3D.new(); fw.position = Vector3(0.38, 0.52, -0.10); root.add_child(fw)
	var ftm := TorusMesh.new(); ftm.inner_radius = 0.20; ftm.outer_radius = 0.26; ftm.rings = 16
	_add_m(fw, ftm, m_gilt, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	_add_m(fw, _bm(0.05, 0.44, 0.05), m_brass, Vector3.ZERO, Vector3.ZERO, lmask, false)
	return {"root": root, "lap_wheel": lap, "flywheel": fw}


## Hero Station #6: lw_seeing_mirror_silvering_tilt_rig (CROSS-ZONE LINK #3 -> Bounces sunbeam down West Adit!)
static func rig_seeing_mirror_tilt(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_bas: Material = mats_ref.call("mat", "lw.basalt.d") as Material
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material
	var m_mir: Material = mats_ref.call("mat", "lw.mirror") as Material

	var root := Node3D.new()
	root.name = "HeroRig_SeeingMirrorTilt"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	k.call("bx", "lw.basalt.d", pos + Vector3(0, 0.08, 0), Vector3(2.80, 0.16, 2.10), true)

	# Slate tin-mercury amalgam trough + twin battered whitewashed gilt trunnion standards
	_add_m(root, _bm(1.24, 0.28, 0.88), m_bas, Vector3(0, 0.30, 0), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.06, 0.04, 0.70), m_mir, Vector3(0, 0.46, 0), Vector3.ZERO, lmask, false)
	for sx: float in [-0.78, 0.78]:
		_add_m(root, _bm(0.22, 1.38, 0.28), m_white, Vector3(sx, 0.85, 0), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.26, 0.22, 0.24), m_gilt,  Vector3(sx, 1.48, 0), Vector3.ZERO, lmask)
	enamel_quad(root, glazier_enamel_mat("timetable"), 0.46, 0.46, Vector3(-0.78, 0.78, 0.17), Vector3.ZERO, lmask, m_gilt)
	# Vernier worm-gear pedestal
	_add_m(root, _bm(0.20, 1.12, 0.28), m_birch, Vector3(1.18, 0.72, -0.10), Vector3.ZERO, lmask)
	var vern := Node3D.new(); vern.position = Vector3(1.18, 1.24, 0.10); root.add_child(vern)
	var vtm := TorusMesh.new(); vtm.inner_radius = 0.20; vtm.outer_radius = 0.26; vtm.rings = 16
	_add_m(vern, vtm, m_brass, Vector3.ZERO, Vector3(PI * 0.5, 0, 0), lmask)
	_add_m(vern, _bm(0.46, 0.04, 0.04), m_gilt, Vector3.ZERO, Vector3.ZERO, lmask, false)

	# Animated tilting octagonal gilt-framed bright silvered speculum mirror!
	var mpiv := Node3D.new(); mpiv.position = Vector3(0, 1.48, 0); root.add_child(mpiv)
	var frm := CylinderMesh.new(); frm.top_radius = 0.68; frm.bottom_radius = 0.68; frm.height = 0.08; frm.radial_segments = 8
	_add_m(mpiv, frm, m_gilt, Vector3.ZERO, Vector3.ZERO, lmask)
	var disc := CylinderMesh.new(); disc.top_radius = 0.60; disc.bottom_radius = 0.60; disc.height = 0.10; disc.radial_segments = 18
	_add_m(mpiv, disc, m_mir, Vector3.ZERO, Vector3.ZERO, lmask, false)
	mpiv.rotation.x = 0.78
	return {"root": root, "mirror_pivot": mpiv, "vernier": vern}


## ==============================================================================
## TRAILSIDE SETPIECES & BESPOKE LIGHTWALL TEMPLE HERO PROPS
## ==============================================================================

## Trailside Setpiece #1: Laitwal_StairFootFifthTreatyStele (Carved basalt stele, tunnel-ring arch & gilt lotus finial!)
static func setpiece_fifth_treaty_stele(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var m_rail: Material = mats_ref.call("mat", "lw.rail.steel") as Material
	var m_bas: Material = mats_ref.call("mat", "lw.basalt.d") as Material
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brz: Material = mats_ref.call("mat", "lw.bronze") as Material

	var root := Node3D.new(); root.name = "Setpiece_FifthTreatyStele"; root.position = pos; root.rotation.y = yaw; z.add_child(root)
	k.call("bx", "lw.stone.d", pos + Vector3(0, 0.10, 0), Vector3(2.80, 0.20, 1.70), true)
	# Stepped carved basalt & whitewash treaty plinth
	_add_m(root, _bm(2.14, 0.34, 1.24), m_bas,   Vector3(0, 0.36, 0), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.86, 0.16, 0.98), m_white, Vector3(0, 0.60, 0), Vector3.ZERO, lmask)
	# Refined dressed-salvage steel tunnel-ring arch framing the battered basalt stele!
	for sx: float in [-1.06, 1.06]:
		_add_m(root, _bm(0.22, 1.66, 0.26), m_rail, Vector3(sx, 1.24, -0.06), Vector3.ZERO, lmask)
	var arch_t := TorusMesh.new(); arch_t.inner_radius = 0.94; arch_t.outer_radius = 1.14; arch_t.rings = 24
	_add_m(root, arch_t, m_rail, Vector3(0, 2.08, -0.06), Vector3(PI * 0.5, 0, 0), lmask)
	# Tapered dark basalt tablet core + alecap-purple frieze + bronze lotus-spire finial (NO white cup blob!)
	_add_m(root, _bm(1.38, 2.18, 0.38), m_bas,  Vector3(0, 1.74, -0.06), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.54, 0.20, 0.48), m_purp, Vector3(0, 2.86, -0.06), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.66, 0.10, 0.54), m_gilt, Vector3(0, 3.00, -0.06), Vector3.ZERO, lmask)
	var f1 := CylinderMesh.new(); f1.top_radius = 0.08; f1.bottom_radius = 0.22; f1.height = 0.22; f1.radial_segments = 8
	_add_m(root, f1, m_brz, Vector3(0, 3.16, -0.06), Vector3.ZERO, lmask)
	var f2 := CylinderMesh.new(); f2.top_radius = 0.01; f2.bottom_radius = 0.09; f2.height = 0.32; f2.radial_segments = 8
	_add_m(root, f2, m_gilt, Vector3(0, 3.42, -0.06), Vector3.ZERO, lmask)
	enamel_quad(root, glazier_enamel_mat("treaty"), 1.06, 1.44, Vector3(0, 1.76, 0.15), Vector3.ZERO, lmask, m_gilt)


## Trailside Setpiece #2: Laitwal_NeverComingTrainTimetableShrine + Swinging Dressed-Salvage Bronze Station-Bell!
static func setpiece_timetable_shrine(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_cel: Material = mats_ref.call("mat", "lw.celadon") as Material
	var m_cedar: Material = mats_ref.call("mat", "lw.carv.w") as Material
	var m_bronze: Material = mats_ref.call("mat", "lw.bronze") as Material
	var m_brz_d: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_roundels := [
		mats_ref.call("mat", "lw.lamp.green") as Material,
		mats_ref.call("mat", "lw.moonglass.w") as Material,
		mats_ref.call("mat", "lw.lamp.amber") as Material,
	]

	var root := Node3D.new(); root.name = "Setpiece_TimetableShrine"; root.position = pos; z.add_child(root)
	k.call("bx", "lw.stone", pos + Vector3(0, 0.12, 0), Vector3(4.20, 0.24, 1.90), true)

	# Monumental battered Potala altar wall + alecap-purple cornice + matte gilt crown
	_add_m(root, _bm(3.60, 3.20, 0.62), m_white, Vector3(0, 1.84, -0.22), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.86, 0.36, 0.78), m_purp,  Vector3(0, 3.60, -0.22), Vector3.ZERO, lmask)
	_add_m(root, _bm(4.02, 0.12, 0.88), m_gilt,  Vector3(0, 3.83, -0.22), Vector3.ZERO, lmask)
	# Exact 1:1 UV Order-Blue Gilt Symbolic Timetable Tablet + sculpted mechanical flip-slat bars! (0% English!)
	enamel_quad(root, glazier_enamel_mat("timetable"), 2.16, 1.56, Vector3(0, 1.96, 0.12), Vector3.ZERO, lmask, m_gilt)
	for sl_i in 4:
		var sy := 1.44 + float(sl_i) * 0.28
		_add_m(root, _bm(2.14, 0.024, 0.03), m_brz_d, Vector3(0, sy, 0.14), Vector3.ZERO, lmask, false)
	# 3 Glowing Moonglass Signal Roundels WITH sculpted bronze clock hands & meridian markers!
	var hand_angs := [0.65, 2.35, -1.15]
	for ri in 3:
		var rx := -0.92 + float(ri) * 0.92
		var rng := TorusMesh.new(); rng.inner_radius = 0.18; rng.outer_radius = 0.24; rng.rings = 16
		_add_m(root, rng, m_gilt, Vector3(rx, 3.06, 0.12), Vector3(PI * 0.5, 0, 0), lmask)
		var gds := CylinderMesh.new(); gds.top_radius = 0.18; gds.bottom_radius = 0.18; gds.height = 0.06; gds.radial_segments = 16
		_add_m(root, gds, m_roundels[ri], Vector3(rx, 3.06, 0.13), Vector3(PI * 0.5, 0, 0), lmask, false)
		# Bronze dial hands & cardinal tick pins!
		_add_m(root, _bm(0.024, 0.15, 0.02), m_brz_d, Vector3(rx, 3.06, 0.18), Vector3(0, 0, hand_angs[ri]), lmask, false)
		_add_m(root, _bm(0.020, 0.11, 0.02), m_brz_d, Vector3(rx, 3.06, 0.18), Vector3(0, 0, hand_angs[ri] + 1.85), lmask, false)
		for ti in 4:
			var ta := float(ti) * PI * 0.5
			_add_m(root, _bm(0.018, 0.045, 0.02), m_brz_d, Vector3(rx + sin(ta) * 0.15, 3.06 + cos(ta) * 0.15, 0.18), Vector3(0, 0, -ta), lmask, false)

	# Front offering altar ledge with crackle-celadon bowls & flanking devotional click-wheels!
	_add_m(root, _bm(3.00, 0.74, 0.62), m_white, Vector3(0, 0.61, 0.42), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.12, 0.08, 0.70), m_gilt,  Vector3(0, 1.01, 0.42), Vector3.ZERO, lmask)
	for cx: float in [-0.54, 0.0, 0.54]:
		var bwl := CylinderMesh.new(); bwl.top_radius = 0.16; bwl.bottom_radius = 0.11; bwl.height = 0.14; bwl.radial_segments = 14
		_add_m(root, bwl, m_cel, Vector3(cx, 1.12, 0.44), Vector3.ZERO, lmask)
	for sx: float in [-1.36, 1.36]:
		var cw := CylinderMesh.new(); cw.top_radius = 0.18; cw.bottom_radius = 0.18; cw.height = 0.54; cw.radial_segments = 8
		_add_m(root, cw, m_gilt, Vector3(sx, 1.72, 0.24), Vector3.ZERO, lmask)

	# Dressed-Salvage Bronze Railway Station-Bell mounted overhead inside a cusped cedar belfry arch!
	for sx: float in [-0.88, 0.88]:
		_add_m(root, _bm(0.18, 1.48, 0.22), m_cedar, Vector3(sx, 4.58, -0.18), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.16, 0.24, 0.34), m_cedar, Vector3(0, 5.36, -0.18), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.30, 0.08, 0.40), m_gilt,  Vector3(0, 5.52, -0.18), Vector3.ZERO, lmask)
	var bell_piv := Node3D.new(); bell_piv.position = Vector3(0, 5.20, -0.18); root.add_child(bell_piv)
	var bl := CylinderMesh.new(); bl.top_radius = 0.14; bl.bottom_radius = 0.34; bl.height = 0.48; bl.radial_segments = 16
	_add_m(bell_piv, bl, m_bronze, Vector3(0, -0.34, 0), Vector3.ZERO, lmask)
	var clp := SphereMesh.new(); clp.radius = 0.07; clp.height = 0.14; clp.radial_segments = 8; clp.rings = 4
	_add_m(bell_piv, clp, m_gilt, Vector3(0, -0.60, 0), Vector3.ZERO, lmask, false)
	return {"root": root, "bell": bell_piv}


## Steward's Inlaid Celadon Lectern holding the Closed Codex Book (tilted leather-bound codex w/ brass bosses & ribbon!).
static func steward_book_lectern(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_cel: Material = mats_ref.call("mat", "lw.celadon") as Material
	var m_carv: Material = mats_ref.call("mat", "lw.carv.w") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_parch: Material = mats_ref.call("mat", "lw.parch") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_rug: Material = mats_ref.call("mat", "lw.rug") as Material

	k.call("cyl", "lw.stone.d",  pos + Vector3(0, 0.08, 0), 0.72, 0.16, 8, true)
	k.call("cyl", "lw.celadon",  pos + Vector3(0, 0.62, 0), 0.24, 0.96, 12, true)
	var root := Node3D.new(); root.name = "StewardBookLectern"; root.position = pos; z.add_child(root)
	# Sloped reading desk + embossed hide-bound codex with brass corner bosses, stitched pages & crimson silk ribbon!
	var desk_n := Node3D.new(); desk_n.position = Vector3(0, 1.18, 0); desk_n.rotation.x = 0.34; root.add_child(desk_n)
	_add_m(desk_n, _bm(1.00, 0.10, 0.74), m_carv,  Vector3(0, 0.00, 0), Vector3.ZERO, lmask)
	_add_m(desk_n, _bm(1.04, 0.04, 0.78), m_gilt,  Vector3(0, 0.06, 0), Vector3.ZERO, lmask)
	_add_m(desk_n, _bm(0.68, 0.12, 0.48), m_wal,   Vector3(0, 0.14, 0), Vector3.ZERO, lmask)
	_add_m(desk_n, _bm(0.62, 0.08, 0.44), m_parch, Vector3(0, 0.14, 0.02), Vector3.ZERO, lmask, false)
	_add_m(desk_n, _bm(0.14, 0.11, 0.05), m_brass, Vector3(0, 0.15, 0.25), Vector3.ZERO, lmask, false)
	for sx: float in [-0.28, 0.28]:
		for sz: float in [-0.19, 0.19]:
			_add_m(desk_n, _bm(0.08, 0.14, 0.08), m_gilt, Vector3(sx, 0.15, sz), Vector3.ZERO, lmask, false)
	_add_m(desk_n, _bm(0.06, 0.02, 0.42), m_rug, Vector3(0.14, 0.10, 0.32), Vector3(0.55, 0, 0), lmask, false)
	return root


## Eight Low Hammered-Bronze Reflector Wax Count-Lamps aimed dead West (-X) onto the Count Wall!
static func wax_count_lamp_row(k: RefCounted, z: Node3D, x_pos: float, z_coords: Array, y_floor: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_brz: Material = mats_ref.call("mat", "lw.bronze") as Material
	var m_brz_d: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_wax: Material = mats_ref.call("mat", "lw.linen") as Material
	var flame_mat := _std_mat(Color(1.0, 0.86, 0.40), 0.20, 0.0, Color(1.0, 0.68, 0.18), 4.6)
	var flames: Array[Node3D] = []
	var lamps: Array[Node3D] = []
	for zc_v: Variant in z_coords:
		var zc := float(zc_v)
		var ln := Node3D.new(); ln.name = "WaxCountLamp"; ln.position = Vector3(x_pos, y_floor, zc); z.add_child(ln)
		# Fluted low stone pedestal + hammered-bronze boat wax dish + curved gilded parabolic reflector hood!
		k.call("cyl", "lw.basalt.d", Vector3(x_pos, y_floor + 0.07, zc), 0.24, 0.14, 8, false)
		var dish := CylinderMesh.new(); dish.top_radius = 0.22; dish.bottom_radius = 0.15; dish.height = 0.10; dish.radial_segments = 12
		_add_m(ln, dish, m_brz, Vector3(0.0, 0.18, 0.0), Vector3.ZERO, lmask, false)
		# Angled bronze & gilt reflector wing shielding East (+X) and focusing candlelight West (-X)!
		_add_m(ln, _bm(0.06, 0.34, 0.34), m_brz_d, Vector3( 0.16, 0.36, 0.0), Vector3(0, 0, -0.22), lmask, false)
		_add_m(ln, _bm(0.03, 0.30, 0.28), m_gilt,  Vector3( 0.13, 0.36, 0.0), Vector3(0, 0, -0.22), lmask, false)
		_add_m(ln, _bm(0.24, 0.04, 0.34), m_brz,   Vector3( 0.06, 0.54, 0.0), Vector3(0, 0,  0.18), lmask, false)
		var wcm := CylinderMesh.new(); wcm.top_radius = 0.062; wcm.bottom_radius = 0.072; wcm.height = 0.22; wcm.radial_segments = 10
		_add_m(ln, wcm, m_wax, Vector3(-0.04, 0.31, 0.0), Vector3.ZERO, lmask, false)
		var fcm := CylinderMesh.new(); fcm.top_radius = 0.010; fcm.bottom_radius = 0.056; fcm.height = 0.22; fcm.radial_segments = 8
		var fmi := _add_m(ln, fcm, flame_mat, Vector3(-0.04, 0.51, 0.0), Vector3.ZERO, lmask, false)
		flames.append(fmi)
		lamps.append(ln)
	return {"flames": flames, "lamps": lamps, "flame_mat": flame_mat}


## Steaming Xanadui Brass Samovar, Glowing Charcoal Brazier, Chased Tray & Crackle-Celadon Tea Service!
static func samovar_tea_hearth(k: RefCounted, pos: Vector3) -> void:
	# Low carved cedar tea dais + crimson Xanadui carpet + brass samovar urn over glowing charcoal firebox + teapots & cups!
	k.call("bx", "lw.rug",     pos + Vector3(0, 0.014, 0), Vector3(6.40, 0.020, 6.20), false)
	k.call("bx", "lw.carv.w",  pos + Vector3(0, 0.26, 0),  Vector3(2.40, 0.52, 4.40), true)
	k.call("bx", "lw.bronze.d",pos + Vector3(0, 0.54, 0),  Vector3(2.26, 0.04, 4.24), false)
	# Glowing charcoal brazier hearth bowl beneath Samovar + brass serving tray!
	k.call("cyl", "lw.bronze.d", pos + Vector3(0, 0.59, 0), 0.44, 0.09, 14, false)
	k.call("cyl", "lw.molten",   pos + Vector3(0, 0.65, 0), 0.34, 0.04, 14, false)
	# Lathed brass Samovar urn centered over coals + side brass teapot!
	var sam_prof: Array[Vector2] = [
		Vector2(0.28, 0.00), Vector2(0.18, 0.16), Vector2(0.36, 0.46),
		Vector2(0.38, 0.74), Vector2(0.22, 0.96), Vector2(0.13, 1.12), Vector2(0.20, 1.22),
	]
	k.call("lathe_at", "lw.brass", Vector2(pos.x, pos.z), sam_prof, 16, pos.y + 0.66)
	k.call("cyl", "lw.molten", pos + Vector3(0, 1.86, 0), 0.08, 0.08, 8, false)
	# Chased brass serving teapots + tea-brick caddies + eight crackle-celadon teacups!
	for tz_p: float in [-1.10, 1.10]:
		k.call("cyl", "lw.copper", pos + Vector3(0.0, 0.66, tz_p), 0.14, 0.22, 12, false)
		k.call("cyl", "lw.gilt",   pos + Vector3(0.0, 0.78, tz_p), 0.08, 0.05, 10, false)
	for cz: float in [-1.62, -0.78, 0.78, 1.62]:
		for cx: float in [-0.66, 0.66]:
			k.call("cyl", "lw.celadon", pos + Vector3(cx, 0.62, cz), 0.075, 0.12, 10, false)
	# Plush low bolster seats aligned cleanly with SEATS tea_1..6!
	for bz: float in [-1.80, 0.0, 1.80]:
		k.call("bx", "lw.walnut",   pos + Vector3(-2.40, 0.22, bz), Vector3(0.76, 0.40, 1.24), true)
		k.call("bx", "lw.rug.teal", pos + Vector3(-2.40, 0.46, bz), Vector3(0.72, 0.10, 1.18), false)
		k.call("bx", "lw.walnut",   pos + Vector3( 2.40, 0.22, bz), Vector3(0.76, 0.40, 1.24), true)
		k.call("bx", "lw.rug.teal", pos + Vector3( 2.40, 0.46, bz), Vector3(0.72, 0.10, 1.18), false)


## Edge-Runner Opal-Spoil Pigment Mill (Oidong Register Pigment Vault!)
static func edge_runner_pigment_mill(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_stone: Material = mats_ref.call("mat", "lw.stone") as Material
	var m_cedar: Material = mats_ref.call("mat", "lw.cedar") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material

	# Circular basalt grinding basin filled with luminous Order-Blue mineral slurry!
	k.call("cyl", "lw.basalt",     pos + Vector3(0, 0.34, 0), 1.92, 0.68, 20, true)
	k.call("cyl", "lw.order.blue", pos + Vector3(0, 0.70, 0), 1.62, 0.06, 20, false)
	k.call("cyl", "lw.basalt.d",   pos + Vector3(0, 0.96, 0), 0.36, 0.60, 12, true)

	var arm := Node3D.new(); arm.name = "EdgeRunnerPivot"; arm.position = pos + Vector3(0, 1.26, 0); z.add_child(arm)
	var spnd := CylinderMesh.new(); spnd.top_radius = 0.09; spnd.bottom_radius = 0.10; spnd.height = 1.65; spnd.radial_segments = 10
	_add_m(arm, spnd, m_cedar, Vector3(0, 0.50, 0), Vector3.ZERO, lmask)
	_add_m(arm, _bm(3.10, 0.14, 0.14), m_cedar, Vector3(0.45, 0.0, 0), Vector3.ZERO, lmask)
	# Opposite wooden slurry scraper & iron push-yoke handle!
	_add_m(arm, _bm(0.10, 0.58, 0.38), m_cedar, Vector3(-0.98, -0.26, 0), Vector3(0, 0.35, 0), lmask)
	_add_m(arm, _bm(0.10, 0.42, 0.10), m_iron,  Vector3( 1.92, -0.18, 0), Vector3.ZERO, lmask)
	# Heavy vertical sandstone edge-runner wheel!
	var wheel := Node3D.new(); wheel.position = Vector3(1.06, 0.0, 0); arm.add_child(wheel)
	var wcm := CylinderMesh.new(); wcm.top_radius = 0.58; wcm.bottom_radius = 0.58; wcm.height = 0.34; wcm.radial_segments = 20
	_add_m(wheel, wcm, m_stone, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	var hub := CylinderMesh.new(); hub.top_radius = 0.14; hub.bottom_radius = 0.14; hub.height = 0.40; hub.radial_segments = 12
	_add_m(wheel, hub, m_brass, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	return {"arm": arm, "wheel": wheel}


## Band 2 Fault-Scarp Brass Speculum Heliograph on 3-Legged Tripod w/ Shutter Louver & Sighting Telescope!
static func fault_scarp_heliograph(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_mir: Material = mats_ref.call("mat", "lw.mirror") as Material
	var m_ced: Material = mats_ref.call("mat", "lw.cedar") as Material
	var m_brz: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var flash_mat := _std_mat(Color(0.96, 0.98, 1.0), 0.08, 0.90, Color(0.92, 0.97, 1.0), 0.65)

	k.call("cyl", "lw.stone.d", pos + Vector3(0, 0.16, 0), 0.72, 0.32, 8, true)
	var base := Node3D.new(); base.name = "HeliographRig"; base.position = pos; z.add_child(base)
	# Sculpted three-legged brass-shod surveyor tripod + azimuth ring!
	for li in 3:
		var la := float(li) * TAU / 3.0 + 0.3
		var leg := CylinderMesh.new(); leg.top_radius = 0.042; leg.bottom_radius = 0.030; leg.height = 1.24; leg.radial_segments = 8
		_add_m(base, leg, m_ced, Vector3(cos(la) * 0.24, 0.84, sin(la) * 0.24), Vector3(sin(la) * 0.28, 0, -cos(la) * 0.28), lmask)
	var az := CylinderMesh.new(); az.top_radius = 0.22; az.bottom_radius = 0.24; az.height = 0.14; az.radial_segments = 12
	_add_m(base, az, m_brz, Vector3(0, 1.40, 0), Vector3.ZERO, lmask)

	var piv := Node3D.new(); piv.name = "HeliographPivot"; piv.position = Vector3(0, 1.54, 0); piv.rotation.y = yaw; base.add_child(piv)
	_add_m(piv, _bm(1.16, 0.09, 0.12), m_brass, Vector3.ZERO, Vector3.ZERO, lmask)
	# Twin gleaming speculum mirrors + articulated brass shutter louver slats + brass sighting telescope!
	for sx: float in [-0.46, 0.46]:
		_add_m(piv, _bm(0.06, 0.28, 0.06), m_brass, Vector3(sx, 0.14, 0), Vector3.ZERO, lmask)
		var dsk := CylinderMesh.new(); dsk.top_radius = 0.30; dsk.bottom_radius = 0.30; dsk.height = 0.05; dsk.radial_segments = 18
		_add_m(piv, dsk, m_gilt, Vector3(sx, 0.34, 0), Vector3(PI * 0.5, 0, 0), lmask)
		var gds := CylinderMesh.new(); gds.top_radius = 0.25; gds.bottom_radius = 0.25; gds.height = 0.065; gds.radial_segments = 18
		_add_m(piv, gds, flash_mat if sx > 0.0 else m_mir, Vector3(sx, 0.34, 0), Vector3(PI * 0.5, 0, 0), lmask, false)
	# Brass signaling shutter frame & louvered blades in front of primary mirror
	_add_m(piv, _bm(0.46, 0.42, 0.04), m_brz, Vector3(0.46, 0.34, 0.24), Vector3.ZERO, lmask, false)
	for sl_i in 3:
		_add_m(piv, _bm(0.42, 0.04, 0.06), m_gilt, Vector3(0.46, 0.22 + float(sl_i) * 0.12, 0.26), Vector3(0.45, 0, 0), lmask, false)
	# Central brass sighting telescope tube
	var scp := CylinderMesh.new(); scp.top_radius = 0.045; scp.bottom_radius = 0.058; scp.height = 0.68; scp.radial_segments = 12
	_add_m(piv, scp, m_brass, Vector3(0.0, 0.22, 0.06), Vector3(PI * 0.5, 0, 0), lmask)
	return {"pivot": piv, "flash_mat": flash_mat, "root": base}


## Striped Xanadui Stair Foot Bazaar Stall (with stacked moonglass blanks, celadon wares & hanging brass lanterns!).
static func bazaar_stall(k: RefCounted, pos: Vector3, yaw_90 := false, awning := "lw.awning") -> void:
	var w := 3.40; var d := 1.60
	var sz_c := Vector3(d, 0.92, w) if yaw_90 else Vector3(w, 0.92, d)
	k.call("bx", "lw.walnut", pos + Vector3(0, 0.46, 0), sz_c, true)
	k.call("bx", "lw.gilt",   pos + Vector3(0, 0.94, 0), Vector3(sz_c.x + 0.06, 0.05, sz_c.z + 0.06), false)
	# Four corner cedar posts + striped canvas awning canopy
	for s1: float in [-1.0, 1.0]:
		for s2: float in [-1.0, 1.0]:
			var px := s1 * (d * 0.45 if yaw_90 else w * 0.45)
			var pz := s2 * (w * 0.45 if yaw_90 else d * 0.45)
			k.call("bx", "lw.cedar", pos + Vector3(px, 1.44, pz), Vector3(0.12, 2.86, 0.12), false)
	k.call("bx", awning, pos + Vector3(0, 2.86, 0), Vector3(sz_c.x + 0.46, 0.12, sz_c.z + 0.46), false)
	# Moonglass panes, celadon bottles & amber jars on counter!
	for i in 3:
		var o := -0.95 + float(i) * 0.95
		var gp := pos + (Vector3(0, 1.12, o) if yaw_90 else Vector3(o, 1.12, 0))
		if i == 1:
			k.call("cyl", "lw.celadon", gp + Vector3(0, 0.04, 0), 0.15, 0.34, 10, false)
			k.call("cyl", "lw.brass",   gp + Vector3(0.28, 0.0, 0.12), 0.10, 0.24, 10, false)
		else:
			k.call("bx", "lw.moonglass.w" if i == 0 else "lw.opal.seam", gp, Vector3(0.42, 0.30, 0.18), false)


## Sculpted Opal Goggles & Wet Dust-Mask Safety Pegboard (Unmistakable Round Twin-Lens Brass Goggles & Damp Cloth Masks!).
static func goggles_pegboard(k: RefCounted, z: Node3D, pos: Vector3, lmask := 1, dir_sign := -1.0) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_moon: Material = mats_ref.call("mat", "lw.moonglass.w") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_lin: Material = mats_ref.call("mat", "lw.linen") as Material
	var m_cel: Material = mats_ref.call("mat", "lw.celadon") as Material

	var root := Node3D.new(); root.name = "OpalGogglesPegboard"; root.position = pos; z.add_child(root)
	# Framed birch pegboard + lower timber shelf holding glazed celadon mask-wetting basin!
	_add_m(root, _bm(2.10, 1.36, 0.10), m_birch, Vector3.ZERO, Vector3.ZERO, lmask)
	_add_m(root, _bm(2.22, 0.12, 0.16), m_purp,  Vector3(0,  0.72, 0.02 * dir_sign), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.18, 0.10, 0.38), m_wal,   Vector3(0, -0.72, 0.16 * dir_sign), Vector3.ZERO, lmask)
	var bwl := CylinderMesh.new(); bwl.top_radius = 0.22; bwl.bottom_radius = 0.15; bwl.height = 0.16; bwl.radial_segments = 14
	_add_m(root, bwl, m_cel, Vector3(0.0, -0.59, 0.18 * dir_sign), Vector3.ZERO, lmask)

	# 4 Hanging round twin-lens brass-rimmed Opal Goggles (with leather straps!) + 4 draped damp linen dust-masks!
	for i in 4:
		var u := -0.74 + float(i) * 0.49
		var z_f := 0.08 * dir_sign
		# Peg pin
		var peg := CylinderMesh.new(); peg.top_radius = 0.018; peg.bottom_radius = 0.018; peg.height = 0.12; peg.radial_segments = 8
		_add_m(root, peg, m_wal, Vector3(u, 0.44, z_f), Vector3(PI * 0.5, 0, 0), lmask, false)
		# Leather strap loop + twin round brass goggle eye-cups + opalescent moonglass lenses!
		_add_m(root, _bm(0.18, 0.14, 0.025), m_wal, Vector3(u, 0.34, z_f), Vector3.ZERO, lmask, false)
		for gx: float in [-0.075, 0.075]:
			var rng := TorusMesh.new(); rng.inner_radius = 0.044; rng.outer_radius = 0.068; rng.rings = 14
			_add_m(root, rng, m_brass, Vector3(u + gx, 0.22, z_f + 0.02 * dir_sign), Vector3(PI * 0.5, 0, 0), lmask, false)
			var lns := CylinderMesh.new(); lns.top_radius = 0.048; lns.bottom_radius = 0.048; lns.height = 0.028; lns.radial_segments = 12
			_add_m(root, lns, m_moon,  Vector3(u + gx, 0.22, z_f + 0.025 * dir_sign), Vector3(PI * 0.5, 0, 0), lmask, false)
		# Draped white damp cloth Prism-Lung breathing mask below!
		_add_m(root, peg, m_wal, Vector3(u, -0.06, z_f), Vector3(PI * 0.5, 0, 0), lmask, false)
		_add_m(root, _bm(0.28, 0.32, 0.045), m_lin, Vector3(u, -0.24, z_f + 0.01 * dir_sign), Vector3(0.08 * dir_sign, 0, 0), lmask, false)
		_add_m(root, _bm(0.32, 0.04, 0.03),  m_wal, Vector3(u, -0.14, z_f + 0.02 * dir_sign), Vector3.ZERO, lmask, false)
	return root


## HERO BACKSTAGE REVEAL (P0-5 Redesign): Jagged Dark-Basalt Collapse Fissure, Fiery Multi-Tone Fire-Opal
## Crystal Pocket & Corroded Pre-Cataclysm Riveted Cast-Iron Railway Semaphore Signal Mast!
static func buried_signal_rail_pocket(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_rail: Material = mats_ref.call("mat", "lw.rail.steel") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_cliff: Material = mats_ref.call("mat", "lw.cliff.d") as Material
	var m_bas: Material = mats_ref.call("mat", "lw.basalt.d") as Material
	var m_lacq: Material = mats_ref.call("mat", "lw.lacquer") as Material
	var m_oak: Material = mats_ref.call("mat", "lw.oak") as Material
	# Fiery amber-crimson-iridescent multi-tone Fire-Opal materials (ZERO pale mint paper cups!)
	var opal_mat := _std_mat(Color(1.00, 0.44, 0.14), 0.14, 0.15, Color(1.00, 0.38, 0.08), 2.10)
	var opal_crimson := _std_mat(Color(0.92, 0.18, 0.14), 0.16, 0.12, Color(0.96, 0.22, 0.10), 1.75)
	var opal_teal := _std_mat(Color(0.18, 0.86, 0.78), 0.16, 0.15, Color(0.16, 0.82, 0.72), 1.45)

	var root := Node3D.new(); root.name = "DarkAdit_FireOpalSignalPocket"; root.position = pos; z.add_child(root)
	# Solid physics barrier framing the collapsed rock fissure, talus boulders & semaphore mast (LookAudit insides=0!)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new(); bs.size = Vector3(6.80, 3.10, 2.45)
	cs.shape = bs; cs.position = Vector3(0.0, 1.50, 0.26)
	sb.add_child(cs); root.add_child(sb)

	# 1. JAGGED FRACTURED DARK-BASALT COLLAPSE CRAGS & FLOOR RUBBLE TALUS (NO flat white marble slab!)
	for rk: Array in [
		[Vector3(-2.35, 1.25, -0.10), Vector3(1.55, 2.65, 1.15), Vector3( 0.08,  0.18, -0.14)],
		[Vector3( 2.30, 1.35, -0.08), Vector3(1.65, 2.75, 1.20), Vector3(-0.06, -0.22,  0.12)],
		[Vector3( 0.00, 2.75, -0.06), Vector3(4.60, 0.95, 1.15), Vector3( 0.14,  0.04, -0.04)],
		[Vector3(-1.25, 0.42,  0.42), Vector3(1.45, 0.86, 0.98), Vector3( 0.16,  0.34,  0.18)],
		[Vector3( 1.40, 0.48,  0.48), Vector3(1.52, 0.96, 1.05), Vector3(-0.14, -0.28, -0.16)],
		[Vector3( 0.05, 0.34,  0.22), Vector3(1.30, 0.68, 0.82), Vector3( 0.22,  0.12,  0.08)],
		[Vector3(-2.85, 0.32,  0.76), Vector3(0.92, 0.64, 0.84), Vector3( 0.20,  0.48, -0.24)],
		[Vector3( 2.75, 0.28,  0.82), Vector3(0.86, 0.56, 0.78), Vector3(-0.18, -0.40,  0.22)],
	]:
		_add_m(root, _bm((rk[1] as Vector3).x, (rk[1] as Vector3).y, (rk[1] as Vector3).z), m_cliff if (rk[0] as Vector3).y > 0.6 else m_bas, rk[0] as Vector3, rk[2] as Vector3, lmask)

	# 2. DEEP RECESSED DARK FISSURE & ANGULAR MULTI-FACETED FIERY FIRE-OPAL CRYSTAL SHARDS!
	_add_m(root, _bm(3.40, 2.15, 0.30), m_bas, Vector3(0, 1.38, -0.26), Vector3.ZERO, lmask)
	var shards := [
		[Vector3(-1.08, 1.36, -0.04), 0.14, 0.92, Vector3( 0.32,  0.18,  0.54), opal_mat],
		[Vector3(-0.76, 1.12,  0.06), 0.10, 0.66, Vector3( 0.44, -0.12,  0.34), opal_crimson],
		[Vector3(-0.34, 1.62, -0.02), 0.16, 1.12, Vector3( 0.28,  0.08,  0.16), opal_mat],
		[Vector3( 0.08, 1.24,  0.08), 0.12, 0.84, Vector3( 0.46,  0.10, -0.18), opal_teal],
		[Vector3( 0.52, 1.54,  0.00), 0.15, 0.98, Vector3( 0.30, -0.16, -0.38), opal_crimson],
		[Vector3( 0.94, 1.22,  0.06), 0.13, 0.82, Vector3( 0.36,  0.22, -0.52), opal_mat],
		[Vector3(-0.56, 1.98, -0.08), 0.09, 0.62, Vector3( 0.52,  0.00,  0.28), opal_teal],
		[Vector3( 0.32, 2.02, -0.06), 0.10, 0.64, Vector3( 0.48,  0.00, -0.26), opal_mat],
		[Vector3(-0.12, 0.88,  0.18), 0.08, 0.52, Vector3( 0.62,  0.14,  0.10), opal_crimson],
	]
	for sh: Array in shards:
		# Sharp pointed hexagonal quartz/fire-opal crystal spire (top_radius = 0.015 -> razor-sharp crystal tip!)
		var prm := CylinderMesh.new()
		prm.top_radius = 0.015
		prm.bottom_radius = float(sh[1])
		prm.height = float(sh[2])
		prm.radial_segments = 5
		_add_m(root, prm, sh[4] as Material, sh[0] as Vector3, sh[3] as Vector3, lmask, false)

	# 3. ANCIENT CORRODED PRE-CATACLYSM CAST-IRON RAILWAY SEMAPHORE SIGNAL MAST (ZERO 20th-c traffic light!)
	var mast := Node3D.new(); mast.position = Vector3(0.42, 0.18, 0.46); mast.rotation = Vector3(0.14, -0.24, -0.18); root.add_child(mast)
	# Riveted iron lattice upright + cross-bracing plates + domed cast-iron spire finial
	_add_m(mast, _bm(0.16, 2.48, 0.16), m_iron, Vector3(0, 1.24, 0), Vector3.ZERO, lmask)
	for bi in 4:
		_add_m(mast, _bm(0.24, 0.05, 0.24), m_rail, Vector3(0, 0.46 + float(bi) * 0.52, 0), Vector3.ZERO, lmask)
	var spf := CylinderMesh.new(); spf.top_radius = 0.015; spf.bottom_radius = 0.10; spf.height = 0.34; spf.radial_segments = 8
	_add_m(mast, spf, m_gilt, Vector3(0, 2.64, 0), Vector3.ZERO, lmask)
	# Iconic angled Railway Semaphore Arm Blade (slotted crimson/rusted iron paddle + gilt tip stripe + spectacle ring!)
	var blade_piv := Node3D.new(); blade_piv.position = Vector3(0.0, 2.08, 0.10); blade_piv.rotation.z = -0.44; mast.add_child(blade_piv)
	_add_m(blade_piv, _bm(1.18, 0.20, 0.035), m_lacq, Vector3(-0.56, 0, 0), Vector3.ZERO, lmask)
	_add_m(blade_piv, _bm(0.14, 0.21, 0.042), m_gilt, Vector3(-0.92, 0, 0), Vector3.ZERO, lmask)
	var spec_r := TorusMesh.new(); spec_r.inner_radius = 0.09; spec_r.outer_radius = 0.14; spec_r.rings = 14
	_add_m(blade_piv, spec_r, m_gilt, Vector3(0.18, 0, 0), Vector3(PI * 0.5, 0, 0), lmask)
	var bull := CylinderMesh.new(); bull.top_radius = 0.085; bull.bottom_radius = 0.085; bull.height = 0.06; bull.radial_segments = 12
	_add_m(blade_piv, bull, opal_mat, Vector3(0.18, 0, 0.01), Vector3(PI * 0.5, 0, 0), lmask, false)
	# Single weathered cast-iron hooded signal oil-lamp bracket on mast front
	_add_m(mast, _bm(0.22, 0.24, 0.22), m_iron, Vector3(0.18, 2.08, -0.08), Vector3.ZERO, lmask)

	# 4. HALF-BURIED PRE-CATACLYSM TWIN STEEL RAILS ON TIMBER SLEEPERS VANISHING INTO THE COLLAPSED OPAL FACE!
	for si in 5:
		var sz_t := 0.58 + float(si) * 0.54
		_add_m(root, _bm(1.96, 0.08, 0.18), m_oak, Vector3(0.0, 0.04, sz_t), Vector3(0, 0.04 * (si % 2), 0), lmask, false)
	for rx: float in [-0.72, 0.72]:
		k.call("bx", "lw.rail.steel", pos + Vector3(rx, 0.10, 1.56), Vector3(0.10, 0.11, 2.86), false)
	return {"root": root, "opal_mat": opal_mat}


## Carved Wooden Writing Desk & Archival Chest (shared across Register Room & Bazaar).
static func desk(k: RefCounted, pos: Vector3, w := 2.40, d := 0.96, along_z := false) -> void:
	var sz := Vector3(d, 0.09, w) if along_z else Vector3(w, 0.09, d)
	k.call("bx", "lw.carv.w", pos + Vector3(0, 0.78, 0), sz, true)
	for s1: float in [-1.0, 1.0]:
		for s2: float in [-1.0, 1.0]:
			var lx := s1 * ((d * 0.42) if along_z else (w * 0.44))
			var lz := s2 * ((w * 0.44) if along_z else (d * 0.42))
			k.call("bx", "lw.walnut", pos + Vector3(lx, 0.37, lz), Vector3(0.11, 0.74, 0.11), false)


static func archival_chest(k: RefCounted, pos: Vector3, body_mat := "lw.walnut", trim_mat := "lw.brass") -> void:
	k.call("bx", body_mat, pos + Vector3(0, 0.36, 0), Vector3(1.18, 0.68, 0.72), true)
	k.call("bx", trim_mat, pos + Vector3(0, 0.72, 0), Vector3(1.22, 0.06, 0.76), false)
	for bx: float in [-0.40, 0.40]:
		k.call("bx", trim_mat, pos + Vector3(bx, 0.36, 0.37), Vector3(0.08, 0.64, 0.03), false)


static func _bm(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b
