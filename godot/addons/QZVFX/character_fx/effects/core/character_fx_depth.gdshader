shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_back;
// Writes only depth, before the see-through ghost is drawn: that way only the ghost's front surface shows, not
// its insides.

uniform float amount = 1.0;

void fragment() {
    ALBEDO = vec3(0.0);
    ALPHA = 0.0;
}
