// The shader library: hook 'foliage' (the biome kits' material kind 'leaf'; godot/README.md, "The shader library").
// The twin of BIO.foliageHook (core/biome/30-core-foliage.js): the clump's sway in the wind, the card's softened
// lighting normal, the prism gum's two colours by view and sun, and the far cards' thicker cut-out. The cut-out itself is
// ALPHA_SCISSOR_THRESHOLD (never alpha blending: the cards keep their shadows and the depth prepass). Used by
// shaders/foliage.gdshader. Pure functions of their arguments: the caller passes atm_time and atm_wind (atmos.gdshaderinc).
#ifndef K_FOLIAGE
#define K_FOLIAGE

// the sway in world space for a vertex at `local` (the mesh's own position) of an instance at `origin` whose amplitude
// axis has length sc; wg is the vertex's weight (the record's sway: c + dot(w, local)), a its swayA. With no wind the
// sway is exactly the calm breeze's; with wind it grows with the wind's strength and leans downwind, pulsing.
vec3 fol_sway(vec3 local, vec3 origin, float sc, float wg, float t, vec2 wind, float a) {
	float ph = dot(origin, vec3(0.131, 0.073, 0.117));
	float on = step(1e-4, length(wind));
	float wk = mix(1.0, clamp(length(wind), 0.3, 1.45), on);
	vec3 lean = on * vec3(wind.x, 0.0, wind.y) * (0.65 + 0.35 * sin(t * 0.28 + ph * 2.1));
	return wg * sc * (vec3(
		sin(t * 0.52 + ph) + 0.28 * sin(t * 1.15 + ph * 1.7 + local.x * 3.5),
		0.25 * sin(t * 0.82 + ph * 0.6 + local.z * 3.5),
		cos(t * 0.44 + ph * 1.3) + 0.28 * sin(t * 1.32 + ph + local.y * 3.5)) * wk + lean) * a;
}

// a card's lighting normal without the clump's own (aN): its face normal pulled 45% toward up, so a clump reads as a mass
vec3 fol_card_normal(vec3 n_world) {
	vec3 nw = length(n_world) > 1e-5 ? normalize(n_world) : vec3(0.0, 1.0, 0.0);
	return normalize(mix(nw, vec3(0.0, 1.0, 0.0), 0.45));
}

// the prism gum (o.irid): 0 shows the second colour, 1 the first, by the sun on the face, the view's grazing and a slow shimmer
float fol_irid(vec3 n, vec3 v, vec3 sun, vec3 wp, float t) {
	float fr = 1.0 - abs(dot(n, v));
	float sf = dot(n, normalize(sun)) * 0.5 + 0.5;
	float sh = 0.16 * sin(t * 0.8 + dot(wp, vec3(0.045, 0.083, 0.037))) + 0.08 * sin(t * 1.9 + dot(wp, vec3(-0.21, 0.13, 0.17)));
	return smoothstep(0.22, 0.78, sf * 1.15 - fr * 0.80 + 0.30 + sh);
}

// far cards keep more of their cut-out across mip transitions (recovers fine pinnate frond, needle, and feather alpha
// from 20..145 m so palm/fern crowns never thin out before 650 m, while keeping < 20 m close-up cutouts sharp)
float fol_far_alpha(float a, float depth) {
	return a * (1.0 + 0.44 * smoothstep(20.0, 145.0, depth) + 0.76 * clamp((depth - 85.0) / 565.0, 0.0, 1.0));
}

// M5 chlorophyll-saturated leaf transmittance: shifts transmitted sun toward warm yellow-green weighted by leaf pigment
// instead of flat grey vec3(back_light), while preserving seasonal/alien tints in lin_albedo
vec3 fol_transmittance(vec3 lin_albedo, float strength) {
	vec3 pig = clamp(lin_albedo, vec3(0.02), vec3(1.5));
	vec3 chloro = vec3(0.72, 1.18, 0.24) * dot(pig, vec3(0.28, 0.58, 0.14));
	return mix(chloro, pig * vec3(1.12, 1.18, 0.62), 0.45) * (strength * 1.55);
}

// M5 crown and understory self-occlusion from local clump position: interior stem base occludes sky and direct sun
float fol_crown_ao(vec3 local_p) {
	float up = clamp(local_p.y * 0.38 + 0.52, 0.0, 1.0);
	float rad = clamp(length(local_p.xz) * 0.42, 0.0, 1.0);
	return clamp(0.46 + 0.34 * up + 0.24 * rad, 0.46, 1.0);
}

// a whole crown's inner shade (1 lit, toward 1 - b.w deep inside): p the card's point in the mesh's frame, c the crown's
// centre, b (foot y, top y, radius, depth). The outer shell and the top keep the light; low and near the axis darkens most
float fol_crown_shade(vec3 p, vec3 c, vec4 b) {
	float h = clamp((p.y - b.x) / max(b.y - b.x, 1e-3), 0.0, 1.0);
	float r = clamp(length(p.xz - c.xz) / max(b.z, 1e-3), 0.0, 1.0);
	float open = clamp(0.62 * h + 0.78 * r * r, 0.0, 1.0);
	return 1.0 - b.w * (1.0 - smoothstep(0.0, 0.95, open));
}

// M5 close-up midrib and lateral chevron vein relief (< 45 m, view space, derivative-free so alpha-scissor quads never shimmer)
vec3 fol_vein_normal(vec3 view_n, vec2 uv, float depth) {
	float fade = 1.0 - smoothstep(14.0, 45.0, depth);
	if (fade <= 0.001) {
		return view_n;
	}
	float cx = uv.x - 0.5;
	float rib = exp(-abs(cx) * 18.0) * sign(cx) * 0.16;
	float lat = sin((uv.y * 22.0 - abs(cx) * 14.0) * 3.14159265) * 0.065 * (1.0 - smoothstep(0.35, 0.5, abs(cx)));
	vec3 t1 = normalize(cross(view_n, abs(view_n.y) < 0.92 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
	vec3 t2 = cross(view_n, t1);
	return normalize(view_n + (t1 * rib + t2 * lat) * fade);
}
#endif
