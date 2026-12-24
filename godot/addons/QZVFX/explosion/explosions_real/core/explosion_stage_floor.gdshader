shader_type spatial;

varying vec2 stage_position;

void vertex() {
    stage_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
    vec2 p = stage_position;
    vec2 cell = abs(fract(p * 0.25 + 0.5) - 0.5);
    vec2 aa = max(fwidth(p) * 0.25, vec2(0.001));
    vec2 seam = 1.0 - smoothstep(vec2(0.003), aa + 0.009, cell);
    float r = length(p);
    float step_distance = abs(fract(r * 0.2 + 0.5) - 0.5);
    float circle = (1.0 - smoothstep(0.002, 0.009 + fwidth(r) * 0.18, step_distance))
        * smoothstep(2.0, 4.0, r) * (1.0 - smoothstep(18.0, 26.0, r));
    float aggregate = sin(p.x * 5.1 + sin(p.y * 4.1)) * cos(p.y * 6.3 + p.x * 0.51);
    float chips = sin(p.x * 17.7) * sin(p.y * 16.5 - p.x * 8.1) * (1.0 - smoothstep(13.0, 30.0, -VERTEX.z));
    vec3 floor_color = vec3(0.104, 0.111, 0.121) + aggregate * 0.010 + chips * 0.004;
    floor_color *= 1.0 - max(seam.x, seam.y) * 0.24;
    ALBEDO = mix(floor_color, vec3(0.29, 0.25, 0.19), circle * 0.39);
    ROUGHNESS = 0.69;
}
