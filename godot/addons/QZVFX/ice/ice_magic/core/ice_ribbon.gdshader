shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
// A strip (x = side, y = 0..1 along) wound into a helix that runs along -Z.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
instance uniform float t = 1.0;
instance uniform float t_end = 1e9;
uniform float span = 8.0;  // negative = a trail behind (+Z)
instance uniform float stretch = 1.0;
uniform float radius_from = 0.2;
uniform float radius_to = 0.4;
uniform float turns = 2.0;
uniform float spin = 9.0;
uniform float width = 0.12;
uniform float phase = 0.0;
uniform float extend_time = 0.25;
uniform vec3 col_core : source_color = vec3(0.93, 0.99, 1.0);
uniform vec3 col_ice : source_color = vec3(0.42, 0.78, 1.0);

varying float u;
varying float side;

void vertex() {
    u = VERTEX.y;
    side = VERTEX.x;
    float a = u * turns * TAU - t * spin + phase;
    vec3 out_ = vec3(cos(a), sin(a), 0.0);
    float w = width * sin(PI * clamp(u * 0.92 + 0.04, 0.0, 1.0));
    VERTEX = out_ * (mix(radius_from, radius_to, u) + side * w) + vec3(0.0, 0.0, -u * span * stretch);
}

void fragment() {
    float head = clamp(t / max(extend_time, 0.001), 0.0, 1.0);
    float tail = clamp((t - t_end) / 0.25, 0.0, 1.0);
    float shown = step(u, head) * step(tail, u);
    float flow = texture(noise_tex, vec2(u * 2.5 - t * 3.0, side * 0.2 + phase)).r;
    float light = pow(max(1.0 - abs(side), 0.0), 1.5) * smoothstep(0.25, 0.75, flow) * shown;
    ALBEDO = mix(col_ice, col_core, light) * 1.8;
    ALPHA = clamp(light * 1.4, 0.0, 1.0) * (1.0 - tail);
}
