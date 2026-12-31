extends RefCounted
## BESPOKE SCULPTED ARCHITECTURAL, LITURGICAL, SHANG-BRONZE TROPHY & HELIOGRAPH PROPS
## FOR SEKRIḌ CRIMSON MONASTERY & VICTORY SHRINE (2026-12-30).
##
## STRICT INVARIANTS:
##   1. kit.cyl() is ALWAYS vertical Y-axis (horizontal bars/rods use kit.bx or oriented MeshInstance3D).
##   2. ZERO English prose in 3D geometry (num_plaque accepts pure degree digits only).
##   3. STRICT LIZARDMAN TROPHY CANON in all shang_*/nephrite_*/lacquer_*/basalt_* builders:
##      ZERO iron/steel, ZERO cloth/banners/flags, ZERO drums — ONLY Shang bronze (sk.bronze.v/c/d),
##      carved basalt/obsidian & dark green nephrite (sk.basalt/sk.obsidian/sk.nephrite),
##      crimson/black lacquered wood (sk.lacq.r/sk.lacq.b), and carved bone/carapace (sk.bone)!

## Soft Additive Fresnel Volumetric Sun-Shaft / Light-Chute / Heliograph Beam Shader (ZERO hard silhouette cones!)
static var _vol_beam_shader: Shader = null

static func volumetric_beam_mat(col: Color, strength := 1.0) -> ShaderMaterial:
	if _vol_beam_shader == null:
		_vol_beam_shader = Shader.new()
		_vol_beam_shader.code = """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;
uniform vec3 u_color = vec3(1.0, 0.78, 0.42);
uniform float u_strength = 1.0;
void fragment() {
	float ndv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fres = pow(ndv, 2.35);
	float v_fade = smoothstep(0.0, 0.22, UV.y) * smoothstep(1.0, 0.14, UV.y);
	float shimmer = 0.88 + 0.12 * sin(UV.x * 18.84955 + UV.y * 9.0);
	float a = clamp(fres * v_fade * shimmer * 0.24 * u_strength, 0.0, 0.46);
	ALBEDO = u_color;
	ALPHA = a;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _vol_beam_shader
	sm.set_shader_parameter("u_color", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("u_strength", strength)
	return sm


## Sculpted Terracotta Temple Planter Urn with Gracefully Splayed Tropical Palm Fronds!
static func palm_urn(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var urn_p: Array[Vector2] = [
		Vector2(0.36, 0.00), Vector2(0.46, 0.12), Vector2(0.42, 0.24),
		Vector2(0.58, 0.56), Vector2(0.56, 0.78), Vector2(0.64, 0.88),
		Vector2(0.50, 0.90), Vector2(0.44, 0.74),
	]
	k.call("lathe_at", "sk.terra", Vector2(pos.x, pos.z), urn_p, 16, pos.y - 0.02)
	k.call("cyl", "sk.gilt", pos + Vector3(0.0, 0.88, 0.0), 0.62, 0.04, 16, false)
	k.call("cyl", "sk.bark", pos + Vector3(0.0, 0.82, 0.0), 0.42, 0.08, 12, false)
	k.k.call("sol_cyl", pos, 0.58, 0.92)
	var m_l1: Material = mats_ref.call("mat", "sk.leaf") as Material
	var m_l2: Material = mats_ref.call("mat", "sk.leaf.d") as Material
	# Two tiers of gracefully arching tapered palm fronds radiating outward from the urn heart
	for tier in 2:
		var n_f := 8 if tier == 0 else 6
		var tilt := 0.76 if tier == 0 else 0.42
		var len_f := 1.18 if tier == 0 else 0.86
		var y_base := 1.06 if tier == 0 else 1.24
		for fi in n_f:
			var a := float(fi) * TAU / float(n_f) + float(tier) * 0.48
			var blade := MeshInstance3D.new()
			var bm := BoxMesh.new(); bm.size = Vector3(0.24 if tier == 0 else 0.18, 0.025, len_f)
			blade.mesh = bm; blade.material_override = m_l1 if (fi + tier) % 2 == 0 else m_l2
			var rad := len_f * 0.42 * sin(tilt)
			blade.position = pos + Vector3(sin(a) * rad, y_base + len_f * 0.36 * cos(tilt), cos(a) * rad)
			blade.rotation = Vector3(-tilt, a, 0.0)
			blade.layers = lmask
			z.add_child(blade)
			# Drooping outer frond tip
			var tip := MeshInstance3D.new()
			var tm := BoxMesh.new(); tm.size = Vector3(0.14, 0.02, len_f * 0.46)
			tip.mesh = tm; tip.material_override = m_l2
			var rad2 := rad + len_f * 0.46 * sin(tilt + 0.45)
			tip.position = pos + Vector3(sin(a) * rad2, y_base + len_f * 0.56 * cos(tilt) - 0.14, cos(a) * rad2)
			tip.rotation = Vector3(-(tilt + 0.58), a, 0.0)
			tip.layers = lmask
			z.add_child(tip)


## Slender Three-Legged Cast-Bronze Tripod Fire Brazier with Glowing Charcoal Embers (replaces bulky cylinders!)
static func bronze_tripod_brazier(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var m_bd: Material = mats_ref.call("mat", "sk.bronze.d") as Material
	var m_bc: Material = mats_ref.call("mat", "sk.bronze.c") as Material
	# Three slender splayed cast-bronze tripod legs + stabilizing ring
	for li in 3:
		var a := float(li) * TAU / 3.0 + 0.35
		var leg := MeshInstance3D.new()
		var lcm := CylinderMesh.new(); lcm.top_radius = 0.024; lcm.bottom_radius = 0.032; lcm.height = 0.94; lcm.radial_segments = 8
		leg.mesh = lcm; leg.material_override = m_bd
		leg.position = pos + Vector3(cos(a) * 0.22, 0.45, sin(a) * 0.22)
		leg.rotation = Vector3(sin(a) * 0.16, 0.0, -cos(a) * 0.16)
		leg.layers = lmask
		z.add_child(leg)
		# Small bronze paw foot
		k.call("cyl", "sk.bronze.c", pos + Vector3(cos(a) * 0.29, 0.03, sin(a) * 0.29), 0.055, 0.06, 8, false)
	var ring := MeshInstance3D.new()
	var rtm := TorusMesh.new(); rtm.inner_radius = 0.20; rtm.outer_radius = 0.235; rtm.rings = 16
	ring.mesh = rtm; ring.material_override = m_bc; ring.position = pos + Vector3(0.0, 0.34, 0.0); ring.layers = lmask
	z.add_child(ring)
	# Wide hammered cast-bronze fire-basin & glowing amber charcoal bed
	var bowl_p: Array[Vector2] = [
		Vector2(0.08, 0.00), Vector2(0.24, 0.08), Vector2(0.36, 0.22),
		Vector2(0.40, 0.26), Vector2(0.33, 0.28), Vector2(0.24, 0.16),
	]
	k.call("lathe_at", "sk.bronze.c", Vector2(pos.x, pos.z), bowl_p, 16, pos.y + 0.72)
	k.call("cyl", "sk.ember", pos + Vector3(0.0, 0.94, 0.0), 0.25, 0.08, 12, false)
	k.call("cyl", "sk.glow.candle", pos + Vector3(0.0, 1.00, 0.0), 0.11, 0.10, 8, false)
	k.k.call("sol_cyl", pos, 0.38, 1.00)


## Pure numeric azimuth/degree bronze plaque (ONLY digits "0", "90", "180", "270" — ZERO English!).
static func num_plaque(parent: Node3D, pos: Vector3, rot_deg: Vector3, txt: String, layer_mask: int, fg := Color(0.98, 0.86, 0.44), scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)
	var plate := MeshInstance3D.new()
	var pm := BoxMesh.new()
	var pw := (0.24 + 0.13 * float(txt.length())) * scale_k
	var ph := 0.24 * scale_k
	pm.size = Vector3(pw, ph, 0.028)
	plate.mesh = pm
	plate.layers = layer_mask
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.14, 0.09, 0.08)
	sm.metallic = 0.45
	sm.roughness = 0.42
	plate.material_override = sm
	root.add_child(plate)
	var rim := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(pw + 0.04, ph + 0.04, 0.018)
	rim.mesh = rm
	rim.position = Vector3(0.0, 0.0, -0.008)
	rim.layers = layer_mask
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.84, 0.64, 0.24)
	rmat.metallic = 0.84
	rmat.roughness = 0.28
	rim.material_override = rmat
	root.add_child(rim)
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.position = Vector3(0.0, 0.0, 0.020)
	lbl.pixel_size = 0.0040 * scale_k
	lbl.font_size = 42
	lbl.outline_size = 5
	lbl.modulate = fg
	lbl.outline_modulate = Color(0.05, 0.03, 0.03)
	lbl.shaded = false
	lbl.layers = layer_mask
	root.add_child(lbl)
	return root


## Sculpted Tropical Af Monsoon Banyan / Mango Tree with buttressed trunk & dense layered foliage!
static func monsoon_tree(k: RefCounted, pos: Vector3, scale_k := 1.0) -> void:
	var trunk_p: Array[Vector2] = [
		Vector2(0.46 * scale_k, 0.00),
		Vector2(0.32 * scale_k, 0.42 * scale_k),
		Vector2(0.24 * scale_k, 1.25 * scale_k),
		Vector2(0.22 * scale_k, 2.15 * scale_k),
		Vector2(0.34 * scale_k, 2.68 * scale_k),
		Vector2(0.20 * scale_k, 3.05 * scale_k),
	]
	k.call("lathe_at", "sk.bark", Vector2(pos.x, pos.z), trunk_p, 12, pos.y - 0.04)
	k.k.call("sol_cyl", pos, 0.34 * scale_k, 2.50 * scale_k)
	# Aerial banyan buttress roots anchored into soil
	for ri in 4:
		var a := float(ri) * TAU / 4.0 + 0.42
		var rp := pos + Vector3(cos(a) * 0.48 * scale_k, 0.92 * scale_k, sin(a) * 0.48 * scale_k)
		k.call("cyl", "sk.bark", rp, 0.065 * scale_k, 1.84 * scale_k, 6, false)
	var domes := [
		[Vector3( 0.00, 3.45,  0.00), 1.95, 1.48, "sk.leaf"],
		[Vector3( 1.25, 3.05,  0.42), 1.42, 1.16, "sk.leaf.d"],
		[Vector3(-1.22, 3.10, -0.40), 1.48, 1.22, "sk.leaf"],
		[Vector3( 0.36, 3.08, -1.18), 1.38, 1.14, "sk.leaf.d"],
		[Vector3(-0.42, 3.06,  1.15), 1.40, 1.16, "sk.leaf"],
		[Vector3( 0.56, 4.02,  0.24), 1.12, 0.96, "sk.leaf"],
		[Vector3(-0.54, 3.96, -0.28), 1.08, 0.94, "sk.leaf.d"],
		[Vector3( 0.04, 4.46,  0.02), 0.86, 0.78, "sk.leaf"],
	]
	for d: Array in domes:
		var off: Vector3 = (d[0] as Vector3) * scale_k
		var r: float = float(d[1]) * scale_k
		var h: float = float(d[2]) * scale_k
		var prof: Array[Vector2] = [
			Vector2(r * 0.22, 0.00), Vector2(r * 0.78, h * 0.18), Vector2(r * 1.00, h * 0.44),
			Vector2(r * 0.92, h * 0.72), Vector2(r * 0.62, h * 0.90), Vector2(r * 0.24, h * 0.98),
			Vector2(r * 0.05, h),
		]
		k.call("lathe_at", str(d[3]), Vector2(pos.x + off.x, pos.z + off.z), prof, 12, pos.y + off.y - h * 0.30)


## Qiblai Crimson Wadi Memorial Chorten (qb_chorten) + Cataract Pilgrims' Filtered Water-Jar!
static func wadi_chorten(k: RefCounted, pos: Vector3) -> void:
	# Stepped oxblood & chalk-limewash masonry podium
	k.call("bx", "sk.oxblood", pos + Vector3(0.0, 0.28, 0.0), Vector3(3.40, 0.56, 3.40), true)
	k.call("bx", "sk.lime",    pos + Vector3(0.0, 0.82, 0.0), Vector3(2.84, 0.52, 2.84), true)
	k.call("bx", "sk.saffron", pos + Vector3(0.0, 1.14, 0.0), Vector3(2.94, 0.12, 2.94), false)
	k.call("bx", "sk.crimson", pos + Vector3(0.0, 1.56, 0.0), Vector3(2.26, 0.72, 2.26), true)
	k.call("bx", "sk.teal",    pos + Vector3(0.0, 1.98, 0.0), Vector3(2.34, 0.14, 2.34), false)
	# Whitewashed dome (anda) + crimson-and-gilt stepped harmika spire
	var dome_p: Array[Vector2] = [
		Vector2(1.06, 0.00), Vector2(1.12, 0.36), Vector2(1.04, 0.82),
		Vector2(0.84, 1.26), Vector2(0.54, 1.54), Vector2(0.42, 1.66),
	]
	k.call("lathe_at", "sk.lime", Vector2(pos.x, pos.z), dome_p, 18, pos.y + 2.04)
	k.call("bx", "sk.crimson", pos + Vector3(0.0, 3.92, 0.0), Vector3(0.92, 0.52, 0.92), false)
	k.call("bx", "sk.saffron", pos + Vector3(0.0, 4.22, 0.0), Vector3(1.02, 0.10, 1.02), false)
	var spire_p: Array[Vector2] = [
		Vector2(0.44, 0.00), Vector2(0.36, 0.42), Vector2(0.28, 0.86),
		Vector2(0.20, 1.30), Vector2(0.12, 1.68), Vector2(0.24, 1.88),
		Vector2(0.10, 2.08), Vector2(0.03, 2.42),
	]
	k.call("lathe_at", "sk.gilt", Vector2(pos.x, pos.z), spire_p, 14, pos.y + 4.26)
	# Shaded Cataract Pilgrims' Terracotta Rainwater Filter-Jar beside East face of Chorten!
	var jp := pos + Vector3(2.25, 0.0, 0.45)
	k.call("cyl", "sk.sand.d", jp + Vector3(0.0, 0.22, 0.0), 0.52, 0.44, 12, true)
	var jar_p: Array[Vector2] = [
		Vector2(0.28, 0.00), Vector2(0.44, 0.24), Vector2(0.46, 0.52),
		Vector2(0.34, 0.74), Vector2(0.24, 0.86), Vector2(0.32, 0.94),
	]
	k.call("lathe_at", "sk.terra", Vector2(jp.x, jp.z), jar_p, 14, jp.y + 0.42)
	k.call("cyl", "sk.brass", jp + Vector3(0.0, 1.39, 0.0), 0.28, 0.06, 12, false)


## Tropical Passive Badgir Wind-Catcher Shaft rising cleanly above roof slabs!
static func badgir_shaft(k: RefCounted, pos: Vector3, base_y: float, top_y: float, w := 2.6) -> void:
	var h := maxf(2.4, top_y - base_y)
	var real_top := base_y + h
	k.call("bx", "sk.lime",    Vector3(pos.x, base_y + h * 0.5, pos.z), Vector3(w, h, w), true)
	k.call("bx", "sk.crimson", Vector3(pos.x, real_top - 0.55, pos.z), Vector3(w + 0.14, 0.42, w + 0.14), false)
	k.call("bx", "sk.saffron", Vector3(pos.x, real_top - 0.28, pos.z), Vector3(w + 0.24, 0.14, w + 0.24), false)
	# Recessed dark louver fins on all 4 wind-scoop faces
	for fi in 3:
		var o := (float(fi) - 1.0) * (w * 0.26)
		k.call("bx", "sk.teak", Vector3(pos.x + o, real_top - 1.25, pos.z + w * 0.52), Vector3(0.14, 1.15, 0.10), false)
		k.call("bx", "sk.teak", Vector3(pos.x + o, real_top - 1.25, pos.z - w * 0.52), Vector3(0.14, 1.15, 0.10), false)
		k.call("bx", "sk.teak", Vector3(pos.x + w * 0.52, real_top - 1.25, pos.z + o), Vector3(0.10, 1.15, 0.14), false)
		k.call("bx", "sk.teak", Vector3(pos.x - w * 0.52, real_top - 1.25, pos.z + o), Vector3(0.10, 1.15, 0.14), false)
	# Upturned red-tiled monsoon cap overlapping 4 cm onto shaft (ZERO coplanar!)
	k.call("bx", "sk.eave.red", Vector3(pos.x, real_top + 0.08, pos.z), Vector3(w + 0.72, 0.24, w + 0.72), false)
	k.call("bx", "sk.eave.red", Vector3(pos.x, real_top + 0.30, pos.z), Vector3(w + 0.16, 0.24, w + 0.16), false)


## Zone-Authentic Non-Shadow-Casting Pendant Lanterns ("crimson" | "bronze" | "tea") — ZERO iron!
static func hanging_lamp(z: Node3D, pos: Vector3, ceil_y: float, glow_mat := "sk.glow.candle", style := "crimson") -> void:
	var mats_ref: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))
	var root := Node3D.new()
	root.name = "HangingLamp_" + style
	root.position = pos
	z.add_child(root)
	var add_c := func(mkey: String, off: Vector3, r_top: float, r_bot: float, h: float, segs := 12) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var rod_h := maxf(0.24, ceil_y - (pos.y + 0.36))
	if style == "bronze":
		# Cast-bronze museum & crypt cage lantern (100% iron-free for trophy_reliquary & crypt!)
		add_c.call("sk.bronze.d", Vector3(0.0, 0.34 + rod_h * 0.5, 0.0), 0.022, 0.022, rod_h, 8)
		add_c.call("sk.bronze.c", Vector3(0.0, ceil_y - pos.y - 0.04, 0.0), 0.12, 0.14, 0.08, 10)
		add_c.call("sk.bronze.c", Vector3(0.0, 0.24, 0.0), 0.08, 0.26, 0.14, 8)
		add_c.call(glow_mat,      Vector3(0.0, 0.00, 0.0), 0.14, 0.12, 0.30, 10)
		for ri in 6:
			var ra := float(ri) * TAU / 6.0
			add_c.call("sk.bronze.d", Vector3(cos(ra) * 0.18, 0.0, sin(ra) * 0.18), 0.014, 0.014, 0.36, 6)
		add_c.call("sk.bronze.c", Vector3(0.0, -0.20, 0.0), 0.22, 0.12, 0.06, 8)
	elif style == "tea":
		# Carved monsoon-teak & brass lantern for Scriptorium, Tea Cloister & Refectory
		add_c.call("sk.brass",    Vector3(0.0, 0.34 + rod_h * 0.5, 0.0), 0.020, 0.020, rod_h, 8)
		add_c.call("sk.teak",     Vector3(0.0, ceil_y - pos.y - 0.04, 0.0), 0.12, 0.14, 0.08, 10)
		add_c.call("sk.teak",     Vector3(0.0, 0.26, 0.0), 0.10, 0.30, 0.14, 8)
		add_c.call(glow_mat,      Vector3(0.0, 0.02, 0.0), 0.18, 0.16, 0.32, 10)
		add_c.call("sk.brass",    Vector3(0.0, -0.18, 0.0), 0.20, 0.08, 0.08, 10)
	else:
		# Qiblai Crimson Temple Lotus & Gilt Chandelier Lantern (Dukhang & Kora Cloisters)
		add_c.call("sk.brass",    Vector3(0.0, 0.36 + rod_h * 0.5, 0.0), 0.026, 0.026, rod_h, 8)
		add_c.call("sk.gilt",     Vector3(0.0, ceil_y - pos.y - 0.05, 0.0), 0.18, 0.20, 0.10, 12)
		add_c.call("sk.crimson",  Vector3(0.0, 0.30, 0.0), 0.12, 0.36, 0.16, 12)
		add_c.call("sk.gilt",     Vector3(0.0, 0.20, 0.0), 0.38, 0.34, 0.06, 12)
		add_c.call(glow_mat,      Vector3(0.0, -0.02, 0.0), 0.22, 0.18, 0.38, 12)
		add_c.call("sk.gilt",     Vector3(0.0, -0.24, 0.0), 0.24, 0.10, 0.09, 12)
		add_c.call("sk.gilt",     Vector3(0.0, -0.34, 0.0), 0.06, 0.015, 0.14, 8)


## 16 m Inlaid Eight-Spoked Rayed-Eye Open-Kora Mandala & Central Ablution Fountain (staggered Y -> 0 coplanar!)
static func rayed_eye_mandala(k: RefCounted, z: Node3D, center: Vector3, lmask: int) -> Dictionary:
	# Outer travertine & saffron ring (r = 8.0 m, bottom -0.026, top +0.020 -> zero coplanar!)
	var r_out: Array[Vector2] = [Vector2(8.00, 0.00), Vector2(8.00, 0.046), Vector2(7.35, 0.046), Vector2(7.35, 0.00)]
	k.call("lathe_at", "sk.saffron", Vector2(center.x, center.z), r_out, 32, center.y - 0.026)
	# Crimson ring (r = 7.34..5.20 m, bottom -0.020, top +0.016 -> distinct top & bottom!)
	var r_crim: Array[Vector2] = [Vector2(7.34, 0.00), Vector2(7.34, 0.036), Vector2(5.20, 0.036), Vector2(5.20, 0.00)]
	k.call("lathe_at", "sk.crimson", Vector2(center.x, center.z), r_crim, 32, center.y - 0.020)
	# Teal inlaid inner iris ring (r = 5.18..3.40 m, bottom -0.014, top +0.024 -> distinct top & bottom!)
	var r_iris: Array[Vector2] = [Vector2(5.18, 0.00), Vector2(5.18, 0.038), Vector2(3.40, 0.038), Vector2(3.40, 0.00)]
	k.call("lathe_at", "sk.teal", Vector2(center.x, center.z), r_iris, 32, center.y - 0.014)
	# Eight radiating gilt-brass solar spokes (slightly proud at +0.032 m -> crisp geometric mandala!)
	var mats_ref: RefCounted = z.get("mats")
	var m_gilt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_saff: Material = mats_ref.call("mat", "sk.saffron") as Material
	for si in 8:
		var a := float(si) * TAU / 8.0
		var spoke := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(0.36, 0.026, 4.95)
		spoke.mesh = bm; spoke.material_override = m_gilt if si % 2 == 0 else m_saff
		spoke.position = center + Vector3(sin(a) * 5.25, 0.026, cos(a) * 5.25)
		spoke.rotation.y = a
		spoke.layers = lmask; spoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(spoke)
	# Central Unclosing-Eye Marble Ablution Fountain (r = 2.05 m kerb + shimmering rainwater, embedded 4 cm!)
	var kerb_p: Array[Vector2] = [
		Vector2(2.15, 0.00), Vector2(2.15, 0.60), Vector2(1.88, 0.66),
		Vector2(1.66, 0.60), Vector2(1.66, 0.20), Vector2(0.05, 0.20),
	]
	k.call("lathe_at", "sk.marble", Vector2(center.x, center.z), kerb_p, 24, center.y - 0.04)
	k.k.call("sol_cyl", center, 2.12, 0.64)
	# Central carved lotus-eye bronze spout column
	var sp_p: Array[Vector2] = [
		Vector2(0.46, 0.00), Vector2(0.34, 0.24), Vector2(0.24, 0.72),
		Vector2(0.42, 0.96), Vector2(0.28, 1.10), Vector2(0.14, 1.32), Vector2(0.05, 1.46),
	]
	k.call("lathe_at", "sk.brass", Vector2(center.x, center.z), sp_p, 14, center.y + 0.18)
	var water_mi := MeshInstance3D.new()
	var wcm := CylinderMesh.new(); wcm.top_radius = 1.68; wcm.bottom_radius = 1.68; wcm.height = 0.06; wcm.radial_segments = 24
	water_mi.mesh = wcm
	water_mi.material_override = mats_ref.call("mat", "sk.water.glow") as Material
	water_mi.position = center + Vector3(0.0, 0.44, 0.0)
	water_mi.layers = lmask; water_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(water_mi)
	return {"water": water_mi}


## Great Eight-Spoked Victory Prayer Wheel (2.8 m tall hammered brass & crimson lacquer — Cross-Zone Link #2!)
static func great_victory_wheel(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	# Carved sandstone & monsoon-teak cradle frame + crowned lotus finial cap seated solidly on crossbar!
	k.call("cyl", "sk.sand", pos + Vector3(0.0, 0.18, 0.0), 1.38, 0.36, 12, true)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sk.teak", pos + Vector3(sx * 1.18, 1.72, 0.0), Vector3(0.24, 3.04, 0.28), true)
		k.call("bx", "sk.gilt", pos + Vector3(sx * 1.18, 3.16, 0.0), Vector3(0.30, 0.14, 0.34), false)
	k.call("bx", "sk.teak", pos + Vector3(0.0, 3.24, 0.0), Vector3(2.68, 0.24, 0.34), false)
	k.call("bx", "sk.gilt", pos + Vector3(0.0, 3.40, 0.0), Vector3(2.82, 0.10, 0.40), false)
	# Seated lotus finial cap on top of crossbar (clean architectural termination!)
	var fin_p: Array[Vector2] = [Vector2(0.30, 0.00), Vector2(0.24, 0.10), Vector2(0.14, 0.22), Vector2(0.18, 0.32), Vector2(0.04, 0.56)]
	k.call("lathe_at", "sk.gilt", Vector2(pos.x, pos.z), fin_p, 14, pos.y + 3.43)
	# Small bronze bell striker chime mounted on the right upright (rings once per full revolution!)
	k.call("bx",  "sk.brass",    pos + Vector3(0.98, 2.74, 0.14), Vector3(0.32, 0.06, 0.06), false)
	k.call("cyl", "sk.bronze.c", pos + Vector3(0.88, 2.54, 0.14), 0.10, 0.24, 10, false)
	# Animated rotating bronze & crimson-lacquer prayer cylinder with 8 curved brass hand-turn handles!
	var spin := Node3D.new()
	spin.name = "GreatVictoryWheel"
	spin.position = pos + Vector3(0.0, 1.72, 0.0)
	z.add_child(spin)
	var add_c := func(mkey: String, off: Vector3, r: float, h: float, segs := 20) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = r; cm.bottom_radius = r; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		spin.add_child(mi)
	add_c.call("sk.brass",   Vector3(0.0, 0.0, 0.0), 0.10, 2.95, 12)
	add_c.call("sk.crimson", Vector3(0.0, 0.0, 0.0), 0.86, 1.98, 24)
	add_c.call("sk.gilt",    Vector3(0.0,  0.96, 0.0), 0.94, 0.14, 24)
	add_c.call("sk.gilt",    Vector3(0.0, -0.96, 0.0), 0.94, 0.14, 24)
	add_c.call("sk.band",    Vector3(0.0,  0.34, 0.0), 0.89, 0.28, 24)
	add_c.call("sk.band",    Vector3(0.0, -0.34, 0.0), 0.89, 0.28, 24)
	var m_gilt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_br: Material   = mats_ref.call("mat", "sk.brass") as Material
	for si in 8:
		var a := float(si) * TAU / 8.0
		var rib := MeshInstance3D.new()
		var rbm := BoxMesh.new(); rbm.size = Vector3(0.07, 1.88, 0.08)
		rib.mesh = rbm; rib.material_override = m_gilt
		rib.position = Vector3(cos(a) * 0.89, 0.0, sin(a) * 0.89)
		rib.rotation.y = -a; rib.layers = lmask
		spin.add_child(rib)
		# Projecting brass pilgrim hand-turn spin grip around the lower rim!
		var spoke := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(0.24, 0.05, 0.05)
		spoke.mesh = sbm; spoke.material_override = m_br
		spoke.position = Vector3(cos(a) * 0.98, -0.82, sin(a) * 0.98)
		spoke.rotation.y = -a; spoke.layers = lmask
		spin.add_child(spoke)
		var knob := MeshInstance3D.new()
		var kcm := CylinderMesh.new(); kcm.top_radius = 0.032; kcm.bottom_radius = 0.032; kcm.height = 0.22; kcm.radial_segments = 8
		knob.mesh = kcm; knob.material_override = m_gilt
		knob.position = Vector3(cos(a) * 1.09, -0.78, sin(a) * 1.09); knob.layers = lmask
		spin.add_child(knob)
	k.k.call("sol_cyl", pos + Vector3(0.0, 0.36, 0.0), 1.08, 2.30)
	return spin


## Bank of Spinning Copper Kora Prayer Wheels mounted inside shaded Watch-Cloister walls!
static func prayer_wheel_bank(k: RefCounted, z: Node3D, pos: Vector3, along_x: bool, count: int, lmask: int) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var mats_ref: RefCounted = z.get("mats")
	var m_cop: Material = mats_ref.call("mat", "sk.copper") as Material
	var m_gilt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var span := float(count) * 0.54
	var frame_sz := Vector3(span + 0.36, 0.16, 0.44) if along_x else Vector3(0.44, 0.16, span + 0.36)
	k.call("bx", "sk.teak", pos + Vector3(0.0, 0.72, 0.0), frame_sz, true)
	k.call("bx", "sk.teak", pos + Vector3(0.0, 1.72, 0.0), frame_sz, false)
	for ei: float in [-1.0, 1.0]:
		var ep := pos + (Vector3(ei * (span * 0.5 + 0.12), 0.90, 0.0) if along_x else Vector3(0.0, 0.90, ei * (span * 0.5 + 0.12)))
		k.call("bx", "sk.teak", ep, Vector3(0.16, 1.80, 0.34) if along_x else Vector3(0.34, 1.80, 0.16), true)
	for i in count:
		var u := (float(i) - float(count - 1) * 0.5) * 0.54
		var wp := pos + (Vector3(u, 1.22, 0.0) if along_x else Vector3(0.0, 1.22, u))
		var nd := Node3D.new()
		nd.position = wp
		z.add_child(nd)
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = 0.16; cm.bottom_radius = 0.16; cm.height = 0.62; cm.radial_segments = 12
		mi.mesh = cm; mi.material_override = m_cop; mi.layers = lmask
		nd.add_child(mi)
		for sy: float in [-0.30, 0.30]:
			var cap := MeshInstance3D.new()
			var ccm := CylinderMesh.new(); ccm.top_radius = 0.185; ccm.bottom_radius = 0.185; ccm.height = 0.05; ccm.radial_segments = 12
			cap.mesh = ccm; cap.position.y = sy; cap.material_override = m_gilt; cap.layers = lmask
			nd.add_child(cap)
		out.append(nd)
	return out


## THE BATTLEFIELD OATH-STONE OF SEKRIḌ — Untouched split basalt boulder scarred by 800 BP sonic seams & bronze scores!
static func oath_stone(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	# Stepped octagonal sandstone & gilt-rimmed sanctuary plinth directly over the Chime Cistern!
	var p_base: Array[Vector2] = [
		Vector2(2.65, 0.00), Vector2(2.65, 0.28), Vector2(2.32, 0.32),
		Vector2(2.26, 0.56), Vector2(1.94, 0.60), Vector2(0.05, 0.60),
	]
	k.call("lathe_at", "sk.sand", Vector2(pos.x, pos.z), p_base, 8, pos.y - 0.04)
	var p_ring: Array[Vector2] = [Vector2(2.70, 0.00), Vector2(2.70, 0.08), Vector2(2.58, 0.08), Vector2(2.58, 0.00)]
	k.call("lathe_at", "sk.brass", Vector2(pos.x, pos.z), p_ring, 16, pos.y + 0.02)
	k.k.call("sol_cyl", pos, 1.48, 2.85)

	# Sculpted split dark-basalt halves (separated by an 24 cm obsidian sonic-fracture cleft!)
	var root := Node3D.new()
	root.name = "BattlefieldOathStone"
	root.position = pos + Vector3(0.0, 0.54, 0.0)
	z.add_child(root)
	var m_bas: Material  = mats_ref.call("mat", "sk.basalt.d") as Material
	var m_obs: Material  = mats_ref.call("mat", "sk.obsidian") as Material
	var m_brv: Material  = mats_ref.call("mat", "sk.bronze.v") as Material
	var m_brc: Material  = mats_ref.call("mat", "sk.bronze.c") as Material
	var m_gilt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_flm: Material  = mats_ref.call("mat", "sk.glow.candle") as Material

	# Grounded cast-bronze stone-setting collar hugging the base of both basalt halves!
	var col_p: Array[Vector2] = [Vector2(1.52, 0.00), Vector2(1.52, 0.16), Vector2(1.36, 0.20), Vector2(1.34, 0.00)]
	k.call("lathe_at", "sk.bronze.d", Vector2(pos.x, pos.z), col_p, 12, pos.y + 0.54)

	# West half & East half split monolith boulders (parted cleanly by the 800 BP sonic fissure!)
	for sx: float in [-1.0, 1.0]:
		var half := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.44 if sx < 0.0 else 0.38
		cm.bottom_radius = 0.80 if sx < 0.0 else 0.74
		cm.height = 2.54 if sx < 0.0 else 2.28
		cm.radial_segments = 7
		half.mesh = cm; half.material_override = m_bas
		half.position = Vector3(sx * 0.56, 1.22 if sx < 0.0 else 1.08, sx * 0.04)
		half.rotation = Vector3(sx * 0.04, sx * 0.42, -sx * 0.13)
		half.layers = lmask
		root.add_child(half)
		# Natural angular basalt shoulder outcrop anchoring each split half
		var sh := MeshInstance3D.new()
		var scm := CylinderMesh.new(); scm.top_radius = 0.34; scm.bottom_radius = 0.58; scm.height = 1.12; scm.radial_segments = 6
		sh.mesh = scm; sh.material_override = m_bas
		sh.position = Vector3(sx * 0.92, 0.54, -sx * 0.16)
		sh.rotation = Vector3(-0.08, sx * 0.55, -sx * 0.20)
		sh.layers = lmask
		root.add_child(sh)
		# Glazed dark obsidian inner sonic-fracture wall + inlaid gilt fracture rim lining the cleft!
		var scar := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(0.08, 1.94, 0.78)
		scar.mesh = sbm; scar.material_override = m_obs
		scar.position = Vector3(sx * 0.19, 1.02, 0.02)
		scar.rotation.z = -sx * 0.12
		scar.layers = lmask
		root.add_child(scar)
		# Recessed gilt sonic-seam bars embedded FLUSH into each split rock face (ZERO floating rings!)
		for bi in 3:
			var band := MeshInstance3D.new()
			var bbm := BoxMesh.new(); bbm.size = Vector3(0.36 - float(bi) * 0.04, 0.042, 0.06)
			band.mesh = bbm; band.material_override = m_gilt if bi == 1 else m_brc
			var by := 0.76 + float(bi) * 0.42
			var bz := 0.58 - float(bi) * 0.08 + sx * 0.02
			band.position = Vector3(sx * (0.48 - float(bi) * 0.04), by, bz)
			band.rotation = Vector3(0.0, sx * 0.26, -sx * (0.18 + float(bi) * 0.06))
			band.layers = lmask
			root.add_child(band)

	# Ring of 8 gilt butter-lamp vigil bowls seated around the octagonal sandstone plinth!
	for li in 8:
		var la := float(li) * TAU / 8.0 + PI / 8.0
		var bp := Vector3(cos(la) * 2.10, 0.06, sin(la) * 2.10)
		var cup := MeshInstance3D.new()
		var ccm := CylinderMesh.new(); ccm.top_radius = 0.10; ccm.bottom_radius = 0.06; ccm.height = 0.14; ccm.radial_segments = 10
		cup.mesh = ccm; cup.material_override = m_gilt; cup.position = bp; cup.layers = lmask
		cup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(cup)
		var flm := MeshInstance3D.new()
		var fsm := SphereMesh.new(); fsm.radius = 0.045; fsm.height = 0.11; fsm.radial_segments = 8
		flm.mesh = fsm; flm.material_override = m_flm; flm.position = bp + Vector3(0.0, 0.11, 0.0); flm.layers = lmask
		flm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(flm)

	# Embedded oxidized verdigris Shang-bronze spearhead scores lodged into the south-west basalt flank
	for si in 3:
		var sp := MeshInstance3D.new()
		var spm := BoxMesh.new(); spm.size = Vector3(0.05, 0.34, 0.12)
		sp.mesh = spm; sp.material_override = m_brv
		sp.position = Vector3(-0.88, 0.84 + float(si) * 0.36, 0.38 - float(si) * 0.12)
		sp.rotation = Vector3(0.45, 0.35, 0.65)
		sp.layers = lmask
		root.add_child(sp)

	return root


## FOUR-ARMED FLASHING EYE STATUE (STATUES.md:22) — Dignified Classical Gilded Bronze Temple Sculpture:
## Double-lotus plinth, draped crimson sanghati robe, serene sculpted gilt brow with vertical ruby-amber
## Third-Eye jewel, 5-leaf gilded lotus-diadem crown, chased mandorla flame-ray halo, twin raised chased
## speculum signal mirrors, lower blessing hands with ritual bell & eye-seal, flanking incense censers!
static func flashing_eye_statue(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	# Stepped gilded crimson & sandstone altar dais (+0.64 m rise)
	k.call("bx", "sk.oxblood", pos + Vector3(0.0, 0.18, 0.0), Vector3(6.80, 0.36, 4.60), true)
	k.call("bx", "sk.crimson", pos + Vector3(0.0, 0.48, 0.0), Vector3(5.50, 0.28, 3.80), true)
	k.call("bx", "sk.gilt",    pos + Vector3(0.0, 0.66, 0.0), Vector3(5.62, 0.08, 3.92), false)
	# Sculpted double-lotus throne pedestal (broad 16-facet bronze-gilt waisted lotus base)
	var lotus_p: Array[Vector2] = [
		Vector2(1.72, 0.00), Vector2(1.88, 0.22), Vector2(1.52, 0.46),
		Vector2(1.32, 0.66), Vector2(1.66, 0.90), Vector2(1.78, 1.06),
		Vector2(1.56, 1.14), Vector2(0.05, 1.14),
	]
	k.call("lathe_at", "sk.bronze.c", Vector2(pos.x, pos.z), lotus_p, 16, pos.y + 0.64)
	k.k.call("sol_cyl", pos + Vector3(0.0, 0.62, 0.0), 1.66, 3.90)

	var root := Node3D.new()
	root.name = "FourArmedFlashingEyeStatue"
	root.position = pos + Vector3(0.0, 1.78, 0.0)
	z.add_child(root)

	var m_gilt: Material  = mats_ref.call("mat", "sk.gilt") as Material
	var m_br: Material    = mats_ref.call("mat", "sk.brass") as Material
	var m_brc: Material   = mats_ref.call("mat", "sk.bronze.c") as Material
	var m_brd: Material   = mats_ref.call("mat", "sk.bronze.d") as Material
	var m_spec: Material  = mats_ref.call("mat", "sk.speculum") as Material
	var m_crim: Material  = mats_ref.call("mat", "sk.crimson.d") as Material
	var m_ox: Material    = mats_ref.call("mat", "sk.oxblood") as Material
	var m_amber: Material = mats_ref.call("mat", "sk.glow.amber") as Material
	var m_flm: Material   = mats_ref.call("mat", "sk.glow.candle") as Material

	var add_m := func(mesh: Mesh, mat: Material, p: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh; mi.material_override = mat; mi.position = p; mi.rotation = rot; mi.scale = scl; mi.layers = lmask
		root.add_child(mi)
		return mi

	# Carved lotus-petal frieze wrapping the upper rim of the bronze pedestal
	for pi in 12:
		var pa := float(pi) * TAU / 12.0
		var pet := SphereMesh.new(); pet.radius = 0.24; pet.height = 0.42; pet.radial_segments = 8
		add_m.call(pet, m_gilt, Vector3(cos(pa) * 1.62, -0.06, sin(pa) * 1.62), Vector3(0.0, -pa, 0.22), Vector3(0.55, 1.0, 0.95))

	# Crossed meditative seated base wrapped in pleated deep-crimson monastic sanghati & gilt hem!
	var seat_c := CylinderMesh.new(); seat_c.top_radius = 0.96; seat_c.bottom_radius = 1.44; seat_c.height = 0.86; seat_c.radial_segments = 18
	add_m.call(seat_c, m_crim, Vector3(0.0, 0.43, 0.0))
	var hem_t := TorusMesh.new(); hem_t.inner_radius = 1.38; hem_t.outer_radius = 1.46; hem_t.rings = 24
	add_m.call(hem_t, m_gilt, Vector3(0.0, 0.06, 0.0))
	for sx_k: float in [-1.0, 1.0]:
		var thigh := CapsuleMesh.new(); thigh.radius = 0.34; thigh.height = 1.24; thigh.radial_segments = 12
		add_m.call(thigh, m_crim, Vector3(sx_k * 0.64, 0.36, 0.38), Vector3(0.18, sx_k * 0.48, PI * 0.5))
		var fold := TorusMesh.new(); fold.inner_radius = 0.30; fold.outer_radius = 0.36; fold.rings = 14
		add_m.call(fold, m_gilt, Vector3(sx_k * 0.86, 0.34, 0.34), Vector3(0.0, sx_k * 0.5, PI * 0.5))

	# Graceful sculpted waist, gilded chest & draped diagonal crimson monastic stole!
	var waist := CylinderMesh.new(); waist.top_radius = 0.64; waist.bottom_radius = 0.52; waist.height = 0.72; waist.radial_segments = 16
	add_m.call(waist, m_gilt, Vector3(0.0, 1.18, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 0.78))
	var chest := CylinderMesh.new(); chest.top_radius = 0.74; chest.bottom_radius = 0.60; chest.height = 0.94; chest.radial_segments = 16
	add_m.call(chest, m_gilt, Vector3(0.0, 1.92, 0.0), Vector3.ZERO, Vector3(1.16, 1.0, 0.76))
	# Draped crimson diagonal sanghati stole crossing from left shoulder to right hip
	var stole := BoxMesh.new(); stole.size = Vector3(0.36, 1.56, 0.64)
	add_m.call(stole, m_crim, Vector3(-0.08, 1.72, 0.06), Vector3(0.0, 0.0, -0.46))
	var stole_trim := BoxMesh.new(); stole_trim.size = Vector3(0.06, 1.58, 0.66)
	add_m.call(stole_trim, m_br, Vector3(0.08, 1.72, 0.07), Vector3(0.0, 0.0, -0.46))
	# Chased bronze-gilt pectoral collar necklace
	var collar := TorusMesh.new(); collar.inner_radius = 0.42; collar.outer_radius = 0.56; collar.rings = 24
	add_m.call(collar, m_brc, Vector3(0.0, 2.34, 0.06), Vector3(0.28, 0.0, 0.0))

	# Serene Classical Sculpted Gilded Head (smooth face, brow arches, nose ridge, elongated earlobes, vertical ruby-amber Third-Eye jewel!)
	var neck := CylinderMesh.new(); neck.top_radius = 0.19; neck.bottom_radius = 0.25; neck.height = 0.34; neck.radial_segments = 14
	add_m.call(neck, m_gilt, Vector3(0.0, 2.54, 0.02))
	var head := SphereMesh.new(); head.radius = 0.36; head.height = 0.86; head.radial_segments = 18; head.rings = 10
	add_m.call(head, m_gilt, Vector3(0.0, 3.04, 0.05), Vector3.ZERO, Vector3(0.92, 1.0, 0.96))
	# Subtle sculpted nose bridge & serene half-closed gilt eyelids (ZERO bulging cartoon eyeballs!)
	var nose := BoxMesh.new(); nose.size = Vector3(0.06, 0.18, 0.10)
	add_m.call(nose, m_gilt, Vector3(0.0, 3.02, 0.36), Vector3(-0.18, 0.0, 0.0))
	for sx_f: float in [-1.0, 1.0]:
		var brow := BoxMesh.new(); brow.size = Vector3(0.15, 0.028, 0.05)
		add_m.call(brow, m_brc, Vector3(sx_f * 0.12, 3.12, 0.36), Vector3(0.0, -sx_f * 0.24, -sx_f * 0.14))
		var lid := BoxMesh.new(); lid.size = Vector3(0.13, 0.022, 0.04)
		add_m.call(lid, m_brd, Vector3(sx_f * 0.12, 3.06, 0.365), Vector3(0.0, -sx_f * 0.24, sx_f * 0.08))
		# Elongated monastic earlobes with gold earring discs
		var ear := CapsuleMesh.new(); ear.radius = 0.045; ear.height = 0.34; ear.radial_segments = 8
		add_m.call(ear, m_gilt, Vector3(sx_f * 0.34, 2.94, 0.04))
	# Sacred Vertical Gold-Bezeled Amber-Ruby Almond Third-Eye Urna Jewel flush on brow!
	var bezel := CylinderMesh.new(); bezel.top_radius = 0.058; bezel.bottom_radius = 0.058; bezel.height = 0.04; bezel.radial_segments = 12
	add_m.call(bezel, m_brc, Vector3(0.0, 3.20, 0.36), Vector3(PI * 0.5 - 0.18, 0.0, 0.0), Vector3(0.75, 1.0, 1.45))
	var urna := SphereMesh.new(); urna.radius = 0.040; urna.height = 0.11; urna.radial_segments = 10
	add_m.call(urna, m_amber, Vector3(0.0, 3.20, 0.385), Vector3.ZERO, Vector3(0.68, 1.0, 0.50))

	# Five-Leaf Chased Gilded Qiblai Lotus-Diadem Crown & Topknot Ushnisha (ZERO red-striped party cone!)
	var band_c := TorusMesh.new(); band_c.inner_radius = 0.30; band_c.outer_radius = 0.37; band_c.rings = 20
	add_m.call(band_c, m_brc, Vector3(0.0, 3.36, 0.04))
	for li in 5:
		var la := (float(li) - 2.0) * 0.54
		var lh := 0.44 if li == 2 else (0.34 if (li == 1 or li == 3) else 0.26)
		var leaf := BoxMesh.new(); leaf.size = Vector3(0.16, lh, 0.045)
		add_m.call(leaf, m_gilt if li % 2 == 0 else m_br, Vector3(sin(la) * 0.34, 3.42 + lh * 0.44, 0.04 + cos(la) * 0.34), Vector3(-0.16, la, 0.0))
	var ush := SphereMesh.new(); ush.radius = 0.24; ush.height = 0.44; ush.radial_segments = 14
	add_m.call(ush, m_brc, Vector3(0.0, 3.62, 0.02))
	var c_fin := CylinderMesh.new(); c_fin.top_radius = 0.018; c_fin.bottom_radius = 0.075; c_fin.height = 0.42; c_fin.radial_segments = 10
	add_m.call(c_fin, m_gilt, Vector3(0.0, 4.02, 0.02))

	# CHASED GILDED MANDORLA FLAME-RAY HALO (deep oxblood lacquer inner aureole + double bronze-gilt rim + 12 embossed almond eye motifs + 16 slender flame rays!)
	var backing := CylinderMesh.new(); backing.top_radius = 1.62; backing.bottom_radius = 1.62; backing.height = 0.05; backing.radial_segments = 32
	add_m.call(backing, m_ox, Vector3(0.0, 2.74, -0.44), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.0, 1.0, 1.18))
	var halo_out := TorusMesh.new(); halo_out.inner_radius = 1.62; halo_out.outer_radius = 1.80; halo_out.rings = 32
	add_m.call(halo_out, m_gilt, Vector3(0.0, 2.74, -0.38), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.0, 1.0, 1.18))
	var halo_in := TorusMesh.new(); halo_in.inner_radius = 1.26; halo_in.outer_radius = 1.34; halo_in.rings = 28
	add_m.call(halo_in, m_brc, Vector3(0.0, 2.74, -0.36), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.0, 1.0, 1.18))
	for ei in 12:
		var a := float(ei) * TAU / 12.0
		var rx := cos(a) * 1.71
		var ry := 2.74 + sin(a) * 1.71 * 1.18
		# Embossed gilded almond solar-eye medallion on the halo rim (chased bronze + warm amber jewel core — ZERO cartoon eyeballs!)
		var med := SphereMesh.new(); med.radius = 0.11; med.height = 0.16; med.radial_segments = 10
		add_m.call(med, m_brc, Vector3(rx, ry, -0.32), Vector3(0.0, 0.0, a), Vector3(0.75, 1.35, 0.45))
		var core := SphereMesh.new(); core.radius = 0.048; core.height = 0.08; core.radial_segments = 8
		add_m.call(core, m_amber, Vector3(rx, ry, -0.27), Vector3(0.0, 0.0, a), Vector3(0.65, 1.25, 0.40))
	for ri in 16:
		var ra := float(ri) * TAU / 16.0
		var rlen := 0.46 if ri % 2 == 0 else 0.28
		var ray := CylinderMesh.new(); ray.top_radius = 0.012; ray.bottom_radius = 0.042; ray.height = rlen; ray.radial_segments = 6
		add_m.call(ray, m_gilt, Vector3(cos(ra) * (1.84 + rlen * 0.42), 2.74 + sin(ra) * (1.84 + rlen * 0.42) * 1.15, -0.40), Vector3(0.0, 0.0, ra - PI * 0.5))

	# FOUR GRACEFUL ARTICULATED ARMS WITH CHASED BRONZE BRACELETS!
	# Upper Hands: Ornate octagonal gilded-frame Silvered Speculum Signal Mirrors with bronze handles
	# Lower Hands: Serene open blessing palms bearing a chased bronze temple bell (left) & solar eye-seal (right)
	var mirrors: Array[MeshInstance3D] = []
	for sx: float in [-1.0, 1.0]:
		var sh_j := SphereMesh.new(); sh_j.radius = 0.20; sh_j.height = 0.40; sh_j.radial_segments = 10
		add_m.call(sh_j, m_gilt, Vector3(sx * 0.80, 2.24, 0.04))
		# Upper arm & forearm raising the chased speculum mirror
		var ua := CylinderMesh.new(); ua.top_radius = 0.11; ua.bottom_radius = 0.15; ua.height = 0.86; ua.radial_segments = 10
		add_m.call(ua, m_gilt, Vector3(sx * 1.14, 2.40, 0.08), Vector3(0.0, 0.0, -sx * 1.12))
		var elb := SphereMesh.new(); elb.radius = 0.13; elb.height = 0.26; elb.radial_segments = 10
		add_m.call(elb, m_gilt, Vector3(sx * 1.48, 2.58, 0.14))
		var fa := CylinderMesh.new(); fa.top_radius = 0.095; fa.bottom_radius = 0.12; fa.height = 0.84; fa.radial_segments = 10
		add_m.call(fa, m_gilt, Vector3(sx * 1.62, 2.98, 0.20), Vector3(0.0, 0.0, -sx * 0.30))
		var cuff := TorusMesh.new(); cuff.inner_radius = 0.085; cuff.outer_radius = 0.125; cuff.rings = 14
		add_m.call(cuff, m_brc, Vector3(sx * 1.70, 3.24, 0.22), Vector3(0.0, 0.0, -sx * 0.30))
		# Chased Gilded-Bronze Speculum Mirror Handle + Ornate Octagonal Frame + Warm Polished Speculum Face!
		var hdl := CylinderMesh.new(); hdl.top_radius = 0.032; hdl.bottom_radius = 0.040; hdl.height = 0.36; hdl.radial_segments = 8
		add_m.call(hdl, m_brc, Vector3(sx * 1.74, 3.44, 0.24), Vector3(0.0, 0.0, -sx * 0.18))
		var rim_m := CylinderMesh.new(); rim_m.top_radius = 0.44; rim_m.bottom_radius = 0.44; rim_m.height = 0.075; rim_m.radial_segments = 8
		add_m.call(rim_m, m_gilt, Vector3(sx * 1.78, 3.86, 0.26), Vector3(PI * 0.46, sx * 0.28, 0.0))
		var collar_m := CylinderMesh.new(); collar_m.top_radius = 0.38; collar_m.bottom_radius = 0.38; collar_m.height = 0.082; collar_m.radial_segments = 16
		add_m.call(collar_m, m_brc, Vector3(sx * 1.78, 3.86, 0.265), Vector3(PI * 0.46, sx * 0.28, 0.0))
		var disc_m := CylinderMesh.new(); disc_m.top_radius = 0.33; disc_m.bottom_radius = 0.33; disc_m.height = 0.088; disc_m.radial_segments = 20
		var mir_mi: MeshInstance3D = add_m.call(disc_m, m_spec, Vector3(sx * 1.78, 3.86, 0.27), Vector3(PI * 0.46, sx * 0.28, 0.0))
		mirrors.append(mir_mi)
		# Lower arm resting gracefully in meditative blessing gesture
		var la := CylinderMesh.new(); la.top_radius = 0.105; la.bottom_radius = 0.135; la.height = 0.96; la.radial_segments = 10
		add_m.call(la, m_gilt, Vector3(sx * 0.96, 1.62, 0.28), Vector3(0.54, 0.0, -sx * 0.36))
		var l_cuff := TorusMesh.new(); l_cuff.inner_radius = 0.085; l_cuff.outer_radius = 0.125; l_cuff.rings = 14
		add_m.call(l_cuff, m_brc, Vector3(sx * 1.04, 1.30, 0.56), Vector3(0.60, 0.0, 0.0))
		var hand := SphereMesh.new(); hand.radius = 0.12; hand.height = 0.16; hand.radial_segments = 10
		add_m.call(hand, m_gilt, Vector3(sx * 1.04, 1.24, 0.68), Vector3.ZERO, Vector3(0.85, 0.72, 1.20))
		if sx < 0.0:
			# Left lower hand holds a small chased bronze ritual hand-bell (ghanta)
			var ghan := CylinderMesh.new(); ghan.top_radius = 0.04; ghan.bottom_radius = 0.11; ghan.height = 0.22; ghan.radial_segments = 12
			add_m.call(ghan, m_brc, Vector3(sx * 1.04, 1.36, 0.72))
		else:
			# Right lower hand holds a gilded solar eye-seal medallion
			var seal := CylinderMesh.new(); seal.top_radius = 0.12; seal.bottom_radius = 0.12; seal.height = 0.04; seal.radial_segments = 14
			add_m.call(seal, m_br, Vector3(sx * 1.04, 1.34, 0.74), Vector3(PI * 0.45, 0.0, 0.0))

	# Front Copper Eye-Disc Offering Dish (with gleaming stacked copper discs!) + Twin Altar Incense Censers & Butter-Lamps!
	var op := pos + Vector3(0.0, 0.0, 2.65)
	k.call("cyl", "sk.sand", op + Vector3(0.0, 0.48, 0.0), 0.42, 0.96, 12, true)
	var dish_p: Array[Vector2] = [Vector2(0.28, 0.00), Vector2(0.64, 0.16), Vector2(0.70, 0.24), Vector2(0.58, 0.24), Vector2(0.18, 0.08)]
	k.call("lathe_at", "sk.copper", Vector2(op.x, op.z), dish_p, 16, op.y + 0.92)
	for di in 5:
		var da := float(di) * 1.25
		k.call("cyl", "sk.gilt" if di % 2 == 0 else "sk.copper", op + Vector3(cos(da) * 0.20, 1.06 + float(di % 2) * 0.03, sin(da) * 0.18), 0.12, 0.03, 12, false)
	# Twin flanking altar incense censers & butter-lamp stands on the dais corners!
	for sx_a: float in [-2.15, 2.15]:
		var cp := pos + Vector3(sx_a, 0.68, 1.32)
		var cen_p: Array[Vector2] = [Vector2(0.18, 0.00), Vector2(0.12, 0.22), Vector2(0.28, 0.48), Vector2(0.24, 0.62), Vector2(0.16, 0.68)]
		k.call("lathe_at", "sk.copper", Vector2(cp.x, cp.z), cen_p, 12, cp.y)
		k.call("cyl", "sk.ember", cp + Vector3(0.0, 0.68, 0.0), 0.14, 0.04, 10, false)
		# Delicate additive incense wisp rising softly beside the altar
		var wisp := MeshInstance3D.new()
		var wcm := CylinderMesh.new(); wcm.top_radius = 0.22; wcm.bottom_radius = 0.05; wcm.height = 1.65; wcm.radial_segments = 10
		wcm.cap_top = false; wcm.cap_bottom = false
		wisp.mesh = wcm; wisp.material_override = volumetric_beam_mat(Color(1.0, 0.88, 0.68), 0.42)
		wisp.position = cp + Vector3(0.0, 1.50, 0.0); wisp.layers = lmask
		wisp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(wisp)
	for li_a in 6:
		var lx := (float(li_a) - 2.5) * 0.62
		if absf(lx) < 0.75:
			continue
		var bp := Vector3(lx, -1.04, 1.65)
		var cup := CylinderMesh.new(); cup.top_radius = 0.085; cup.bottom_radius = 0.05; cup.height = 0.12; cup.radial_segments = 8
		add_m.call(cup, m_gilt, bp)
		var flm := SphereMesh.new(); flm.radius = 0.04; flm.height = 0.09; flm.radial_segments = 8
		add_m.call(flm, m_flm, bp + Vector3(0.0, 0.09, 0.0))

	return {"root": root, "mirrors": mirrors}


## Towering Wall of the Fallen (xanadu_court_name_wall) — Xanadu syllabary bands + recessed butter-lamp banks (ZERO English!)
static func wall_of_the_fallen(k: RefCounted, z: Node3D, center: Vector3, face_dir_x: float, span_z: float, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	# Stepped carved crimson-timber & gilt memorial frame projecting gently from wall
	k.call("bx", "sk.oxblood", center + Vector3(0.0, 0.34, 0.0), Vector3(0.74, 0.68, span_z), true)
	k.call("bx", "sk.carv.w",  center + Vector3(0.0, 3.20, 0.0), Vector3(0.36, 5.10, span_z - 0.30), true)
	k.call("bx", "sk.gilt",    center + Vector3(face_dir_x * 0.18, 5.82, 0.0), Vector3(0.22, 0.22, span_z + 0.16), false)
	# Horizontal Xanadu syllabary name-plaque tiers (pure geometric script texture — ZERO English prose!)
	for ti in 6:
		var ty := 1.48 + float(ti) * 0.68
		k.call("bx", "sk.band", center + Vector3(face_dir_x * 0.22, ty, 0.0), Vector3(0.08, 0.34, span_z - 0.80), false)
		k.call("bx", "sk.gilt", center + Vector3(face_dir_x * 0.24, ty - 0.20, 0.0), Vector3(0.06, 0.04, span_z - 0.72), false)
	# Recessed row of glowing gilt butter-lamps lighting the fallen names from below!
	var m_gilt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_flm: Material  = mats_ref.call("mat", "sk.glow.candle") as Material
	var n_lamps := int(span_z / 0.85)
	for li in n_lamps:
		var lz := (float(li) - float(n_lamps - 1) * 0.5) * 0.80
		var lp := center + Vector3(face_dir_x * 0.30, 0.74, lz)
		var cup := MeshInstance3D.new()
		var ccm := CylinderMesh.new(); ccm.top_radius = 0.095; ccm.bottom_radius = 0.055; ccm.height = 0.12; ccm.radial_segments = 10
		cup.mesh = ccm; cup.position = lp; cup.material_override = m_gilt; cup.layers = lmask; cup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(cup)
		var flm := MeshInstance3D.new()
		var fcm := SphereMesh.new(); fcm.radius = 0.048; fcm.height = 0.12; fcm.radial_segments = 8; fcm.rings = 4
		flm.mesh = fcm; flm.position = lp + Vector3(0.0, 0.10, 0.0); flm.material_override = m_flm; flm.layers = lmask; flm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(flm)


# ==============================================================================
# STRICT AUTHENTIC 800 BP LIZARDMAN TROPHY BUILDERS
# CANON LAW: ZERO IRON/STEEL · ZERO CLOTH/BANNERS/FLAGS · ZERO DRUMS!
# ONLY: Shang bronze (sk.bronze.v/c/d), carved basalt/obsidian/nephrite,
#       crimson/black lacquered wood (sk.lacq.r/b), and carved bone/carapace (sk.bone)!
# ==============================================================================

## Shared translucent glass-and-cast-bronze museum vitrine frame (100% iron-free & crystal clear!)
static func _bronze_vitrine(k: RefCounted, z: Node3D, pos: Vector3, w: float, d: float, h_glass: float, lmask: int) -> void:
	# Honed dark-basalt plinth + bronze collar
	k.call("bx", "sk.basalt.d", pos + Vector3(0.0, 0.44, 0.0), Vector3(w, 0.88, d), true)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, 0.90, 0.0), Vector3(w + 0.08, 0.06, d + 0.08), false)
	# Four slender cast-bronze corner mullions + top canopy frame
	var y_mid := 0.93 + h_glass * 0.5
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.call("bx", "sk.bronze.d", pos + Vector3(sx * (w * 0.48), y_mid, sz * (d * 0.48)), Vector3(0.065, h_glass, 0.065), false)
	k.call("bx", "sk.bronze.d", pos + Vector3(0.0, 0.93 + h_glass, 0.0), Vector3(w + 0.06, 0.09, d + 0.06), false)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, 0.99 + h_glass, 0.0), Vector3(w - 0.14, 0.05, d - 0.14), false)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, 0.87 + h_glass, 0.0), Vector3(w - 0.24, 0.03, d - 0.24), false)
	# Crystal-clear museum glass panels (ultra-subtle alpha so Shang bronze & nephrite shine vividly!)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.92, 0.96, 0.95, 0.025)
	gmat.roughness = 0.04
	gmat.metallic = 0.0
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for pane: Array in [
		[Vector3(0.0, y_mid,  d * 0.48), Vector3(w - 0.12, h_glass - 0.06, 0.015)],
		[Vector3(0.0, y_mid, -d * 0.48), Vector3(w - 0.12, h_glass - 0.06, 0.015)],
		[Vector3( w * 0.48, y_mid, 0.0), Vector3(0.015, h_glass - 0.06, d - 0.12)],
		[Vector3(-w * 0.48, y_mid, 0.0), Vector3(0.015, h_glass - 0.06, d - 0.12)],
	]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = pane[1] as Vector3
		mi.mesh = bm; mi.position = pos + (pane[0] as Vector3)
		mi.material_override = gmat; mi.layers = lmask
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(mi)


## Authentic Shang-Style Cast Bronze Ding Ritual Three-Legged Cauldron inside bronze vitrine!
static func shang_ding_tripod(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	_bronze_vitrine(k, z, pos, 2.20, 2.20, 1.85, lmask)
	var base := pos + Vector3(0.0, 0.93, 0.0)
	# Three sturdy cylindrical bronze tripod legs (120-deg apart)
	for li in 3:
		var a := float(li) * TAU / 3.0 + 0.52
		k.call("cyl", "sk.bronze.v", base + Vector3(cos(a) * 0.46, 0.34, sin(a) * 0.46), 0.11, 0.68, 12, false)
		k.call("cyl", "sk.bronze.c", base + Vector3(cos(a) * 0.46, 0.06, sin(a) * 0.46), 0.14, 0.12, 12, false)
	# Deep bulbous ritual cauldron belly + 75/105-deg squared leiwen relief flange ribs!
	var ding_p: Array[Vector2] = [
		Vector2(0.18, 0.00), Vector2(0.56, 0.14), Vector2(0.68, 0.38),
		Vector2(0.66, 0.66), Vector2(0.58, 0.78), Vector2(0.72, 0.86),
		Vector2(0.64, 0.90), Vector2(0.50, 0.82),
	]
	k.call("lathe_at", "sk.bronze.v", Vector2(base.x, base.z), ding_p, 20, base.y + 0.56)
	# Squared leiwen geometric vertical bronze flanges around belly
	for fi in 6:
		var fa := float(fi) * TAU / 6.0
		k.call("bx", "sk.bronze.c", base + Vector3(cos(fa) * 0.69, 1.00, sin(fa) * 0.69), Vector3(0.06, 0.52, 0.10), false)
	# Twin upright rectangular Shang ritual loop-handles crowning the rim
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sk.bronze.c", base + Vector3(sx * 0.64, 1.58,  0.14), Vector3(0.08, 0.34, 0.06), false)
		k.call("bx", "sk.bronze.c", base + Vector3(sx * 0.64, 1.58, -0.14), Vector3(0.08, 0.34, 0.06), false)
		k.call("bx", "sk.bronze.c", base + Vector3(sx * 0.64, 1.74,  0.00), Vector3(0.08, 0.07, 0.36), false)


## Authentic Graduated Shang-Bronze Bianzhong Ritual Bell-Chime Rack on black/crimson lacquered timber!
static func shang_bianzhong_rack(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	# Carved basalt bases + black-and-crimson lacquered wooden suspension frame
	k.call("bx", "sk.basalt.d", pos + Vector3(-1.35, 0.24, 0.0), Vector3(0.62, 0.48, 0.72), true)
	k.call("bx", "sk.basalt.d", pos + Vector3( 1.35, 0.24, 0.0), Vector3(0.62, 0.48, 0.72), true)
	k.call("bx", "sk.lacq.b",   pos + Vector3(-1.35, 1.48, 0.0), Vector3(0.20, 2.04, 0.22), true)
	k.call("bx", "sk.lacq.b",   pos + Vector3( 1.35, 1.48, 0.0), Vector3(0.20, 2.04, 0.22), true)
	k.call("bx", "sk.lacq.r",   pos + Vector3( 0.00, 2.38, 0.0), Vector3(3.30, 0.22, 0.26), false)
	k.call("bx", "sk.bronze.c", pos + Vector3(-1.68, 2.38, 0.0), Vector3(0.18, 0.30, 0.32), false)
	k.call("bx", "sk.bronze.c", pos + Vector3( 1.68, 2.38, 0.0), Vector3(0.18, 0.30, 0.32), false)
	k.call("bx", "sk.lacq.b",   pos + Vector3( 0.00, 1.42, 0.0), Vector3(2.80, 0.14, 0.18), false)
	# Five graduated Shang-bronze almond-section ritual bells (upper & lower chime bars!)
	var mats_ref: RefCounted = z.get("mats")
	var m_bv: Material = mats_ref.call("mat", "sk.bronze.v") as Material
	var m_bc: Material = mats_ref.call("mat", "sk.bronze.c") as Material
	for bi in 5:
		var bx_off := (float(bi) - 2.0) * 0.50
		var bh := 0.52 - float(bi) * 0.055
		var br := 0.15 - float(bi) * 0.014
		var bell := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = br * 0.72; cm.bottom_radius = br; cm.height = bh; cm.radial_segments = 10
		bell.mesh = cm; bell.scale = Vector3(1.18, 1.0, 0.74)
		bell.position = pos + Vector3(bx_off, 2.26 - bh * 0.5 - 0.18, 0.0)
		bell.material_override = m_bv if bi % 2 == 0 else m_bc
		bell.layers = lmask
		z.add_child(bell)
		k.call("cyl", "sk.bronze.d", pos + Vector3(bx_off, 2.22, 0.0), 0.025, 0.24, 8, false)
	# Lower row of 4 smaller chimes
	for bi2 in 4:
		var bx2 := (float(bi2) - 1.5) * 0.56
		var bh2 := 0.38 - float(bi2) * 0.03
		var bell2 := MeshInstance3D.new()
		var cm2 := CylinderMesh.new(); cm2.top_radius = 0.08; cm2.bottom_radius = 0.115; cm2.height = bh2; cm2.radial_segments = 10
		bell2.mesh = cm2; bell2.scale = Vector3(1.18, 1.0, 0.74)
		bell2.position = pos + Vector3(bx2, 1.32 - bh2 * 0.5 - 0.14, 0.0)
		bell2.material_override = m_bc if bi2 % 2 == 0 else m_bv
		bell2.layers = lmask
		z.add_child(bell2)
		k.call("cyl", "sk.bronze.d", pos + Vector3(bx2, 1.30, 0.0), 0.020, 0.18, 8, false)


## Authentic Shang-Bronze Ge-Halberds & Bronze Scale-Plate Armour Vitrine (ZERO iron, ZERO cloth!)
static func shang_halberd_case(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	_bronze_vitrine(k, z, pos, 2.80, 1.40, 2.15, lmask)
	var base := pos + Vector3(0.0, 0.93, 0.0)
	# Three cast Shang-bronze ge-halberds (lacquered wood hafts + hooked verdigris bronze dagger-axe blades!)
	for hi in 3:
		var hx := (float(hi) - 1.0) * 0.72
		k.call("cyl", "sk.lacq.b",   base + Vector3(hx, 0.92, -0.18), 0.032, 1.82, 8, false)
		k.call("bx",  "sk.bronze.v", base + Vector3(hx + 0.16, 1.62, -0.18), Vector3(0.46, 0.14, 0.045), false)
		k.call("bx",  "sk.bronze.c", base + Vector3(hx - 0.10, 1.62, -0.18), Vector3(0.16, 0.18, 0.055), false)
		k.call("bx",  "sk.bronze.v", base + Vector3(hx, 1.86, -0.18), Vector3(0.09, 0.28, 0.045), false)
	# Cast bronze scale-plate cuirass on low basalt rack in foreground
	k.call("bx", "sk.basalt",   base + Vector3(0.0, 0.28, 0.28), Vector3(0.86, 0.56, 0.28), false)
	for row in 4:
		for col in 5:
			var px := (float(col) - 2.0) * 0.15
			var py := 0.18 + float(row) * 0.14
			k.call("bx", "sk.bronze.c" if (row + col) % 2 == 0 else "sk.bronze.v",
				base + Vector3(px, py, 0.44), Vector3(0.13, 0.12, 0.04), false)


## Authentic Carved Dark-Green Nephrite Jade Bi-Discs, Serrated Axes, Obsidian-Basalt Blades & Bone Pauldrons!
static func nephrite_bi_and_blades(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	_bronze_vitrine(k, z, pos, 2.80, 1.40, 1.80, lmask)
	var base := pos + Vector3(0.0, 0.93, 0.0)
	var mats_ref: RefCounted = z.get("mats")
	var m_nep: Material = mats_ref.call("mat", "sk.nephrite") as Material
	# Two perforated ceremonial dark-green nephrite jade bi-discs standing in bronze cradles!
	for bi in 2:
		var bx_off := -0.78 + float(bi) * 0.68
		k.call("bx", "sk.bronze.d", base + Vector3(bx_off, 0.10, 0.0), Vector3(0.38, 0.20, 0.18), false)
		var disc := MeshInstance3D.new()
		var tm := TorusMesh.new(); tm.inner_radius = 0.11; tm.outer_radius = 0.28; tm.rings = 24
		disc.mesh = tm; disc.material_override = m_nep
		disc.position = base + Vector3(bx_off, 0.44, 0.0)
		disc.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		disc.layers = lmask
		z.add_child(disc)
	# Flaked obsidian-edged basalt war-blade (macuahuitl-style zero-iron weapon!)
	k.call("bx", "sk.lacq.r",  base + Vector3(0.42, 0.62, -0.14), Vector3(0.18, 1.18, 0.06), false)
	for ti in 6:
		var ty := 0.22 + float(ti) * 0.16
		k.call("bx", "sk.obsidian", base + Vector3(0.30, ty, -0.14), Vector3(0.09, 0.11, 0.04), false)
		k.call("bx", "sk.obsidian", base + Vector3(0.54, ty, -0.14), Vector3(0.09, 0.11, 0.04), false)
	# Carved bone & carapace pauldrons + serrated nephrite axe head on right plinth!
	k.call("bx", "sk.basalt",   base + Vector3(0.96, 0.18, 0.18), Vector3(0.56, 0.36, 0.46), false)
	var bone_p: Array[Vector2] = [Vector2(0.24, 0.00), Vector2(0.26, 0.14), Vector2(0.18, 0.26), Vector2(0.06, 0.32)]
	k.call("lathe_at", "sk.bone", Vector2(base.x + 0.96, base.z + 0.18), bone_p, 12, base.y + 0.36)
	k.call("bx", "sk.nephrite", base + Vector3(0.92, 0.46, -0.22), Vector3(0.32, 0.22, 0.06), false)


## Authentic Crimson & Black Lacquered Wood Lizardman Shields & Curved Palanquin Ribs!
static func lacquer_shield_rack(k: RefCounted, pos: Vector3, yaw_90 := false) -> void:
	k.call("bx", "sk.basalt.d", pos + Vector3(0.0, 0.24, 0.0), Vector3(0.68, 0.48, 2.50) if yaw_90 else Vector3(2.50, 0.48, 0.68), true)
	for si in 3:
		var u := (float(si) - 1.0) * 0.78
		var sp := pos + (Vector3(0.0, 1.18, u) if yaw_90 else Vector3(u, 1.18, 0.0))
		var m_s := "sk.lacq.r" if si % 2 == 0 else "sk.lacq.b"
		k.call("bx", m_s, sp, Vector3(0.10, 1.32, 0.62) if yaw_90 else Vector3(0.62, 1.32, 0.10), false)
		# Cast-bronze geometric boss & leiwen trim studs (ZERO cloth, ZERO iron!)
		k.call("bx", "sk.bronze.c", sp + (Vector3(0.07, 0.0, 0.0) if yaw_90 else Vector3(0.0, 0.0, 0.07)),
			Vector3(0.05, 0.30, 0.30) if yaw_90 else Vector3(0.30, 0.30, 0.05), false)
		k.call("bx", "sk.bronze.v", sp + (Vector3(0.06, 0.46, 0.0) if yaw_90 else Vector3(0.0, 0.46, 0.06)),
			Vector3(0.04, 0.10, 0.52) if yaw_90 else Vector3(0.52, 0.10, 0.04), false)
		k.call("bx", "sk.bronze.v", sp + (Vector3(0.06, -0.46, 0.0) if yaw_90 else Vector3(0.0, -0.46, 0.06)),
			Vector3(0.04, 0.10, 0.52) if yaw_90 else Vector3(0.52, 0.10, 0.04), false)


## Carved Dark-Basalt War-Stele / Rishtowar VII Mourning Stele (75/105-deg squared bronze/nephrite inlay!)
static func basalt_war_stele(k: RefCounted, pos: Vector3, is_mourning := false) -> void:
	k.call("bx", "sk.basalt.d", pos + Vector3(0.0, 0.24, 0.0), Vector3(1.56, 0.48, 0.96), true)
	k.call("bx", "sk.basalt",   pos + Vector3(0.0, 1.56, 0.0), Vector3(1.14, 2.20, 0.46), true)
	k.call("bx", "sk.basalt.d", pos + Vector3(0.0, 2.74, 0.0), Vector3(0.86, 0.28, 0.40), false)
	var trim_m := "sk.bronze.c" if is_mourning else "sk.nephrite"
	for bi in 4:
		k.call("bx", trim_m, pos + Vector3(0.0, 0.88 + float(bi) * 0.44, 0.25), Vector3(0.86, 0.09, 0.05), false)
	k.call("bx", "sk.bronze.v", pos + Vector3(0.0, 1.72, -0.25), Vector3(0.76, 1.32, 0.05), false)


## DECOMMISSIONED RARE DEVISER BRASS ACOUSTIC HORN (Cross-Zone Link #3 -> Real Open Crypt Light-Chute!)
static func deviser_acoustic_horn(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	# Cast-bronze octagonal floor light-chute bezel framing the REAL open 1.50 x 1.50 m floor aperture!
	var rim_p: Array[Vector2] = [Vector2(1.14, 0.00), Vector2(1.14, 0.22), Vector2(0.76, 0.24), Vector2(0.76, 0.00)]
	k.call("lathe_at", "sk.bronze.d", Vector2(pos.x, pos.z), rim_p, 8, pos.y - 0.04)
	# Open pierced 4-spoke cast-bronze safety grate spanning the open floor well (clearly shows Proof Vault below!)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, -0.02,  0.34), Vector3(1.52, 0.045, 0.055), false)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, -0.02, -0.34), Vector3(1.52, 0.045, 0.055), false)
	k.call("bx", "sk.bronze.d", pos + Vector3( 0.34, -0.04, 0.0), Vector3(0.055, 0.045, 1.52), false)
	k.call("bx", "sk.bronze.d", pos + Vector3(-0.34, -0.04, 0.0), Vector3(0.055, 0.045, 1.52), false)
	# Invisible solid floor safety collider across open well + horn collider (walkers stay on grate, LookAudit insides=0!)
	k.k.call("sol_box", pos.x - 0.90, pos.y - 0.16, pos.z - 0.90, pos.x + 0.90, pos.y + 0.02, pos.z + 0.90)
	k.k.call("sol_box", pos.x - 1.12, pos.y, pos.z - 0.86, pos.x + 1.12, pos.y + 2.24, pos.z + 0.86)
	# Twin carved basalt & cast-bronze gimbal uprights flanking the open light-chute
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sk.basalt.d", pos + Vector3(sx * 1.04, 0.68, 0.0), Vector3(0.32, 1.36, 0.44), true)
		k.call("bx", "sk.bronze.c", pos + Vector3(sx * 0.92, 1.42, 0.0), Vector3(0.20, 0.36, 0.30), false)
	# Sweeping Exponential Burnished-Brass Acoustic Horn tilted 32-deg downward over the open floor well!
	var root := Node3D.new()
	root.name = "DeviserAcousticHorn"
	root.position = pos + Vector3(0.0, 1.48, 0.0)
	z.add_child(root)
	var m_br: Material  = mats_ref.call("mat", "sk.brass") as Material
	var m_bd: Material  = mats_ref.call("mat", "sk.bronze.d") as Material
	var m_bc: Material  = mats_ref.call("mat", "sk.bronze.c") as Material
	var m_obs: Material = mats_ref.call("mat", "sk.obsidian") as Material
	var m_sp: Material  = mats_ref.call("mat", "sk.speculum") as Material

	var horn_piv := Node3D.new()
	horn_piv.rotation = Vector3(0.0, 0.0, -0.56) # angled 32 deg downward directly into open light-chute!
	root.add_child(horn_piv)
	var segs := [
		[-0.64, 0.12, 0.17, 0.42, m_bd],
		[-0.24, 0.17, 0.29, 0.40, m_br],
		[ 0.14, 0.29, 0.47, 0.40, m_br],
		[ 0.50, 0.47, 0.72, 0.36, m_br],
	]
	for sg: Array in segs:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = float(sg[2]); cm.bottom_radius = float(sg[1]); cm.height = float(sg[3]); cm.radial_segments = 24
		cm.cap_top = false
		mi.mesh = cm; mi.material_override = sg[4] as Material
		mi.position = Vector3(float(sg[0]), 0.0, 0.0)
		mi.rotation.z = -PI * 0.5
		mi.layers = lmask
		horn_piv.add_child(mi)
	# Rolled bronze flare lip torus + recessed dark obsidian throat cavity so mouth looks unmistakably hollow!
	var lip := MeshInstance3D.new()
	var ltm := TorusMesh.new(); ltm.inner_radius = 0.66; ltm.outer_radius = 0.76; ltm.rings = 28
	lip.mesh = ltm; lip.material_override = m_bd
	lip.position = Vector3(0.68, 0.0, 0.0); lip.rotation = Vector3(0.0, 0.0, PI * 0.5); lip.layers = lmask
	horn_piv.add_child(lip)
	var inner_c := MeshInstance3D.new()
	var icm := CylinderMesh.new(); icm.top_radius = 0.64; icm.bottom_radius = 0.16; icm.height = 0.68; icm.radial_segments = 20
	inner_c.mesh = icm; inner_c.material_override = m_obs
	inner_c.position = Vector3(0.32, 0.0, 0.0); inner_c.rotation.z = -PI * 0.5; inner_c.layers = lmask
	horn_piv.add_child(inner_c)
	for rx_ring: float in [-0.42, -0.04, 0.32]:
		var fr := MeshInstance3D.new()
		var r_est := 0.19 if rx_ring < -0.2 else (0.31 if rx_ring < 0.1 else 0.49)
		var rtm := TorusMesh.new(); rtm.inner_radius = r_est; rtm.outer_radius = r_est + 0.045; rtm.rings = 24
		fr.mesh = rtm; fr.material_override = m_bd
		fr.position = Vector3(rx_ring, 0.0, 0.0); fr.rotation = Vector3(0.0, 0.0, PI * 0.5); fr.layers = lmask
		horn_piv.add_child(fr)
	# Visible jagged dark fracture seam testifying why it was decommissioned 800 BP
	var crack := MeshInstance3D.new()
	var cbm := BoxMesh.new(); cbm.size = Vector3(0.62, 0.04, 0.04)
	crack.mesh = cbm; crack.material_override = m_obs
	crack.position = Vector3(0.28, 0.42, 0.28); crack.rotation = Vector3(0.2, 0.18, 0.34); crack.layers = lmask
	horn_piv.add_child(crack)

	# Articulated bronze collector yoke rising above center of well + seatable silvered speculum mirror!
	var arm_v := MeshInstance3D.new()
	var avb := BoxMesh.new(); avb.size = Vector3(0.07, 0.86, 0.07)
	arm_v.mesh = avb; arm_v.material_override = m_bc
	arm_v.position = Vector3(-0.92, 0.46, 0.0); arm_v.layers = lmask
	root.add_child(arm_v)
	var arm_h := MeshInstance3D.new()
	var ahb := BoxMesh.new(); ahb.size = Vector3(0.96, 0.06, 0.07)
	arm_h.mesh = ahb; arm_h.material_override = m_bc
	arm_h.position = Vector3(-0.46, 0.86, 0.0); arm_h.layers = lmask
	root.add_child(arm_h)
	var cradle := MeshInstance3D.new()
	var ctm := TorusMesh.new(); ctm.inner_radius = 0.26; ctm.outer_radius = 0.32; ctm.rings = 20
	cradle.mesh = ctm; cradle.material_override = m_bd
	cradle.position = Vector3(0.0, 0.86, 0.0); cradle.rotation = Vector3(0.45, 0.0, 0.0); cradle.layers = lmask
	root.add_child(cradle)
	var seated_mirror := MeshInstance3D.new()
	var smm := CylinderMesh.new(); smm.top_radius = 0.27; smm.bottom_radius = 0.27; smm.height = 0.04; smm.radial_segments = 20
	seated_mirror.mesh = smm; seated_mirror.material_override = m_sp
	seated_mirror.position = Vector3(0.0, 0.86, 0.0); seated_mirror.rotation = Vector3(0.45, 0.0, 0.0)
	seated_mirror.layers = lmask; seated_mirror.visible = false
	root.add_child(seated_mirror)
	# Soft additive Fresnel volumetric golden light-chute shaft plunging through the open grate!
	var beam := MeshInstance3D.new()
	var bcm := CylinderMesh.new(); bcm.top_radius = 0.20; bcm.bottom_radius = 0.34; bcm.height = 3.20; bcm.radial_segments = 16
	bcm.cap_top = false; bcm.cap_bottom = false
	beam.mesh = bcm
	beam.material_override = volumetric_beam_mat(Color(1.0, 0.86, 0.44), 1.55)
	beam.position = Vector3(0.0, -0.78, 0.0)
	beam.layers = lmask; beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; beam.visible = false
	root.add_child(beam)
	return {"root": root, "mirror": seated_mirror, "beam": beam}


## LIVE ANIMATED SPECULUM HELIOGRAPH MIRROR RIG (flashing_eye_heliograph — Cross-Zone Link #1!)
static func heliograph_rig(k: RefCounted, z: Node3D, pos: Vector3, yaw_rad: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	k.call("cyl", "sk.sand", pos + Vector3(0.0, 0.14, 0.0), 0.78, 0.28, 12, true)
	k.call("cyl", "sk.teak", pos + Vector3(0.0, 0.80, 0.0), 0.14, 1.08, 10, true)
	for li in 3:
		var la := float(li) * TAU / 3.0
		k.call("cyl", "sk.brass", pos + Vector3(cos(la) * 0.34, 0.64, sin(la) * 0.34), 0.045, 0.88, 8, false)
	var pivot := Node3D.new()
	pivot.name = "SpeculumHeliograph"
	pivot.position = pos + Vector3(0.0, 1.46, 0.0)
	pivot.rotation.y = yaw_rad
	z.add_child(pivot)
	var m_br: Material = mats_ref.call("mat", "sk.brass") as Material
	var m_sp: Material = mats_ref.call("mat", "sk.speculum") as Material
	var m_gt: Material = mats_ref.call("mat", "sk.gilt") as Material
	# Brass azimuth yoke + twin trunnions
	var yoke := MeshInstance3D.new()
	var ybm := BoxMesh.new(); ybm.size = Vector3(1.12, 0.10, 0.16)
	yoke.mesh = ybm; yoke.material_override = m_br; yoke.position = Vector3(0.0, -0.06, 0.0); yoke.layers = lmask
	pivot.add_child(yoke)
	for sx: float in [-0.52, 0.52]:
		var arm := MeshInstance3D.new()
		var abm := BoxMesh.new(); abm.size = Vector3(0.09, 0.68, 0.12)
		arm.mesh = abm; arm.material_override = m_br; arm.position = Vector3(sx, 0.26, 0.0); arm.layers = lmask
		pivot.add_child(arm)
	# Gleaming Silvered Speculum Mirror Dish (diameter 0.92 m)
	var mir_frame := MeshInstance3D.new()
	var mf := CylinderMesh.new(); mf.top_radius = 0.48; mf.bottom_radius = 0.48; mf.height = 0.08; mf.radial_segments = 24
	mir_frame.mesh = mf; mir_frame.material_override = m_gt
	mir_frame.position = Vector3(0.0, 0.46, 0.0); mir_frame.rotation = Vector3(PI * 0.42, 0.0, 0.0); mir_frame.layers = lmask
	pivot.add_child(mir_frame)
	var mir_face := MeshInstance3D.new()
	var mfc := CylinderMesh.new(); mfc.top_radius = 0.42; mfc.bottom_radius = 0.42; mfc.height = 0.095; mfc.radial_segments = 24
	mir_face.mesh = mfc; mir_face.material_override = m_sp
	mir_face.position = Vector3(0.0, 0.46, 0.02); mir_face.rotation = Vector3(PI * 0.42, 0.0, 0.0); mir_face.layers = lmask
	pivot.add_child(mir_face)
	# Brisk louvered brass signal shutter rack standing in front of mirror
	var shutter := Node3D.new()
	shutter.position = Vector3(0.0, 0.46, 0.58)
	pivot.add_child(shutter)
	for sl in 4:
		var slat := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(0.76, 0.09, 0.025)
		slat.mesh = sbm; slat.material_override = m_br
		slat.position = Vector3(0.0, (float(sl) - 1.5) * 0.17, 0.0); slat.layers = lmask
		shutter.add_child(slat)
	# Soft Additive Fresnel Sun-Glint Signal Ray (ZERO opaque megaphone cone!)
	var flash_mat: ShaderMaterial = volumetric_beam_mat(Color(1.0, 0.90, 0.52), 2.10)
	var flash := MeshInstance3D.new()
	var fcm := CylinderMesh.new(); fcm.top_radius = 0.18; fcm.bottom_radius = 0.78; fcm.height = 11.5; fcm.radial_segments = 16
	fcm.cap_top = false; fcm.cap_bottom = false
	flash.mesh = fcm; flash.material_override = flash_mat
	flash.position = Vector3(0.0, 0.62, 6.20); flash.rotation = Vector3(PI * 0.5 - 0.06, 0.0, 0.0)
	flash.layers = lmask; flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(flash)
	return {"pivot": pivot, "shutter": shutter, "flash": flash, "flash_mat": flash_mat}


## Speculum Mirror-Polishing Bench (4-legged frame + treadle flywheel + craftsman's stool — Cross-Zone Link #3!)
static func mirror_polishing_bench(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	# Genuine 4-legged monsoon-teak carpenter's workbench with open leg room & visible treadle flywheel!
	for sx: float in [-1.12, 1.12]:
		for sz: float in [-0.44, 0.44]:
			k.call("bx", "sk.teak", pos + Vector3(sx, 0.44, sz), Vector3(0.11, 0.88, 0.11), false)
	k.call("bx", "sk.teak", pos + Vector3( 0.00, 0.80,  0.44), Vector3(2.20, 0.12, 0.07), false)
	k.call("bx", "sk.teak", pos + Vector3( 0.00, 0.80, -0.44), Vector3(2.20, 0.12, 0.07), false)
	k.call("bx", "sk.teak", pos + Vector3(-1.12, 0.24,  0.00), Vector3(0.09, 0.08, 0.86), false)
	k.call("bx", "sk.teak", pos + Vector3( 1.12, 0.24,  0.00), Vector3(0.09, 0.08, 0.86), false)
	k.call("bx", "sk.cedar",pos + Vector3( 0.00, 0.24, -0.34), Vector3(2.18, 0.08, 0.09), false)
	k.call("bx", "sk.oak",  pos + Vector3( 0.00, 0.91,  0.00), Vector3(2.54, 0.09, 1.14), false)
	k.k.call("sol_box", pos.x - 1.26, pos.y, pos.z - 0.56, pos.x + 1.26, pos.y + 0.98, pos.z + 0.56)
	# Visible wooden foot-treadle bar & heavy brass-rimmed spindle flywheel beneath the polishing lap!
	k.call("bx",  "sk.oak",   pos + Vector3( 0.06, 0.14, 0.12), Vector3(0.92, 0.06, 0.16), false)
	k.call("cyl", "sk.teak",  pos + Vector3( 0.06, 0.56, 0.00), 0.045, 0.84, 8, false)
	k.call("cyl", "sk.cedar", pos + Vector3( 0.06, 0.36, 0.00), 0.38, 0.08, 16, false)
	k.call("cyl", "sk.brass", pos + Vector3( 0.06, 0.36, 0.00), 0.40, 0.04, 16, false)
	# Stacked freshly cast silver-tin mirror discs, crimson rouge pots, linen cloth & brass calipers!
	for mi in 3:
		k.call("cyl", "sk.speculum", pos + Vector3(-0.76, 0.98 + float(mi) * 0.044, 0.06), 0.24, 0.036, 16, false)
	k.call("cyl", "sk.crimson", pos + Vector3(0.84, 1.06, -0.20), 0.13, 0.22, 10, false)
	k.call("cyl", "sk.terra",   pos + Vector3(0.56, 1.04, -0.26), 0.11, 0.16, 10, false)
	k.call("bx",  "sk.linen",   pos + Vector3(0.76, 0.98,  0.22), Vector3(0.36, 0.04, 0.28), false)
	k.call("bx",  "sk.brass",   pos + Vector3(-0.36, 0.97, -0.28), Vector3(0.34, 0.025, 0.08), false)
	# Three-legged wooden craftsman's stool tucked in front of the treadle bench
	var st_p := pos + Vector3(0.06, 0.0, 0.92)
	k.call("cyl", "sk.oak", st_p + Vector3(0.0, 0.48, 0.0), 0.22, 0.06, 12, false)
	for li in 3:
		var la := float(li) * TAU / 3.0 + 0.4
		k.call("cyl", "sk.teak", st_p + Vector3(cos(la) * 0.14, 0.23, sin(la) * 0.14), 0.032, 0.46, 6, false)
	# Rotating horizontal rouge-polishing lap wheel
	var wheel := Node3D.new()
	wheel.position = pos + Vector3(0.06, 1.03, 0.0)
	z.add_child(wheel)
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 0.34; cm.bottom_radius = 0.34; cm.height = 0.07; cm.radial_segments = 20
	disc.mesh = cm; disc.material_override = mats_ref.call("mat", "sk.speculum") as Material; disc.layers = lmask
	wheel.add_child(disc)
	return wheel


## Monastic Butter-Tea Kitchen Hearth, Suspended Copper Cauldron, Steam Wisps, Firewood & Tall Dongmo Churns!
static func butter_tea_hearth(k: RefCounted, pos: Vector3, z: Node3D = null, lmask := 0) -> void:
	# Kiln-brick hearth apron & deep monsoon chimney hood
	k.call("bx", "sk.brick",  pos + Vector3(0.0, 0.48, 0.0), Vector3(3.40, 0.96, 1.56), true)
	k.call("bx", "sk.brick",  pos + Vector3(-1.38, 1.54, -0.10), Vector3(0.56, 1.20, 1.26), true)
	k.call("bx", "sk.brick",  pos + Vector3( 1.38, 1.54, -0.10), Vector3(0.56, 1.20, 1.26), true)
	k.call("bx", "sk.brick",  pos + Vector3( 0.00, 2.75, -0.12), Vector3(3.46, 1.38, 1.48), false)
	k.call("bx", "sk.ember",  pos + Vector3( 0.00, 1.00,  0.04), Vector3(1.68, 0.14, 0.86), false)
	# Suspended hammered-copper butter-tea cauldron over live hearth fire + copper kettle on apron!
	var caul_p: Array[Vector2] = [
		Vector2(0.24, 0.00), Vector2(0.52, 0.18), Vector2(0.56, 0.46),
		Vector2(0.46, 0.62), Vector2(0.52, 0.68),
	]
	k.call("lathe_at", "sk.copper", Vector2(pos.x, pos.z + 0.06), caul_p, 16, pos.y + 1.16)
	k.call("cyl", "sk.brass", pos + Vector3(0.0, 2.12, 0.06), 0.032, 0.72, 8, false)
	# Copper tea kettle resting on left brick hob
	k.call("cyl", "sk.copper", pos + Vector3(-0.96, 1.14, 0.34), 0.18, 0.28, 12, false)
	k.call("cyl", "sk.brass",  pos + Vector3(-0.96, 1.30, 0.34), 0.12, 0.05, 10, false)
	# Stacked split monsoon firewood logs beside left cheek of hearth
	for li in 4:
		k.call("bx", "sk.bark", pos + Vector3(-2.22, 0.14 + float(li) * 0.16, 0.10), Vector3(0.76, 0.13, 0.56), false)
	# Soft rising cauldron steam wisp when z is provided!
	if z != null:
		var steam := MeshInstance3D.new()
		var scm := CylinderMesh.new(); scm.top_radius = 0.48; scm.bottom_radius = 0.24; scm.height = 1.10; scm.radial_segments = 12
		scm.cap_top = false; scm.cap_bottom = false
		steam.mesh = scm; steam.material_override = volumetric_beam_mat(Color(1.0, 0.94, 0.84), 0.55)
		steam.position = pos + Vector3(0.0, 2.18, 0.08); steam.layers = lmask
		steam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(steam)
	# Tall brass-banded coopered oak Dongmo butter-tea churns standing prominently beside the hearth!
	for ci in 2:
		var cp := pos + Vector3(2.25 + float(ci) * 0.68, 0.0, 0.32)
		k.call("cyl", "sk.oak",   cp + Vector3(0.0, 0.60, 0.0), 0.22, 1.20, 14, true)
		k.call("cyl", "sk.brass", cp + Vector3(0.0, 0.24, 0.0), 0.236, 0.055, 14, false)
		k.call("cyl", "sk.brass", cp + Vector3(0.0, 0.62, 0.0), 0.236, 0.055, 14, false)
		k.call("cyl", "sk.brass", cp + Vector3(0.0, 1.02, 0.0), 0.236, 0.055, 14, false)
		k.call("cyl", "sk.teak",  cp + Vector3(0.0, 1.44, 0.0), 0.036, 0.66, 8, false)
		k.call("bx",  "sk.oak",   cp + Vector3(0.0, 1.76, 0.0), Vector3(0.32, 0.06, 0.07), false)


## Colossal 3D Rift-Watch Scout Bearing Relief Table (with legged pedestal, astrolabe & brass dividers!)
static func scout_bearing_table(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	# Heavy carved teak trestle legs + recessed base apron (replaces flat black box!)
	for sx: float in [-1.85, 1.85]:
		for sz: float in [-1.25, 1.25]:
			k.call("bx", "sk.teak", pos + Vector3(sx, 0.42, sz), Vector3(0.24, 0.84, 0.24), false)
	k.call("bx", "sk.cedar",   pos + Vector3(0.0, 0.72, 0.0), Vector3(4.12, 0.30, 2.92), false)
	k.call("bx", "sk.teak",    pos + Vector3(0.0, 0.22, 0.0), Vector3(3.60, 0.12, 0.22), false)
	k.call("bx", "sk.brass",   pos + Vector3(0.0, 0.90, 0.0), Vector3(4.32, 0.08, 3.12), false)
	k.k.call("sol_box", pos.x - 2.16, pos.y, pos.z - 1.56, pos.x + 2.16, pos.y + 0.98, pos.z + 1.56)
	# Recessed Lower Lake Qiblai basin (blue-teal), Strongbow Scarp ridges & Rift shelf in 3D relief!
	k.call("bx", "sk.lake",    pos + Vector3(-0.35, 0.95, -0.35), Vector3(2.20, 0.05, 1.50), false)
	k.call("bx", "sk.hill",    pos + Vector3(-1.35, 1.02,  0.45), Vector3(1.15, 0.16, 1.45), false)
	k.call("bx", "sk.crag",    pos + Vector3( 1.20, 1.10, -0.10), Vector3(1.30, 0.30, 2.20), false)
	k.call("bx", "sk.basalt",  pos + Vector3( 0.20, 1.04,  0.88), Vector3(2.10, 0.18, 0.72), false)
	# Brass sighting astrolabe & rolled chart sitting on table corner rim!
	k.call("cyl", "sk.gilt",  pos + Vector3(-1.72, 1.02, -1.16), 0.16, 0.04, 14, false)
	k.call("cyl", "sk.parch", pos + Vector3( 1.65, 1.01, -1.18), 0.055, 0.62, 10, false)
	# Glowing Goldclaw (BF-13) Raid Marker Pins updated live by Cross-Zone Link #1!
	var pin_mat := StandardMaterial3D.new()
	pin_mat.albedo_color = Color(0.96, 0.20, 0.12)
	pin_mat.emission_enabled = true; pin_mat.emission = Color(1.0, 0.24, 0.12)
	pin_mat.emission_energy_multiplier = 1.4
	var pins: Array[MeshInstance3D] = []
	for pp: Vector3 in [
		Vector3( 0.85, 1.28,  0.65),
		Vector3( 1.15, 1.32,  0.15),
		Vector3( 0.30, 1.20,  0.96),
		Vector3(-0.95, 1.18,  0.72),
	]:
		var pin := MeshInstance3D.new()
		var pcm := CylinderMesh.new(); pcm.top_radius = 0.018; pcm.bottom_radius = 0.065; pcm.height = 0.24; pcm.radial_segments = 8
		pin.mesh = pcm; pin.material_override = pin_mat; pin.position = pos + pp; pin.layers = lmask
		z.add_child(pin); pins.append(pin)
	# Golden Sekriḍ Monastery marker pin at north shore of Lake Qiblai!
	var sk_pin := MeshInstance3D.new()
	var scm := CylinderMesh.new(); scm.top_radius = 0.025; scm.bottom_radius = 0.08; scm.height = 0.30; scm.radial_segments = 10
	sk_pin.mesh = scm; sk_pin.material_override = mats_ref.call("mat", "sk.gilt") as Material
	sk_pin.position = pos + Vector3(-0.35, 1.14, -0.92); sk_pin.layers = lmask
	z.add_child(sk_pin)
	return {"pins": pins, "pin_mat": pin_mat}


## Knotted Lizardman Band Tally-Cord Wall (ord_crimson_tally_cord)
static func tally_cord_rack(k: RefCounted, pos: Vector3, length := 4.4) -> void:
	k.call("bx", "sk.teak", pos + Vector3(0.0, 2.38, 0.0), Vector3(length, 0.16, 0.22), false)
	k.call("bx", "sk.brass", pos + Vector3(0.0, 2.26, 0.06), Vector3(length - 0.16, 0.06, 0.06), false)
	var cols := ["sk.crimson", "sk.saffron", "sk.teal", "sk.crimson", "sk.bone"]
	var n := int(length / 0.36)
	for ci in n:
		var cx := (float(ci) - float(n - 1) * 0.5) * 0.34
		var h := 1.18 + float((ci * 7) % 4) * 0.18
		var ck: String = cols[ci % cols.size()]
		k.call("cyl", ck, pos + Vector3(cx, 2.24 - h * 0.5, 0.08), 0.018, h, 6, false)
		for ki in 3:
			var ky := 2.02 - float(ki) * 0.32 - float(ci % 3) * 0.07
			k.call("cyl", "sk.gilt" if ki == 1 else ck, pos + Vector3(cx, ky, 0.08), 0.042, 0.065, 8, false)


## RESONANT CHIME CISTERN DIRECTLY PLUMB BENEATH THE BATTLEFIELD OATH-STONE (Zone VIII!)
static func chime_cistern(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	# Circular basalt basin coping (r = 2.65 m) with pale submerged bed visible under clear rippling water!
	var rim_p: Array[Vector2] = [
		Vector2(2.72, 0.00), Vector2(2.72, 0.66), Vector2(2.38, 0.72),
		Vector2(2.14, 0.66), Vector2(2.14, 0.20), Vector2(0.06, 0.20),
	]
	k.call("lathe_at", "sk.basalt", Vector2(pos.x, pos.z), rim_p, 24, pos.y - 0.04)
	k.k.call("sol_cyl", pos, 2.66, 0.66)
	k.call("cyl", "sk.trav",   pos + Vector3(0.0, 0.24, 0.0), 2.10, 0.08, 24, false)
	var water := MeshInstance3D.new()
	var wcm := CylinderMesh.new(); wcm.top_radius = 2.14; wcm.bottom_radius = 2.14; wcm.height = 0.06; wcm.radial_segments = 24
	water.mesh = wcm; water.material_override = mats_ref.call("mat", "sk.water.glow") as Material
	water.position = pos + Vector3(0.0, 0.50, 0.0); water.layers = lmask
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(water)
	# Four slender basalt piers with carved plinths & ceiling capitals cleanly seating into Crypt slab (+0.84 m)!
	for pi in 4:
		var a := float(pi) * TAU / 4.0 + PI * 0.25
		var pp := pos + Vector3(cos(a) * 2.48, 0.0, sin(a) * 2.48)
		k.call("bx",  "sk.basalt",   pp + Vector3(0.0, 0.14, 0.0), Vector3(0.58, 0.28, 0.58), false)
		k.call("cyl", "sk.basalt.d", pp + Vector3(0.0, 2.12, 0.0), 0.22, 4.18, 12, true)
		k.call("bx",  "sk.basalt",   pp + Vector3(0.0, 4.14, 0.0), Vector3(0.64, 0.24, 0.64), false)
		k.call("bx",  "sk.bronze.c", pp + Vector3(0.0, 3.98, 0.0), Vector3(0.56, 0.07, 0.56), false)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = 1.56; tm.outer_radius = 1.66; tm.rings = 28
	ring.mesh = tm; ring.material_override = mats_ref.call("mat", "sk.bronze.c") as Material
	ring.position = pos + Vector3(0.0, 3.12, 0.0); ring.layers = lmask
	z.add_child(ring)
	# 8 suspended cast-bronze resonant tubular chimes over the water
	for ci in 8:
		var a := float(ci) * TAU / 8.0
		var ch_h := 0.88 + float(ci % 3) * 0.18
		k.call("cyl", "sk.bronze.v" if ci % 2 == 0 else "sk.bronze.c",
			pos + Vector3(cos(a) * 1.61, 3.06 - ch_h * 0.5, sin(a) * 1.61), 0.048, ch_h, 10, false)
	return {"water": water, "ring": ring}


## Monastic 4-Legged Writing Desk, Trestle Refectory Table, Legged Bench, Charpoy Dormitory Cot, Chest & Spyglass!
static func writing_desk(k: RefCounted, pos: Vector3, w := 2.0) -> void:
	var hw := w * 0.5 - 0.10
	for sx: float in [-hw, hw]:
		for sz: float in [-0.36, 0.36]:
			k.call("bx", "sk.teak", pos + Vector3(sx, 0.39, sz), Vector3(0.09, 0.78, 0.09), false)
	k.call("bx", "sk.cedar", pos + Vector3(0.0, 0.72, 0.0), Vector3(w - 0.10, 0.12, 0.76), false)
	k.call("bx", "sk.teak",  pos + Vector3(0.0, 0.20, -0.32), Vector3(w - 0.14, 0.07, 0.07), false)
	k.call("bx", "sk.oak",   pos + Vector3(0.0, 0.82, 0.0), Vector3(w + 0.12, 0.08, 0.96), false)
	k.k.call("sol_box", pos.x - w * 0.5 - 0.04, pos.y, pos.z - 0.46, pos.x + w * 0.5 + 0.04, pos.y + 0.86, pos.z + 0.46)
	k.call("bx",  "sk.parch", pos + Vector3(-0.24, 0.88, 0.04), Vector3(0.56, 0.03, 0.42), false)
	k.call("cyl", "sk.parch", pos + Vector3(-0.68, 0.89, -0.18), 0.045, 0.38, 8, false)
	k.call("cyl", "sk.brass", pos + Vector3( 0.46, 0.94, -0.14), 0.06, 0.14, 8, false)


static func refectory_table(k: RefCounted, pos: Vector3, l := 3.6) -> void:
	var hl := l * 0.5 - 0.28
	for sx: float in [-hl, hl]:
		k.call("bx", "sk.teak",  pos + Vector3(sx, 0.38,  0.40), Vector3(0.11, 0.76, 0.11), false)
		k.call("bx", "sk.teak",  pos + Vector3(sx, 0.38, -0.40), Vector3(0.11, 0.76, 0.11), false)
		k.call("bx", "sk.cedar", pos + Vector3(sx, 0.18,  0.00), Vector3(0.10, 0.09, 0.92), false)
		k.call("bx", "sk.cedar", pos + Vector3(sx, 0.68,  0.00), Vector3(0.10, 0.10, 0.86), false)
	k.call("bx", "sk.teak", pos + Vector3(0.0, 0.20, 0.0), Vector3(l - 0.44, 0.10, 0.12), false)
	k.call("bx", "sk.oak",  pos + Vector3(0.0, 0.80, 0.0), Vector3(l + 0.16, 0.08, 1.18), false)
	k.k.call("sol_box", pos.x - l * 0.5 - 0.06, pos.y, pos.z - 0.58, pos.x + l * 0.5 + 0.06, pos.y + 0.84, pos.z + 0.58)
	# Porcelain butter-tea bowls, wooden tsampa plates & central hammered brass tea-kettle!
	k.call("cyl", "sk.copper", pos + Vector3(0.0, 0.98, 0.0), 0.15, 0.26, 12, false)
	k.call("cyl", "sk.brass",  pos + Vector3(0.0, 1.12, 0.0), 0.10, 0.05, 10, false)
	for bi in 4:
		var bx_off := (float(bi) - 1.5) * 0.84
		k.call("cyl", "sk.porcelain", pos + Vector3(bx_off, 0.89,  0.28), 0.11, 0.10, 10, false)
		k.call("cyl", "sk.porcelain", pos + Vector3(bx_off, 0.89, -0.28), 0.11, 0.10, 10, false)
		k.call("cyl", "sk.oak",       pos + Vector3(bx_off + 0.22, 0.86, 0.26), 0.10, 0.03, 10, false)


## Genuine Legged Monastic Teak & Oiled-Oak Bench (top at y = 0.46 m -> monks sit cleanly ON TOP with zero clipping!)
static func legged_bench(k: RefCounted, pos: Vector3, l := 4.0, along_z := false) -> void:
	var hl := l * 0.5 - 0.26
	for u: float in [-hl, 0.0, hl]:
		if along_z:
			k.call("bx", "sk.teak", pos + Vector3( 0.14, 0.21, u), Vector3(0.075, 0.42, 0.075), false)
			k.call("bx", "sk.teak", pos + Vector3(-0.14, 0.21, u), Vector3(0.075, 0.42, 0.075), false)
			k.call("bx", "sk.cedar", pos + Vector3(0.0,  0.14, u), Vector3(0.32,  0.06, 0.065), false)
		else:
			k.call("bx", "sk.teak", pos + Vector3(u, 0.21,  0.14), Vector3(0.075, 0.42, 0.075), false)
			k.call("bx", "sk.teak", pos + Vector3(u, 0.21, -0.14), Vector3(0.075, 0.42, 0.075), false)
			k.call("bx", "sk.cedar", pos + Vector3(u, 0.14, 0.0),  Vector3(0.065, 0.06, 0.32), false)
	if along_z:
		k.call("bx", "sk.teak", pos + Vector3(0.0, 0.14, 0.0), Vector3(0.07, 0.06, l - 0.48), false)
		k.call("bx", "sk.oak",  pos + Vector3(0.0, 0.43, 0.0), Vector3(0.46, 0.06, l), false)
		k.k.call("sol_box", pos.x - 0.23, pos.y, pos.z - l * 0.5, pos.x + 0.23, pos.y + 0.46, pos.z + l * 0.5)
	else:
		k.call("bx", "sk.teak", pos + Vector3(0.0, 0.14, 0.0), Vector3(l - 0.48, 0.06, 0.07), false)
		k.call("bx", "sk.oak",  pos + Vector3(0.0, 0.43, 0.0), Vector3(l, 0.06, 0.46), false)
		k.k.call("sol_box", pos.x - l * 0.5, pos.y, pos.z - 0.23, pos.x + l * 0.5, pos.y + 0.46, pos.z + 0.23)


## Full-Scale Carved Monsoon-Teak Charpoy Bed with Headboard, Quilted Crimson/Ochre Blanket, Bolster & Satchel!
static func dormitory_cot(k: RefCounted, pos: Vector3) -> void:
	# Four carved corner posts & solid slatted bed frame (visible open space beneath!)
	for sx: float in [-0.52, 0.52]:
		k.call("bx", "sk.teak", pos + Vector3(sx, 0.54, -1.02), Vector3(0.09, 1.08, 0.09), false)
		k.call("bx", "sk.teak", pos + Vector3(sx, 0.36,  1.02), Vector3(0.09, 0.72, 0.09), false)
	k.call("bx", "sk.cedar", pos + Vector3(0.0, 0.80, -1.02), Vector3(1.04, 0.44, 0.07), false) # Carved headboard
	k.call("bx", "sk.saffron", pos + Vector3(0.0, 1.04, -1.02), Vector3(1.12, 0.06, 0.09), false)
	k.call("bx", "sk.teak",  pos + Vector3(0.0, 0.42,  0.00), Vector3(1.12, 0.12, 2.08), false)
	k.k.call("sol_box", pos.x - 0.56, pos.y, pos.z - 1.06, pos.x + 0.56, pos.y + 0.62, pos.z + 1.06)
	# Woven reed mattress, off-white linen sheet, folded crimson monastic blanket & saffron bolster!
	k.call("bx", "sk.reed",     pos + Vector3(0.0, 0.51,  0.00), Vector3(1.02, 0.09, 1.96), false)
	k.call("bx", "sk.linen",    pos + Vector3(0.0, 0.58, -0.04), Vector3(0.96, 0.07, 1.78), false)
	k.call("bx", "sk.crimson",  pos + Vector3(0.0, 0.64,  0.44), Vector3(0.98, 0.08, 0.88), false)
	k.call("bx", "sk.saffron.c",pos + Vector3(0.0, 0.66, -0.72), Vector3(0.76, 0.18, 0.30), false)
	# Pilgrim woven travel satchel & pair of wooden monsoon sandals neatly tucked beside bed!
	k.call("bx", "sk.oak",      pos + Vector3(0.0, 0.14,  1.24), Vector3(0.46, 0.28, 0.26), false)
	k.call("bx", "sk.cedar",    pos + Vector3(-0.34, 0.03, 1.24), Vector3(0.11, 0.05, 0.26), false)
	k.call("bx", "sk.cedar",    pos + Vector3(-0.18, 0.03, 1.24), Vector3(0.11, 0.05, 0.26), false)


static func archival_chest(k: RefCounted, pos: Vector3, body_m := "sk.bronze.d", trim_m := "sk.gilt") -> void:
	k.call("bx", body_m, pos + Vector3(0.0, 0.34, 0.0), Vector3(1.14, 0.68, 0.68), true)
	k.call("bx", trim_m, pos + Vector3(0.0, 0.70, 0.0), Vector3(1.18, 0.07, 0.72), false)
	for sx: float in [-0.36, 0.36]:
		k.call("bx", trim_m, pos + Vector3(sx, 0.34, 0.35), Vector3(0.08, 0.68, 0.03), false)


static func crimson_spyglass(k: RefCounted, z: Node3D, pos: Vector3, yaw_rad: float, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	k.call("cyl", "sk.teak",  pos + Vector3(0.0, 0.66, 0.0), 0.10, 1.32, 10, true)
	k.call("cyl", "sk.brass", pos + Vector3(0.0, 0.12, 0.0), 0.36, 0.24, 12, false)
	var tube := MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 0.085; cm.bottom_radius = 0.055; cm.height = 1.18; cm.radial_segments = 14
	tube.mesh = cm; tube.material_override = mats_ref.call("mat", "sk.brass") as Material
	tube.position = pos + Vector3(0.0, 1.44, 0.0)
	tube.rotation = Vector3(PI * 0.46, yaw_rad, 0.0); tube.layers = lmask
	z.add_child(tube)
