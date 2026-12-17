shader_type spatial;
// Flat-shaded, banded-lighting material for low-poly pixel art.

uniform vec3 albedo : source_color = vec3(0.6);
uniform int bands : hint_range(2, 8) = 3;
uniform float noise_amount : hint_range(0.0, 0.5) = 0.0;
uniform float noise_cell : hint_range(0.1, 4.0) = 0.5;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void fragment() {
    vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
    NORMAL = dot(n, VIEW) < 0.0 ? -n : n;

    vec3 wp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float j = hash21(floor((wp.xz + 0.013) / noise_cell)) - 0.5;
    ALBEDO = albedo * (1.0 + j * noise_amount * 2.0);
    ROUGHNESS = 1.0;
    SPECULAR = 0.0;
}

void light() {
    float b = float(bands);
    float d = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
    d = floor(d * b + 0.5) / b;
    DIFFUSE_LIGHT += LIGHT_COLOR * d / PI;
}
