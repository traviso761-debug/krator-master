// Smooth portals, for a QuadMesh of size 2 x 2 that the effect scales to the portal's half sizes times
// `margin` (see QZPortalPart).

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform int style : hint_range(0, 5) = 0;
// Not used by the smooth version (kept so a scene of either style has the same parameters).
uniform float pixel_world = 0.01;
instance uniform float qz_size = 1.0;  // set from the effect's scale
uniform float arms = 3.0;
uniform float twist = 2.5;
// Turns per second of the swirl.
uniform float spin_speed = 0.35;
// Length of the tunnel behind the sheet, in meters.
uniform float depth = 7.0;
// How much larger the quad is than the opening.
uniform float margin = 1.7;
// Tongues of light licking out from the rim (0 = none).
uniform float flame : hint_range(0.0, 2.0) = 1.0;
// Soft flat bands with brush-like borders inside the portal (0 = smooth).
uniform float paint : hint_range(0.0, 1.0) = 0.6;
uniform float bands : hint_range(2.0, 8.0) = 4.0;
// How strongly the scene around the opening is bent toward it (0 = not at all).
uniform float lens : hint_range(0.0, 1.0) = 0.6;
// Brightness of the halo around the rim.
uniform float glow_gain : hint_range(0.0, 3.0) = 1.0;

uniform vec3 col_hot : source_color = vec3(0.95, 0.97, 1.0);
uniform vec3 col_light : source_color = vec3(0.6, 0.85, 1.0);
uniform vec3 col_main : source_color = vec3(0.4, 0.45, 1.0);
uniform vec3 col_edge : source_color = vec3(0.15, 0.1, 0.5);
uniform vec3 col_void : source_color = vec3(0.04, 0.02, 0.15);

instance uniform float progress = 1.0;
instance uniform float fade = 0.0;
instance uniform float flash = 0.0;

varying vec2 hs;  // meters per unit of p (the opening's own space)
varying vec3 cam_l;
varying float szv;
varying vec2 cuv;  // the center of the sheet on the screen
varying float upk;  // 1 for a sheet that stands up, 0 for one that lies on the floor

float nz(vec2 uv) {
    return texture(noise_tex, uv).r;
}

// white noise: a texel of the baked noise texture, picked by an integer cell
float hash(vec2 id) {
    return texelFetch(noise_tex, ivec2(int(mod(id.x, 128.0)), int(mod(id.y, 128.0))), 0).g;
}

// round soft sparkles on a grid: `dens` = share of the cells that hold one, `size` = radius in cell units
float sparkles(vec2 q, float dens, float size) {
    vec2 id = floor(q);
    vec2 f = fract(q) - 0.5;
    float h = hash(id * vec2(1.0, 1.7) + vec2(3.0, 11.0));
    vec2 off = (vec2(hash(id + 17.0), hash(id + 29.0)) - 0.5) * 0.5;
    float on = step(1.0 - dens, h);
    return on * (1.0 - smoothstep(0.0, size, length(f - off)));
}

void vertex() {
    float sx = length(MODEL_MATRIX[0].xyz);
    float sy = length(MODEL_MATRIX[1].xyz);
    hs = vec2(sx, sy) / margin;
    szv = max(length(MODEL_MATRIX[2].xyz), 0.0001);
    upk = abs(normalize(MODEL_MATRIX[1].xyz).y);
    // the camera in the sheet's local space (the quad is [-1, 1] in x and y)
    vec3 d = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
    cam_l = vec3(dot(d, MODEL_MATRIX[0].xyz) / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 1e-6),
            dot(d, MODEL_MATRIX[1].xyz) / max(dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), 1e-6),
            dot(d, MODEL_MATRIX[2].xyz) / max(dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz), 1e-6));
    vec4 cc = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0));
    cuv = cc.xy / max(abs(cc.w), 0.001) * 0.5 + 0.5;
}

// Ray into the tunnel behind the sheet; returns 0 = far end, 1 = side wall, 2 = floor or ceiling.
float tunnel(vec2 P, vec3 D, vec2 hext, vec2 ctr, float dep, bool rnd, out vec3 H) {
    float tz = -dep / D.z;
    float tw = 1e9;
    float kind = 1.0;
    vec2 q = P - ctr;
    if (rnd) {
        // squash y so the ellipse is a circle of radius hext.x: the ray parameter t is the same in both spaces
        float k = hext.x / max(hext.y, 1e-4);
        vec2 q2 = vec2(q.x, q.y * k);
        vec2 d2 = vec2(D.x, D.y * k);
        float a = dot(d2, d2);
        float b = dot(q2, d2);
        float c = dot(q2, q2) - hext.x * hext.x;
        if (a > 1e-6) {
            tw = max((-b + sqrt(max(b * b - a * c, 0.0))) / a, 0.0);
        }
    } else {
        float tx = D.x > 1e-5 ? (hext.x - q.x) / D.x : (D.x < -1e-5 ? (-hext.x - q.x) / D.x : 1e9);
        float ty = D.y > 1e-5 ? (hext.y - q.y) / D.y : (D.y < -1e-5 ? (-hext.y - q.y) / D.y : 1e9);
        tw = max(min(tx, ty), 0.0);
        kind = tx < ty ? 1.0 : 2.0;
    }
    float t = min(tz, tw);
    H = vec3(P + D.xy * t, D.z * t);
    return tz <= tw ? 0.0 : kind;
}

// a glowing line: 1 on the line, falling off smoothly over `w` (distance in the same units)
float line(float d, float w) {
    return exp(-d * d / (w * w));
}

// Two dashed rings turning outside the rim.
float ring_arcs(float d, float a, float t) {
    float chase = 0.55 + 0.9 * pow(0.5 + 0.5 * cos((a - t * 0.08) * 6.28318), 3.0);
    float r1 = line(d - 0.10, 0.011) * smoothstep(0.35, 0.65, 0.5 + 0.5 * sin((a * 5.0 - t * 0.12) * 6.28318));
    float r2 = line(d - 0.19, 0.007) * smoothstep(0.55, 0.8, 0.5 + 0.5 * sin((a * 9.0 + t * 0.2) * 6.28318));
    return (r1 + r2 * 0.8) * chase;
}

void fragment() {
    vec2 uc = (UV - 0.5) * 2.0;  // -1 .. 1 over the quad
    vec2 p = uc * margin;  // the space of the opening: its edge is near 1
    p.y = -p.y;
    float px = (fwidth(p.x) + fwidth(p.y)) * 0.75;  // one screen pixel in p units: edges are antialiased over it
    float r = length(p);
    float ang = atan(p.y, p.x) / 6.28318;
    float pg = clamp(progress, 0.0, 1.0);
    float t = TIME;
    float edge_fade = 1.0 - smoothstep(0.7, 1.0, max(abs(uc.x), abs(uc.y)));  // glow never reaches the quad's border
    bool back = cam_l.z < 0.0;

    // Fade the glow where it meets the floor or a wall.
    float sd = 1.0;
    float zs = texture(depth_tex, SCREEN_UV).r;
    if (zs > 0.00001) {
        vec4 sv = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, zs, 1.0);
        sd = mix(1.0, clamp((-sv.z / sv.w + VERTEX.z) / 0.5, 0.0, 1.0), upk);
    }

    // the view ray of this pixel, in the sheet space measured in meters
    vec2 Pm = p * hs;
    vec3 Cm = vec3(cam_l.x * hs.x * margin, cam_l.y * hs.y * margin, max(abs(cam_l.z) * szv, 0.5));
    vec3 D = normalize(vec3(Pm - Cm.xy, -Cm.z));
    vec3 H = vec3(0.0);

    vec3 c = col_void;
    float cover = 0.0;  // how much of this pixel is the opening of the portal
    float fa = 0.0;  // how much of it is the frame around the opening (a doorway's arch, a mirror's bezel)
    vec3 fc = vec3(0.0);
    float rim = 0.0;  // bright line along the edge
    float halo = 0.0;  // light that spills outside the edge
    float arcs = 0.0;  // energy that circles the rim
    float iris = 0.0;  // the bright ring that sweeps outward while the portal opens
    float dout = 0.0;  // distance outside the outermost edge (negative inside)
    vec3 halo_c = col_main * 1.6;

    if (style == 0 || style == 3) {
        // Vortex (0) and wormhole (3) tunnels.
        float R0 = style == 0 ? 0.88 : 0.9;
        float open = pg * 1.02;
        float d = r - R0;
        dout = d;
        cover = (1.0 - smoothstep(-px, px, d)) * (1.0 - smoothstep(open - 0.04, open, r));
        float dep = style == 0 ? depth : depth * 1.4;
        vec2 hx = vec2(R0 * hs.x, R0 * hs.y);
        float kind = tunnel(Pm, D, hx, vec2(0.0), dep, true, H);
        float w = clamp(-H.z / dep, 0.0, 1.0);
        float a = atan(H.y, H.x) / 6.28318;
        if (style == 0) {
            if (kind < 0.5) {
                float rc = length(H.xy / hx);
                float sw = nz(vec2(a * 2.0 + rc * 0.6 - t * spin_speed * 0.5, rc * 1.5 - t * 0.3));
                c = mix(col_main, col_light, smoothstep(0.35, 0.85, sw));
                c = mix(c, col_hot * 3.0, exp(-rc * rc * 9.0));
                float rays = pow(0.5 + 0.5 * cos((a * 7.0 - t * 0.15 + rc * 0.4) * 6.28318), 4.0);
                c += col_hot * rays * exp(-rc * 2.2) * 1.2;
            } else {
                float warp = nz(vec2(a * 3.0 + t * 0.05, w * 2.0 - t * 0.15)) - 0.5;
                float s = 0.5 + 0.5 * sin((a * arms + w * twist * 2.0 - t * spin_speed + warp * 0.8) * 6.28318);
                c = mix(col_edge, col_main, smoothstep(0.1, 0.9, s));
                c = mix(c, col_light * 1.3, smoothstep(0.8, 1.0, s) * 0.8);
                float s2 = pow(0.5 + 0.5 * sin((a * arms * 2.0 + w * twist * 3.0 - t * spin_speed * 1.7) * 6.28318), 10.0);
                c += col_light * s2 * 0.9 * (1.0 - w * 0.7);  // thin bright arms that turn faster
                c += col_light * smoothstep(0.9, 1.0, 0.5 + 0.5 * sin(w * 40.0 - t * 5.0)) * 0.35 * (1.0 - w);  // light rushing in
                float sl = pow(nz(vec2(a * 36.0, w * 1.4 - t * 1.6)), 5.0);
                c += col_hot * sl * 2.4 * (1.0 - w);  // speed lines along the wall
                c = mix(c, col_void, smoothstep(0.1, 1.0, w) * 0.7);  // the deeper, the darker, until the glowing core
            }
        } else {
            if (kind < 0.5) {
                float rc = length(H.xy / hx);
                c = mix(col_void, col_light * 1.5, exp(-rc * rc * 28.0));
                c += col_hot * 5.0 * exp(-rc * rc * 220.0);  // the pinhole
                c += col_light * 1.3 * exp(-abs(H.y / hx.y) * 40.0) * exp(-abs(H.x / hx.x) * 3.5);  // a flare across it
            } else {
                float rg = smoothstep(0.5, 1.0, 0.5 + 0.5 * sin(w * 75.4 - t * 7.0));
                float sp = smoothstep(0.92, 1.0, 0.5 + 0.5 * sin((a * 8.0 + w * 0.6 - t * 0.25) * 6.28318));
                c = mix(col_edge, col_main, 0.4 + 0.6 * rg);
                c = mix(c, col_light * 1.5, rg * rg);
                c += col_light * sp * 0.5;
                float sl = pow(nz(vec2(a * 30.0, w * 1.1 - t * 2.2)), 6.0);
                c += col_hot * sl * 1.8 * (1.0 - w);
                c = mix(c, col_void, smoothstep(0.0, 1.0, w) * 0.85);
            }
        }
        c += col_light * 1.8 * exp(-max(-d, 0.0) * 14.0);  // the lip: bright just inside the edge
        float flick = 0.8 + 0.4 * nz(vec2(ang * 6.0 + t * 0.2, 0.3));
        rim = line(d, 0.02) * (1.0 - smoothstep(open - 0.04, open, r + 0.02)) * flick;
        halo = exp(-max(d, 0.0) * 7.0) * (1.0 - smoothstep(open - 0.05, open + 0.2, r));
        iris = line(r - open, 0.03) * smoothstep(0.02, 0.12, pg) * (1.0 - smoothstep(0.85, 0.99, pg));
    } else if (style == 1) {
        // Rift: a jagged slit with nebula, stars, curtains and lightning.
        float ay = abs(p.y);
        float jag = (nz(vec2(p.y * 2.5, t * 0.1)) - 0.5) * 0.09 + (nz(vec2(p.y * 9.0, t * 0.25 + 0.4)) - 0.5) * 0.035;
        float hw = 0.3 * max(1.0 - pow(ay, 1.7), 0.0) + jag * max(1.0 - ay, 0.0);
        float d = ay < 1.0 ? abs(p.x) - hw : length(vec2(p.x, ay - 1.0));  // above the tip it is the distance to the tip, so the glow rounds off there
        dout = d;
        // the wipe that opens it reaches well past the tip, so a fully open rift is never cut off at the top
        float open_y = 1.0 - smoothstep(pg * 1.5 - 0.3, pg * 1.5, ay);
        cover = (1.0 - smoothstep(-px, px, d)) * open_y;
        vec2 h3 = Pm + D.xy * (depth * 0.9 / -D.z);
        vec2 h2 = Pm + D.xy * (depth * 0.5 / -D.z);
        vec2 h1 = Pm + D.xy * (depth * 0.22 / -D.z);
        float n1 = nz(h3 * 0.07 + vec2(t * 0.004, 0.0));
        float n2 = nz(h2 * 0.11 + vec2(0.0, t * 0.01) + 0.3);
        c = mix(col_void, col_edge, 0.8 * n1);
        c += col_main * 0.9 * smoothstep(0.5, 0.95, n2) * (0.6 + 0.4 * n1);  // clouds of light
        c += col_edge * 0.8 * smoothstep(0.55, 0.9, nz(h2 * vec2(0.12, 0.05) + vec2(t * 0.03, 0.2)));  // curtains of energy
        c += col_main * 1.8 * sparkles(h3 / 0.22, 0.06, 0.28);
        c += col_light * 2.2 * sparkles(h2 / 0.34 + 7.0, 0.04, 0.26);
        c += col_hot * 3.0 * sparkles(h1 / 0.5 + 13.0, 0.025, 0.24);
        float flick = 0.9 + 0.2 * nz(vec2(p.y * 5.0, 0.7));  // steady: it only changes along the edge, not over time
        rim = line(d, 0.016) * open_y * flick;
        c += col_light * 1.6 * exp(-max(-d, 0.0) * 22.0);  // the inside of the edge glows
        halo = exp(-max(d, 0.0) * 10.0) * open_y * flick;
        halo_c = mix(col_main, col_light, 0.4) * 2.0;
        float bn = (nz(vec2(p.y * 14.0 + t * 2.5, 0.7)) - 0.5) * 0.14;
        float bn2 = (nz(vec2(p.y * 11.0 - t * 2.0, 0.2)) - 0.5) * 0.18;
        float bm = smoothstep(0.55, 0.85, nz(vec2(p.y * 3.0 - t * 1.1, 4.1)));
        float bm2 = smoothstep(0.6, 0.9, nz(vec2(p.y * 2.0 + t * 0.9, 8.3)));
        arcs = (line(d - 0.05 - bn, 0.007) * bm + line(d - 0.1 - bn2, 0.006) * bm2) * open_y;  // crackles
    } else if (style == 2) {
        // Doorway: arched frame, lit hall, drifting dust.
        float aw = 0.6;
        float cy = 0.38;
        float d = p.y > cy ? length(vec2(p.x, p.y - cy)) - aw : abs(p.x) - aw;
        d = max(d, -0.98 - p.y);
        float fw = 0.075;
        dout = d - fw;
        float up = (p.y + 1.0) * 0.5;
        float open_y = 1.0 - smoothstep(pg * 1.5 - 0.12, pg * 1.5, max(up, 0.0));  // reaches past the arch and its halo, so an open door is never cut off at the top
        cover = (1.0 - smoothstep(-px, px, d)) * open_y;
        float bev = smoothstep(0.0, 0.03, d) * (1.0 - smoothstep(0.045, fw, d));
        fc = mix(col_edge * 0.5, col_main * 0.9, bev * 0.65 + nz(p * 3.0 + 0.5) * 0.3);
        fc += col_light * 1.6 * line(d - 0.0375, 0.007);  // the inlay
        fa = smoothstep(-px, px, d) * (1.0 - smoothstep(fw - px, fw + px, d)) * open_y;
        vec2 hx = vec2(aw * hs.x, 0.98 * hs.y);
        float kind = tunnel(Pm, D, hx, vec2(0.0), depth, false, H);
        float w = clamp(-H.z / depth, 0.0, 1.0);
        if (kind < 0.5) {
            vec2 qn = H.xy / hx;
            c = mix(col_light * 1.4, col_hot * 3.0, exp(-dot(qn, qn) * 3.0));
        } else if (kind < 1.5) {
            float pil = smoothstep(0.2, 0.3, fract(-H.z * 0.8));  // pillars along the walls
            c = mix(col_edge, col_main, pil * 0.7) * mix(0.5, 1.6, w);
        } else if (H.y < 0.0) {
            float chk = mod(floor(H.x * 2.5) + floor(-H.z * 2.5), 2.0);
            c = mix(col_edge, col_main, chk * 0.6) * mix(0.4, 1.7, w);
        } else {
            c = col_edge * mix(0.2, 0.9, w);
        }
        // light pours toward the viewer: a soft cone of it and floating dust
        c += col_light * 0.7 * w * w;
        c += col_hot * 1.6 * sparkles(vec2(H.x * 1.6 + t * 0.05, H.y * 1.6 - t * 0.12) + H.z * 0.7, 0.05, 0.2);
        c += col_light * 1.4 * exp(-max(-d, 0.0) * 18.0);
        rim = (line(d, 0.016) + 0.7 * line(d - fw, 0.012)) * open_y;
        halo = exp(-max(dout, 0.0) * 9.0) * open_y;
    } else if (style == 4) {
        // Gate: stone ring whose nine runes light up as it opens.
        float seg = floor((ang + 0.5) * 9.0);
        float sf = fract((ang + 0.5) * 9.0);
        bool lit = seg + 0.5 < pg * 9.5;
        dout = r - 0.98;
        float ring_in = smoothstep(0.78 - px, 0.78 + px, r) * (1.0 - smoothstep(0.98 - px, 0.98 + px, r));
        float bev = smoothstep(0.78, 0.86, r) * (1.0 - smoothstep(0.92, 0.98, r));
        float gap = smoothstep(0.0, 0.05, min(sf, 1.0 - sf));
        float shade = 0.75 + 0.35 * dot(normalize(p + 1e-5), vec2(-0.7, 0.7)) * (bev * 2.0 - 1.0);
        vec3 stone = mix(col_void, col_edge, 0.55 * nz(p * 2.0 + vec2(seg * 0.13, 0.0)) + 0.25 * bev) * shade;
        float groove = line(r - 0.88, 0.035);
        vec3 glow_c = mix(col_light, col_hot, hash(vec2(seg, 3.0))) * 2.2 * (0.8 + 0.3 * sin(t * 2.0 + seg * 2.1));
        c = stone * (0.55 + 0.45 * gap);
        if (lit) {
            c = mix(c, glow_c, groove * gap * 0.9);
            c += col_light * 1.4 * line((sf - 0.5) * 0.11, 0.012) * line(r - 0.88, 0.05);  // a rune mark in the middle of the segment
        }
        cover = ring_in;
        float open_amt = smoothstep(0.6, 1.0, pg);
        float Rin = 0.78 * open_amt;
        float inner = 1.0 - smoothstep(Rin - px, Rin + px, r);
        if (inner > 0.0) {
            float Rm = 0.78;
            vec2 hx = vec2(Rm * hs.x, Rm * hs.y);
            float kind = tunnel(Pm, D, hx, vec2(0.0), min(depth, 1.5), true, H);
            float w = clamp(-H.z / min(depth, 1.5), 0.0, 1.0);
            vec3 ic;
            if (kind < 0.5) {
                float rc = length(H.xy / hx);
                float ph = rc * 5.0 - t * 0.7 + 0.08 * sin(atan(H.y, H.x) * 5.0 + t * 2.0);
                float band = 0.5 + 0.5 * sin(ph * 6.28318);
                ic = mix(col_edge, col_main, band);
                ic = mix(ic, col_light * 1.6, band * band * 0.6);
                ic = mix(ic, col_hot * 3.0, exp(-rc * rc * 40.0));
            } else {
                float sg = floor((atan(H.y, H.x) / 6.28318 + 0.5) * 9.0);
                bool wl = sg + 0.5 < pg * 9.5;
                ic = wl ? col_light * (1.6 - w) : col_edge * (1.0 - 0.5 * w);
            }
            ic += col_light * 1.5 * exp(-max(0.78 - r, 0.0) * 16.0);
            c = mix(c, ic, inner);
            cover = max(cover, inner);
        }
        rim = (line(r - 0.78, 0.014) + line(r - 0.98, 0.012) * 0.6) * pg;
        halo = exp(-max(dout, 0.0) * 9.0) * pg;
        iris = line(r - 0.78 * open_amt, 0.02) * open_amt * (1.0 - open_amt) * 3.0;
    } else {
        // Mirror: bezel around a rippling reflection; frosted glass from behind.
        float R0 = 0.82;
        float bw = 0.085;
        float open = pg * 1.02;
        float d = r - R0;
        dout = d - bw;
        float vis = 1.0 - smoothstep(open - 0.04, open, r);
        cover = (1.0 - smoothstep(-px, px, d)) * vis;
        float bev = smoothstep(0.0, 0.04, d) * (1.0 - smoothstep(0.045, bw, d));
        fc = mix(col_edge * 0.45, col_main * 0.8, bev * 0.65 + nz(p * 3.0) * 0.25);
        fc += col_light * 1.6 * line(d - 0.0425, 0.007);
        float arc = (fract(ang * 12.0 + 0.5) - 0.5) * 6.28318 * R0 / 12.0;
        fc = mix(fc, col_hot * 2.5, 1.0 - smoothstep(0.012, 0.02, length(vec2(arc, d - 0.0425))));  // studs
        fa = smoothstep(-px, px, d) * (1.0 - smoothstep(bw - px, bw + px, d)) * vis;
        vec3 glass = mix(col_edge, col_main, 0.35 + 0.35 * nz(p * 1.5 + t * 0.02)) * 0.5;
        float fres = smoothstep(0.35, 1.0, r / R0);
        if (back) {
            c = glass * 0.7 + col_light * 0.25 * nz(p * 7.0 + t * 0.03) + col_light * 0.9 * fres * fres;
        } else {
            vec2 rip = (vec2(nz(p * 2.2 + vec2(t * 0.04, 0.0)), nz(p * 2.2 + vec2(0.0, 0.5 - t * 0.04))) - 0.5) * 0.03;
            vec2 ruv = vec2(2.0 * cuv.x - SCREEN_UV.x, SCREEN_UV.y) + rip;
            vec3 refl = vec3(textureLod(screen_tex, ruv + vec2(0.004, 0.0) * fres, 0.0).r, textureLod(screen_tex, ruv, 0.0).g, textureLod(screen_tex, ruv - vec2(0.004, 0.0) * fres, 0.0).b);
            float sw = (p.x * 0.7 + p.y * 0.55 - (fract(t * 0.1) * 4.0 - 2.0)) / 0.1;
            c = refl * 0.8 + glass * 0.6 + col_light * 1.2 * fres * fres + col_hot * 2.2 * exp(-sw * sw);
        }
        c += col_light * 1.6 * exp(-max(-d, 0.0) * 14.0);
        rim = (line(dout, 0.014) + 0.6 * line(d, 0.01)) * vis;
        halo = exp(-max(dout, 0.0) * 8.0) * vis;
        iris = line(r - open, 0.03) * smoothstep(0.02, 0.12, pg) * (1.0 - smoothstep(0.85, 0.99, pg));
    }
    if (style == 0 || style == 3 || style == 4 || style == 5) {
        arcs = ring_arcs(dout, ang, t);
    }

    // Painterly bands (not on the mirror).
    if (style != 5 && paint > 0.0) {
        float l = max(dot(c, vec3(0.299, 0.587, 0.114)), 1e-3);
        float lb = l * bands + (nz(p * 3.5 + vec2(0.0, t * 0.02)) - 0.5) * 0.7;
        float lq = max((floor(lb) + smoothstep(0.3, 0.7, fract(lb))) / bands, l * 0.5);
        c = mix(c, c * (lq / l), paint * (1.0 - smoothstep(0.9, 1.6, l)));  // the white-hot core stays smooth
        c *= mix(1.0, 1.0 - 0.22 * p.y, paint * upk);
    }

    // Tongues of light licking out of the rim.
    float fk = flame * (style == 0 || style == 3 ? 1.0 : (style == 1 ? 0.8 : (style == 2 ? 0.45 : 0.0)));
    float a_fl = 0.0;
    vec3 fl_c = vec3(0.0);
    if (fk > 0.0) {
        float reach = 0.26 * fk;
        float tn = nz(vec2(ang * 9.0, dout * 2.2 - t * 0.5)) * 0.65 + nz(vec2(ang * 21.0 + 0.3, dout * 4.0 - t * 0.9 + 0.5)) * 0.35;
        float body = 1.0 - smoothstep(0.0, reach, dout);
        a_fl = smoothstep(0.35, 0.6, tn + body * 0.7 - 0.45) * (1.0 - smoothstep(reach, reach * 1.4, dout));
        float u = clamp(dout / reach, 0.0, 1.0);
        fl_c = mix(col_hot * 1.8, col_light * 1.3, smoothstep(0.0, 0.6, u));
        fl_c = mix(fl_c, col_main * 1.2, smoothstep(0.5, 1.0, u));
    }

    // dissolve: a noise cut-out that eats the portal as `fade` goes 0 -> 1, with a burning edge
    float dnn = nz(p * 1.3 + vec2(0.31, 0.77)) - fade;
    float keep = fade <= 0.0 ? 1.0 : smoothstep(0.0, 0.04, dnn);
    float burn = fade <= 0.0 ? 0.0 : (1.0 - smoothstep(0.0, 0.1, dnn)) * keep;

    // compose: the opening, the frame, the halo spilled behind them, the bright rim and the energy on top
    float a_in = clamp(cover + fa, 0.0, 1.0);
    float a_halo = halo * edge_fade * pg * (1.0 - a_in) * 0.7 * sd;
    float a_rim = clamp(rim, 0.0, 1.0) * edge_fade;
    float a_arc = clamp(arcs, 0.0, 1.0) * edge_fade * pg * sd;
    float a_iris = clamp(iris, 0.0, 1.0) * edge_fade;
    vec3 prem = c * cover + fc * fa + halo_c * glow_gain * a_halo + col_hot * 3.5 * a_rim + col_light * 2.6 * a_arc + col_hot * 3.0 * a_iris;
    float a_fl2 = a_fl * edge_fade * pg * (1.0 - a_in) * sd;
    prem += fl_c * a_fl2;
    prem += col_hot * 3.0 * burn * (a_in + a_rim);
    float A = clamp(a_in + a_halo + a_rim + a_arc * 0.7 + a_iris + a_fl2, 0.0, 1.0);

    // Lens: the scene around the opening bends toward it.
    float la = lens * exp(-max(dout, 0.0) * 6.0) * (1.0 - a_in) * pg * edge_fade * 0.85;
    if (la > 0.002) {
        vec2 dv = cuv - SCREEN_UV;
        float dl = max(length(dv), 1e-4);
        float m = min(dl, 0.05) * la;
        vec2 off = dv / dl * m * 0.35 + vec2(-dv.y, dv.x) / dl * m * 0.12;
        prem += textureLod(screen_tex, SCREEN_UV + off, 0.0).rgb * la * (1.0 - A);
        A = A + la * (1.0 - A);
    }

    vec3 outc = prem / max(A, 0.001);
    outc = mix(outc, col_hot * 3.0, clamp(flash, 0.0, 1.0) * clamp(a_in + a_rim, 0.0, 1.0));
#ifdef PORTAL_MASK
    // depth only, and only on the opening (and its frame): the glow around it stays see-through
    if (a_in * keep < 0.5) {
        discard;
    }
    // a few centimeters back along the view ray, so what sits right on the plane still shows
    vec3 behind = VERTEX * (1.0 + 0.15 / max(length(VERTEX), 0.001));
    vec4 clip = PROJECTION_MATRIX * vec4(behind, 1.0);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    DEPTH = clip.z / clip.w * 0.5 + 0.5;
#else
    DEPTH = clip.z / clip.w;
#endif
    ALBEDO = vec3(0.0);  // added to the screen: changes nothing
    ALPHA = 1.0;
#else
    ALBEDO = outc;
    ALPHA = A * keep;
#endif
}
