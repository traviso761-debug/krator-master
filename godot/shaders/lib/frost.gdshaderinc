// FROST AND SNOW ON PLANTS (the owner, 2026-12-17: the Synty foliage shader's frosting, done on the world's weather):
// leaves and limbs wear snow on their upper sides where it lies: above the region's permanent snowline (atm_snowline, set by
// the region, 99999 where there is none) and wherever the weather has laid it (atm_snow, krator/atmos.gd: the cover the
// falling snow builds and the thaw takes away). The ground's own snow is the ground shader's; this is only the plants'.
// Included by foliage.gdshader, bark.gdshader and realistic_tree.gdshader.

global uniform float atm_snow;
global uniform float atm_snowline;

const vec3 FROST_C = vec3(0.78, 0.82, 0.88);   // linear: a little blue in the shade it lies in

uint frost_hash(ivec2 c) {
	uint h = (uint(c.x) * 2654435761u) ^ (uint(c.y) * 2246822507u);
	h = h ^ (h >> 16u);
	h = h * 3266489909u;
	return h ^ (h >> 13u);
}

// how much snow lies on a surface (0..1): n_w its world normal (facing the viewer), wp its world position
float frost_k(vec3 n_w, vec3 wp) {
	float lie = smoothstep(atm_snowline - 60.0, atm_snowline + 30.0, wp.y);
	float cover = max(lie, clamp(atm_snow, 0.0, 1.0));
	if (cover <= 0.001) {
		return 0.0;
	}
	// it settles on what faces up, in patches a hand wide, so a crown is dusted, not painted
	float up = smoothstep(0.05, 0.65, n_w.y);
	float p = float(frost_hash(ivec2(floor(wp.xz * 6.0) + 65536.0)) & 1023u) / 1023.0;
	return clamp(up * smoothstep(0.0, 0.75, cover * (0.55 + 0.9 * p)), 0.0, 1.0);
}
