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
const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")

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


## Sculpted Bioluminescent Emerald-Teal Glow-Cap Mushroom Cluster (restrained translucent gill glow — ZERO blown-out white-cyan blobs!)
static func glowcap_cluster(z: Node3D, pos: Vector3, lmask: int, scale_k := 1.0) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_stalk: Material = mats_ref.call("mat", "lw.bark") as Material
	var m_rock: Material = mats_ref.call("mat", "lw.cliff.d") as Material
	var m_cap: StandardMaterial3D
	if _plaque_cache.has("glowcap_organic"):
		m_cap = _plaque_cache["glowcap_organic"] as StandardMaterial3D
	else:
		m_cap = _std_mat(Color(0.14, 0.44, 0.40), 0.34, 0.04, Color(0.10, 0.62, 0.48), 0.52)
		_plaque_cache["glowcap_organic"] = m_cap
	var m_gill: StandardMaterial3D
	if _plaque_cache.has("glowcap_gill"):
		m_gill = _plaque_cache["glowcap_gill"] as StandardMaterial3D
	else:
		m_gill = _std_mat(Color(0.06, 0.22, 0.20), 0.55, 0.0, Color(0.08, 0.42, 0.36), 0.30)
		_plaque_cache["glowcap_gill"] = m_gill
	var root := Node3D.new()
	root.name = "GlowCapCluster"
	root.position = pos
	z.add_child(root)
	var gsb := StaticBody3D.new(); var gcs := CollisionShape3D.new(); var gbs := BoxShape3D.new()
	gbs.size = Vector3(0.76 * scale_k, 0.72 * scale_k, 0.58 * scale_k)
	gcs.shape = gbs; gcs.position = Vector3(0, 0.36 * scale_k, 0); gsb.add_child(gcs); root.add_child(gsb)
	_add_m(root, _bm(0.68 * scale_k, 0.12 * scale_k, 0.48 * scale_k), m_rock, Vector3(0, 0.06 * scale_k, 0), Vector3.ZERO, lmask, false)
	var specs := [
		[Vector3(-0.18, 0.0,  0.04), 0.34, 0.15,  0.14],
		[Vector3( 0.02, 0.0, -0.06), 0.46, 0.20, -0.06],
		[Vector3( 0.20, 0.0,  0.08), 0.28, 0.12, -0.18],
		[Vector3(-0.06, 0.0,  0.14), 0.22, 0.10,  0.10],
		[Vector3( 0.14, 0.0, -0.14), 0.36, 0.14, -0.12],
	]
	for sp: Array in specs:
		var o: Vector3 = (sp[0] as Vector3) * scale_k
		var sh := float(sp[1]) * scale_k
		var cr := float(sp[2]) * scale_k
		var tilt := float(sp[3])
		var st := CylinderMesh.new(); st.top_radius = cr * 0.16; st.bottom_radius = cr * 0.28; st.height = sh; st.radial_segments = 8
		_add_m(root, st, m_stalk, o + Vector3(0, sh * 0.5, 0), Vector3(tilt * 0.5, 0, tilt), lmask, false)
		var cap_p := o + Vector3(-sin(tilt) * sh * 0.45, sh + cr * 0.12, 0)
		var g_disc := CylinderMesh.new(); g_disc.top_radius = cr * 0.96; g_disc.bottom_radius = cr * 0.72; g_disc.height = cr * 0.16; g_disc.radial_segments = 12
		_add_m(root, g_disc, m_gill, cap_p - Vector3(0, cr * 0.08, 0), Vector3(tilt * 0.5, 0, tilt), lmask, false)
		var cp := CylinderMesh.new(); cp.top_radius = cr * 0.24; cp.bottom_radius = cr * 1.02; cp.height = cr * 0.48; cp.radial_segments = 12
		_add_m(root, cp, m_cap, cap_p + Vector3(0, cr * 0.14, 0), Vector3(tilt * 0.5, 0, tilt), lmask, false)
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


## Procedural Polished Silvered Speculum Mirror Material (cool sky-reflection gradient + crisp diagonal specular gleam!)
static func speculum_mirror_mat() -> StandardMaterial3D:
	if _plaque_cache.has("speculum_mirror"):
		return _plaque_cache["speculum_mirror"] as StandardMaterial3D
	var S := 128
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	for y in S:
		var vy := float(y) / float(S - 1)
		for x in S:
			var vx := float(x) / float(S - 1)
			var dx := vx - 0.5
			var dy := vy - 0.5
			var r := sqrt(dx * dx + dy * dy) * 2.0
			# Cool highland sky-to-horizon reflected gradient + sharp diagonal specular reflection bands!
			var base := Color(0.28, 0.44, 0.58).lerp(Color(0.68, 0.82, 0.92), clampf(1.0 - vy * 0.95, 0.0, 1.0))
			var diag := vx * 0.85 + vy * 0.55
			var band1 := exp(-pow((diag - 0.52) / 0.09, 2.0)) * 0.44
			var band2 := exp(-pow((diag - 0.82) / 0.045, 2.0)) * 0.28
			var bevel := clampf((r - 0.78) / 0.22, 0.0, 1.0)
			var c := Color(
				clampf(base.r + band1 + band2 - bevel * 0.24, 0.0, 1.0),
				clampf(base.g + band1 + band2 - bevel * 0.22, 0.0, 1.0),
				clampf(base.b + band1 + band2 - bevel * 0.16, 0.0, 1.0),
				1.0
			)
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.roughness = 0.08
	m.metallic = 0.35
	m.emission_enabled = true
	m.emission_texture = tex
	m.emission_energy_multiplier = 0.55
	_plaque_cache["speculum_mirror"] = m
	return m


## Sculpted Forged-Bronze Caged Wall / Parapet Lantern (replaces bare glowing cubes in 01, 02, 03, 04!)
static func caged_lantern(z: Node3D, pos: Vector3, lmask: int, glow_key := "lw.lamp.amber", mount_dir := Vector3.ZERO) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_brz: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_glw: Material = mats_ref.call("mat", glow_key) as Material
	var root := Node3D.new(); root.position = pos; z.add_child(root)
	# Wall scroll bracket (if wall-mounted) or stepped plinth foot (if parapet-mounted)
	if mount_dir.length_squared() > 0.01:
		var md := mount_dir.normalized()
		_add_m(root, _bm(0.10, 0.34, 0.10), m_brz, md * 0.24 + Vector3(0, 0.10, 0), Vector3.ZERO, lmask, false)
		_add_m(root, _bm(absf(md.x) * 0.28 + 0.06, 0.06, absf(md.z) * 0.28 + 0.06), m_brz, md * 0.12 + Vector3(0, 0.22, 0), Vector3.ZERO, lmask, false)
	else:
		_add_m(root, _bm(0.26, 0.14, 0.26), m_brz, Vector3(0, -0.22, 0), Vector3.ZERO, lmask, false)
	# Tapered bronze pagoda cap + finial + glowing cylindrical glass core + 4 vertical bronze cage bars + base collar!
	var cap := CylinderMesh.new(); cap.top_radius = 0.05; cap.bottom_radius = 0.19; cap.height = 0.12; cap.radial_segments = 8
	_add_m(root, cap, m_brz, Vector3(0, 0.20, 0), Vector3.ZERO, lmask, false)
	var fin := CylinderMesh.new(); fin.top_radius = 0.012; fin.bottom_radius = 0.04; fin.height = 0.08; fin.radial_segments = 6
	_add_m(root, fin, m_gilt, Vector3(0, 0.29, 0), Vector3.ZERO, lmask, false)
	var glb := CylinderMesh.new(); glb.top_radius = 0.095; glb.bottom_radius = 0.085; glb.height = 0.26; glb.radial_segments = 8
	_add_m(root, glb, m_glw, Vector3(0, 0.02, 0), Vector3.ZERO, lmask, false)
	var bot := CylinderMesh.new(); bot.top_radius = 0.13; bot.bottom_radius = 0.09; bot.height = 0.07; bot.radial_segments = 8
	_add_m(root, bot, m_brz, Vector3(0, -0.13, 0), Vector3.ZERO, lmask, false)
	for ci in 4:
		var ca := float(ci) * TAU * 0.25 + PI * 0.25
		var bar := CylinderMesh.new(); bar.top_radius = 0.012; bar.bottom_radius = 0.012; bar.height = 0.30; bar.radial_segments = 6
		_add_m(root, bar, m_brz, Vector3(cos(ca) * 0.115, 0.02, sin(ca) * 0.115), Vector3.ZERO, lmask, false)
	return root


## Unmistakably Battered Tibetan Trapezoid Moonglass Window (recessed 3D masonry reveal, projecting stone sill, 11° splayed jambs & sky-reflective pane!).
## Returns the moonglass MeshInstance3D so host can brighten/dim it for Dusk & Shadow-Vote states!
static func trapezoid_moonglass_window(k: RefCounted, z: Node3D, pos: Vector3, w: float, h: float, facing_z := true, lmask := 1, glass_mat: Material = null) -> MeshInstance3D:
	var mats_ref: RefCounted = z.get("mats")
	var gmat: Material = glass_mat
	if gmat == null:
		# Glossy sky-reflective leaded pearl-azure daytime moonglass (ZERO flat opaque sticker!)
		if not _plaque_cache.has("lw_day_moonglass"):
			var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
			for py in 64:
				var vy := float(py) / 63.0
				for px in 64:
					var vx := float(px) / 63.0
					var diag := sin((vx * 0.8 + vy * 0.6) * PI)
					var band := smoothstep(0.32, 0.72, diag) * 0.16
					var sky_c := Color(0.32, 0.44, 0.56).lerp(Color(0.62, 0.74, 0.84), clampf(1.0 - vy * 0.65 + band, 0.0, 1.0))
					img.set_pixel(px, py, sky_c)
			var gm := StandardMaterial3D.new()
			gm.albedo_texture = ImageTexture.create_from_image(img)
			gm.roughness = 0.08
			gm.metallic = 0.36
			gm.emission_enabled = true
			gm.emission = Color(0.38, 0.50, 0.62)
			gm.emission_energy_multiplier = 0.36
			_plaque_cache["lw_day_moonglass"] = gm
		gmat = _plaque_cache["lw_day_moonglass"] as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_ced: Material = mats_ref.call("mat", "lw.cedar") as Material
	var m_stone: Material = mats_ref.call("mat", "lw.stone.d") as Material
	var root := Node3D.new()
	root.position = pos
	if not facing_z:
		root.rotation.y = PI * 0.5
	z.add_child(root)

	var t_d := 0.24
	# Deep projecting carved stone sill & apron + dark walnut shadow reveal frame + iconic flared alecap-purple Tibetan eyebrow hood!
	_add_m(root, _bm(w + 0.68, 0.16, t_d + 0.26), m_stone, Vector3(0, -h * 0.5 - 0.11, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w + 0.52, 0.10, t_d + 0.16), m_wal,   Vector3(0, -h * 0.5 - 0.01, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w + 0.28, 0.20, t_d + 0.18), m_wal,   Vector3(0,  h * 0.5 + 0.08, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w + 0.66, 0.24, t_d + 0.32), m_purp,  Vector3(0,  h * 0.5 + 0.28, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w + 0.76, 0.08, t_d + 0.38), m_gilt,  Vector3(0,  h * 0.5 + 0.43, 0), Vector3.ZERO, lmask, false)
	# Genuinely sloped 11° inward-battered deep recessed trapezoidal jambs (26 cm shadow reveal depth!)
	var splay := 0.175
	for sx: float in [-1.0, 1.0]:
		_add_m(root, _bm(0.28, h + 0.18, t_d + 0.18), m_wal,  Vector3(sx * (w * 0.47), 0.0, 0.0), Vector3(0, 0, sx * splay), lmask, false)
		_add_m(root, _bm(0.11, h + 0.14, t_d + 0.24), m_purp, Vector3(sx * (w * 0.56), 0.0, 0.0), Vector3(0, 0, sx * splay), lmask, false)
	# Recessed dark cedar mullions proud of glass plane (3D shadow lines across pane)
	_add_m(root, _bm(0.075, h - 0.06, 0.15), m_ced, Vector3(0, 0, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w * 0.78, 0.075, 0.15), m_ced, Vector3(0,  h * 0.15, 0), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(w * 0.86, 0.075, 0.15), m_ced, Vector3(0, -h * 0.18, 0), Vector3.ZERO, lmask, false)

	var pane := _add_m(root, _bm(w * 0.84, h * 0.94, 0.04), gmat, Vector3.ZERO, Vector3.ZERO, lmask, false)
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


## 3- and 5-Lobed Cusped Carved Cedar Arch Portal Surround (cleanly tucked spandrels — zero bars protruding across curved arches!).
static func cusped_portal(k: RefCounted, pos: Vector3, w: float, h: float, thick: float, facing_z := true) -> void:
	var half_w := w * 0.5
	var d_out := thick + 0.16
	if facing_z:
		for sx: float in [-1.0, 1.0]:
			k.call("bx", "lw.carv.w", Vector3(pos.x + sx * (half_w + 0.16), pos.y + h * 0.50, pos.z), Vector3(0.28, h, d_out), false)
			k.call("bx", "lw.gilt",   Vector3(pos.x + sx * (half_w + 0.16), pos.y + h - 0.14, pos.z), Vector3(0.36, 0.14, d_out + 0.06), false)
			# Compact cusped corner brackets strictly inside outer jamb spandrel (zero bar crossing curved arch!)
			k.call("bx", "lw.cedar",  Vector3(pos.x + sx * (half_w - 0.10), pos.y + h - 0.12, pos.z), Vector3(0.26, 0.24, d_out - 0.06), false)
		k.call("bx", "lw.carv.w", Vector3(pos.x, pos.y + h + 0.18, pos.z), Vector3(w + 0.72, 0.28, d_out + 0.08), false)
		k.call("bx", "lw.gilt",   Vector3(pos.x, pos.y + h + 0.36, pos.z), Vector3(w + 0.84, 0.08, d_out + 0.12), false)
	else:
		for sz: float in [-1.0, 1.0]:
			k.call("bx", "lw.carv.w", Vector3(pos.x, pos.y + h * 0.50, pos.z + sz * (half_w + 0.16)), Vector3(d_out, h, 0.28), false)
			k.call("bx", "lw.gilt",   Vector3(pos.x, pos.y + h - 0.14, pos.z + sz * (half_w + 0.16)), Vector3(d_out + 0.06, 0.14, 0.36), false)
			k.call("bx", "lw.cedar",  Vector3(pos.x, pos.y + h - 0.12, pos.z + sz * (half_w - 0.10)), Vector3(d_out - 0.06, 0.24, 0.26), false)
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


## Highland Cfb Silvery Frost-Willow / Alpine Juniper seated inside a Stepped Carved-Stone Tibetan Lotus Planter (position-seeded gnarled boughs — ZERO uniform toy bonsai!)
static func frost_willow(k: RefCounted, pos: Vector3, scale_k := 1.0, with_planter := true) -> void:
	var y_soil := pos.y
	var seed_v := sin(pos.x * 0.73 + pos.z * 1.17)
	var flip_x := 1.0 if seed_v >= 0.0 else -1.0
	if with_planter:
		var pw := 1.48 * scale_k
		var ph := 0.58 * scale_k
		# Stepped Tibetan carved-stone lotus planter: broad stone footing + purple inlaid frieze + carved stone coping + dark soil & moss rocks!
		k.call("bx", "lw.stone.d", pos + Vector3(0, ph * 0.18, 0), Vector3(pw + 0.20 * scale_k, ph * 0.36, pw + 0.20 * scale_k), true)
		k.call("bx", "lw.stone",   pos + Vector3(0, ph * 0.60, 0), Vector3(pw, ph * 0.52, pw), true)
		k.call("bx", "lw.purple",  pos + Vector3(0, ph * 0.62, 0), Vector3(pw + 0.05 * scale_k, ph * 0.16, pw + 0.05 * scale_k), false)
		k.call("bx", "lw.stone.d", pos + Vector3(0, ph + 0.04 * scale_k, 0), Vector3(pw + 0.18 * scale_k, 0.10 * scale_k, pw + 0.18 * scale_k), false)
		k.call("bx", "lw.scree",   pos + Vector3(0, ph + 0.075 * scale_k, 0), Vector3(pw - 0.18 * scale_k, 0.06 * scale_k, pw - 0.18 * scale_k), false)
		y_soil = pos.y + ph + 0.05 * scale_k
	# Sweeping gnarled alpine juniper trunk & forked limbs with position-varied asymmetry!
	var t_prof: Array[Vector2] = [
		Vector2(0.24 * scale_k, 0.0), Vector2(0.16 * scale_k, 0.48 * scale_k),
		Vector2(0.11 * scale_k, 1.25 * scale_k), Vector2(0.12 * scale_k, 1.92 * scale_k),
	]
	k.call("lathe_at", "lw.bark", Vector2(pos.x, pos.z), t_prof, 8, y_soil)
	k.call("cyl", "lw.bark", Vector3(pos.x, y_soil + 0.92 * scale_k, pos.z), 0.11 * scale_k, 1.82 * scale_k, 8, true)
	k.call("bx", "lw.bark", Vector3(pos.x + flip_x * 0.52 * scale_k, y_soil + 1.54 * scale_k, pos.z + 0.18 * scale_k), Vector3(1.04 * scale_k, 0.09 * scale_k, 0.09 * scale_k), false)
	k.call("bx", "lw.bark", Vector3(pos.x - flip_x * 0.48 * scale_k, y_soil + 1.94 * scale_k, pos.z - 0.16 * scale_k), Vector3(0.94 * scale_k, 0.09 * scale_k, 0.09 * scale_k), false)
	k.call("bx", "lw.bark", Vector3(pos.x + 0.12 * scale_k, y_soil + 2.22 * scale_k, pos.z - 0.36 * scale_k), Vector3(0.09 * scale_k, 0.09 * scale_k, 0.84 * scale_k), false)
	k.call("bx", "lw.bark", Vector3(pos.x - 0.14 * scale_k, y_soil + 1.68 * scale_k, pos.z + 0.34 * scale_k), Vector3(0.08 * scale_k, 0.08 * scale_k, 0.74 * scale_k), false)
	var h_var := 1.0 + 0.14 * seed_v
	var tufts := [
		[Vector3( 0.16 * flip_x, 3.04 * h_var, -0.10), 0.62, 0.44, "lw.leaf"],
		[Vector3(-0.44 * flip_x, 2.66 * h_var,  0.14), 0.72, 0.44, "lw.turf"],
		[Vector3( 0.72 * flip_x, 2.26 * h_var,  0.24), 0.74, 0.40, "lw.leaf"],
		[Vector3(-0.96 * flip_x, 2.04 * h_var, -0.22), 0.64, 0.38, "lw.leaf"],
		[Vector3( 1.06 * flip_x, 1.76 * h_var,  0.30), 0.54, 0.34, "lw.turf"],
		[Vector3( 0.28 * flip_x, 2.34 * h_var, -0.72), 0.60, 0.38, "lw.leaf"],
		[Vector3(-0.34 * flip_x, 1.92 * h_var,  0.66), 0.58, 0.36, "lw.turf"],
		[Vector3(-0.68 * flip_x, 2.74 * h_var, -0.28), 0.52, 0.34, "lw.leaf"],
		[Vector3( 0.48 * flip_x, 2.80 * h_var, -0.22), 0.50, 0.32, "lw.turf"],
		[Vector3(-0.08 * flip_x, 2.36 * h_var,  0.28), 0.62, 0.38, "lw.turf"],
		[Vector3( 0.86 * flip_x, 2.08 * h_var, -0.36), 0.50, 0.32, "lw.leaf"],
		[Vector3(-0.80 * flip_x, 1.78 * h_var,  0.28), 0.52, 0.32, "lw.leaf"],
	]
	for d: Array in tufts:
		var off: Vector3 = (d[0] as Vector3) * scale_k
		var r := float(d[1]) * scale_k; var h := float(d[2]) * scale_k
		var prof: Array[Vector2] = [
			Vector2(r * 0.32, 0.0), Vector2(r * 1.00, h * 0.28), Vector2(r * 0.86, h * 0.62),
			Vector2(r * 0.52, h * 0.88), Vector2(r * 0.12, h),
		]
		k.call("lathe_at", str(d[3]), Vector2(pos.x + off.x, pos.z + off.z), prof, 6, y_soil + off.y - h * 0.36)


## Wall-to-wall load-bearing ceiling beam with stepped stone/timber corbel brackets at BOTH ends (ZERO floating beams!).
static func corbel_beam(k: RefCounted, p0: Vector3, p1: Vector3, y_top: float, bw: float, bh: float, m_beam := "lw.walnut", m_corb := "lw.stone.d", m_trim := "lw.bronze.d") -> void:
	var dv := p1 - p0
	var L := Vector2(dv.x, dv.z).length()
	if L < 0.5:
		return
	var along_x := absf(dv.x) >= absf(dv.z)
	var mid := Vector3((p0.x + p1.x) * 0.5, y_top - bh * 0.5, (p0.z + p1.z) * 0.5)
	var sz := Vector3(L, bh, bw) if along_x else Vector3(bw, bh, L)
	k.call("bx", m_beam, mid, sz, false)
	if m_trim != "":
		var tsz := Vector3(L, 0.06, bw + 0.06) if along_x else Vector3(bw + 0.06, 0.06, L)
		k.call("bx", m_trim, Vector3(mid.x, y_top - bh - 0.03, mid.z), tsz, false)
	# Twin stepped load-bearing corbel brackets anchoring both beam ends cleanly into walls!
	var dir_n := Vector3(dv.x / L, 0.0, dv.z / L)
	for side_i in 2:
		var ep := p0 if side_i == 0 else p1
		var inward := dir_n if side_i == 0 else -dir_n
		var c1_sz := Vector3(0.72, 0.30, bw + 0.14) if along_x else Vector3(bw + 0.14, 0.30, 0.72)
		var c2_sz := Vector3(0.44, 0.42, bw + 0.08) if along_x else Vector3(bw + 0.08, 0.42, 0.44)
		k.call("bx", m_corb, Vector3(ep.x, y_top - bh - 0.21, ep.z) + inward * 0.36, c1_sz, false)
		k.call("bx", m_corb, Vector3(ep.x, y_top - bh - 0.54, ep.z) + inward * 0.22, c2_sz, false)


## Crisp Vertex-Colored Stratified Himalayan Granite & High-Peak Snow Material (organic mottled rock grain — ZERO corduroy stripes!)
static func alpine_strata_mat(tone := 0) -> StandardMaterial3D:
	var key := "alpine_strata_%d" % tone
	if _plaque_cache.has(key):
		return _plaque_cache[key] as StandardMaterial3D
	var S := 128
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	var h2 := func(ix: int, iy: int) -> float:
		var v: float = sin(float(ix) * 127.1 + float(iy) * 311.7) * 43758.5453
		return v - floorf(v)
	var vnoise := func(px: float, py: float, period: int) -> float:
		var fx: float = floorf(px); var fy: float = floorf(py)
		var tx: float = px - fx; var ty: float = py - fy
		tx = tx * tx * (3.0 - 2.0 * tx); ty = ty * ty * (3.0 - 2.0 * ty)
		var ix0 := int(fx) % period; var iy0 := int(fy) % period
		if ix0 < 0: ix0 += period
		if iy0 < 0: iy0 += period
		var ix1 := (ix0 + 1) % period; var iy1 := (iy0 + 1) % period
		var a: float = float(h2.call(ix0, iy0)); var b: float = float(h2.call(ix1, iy0))
		var c: float = float(h2.call(ix0, iy1)); var d: float = float(h2.call(ix1, iy1))
		return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), ty)
	for y in S:
		var vy := float(y) / float(S)
		for x in S:
			var vx := float(x) / float(S)
			var n1: float = float(vnoise.call(vx * 5.0,  vy * 5.0,  5))
			var n2: float = float(vnoise.call(vx * 13.0, vy * 13.0, 13))
			var n3: float = float(vnoise.call(vx * 29.0, vy * 29.0, 29))
			var fbm := n1 * 0.44 + n2 * 0.34 + n3 * 0.22
			var val := clampf(0.76 + fbm * 0.24, 0.72, 1.0)
			img.set_pixel(x, y, Color(val, val, val, 1.0))
	var tex := ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.roughness = 0.94
	m.metallic = 0.0
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if tone == 2:
		m.albedo_color = Color(0.78, 0.86, 0.96)
	elif tone == 1:
		m.albedo_color = Color(0.88, 0.92, 0.96)
	else:
		m.albedo_color = Color(0.96, 0.94, 0.92)
	_plaque_cache[key] = m
	return m


## Craggy Glacial Himalayan Granite Ridge Massif (96x36 alpine ridgeline, steep stratified rock walls, couloir snow streaks — ZERO harsh low-poly faceting!)
static func sculpted_ridge_massif(parent: Node3D, mat: Material, pos: Vector3, span_x: float, height: float, depth_z: float, seed_i: int, lmask: int, rot_y := 0.0, tone := 0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 96
	var nz := 36
	var h_hash := func(ix: int, iz: int) -> float:
		var v: float = sin(float(ix) * 12.9898 + float(iz) * 78.233 + float(seed_i) * 37.719) * 43758.5453
		return v - floorf(v)
	var vnoise := func(px: float, pz: float) -> float:
		var fx: float = floorf(px); var fz: float = floorf(pz)
		var tx: float = px - fx; var tz: float = pz - fz
		tx = tx * tx * (3.0 - 2.0 * tx); tz = tz * tz * (3.0 - 2.0 * tz)
		var ix0 := int(fx); var iz0 := int(fz)
		var a: float = float(h_hash.call(ix0, iz0)); var b: float = float(h_hash.call(ix0 + 1, iz0))
		var c: float = float(h_hash.call(ix0, iz0 + 1)); var d: float = float(h_hash.call(ix0 + 1, iz0 + 1))
		return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)
	var grid: Array = []
	for iz in range(nz + 1):
		var row: Array[Vector3] = []
		var vz := float(iz) / float(nz)
		var z_loc := (vz - 0.5) * depth_z
		var z_env := pow(maxf(0.0, sin(vz * PI)), 0.72)
		for ix in range(nx + 1):
			var vx := float(ix) / float(nx)
			var x_loc := (vx - 0.5) * span_x
			var x_env := pow(maxf(0.0, sin(vx * PI)), 0.44)
			# Sharp serrated Himalayan ridgeline with asymmetric glacial horns & radiating buttress arêtes!
			var spine_z: float = 0.50 + 0.14 * sin(vx * TAU * 1.35 + float(seed_i)) + 0.08 * cos(vx * TAU * 3.1 - float(seed_i))
			var dist_sp: float = absf(vz - spine_z)
			# Triangular knife-edge ridge cross-section (sharp crest, steep concave cirque flanks!)
			var ridge_env: float = pow(maxf(0.0, 1.0 - dist_sp / 0.56), 1.45)
			var p1: float = pow(maxf(0.0, 1.0 - absf(vx - 0.16) / 0.22), 1.35) * (0.66 + 0.18 * float(h_hash.call(1, seed_i)))
			var p2: float = pow(maxf(0.0, 1.0 - absf(vx - 0.38) / 0.26), 1.25) * (0.94 + 0.14 * float(h_hash.call(2, seed_i)))
			var p3: float = pow(maxf(0.0, 1.0 - absf(vx - 0.62) / 0.24), 1.30) * (0.84 + 0.16 * float(h_hash.call(3, seed_i)))
			var p4: float = pow(maxf(0.0, 1.0 - absf(vx - 0.84) / 0.20), 1.35) * (0.58 + 0.18 * float(h_hash.call(4, seed_i)))
			var base_h: float = maxf(maxf(p1, p2), maxf(p3, p4))
			# Sharp ridged multifractal arêtes + steep vertical rock couloirs & jagged spur ribs!
			var r1: float = 1.0 - absf(float(vnoise.call(vx * 7.4 + float(seed_i), vz * 4.8)) * 2.0 - 1.0)
			var r2: float = 1.0 - absf(float(vnoise.call(vx * 15.2, vz * 9.8 + float(seed_i) * 0.7)) * 2.0 - 1.0)
			var r3: float = 1.0 - absf(float(vnoise.call(vx * 29.0 + 3.1, vz * 17.0 + 1.9)) * 2.0 - 1.0)
			var spur_rib: float = pow(1.0 - absf(sin(vx * 26.0 + dist_sp * 6.5 + float(seed_i))), 1.8) * 0.11
			var fbm: float = pow(r1, 2.1) * 0.26 + pow(r2, 2.2) * 0.14 + pow(r3, 2.0) * 0.06 + spur_rib
			var raw_h: float = maxf(0.0, (base_h * 0.78 + fbm) * x_env * maxf(z_env * 0.42, ridge_env))
			var y_loc: float = raw_h * height
			if ix == 0 or ix == nx or iz == 0 or iz == nz:
				y_loc = -height * 0.52
			row.append(Vector3(x_loc, y_loc, z_loc))
		grid.append(row)

	# Compute smooth vertex normals with subtle 16% face-normal blend for crisp alpine faces without harsh low-poly triangles!
	var norms: Array = []
	for iz in range(nz + 1):
		var nrow: Array[Vector3] = []
		for ix in range(nx + 1):
			var ix_l := maxi(0, ix - 1); var ix_r := mini(nx, ix + 1)
			var iz_d := maxi(0, iz - 1); var iz_u := mini(nz, iz + 1)
			var dx_v: Vector3 = (grid[iz][ix_r] as Vector3) - (grid[iz][ix_l] as Vector3)
			var dz_v: Vector3 = (grid[iz_u][ix] as Vector3) - (grid[iz_d][ix] as Vector3)
			var n_v := dz_v.cross(dx_v).normalized()
			if n_v.y < 0.0:
				n_v = -n_v
			nrow.append(n_v)
		norms.append(nrow)

	var c_base := Color(0.11, 0.14, 0.18) if tone == 0 else (Color(0.18, 0.24, 0.32) if tone == 1 else Color(0.32, 0.41, 0.54))
	var c_gran := Color(0.22, 0.24, 0.28) if tone == 0 else (Color(0.28, 0.33, 0.41) if tone == 1 else Color(0.40, 0.48, 0.60))
	var c_ochr := Color(0.36, 0.31, 0.27) if tone == 0 else (Color(0.37, 0.39, 0.44) if tone == 1 else Color(0.48, 0.54, 0.64))
	var c_snow := Color(0.86, 0.91, 0.96) if tone < 2 else Color(0.88, 0.93, 0.98)
	var sun_dir := Vector3(0.68, 0.44, 0.58).normalized()
	st.set_smooth_group(1)
	for iz in nz:
		for ix in nx:
			var tris := [
				[[iz, ix], [iz, ix + 1], [iz + 1, ix + 1]],
				[[iz, ix], [iz + 1, ix + 1], [iz + 1, ix]],
			]
			for tri: Array in tris:
				var va: Vector3 = grid[int(tri[0][0])][int(tri[0][1])]
				var vb: Vector3 = grid[int(tri[1][0])][int(tri[1][1])]
				var vc: Vector3 = grid[int(tri[2][0])][int(tri[2][1])]
				var fnorm := (vc - va).cross(vb - va).normalized()
				if fnorm.y < 0.0:
					fnorm = -fnorm
				for idx: Array in tri:
					var vi: int = int(idx[0]); var vj: int = int(idx[1])
					var v: Vector3 = grid[vi][vj]
					var vn: Vector3 = (norms[vi][vj] as Vector3).lerp(fnorm, 0.16).normalized()
					var slope_up := clampf(vn.y, 0.0, 1.0)
					var sun_dot := clampf(vn.dot(sun_dir) * 0.5 + 0.5, 0.0, 1.0)
					var hn := clampf(v.y / maxf(1.0, height), 0.0, 1.0)
					var strata := 0.5 + 0.5 * sin(v.y * 0.34 + v.x * 0.04 + float(seed_i))
					var rock_c := c_gran.lerp(c_ochr, strata * 0.55)
					var col := c_base.lerp(rock_c, smoothstep(0.05, 0.38, hn))
					# Steep Himalayan granite walls & jagged arêtes stay dramatic dark rock; snow clings ONLY to flatter benches, couloirs & ridge crests!
					var gully_k := 0.5 + 0.5 * sin(v.x * 0.16 + v.z * 0.12 + float(seed_i) * 1.9)
					var snow_thresh := 0.64 - gully_k * 0.12
					var snow_k := smoothstep(0.46, 0.88, hn) * smoothstep(snow_thresh, snow_thresh + 0.20, slope_up)
					col = col.lerp(c_snow, clampf(snow_k * 0.92, 0.0, 0.92))
					# Dramatic alpine side-lighting separating crisp sunlit rock/snow faces from cool slate-blue shadow faces!
					var shade := lerpf(0.50, 1.12, pow(sun_dot, 1.15))
					col = Color(col.r * shade, col.g * shade, col.b * lerpf(shade + 0.07, shade, sun_dot), 1.0)
					st.set_normal(vn)
					st.set_color(col)
					st.set_uv(Vector2(v.x * 0.04, v.y * 0.05 + v.z * 0.03))
					st.add_vertex(v)

	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = alpine_strata_mat(tone)
	mi.position = pos
	mi.rotation.y = rot_y
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Organic Sloped Mountain Cliff Poché Extrusion (replaces rectilinear Tetris cliff blocks in architectural sections 19 & 20!).
## profile_zy: Array of Vector2(z, y_top) ordered from south to north (or west to east when along_x=true), extruded cleanly across [u0, u1].
static func sloped_mountain_poche(z: Node3D, u0: float, u1: float, y_base: float, profile: Array, along_x: bool, lmask: int) -> MeshInstance3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_poche: Material = mats_ref.call("mat", "lw.poche") as Material
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mk_pt := func(u: float, t: float, y: float) -> Vector3:
		return Vector3(t, y, u) if along_x else Vector3(u, y, t)
	var add_quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
		st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)
		st.add_vertex(a); st.add_vertex(c); st.add_vertex(d)
	for i in range(profile.size() - 1):
		var p0: Vector2 = profile[i] as Vector2
		var p1: Vector2 = profile[i + 1] as Vector2
		var t0 := p0.x; var y0 := p0.y
		var t1 := p1.x; var y1 := p1.y
		# Top sloped ridge face, bottom base face, and both extruded end-cap side faces (airtight solid poché!)
		add_quad.call(mk_pt.call(u0, t0, y0), mk_pt.call(u1, t0, y0), mk_pt.call(u1, t1, y1), mk_pt.call(u0, t1, y1))
		add_quad.call(mk_pt.call(u0, t1, y_base), mk_pt.call(u1, t1, y_base), mk_pt.call(u1, t0, y_base), mk_pt.call(u0, t0, y_base))
		add_quad.call(mk_pt.call(u0, t0, y_base), mk_pt.call(u0, t0, y0), mk_pt.call(u0, t1, y1), mk_pt.call(u0, t1, y_base))
		add_quad.call(mk_pt.call(u1, t1, y_base), mk_pt.call(u1, t1, y1), mk_pt.call(u1, t0, y0), mk_pt.call(u1, t0, y_base))
	# Close front & back end walls of the prism
	var pf: Vector2 = profile[0] as Vector2
	var pb: Vector2 = profile[profile.size() - 1] as Vector2
	add_quad.call(mk_pt.call(u0, pf.x, y_base), mk_pt.call(u1, pf.x, y_base), mk_pt.call(u1, pf.x, pf.y), mk_pt.call(u0, pf.x, pf.y))
	add_quad.call(mk_pt.call(u1, pb.x, y_base), mk_pt.call(u0, pb.x, y_base), mk_pt.call(u0, pb.x, pb.y), mk_pt.call(u1, pb.x, pb.y))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m_poche
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(mi)
	return mi


## Continuous 2D Smooth-Sloped Himalayan Mountain Poché Volume (exact organic ridge silhouette in BOTH Section 19 N-S & Section 20 E-W, 0 seams & 0 coplanar faces!)
static func sculpted_mountain_poche(z: Node3D, x0: float, x1: float, z0: float, z1: float, y_base: float, lmask: int, cap_x0 := true, cap_x1 := true, cap_z0 := true, cap_z1 := true) -> MeshInstance3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_poche: Material = mats_ref.call("mat", "lw.poche") as Material
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 16
	var nz := 10
	var eval_y := func(x: float, zz: float) -> float:
		var t_z: float = clampf((-29.80 - zz) / 24.4, 0.0, 1.0)
		var y_sp: float = 14.00 + t_z * 10.60 + sin(t_z * PI) * 0.55
		var dx: float = absf(x) / 37.0
		var x_k: float = clampf(1.0 - pow(dx, 1.55) * 0.72, 0.28, 1.0)
		return maxf(y_base + 0.45, 7.8 + (y_sp - 7.8) * x_k)
	var add_quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
		st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)
		st.add_vertex(a); st.add_vertex(c); st.add_vertex(d)
	for iz in nz:
		var za := lerpf(z0, z1, float(iz) / float(nz))
		var zb := lerpf(z0, z1, float(iz + 1) / float(nz))
		for ix in nx:
			var xa := lerpf(x0, x1, float(ix) / float(nx))
			var xb := lerpf(x0, x1, float(ix + 1) / float(nx))
			var yaa: float = float(eval_y.call(xa, za))
			var yba: float = float(eval_y.call(xb, za))
			var ybb: float = float(eval_y.call(xb, zb))
			var yab: float = float(eval_y.call(xa, zb))
			add_quad.call(Vector3(xa, yaa, za), Vector3(xb, yba, za), Vector3(xb, ybb, zb), Vector3(xa, yab, zb))
	# Bottom face
	add_quad.call(Vector3(x0, y_base, z1), Vector3(x1, y_base, z1), Vector3(x1, y_base, z0), Vector3(x0, y_base, z0))
	# Optional perimeter side walls (omit shared internal boundaries so 0 coplanar pairs & 0 seams!)
	if cap_x0:
		for iz in nz:
			var za := lerpf(z0, z1, float(iz) / float(nz))
			var zb := lerpf(z0, z1, float(iz + 1) / float(nz))
			add_quad.call(Vector3(x0, y_base, za), Vector3(x0, float(eval_y.call(x0, za)), za), Vector3(x0, float(eval_y.call(x0, zb)), zb), Vector3(x0, y_base, zb))
	if cap_x1:
		for iz in nz:
			var za := lerpf(z0, z1, float(iz) / float(nz))
			var zb := lerpf(z0, z1, float(iz + 1) / float(nz))
			add_quad.call(Vector3(x1, y_base, zb), Vector3(x1, float(eval_y.call(x1, zb)), zb), Vector3(x1, float(eval_y.call(x1, za)), za), Vector3(x1, y_base, za))
	if cap_z0:
		for ix in nx:
			var xa := lerpf(x0, x1, float(ix) / float(nx))
			var xb := lerpf(x0, x1, float(ix + 1) / float(nx))
			add_quad.call(Vector3(xb, y_base, z0), Vector3(xb, float(eval_y.call(xb, z0)), z0), Vector3(xa, float(eval_y.call(xa, z0)), z0), Vector3(xa, y_base, z0))
	if cap_z1:
		for ix in nx:
			var xa := lerpf(x0, x1, float(ix) / float(nx))
			var xb := lerpf(x0, x1, float(ix + 1) / float(nx))
			add_quad.call(Vector3(xa, y_base, z1), Vector3(xa, float(eval_y.call(xa, z1)), z1), Vector3(xb, float(eval_y.call(xb, z1)), z1), Vector3(xb, y_base, z1))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m_poche
	mi.layers = lmask
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(mi)
	return mi


## Prominent Front-Facing Five-Color Lamp Code Master Board (Red=home, Green=Line, Amber=work, Glow-Cap=deep, Hooded White=danger!)
static func lamp_code_master_board(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	var m_brz: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_slate: Material = mats_ref.call("mat", "lw.slate") as Material
	var m_rail: Material = mats_ref.call("mat", "lw.rail.steel") as Material
	var root := Node3D.new(); root.name = "LampCodeMasterBoard"; root.position = pos; root.rotation.y = yaw; z.add_child(root)
	# Solid physics barrier matching the dressed-salvage steel frame
	var sb := StaticBody3D.new(); var cs := CollisionShape3D.new(); var bs := BoxShape3D.new()
	bs.size = Vector3(3.10, 2.25, 0.52); cs.shape = bs; cs.position = Vector3(0, 1.12, 0); sb.add_child(cs); root.add_child(sb)
	# Dressed-salvage steel & bronze twin-post frame + slate backing tablet
	_add_m(root, _bm(3.04, 0.24, 0.52), m_slate, Vector3(0, 0.12, 0), Vector3.ZERO, lmask)
	for sx: float in [-1.42, 1.42]:
		_add_m(root, _bm(0.16, 2.18, 0.20), m_rail, Vector3(sx, 1.18, 0), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.22, 0.10, 0.26), m_gilt, Vector3(sx, 2.26, 0), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.06, 0.16, 0.28), m_brz,   Vector3(0, 2.24, 0), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.14, 0.06, 0.34), m_gilt,  Vector3(0, 2.34, 0), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.74, 1.38, 0.10), m_slate, Vector3(0, 1.10, -0.06), Vector3.ZERO, lmask)
	# Five distinct Lamp-Code bays side-by-side (each with glowing glass lantern + brass cage + color-keyed Krator glyph plaque!)
	var codes := [
		["lw.lamp.red",     Color(0.62, 0.16, 0.14), "Red Home Hearth"],
		["lw.lamp.green",   Color(0.14, 0.48, 0.24), "Green Line Way"],
		["lw.lamp.amber",   Color(0.66, 0.38, 0.10), "Amber Work Kiln"],
		["lw.lamp.glowcap", Color(0.12, 0.50, 0.42), "Glowcap Deep Vein"],
		["lw.lamp.white",   Color(0.30, 0.34, 0.40), "White Danger Adit"],
	]
	for ci in 5:
		var cx := -1.04 + float(ci) * 0.52
		var cspec: Array = codes[ci]
		var m_glow: Material = mats_ref.call("mat", str(cspec[0])) as Material
		# Hanging brass bracket & glowing lantern cylinder (large, unmistakably vivid!)
		_add_m(root, _bm(0.05, 0.26, 0.05), m_brass, Vector3(cx, 2.02, 0.08), Vector3.ZERO, lmask, false)
		var cap := CylinderMesh.new(); cap.top_radius = 0.05; cap.bottom_radius = 0.17; cap.height = 0.12; cap.radial_segments = 10
		_add_m(root, cap, m_brz, Vector3(cx, 1.88, 0.08), Vector3.ZERO, lmask, false)
		var glb := CylinderMesh.new(); glb.top_radius = 0.13; glb.bottom_radius = 0.12; glb.height = 0.34; glb.radial_segments = 12
		_add_m(root, glb, m_glow, Vector3(cx, 1.66, 0.08), Vector3.ZERO, lmask, false)
		var bot := CylinderMesh.new(); bot.top_radius = 0.15; bot.bottom_radius = 0.08; bot.height = 0.07; bot.radial_segments = 10
		_add_m(root, bot, m_brz, Vector3(cx, 1.46, 0.08), Vector3.ZERO, lmask, false)
		if ci == 4:
			# Distinct brass directional danger hood on #5 (Hooded White)
			_add_m(root, _bm(0.30, 0.38, 0.10), m_brass, Vector3(cx, 1.66, -0.02), Vector3.ZERO, lmask, false)
		# Engraved Krator KScript glyph tile color-keyed directly below each lantern (0% English!)
		enamel_quad(root, KScript.order_sign_mat(str(cspec[2]), "Lamp %d" % (ci + 1), cspec[1] as Color), 0.42, 0.56, Vector3(cx, 0.90, 0.02), Vector3.ZERO, lmask, m_gilt)
	return root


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
	# Opal sorting tray on table front + graduated brass counterweights, open assay ledger scroll, inkpot & raw potch nuggets!
	_add_m(root, _bm(0.38, 0.04, 0.26), m_gilt, Vector3(0, 0.99, 0.26), Vector3.ZERO, lmask, false)
	for ox: float in [-0.11, 0.0, 0.11]:
		var sp := SphereMesh.new(); sp.radius = 0.038; sp.height = 0.055; sp.radial_segments = 10; sp.rings = 5
		_add_m(root, sp, m_opal, Vector3(ox, 1.03, 0.26), Vector3.ZERO, lmask, false)
	var m_parch_a: Material = mats_ref.call("mat", "lw.parch") as Material
	var m_wal_a: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_potch_a: Material = mats_ref.call("mat", "lw.potch") as Material
	var m_blue_a: Material = mats_ref.call("mat", "lw.order.blue") as Material
	# Left counter: open indigo-ruled treaty assay ledger scroll with walnut rollers & glazed inkpot!
	_add_m(root, _bm(0.34, 0.02, 0.28), m_parch_a, Vector3(-0.58, 0.985, 0.24), Vector3(0, 0.16, 0), lmask, false)
	_add_m(root, _bm(0.035, 0.04, 0.32), m_wal_a,  Vector3(-0.74, 0.995, 0.21), Vector3(0, 0.16, 0), lmask, false)
	_add_m(root, _bm(0.035, 0.04, 0.32), m_wal_a,  Vector3(-0.42, 0.995, 0.27), Vector3(0, 0.16, 0), lmask, false)
	var ink := CylinderMesh.new(); ink.top_radius = 0.038; ink.bottom_radius = 0.046; ink.height = 0.08; ink.radial_segments = 10
	_add_m(root, ink, m_blue_a, Vector3(-0.48, 1.01, -0.24), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(0.16, 0.10, 0.14), m_potch_a, Vector3(-0.68, 1.02, -0.22), Vector3(0.08, 0.42, -0.06), lmask, false)
	# Right counter: stepped graduated brass assay weight set + brass weighing scoop!
	for wi in 4:
		var wr := 0.046 - float(wi) * 0.008
		var wh := 0.095 - float(wi) * 0.016
		var wcm := CylinderMesh.new(); wcm.top_radius = wr * 0.85; wcm.bottom_radius = wr; wcm.height = wh; wcm.radial_segments = 10
		_add_m(root, wcm, m_brass if wi % 2 == 0 else m_gilt, Vector3(0.46 + float(wi) * 0.095, 0.97 + wh * 0.5, 0.24), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(0.24, 0.028, 0.09), m_brass, Vector3(0.56, 0.99, -0.24), Vector3(0, -0.32, 0), lmask, false)
	var beam := Node3D.new(); beam.position = Vector3(0, 1.80, -0.02); root.add_child(beam)
	var pan_l := Node3D.new(); pan_l.position = Vector3(-0.56, 1.42, -0.02); root.add_child(pan_l)
	var pan_r := Node3D.new(); pan_r.position = Vector3( 0.56, 1.42, -0.02); root.add_child(pan_r)
	if KMeshyProps.place(root, "meshy_xanadu_fifth_assay_scale", Vector3(0, 0.97, -0.02), 0.0, 1.05, true, false, lmask) == null:
		# Central balance pillar & outer gilt assay arch
		_add_m(root, _bm(0.12, 0.88, 0.12), m_brass, Vector3(0, 1.38, -0.02), Vector3.ZERO, lmask)
		for sx: float in [-0.82, 0.82]:
			_add_m(root, _bm(0.12, 1.06, 0.12), m_birch, Vector3(sx, 1.48, -0.02), Vector3.ZERO, lmask)
		_add_m(root, _bm(1.78, 0.10, 0.14), m_gilt, Vector3(0, 2.02, -0.02), Vector3.ZERO, lmask)
		# Animated pivoting balance beam + left/right celadon assay pans!
		_add_m(beam, _bm(1.18, 0.055, 0.045), m_gilt, Vector3.ZERO, Vector3.ZERO, lmask)
		var ptr := CylinderMesh.new(); ptr.top_radius = 0.005; ptr.bottom_radius = 0.020; ptr.height = 0.22; ptr.radial_segments = 8
		_add_m(beam, ptr, m_brass, Vector3(0, 0.12, 0), Vector3.ZERO, lmask, false)
		for pi_p in 2:
			var pn := pan_l if pi_p == 0 else pan_r
			var is_opal := (pi_p == 0)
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
	return {"root": root, "beam": beam, "pan_l": pan_l, "pan_r": pan_r}


## Hero Station #2: lw_ledge_spicule_click_wheel_row_rig (Band 1 Eight-Spoked Gilt Ratchet Click-Wheels!)
static func rig_spicule_click_wheel_row(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_blue: Material = mats_ref.call("mat", "lw.order.blue") as Material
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
	for sx: float in [-1.28, -0.43, 0.43, 1.28]:
		_add_m(root, _bm(0.22, 0.14, 0.22), m_iron,  Vector3(sx, 0.84, -0.06), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.15, 1.12, 0.16), m_birch, Vector3(sx, 1.36, -0.06), Vector3.ZERO, lmask)
		# Carved Tibetan bracket capital & twin angled cedar knee-brace corbels supporting the coffered eaves!
		_add_m(root, _bm(0.26, 0.10, 0.26), m_wal,   Vector3(sx, 1.84, -0.06), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.42, 0.08, 0.20), m_gilt,  Vector3(sx, 1.91, -0.06), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.16, 0.09, 0.48), m_wal,   Vector3(sx, 1.89, -0.06), Vector3.ZERO, lmask)
	# Carved walnut click-pawl striker arms anchored down to stone plinth on forged-iron stanchions (ZERO floating pawls in 03!)
	for px_p: float in [-1.18, -0.33, 0.53]:
		_add_m(root, _bm(0.05, 0.24, 0.05), m_iron,  Vector3(px_p, 0.90, 0.10), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.10, 0.04, 0.10), m_iron,  Vector3(px_p, 0.81, 0.10), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.22, 0.06, 0.08), m_wal,   Vector3(px_p + 0.08, 1.00, 0.12), Vector3(0, -0.35, 0), lmask)
		_add_m(root, _bm(0.05, 0.05, 0.05), m_brass, Vector3(px_p + 0.18, 1.00, 0.16), Vector3.ZERO, lmask, false)
	# Coffered underside architrave beams + stepped Tibetan alecap-purple & gilt eaves cornice (matches Shot 17 pavilion joinery!)
	_add_m(root, _bm(2.88, 0.10, 0.72), m_wal,   Vector3(0, 1.94, -0.06), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.04, 0.20, 0.88), m_purp,  Vector3(0, 2.08, -0.06), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.18, 0.07, 0.98), m_gilt,  Vector3(0, 2.21, -0.06), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.58, 0.11, 0.62), m_purp,  Vector3(0, 2.29, -0.06), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.68, 0.05, 0.68), m_brass, Vector3(0, 2.36, -0.06), Vector3.ZERO, lmask)
	enamel_quad(root, glazier_enamel_mat("timetable"), 0.58, 0.44, Vector3(0, 0.49, 0.30), Vector3.ZERO, lmask, m_gilt)
	# Twin forged-iron cantilevered eaves lanterns projecting cleanly OUTWARD clear of all posts & drums (>= 0.28 m clearance!)
	for sx_l: float in [-1.62, 1.62]:
		var sgn := -1.0 if sx_l < 0.0 else 1.0
		_add_m(root, _bm(0.38, 0.045, 0.045), m_iron,  Vector3(sx_l - sgn * 0.16, 2.04, -0.06), Vector3.ZERO, lmask, false)
		_add_m(root, _bm(0.04, 0.22, 0.04),   m_iron,  Vector3(sx_l - sgn * 0.26, 1.93, -0.06), Vector3(0, 0, sgn * 0.65), lmask, false)
		var lcap := CylinderMesh.new(); lcap.top_radius = 0.03; lcap.bottom_radius = 0.11; lcap.height = 0.08; lcap.radial_segments = 8
		_add_m(root, lcap, m_brass, Vector3(sx_l, 1.96, -0.06), Vector3.ZERO, lmask, false)
		var lcm := CylinderMesh.new(); lcm.top_radius = 0.075; lcm.bottom_radius = 0.068; lcm.height = 0.20; lcm.radial_segments = 8
		_add_m(root, lcm, m_amber, Vector3(sx_l, 1.82, -0.06), Vector3.ZERO, lmask, false)
		var lbot := CylinderMesh.new(); lbot.top_radius = 0.095; lbot.bottom_radius = 0.038; lbot.height = 0.05; lbot.radial_segments = 8
		_add_m(root, lbot, m_brass, Vector3(sx_l, 1.70, -0.06), Vector3.ZERO, lmask, false)

	var wheels: Array[Node3D] = []
	for wx: float in [-0.85, 0.0, 0.85]:
		var wn := Node3D.new(); wn.position = Vector3(wx, 1.36, -0.06); root.add_child(wn)
		var ax := CylinderMesh.new(); ax.top_radius = 0.034; ax.bottom_radius = 0.034; ax.height = 1.08; ax.radial_segments = 10
		_add_m(wn, ax, m_brass, Vector3.ZERO, Vector3.ZERO, lmask)
		# Slim engraved drum core with Order-blue enamel collars & wide open 8-spoked gilt brass ratchet wheels top & bottom!
		var drm := CylinderMesh.new(); drm.top_radius = 0.16; drm.bottom_radius = 0.16; drm.height = 0.50; drm.radial_segments = 8
		_add_m(wn, drm, m_gilt, Vector3.ZERO, Vector3.ZERO, lmask)
		for cy_b: float in [-0.18, 0.18]:
			var cb := CylinderMesh.new(); cb.top_radius = 0.175; cb.bottom_radius = 0.175; cb.height = 0.08; cb.radial_segments = 8
			_add_m(wn, cb, m_blue, Vector3(0, cy_b, 0), Vector3.ZERO, lmask, false)
		var bnd := CylinderMesh.new(); bnd.top_radius = 0.180; bnd.bottom_radius = 0.180; bnd.height = 0.12; bnd.radial_segments = 8
		_add_m(wn, bnd, m_opal, Vector3.ZERO, Vector3.ZERO, lmask, false)
		# Unmistakable open 8-spoked gilt brass ratchet wheel rims (bottom & top) + compact attached opal-bead chimes!
		for wy_r: float in [-0.34, 0.30]:
			var rtm := TorusMesh.new(); rtm.inner_radius = 0.28; rtm.outer_radius = 0.33; rtm.rings = 16
			_add_m(wn, rtm, m_gilt, Vector3(0, wy_r, 0), Vector3.ZERO, lmask)
			for si in 8:
				var a := float(si) * TAU / 8.0
				_add_m(wn, _bm(0.32, 0.026, 0.026), m_brass, Vector3(cos(a) * 0.16, wy_r, sin(a) * 0.16), Vector3(0, -a, 0), lmask, false)
				if wy_r < 0.0:
					_add_m(wn, _bm(0.05, 0.03, 0.03), m_gilt, Vector3(cos(a) * 0.34, wy_r, sin(a) * 0.34), Vector3(0, -a, 0), lmask, false)
					var spc := CylinderMesh.new(); spc.top_radius = 0.015; spc.bottom_radius = 0.010; spc.height = 0.07; spc.radial_segments = 6
					_add_m(wn, spc, m_slur if si % 2 == 0 else m_opal, Vector3(cos(a) * 0.31, wy_r - 0.05, sin(a) * 0.31), Vector3.ZERO, lmask, false)
		wheels.append(wn)
	return {"root": root, "wheels": wheels}


## Hero Station #3: lw_cullet_glassblowing_gloryhole_rig (Cholet-Brick Gloryhole Furnace w/ Ducted Flue into Brick Hood!)
static func rig_cullet_gloryhole(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_brick: Material = mats_ref.call("mat", "lw.kiln.brick") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_birch: Material = mats_ref.call("mat", "lw.birch") as Material
	var m_mirror: Material = mats_ref.call("mat", "lw.glass.spec") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_ember := _std_mat(Color(1.0, 0.48, 0.08), 0.25, 0.0, Color(1.0, 0.44, 0.06), 4.6)

	var root := Node3D.new()
	root.name = "HeroRig_CulletGloryhole"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	k.call("bx", "lw.basalt.d", pos + Vector3(0, 0.08, 0), Vector3(3.00, 0.16, 2.40), true)

	# Beehive cholet-whitewashed gloryhole furnace + domed brick crown + riveted iron tension bands + connected brick chimney flue!
	var base_c := CylinderMesh.new(); base_c.top_radius = 0.78; base_c.bottom_radius = 0.86; base_c.height = 0.96; base_c.radial_segments = 16
	_add_m(root, base_c, m_white, Vector3(-0.44, 0.64, -0.10), Vector3.ZERO, lmask)
	for by_h: float in [0.42, 0.88, 1.14]:
		var hoop := CylinderMesh.new(); hoop.top_radius = 0.84; hoop.bottom_radius = 0.84; hoop.height = 0.06; hoop.radial_segments = 16
		_add_m(root, hoop, m_iron, Vector3(-0.44, by_h, -0.10), Vector3.ZERO, lmask)
	var dome_c := CylinderMesh.new(); dome_c.top_radius = 0.36; dome_c.bottom_radius = 0.78; dome_c.height = 0.88; dome_c.radial_segments = 16
	_add_m(root, dome_c, m_brick, Vector3(-0.44, 1.56, -0.10), Vector3.ZERO, lmask)
	# Vertical brick/iron flue rising to y = 4.65 m + horizontal riveted iron breech duct joining squarely into the brick chimney hood (local -Z -> world -X)!
	var flue_c := CylinderMesh.new(); flue_c.top_radius = 0.30; flue_c.bottom_radius = 0.36; flue_c.height = 2.75; flue_c.radial_segments = 14
	_add_m(root, flue_c, m_brick, Vector3(-0.44, 3.32, -0.10), Vector3.ZERO, lmask)
	var flue_cap := CylinderMesh.new(); flue_cap.top_radius = 0.35; flue_cap.bottom_radius = 0.35; flue_cap.height = 0.14; flue_cap.radial_segments = 14
	_add_m(root, flue_cap, m_iron, Vector3(-0.44, 4.68, -0.10), Vector3.ZERO, lmask)
	var duct := CylinderMesh.new(); duct.top_radius = 0.28; duct.bottom_radius = 0.32; duct.height = 3.85; duct.radial_segments = 14
	_add_m(root, duct, m_iron, Vector3(-0.44, 4.55, -1.96), Vector3(PI * 0.5, 0, 0), lmask)
	for dz_c: float in [-0.8, -1.8, -2.8]:
		var dcl := CylinderMesh.new(); dcl.top_radius = 0.34; dcl.bottom_radius = 0.34; dcl.height = 0.08; dcl.radial_segments = 14
		_add_m(root, dcl, m_brass, Vector3(-0.44, 4.55, dz_c), Vector3(PI * 0.5, 0, 0), lmask)
	# Gilt furnace throat collar + glowing molten glass interior
	var throat := CylinderMesh.new(); throat.top_radius = 0.34; throat.bottom_radius = 0.34; throat.height = 0.16; throat.radial_segments = 14
	_add_m(root, throat, m_gilt, Vector3(-0.44, 1.12, 0.68), Vector3(PI * 0.5, 0, 0), lmask)
	var core := CylinderMesh.new(); core.top_radius = 0.26; core.bottom_radius = 0.26; core.height = 0.10; core.radial_segments = 14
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
	# Brass drip-cock valve, forward delivery trough & glistening milky-silica water trickle onto copper saw blades (Shot 12!)
	_add_m(root, _bm(0.06, 0.06, 0.48), m_brass, Vector3(-0.22, 1.98, -0.24), Vector3(0.08, 0, 0), lmask, false)
	var spig := CylinderMesh.new(); spig.top_radius = 0.022; spig.bottom_radius = 0.018; spig.height = 0.10; spig.radial_segments = 8
	_add_m(root, spig, m_brass, Vector3(-0.22, 1.92, -0.02), Vector3.ZERO, lmask, false)
	var m_drip := StandardMaterial3D.new()
	m_drip.albedo_color = Color(0.84, 0.96, 0.99, 0.34)
	m_drip.roughness = 0.03
	m_drip.metallic = 0.22
	m_drip.clearcoat_enabled = true
	m_drip.clearcoat = 1.0
	m_drip.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_drip.emission_enabled = true
	m_drip.emission = Color(0.55, 0.80, 0.88)
	m_drip.emission_energy_multiplier = 0.14
	var stream := CylinderMesh.new(); stream.top_radius = 0.005; stream.bottom_radius = 0.008; stream.height = 0.78; stream.radial_segments = 8
	_add_m(root, stream, m_drip, Vector3(-0.22, 1.50, -0.02), Vector3.ZERO, lmask, false)
	for dr_i in 5:
		var dr_sp := SphereMesh.new(); dr_sp.radius = 0.011 + float(dr_i % 2) * 0.004; dr_sp.height = 0.034; dr_sp.radial_segments = 8; dr_sp.rings = 4
		_add_m(root, dr_sp, m_drip, Vector3(-0.22 + sin(float(dr_i) * 2.1) * 0.010, 1.82 - float(dr_i) * 0.15, -0.02 + cos(float(dr_i) * 1.7) * 0.010), Vector3.ZERO, lmask, false)
	var spl := CylinderMesh.new(); spl.top_radius = 0.18; spl.bottom_radius = 0.24; spl.height = 0.022; spl.radial_segments = 14
	_add_m(root, spl, m_drip, Vector3(-0.22, 1.158, -0.02), Vector3.ZERO, lmask, false)
	var spl_ring := TorusMesh.new(); spl_ring.inner_radius = 0.11; spl_ring.outer_radius = 0.14; spl_ring.rings = 14
	_add_m(root, spl_ring, m_slur, Vector3(-0.22, 1.168, -0.02), Vector3.ZERO, lmask, false)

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
	var m_brz_d: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_mir: Material = speculum_mirror_mat()

	var root := Node3D.new()
	root.name = "HeroRig_SeeingMirrorTilt"
	root.position = pos
	root.rotation.y = yaw
	z.add_child(root)
	var m_st_d: Material = mats_ref.call("mat", "lw.stone.d") as Material
	var m_cop_m: Material = mats_ref.call("mat", "lw.copper") as Material
	var m_cel_m: Material = mats_ref.call("mat", "lw.celadon") as Material
	# Stepped carved-stone curb border framing the dark basalt silvering slab + brass corner plates + copper amalgam drip-gutter + reagent tray (Shot 14!)
	k.call("bx", "lw.stone.d",  pos + Vector3(0, 0.05, 0),    Vector3(3.26, 0.10, 2.40), true)
	k.call("bx", "lw.basalt.d", pos + Vector3(0, 0.105, 0),   Vector3(2.96, 0.15, 2.10), true)
	for cx_p: float in [-1.42, 1.42]:
		for cz_p: float in [-0.98, 0.98]:
			_add_m(root, _bm(0.24, 0.03, 0.24), m_brass, Vector3(cx_p, 0.19, cz_p), Vector3.ZERO, lmask, false)
	# Shallow recessed copper mercury-tin amalgam drip-gutter edging the work slab + side silvering tray with celadon flasks!
	_add_m(root, _bm(2.54, 0.035, 0.07), m_cop_m, Vector3(0.0, 0.19,  0.86), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(2.54, 0.035, 0.07), m_cop_m, Vector3(0.0, 0.19, -0.86), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(0.62, 0.04, 0.44),  m_wal,   Vector3(1.06, 0.20, 0.62), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(0.56, 0.02, 0.38),  m_brass, Vector3(1.06, 0.23, 0.62), Vector3.ZERO, lmask, false)
	for bi_m in 2:
		var bt := CylinderMesh.new(); bt.top_radius = 0.045; bt.bottom_radius = 0.068; bt.height = 0.24 - float(bi_m) * 0.04; bt.radial_segments = 10
		_add_m(root, bt, m_cel_m if bi_m == 0 else m_cop_m, Vector3(0.94 + float(bi_m) * 0.22, 0.35 - float(bi_m) * 0.02, 0.62), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(0.18, 0.03, 0.12), m_st_d, Vector3(-1.12, 0.195, 0.64), Vector3.ZERO, lmask, false)

	# Dressed basalt & riveted-iron tin-mercury amalgam trough + sleek forged dark-bronze & brass optical cradle standards (ZERO blocky white/pastel boxes in Shot 14!)
	_add_m(root, _bm(1.36, 0.28, 0.88), m_bas, Vector3(0, 0.32, 0.04), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.42, 0.05, 0.94), m_brass, Vector3(0, 0.46, 0.04), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.16, 0.04, 0.70), m_mir, Vector3(0, 0.49, 0.04), Vector3.ZERO, lmask, false)
	for sx: float in [-0.88, 0.88]:
		var sgn := -1.0 if sx < 0.0 else 1.0
		# Heavy stepped dark-bronze plinth shoe + twin tapered A-frame cast-iron optical cradle legs + brass collar bands!
		_add_m(root, _bm(0.30, 0.14, 0.64), m_bas,   Vector3(sx, 0.23, 0.24), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.24, 0.06, 0.56), m_brass, Vector3(sx, 0.33, 0.24), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.11, 1.22, 0.13), m_brz_d, Vector3(sx, 0.90, 0.40), Vector3(-0.18, 0, 0), lmask)
		_add_m(root, _bm(0.11, 1.22, 0.13), m_brz_d, Vector3(sx, 0.90, 0.14), Vector3( 0.14, 0, 0), lmask)
		_add_m(root, _bm(0.14, 0.08, 0.38), m_iron,  Vector3(sx, 0.84, 0.27), Vector3.ZERO, lmask)
		# Forged-brass trunnion journal housing & cantilevered gimbal arm holding mirror bezel clear of standards!
		var trun := CylinderMesh.new(); trun.top_radius = 0.13; trun.bottom_radius = 0.13; trun.height = 0.18; trun.radial_segments = 14
		_add_m(root, trun, m_gilt, Vector3(sx, 1.48, 0.28), Vector3(0, 0, PI * 0.5), lmask)
		_add_m(root, _bm(0.09, 0.11, 0.42), m_brass, Vector3(sx * 0.93, 1.48, 0.12), Vector3.ZERO, lmask)
		var ax_p := CylinderMesh.new(); ax_p.top_radius = 0.055; ax_p.bottom_radius = 0.055; ax_p.height = 0.24; ax_p.radial_segments = 12
		_add_m(root, ax_p, m_gilt, Vector3(sx * 0.78, 1.48, -0.04), Vector3(0, 0, PI * 0.5), lmask)
		# Graduated semicircular brass elevation quadrant arc on outer side of right standard!
		if sgn > 0.0:
			for qi in 5:
				var qa := -0.65 + float(qi) * 0.32
				_add_m(root, _bm(0.035, 0.11, 0.04), m_gilt, Vector3(sx + 0.07, 1.48 + sin(qa) * 0.42, -0.04 + cos(qa) * 0.42), Vector3(qa, 0, 0), lmask, false)
	enamel_quad(root, glazier_enamel_mat("timetable"), 0.44, 0.44, Vector3(-1.02, 0.86, 0.27), Vector3(0, -PI * 0.5, 0), lmask, m_gilt)
	# Sleek dark-walnut & forged-bronze Vernier worm-gear pedestal (NO orange birch box!)
	_add_m(root, _bm(0.28, 0.14, 0.36), m_bas,   Vector3(1.24, 0.23, 0.18), Vector3.ZERO, lmask)
	_add_m(root, _bm(0.16, 0.98, 0.20), m_wal,   Vector3(1.24, 0.78, 0.18), Vector3.ZERO, lmask)
	_add_m(root, _bm(0.20, 0.10, 0.24), m_brz_d, Vector3(1.24, 1.26, 0.18), Vector3.ZERO, lmask)
	var vern := Node3D.new(); vern.position = Vector3(1.24, 1.26, 0.36); root.add_child(vern)
	var vtm := TorusMesh.new(); vtm.inner_radius = 0.20; vtm.outer_radius = 0.26; vtm.rings = 16
	_add_m(vern, vtm, m_brass, Vector3.ZERO, Vector3(PI * 0.5, 0, 0), lmask)
	_add_m(vern, _bm(0.46, 0.04, 0.04), m_gilt, Vector3.ZERO, Vector3.ZERO, lmask, false)
	_add_m(vern, _bm(0.04, 0.46, 0.04), m_gilt, Vector3.ZERO, Vector3.ZERO, lmask, false)

	# Animated tilting octagonal gilt-framed polished speculum mirror facing NORTH-UP (-0.74 rad) to bounce vertical sunlight straight into the Adit!
	var mpiv := Node3D.new(); mpiv.position = Vector3(0, 1.48, -0.04); root.add_child(mpiv)
	var frm := CylinderMesh.new(); frm.top_radius = 0.66; frm.bottom_radius = 0.66; frm.height = 0.08; frm.radial_segments = 8
	_add_m(mpiv, frm, m_gilt, Vector3.ZERO, Vector3.ZERO, lmask)
	var disc := CylinderMesh.new(); disc.top_radius = 0.58; disc.bottom_radius = 0.58; disc.height = 0.10; disc.radial_segments = 18
	_add_m(mpiv, disc, m_mir, Vector3.ZERO, Vector3.ZERO, lmask, false)
	mpiv.rotation.x = -0.74
	return {"root": root, "mirror_pivot": mpiv, "vernier": vern}


## ==============================================================================
## TRAILSIDE SETPIECES & BESPOKE LIGHTWALL TEMPLE HERO PROPS
## ==============================================================================

## Trailside Setpiece #1: Laitwal_StairFootFifthTreatyStele (Carved basalt stele, semicircular rail arch & gilt lotus finial!)
static func setpiece_fifth_treaty_stele(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var m_rail: Material = mats_ref.call("mat", "lw.rail.steel") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_bas: Material = mats_ref.call("mat", "lw.basalt.d") as Material
	var m_white: Material = mats_ref.call("mat", "lw.whitewash") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brz: Material = mats_ref.call("mat", "lw.bronze") as Material

	var root := Node3D.new(); root.name = "Setpiece_FifthTreatyStele"; root.position = pos; root.rotation.y = yaw; z.add_child(root)
	k.call("bx", "lw.stone.d", pos + Vector3(0, 0.10, 0), Vector3(2.80, 0.20, 1.70), true)
	# Stepped carved basalt & whitewash treaty plinth
	_add_m(root, _bm(2.26, 0.34, 1.28), m_bas,   Vector3(0, 0.36, 0), Vector3.ZERO, lmask)
	_add_m(root, _bm(1.94, 0.16, 1.00), m_white, Vector3(0, 0.60, 0), Vector3.ZERO, lmask)
	# Dressed-salvage steel tunnel-ring arch: twin iron-shod rail uprights + crisp semicircular upper arch (0..PI ONLY — zero protruding lower stub!)
	for sx: float in [-1.04, 1.04]:
		_add_m(root, _bm(0.32, 0.18, 0.34), m_iron, Vector3(sx, 0.62, -0.06), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.20, 1.48, 0.24), m_rail, Vector3(sx, 1.38, -0.06), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.28, 0.14, 0.30), m_iron, Vector3(sx, 2.12, -0.06), Vector3.ZERO, lmask)
	var arch_r := 1.04
	var segs := 14
	for ai in segs:
		var a0 := float(ai) * PI / float(segs)
		var a1 := float(ai + 1) * PI / float(segs)
		var am := (a0 + a1) * 0.5
		var chord := arch_r * (a1 - a0) + 0.04
		_add_m(root, _bm(chord, 0.20, 0.24), m_rail, Vector3(cos(am) * arch_r, 2.12 + sin(am) * arch_r, -0.06), Vector3(0, 0, am - PI * 0.5), lmask)
	# Tapered dark basalt tablet core + alecap-purple frieze + bronze lotus-spire finial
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
	var m_stone_d: Material = mats_ref.call("mat", "lw.stone.d") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_purp: Material = mats_ref.call("mat", "lw.purple") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_cel: Material = mats_ref.call("mat", "lw.celadon") as Material
	var m_cedar: Material = mats_ref.call("mat", "lw.carv.w") as Material
	var m_bronze: Material = mats_ref.call("mat", "lw.bronze") as Material
	var m_brz_d: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_parch: Material = mats_ref.call("mat", "lw.parch") as Material
	var m_roundels := [
		mats_ref.call("mat", "lw.lamp.green") as Material,
		mats_ref.call("mat", "lw.moonglass.w") as Material,
		mats_ref.call("mat", "lw.lamp.amber") as Material,
	]
	var m_dome_glass := StandardMaterial3D.new()
	m_dome_glass.albedo_color = Color(0.84, 0.92, 0.96, 0.24)
	m_dome_glass.roughness = 0.08
	m_dome_glass.metallic = 0.25
	m_dome_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var root := Node3D.new(); root.name = "Setpiece_TimetableShrine"; root.position = pos; z.add_child(root)
	k.call("bx", "lw.stone", pos + Vector3(0, 0.12, 0), Vector3(4.20, 0.24, 1.90), true)

	# Monumental articulated Potala altar facade: stepped stone base, recessed pilasters, matte travertine cornice (ZERO whitewash box or light hotspot under bell in Shot 09!)
	_add_m(root, _bm(3.78, 0.26, 0.76), m_stone_d, Vector3(0, 0.37, -0.22), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.46, 3.00, 0.56), m_white,   Vector3(0, 1.94, -0.24), Vector3.ZERO, lmask)
	# Twin outer carved travertine & bronze corner pilasters + inner frame piers articulating the shrine into 3 architectural bays!
	for px_s: float in [-1.66, 1.66]:
		_add_m(root, _bm(0.38, 3.06, 0.72), m_stone_d, Vector3(px_s, 1.92, -0.20), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.44, 0.14, 0.78), m_wal,     Vector3(px_s, 3.38, -0.20), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.14, 2.50, 0.08), m_brz_d,   Vector3(px_s, 1.92,  0.16), Vector3.ZERO, lmask, false)
	for px_i: float in [-1.18, 1.18]:
		_add_m(root, _bm(0.16, 2.94, 0.64), m_stone_d, Vector3(px_i, 1.92, -0.20), Vector3.ZERO, lmask)
	# Molded dark-walnut architrave + alecap-purple frieze + MATTE carved stone cornice cap (eliminates bright blown-out glint under bell!)
	_add_m(root, _bm(3.84, 0.12, 0.78), m_wal,     Vector3(0, 3.44, -0.22), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.86, 0.34, 0.78), m_purp,    Vector3(0, 3.66, -0.22), Vector3.ZERO, lmask)
	_add_m(root, _bm(4.06, 0.14, 0.90), m_stone_d, Vector3(0, 3.88, -0.22), Vector3.ZERO, lmask)
	_add_m(root, _bm(4.10, 0.04, 0.92), m_bronze,  Vector3(0, 3.96, -0.22), Vector3.ZERO, lmask)
	# Exact 1:1 UV Order-Blue Gilt Symbolic Timetable Tablet + sculpted mechanical flip-slat bars! (0% English!)
	enamel_quad(root, glazier_enamel_mat("timetable"), 2.16, 1.56, Vector3(0, 1.96, 0.10), Vector3.ZERO, lmask, m_gilt)
	for sl_i in 4:
		var sy := 1.44 + float(sl_i) * 0.28
		_add_m(root, _bm(2.14, 0.024, 0.03), m_brz_d, Vector3(0, sy, 0.12), Vector3.ZERO, lmask, false)
	# 3 Glowing Moonglass Signal Roundels WITH sculpted bronze clock housings, bezels, convex glazed domes & bronze hands!
	var hand_angs := [0.65, 2.35, -1.15]
	for ri in 3:
		var rx := -0.92 + float(ri) * 0.92
		var hsg := CylinderMesh.new(); hsg.top_radius = 0.25; hsg.bottom_radius = 0.26; hsg.height = 0.10; hsg.radial_segments = 16
		_add_m(root, hsg, m_brz_d, Vector3(rx, 3.04, 0.08), Vector3(PI * 0.5, 0, 0), lmask)
		var rng := TorusMesh.new(); rng.inner_radius = 0.18; rng.outer_radius = 0.24; rng.rings = 16
		_add_m(root, rng, m_brass, Vector3(rx, 3.04, 0.13), Vector3(PI * 0.5, 0, 0), lmask)
		var gds := CylinderMesh.new(); gds.top_radius = 0.18; gds.bottom_radius = 0.18; gds.height = 0.05; gds.radial_segments = 16
		_add_m(root, gds, m_roundels[ri], Vector3(rx, 3.04, 0.12), Vector3(PI * 0.5, 0, 0), lmask, false)
		var dm := SphereMesh.new(); dm.radius = 0.18; dm.height = 0.10; dm.radial_segments = 14; dm.rings = 6
		_add_m(root, dm, m_dome_glass, Vector3(rx, 3.04, 0.15), Vector3(PI * 0.5, 0, 0), lmask, false)
		# Bronze dial hands & cardinal tick pins!
		_add_m(root, _bm(0.024, 0.15, 0.02), m_brz_d, Vector3(rx, 3.04, 0.16), Vector3(0, 0, hand_angs[ri]), lmask, false)
		_add_m(root, _bm(0.020, 0.11, 0.02), m_brz_d, Vector3(rx, 3.04, 0.16), Vector3(0, 0, hand_angs[ri] + 1.85), lmask, false)
		for ti in 4:
			var ta := float(ti) * PI * 0.5
			_add_m(root, _bm(0.018, 0.045, 0.02), m_brz_d, Vector3(rx + sin(ta) * 0.15, 3.04 + cos(ta) * 0.15, 0.16), Vector3(0, 0, -ta), lmask, false)

	# Ornate carved dark-walnut & cedar offering altar table (replaces plain white box!) with brass censer, celadon bowls & scroll bundles!
	_add_m(root, _bm(3.06, 0.14, 0.70), m_stone_d, Vector3(0, 0.31, 0.42), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.90, 0.60, 0.58), m_wal,     Vector3(0, 0.68, 0.42), Vector3.ZERO, lmask)
	for ax_p: float in [-1.20, -0.40, 0.40, 1.20]:
		_add_m(root, _bm(0.14, 0.62, 0.64), m_cedar, Vector3(ax_p, 0.68, 0.42), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.12, 0.08, 0.72), m_cedar,   Vector3(0, 1.01, 0.42), Vector3.ZERO, lmask)
	_add_m(root, _bm(3.16, 0.03, 0.75), m_brass,   Vector3(0, 1.06, 0.42), Vector3.ZERO, lmask)
	# Central hammered-brass incense censer + flanking crackle-celadon offering bowls & tied scripture scroll bundles!
	var cen := CylinderMesh.new(); cen.top_radius = 0.15; cen.bottom_radius = 0.10; cen.height = 0.22; cen.radial_segments = 14
	_add_m(root, cen, m_brass, Vector3(0.0, 1.18, 0.44), Vector3.ZERO, lmask)
	var clid := CylinderMesh.new(); clid.top_radius = 0.04; clid.bottom_radius = 0.14; clid.height = 0.10; clid.radial_segments = 14
	_add_m(root, clid, m_gilt, Vector3(0.0, 1.33, 0.44), Vector3.ZERO, lmask, false)
	for cx: float in [-0.58, 0.58]:
		var bwl := CylinderMesh.new(); bwl.top_radius = 0.16; bwl.bottom_radius = 0.11; bwl.height = 0.14; bwl.radial_segments = 14
		_add_m(root, bwl, m_cel, Vector3(cx, 1.14, 0.44), Vector3.ZERO, lmask)
	for scx: float in [-1.02, 1.02]:
		var scr := CylinderMesh.new(); scr.top_radius = 0.042; scr.bottom_radius = 0.042; scr.height = 0.34; scr.radial_segments = 8
		_add_m(root, scr, m_parch, Vector3(scx, 1.11, 0.44), Vector3(0, 0.25, PI * 0.5), lmask, false)
		_add_m(root, scr, m_parch, Vector3(scx, 1.17, 0.46), Vector3(0, -0.18, PI * 0.5), lmask, false)
	for sx: float in [-1.42, 1.42]:
		var cw := CylinderMesh.new(); cw.top_radius = 0.17; cw.bottom_radius = 0.17; cw.height = 0.54; cw.radial_segments = 8
		_add_m(root, cw, m_brass, Vector3(sx, 1.72, 0.24), Vector3.ZERO, lmask)
		var cwa := CylinderMesh.new(); cwa.top_radius = 0.03; cwa.bottom_radius = 0.03; cwa.height = 0.72; cwa.radial_segments = 8
		_add_m(root, cwa, m_brz_d, Vector3(sx, 1.72, 0.24), Vector3.ZERO, lmask, false)

	# Dressed-Salvage Bronze Railway Station-Bell mounted overhead inside a cusped cedar belfry arch!
	for sx: float in [-0.88, 0.88]:
		_add_m(root, _bm(0.18, 1.48, 0.22), m_cedar, Vector3(sx, 4.62, -0.18), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.16, 0.24, 0.34), m_cedar, Vector3(0, 5.40, -0.18), Vector3.ZERO, lmask)
	_add_m(root, _bm(2.30, 0.08, 0.40), m_gilt,  Vector3(0, 5.56, -0.18), Vector3.ZERO, lmask)
	var bell_piv := Node3D.new(); bell_piv.position = Vector3(0, 5.24, -0.18); root.add_child(bell_piv)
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


## Steaming Xanadui Brass Samovar, Recessed Basalt Charcoal Hearth, Suspended Copper Flue Hood & Crackle-Celadon Tea Service!
static func samovar_tea_hearth(k: RefCounted, pos: Vector3, z: Node3D = null, lmask := -1) -> void:
	# Low carved cedar tea dais + crimson Xanadui carpet + recessed basalt charcoal firepit + brass samovar urn + overhead copper flue hood!
	k.call("bx", "lw.rug",     pos + Vector3(0, 0.014, 0), Vector3(6.40, 0.020, 6.20), false)
	k.call("bx", "lw.carv.w",  pos + Vector3(0, 0.26, 0),  Vector3(2.40, 0.52, 4.40), true)
	k.call("bx", "lw.bronze.d",pos + Vector3(0, 0.54, 0),  Vector3(2.26, 0.04, 4.24), false)
	# Recessed carved-basalt & hammered-bronze charcoal firebox beneath Samovar with glowing ember nuggets & brass grate!
	k.call("cyl", "lw.basalt.d",     pos + Vector3(0, 0.58, 0), 0.58, 0.09, 16, false)
	k.call("cyl", "lw.bronze.d",     pos + Vector3(0, 0.63, 0), 0.50, 0.07, 16, false)
	k.call("cyl", "lw.brazier.coal", pos + Vector3(0, 0.66, 0), 0.42, 0.04, 14, false)
	for ei_s in 6:
		var ea := float(ei_s) * TAU / 6.0 + 0.25
		k.call("cyl", "lw.molten", pos + Vector3(cos(ea) * 0.26, 0.68, sin(ea) * 0.26), 0.045, 0.035, 6, false)
	k.call("cyl", "lw.brass",        pos + Vector3(0, 0.67, 0), 0.48, 0.03, 16, false)
	# Hammered copper-and-brass Samovar urn centered over coals (with procedural lathe fallback!)
	var _meshy_sam: Node3D = null
	if z != null:
		_meshy_sam = KMeshyProps.place(z, "meshy_xanadu_copper_samovar", pos + Vector3(0, 0.68, 0), 0.0, 1.22, true, false, lmask)
	if _meshy_sam == null:
		var sam_prof: Array[Vector2] = [
			Vector2(0.28, 0.00), Vector2(0.18, 0.16), Vector2(0.36, 0.46),
			Vector2(0.38, 0.74), Vector2(0.22, 0.96), Vector2(0.13, 1.12), Vector2(0.20, 1.22),
		]
		k.call("lathe_at", "lw.brass", Vector2(pos.x, pos.z), sam_prof, 16, pos.y + 0.68)
		k.call("cyl", "lw.molten", pos + Vector3(0, 1.88, 0), 0.075, 0.07, 8, false)
	# Solid closed tiered Tibetan hammered-copper chimney flue canopy hood with dark recessed soot-lined flue mouth (y = 3.25..6.20 m, 0% hollow insides, ZERO flat tan underside disk in Shot 05!)
	k.call("cyl", "lw.gilt",     pos + Vector3(0, 3.29, 0), 0.78, 0.06, 16, false)
	k.call("cyl", "lw.bronze.d", pos + Vector3(0, 3.255, 0), 0.68, 0.02, 16, false)
	k.call("cyl", "lw.basalt.d", pos + Vector3(0, 3.248, 0), 0.56, 0.02, 16, false)
	k.call("cyl", "lw.iron",     pos + Vector3(0, 3.242, 0), 0.28, 0.02, 12, false)
	k.call("cyl", "lw.copper",   pos + Vector3(0, 3.44, 0), 0.72, 0.24, 16, false)
	k.call("cyl", "lw.bronze.d", pos + Vector3(0, 3.59, 0), 0.64, 0.06, 12, false)
	k.call("cyl", "lw.copper",   pos + Vector3(0, 3.78, 0), 0.54, 0.32, 12, false)
	k.call("cyl", "lw.bronze.d", pos + Vector3(0, 3.97, 0), 0.44, 0.06, 12, false)
	k.call("cyl", "lw.copper",   pos + Vector3(0, 4.18, 0), 0.34, 0.36, 12, false)
	k.call("cyl", "lw.bronze.d", pos + Vector3(0, 4.39, 0), 0.28, 0.08, 12, false)
	k.call("cyl", "lw.copper",   pos + Vector3(0, 5.30, 0), 0.22, 1.78, 12, false)
	k.call("cyl", "lw.bronze.d", pos + Vector3(0, 6.08, 0), 0.34, 0.22, 12, false)
	for ri_h in 4:
		var ha := float(ri_h) * PI * 0.5 + PI * 0.25
		k.call("cyl", "lw.iron", pos + Vector3(cos(ha) * 0.66, 4.76, sin(ha) * 0.66), 0.018, 2.84, 6, false)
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


## Edge-Runner Opal-Spoil Pigment Mill (Oidong Register Pigment Vault — King-post into ceiling crown-gear bearing + twin runner wheels!)
static func edge_runner_pigment_mill(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_stone: Material = mats_ref.call("mat", "lw.stone") as Material
	var m_cedar: Material = mats_ref.call("mat", "lw.cedar") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material

	# Stepped circular basalt grinding basin filled with GLOSSY WET cerulean mineral slurry & raised concentric runner-wheel tracks!
	k.call("cyl", "lw.basalt.d",    pos + Vector3(0, 0.34, 0), 1.98, 0.68, 22, true)
	k.call("cyl", "lw.stone.d",     pos + Vector3(0, 0.69, 0), 2.04, 0.08, 22, false)
	var m_wet := StandardMaterial3D.new()
	m_wet.albedo_color = Color(0.08, 0.26, 0.56)
	m_wet.roughness = 0.05
	m_wet.metallic = 0.14
	m_wet.clearcoat_enabled = true
	m_wet.clearcoat = 0.90
	m_wet.clearcoat_roughness = 0.06
	var m_wet_rut := StandardMaterial3D.new()
	m_wet_rut.albedo_color = Color(0.14, 0.40, 0.74)
	m_wet_rut.roughness = 0.07
	m_wet_rut.metallic = 0.10
	m_wet_rut.clearcoat_enabled = true
	m_wet_rut.clearcoat = 0.85
	var p_pool := CylinderMesh.new(); p_pool.top_radius = 1.72; p_pool.bottom_radius = 1.72; p_pool.height = 0.05; p_pool.radial_segments = 24
	_add_m(z, p_pool, m_wet, pos + Vector3(0, 0.72, 0), Vector3.ZERO, lmask, false)
	for rr: Array in [[1.42, 1.50], [1.18, 1.26], [0.84, 0.92], [0.62, 0.70]]:
		var rt := TorusMesh.new(); rt.inner_radius = float(rr[0]); rt.outer_radius = float(rr[1]); rt.rings = 24
		_add_m(z, rt, m_wet_rut, pos + Vector3(0, 0.748, 0), Vector3.ZERO, lmask, false)
	k.call("cyl", "lw.basalt.d",    pos + Vector3(0, 0.96, 0), 0.38, 0.62, 12, true)
	k.call("cyl", "lw.iron",        pos + Vector3(0, 1.28, 0), 0.24, 0.10, 12, false)

	var arm := Node3D.new(); arm.name = "EdgeRunnerPivot"; arm.position = pos + Vector3(0, 1.32, 0); arm.rotation.y = 0.62; z.add_child(arm)
	# FULL-HEIGHT TIMBER KING-POST SHAFT climbing into a SPOKED TIMBER & BRASS CROWN-GEAR DRIVE WHEEL at the ceiling beam (world y = 5.4..5.9 m)!
	var spnd := CylinderMesh.new(); spnd.top_radius = 0.11; spnd.bottom_radius = 0.13; spnd.height = 4.24; spnd.radial_segments = 12
	_add_m(arm, spnd, m_cedar, Vector3(0, 2.12, 0), Vector3.ZERO, lmask)
	for cy_band: float in [0.42, 1.48, 2.85, 3.65]:
		var bnd := CylinderMesh.new(); bnd.top_radius = 0.145; bnd.bottom_radius = 0.145; bnd.height = 0.10; bnd.radial_segments = 12
		_add_m(arm, bnd, m_iron, Vector3(0, cy_band, 0), Vector3.ZERO, lmask)
	# Spoked horizontal ceiling crown-gear wheel (local y = 3.56 -> world y = 5.28 m) clearly visible connecting shaft to roof truss in Shot 11!
	var cg_rim := TorusMesh.new(); cg_rim.inner_radius = 0.62; cg_rim.outer_radius = 0.76; cg_rim.rings = 20
	_add_m(arm, cg_rim, m_wal, Vector3(0, 3.56, 0), Vector3.ZERO, lmask)
	var cg_hub := CylinderMesh.new(); cg_hub.top_radius = 0.22; cg_hub.bottom_radius = 0.24; cg_hub.height = 0.24; cg_hub.radial_segments = 12
	_add_m(arm, cg_hub, m_brass, Vector3(0, 3.56, 0), Vector3.ZERO, lmask)
	for gi_c in 8:
		var ga := float(gi_c) * TAU / 8.0
		_add_m(arm, _bm(0.68, 0.08, 0.09), m_cedar, Vector3(cos(ga) * 0.36, 3.56, sin(ga) * 0.36), Vector3(0, -ga, 0), lmask, false)
		_add_m(arm, _bm(0.06, 0.14, 0.06), m_gilt,  Vector3(cos(ga) * 0.70, 3.44, sin(ga) * 0.70), Vector3(0, -ga, 0), lmask, false)
	# Ceiling bolted forged-iron thrust bearing collar box fixed squarely to overhead beam (world y = 5.60 m)!
	_add_m(z, _bm(0.68, 0.26, 0.68), m_iron, pos + Vector3(0, 5.18, 0), Vector3.ZERO, lmask)
	_add_m(z, _bm(0.84, 0.12, 0.84), m_wal,  pos + Vector3(0, 5.36, 0), Vector3.ZERO, lmask)
	# MESHING VERTICAL PINION LANTERN WHEEL + HORIZONTAL OVERHEAD WATER-POWER DRIVE SHAFT INTO EAST WALL (kills orphan gear in Shot 11!)
	var shaft_y := 4.66   # world y = 5.06 m -> pinion rungs (r=0.25) mesh directly into crown-wheel gilt pegs at world y = 5.16!
	var pin_x := 0.86
	# Twin oak lantern-pinion end discs + 8 forged-iron trundle rungs meshing directly with crown-wheel cogs!
	for px_d: float in [pin_x - 0.16, pin_x + 0.16]:
		var pd := CylinderMesh.new(); pd.top_radius = 0.27; pd.bottom_radius = 0.27; pd.height = 0.06; pd.radial_segments = 14
		_add_m(z, pd, m_wal, pos + Vector3(px_d, shaft_y, 0.0), Vector3(0, 0, PI * 0.5), lmask)
		var pr := CylinderMesh.new(); pr.top_radius = 0.29; pr.bottom_radius = 0.29; pr.height = 0.03; pr.radial_segments = 14
		_add_m(z, pr, m_iron, pos + Vector3(px_d, shaft_y, 0.0), Vector3(0, 0, PI * 0.5), lmask, false)
	for tr_i in 8:
		var ta := float(tr_i) * TAU / 8.0
		var rung := CylinderMesh.new(); rung.top_radius = 0.022; rung.bottom_radius = 0.022; rung.height = 0.34; rung.radial_segments = 8
		_add_m(z, rung, m_gilt, pos + Vector3(pin_x, shaft_y + sin(ta) * 0.21, cos(ta) * 0.21), Vector3(0, 0, PI * 0.5), lmask, false)
	# Horizontal iron-bound oak overhead power transmission shaft spanning East from pinion straight into East wall (x = 19.65 -> 27.55)!
	var h_shaft := CylinderMesh.new(); h_shaft.top_radius = 0.095; h_shaft.bottom_radius = 0.095; h_shaft.height = 7.95; h_shaft.radial_segments = 12
	_add_m(z, h_shaft, m_cedar, pos + Vector3(4.60, shaft_y, 0.0), Vector3(0, 0, PI * 0.5), lmask)
	for hx_b: float in [1.75, 4.35, 6.85]:
		# Bolted timber ceiling pillow-block bearing hangars anchoring overhead drive shaft solidly to the roof beam!
		_add_m(z, _bm(0.24, 0.92, 0.42), m_wal,  pos + Vector3(hx_b, shaft_y + 0.54, 0.0), Vector3.ZERO, lmask)
		_add_m(z, _bm(0.32, 0.26, 0.34), m_iron, pos + Vector3(hx_b, shaft_y, 0.0), Vector3.ZERO, lmask)
		_add_m(z, _bm(0.36, 0.08, 0.48), m_brass, pos + Vector3(hx_b, shaft_y + 0.94, 0.0), Vector3.ZERO, lmask, false)
	# Massive bolted bronze & forged-iron East-Wall Water-Power Bearing Box & Drive Flywheel at x = +27.46!
	_add_m(z, _bm(0.38, 1.38, 1.12), m_iron, pos + Vector3(8.46, shaft_y, 0.0), Vector3.ZERO, lmask)
	var fw := TorusMesh.new(); fw.inner_radius = 0.54; fw.outer_radius = 0.66; fw.rings = 18
	_add_m(z, fw, m_brass, pos + Vector3(8.04, shaft_y, 0.0), Vector3(0, 0, PI * 0.5), lmask)
	for fi_w in 4:
		var fa := float(fi_w) * PI * 0.25
		_add_m(z, _bm(0.06, 1.14, 0.07), m_iron, pos + Vector3(8.04, shaft_y, 0.0), Vector3(fa, 0, 0), lmask, false)

	# Heavy timber horizontal drive sweep-beam + diagonal strut braces + refined curved forged-iron plow scraper & push-yoke!
	_add_m(arm, _bm(3.75, 0.18, 0.18), m_cedar, Vector3(0.32, 0.04, 0), Vector3.ZERO, lmask)
	_add_m(arm, _bm(1.65, 0.12, 0.12), m_wal,   Vector3(0.62, 0.68, 0), Vector3(0, 0, -0.68), lmask)
	_add_m(arm, _bm(1.45, 0.12, 0.12), m_wal,   Vector3(-0.56, 0.62, 0), Vector3(0, 0,  0.72), lmask)
	# Curved forged-iron & cedar slurry plow scraper arm (replaces boxy walnut block!)
	_add_m(arm, _bm(0.06, 0.56, 0.06), m_iron,  Vector3(-1.38, -0.24, 0.06), Vector3(0.14, 0, 0), lmask)
	_add_m(arm, _bm(0.05, 0.50, 0.05), m_iron,  Vector3(-1.12, -0.20, 0.14), Vector3(0.10, 0, 0.52), lmask, false)
	_add_m(arm, _bm(0.06, 0.16, 0.44), m_brass, Vector3(-1.36, -0.50, 0.12), Vector3(0, 0.54, 0), lmask, false)
	_add_m(arm, _bm(0.10, 0.56, 0.10), m_iron,  Vector3( 2.16, -0.22, 0), Vector3.ZERO, lmask)
	_add_m(arm, _bm(0.14, 0.10, 0.62), m_cedar, Vector3( 2.16, -0.46, 0), Vector3.ZERO, lmask)

	# Twin Heavy Vertical Sandstone Edge-Runner Grindstones (outer +1.08 m, opposing inner -0.84 m) pinned with brass hubs!
	var wheel := Node3D.new(); wheel.position = Vector3(1.08, 0.02, 0); arm.add_child(wheel)
	var wcm := CylinderMesh.new(); wcm.top_radius = 0.60; wcm.bottom_radius = 0.60; wcm.height = 0.34; wcm.radial_segments = 20
	_add_m(wheel, wcm, m_stone, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	var hub := CylinderMesh.new(); hub.top_radius = 0.15; hub.bottom_radius = 0.15; hub.height = 0.42; hub.radial_segments = 12
	_add_m(wheel, hub, m_brass, Vector3.ZERO, Vector3(0, 0, PI * 0.5), lmask)
	var w2 := CylinderMesh.new(); w2.top_radius = 0.54; w2.bottom_radius = 0.54; w2.height = 0.30; w2.radial_segments = 20
	_add_m(arm, w2, m_stone, Vector3(-0.84, -0.02, 0), Vector3(0, 0, PI * 0.5), lmask)
	_add_m(arm, hub, m_iron, Vector3(-0.84, -0.02, 0), Vector3(0, 0, PI * 0.5), lmask)
	return {"arm": arm, "wheel": wheel}


## Band 2 Fault-Scarp Brass Speculum Heliograph (Gimbaled U-Yokes, Geared Elevation Arcs, Reflective Metallic Speculum Mirrors!)
static func fault_scarp_heliograph(k: RefCounted, z: Node3D, pos: Vector3, yaw: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_gilt: Material = mats_ref.call("mat", "lw.gilt") as Material
	var m_mir: Material = speculum_mirror_mat()
	var m_ced: Material = mats_ref.call("mat", "lw.cedar") as Material
	var m_brz: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var flash_mat: StandardMaterial3D = speculum_mirror_mat().duplicate() as StandardMaterial3D
	flash_mat.emission_energy_multiplier = 0.72

	k.call("cyl", "lw.stone.d", pos + Vector3(0, 0.16, 0), 0.76, 0.32, 8, true)
	k.call("cyl", "lw.slate",   pos + Vector3(0, 0.34, 0), 0.62, 0.06, 8, false)
	var base := Node3D.new(); base.name = "HeliographRig"; base.position = pos; z.add_child(base)
	# Sculpted three-legged brass-shod surveyor tripod converging cleanly into azimuth compass collar!
	for li in 3:
		var la := float(li) * TAU / 3.0 + 0.3
		var leg := CylinderMesh.new(); leg.top_radius = 0.044; leg.bottom_radius = 0.030; leg.height = 1.24; leg.radial_segments = 8
		_add_m(base, leg, m_ced, Vector3(cos(la) * 0.25, 0.84, sin(la) * 0.25), Vector3(-sin(la) * 0.28, 0, cos(la) * 0.28), lmask)
		var shoe := CylinderMesh.new(); shoe.top_radius = 0.038; shoe.bottom_radius = 0.048; shoe.height = 0.14; shoe.radial_segments = 8
		_add_m(base, shoe, m_brass, Vector3(cos(la) * 0.40, 0.40, sin(la) * 0.40), Vector3.ZERO, lmask)
	var az := CylinderMesh.new(); az.top_radius = 0.25; az.bottom_radius = 0.27; az.height = 0.14; az.radial_segments = 16
	_add_m(base, az, m_brz, Vector3(0, 1.40, 0), Vector3.ZERO, lmask)
	var az_r := CylinderMesh.new(); az_r.top_radius = 0.28; az_r.bottom_radius = 0.28; az_r.height = 0.04; az_r.radial_segments = 16
	_add_m(base, az_r, m_gilt, Vector3(0, 1.48, 0), Vector3.ZERO, lmask)

	var piv := Node3D.new(); piv.name = "HeliographPivot"; piv.position = Vector3(0, 1.56, 0); piv.rotation.y = yaw; base.add_child(piv)
	_add_m(piv, _bm(1.36, 0.10, 0.14), m_brass, Vector3.ZERO, Vector3.ZERO, lmask)
	# Twin Gimbaled Brass U-Yokes + Geared Elevation Arcs + Beveled Metallic Speculum Mirrors (ZERO flat white discs!)
	for sx: float in [-0.54, 0.54]:
		# Gimbal U-yoke base & twin trunnion arms
		_add_m(piv, _bm(0.08, 0.18, 0.08), m_brz,   Vector3(sx, 0.10, 0), Vector3.ZERO, lmask)
		_add_m(piv, _bm(0.76, 0.06, 0.08), m_brass, Vector3(sx, 0.18, 0), Vector3.ZERO, lmask)
		for ux: float in [-0.36, 0.36]:
			_add_m(piv, _bm(0.055, 0.36, 0.06), m_brass, Vector3(sx + ux, 0.36, 0), Vector3.ZERO, lmask)
			_add_m(piv, _bm(0.08,  0.08, 0.08), m_gilt,  Vector3(sx + ux, 0.52, 0), Vector3.ZERO, lmask)
		# Beveled bronze back-housing + gilt rim + reflective metallic speculum glass disc tilted gently!
		var bck := CylinderMesh.new(); bck.top_radius = 0.32; bck.bottom_radius = 0.28; bck.height = 0.07; bck.radial_segments = 20
		_add_m(piv, bck, m_brz, Vector3(sx, 0.52, -0.02), Vector3(PI * 0.5 - 0.18, 0, 0), lmask)
		var rim_t := TorusMesh.new(); rim_t.inner_radius = 0.27; rim_t.outer_radius = 0.33; rim_t.rings = 18
		_add_m(piv, rim_t, m_gilt, Vector3(sx, 0.52, 0.02), Vector3(PI * 0.5 - 0.18, 0, 0), lmask)
		var gds := CylinderMesh.new(); gds.top_radius = 0.27; gds.bottom_radius = 0.27; gds.height = 0.04; gds.radial_segments = 20
		_add_m(piv, gds, flash_mat if sx > 0.0 else m_mir, Vector3(sx, 0.52, 0.03), Vector3(PI * 0.5 - 0.18, 0, 0), lmask, false)
		# Vernier elevation wheel knob on right yoke
		var vkn := CylinderMesh.new(); vkn.top_radius = 0.065; vkn.bottom_radius = 0.065; vkn.height = 0.04; vkn.radial_segments = 12
		_add_m(piv, vkn, m_gilt, Vector3(sx + 0.41, 0.52, 0), Vector3(0, 0, PI * 0.5), lmask)
	# Brass signaling shutter frame & 4 articulated louvered slats in front of primary mirror
	_add_m(piv, _bm(0.62, 0.05, 0.05), m_brz, Vector3(0.54, 0.78, 0.26), Vector3.ZERO, lmask, false)
	_add_m(piv, _bm(0.62, 0.05, 0.05), m_brz, Vector3(0.54, 0.26, 0.26), Vector3.ZERO, lmask, false)
	for lx_s: float in [0.25, 0.83]:
		_add_m(piv, _bm(0.05, 0.54, 0.05), m_brz, Vector3(lx_s, 0.52, 0.26), Vector3.ZERO, lmask, false)
	for sl_i in 4:
		_add_m(piv, _bm(0.52, 0.04, 0.065), m_gilt, Vector3(0.54, 0.34 + float(sl_i) * 0.12, 0.27), Vector3(0.45, 0, 0), lmask, false)
	# Central brass sighting telescope tube & crosshair vane!
	var scp := CylinderMesh.new(); scp.top_radius = 0.046; scp.bottom_radius = 0.062; scp.height = 0.78; scp.radial_segments = 12
	_add_m(piv, scp, m_brass, Vector3(0.0, 0.34, 0.06), Vector3(PI * 0.5, 0, 0), lmask)
	_add_m(piv, _bm(0.04, 0.22, 0.04), m_brz, Vector3(0.0, 0.18, 0.04), Vector3.ZERO, lmask)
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


## Sculpted Multi-Tier Ceramic/Metal Amphora & Storage Jar (footed base, swelled belly, narrow collared neck, flared gilt rim — ZERO bare untapered cylinders!)
static func sculpted_jar(k: RefCounted, pos: Vector3, h := 0.62, r := 0.22, body_mat := "lw.celadon", trim_mat := "lw.brass", collide := false) -> void:
	k.call("cyl", trim_mat, pos + Vector3(0, h * 0.06, 0), r * 0.72, h * 0.12, 12, collide)
	k.call("cyl", body_mat, pos + Vector3(0, h * 0.34, 0), r * 0.96, h * 0.44, 14, collide)
	k.call("cyl", body_mat, pos + Vector3(0, h * 0.64, 0), r * 0.78, h * 0.20, 14, false)
	k.call("cyl", trim_mat, pos + Vector3(0, h * 0.76, 0), r * 0.56, h * 0.07, 12, false)
	k.call("cyl", body_mat, pos + Vector3(0, h * 0.87, 0), r * 0.46, h * 0.18, 12, false)
	k.call("cyl", trim_mat, pos + Vector3(0, h * 0.97, 0), r * 0.60, h * 0.06, 12, false)


## Procedural Angular Fractured Rock / Raw Potch Ore Boulder (crisp volcanic cleavage facets — ZERO smooth cubes or dotted UV spheres!)
static func faceted_ore_boulder(parent: Node3D, pos: Vector3, sc: Vector3, mat: Material, lmask: int, seed_i := 1, rot := Vector3.ZERO) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 5
	var segs := 8
	var h1 := func(i: int, j: int) -> float:
		var v: float = sin(float(i) * 41.3 + float(j) * 73.7 + float(seed_i) * 19.1) * 43758.5453
		return v - floorf(v)
	var pts: Array = []
	for ir in range(rings + 1):
		var row: Array[Vector3] = []
		var phi := float(ir) / float(rings) * PI
		var sp := sin(phi); var cp := cos(phi)
		for isg in range(segs):
			var th := float(isg) / float(segs) * TAU
			var dir := Vector3(sp * cos(th), cp, sp * sin(th))
			var jg := 0.76 + 0.44 * float(h1.call(ir, isg)) + 0.16 * sin(th * 3.0 + float(seed_i)) * sp
			if ir == 0 or ir == rings:
				jg = 0.84 + 0.24 * float(h1.call(ir, 0))
			row.append(Vector3(dir.x * sc.x * jg, dir.y * sc.y * jg, dir.z * sc.z * jg))
		pts.append(row)
	for ir in rings:
		for isg in segs:
			var nsg := (isg + 1) % segs
			var a: Vector3 = pts[ir][isg]; var b: Vector3 = pts[ir][nsg]
			var c: Vector3 = pts[ir + 1][nsg]; var d: Vector3 = pts[ir + 1][isg]
			var add_tri := func(p0: Vector3, p1: Vector3, p2: Vector3) -> void:
				var fn := (p2 - p0).cross(p1 - p0)
				if fn.length_squared() < 1e-8:
					return
				if fn.dot(p0 + p1 + p2) < 0.0:
					var tmp := p1; p1 = p2; p2 = tmp
					fn = -fn
				fn = fn.normalized()
				st.set_normal(fn); st.set_uv(Vector2(p0.x, p0.y)); st.add_vertex(p0)
				st.set_normal(fn); st.set_uv(Vector2(p1.x, p1.y)); st.add_vertex(p1)
				st.set_normal(fn); st.set_uv(Vector2(p2.x, p2.y)); st.add_vertex(p2)
			add_tri.call(a, c, b)
			add_tri.call(a, d, c)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.layers = lmask
	parent.add_child(mi)
	return mi


## Procedural Organic Fractured Dark-Volcanic Basalt Cavern Wall Mesh (craggy cleavage strata + optional deep concave diagonal fire-opal cleft!)
static func sculpted_cave_wall(parent: Node3D, pos: Vector3, rot_y: float, span_x: float, height: float, depth_z: float, lmask: int, seed_i := 1, cleft_on := false, mat_override: Material = null) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 48
	var ny := 26
	var h2 := func(ix: int, iy: int) -> float:
		var v: float = sin(float(ix) * 17.3 + float(iy) * 53.7 + float(seed_i) * 31.1) * 43758.5453
		return v - floorf(v)
	var vnoise := func(px: float, py: float) -> float:
		var fx: float = floorf(px); var fy: float = floorf(py)
		var tx: float = px - fx; var ty: float = py - fy
		tx = tx * tx * (3.0 - 2.0 * tx); ty = ty * ty * (3.0 - 2.0 * ty)
		var ix0 := int(fx); var iy0 := int(fy)
		var a: float = float(h2.call(ix0, iy0)); var b: float = float(h2.call(ix0 + 1, iy0))
		var c: float = float(h2.call(ix0, iy0 + 1)); var d: float = float(h2.call(ix0 + 1, iy0 + 1))
		return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), ty)
	var grid: Array = []
	for iy in range(ny + 1):
		var row: Array[Vector3] = []
		var vy := float(iy) / float(ny)
		var y_loc := vy * height
		for ix in range(nx + 1):
			var vx := float(ix) / float(nx)
			var x_loc := (vx - 0.5) * span_x
			var r1: float = 1.0 - absf(float(vnoise.call(vx * 8.0 + float(seed_i), vy * 4.8)) * 2.0 - 1.0)
			var r2: float = 1.0 - absf(float(vnoise.call(vx * 18.0, vy * 11.5 + float(seed_i) * 0.7)) * 2.0 - 1.0)
			var r3: float = float(vnoise.call(vx * 32.0 + 2.3, vy * 20.0 + 1.1))
			# Overhanging craggy brow near top + bulging flanks + rugged fracture ledges (tapered flush into backing wall at left/right edges!)
			var overhang := smoothstep(0.68, 1.0, vy) * 0.34
			var flank := smoothstep(0.20, 0.50, absf(vx - 0.48)) * 0.38
			var edge_t := smoothstep(0.0, 0.06, vx) * smoothstep(1.0, 0.94, vx)
			var z_loc := (pow(r1, 1.6) * 0.44 + pow(r2, 1.8) * 0.28 + r3 * 0.14 + overhang + flank) * depth_z * edge_t
			if cleft_on:
				# Deep jagged concave diagonal volcanic fissure aligned dead-center behind the crystal seam (-1.48, 1.37) -> (-0.25, 1.94)!
				var p0 := Vector2(-1.48, 1.37); var p1 := Vector2(-0.25, 1.94)
				var ab := p1 - p0; var ap := Vector2(x_loc, y_loc) - p0
				var t_c := clampf(ap.dot(ab) / maxf(0.001, ab.length_squared()), 0.0, 1.0)
				var q := p0 + ab * t_c
				var dist_c := Vector2(x_loc, y_loc).distance_to(q)
				var jig := (r2 - 0.5) * 0.14
				var eff_d := maxf(0.0, dist_c + jig)
				var groove := exp(-pow(eff_d / 0.26, 2.0)) * 0.42
				var lip := exp(-pow((eff_d - 0.42) / 0.22, 2.0)) * 0.32
				z_loc = z_loc + (-groove + lip) * edge_t
			row.append(Vector3(x_loc, y_loc, z_loc))
		grid.append(row)

	var norms: Array = []
	for iy in range(ny + 1):
		var nrow: Array[Vector3] = []
		for ix in range(nx + 1):
			var ixl := maxi(0, ix - 1); var ixr := mini(nx, ix + 1)
			var iyd := maxi(0, iy - 1); var iyu := mini(ny, iy + 1)
			var dx_v: Vector3 = (grid[iy][ixr] as Vector3) - (grid[iy][ixl] as Vector3)
			var dy_v: Vector3 = (grid[iyu][ix] as Vector3) - (grid[iyd][ix] as Vector3)
			var nv := dx_v.cross(dy_v).normalized()
			if nv.z < 0.0:
				nv = -nv
			nrow.append(nv)
		norms.append(nrow)

	st.set_smooth_group(1)
	for iy in ny:
		for ix in nx:
			# Godot CW front-face winding facing +Z: (vc - va).cross(vb - va) -> +Z!
			var tris := [
				[[iy, ix], [iy + 1, ix + 1], [iy, ix + 1]],
				[[iy, ix], [iy + 1, ix], [iy + 1, ix + 1]],
			]
			for tri: Array in tris:
				var va: Vector3 = grid[int(tri[0][0])][int(tri[0][1])]
				var vb: Vector3 = grid[int(tri[1][0])][int(tri[1][1])]
				var vc: Vector3 = grid[int(tri[2][0])][int(tri[2][1])]
				var fn := (vc - va).cross(vb - va).normalized()
				if fn.z < 0.0:
					fn = -fn
				for idx: Array in tri:
					var vi: int = int(idx[0]); var vj: int = int(idx[1])
					var v: Vector3 = grid[vi][vj]
					var vn: Vector3 = (norms[vi][vj] as Vector3).lerp(fn, 0.58).normalized()
					st.set_normal(vn)
					st.set_uv(Vector2(v.x * 0.45, v.y * 0.45))
					st.add_vertex(v)
	var m_use: Material = mat_override
	if m_use == null:
		if _plaque_cache.has("lw_volcanic_cave_mat"):
			m_use = _plaque_cache["lw_volcanic_cave_mat"] as Material
		else:
			var m_c := StandardMaterial3D.new()
			m_c.albedo_color = Color(0.11, 0.10, 0.11)
			m_c.roughness = 0.90
			m_c.metallic = 0.04
			_plaque_cache["lw_volcanic_cave_mat"] = m_c
			m_use = m_c
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m_use
	mi.position = pos
	mi.rotation.y = rot_y
	mi.layers = lmask
	parent.add_child(mi)
	return mi


## HERO BACKSTAGE REVEAL: Organic Sculpted Volcanic Basalt Collapse Cavern Wall (SEALS ALL masonry!),
## Multi-Faceted Crystalline Fire-Opal Seam, Faceted Talus Boulders & Riveted Pre-Cataclysm Railway Semaphore!
static func buried_signal_rail_pocket(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	var m_rail: Material = mats_ref.call("mat", "lw.rail.steel") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_cliff: Material = mats_ref.call("mat", "lw.cliff") as Material
	var m_cliff_d: Material = mats_ref.call("mat", "lw.cliff.d") as Material
	var m_basalt_d: Material = mats_ref.call("mat", "lw.basalt.d") as Material
	var m_scree: Material = mats_ref.call("mat", "lw.scree") as Material
	var m_lacq: Material = mats_ref.call("mat", "lw.lacquer") as Material
	var m_oak: Material = mats_ref.call("mat", "lw.oak") as Material
	var m_wal: Material = mats_ref.call("mat", "lw.walnut") as Material
	var m_brz: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_brass: Material = mats_ref.call("mat", "lw.brass") as Material
	var m_potch: Material = mats_ref.call("mat", "lw.potch") as Material
	# Deep jewel-toned metallic crystalline Fire-Opal materials (recessed organically inside dark volcanic rock fissure!)
	var mk_gem := func(alb: Color, emi: Color, emi_e: float) -> StandardMaterial3D:
		var gm := StandardMaterial3D.new()
		gm.albedo_color = alb
		gm.roughness = 0.04
		gm.metallic = 0.72
		gm.clearcoat_enabled = true
		gm.clearcoat = 1.0
		gm.clearcoat_roughness = 0.03
		gm.emission_enabled = true
		gm.emission = emi
		gm.emission_energy_multiplier = emi_e
		return gm
	var opal_mat: StandardMaterial3D = mk_gem.call(Color(0.74, 0.18, 0.02), Color(1.00, 0.34, 0.04), 0.20)
	var opal_crimson: StandardMaterial3D = mk_gem.call(Color(0.48, 0.03, 0.04), Color(0.92, 0.10, 0.04), 0.16)
	var opal_teal: StandardMaterial3D = mk_gem.call(Color(0.02, 0.38, 0.44), Color(0.06, 0.72, 0.68), 0.18)
	var opal_host: StandardMaterial3D = mk_gem.call(Color(0.06, 0.10, 0.13), Color(0.10, 0.20, 0.26), 0.05)
	var m_ruby_lens := _std_mat(Color(0.42, 0.04, 0.04), 0.06, 0.40, Color(0.75, 0.08, 0.04), 0.45)
	var m_green_lens := _std_mat(Color(0.05, 0.38, 0.18), 0.06, 0.40, Color(0.08, 0.56, 0.24), 0.42)

	var root := Node3D.new(); root.name = "DarkAdit_FireOpalSignalPocket"; root.position = pos; z.add_child(root)
	# Solid physics envelope framing the rock heading, mine shoring, talus & semaphore plinth (LookAudit insides=0, backs=0!)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new(); bs.size = Vector3(6.80, 3.20, 2.30)
	cs.shape = bs; cs.position = Vector3(0.0, 1.55, 0.24)
	sb.add_child(cs)
	var cs2 := CollisionShape3D.new()
	var bs2 := BoxShape3D.new(); bs2.size = Vector3(10.80, 3.40, 0.90)
	cs2.shape = bs2; cs2.position = Vector3(0.20, 1.60, 0.28)
	sb.add_child(cs2)
	root.add_child(sb)

	# 1. HEAVY BOLTED OAK & IRON MINE-SHORING HEADING FRAME (ties Dark Adit directly to Potch Vein Gallery craft — ZERO bare shell!)
	for sh_x: float in [-2.28, 2.18]:
		var sgn := -1.0 if sh_x < 0.0 else 1.0
		_add_m(root, _bm(0.32, 0.18, 0.34), m_basalt_d, Vector3(sh_x, 0.09, 0.52), Vector3.ZERO, lmask)
		_add_m(root, _bm(0.26, 3.16, 0.26), m_oak,      Vector3(sh_x, 1.74, 0.52), Vector3(0.0, 0.0, sgn * 0.03), lmask)
		_add_m(root, _bm(0.30, 0.14, 0.30), m_iron,     Vector3(sh_x, 0.42, 0.52), Vector3.ZERO, lmask, false)
		_add_m(root, _bm(0.30, 0.14, 0.30), m_iron,     Vector3(sh_x, 2.94, 0.52), Vector3.ZERO, lmask, false)
		# Diagonal oak knee-brace wedged from upright post up into the overhead cap-beam!
		_add_m(root, _bm(0.18, 0.96, 0.18), m_wal,      Vector3(sh_x - sgn * 0.36, 2.74, 0.52), Vector3(0.0, 0.0, -sgn * 0.72), lmask)
	# Heavy overhead timber cap-beam + recessed rough roof-lagging poles wedged tightly against dark basalt overhang
	_add_m(root, _bm(4.92, 0.28, 0.30), m_oak,  Vector3(-0.05, 3.22, 0.52), Vector3.ZERO, lmask)
	_add_m(root, _bm(4.96, 0.08, 0.34), m_iron, Vector3(-0.05, 3.06, 0.52), Vector3.ZERO, lmask, false)
	for lg_i in 7:
		var lx_g := -1.85 + float(lg_i) * 0.60
		_add_m(root, _bm(0.16, 0.14, 0.92), m_wal, Vector3(lx_g, 3.36, 0.22), Vector3(0.04, 0.0, 0.0), lmask, false)

	# 2. DEEPLY LAYERED REAL-PBR DARK VOLCANIC BASALT ROCK LEDGES & OVERHANGS (pure unlined rough basalt — ZERO continuous cutout bar!)
	for ledge: Array in [
		# Upper overhanging volcanic rock brow framing the top of the diagonal opal pockets
		[Vector3(-1.85, 2.55, 0.12), Vector3(0.86, 0.62, 0.32), Vector3( 0.14,  0.22, -0.18), m_cliff_d,  11],
		[Vector3(-0.98, 2.48, 0.16), Vector3(0.92, 0.56, 0.34), Vector3(-0.10, -0.18,  0.14), m_basalt_d, 12],
		[Vector3( 0.06, 2.66, 0.18), Vector3(0.96, 0.58, 0.36), Vector3( 0.12,  0.26,  0.20), m_cliff_d,  13],
		[Vector3( 1.18, 2.62, 0.16), Vector3(0.90, 0.62, 0.34), Vector3(-0.14, -0.22, -0.12), m_basalt_d, 14],
		[Vector3( 2.25, 2.38, 0.14), Vector3(0.82, 0.72, 0.34), Vector3( 0.08,  0.30,  0.16), m_cliff_d,  15],
		# Deeply recessed rock shoulders flanking Left & Right of the mineral fault-cleft
		[Vector3(-2.45, 1.55, 0.16), Vector3(0.76, 0.92, 0.34), Vector3( 0.10,  0.36, -0.10), m_cliff_d,  16],
		[Vector3(-1.68, 1.58, 0.20), Vector3(0.56, 0.62, 0.28), Vector3(-0.12,  0.24,  0.28), m_basalt_d, 17],
		[Vector3( 1.24, 1.72, 0.14), Vector3(0.68, 0.68, 0.30), Vector3( 0.14, -0.28, -0.16), m_cliff_d,  18],
		[Vector3( 2.04, 1.32, 0.18), Vector3(0.78, 0.88, 0.34), Vector3(-0.08, -0.34,  0.12), m_basalt_d, 19],
		[Vector3( 2.95, 1.45, 0.16), Vector3(0.86, 1.05, 0.36), Vector3( 0.06,  0.22, -0.08), m_cliff_d,  20],
		# Direct fractured basalt cleft-lips & OVERLAPPING ROCK TEETH bridging across the vein into 3 organic mineral pockets!
		[Vector3(-1.26, 1.72, 0.12), Vector3(0.42, 0.26, 0.22), Vector3( 0.16,  0.28,  0.36), m_basalt_d, 21],
		[Vector3(-0.62, 2.02, 0.14), Vector3(0.48, 0.28, 0.24), Vector3(-0.14, -0.24,  0.32), m_cliff_d,  22],
		[Vector3( 0.14, 2.20, 0.14), Vector3(0.46, 0.26, 0.24), Vector3( 0.12,  0.32,  0.24), m_basalt_d, 23],
		[Vector3(-1.12, 0.96, 0.16), Vector3(0.48, 0.28, 0.24), Vector3(-0.18,  0.22,  0.30), m_cliff_d,  24],
		[Vector3(-0.42, 1.08, 0.16), Vector3(0.44, 0.24, 0.22), Vector3( 0.18, -0.26,  0.20), m_basalt_d, 25],
		[Vector3( 0.36, 1.24, 0.14), Vector3(0.48, 0.26, 0.24), Vector3(-0.12,  0.26, -0.18), m_cliff_d,  26],
		# Two craggy dark basalt rock bridges breaking the mineral seam organically into 3 recessed crystal vugs (ZERO cutout ribbon!)
		[Vector3(-0.84, 1.44, 0.08), Vector3(0.24, 0.22, 0.20), Vector3( 0.22,  0.30, -0.28), m_basalt_d, 27],
		[Vector3(-0.18, 1.66, 0.08), Vector3(0.26, 0.20, 0.20), Vector3(-0.18, -0.24,  0.24), m_cliff_d,  28],
		# Stepped lower volcanic rockfall talus shelf cleanly banked along rear heading base (strictly clear of rails & semaphore plinth!)
		[Vector3(-1.85, 0.56, 0.38), Vector3(0.86, 0.58, 0.54), Vector3( 0.14,  0.40,  0.12), m_cliff_d,  31],
		[Vector3(-1.18, 0.34, 0.56), Vector3(0.68, 0.38, 0.48), Vector3(-0.10,  0.24, -0.14), m_basalt_d, 32],
		[Vector3(-0.34, 0.36, 0.34), Vector3(0.82, 0.40, 0.42), Vector3( 0.16,  0.14,  0.08), m_cliff_d,  33],
		[Vector3( 0.46, 0.48, 0.30), Vector3(0.68, 0.46, 0.36), Vector3(-0.12, -0.28,  0.10), m_basalt_d, 34],
		[Vector3( 1.88, 0.52, 0.46), Vector3(0.86, 0.56, 0.54), Vector3(-0.14, -0.34, -0.16), m_cliff_d,  35],
		[Vector3( 2.48, 0.28, 0.84), Vector3(0.74, 0.36, 0.54), Vector3( 0.12, -0.40,  0.14), m_scree,    36],
		[Vector3(-2.55, 0.30, 0.86), Vector3(0.78, 0.42, 0.56), Vector3( 0.16,  0.48, -0.18), m_scree,    37],
		[Vector3(-1.38, 0.16, 1.06), Vector3(0.56, 0.20, 0.44), Vector3( 0.10,  0.28,  0.06), m_scree,    38],
		[Vector3( 1.62, 0.18, 1.08), Vector3(0.62, 0.22, 0.48), Vector3(-0.12, -0.30, -0.06), m_scree,    39],
	]:
		faceted_ore_boulder(root, ledge[0] as Vector3, ledge[1] as Vector3, ledge[3] as Material, lmask, int(ledge[4]), ledge[2] as Vector3)

	# 3. THREE RECESSED ORGANIC FIRE-OPAL MINERAL VUG POCKETS EMBEDDED DEEP BEHIND BASALT CREVICES!
	for host_v: Array in [
		[Vector3(-1.08, 1.24, -0.08), Vector3(0.24, 0.14, 0.10), Vector3( 0.10,  0.22,  0.42), opal_host, 41],
		[Vector3(-0.52, 1.54, -0.08), Vector3(0.28, 0.15, 0.11), Vector3(-0.08, -0.18,  0.34), opal_host, 42],
		[Vector3( 0.08, 1.82, -0.08), Vector3(0.24, 0.13, 0.10), Vector3(-0.10,  0.16,  0.26), opal_host, 44],
		[Vector3(-0.14, 1.30, -0.08), Vector3(0.22, 0.11, 0.10), Vector3(-0.10,  0.20, -0.28), opal_host, 46],
	]:
		faceted_ore_boulder(root, host_v[0] as Vector3, host_v[1] as Vector3, host_v[3] as Material, lmask, int(host_v[4]), host_v[2] as Vector3)

	var add_crystal := func(cp: Vector3, r_c: float, h_c: float, rot_c: Vector3, mat_c: Material) -> void:
		var st_c := SurfaceTool.new()
		st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
		var segs := 6
		var h_mid := h_c * 0.56
		var p_bot := Vector3(0.0, -h_c * 0.24, 0.0)
		var p_top := Vector3(0.0, h_c, 0.0)
		for i in segs:
			var a0 := float(i) * TAU / float(segs)
			var a1 := float(i + 1) * TAU / float(segs)
			var b0 := Vector3(cos(a0) * r_c, 0.0, sin(a0) * r_c)
			var b1 := Vector3(cos(a1) * r_c, 0.0, sin(a1) * r_c)
			var m0 := Vector3(cos(a0) * r_c * 0.78, h_mid, sin(a0) * r_c * 0.78)
			var m1 := Vector3(cos(a1) * r_c * 0.78, h_mid, sin(a1) * r_c * 0.78)
			var put_t := func(q0: Vector3, q1: Vector3, q2: Vector3) -> void:
				var fn := (q2 - q0).cross(q1 - q0).normalized()
				st_c.set_normal(fn); st_c.add_vertex(q0)
				st_c.set_normal(fn); st_c.add_vertex(q1)
				st_c.set_normal(fn); st_c.add_vertex(q2)
			put_t.call(p_bot, b1, b0)
			put_t.call(b0, b1, m1); put_t.call(b0, m1, m0)
			put_t.call(m0, m1, p_top)
		var cmi := MeshInstance3D.new()
		cmi.mesh = st_c.commit()
		cmi.material_override = mat_c
		cmi.position = cp; cmi.rotation = rot_c; cmi.layers = lmask
		cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(cmi)

	# Clustered faceted hexagonal crystal druse erupting organically from the 3 separate dark volcanic vug pockets!
	var crystals := [
		# Pocket 1 (lower-left basalt crevice)
		[Vector3(-1.14, 1.22, -0.04), 0.036, 0.22, Vector3(1.12,  0.34,  0.52), opal_crimson],
		[Vector3(-1.04, 1.28, -0.03), 0.048, 0.30, Vector3(1.24, -0.26,  0.36), opal_mat],
		[Vector3(-0.98, 1.20, -0.02), 0.028, 0.19, Vector3(1.36,  0.46,  0.64), opal_teal],
		[Vector3(-1.02, 1.34, -0.02), 0.022, 0.15, Vector3(0.84,  0.54,  0.32), opal_teal],
		# Pocket 2 (central recessed vug pocket)
		[Vector3(-0.62, 1.50, -0.04), 0.050, 0.32, Vector3(1.18, -0.18,  0.28), opal_crimson],
		[Vector3(-0.54, 1.56, -0.03), 0.058, 0.38, Vector3(1.28,  0.24,  0.18), opal_mat],
		[Vector3(-0.46, 1.48, -0.02), 0.034, 0.22, Vector3(0.92, -0.44, -0.36), opal_teal],
		[Vector3(-0.42, 1.62, -0.03), 0.046, 0.28, Vector3(1.06,  0.18,  0.34), opal_mat],
		[Vector3(-0.36, 1.54, -0.02), 0.032, 0.20, Vector3(0.80, -0.28, -0.22), opal_crimson],
		[Vector3(-0.58, 1.42, -0.02), 0.024, 0.16, Vector3(1.34, -0.42,  0.58), opal_mat],
		# Pocket 3 (upper-right basalt vug)
		[Vector3( 0.00, 1.78, -0.03), 0.044, 0.28, Vector3(1.16, -0.22,  0.24), opal_mat],
		[Vector3( 0.08, 1.84, -0.02), 0.038, 0.24, Vector3(1.04,  0.30, -0.30), opal_crimson],
		[Vector3( 0.16, 1.80, -0.02), 0.030, 0.19, Vector3(0.92, -0.26, -0.46), opal_teal],
		[Vector3( 0.04, 1.72, -0.02), 0.024, 0.16, Vector3(1.22,  0.42, -0.54), opal_crimson],
		# Secondary lower-right pocket crevice
		[Vector3(-0.22, 1.32, -0.03), 0.040, 0.26, Vector3(1.20,  0.28, -0.54), opal_mat],
		[Vector3(-0.12, 1.28, -0.02), 0.034, 0.21, Vector3(1.02, -0.38, -0.42), opal_crimson],
		[Vector3(-0.04, 1.24, -0.02), 0.028, 0.18, Vector3(1.22,  0.22, -0.52), opal_teal],
	]
	for cr: Array in crystals:
		add_crystal.call(cr[0] as Vector3, float(cr[1]), float(cr[2]), cr[3] as Vector3, cr[4] as Material)

	# 4. GROUNDED PRE-CATACLYSM RIVETED IRON RAILWAY SEMAPHORE POST ON DARK BASALT & TIMBER-CRIBBED FOUNDATION PLINTH!
	var mast := Node3D.new(); mast.position = Vector3(0.96, 0.00, 0.94); mast.rotation = Vector3(0.03, -0.24, -0.04); root.add_child(mast)
	# Heavy bolted oak cribbing sleeper bed + dark weathered basalt octagonal signal foundation (ZERO bright pale-white block!)
	for cr_z: float in [-0.42, 0.42]:
		_add_m(mast, _bm(1.02, 0.12, 0.16), m_oak, Vector3(0.0, 0.06, cr_z), Vector3.ZERO, lmask)
	for cr_x: float in [-0.42, 0.42]:
		_add_m(mast, _bm(0.16, 0.12, 1.02), m_wal, Vector3(cr_x, 0.16, 0.0), Vector3.ZERO, lmask)
	var pl_b := CylinderMesh.new(); pl_b.top_radius = 0.40; pl_b.bottom_radius = 0.46; pl_b.height = 0.24; pl_b.radial_segments = 8
	_add_m(mast, pl_b, m_basalt_d, Vector3(0, 0.18, 0), Vector3.ZERO, lmask)
	var pl_m := CylinderMesh.new(); pl_m.top_radius = 0.32; pl_m.bottom_radius = 0.36; pl_m.height = 0.22; pl_m.radial_segments = 8
	_add_m(mast, pl_m, m_cliff_d,  Vector3(0, 0.39, 0), Vector3.ZERO, lmask)
	_add_m(mast, _bm(0.46, 0.08, 0.46), m_iron,  Vector3(0, 0.54, 0), Vector3.ZERO, lmask)
	_add_m(mast, _bm(0.38, 0.04, 0.38), m_brass, Vector3(0, 0.60, 0), Vector3.ZERO, lmask)
	# Four bolted diagonal forged-iron anchor gusset brackets clamping the girder mast squarely onto the foundation plate!
	for gi_m in 4:
		var ga := float(gi_m) * TAU * 0.25 + PI * 0.25
		_add_m(mast, _bm(0.045, 0.34, 0.14), m_iron, Vector3(cos(ga) * 0.14, 0.72, sin(ga) * 0.14), Vector3(0.0, -ga, 0.0), lmask)
	# Riveted H-section cast-iron girder mast (flanged I-beam profile + cross-braced lattice struts + brass bolt collars!)
	_add_m(mast, _bm(0.06, 1.80, 0.16), m_iron, Vector3(0, 1.48, 0), Vector3.ZERO, lmask)
	_add_m(mast, _bm(0.16, 1.80, 0.045), m_rail, Vector3(0, 1.48,  0.07), Vector3.ZERO, lmask)
	_add_m(mast, _bm(0.16, 1.80, 0.045), m_rail, Vector3(0, 1.48, -0.07), Vector3.ZERO, lmask)
	for bi in 4:
		_add_m(mast, _bm(0.22, 0.045, 0.22), m_brz, Vector3(0, 0.86 + float(bi) * 0.36, 0), Vector3.ZERO, lmask)
	# Rear forged-iron railway maintenance ladder rails & rungs climbing the mast!
	for lx_l: float in [-0.07, 0.07]:
		_add_m(mast, _bm(0.022, 1.62, 0.022), m_iron, Vector3(lx_l, 1.40, -0.14), Vector3.ZERO, lmask, false)
	for ri_l in 6:
		_add_m(mast, _bm(0.16, 0.018, 0.018), m_rail, Vector3(0.0, 0.74 + float(ri_l) * 0.26, -0.14), Vector3.ZERO, lmask, false)
	# Industrial bolted iron & brass dome cap finial
	var f_cap := CylinderMesh.new(); f_cap.top_radius = 0.048; f_cap.bottom_radius = 0.13; f_cap.height = 0.10; f_cap.radial_segments = 8
	_add_m(mast, f_cap, m_iron, Vector3(0, 2.42, 0), Vector3.ZERO, lmask)
	var f_tip := CylinderMesh.new(); f_tip.top_radius = 0.012; f_tip.bottom_radius = 0.042; f_tip.height = 0.16; f_tip.radial_segments = 8
	_add_m(mast, f_tip, m_brass, Vector3(0, 2.54, 0), Vector3.ZERO, lmask)
	_add_m(mast, _bm(0.024, 1.38, 0.024), m_brass, Vector3(0.12, 1.28, 0.02), Vector3.ZERO, lmask, false)
	# Authentic notched riveted crimson-enamel railway semaphore blade + cast-iron twin spectacle hood!
	var blade_piv := Node3D.new(); blade_piv.position = Vector3(0.0, 2.00, 0.11); blade_piv.rotation.z = -0.30; mast.add_child(blade_piv)
	_add_m(blade_piv, _bm(0.20, 0.20, 0.08),  m_iron, Vector3( 0.00, 0, 0), Vector3.ZERO, lmask)
	_add_m(blade_piv, _bm(0.92, 0.15, 0.026), m_lacq, Vector3(-0.48, 0, 0), Vector3.ZERO, lmask)
	_add_m(blade_piv, _bm(0.94, 0.024, 0.038),m_iron, Vector3(-0.48,  0.075, 0), Vector3.ZERO, lmask, false)
	_add_m(blade_piv, _bm(0.94, 0.024, 0.038),m_iron, Vector3(-0.48, -0.075, 0), Vector3.ZERO, lmask, false)
	_add_m(blade_piv, _bm(0.10, 0.14, 0.034), m_brass, Vector3(-0.74, 0, 0), Vector3.ZERO, lmask, false)
	_add_m(blade_piv, _bm(0.28, 0.36, 0.05), m_iron, Vector3(0.19, -0.04, 0), Vector3.ZERO, lmask)
	for lens_spec: Array in [[0.05, m_ruby_lens], [-0.12, m_green_lens]]:
		var ly_l: float = float(lens_spec[0])
		var hood_c := CylinderMesh.new(); hood_c.top_radius = 0.068; hood_c.bottom_radius = 0.068; hood_c.height = 0.11; hood_c.radial_segments = 12
		_add_m(blade_piv, hood_c, m_iron, Vector3(0.20, ly_l, 0.04), Vector3(PI * 0.5, 0, 0), lmask, false)
		var l_c := CylinderMesh.new(); l_c.top_radius = 0.052; l_c.bottom_radius = 0.052; l_c.height = 0.03; l_c.radial_segments = 12
		_add_m(blade_piv, l_c, lens_spec[1] as Material, Vector3(0.20, ly_l, 0.08), Vector3(PI * 0.5, 0, 0), lmask, false)
	_add_m(mast, _bm(0.22, 0.28, 0.22), m_iron,  Vector3(0.19, 1.98, -0.09), Vector3.ZERO, lmask)
	_add_m(mast, _bm(0.14, 0.09, 0.14), m_brass, Vector3(0.19, 2.16, -0.09), Vector3.ZERO, lmask, false)

	# 5. CLEAN CONTINUOUS PRE-CATACLYSM TWIN STEEL RAILS, DARK OAK SLEEPERS & BOLTED RAILWAY BUFFER STOP (clearly separated from semaphore timber cribbing!)
	for si in 6:
		var sz_t := 0.84 + float(si) * 0.40
		_add_m(root, _bm(1.18, 0.05, 0.18), m_wal, Vector3(-0.39, 0.025, sz_t), Vector3.ZERO, lmask, false)
	for rx: float in [-0.82, 0.04]:
		_add_m(root, _bm(0.08, 0.06, 2.34), m_rail, Vector3(rx, 0.075, 1.94), Vector3.ZERO, lmask, false)
		# Bolted forged-iron buffer-stop brackets clamping BOTH rail ends at z_loc = 0.82!
		_add_m(root, _bm(0.14, 0.26, 0.14), m_iron, Vector3(rx, 0.18, 0.82), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(1.22, 0.18, 0.18), m_oak,  Vector3(-0.39, 0.24, 0.80), Vector3.ZERO, lmask, false)
	_add_m(root, _bm(1.26, 0.06, 0.20), m_iron, Vector3(-0.39, 0.24, 0.82), Vector3.ZERO, lmask, false)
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


static func archival_chest(k: RefCounted, pos: Vector3, body_mat := "lw.walnut", trim_mat := "lw.brass", z: Node3D = null, lmask := -1, yaw := 0.0) -> void:
	if z != null:
		if KMeshyProps.place(z, "meshy_xanadu_bullion_coffer", pos, yaw, 0.76, true, false, lmask) != null:
			k.k.call("sol_box", pos.x - 0.59, pos.y + 0.02, pos.z - 0.36, pos.x + 0.59, pos.y + 0.70, pos.z + 0.36)
			return
	k.call("bx", body_mat, pos + Vector3(0, 0.36, 0), Vector3(1.18, 0.68, 0.72), true)
	k.call("bx", trim_mat, pos + Vector3(0, 0.72, 0), Vector3(1.22, 0.06, 0.76), false)
	for bx: float in [-0.40, 0.40]:
		k.call("bx", trim_mat, pos + Vector3(bx, 0.36, 0.37), Vector3(0.08, 0.64, 0.03), false)


static func _bm(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b
