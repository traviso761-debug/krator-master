// THE GROUND'S SLOW FIELDS (2026-12-17): the value noise and the fields es_ground.gdshader works out per pixel from the
// ground's place alone (v_w.xz, or v_w.xz + noise_off), one function each, shared by the ground's shader and the control
// map's bake (es_ground_ctl_bake.gdshader, krator/kground_ctl.gd), so a field changed here changes in both. The bake writes
// each field at a 1 m texel round the eye; the ground reads it there in place of the noise (CTL_* below: which field sits in
// which tile and channel). The idea is Terrain3D's control map (MIT, (c) 2023-2026 Cory Petkovsek, Roope Palmroos and
// contributors; THIRD_PARTY_NOTICES.md); no code of it is here.

// hsh's finish on a lattice product (es_ground.gdshader hsh: the same bits)
float hsh_fin(uint h) {
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777215.0;
}
// (GPU, 2026-12-15, godot/krator/GROUND-SHADER-PERF.md: the value noise was a quarter of the ground's time) the four corners'
// products from one each way: int(i + 1) * k is int(i) * k + k in the wrapping arithmetic, so every corner is hsh's to the bit
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * (3.0 - 2.0 * f);
	uint x0 = uint(int(i.x) * 73856093);
	uint x1 = x0 + 73856093u;
	uint z0 = uint(int(i.y) * 19349663);
	uint z1 = z0 + 19349663u;
	float a = hsh_fin(x0 ^ z0);
	float b = hsh_fin(x1 ^ z0);
	float c = hsh_fin(x0 ^ z1);
	float d = hsh_fin(x1 ^ z1);
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// tile 0: the macro field, the desert's two (its pavement and drift; its ruddy patches) and the lithology's
float gf_macro(vec2 w, float ms) { return vn(w * ms) * 0.6 + vn(w * ms * 3.7) * 0.4; }
float gf_m2(vec2 w) { return vn(w * 0.0011 + vec2(17.0, 5.0)) * 0.6 + vn(w * 0.0062 + vec2(3.0, 41.0)) * 0.4; }
float gf_ruddy(vec2 w) { return vn(w * 0.0021 + vec2(31.0, 9.0)); }
float gf_lit(vec2 w) { return vn(w * 0.00045 + vec2(41.0, 17.0)); }
// tile 1: the puna's gold and straw, its olive, its soil, the tussocks' mottle
float gf_pg(vec2 w) { return vn(w * 0.008 + vec2(7.0, 2.0)) * 0.6 + vn(w * 0.05 + vec2(1.0, 8.0)) * 0.4; }
float gf_olive(vec2 w) { return vn(w * 0.0021 + vec2(11.0, 4.0)); }
float gf_soil(vec2 w) { return vn(w * 0.0035 + vec2(19.0, 23.0)); }
float gf_mott(vec2 w) { return vn(w * 0.017 + vec2(2.0, 13.0)) * 0.6 + vn(w * 0.07 + vec2(9.0, 1.0)) * 0.4; }
// tile 2: the meadow's patches and flowers, the snow's line and patches
float gf_mv(vec2 w) { return vn(w * 0.004 + vec2(41.0, 17.0)) * 0.6 + vn(w * 0.019 + vec2(3.0, 57.0)) * 0.4; }
float gf_fl(vec2 w) { return vn(w * 0.011 + vec2(13.0, 71.0)); }
float gf_sn(vec2 w) { return vn(w * 0.004 + vec2(3.0, 9.0)) + 0.5 * vn(w * 0.019 + vec2(13.0, 5.0)); }
float gf_spatch(vec2 w) { return vn(w * 0.0062 + vec2(29.0, 3.0)) * 0.65 + vn(w * 0.025 + vec2(5.0, 31.0)) * 0.35; }
// tile 3: the verdure's patches, the terraces' waver, the snow's tone
float gf_verd(vec2 w) { return vn(w * 0.021 + vec2(5.0, 61.0)) * 0.55 + vn(w * 0.11 + vec2(23.0, 7.0)) * 0.45; }
float gf_terr(vec2 w) { return vn(w * 0.02 + vec2(7.0, 3.0)); }
float gf_scol(vec2 w) { return vn(w * 0.05); }
// tiles 4 to 6: the relief's octaves (160, 60, 24 m) at q = v_w.xz + noise_off: its height's slope per wavelength scaled by the
// octave's amplitude (x, y) and its cavity (z: 1 - the ridge)
vec3 gf_relief(vec2 q, int oc) {
	float wl = oc == 0 ? 160.0 : (oc == 1 ? 60.0 : 24.0);   // 24 m: the rills a walker crosses
	vec2 p = q / wl + vec2(41.0, 3.0) * float(oc + 1);
	float e = 0.07;
	float r0 = 1.0 - abs(vn(p) * 2.0 - 1.0);
	float rx = 1.0 - abs(vn(p + vec2(e, 0.0)) * 2.0 - 1.0);
	float rz = 1.0 - abs(vn(p + vec2(0.0, e)) * 2.0 - 1.0);
	float amp = oc == 0 ? 1.6 : (oc == 1 ? 0.9 : 0.5);
	return vec3(vec2(rx - r0, rz - r0) / e * amp, 1.0 - r0);
}
float gf_relief_wl(int oc) { return oc == 0 ? 160.0 : (oc == 1 ? 60.0 : 24.0); }

// the control map's tiles, side by side in one texture
const float CTL_TILES = 7.0;
