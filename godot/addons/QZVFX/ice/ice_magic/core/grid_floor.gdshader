shader_type spatial;
// Showcase floor: a faint placeholder grid (1 m checker, 1 m lines, a stronger line every 10 m), banded
// lighting.

uniform vec3 albedo : source_color = vec3(0.6);
uniform int bands : hint_range(2, 8) = 3;

// 1 on the line, 0 off it, antialiased; `w` = half width in cells
float grid_line(vec2 g, vec2 fw, float w) {
    vec2 d = abs(fract(g - 0.5) - 0.5) / max(fw, vec2(1e-4));
    return 1.0 - clamp(min(d.x, d.y) - w / max(max(fw.x, fw.y), 1e-4), 0.0, 1.0);
}

void fragment() {
    vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
    NORMAL = dot(n, VIEW) < 0.0 ? -n : n;

    vec2 g = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xz;
    vec2 fw = fwidth(g);
    float dfade = smoothstep(0.15, 0.5, max(fw.x, fw.y)); // cells under ~2 px: fade to the average so it does not shimmer
    float checker = mod(floor(g.x) + floor(g.y), 2.0);
    float thin = grid_line(g, fw, 0.03) * (1.0 - dfade);
    float bold = grid_line(g / 10.0, fw / 10.0, 0.012) * (1.0 - smoothstep(0.02, 0.1, max(fw.x, fw.y)));
    float shade = mix(mix(1.0, 0.93, checker), 0.965, dfade);  // faint on purpose: the effects are what should catch the eye
    shade = mix(shade, 0.72, thin * 0.5);
    shade = mix(shade, 0.55, bold * 0.7);
    ALBEDO = albedo * shade;
    ROUGHNESS = 1.0;
    SPECULAR = 0.0;
}

void light() {
    float b = float(bands);
    float d = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
    d = floor(d * b + 0.5) / b;
    DIFFUSE_LIGHT += LIGHT_COLOR * d / PI;
}
