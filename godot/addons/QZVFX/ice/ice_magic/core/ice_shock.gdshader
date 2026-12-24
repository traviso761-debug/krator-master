shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// An expanding refractive shell of cold air.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
instance uniform float t = 0.25;
uniform float start = 0.0;
uniform float life = 0.7;
uniform float radius = 4.0;
uniform float squash = 0.55;
uniform vec3 col_core : source_color = vec3(0.93, 0.99, 1.0);
uniform vec3 col_ice : source_color = vec3(0.42, 0.78, 1.0);

varying float k;

void vertex() {
    k = (t - start) / life;
    float grow = 1.0 - pow(1.0 - clamp(k, 0.0, 1.0), 3.0);
    VERTEX *= vec3(1.0, squash, 1.0) * radius * grow;
}

void fragment() {
    float fade = step(0.0, k) * (1.0 - clamp(k, 0.0, 1.0));
    float rim = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.5);
    vec3 behind = textureLod(screen_tex, SCREEN_UV + NORMAL.xy * 0.07 * fade, 0.0).rgb;
    ALBEDO = behind + mix(col_ice, col_core, rim) * rim * fade * 1.6;
    ALPHA = clamp((rim + 0.2) * fade * 1.6, 0.0, 1.0);
}
