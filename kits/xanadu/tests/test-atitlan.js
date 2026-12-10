#!/usr/bin/env node
/* kits/xanadu/tests/test-atitlan.js: the lake towns' block houses (extra/88ob XATMOD; kits/xanadu/ATITLAN.md). Headless: the
   record is plain data.
     - every menu entry of every def (and every forced frame) keeps every rule, over 900 seeds;
     - the lot table: every house fits its lot, its party walls on the lot lines, under the table's height (the plan reads it);
     - a row of row houses is wall to wall: the lots' widths add up with no gap;
     - the records are order-free and repeatable (the same seed, the same signature; a slot's edit moves only that slot);
     - kits/xanadu/atitlan-lots.json (Godot's copy of the lot table) is the record's; the menu lists every def's frames;
     - every mural set is a library set on disk with its three maps.
   Negatives, each a fault and its fix: a window on a party wall, a terrace on an unfinished house, a balcony door with no
   balcony, a wall mural on a bare house, a house wider than its lot, a window in a buried storey, a slope house with no
   uphill door, a walked roof with no stair, a roof stair in too shallow a light well.
   The slope forms: every form on every frame keeps every rule, and the forms take every lot drop from 0 to 8 m.
     node kits/xanadu/tests/test-atitlan.js */
'use strict';
const path = require('path'), fs = require('fs');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88ob-xat-record.js'));
const W3 = ['poor', 'middle', 'rich'];
const r2 = x => Math.round(x * 100) / 100;

/* the menu entries, plain and forced */
{
  const bad = [], seen = {}, hmax = {}, tris = {};
  for (const w of W3) for (let v = 0; v < 300; v++) {
    const H = X.forDef(w, v), e = X.validate(H);
    if (e.length) bad.push(w + '#' + v + ': ' + e[0]);
    seen[w + ':' + H.frame.kind] = 1; hmax[w] = Math.max(hmax[w] || 0, X.heightOf(H)); tris[w] = Math.max(tris[w] || 0, H.tris);
    for (const k of ['mural', 'roof', 'finish']) seen[k + ':' + H.style[k]] = 1;
  }
  T.ok('900 menu houses keep every rule', !bad.length, bad.slice(0, 4).join(' | '));
  T.ok('every frame kind is drawn from the menus', X.KINDS.every(k => W3.some(w => seen[w + ':' + k])), JSON.stringify(seen));
  T.ok('every mural kind, roof and finish is drawn', ['wall', 'frieze', 'panel', 'none'].every(m => seen['mural:' + m]) &&
    ['flat', 'terrace', 'sheet', 'half'].every(r => seen['roof:' + r]) && ['bare', 'part', 'render'].every(f => seen['finish:' + f]), JSON.stringify(seen));
  T.ok('the table\'s heights bound every house', W3.every(w => hmax[w] <= X.MOD_DIMS[X.MOD[w]].h), JSON.stringify(hmax));
  T.ok('every house under its cap', W3.every(w => tris[w] <= X.CAP[w]), JSON.stringify(tris));
  const forced = [];
  for (const w of W3) for (const f of X.KINDS) for (let v = 0; v < 40; v++) { const H = X.forDef(w, v, { frame: f }), e = X.validate(H); if (H.frame.kind !== f || e.length) forced.push(w + '~' + f + '#' + v + ': ' + (e[0] || H.frame.kind)); }
  T.ok('every forced frame keeps every rule', !forced.length, forced.slice(0, 4).join(' | '));
  /* the slope forms (sphere 02's brief): every form on every frame keeps every rule; the street floor stands at the form's drop
     over the downhill ground, the uphill door on it; the forms' takes cover the lot drops 0 to 8 m with no gap */
  const sl = [];
  for (const w of W3) for (const f of X.KINDS) for (const dk of Object.keys(X.DROPS)) for (let v = 0; v < 12; v++) {
    const H = X.forDef(w, v, { frame: f, drop: dk }), e = X.validate(H), F = H.frame;
    const street = r2(F.plinth + F.hs.slice(0, F.nd).reduce((a, b) => a + b, 0));
    if (e.length || F.dropKind !== dk || (F.nd && street !== F.drop)) sl.push(w + '~' + f + '+' + dk + '#' + v + ': ' + (e[0] || 'street ' + street + ' vs drop ' + F.drop));
  }
  T.ok('every slope form on every frame keeps every rule, its street floor at its drop', !sl.length, sl.slice(0, 4).join(' | '));
  const gaps = [];
  for (const w of W3) { const tk = Object.values(X.takes(w)).sort((p, q) => p.drop - q.drop);
    if (tk[0].take[0] !== 0 || tk[tk.length - 1].take[1] < 8) gaps.push(w + ' covers ' + tk[0].take[0] + '-' + tk[tk.length - 1].take[1]);
    for (let i = 1; i < tk.length; i++) { if (tk[i].take[0] !== tk[i - 1].take[1]) gaps.push(w + ' gap at ' + tk[i].take[0]); if (tk[i].take[0] - tk[i - 1].drop > 1.75) gaps.push(w + ' shows ' + r2(tk[i].take[0] - tk[i - 1].drop) + ' m of skirt'); }
    if (tk.some(k => k.take[1] - k.drop > X.forDef(w, 0).frame.skirt)) gaps.push(w + ' a gap over its skirt'); }
  T.ok('the slope forms take every lot drop from 0 to 8 m, the skirt showing at most 1.75 m', !gaps.length, gaps.join(' | '));
}

/* wall to wall: a run of row houses abuts with no gap; an end house's party wall stands on its west lot line */
{
  let x = 0, gaps = [];
  for (let i = 0; i < 12; i++) {
    const w = W3[i % 3 === 2 ? 1 : 0], H = X.forDef(w, i, { frame: 'row' }), F = H.frame, L = H.lot;
    const west = x + L.w / 2 + F.cx - F.W / 2, east = west + F.W;
    if (Math.abs(west - x) > 1e-6 || Math.abs(east - (x + L.w)) > 1e-6) gaps.push(i + ': ' + west + '-' + east + ' on ' + x + '-' + (x + L.w));
    x += L.w;
  }
  T.ok('twelve row houses stand wall to wall', !gaps.length, gaps.join(' | '));
  const E = X.forDef('middle', 5, { frame: 'end' });
  T.ok('an end house\'s party wall is its west lot line', Math.abs(E.frame.cx - E.frame.W / 2 + E.lot.w / 2) < 1e-9 && E.frame.faces.some(f => f.id === 'E'));
}

/* order-free and repeatable */
{
  const A = X.forDef('middle', 7), B = X.forDef('middle', 7);
  T.ok('the same seed draws the same house', X.signature(A) === X.signature(B));
  const k = Object.keys(A.slots).find(s => A.slots[s] === 'glass' || A.slots[s] === 'tib' || A.slots[s] === 'grille');
  const N = X.edit(A, { slot: k, part: 'blank' }), diff = Object.keys(A.slots).filter(s => A.slots[s] !== N.slots[s]);
  T.ok('an edit moves only its slot', diff.length === 1 && diff[0] === k, diff.join(','));
}

/* the negatives */
const row = X.forDef('poor', 2, { frame: 'row' });
T.neg('a window on a party wall is caught', H => X.RULES['nothing on a party wall'](H).length === 0,
  X.edit(row, { slot: 'W.1.0', part: 'glass' }), row);
const bare = (() => { for (let v = 0; v < 200; v++) { const H = X.forDef('poor', v); if (H.style.finish === 'bare') return H; } })();
T.neg('a terrace on an unfinished house is caught', H => X.RULES['an unfinished house has no finished roof'](H).length === 0,
  X.edit(bare, { slot: 'F.roof', part: 'terrace' }), bare);
const bal = (() => { for (let v = 0; v < 200; v++) { const H = X.forDef('middle', v); if (H.slots['F.bal.1']) return H; } })();
T.neg('a balcony door with no balcony is caught', H => X.RULES['a balcony has its door'](H).length === 0,
  X.edit(bal, { slot: 'F.bal.1', part: null }), bal);
T.neg('a wall mural on a bare house is caught', H => X.RULES['a mural of its kind on a rendered wall'](H).length === 0,
  X.edit(X.edit(bare, { style: 'mural', value: 'wall' }), { style: 'muralSet', value: 'chev-palopo' }), bare);
T.neg('a house wider than its lot is caught', H => X.RULES['on its lot'](H).length === 0,
  (() => { const H = JSON.parse(JSON.stringify(row)); H.frame.W += .5; return H; })(), row);
const slope = X.forDef('middle', 3, { frame: 'end', drop: 'two' });
T.neg('a window in a buried storey is caught', H => X.RULES['nothing in the buried storeys'](H).length === 0,
  X.edit(slope, { slot: 'B.0.0', part: 'glass' }), slope);
const walked = (() => { for (let v = 0; v < 200; v++) { const H = X.forDef('middle', v); if (H.frame.stair) return H; } })();
T.neg('a walked roof with no stair is caught', H => X.RULES['a walked roof has its stair'](H).length === 0,
  (() => { const H = JSON.parse(JSON.stringify(walked)); H.frame.stair = false; return H; })(), walked);
T.neg('a roof stair in too shallow a light well is caught', H => X.RULES['the roof stair fits'](H).length === 0,
  (() => { const H = JSON.parse(JSON.stringify(walked)); H.frame.D += 1.2; H.frame.cz -= .6; return H; })(), walked);
T.neg('a slope house with no uphill door is caught', H => X.RULES['a door onto the uphill street'](H).length === 0,
  X.edit(slope, { slot: 'B.2.0', part: 'glass' }), slope);

/* Godot's copy of the lot table, the menu, the mural sets on disk */
{
  const J = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'atitlan-lots.json'), 'utf8'));
  const tk = {}; for (const w of W3) tk[w] = X.takes(w);
  T.ok('atitlan-lots.json is the record\'s lot table', JSON.stringify(J.MOD_DIMS) === JSON.stringify(X.MOD_DIMS) && JSON.stringify(J.MOD) === JSON.stringify(X.MOD) &&
    JSON.stringify(J.DROPS) === JSON.stringify(tk) && JSON.stringify(J.RETAIN) === JSON.stringify(X.RETAIN), 'rewrite it from XATMOD (node kits/xanadu/tools/xat_lots.js)');
  const M = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'mod-menu.json'), 'utf8'));
  T.ok('the menu lists every def\'s frames', W3.every(w => (M.options[X.MOD[w]] || []).length >= 2), JSON.stringify(Object.keys(M.options)));
  const miss = [];
  for (const id in X.MURAL) { const d = path.join(ROOT, 'core', 'materials', ...X.MURAL[id].lib.split('/')); for (const f of ['albedo.jpg', 'normal.jpg', 'roughness.png', 'meta.json']) if (!fs.existsSync(path.join(d, f))) miss.push(id + '/' + f); }
  T.ok('every mural set is in the library', !miss.length, miss.slice(0, 6).join(', '));
}
T.done();
