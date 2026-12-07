#!/usr/bin/env node
/* kits/xanadu/tests/test-temple-hall.js: the modular temples' halls laid out (extra/88wb-xt-temple-hall.js, XTEMPLE.hall;
   PLAN-MODULAR-TEMPLES.md section 5). Over N seeds a tier (default 3000) and N/4 an Order: the layout is plain data and the same
   for the same record; the seats drawn are exactly the seats counted; every item stands inside its room; the axis is clear from
   the street door to the offerings; one thing stands on the throne and the throne has its steps; no seat or altar stands in a
   column; every catalog key exists; each Order's sanctum carries what it venerates. Negatives, each a fault and its fix.
     node kits/xanadu/tests/test-temple-hall.js [N]  */
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88wb-xt-temple-hall.js'));
require(path.join(__dirname, '..', 'extra', '88wc-xt-grand.js'));
const XL = require(path.join(__dirname, '..', 'extra', '88wab-xt-lore-books.js'));
const XO = require(path.join(__dirname, '..', 'extra', '88v-xt-orders.js'));
const N = +process.argv[2] || 3000, NO = Math.max(150, Math.round(N / 4));
const seedOf = i => 1000003 * i + 17;
const SIZE = { xanadu_court_honey_altar: [2.1, .95], xanadu_court_milk_altar: [2.1, .95], xanadu_court_lamp_tree: [.9, .9], xanadu_court_censer: [.6, .6],
  xanadu_common_hour_drum: [1.4, 1.4], xanadu_common_alarm_gong: [1.55, .72], xanadu_court_floor_cushions: [1.3, .9],
  xanadu_common_dream_cot: [.9, 2.0], qiblai_court_hospital_chirurgy_bed: [2.02, .96] };

/* what is wrong with a hall: [] when it is sound */
function faults(t, H) {
  const bad = [], S = H.sanctum, Nv = H.nave, room = r => r === 'nave' ? Nv : S, zf = Math.max(...H.items.filter(i => i.kind === 'dais').map(i => i.z + i.d / 2));
  const seats = H.items.filter(i => i.kind === 'seat' || i.seat);
  if (seats.length !== X.seats(t) || H.seats !== seats.length) bad.push('seats drawn ' + seats.length + ', counted ' + X.seats(t));
  const foc = H.items.filter(i => i.layer === 'focus' && i.kind !== 'image'), dais = H.items.filter(i => i.kind === 'dais');
  if (foc.length !== 1) bad.push('on the throne: ' + foc.length);
  /* the Order's image: in a great sanctum of an Order (XTEMPLE.imageOf), on the top step behind what is venerated, under the
     ceiling, the kora behind the throne at least 1.4 m */
  const img = H.items.filter(i => i.kind === 'image'), I = X.imageOf(t), top = dais[dais.length - 1];
  if (img.length !== (I ? 1 : 0)) bad.push('images ' + img.length + ', ' + (I ? 'one' : 'none') + ' owed');
  for (const m of img) {
    if (!top || Math.abs(m.y - (top.y + top.h)) > .01 || m.z - m.d / 2 < top.z - top.d / 2 - .01 || Math.abs(m.x) + m.w / 2 > top.w / 2 + .01) bad.push('the image off its step');
    if (foc[0] && foc[0].z <= m.z + m.d / 2 - .01) bad.push('the image not behind ' + (foc[0].id || foc[0].key));
    if (m.y + m.plinth + m.h > S.h - .1) bad.push('the image through the ceiling');
    if (foc[0] && foc[0].kind === 'venerate' && foc[0].h > m.plinth + m.h * .5) bad.push('what is venerated hides the image');
    if (top && top.z - top.d / 2 - S.z0 < 1.4 - .01) bad.push('the kora behind the throne under 1.4 m');
    if (!(m.s > .8)) bad.push('the image at ' + m.s + ' of life');
  }
  if (dais.length !== X.PARTS[t.slots['sh.throne']].tiers) bad.push('dais steps ' + dais.length);
  for (const i of H.items) {
    if (i.x == null) continue;
    const r = room(i.room), hw = i.kind === 'piece' ? 0 : (i.w || 0) / 2, hd = i.kind === 'piece' ? 0 : (i.d || 0) / 2;
    if (i.x - hw < r.x0 - .02 || i.x + hw > r.x1 + .02 || (i.z != null && (i.z - hd < r.z0 - .02 || i.z + hd > r.z1 + .02))) bad.push(i.kind + ' ' + (i.key || i.part || '') + ' outside the ' + i.room);
    if (!isFinite(i.x) || (i.z != null && !isFinite(i.z)) || (i.y != null && !isFinite(i.y))) bad.push(i.kind + ' not a number');
  }
  /* the axis: 1.4 m clear from the street door to the offerings. Overhead and underfoot do not count; nor does the throne's side */
  for (const i of H.items) {
    if (['runner', 'carpet', 'ceil', 'lampwheel', 'rings', 'hanging', 'muralband', 'back', 'wheel', 'rill', 'lightbands', 'lightshaft', 'gallery', 'boxwall', 'lamptier', 'bowrack', 'lightwall', 'wheelcover', 'hanglamp'].indexOf(i.kind) >= 0) { if (i.kind === 'hanglamp' && i.y < 2.4) bad.push('a lamp hung at head height'); continue; }
    if (i.key === 'xanadu_court_great_chandelier' || i.layer === 'gallery') continue;
    const sz = SIZE[i.key], turned = sz && Math.abs(Math.abs(i.ry) - Math.PI / 2) < .1, hw = sz ? (turned ? sz[1] : sz[0]) / 2 : i.kind === 'seat' ? .3 : .25;
    if (i.room === 'nave' && Math.abs(i.x) - hw < .7 - 1e-6) bad.push(i.kind + ' ' + (i.key || '') + ' in the nave\'s aisle');
    if (i.room === 'sanctum' && i.z > zf + 1.35 && Math.abs(i.x) - hw < .7 - 1e-6) bad.push(i.kind + ' ' + (i.key || '') + ' on the sanctum\'s axis');
  }
  for (const c of H.cols) {
    if (Math.abs(c.x) < 1.2) bad.push('a column on the axis');
    for (const s of seats) if (!s.key && c.room === 'nave' && Math.abs(c.x - s.x) < .5 && Math.abs(c.z - s.z) < .5) bad.push('a seat in a column');
    for (const i of H.items) { const sz = SIZE[i.key]; if (!sz || i.room !== c.room) continue; const turned = Math.abs(Math.abs(i.ry) - Math.PI / 2) < .1;
      if (Math.abs(c.x - i.x) < (turned ? sz[1] : sz[0]) / 2 + c.r - .02 && Math.abs(c.z - i.z) < (turned ? sz[0] : sz[1]) / 2 + c.r - .02) bad.push(i.key + ' in a column'); }
  }
  if (H.portal.w > S.x1 - S.x0 || H.portal.h > Math.min(S.h, Nv.h)) bad.push('the portal is wider or taller than the rooms');
  return bad;
}
const sound = p => faults(p[0], p[1]).length === 0;

const keys = new Set(), kinds = {};
for (const tier of ['chapel', 'temple', 'great']) for (const order of [null].concat(XO.keys)) {
  const n = order ? NO : N, bad = []; let smin = 1e9, smax = 0, imax = 0;
  for (let i = 0; i < n; i++) {
    const t = X.temple({ tier, order, seed: seedOf(i) }), H = X.hall(t), f = faults(t, H);
    if (f.length) bad.push(bad.length < 4 ? i + ' (' + t.frame.kind + '): ' + f.slice(0, 2).join('; ') : null);
    for (const it of H.items) { if (it.key) keys.add(it.key); kinds[it.kind] = (kinds[it.kind] || 0) + 1; }
    smin = Math.min(smin, H.seats); smax = Math.max(smax, H.seats); imax = Math.max(imax, H.items.length);
  }
  T.ok(tier + (order ? ' / ' + order : '') + ': every hall is sound (' + n + ' seeds)', bad.length === 0, bad.filter(Boolean).join(' | ') + (bad.length > 4 ? ' ... ' + bad.length + ' in all' : ''));
  if (!order) console.log('  ' + tier + ': seats ' + smin + '-' + smax + '; most items in a hall ' + imax);
}
console.log('  kinds: ' + Object.keys(kinds).sort().map(k => k + ' ' + kinds[k]).join(', '));
{
  let cat = ''; for (const f of ['xanadu', 'qiblai']) cat += fs.readFileSync(path.join(ROOT, 'kits', 'catalog', 'krator-master-furniture-' + f + '.js'), 'utf8');
  const gone = [...keys].filter(k => cat.indexOf("key: '" + k + "'") < 0);
  T.ok('every catalog piece a hall places exists (' + keys.size + ' keys)', gone.length === 0 && keys.size > 10, 'missing: ' + gone.join(', '));
}
{
  const t = X.temple({ tier: 'temple', order: 'blue', seed: seedOf(4) }), H = X.hall(t);
  T.ok('the layout is plain data', JSON.stringify(H) === JSON.stringify(JSON.parse(JSON.stringify(H))));
  T.ok('the same record gives the same hall', JSON.stringify(H) === JSON.stringify(X.hall(X.temple({ tier: 'temple', order: 'blue', seed: seedOf(4) }))));
  const e = X.hall(X.edit(t, { style: 'order', value: 'gold' })), fa = H.items.find(i => i.layer === 'focus'), fb = e.items.find(i => i.layer === 'focus');
  T.ok('changing the Order by edit changes what stands on the throne and moves no wall', fa.id === 'sleeper' && fb.key === 'xanadu_court_relic_lamp' && JSON.stringify(H.sanctum) === JSON.stringify(e.sanctum) && JSON.stringify(H.nave) === JSON.stringify(e.nave), JSON.stringify([fa, fb]));
}
for (const O of XO.list) {
  let hit = 0; for (let i = 0; i < 60; i++) { const f = X.hall(X.temple({ tier: i % 2 ? 'temple' : 'chapel', order: O.key, seed: seedOf(i) })).items.find(q => q.layer === 'focus'); if (O.venerate.piece ? f.key === O.venerate.piece : f.id === O.venerate.id) hit++; }
  T.ok(O.key + ': ' + O.venerate.name + ' stands on its throne', hit === 60, hit + ' of 60');
}
/* ---- the eight grand chapels of Qiblai: each sound, its showpiece counted as its Order's table says */
{
  const lore = fs.readFileSync(path.join(ROOT, 'LORE.md'), 'utf8'), heads = new Set([...lore.matchAll(/^#{2,3} ([\d.]+?)\.? /gm)].map(m => m[1]));
  const noRef = XL.books.filter(b => !heads.has(b.ref)).map(b => b.ref);
  T.ok('every book of the Library is a real section of LORE.md (' + XL.books.length + ' books)', noRef.length === 0 && new Set(XL.books.map(b => b.id)).size === XL.books.length, 'no heading: ' + noRef.join(', '));
  for (const O of XO.list) {
    const t = X.grand(O.key), H = X.hall(t), f = faults(t, H), want = O.show.n;
    T.ok(O.key + ': ' + O.grand + ' is sound, its showpiece counted (' + H.show.part + ' ' + H.show.count + ', ' + H.seats + ' seats)',
      X.validate(t).length === 0 && f.length === 0 && H.show.part === O.show.part && (want == null ? H.show.count > 0 : H.show.count === want), X.validate(t).concat(f).slice(0, 3).join('; ') + ' count ' + H.show.count);
  }
  const L = X.hall(X.grand('saffron')), ids = new Set(L.shelves.map(s => s.id)), books = new Set(L.shelves.map(s => s.book));
  T.ok('the Library of the Open Record: every shelf has its id, its reading stand and its own book of lore (' + L.shelves.length + ' shelves)',
    L.shelves.length >= 20 && ids.size === L.shelves.length && books.size === Math.min(L.shelves.length, XL.books.length) && L.shelves.every(s => s.book && s.title && s.read) &&
    L.items.filter(i => i.kind === 'readstand').length === L.shelves.length && L.items.find(i => i.layer === 'focus' && i.kind !== 'image').id === 'openrecord' && L.shelves[0].ref === '6.15',
    L.shelves.length + ' shelves, ' + books.size + ' books');
  T.ok('in a town the History Monks still keep the Record sealed', X.hall(X.temple({ tier: 'temple', order: 'saffron', seed: seedOf(3) })).items.find(i => i.layer === 'focus').id === 'record');
}
/* ---- negatives */
const t1 = X.temple({ tier: 'temple', seed: seedOf(2) }), H1 = X.hall(t1), clone = h => JSON.parse(JSON.stringify(h));
const withItem = it => { const h = clone(H1); h.items.push(it); return [t1, h]; };
const fewer = () => { const h = clone(H1); h.items.splice(h.items.findIndex(i => i.kind === 'seat'), 1); return [t1, h]; };
const noFocus = () => { const h = clone(H1); h.items = h.items.filter(i => i.layer !== 'focus'); return [t1, h]; };
T.neg('a piece set down in the nave\'s aisle is caught', sound, withItem({ layer: 'offer', kind: 'piece', room: 'nave', key: 'xanadu_court_censer', x: 0, y: 0, z: H1.nave.z0 + 3, ry: 0 }), [t1, H1]);
T.neg('a seat that was counted and not drawn is caught', sound, fewer(), [t1, H1]);
T.neg('an empty throne is caught', sound, noFocus(), [t1, H1]);
T.neg('a piece outside its room is caught', sound, withItem({ layer: 'flank', kind: 'piece', room: 'sanctum', key: 'xanadu_court_lamp_tree', x: H1.sanctum.x1 + 2, y: 0, z: H1.sanctum.z0 + 1, ry: 0 }), [t1, H1]);
/* ---- the Order's houses (extra/88we): the Grand Library's gallery, the Gjar chapterhouse's eight horns */
{
  require(path.join(__dirname, '..', 'extra', '88we-xt-order-houses.js'));
  const lib = X.orderHouse('library'), HL = X.hall(lib), gj = X.orderHouse('gjar'), HG = X.hall(gj);
  const walks = HL.items.filter(i => i.kind === 'stackwalk'), stairs = HL.items.filter(i => i.kind === 'stackstair'), up = HL.shelves.filter(q => q.level), low = HL.shelves.filter(q => !q.level);
  T.ok('the Grand Library: a walk down each wall of the nave and a flight up to each, joined at the door gallery', walks.length === 2 && stairs.length === 2
    && walks.every(w => stairs.some(q => q.face === w.face && Math.abs(q.z1 - w.z0) < .01 && Math.abs(q.y1 - w.y) < .01))
    && walks.every(w => { const g = HL.items.find(i => i.kind === 'gallery'); return g && Math.abs(g.y - w.y) < .01 && Math.abs(w.z1 - (g.z - g.d / 2)) < .05; }), JSON.stringify(walks));
  T.ok('the gallery has headroom under it and over it, and its flight is a stair not a ladder', walks.every(w => w.y - .26 >= 2.2 && HL.nave.h - w.y >= 2.2 && w.w >= 1.1)
    && stairs.every(q => { const pitch = Math.atan(q.y1 / (q.z1 - q.z0)) * 180 / Math.PI; return pitch > 25 && pitch < 40 && q.w >= 1; }), JSON.stringify(stairs));
  T.ok('every upper shelf is read standing on the walk, and no lower shelf stands behind a flight', up.length >= 8
    && up.every(q => walks.some(w => w.face === q.face && q.read.z >= w.z0 && q.read.z <= w.z1 && Math.abs(q.read.y - w.y) < .01 && Math.abs(q.read.x) > HL.nave.x1 - w.w))
    && low.filter(q => q.room === 'nave').every(q => stairs.every(st => q.face !== st.face || q.z0 >= st.z1)), up.length + ' upper shelves');
  T.ok('every shelf of the library has an id and a book of its own place, on both levels', new Set(HL.shelves.map(q => q.id)).size === HL.shelves.length && HL.shelves.every(q => q.book && q.title && q.ref)
    && HL.show.count === HL.shelves.reduce((n, q) => n + q.count, 0), HL.shelves.length + ' shelves, ' + HL.show.count + ' boxes');
  const horns = HG.items.filter(i => i.kind === 'horn'), desks = HG.items.filter(i => i.kind === 'readstand');
  T.ok('the Gjar chapterhouse: eight horns in the east wall, a watch desk before each, the Record sealed on the throne', horns.length === 8 && desks.length === 8 && HG.show.count === 8
    && horns.every(h => h.face === 1 && desks.some(d => Math.abs(d.z - h.z) < .01 && d.x < h.x)) && HG.items.find(i => i.layer === 'focus' && i.kind !== 'image').id === 'record');
  T.ok('neither house carries the Prismarch\'s seat, which is Qiblai\'s', !HL.items.concat(HG.items).some(i => i.key === 'qiblai_court_prismarch_seat'));
}
/* the Orders' images: each Order names a statue of kits/xanadu/extra/77a, and its size there is the mesh's */
{ global.atob = global.atob || (b => Buffer.from(b, 'base64').toString('binary'));
  require(path.join(__dirname, '..', 'extra', '77a-xa-statue-cast.js'));
  const bad = [], ids = new Set();
  for (const k of XO.keys) { const I = XO.get(k).image; if (!I) { bad.push(k + ': no image'); continue; } ids.add(I.id);
    const n = XA_STATUES.findIndex(q => q.id === I.id); if (n < 0) { bad.push(k + ': no statue ' + I.id); continue; }
    const P = xaStatueGeo(n).pos, b = [1e9, 1e9, 1e9, -1e9, -1e9, -1e9];
    for (let i = 0; i < P.length; i += 3) for (let a = 0; a < 3; a++) { b[a] = Math.min(b[a], P[i + a]); b[a + 3] = Math.max(b[a + 3], P[i + a]); }
    const m = { w: b[3] - b[0], d: b[5] - b[2], h: b[4] };
    for (const q of ['w', 'd', 'h']) if (Math.abs(m[q] - I[q]) > .011) bad.push(k + ': ' + q + ' ' + I[q] + ', the mesh ' + m[q].toFixed(3));
    if (I.seated !== XA_STATUES[n].seated) bad.push(k + ': seated ' + I.seated); }
  T.ok('every Order names its statue, and the size it gives is the mesh\'s (77a)', bad.length === 0 && ids.size === XO.keys.length, bad.join(' | '));
  const G = X.grands(), ok = G.every(t => { const m = X.hall(t).items.find(i => i.kind === 'image'); return m && m.id === XO.get(t.style.order).image.id && m.s >= 1.5; });
  T.ok('each grand chapel seats its Order\'s image, at one and a half times life or more', ok, G.map(t => { const m = X.hall(t).items.find(i => i.kind === 'image'); return t.style.order + ' ' + (m ? m.s + ' x, ' + m.h + ' m' : 'none'); }).join(', ')); }
T.done();
