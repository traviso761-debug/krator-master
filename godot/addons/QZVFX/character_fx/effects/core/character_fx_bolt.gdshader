shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, world_vertex_coords;
// One electric arc as a ribbon (built by QZCharacterFXArcs): a white-hot core in a soft colored halo, tapering at
// both ends.

uniform vec4 color : source_color = vec4(0.3, 0.55, 1.0, 1.0);
uniform vec4 core_color : source_color = vec4(0.85, 0.93, 1.0, 1.0);
uniform float glow_boost = 3.0;
uniform float halo = 0.5;
instance uniform float flash = 0.0;   // 0..1, set per bolt by the script

void vertex() {
    // UV.y picks the ribbon side; NORMAL is the arc direction.
    vec3 side = cross(NORMAL, CAMERA_POSITION_WORLD - VERTEX);
    VERTEX += side / max(length(side), 0.0001) * (UV.y - 0.5) * UV2.x;
}

void fragment() {
    float v = abs(UV.y * 2.0 - 1.0);   // 0 = center of the bolt, 1 = edge of the ribbon
    float core = 1.0 - smoothstep(0.0, 0.22, v);
    float soft = pow(1.0 - v, 2.0) * halo;
    float taper = smoothstep(0.0, 0.08, UV.x) * (1.0 - smoothstep(0.88, 1.0, UV.x));
    vec3 col = mix(color.rgb, core_color.rgb, core);
    ALBEDO = col * (core * glow_boost + soft) * flash * taper;
}
