// THE NET OF LIGHT that small swells gather out of one strong light, on whatever lies behind them (cd_caustic, cd_keelnet). The shader that takes it in says `bent` and `soft`.
// The water is ten small swells. Each bit of light leaves where they send it, and it is bright where many arrive at one place: there the map from the water to the wall
// is folded (its determinant goes through nought). x, y: which way a swell runs and how short it is; z: how much it bends
const vec3 SWELL[10] = { vec3(1.00, 0.00, 1.00), vec3(-0.31, 1.12, 0.94), vec3(0.83, -0.92, 0.80), vec3(-1.37, -0.55, 0.74), vec3(0.42, 1.71, 0.62),
	vec3(1.93, 0.71, 0.55), vec3(-1.66, 1.49, 0.47), vec3(0.66, -2.45, 0.42), vec3(2.60, -1.12, 0.36), vec3(-2.37, -2.06, 0.30) };
float web(vec2 p, float t, float px) {
	vec2 q = p;
	vec3 h = vec3(0.0);                   // how the water is curved: along x, across, along y
	for (int k = 0; k < 3; k++) {
		vec2 g = vec2(0.0);
		h = vec3(0.0);
		for (int j = 0; j < 10; j++) {
			vec3 w = SWELL[j];
			float k2 = dot(w.xy, w.xy);
			float ph = dot(w.xy, q) + t * sqrt(sqrt(k2)) * 1.3 + float(j) * 2.399;
			float s = sin(ph) * w.z / k2, c = cos(ph) * w.z / k2;
			g += w.xy * c;
			h -= vec3(w.x * w.x, w.x * w.y, w.y * w.y) * s;
		}
		if (k < 2) { q = p - bent * g; }      // (whence it came)
	}
	float det = (1.0 + bent * h.x) * (1.0 + bent * h.z) - bent * bent * h.y * h.y;
	float v = max(1.0 / (abs(det) + soft + px * 0.6) - 0.55, 0.0) * 0.10;
	return v / (1.0 + v * 0.55);
}
