shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D turbulence : filter_linear_mipmap, repeat_enable;
uniform vec3 col_core : source_color = vec3(1.0, 0.98, 0.85);
uniform vec3 col_edge : source_color = vec3(1.0, 0.55, 0.15);
uniform float arc_angle = 0.0;
uniform float arc_span : hint_range(0.5, 3.14) = 1.40;
uniform float strength : hint_range(0.0, 1.0) = 0.80;
uniform float growth_share = 0.5;

instance uniform float progress = 0.0;
instance uniform float fade = 0.0;

void fragment() {
    // Convert the ease-out growth tween and the linear fade into a single travel clock.
    float age = (1.0 - sqrt(max(1.0 - progress, 0.0))) * growth_share + fade * (1.0 - growth_share);
    vec2 p = vec2(UV.x, 1.0 - UV.y) * 2.0 - 1.0;
    float radius = length(p);
    vec2 radial = p / max(radius, 0.001);
    vec2 heading = vec2(cos(arc_angle - age * 0.17), sin(arc_angle - age * 0.17));
    float arc = smoothstep(cos(arc_span), cos(arc_span * 0.48), dot(radial, heading));
    float advance = 1.0 - pow(1.0 - clamp(age, 0.0, 1.0), 2.11);
    float front = mix(0.22, 0.95, advance);
    float width = mix(0.030, 0.010, age);
    float wake_length = mix(0.10, 0.19, age);
    float aa = max(fwidth(radius) * 0.65, 0.001);
    if (arc < 0.001 || radius < front - wake_length - 0.024 || radius > front + width + aa + 0.024) {
        discard;
    }
    float noise = texture(turbulence, radial * 0.47 + vec2(arc_angle * 0.37, age * 0.14)).r;
    float behind = front + (noise - 0.50) * mix(0.019, 0.047, age) - radius;
    float crest = 1.0 - smoothstep(width * 0.18, width + aa, abs(behind));
    float wake = smoothstep(0.004, 0.039, behind)
        * (1.0 - smoothstep(0.045, wake_length, behind));
    float gaps = mix(0.36, 1.0, smoothstep(0.24, 0.72, noise));
    float pulse = smoothstep(0.01, 0.13, age) * (1.0 - smoothstep(0.36, 1.0, age));
    float silhouette = 1.0 - smoothstep(0.95, 0.995, radius);

    ALBEDO = mix(col_edge, col_core, crest * (1.0 - age * 0.72)) * (0.82 + crest * 1.18);
    ALPHA = (crest * 0.55 + wake * 0.21) * arc * gaps * pulse * silhouette * strength;
}
