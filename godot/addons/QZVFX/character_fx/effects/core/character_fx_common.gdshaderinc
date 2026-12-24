// Shared by the skins that are drawn on a model.

// R = soft noise, G = cells, B = cell borders, A = fine detail.
uniform sampler2D surface_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float flash = 0.0;
// World height of the model's lowest point and the model's height (set by the controller every frame).
uniform float base_y = 0.0;
uniform float height = 1.8;
// Meters per unit of the mesh (set by the controller).
uniform float unit_scale = 1.0;
uniform float pattern_scale = 1.0;

uniform vec3 col_core : source_color = vec3(1.0);
uniform vec3 col_yellow : source_color = vec3(0.7, 0.9, 1.0);
uniform vec3 col_orange : source_color = vec3(0.3, 0.65, 1.0);
uniform vec3 col_red : source_color = vec3(0.15, 0.35, 0.75);
uniform vec3 col_deep : source_color = vec3(0.05, 0.1, 0.3);

varying vec3 rest_pos;  // meters, glued to the skin
varying vec3 rest_nrm;
varying vec3 world_pos;

#define BODY_VARYINGS rest_pos = CUSTOM0.xyz * unit_scale * pattern_scale; rest_nrm = CUSTOM1.xyz; world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
// Draws a hair closer to the camera than the model it lies on, without moving on screen.
#define LIE_ON_TOP vec4 vp = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); if (PROJECTION_MATRIX[3][3] == 0.0) { vp.xyz *= 0.9988; } else { vp.z += 0.003; } POSITION = PROJECTION_MATRIX * vp;

// seamless noise wrapped around the model from three sides
vec4 tri(sampler2D t, vec3 p, vec3 n) {
    vec3 w = pow(abs(n), vec3(4.0));
    w /= max(w.x + w.y + w.z, 0.001);
    return texture(t, p.zy) * w.x + texture(t, p.xz + 0.37) * w.y + texture(t, p.xy + 0.71) * w.z;
}

// tilts a normal along the slope of a height value (screen space derivatives)
vec3 bump(vec3 n, vec3 view_pos, float h, float k) {
    vec3 dx = dFdx(view_pos);
    vec3 dy = dFdy(view_pos);
    vec3 r1 = cross(dy, n);
    vec3 r2 = cross(n, dx);
    float det = dot(dx, r1);
    vec3 grad = sign(det) * (dFdx(h) * r1 + dFdy(h) * r2);
    return normalize(abs(det) * n - grad * k);
}

// the effect creeps up from the feet: x = covered (0..1), y = the bright line at its growing edge
vec2 creep(float h, float noise, float progress) {
    float front = progress * 1.7 - 0.35;
    float edge = h + (noise - 0.5) * 0.55;
    float cover = 1.0 - smoothstep(front - 0.04, front + 0.04, edge);
    float line = cover * smoothstep(front - 0.16, front, edge) * (1.0 - step(0.999, progress));
    return vec2(cover, line);
}
