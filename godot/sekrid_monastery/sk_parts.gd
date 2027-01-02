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

## Soft Additive Fresnel Volumetric Sun-Shaft / Light-Chute / Heliograph Beam Shader
## Includes smooth camera-proximity fade so cameras near a shaft NEVER wash out into milky fog!
const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")

static var _vol_beam_shader: Shader = null
static var _smoke_shader: Shader = null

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
	float fres = pow(ndv, 3.10);
	float v_fade = smoothstep(0.0, 0.24, UV.y) * smoothstep(1.0, 0.16, UV.y);
	float cam_d = length(VERTEX);
	float near_fade = smoothstep(2.4, 6.4, cam_d);
	float shimmer = 0.84 + 0.16 * sin(UV.x * 18.84955 + UV.y * 11.0);
	float a = clamp(fres * v_fade * near_fade * shimmer * 0.15 * u_strength, 0.0, 0.26);
	ALBEDO = u_color;
	ALPHA = a;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _vol_beam_shader
	sm.set_shader_parameter("u_color", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("u_strength", strength)
	return sm


## Delicate Translucent Wispy Smoke Shader for Incense Censers & Kitchen Cauldron Steam (ZERO opaque cones!)
static func wispy_smoke_mat(col: Color, strength := 0.8) -> ShaderMaterial:
	if _smoke_shader == null:
		_smoke_shader = Shader.new()
		_smoke_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;
uniform vec3 u_color = vec3(0.95, 0.88, 0.78);
uniform float u_strength = 0.8;
void fragment() {
	float ndv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float edge = pow(ndv, 2.4);
	float v_fade = smoothstep(0.0, 0.28, UV.y) * smoothstep(1.0, 0.22, UV.y);
	float w1 = 0.5 + 0.5 * sin(UV.x * 12.56637 + UV.y * 9.5);
	float w2 = 0.5 + 0.5 * cos(UV.x * 18.84955 - UV.y * 14.0);
	float wisp = pow(w1 * 0.6 + w2 * 0.4, 1.8);
	float a = clamp(edge * v_fade * wisp * 0.14 * u_strength, 0.0, 0.15);
	ALBEDO = u_color;
	ALPHA = a;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _smoke_shader
	sm.set_shader_parameter("u_color", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("u_strength", strength)
	return sm


## Soft Billboarded Additive Optical Sun-Glint Flare (blinding core + warm bloom + razor-soft tapered streaks -> ZERO solid bars!)
static func optical_flare_mat(col := Color(1.0, 0.92, 0.58), strength := 2.2) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;
uniform vec3 u_col = vec3(1.0, 0.92, 0.58);
uniform float u_strength = 2.2;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(INV_VIEW_MATRIX[0].xyz, 0.0),
		vec4(INV_VIEW_MATRIX[1].xyz, 0.0),
		vec4(INV_VIEW_MATRIX[2].xyz, 0.0),
		vec4(MODEL_MATRIX[3].xyz, 1.0)
	);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float core = exp(-r * r * 36.0);
	float halo = exp(-r * r * 5.2) * 0.45;
	float ang = atan(p.y, p.x);
	float rays = pow(abs(cos(ang * 3.0)), 22.0) * exp(-r * 3.4) * 0.58;
	float streak = exp(-abs(p.y) * 28.0) * exp(-abs(p.x) * 2.4) * 0.52;
	float edge = smoothstep(1.0, 0.65, r);
	float inten = (core * 1.45 + halo + rays + streak) * edge * u_strength;
	ALBEDO = mix(u_col, vec3(1.0, 0.99, 0.94), clamp(core * 1.2, 0.0, 1.0)) * inten;
	ALPHA = clamp(inten, 0.0, 1.0);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("u_col", Vector3(col.r, col.g, col.b))
	sm.set_shader_parameter("u_strength", strength)
	return sm


## Sleek Beeswax Candle + Tapered Teardrop Amber Flame (replaces stubby matte white eggs!)
static func tapered_flame(parent: Node3D, pos: Vector3, scale_k: float, m_wax: Material, m_flm: Material, lmask: int, add_stub := true) -> void:
	if add_stub:
		var wax := MeshInstance3D.new()
		var wcm := CylinderMesh.new()
		wcm.top_radius = 0.026 * scale_k; wcm.bottom_radius = 0.030 * scale_k
		wcm.height = 0.095 * scale_k; wcm.radial_segments = 8
		wax.mesh = wcm; wax.material_override = m_wax
		wax.position = pos + Vector3(0.0, 0.045 * scale_k, 0.0); wax.layers = lmask
		wax.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(wax)
	var fy := (0.115 if add_stub else 0.035) * scale_k
	var flm := MeshInstance3D.new()
	var fcm := CylinderMesh.new()
	fcm.top_radius = 0.002 * scale_k; fcm.bottom_radius = 0.020 * scale_k
	fcm.height = 0.075 * scale_k; fcm.radial_segments = 8
	flm.mesh = fcm; flm.material_override = m_flm
	flm.position = pos + Vector3(0.0, fy, 0.0); flm.layers = lmask
	flm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(flm)


## 3-Tier Carved Timber Bracket Corbel Beam visibly bearing on BOTH walls (replaces glued-on black cubes!)
static func corbelled_beam(k: RefCounted, center: Vector3, span: float, along_x: bool, beam_m := "sk.cedar", corbel_m := "sk.teak") -> void:
	var half := span * 0.5
	if along_x:
		k.call("bx", beam_m,   center, Vector3(span, 0.28, 0.28), false)
		k.call("bx", corbel_m, center + Vector3(0.0, 0.16, 0.0), Vector3(span - 0.06, 0.07, 0.34), false)
		for sx: float in [-1.0, 1.0]:
			var wx := sx * (half - 0.08)
			k.call("bx", corbel_m, center + Vector3(wx - sx * 0.36, -0.22, 0.0), Vector3(0.96, 0.18, 0.32), false)
			k.call("bx", corbel_m, center + Vector3(wx - sx * 0.22, -0.40, 0.0), Vector3(0.62, 0.20, 0.28), false)
			k.call("bx", beam_m,   center + Vector3(wx - sx * 0.10, -0.64, 0.0), Vector3(0.32, 0.32, 0.26), false)
	else:
		k.call("bx", beam_m,   center, Vector3(0.28, 0.28, span), false)
		k.call("bx", corbel_m, center + Vector3(0.0, 0.16, 0.0), Vector3(0.34, 0.07, span - 0.06), false)
		for sz: float in [-1.0, 1.0]:
			var wz := sz * (half - 0.08)
			k.call("bx", corbel_m, center + Vector3(0.0, -0.22, wz - sz * 0.36), Vector3(0.32, 0.18, 0.96), false)
			k.call("bx", corbel_m, center + Vector3(0.0, -0.40, wz - sz * 0.22), Vector3(0.28, 0.20, 0.62), false)
			k.call("bx", beam_m,   center + Vector3(0.0, -0.64, wz - sz * 0.10), Vector3(0.26, 0.32, 0.32), false)


## Qiblai Monastic Silk-Brocade Thangka Hanging on Carved Gilded Scroll Rods (strictly Dukhang/monastic halls!)
static func monastic_thangka(k: RefCounted, pos: Vector3, face_dir_x: float, w := 1.45, h := 2.45) -> void:
	var n := Vector3(face_dir_x, 0.0, 0.0)
	# Upper & lower carved gilt roller rods mounted on wall brackets
	k.call("bx", "sk.gilt",      pos + n * 0.12 + Vector3(0.0,  h * 0.50, 0.0), Vector3(0.09, 0.09, w + 0.34), false)
	k.call("bx", "sk.gilt",      pos + n * 0.12 + Vector3(0.0, -h * 0.50, 0.0), Vector3(0.09, 0.09, w + 0.26), false)
	k.call("bx", "sk.saffron.c", pos + n * 0.07,                                Vector3(0.05, h, w), false)
	k.call("bx", "sk.brocade",   pos + n * 0.10,                                Vector3(0.04, h - 0.34, w - 0.28), false)
	k.call("bx", "sk.teal",      pos + n * 0.12 + Vector3(0.0,  h * 0.12, 0.0), Vector3(0.04, 0.54, w * 0.54), false)
	k.call("bx", "sk.gilt",      pos + n * 0.14 + Vector3(0.0,  h * 0.12, 0.0), Vector3(0.03, 0.28, 0.28), false)
	k.call("bx", "sk.band",      pos + n * 0.12 + Vector3(0.0, -h * 0.24, 0.0), Vector3(0.04, 0.26, w - 0.44), false)


## Tiered Brass Butter-Lamp & Bronze Offering-Bowl Stand (lived-in Dukhang clutter!)
static func offerings_stand(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	k.call("bx", "sk.oxblood", pos + Vector3(0.0, 0.42, 0.0), Vector3(1.16, 0.84, 0.52), true)
	k.call("bx", "sk.gilt",    pos + Vector3(0.0, 0.86, 0.0), Vector3(1.22, 0.06, 0.58), false)
	k.call("bx", "sk.teak",    pos + Vector3(0.0, 1.04, -0.10), Vector3(1.06, 0.32, 0.24), false)
	k.call("bx", "sk.brass",   pos + Vector3(0.0, 1.22, -0.10), Vector3(1.10, 0.05, 0.28), false)
	var m_wax: Material = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material = mats_ref.call("mat", "sk.glow.candle") as Material
	for i in 4:
		var ox := (float(i) - 1.5) * 0.28
		k.call("cyl", "sk.brass", pos + Vector3(ox, 0.94, 0.14), 0.075, 0.10, 10, false)
		tapered_flame(z, pos + Vector3(ox, 0.98, 0.14), 0.85, m_wax, m_flm, lmask, false)
	for j in 3:
		var ux := (float(j) - 1.0) * 0.34
		k.call("cyl", "sk.copper", pos + Vector3(ux, 1.30, -0.10), 0.09, 0.12, 10, false)
		tapered_flame(z, pos + Vector3(ux, 1.36, -0.10), 0.92, m_wax, m_flm, lmask, true)


## Sculpted Terracotta Temple Planter Urn with Grounded Arching Tropical Palm Fronds (ZERO floating blades!)
static func palm_urn(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var urn_p: Array[Vector2] = [
		Vector2(0.38, 0.00), Vector2(0.48, 0.12), Vector2(0.44, 0.24),
		Vector2(0.60, 0.56), Vector2(0.58, 0.78), Vector2(0.66, 0.88),
		Vector2(0.52, 0.90), Vector2(0.46, 0.74),
	]
	k.call("lathe_at", "sk.terra", Vector2(pos.x, pos.z), urn_p, 16, pos.y - 0.02)
	k.call("cyl", "sk.gilt", pos + Vector3(0.0, 0.88, 0.0), 0.64, 0.04, 16, false)
	# Rounded fertile dark soil mound filling the pot heart
	var soil_p: Array[Vector2] = [Vector2(0.48, 0.00), Vector2(0.46, 0.08), Vector2(0.28, 0.15), Vector2(0.05, 0.18)]
	k.call("lathe_at", "sk.bark", Vector2(pos.x, pos.z), soil_p, 12, pos.y + 0.72)
	# Central braided palm crown heart anchored inside soil
	k.call("cyl", "sk.bark", pos + Vector3(0.0, 0.96, 0.0), 0.13, 0.28, 10, false)
	k.k.call("sol_cyl", pos, 0.60, 0.92)
	var m_l1: Material = mats_ref.call("mat", "sk.leaf") as Material
	var m_l2: Material = mats_ref.call("mat", "sk.leaf.d") as Material
	var m_st: Material = mats_ref.call("mat", "sk.bark") as Material
	# Build every frond end-to-end as a graceful 4-segment arching pinnate frond with V-folded leaflets & tapered spear tip!
	var crown := pos + Vector3(0.0, 0.94, 0.0)
	for tier in 2:
		var n_f := 9 if tier == 0 else 7
		var seg_lens: Array = [0.34, 0.34, 0.30, 0.24] if tier == 0 else [0.32, 0.30, 0.26, 0.20]
		var pitches: Array  = [1.04, 0.56, 0.06, -0.44] if tier == 0 else [1.24, 0.84, 0.34, -0.14]
		var leaf_w: Array   = [0.09, 0.14, 0.11, 0.05] if tier == 0 else [0.08, 0.12, 0.09, 0.04]
		for fi in n_f:
			var a := float(fi) * TAU / float(n_f) + float(tier) * 0.38
			var dir_h := Vector3(sin(a), 0.0, cos(a))
			var cur := crown + dir_h * 0.04 + Vector3(0.0, float(tier) * 0.07, 0.0)
			for si in 4:
				var sl := float(seg_lens[si])
				var pit := float(pitches[si])
				var lw := float(leaf_w[si])
				var dv := dir_h * (cos(pit) * sl) + Vector3(0.0, sin(pit) * sl, 0.0)
				var nxt := cur + dv
				var mid := (cur + nxt) * 0.5
				var fwd := dv.normalized()
				var right := fwd.cross(Vector3.UP)
				if right.length() < 0.01:
					right = Vector3.RIGHT
				right = right.normalized()
				var up := right.cross(fwd).normalized()
				# Slender tapering central palm rachis (right-handed Basis: right x fwd = +up!)
				var rib := MeshInstance3D.new()
				var rcm := CylinderMesh.new()
				rcm.top_radius = maxf(0.004, 0.015 - float(si) * 0.003)
				rcm.bottom_radius = maxf(0.007, 0.019 - float(si) * 0.003)
				rcm.height = sl + 0.04; rcm.radial_segments = 5
				rib.mesh = rcm; rib.material_override = m_st if si == 0 else m_l2
				rib.transform = Transform3D(Basis(right, fwd, up), mid)
				rib.layers = lmask
				z.add_child(rib)
				if si < 3:
					# Paired V-folded tapering pinnate leaflets fanning smoothly off each side of the rachis
					for sub in 2:
						var sub_t := -0.22 + float(sub) * 0.44
						var sub_p := mid + fwd * (sub_t * sl)
						for side_s: float in [-1.0, 1.0]:
							var l_dir := (right * side_s * 0.86 + fwd * 0.46 - up * 0.22).normalized()
							var l_side := l_dir.cross(up).normalized()
							var l_up := l_side.cross(l_dir).normalized()
							var l_len := lw * (1.25 if sub == 0 else 1.10)
							var leaf := MeshInstance3D.new()
							var lcm := CylinderMesh.new()
							lcm.top_radius = 0.003; lcm.bottom_radius = 0.028; lcm.height = l_len; lcm.radial_segments = 4
							leaf.mesh = lcm; leaf.material_override = m_l1 if (fi + si + sub + tier) % 2 == 0 else m_l2
							leaf.transform = Transform3D(Basis(l_side * 1.1, l_dir, l_up * 0.28), sub_p + l_dir * (l_len * 0.45))
							leaf.layers = lmask
							z.add_child(leaf)
				else:
					# Crisp pointed spear-tip finishing the frond naturally!
					var tip := MeshInstance3D.new()
					var tcm := CylinderMesh.new()
					tcm.top_radius = 0.002; tcm.bottom_radius = 0.048; tcm.height = sl + 0.08; tcm.radial_segments = 6
					tip.mesh = tcm; tip.material_override = m_l1
					tip.transform = Transform3D(Basis(right * 1.25, fwd, up * 0.22), mid + fwd * 0.02)
					tip.layers = lmask
					z.add_child(tip)
				cur = nxt - dv * 0.05


## Slender Three-Legged Cast-Bronze Tripod Fire Brazier with Exact Vector-Aligned Legs, Paw Feet & Ash Tray!
static func bronze_tripod_brazier(k: RefCounted, z: Node3D, pos: Vector3, lmask: int, use_meshy := false) -> void:
	var mats_ref: RefCounted = z.get("mats")
	var m_bd: Material = mats_ref.call("mat", "sk.bronze.d") as Material
	var m_bc: Material = mats_ref.call("mat", "sk.bronze.c") as Material
	var m_wax: Material = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material = mats_ref.call("mat", "sk.glow.candle") as Material
	if use_meshy and KMeshyProps.place(z, "meshy_xanadu_incense_brazier", pos, 0.0, 1.05, true, false, lmask) != null:
		tapered_flame(z, pos + Vector3(0.0, 0.96, 0.0), 1.45, m_wax, m_flm, lmask, false)
		k.k.call("sol_cyl", pos, 0.44, 1.02)
		return
	# Grounded circular cast-bronze ash-catch tray (embedded 2 cm into floor -> ZERO coplanar!) + grey hearth ash layer
	k.call("cyl", "sk.bronze.d", pos + Vector3(0.0, 0.008, 0.0), 0.44, 0.056, 16, false)
	k.call("cyl", "sk.ash",      pos + Vector3(0.0, 0.036, 0.0), 0.36, 0.022, 14, false)
	# Three splayed cast-bronze tripod legs computed analytically from bowl socket -> exact paw foot center!
	for li in 3:
		var a := float(li) * TAU / 3.0 + 0.35
		var p_top := pos + Vector3(cos(a) * 0.19, 0.78, sin(a) * 0.19)
		var p_bot := pos + Vector3(cos(a) * 0.31, 0.04, sin(a) * 0.31)
		var axis := p_top - p_bot
		var l_len := axis.length()
		var b_y := axis / l_len
		var b_x := Vector3.RIGHT.cross(b_y)
		if b_x.length() < 0.01:
			b_x = Vector3.FORWARD.cross(b_y)
		b_x = b_x.normalized()
		var b_z := b_x.cross(b_y).normalized()
		var leg := MeshInstance3D.new()
		var lcm := CylinderMesh.new(); lcm.top_radius = 0.026; lcm.bottom_radius = 0.034; lcm.height = l_len + 0.04; lcm.radial_segments = 8
		leg.mesh = lcm; leg.material_override = m_bd
		leg.transform = Transform3D(Basis(b_x, b_y, b_z), (p_top + p_bot) * 0.5)
		leg.layers = lmask
		z.add_child(leg)
		# Cast-bronze lion-paw foot seated directly under p_bot!
		k.call("cyl", "sk.bronze.c", Vector3(p_bot.x, pos.y + 0.045, p_bot.z), 0.062, 0.070, 10, false)
	var ring := MeshInstance3D.new()
	var rtm := TorusMesh.new(); rtm.inner_radius = 0.23; rtm.outer_radius = 0.268; rtm.rings = 18
	ring.mesh = rtm; ring.material_override = m_bc; ring.position = pos + Vector3(0.0, 0.36, 0.0); ring.layers = lmask
	z.add_child(ring)
	# Wide hammered cast-bronze fire-basin & glowing amber charcoal bed
	var bowl_p: Array[Vector2] = [
		Vector2(0.08, 0.00), Vector2(0.24, 0.08), Vector2(0.36, 0.22),
		Vector2(0.42, 0.26), Vector2(0.34, 0.28), Vector2(0.24, 0.16),
	]
	k.call("lathe_at", "sk.bronze.c", Vector2(pos.x, pos.z), bowl_p, 16, pos.y + 0.72)
	k.call("cyl", "sk.soot",  pos + Vector3(0.0, 0.93, 0.0), 0.29, 0.07, 14, false)
	for ci_b in 4:
		var ca_b := float(ci_b) * TAU / 4.0 + 0.45
		k.call("cyl", "sk.ember", pos + Vector3(cos(ca_b) * 0.11, 0.97, sin(ca_b) * 0.11), 0.075, 0.06, 8, false)
	tapered_flame(z, pos + Vector3(0.0, 0.98, 0.0), 1.68, m_wax, m_flm, lmask, false)
	k.k.call("sol_cyl", pos, 0.44, 1.02)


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
	# Aerial banyan buttress roots & spreading crown limbs anchoring the foliage naturally
	for ri in 4:
		var a := float(ri) * TAU / 4.0 + 0.42
		var rp := pos + Vector3(cos(a) * 0.48 * scale_k, 0.92 * scale_k, sin(a) * 0.48 * scale_k)
		k.call("cyl", "sk.bark", rp, 0.068 * scale_k, 1.84 * scale_k, 6, false)
		var bough_p := pos + Vector3(cos(a + 0.25) * 0.78 * scale_k, 2.74 * scale_k, sin(a + 0.25) * 0.78 * scale_k)
		k.call("bx", "sk.bark", bough_p, Vector3(0.20, 0.16, 1.25) * scale_k if ri % 2 == 0 else Vector3(1.25, 0.16, 0.20) * scale_k, false)
	# Layered tropical banyan umbrella canopy: flatter broader lower foliage shelves + irregular sunlit upper tufts!
	var domes := [
		[Vector3( 0.00, 3.35,  0.00), 1.90, 0.92, "sk.leaf.d"],
		[Vector3( 1.48, 2.92,  0.46), 1.38, 0.72, "sk.leaf"],
		[Vector3(-1.46, 2.98, -0.38), 1.44, 0.74, "sk.leaf.d"],
		[Vector3( 0.40, 2.96, -1.42), 1.34, 0.70, "sk.leaf"],
		[Vector3(-0.46, 2.94,  1.38), 1.36, 0.72, "sk.leaf.d"],
		[Vector3( 1.12, 3.44, -0.96), 1.16, 0.66, "sk.leaf"],
		[Vector3(-1.08, 3.46,  0.98), 1.18, 0.68, "sk.leaf"],
		[Vector3( 1.82, 2.76, -0.32), 0.92, 0.56, "sk.leaf.d"],
		[Vector3(-1.74, 2.82,  0.44), 0.96, 0.58, "sk.leaf"],
		[Vector3( 0.72, 3.92,  0.34), 1.08, 0.64, "sk.leaf"],
		[Vector3(-0.68, 3.88, -0.36), 1.04, 0.62, "sk.leaf.d"],
		[Vector3(-0.22, 4.18,  0.64), 0.88, 0.56, "sk.leaf"],
		[Vector3( 0.28, 4.24, -0.52), 0.84, 0.54, "sk.leaf"],
		[Vector3( 0.04, 4.48,  0.04), 0.78, 0.52, "sk.leaf"],
	]
	for d: Array in domes:
		var off: Vector3 = (d[0] as Vector3) * scale_k
		var r: float = float(d[1]) * scale_k
		var h: float = float(d[2]) * scale_k
		# Scalloped flat-bottom umbrella foliage profile (replaces smooth egg blobs!)
		var prof: Array[Vector2] = [
			Vector2(r * 0.36, 0.00), Vector2(r * 0.96, h * 0.14), Vector2(r * 1.04, h * 0.34),
			Vector2(r * 0.88, h * 0.58), Vector2(r * 0.94, h * 0.72), Vector2(r * 0.56, h * 0.92),
			Vector2(r * 0.06, h),
		]
		k.call("lathe_at", str(d[3]), Vector2(pos.x + off.x, pos.z + off.z), prof, 9, pos.y + off.y - h * 0.25)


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
		# Carved monsoon-teak & brass cage lantern for Scriptorium, Tea Cloister & Refectory
		add_c.call("sk.brass",    Vector3(0.0, 0.34 + rod_h * 0.5, 0.0), 0.020, 0.020, rod_h, 8)
		add_c.call("sk.teak",     Vector3(0.0, ceil_y - pos.y - 0.04, 0.0), 0.12, 0.14, 0.08, 10)
		add_c.call("sk.teak",     Vector3(0.0, 0.26, 0.0), 0.10, 0.30, 0.14, 8)
		add_c.call(glow_mat,      Vector3(0.0, 0.02, 0.0), 0.16, 0.14, 0.30, 10)
		for ti in 6:
			var ta := float(ti) * TAU / 6.0
			add_c.call("sk.teak", Vector3(cos(ta) * 0.19, 0.02, sin(ta) * 0.19), 0.015, 0.015, 0.36, 6)
		add_c.call("sk.brass",    Vector3(0.0, 0.02, 0.0), 0.20, 0.20, 0.032, 12)
		add_c.call("sk.brass",    Vector3(0.0, -0.18, 0.0), 0.20, 0.08, 0.08, 10)
	else:
		# Qiblai Crimson Temple Lotus & Gilt Filigree Cage Chandelier Lantern (Dukhang & Kora Cloisters)
		add_c.call("sk.brass",    Vector3(0.0, 0.36 + rod_h * 0.5, 0.0), 0.026, 0.026, rod_h, 8)
		add_c.call("sk.gilt",     Vector3(0.0, ceil_y - pos.y - 0.05, 0.0), 0.18, 0.20, 0.10, 12)
		add_c.call("sk.crimson",  Vector3(0.0, 0.30, 0.0), 0.12, 0.36, 0.16, 12)
		add_c.call("sk.gilt",     Vector3(0.0, 0.20, 0.0), 0.38, 0.34, 0.06, 12)
		add_c.call(glow_mat,      Vector3(0.0, -0.02, 0.0), 0.19, 0.16, 0.36, 12)
		for ci in 6:
			var ca := float(ci) * TAU / 6.0
			add_c.call("sk.bronze.c", Vector3(cos(ca) * 0.23, -0.02, sin(ca) * 0.23), 0.016, 0.016, 0.40, 6)
		add_c.call("sk.gilt",     Vector3(0.0, -0.02, 0.0), 0.25, 0.25, 0.036, 12)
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
	# Damp honed dark-stone drainage apron & 4 bronze courtyard drain grilles ringing the marble fountain kerb
	var r_wet: Array[Vector2] = [Vector2(2.74, 0.00), Vector2(2.74, 0.030), Vector2(2.14, 0.030), Vector2(2.14, 0.00)]
	k.call("lathe_at", "sk.basalt.wet", Vector2(center.x, center.z), r_wet, 24, center.y - 0.012)
	for di in 4:
		var da := float(di) * TAU / 4.0 + PI * 0.25
		var dp := center + Vector3(cos(da) * 2.48, 0.026, sin(da) * 2.48)
		k.call("bx", "sk.bronze.d", dp, Vector3(0.36, 0.022, 0.36), false)
		k.call("bx", "sk.bronze.c", dp + Vector3(0.0, 0.014, 0.0), Vector3(0.28, 0.012, 0.05), false)
		k.call("bx", "sk.bronze.c", dp + Vector3(0.0, 0.014, 0.0), Vector3(0.05, 0.012, 0.28), false)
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
	# Central Unclosing-Eye Marble Ablution Fountain (r = 2.15 m kerb + shimmering deep water, embedded 4 cm!)
	var kerb_p: Array[Vector2] = [
		Vector2(2.15, 0.00), Vector2(2.15, 0.60), Vector2(1.88, 0.66),
		Vector2(1.66, 0.60), Vector2(1.66, 0.20), Vector2(0.05, 0.20),
	]
	k.call("lathe_at", "sk.marble", Vector2(center.x, center.z), kerb_p, 24, center.y - 0.04)
	k.k.call("sol_cyl", center, 2.12, 0.64)
	# Submerged turquoise tile bed + glossy deep water + sculpted concentric ripples & live arching water jets!
	k.call("cyl", "sk.teal.d", center + Vector3(0.0, 0.24, 0.0), 1.64, 0.06, 24, false)
	var sp_p: Array[Vector2] = [
		Vector2(0.48, 0.00), Vector2(0.36, 0.24), Vector2(0.24, 0.72),
		Vector2(0.44, 0.96), Vector2(0.30, 1.12), Vector2(0.16, 1.36), Vector2(0.06, 1.54),
	]
	k.call("lathe_at", "sk.brass", Vector2(center.x, center.z), sp_p, 16, center.y + 0.18)
	var water_mi := MeshInstance3D.new()
	var wcm := CylinderMesh.new(); wcm.top_radius = 1.68; wcm.bottom_radius = 1.68; wcm.height = 0.06; wcm.radial_segments = 24
	water_mi.mesh = wcm
	water_mi.material_override = mats_ref.call("mat", "sk.water.deep") as Material
	water_mi.position = center + Vector3(0.0, 0.46, 0.0)
	water_mi.layers = lmask; water_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(water_mi)
	# Glistening translucent water foam/ripple rings & 4 arched fountain streams splashing into the basin!
	var jet_mat := StandardMaterial3D.new()
	jet_mat.albedo_color = Color(0.84, 0.96, 0.98, 0.62)
	jet_mat.roughness = 0.08
	jet_mat.metallic = 0.05
	jet_mat.emission_enabled = true; jet_mat.emission = Color(0.55, 0.85, 0.92); jet_mat.emission_energy_multiplier = 0.35
	jet_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for rr: float in [0.52, 0.96, 1.36]:
		var rip := MeshInstance3D.new()
		var rtm := TorusMesh.new(); rtm.inner_radius = rr - 0.025; rtm.outer_radius = rr + 0.025; rtm.rings = 24
		rip.mesh = rtm; rip.material_override = jet_mat
		rip.position = center + Vector3(0.0, 0.50, 0.0); rip.scale = Vector3(1.0, 0.35, 1.0)
		rip.layers = lmask; rip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(rip)
	# Central rising fountain plume + 4 arched pouring streams from the bronze lotus bowl
	var pl_mi := MeshInstance3D.new()
	var pl_cm := CylinderMesh.new(); pl_cm.top_radius = 0.075; pl_cm.bottom_radius = 0.032; pl_cm.height = 0.42; pl_cm.radial_segments = 10
	pl_mi.mesh = pl_cm; pl_mi.material_override = jet_mat
	pl_mi.position = center + Vector3(0.0, 1.88, 0.0); pl_mi.layers = lmask; pl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(pl_mi)
	for ji in 4:
		var ja := float(ji) * TAU / 4.0
		var p_s := center + Vector3(cos(ja) * 0.36, 1.12, sin(ja) * 0.36)
		var p_e := center + Vector3(cos(ja) * 0.96, 0.48, sin(ja) * 0.96)
		var av := p_s - p_e
		var al := av.length()
		var by := av / al
		var bx := Vector3.RIGHT.cross(by)
		if bx.length() < 0.01:
			bx = Vector3.FORWARD.cross(by)
		bx = bx.normalized()
		var bz := bx.cross(by).normalized()
		var jmi := MeshInstance3D.new()
		var jcm := CylinderMesh.new(); jcm.top_radius = 0.024; jcm.bottom_radius = 0.042; jcm.height = al; jcm.radial_segments = 8
		jmi.mesh = jcm; jmi.material_override = jet_mat
		jmi.transform = Transform3D(Basis(bx, by, bz), (p_s + p_e) * 0.5)
		jmi.layers = lmask; jmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(jmi)
	return {"water": water_mi}


## Great Eight-Spoked Victory Prayer Wheel (2.8 m tall hammered brass & crimson lacquer — Cross-Zone Link #2!)
static func great_victory_wheel(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Node3D:
	var mats_ref: RefCounted = z.get("mats")
	# Broad stepped octagonal sandstone & oxblood plinth (r=1.68 m -> both upright posts sit well inside coping!)
	k.call("cyl", "sk.sand.d", pos + Vector3(0.0, 0.14, 0.0), 1.68, 0.28, 12, true)
	k.call("cyl", "sk.sand",   pos + Vector3(0.0, 0.32, 0.0), 1.54, 0.16, 12, true)
	k.call("cyl", "sk.brass",  pos + Vector3(0.0, 0.41, 0.0), 1.48, 0.03, 12, false)
	var spin := Node3D.new()
	spin.name = "GreatVictoryWheel"
	spin.position = pos + Vector3(0.0, 1.76, 0.0)
	z.add_child(spin)
	if KMeshyProps.place(z, "meshy_xanadu_prayer_wheel", pos + Vector3(0.0, 0.42, 0.0), 0.0, 2.75, true, false, lmask) != null:
		k.k.call("sol_cyl", pos + Vector3(0.0, 0.40, 0.0), 1.08, 2.30)
		var fin_m := MeshInstance3D.new()
		var fcm := CylinderMesh.new(); fcm.top_radius = 0.05; fcm.bottom_radius = 0.14; fcm.height = 0.32; fcm.radial_segments = 12
		fin_m.mesh = fcm; fin_m.material_override = mats_ref.call("mat", "sk.gilt") as Material
		fin_m.position = Vector3(0.0, 1.55, 0.0); fin_m.layers = lmask
		spin.add_child(fin_m)
		return spin
	for sx: float in [-1.0, 1.0]:
		# Cast-bronze shoe-bases anchoring the uprights solidly well inside the plinth coping!
		k.call("bx", "sk.bronze.d", pos + Vector3(sx * 1.18, 0.48, 0.0), Vector3(0.36, 0.22, 0.40), false)
		k.call("bx", "sk.teak",     pos + Vector3(sx * 1.18, 1.84, 0.0), Vector3(0.24, 2.86, 0.28), true)
		# Carved knee-bracket corbels bracing the overhead lintel
		k.call("bx", "sk.cedar",    pos + Vector3(sx * 0.96, 2.98, 0.0), Vector3(0.32, 0.22, 0.24), false)
		k.call("bx", "sk.gilt",     pos + Vector3(sx * 1.18, 3.18, 0.0), Vector3(0.32, 0.14, 0.36), false)
	k.call("bx", "sk.teak", pos + Vector3(0.0, 3.26, 0.0), Vector3(2.84, 0.26, 0.36), false)
	k.call("bx", "sk.gilt", pos + Vector3(0.0, 3.44, 0.0), Vector3(2.98, 0.10, 0.42), false)
	# Heavy Stepped Cast-Bronze & Basalt Thrust-Bearing Pedestal Socket anchored solidly into plinth (y=0.40..0.77 -> ZERO gap under wheel!)
	k.call("cyl", "sk.basalt.d", pos + Vector3(0.0, 0.46, 0.0), 0.54, 0.12, 12, false)
	k.call("cyl", "sk.bronze.d", pos + Vector3(0.0, 0.57, 0.0), 0.42, 0.14, 14, false)
	k.call("cyl", "sk.bronze.c", pos + Vector3(0.0, 0.69, 0.0), 0.30, 0.16, 14, false)
	k.call("cyl", "sk.gilt",     pos + Vector3(0.0, 0.74, 0.0), 0.34, 0.05, 14, false)
	# Six radial bolted cast-bronze anchor lugs tying the thrust-bearing pedestal solidly to the 12-sided plinth!
	for li_b in 6:
		var la_b := float(li_b) * TAU / 6.0
		var lug := MeshInstance3D.new()
		var lbm := BoxMesh.new(); lbm.size = Vector3(0.46, 0.052, 0.14)
		lug.mesh = lbm; lug.material_override = mats_ref.call("mat", "sk.bronze.c") as Material
		lug.position = pos + Vector3(cos(la_b) * 0.60, 0.445, sin(la_b) * 0.60)
		lug.rotation.y = -la_b; lug.layers = lmask
		z.add_child(lug)
		k.call("cyl", "sk.gilt", pos + Vector3(cos(la_b) * 0.72, 0.482, sin(la_b) * 0.72), 0.044, 0.042, 8, false)
	# Upper Cast-Bronze Journal Bearing Housing bolted tight under the overhead teak lintel (y=2.77..3.16 -> full load path!)
	k.call("bx",  "sk.bronze.d", pos + Vector3(0.0, 3.09, 0.0), Vector3(0.58, 0.14, 0.42), false)
	k.call("cyl", "sk.bronze.c", pos + Vector3(0.0, 2.91, 0.0), 0.24, 0.28, 14, false)
	k.call("cyl", "sk.gilt",     pos + Vector3(0.0, 2.79, 0.0), 0.30, 0.06, 14, false)
	# Seated lotus finial cap on top of crossbar (clean architectural termination!)
	var fin_p: Array[Vector2] = [Vector2(0.30, 0.00), Vector2(0.24, 0.10), Vector2(0.14, 0.22), Vector2(0.18, 0.32), Vector2(0.04, 0.56)]
	k.call("lathe_at", "sk.gilt", Vector2(pos.x, pos.z), fin_p, 14, pos.y + 3.47)
	# Small bronze bell striker chime mounted on the right upright (rings once per full revolution!)
	k.call("bx",  "sk.brass",    pos + Vector3(0.98, 2.74, 0.14), Vector3(0.32, 0.06, 0.06), false)
	k.call("cyl", "sk.bronze.c", pos + Vector3(0.88, 2.54, 0.14), 0.10, 0.24, 10, false)
	# Animated rotating bronze & crimson-lacquer prayer cylinder with crisp chased gilt & bronze relief bands!
	var add_c := func(mkey: String, off: Vector3, r: float, h: float, segs := 20) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = r; cm.bottom_radius = r; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		spin.add_child(mi)
	add_c.call("sk.bronze.d", Vector3(0.0, 0.0, 0.0), 0.14, 2.96, 14)
	add_c.call("sk.bronze.c", Vector3(0.0, -1.03, 0.0), 0.36, 0.09, 16)
	add_c.call("sk.lacq.r",   Vector3(0.0, 0.0, 0.0), 0.86, 1.98, 24)
	add_c.call("sk.gilt",     Vector3(0.0,  0.96, 0.0), 0.94, 0.14, 24)
	add_c.call("sk.gilt",     Vector3(0.0, -0.96, 0.0), 0.94, 0.14, 24)
	add_c.call("sk.bronze.c", Vector3(0.0,  0.42, 0.0), 0.885, 0.22, 24)
	add_c.call("sk.teal",     Vector3(0.0,  0.00, 0.0), 0.882, 0.24, 24)
	add_c.call("sk.bronze.c", Vector3(0.0, -0.42, 0.0), 0.885, 0.22, 24)
	add_c.call("sk.gilt",     Vector3(0.0,  0.54, 0.0), 0.905, 0.04, 24)
	add_c.call("sk.gilt",     Vector3(0.0,  0.30, 0.0), 0.905, 0.04, 24)
	add_c.call("sk.gilt",     Vector3(0.0, -0.30, 0.0), 0.905, 0.04, 24)
	add_c.call("sk.gilt",     Vector3(0.0, -0.54, 0.0), 0.905, 0.04, 24)
	var m_gilt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_br: Material   = mats_ref.call("mat", "sk.brass") as Material
	for si in 8:
		var a := float(si) * TAU / 8.0
		var rib := MeshInstance3D.new()
		var rbm := BoxMesh.new(); rbm.size = Vector3(0.07, 1.88, 0.08)
		rib.mesh = rbm; rib.material_override = m_gilt
		rib.position = Vector3(cos(a) * 0.895, 0.0, sin(a) * 0.895)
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
	k.k.call("sol_cyl", pos + Vector3(0.0, 0.40, 0.0), 1.08, 2.30)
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
	var m_bas_l: Material = mats_ref.call("mat", "sk.basalt") as Material
	var m_obs: Material  = mats_ref.call("mat", "sk.obsidian") as Material
	var m_brv: Material  = mats_ref.call("mat", "sk.bronze.v") as Material
	var m_brc: Material  = mats_ref.call("mat", "sk.bronze.c") as Material
	var m_gilt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_wax: Material  = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material  = mats_ref.call("mat", "sk.glow.candle") as Material

	# Grounded cast-bronze stone-setting collar hugging the base of both basalt halves!
	var col_p: Array[Vector2] = [Vector2(1.56, 0.00), Vector2(1.56, 0.16), Vector2(1.38, 0.22), Vector2(1.34, 0.00)]
	k.call("lathe_at", "sk.bronze.d", Vector2(pos.x, pos.z), col_p, 12, pos.y + 0.54)

	# West half & East half split volcanic monolith boulders with layered fractured crags around the sonic cleft!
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
		# Jagged layered volcanic basalt shoulder spurs & angular crag ledges breaking smooth prism look!
		var sh := MeshInstance3D.new()
		var scm := CylinderMesh.new(); scm.top_radius = 0.30; scm.bottom_radius = 0.62; scm.height = 1.26; scm.radial_segments = 5
		sh.mesh = scm; sh.material_override = m_bas_l
		sh.position = Vector3(sx * 0.94, 0.56, -sx * 0.14)
		sh.rotation = Vector3(-0.10, sx * 0.55, -sx * 0.22)
		sh.layers = lmask
		root.add_child(sh)
		var crag_f := MeshInstance3D.new()
		var cfcm := CylinderMesh.new(); cfcm.top_radius = 0.18; cfcm.bottom_radius = 0.46; cfcm.height = 1.62; cfcm.radial_segments = 5
		crag_f.mesh = cfcm; crag_f.material_override = m_bas_l
		crag_f.position = Vector3(sx * 0.72, 0.86, 0.36)
		crag_f.rotation = Vector3(0.14, -sx * 0.38, -sx * 0.18)
		crag_f.layers = lmask
		root.add_child(crag_f)
		var crag_t := MeshInstance3D.new()
		var ctcm := CylinderMesh.new(); ctcm.top_radius = 0.12; ctcm.bottom_radius = 0.36; ctcm.height = 0.82; ctcm.radial_segments = 5
		crag_t.mesh = ctcm; crag_t.material_override = m_bas
		crag_t.position = Vector3(sx * 0.44, 2.28 if sx < 0.0 else 2.04, -0.06)
		crag_t.rotation = Vector3(-0.12, sx * 0.70, -sx * 0.24)
		crag_t.layers = lmask
		root.add_child(crag_t)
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

	# Ring of 8 gilt lotus butter-lamp vigil bowls with sleek tapered flames (ZERO white boiled eggs!)
	for li in 8:
		var la := float(li) * TAU / 8.0 + PI / 8.0
		var bp := Vector3(cos(la) * 2.10, 0.06, sin(la) * 2.10)
		var cup := MeshInstance3D.new()
		var ccm := CylinderMesh.new(); ccm.top_radius = 0.10; ccm.bottom_radius = 0.055; ccm.height = 0.14; ccm.radial_segments = 10
		cup.mesh = ccm; cup.material_override = m_gilt; cup.position = bp; cup.layers = lmask
		cup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(cup)
		tapered_flame(root, bp + Vector3(0.0, 0.07, 0.0), 1.05, m_wax, m_flm, lmask, false)

	# Embedded oxidized verdigris Shang-bronze spearhead scores lodged into the south-west basalt flank
	for si in 3:
		var sp := MeshInstance3D.new()
		var spm := BoxMesh.new(); spm.size = Vector3(0.05, 0.34, 0.12)
		sp.mesh = spm; sp.material_override = m_brv
		sp.position = Vector3(-0.92, 0.84 + float(si) * 0.36, 0.42 - float(si) * 0.12)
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
	var m_wax: Material   = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material   = mats_ref.call("mat", "sk.glow.candle") as Material

	var add_m := func(mesh: Mesh, mat: Material, p: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh; mi.material_override = mat; mi.position = p; mi.rotation = rot; mi.scale = scl; mi.layers = lmask
		root.add_child(mi)
		return mi

	var mirrors: Array[MeshInstance3D] = []
	# Meshy PBR Seated Four-Armed Gilded Bronze Statue (unarmed, bronze & gold only, resting cleanly on +0.68 m dais top!)
	var m_statue := KMeshyProps.place(root, "meshy_sekrid_four_arm_statue", Vector3(0.0, -1.10, 0.0), 0.0, 3.65, true, false, lmask)
	if m_statue != null:
		# Twin subtle speculum reflection discs aligned with upper signal-mirror palms for live heliograph glint!
		for sx_m: float in [-1.0, 1.0]:
			var disc_m2 := CylinderMesh.new(); disc_m2.top_radius = 0.24; disc_m2.bottom_radius = 0.24; disc_m2.height = 0.04; disc_m2.radial_segments = 16
			var mir_mi2: MeshInstance3D = add_m.call(disc_m2, m_spec, Vector3(sx_m * 0.96, 1.72, 0.34), Vector3(PI * 0.46, sx_m * 0.22, 0.0))
			mirrors.append(mir_mi2)
	else:
		# Continuous double-tier carved lotus-petal frieze wrapping the upper rim of the bronze pedestal (replaces spaced spheres!)
		var rim_l := TorusMesh.new(); rim_l.inner_radius = 1.50; rim_l.outer_radius = 1.62; rim_l.rings = 32
		add_m.call(rim_l, m_gilt, Vector3(0.0, -0.02, 0.0))
		for pi in 18:
			var pa := float(pi) * TAU / 18.0
			var pet := CylinderMesh.new(); pet.top_radius = 0.05; pet.bottom_radius = 0.24; pet.height = 0.44; pet.radial_segments = 8
			add_m.call(pet, m_gilt, Vector3(cos(pa) * 1.64, -0.08, sin(pa) * 1.64), Vector3(0.0, -pa, 0.34), Vector3(0.28, 1.0, 1.18))
			var rib_a := pa + TAU / 36.0
			var pet2 := CylinderMesh.new(); pet2.top_radius = 0.04; pet2.bottom_radius = 0.19; pet2.height = 0.36; pet2.radial_segments = 6
			add_m.call(pet2, m_brc, Vector3(cos(rib_a) * 1.58, -0.14, sin(rib_a) * 1.58), Vector3(0.0, -rib_a, 0.28), Vector3(0.26, 1.0, 1.05))
		var seat_c := CylinderMesh.new(); seat_c.top_radius = 0.96; seat_c.bottom_radius = 1.44; seat_c.height = 0.86; seat_c.radial_segments = 18
		add_m.call(seat_c, m_crim, Vector3(0.0, 0.43, 0.0))
		var hem_t := TorusMesh.new(); hem_t.inner_radius = 1.38; hem_t.outer_radius = 1.46; hem_t.rings = 24
		add_m.call(hem_t, m_gilt, Vector3(0.0, 0.06, 0.0))
		for sx_k: float in [-1.0, 1.0]:
			var thigh := CapsuleMesh.new(); thigh.radius = 0.34; thigh.height = 1.24; thigh.radial_segments = 12
			add_m.call(thigh, m_crim, Vector3(sx_k * 0.64, 0.36, 0.38), Vector3(0.18, sx_k * 0.48, PI * 0.5))
			var fold := TorusMesh.new(); fold.inner_radius = 0.30; fold.outer_radius = 0.36; fold.rings = 14
			add_m.call(fold, m_gilt, Vector3(sx_k * 0.86, 0.34, 0.34), Vector3(0.0, sx_k * 0.5, PI * 0.5))
		var girdle := TorusMesh.new(); girdle.inner_radius = 0.56; girdle.outer_radius = 0.68; girdle.rings = 24
		add_m.call(girdle, m_brc, Vector3(0.0, 0.92, 0.04), Vector3(0.08, 0.0, 0.0), Vector3(1.12, 1.0, 0.84))
		var waist := SphereMesh.new(); waist.radius = 0.62; waist.height = 1.06; waist.radial_segments = 20; waist.rings = 12
		add_m.call(waist, m_gilt, Vector3(0.0, 1.24, 0.0), Vector3.ZERO, Vector3(1.06, 1.0, 0.72))
		var chest := SphereMesh.new(); chest.radius = 0.72; chest.height = 1.22; chest.radial_segments = 20; chest.rings = 12
		add_m.call(chest, m_gilt, Vector3(0.0, 1.94, 0.02), Vector3.ZERO, Vector3(1.14, 1.0, 0.74))
		var pect_m := CylinderMesh.new(); pect_m.top_radius = 0.24; pect_m.bottom_radius = 0.24; pect_m.height = 0.05; pect_m.radial_segments = 16
		add_m.call(pect_m, m_brc, Vector3(0.0, 1.92, 0.52), Vector3(PI * 0.5, 0.0, 0.0))
		var pect_j := SphereMesh.new(); pect_j.radius = 0.08; pect_j.height = 0.14; pect_j.radial_segments = 10
		add_m.call(pect_j, m_amber, Vector3(0.0, 1.92, 0.55), Vector3.ZERO, Vector3(0.75, 1.15, 0.50))
		for df in 3:
			var df_off := (float(df) - 1.0) * 0.14
			var stole_f := CapsuleMesh.new(); stole_f.radius = 0.14; stole_f.height = 1.56; stole_f.radial_segments = 10
			add_m.call(stole_f, m_crim if df != 1 else m_ox, Vector3(-0.08 + df_off, 1.68, 0.24 + absf(df_off) * 0.1), Vector3(0.06, 0.0, -0.52), Vector3(0.85, 1.0, 0.55))
		var stole_trim := CapsuleMesh.new(); stole_trim.radius = 0.045; stole_trim.height = 1.60; stole_trim.radial_segments = 8
		add_m.call(stole_trim, m_br, Vector3(0.16, 1.68, 0.28), Vector3(0.06, 0.0, -0.52))
		var collar := TorusMesh.new(); collar.inner_radius = 0.42; collar.outer_radius = 0.56; collar.rings = 24
		add_m.call(collar, m_brc, Vector3(0.0, 2.34, 0.06), Vector3(0.28, 0.0, 0.0))
		var collar2 := TorusMesh.new(); collar2.inner_radius = 0.52; collar2.outer_radius = 0.60; collar2.rings = 24
		add_m.call(collar2, m_gilt, Vector3(0.0, 2.26, 0.08), Vector3(0.32, 0.0, 0.0))
		for sx_p: float in [-1.0, 1.0]:
			var pauld_top := CylinderMesh.new(); pauld_top.top_radius = 0.16; pauld_top.bottom_radius = 0.34; pauld_top.height = 0.24; pauld_top.radial_segments = 12
			add_m.call(pauld_top, m_brc, Vector3(sx_p * 0.78, 2.34, 0.05), Vector3(0.0, 0.0, -sx_p * 0.52), Vector3(1.08, 1.0, 0.92))
			var pauld_rim := TorusMesh.new(); pauld_rim.inner_radius = 0.26; pauld_rim.outer_radius = 0.35; pauld_rim.rings = 16
			add_m.call(pauld_rim, m_gilt, Vector3(sx_p * 0.84, 2.25, 0.06), Vector3(0.0, 0.0, -sx_p * 0.52), Vector3(1.05, 1.0, 0.92))
			var pauld_drape := CylinderMesh.new(); pauld_drape.top_radius = 0.22; pauld_drape.bottom_radius = 0.29; pauld_drape.height = 0.26; pauld_drape.radial_segments = 12
			add_m.call(pauld_drape, m_crim, Vector3(sx_p * 0.86, 2.15, 0.07), Vector3(0.08, 0.0, -sx_p * 0.62), Vector3(1.0, 1.0, 0.88))
		var neck := CylinderMesh.new(); neck.top_radius = 0.19; neck.bottom_radius = 0.25; neck.height = 0.34; neck.radial_segments = 14
		add_m.call(neck, m_gilt, Vector3(0.0, 2.54, 0.02))
		var head := SphereMesh.new(); head.radius = 0.36; head.height = 0.86; head.radial_segments = 18; head.rings = 10
		add_m.call(head, m_gilt, Vector3(0.0, 3.04, 0.05), Vector3.ZERO, Vector3(0.92, 1.0, 0.96))
		var nose := BoxMesh.new(); nose.size = Vector3(0.06, 0.18, 0.10)
		add_m.call(nose, m_gilt, Vector3(0.0, 3.02, 0.36), Vector3(-0.18, 0.0, 0.0))
		for sx_f: float in [-1.0, 1.0]:
			var brow := BoxMesh.new(); brow.size = Vector3(0.15, 0.028, 0.05)
			add_m.call(brow, m_brc, Vector3(sx_f * 0.12, 3.12, 0.36), Vector3(0.0, -sx_f * 0.24, -sx_f * 0.14))
			var lid := BoxMesh.new(); lid.size = Vector3(0.13, 0.022, 0.04)
			add_m.call(lid, m_brd, Vector3(sx_f * 0.12, 3.06, 0.365), Vector3(0.0, -sx_f * 0.24, sx_f * 0.08))
			var ear := CapsuleMesh.new(); ear.radius = 0.045; ear.height = 0.34; ear.radial_segments = 8
			add_m.call(ear, m_gilt, Vector3(sx_f * 0.34, 2.94, 0.04))
		var bezel := CylinderMesh.new(); bezel.top_radius = 0.058; bezel.bottom_radius = 0.058; bezel.height = 0.04; bezel.radial_segments = 12
		add_m.call(bezel, m_brc, Vector3(0.0, 3.20, 0.36), Vector3(PI * 0.5 - 0.18, 0.0, 0.0), Vector3(0.75, 1.0, 1.45))
		var urna := SphereMesh.new(); urna.radius = 0.040; urna.height = 0.11; urna.radial_segments = 10
		add_m.call(urna, m_amber, Vector3(0.0, 3.20, 0.385), Vector3.ZERO, Vector3(0.68, 1.0, 0.50))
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
			var med := SphereMesh.new(); med.radius = 0.11; med.height = 0.16; med.radial_segments = 10
			add_m.call(med, m_brc, Vector3(rx, ry, -0.32), Vector3(0.0, 0.0, a), Vector3(0.75, 1.35, 0.45))
			var core := SphereMesh.new(); core.radius = 0.048; core.height = 0.08; core.radial_segments = 8
			add_m.call(core, m_amber, Vector3(rx, ry, -0.27), Vector3(0.0, 0.0, a), Vector3(0.65, 1.25, 0.40))
		for ri in 16:
			var ra := float(ri) * TAU / 16.0
			var rlen := 0.46 if ri % 2 == 0 else 0.28
			var ray := CylinderMesh.new(); ray.top_radius = 0.012; ray.bottom_radius = 0.042; ray.height = rlen; ray.radial_segments = 6
			add_m.call(ray, m_gilt, Vector3(cos(ra) * (1.84 + rlen * 0.42), 2.74 + sin(ra) * (1.84 + rlen * 0.42) * 1.15, -0.40), Vector3(0.0, 0.0, ra - PI * 0.5))
		for sx: float in [-1.0, 1.0]:
			var ua := CapsuleMesh.new(); ua.radius = 0.125; ua.height = 0.96; ua.radial_segments = 12
			add_m.call(ua, m_gilt, Vector3(sx * 1.12, 2.38, 0.08), Vector3(0.0, 0.0, -sx * 1.14))
			var armlet := TorusMesh.new(); armlet.inner_radius = 0.115; armlet.outer_radius = 0.165; armlet.rings = 16
			add_m.call(armlet, m_brc, Vector3(sx * 1.14, 2.40, 0.08), Vector3(0.0, 0.0, -sx * 1.14))
			var elb_c := CylinderMesh.new(); elb_c.top_radius = 0.145; elb_c.bottom_radius = 0.130; elb_c.height = 0.24; elb_c.radial_segments = 12
			add_m.call(elb_c, m_brc, Vector3(sx * 1.49, 2.58, 0.15), Vector3(0.0, 0.0, -sx * 0.68))
			var elb_r := TorusMesh.new(); elb_r.inner_radius = 0.115; elb_r.outer_radius = 0.160; elb_r.rings = 16
			add_m.call(elb_r, m_gilt, Vector3(sx * 1.52, 2.66, 0.16), Vector3(0.0, 0.0, -sx * 0.42))
			var fa := CapsuleMesh.new(); fa.radius = 0.105; fa.height = 0.92; fa.radial_segments = 12
			add_m.call(fa, m_gilt, Vector3(sx * 1.63, 3.00, 0.20), Vector3(0.0, 0.0, -sx * 0.28))
			var cuff := TorusMesh.new(); cuff.inner_radius = 0.088; cuff.outer_radius = 0.132; cuff.rings = 16
			add_m.call(cuff, m_brc, Vector3(sx * 1.70, 3.26, 0.22), Vector3(0.0, 0.0, -sx * 0.28))
			var hdl := CylinderMesh.new(); hdl.top_radius = 0.032; hdl.bottom_radius = 0.040; hdl.height = 0.36; hdl.radial_segments = 8
			add_m.call(hdl, m_brc, Vector3(sx * 1.74, 3.44, 0.24), Vector3(0.0, 0.0, -sx * 0.18))
			var rim_m := CylinderMesh.new(); rim_m.top_radius = 0.44; rim_m.bottom_radius = 0.44; rim_m.height = 0.075; rim_m.radial_segments = 8
			add_m.call(rim_m, m_gilt, Vector3(sx * 1.78, 3.86, 0.26), Vector3(PI * 0.46, sx * 0.28, 0.0))
			var collar_m := CylinderMesh.new(); collar_m.top_radius = 0.38; collar_m.bottom_radius = 0.38; collar_m.height = 0.082; collar_m.radial_segments = 16
			add_m.call(collar_m, m_brc, Vector3(sx * 1.78, 3.86, 0.265), Vector3(PI * 0.46, sx * 0.28, 0.0))
			var disc_m := CylinderMesh.new(); disc_m.top_radius = 0.33; disc_m.bottom_radius = 0.33; disc_m.height = 0.088; disc_m.radial_segments = 20
			var mir_mi: MeshInstance3D = add_m.call(disc_m, m_spec, Vector3(sx * 1.78, 3.86, 0.27), Vector3(PI * 0.46, sx * 0.28, 0.0))
			mirrors.append(mir_mi)
			var la := CapsuleMesh.new(); la.radius = 0.115; la.height = 1.04; la.radial_segments = 12
			add_m.call(la, m_gilt, Vector3(sx * 0.96, 1.66, 0.28), Vector3(0.54, 0.0, -sx * 0.36))
			var l_cuff := TorusMesh.new(); l_cuff.inner_radius = 0.088; l_cuff.outer_radius = 0.132; l_cuff.rings = 16
			add_m.call(l_cuff, m_brc, Vector3(sx * 1.04, 1.32, 0.56), Vector3(0.60, 0.0, 0.0))
			var hand := CapsuleMesh.new(); hand.radius = 0.088; hand.height = 0.24; hand.radial_segments = 10
			add_m.call(hand, m_gilt, Vector3(sx * 1.04, 1.24, 0.68), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.0, 1.0, 0.72))
			if sx < 0.0:
				var ghan := CylinderMesh.new(); ghan.top_radius = 0.04; ghan.bottom_radius = 0.11; ghan.height = 0.22; ghan.radial_segments = 12
				add_m.call(ghan, m_brc, Vector3(sx * 1.04, 1.36, 0.72))
			else:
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
	# Twin flanking altar incense censers with ash trays & delicate curved multi-ribbon wispy smoke (ZERO rigid cones!)
	var smoke_m := wispy_smoke_mat(Color(0.95, 0.88, 0.76), 0.78)
	for sx_a: float in [-2.15, 2.15]:
		var cp := pos + Vector3(sx_a, 0.68, 1.32)
		k.call("cyl", "sk.ash", cp + Vector3(0.0, 0.015, 0.0), 0.28, 0.03, 12, false)
		var cen_p: Array[Vector2] = [Vector2(0.18, 0.00), Vector2(0.12, 0.22), Vector2(0.28, 0.48), Vector2(0.24, 0.62), Vector2(0.16, 0.68)]
		k.call("lathe_at", "sk.copper", Vector2(cp.x, cp.z), cen_p, 12, cp.y)
		k.call("cyl", "sk.ember", cp + Vector3(0.0, 0.68, 0.0), 0.14, 0.04, 10, false)
		# Three gently staggered curved translucent incense smoke ribbons
		for wi in 3:
			var wisp := MeshInstance3D.new()
			var wcm := CylinderMesh.new(); wcm.top_radius = 0.09 + float(wi) * 0.045; wcm.bottom_radius = 0.04 + float(wi) * 0.02; wcm.height = 0.62; wcm.radial_segments = 10
			wcm.cap_top = false; wcm.cap_bottom = false
			wisp.mesh = wcm; wisp.material_override = smoke_m
			var drift_x := sin(float(wi) * 1.4 + sx_a) * 0.07
			var drift_z := cos(float(wi) * 1.1) * 0.05
			wisp.position = cp + Vector3(drift_x, 0.96 + float(wi) * 0.48, drift_z)
			wisp.rotation = Vector3(drift_z * 1.2, float(wi) * 0.9, -drift_x * 1.4)
			wisp.layers = lmask; wisp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			z.add_child(wisp)
	for li_a in 6:
		var lx := (float(li_a) - 2.5) * 0.62
		if absf(lx) < 0.75:
			continue
		var bp := Vector3(lx, -1.04, 1.65)
		var cup := CylinderMesh.new(); cup.top_radius = 0.085; cup.bottom_radius = 0.05; cup.height = 0.12; cup.radial_segments = 8
		add_m.call(cup, m_gilt, bp)
		tapered_flame(root, bp + Vector3(0.0, 0.06, 0.0), 0.95, m_wax, m_flm, lmask, false)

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
	# Recessed row of glowing gilt butter-lamps with tapered flames lighting the fallen names from below!
	var m_gilt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_wax: Material  = mats_ref.call("mat", "sk.wax") as Material
	var m_flm: Material  = mats_ref.call("mat", "sk.glow.candle") as Material
	var n_lamps := int(span_z / 0.85)
	for li in n_lamps:
		var lz := (float(li) - float(n_lamps - 1) * 0.5) * 0.80
		var lp := center + Vector3(face_dir_x * 0.30, 0.74, lz)
		var cup := MeshInstance3D.new()
		var ccm := CylinderMesh.new(); ccm.top_radius = 0.095; ccm.bottom_radius = 0.055; ccm.height = 0.12; ccm.radial_segments = 10
		cup.mesh = ccm; cup.position = lp; cup.material_override = m_gilt; cup.layers = lmask; cup.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(cup)
		tapered_flame(z, lp + Vector3(0.0, 0.06, 0.0), 0.96, m_wax, m_flm, lmask, false)


# ==============================================================================
# STRICT AUTHENTIC 800 BP LIZARDMAN TROPHY BUILDERS
# CANON LAW: ZERO IRON/STEEL · ZERO CLOTH/BANNERS/FLAGS · ZERO DRUMS!
# ONLY: Shang bronze (sk.bronze.v/c/d), carved basalt/obsidian/nephrite,
#       crimson/black lacquered wood (sk.lacq.r/b), and carved bone/carapace (sk.bone)!
# ==============================================================================

## Qiblai Carved Basalt, Crimson-Lacquer & Chased Cast-Bronze Reliquary Shrine Case (100% iron-free, cloth-free!)
static func _bronze_vitrine(k: RefCounted, z: Node3D, pos: Vector3, w: float, d: float, h_glass: float, lmask: int) -> void:
	# Stepped chamfered basalt pedestal with corner scroll feet & cast-bronze leiwen frieze band
	k.call("bx", "sk.basalt.d", pos + Vector3(0.0, 0.12, 0.0), Vector3(w + 0.18, 0.24, d + 0.18), true)
	k.call("bx", "sk.basalt",   pos + Vector3(0.0, 0.48, 0.0), Vector3(w - 0.02, 0.56, d - 0.02), true)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, 0.50, 0.0), Vector3(w + 0.03, 0.10, d + 0.03), false)
	k.call("bx", "sk.lacq.r",   pos + Vector3(0.0, 0.80, 0.0), Vector3(w + 0.06, 0.12, d + 0.06), false)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, 0.89, 0.0), Vector3(w + 0.10, 0.07, d + 0.10), false)
	# Carved dark-teak & chased bronze corner colonnettes with capitals & arched bronze corner spandrels
	var y_mid := 0.93 + h_glass * 0.5
	var y_top := 0.93 + h_glass
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var cx := sx * (w * 0.47)
			var cz := sz * (d * 0.47)
			k.call("bx",  "sk.bronze.d", pos + Vector3(cx, 0.98, cz), Vector3(0.14, 0.12, 0.14), false)
			k.call("cyl", "sk.teak",     pos + Vector3(cx, y_mid, cz), 0.052, h_glass - 0.04, 10, false)
			k.call("bx",  "sk.bronze.c", pos + Vector3(cx, y_top - 0.08, cz), Vector3(0.14, 0.12, 0.14), false)
			# Arched corner bracket spandrels uniting colonnettes into canopy cornice
			k.call("bx", "sk.bronze.c", pos + Vector3(cx - sx * 0.16, y_top - 0.12, cz), Vector3(0.24, 0.10, 0.06), false)
			k.call("bx", "sk.bronze.c", pos + Vector3(cx, y_top - 0.12, cz - sz * 0.16), Vector3(0.06, 0.10, 0.24), false)
			# Upturned bronze lotus corner finials crowning the shrine eaves
			k.call("cyl", "sk.bronze.c", pos + Vector3(sx * (w * 0.52), y_top + 0.24, sz * (d * 0.52)), 0.055, 0.18, 8, false)
	# Stepped Qiblai crimson-lacquer & cast-bronze pagoda canopy cornice (replaces sterile flat cube lid!)
	k.call("bx", "sk.bronze.d", pos + Vector3(0.0, y_top + 0.04, 0.0), Vector3(w + 0.14, 0.10, d + 0.14), false)
	k.call("bx", "sk.lacq.r",   pos + Vector3(0.0, y_top + 0.14, 0.0), Vector3(w + 0.24, 0.12, d + 0.24), false)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, y_top + 0.23, 0.0), Vector3(w - 0.16, 0.08, d - 0.16), false)
	k.call("bx", "sk.lacq.b",   pos + Vector3(0.0, y_top + 0.30, 0.0), Vector3(w - 0.50, 0.08, d - 0.50), false)
	# Subtle perimeter leaded bronze edge-trim + ultra-clear antique glass panels (4 separate vertical panes)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.92, 0.95, 0.92, 0.028)
	gmat.roughness = 0.06
	gmat.metallic = 0.0
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for pane: Array in [
		[Vector3(0.0, y_mid,  d * 0.47), Vector3(w - 0.16, h_glass - 0.08, 0.014)],
		[Vector3(0.0, y_mid, -d * 0.47), Vector3(w - 0.16, h_glass - 0.08, 0.014)],
		[Vector3( w * 0.47, y_mid, 0.0), Vector3(0.014, h_glass - 0.08, d - 0.16)],
		[Vector3(-w * 0.47, y_mid, 0.0), Vector3(0.014, h_glass - 0.08, d - 0.16)],
	]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = pane[1] as Vector3
		mi.mesh = bm; mi.position = pos + (pane[0] as Vector3)
		mi.material_override = gmat; mi.layers = lmask
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(mi)


## Authentic Shang-Style Cast Bronze Ding Ritual Three-Legged Cauldron inside Qiblai reliquary shrine!
static func shang_ding_tripod(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	_bronze_vitrine(k, z, pos, 2.20, 2.20, 1.85, lmask)
	var base := pos + Vector3(0.0, 0.93, 0.0)
	# Carved basalt ritual hearth disc inside the shrine supporting the three tripod legs
	k.call("cyl", "sk.basalt.d", base + Vector3(0.0, 0.04, 0.0), 0.72, 0.08, 16, false)
	for li in 3:
		var a := float(li) * TAU / 3.0 + 0.52
		k.call("cyl", "sk.bronze.v", base + Vector3(cos(a) * 0.46, 0.36, sin(a) * 0.46), 0.11, 0.68, 12, false)
		k.call("cyl", "sk.bronze.c", base + Vector3(cos(a) * 0.46, 0.09, sin(a) * 0.46), 0.14, 0.12, 12, false)
	# Deep bulbous ritual cauldron belly + 75/105-deg squared leiwen relief flange ribs!
	var ding_p: Array[Vector2] = [
		Vector2(0.18, 0.00), Vector2(0.56, 0.14), Vector2(0.68, 0.38),
		Vector2(0.66, 0.66), Vector2(0.58, 0.78), Vector2(0.72, 0.86),
		Vector2(0.64, 0.90), Vector2(0.50, 0.82),
	]
	k.call("lathe_at", "sk.bronze.v", Vector2(base.x, base.z), ding_p, 20, base.y + 0.56)
	for fi in 6:
		var fa := float(fi) * TAU / 6.0
		k.call("bx", "sk.bronze.c", base + Vector3(cos(fa) * 0.69, 1.00, sin(fa) * 0.69), Vector3(0.06, 0.52, 0.10), false)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sk.bronze.c", base + Vector3(sx * 0.64, 1.58,  0.14), Vector3(0.08, 0.34, 0.06), false)
		k.call("bx", "sk.bronze.c", base + Vector3(sx * 0.64, 1.58, -0.14), Vector3(0.08, 0.34, 0.06), false)
		k.call("bx", "sk.bronze.c", base + Vector3(sx * 0.64, 1.74,  0.00), Vector3(0.08, 0.07, 0.36), false)


## Authentic Graduated Shang-Bronze Bianzhong Ritual Bell-Chime Rack on black/crimson lacquered timber!
static func shang_bianzhong_rack(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	k.call("bx", "sk.basalt.d", pos + Vector3(-1.35, 0.24, 0.0), Vector3(0.62, 0.48, 0.72), true)
	k.call("bx", "sk.basalt.d", pos + Vector3( 1.35, 0.24, 0.0), Vector3(0.62, 0.48, 0.72), true)
	k.call("bx", "sk.lacq.b",   pos + Vector3(-1.35, 1.48, 0.0), Vector3(0.20, 2.04, 0.22), true)
	k.call("bx", "sk.lacq.b",   pos + Vector3( 1.35, 1.48, 0.0), Vector3(0.20, 2.04, 0.22), true)
	k.call("bx", "sk.lacq.r",   pos + Vector3( 0.00, 2.38, 0.0), Vector3(3.30, 0.22, 0.26), false)
	k.call("bx", "sk.bronze.c", pos + Vector3(-1.68, 2.38, 0.0), Vector3(0.18, 0.30, 0.32), false)
	k.call("bx", "sk.bronze.c", pos + Vector3( 1.68, 2.38, 0.0), Vector3(0.18, 0.30, 0.32), false)
	k.call("bx", "sk.lacq.b",   pos + Vector3( 0.00, 1.42, 0.0), Vector3(2.80, 0.14, 0.18), false)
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


## Authentic Shang-Bronze Ge-Halberds & Bronze Scale-Plate Armour Shrine (ALL hafts socketed solidly!)
static func shang_halberd_case(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> void:
	_bronze_vitrine(k, z, pos, 2.80, 1.40, 2.15, lmask)
	var base := pos + Vector3(0.0, 0.93, 0.0)
	# Carved basalt & crimson-lacquer weapon stand + horizontal bronze holding rail anchoring all 3 halberd hafts!
	k.call("bx", "sk.basalt.d", base + Vector3(0.0, 0.08, -0.18), Vector3(2.16, 0.16, 0.34), false)
	k.call("bx", "sk.lacq.r",   base + Vector3(-1.02, 0.64, -0.18), Vector3(0.10, 1.12, 0.14), false)
	k.call("bx", "sk.lacq.r",   base + Vector3( 1.02, 0.64, -0.18), Vector3(0.10, 1.12, 0.14), false)
	k.call("bx", "sk.bronze.c", base + Vector3( 0.00, 1.14, -0.18), Vector3(2.14, 0.07, 0.10), false)
	for hi in 3:
		var hx := (float(hi) - 1.0) * 0.72
		k.call("cyl", "sk.bronze.c", base + Vector3(hx, 0.18, -0.18), 0.075, 0.12, 10, false)
		k.call("cyl", "sk.lacq.b",   base + Vector3(hx, 0.96, -0.18), 0.032, 1.84, 8, false)
		k.call("bx",  "sk.bronze.v", base + Vector3(hx + 0.16, 1.66, -0.18), Vector3(0.46, 0.14, 0.045), false)
		k.call("bx",  "sk.bronze.c", base + Vector3(hx - 0.10, 1.66, -0.18), Vector3(0.16, 0.18, 0.055), false)
		k.call("bx",  "sk.bronze.v", base + Vector3(hx, 1.90, -0.18), Vector3(0.09, 0.28, 0.045), false)
	# Cast bronze scale-plate cuirass on stepped basalt display stand in foreground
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
	# Flaked obsidian-edged basalt war-blade anchored into a carved bronze socket base!
	k.call("bx", "sk.bronze.d", base + Vector3(0.42, 0.08, -0.14), Vector3(0.36, 0.16, 0.24), false)
	k.call("bx", "sk.lacq.r",   base + Vector3(0.42, 0.66, -0.14), Vector3(0.18, 1.18, 0.06), false)
	for ti in 6:
		var ty := 0.24 + float(ti) * 0.16
		k.call("bx", "sk.obsidian", base + Vector3(0.30, ty, -0.14), Vector3(0.09, 0.11, 0.04), false)
		k.call("bx", "sk.obsidian", base + Vector3(0.54, ty, -0.14), Vector3(0.09, 0.11, 0.04), false)
	# Layered riveted lamellar carved bone & cast-bronze shoulder guard on stepped basalt mount!
	var pl_p := base + Vector3(0.96, 0.0, 0.18)
	k.call("bx",  "sk.basalt.d", pl_p + Vector3(0.0, 0.10, 0.0), Vector3(0.56, 0.20, 0.44), false)
	k.call("cyl", "sk.bronze.d", pl_p + Vector3(0.0, 0.34, 0.0), 0.055, 0.38, 10, false)
	for li_p in 4:
		var ly := 0.34 + float(li_p) * 0.105
		var lw := 0.50 - float(li_p) * 0.06
		var ld := 0.38 - float(li_p) * 0.04
		k.call("bx", "sk.bone",     pl_p + Vector3(0.0, ly, 0.0), Vector3(lw, 0.075, ld), false)
		k.call("bx", "sk.bronze.c", pl_p + Vector3(0.0, ly + 0.042, 0.0), Vector3(lw + 0.02, 0.022, ld + 0.02), false)
	k.call("cyl", "sk.bronze.v", pl_p + Vector3(0.0, 0.72, 0.0), 0.12, 0.05, 10, false)
	# Hafted ceremonial serrated nephrite-jade war-axe standing upright in a bronze socket cradle!
	var ax_p := base + Vector3(0.92, 0.0, -0.26)
	k.call("bx",  "sk.bronze.d", ax_p + Vector3(0.0, 0.08, 0.0), Vector3(0.34, 0.16, 0.24), false)
	k.call("cyl", "sk.lacq.b",   ax_p + Vector3(0.0, 0.64, 0.0), 0.028, 1.12, 8, false)
	k.call("cyl", "sk.bronze.c", ax_p + Vector3(0.0, 0.26, 0.0), 0.042, 0.08, 10, false)
	k.call("cyl", "sk.bronze.c", ax_p + Vector3(0.0, 1.18, 0.0), 0.044, 0.08, 10, false)
	k.call("bx",  "sk.bronze.c", ax_p + Vector3(-0.04, 0.94, 0.0), Vector3(0.14, 0.22, 0.10), false)
	k.call("bx",  "sk.nephrite", ax_p + Vector3(-0.22, 0.94, 0.0), Vector3(0.28, 0.28, 0.045), false)
	k.call("bx",  "sk.nephrite", ax_p + Vector3(-0.34, 0.94, 0.0), Vector3(0.10, 0.36, 0.032), false)
	for ser_i in 3:
		k.call("bx", "sk.nephrite", ax_p + Vector3(-0.40, 0.80 + float(ser_i) * 0.14, 0.0), Vector3(0.06, 0.07, 0.026), false)
	k.call("bx",  "sk.bronze.v", ax_p + Vector3( 0.09, 0.94, 0.0), Vector3(0.12, 0.12, 0.07), false)


## Authentic Crimson & Black Lacquered Wood Lizardman Shields & Curved Palanquin Ribs!
static func lacquer_shield_rack(k: RefCounted, pos: Vector3, yaw_90 := false) -> void:
	k.call("bx", "sk.basalt.d", pos + Vector3(0.0, 0.24, 0.0), Vector3(0.68, 0.48, 2.50) if yaw_90 else Vector3(2.50, 0.48, 0.68), true)
	for si in 3:
		var u := (float(si) - 1.0) * 0.78
		var sp := pos + (Vector3(0.0, 1.18, u) if yaw_90 else Vector3(u, 1.18, 0.0))
		var m_s := "sk.lacq.r" if si % 2 == 0 else "sk.lacq.b"
		k.call("bx", m_s, sp, Vector3(0.10, 1.32, 0.62) if yaw_90 else Vector3(0.62, 1.32, 0.10), false)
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
## Features sculpted basalt-and-bronze pedestal piers, riveted brass trunnion bearings, elevation arc,
## and a bold twin-arch cast-bronze optical bridge yoke gripping the seatable speculum mirror (ZERO floating disc!)
static func deviser_acoustic_horn(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	# Cast-bronze octagonal floor light-chute bezel framing the REAL open 1.50 x 1.50 m floor aperture!
	var rim_p: Array[Vector2] = [Vector2(1.18, 0.00), Vector2(1.18, 0.22), Vector2(0.76, 0.24), Vector2(0.76, 0.00)]
	k.call("lathe_at", "sk.bronze.d", Vector2(pos.x, pos.z), rim_p, 8, pos.y - 0.04)
	# Open pierced 4-spoke cast-bronze safety grate spanning the open floor well (clearly shows Proof Vault below!)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, -0.02,  0.34), Vector3(1.52, 0.045, 0.055), false)
	k.call("bx", "sk.bronze.c", pos + Vector3(0.0, -0.02, -0.34), Vector3(1.52, 0.045, 0.055), false)
	k.call("bx", "sk.bronze.d", pos + Vector3( 0.34, -0.04, 0.0), Vector3(0.055, 0.045, 1.52), false)
	k.call("bx", "sk.bronze.d", pos + Vector3(-0.34, -0.04, 0.0), Vector3(0.055, 0.045, 1.52), false)
	# Invisible solid floor safety collider across open well + horn collider (walkers stay on grate, LookAudit insides=0!)
	k.k.call("sol_box", pos.x - 0.90, pos.y - 0.16, pos.z - 0.90, pos.x + 0.90, pos.y + 0.02, pos.z + 0.90)
	k.k.call("sol_box", pos.x - 1.18, pos.y, pos.z - 0.86, pos.x + 1.18, pos.y + 2.36, pos.z + 0.86)
	# Twin carved stepped basalt & riveted cast-bronze trunnion pedestal piers flanking the open light-chute!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sk.basalt",   pos + Vector3(sx * 1.04, 0.14, 0.0), Vector3(0.46, 0.28, 0.60), true)
		k.call("bx", "sk.basalt.d", pos + Vector3(sx * 1.04, 0.72, 0.0), Vector3(0.36, 1.02, 0.46), true)
		k.call("bx", "sk.bronze.c", pos + Vector3(sx * 1.04, 0.74, 0.0), Vector3(0.40, 0.09, 0.50), false)
		k.call("bx", "sk.bronze.d", pos + Vector3(sx * 1.04, 1.28, 0.0), Vector3(0.42, 0.14, 0.54), false)
		k.call("bx", "sk.bronze.c", pos + Vector3(sx * 0.98, 1.48, 0.0), Vector3(0.24, 0.34, 0.36), false)
	# Sweeping Exponential Burnished-Brass Acoustic Horn tilted 32-deg downward over the open floor well!
	var root := Node3D.new()
	root.name = "DeviserAcousticHorn"
	root.position = pos + Vector3(0.0, 1.48, 0.0)
	z.add_child(root)
	var m_br: Material  = mats_ref.call("mat", "sk.brass") as Material
	var m_bd: Material  = mats_ref.call("mat", "sk.bronze.d") as Material
	var m_bc: Material  = mats_ref.call("mat", "sk.bronze.c") as Material
	var m_gt: Material  = mats_ref.call("mat", "sk.gilt") as Material
	var m_obs: Material = mats_ref.call("mat", "sk.obsidian") as Material
	var m_sp: Material  = mats_ref.call("mat", "sk.speculum") as Material

	# Horizontal cast-bronze trunnion axle beam & bearing caps visibly uniting BOTH piers to the horn gimbal!
	var axle := MeshInstance3D.new()
	var axm := CylinderMesh.new(); axm.top_radius = 0.058; axm.bottom_radius = 0.058; axm.height = 2.18; axm.radial_segments = 14
	axle.mesh = axm; axle.material_override = m_bc
	axle.rotation.z = PI * 0.5; axle.layers = lmask
	root.add_child(axle)
	for sx_cap: float in [-1.06, 1.06]:
		var cap := MeshInstance3D.new()
		var ccm := CylinderMesh.new(); ccm.top_radius = 0.12; ccm.bottom_radius = 0.12; ccm.height = 0.14; ccm.radial_segments = 14
		cap.mesh = ccm; cap.material_override = m_gt
		cap.position = Vector3(sx_cap, 0.0, 0.0); cap.rotation.z = PI * 0.5; cap.layers = lmask
		root.add_child(cap)
	# Curved brass elevation-quadrant arc & bronze gimbal ring gripping the horn belly
	var gimbal := MeshInstance3D.new()
	var gtm := TorusMesh.new(); gtm.inner_radius = 0.34; gtm.outer_radius = 0.42; gtm.rings = 24
	gimbal.mesh = gtm; gimbal.material_override = m_bc
	gimbal.position = Vector3(0.0, 0.0, 0.0); gimbal.rotation = Vector3(0.0, 0.0, PI * 0.5 - 0.56); gimbal.layers = lmask
	root.add_child(gimbal)
	for sz_arc: float in [-0.36, 0.36]:
		var q_strut := MeshInstance3D.new()
		var qbm := BoxMesh.new(); qbm.size = Vector3(0.07, 0.54, 0.06)
		q_strut.mesh = qbm; q_strut.material_override = m_br
		q_strut.position = Vector3(0.46, -0.22, sz_arc); q_strut.rotation = Vector3(0.0, 0.0, 0.52); q_strut.layers = lmask
		root.add_child(q_strut)

	var horn_piv := Node3D.new()
	horn_piv.rotation = Vector3(0.0, 0.0, -0.56)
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
	var crack := MeshInstance3D.new()
	var cbm := BoxMesh.new(); cbm.size = Vector3(0.62, 0.04, 0.04)
	crack.mesh = cbm; crack.material_override = m_obs
	crack.position = Vector3(0.28, 0.42, 0.28); crack.rotation = Vector3(0.2, 0.18, 0.34); crack.layers = lmask
	horn_piv.add_child(crack)

	# BOLD TWIN-ARCH CAST-BRONZE OPTICAL BRIDGE YOKE rising from BOTH bearing caps directly gripping the speculum mirror!
	for sx_y: float in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(0.11, 1.24, 0.11)
		post.mesh = pbm; post.material_override = m_bc
		post.position = Vector3(sx_y * 0.98, 0.65, 0.0); post.layers = lmask
		root.add_child(post)
		var brace := MeshInstance3D.new()
		var bbm := BoxMesh.new(); bbm.size = Vector3(0.08, 0.48, 0.08)
		brace.mesh = bbm; brace.material_override = m_br
		brace.position = Vector3(sx_y * 0.80, 1.08, 0.0); brace.rotation.z = sx_y * 0.68; brace.layers = lmask
		root.add_child(brace)
		# Brass thumbscrew pivot axle gripping the mirror collar ring on both left & right sides
		var pin := MeshInstance3D.new()
		var pcm := CylinderMesh.new(); pcm.top_radius = 0.036; pcm.bottom_radius = 0.036; pcm.height = 0.72; pcm.radial_segments = 10
		pin.mesh = pcm; pin.material_override = m_gt
		pin.position = Vector3(sx_y * 0.64, 0.92, 0.0); pin.rotation.z = PI * 0.5; pin.layers = lmask
		root.add_child(pin)
		# Vertical bronze drop-hanger clamping the mirror rim down from the overhead crossbar
		var drop := MeshInstance3D.new()
		var dbm := BoxMesh.new(); dbm.size = Vector3(0.055, 0.34, 0.055)
		drop.mesh = dbm; drop.material_override = m_br
		drop.position = Vector3(sx_y * 0.28, 1.10, 0.0); drop.layers = lmask
		root.add_child(drop)
	# Overhead arched optical bridge crossbar tying both uprights solidly together above the tilted mirror!
	var top_bar := MeshInstance3D.new()
	var tbm := BoxMesh.new(); tbm.size = Vector3(2.12, 0.11, 0.12)
	top_bar.mesh = tbm; top_bar.material_override = m_bc
	top_bar.position = Vector3(0.0, 1.26, 0.0); top_bar.layers = lmask
	root.add_child(top_bar)
	var collar_stem := MeshInstance3D.new()
	var csm := CylinderMesh.new(); csm.top_radius = 0.045; csm.bottom_radius = 0.045; csm.height = 0.36; csm.radial_segments = 10
	collar_stem.mesh = csm; collar_stem.material_override = m_gt
	collar_stem.position = Vector3(0.0, 1.10, 0.0); collar_stem.layers = lmask
	root.add_child(collar_stem)

	var cradle := MeshInstance3D.new()
	var ctm := TorusMesh.new(); ctm.inner_radius = 0.26; ctm.outer_radius = 0.34; ctm.rings = 22
	cradle.mesh = ctm; cradle.material_override = m_bc
	cradle.position = Vector3(0.0, 0.92, 0.0); cradle.rotation = Vector3(0.45, 0.0, 0.0); cradle.layers = lmask
	root.add_child(cradle)
	var seated_mirror := MeshInstance3D.new()
	var smm := CylinderMesh.new(); smm.top_radius = 0.27; smm.bottom_radius = 0.27; smm.height = 0.045; smm.radial_segments = 20
	seated_mirror.mesh = smm; seated_mirror.material_override = m_sp
	seated_mirror.position = Vector3(0.0, 0.92, 0.0); seated_mirror.rotation = Vector3(0.45, 0.0, 0.0)
	seated_mirror.layers = lmask; seated_mirror.visible = false
	root.add_child(seated_mirror)
	# Subtle translucent dusty golden light-chute shaft plunging through the open grate (ZERO solid PVC pipe!)
	var beam := MeshInstance3D.new()
	var bcm := CylinderMesh.new(); bcm.top_radius = 0.16; bcm.bottom_radius = 0.28; bcm.height = 3.20; bcm.radial_segments = 16
	bcm.cap_top = false; bcm.cap_bottom = false
	beam.mesh = bcm
	beam.material_override = volumetric_beam_mat(Color(1.0, 0.84, 0.38), 0.72)
	beam.position = Vector3(0.0, -0.78, 0.0)
	beam.layers = lmask; beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; beam.visible = false
	root.add_child(beam)
	return {"root": root, "mirror": seated_mirror, "beam": beam}


## LIVE ANIMATED SPECULUM HELIOGRAPH MIRROR RIG (flashing_eye_heliograph — Cross-Zone Link #1!)
static func heliograph_rig(k: RefCounted, z: Node3D, pos: Vector3, yaw_rad: float, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	k.call("cyl", "sk.sand",     pos + Vector3(0.0, 0.14, 0.0), 0.82, 0.28, 12, true)
	k.call("cyl", "sk.bronze.d", pos + Vector3(0.0, 0.30, 0.0), 0.68, 0.07, 14, false)
	k.call("cyl", "sk.teak",     pos + Vector3(0.0, 0.84, 0.0), 0.14, 1.08, 10, true)
	# Heavy Cast-Bronze Azimuth Bearing Housing & Graduated Gear Ring bolted solidly under the U-yoke (y=1.18..1.44 -> ZERO air gap!)
	k.call("cyl", "sk.bronze.d", pos + Vector3(0.0, 1.24, 0.0), 0.24, 0.16, 14, false)
	k.call("cyl", "sk.bronze.c", pos + Vector3(0.0, 1.36, 0.0), 0.20, 0.14, 14, false)
	k.call("cyl", "sk.gilt",     pos + Vector3(0.0, 1.42, 0.0), 0.26, 0.05, 16, false)
	# Three analytically vector-aligned angled brass tripod buttress struts anchored into floor ring AND bearing collar!
	var m_br_s: Material = mats_ref.call("mat", "sk.brass") as Material
	for li in 3:
		var la := float(li) * TAU / 3.0 + 0.35
		var p_bot := pos + Vector3(cos(la) * 0.50, 0.31, sin(la) * 0.50)
		var p_top := pos + Vector3(cos(la) * 0.17, 1.24, sin(la) * 0.17)
		var ax := p_top - p_bot
		var slen := ax.length()
		var by := ax / slen
		var bx := Vector3.RIGHT.cross(by)
		if bx.length() < 0.01:
			bx = Vector3.FORWARD.cross(by)
		bx = bx.normalized()
		var bz := bx.cross(by).normalized()
		var strut := MeshInstance3D.new()
		var scm := CylinderMesh.new(); scm.top_radius = 0.036; scm.bottom_radius = 0.044; scm.height = slen + 0.05; scm.radial_segments = 8
		strut.mesh = scm; strut.material_override = m_br_s
		strut.transform = Transform3D(Basis(bx, by, bz), (p_top + p_bot) * 0.5)
		strut.layers = lmask
		z.add_child(strut)
		k.call("cyl", "sk.bronze.c", p_bot + Vector3(0.0, 0.03, 0.0), 0.075, 0.06, 8, false)
	var pivot := Node3D.new()
	pivot.name = "SpeculumHeliograph"
	pivot.position = pos + Vector3(0.0, 1.48, 0.0)
	pivot.rotation.y = yaw_rad
	z.add_child(pivot)
	var m_br: Material = mats_ref.call("mat", "sk.brass") as Material
	var m_gt: Material = mats_ref.call("mat", "sk.gilt") as Material
	var m_sp_glow := StandardMaterial3D.new()
	m_sp_glow.albedo_color = Color(0.95, 0.94, 0.86)
	m_sp_glow.metallic = 0.92; m_sp_glow.roughness = 0.10
	m_sp_glow.emission_enabled = true; m_sp_glow.emission = Color(1.0, 0.86, 0.48)
	m_sp_glow.emission_energy_multiplier = 0.35
	# Brass azimuth yoke + twin trunnions + brass elevation hand-wheel
	var yoke := MeshInstance3D.new()
	var ybm := BoxMesh.new(); ybm.size = Vector3(1.14, 0.11, 0.18)
	yoke.mesh = ybm; yoke.material_override = m_br; yoke.position = Vector3(0.0, -0.06, 0.0); yoke.layers = lmask
	pivot.add_child(yoke)
	for sx: float in [-0.52, 0.52]:
		var arm := MeshInstance3D.new()
		var abm := BoxMesh.new(); abm.size = Vector3(0.10, 0.72, 0.12)
		arm.mesh = abm; arm.material_override = m_br; arm.position = Vector3(sx, 0.28, 0.0); arm.layers = lmask
		pivot.add_child(arm)
	var wheel := MeshInstance3D.new()
	var wtm := TorusMesh.new(); wtm.inner_radius = 0.14; wtm.outer_radius = 0.18; wtm.rings = 16
	wheel.mesh = wtm; wheel.material_override = m_gt
	wheel.position = Vector3(0.62, 0.46, 0.0); wheel.rotation = Vector3(0.0, 0.0, PI * 0.5); wheel.layers = lmask
	pivot.add_child(wheel)
	# Gleaming Silvered Speculum Mirror Dish (diameter 0.96 m)
	var mir_frame := MeshInstance3D.new()
	var mf := CylinderMesh.new(); mf.top_radius = 0.50; mf.bottom_radius = 0.50; mf.height = 0.08; mf.radial_segments = 24
	mir_frame.mesh = mf; mir_frame.material_override = m_gt
	mir_frame.position = Vector3(0.0, 0.46, 0.0); mir_frame.rotation = Vector3(PI * 0.44, 0.0, 0.0); mir_frame.layers = lmask
	pivot.add_child(mir_frame)
	var mir_face := MeshInstance3D.new()
	var mfc := CylinderMesh.new(); mfc.top_radius = 0.44; mfc.bottom_radius = 0.44; mfc.height = 0.095; mfc.radial_segments = 24
	mir_face.mesh = mfc; mir_face.material_override = m_sp_glow
	mir_face.position = Vector3(0.0, 0.46, 0.02); mir_face.rotation = Vector3(PI * 0.44, 0.0, 0.0); mir_face.layers = lmask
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
	# Soft Additive Golden Sunset Signal Ray aimed +8 deg UPWARD past parapet toward East Volcano (hidden unless flashing!)
	var flash_mat: ShaderMaterial = volumetric_beam_mat(Color(1.0, 0.82, 0.36), 1.85)
	var flash := MeshInstance3D.new()
	var fcm := CylinderMesh.new(); fcm.top_radius = 0.20; fcm.bottom_radius = 0.92; fcm.height = 14.0; fcm.radial_segments = 18
	fcm.cap_top = false; fcm.cap_bottom = false
	flash.mesh = fcm; flash.material_override = flash_mat
	flash.position = Vector3(0.0, 1.48, 7.20); flash.rotation = Vector3(PI * 0.5 - 0.14, 0.0, 0.0)
	flash.layers = lmask; flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; flash.visible = false
	pivot.add_child(flash)
	return {"pivot": pivot, "shutter": shutter, "flash": flash, "flash_mat": flash_mat, "mir_mat": m_sp_glow}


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


## Monastic Butter-Tea Kitchen Hearth, Suspended Copper Cauldron, Wispy Steam, Soot Patina & Tall Dongmo Churns!
static func butter_tea_hearth(k: RefCounted, pos: Vector3, z: Node3D = null, lmask := 0) -> void:
	# Kiln-brick hearth apron, recessed stone lintel & deep monsoon chimney hood with authentic hearth soot patina!
	k.call("bx", "sk.brick",   pos + Vector3(0.0, 0.48, 0.0), Vector3(3.40, 0.96, 1.56), true)
	k.call("bx", "sk.basalt",  pos + Vector3(0.0, 0.98, 0.04), Vector3(3.48, 0.08, 1.62), false)
	k.call("bx", "sk.brick",   pos + Vector3(-1.38, 1.56, -0.10), Vector3(0.56, 1.20, 1.26), true)
	k.call("bx", "sk.brick",   pos + Vector3( 1.38, 1.56, -0.10), Vector3(0.56, 1.20, 1.26), true)
	k.call("bx", "sk.teak",    pos + Vector3( 0.00, 2.16,  0.54), Vector3(3.52, 0.16, 0.22), false)
	k.call("bx", "sk.brick",   pos + Vector3( 0.00, 2.28,  0.60), Vector3(3.58, 0.14, 0.20), false)
	k.call("bx", "sk.brick",   pos + Vector3( 0.00, 2.90, -0.12), Vector3(3.46, 1.24, 1.48), false)
	# Stepped saffron cornice + tapered kiln-brick chimney flue rising cleanly into Refectory ceiling slab (y=+6.70 m -> ZERO open gap!)
	k.call("bx", "sk.saffron", pos + Vector3( 0.00, 3.53, -0.12), Vector3(3.56, 0.10, 1.54), false)
	k.call("bx", "sk.brick",   pos + Vector3( 0.00, 3.74, -0.18), Vector3(1.64, 0.44, 1.30), false)
	k.call("bx", "sk.brick",   pos + Vector3( 0.00, 4.14, -0.20), Vector3(1.52, 0.48, 1.22), false)
	k.call("bx", "sk.saffron", pos + Vector3( 0.00, 4.15, -0.20), Vector3(1.60, 0.07, 1.28), false)
	k.call("bx", "sk.basalt",  pos + Vector3( 0.00, 4.24, -0.20), Vector3(1.66, 0.14, 1.34), false)
	k.call("bx", "sk.soot",    pos + Vector3( 0.00, 2.00,  0.42), Vector3(1.92, 0.24, 0.04), false)
	k.call("bx", "sk.ash",     pos + Vector3( 0.00, 1.03,  0.04), Vector3(1.86, 0.06, 0.96), false)
	k.call("bx", "sk.ember",   pos + Vector3( 0.00, 1.06,  0.04), Vector3(1.48, 0.10, 0.72), false)
	# Suspended hammered-copper butter-tea cauldron over live hearth fire + copper kettle & ladles on apron!
	var _caul_meshy: Node3D = null
	if z != null:
		var _clmask := lmask if lmask > 0 else -1
		_caul_meshy = KMeshyProps.place(z, "meshy_xanadu_copper_cauldron", pos + Vector3(0.0, 1.04, 0.06), 0.0, 0.96, true, false, _clmask)
	if _caul_meshy == null:
		var caul_p: Array[Vector2] = [
			Vector2(0.24, 0.00), Vector2(0.52, 0.18), Vector2(0.56, 0.46),
			Vector2(0.46, 0.62), Vector2(0.52, 0.68),
		]
		k.call("lathe_at", "sk.copper", Vector2(pos.x, pos.z + 0.06), caul_p, 16, pos.y + 1.18)
	k.call("cyl", "sk.brass", pos + Vector3(0.0, 2.14, 0.06), 0.032, 0.72, 8, false)
	# Hanging brass utensil rail with copper ladles on right brick cheek
	k.call("bx",  "sk.brass",  pos + Vector3( 1.38, 1.88, 0.56), Vector3(0.48, 0.04, 0.06), false)
	k.call("cyl", "sk.copper", pos + Vector3( 1.24, 1.66, 0.58), 0.016, 0.40, 6, false)
	k.call("cyl", "sk.copper", pos + Vector3( 1.24, 1.44, 0.58), 0.068, 0.06, 10, false)
	k.call("cyl", "sk.brass",  pos + Vector3( 1.48, 1.68, 0.58), 0.016, 0.36, 6, false)
	k.call("cyl", "sk.brass",  pos + Vector3( 1.48, 1.48, 0.58), 0.062, 0.06, 10, false)
	# Copper tea kettle resting on left brick hob
	k.call("cyl", "sk.copper", pos + Vector3(-0.96, 1.16, 0.34), 0.18, 0.28, 12, false)
	k.call("cyl", "sk.brass",  pos + Vector3(-0.96, 1.32, 0.34), 0.12, 0.05, 10, false)
	# Stacked split monsoon firewood logs beside left cheek of hearth (bottom solid collider)
	k.call("bx", "sk.bark", pos + Vector3(-2.22, 0.28, 0.10), Vector3(0.76, 0.56, 0.56), true)
	for li in 3:
		k.call("cyl", "sk.cedar", pos + Vector3(-2.40 + float(li) * 0.18, 0.64, 0.10), 0.075, 0.16, 8, false)
	# Delicate layered wispy cauldron steam ribbons (ZERO opaque tube!)
	if z != null:
		var sm1 := wispy_smoke_mat(Color(0.96, 0.91, 0.84), 0.72)
		var sm2 := wispy_smoke_mat(Color(0.94, 0.89, 0.82), 0.58)
		for si in 2:
			var steam := MeshInstance3D.new()
			var scm := CylinderMesh.new()
			scm.top_radius = 0.44 if si == 0 else 0.30
			scm.bottom_radius = 0.20 if si == 0 else 0.14
			scm.height = 1.05 if si == 0 else 0.90
			scm.radial_segments = 12; scm.cap_top = false; scm.cap_bottom = false
			steam.mesh = scm; steam.material_override = sm1 if si == 0 else sm2
			steam.position = pos + Vector3(0.06 * float(si), 2.18 + 0.08 * float(si), 0.08)
			steam.rotation = Vector3(0.05 * float(si), float(si) * 1.1, -0.06 * float(si))
			steam.layers = lmask; steam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
## Upgraded with massive load-bearing chamfered basalt piers, heavy square overhead stone architrave beam-ring
## (bearing the Oath-Stone load above!), bronze suspension chains, wet stone apron & ripples!
static func chime_cistern(k: RefCounted, z: Node3D, pos: Vector3, lmask: int) -> Dictionary:
	var mats_ref: RefCounted = z.get("mats")
	# Glistening wet basalt apron ring embedded cleanly into floor + 4 circular concentric cast-bronze drain rings (ZERO cross bars!)
	var apron_p: Array[Vector2] = [Vector2(3.42, 0.00), Vector2(3.42, 0.048), Vector2(2.66, 0.048), Vector2(2.66, 0.00)]
	k.call("lathe_at", "sk.basalt.wet", Vector2(pos.x, pos.z), apron_p, 24, pos.y - 0.010)
	for dr: Vector3 in [Vector3(3.08, 0.036, 0.0), Vector3(-3.08, 0.036, 0.0), Vector3(0.0, 0.036, 3.08), Vector3(0.0, 0.036, -3.08)]:
		k.call("cyl", "sk.bronze.d", pos + dr, 0.23, 0.022, 12, false)
		k.call("cyl", "sk.bronze.c", pos + dr + Vector3(0.0, 0.010, 0.0), 0.16, 0.014, 12, false)
		k.call("cyl", "sk.obsidian", pos + dr + Vector3(0.0, 0.016, 0.0), 0.09, 0.010, 10, false)
	# Circular basalt basin coping (r = 2.72 m) with pale submerged bed visible under clear rippling water!
	var rim_p: Array[Vector2] = [
		Vector2(2.74, 0.00), Vector2(2.74, 0.66), Vector2(2.40, 0.74),
		Vector2(2.14, 0.66), Vector2(2.14, 0.20), Vector2(0.06, 0.20),
	]
	k.call("lathe_at", "sk.basalt", Vector2(pos.x, pos.z), rim_p, 24, pos.y - 0.04)
	k.k.call("sol_cyl", pos, 2.72, 0.70)
	k.call("cyl", "sk.trav", pos + Vector3(0.0, 0.24, 0.0), 2.10, 0.08, 24, false)
	var water := MeshInstance3D.new()
	var wcm := CylinderMesh.new(); wcm.top_radius = 2.14; wcm.bottom_radius = 2.14; wcm.height = 0.06; wcm.radial_segments = 24
	water.mesh = wcm; water.material_override = mats_ref.call("mat", "sk.water.glow") as Material
	water.position = pos + Vector3(0.0, 0.50, 0.0); water.layers = lmask
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(water)
	# Concentric acoustic water ripple rings inside cistern
	for rip_r: float in [0.64, 1.32]:
		var rip := MeshInstance3D.new()
		var rtm := TorusMesh.new(); rtm.inner_radius = rip_r - 0.03; rtm.outer_radius = rip_r + 0.03; rtm.rings = 24
		rip.mesh = rtm; rip.material_override = mats_ref.call("mat", "sk.water.glow") as Material
		rip.position = pos + Vector3(0.0, 0.538, 0.0); rip.scale = Vector3(1.0, 0.25, 1.0); rip.layers = lmask
		rip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(rip)
	# FOUR MASSIVE CHAMFERED LOAD-BEARING BASALT PIERS + HEAVY OVERHEAD ARCHITRAVE BEAM-FRAME (+0.46..+0.84 m)!
	var half_p := 2.48 * 0.70710678 # 1.7536 m
	for sx_p: float in [-1.0, 1.0]:
		for sz_p: float in [-1.0, 1.0]:
			var pp := pos + Vector3(sx_p * half_p, 0.0, sz_p * half_p)
			k.call("bx",  "sk.basalt",   pp + Vector3(0.0, 0.16, 0.0), Vector3(0.84, 0.36, 0.84), false)
			k.call("bx",  "sk.basalt.d", pp + Vector3(0.0, 0.42, 0.0), Vector3(0.68, 0.20, 0.68), false)
			k.call("cyl", "sk.basalt",   pp + Vector3(0.0, 2.22, 0.0), 0.28, 3.62, 8, true)
			k.call("cyl", "sk.bronze.c", pp + Vector3(0.0, 3.74, 0.0), 0.32, 0.09, 8, false)
			k.call("bx",  "sk.basalt",   pp + Vector3(0.0, 3.92, 0.0), Vector3(0.76, 0.24, 0.76), false)
			k.call("bx",  "sk.basalt.d", pp + Vector3(0.0, 4.14, 0.0), Vector3(0.92, 0.22, 0.92), false)
	# Heavy Square Carved Basalt Overhead Architrave Beam-Ring tying all 4 piers into the Crypt ceiling (+0.45..+0.82 m!)
	var beam_span := half_p * 2.0 + 0.60 # 4.107 m
	for sz_b: float in [-half_p, half_p]:
		k.call("bx", "sk.basalt",   pos + Vector3(0.0, 4.01, sz_b), Vector3(beam_span, 0.40, 0.48), false)
		k.call("bx", "sk.bronze.c", pos + Vector3(0.0, 4.01, sz_b), Vector3(0.28, 0.44, 0.54), false)
	for sx_b: float in [-half_p, half_p]:
		k.call("bx", "sk.basalt",   pos + Vector3(sx_b, 4.01, 0.0), Vector3(0.48, 0.40, beam_span - 0.52), false)
		k.call("bx", "sk.bronze.c", pos + Vector3(sx_b, 4.01, 0.0), Vector3(0.54, 0.44, 0.28), false)
	# Four vertical cast-bronze suspension rods connecting overhead architrave down to the resonant chime torus!
	for ch_off: Vector3 in [Vector3(1.61, 0.0, 0.0), Vector3(-1.61, 0.0, 0.0), Vector3(0.0, 0.0, 1.61), Vector3(0.0, 0.0, -1.61)]:
		k.call("cyl", "sk.bronze.d", pos + ch_off + Vector3(0.0, 3.48, 0.0), 0.024, 0.72, 8, false)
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
	# Varied celadon, porcelain & brass butter-tea bowls, carved tsampa serving platters & hammered copper kettle!
	k.call("cyl", "sk.copper", pos + Vector3( 0.00, 0.98, 0.00), 0.15, 0.26, 12, false)
	k.call("cyl", "sk.brass",  pos + Vector3( 0.00, 1.12, 0.00), 0.10, 0.05, 10, false)
	k.call("cyl", "sk.cedar",  pos + Vector3(-0.78, 0.86, 0.02), 0.22, 0.04, 12, false)
	k.call("cyl", "sk.cedar",  pos + Vector3( 0.82, 0.86, -0.02), 0.20, 0.04, 12, false)
	k.call("cyl", "sk.brass",  pos + Vector3( 0.42, 0.88, 0.04), 0.09, 0.08, 10, false)
	var b_mats := ["sk.celadon", "sk.porcelain", "sk.brass", "sk.celadon"]
	for bi in 4:
		var bx_off := (float(bi) - 1.5) * 0.86
		k.call("cyl", b_mats[bi],          pos + Vector3(bx_off, 0.89,  0.30), 0.105, 0.09, 10, false)
		k.call("cyl", b_mats[(bi + 1) % 4],pos + Vector3(bx_off, 0.89, -0.30), 0.105, 0.09, 10, false)
		k.call("cyl", "sk.oak",            pos + Vector3(bx_off + 0.22, 0.86, 0.26), 0.10, 0.03, 10, false)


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


## Full-Scale Carved Monsoon-Teak Charpoy Bed with Headboard, Quilted Crimson/Ochre Blanket, Bolster & Bedside Night-Stool!
static func dormitory_cot(k: RefCounted, pos: Vector3) -> void:
	# Four carved corner posts & solid slatted bed frame (visible open space beneath!)
	for sx: float in [-0.52, 0.52]:
		k.call("bx", "sk.teak", pos + Vector3(sx, 0.54, -1.02), Vector3(0.09, 1.08, 0.09), false)
		k.call("bx", "sk.teak", pos + Vector3(sx, 0.36,  1.02), Vector3(0.09, 0.72, 0.09), false)
	k.call("bx", "sk.cedar",   pos + Vector3(0.0, 0.80, -1.02), Vector3(1.04, 0.44, 0.07), false) # Carved headboard
	k.call("bx", "sk.saffron", pos + Vector3(0.0, 1.04, -1.02), Vector3(1.12, 0.06, 0.09), false)
	k.call("bx", "sk.teak",    pos + Vector3(0.0, 0.42,  0.00), Vector3(1.12, 0.12, 2.08), false)
	k.k.call("sol_box", pos.x - 0.56, pos.y, pos.z - 1.06, pos.x + 0.56, pos.y + 0.62, pos.z + 1.06)
	# Woven reed mattress, off-white linen sheet, folded crimson monastic blanket & saffron bolster!
	k.call("bx", "sk.reed",     pos + Vector3(0.0, 0.51,  0.00), Vector3(1.02, 0.09, 1.96), false)
	k.call("bx", "sk.linen",    pos + Vector3(0.0, 0.58, -0.04), Vector3(0.96, 0.07, 1.78), false)
	k.call("bx", "sk.crimson",  pos + Vector3(0.0, 0.64,  0.44), Vector3(0.98, 0.08, 0.88), false)
	k.call("bx", "sk.saffron.c",pos + Vector3(0.0, 0.66, -0.72), Vector3(0.76, 0.18, 0.30), false)
	# Compact carved teak bedside night-stool with terracotta water pitcher & brass oil cup!
	var ns_dx := 0.90 if pos.x < 25.0 else -0.90
	var ns_p := pos + Vector3(ns_dx, 0.0, -0.78)
	k.call("bx",  "sk.teak",  ns_p + Vector3(0.0, 0.24, 0.0), Vector3(0.42, 0.48, 0.42), true)
	k.call("bx",  "sk.oak",   ns_p + Vector3(0.0, 0.50, 0.0), Vector3(0.46, 0.05, 0.46), false)
	k.call("cyl", "sk.terra", ns_p + Vector3(0.0, 0.68, -0.04), 0.11, 0.32, 10, false)
	k.call("cyl", "sk.brass", ns_p + Vector3(0.11, 0.57, 0.10), 0.045, 0.08, 8, false)
	# Pilgrim woven travel satchel & pair of wooden monsoon sandals neatly tucked beside bed!
	k.call("bx", "sk.oak",      pos + Vector3(0.0, 0.14,  1.24), Vector3(0.46, 0.28, 0.26), true)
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
