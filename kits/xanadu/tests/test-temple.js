#!/usr/bin/env node
/* kits/xanadu/tests/test-temple.js: the modular temples' records (extra/88w-xt-temple-record.js, the Orders extra/88v-xt-orders.js;
   PLAN-MODULAR-TEMPLES.md section 9, step T0). Over N seeds a tier (default 10 000) with no Order, and N/4 for each of the eight
   Orders: every temple keeps every rule; the record is plain data; the same seed gives the same temple; an edit by slot id changes
   that slot alone; changing the Order by edit moves no mass and no slot, and changes what is venerated and the Order's room; the
   crown stands on the sanctum; an Order's predisposition is strong and not absolute; the dome ruling holds in Qiblai; the Orders'
   colours are the Qiblai kit's; every catalog key named exists. Negatives, each a fault and its fix.
     node kits/xanadu/tests/test-temple.js [N]  */
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const X = require(path.join(__dirname, '..', 'extra', '88w-xt-temple-record.js'));
global.XTEMPLE = X;
const XO = require(path.join(__dirname, '..', 'extra', '88v-xt-orders.js'));
const N = +process.argv[2] || 10000, NO = Math.max(200, Math.round(N / 4));
const TIERS = ['chapel', 'temple', 'great'];
const seedOf = i => 1000003 * i + 17;
const sound = t => X.validate(t).length === 0;
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

/* ---- every temple keeps every rule; the counts */
const used = {};
for (const tier of TIERS) {
  for (const order of [null].concat(XO.keys)) {
    const n = order ? NO : N, bad = [], sigs = new Set(), plans = {};
    let tmax = 0, tsum = 0, smin = 1e9, smax = 0, first = 0, hmax = 0, crownLow = 0;
    for (let i = 0; i < n; i++) {
      const t = X.temple({ tier, order, seed: seedOf(i) });
      const v = X.validate(t);
      if (v.length) bad.push(bad.length < 4 ? i + ': ' + v.slice(0, 2).join('; ') : null);
      sigs.add(X.signature(t)); if (i === Math.min(n, 1000) - 1) first = sigs.size;
      plans[t.frame.kind] = (plans[t.frame.kind] || 0) + 1;
      for (const k in t.slots) used[t.slots[k]] = (used[t.slots[k]] || 0) + 1;
      const H = X.heights(t), s = X.seats(t);
      if (!(H.crownTip > H.massTop && H.crownTip > H.flankTop)) crownLow++;
      tmax = Math.max(tmax, t.tris); tsum += t.tris; smin = Math.min(smin, s); smax = Math.max(smax, s); hmax = Math.max(hmax, H.crownTip);
    }
    const label = tier + (order ? ' / ' + order : '');
    T.ok(label + ': every temple keeps every rule (' + n + ' seeds)', bad.length === 0, bad.filter(Boolean).join(' | ') + (bad.length > 4 ? ' ... ' + bad.length + ' in all' : ''));
    T.ok(label + ': the crown is the highest point of every temple', crownLow === 0, crownLow + ' with something above the crown');
    if (!order) {
      console.log('  ' + tier + ': ' + sigs.size + ' distinct of ' + n + '; plans ' + JSON.stringify(plans) + '; tris mean ' + Math.round(tsum / n) + ', max ' + tmax +
        ' (cap ' + X.CAP[tier] + '); seats ' + smin + '-' + smax + '; tallest ' + hmax + ' m');
      const n1 = Math.min(n, 1000);
      T.ok(tier + ': most temples differ (distinct > 90% of the first ' + n1 + ' seeds)', first > n1 * .9, first + ' of ' + n1);
      T.ok(tier + ': every plan of the tier turns up', X.TIER[tier].frame.every(e => plans[e[0]] > 0), JSON.stringify(plans));
    }
  }
}
/* ---- the great tier in Qiblai, each Order: its grammar (no domes, Tibetan detail, the Order's wash) and its showpiece */
for (const order of XO.keys) {
  const bad = []; let shows = 0;
  for (let i = 0; i < NO; i++) {
    const t = X.temple({ tier: 'great', order, site: 'qiblai', seed: seedOf(i) }), v = X.validate(t);
    if (v.length) bad.push(bad.length < 4 ? i + ': ' + v.slice(0, 2).join('; ') : null);
    for (const k in t.slots) used[t.slots[k]] = (used[t.slots[k]] || 0) + 1;
    if (t.slots.show === XO.get(order).show.part && t.style.family === 'tibetan' && !X.PARTS[t.slots.crown].dome) shows++;
  }
  T.ok('great / ' + order + ' in Qiblai: every chapel keeps every rule, its showpiece its Order\'s (' + NO + ' seeds)', bad.length === 0 && shows === NO, bad.filter(Boolean).join(' | ') + '; ' + shows + ' of ' + NO);
}
/* ---- the eight grand chapels (extra/88wc): fixed records, each as it was fixed */
{
  global.XORDER = XO; const XG = require(path.join(__dirname, '..', 'extra', '88wc-xt-grand.js'));
  for (const O of XO.list) {
    const G = XG[O.key], t = X.grand(O.key), H = X.heights(t), crown = (G.edits.find(e => e[0] === 'crown') || [])[1];
    T.ok(O.key + ': ' + O.grand + ' keeps every rule, in Qiblai\'s grammar, as fixed (' + t.frame.kind + ', ' + t.slots.crown + ', tip ' + H.crownTip + ' m)',
      X.validate(t).length === 0 && t.wealth === 'great' && t.style.site === 'qiblai' && t.frame.kind === G.plan && t.slots.crown === crown && t.slots.show === O.show.part &&
      !X.PARTS[t.slots.crown].dome && H.crownTip <= 34 && t.id === 'qb_grand_' + O.key && JSON.stringify(t) === JSON.stringify(X.grand(O.key)), X.validate(t).slice(0, 2).join('; ') + ' tip ' + H.crownTip);
  }
}
/* ---- the Order's own grammar (site 'order') and its two houses (extra/88we): the Grand Library of Longsong, the Singing Gjar's chapterhouse */
{
  const XH = require(path.join(__dirname, '..', 'extra', '88we-xt-order-houses.js')), NOT = ['chhatri', 'onion', 'tiledome', 'pishtaq', 'minaret', 'fchhatri', 'chhatris', 'bastion', 'beacon', 'keyhole'];
  for (const tier of ['chapel', 'temple', 'great']) {
    const bad = [];
    for (let i = 0; i < NO; i++) {
      const t = X.temple({ seed: seedOf(i), tier, order: 'saffron', site: 'order' }), v = X.validate(t);
      if (v.length && bad.length < 5) bad.push(i + ': ' + v[0]);
      for (const k of ['crown', 'crown.nave', 'front', 'flank.L', 'flank.R']) if (NOT.indexOf(t.slots[k]) >= 0 && bad.length < 5) bad.push(i + ': ' + k + ' ' + t.slots[k]);
      if ((t.style.family !== 'tibetan' || t.style.skin !== 'wash') && bad.length < 5) bad.push(i + ': ' + t.style.family + ' ' + t.style.skin);
    }
    T.ok(tier + ' / the Order\'s own houses: every one keeps every rule and the Order\'s grammar (' + NO + ' seeds)', bad.length === 0, bad.join(' | '));
  }
  const lib = X.orderHouse('library'), gj = X.orderHouse('gjar');
  for (const t of [lib, gj]) for (const k in t.slots) used[t.slots[k]] = (used[t.slots[k]] || 0) + 1;
  T.ok('the Grand Library of Longsong keeps every rule: a tower of five under a blue cone, the parabolic gate, drum halls, a galleried library', X.validate(lib).length === 0 && lib.id === 'ls_grand_library' && lib.style.site === 'order'
    && lib.frame.kind === 'tower' && lib.slots.crown === 'conical' && lib.slots.front === 'pargate' && lib.slots['flank.L'] === 'drum' && lib.slots.show === 'library' && lib.style.stacks === 2 && lib.style.lit === true
    && X.venerated(lib).id === 'openrecord' && JSON.stringify(lib) === JSON.stringify(X.orderHouse('library')), X.validate(lib).slice(0, 2).join('; '));
  T.ok('the Singing Gjar\'s chapterhouse keeps every rule: a court house, a lookout lantern, the eight horns, the Record sealed', X.validate(gj).length === 0 && gj.id === 'gj_chapterhouse' && gj.style.site === 'order'
    && gj.frame.kind === 'court' && gj.slots.crown === 'lantern' && gj.slots.show === 'horns' && X.venerated(gj).id === 'record' && !!gj.frame.court, X.validate(gj).slice(0, 2).join('; '));
  T.ok('every room a house names stands on a mass of its record', ['library', 'gjar'].every(k => X.orderRooms(X.orderHouse(k), k).every(r => r.stands)));
  const fresh = () => X.orderHouse('library');
  T.neg('a beacon on a house of the Order is caught', t => X.validate(t).length === 0, (() => { const t = fresh(); t.slots.crown = 'beacon'; return t; })(), fresh());
  T.neg('the horns in another Order\'s hall are caught', t => X.validate(t).length === 0, (() => { const t = X.grand('crimson'); t.slots.show = 'horns'; return t; })(), X.grand('crimson'));
}
const never = Object.keys(X.PARTS).filter(p => !used[p]);
T.ok('every part in the catalogue is used by some temple', never.length === 0, 'never used: ' + never.join(', '));

/* ---- plain data, the same seed the same temple */
const t0 = X.temple({ tier: 'temple', order: 'crimson', seed: seedOf(5), world: 3 });
T.ok('the record is plain data (it survives JSON whole)', same(t0, JSON.parse(JSON.stringify(t0))));
T.ok('the same seed gives the same temple', same(t0, X.temple({ tier: 'temple', order: 'crimson', seed: seedOf(5), world: 3 })));
T.ok('another seed gives another temple', X.signature(t0) !== X.signature(X.temple({ tier: 'temple', order: 'crimson', seed: seedOf(6), world: 3 })));
T.ok('the record names its tier, its Order and its site', t0.wealth === 'temple' && t0.style.order === 'crimson' && t0.style.site === 'town');

/* ---- an edit is a delta by id */
{
  const e = X.edit(t0, { slot: 'crown', part: 'gyaphib2' }), diff = Object.keys(e.slots).filter(k => e.slots[k] !== t0.slots[k]);
  T.ok('an edit by slot id changes that slot alone', diff.length === 1 && diff[0] === 'crown' && same(e.frame, t0.frame) && same(e.style, t0.style), 'changed: ' + diff.join(', '));
  T.ok('the edited temple is redone (its triangles follow the part)', e.tris - t0.tris === X.PARTS.gyaphib2.tris - X.PARTS[t0.slots.crown].tris, e.tris + ' from ' + t0.tris);
  T.ok('the edit leaves the first record as it was', t0.slots.crown !== 'gyaphib2' || X.temple({ tier: 'temple', order: 'crimson', seed: seedOf(5) }).slots.crown === 'gyaphib2');
}
/* ---- the Order by edit: the dress, the room and what is venerated change; no mass and no slot moves */
{
  let moved = 0, kept = 0, rooms = 0;
  for (let i = 0; i < 200; i++) {
    const a = X.temple({ tier: i % 2 ? 'temple' : 'chapel', order: 'crimson', seed: seedOf(i) }), b = X.edit(a, { style: 'order', value: 'blue' });
    if (!same(a.frame, b.frame) || !same(a.slots, b.slots) || !same(a.lot, b.lot)) moved++;
    if (X.shrine(b).focus.id === 'sleeper' && X.shrine(a).focus.id === 'eye') kept++;
    const ra = X.program(a).find(r => r.role === 'devotion'), rb = X.program(b).find(r => r.role === 'devotion');
    if (ra.kind === 'xt_watch' && rb.kind === 'xt_dreamroom' && ra.id === rb.id) rooms++;
  }
  T.ok('changing the Order by edit moves no mass and no slot', moved === 0, moved + ' of 200 moved');
  T.ok('changing the Order by edit changes what stands on the throne', kept === 200, kept + ' of 200');
  T.ok('changing the Order by edit changes the Order\'s room, in the same walls', rooms === 200, rooms + ' of 200');
}
/* ---- the rooms: every temple has its sanctum, its nave and its side rooms, by kinds the interiors can read */
{
  let bad = 0; const kinds = new Set();
  for (const tier of TIERS) for (const order of [null].concat(XO.keys)) for (let i = 0; i < 100; i++) {
    const P = X.program(X.temple({ tier, order, seed: seedOf(i) })), n = k => P.filter(r => r.kind === k).length;
    for (const r of P) kinds.add(r.kind);
    const side = P.filter(r => r.role === 'affairs' || r.role === 'devotion').length;
    if (n('xt_sanctum') !== 1 || n('xt_nave') !== 1 || side !== X.TIER[tier].sides || P.some(r => !(r.area > 5))) bad++;
  }
  T.ok('every temple has one sanctum, one nave and its tier\'s side rooms', bad === 0, bad + ' wrong');
  console.log('  room kinds: ' + [...kinds].sort().join(', '));
}
/* ---- an Order's predisposition (the owner, 2026-12-07: "strong but not absolute") */
for (const O of XO.list) {
  const want = O.lean.plan[0], plans = {}; let hit = 0; const n = 2000;
  for (let i = 0; i < n; i++) { const k = X.temple({ tier: 'temple', order: O.key, seed: seedOf(i) }).frame.kind; plans[k] = (plans[k] || 0) + 1; if (want.indexOf(k) >= 0) hit++; }
  T.ok(O.key + ': its plan (' + want.join(' or ') + ') is a strong predisposition, not a rule', hit / n > .6 && hit / n < .8 && X.TIER.temple.frame.every(e => plans[e[0]] > 0),
    Math.round(100 * hit / n) + '%; ' + JSON.stringify(plans));
}
{
  const share = (order, part) => { let h = 0; for (let i = 0; i < 2000; i++) if (X.temple({ tier: 'temple', order, seed: seedOf(i) }).slots.crown === part) h++; return h / 2000; };
  const g = share('gold', 'beacon'), none = share(null, 'beacon');
  T.ok('the Beacon\'s lamp room crowns most of its temples and almost no one else\'s', g > .55 && none < .02, 'gold ' + g + ', no Order ' + none);
}
/* ---- the dome ruling (the owner, 2026-12-07: "qiblai will not have domes but other settlements can") */
{
  let qTemple = 0, qChapel = 0, storeys = 0, town = 0;
  for (let i = 0; i < 3000; i++) {
    const a = X.temple({ tier: 'temple', order: 'blue', site: 'qiblai', seed: seedOf(i) }); if (X.PARTS[a.slots.crown].dome || a.frame.kind === 'domed') qTemple++;
    const b = X.temple({ tier: 'chapel', order: 'blue', site: 'qiblai', seed: seedOf(i) });
    if (X.PARTS[b.slots.crown].dome) { qChapel++; if (b.frame.masses.some(m => m.levels.length > 1)) storeys++; }
    if (X.PARTS[X.temple({ tier: 'temple', order: 'blue', seed: seedOf(i) }).slots.crown].dome) town++;
  }
  T.ok('in Qiblai no temple has a dome', qTemple === 0, qTemple + ' domed');
  T.ok('in Qiblai no chapel has one either', qChapel === 0 && storeys === 0, qChapel + ' domed');
  T.ok('in a town the Azure Dream\'s temples are mostly domed', town > 1500, town + ' of 3000');
  T.ok('a forced plan the ruling forbids is not given', X.temple({ tier: 'temple', site: 'qiblai', plan: 'domed', seed: 9 }).frame.kind !== 'domed');
}
/* ---- the seats are counted */
{
  const t = X.temple({ tier: 'temple', seed: seedOf(11) }), n = X.massOf(t.frame, 'nave');
  T.ok('the nave\'s seats are counted from its floor, and fewer than its floor could hold', X.seats(t) > 0 && X.seats(t) <= X.capacity(t) && X.capacity(t) < n.w * n.d,
    X.seats(t) + ' of ' + X.capacity(t) + ' on ' + Math.round(n.w * n.d) + ' m2');
}
/* ---- the Orders' table: the Qiblai kit's colours, the catalog's keys */
{
  const q = fs.readFileSync(path.join(ROOT, 'kits', 'qiblai', 'src', '89q0-qb-helpers.js'), 'utf8');
  const consts = {}; for (const m of q.matchAll(/(QN_ORDER_BLUE2?)=(0x[0-9a-f]+)/g)) consts[m[1]] = +m[2];
  const rows = [...q.matchAll(/\{name:'(\w+)',wall:(0x[0-9a-f]+),trim:[^,]+,band:(0x[0-9a-f]+|QN_ORDER_BLUE2)/g)].map(m => ({ name: m[1], wall: +m[2], band: consts[m[3]] == null ? +m[3] : consts[m[3]] }));
  const off = XO.list.filter((O, i) => !rows[i] || rows[i].name !== O.colour || rows[i].wall !== O.wall || rows[i].band !== O.band).map(O => O.key);
  T.ok('the eight Orders\' colours are the Qiblai kit\'s QSPOKE, spoke for spoke', rows.length === 8 && off.length === 0, rows.length + ' rows; off: ' + off.join(', '));
  let cat = ''; for (const f of ['xanadu', 'qiblai']) cat += fs.readFileSync(path.join(ROOT, 'kits', 'catalog', 'krator-master-furniture-' + f + '.js'), 'utf8');
  const keys = new Set();
  for (const O of XO.list) { if (O.banner) keys.add(O.banner); if (O.venerate.piece) keys.add(O.venerate.piece); for (const p of O.room.pieces) keys.add(p); }
  for (const id in X.PARTS) { const p = X.PARTS[id]; if (p.piece) keys.add(p.piece); for (const k of p.pieces || []) keys.add(k); }
  keys.add('qiblai_court_spoke_banner');
  const gone = [...keys].filter(k => cat.indexOf("key: '" + k + "'") < 0);
  T.ok('every catalog piece the Orders and the parts name exists (' + keys.size + ' keys)', gone.length === 0, 'missing: ' + gone.join(', '));
  T.ok('every Order has its table whole', XO.list.every((O, i) => O.spoke === i && O.venerate.id && O.venerate.name && O.room.kind && O.lean.plan && O.lean.crown && O.record && O.order) && XO.get('blue').spoke === 5 && XO.get(5).key === 'blue' && XO.get('nope') === null);
}

/* ---- negatives: a fault and its fix */
const find = (o, pred) => { for (let i = 0; i < 5000; i++) { const t = X.temple(Object.assign({ seed: seedOf(i) }, o)); if (pred(t)) return t; } throw new Error('no such temple'); };
const tower = find({ tier: 'temple', order: 'crimson' }, t => t.frame.kind === 'tower');
const axial = find({ tier: 'temple' }, t => t.frame.kind === 'axial' && t.slots['flank.L'] && t.slots['nave.E.0.0']);
const domedT = find({ tier: 'temple', order: 'blue' }, t => t.frame.kind === 'domed');
const domedC = find({ tier: 'chapel', order: 'blue' }, t => t.frame.kind === 'domed');
const low = find({ tier: 'chapel' }, t => X.massOf(t.frame, 'sanctum').levels[0] < 4.45 && t.slots['sh.throne'] === 'dais2');
const raise = t => { const c = JSON.parse(JSON.stringify(t)), n = X.massOf(c.frame, 'nave'); n.levels[0] += 40; n.h += 40; return c; };
const nan = t => { const c = JSON.parse(JSON.stringify(t)); c.lot.w = NaN; return c; };
const fewSeats = t => X.edit(t, { style: 'seatFill', value: .01 });
T.neg('a crown\'s part in the nave\'s slot is caught', sound, X.edit(axial, { slot: 'crown.nave', part: 'gyaphib3' }), axial);
T.neg('a mass standing above the sanctum is caught', sound, raise(axial), axial);
T.neg('a dome on a tower is caught', sound, X.edit(tower, { slot: 'crown', part: 'onion' }), tower);
T.neg('a domed temple moved into Qiblai is caught', sound, X.edit(domedT, { style: 'site', value: 'qiblai' }), domedT);
T.neg('a domed chapel moved into Qiblai is caught too', sound, X.edit(domedC, { style: 'site', value: 'qiblai' }), domedC);
T.neg('a flat ceiling under a dome is caught', sound, X.edit(domedT, { slot: 'sh.ceil', part: 'coffers' }), domedT);
T.neg('a jharokha at ground level is caught', sound, X.edit(axial, { slot: 'nave.E.0.0', part: 'jharokha' }), axial);
T.neg('one flanker without its pair is caught', sound, X.edit(axial, { slot: 'flank.L', part: null }), axial);
T.neg('electric light for an Order with none on record is caught', sound, X.edit(tower, { slot: 'sh.light', part: 'chandelier' }),
  X.edit(find({ tier: 'temple', order: 'saffron' }, () => true), { slot: 'sh.light', part: 'chandelier' }));
T.neg('a throne too tall for its room is caught', sound, X.edit(low, { slot: 'sh.throne', part: 'dais3' }), low);
T.neg('a sanctum with nothing on the throne is caught', sound, X.edit(axial, { slot: 'sh.focus', part: null }), axial);
T.neg('a nave that seats too few is caught', sound, fewSeats(axial), axial);
T.neg('a number that is not a number is caught', sound, nan(axial), axial);
T.neg('a part the tier may not have is caught', sound, X.edit(low, { slot: 'crown', part: 'gyaphib3' }), low);
T.done();
