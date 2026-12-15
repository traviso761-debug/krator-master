// The ground-crack pattern, shared by ground_crack.gdshader (the spreading decal) and ground_crack_overlay.gdshader
// (cracked ground laid over a terrain in world metres).
// Adapted from "Ground Crack Decal for Godot 4", MIT License. Copyright (c) 2026 gennai (https://gennai.itch.io)
// https://godotshaders.com/shader/ground-crack-shader-spreading-decal/ (see godot/krator/fx/README.md and LICENSES.md)
//
// Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
// documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
// rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit
// persons to whom the Software is furnished to do so, subject to the following conditions: the above copyright notice
// and this permission notice shall be included in all copies or substantial portions of the Software.
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED.

float kfx_crack_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec2 kfx_crack_hash2(vec2 p) {
	return vec2(kfx_crack_hash(p), kfx_crack_hash(p + 37.7));
}

float kfx_crack_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(kfx_crack_hash(i), kfx_crack_hash(i + vec2(1.0, 0.0)), f.x),
			mix(kfx_crack_hash(i + vec2(0.0, 1.0)), kfx_crack_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Distance to the nearest border between two Voronoi cells (0 on a crack).
float kfx_crack_cells(vec2 p, float seed) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = kfx_crack_hash2(i + g + seed);
			float d = length(g + o - f);
			if (d < d1) {
				d2 = d1;
				d1 = d;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return d2 - d1;
}
