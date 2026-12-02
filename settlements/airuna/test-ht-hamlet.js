// node settlements/airuna/test-ht-hamlet.js: verify KHAMLET.CULTURES.hill_talei lays clean market villages,
// hinterland farm steadings, and crest forge hamlets with exact builder footprints and determinism.
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');
const T = require('../../tools/ktest.js')(__filename);

const ROOT = path.join(__dirname, '..', '..');
global.window = global;
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
['core/rand/08-core-rand.js', 'core/space/20-core-space.js'].forEach(load);
fs.readdirSync(path.join(ROOT, 'core', 'city')).filter(f => /^\d\d-city-.*\.js$/.test(f) && !/host|squares|radial|covered/.test(f)).sort().forEach(f => load('core/city/' + f));
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/hamlet/ext/22-hamlet-hill-talei.js');

const HT = KHAMLET.CULTURES.hill_talei;
const hyp = Math.hypot;
const corners = r => {
  const c = Math.cos(r.ry), s = Math.sin(r.ry), hw = r.w / 2, hd = r.d / 2;
  return [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd]].map(([u, v]) => [r.x + u * c + v * s, r.z - u * s + v * c]);
};
const axes = P => [0, 1].map(i => { const a = P[i], b = P[i + 1], dx = b[0] - a[0], dz = b[1] - a[1], l = hyp(dx, dz) || 1; return [-dz / l, dx / l]; });
const sat = (A, B, slack) => {
  for (const ax of axes(A).concat(axes(B))) {
    const pa = A.map(p => p[0] * ax[0] + p[1] * ax[1]), pb = B.map(p => p[0] * ax[0] + p[1] * ax[1]);
    if (Math.max(...pa) < Math.min(...pb) + slack || Math.max(...pb) < Math.min(...pa) + slack) return false;
  }
  return true;
};
const crossings = rs => {
  const out = [], C = rs.map(corners);
  for (let i = 0; i < rs.length; i++) for (let j = i + 1; j < rs.length; j++) {
    if (hyp(rs[i].x - rs[j].x, rs[i].z - rs[j].z) < 90 && sat(C[i], C[j], 0.15)) out.push([rs[i].id, rs[j].id]);
  }
  return out;
};
const dims = k => { const b = HT.boxes[k]; return b ? { key: k, w: b.w, d: b.d, h: b.h } : null; };

// 1. All keys defined across houses, services, works have valid positive boxes
{
  const keys = new Set([HT.religious, HT.civic, HT.general, HT.food, HT.warehouse]);
  for (const tier of ['poor', 'middling', 'head']) for (const e of HT.houses[tier]) keys.add(e[0]);
  for (const f of Object.keys(HT.works)) for (const w of HT.works[f]) keys.add(w.key);
  const checkBoxes = bx => Array.from(keys).every(k => bx[k] && bx[k].w > 0 && bx[k].d > 0 && bx[k].h > 0);
  T.ok('every Hill Talei hamlet key maps to a volumetric box (' + keys.size + ' keys)', checkBoxes(HT.boxes));
  const broken = Object.assign({}, HT.boxes);
  delete broken.ht_forge;
  T.neg('a missing box entry is caught', checkBoxes, broken, HT.boxes);
}

// 2. Build all three focuses (ranch, farming, mining) cleanly with no crossings
const villages = {};
for (const focus of ['ranch', 'farming', 'mining']) {
  const v = KHAMLET.village({
    id: 'ht.' + focus, world: 20261202, culture: 'hill_talei', focus,
    site: { x: 0, z: 0 }, link: { x: 180, z: 0 },
    popMax: focus === 'farming' ? 220 : 180,
    dims, siteReach: 500,
    ground: { ok: () => true },
  });
  villages[focus] = v;
  const cr = v.error ? [['err', v.error]] : crossings(v.records || []);
  const popOf = x => (x && x.census && x.census.pop) || 0;
  const okV = x => !x.error && x.records && x.records.length >= 6 && popOf(x) >= 70 && popOf(x) <= 360 && crossings(x.records).length === 0;
  T.ok(focus + ' village laid (' + popOf(v) + ' people, ' + ((v.records && v.records.length) || 0) + ' pieces, 0 crossings)', okV(v), (v.error || '') + ' ' + cr.join(','));
  const faulty = Object.assign({}, v, { records: (v.records || []).concat([Object.assign({}, (v.records || [])[0], { id: 'ht.dup' })]) });
  T.neg(focus + ' overlapping record is caught', okV, faulty, v);
}

// 3. Determinism: same seed produces identical layout, different world seed differs
{
  const a = villages.ranch;
  const b = KHAMLET.village({
    id: 'ht.ranch', world: 20261202, culture: 'hill_talei', focus: 'ranch',
    site: { x: 0, z: 0 }, link: { x: 180, z: 0 }, popMax: 180, dims, siteReach: 500, ground: { ok: () => true },
  });
  const c = KHAMLET.village({
    id: 'ht.ranch', world: 99, culture: 'hill_talei', focus: 'ranch',
    site: { x: 0, z: 0 }, link: { x: 180, z: 0 }, popMax: 180, dims, siteReach: 500, ground: { ok: () => true },
  });
  const sig = v => JSON.stringify((v.records || []).map(r => [r.id, r.key, Math.round(r.x * 100), Math.round(r.z * 100)]));
  T.ok('same seed produces identical Hill Talei village', sig(a) === sig(b));
  T.neg('different world seed diverges', x => sig(x) === sig(a), c, b);
}

T.done();
