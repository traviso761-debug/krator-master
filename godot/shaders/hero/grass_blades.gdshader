// Blades of the rim's grass. A clump is one instance; where it stands, how tall it grows and what kind it is come from the
// baked maps in the vertex stage, so a handful of tiles moved round the camera covers the whole land.
// VERTEX: the blade's midline (y 0..1 up it); NORMAL: the way across the blade; UV: half width (signed, metres), place up the
// blade; UV2: the blade's foot; COLOR: the blade's own number, 1 on a seed head, how far it may lean, how deep in the clump it stands.
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, specular_disabled;

#include "ground_light.gdshaderinc"
#include "ground_maps.gdshaderinc"
#include "ground_sward.gdshaderinc"

uniform vec3 eye_pos;
uniform float px_angle = 0.0013;                 // radians a pixel covers at the middle of the frame
uniform vec2 wind = vec2(0.80, -0.35);           // the way it blows, metres a second in the noise
uniform float gust = 0.55;
instance uniform vec4 reach = vec4(-2.0, -1.0, 10.0, 14.0);    // grows in over x..y metres from the eye, out over z..w
instance uniform float level = 0.0;

varying vec3 v_w;
varying vec3 v_n;
varying vec3 v_c;
varying vec3 v_k;        // place up the blade, height above the ground in metres, seed head

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec2 r = o.xz;
	vec2 h = hl_hash2(ivec2(floor(r * 64.0)));
	float d = distance(r, eye_pos.xz) * (0.92 + 0.16 * h.x);
	float seen = smoothstep(reach.x, reach.y, d) * (1.0 - smoothstep(reach.z, reach.w, d));
	float k = hg_core(r);
	float g = hg_cover(r, k, 2.0), lip = hg_cover(r, k, 7.0);
	float patchy = hl_vnoise(r * 0.9) * 0.6 + hl_vnoise(r * 2.7 + 3.0) * 0.4;
	float grow = smoothstep(0.03, 0.10, g - 0.10 * (h.y - 0.35)) * step(0.505, lip) * seen;
	if (grow < 0.02) {
		VERTEX = vec3(0.0); NORMAL = vec3(0.0, 1.0, 0.0);
		v_w = vec3(0.0); v_n = vec3(0.0, 1.0, 0.0); v_c = vec3(0.0); v_k = vec3(0.0);
	} else {
		float dry = hg_cover(r, k, 3.0);
		vec4 dr = gr_drift(r, dry);
		float tall = (0.045 + 0.66 * pow(g, 1.35)) * (0.55 + 0.75 * patchy) * (0.78 + 0.44 * h.x) * mix(1.0, 0.80, dr.y);
		tall *= mix(0.35, 1.0, grow);
		float head = COLOR.g;
		// only tall, dry grass sets seed; elsewhere the stalk folds away into the clump
		float seed = smoothstep(0.42, 0.70, dr.x) * smoothstep(0.10, 0.24, tall);
		mat3 m = mat3(MODEL_MATRIX);
		vec3 v = m * VERTEX, s = m * NORMAL;
		float t = UV.y;
		// a short blade stands nearly straight, a tall one arches
		vec3 ft = m * vec3(UV2.x, 0.0, UV2.y);
		float arch = clamp(tall * 2.4, 0.12, 1.15);
		vec3 p = vec3(ft.x + (v.x - ft.x) * arch, VERTEX.y * tall, ft.z + (v.z - ft.z) * arch);
		if (head > 0.5) p *= vec3(1.0, seed, 1.0);
		// wind: a gust front walks over the field, and every blade shivers a little on its own
		vec2 wp = r * 0.045 - wind * TIME * 0.115;
		float gu = hl_vnoise(wp) * 0.65 + hl_vnoise(wp * 2.9 + 4.0) * 0.35;
		float sway = (0.10 + gust * gu * gu) * (0.75 + 0.5 * COLOR.b) + 0.05 * sin(TIME * (2.3 + 2.0 * COLOR.r) + COLOR.r * 40.0 + r.x * 0.7);
		float lean = sway * t * t * tall;
		p.xz += normalize(wind) * lean;
		p.y -= 0.42 * lean * sway * t;
		vec3 wpos = vec3(r.x, hg_height(r), r.y) + p;
		// follow the slope under the clump's own width
		float dist = distance(wpos, eye_pos);
		float hw = abs(UV.x), least = dist * px_angle * 0.36;
		wpos += s * sign(UV.x) * max(hw, least * step(1e-5, hw));
		v_w = wpos;
		vec3 up = vec3(0.0, 1.0, 0.0);
		vec3 along = normalize(vec3((v.x - ft.x) * arch * 2.0, tall, (v.z - ft.z) * arch * 2.0) + vec3(wind.x, 0.0, wind.y) * sway);
		vec3 bn = normalize(cross(along, s));
		bn *= sign(dot(bn, eye_pos - wpos) + 1e-4);
		v_n = normalize(mix(bn, up, clamp(0.45 + 0.30 * level + 0.012 * dist, 0.0, 0.92)));
		v_k = vec3(t, p.y, head);
		vec3 c = gr_colour(dr);
		c *= 0.74 + 0.52 * COLOR.r;
		c = mix(c, gr_straw * 1.05, smoothstep(0.55, 1.0, t) * 0.30 * dr.x);
		c = mix(c, c * vec3(1.12, 1.14, 1.0), smoothstep(0.4, 1.0, t));
		c = mix(c, gr_seed * (0.85 + 0.3 * COLOR.r), head);
		// deep in the clump and low on the blade the light hardly comes
		float open = mix(0.26, 1.0, smoothstep(0.0, 0.72, t + 0.10)) * mix(1.0, 0.72, COLOR.a * (1.0 - t));
		c *= mix(1.0, 0.90 + 0.30 * gu, t);
		v_c = c * open;
		VERTEX = (VIEW_MATRIX * vec4(wpos, 1.0)).xyz;
		NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
	}
}

void fragment() {
	vec3 n = normalize(v_n);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = v_c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
	float low = smoothstep(0.0, 0.8, v_k.x);
	IRRADIANCE = vec4(hl_shade(n, mix(0.40, 1.0, low), 0.22 * (1.0 - 0.5 * low)) , 1.0);
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float d = clamp(nl * 0.80 + 0.20, 0.0, 1.0);
	// a dry blade is a thin window: it glows with the sun behind it
	float b = max(dot(-VIEW, LIGHT), 0.0);
	float thru = 0.28 * clamp(-nl * 0.8 + 0.3, 0.0, 1.0) + 0.75 * b * b * b * b * b;
	vec3 t = vec3(1.0, 0.92, 0.70);
	DIFFUSE_LIGHT += (vec3(d) + t * thru) * ATTENUATION * LIGHT_COLOR / PI;
}
