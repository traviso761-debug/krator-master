shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// A cylinder bent into a swirling funnel of wind and snow.

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
instance uniform float t = 1.0;
instance uniform float t_end = 1e9;
uniform float height = 4.0;
uniform float radius_low = 0.4;
uniform float radius_high = 2.0;
uniform float swirl = 0.9;
uniform vec3 col_core : source_color = vec3(0.93, 0.99, 1.0);
uniform vec3 col_ice : source_color = vec3(0.42, 0.78, 1.0);

varying float h;

void vertex() {
    h = VERTEX.y + 0.5;
    float a = atan(VERTEX.z, VERTEX.x);
    float r = mix(radius_low, radius_high, pow(h, 1.6)) * (1.0 + 0.09 * sin(a * 3.0 - t * 9.0 + h * 14.0));
    vec2 sway = vec2(sin(t * 2.1 + h * 3.0), cos(t * 1.7 + h * 2.5)) * h * 0.3;
    VERTEX = vec3(cos(a) * r + sway.x, h * height, sin(a) * r + sway.y);
}

void fragment() {
    vec2 uv = vec2(UV.x * 2.0 + t * swirl - h * 1.4, h * 1.6 - t * 0.35);
    float wide = texture(noise_tex, uv * vec2(1.0, 0.8)).r;
    float fine = texture(noise_tex, uv * vec2(3.0, 2.0) + t * 0.2).r;
    float streak = smoothstep(0.45, 0.8, wide * 0.7 + fine * 0.45);
    float live = clamp(t / 0.7, 0.0, 1.0) * clamp(1.0 - (t - t_end) / 0.7, 0.0, 1.0);
    ALBEDO = mix(col_ice, col_core, streak);
    ALPHA = streak * smoothstep(0.0, 0.12, h) * (1.0 - smoothstep(0.65, 1.0, h)) * live * 0.55;
}
