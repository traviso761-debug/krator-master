#!/usr/bin/env node
/* node settlements/xanadu/world/lay_erehwon_city.js
   [G data] EREHWON CITY ON THE DRAWN OPEN-WORLD GROUND (`s57bkv9741`, pop. ~35,000, ~1,650-1,950 lots).
   Hybrid Capital Layout Engine directly over `godot/data/erehwon-city/town-ground.{json,bin}`:
     1. OFFSHORE PLEASURE DOME OF THE BAY ISLET (D1) & MARITIME QUAYS / DOCKYARD / LIGHTHOUSE HEADLAND (D2-D3);
     2. FORMAL 40m SULTAN'S BOULEVARD RILL SPINE + 4 MULTI-TILE `8m` PUBLIC & TEMPLE GARDENS using all 32
        tileable garden/rill/baradari/kund/screen-wall/physic-bed pieces (`xanadu-garden.glb`):
          • Public Garden A & B: Twin Walled Great Char-Bagh Pleasure Gardens flanking Sultan's Boulevard (D4)
          • Public Garden C: Mid-Bluff Grand Bath & Hot-Pool Promenade Garden (D8 West)
          • Temple Garden A: Mid-Bluff Grand Temple, Ablution Kund & White Lily Physic Garden (D8 East)
          • Temple & River Garden B: Upper Alph Stream Lotus, Baradari & Lhakhang Garden (D10 East)
     3. WALLED IZIZ & DASRI TRADE MISSION / EMBASSY COMPOUND (`dasri.glb` + `iziz-vernacular.glb`, D7 East);
     4. GREAT CARAVAN HALT & THREE CHARTERED HOUSES' FONDACOS (Two Horns, Golden Tears, Rare Devisers, D7);
     5. GRAND BAZAAR, GOLDSMITHS' ROW (300), MUSICAL BANKS ARCADE (D5) & ALPH BROCADE (200) / LACQUER (60) WARD (D6);
     6. WALLED IMPERIAL CITADEL (D9: ONLY walled precinct — Palace Gate, Slate Wall & Bastions, Peacock Throne Palace,
        Upper Pleasure Dome, Golden Way, Treasury & Court Mint, Chancery, Vizier, Court Temple, Mines, Barracks,
        Kitchens, Envoys' Extraterritorial Terrace, and Citadel Tileable Palace Gardens);
     7. NEW ORGANIC HILLSIDE URBANISM ON SLOPES >= 10° (D11-D17):
        • 7 Neighbourhood Focal Squares (FS1-FS7) on natural hillside saddles (<12°)
        • Contour-branching avenues (6 m) & < 32° bluff switchbacks (0 redundant mini-loops, strict 5x5 OBB road clearance)
        • levelBig priority for courtyard/badgir villas & baths on gentle benches
        • slopeHouses downhill orientation + ~cellar/one/one-tall/two/two-tall undercrofts + exterior stone stairs
        • Stepped Atitlan masonry rows (`xa_atl_*`) on steep risers with neighbor-aware exposed brick (<2.2 m party walls
          ONLY) and procedural Kubla Khan / Guild / Butler-Erewhon murals on all world-facing flanks.
   NOTE: The Caves of Ice (`er.caves`) is built as a separate self-contained relocatable unit (`lay_caves_of_ice.js`). */
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
const KRAND = globalThis.KRAND;
const _kmh = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const KMODHOUSE = (_kmh && _kmh.u) ? _kmh : globalThis.KMODHOUSE;
const XATMOD = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88ob-xat-record.js'));
const SEED = 20261210;

const OUT_DIR = path.join(ROOT, 'godot', 'data', 'erehwon-city');
const G = JSON.parse(fs.readFileSync(path.join(OUT_DIR, 'town-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(OUT_DIR, 'town-ground.bin'));
const MANIFEST = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'kits-manifest.json'), 'utf8'));

/* Heights in town-ground.bin are decimetres over LAKE_Y (-520.0 m) */
function gAt(ix, iz) {
  const cx = Math.max(0, Math.min(G.nx - 1, ix));
  const cz = Math.max(0, Math.min(G.nz - 1, iz));
  const q = GB.readInt16LE((cz * G.nx + cx) * 2);
  return q === -32768 ? 0 : q * 0.1;
}

function H(x, z) {
  const fx = (x - G.x0) / G.step;
  const fz = (z - G.z0) / G.step;
  const ix = Math.floor(fx), iz = Math.floor(fz);
  if (ix < 0 || iz < 0 || ix >= G.nx - 1 || iz >= G.nz - 1) return gAt(ix, iz);
  const tx = fx - ix, tz = fz - iz;
  return (gAt(ix, iz) * (1 - tx) + gAt(ix + 1, iz) * tx) * (1 - tz) +
         (gAt(ix, iz + 1) * (1 - tx) + gAt(ix + 1, iz + 1) * tx) * tz;
}

function slopeAt(x, z, e) {
  const d = e == null ? 5 : e;
  return Math.hypot(H(x + d, z) - H(x - d, z), H(x, z + d) - H(x, z - d)) / (2 * d);
}

function surfMax(x, z, ry, xs, zs) {
  const fx = Math.sin(ry), fz = Math.cos(ry), rx = Math.cos(ry), rz = -Math.sin(ry);
  let hi = -1e9;
  for (const lx of xs) {
    for (const lz of zs) {
      const g = H(x + rx * lx + fx * lz, z + rz * lx + fz * lz);
      if (g > hi) hi = g;
    }
  }
  return hi;
}

const r3 = v => Math.round(v * 1000) / 1000;

/* ---- Load actual packed kit prototypes & authoritative manifest dimensions ---- */
const KIT_IDS = ['xanadu', 'xanadu-garden', 'xanadu-citadel', 'xanadu-atitlan', 'xanadu-temples', 'dasri', 'iziz-vernacular', 'qiblai', 'xanadu-scrap'];
const PACKS = {};
const DIMS = {};
for (const kid of KIT_IDS) {
  const p = path.join(ROOT, 'godot', 'data', 'xanadu-lake', 'kits', kid + '.glb.json');
  PACKS[kid] = fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')).prototypes : {};
  const mp = (MANIFEST.kits[kid] && MANIFEST.kits[kid].pieces) || {};
  for (const pk of Object.keys(mp)) {
    const info = mp[pk];
    DIMS[kid + ':' + pk] = { w: info.w, d: info.d, h: info.h || 8 };
    if (!DIMS[pk]) DIMS[pk] = { w: info.w, d: info.d, h: info.h || 8 };
  }
}
/* Overrides for Atitlan compact row unit footprints */
DIMS['xa_atl_poor'] = { w: 5.2, d: 8.2, h: 12, hh: 14 };
DIMS['xa_atl_middle'] = { w: 7.2, d: 9.6, h: 16, hh: 20 };
DIMS['xa_atl_rich'] = { w: 9.2, d: 11.2, h: 17, hh: 24 };

function resolveKit(key, preferredKit) {
  if (preferredKit && PACKS[preferredKit] && (PACKS[preferredKit][key + '#0'] || Object.keys(PACKS[preferredKit]).some(k => k.startsWith(key + '~')))) {
    return preferredKit;
  }
  if (/^ds_/.test(key)) return 'dasri';
  if (/^vern_/.test(key)) return 'iziz-vernacular';
  if (/^xa_atl_/.test(key)) return 'xanadu-atitlan';
  if (/^qb_/.test(key)) return 'qiblai';
  if (/^xa_scrap_/.test(key)) return 'xanadu-scrap';
  if (/^xa_(cit_|slate_|timber_yard)/.test(key)) return 'xanadu-citadel';
  if (/^xa_temple_(town|chapel)$/.test(key)) return 'xanadu-temples';
  if (PACKS['xanadu'][key + '#0']) return 'xanadu';
  if (PACKS['xanadu-garden'][key + '#0']) return 'xanadu-garden';
  return preferredKit || 'xanadu';
}

function clampVariant(kit, key, v) {
  const P = PACKS[kit] || {};
  let cnt = 0;
  while (P[key + '#' + cnt]) cnt++;
  if (cnt <= 0) return 0;
  return ((v | 0) % cnt + cnt) % cnt;
}

function dimOf(kit, key) {
  const base = key.split('~')[0];
  return DIMS[kit + ':' + base] || DIMS[base] || { w: 12, d: 12, h: 8 };
}

/* ---- Geometry, Stream, Road & OBB Collision Helpers ---- */
const ALPH_PTS = G.alph_stream || [[315, 880], [292, 680], [268, 490], [252, 365], [232, 205], [208, 85], [195, -24]];

function segDist(px, pz, ax, az, bx, bz) {
  const dx = bx - ax, dz = bz - az, l2 = Math.max(1e-9, dx * dx + dz * dz);
  const t = Math.max(0, Math.min(1, ((px - ax) * dx + (pz - az) * dz) / l2));
  return Math.hypot(ax + dx * t - px, az + dz * t - pz);
}

function alphDist(x, z) {
  let best = 1e9;
  for (let i = 1; i < ALPH_PTS.length; i++) {
    const d = segDist(x, z, ALPH_PTS[i - 1][0], ALPH_PTS[i - 1][1], ALPH_PTS[i][0], ALPH_PTS[i][1]);
    if (d < best) best = d;
  }
  return best;
}

function obbMake(x, z, ry, w, d, pad) {
  const p = pad == null ? 0 : pad;
  return { x, z, ry, u: [Math.cos(ry), -Math.sin(ry)], v: [Math.sin(ry), Math.cos(ry)], hw: w * 0.5 + p, hd: d * 0.5 + p };
}

function obbOverlap(A, B) {
  const dx = B.x - A.x, dz = B.z - A.z;
  for (const ax of [A.u, A.v, B.u, B.v]) {
    const proj = Math.abs(dx * ax[0] + dz * ax[1]);
    const ra = A.hw * Math.abs(A.u[0] * ax[0] + A.u[1] * ax[1]) + A.hd * Math.abs(A.v[0] * ax[0] + A.v[1] * ax[1]);
    const rb = B.hw * Math.abs(B.u[0] * ax[0] + B.u[1] * ax[1]) + B.hd * Math.abs(B.v[0] * ax[0] + B.v[1] * ax[1]);
    if (proj >= ra + rb) return false;
  }
  return true;
}

function lotGroundRange(x, z, ry, w, d) {
  const c = Math.cos(ry), s = Math.sin(ry), hw = w * 0.5, hd = d * 0.5;
  const pts = [
    [x, z],
    [x - hw * c - hd * s, z + hw * s - hd * c],
    [x + hw * c - hd * s, z - hw * s - hd * c],
    [x + hw * c + hd * s, z - hw * s + hd * c],
    [x - hw * c + hd * s, z + hw * s + hd * c],
  ];
  let lo = 1e9, hi = -1e9;
  for (const [qx, qz] of pts) {
    const h = H(qx, qz);
    if (h < lo) lo = h;
    if (h > hi) hi = h;
  }
  return { lo, hi, span: hi - lo };
}

const placed = [];
const boats = [];
const ways = [];
const keepZones = []; // { x0, x1, z0, z1 } or { cx, cz, rx, rz, oval: true }

function addKeepRect(x0, z0, x1, z1) {
  keepZones.push({ x0: Math.min(x0, x1), x1: Math.max(x0, x1), z0: Math.min(z0, z1), z1: Math.max(z0, z1), oval: false });
}

function addKeepOval(cx, cz, rx, rz) {
  keepZones.push({ cx, cz, rx, rz, oval: true });
}

function inKeepZone(x, z, w, d) {
  const m = Math.min(w, d) * 0.35;
  for (const kz of keepZones) {
    if (kz.oval) {
      const nx = (x - kz.cx) / (kz.rx + m), nz = (z - kz.cz) / (kz.rz + m);
      if (nx * nx + nz * nz < 1.0) return true;
    } else {
      if (x > kz.x0 - m && x < kz.x1 + m && z > kz.z0 - m && z < kz.z1 + m) return true;
    }
  }
  return false;
}

function resampleWay(pts, step) {
  const out = [pts[0]];
  for (let i = 1; i < pts.length; i++) {
    const a = out[out.length - 1], b = pts[i];
    const L = Math.hypot(b[0] - a[0], b[1] - a[1]);
    const n = Math.max(1, Math.ceil(L / step));
    for (let k = 1; k <= n; k++) {
      const t = k / n;
      out.push([+(a[0] + (b[0] - a[0]) * t).toFixed(2), +(a[1] + (b[1] - a[1]) * t).toFixed(2)]);
    }
  }
  return out;
}

function addWay(cls, w, tag, pts, extra) {
  ways.push(Object.assign({ cls, w, tag, pts: resampleWay(pts, 4.0) }, extra || {}));
}

function hitsWay(x, z, ry, w, d, pad) {
  const p = pad == null ? 2.4 : pad;
  const c = Math.cos(ry), s = Math.sin(ry);
  const hw = w * 0.5 + p, hd = d * 0.5 + p;
  const rad = Math.hypot(hw, hd);
  const nu = Math.max(2, Math.ceil(hw / 1.8));
  const nv = Math.max(2, Math.ceil(hd / 1.8));
  const samplePts = [];
  for (let iu = -nu; iu <= nu; iu++) {
    for (let iv = -nv; iv <= nv; iv++) {
      const u = iu / nu, v = iv / nv;
      samplePts.push([x + u * hw * c + v * hd * s, z - u * hw * s + v * hd * c]);
    }
  }
  for (const wy of ways) {
    const half = wy.w * 0.5 + 0.45;
    for (let i = 1; i < wy.pts.length; i++) {
      const a = wy.pts[i - 1], b = wy.pts[i];
      if (segDist(x, z, a[0], a[1], b[0], b[1]) > rad + half + 1.5) continue;
      for (const [qx, qz] of samplePts) {
        if (segDist(qx, qz, a[0], a[1], b[0], b[1]) < half) return wy.tag;
      }
      for (const t of [0, 0.5, 1]) {
        const px = a[0] + (b[0] - a[0]) * t, pz = a[1] + (b[1] - a[1]) * t;
        const du = Math.abs((px - x) * c - (pz - z) * s);
        const dv = Math.abs((px - x) * s + (pz - z) * c);
        if (du < hw + half * 0.85 && dv < hd + half * 0.85) return wy.tag;
      }
    }
  }
  return null;
}

let lotSeq = 0;
function placeFixed(key, x, z, ry, opts) {
  opts = opts || {};
  const kit = resolveKit(key, opts.kit);
  const D = opts.dim || dimOf(kit, key);
  const w = opts.w || D.w, d = opts.d || D.d, h = opts.h || D.h;
  const v = clampVariant(kit, key, opts.v || 0);
  const gr = lotGroundRange(x, z, ry, w, d);
  let y = opts.y != null ? opts.y : (opts.water ? 0.0 : gr.hi + 0.05);
  const obb = obbMake(x, z, ry, w, d, opts.pad == null ? 0.25 : opts.pad);
  const rec = Object.assign({
    id: opts.id || `er:lm:${lotSeq++}`,
    kit, key, v,
    x: r3(x), z: r3(z), ry: r3(ry), y: r3(y),
    w: r3(w), d: r3(d), h: r3(h),
    kind: opts.kind || 'landmark',
    obb
  }, opts.extra || {});
  placed.push(rec);
  return rec;
}

/* =========================================================================
   1. HYBRID ROAD & SWITCHBACK NETWORK (Formal Basins + Organic >= 10° Slopes)
   ========================================================================= */

// A. Formal Imperial Boulevards & Waterfront Esplanade
addWay('avenue', 10.0, 'Sultans Boulevard West Carriageway', [[-16, -14], [-16, 48], [-16, 120], [-16, 138]]);
addWay('avenue', 10.0, 'Sultans Boulevard East Carriageway', [[16, -14], [16, 48], [16, 120], [16, 138]]);
addWay('avenue', 9.0, 'Golden Way Lower Ramp', [[0, 138], [0, 230]]);
addWay('avenue', 9.0, 'Mid-Bluff Civic Promenade', [[-285, 232], [-16, 232], [0, 236], [0, 282], [84, 282]]);
addWay('avenue', 8.0, 'Mid-Bluff North Promenade', [[44, 232], [308, 232]]);
// (the Mid-Bluff's south edge is the first upper terrace lane, U1 at Z 306.4)
addWay('avenue', 9.0, 'Golden Way Upper Ramp', [[0, 282], [0, 392]]);

// Waterfront Quay Esplanade -> Mainland East Lighthouse Headland
addWay('avenue', 9.0, 'Lake Gate Harbour Esplanade', [[-315, -14], [-16, -14], [16, -14], [195, -14], [265, -8], [445, 22], [620, 18], [820, -28], [1065, -84]]);

// Garden Boulevard (East-West axis across Lower Basin: Great Caravan Halt <-> Bazaar <-> Char-Bagh <-> Alph Bridges <-> East Slope)
addWay('avenue', 8.5, 'Garden Boulevard', [[-945, 155], [-760, 125], [-520, 120], [-140, 120], [-16, 120], [16, 120], [140, 120], [214, 120], [510, 120]]);
addWay('avenue', 7.5, 'Lower Harbour Cross Street', [[-520, 48], [-16, 48], [16, 48], [202, 48], [490, 72]]);
// (The old Upper Bazaar / Upper Alph cross streets at Z 180 now sit on the lower terraces: replaced by the terrace lanes below.)

// Theodiga Pilgrim & Barge-Portage Highway (matching xd.trail.0)
addWay('avenue', 8.0, 'Theodiga Pilgrim Highway', [[202, 48], [376, 70], [623, 50], [870, 30], [990, -4], [1160, -24]]);

// Formal Secondary Streets in Grand Bazaar (D5), Brocade/Lacquer Ward (D6), Caravan Halt & Iziz/Dasri Quarter (D7), & Upper Royal Villas (D10)
for (const bx of [-455, -355, -250, -145]) addWay('street', 5.5, `Bazaar North-South ${bx}`, [[bx, 48], [bx, 144]]);
for (const lx of [145, 280, 385, 495]) addWay('street', 5.5, `Alph Ward North-South ${lx}`, [[lx, lx < 200 ? 48 : 68], [lx, 144]]);

// Terraced amphitheatre lanes (2026-12-11, matches bake_erehwon_drawn_city_ground.py): each of the 3 lower tiers
// (Z 148..226, 26 m run, 23 m rise) and 3 upper tiers (Z 304..392, 29.3 m run, 27.8 m rise) carries a contour lane at
// its foot; one row of ORIGINAL XANADU houses lines its uphill side, fronts to the lake, each straddling the tier's
// 7.25 m sub-step on its own ~two-tall undercroft (street door on the lane, back door on the ledge behind).
const TERR_LANES = [];
const ssJs = (a, b, v) => { const t = Math.max(0, Math.min(1, (v - a) / (b - a))); return t * t * (3 - 2 * t); };
function terraceLatHalf(z) {
  if (z < 175) return 485;
  if (z < 325) return 485 - 175 * ssJs(175, 245, z);
  return 310 - 92 * ssJs(325, 400, z);
}
// the bake's tiers wander with the flanks' natural spurs: zf = Z - 0.5 * wave_flank(X)
const waveFlank = x => (12 * Math.sin(x / 66) + 6 * Math.cos(x / 32)) * ssJs(260, 340, Math.abs(x));
function alphXAt(z) {
  for (let i = 1; i < ALPH_PTS.length; i++) {
    const a = ALPH_PTS[i - 1], b = ALPH_PTS[i];
    if ((z - a[1]) * (z - b[1]) <= 0) return a[0] + (b[0] - a[0]) * (z - a[1]) / ((b[1] - a[1]) || 1);
  }
  return 230;
}
function laneLine(z, x0, x1) {
  const pts = [], n = Math.max(1, Math.ceil(Math.abs(x1 - x0) / 16));
  for (let i = 0; i <= n; i++) { const x = x0 + (x1 - x0) * i / n; pts.push([+x.toFixed(2), +(z + Math.max(0.5 * waveFlank(x), -2.0)).toFixed(2)]); }
  return pts;
}
for (let k = 0; k < 3; k++) TERR_LANES.push({ z: 148 + 26.0 * k + 2.4, tier: `L${k + 1}`, dMax: 16.2 });
for (let k = 0; k < 3; k++) TERR_LANES.push({ z: 304 + 29.333 * k + 2.4, tier: `U${k + 1}`, dMax: 18.2 });
for (const L of TERR_LANES) {
  const lat = Math.min(terraceLatHalf(L.z) - 55, 380); // (the bake terraces |X| < 392 only: the far flanks keep the smooth profile)
  const ax = alphXAt(L.z);
  // the West Bluff switchback's graded bench (bake: [-495,180] -> [-355,224], eased 16 m) cuts the lower west lanes' ends
  const swX = (L.z >= 172 && L.z <= 232) ? -495 + (Math.min(224, Math.max(180, L.z)) - 180) / 44 * 140 + 40 : -1e9;
  addWay('street', 4.0, `Terrace Lane ${L.tier} West`, laneLine(L.z, Math.max(-lat, swX), -29), { side: 1, terrace: L.tier, dMax: L.dMax });
  if (ax - 16 > 60) addWay('street', 4.0, `Terrace Lane ${L.tier} East`, laneLine(L.z, 29, Math.min(lat, ax - 16)), { side: 1, terrace: L.tier, dMax: L.dMax });
  if (lat > ax + 30) addWay('street', 4.0, `Terrace Lane ${L.tier} Alph East`, laneLine(L.z, ax + 16, lat), { side: 1, terrace: L.tier, dMax: L.dMax });
}
// Stair alleys straight up the tiers (the bake grades them through every lane's level: ~42 deg flights between lanes)
// (the alleys' graded flights blend over ~6 m either side on the 4 m ground grid: no house stands in that band)
for (const sx of [-300, -150, 150, 300]) { addWay('street', 3.5, `Terrace Stair Alley L ${sx}`, [[sx, 138], [sx, 226]], { alley: true }); addKeepRect(sx - 6.5, 146, sx + 6.5, 226); }
for (const sx of [-100, 100]) { addWay('street', 3.5, `Terrace Stair Alley U ${sx}`, [[sx, 298], [sx, 386]], { alley: true }); addKeepRect(sx - 6.5, 302, sx + 6.5, 392); }

// Great Caravan Halt & Iziz/Dasri Embassy Streets (D7)
addWay('avenue', 7.5, 'Caravan & Embassy North Road', [[-880, -58], [-620, -52], [-455, -52], [-455, 48]]);
addWay('street', 6.0, 'Fondaco & Embassy South Avenue', [[-885, 48], [-595, 48], [-520, 48]]);
addWay('street', 6.0, 'Caravan Serai South Road', [[-885, 235], [-735, 205], [-595, 168], [-495, 180]]);
for (const cx of [-885, -735, -595]) addWay('street', 5.5, `Caravan Cross ${cx}`, [[cx, -55], [cx, cx === -595 ? 168 : (cx === -735 ? 205 : 235)]]);

// Upper Plateau Royal Parterre & Badgir Villa Streets (D10, < 6° tableland south of Citadel)
addWay('avenue', 8.0, 'South March Imperial Avenue', [[0, 662], [0, 920], [18, 1180]]);
addWay('avenue', 7.0, 'Citadel South Glacis Esplanade', [[-430, 662], [0, 662], [440, 662]]);
for (const uz of [755, 845, 925]) addWay('street', 5.5, `Upper Royal Cross ${uz}`, [[-430, uz], [168, uz]]);
addWay('street', 5.5, 'Upper Royal East Cross', [[292, 662], [440, 662], [440, 860], [292, 860]]);
for (const ux of [-430, -295, -165, 165, 300, 440]) addWay('street', 5.5, `Upper Royal Lane ${ux}`, [[ux, 662], [ux, ux > 170 && ux < 295 ? 662 : 925]]);

// B. NEW ORGANIC HILLSIDE URBANISM (>= 10° Slopes: 7 Focal Squares, < 32° Bluff Switchbacks, Contour Branching, 0 Mini-Loops!)
const FOCAL_SQUARES = [
  { id: 'FS1', name: 'West Switchback Silk-Villa Court', cx: -405, cz: 355, r: 22, wealth: 'rich' },
  { id: 'FS2', name: 'Kubla Flank Fountain & Bath Square', cx: -745, cz: 525, r: 26, wealth: 'middle' },
  { id: 'FS3', name: 'Upper West Artisan Shrine Square', cx: -705, cz: 745, r: 22, wealth: 'middle' },
  { id: 'FS4', name: 'East Tea-Press & Pilgrim Square', cx: 595, cz: 228, r: 26, wealth: 'middle' },
  { id: 'FS5', name: 'East Kiln & Potters Terrace Square', cx: 715, cz: 555, r: 25, wealth: 'middle' },
  { id: 'FS6', name: 'Twin-Cone Mural Terrace Square', cx: 760, cz: 755, r: 22, wealth: 'poor' },
  { id: 'FS7', name: 'Prismatic Orders Upland Kora Plaza', cx: 685, cz: 985, r: 28, wealth: 'rich' },
];
for (const fs of FOCAL_SQUARES) addKeepOval(fs.cx, fs.cz, fs.r, fs.r);

// West Bluff Switchback (gentle zigzags across the 30° mid-bluff scarp, linking Bazaar -> Mid-Bluff -> FS1 -> Citadel West Glacis)
addWay('avenue', 6.0, 'West Bluff Switchback', [
  [-495, 180], [-355, 224], [-480, 282], [-335, 322], [-405, 355], [-285, 412], [-375, 468], [-250, 530], [-250, 662]
]);
// West Amphitheatre Organic Spine & Contour Branches (D13 -> FS2 -> FS3 -> D10)
addWay('avenue', 6.0, 'West Amphitheatre Spine', [
  [-735, 245], [-660, 340], [-795, 415], [-685, 475], [-745, 525], [-845, 610], [-705, 745], [-565, 845], [-430, 845]
]);
addWay('street', 4.8, 'West Contour Branch FS1-W', [[-405, 355], [-515, 375], [-610, 395]]);
addWay('street', 4.8, 'West Contour Branch FS2-W', [[-745, 525], [-865, 505], [-985, 490]]);
addWay('street', 4.8, 'West Contour Branch FS2-E', [[-745, 525], [-615, 535], [-505, 550]]);
addWay('street', 4.5, 'West Contour Branch FS2-SW', [[-745, 525], [-890, 585], [-1010, 625]]);
addWay('street', 4.8, 'West Contour Branch FS3-W', [[-705, 745], [-835, 760], [-950, 780]]);
addWay('street', 4.5, 'West Contour Branch FS3-S', [[-705, 745], [-685, 865], [-660, 965]]);

// Cliff-Cut State Prison Switchback Spur (D16 — graded rock-cut bench)
addWay('street', 5.0, 'Prison Cliff Spur', [[-880, -58], [-955, -78], [-1020, -96], [-1058, -112]]);

// East Bluff Switchback & Tea/Pilgrim Slope (D12 -> FS4 -> FS5 -> FS6 -> FS7)
addWay('avenue', 6.0, 'East Bluff Switchback', [
  [510, 120], [645, 152], [568, 192], [595, 228], [460, 242], [308, 228]
]);
addWay('street', 5.5, 'East Pilgrim Gate Connector', [[595, 228], [755, 175], [870, 30]]);
addWay('avenue', 6.0, 'East Amphitheatre Spine', [
  [595, 228], [715, 285], [590, 348], [725, 420], [635, 488], [715, 555], [835, 645], [760, 755], [685, 985], [440, 925]
]);
addWay('street', 4.8, 'East Contour Branch FS5-E', [[715, 555], [845, 535], [965, 520]]);
addWay('street', 4.8, 'East Contour Branch FS5-W', [[715, 555], [575, 548], [455, 558], [320, 565]]);
addWay('street', 4.5, 'East Contour Branch FS6-E', [[760, 755], [885, 775], [985, 800]]);
addWay('street', 4.8, 'East Contour Branch FS6-W', [[760, 755], [600, 755], [440, 755]]);
addWay('street', 4.8, 'Orders Upland Spur E', [[685, 985], [825, 1020], [920, 1065]]);
addWay('street', 4.8, 'Orders Upland Spur S', [[685, 985], [575, 1075], [475, 1135]]);

// South Caldera Apron Rural/Orchard Lanes (D17)
addWay('street', 4.8, 'South Orchard Contour West', [[0, 995], [-195, 1015], [-395, 1045]]);
addWay('street', 4.8, 'South Orchard Contour East', [[0, 995], [205, 1010], [415, 1035]]);


/* =========================================================================
   2. FOUR DEDICATED MULTI-TILE `8 m` PUBLIC & TEMPLE GARDENS + CITADEL RILLS
   ========================================================================= */
function buildTileableGarden(name, gx0, gz0, nc, nr, mode, skipFn) {
  // Reserve keep-out rectangle so street house-walkers never intrude on the 8m garden grid
  addKeepRect(gx0 - 7, gz0 - 7, gx0 + (nc - 1) * 8 + 7, gz0 + (nr - 1) * 8 + 7);
  const midC = Math.floor(nc / 2), midR = Math.floor(nr / 2);

  const publicCourts = [
    'xa_lily_pond', 'xa_plunge_pool', 'xa_pergola', 'xa_kiosk',
    'xa_brick_court', 'xa_cactus_court', 'xa_planters', 'xa_rill_jets'
  ];
  const bathCourts = [
    'xa_bath_pool', 'xa_stepped_tank', 'xa_plunge_pool', 'xa_lily_pond',
    'xa_pergola', 'xa_vault_pavilion', 'xa_planters', 'xa_rill_jets'
  ];
  const templeCourts = [
    'xa_garden_beds', 'xa_planters', 'xa_lily_pond', 'xa_stepped_tank',
    'xa_garden_beds', 'xa_kiosk', 'xa_pergola', 'xa_brick_court'
  ];
  const pool = mode === 'bath' ? bathCourts : (mode === 'temple' ? templeCourts : publicCourts);
  let ci = 0;

  // Compute smoothed grid elevations (quantised gently so water rills join cleanly)
  for (let r = 0; r < nr; r++) {
    for (let c = 0; c < nc; c++) {
      const x = gx0 + c * 8.0, z = gz0 + r * 8.0;
      if (skipFn && skipFn(x, z)) continue;
      let key = 'xa_parterre', ry = ((r + c) % 2) * (Math.PI * 0.5), v = (r + c) % 3;
      const onC = (c === midC), onR = (r === midR);

      if (onC && onR) {
        key = (mode === 'temple') ? 'xa_stepped_tank' : (mode === 'river' ? 'xa_baradari' : 'xa_star_court');
        v = mode === 'river' ? 2 : 1;
        ry = 0;
      } else if (c === Math.floor(nc * 0.25) && r === Math.floor(nr * 0.25)) {
        key = mode === 'temple' ? 'xa_stupa' : 'xa_baradari';
        v = (c + r) % 3;
        ry = 0;
      } else if (c === Math.floor(nc * 0.75) && r === Math.floor(nr * 0.75)) {
        key = mode === 'temple' ? 'xa_wheel_house' : 'xa_stepped_tank';
        v = 2;
        ry = 0;
      } else if (onC) {
        if (r === 0) { key = 'xa_rill_pool'; ry = 0; }
        else if (r === nr - 1) { key = mode === 'bath' ? 'xa_vault_pavilion' : 'xa_rill_fountain'; ry = Math.PI; }
        else {
          const dy = H(x, z + 8) - H(x, z);
          key = dy > 1.2 ? 'xa_rill_step' : (dy > 0.6 ? 'xa_rill_weir' : (r % 3 === 1 ? 'xa_rill_jets' : 'xa_rill'));
          ry = 0;
        }
      } else if (onR) {
        if (c === 0) { key = 'xa_rill_pool'; ry = Math.PI * 0.5; }
        else if (c === nc - 1) { key = 'xa_rill_pool'; ry = -Math.PI * 0.5; }
        else { key = 'xa_rill'; ry = Math.PI * 0.5; }
      } else if (r === 1 || r === nr - 2 || c === 1 || c === nc - 2) {
        key = 'xa_garden_walk';
        v = (r + c) % 2;
        ry = (r === 1 || r === nr - 2) ? Math.PI * 0.5 : 0;
      } else if ((r + c) % 2 === 0) {
        key = pool[ci % pool.length];
        ci++;
        v = (ci + r) % 3;
        ry = ((r * 3 + c) % 4) * (Math.PI * 0.5);
      } else {
        key = mode === 'temple' && ((r * c) % 3 === 0) ? 'xa_garden_beds' : 'xa_parterre';
        v = (r + c * 2) % 3;
      }

      const gr = lotGroundRange(x, z, ry, 8, 8);
      placeFixed(key, x, z, ry, {
        kit: 'xanadu-garden', v, w: 8, d: 8, h: 5,
        y: gr.lo + 0.12,
        kind: 'garden', pad: -0.15,
        extra: { garden: true, precinct: name }
      });
    }
  }

  // Continuous 8m perimeter screen walls & garden gates along north (-Z), south (+Z), west (-X) & east (+X) garden edges!
  const zNorth = gz0 - 4.8, zSouth = gz0 + (nr - 1) * 8.0 + 4.8;
  const gateCols = new Set([midC]);
  if (mode === 'temple' || mode === 'bath') gateCols.add(2);
  for (let c = 0; c < nc; c++) {
    const x = gx0 + c * 8.0;
    if (!(skipFn && skipFn(x, zNorth))) {
      if (gateCols.has(c)) {
        placeFixed('xa_garden_gate', x, zNorth, Math.PI, { kit: 'xanadu-garden', v: mode === 'temple' ? 2 : 0, kind: 'garden', pad: -0.1, extra: { garden: true, precinct: name } });
      } else {
        placeFixed('xa_screen_wall', x, zNorth, Math.PI, { kit: 'xanadu-garden', v: mode === 'temple' ? 1 : (c % 4 === 0 ? 2 : 0), w: 8, d: 1.8, kind: 'garden', pad: -0.1, extra: { garden: true, precinct: name } });
      }
    }
    if (!(skipFn && skipFn(x, zSouth))) {
      if (gateCols.has(c)) {
        placeFixed('xa_garden_gate', x, zSouth, 0, { kit: 'xanadu-garden', v: mode === 'bath' ? 1 : 2, kind: 'garden', pad: -0.1, extra: { garden: true, precinct: name } });
      } else {
        placeFixed('xa_screen_wall', x, zSouth, 0, { kit: 'xanadu-garden', v: mode === 'temple' ? 1 : 0, w: 8, d: 1.8, kind: 'garden', pad: -0.1, extra: { garden: true, precinct: name } });
      }
    }
  }
  const xWest = gx0 - 4.8, xEast = gx0 + (nc - 1) * 8.0 + 4.8;
  for (let r = 0; r < nr; r++) {
    const z = gz0 + r * 8.0;
    if (!(skipFn && skipFn(xWest, z))) {
      placeFixed('xa_screen_wall', xWest, z, -Math.PI * 0.5, { kit: 'xanadu-garden', v: mode === 'temple' ? 1 : 0, w: 8, d: 1.8, kind: 'garden', pad: -0.1, extra: { garden: true, precinct: name } });
    }
    if (!(skipFn && skipFn(xEast, z))) {
      placeFixed('xa_screen_wall', xEast, z, Math.PI * 0.5, { kit: 'xanadu-garden', v: mode === 'temple' ? 1 : 0, w: 8, d: 1.8, kind: 'garden', pad: -0.1, extra: { garden: true, precinct: name } });
    }
  }
}

// Central Sultan's Boulevard Rill Spine + Golden Way Axial Ceremonial Keep-Out (keeps random houses off the Palace Gate axis!)
addKeepRect(-11, -12, 11, 146);
addKeepRect(-26, 138, 26, 393); // (narrowed 2026-12-11: the terraces' houses press right up to the Golden Way stair)
for (let z = 0; z <= 128; z += 8) {
  let key = 'xa_rill', v = 2;
  if (z === 0) key = 'xa_rill_pool';
  else if (z === 48 || z === 120) { key = 'xa_star_court'; v = 0; }
  else if (z === 88) { key = 'xa_kiosk'; v = 0; }
  else if (z === 128) { key = 'xa_rill_jets'; v = 1; } // (was xa_gate_fall: its tall arch blocked the axial view of the Palace Gate)
  else if (z % 24 === 0) { key = 'xa_rill_jets'; v = 1; }
  placeFixed(key, 0, z, 0, { kit: 'xanadu-garden', v, w: 8, d: 8, y: H(0, z) + 0.08, kind: 'garden', pad: -0.15, extra: { garden: true } });
}

// 1A & 1B. Twin Public Pleasure Gardens of the Great Char-Bagh (flanking Sultan's Boulevard in D4)
buildTileableGarden('West Great Char-Bagh Public Garden', -124, 60, 12, 6, 'public');
buildTileableGarden('East Great Char-Bagh Public Garden', 36, 60, 12, 6, 'public');
buildTileableGarden('South-West Char-Bagh Lotus Garden', -124, 132, 11, 2, 'public');
buildTileableGarden('South-East Char-Bagh Baradari Garden', 44, 132, 11, 2, 'public');

// 2. Mid-Bluff Grand Bath & Public Hot-Pool Promenade Garden (D8 West, around xa_grand_bath rotated E-W so 62m depth sits flat on shelf!)
placeFixed('xa_grand_bath', -172, 268, Math.PI * 0.5, { kit: 'xanadu-garden', v: 0, kind: 'landmark' });
buildTileableGarden(
  'Public Bath & Hot-Pool Promenade Garden',
  -280, 244, 27, 6, 'bath',
  (x, z) => Math.abs(x - (-172)) < 50 && Math.abs(z - 268) < 38
);

// 3. Mid-Bluff Grand Temple, Ablution Kund & White Lily Physic Temple Garden (D8 East, around xa_grand_temple & xa_monastery_white)
placeFixed('xa_grand_temple', 148, 268, Math.PI, { kit: 'xanadu-garden', v: 0, kind: 'sacred' });
placeFixed('xa_monastery_white', 268, 268, -Math.PI * 0.5, { kit: 'xanadu-garden', v: 0, kind: 'sacred' });
buildTileableGarden(
  'Grand Temple & White Lily Physic Garden',
  52, 244, 23, 6, 'temple',
  (x, z) => (Math.abs(x - 148) < 42 && Math.abs(z - 268) < 40) || (Math.abs(x - 268) < 38 && Math.abs(z - 268) < 34) || alphDist(x, z) < 12 || (x < 92 && Math.abs(z - 282) < 8)
);

// 4. Upper Alph Stream Lotus, Baradari & Lhakhang Temple-River Garden (D10 East, X in [184, 272], Z in [684, 820])
placeFixed('xa_lhakhang', 228, 842, Math.PI, { kit: 'xanadu-garden', v: 1, kind: 'sacred' });
// Qiblai-style kora round the Lhakhang (its quarter's houses are the `qiblai_temple` pool): chortens either side,
// a prayer-wheel house and a kora arcade behind
placeFixed('qb_chorten', 196, 842, 0, { kit: 'qiblai', v: 0, kind: 'sacred' });
placeFixed('qb_chorten', 260, 842, 0, { kit: 'qiblai', v: 0, kind: 'sacred' });
placeFixed('qb_wheel_house', 228, 872, Math.PI, { kit: 'qiblai', v: 0, kind: 'sacred' });
placeFixed('qb_kora_arcade', 228, 888, Math.PI, { kit: 'qiblai', v: 0, kind: 'sacred' });
buildTileableGarden(
  'Upper Alph Lotus & Baradari River Garden',
  184, 684, 11, 16, 'river',
  (x, z) => alphDist(x, z) < 10
);


/* =========================================================================
   3. WALLED IZIZ & DASRI TRADE MISSION / EMBASSY COMPOUND (D7 East: X=-580..-470, Z=-42..+34)
   ========================================================================= */
addKeepRect(-590, -48, -462, 42);
// Monumental Dasri Bazaar Gate opening south onto Fondaco & Embassy South Avenue
placeFixed('ds_jabal_bazaar_gate', -526, 36, 0, { kit: 'dasri', v: 0, kind: 'civic', extra: { gate: true, district: 'Iziz-Dasri Embassy' } });
// Continuous 8m perimeter compound screen walls flanking the Dasri gate & outer sides
for (const wx of [-582, -574, -566, -558, -550, -542, -510, -502, -494, -486, -478, -470]) {
  placeFixed('xa_screen_wall', wx, 38, 0, { kit: 'xanadu-garden', v: 0, w: 8, d: 1.8, kind: 'garden', pad: -0.1, extra: { garden: true, district: 'Iziz-Dasri Embassy' } });
  placeFixed('xa_screen_wall', wx, -42, Math.PI, { kit: 'xanadu-garden', v: 1, w: 8, d: 1.8, kind: 'garden', pad: -0.1, extra: { garden: true, district: 'Iziz-Dasri Embassy' } });
}
for (let ez = -34; ez <= 30; ez += 8) {
  placeFixed('xa_screen_wall', -586, ez, -Math.PI * 0.5, { kit: 'xanadu-garden', v: 0, w: 8, d: 1.8, kind: 'garden', pad: -0.1, extra: { garden: true, district: 'Iziz-Dasri Embassy' } });
  placeFixed('xa_screen_wall', -466, ez, Math.PI * 0.5, { kit: 'xanadu-garden', v: 0, w: 8, d: 1.8, kind: 'garden', pad: -0.1, extra: { garden: true, district: 'Iziz-Dasri Embassy' } });
}
// West Wing: Dasri Trade Mission & Oasis Court (`dasri.glb`)
placeFixed('ds_jabal_mansion_stepped', -564, -14, Math.PI * 0.5, { kit: 'dasri', v: 0, kind: 'civic' });
placeFixed('ds_jabal_spice_khan', -564, 16, Math.PI * 0.5, { kit: 'dasri', v: 0, kind: 'trade' });
placeFixed('ds_jabal_call_tower', -580, 29, 0, { kit: 'dasri', v: 0, kind: 'civic' });
placeFixed('ds_vil_saqiya_well', -540, -24, 0, { kit: 'dasri', v: 0, kind: 'work' });
placeFixed('ds_vil_shade_loggia', -542, 12, 0, { kit: 'dasri', v: 0, kind: 'civic' });
// Shared Central Diplomatic Courtyard (`xa_garden_walk` -> `xa_star_court` -> `xa_rill` -> `xa_cactus_court` -> `xa_lily_pond`)
for (const [ek, ev, ez] of [['xa_garden_walk', 0, 22], ['xa_rill_jets', 1, 14], ['xa_star_court', 1, 6], ['xa_rill', 0, -2], ['xa_cactus_court', 0, -10], ['xa_lily_pond', 1, -18], ['xa_pergola', 0, -26]]) {
  placeFixed(ek, -526, ez, 0, { kit: 'xanadu-garden', v: ev, w: 8, d: 8, kind: 'garden', pad: -0.1, extra: { garden: true, district: 'Iziz-Dasri Embassy' } });
}
// East Wing: Iziz Trade Mission & Factor Chancery (`iziz-vernacular.glb`)
placeFixed('vern_factor_house', -488, -14, -Math.PI * 0.5, { kit: 'iziz-vernacular', v: 0, kind: 'civic' });
placeFixed('vern_merchant_tower', -476, -32, -Math.PI * 0.5, { kit: 'iziz-vernacular', v: 0, kind: 'civic' });
placeFixed('vern_warehouse', -488, 16, -Math.PI * 0.5, { kit: 'iziz-vernacular', v: 0, kind: 'trade' });
placeFixed('vern_shrine_small', -510, -28, 0, { kit: 'iziz-vernacular', v: 0, kind: 'sacred' });


/* =========================================================================
   4. WALLED IMPERIAL CITADEL (D9: ONLY WALLED PRECINCT IN EREHWON)
   ========================================================================= */
addKeepRect(-228, 390, 238, 658);
// Palace Gate on the X=0 Meridian facing North (-Z, ry = Math.PI) toward Golden Way, Bay Islet & Mount Abora
// (2026-12-11: north wall moved back to Z 404 so the gate stands on the level landing at the head of the terraced Golden Way)
placeFixed('xa_palace_gate', 0, 404, Math.PI, { kit: 'xanadu', v: 0, kind: 'military', extra: { gate: true } });

// Citadel Slate Perimeter Walls (`xa_slate_wall` w=16m, stepped edge-to-edge every 16m with ZERO gaps!) & Bastions
for (const [bx, bz] of [[-208, 404], [-112, 404], [112, 404], [208, 404], [208, 526], [208, 648], [112, 648], [-112, 648], [-208, 648], [-208, 526]]) {
  placeFixed('xa_slate_bastion', bx, bz, 0, { kit: 'xanadu-citadel', v: 0, kind: 'military', pad: -0.2 });
}
for (let wx = -192; wx <= 192; wx += 16) {
  if (Math.abs(wx) >= 22 && Math.abs(Math.abs(wx) - 112) > 6) {
    placeFixed('xa_slate_wall', wx, 404, Math.PI, { kit: 'xanadu-citadel', v: 0, kind: 'military', pad: -0.3 });
    placeFixed('xa_slate_wall', wx, 648, 0, { kit: 'xanadu-citadel', v: 0, kind: 'military', pad: -0.3 });
  }
}
placeFixed('xa_slate_gate', 0, 648, Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'military', extra: { gate: true } });
for (let wz = 414; wz <= 638; wz += 16) {
  if (Math.abs(wz - 526) > 6) {
    placeFixed('xa_slate_wall', -208, wz, -Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'military', pad: -0.3 });
    placeFixed('xa_slate_wall', 208, wz, Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'military', pad: -0.3 });
  }
}

// Monumental Citadel Palaces, Court Mint, Ministries & Envoys' Extraterritorial Terrace
placeFixed('xa_cit_palace', 0, 552, Math.PI, { kit: 'xanadu-citadel', v: 0, kind: 'landmark' });
placeFixed('xa_pleasure_dome', -128, 476, 0, { kit: 'xanadu-garden', v: 0, kind: 'landmark' });
placeFixed('xa_cit_temple', -122, 594, 0, { kit: 'xanadu-citadel', v: 0, kind: 'sacred' });
placeFixed('xa_cit_envoys', -180, 565, Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'civic' });
placeFixed('xa_cit_barracks', -180, 616, Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'military' });
placeFixed('xa_cit_treasurer', 98, 438, -Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'civic' });
placeFixed('xa_mint_hall', 166, 492, -Math.PI * 0.5, { kit: 'xanadu-garden', v: 0, kind: 'work' });
placeFixed('xa_cit_mines', 166, 428, 0, { kit: 'xanadu-citadel', v: 0, kind: 'civic' });
placeFixed('xa_cit_chancellor', 92, 514, -Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'civic' });
placeFixed('xa_cit_vizier', 104, 594, -Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'civic' });
placeFixed('xa_cit_kitchens', 174, 578, -Math.PI * 0.5, { kit: 'xanadu-citadel', v: 0, kind: 'work' });
placeFixed('xa_generator', 174, 622, 0, { kit: 'xanadu', v: 0, kind: 'work' });

// Contiguous edge-to-edge 8m Citadel Palace Rill & Royal Parterre Gardens (keeping Palace Gate walk X=-12..+12 and Court Mint yard open!)
for (let gz = 420; gz <= 476; gz += 8) {
  for (let gx = -64; gx <= 64; gx += 8) {
    if (Math.abs(gx) <= 8) continue; // open 18m ceremonial walk straight from Palace Gate (0,404) -> Walk 1 goal (0,418) -> Throne Dais (0,492)
    let gk = 'xa_parterre', gv = (Math.abs(gx + gz) / 8) % 3, gry = 0;
    if (Math.abs(gx) === 40 && gz === 444) { gk = 'xa_baradari'; gv = gx < 0 ? 1 : 2; }
    else if (Math.abs(gx) === 40) { gk = 'xa_rill'; gry = 0; }
    else if (gz === 444) { gk = 'xa_rill'; gry = Math.PI * 0.5; }
    else if (Math.abs(gx) === 24 && (gz === 428 || gz === 468)) { gk = 'xa_star_court'; gv = 1; }
    else if (Math.abs(gx) === 56 && (gz === 428 || gz === 468)) { gk = 'xa_lily_pond'; gv = 0; }
    else if (gz === 420 || gz === 476 || Math.abs(gx) === 16 || Math.abs(gx) === 64) {
      gk = 'xa_garden_walk';
      gry = (gz === 420 || gz === 476) ? Math.PI * 0.5 : 0;
    }
    placeFixed(gk, gx, gz, gry, { kit: 'xanadu-garden', v: gv, w: 8, d: 8, kind: 'garden', pad: -0.15, extra: { garden: true, precinct: 'Citadel Royal Parterre' } });
  }
}


/* =========================================================================
   5. OFFSHORE BAY ISLET, WATERFRONT HARBOUR, GUILDS, CARAVAN HALT & BRIDGES
   ========================================================================= */

// D1. Pleasure Dome of the Bay Islet (-20, -560)
addKeepOval(-20, -560, 92, 74);
placeFixed('xa_pleasure_dome_bay', -20, -564, 0, { kit: 'xanadu-garden', v: 0, y: 7.05, kind: 'landmark' });
placeFixed('xa_ghat', -20, -497, Math.PI, { kit: 'xanadu', v: 0, y: 0.35, kind: 'civic' });
placeFixed('xa_teahouse', -62, -552, Math.PI * 0.4, { kit: 'xanadu', v: 1, kind: 'trade' });
placeFixed('xa_baradari', 24, -552, -Math.PI * 0.4, { kit: 'xanadu-garden', v: 2, kind: 'garden', extra: { garden: true } });

// D2 & D3. Lake Gate Quays, Customs Harbour, Dockyard & Mainland East Lighthouse Headland
for (const qx of [-260, -175, -85, 0, 85, 170]) {
  placeFixed(qx === 0 ? 'xa_harbour_quay' : 'xa_quay', qx, -29, Math.PI, { kit: 'xanadu', v: Math.abs(qx) % 3, y: qx === 0 ? 2.4 : 0, kind: 'civic' });
}
placeFixed('xa_customs_house', -78, 12, Math.PI, { kit: 'xanadu', v: 0, kind: 'civic' });
placeFixed('xa_governor', 82, 12, Math.PI, { kit: 'xanadu', v: 0, kind: 'civic' });
placeFixed('xa_harbour_warehouse', -172, 14, Math.PI, { kit: 'xanadu-garden', v: 0, kind: 'trade' });
placeFixed('xa_fermentary', -255, 14, Math.PI, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_warehouse', 152, 14, Math.PI, { kit: 'xanadu', v: 1, kind: 'trade' });

// East Dockyard, Fishery Cove & Lighthouse Headland (D3 — placed cleanly lakeside of Lake Gate Harbour Esplanade)
placeFixed('xa_drydock', 345, -34, Math.PI, { kit: 'xanadu', v: 0, y: 1.6, kind: 'work' });
placeFixed('xa_slipway', 415, -18, Math.PI, { kit: 'xanadu', v: 0, y: 1.4, kind: 'work' });
placeFixed('xa_boatshed', 475, -8, Math.PI, { kit: 'xanadu', v: 0, y: 1.8, kind: 'work' });
placeFixed('xa_harbour_warehouse', 445, 42, Math.PI, { kit: 'xanadu-garden', v: 1, kind: 'trade' });
placeFixed('xa_net_loft', 565, -8, Math.PI, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_fish_racks', 615, -6, Math.PI, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_fish_racks', 645, -10, Math.PI, { kit: 'xanadu', v: 1, kind: 'work' });
placeFixed('xa_lighthouse', 1095, -98, Math.PI * 0.85, { kit: 'xanadu', v: 0, kind: 'landmark' });

// Watercraft Fleet (`boats` array seated directly on Lake Erehwon water y = 0.0 over -520.0 m)
boats.push(
  { id: 'er:boat:royal', kit: 'xanadu', key: 'xa_barge', v: 0, x: -20, z: -484, ry: Math.PI * 0.5, y: 0.15 },
  { id: 'er:boat:barge1', kit: 'xanadu', key: 'xa_lake_barge', v: 0, x: -175, z: -46, ry: Math.PI * 0.48, y: 0.12 },
  { id: 'er:boat:barge2', kit: 'xanadu', key: 'xa_lake_barge', v: 1, x: 85, z: -46, ry: -Math.PI * 0.52, y: 0.12 },
  { id: 'er:boat:launch1', kit: 'xanadu', key: 'xa_launch', v: 0, x: -42, z: -38, ry: 0.15, y: 0.10 },
  { id: 'er:boat:launch2', kit: 'xanadu', key: 'xa_launch', v: 1, x: 42, z: -38, ry: -0.15, y: 0.10 },
  { id: 'er:boat:launch3', kit: 'xanadu', key: 'xa_launch', v: 0, x: 12, z: -240, ry: 0.04, y: 0.10 },
  { id: 'er:boat:dug1', kit: 'xanadu', key: 'xa_dugout', v: 0, x: 595, z: -14, ry: 0.3, y: 0.08 },
  { id: 'er:boat:dug2', kit: 'xanadu', key: 'xa_dugout', v: 1, x: 625, z: -18, ry: -0.2, y: 0.08 },
  { id: 'er:boat:dug3', kit: 'xanadu', key: 'xa_dugout', v: 0, x: 655, z: -22, ry: 0.1, y: 0.08 }
);

// Alph Stream Bridges (`xa_bridge`, local Z spans along road direction across the N-S stream -> ry = Math.PI * 0.5!)
for (const [bid, bx, bz] of [['harbour', 196, -16], ['lower', 202, 48], ['garden', 214, 120], ['midbluff', 252, 282]]) {
  placeFixed('xa_bridge', bx, bz, Math.PI * 0.5, {
    kit: 'xanadu', v: 2, w: 13, d: 20, h: 3,
    y: H(bx - 12, bz) + 0.35,
    kind: 'infrastructure', pad: -0.5,
    extra: { bridge: true, id: `er:bridge:${bid}` }
  });
}

// D5. Grand Bazaar, Goldsmiths' Row (300), Spicers, Alchemists, Masons & Musical Banks
placeFixed('xa_guild_gold', -202, 86, 0, { kit: 'xanadu-garden', v: 0, kind: 'trade' });
placeFixed('xa_guild_spicer', -398, 86, 0, { kit: 'xanadu-garden', v: 0, kind: 'trade' });
placeFixed('xa_guild_alch', -302, 86, 0, { kit: 'xanadu-garden', v: 0, kind: 'trade' });
placeFixed('xa_guild_mason', -362, 800, 0, { kit: 'xanadu-garden', v: 0, kind: 'trade' }); // (moved off the new lower terraces: the masons keep the Citadel, on the Upper Royal tableland)
placeFixed('xa_shops_palopo', -202, 136, Math.PI, { kit: 'xanadu-garden', v: 0, kind: 'trade' }); // Musical Banks Arcade
placeFixed('xa_smithy', -302, 136, Math.PI, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_generator', -485, 86, 0, { kit: 'xanadu', v: 1, kind: 'work' });

// D6. Alph Stream Silk-Brocade (200), Reeling, Dye Works & Lacquerers' Quarter (60)
placeFixed('xa_dye_works', 238, 76, 0, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_watermill', 224, 136, -Math.PI * 0.5, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_loom_house', 325, 92, 0, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_loom_house', 325, 136, Math.PI, { kit: 'xanadu', v: 1, kind: 'work' });
placeFixed('xa_reeling_house', 432, 96, 0, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_lacquer_works', 432, 136, Math.PI, { kit: 'xanadu-garden', v: 0, kind: 'work' });
placeFixed('xa_lacquer_works', 468, 136, Math.PI, { kit: 'xanadu-garden', v: 1, kind: 'work' });

// D7. Great Caravan Halt & Three Chartered Houses' Fondacos (Two Horns, Golden Tears, Rare Devisers)
placeFixed('xa_caravanserai', -810, 84, 0, { kit: 'xanadu', v: 0, kind: 'trade' });
placeFixed('xa_serai', -810, 174, Math.PI, { kit: 'xanadu-garden', v: 0, kind: 'trade' });
placeFixed('xa_beast_stable', -852, 174, Math.PI, { kit: 'xanadu-garden', v: 0, kind: 'work' });
placeFixed('xa_granary', -768, 174, Math.PI, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_corral', -852, 14, 0, { kit: 'xanadu', v: 0, kind: 'work' });
// Three Chartered Houses' Walled Fondacos (between X=-735 and X=-595, Z=-40..+35)
placeFixed('xa_rich_a_badgir', -702, -4, 0, { kit: 'xanadu-garden', v: 0, kind: 'trade' }); // Two Horns Fondaco (`horns.erehwon`)
placeFixed('xa_rich_c_badgir', -632, -4, 0, { kit: 'xanadu-garden', v: 0, kind: 'trade' }); // Golden Tears Fondaco (`tears.erehwon`)
placeFixed('xa_guild_mine', -668, 96, 0, { kit: 'xanadu-garden', v: 0, kind: 'trade' });    // Rare Devisers Fondaco (`devisers.erehwon`)

// D7b. Scrap Xanadu Artificers' District (2026-12-11): the Rare Devisers' salvage-wrights, tinkers and glint-smiths along
// Caravan Cross -735 between the Fondaco & Embassy South Avenue (Z 48) and the Caravan Serai road; its houses are the
// `scrap_artificer` pool (SCRAP_DISTRICT) and these its halls, stores and landmark tower
placeFixed('xa_scrap_guild_salvage', -762, 82, Math.PI * 0.5, { kit: 'xanadu-scrap', v: 0, kind: 'work', extra: { district: 'Scrap Artificers' } });
placeFixed('xa_scrap_tower', -759, 112, 0, { kit: 'xanadu-scrap', v: 1, kind: 'civic', extra: { district: 'Scrap Artificers' } });
placeFixed('xa_scrap_bazaar', -760, 148, Math.PI * 0.5, { kit: 'xanadu-scrap', v: 0, kind: 'trade', extra: { district: 'Scrap Artificers' } });
placeFixed('xa_scrap_guild_hall', -711, 74, -Math.PI * 0.5, { kit: 'xanadu-scrap', v: 0, kind: 'civic', extra: { district: 'Scrap Artificers' } });
placeFixed('xa_scrap_store', -712, 106, -Math.PI * 0.5, { kit: 'xanadu-scrap', v: 1, kind: 'trade', extra: { district: 'Scrap Artificers' } });
placeFixed('xa_scrap_silos', -711, 146, 0, { kit: 'xanadu-scrap', v: 0, kind: 'work', extra: { district: 'Scrap Artificers' } });

// D11–D17. Organic Hillside Focal Square Anchors (FS1–FS7, all seated in clear plaza sectors off radial roads) & State Prison (D16)
placeFixed('xa_prison', -1088, -134, 0.25, { kit: 'xanadu-garden', v: 0, kind: 'military' });
placeFixed('xa_quarry_yard', -1025, -24, 0.4, { kit: 'xanadu', v: 0, kind: 'work' });

// FS1: West Switchback Silk-Villa Court (-405, 355)
placeFixed('xa_teahouse', -424, 326, 0, { kit: 'xanadu', v: 0, kind: 'trade' });
placeFixed('xa_wayside_shrine', -405, 378, Math.PI, { kit: 'xanadu', v: 0, kind: 'sacred' });
// FS2: Kubla Flank Fountain & Bath Square (-745, 525)
placeFixed('xa_bath', -745, 480, 0, { kit: 'xanadu', v: 1, kind: 'civic' });
placeFixed('xa_shops', -705, 566, Math.PI, { kit: 'xanadu', v: 0, kind: 'trade' });
placeFixed('xa_wayside_shrine', -736, 560, Math.PI, { kit: 'xanadu', v: 1, kind: 'sacred' });
// FS3: Upper West Artisan Shrine Square (-705, 745)
placeFixed('xa_temple_chapel', -705, 708, 0, { kit: 'xanadu-temples', v: 1, kind: 'sacred' });
placeFixed('xa_teahouse', -666, 725, -Math.PI * 0.5, { kit: 'xanadu', v: 2, kind: 'trade' });
// FS4: East Tea-Press & Pilgrim Square (595, 228)
placeFixed('xa_tea_factory', 588, 284, Math.PI, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_teahouse', 632, 284, Math.PI, { kit: 'xanadu', v: 1, kind: 'trade' });
placeFixed('xa_wayside_shrine', 562, 228, Math.PI * 0.5, { kit: 'xanadu', v: 2, kind: 'sacred' });
// FS5: East Kiln & Potters' Terrace Square (715, 555)
placeFixed('xa_kiln_yard', 715, 512, 0, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_bath', 676, 598, Math.PI, { kit: 'xanadu', v: 0, kind: 'civic' });
// FS6: Twin-Cone Mural Terrace Square (760, 755)
placeFixed('xa_temple_palopo', 722, 716, 0, { kit: 'xanadu-garden', v: 0, kind: 'sacred' });
// FS7: Prismatic Orders' Upland Kora Plaza (685, 985)
placeFixed('xa_monastery_violet', 638, 932, 0, { kit: 'xanadu-garden', v: 0, kind: 'sacred' });
placeFixed('xa_monastery', 748, 952, -Math.PI * 0.5, { kit: 'xanadu-garden', v: 1, kind: 'sacred' });
placeFixed('xa_temple_town', 748, 1048, -Math.PI * 0.5, { kit: 'xanadu-temples', v: 2, kind: 'sacred' });
placeFixed('xa_wheel_house', 685, 1024, Math.PI, { kit: 'xanadu-garden', v: 0, kind: 'sacred' });
// the Orders' Qiblai-style kora: a chorten between the two monasteries and a pilgrims' hostel west of the plaza
placeFixed('qb_chorten', 690, 946, 0, { kit: 'qiblai', v: 0, kind: 'sacred' });
placeFixed('qb_hostel', 606, 996, Math.PI * 0.5, { kit: 'qiblai', v: 0, kind: 'civic' });

// D17. South Caldera Apron Orchards, Saffron Houses, Apiaries & Windmills
for (const [ox, oz] of [[-320, 1075], [-160, 1055], [160, 1050], [320, 1070]]) {
  placeFixed('xa_orchard_plot', ox, oz, 0, { kit: 'xanadu', v: Math.abs(ox) % 2, kind: 'work' });
}
placeFixed('xa_saffron_house', -240, 1050, 0, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_apiary', 240, 1045, 0, { kit: 'xanadu', v: 0, kind: 'work' });
placeFixed('xa_dairy', -85, 1055, 0, { kit: 'xanadu-garden', v: 0, kind: 'work' });
placeFixed('xa_windmill', 95, 1060, 0, { kit: 'xanadu', v: 0, kind: 'work' });


/* =========================================================================
   6. FRONTAGE STREET WALKER: FORMAL BASINS vs ORGANIC HILLSIDE URBANISM
   ========================================================================= */
const HOUSE_POOLS = {
  upper_royal: [
    { key: 'xa_rich_a_badgir', kit: 'xanadu-garden', wealth: 'rich', big: true, hh: 36 },
    { key: 'xa_rich_a_palopo', kit: 'xanadu-garden', wealth: 'rich', big: true, hh: 32 },
    { key: 'xa_rich_a', kit: 'xanadu', wealth: 'rich', big: true, hh: 30 },
    { key: 'xa_rich_b', kit: 'xanadu', wealth: 'rich', big: true, hh: 34 },
    { key: 'xa_rich_c', kit: 'xanadu', wealth: 'rich', big: true, hh: 30 },
    { key: 'xa_andean_rich', kit: 'xanadu', wealth: 'rich', big: true, hh: 32 },
    { key: 'xa_house_turk_b', kit: 'xanadu', wealth: 'rich', big: false, hh: 26 },
    { key: 'xa_house_turk_a', kit: 'xanadu', wealth: 'rich', big: false, hh: 26 },
  ],
  bazaar_trade: [
    { key: 'xa_shops', kit: 'xanadu', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_shop_turk_a', kit: 'xanadu', wealth: 'middle', big: false, hh: 24 },
    { key: 'xa_shop_turk_b', kit: 'xanadu', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_house_turk_a', kit: 'xanadu', wealth: 'middle', big: false, hh: 26 },
    { key: 'xa_house_turk_b', kit: 'xanadu', wealth: 'middle', big: false, hh: 26 },
    { key: 'xa_shops_palopo', kit: 'xanadu-garden', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_workshop', kit: 'xanadu', wealth: 'middle', big: false, hh: 20 },
  ],
  hill_villa: [
    { key: 'xa_andean_rich', kit: 'xanadu', wealth: 'rich', big: true, hh: 30 },
    { key: 'xa_rich_c', kit: 'xanadu', wealth: 'rich', big: true, hh: 28 },
    { key: 'xa_house_turk_a', kit: 'xanadu', wealth: 'rich', big: false, hh: 24 },
    { key: 'xa_house_turk_b', kit: 'xanadu', wealth: 'rich', big: false, hh: 24 },
    { key: 'xa_mid_c', kit: 'xanadu', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_atl_rich', kit: 'xanadu-atitlan', wealth: 'rich', atl: true, hh: 24 },
  ],
  hill_artisan: [
    { key: 'xa_atl_middle', kit: 'xanadu-atitlan', wealth: 'middle', atl: true, hh: 20 },
    { key: 'xa_atl_poor', kit: 'xanadu-atitlan', wealth: 'poor', atl: true, hh: 16 },
    { key: 'xa_andean_poor', kit: 'xanadu', wealth: 'poor', big: false, hh: 18 },
    { key: 'xa_poor_c', kit: 'xanadu', wealth: 'poor', big: false, hh: 16 },
    { key: 'xa_mid_c', kit: 'xanadu', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_shop_turk_a', kit: 'xanadu', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_mid_b', kit: 'xanadu', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_andean_mid', kit: 'xanadu', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_mid_a', kit: 'xanadu', wealth: 'middle', big: false, hh: 20 },
    { key: 'xa_mid_b', kit: 'xanadu', wealth: 'middle', big: false, hh: 22 },
    { key: 'xa_poor_a', kit: 'xanadu', wealth: 'poor', big: false, hh: 18 },
    { key: 'xa_poor_b', kit: 'xanadu', wealth: 'poor', big: false, hh: 18 },
  ],
  // Qiblai-style quarters round Erehwon's temple districts (the Lhakhang river-temple and the Prismatic Orders' kora)
  qiblai_temple: [
    { key: 'qb_row_poor', kit: 'qiblai', wealth: 'poor', big: false, hh: 14 },
    { key: 'qb_row_mid', kit: 'qiblai', wealth: 'middle', big: false, hh: 20 },
    { key: 'qb_row_mid', kit: 'qiblai', wealth: 'middle', big: false, hh: 20 },
    { key: 'qb_corner_house', kit: 'qiblai', wealth: 'middle', big: false, hh: 22 },
    { key: 'qb_row_rich', kit: 'qiblai', wealth: 'rich', big: false, hh: 24 },
    { key: 'qb_shop_row', kit: 'qiblai', wealth: 'middle', big: false, hh: 20 },
    { key: 'qb_court_house', kit: 'qiblai', wealth: 'rich', big: true, hh: 34 },
  ],
  // the Scrap Xanadu Artificers' District beside the Rare Devisers' fondaco (D7)
  scrap_artificer: [
    { key: 'xa_scrap_house', kit: 'xanadu-scrap', wealth: 'middle', big: false, hh: 18 },
    { key: 'xa_scrap_house', kit: 'xanadu-scrap', wealth: 'middle', big: false, hh: 18 },
    { key: 'xa_scrap_row', kit: 'xanadu-scrap', wealth: 'middle', big: false, hh: 26 },
    { key: 'xa_scrap_glint', kit: 'xanadu-scrap', wealth: 'poor', big: false, hh: 14 },
    { key: 'xa_scrap_row', kit: 'xanadu-scrap', wealth: 'middle', big: false, hh: 26 },
    { key: 'xa_scrap_glint', kit: 'xanadu-scrap', wealth: 'poor', big: false, hh: 14 },
    { key: 'xa_scrap_tank_house', kit: 'xanadu-scrap', wealth: 'poor', big: false, hh: 10 },
    { key: 'xa_scrap_hull', kit: 'xanadu-scrap', wealth: 'poor', big: false, hh: 8 },
  ],
};
// terrace rows: original Xanadu houses with ~two-tall undercrofts, <= 16 m deep on the lower tiers, <= 18 m above
const TERRACE_POOL_LO = [
  ['xa_poor_c', 'poor', 16, 3], ['xa_poor_b', 'poor', 18, 2], ['xa_poor_a', 'poor', 18, 2], ['xa_andean_poor', 'poor', 18, 2],
  ['xa_mid_a', 'middle', 22, 4], ['xa_mid_c', 'middle', 24, 3], ['xa_andean_mid', 'middle', 24, 3],
];
const TERRACE_POOL_UP = [
  ['xa_poor_c', 'poor', 16, 1], ['xa_poor_b', 'poor', 18, 1], ['xa_andean_poor', 'poor', 18, 1],
  ['xa_mid_a', 'middle', 22, 3], ['xa_mid_c', 'middle', 24, 4], ['xa_andean_mid', 'middle', 24, 4],
  ['xa_house_turk_b', 'rich', 26, 3], ['xa_shop_turk_b', 'middle', 22, 1],
];
function pickTerrace(rng, wy) {
  const pool = (wy.terrace[0] === 'U' ? TERRACE_POOL_UP : TERRACE_POOL_LO).filter(e => dimOf('xanadu', e[0]).d <= wy.dMax);
  let r = rng.next() * pool.reduce((a, e) => a + e[3], 0);
  for (const e of pool) { r -= e[3]; if (r <= 0) return { key: e[0], kit: 'xanadu', wealth: e[1], big: false, hh: e[2] }; }
  const e = pool[0];
  return { key: e[0], kit: 'xanadu', wealth: e[1], big: false, hh: e[2] };
}
const QB_TEMPLE_QUARTERS = [{ x: 228, z: 812, r: 150 }, { x: 690, z: 985, r: 175 }];
const SCRAP_DISTRICT = { x0: -800, x1: -688, z0: 52, z1: 176 };
// Atitlan rows only on the lake shore and the steep bluff switchbacks (the owner, 2026-12-11)
function atlAllowed(x, z, tag) {
  return (H(x, z) < 12.0 && z < 80) || /Bluff Switchback|Prison/.test(tag || '');
}

function districtPool(x, z) {
  if (x > SCRAP_DISTRICT.x0 && x < SCRAP_DISTRICT.x1 && z > SCRAP_DISTRICT.z0 && z < SCRAP_DISTRICT.z1) return 'scrap_artificer';
  for (const Q of QB_TEMPLE_QUARTERS) if (Math.hypot(x - Q.x, z - Q.z) < Q.r) return 'qiblai_temple';
  if (z > 655 && Math.abs(x) < 465) return 'upper_royal';
  if (z < 215 && x > -900 && x < 525) return 'bazaar_trade';
  if (Math.abs(x) < 560 && z >= 215 && z <= 655) return 'hill_villa';
  if (z > 900 && x > 465) return 'hill_villa';
  return 'hill_artisan';
}

function pickHouse(rng, x, z, sl, rowPass, tag) {
  const pName = districtPool(x, z);
  const slDeg = Math.atan(sl) * 180 / Math.PI;
  const atlOK = atlAllowed(x, z, tag) && pName !== 'qiblai_temple' && pName !== 'scrap_artificer';
  // the lake shore: a share of painted Atitlan rows among the harbour's Xanadu houses
  if (atlOK && !/Bluff Switchback|Prison/.test(tag || '') && slDeg < 17.5 && rng.next() < 0.35) {
    const r0 = rng.next();
    if (r0 < 0.2) return { key: 'xa_atl_rich', kit: 'xanadu-atitlan', wealth: 'rich', atl: true, hh: 24 };
    if (r0 < 0.7) return { key: 'xa_atl_middle', kit: 'xanadu-atitlan', wealth: 'middle', atl: true, hh: 20 };
    return { key: 'xa_atl_poor', kit: 'xanadu-atitlan', wealth: 'poor', atl: true, hh: 16 };
  }
  if (slDeg >= 17.5 && !atlOK && pName !== 'qiblai_temple' && pName !== 'scrap_artificer') {
    // steep ground away from the shore and the switchbacks: compact Xanadu houses on their own undercrofts
    const steep = ['xa_poor_c', 'xa_poor_b', 'xa_mid_a', 'xa_andean_poor', 'xa_poor_a', 'xa_mid_c'];
    const k = steep[Math.floor(rng.next() * steep.length)];
    return { key: k, kit: 'xanadu', wealth: /poor/.test(k) ? 'poor' : 'middle', big: false, hh: /poor/.test(k) ? 18 : 22 };
  }
  // NEW ORGANIC SLOPE RULES:
  //   • On steep >= 17 deg slopes: strongly favor stepped Atitlan masonry rows (`xa_atl_*`)!
  //   • On 10..17 deg slopes: forbid `big` (>24 m) courtyard mansions (`levelBig` rule!), use slope-sunk regular houses & Atitlan rows!
  //   • On < 10 deg benches/saddles: allow `big` badgir/courtyard villas and guild townhouses!
  if (slDeg >= 17.5 && atlOK) {
    const r = rng.next();
    if (pName === 'hill_villa' || r < 0.22) return { key: 'xa_atl_rich', kit: 'xanadu-atitlan', wealth: 'rich', atl: true, hh: 24 };
    if (r < 0.72) return { key: 'xa_atl_middle', kit: 'xanadu-atitlan', wealth: 'middle', atl: true, hh: 20 };
    return { key: 'xa_atl_poor', kit: 'xanadu-atitlan', wealth: 'poor', atl: true, hh: 16 };
  }
  const pool = HOUSE_POOLS[pName].filter(item => !(slDeg >= 10.5 && item.big) && !(rowPass === 1 && item.big) && !(item.atl && !atlOK));
  const cands = pool.length ? pool : HOUSE_POOLS.hill_artisan;
  return cands[Math.floor(rng.next() * cands.length)];
}

function canStandHouse(x, z, ry, w, d, isAtl, terr) {
  if (x < -1120 || x > 1050 || z < -120 || z > 1150) return false;
  // Never encroach on Lake Erehwon shore (< 3.2 m over -520 m lake) or Alph Stream (< 10 m)
  const gr = lotGroundRange(x, z, ry, w, d);
  if (gr.lo < 1.8) return false;
  if (gr.span > (terr ? terr.span : (isAtl ? 11.5 : 10.5))) return false;
  if (alphDist(x, z) < Math.max(w, d) * 0.5 + 7.5) return false;
  if (inKeepZone(x, z, w, d)) return false;
  if (hitsWay(x, z, ry, w, d, terr ? terr.wayPad : (isAtl ? 1.85 : 2.65))) return false;
  const obb = obbMake(x, z, ry, w, d, terr ? 0.12 : isAtl ? 0.04 : 0.48);
  for (const P of placed) {
    if (obbOverlap(obb, P.obb)) return false;
  }
  return true;
}

function pointOnWayAt(pts, cum, s) {
  const tot = cum[cum.length - 1];
  if (s < 0 || s > tot) return null;
  let lo = 0, hi = cum.length - 1;
  while (hi - lo > 1) {
    const mid = (lo + hi) >> 1;
    if (cum[mid] <= s) lo = mid; else hi = mid;
  }
  const segLen = Math.max(1e-6, cum[hi] - cum[lo]);
  const t = (s - cum[lo]) / segLen;
  const a = pts[lo], b = pts[hi];
  return {
    wx: a[0] + (b[0] - a[0]) * t,
    wz: a[1] + (b[1] - a[1]) * t,
    tx: (b[0] - a[0]) / segLen,
    tz: (b[1] - a[1]) / segLen
  };
}

let totalPeople = 4200; // Citadel (1,200) + Dome (260) + Guild/Harbour/Caravan live-in crews (~2,740)
const TARGET_PEOPLE = 35000;
let houseSeq = 0;

// the terrace lanes fill first so the amphitheatre is always built-up before the population cap is reached
const WAY_ORDER = ways.map((w, i) => i).sort((a, b) => (ways[b].terrace ? 1 : 0) - (ways[a].terrace ? 1 : 0) || a - b);
for (let rowPass = 0; rowPass < 2; rowPass++) {
  for (const wi of WAY_ORDER) {
    if (totalPeople >= TARGET_PEOPLE) break;
    const wy = ways[wi];
    if (/Golden Way|Prison Cliff|Esplanade/.test(wy.tag) && rowPass === 1) continue;
    if (/Golden Way/.test(wy.tag) || wy.alley) continue;
    if (wy.terrace && rowPass === 1) continue; // one row a terrace bench (the next lane is right behind it)
    const rng = KRAND.stream(KRAND.child(SEED, `erway:${wi}:r${rowPass}`));
    const pts = wy.pts;
    const cum = [0];
    for (let i = 1; i < pts.length; i++) {
      cum.push(cum[i - 1] + Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]));
    }
    const totLen = cum[cum.length - 1];
    for (const side of [-1, 1]) {
      if (totalPeople >= TARGET_PEOPLE) break;
      if (wy.side && side !== wy.side) continue;
      let cursor = 4.0;
      while (cursor < totLen - 4.0) {
        if (totalPeople >= TARGET_PEOPLE) break;
        const probe = pointOnWayAt(pts, cum, cursor + 3.0);
        if (!probe) break;
        const pnx = -probe.tz * side, pnz = probe.tx * side;
        const sl = slopeAt(probe.wx + pnx * 10, probe.wz + pnz * 10, 5);
        // terrace benches: one row of original Xanadu houses straddling the tier's sub-step
        const pick = wy.terrace ? pickTerrace(rng, wy) : pickHouse(rng, probe.wx + pnx * 12, probe.wz + pnz * 12, sl, rowPass, wy.tag);
        const D = dimOf(pick.kit, pick.key);
        const gap = wy.terrace ? (0.25 + rng.next() * 0.9) : pick.atl ? (rng.next() < 0.16 ? 1.8 : 0.12) : (1.2 + rng.next() * 2.0);
        const centerS = cursor + gap + D.w * 0.5;
        const at = pointOnWayAt(pts, cum, centerS);
        if (!at) break;
        const nx = -at.tz * side, nz = at.tx * side;
        const setback = wy.terrace ? (wy.w * 0.5 + D.d * 0.5 + 0.62) : rowPass === 0
          ? (wy.w * 0.5 + D.d * 0.5 + (pick.atl ? 1.55 : 3.1))
          : (wy.w * 0.5 + D.d * 0.5 + (pick.atl ? 12.8 : 22.5));
        const hx = at.wx + nx * setback, hz = at.wz + nz * setback;
        const hry = Math.atan2(-nx, -nz);

        if (canStandHouse(hx, hz, hry, D.w, D.d, !!pick.atl, wy.terrace ? { span: 15.5, wayPad: 0.12 } : null)) {
          const gr = lotGroundRange(hx, hz, hry, D.w, D.d);
          placed.push({
            id: `er:h:${houseSeq++}`,
            kit: pick.kit,
            key: pick.key,
            v: Math.floor(rng.next() * 24),
            x: r3(hx), z: r3(hz), ry: r3(hry), y: r3(gr.hi),
            w: D.w, d: D.d, h: D.h,
            kind: 'house',
            wealth: pick.wealth,
            atl: !!pick.atl,
            obb: obbMake(hx, hz, hry, D.w, D.d, wy.terrace ? 0.12 : pick.atl ? 0.04 : 0.48)
          });
          totalPeople += (pick.hh || 20);
          cursor = centerS + D.w * 0.5;
        } else {
          cursor += 3.5;
        }
      }
    }
  }
}


/* =========================================================================
   7. SLOPE-SINKING (`~cellar/one/one-tall/two/two-tall`), TERRACE GROUPING &
      NEIGHBOR-AWARE ATITLAN MURALS (Kubla Khan + Guilds + Erehwon Motifs!)
   ========================================================================= */
const FIXED_DROPS = { flat: 0, cellar: 1.5, one: 3.2, 'one-tall': 4.4, two: 6.0, 'two-tall': 7.2 };

const atlHouses = placed.filter(P => P.kind === 'house' && P.atl);
for (const P of atlHouses) {
  const edge = sd => {
    const f = [Math.sin(P.ry), Math.cos(P.ry)], r = [Math.cos(P.ry), -Math.sin(P.ry)], out = [];
    for (const a of [-0.4, 0, 0.4]) out.push(H(P.x + f[0] * sd * P.d * 0.5 + r[0] * a * P.w, P.z + f[1] * sd * P.d * 0.5 + r[1] * a * P.w));
    return out;
  };
  let F = edge(1), B = edge(-1);
  const mean = arr => arr.reduce((a, b) => a + b, 0) / arr.length;
  if (mean(F) > mean(B)) {
    P.ry = r3(P.ry + Math.PI);
    [F, B] = [B, F];
  }
  const fMax = surfMax(P.x, P.z, P.ry, [-P.w * 0.42, 0, P.w * 0.42], [P.d * 0.5 - 1.1, P.d * 0.5 - 0.3, P.d * 0.5 + 0.6]);
  const DT = XATMOD.takes(P.wealth || 'middle');
  // A house backed into a terrace riser taller than its deepest undercroft sets its back into the riser
  // (rather than standing on stilts at the riser's top): its floor never more than a 'two-tall' drop over its front.
  const ttPl = DT['two-tall'].plinth == null ? 0.22 : DT['two-tall'].plinth;
  const yCap = Math.max(Math.min(...F), fMax - ttPl + 0.17) + DT['two-tall'].drop + 0.02;
  const y = Math.max(Math.min(Math.max(...B), yCap), fMax + 0.08);
  if (Math.max(...B) > y + 0.5) P.backSet = r3(Math.max(...B) - y);
  const drop = Math.max(0, y - Math.min(...F));
  let form = 'flat';
  for (const fk in DT) {
    if (drop < DT[fk].take[0] || DT[fk].drop < DT[form].drop) continue;
    if (fk !== 'cellar' && fk !== 'flat') {
      const pl = DT[fk].plinth == null ? 0.22 : DT[fk].plinth;
      if (y - DT[fk].drop + pl < fMax + 0.16) continue;
    }
    form = fk;
  }
  P.y = r3(y);
  P.drop = r3(drop);
  P.form = form;
  P.base = r3(y - DT[form].drop);
}

const regHouses = placed.filter(P => P.kind === 'house' && !P.atl);
for (const P of regHouses) {
  const edge = sd => {
    const f = [Math.sin(P.ry), Math.cos(P.ry)], r = [Math.cos(P.ry), -Math.sin(P.ry)], out = [];
    for (const a of [-0.4, 0, 0.4]) out.push(H(P.x + f[0] * sd * P.d * 0.5 + r[0] * a * P.w, P.z + f[1] * sd * P.d * 0.5 + r[1] * a * P.w));
    return out;
  };
  let F = edge(1), B = edge(-1);
  const mean = arr => arr.reduce((a, b) => a + b, 0) / arr.length;
  if (mean(F) > mean(B)) {
    P.ry = r3(P.ry + Math.PI);
    [F, B] = [B, F];
  }
  const gC = H(P.x, P.z), lo = Math.min(gC, ...F, ...B);
  const isAnd = /andean/.test(P.key);
  const fDoorMax = surfMax(P.x, P.z, P.ry, isAnd ? [-2.2, 0, 2.2, 3.8] : [-2.2, 0, 2.2], [P.d * 0.5 - 1.0, P.d * 0.5 - 0.2, P.d * 0.5 + 0.8]);
  const y = Math.max(fDoorMax + 0.22, gC - 1.5, lo, Math.min(Math.max(...B), Math.max(lo + 8.4, gC + 2.4)));
  const dropMin = Math.max(0, y - Math.min(...F));
  const dropDoor = Math.max(0, y - fDoorMax + 0.08);
  let form = 'flat', fDrop = 0;
  for (const fk in FIXED_DROPS) {
    const fd = FIXED_DROPS[fk];
    if (fk === 'cellar' ? dropMin >= fd : dropDoor >= fd) {
      if (fd >= fDrop) { form = fk; fDrop = fd; }
    }
  }
  const candKey = form === 'flat' ? P.key : `${P.key}~${form}`;
  if (form !== 'flat' && PACKS[P.kit] && PACKS[P.kit][candKey + '#0']) {
    P.key = candKey;
    P.v = clampVariant(P.kit, candKey, P.v);
    P.form = form;
    P.base = r3(y - fDrop);
  } else {
    P.v = clampVariant(P.kit, P.key, P.v);
    P.form = 'flat';
  }
  P.y = r3(y);
  P.drop = r3(dropMin);
}

// Neighbor-aware Atitlan exposed-brick vs painted mural flanks (`< 2.2 m` tight party-wall check!)
const solidLots = placed.filter(Q => !Q.garden);
function hasSideNb(P, sd) {
  const r = [Math.cos(P.ry), -Math.sin(P.ry)], f = [Math.sin(P.ry), Math.cos(P.ry)];
  return solidLots.some(Q => {
    if (Q === P) return false;
    const du = ((Q.x - P.x) * r[0] + (Q.z - P.z) * r[1]) * sd;
    if (du <= 0 || du > 18) return false;
    const c = Math.abs(Math.cos(Q.ry - P.ry)), sn = Math.abs(Math.sin(Q.ry - P.ry));
    const qw = Q.w * c + Q.d * sn, qd = Q.d * c + Q.w * sn;
    if (du - (P.w + qw) * 0.5 > 2.2) return false;
    const dv = Math.abs((Q.x - P.x) * f[0] + (Q.z - P.z) * f[1]);
    if ((P.d + qd) * 0.5 - dv < 3.0) return false;
    return Q.y >= P.y - 2.5;
  });
}

const EREHWON_MURALS = [
  ['pleasure-dome', 10],
  ['sacred-alph', 8],
  ['wheel-xanadu', 7],
  ['harbour-sails', 6],
  ['mulberry-silk', 5],
  ['geometric-weave', 5],
  ['grain-sun', 5],
  ['herons-lotus', 5],
  ['birds-xanadu', 4],
  ['flora-vine', 4],
  ['volcano-lake', 4],
  ['kaleido-star', 3],
  ['stepped-fret', 3],
  ['indigo-cloths', 3],
];
const MURAL_TOT = EREHWON_MURALS.reduce((a, e) => a + e[1], 0);

for (const P of atlHouses) {
  const nbW = hasSideNb(P, -1), nbE = hasSideNb(P, 1);
  P.frame = nbW && nbE ? 'row' : (nbW ? 'end' : (nbE ? 'endw' : 'free'));
  const tag = P.frame + (P.form === 'flat' ? '' : '+' + P.form);
  const fullKey = P.key + '~' + tag;
  P.key = PACKS['xanadu-atitlan'][fullKey + '#0'] ? fullKey : (P.key + '~' + P.frame);
  P.v = clampVariant('xanadu-atitlan', P.key, P.v);
  if (P.frame !== 'row') {
    const s = KRAND.child(SEED, 'ermural:' + P.id);
    let rv = KMODHOUSE.u(s, 'er.mural', 0) * MURAL_TOT;
    let pick = EREHWON_MURALS[0][0];
    for (const e of EREHWON_MURALS) {
      rv -= e[1];
      if (rv <= 0) { pick = e[0]; break; }
    }
    P.mural = 'xatM_' + pick.replace(/-/g, '_');
  }
}


/* =========================================================================
   8. ALL 30 URBAN ANIMATED HERO STATIONS + WORLD SETPIECES (Clear of Lots/Ways!)
   ========================================================================= */
const stations = [
  // Walled Citadel, Diplomacy, Court Mint & Signal Defense (D9)
  { id: 'dip_audience_petition_throne_dais_rig', name: 'PalaceThroneDais',      x: 0.0,    z: 492.0, ry: 0.0,            half: 1.8 },
  { id: 'dip_chancery_seal_press_brazier_rig',   name: 'ChancerySealPress',     x: 56.0,   z: 514.0, ry: -Math.PI * 0.5, half: 1.4 },
  { id: 'dip_witnessed_treaty_table_rig',        name: 'EnvoysTreatyTable',     x: -160.0, z: 556.0, ry: Math.PI * 0.5,  half: 1.6 },
  { id: 'dip_embassy_protecting_power_mast_rig', name: 'EnvoysProtectingMast',  x: -160.0, z: 576.0, ry: Math.PI * 0.5,  half: 1.4 },
  { id: 'xau_sultans_assay_balance_case',        name: 'TreasuryAssayBalance',  x: 68.0,   z: 432.0, ry: -Math.PI * 0.5, half: 1.3 },
  { id: 'gihon_fifth_bullion_scale',             name: 'TreasuryBullionScale',  x: 68.0,   z: 446.0, ry: -Math.PI * 0.5, half: 1.3 },
  { id: 'gihon_qud_coin_press',                  name: 'CourtMintCoinPress',    x: 132.0,  z: 482.0, ry: -Math.PI * 0.5, half: 1.3 },
  { id: 'xau_crucible_tilting_furnace',          name: 'CourtMintMeltFurnace',  x: 132.0,  z: 496.0, ry: -Math.PI * 0.5, half: 1.4 },
  { id: 'xau_mint_rolling_mill',                 name: 'CourtMintRollingMill',  x: 132.0,  z: 510.0, ry: -Math.PI * 0.5, half: 1.4 },
  { id: 'xau_mint_blank_cutter',                 name: 'CourtMintBlankCutter',  x: 144.0,  z: 524.0, ry: 0.0,            half: 1.2 },
  { id: 'xw_bronze_field_gun_carriage',          name: 'PalaceGateCulverin',    x: -36.0,  z: 396.0, ry: Math.PI,        half: 1.6 },
  { id: 'flashing_eye_heliograph',               name: 'CitadelSouthHeliograph',x: 24.0,   z: 636.0, ry: 0.0,            half: 1.3 },
  { id: 'azure_dream_shutter_and_cot',           name: 'PleasureDomeDreamCot',  x: -66.0,  z: 472.0, ry: Math.PI * 0.5,  half: 1.3 },

  // Iziz & Dasri Trade Mission / Embassy Compound Protecting-Power Mast (D7 East)
  { id: 'dip_embassy_protecting_power_mast_rig', name: 'IzizDasriEmbassyMast',  x: -514.0, z: 26.0,  ry: 0.0,            half: 1.3 },

  // Mid-Bluff Sacred, Hospital & Pilgrimage Circuit (D8 — seated flat on Z=234 Grand Temple forecourt!)
  { id: 'theodiga_great_prayer_wheel',           name: 'GrandTemplePrayerWheel',x: 148.0,  z: 234.0, ry: Math.PI,        half: 1.6 },
  { id: 'pil_tiered_votive_lamp_rack_rig',       name: 'GrandTempleVotiveRack', x: 132.0,  z: 234.0, ry: Math.PI,        half: 1.3 },
  { id: 'pil_reliquary_procession_litter_rig',   name: 'GoldenWayReliquary',    x: 30.0,   z: 221.0, ry: Math.PI,        half: 1.5 },
  { id: 'xau_gilders_roof_scaffold',             name: 'GrandTempleGilders',    x: 196.0,  z: 284.0, ry: Math.PI * 0.5,  half: 1.6 },
  { id: 'lily_opium_cake_press',                 name: 'WhiteLilyHospitalPress',x: 238.0,  z: 284.0, ry: -Math.PI * 0.5, half: 1.3 },

  // Harbour, Lighthouse, Guilds & Craft Wards (D2, D3, D5, D6, D12, D15)
  { id: 'pil_passport_stamp_kiosk_rig',          name: 'LakeGatePassportKiosk', x: -46.0,  z: -6.0,  ry: Math.PI,        half: 1.2 },
  { id: 'gihon_opal_barge_wharf_crane',          name: 'HarbourBargeWharfCrane',x: -130.0, z: -24.0, ry: Math.PI,        half: 1.8 },
  { id: 'xg_cacao_press_rig',                    name: 'HarbourCacaoPress',     x: -222.0, z: 14.0,  ry: Math.PI * 0.5,  half: 1.3 },
  { id: 'beacon_shutter_searchlight',            name: 'LighthouseSearchlight', x: 1072.0, z: -86.0, ry: Math.PI * 0.85, half: 1.4 },
  { id: 'xg_goldsmith_bench_rig',                name: 'GoldsmithsBench',       x: -202.0, z: 58.0,  ry: Math.PI,        half: 1.5 },
  { id: 'xau_goldbeaters_block',                 name: 'GoldbeatersBlock',      x: -216.0, z: 58.0,  ry: Math.PI,        half: 1.2 },
  { id: 'xau_wire_draw_bench',                   name: 'GoldWireDrawBench',     x: -186.0, z: 58.0,  ry: Math.PI,        half: 1.4 },
  { id: 'xg_spice_quern_rig',                    name: 'SpicersGuildQuern',     x: -398.0, z: 58.0,  ry: Math.PI,        half: 1.4 },
  { id: 'xg_drawloom_rig',                       name: 'RoyalBrocadeDrawloom',  x: 325.0,  z: 78.0,  ry: Math.PI,        half: 1.6 },
  { id: 'xg_dye_vat_rig',                        name: 'AlphStreamDyeVat',      x: 238.0,  z: 40.0,  ry: Math.PI,        half: 1.6 },
  { id: 'viridian_tea_brick_screw_press',        name: 'EastSlopeTeaBrickPress',x: 610.0,  z: 214.0, ry: 0.0,            half: 1.3 },
  { id: 'tempest_archery_butts_and_target_wheel',name: 'VioletStormArcheryButt',x: 685.0,  z: 966.0, ry: 0.0,            half: 1.8 },
  { id: 'frontier_barricade_toll_gate',          name: 'WestCaravanTollGate',   x: -938.0, z: 146.0, ry: -Math.PI * 0.5, half: 2.0 },
  { id: 'pil_passport_stamp_kiosk_rig',          name: 'EastTheodigaPilgrimKiosk', x: 882.0, z: 18.0, ry: Math.PI,       half: 1.2 },
];

const setpieces = [
  // Imperial Palanquins
  { glb: 'res://data/vehicles/xanadu_palanquin.glb', root: '', name: 'PalaceGatePalanquin', x: 24.0, z: 395.0, ry: 2.8, box: [2.4, 2.2, 3.4] },
  { glb: 'res://data/vehicles/xanadu_palanquin.glb', root: '', name: 'GrandBathPalanquin',  x: -142.0, z: 231.0, ry: 1.57, box: [2.4, 2.2, 3.4] },

  // Three Chartered Houses' Expat Factor Gates + Fondaco Stele + Iziz/Dasri Embassy Stele
  { glb: 'res://data/xanadu/xanadu_oidong_trailside_kit.glb', root: 'Xanadu_ExpatFactorCompoundGate', name: 'TwoHornsCompoundGate',    x: -702.0, z: 36.0, ry: 0.0, box: [4.6, 4.2, 1.6] },
  { glb: 'res://data/xanadu/xanadu_oidong_trailside_kit.glb', root: 'Xanadu_ExpatFactorCompoundGate', name: 'GoldenTearsCompoundGate', x: -632.0, z: 36.0, ry: 0.0, box: [4.6, 4.2, 1.6] },
  { glb: 'res://data/xanadu/xanadu_oidong_trailside_kit.glb', root: 'Xanadu_ExpatFactorCompoundGate', name: 'RareDevisersCompoundGate',x: -668.0, z: 62.0, ry: Math.PI, box: [4.6, 4.2, 1.6] },
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Diplomacy_TierB_FondacoLimitStele', name: 'CharteredFondacoStele', x: -666.0, z: 40.0, ry: 0.0, box: [1.6, 2.8, 1.6] },
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Diplomacy_TierB_FondacoLimitStele', name: 'IzizDasriEmbassyStele', x: -538.0, z: 42.0, ry: 0.0, box: [1.6, 2.8, 1.6] },

  // Caravan Halt Troughs, Pack-Glyptodonts & Neutral Envoy Parley Ring
  { glb: 'res://data/xanadu/xanadu_oidong_trailside_kit.glb', root: 'VeinCamp_CoppersaltTrough', name: 'CaravanBeastTrough', x: -810.0, z: 58.0, ry: 0.0, box: [3.4, 1.4, 1.6] },
  { glb: 'res://data/vehicles/fauna_clips/pack-glyptodont.glb', root: '', name: 'CaravanPackGlyptodontA', x: -822.0, z: 62.0, ry: 0.6, box: [2.6, 2.0, 3.6] },
  { glb: 'res://data/vehicles/fauna_clips/pack-glyptodont.glb', root: '', name: 'CaravanPackGlyptodontB', x: -796.0, z: 62.0, ry: -0.5, box: [2.6, 2.0, 3.6] },
  { glb: 'res://data/vehicles/fauna_clips/bactrian-camel.glb',  root: '', name: 'DasriEmbassyCamelA',     x: -546.0, z: 32.0, ry: 1.2, box: [1.6, 2.4, 2.8] },
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Diplomacy_EnvoyParleyCampRing', name: 'WestGlacisParleyRing', x: -236.0, z: 565.0, ry: 0.0, box: [5.5, 2.6, 5.5] },

  // Court Mint Qud Counting Trays & Citadel Musketeer Matchlock Rack
  { glb: 'res://data/props/world/xanadu_frontier_props_kit.glb', root: 'Gihon_MintQudCountingTrays',  name: 'CourtMintCountingTrays', x: 132.0, z: 472.0, ry: 0.0, box: [2.2, 1.4, 1.8] },
  { glb: 'res://data/props/world/xanadu_frontier_props_kit.glb', root: 'Marches_MatchlockArmoryRack', name: 'CitadelMusketeerRack',   x: -72.0, z: 438.0, ry: 0.0, box: [2.4, 1.8, 1.0] },

  // Pilgrimage Circuit Monuments, Switchback Rest Shelters & Courier Relay Steles
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Pilgrim_FestivalBannerPavilion',    name: 'CharBaghFestivalCanopy',   x: -24.0, z: 88.0,  ry: 0.0, box: [4.5, 3.8, 4.5] },
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Pilgrim_SafeConductTollPost',       name: 'EastTheodigaPilgrimPost',  x: 892.0, z: 18.0,  ry: -0.2, box: [2.6, 3.4, 2.6] },
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Pilgrim_XanaduCircuitChortenPillar',name: 'GrandTempleCircuitChorten',x: 168.0, z: 234.0, ry: Math.PI, box: [2.4, 4.4, 2.4] },
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Pilgrim_XanaduCircuitChortenPillar',name: 'TeaSquareCircuitChorten',  x: 572.0, z: 246.0, ry: 0.4, box: [2.4, 4.4, 2.4] },
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Pilgrim_WaysideCisternRestShelter', name: 'WestSwitchbackSabil',      x: -346.0, z: 312.0, ry: 0.3, box: [3.6, 3.2, 3.2] },
  { glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb', root: 'Pilgrim_WaysideCisternRestShelter', name: 'EastSwitchbackSabil',      x: 472.0, z: 258.0, ry: -0.3, box: [3.6, 3.2, 3.2] },
  { glb: 'res://data/xanadu/xanadu_oidong_trailside_kit.glb', root: 'Oidong_CourierRelayStele',          name: 'ChanceryRelayStele',       x: 36.0,  z: 396.0, ry: Math.PI, box: [1.5, 2.8, 1.5] },
  { glb: 'res://data/xanadu/xanadu_oidong_trailside_kit.glb', root: 'Oidong_ZenGraniteTriadAndManiWall', name: 'OrdersUplandManiWall',     x: 708.0, z: 1008.0, ry: -0.4, box: [3.8, 2.2, 1.8] },
  { glb: 'res://data/xanadu/xanadu_oidong_trailside_kit.glb', root: 'Longsong_QuietVaultStele',          name: 'OrdersSaffronQuietStele',  x: 662.0, z: 1008.0, ry: 0.3, box: [1.4, 2.6, 1.4] },

  // Cultural Trade Cargo Ensembles on Quays, Guild Yards & Caravan Serai
  { glb: 'res://data/props/trade/xau_bullion_chest_sealed.glb',       root: '', name: 'TreasuryBullionChest',   x: 72.0,   z: 424.0, ry: 0.2,  box: [1.2, 0.9, 0.9] },
  { glb: 'res://data/props/trade/xau_gold_thread_spool_case.glb',     root: '', name: 'GoldThreadSpoolCase',    x: -182.0, z: 60.0,  ry: 0.1,  box: [1.1, 0.9, 0.9] },
  { glb: 'res://data/props/trade/xau_gold_leaf_packet_crate.glb',     root: '', name: 'GoldLeafPacketCrate',    x: -220.0, z: 60.0,  ry: -0.2, box: [1.1, 0.9, 0.9] },
  { glb: 'res://data/props/trade/brocade_bolt_stack.glb',             root: '', name: 'BrocadeBoltStack',       x: 334.0,  z: 78.0,  ry: 0.0,  box: [1.4, 1.1, 1.2] },
  { glb: 'res://data/props/trade/refined_lacquer_jar_crate.glb',      root: '', name: 'LacquerJarCrate',        x: 450.0,  z: 136.0, ry: 0.15, box: [1.3, 1.0, 1.1] },
  { glb: 'res://data/props/trade/cacao_cake_stack.glb',               root: '', name: 'HarbourCacaoStack',      x: -218.0, z: 10.0,  ry: 0.4,  box: [1.3, 1.0, 1.2] },
  { glb: 'res://data/props/trade/tea_chest.glb',                      root: '', name: 'TeaSquareChestStack',    x: 602.0,  z: 214.0, ry: -0.3, box: [1.2, 1.0, 1.0] },
  { glb: 'res://data/props/trade/theodiga_deviser_artifact_crate.glb',root: '', name: 'DevisersFondacoCrate',   x: -662.0, z: 66.0,  ry: 0.2,  box: [1.4, 1.1, 1.2] },
];

// Oil-dynamo avenue lamps along Sultan's Boulevard, Harbour Esplanade, Garden Boulevard & Citadel (`T.lit.s57bkv9741 = 0.35`)
const lamps = [];
for (let z = -12; z <= 148; z += 24) { lamps.push([-10.5, z]); lamps.push([10.5, z]); }
// the Golden Way's two flights and the Palace Gate landing
for (const z of [156, 172, 188, 204, 220, 312, 328, 344, 360, 376, 388]) { lamps.push([-6.8, z]); lamps.push([6.8, z]); }
for (let x = -280; x <= 240; x += 36) lamps.push([x, -10.5]);
for (let x = -480; x <= 480; x += 40) if (Math.abs(x) > 22) lamps.push([x, 114.5]);
for (const fs of FOCAL_SQUARES) { lamps.push([fs.cx - 10, fs.cz - 10]); lamps.push([fs.cx + 10, fs.cz + 10]); }

// Strip internal `obb` before serializing JSON
const outLots = placed.map(P => {
  const Q = Object.assign({}, P);
  delete Q.obb;
  return Q;
});

const kitCounts = {};
for (const L of outLots) kitCounts[L.kit] = (kitCounts[L.kit] || 0) + 1;

const out = {
  format: 'krator-erehwon-city-laid',
  version: 1,
  id: 's57bkv9741',
  name: 'Erehwon City',
  frame: {
    origin_sphere: G.origin_sphere,
    origin_scene: [0.0, 0.0],
    rot_rad: 0.0,
    datum_m: G.datum_m,
    lake_level_m: G.lake_level_m
  },
  census: {
    lots: outLots.length,
    houses: outLots.filter(L => L.kind === 'house').length,
    garden_tiles: outLots.filter(L => L.garden).length,
    people: totalPeople,
    kits: kitCounts
  },
  focal_squares: FOCAL_SQUARES,
  alph_stream: ALPH_PTS,
  lots: outLots,
  boats,
  ways,
  stations,
  setpieces,
  lamps
};

const outPath = path.join(OUT_DIR, 'town-laid.json');
fs.writeFileSync(outPath, JSON.stringify(out, null, 2) + '\n', 'utf8');
console.log(`Wrote Erehwon City hybrid layout -> ${outPath}`);
console.log('Census:', JSON.stringify(out.census));
console.log(`Ways: ${ways.length}, Boats: ${boats.length}, Hero Stations: ${stations.length}, Setpieces: ${setpieces.length}`);
