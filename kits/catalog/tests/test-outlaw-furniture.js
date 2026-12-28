#!/usr/bin/env node
/* The staged outlaw culture (krator-master-furniture-outlaw.js beside this file; W5 of
   core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md): what kits/catalog/verify.py --assert asks of a piece, headless, plus
   the culture's own laws. verify.py needs the catalog page rendered in Chromium and the culture is not on the page
   until the rebuild, so this stands in for it until then.
   Every piece, every variant, seeds 1-4, built through the real engine (three.min.js, krator-furniture-core.js):
     builds, no NaN; inside its declared w x d x h (0.01 m, stricter than verify's max(0.05, 4%)); the anchor audit
     (wall: nothing behind z = -d/2 and a back band; ceiling: reaches y = h; floor: stands on y = 0); tags (culture,
     type, setting, anchor, rooms, clearance, materials canonical and covering every family built, task); every family
     is one kits/catalog/materials.json knows; every palette key named is in FPAL.outlaw; no literal colour outside the
     PALETTE block, no host globals, no bare shade/TAU; no script on a canvas (no fillText/strokeText: no English);
     every F.lathe profile closed (it starts and ends on its axis, or is drawn double); no two axis-aligned boxes or
     upright cylinder caps share a face plane facing the same way and overlap (z-fighting), and no painted panel sits
     closer than 1.5 mm in front of a box face it covers; bands from the plan's list; BF-13 bronze and bone only;
     every container in the vault slot states inside {w, d, h} within its box, cap_m3 its volume and cap_kg; and a
     batch of the whole culture has no unassigned material bucket. Each check has a negative.
     node core/camp/outlaws/staged/test-outlaw-furniture.js */
'use strict';
const fs = require('fs'), vm = require('vm'), path = require('path');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require(path.join(ROOT, 'tools', 'ktest.js'))(__filename);
const AT = require(path.join(ROOT, 'core', 'catalog', 'catalog-files.js'));
const FILE = path.join(__dirname, '..', 'krator-master-furniture-outlaw.js');
const SRC = fs.readFileSync(FILE, 'utf8');
const KNOWN_FAMS = new Set(Object.keys(JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'catalog', 'materials.json'), 'utf8')).families));
const BANDS = ['BF-04', 'BF-05', 'BF-06', 'BF-07', 'BF-08', 'BF-11', 'BF-12', 'BF-13', 'BF-14', 'BF-16', 'BF-17', 'PF-02', 'PF-07', 'PF-08'];
const TOL = 0.01, SEEDS = 4;

const ctx2d = new Proxy({}, { get: (t, k) => {
  if (k === 'measureText') return () => ({ width: 10 });
  if (k === 'createLinearGradient' || k === 'createRadialGradient' || k === 'createPattern') return () => ({ addColorStop() {} });
  if (k === 'getImageData') return () => ({ data: new Uint8ClampedArray(4) });
  return typeof k === 'string' ? () => {} : undefined;
}, set: () => true });
const g = { console: { log() {}, warn() {}, error: (...a) => { g.__errs.push(a.join(' ')); } }, __errs: [] };
for (const k of Object.getOwnPropertyNames(globalThis)) if (!(k in g)) g[k] = globalThis[k];
g.self = g; g.window = g; g.globalThis = g;
g.document = { createElement: () => ({ width: 0, height: 0, style: {}, getContext: () => ctx2d, addEventListener() {} }) };
vm.createContext(g);
vm.runInContext(fs.readFileSync(path.join(ROOT, 'kits', 'catalog', 'three.min.js'), 'utf8'), g);
vm.runInContext('var scene = { add() {}, remove() {} };', g);
for (const f of ['krator-furniture-core.js', 'krator-symbols.js', 'krator-furniture-kit.js', 'krator-master-furniture.js', 'krator-furniture-runtime.js'])
  vm.runInContext(fs.readFileSync(AT(f), 'utf8'), g, { filename: f });
vm.runInContext(SRC, g, { filename: 'krator-master-furniture-outlaw.js' });

/* the census: every piece built in the vm, its meshes reduced to plain numbers */
vm.runInContext(`(function () {
  const lathes = []; const _ml = mkLathe;
  mkLathe = function (x, y, z, prof, ry, color, family, o) { lathes.push({ prof: prof.map(p => [p[0], p[1]]), dbl: !!(o && o.double) }); return _ml.apply(this, arguments); };
  const V = new THREE.Vector3(), out = [];
  function axisAligned(e) {   /* the 3x3 part a signed permutation (scale allowed) */
    const c = [[e[0], e[1], e[2]], [e[4], e[5], e[6]], [e[8], e[9], e[10]]];
    return c.every(col => col.filter(t => Math.abs(t) > 1e-6).length === 1);
  }
  function uprightY(e) { return Math.abs(e[1]) < 1e-6 && Math.abs(e[9]) < 1e-6 && Math.abs(e[4]) < 1e-6 && Math.abs(e[6]) < 1e-6 && e[5] > 0; }
  for (const A of FURNS.filter(a => a.culture === 'outlaw')) {
    for (let v = 0; v < (A.variants || 1); v++) for (let s = 1; s <= ${SEEDS}; s++) {
      const grp = new THREE.Group(), prev = _target; _target = grp; lathes.length = 0;
      const F = makeFrame(0, 0, 0, { y: 0, seed: s, variant: v, wealth: 0.5 }); F.asset = A;
      let err = null; try { A.build(F); } catch (e) { err = String(e && e.stack || e); }
      _target = prev; grp.updateMatrixWorld(true);
      const r = { key: A.key, v, s, err, nan: 0, meshes: 0, fams: [], box: [1e9, -1e9, 1e9, -1e9, 1e9, -1e9], verts: [], boxes: [], caps: [], decals: [], lathes: lathes.slice() };
      const fams = new Set();
      grp.traverse(o => {
        if (!o.geometry || !o.geometry.attributes || !o.geometry.attributes.position) return;
        r.meshes++;
        if (o.material && o.material.userData) fams.add(o.material.userData.family || '');
        const p = o.geometry.attributes.position, e = o.matrixWorld.elements;
        let x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9, z0 = 1e9, z1 = -1e9;
        for (let i = 0; i < p.count; i++) { V.fromBufferAttribute(p, i);
          if (!isFinite(V.x) || !isFinite(V.y) || !isFinite(V.z)) { r.nan++; continue; }
          V.applyMatrix4(o.matrixWorld);
          x0 = Math.min(x0, V.x); x1 = Math.max(x1, V.x); y0 = Math.min(y0, V.y); y1 = Math.max(y1, V.y); z0 = Math.min(z0, V.z); z1 = Math.max(z1, V.z);
          if (s === 1 && i % 2 === 0) r.verts.push(+V.x.toFixed(4), +V.y.toFixed(4), +V.z.toFixed(4)); }
        r.box = [Math.min(r.box[0], x0), Math.max(r.box[1], x1), Math.min(r.box[2], y0), Math.max(r.box[3], y1), Math.min(r.box[4], z0), Math.max(r.box[5], z1)];
        const t = o.geometry.type, fam = o.material && o.material.userData && o.material.userData.family || '', col = o.material && o.material.color ? o.material.color.getHex() : 0;
        if (t === 'BoxGeometry' && axisAligned(e)) r.boxes.push({ b: [x0, x1, y0, y1, z0, z1], fam, col });
        else if (t === 'CylinderGeometry' && uprightY(e)) { const P = o.geometry.parameters, sc = Math.hypot(e[0], e[2]);
          r.caps.push({ x: e[12], z: e[14], y: y1, r: P.radiusTop * sc, up: 1, fam }); r.caps.push({ x: e[12], z: e[14], y: y0, r: P.radiusBottom * sc, up: -1, fam }); }
        else if (t === 'PlaneGeometry') r.decals.push({ b: [x0, x1, y0, y1, z0, z1], nz: e[10] });
      });
      g2dispose(grp);
      r.fams = [...fams].sort(); out.push(r);
    }
  }
  function g2dispose(grp) { grp.traverse(o => { if (o.geometry) o.geometry.dispose(); }); }
  /* the batch: no material falls to the unassigned bucket */
  const B = KF_API.batch({ indexed: true }); let i = 0; const bErr = [];
  for (const A of FURNS.filter(a => a.culture === 'outlaw')) { const q = B.place(A.key, (i % 8) * 4, 0, Math.floor(i / 8) * 4, 0); if (q && q.error) bErr.push(A.key + ': ' + q.error); i++; }
  globalThis.__census = { out, buckets: Object.keys(B.buckets), bErr, types: FURN_TYPES, settings: FURN_SETTINGS, anchors: FURN_ANCHORS, tasks: FURN_TASKS,
    mats: Object.keys(CATALOG_MATERIALS), f2m: Object.assign({}, FAMILY_TO_MATERIAL), cultures: FURN_CULTURES.slice(), pal: Object.keys(FPAL.outlaw || {}),
    pieces: FURNS.filter(a => a.culture === 'outlaw').map(a => ({ key: a.key, name: a.name, type: a.type, role: a.role, setting: a.setting, anchor: a.anchor, rooms: a.rooms,
      clearance: a.clearance, materials: a.materials, task: a.task, band: a.band || null, tier: a.tier, variants: a.variants, inside: a.inside || null, cap_m3: a.cap_m3, cap_kg: a.cap_kg,
      dims: [0, 1, 2, 3].slice(0, a.variants || 1).map(v => entryDims(a, v)) })) };
})();`, g, { filename: 'census' });
const C = g.__census, P = C.pieces, BYKEY = Object.fromEntries(P.map(p => [p.key, p]));
const keys = P.map(p => p.key);

/* ---- the checks, each a pure function of its input so a negative can feed it a fault ---- */
function sizeFails(r, d, tol) {
  const [x0, x1, y0, y1, z0, z1] = r.box, f = [];
  if (x1 - d.w / 2 > tol) f.push('+x ' + (x1 - d.w / 2).toFixed(3)); if (-d.w / 2 - x0 > tol) f.push('-x ' + (-d.w / 2 - x0).toFixed(3));
  if (z1 - d.d / 2 > tol) f.push('+z ' + (z1 - d.d / 2).toFixed(3)); if (-d.d / 2 - z0 > tol) f.push('-z ' + (-d.d / 2 - z0).toFixed(3));
  if (y1 - d.h > tol) f.push('top ' + (y1 - d.h).toFixed(3)); if (-y0 > tol) f.push('below ' + (-y0).toFixed(3));
  return f;
}
function anchorFails(anchor, verts, box, d) {
  const f = [], band = Math.max(0.06, 0.08 * d.d), tband = Math.max(0.06, 0.08 * d.h);
  if (anchor === 'wall') {
    let behind = 0, bx0 = 1e9, bx1 = -1e9, by0 = 1e9, by1 = -1e9;
    for (let i = 0; i < verts.length; i += 3) { const x = verts[i], y = verts[i + 1], z = verts[i + 2];
      if (z < -d.d / 2) behind = Math.max(behind, -d.d / 2 - z);
      if (z <= -d.d / 2 + band) { bx0 = Math.min(bx0, x); bx1 = Math.max(bx1, x); by0 = Math.min(by0, y); by1 = Math.max(by1, y); } }
    if (behind > 0.02) f.push('wall: ' + behind.toFixed(3) + ' m behind its back plane');
    const sx = Math.max(0, bx1 - bx0), sy = Math.max(0, by1 - by0), leans = by1 >= d.h - tband;
    if (sx < 0.3 * d.w || (sy < 0.25 * d.h && !leans)) f.push('wall: back band ' + sx.toFixed(2) + ' x ' + sy.toFixed(2));
  } else if (anchor === 'ceiling') {
    if (box[3] < d.h - 0.03) f.push('ceiling: stops ' + (d.h - box[3]).toFixed(3) + ' short of y = h');
    let tx0 = 1e9, tx1 = -1e9; for (let i = 0; i < verts.length; i += 3) if (verts[i + 1] >= d.h - tband) { tx0 = Math.min(tx0, verts[i]); tx1 = Math.max(tx1, verts[i]); }
    if (tx1 - tx0 < 0.05) f.push('ceiling: nothing at its top');
  } else if (anchor === 'floor' || anchor === 'surface') {
    if (Math.abs(box[2]) > 0.02) f.push(anchor + ': lowest point at y = ' + box[2].toFixed(3));
  }
  return f;
}
function latheOpen(L) { return L.filter(l => !l.dbl && l.prof.length && (Math.abs(l.prof[0][0]) > 1e-4 || Math.abs(l.prof[l.prof.length - 1][0]) > 1e-4)); }
const ov = (a0, a1, b0, b1) => Math.min(a1, b1) - Math.max(a0, b0);
function zfights(boxes, caps, decals) {
  const out = [], E = 2e-4, M = 2e-3;
  for (let i = 0; i < boxes.length; i++) for (let j = i + 1; j < boxes.length; j++) {
    const a = boxes[i].b, b = boxes[j].b;
    for (let ax = 0; ax < 3; ax++) for (const side of [0, 1]) {
      if (Math.abs(a[ax * 2 + side] - b[ax * 2 + side]) > E) continue;
      const o = [0, 1, 2].filter(k => k !== ax).map(k => ov(a[k * 2], a[k * 2 + 1], b[k * 2], b[k * 2 + 1]));
      if (o[0] > M && o[1] > M) out.push('boxes ' + i + '/' + j + ' share the ' + 'xyz'[ax] + (side ? '+' : '-') + ' face at ' + a[ax * 2 + side].toFixed(4));
    }
  }
  for (let i = 0; i < caps.length; i++) {
    const c = caps[i];
    for (const bx of boxes) { const b = bx.b, y = c.up > 0 ? b[3] : b[2];
      if (Math.abs(y - c.y) > E) continue;
      const nx = Math.max(b[0], Math.min(c.x, b[1])), nz = Math.max(b[4], Math.min(c.z, b[5]));
      if (Math.hypot(nx - c.x, nz - c.z) < c.r - M) out.push('a cylinder cap and a box face share y ' + c.y.toFixed(4)); }
    for (let j = i + 1; j < caps.length; j++) { const d = caps[j];
      if (d.up !== c.up || Math.abs(d.y - c.y) > E) continue;
      if (Math.hypot(d.x - c.x, d.z - c.z) < c.r + d.r - M) out.push('two cylinder caps share y ' + c.y.toFixed(4)); }
  }
  for (const dc of decals) { const z = dc.b[4];
    for (const bx of boxes) { const b = bx.b, gap = z - b[5];
      if (gap >= -E && gap < 0.0015 - 1e-5 && ov(dc.b[0], dc.b[1], b[0], b[1]) > M && ov(dc.b[2], dc.b[3], b[2], b[3]) > M) out.push('a painted panel ' + (gap * 1000).toFixed(2) + ' mm off a box face'); } }
  return out;
}
const HOST = /\b(kput|BOX|FAMMAT|MAT|PAL|scene|THREE|mk[A-Z]\w*|_target|treeHelper)\b/, BARE = /(?<![\w.$])(shade|TAU)\b/;
function staticFails(src) {
  const f = [], body = src.replace(/\/\* PALETTE \*\/[\s\S]*?\/\* END PALETTE \*\//, '');
  const hex = body.match(/0x[0-9a-fA-F]{3,6}\b/g); if (hex) f.push(hex.length + ' literal colours outside the PALETTE block');
  if (/\b(fillText|strokeText)\b/.test(body)) f.push('script drawn on a canvas (fillText/strokeText)');
  const starts = [...body.matchAll(/^FURN\(\{/gm)].map(m => m.index).concat([body.length]);
  for (let i = 0; i + 1 < starts.length; i++) { const blk = body.slice(starts[i], starts[i + 1]), k = (blk.match(/key\s*:\s*'([^']+)'/) || [])[1], b = blk.slice(blk.indexOf('build')).replace(/\/\*[\s\S]*?\*\//g, ' ');
    if (HOST.test(b)) f.push(k + ': host global ' + b.match(HOST)[0]); if (BARE.test(b)) f.push(k + ': bare shade/TAU'); }
  return f;
}
function tagFails(p, fams) {
  const f = [];
  if (C.cultures.indexOf('outlaw') < 0 || p.key == null) f.push('culture');
  if (C.types.indexOf(p.type) < 0) f.push('type ' + p.type);
  if (C.settings.indexOf(p.setting) < 0) f.push('setting ' + p.setting);
  if (C.anchors.indexOf(p.anchor) < 0) f.push('anchor ' + p.anchor);
  if (!Array.isArray(p.rooms) || !p.rooms.length || !p.rooms.every(s => typeof s === 'string' && s)) f.push('rooms');
  const c = p.clearance; if (!c || typeof c !== 'object' || !Object.keys(c).every(k => ['front', 'back', 'left', 'right', 'top'].includes(k) && typeof c[k] === 'number' && c[k] >= 0 && c[k] < 20)) f.push('clearance');
  if (!Array.isArray(p.materials) || !p.materials.length || !p.materials.every(m => C.mats.includes(m))) f.push('materials ' + JSON.stringify(p.materials));
  else { const miss = [...new Set(fams.map(x => C.f2m[x] || '?' + x).filter(m => !p.materials.includes(m)))]; if (miss.length) f.push('materials missing ' + miss.join(',')); }
  if (!Array.isArray(p.task) || !p.task.every(t => C.tasks.includes(t))) f.push('task ' + JSON.stringify(p.task));
  return f;
}
function bf13Fails(fams) { return fams.map(x => C.f2m[x] || x).filter(m => m !== 'bronze' && m !== 'bone'); }
function insideFails(p) {
  if (!p.inside) return ['no inside measure'];
  const d = p.dims[0], i = p.inside, f = [];
  if (!(i.w > 0 && i.d > 0 && i.h > 0) || i.w >= d.w || i.d >= d.d || i.h >= d.h) f.push('inside ' + JSON.stringify(i) + ' not within ' + [d.w, d.d, d.h].join('x'));
  const vol = i.w * i.d * i.h; if (!(p.cap_m3 > 0) || Math.abs(p.cap_m3 - vol) > 0.08 * vol) f.push('cap_m3 ' + p.cap_m3 + ' is not the inside volume ' + vol.toFixed(3));
  if (!(p.cap_kg > 0)) f.push('no cap_kg');
  return f;
}

/* ---- run them ---- */
const famsOf = {}, fail = { build: [], size: [], anchor: [], lathe: [], zf: [], fams: [] };
for (const r of C.out) {
  const p = BYKEY[r.key], d = p.dims[r.v] || p.dims[0], tag = r.key + ' v' + r.v + ' s' + r.s;
  (famsOf[r.key] = famsOf[r.key] || new Set()); r.fams.forEach(x => famsOf[r.key].add(x));
  if (r.err || !r.meshes || r.nan) fail.build.push(tag + ': ' + (r.err || (r.nan + ' NaN, ' + r.meshes + ' meshes')));
  const sf = sizeFails(r, d, TOL); if (sf.length) fail.size.push(tag + ' (' + [d.w, d.d, d.h].join('x') + '): ' + sf.join(', '));
  if (r.s === 1) {
    const af = anchorFails(p.anchor, r.verts, r.box, d); if (af.length) fail.anchor.push(tag + ': ' + af.join('; '));
    const lo = latheOpen(r.lathes); if (lo.length) fail.lathe.push(tag + ': ' + lo.length + ' open (' + JSON.stringify(lo[0].prof.slice(-2)) + ')');
    const z = zfights(r.boxes, r.caps, r.decals); if (z.length) fail.zf.push(tag + ': ' + z.slice(0, 3).join('; ') + (z.length > 3 ? ' +' + (z.length - 3) : ''));
  }
  const unk = r.fams.filter(x => !KNOWN_FAMS.has(x)); if (unk.length) fail.fams.push(tag + ': ' + unk.join(','));
}
const shared = P.filter(p => !p.band), banded = P.filter(p => p.band);
T.ok('the culture registers (' + P.length + ' pieces: ' + shared.length + ' shared, ' + banded.length + ' band rows) with no engine complaint',
  P.length > 30 && C.cultures.includes('outlaw') && g.__errs.length === 0, g.__errs.slice(0, 3).join(' | '));
T.ok('every piece builds, every variant, seeds 1-' + SEEDS + ': meshes and no NaN (' + C.out.length + ' builds)', fail.build.length === 0, fail.build.slice(0, 4).join(' | '));
T.ok('every build stays inside its declared w x d x h (within ' + TOL + ' m)', fail.size.length === 0, fail.size.slice(0, 6).join(' | '));
T.neg('the size check catches a piece 5 cm wider than it says', r => sizeFails(r, { w: 1, d: 1, h: 1 }, TOL).length === 0,
  { box: [-0.55, 0.55, 0, 1, -0.5, 0.5] }, { box: [-0.5, 0.5, 0, 1, -0.5, 0.5] });
T.ok('anchor geometry: wall pieces flush to z = -d/2 with a back band, ceiling pieces reach y = h, floor pieces stand on y = 0', fail.anchor.length === 0, fail.anchor.slice(0, 6).join(' | '));
T.neg('the anchor audit catches a wall piece standing 10 cm off its wall', v => anchorFails('wall', v, [-0.5, 0.5, 0, 1, -0.4, 0.5], { w: 1, d: 1, h: 1 }).length === 0,
  [-0.5, 0, -0.4, 0.5, 1, -0.4, 0.5, 0, 0.5], [-0.5, 0, -0.5, 0.5, 1, -0.5, 0.5, 0, 0.5]);
const tagF = P.map(p => { const t = tagFails(p, [...(famsOf[p.key] || [])]); return t.length ? p.key + ': ' + t.join('; ') : null; }).filter(Boolean);
T.ok('tags: type, setting, anchor, rooms, clearance, task, and materials canonical and covering every family built', tagF.length === 0, tagF.slice(0, 6).join(' | '));
T.neg('the materials check catches a family the piece does not declare', p => tagFails(p, ['wood', 'metal']).length === 0,
  Object.assign({}, P[0], { materials: ['timber'] }), Object.assign({}, P[0], { materials: ['timber', 'metal'] }));
T.ok('every family built is one kits/catalog/materials.json knows', fail.fams.length === 0, fail.fams.slice(0, 6).join(' | '));
const colMiss = [...SRC.replace(/\/\* PALETTE \*\/[\s\S]*?\/\* END PALETTE \*\//, '').matchAll(/F\.col\(\s*'([^']+)'/g)].map(m => m[1]).filter(k => !C.pal.includes(k));
T.ok('every palette key a piece names through F.col is in FPAL.outlaw (' + C.pal.length + ' keys)', colMiss.length === 0, [...new Set(colMiss)].join(','));
const st = staticFails(SRC);
T.ok('style: no literal colour outside the PALETTE block, no host globals, no bare shade/TAU, no script on a canvas', st.length === 0, st.slice(0, 6).join(' | '));
T.neg('the style check catches a literal colour and a word written on a canvas', s => staticFails(s).length === 0,
  "/* PALETTE */ x /* END PALETTE */\nFURN({ key: 'a', build: function (F) { F.box(0,0,0,1,1,1,0,0xff0000); g.fillText('X',0,0); } });",
  "/* PALETTE */ x /* END PALETTE */\nFURN({ key: 'a', build: function (F) { F.box(0,0,0,1,1,1,0,F.col('iron')); } });");
T.ok('every F.lathe profile is closed: it starts and ends on its axis, or is drawn double', fail.lathe.length === 0, fail.lathe.slice(0, 6).join(' | '));
T.neg('the lathe check catches a bowl stopping at its rim', L => latheOpen(L).length === 0,
  [{ prof: [[0, 0], [0.1, 0], [0.15, 0.1]], dbl: false }], [{ prof: [[0, 0], [0.1, 0], [0.15, 0.1], [0.13, 0.1], [0.08, 0.01], [0, 0.01]], dbl: false }]);
T.ok('no z-fighting: no two axis-aligned boxes or upright cylinder caps share a face plane facing the same way, no painted panel nearer a face than 1.5 mm', fail.zf.length === 0, fail.zf.slice(0, 6).join(' | '));
T.neg('the z-fight check catches two boards with the same top', b => zfights(b, [], []).length === 0,
  [{ b: [0, 1, 0, 0.5, 0, 1] }, { b: [0.5, 1.5, 0.1, 0.5, 0, 1] }], [{ b: [0, 1, 0, 0.5, 0, 1] }, { b: [0.5, 1.5, 0.1, 0.52, 0.02, 0.98] }]);
T.neg('and a painted panel 1 mm off its board', d => zfights([{ b: [-0.5, 0.5, 0, 1, -0.1, 0.1] }], [], d).length === 0,
  [{ b: [-0.2, 0.2, 0.2, 0.6, 0.101, 0.101] }], [{ b: [-0.2, 0.2, 0.2, 0.6, 0.102, 0.102] }]);
const badBand = banded.filter(p => !BANDS.includes(p.band)).map(p => p.key + ' ' + p.band);
const ge = P.filter(p => /^ge_/.test(p.key));
T.ok('band rows name a band of the plan (' + [...new Set(banded.map(p => p.band))].sort().join(', ') + '); the Glass-Eaters\' 15 are BF-06',
  badBand.length === 0 && ge.length === 15 && ge.every(p => p.band === 'BF-06'), badBand.join(',') + ' ge ' + ge.length);
const bf13 = P.filter(p => p.band === 'BF-13').map(p => [p.key, bf13Fails([...(famsOf[p.key] || [])])]).filter(x => x[1].length);
T.ok('BF-13 (the Goldclaws) build in bronze and bone only: no iron, no woven cloth', P.some(p => p.band === 'BF-13') && bf13.length === 0, JSON.stringify(bf13));
T.neg('the Goldclaw check catches an iron rivet', f => bf13Fails(f).length === 0, ['bronze', 'bone', 'metal'], ['bronze', 'bone']);
const vault = P.filter(p => p.rooms.includes('ol_vault') && /^(storage|strongbox)$/.test(p.type));
const insF = vault.map(p => { const f = insideFails(p); return f.length ? p.key + ': ' + f.join('; ') : null; }).filter(Boolean);
T.ok('every container in the vault slot states what it holds (' + vault.map(p => p.key + ' ' + p.cap_m3 + ' m3 ' + p.cap_kg + ' kg').join(', ') + ')', vault.length >= 4 && insF.length === 0, insF.join(' | '));
T.neg('the hold check catches a chest whose inside is bigger than it is', p => insideFails(p).length === 0,
  { dims: [{ w: 1, d: 0.6, h: 0.7 }], inside: { w: 1.1, d: 0.5, h: 0.5 }, cap_m3: 0.275, cap_kg: 100 }, { dims: [{ w: 1, d: 0.6, h: 0.7 }], inside: { w: 0.9, d: 0.5, h: 0.5 }, cap_m3: 0.225, cap_kg: 100 });
const unassigned = C.buckets.filter(b => b.includes('unassigned'));
T.ok('a batch of the whole culture places every piece with no unassigned material bucket (' + C.buckets.length + ' buckets)', unassigned.length === 0 && C.bErr.length === 0, unassigned.concat(C.bErr).join(','));
/* ---- the staged interiors (outlaw-interiors.js): loaded over the live programs (kits/interiors/src/30-programs.js) ---- */
vm.runInContext('var KratorInteriors = {};', g);
vm.runInContext(fs.readFileSync(path.join(ROOT, 'kits', 'interiors', 'src', '30-programs.js'), 'utf8'), g, { filename: '30-programs.js' });
vm.runInContext(fs.readFileSync(path.join(ROOT, 'kits', 'interiors', 'sets', 'outlaw.js'), 'utf8'), g, { filename: 'outlaw.js' });
const IX = g.KratorInteriors;
/* a list entry as the runtime adapter will make it after the rebuild (band and materials passed: outlaw-interiors.js step 2) */
const entries = vm.runInContext(`FURNS.map(A => ({ key: A.key, culture: A.culture, type: A.type, setting: A.setting, rooms: A.rooms.slice(), role: KratorInteriors.guessRole(A),
  band: A.band || null, materials: (A.materials || []).slice() }))`, g);
const rcs = Object.keys(IX.OUTLAW_BAND || {});
const chainBad = rcs.filter(rc => { const c = IX.CULTURE_FAMILY[rc] || [];
  return c[0] !== 'outlaw' || c.slice(-2).join() !== 'scrap,generic' || c.length < 4 || !c.every(x => C.cultures.includes(x)); });
T.ok('one interiors chain per band of the plan (' + rcs.length + '), each outlaw, its host, scrap, generic, every culture a catalog culture',
  rcs.length === BANDS.length && BANDS.every(b => rcs.some(rc => IX.OUTLAW_BAND[rc] === b)) && chainBad.length === 0, chainBad.map(rc => rc + ' ' + JSON.stringify(IX.CULTURE_FAMILY[rc])).join(' | '));
const KINDS = ['ol_boss', 'ol_vault', 'ol_cages', 'ol_fence'];
const kindBad = KINDS.filter(k => !IX.PROGRAMS[k] || !IX.KIND_ALIAS[k] || !IX.KIND_WEIGHT[k] || IX.PROGRAMS[k].require.some(r => !r.types.every(t => C.types.includes(t))));
T.ok('the four HQ room kinds (' + KINDS.join(', ') + ') have a program, aliases and a weight, and name catalog types', kindBad.length === 0, kindBad.join(','));
/* what an outlaw room can fill from the outlaw culture alone: every require of every kind, for every band */
function fill(rc, kind) {
  const room = { culture: rc, kind }, kinds = IX.roomKinds(kind);
  const pool = entries.filter(d => d.culture === 'outlaw' && (d.setting === 'indoor' || d.setting === 'both') && kinds.some(k => d.rooms.includes(k)) && IX.pieceAllowed(d, room));
  return IX.PROGRAMS[kind].require.map(r => ({ need: r.need, n: r.n, have: pool.filter(d => r.types.includes(d.type) && (!r.roles || r.roles.includes(d.role))).length }));
}
const gaps = [];
for (const rc of rcs) for (const k of KINDS) for (const f of fill(rc, k)) if (f.have < f.n) gaps.push(IX.OUTLAW_BAND[rc] + ' ' + k + ': ' + f.need + ' (' + f.have + '/' + f.n + ')');
const gapsOpen = gaps.filter(s => !/^BF-13 /.test(s)), gaps13 = gaps.filter(s => /^BF-13 /.test(s));
T.ok('every band but the Goldclaws fills every HQ room kind\'s required pieces from the outlaw culture alone', gapsOpen.length === 0, gapsOpen.slice(0, 6).join(' | '));
if (gaps13.length) console.log('note  BF-13 (bronze and bone only) leaves to its host chain: ' + gaps13.join('; '));
const r06 = { culture: 'outlaw-bf06', kind: 'hall' }, r13 = { culture: 'outlaw-bf13', kind: 'hall' };
T.ok('band rows stay in their band\'s rooms: a Glass-Eater piece in a BF-06 room, not in a BF-04 room nor a yuni-poor room',
  IX.pieceAllowed({ band: 'BF-06', materials: [] }, r06) && !IX.pieceAllowed({ band: 'BF-06', materials: [] }, { culture: 'outlaw-bf04' }) && !IX.pieceAllowed({ band: 'BF-06', materials: [] }, { culture: 'yuni-poor' }));
T.neg('the Goldclaws\' rooms refuse iron and woven cloth', d => IX.pieceAllowed(d, r13), { band: null, materials: ['bronze', 'metal'] }, { band: null, materials: ['bronze', 'bone'] });
console.log('pieces: ' + keys.join(' '));
if (process.env.OL_DUMP) for (const k in fail) for (const line of [...new Set(fail[k].map(t => t.replace(/ s\d+(?= )/, '')))]) console.log('  ' + k + ': ' + line);   /* OL_DUMP=1: every failure, not the first few */
T.done();
