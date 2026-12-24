// The life of a particle that is built into the model: it waits for its turn, picks a spot, appears where that
// spot was at that moment (read from the notes of the bones' recent places) and then moves on its own, the way
// a ParticleProcessMaterial would move it. QZCharacterFXBody sets all of these.

uniform sampler2D body_random : filter_nearest;
uniform sampler2D body_notes : filter_nearest;  // one row per note, three texels (a 3 x 4 matrix) per bone
uniform float body_tick = 0.0333333;  // seconds between two notes
uniform float body_newest = -1.0;  // the number of the latest note
uniform float body_clock = 0.0;  // seconds since the effect started
uniform float body_until = 1.0e9;  // no new particle starts after this
uniform float body_ratio = 1.0;  // share of the particles that run
uniform float body_count = 16.0;
uniform float body_life = 1.0;
uniform float body_life_random = 0.0;
uniform float body_delay = 0.0;
uniform float body_explosive = 0.0;
uniform bool body_once = false;
uniform bool body_outward = false;  // the direction is measured from the surface's normal
uniform vec3 body_direction = vec3(0.0, 1.0, 0.0);
uniform float body_spread = 0.0;  // radians
uniform vec2 body_speed = vec2(0.0);
uniform vec3 body_gravity = vec3(0.0);
uniform vec2 body_damping = vec2(0.0);
uniform vec2 body_scale = vec2(1.0);
uniform vec2 body_size = vec2(0.1);  // the quad, in meters
uniform float body_unit = 1.0;  // the effect's scale
uniform sampler2D body_curve : hint_default_white, filter_linear, repeat_disable;  // scale over the life
uniform sampler2D body_ramp : hint_default_white, source_color, filter_linear, repeat_disable;  // color over the life

float body_rnd(float a, float b) {
    return texelFetch(body_random, ivec2(int(mod(a, 128.0)), int(mod(b, 128.0))), 0).g;
}

// a point (w = 1) or a direction (w = 0) of the bone in column `bone`, as it was at note `k`
vec3 body_noted(float k, vec3 at, float w, int bone) {
    int row = int(mod(k, 64.0));
    vec4 p = vec4(at, w);
    return vec3(dot(texelFetch(body_notes, ivec2(bone * 3, row), 0), p), dot(texelFetch(body_notes, ivec2(bone * 3 + 1, row), 0), p),
            dot(texelFetch(body_notes, ivec2(bone * 3 + 2, row), 0), p));
}

void vertex() {
    float slot = CUSTOM0.x;
    float first = body_delay + slot / body_count * body_life * (1.0 - body_explosive);
    float cycle = floor((body_clock - first) / body_life);
    if (body_once) {
        cycle = min(cycle, 0.0);
    }
    float born = first + max(cycle, 0.0) * body_life;
    float lives = body_life * (1.0 - body_life_random * body_rnd(slot + 7.0, cycle));
    float age = body_clock - born;
    float k = born / body_tick;
    float k0 = floor(k);
    float spot = min(floor(body_rnd(slot + 3.0, cycle + 31.0) * 8.0), 7.0);
    // it shows once the note after its birth is there: from then on its starting place never changes
    bool on = cycle >= 0.0 && born <= body_until && age >= 0.0 && age < lives && slot < body_count * body_ratio && abs(CUSTOM0.y - spot) < 0.5
            && k0 + 1.0 <= body_newest;
    life = clamp(age / lives, 0.0, 1.0);
    seed = body_rnd(slot + 61.0, cycle + CUSTOM0.y * 17.0);
    tint = textureLod(body_ramp, vec2(life, 0.5), 0.0);

    int bone = int(CUSTOM0.z + 0.5);
    vec3 start = mix(body_noted(k0, VERTEX, 1.0, bone), body_noted(k0 + 1.0, VERTEX, 1.0, bone), fract(k));

    // a random direction inside the cone around body_direction
    vec3 axis = normalize(body_direction);
    float c = mix(1.0, cos(body_spread), body_rnd(slot + 11.0, cycle));
    float s = sqrt(max(1.0 - c * c, 0.0));
    float turn = body_rnd(slot + 23.0, cycle) * 6.28318;
    vec3 side = normalize(cross(abs(axis.y) < 0.99 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0), axis));
    vec3 way = axis * c + (side * cos(turn) + cross(axis, side) * sin(turn)) * s;
    if (body_outward) {
        vec3 n = normalize(body_noted(k0, CUSTOM1.xyz, 0.0, bone));
        vec3 t = normalize(cross(abs(n.z) < 0.999 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0), n));
        way = t * way.x + normalize(cross(t, n)) * way.y + n * way.z;
    }

    vec3 velocity = way * mix(body_speed.x, body_speed.y, body_rnd(slot + 41.0, cycle)) * body_unit;
    float damping = mix(body_damping.x, body_damping.y, body_rnd(slot + 47.0, cycle));
    float step_time = max(age, 0.0) / 8.0;
    vec3 moved = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        velocity += body_gravity * step_time;
        float fast = length(velocity);
        velocity *= max(fast - damping * step_time, 0.0) / max(fast, 0.00001);
        moved += velocity * step_time;
    }

    float grown = mix(body_scale.x, body_scale.y, body_rnd(slot + 53.0, cycle)) * textureLod(body_curve, vec2(life, 0.5), 0.0).r;
    vec3 world = start + moved;
#ifdef BODY_SOLID
    world += chunk_shape(CUSTOM2.xyz, life, seed) * grown;
    vec3 view = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
#else
    vec3 view = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
    view.xy += CUSTOM2.xy * body_size * grown;
#endif
#ifdef BODY_ALIGNED
    vec3 along = (VIEW_MATRIX * vec4(velocity / max(length(velocity), 0.00001), 0.0)).xyz;
    facing = length(along.xy);
    dir = facing > 0.001 ? along.xy / facing : vec2(0.0, 1.0);
#endif
    VERTEX = on ? view : vec3(0.0);  // a particle that is not alive has no area
    NORMAL = vec3(0.0, 0.0, 1.0);
}
