class_name KratorChimneySmoke
extends RefCounted
## Activity-driven procedural FBM volumetric chimney & oven smoke plume (`chimney_smoke`).
## - Replaces static Three.js sphere-puff meshes with a continuous, camera-billboarded vertical
##   ribbon mesh driven by a multi-octave FBM turbulence spatial shader.
## - Scales plume height, rise velocity, wisp density, and hearth base-glow smoothly by `activity` (`0.0 .. 1.0`),
##   collapsing to zero-area triangles (`0` fragment cost) when `activity <= 0.015`.

static var _shared_shader: Shader = null
static var _shared_mesh: ArrayMesh = null


static func _ensure_assets() -> void:
	if _shared_shader == null:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform float activity : hint_range(0.0, 1.0) = 0.85;
uniform float plume_height = 4.2;
uniform float base_radius = 0.24;
uniform float top_radius = 1.15;
uniform vec2 wind_world = vec2(0.42, 0.16);
uniform vec3 smoke_day_col = vec3(0.76, 0.75, 0.74);
uniform vec3 smoke_night_col = vec3(0.24, 0.27, 0.33);
uniform vec3 ember_col = vec3(1.0, 0.46, 0.14);
uniform float night_k : hint_range(0.0, 1.0) = 0.0;
uniform float ember_k : hint_range(0.0, 1.5) = 0.35;
uniform float phase_seed = 0.0;

varying float v_t;
varying float v_act;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		s += a * vnoise(p);
		p = rot * p * 2.03 + vec2(11.7, 5.3);
		a *= 0.5;
	}
	return s;
}

void vertex() {
	v_act = activity;
	v_t = UV.y;
	if (activity <= 0.015) {
		VERTEX = vec3(0.0);
	} else {
		float v = UV.y;
		float h_eff = plume_height * mix(0.42, 1.0, activity);
		float rise_spd = mix(0.45, 1.15, activity);
		float half_w = mix(base_radius, top_radius * mix(0.55, 1.0, activity), pow(v, 0.74));

		mat3 m_rot = mat3(
			normalize(MODEL_MATRIX[0].xyz),
			normalize(MODEL_MATRIX[1].xyz),
			normalize(MODEL_MATRIX[2].xyz)
		);
		mat3 inv_mrot = transpose(m_rot);

		float sway_a = sin(TIME * rise_spd * 1.35 - v * 5.2 + phase_seed) * (0.16 * v * h_eff * 0.22);
		float sway_b = cos(TIME * rise_spd * 1.05 - v * 4.3 + phase_seed * 1.7) * (0.12 * v * h_eff * 0.22);
		vec3 drift_w = vec3(wind_world.x, 0.0, wind_world.y) * (pow(v, 1.50) * h_eff * 0.45) + vec3(sway_a, v * h_eff, sway_b);
		vec3 world_spine = MODEL_MATRIX[3].xyz + drift_w;

		vec3 to_cam = CAMERA_POSITION_WORLD - world_spine;
		vec2 horiz = vec2(to_cam.z, -to_cam.x);
		float hlen = length(horiz);
		vec3 right_w = hlen > 1e-4 ? vec3(horiz.x / hlen, 0.0, horiz.y / hlen) : vec3(1.0, 0.0, 0.0);

		vec3 local_spine = inv_mrot * drift_w;
		vec3 local_right = inv_mrot * right_w;
		VERTEX = local_spine + local_right * ((UV.x - 0.5) * 2.0 * half_w);
	}
}

void fragment() {
	if (v_act <= 0.015) {
		discard;
	}
	float v = clamp(v_t, 0.0, 1.0);
	float u_centered = UV.x * 2.0 - 1.0;
	float rise_spd = mix(0.42, 1.05, v_act);

	vec2 q1 = vec2(u_centered * 1.35 + phase_seed, v * 2.8 - TIME * rise_spd);
	float n1 = fbm(q1);
	vec2 q2 = vec2(u_centered * 2.7 - n1 * 0.65 + phase_seed * 0.7, v * 5.4 - TIME * rise_spd * 1.38);
	float n2 = fbm(q2);
	float billow = mix(n1, n2, 0.46);

	// Warp lateral silhouette so plume billows into curling puffs instead of straight edges
	float warped_r = abs(u_centered + (n1 - 0.5) * (0.52 * smoothstep(0.04, 0.45, v)));
	float radial = smoothstep(1.0, 0.12, warped_r);

	float base_in = smoothstep(0.0, 0.09, v);
	float top_end = mix(0.36, 0.98, v_act);
	float top_out = 1.0 - smoothstep(top_end * 0.48, top_end, v);

	float density = radial * base_in * top_out * smoothstep(0.24, 0.78, billow);
	float alpha = clamp(density * mix(0.18, 0.58, v_act), 0.0, 0.62);
	if (alpha < 0.008) {
		discard;
	}

	vec3 base_col = mix(smoke_day_col, smoke_night_col, night_k);
	// Subtle volumetric self-shading (brighter crown/lit edge, slightly deeper core)
	vec3 puff_col = base_col * mix(0.76, 1.16, billow);
	// Warm hearth / oven ember under-lighting near the chimney mouth
	float flue_glow = exp(-v * 6.2) * ember_k * v_act * mix(0.35, 1.0, night_k);
	ALBEDO = puff_col + ember_col * flue_glow;
	ALPHA = alpha;
}
"""
		_shared_shader = sh

	if _shared_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var segs_v: int = 14
		for iv: int in range(segs_v):
			var v0: float = float(iv) / float(segs_v)
			var v1: float = float(iv + 1) / float(segs_v)
			var p00 := Vector3(-0.5, v0, 0.0)
			var p10 := Vector3(0.5, v0, 0.0)
			var p01 := Vector3(-0.5, v1, 0.0)
			var p11 := Vector3(0.5, v1, 0.0)
			for item: Array in [
				[p00, Vector2(0.0, v0)], [p10, Vector2(1.0, v0)], [p11, Vector2(1.0, v1)],
				[p00, Vector2(0.0, v0)], [p11, Vector2(1.0, v1)], [p01, Vector2(0.0, v1)],
			]:
				st.set_normal(Vector3.BACK)
				st.set_uv(item[1] as Vector2)
				st.add_vertex(item[0] as Vector3)
		var am: ArrayMesh = st.commit()
		# Generous custom AABB so downwind drift & tall plumes never frustum-cull prematurely
		am.custom_aabb = AABB(Vector3(-4.5, -0.5, -4.5), Vector3(9.0, 9.5, 9.0))
		_shared_mesh = am


static func create_rig(parent: Node3D, rig_name: String = "ChimneySmokeRig") -> Dictionary:
	_ensure_assets()
	var root := Node3D.new()
	root.name = rig_name
	parent.add_child(root)
	return {
		"root": root,
		"plumes": [],
	}


static func add_plume(
	rig: Dictionary,
	attach_parent: Node3D,
	local_pos: Vector3,
	role: String = "hearth",
	plume_height: float = 4.2,
	base_radius: float = 0.24,
	top_radius: float = 1.15,
	ember_k: float = 0.40
) -> MeshInstance3D:
	_ensure_assets()
	if attach_parent == null:
		return null
	var idx: int = (rig.get("plumes", []) as Array).size()
	var sm := ShaderMaterial.new()
	sm.shader = _shared_shader
	sm.set_shader_parameter("plume_height", plume_height)
	sm.set_shader_parameter("base_radius", base_radius)
	sm.set_shader_parameter("top_radius", top_radius)
	sm.set_shader_parameter("ember_k", ember_k)
	sm.set_shader_parameter("phase_seed", float(idx) * 2.37 + absf(local_pos.x * 0.41 + local_pos.z * 0.29))
	if role == "apothecary":
		sm.set_shader_parameter("smoke_day_col", Vector3(0.74, 0.78, 0.80))
		sm.set_shader_parameter("ember_col", Vector3(0.88, 0.62, 0.22))
	elif role == "kiln":
		sm.set_shader_parameter("smoke_day_col", Vector3(0.62, 0.60, 0.58))
		sm.set_shader_parameter("ember_col", Vector3(1.0, 0.42, 0.10))

	var mi := MeshInstance3D.new()
	mi.name = "ChimneySmoke_%s_%d" % [role, idx]
	mi.mesh = _shared_mesh
	mi.position = local_pos
	mi.material_override = sm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 260.0
	mi.visibility_range_end_margin = 30.0
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	attach_parent.add_child(mi)

	var entry: Dictionary = {
		"node": mi,
		"mat": sm,
		"role": role,
		"seed": idx,
	}
	if rig.has("plumes") and rig["plumes"] is Array:
		(rig["plumes"] as Array).append(entry)
	return mi


static func _window_bell(hour: float, start_h: float, end_h: float, ramp_h: float = 0.85) -> float:
	# Smooth cyclic `[0..24)` activity window supporting overnight spans (`start_h > end_h`)!
	var span: float = fposmod(end_h - start_h, 24.0)
	var rel: float = fposmod(hour - start_h, 24.0)
	if rel > span + ramp_h:
		var pre: float = 24.0 - rel
		if pre < ramp_h:
			return smoothstep(0.0, ramp_h, ramp_h - pre) * 0.5
		return 0.0
	var up: float = smoothstep(0.0, ramp_h, rel)
	var dn: float = 1.0 - smoothstep(maxf(0.0, span - ramp_h), span + ramp_h * 0.5, rel)
	return clampf(up * dn, 0.0, 1.0)


static func compute_role_activity(role: String, hour_24: float, seed_idx: int = 0) -> float:
	var h: float = fposmod(hour_24 + float(seed_idx % 5 - 2) * 0.14, 24.0)
	match role:
		"bakery":
			# Tandoor flatbread oven: roaring dawn/morning bake (05:00..11:30) & supper bake (16:00..21:45), banked coals overnight
			var m_bake: float = _window_bell(h, 4.8, 11.6, 0.9)
			var e_bake: float = _window_bell(h, 15.8, 22.0, 0.9) * 0.92
			var midday_simmer: float = _window_bell(h, 11.0, 16.2, 0.8) * 0.42
			return clampf(0.14 + maxf(maxf(m_bake, e_bake), midday_simmer) * 0.86, 0.0, 1.0)
		"tavern":
			# Chai & Caravan Inn: lively morning chai (06:00..10:30) and peak evening traveller hearth (16:30..00:30)
			var m_chai: float = _window_bell(h, 6.0, 10.8, 0.9) * 0.72
			var e_inn: float = _window_bell(h, 16.0, 0.6, 1.0)
			return clampf(0.18 + maxf(m_chai, e_inn) * 0.82, 0.0, 1.0)
		"apothecary":
			# Alembic distillation: active guild hours (07:30..19:30), cold overnight (`0.0`!)
			return clampf(_window_bell(h, 7.5, 19.5, 0.9) * 0.88, 0.0, 1.0)
		"kiln":
			# Calamine Brass & Optics Wind-Furnace: roaring daytime melt (06:45..18:45), cooling embers at dusk, cold late night
			var day_melt: float = _window_bell(h, 6.75, 18.75, 1.0)
			var dusk_bank: float = _window_bell(h, 18.5, 21.5, 0.9) * 0.24
			return clampf(maxf(day_melt, dusk_bank), 0.0, 1.0)
		_:
			# Domestic townhouse hearth (+3,817 m highland chill): morning breakfast fire (05:45..08:45) & evening hearth (17:15..23:15)
			var m_home: float = _window_bell(h, 5.75, 8.75, 0.8) * 0.75
			var e_home: float = _window_bell(h, 17.25, 23.3, 1.0) * 0.88
			return clampf(maxf(m_home, e_home), 0.0, 1.0)


static func update_rig(rig: Dictionary, hour_24: float, sun_alt_rad: float, suppress_all: bool = false) -> int:
	if rig.is_empty() or not (rig.get("plumes") is Array):
		return 0
	var night_k: float = clampf((0.16 - sun_alt_rad) / 0.30, 0.0, 1.0)
	var active_cnt: int = 0
	for pv: Variant in (rig["plumes"] as Array):
		var pd: Dictionary = pv as Dictionary
		var sm: ShaderMaterial = pd.get("mat", null) as ShaderMaterial
		var mi: MeshInstance3D = pd.get("node", null) as MeshInstance3D
		if sm == null or mi == null or not is_instance_valid(mi):
			continue
		var act: float = 0.0 if suppress_all else compute_role_activity(str(pd.get("role", "hearth")), hour_24, int(pd.get("seed", 0)))
		mi.visible = act > 0.015
		if mi.visible:
			sm.set_shader_parameter("activity", act)
			sm.set_shader_parameter("night_k", night_k)
			active_cnt += 1
	return active_cnt
