/* ======================================================================
   Krator Fauna: the kit core (kits/fauna/fauna-core.js)

   ONE kit for every animal of Krator (biomes/README.md, "a fauna kit": the owner's call, 2026-10), the way furniture
   is one catalog. An animal is an ANIMAL({...}) entry: data first (tags by biome and climate, harvest and edibility,
   the life layer's numbers), then a build(A) that draws it as PARTS a host can move (body, head, tail, legs), each
   with its own pivot. fauna_bundle.py wraps this file, the species files (krator-fauna-<group>.js) and
   krator-fauna-runtime.js in ONE closure exposing only `KratorFauna`; nothing here meets a host's globals.
   It needs only a global THREE (r128).

   The entry:
     ANIMAL({
       key, name, group,                    group: the species file's group (livestock, mounts ...)
       tags: { biomes:[...], koppen:[...], aridity:[...], climate:[...], riparian:'non'|'riparian'|'both', abyssal:false,
               domestic:true|false, herdedBy:[cultures],
               diet:'herbivore'|'carnivore'|'omnivore', feeding:'grazer'|'browser'|'mixed'|'predator'|'scavenger'|'insectivore'|...,
               activity:'diurnal'|'nocturnal'|'crepuscular'|'cathemeral',
               temperament:'skittish'|'wary'|'docile'|'defensive'|'aggressive' },   (README: tag by biome, harvest, edibility)
       traits: { edible, milkable, tameable, rideable, draught, eggs },   booleans: what a people can do with it (eggs: edible eggs)
       yields: { meat, milk, eggs, hide, hair, wool, feathers, ivory, horn },   amounts per adult, the unit in the key's rule
               (FAUNA_YIELDS): meat kg dressed; milk L a day in milk; eggs a year; hide count a year (the animal's own: 1
               when slaughtered) and its area in m2 as hideM2; hair, wool, feathers kg a year (shorn or moulted); ivory,
               horn kg each animal. 0 or absent: none. A value may be an object { amount, note }.
       life: { maturity (years to breeding age), lifespan (years), litter (young per birth), gestation (days) },
       tags.habitat: [ground, rock, canopy, trunks, sky, water, shallows, deep water, marsh, burrow, pen],
       tags.locomotion: [walks, runs, climbs, flies, glides, swims, wades, burrows, leaps],
       size: { length, height, span } metres of an adult (span for a flyer); data.sizeRange [min, max] scale a world may vary
       source: [{ build, file, lines, note }]   where the animal came from (the build that first drew it), for the port
       data.gait: { type (FAUNA_VOCAB.gait), freq, stride }; data.legs (number of leg parts, default 4); data.wings (pairs);
       data.flap: { freq, amp, glide }; data.swim: { freq, amp }
       temperament: also data: fleeDistance (m: a skittish animal bolts at this range), aggression 0..1,
       variants, variantNames, variantDims: [{w,d,h}],               per variant (a kid is smaller)
       breeds: { name: { scale, ...data } },                         optional: one build at several sizes (salamanders)
       w, d, h,                              the overall box (metres) of variant 0 / breed 1.0
       data: { mass, speed:{walk,run}, gait:{type:'quadruped'|'sprawl', stride, freq}, herd, activity, schedule[24] },
       build(A)                              A: the animal frame (below); A.variant, A.breed, A.S (scale), A.pose, A.rnd
     })

   The animal frame: origin on the ground under the middle of the body, +z FORWARD (the snout), y up, x its left
   (three.js yaw). Metres. Colours are sRGB hex or [r,g,b] 0..1 sRGB; the builder writes LINEAR floats.
     A.part(name, pivot[x,y,z], fn)     geometry drawn inside fn belongs to part `name`, which turns about `pivot`.
                                        Names the runtime animates: body, head, tail, jaw, earL, earR; legs leg0..legN
                                        (pairs front to back, left then right: 0 front left, 1 front right, 2 next left ...);
                                        wings wingL, wingR (a second pair wing2L, wing2R), flapping about z at their roots;
                                        body segments seg0..segN (a millipede, a swimmer's tail), weaving about y. Unnamed: body.
     A.tube(fam, c(t)->[x,y,z], rad(t)->[hw,hh], nt, ns, col, o)   a skin along a curve (o.caps, o.colf(t, angle))
     A.ellip(fam, x,y,z, rx,ry,rz, col, o)   o.rx/o.ry/o.rz: rotation (YXZ); o.seg
     A.cone(fam, a, b, r0, r1, col, seg)     a tapered rod from a to b
     A.locks(fam, list)                      hanging hair: list of {at:[x,y,z], dir:[x,y,z], len, w, col}: each a tapered
                                             double-sided strip that curls a little at its tip
     A.sheet(fam, f(u,v)->[x,y,z], nu, nv, col, o)   a free surface (a coat's skirt), o.colf(u,v)
     A.anchor(name, [x,y,z])                 a point a host fits tack to (saddle, bridle ...), in the animal frame
     A.profile(fn)                           a body profile function a host reads (the salamander's, for its saddles)
   Families (materials): coat (short fur), hair (long hair, double-sided), skin, horn, hoof, eye, mouth, plain, and the rest of
   FAUNA_FAMILIES below.
   ====================================================================== */
const TAU = Math.PI * 2;
/* fleece: a sheep's wool; flight: a bird's wing feathers (the runtime gives a wing part's feather this family, so no builder
   names it); salEmber, salDun: the salamander's painted skins, FULL COLOUR (the runtime's FULL: the map is the colour, the
   vertex colours stay the markings where no map is packed) */
const FAUNA_FAMILIES = ['coat', 'hair', 'skin', 'horn', 'hoof', 'eye', 'mouth', 'plain', 'chitin', 'membrane', 'glow', 'scale', 'sleek', 'feather', 'shag',
  'fleece', 'flight', 'salEmber', 'salDun'];
/* the vocabularies a tag is checked against (verify.py --assert) */
const FAUNA_VOCAB = {
  aridity: ['arid', 'semiarid', 'subhumid', 'humid'],
  climate: ['hypertropic', 'tropic', 'temperate', 'cold'],
  riparian: ['non', 'riparian', 'both'],
  diet: ['herbivore', 'carnivore', 'omnivore'],
  feeding: ['grazer', 'browser', 'mixed', 'frugivore', 'predator', 'scavenger', 'insectivore', 'filter feeder', 'detritivore'],
  activity: ['diurnal', 'nocturnal', 'crepuscular', 'cathemeral'],
  temperament: ['skittish', 'wary', 'docile', 'defensive', 'aggressive'],   /* from bolting first to attacking first */
  habitat: ['ground', 'rock', 'canopy', 'trunks', 'sky', 'water', 'shallows', 'deep water', 'marsh', 'burrow', 'pen'],
  locomotion: ['walks', 'runs', 'climbs', 'flies', 'glides', 'swims', 'wades', 'burrows', 'leaps'],
  gait: ['quadruped', 'sprawl', 'biped', 'hexapod', 'centaur', 'octopod', 'multipede', 'flyer', 'insect', 'swimmer', 'climber', 'none'],
  traits: ['edible', 'milkable', 'tameable', 'rideable', 'draught', 'eggs'],
  koppen: ['Af', 'Am', 'Aw', 'BWh', 'BWk', 'BSh', 'BSk', 'Csa', 'Csb', 'Cwb', 'Cfa', 'Cfb', 'Cfc', 'Dsc', 'Dfa', 'Dfb', 'Dfc', 'ET', 'EF', 'X', 'H']
};
/* the yields and their units (per adult animal) */
const FAUNA_YIELDS = { meat: 'kg', milk: 'L/day', eggs: '/year', hide: 'count', hair: 'kg/year', wool: 'kg/year', feathers: 'kg/year', ivory: 'kg', horn: 'kg', silk: 'kg/year', chitin: 'kg' };
const ANIMALS = [], ANIMAL_BY_KEY = {};
function ANIMAL(o) {
  if (!o.key || ANIMAL_BY_KEY[o.key]) throw new Error('ANIMAL: a unique key, please (' + o.key + ')');
  const e = Object.assign({ variants: 1, variantNames: [], tags: {}, traits: {}, yields: {}, life: {}, data: {}, breeds: null, size: {}, source: [] }, o);
  ANIMALS.push(e); ANIMAL_BY_KEY[e.key] = e; return e;
}

/* a hash and a value noise in 0..1 for coats and markings (no stream: the same animal gives the same patches) */
function faHash(x, y, z) { const s = Math.sin(x * 12.9898 + y * 78.233 + z * 37.719) * 43758.5453; return s - Math.floor(s); }
function faNoise(x, y, z) {
  const xi = Math.floor(x), yi = Math.floor(y), zi = Math.floor(z), xf = x - xi, yf = y - yi, zf = z - zi, u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf), w = zf * zf * (3 - 2 * zf);
  const L = (a, b, t) => a + (b - a) * t, h = (i, j, k) => faHash(xi + i, yi + j, zi + k);
  return L(L(L(h(0, 0, 0), h(1, 0, 0), u), L(h(0, 1, 0), h(1, 1, 0), u), v), L(L(h(0, 0, 1), h(1, 0, 1), u), L(h(0, 1, 1), h(1, 1, 1), u), v), w);
}
/* ---------------------------------------------------------------- the builder */
const _c = new THREE.Color();
function linCol(c) {
  if (c && c.isColor) return [c.r, c.g, c.b];
  if (Array.isArray(c)) { _c.setRGB(c[0], c[1], c[2]).convertSRGBToLinear(); return [_c.r, _c.g, _c.b]; }
  _c.setHex(c == null ? 0xffffff : c).convertSRGBToLinear(); return [_c.r, _c.g, _c.b];
}
function faunaFrame(entry, opt) {
  opt = opt || {};
  const parts = {}, anchors = {}, A = { entry: entry, variant: opt.variant | 0, breed: opt.breed || null, pose: opt.pose || 'stand',
    S: 1, parts: parts, anchors: anchors, profileFn: null };
  if (entry.breeds && opt.breed && entry.breeds[opt.breed]) A.S = entry.breeds[opt.breed].scale == null ? 1 : entry.breeds[opt.breed].scale;
  let st = ((opt.seed == null ? 1 : opt.seed) * 2654435761) >>> 0;
  A.rnd = () => { st = (Math.imul(st, 1664525) + 1013904223) >>> 0; return st / 4294967296; };
  A.rr = (a, b) => a + (b - a) * A.rnd();
  let cur = null;
  function partOf(name, pivot) {
    if (!parts[name]) parts[name] = { name: name, pivot: pivot || [0, 0, 0], buckets: {} };
    return parts[name];
  }
  cur = partOf('body', [0, 0, 0]);
  A.part = function (name, pivot, fn) { const keep = cur; cur = partOf(name, pivot); try { fn(); } finally { cur = keep; } };
  function bucket(fam) {
    if (FAUNA_FAMILIES.indexOf(fam) < 0) throw new Error('fauna: unknown family ' + fam);
    return cur.buckets[fam] || (cur.buckets[fam] = { pos: [], col: [], idx: [] });
  }
  /* push a grid of points (rows of n+1) with per-point colours; faces wound so their normals point away from `inside`
     (a point inside the shape) or, for sheets, as given */
  function grid(fam, P, C, nu, nv, closedU) {
    const b = bucket(fam), base = b.pos.length / 3, pv = cur.pivot;
    for (let i = 0; i < P.length; i++) { b.pos.push(P[i][0] - pv[0], P[i][1] - pv[1], P[i][2] - pv[2]); b.col.push(C[i][0], C[i][1], C[i][2]); }
    const W = nu + 1;
    for (let j = 0; j < nv; j++) for (let i = 0; i < nu; i++) {
      const a = base + j * W + i, c = a + 1, d = a + W, e = d + 1;
      b.idx.push(a, d, c, c, d, e);
    }
    return base;
  }
  /* a tube along c(t), t 0..1; section an ellipse rad(t) = [half-width, half-height] in the plane across the curve, with the
     section's 'up' as near world +y as the curve allows (a near-vertical curve uses +z) */
  A.tube = function (fam, c, rad, nt, ns, col, o) {
    o = o || {}; const P = [], C = [], pts = [], T = [], B = [], N = [];
    for (let i = 0; i <= nt; i++) pts.push(c(i / nt));
    const up = new THREE.Vector3(), t = new THREE.Vector3(), s = new THREE.Vector3(), n = new THREE.Vector3();
    for (let i = 0; i <= nt; i++) {
      const a = pts[Math.max(0, i - 1)], b2 = pts[Math.min(nt, i + 1)];
      t.set(b2[0] - a[0], b2[1] - a[1], b2[2] - a[2]).normalize();
      up.set(0, 1, 0); if (Math.abs(t.y) > 0.92) up.set(0, 0, 1);
      s.crossVectors(up, t).normalize(); n.crossVectors(t, s).normalize();
      T.push(t.clone()); B.push(s.clone()); N.push(n.clone());
    }
    const fixed = o.colf ? null : linCol(col);
    for (let i = 0; i <= nt; i++) {
      const p = pts[i], r = rad(i / nt);
      for (let k = 0; k <= ns; k++) {
        const ang = k / ns * TAU, sx = Math.sin(ang) * r[0], ny = Math.cos(ang) * r[1];
        P.push([p[0] + B[i].x * sx + N[i].x * ny, p[1] + B[i].y * sx + N[i].y * ny, p[2] + B[i].z * sx + N[i].z * ny]);
        C.push(fixed || linCol(o.colf(i / nt, ang)));
      }
    }
    const base = grid(fam, P, C, ns, nt);
    orient(fam, base, pts, true);
    if (o.caps) for (const [i, sg] of [[0, -1], [nt, 1]]) {
      const r = rad(i / nt); if (r[0] < 0.003) continue;
      const b = bucket(fam), p = pts[i], pv = cur.pivot, cc = fixed || linCol(o.colf(i / nt, Math.PI / 2)), c0 = b.pos.length / 3;
      b.pos.push(p[0] - pv[0], p[1] - pv[1], p[2] - pv[2]); b.col.push(cc[0], cc[1], cc[2]);
      for (let k = 0; k < ns; k++) {
        const ang = k / ns * TAU, sx = Math.sin(ang) * r[0], ny = Math.cos(ang) * r[1];
        b.pos.push(p[0] + B[i].x * sx + N[i].x * ny - pv[0], p[1] + B[i].y * sx + N[i].y * ny - pv[1], p[2] + B[i].z * sx + N[i].z * ny - pv[2]);
        b.col.push(cc[0], cc[1], cc[2]);
      }
      for (let k = 0; k < ns; k++) { if (sg < 0) b.idx.push(c0, c0 + 1 + k, c0 + 1 + (k + 1) % ns); else b.idx.push(c0, c0 + 1 + (k + 1) % ns, c0 + 1 + k); }
    }
  };
  /* after a tube, turn its faces outward: a face whose normal points toward the curve at its row is flipped */
  function orient(fam, base, pts, tube) {
    const b = bucket(fam), pv = cur.pivot, I = b.idx, Pp = b.pos;
    for (let k = I.length - 1; k >= 0; k -= 3) {
      const ia = I[k - 2], ib = I[k - 1], ic = I[k];
      if (ia < base) break;
      const ax = Pp[ia * 3], ay = Pp[ia * 3 + 1], az = Pp[ia * 3 + 2];
      const ux = Pp[ib * 3] - ax, uy = Pp[ib * 3 + 1] - ay, uz = Pp[ib * 3 + 2] - az, vx = Pp[ic * 3] - ax, vy = Pp[ic * 3 + 1] - ay, vz = Pp[ic * 3 + 2] - az;
      const nx = uy * vz - uz * vy, ny = uz * vx - ux * vz, nz = ux * vy - uy * vx;
      /* the nearest centre-line point to this vertex */
      let best = 1e9, q = pts[0];
      for (const p of pts) { const d = (p[0] - pv[0] - ax) ** 2 + (p[1] - pv[1] - ay) ** 2 + (p[2] - pv[2] - az) ** 2; if (d < best) { best = d; q = p; } }
      const ox = ax - (q[0] - pv[0]), oy = ay - (q[1] - pv[1]), oz = az - (q[2] - pv[2]);
      if (nx * ox + ny * oy + nz * oz < 0) { I[k - 1] = ic; I[k] = ib; }
    }
  }
  A.ellip = function (fam, x, y, z, rx, ry, rz, col, o) {
    o = o || {}; const nu = o.seg == null ? 12 : o.seg, nv = Math.max(6, (nu * 2 / 3) | 0), P = [], C = [], cc = o.colf ? null : linCol(col);
    const m = new THREE.Matrix4().makeRotationFromEuler(new THREE.Euler(o.rx || 0, o.ry || 0, o.rz || 0, 'YXZ')), v = new THREE.Vector3();
    for (let j = 0; j <= nv; j++) { const ph = Math.PI * j / nv; for (let i = 0; i <= nu; i++) { const th = TAU * i / nu;
      v.set(Math.sin(ph) * Math.cos(th) * rx, Math.cos(ph) * ry, Math.sin(ph) * Math.sin(th) * rz).applyMatrix4(m);
      P.push([x + v.x, y + v.y, z + v.z]); C.push(cc || linCol(o.colf(v.x, v.y, v.z))); } }
    const base = grid(fam, P, C, nu, nv);
    orient(fam, base, [[x, y, z]], false);
  };
  A.cone = function (fam, a, b, r0, r1, col, seg) {
    A.tube(fam, t => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t], t => { const r = r0 + (r1 - r0) * t; return [r, r]; }, 2, seg || 6, col, { caps: true });
  };
  A.sheet = function (fam, f, nu, nv, col, o) {
    o = o || {}; const P = [], C = [], cc = o.colf ? null : linCol(col);
    for (let j = 0; j <= nv; j++) for (let i = 0; i <= nu; i++) { P.push(f(i / nu, j / nv)); C.push(cc || linCol(o.colf(i / nu, j / nv))); }
    grid(fam, P, C, nu, nv);
  };
  /* hair: a tapered strip from `at` along `dir` (unit-ish), width w, length len, drooping and curling at its tip; the
     strip faces across its own sideways vector so it reads from the side (hair is double-sided) */
  A.locks = function (fam, list) {
    for (const L of list) {
      const d = new THREE.Vector3(L.dir[0], L.dir[1], L.dir[2]).normalize(), side = new THREE.Vector3(L.side ? L.side[0] : -d.z, 0, L.side ? L.side[2] : d.x);
      if (side.lengthSq() < 1e-6) side.set(1, 0, 0); side.normalize();
      const cc = linCol(L.col), dk = [cc[0] * 0.55, cc[1] * 0.55, cc[2] * 0.55], P = [], C = [];
      for (let j = 0; j <= 3; j++) {
        const t = j / 3, w = L.w * (1 - 0.75 * t), droop = t * t * (L.curl == null ? 0.12 : L.curl) * L.len;
        const cx = L.at[0] + d.x * L.len * t, cy = L.at[1] + d.y * L.len * t - droop, cz = L.at[2] + d.z * L.len * t;
        P.push([cx - side.x * w / 2, cy, cz - side.z * w / 2], [cx + side.x * w / 2, cy, cz + side.z * w / 2]);
        C.push(j === 0 ? dk : cc, j === 0 ? dk : cc);
      }
      grid(fam, P, C, 1, 3);
    }
  };
  /* Anatomical multi-station upper cranium & snout sculptor (after charactermodels heads.py Coyote & reptile.py Lizardman):
     stations [[z, hw, topY, mouthY], ...] from occiput to rostral tip, flat-topped superellipse skull/nasal bridge,
     overhanging upper labial margin, zygomatic cheeks, carved almond orbital sockets (guaranteed behind eyeball),
     supraorbital brow ridges, subocular jugal rims, nostril bosses, and palpebral eyeliner shading. */
  A.sculptSkull = function (fam, spec) {
    const S = spec.S == null ? 1 : spec.S, st = spec.stations;
    const nu = spec.ns == null ? 18 : spec.ns, nv = spec.nt == null ? 16 : spec.nt;
    const nTop = spec.nTop == null ? 2.38 : spec.nTop, nBot = spec.nBot == null ? 2.0 : spec.nBot;
    const lipFrac = spec.lipFrac == null ? 0.28 : spec.lipFrac;
    const rictusT = spec.rictusT == null ? 0.26 : spec.rictusT;
    const rw = spec.round || [0.10, 0.12];
    const rw0 = rw[0] == null ? 0.10 : rw[0], rw1 = rw[1] == null ? 0.12 : rw[1];
    const m = st.length - 1;
    function sampleStation(t) {
      const f = Math.min(m - 1e-6, Math.max(0, t * m)), idx = Math.floor(f), u = f - idx, out = [0, 0, 0, 0];
      const p0 = st[Math.max(0, idx - 1)], p1 = st[idx], p2 = st[idx + 1], p3 = st[Math.min(m, idx + 2)];
      for (let k = 0; k < 4; k++) {
        const a = p0[k], b = p1[k], c = p2[k], d = p3[k];
        out[k] = 0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u * u * u) * S;
      }
      return out;
    }
    const eye = spec.eye ? [spec.eye[0] * S, spec.eye[1] * S, spec.eye[2] * S, spec.eye[3] * S] : null;
    const gz = spec.gaze || [0.76, 0.04, 0.65];
    const eyeTilt = spec.eyeTilt == null ? 0.14 : spec.eyeTilt;
    const browAmp = spec.brow == null ? 0.34 : spec.brow;
    const jugalAmp = spec.jugal == null ? 0.18 : spec.jugal;
    const sockDepth = spec.socketDepth == null ? 0.46 : spec.socketDepth;
    const linerAmt = spec.liner == null ? 0.52 : spec.liner;
    const cheek = spec.cheek ? spec.cheek.map((v, idx) => idx < 6 ? v * S : v) : null;
    const nos = spec.nostril ? spec.nostril.map(v => v * S) : null;
    const eyeFrames = {};
    if (eye) {
      for (const sd of [-1, 1]) {
        const G = new THREE.Vector3(sd * gz[0], gz[1], gz[2]).normalize();
        const H0 = new THREE.Vector3(0, 1, 0).cross(G);
        if (H0.lengthSq() < 1e-6) H0.set(0, 0, -sd);
        H0.normalize();
        const V0 = new THREE.Vector3().crossVectors(G, H0).normalize();
        const ct = Math.cos(sd * eyeTilt), sn = Math.sin(sd * eyeTilt);
        const H = H0.clone().multiplyScalar(ct).addScaledVector(V0, sn).normalize();
        const V = V0.clone().multiplyScalar(ct).addScaledVector(H0, -sn).normalize();
        eyeFrames[sd] = { E: [sd * eye[0], eye[1], eye[2]], er: eye[3], G: G, H: H, V: V };
      }
    }
    const P = [], C = [], spine = [], fixedCol = spec.colf ? null : linCol(spec.col);
    const usePerp = !!spec.perp, domeK = spec.dome == null ? 0 : spec.dome;
    const qs = [];
    for (let j = 0; j <= nv; j++) qs.push(sampleStation(j / nv));
    for (let j = 0; j <= nv; j++) {
      const t = j / nv, q = qs[j];
      let stZ = q[0];
      const hw = Math.max(0.001 * S, q[1]), topY = q[2], mouthY = q[3];
      const spanY = Math.max(0.002 * S, topY - mouthY);
      let cy = mouthY + spanY * lipFrac;
      let ty = 0, tz = 1;
      if (usePerp) {
        const qa = qs[Math.max(0, j - 1)], qb = qs[Math.min(nv, j + 1)];
        const dmy = 0.5 * (qb[2] + qb[3]) - 0.5 * (qa[2] + qa[3]), dmz = qb[0] - qa[0];
        const dl = Math.hypot(dmy, dmz) || 1;
        ty = dmy / dl; tz = dmz / dl;
      }
      let kEnd = 1;
      if (rw0 > 0 && t < rw0) kEnd = Math.min(kEnd, Math.sqrt(Math.max(0.015, 1 - Math.pow((rw0 - t) / rw0, 2))));
      if (rw1 > 0 && t > 1 - rw1) kEnd = Math.min(kEnd, Math.sqrt(Math.max(0.015, 1 - Math.pow((t - (1 - rw1)) / rw1, 2))));
      if (domeK > 0) {
        const rCap = Math.min(hw, 0.5 * spanY) * domeK * (1 - kEnd);
        if (rw0 > 0 && t < rw0) { cy -= ty * rCap; stZ -= tz * rCap; }
        else if (rw1 > 0 && t > 1 - rw1) { cy += ty * rCap; stZ += tz * rCap; }
      }
      spine.push([0, cy + (0.5 - lipFrac) * spanY * kEnd, stZ]);
      const featMask = Math.min(1, t / 0.08, (1 - t) / (rw1 > 0.06 ? 0.07 : 0.02));
      const inMouth = t > rictusT ? Math.min(1, (t - rictusT) / 0.14) : 0;
      for (let i = 0; i <= nu; i++) {
        const ang = (i % nu) / nu * TAU, sa = Math.sin(ang), ca = Math.cos(ang);
        const nExp = ca >= 0 ? nTop : nBot;
        const denom = Math.pow(Math.abs(sa), nExp) + Math.pow(Math.abs(ca), nExp);
        const se = denom > 1e-8 ? Math.pow(denom, -1 / nExp) : 1;
        let wLip = hw;
        if (ca < 0 && inMouth > 0) {
          const uLip = Math.min(1, (1 + ca) / 0.42);
          const smLip = uLip * uLip * (3 - 2 * uLip);
          wLip = hw * (1 - inMouth * 0.14 * (1 - smLip));
        }
        const dySec = ca * se * (ca >= 0 ? (topY - (mouthY + spanY * lipFrac)) : ((mouthY + spanY * lipFrac) - mouthY)) * kEnd;
        let x = sa * se * wLip * kEnd;
        let y = cy + dySec * tz;
        let z = stZ - dySec * ty;
        const sd = sa >= 0 ? 1 : -1;
        const sideMask = Math.min(1, Math.abs(sa) / 0.20) * Math.max(0, featMask);
        let liner = 0, brow = 0;
        if (cheek && sideMask > 0) {
          const dcx = (Math.abs(x) - cheek[0]) / Math.max(1e-4, cheek[3]);
          const dcy = (y - cheek[1]) / Math.max(1e-4, cheek[4]);
          const dcz = (z - cheek[2]) / Math.max(1e-4, cheek[5]);
          const cBell = Math.exp(-(dcx * dcx * 0.55 + dcy * dcy + dcz * dcz));
          const cAmp = (cheek[6] == null ? 0.22 : cheek[6]) * cheek[3] * cBell * sideMask;
          x += sd * cAmp;
          y -= 0.16 * cAmp;
        }
        if (eye && sideMask > 0) {
          const ef = eyeFrames[sd], E = ef.E, er = ef.er, G = ef.G, H = ef.H, V = ef.V;
          const dx = x - E[0], dy = y - E[1], dz = z - E[2];
          const qH = dx * H.x + dy * H.y + dz * H.z;
          const qV = dx * V.x + dy * V.y + dz * V.z;
          const qG = dx * G.x + dy * G.y + dz * G.z;
          const uH = qH / Math.max(1e-4, er * 1.24), uV = qV / Math.max(1e-4, er * 0.94);
          const r2 = uH * uH + uV * uV;
          const gGate = qG > -er * 1.45 ? Math.min(1, (qG + er * 1.45) / Math.max(1e-4, er * 0.65)) : 0;
          if (gGate > 0) {
            if (r2 < 1.12) {
              const wS = 1 - r2 / 1.12;
              const carve = er * sockDepth * wS * wS * gGate * sideMask;
              x -= G.x * carve; y -= G.y * carve; z -= G.z * carve;
            }
            if (r2 < 0.90) {
              const curG = (x - E[0]) * G.x + (y - E[1]) * G.y + (z - E[2]) * G.z;
              const maxG = -er * 0.24 * (1 - r2 / 0.90);
              if (curG > maxG) {
                const push = (curG - maxG) * gGate * sideMask;
                x -= G.x * push; y -= G.y * push; z -= G.z * push;
              }
            }
            const bBell = Math.exp(-Math.pow((uV - 1.10) / 0.42, 2) - Math.pow(uH / 1.10, 2)) * gGate * sideMask;
            if (bBell > 1e-3) {
              const bPush = er * browAmp * bBell;
              x += (G.x * 0.80 + V.x * 0.45) * bPush;
              y += (G.y * 0.80 + V.y * 0.45) * bPush;
              z += (G.z * 0.80 + V.z * 0.45) * bPush;
              brow = bBell;
            }
            const jBell = Math.exp(-Math.pow((uV + 1.06) / 0.38, 2) - Math.pow((uH + sd * 0.10) / 1.12, 2)) * gGate * sideMask;
            if (jBell > 1e-3) {
              const jPush = er * jugalAmp * jBell;
              x += (G.x * 0.86 - V.x * 0.24) * jPush;
              y += (G.y * 0.86 - V.y * 0.24) * jPush;
              z += (G.z * 0.86 - V.z * 0.24) * jPush;
            }
            liner = Math.exp(-Math.pow((Math.sqrt(r2) - 0.94) / 0.26, 2)) * gGate * sideMask;
          }
        }
        if (nos && sideMask > 0) {
          const nr = Math.max(1e-4, nos[3]);
          const dnx = (Math.abs(x) - nos[0]) / (nr * 1.35);
          const dny = (y - nos[1]) / (nr * 1.15);
          const dnz = (z - nos[2]) / (nr * 1.55);
          const nBell = Math.exp(-(dnx * dnx + dny * dny + dnz * dnz)) * sideMask;
          if (nBell > 1e-3) {
            x += sd * nr * 0.30 * nBell;
            y += nr * 0.16 * nBell;
          }
        }
        P.push([x, y, z]);
        let colOut = fixedCol || linCol(spec.colf(t, ang, [x, y, z], { liner: liner, brow: brow, inMouth: inMouth, ca: ca, sa: sa }));
        if (liner > 0.02 && linerAmt > 0) {
          const dk = 1 - linerAmt * Math.min(1, liner);
          colOut = [colOut[0] * dk, colOut[1] * dk * 0.96, colOut[2] * dk * 0.94];
        }
        C.push(colOut);
      }
    }
    const base = grid(fam, P, C, nu, nv);
    orient(fam, base, spine, true);
  };
  /* Multi-layer glossy eyes seated proudly inside A.sculptSkull's carved orbital sockets:
     limbal dark sclera globe, oriented coloured iris dome, posture-specific pupil ('slit'|'horiz'|'round'),
     corneal specular catchlight, and almond upper/lower palpebral eyelids that never occlude the iris. */
  A.sculptEyes = function (lidFam, spec) {
    const S = spec.S == null ? 1 : spec.S;
    const ex = spec.eye[0] * S, ey = spec.eye[1] * S, ez = spec.eye[2] * S, er = spec.eye[3] * S;
    const gz = spec.gaze || [0.76, 0.04, 0.65];
    const eyeTilt = spec.eyeTilt == null ? 0.14 : spec.eyeTilt;
    const irisCol = spec.iris == null ? 0xd8a028 : spec.iris;
    const sclCol = spec.sclera == null ? 0x16110d : spec.sclera;
    const pupKind = spec.pupil || 'round';
    const lidTopC = spec.lidTop == null ? 0x261e18 : spec.lidTop;
    const lidBotC = spec.lidBot == null ? lidTopC : spec.lidBot;
    const rG = er * 0.86;
    for (const sd of [-1, 1]) {
      const G = new THREE.Vector3(sd * gz[0], gz[1], gz[2]).normalize();
      const H0 = new THREE.Vector3(0, 1, 0).cross(G);
      if (H0.lengthSq() < 1e-6) H0.set(0, 0, -sd);
      H0.normalize();
      const V0 = new THREE.Vector3().crossVectors(G, H0).normalize();
      const ct = Math.cos(sd * eyeTilt), sn = Math.sin(sd * eyeTilt);
      const H = H0.clone().multiplyScalar(ct).addScaledVector(V0, sn).normalize();
      const V = V0.clone().multiplyScalar(ct).addScaledVector(H0, -sn).normalize();
      const eRy = Math.atan2(G.x, G.z);
      const eRx = -Math.asin(Math.max(-0.88, Math.min(0.88, G.y)));
      const eRz = -sd * eyeTilt;
      const cx = sd * ex + G.x * (er * 0.06), cy = ey + G.y * (er * 0.06), cz = ez + G.z * (er * 0.06);
      A.ellip('eye', cx, cy, cz, rG, rG * 0.94, rG, sclCol, { seg: 8, rx: eRx, ry: eRy, rz: eRz });
      const ix = cx + G.x * (rG * 0.60), iy = cy + G.y * (rG * 0.60), iz = cz + G.z * (rG * 0.60);
      A.ellip('eye', ix, iy, iz, rG * 0.66, rG * 0.66, rG * 0.36, irisCol, { seg: 8, rx: eRx, ry: eRy, rz: eRz });
      const px = cx + G.x * (rG * 0.80), py = cy + G.y * (rG * 0.80), pz = cz + G.z * (rG * 0.80);
      const pRx = pupKind === 'horiz' ? rG * 0.48 : (pupKind === 'slit' ? rG * 0.16 : rG * 0.32);
      const pRy = pupKind === 'horiz' ? rG * 0.18 : (pupKind === 'slit' ? rG * 0.50 : rG * 0.32);
      A.ellip('eye', px, py, pz, pRx, pRy, rG * 0.22, 0x050404, { seg: 6, rx: eRx, ry: eRy, rz: eRz });
      const hlx = cx + G.x * (rG * 0.86) + V.x * (rG * 0.20) + H.x * (sd * rG * 0.14);
      const hly = cy + G.y * (rG * 0.86) + V.y * (rG * 0.20) + H.y * (sd * rG * 0.14);
      const hlz = cz + G.z * (rG * 0.86) + V.z * (rG * 0.20) + H.z * (sd * rG * 0.14);
      A.ellip('eye', hlx, hly, hlz, rG * 0.12, rG * 0.12, rG * 0.20, 0xfaf8f2, { seg: 4, rx: eRx, ry: eRy, rz: eRz });
      if (lidFam) {
        const ux = cx + V.x * (rG * 0.70) - G.x * (rG * 0.04);
        const uy = cy + V.y * (rG * 0.70) - G.y * (rG * 0.04);
        const uz = cz + V.z * (rG * 0.70) - G.z * (rG * 0.04);
        A.ellip(lidFam, ux, uy, uz, rG * 1.06, rG * 0.34, rG * 0.98, lidTopC, { seg: 7, rx: eRx + 0.16, ry: eRy, rz: eRz });
        const lx = cx - V.x * (rG * 0.74) - G.x * (rG * 0.06);
        const ly = cy - V.y * (rG * 0.74) - G.y * (rG * 0.06);
        const lz = cz - V.z * (rG * 0.74) - G.z * (rG * 0.06);
        A.ellip(lidFam, lx, ly, lz, rG * 0.98, rG * 0.26, rG * 0.92, lidBotC, { seg: 6, rx: eRx - 0.14, ry: eRy, rz: eRz });
      }
    }
  };
  A.anchor = function (name, p) { anchors[name] = p.slice(); };
  A.profile = function (fn) { A.profileFn = fn; };
  return A;
}
