shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// OILED PAPER WITH A LAMP BEHIND IT: a lantern's skin, a window's pane, the riser of a stair. UV in metres. `spot`: where the flame stands behind
// it (UV, and how far its light is felt), so that a lantern is bright low down and dull at its rim; `ribs`: a hoop every so many metres; `sign`: a
// sign inked on it. `feet`: whoever stands on the stair stands between the lamp and the paper (x along it, y how strong, z how wide).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ink : filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;
uniform vec4 ink_at = vec4(0.0);        // the piece of the ink sheet: u0, v0, u1, v1
uniform vec4 ink_to = vec4(0.0, 0.0, 1.0, 1.0);      // where it goes, in UV
uniform vec3 glow = vec3(1.0, 0.24, 0.10);
uniform float energy = 1.6;
uniform vec3 skin = vec3(0.45, 0.06, 0.03);
uniform float tile = 0.7;
uniform float ribs = 0.0;
uniform vec3 spot = vec3(0.0, 0.0, 0.0);
uniform float low = 0.35;
uniform float flick = 1.0;
uniform vec2 day = vec2(0.0, 1.0);      // x: by how much it dims when the sun is up (the host says how high it is); y: the present light of day, 0..1
uniform float lattice = 0.0;            // battens across it, one every so many metres
uniform vec3 feet = vec3(0.0);
instance uniform float dim = 1.0;
varying flat float own;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	own = w.x * 3.1 + w.z * 2.3 + float(INSTANCE_ID) * 1.7;
}

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.3333));
	float k = 1.0;
	if (spot.z > 0.0) {
		vec2 d = (UV - spot.xy) / spot.z;
		k = mix(low, 1.0, exp(-dot(d, d)));
	}
	if (ribs > 0.0) {
		float w = fwidth(UV.y) + 1e-5;
		float r = abs(fract(UV.y / ribs + 0.5) - 0.5) * ribs;
		k *= 1.0 - 0.55 * (1.0 - smoothstep(0.0022, 0.0022 + max(w, 0.002), r)) * clamp(0.02 / w, 0.0, 1.0);
	}
	if (lattice > 0.0) {
		vec2 w = fwidth(UV) + 1e-5;
		vec2 r = abs(fract(UV / lattice + 0.5) - 0.5) * lattice;
		vec2 b = 1.0 - smoothstep(vec2(0.007), vec2(0.007) + w, r);
		k *= 1.0 - 0.9 * max(b.x, b.y);
	}
	if (ink_at.z > ink_at.x) {
		vec2 q = (UV - ink_to.xy) / (ink_to.zw - ink_to.xy);
		if (q.x > 0.0 && q.x < 1.0 && q.y > 0.0 && q.y < 1.0) {
			k *= 1.0 - 0.93 * texture(ink, mix(ink_at.xy, ink_at.zw, q)).r;
		}
	}
	if (feet.y > 0.0) {
		float x = (UV.x - feet.x) / max(feet.z, 0.01);
		k *= 1.0 - 0.85 * feet.y * smoothstep(1.0, 0.75, abs(x));
	}
	float fl = 1.0 + flick * (0.05 * sin(TIME * 8.3 + own) + 0.05 * sin(TIME * 4.7 + own * 1.3));
	float fr = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 0.6);
	ALBEDO = skin * (0.5 + 0.9 * l);
	EMISSION = glow * energy * dim * k * fl * mix(0.55, 1.15, l) * mix(0.6, 1.0, fr) * mix(1.0, day.y, day.x);
	ROUGHNESS = 0.7;
	SPECULAR = 0.3;
	BACKLIGHT = skin * 0.5;
}
