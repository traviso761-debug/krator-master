#!/usr/bin/env node
/* Jimjam modular-house record test (PLAN-MODULAR-HOUSES.md, J0) on tools/ktest.js.
   Over many seeds in each wealth and ward: every rule holds (menus, slots, the frame's own parts, no black voids, glass on
   the rich and a middle shop front only, marble as rich trim only, no scrap, party walls only on row houses, spouts on
   flat roofs, a dome over a room, chawl households, rooms for the households, doors a body passes, on its lot, the cap);
   each wealth builds its own frames and every frame is reached; each ward pulls its frame; variety; determinism; a
   one-slot edit; growth by a storey; the interior item; a pinned digest over the default houses; and negatives, each a
   fault the rules catch and its fix they pass. */
'use strict';
const path = require('path');
const crypto = require('crypto');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const JJ = require(path.join(__dirname, '..', 'extra', '88p-jj-mod-record.js'));

const N = +process.argv[2] || 1200;
const WEALTHS = ['poor', 'middle', 'rich'];
const frames = {};
for (const wealth of WEALTHS) {
  for (const ward of [null].concat(JJ.WARDS)) {
    const broken = [], sigs = new Set();
    let glass = 0, marble = 0;
    for (let i = 0; i < N; i++) {
      const H = JJ.house({ wealth, ward, seed: 700001 * i + 13, id: `jj-${wealth}-${ward}-${i}` });
      const v = JJ.validate(H);
      if (v.length && broken.length < 4) broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
      if (i < 400) sigs.add(JJ.signature(H));
      frames[wealth + '/' + H.frame.kind] = (frames[wealth + '/' + H.frame.kind] || 0) + 1;
      for (const k in H.slots) {
        const p = JJ.PARTS[H.slots[k]];
        if (p.glass && !(wealth === 'middle' && k === 'win.main.F.0')) glass++;
        if (p.marble) marble++;
      }
    }
    const w = `${wealth}/${ward || 'any'}`;
    T.ok(`${w}: every house keeps every rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
    T.ok(`${w}: varied (over 250 of 400 distinct)`, sigs.size > 250, `${sigs.size}/400`);
    if (wealth !== 'rich') T.ok(`${w}: no glass and no marble below the rich (bar a shop front)`, glass === 0 && marble === 0, `glass ${glass}, marble ${marble}`);
    else T.ok(`${w}: the rich have glass and marble trim`, glass > 0 && marble > 0, `glass ${glass}, marble ${marble}`);
  }
}
for (const [f, ws] of Object.entries(JJ.FRAMES))
  for (const w of ws) T.ok(`frame ${f} is built for ${w}`, frames[w + '/' + f] > 0, frames[w + '/' + f]);
T.ok('no house is built on a frame of another wealth', Object.keys(frames).every(k => { const [w, f] = k.split('/'); return JJ.FRAMES[f].indexOf(w) >= 0; }), Object.keys(frames).join(' '));

/* the wards pull their frames */
const wardOf = (ward, wealth, n) => { const c = {}; for (let i = 0; i < n; i++) { const H = JJ.house({ wealth, ward, seed: 31 * i + 5 }); c[H.frame.kind] = (c[H.frame.kind] || 0) + 1; } return c; };
T.ok('the strand ward builds strand houses', (wardOf('strand', 'poor', 100).strand || 0) === 100);
T.ok('the hanḍu belt builds farmsteads', (wardOf('handu', 'middle', 100).handu || 0) === 100);
const kw = wardOf('kiln', 'poor', 200);
T.ok('the kiln ward is mostly kiln yards', (kw.kiln || 0) > 90, JSON.stringify(kw));
const nw = wardOf(null, 'poor', 300);
T.ok('no strand or hanḍu house in the city without its ward', !nw.strand && !nw.handu, JSON.stringify(nw));
T.ok('a kiln yard has a kiln trade', Array.from({ length: 60 }, (_, i) => JJ.house({ wealth: 'poor', ward: 'kiln', seed: i, frame: 'kiln' })).every(H => JJ.KILN_TRADES.indexOf(H.frame.trade) >= 0));
T.ok('a shophouse has a census trade', Array.from({ length: 60 }, (_, i) => JJ.house({ wealth: 'middle', frame: 'shophouse', seed: i })).every(H => JJ.TRADES.indexOf(H.frame.trade) >= 0));
T.ok('a trade asked for is kept', JJ.house({ wealth: 'middle', frame: 'shophouse', trade: 'dyer', seed: 3 }).frame.trade === 'dyer');

/* the axes */
const fired = new Set(), states = new Set(), walls = new Set();
for (let i = 0; i < 300; i++) { const H = JJ.house({ wealth: WEALTHS[i % 3], seed: i }); fired.add(H.style.fired); states.add(H.style.state); walls.add(H.style.walls); }
T.ok('every birth-reading is drawn', JJ.FIRED.every(f => fired.has(f)), [...fired].join(','));
T.ok('every state is drawn', JJ.STATES.every(s => states.has(s)), [...states].join(','));
T.ok('every wall style is drawn', JJ.WALLS.every(s => walls.has(s)), [...walls].join(','));
T.ok('the rich are never worn', Array.from({ length: 200 }, (_, i) => JJ.house({ wealth: 'rich', seed: i })).every(H => H.style.state !== 'worn'));
T.ok('a chawl holds 3 to 8 households', Array.from({ length: 200 }, (_, i) => JJ.house({ wealth: 'poor', frame: 'chawl', seed: i })).every(H => H.frame.households >= 3 && H.frame.households <= 8));
T.ok('storeys asked for are kept', JJ.house({ wealth: 'middle', frame: 'tower', storeys: 5, seed: 9 }).frame.storeys === 5);

/* determinism, edit, growth */
const A = JJ.house({ wealth: 'middle', seed: 4242 }), B = JJ.house({ wealth: 'middle', seed: 4242 });
T.ok('the same seed gives the same house', JSON.stringify(A) === JSON.stringify(B));
const winK = Object.keys(A.slots).find(k => k.indexOf('win.') === 0 && A.slots[k] !== 'winJali');
const Ed = JJ.edit(A, { slot: winK, part: 'winJali' });
T.ok('a one-slot edit changes that slot only', Ed.slots[winK] === 'winJali' && Object.keys(A.slots).filter(k => k !== winK).every(k => A.slots[k] === Ed.slots[k]) && JJ.validate(Ed).length === 0);
const C = JJ.house({ wealth: 'poor', frame: 'chawl', storeys: 2, seed: 77 }), G = JJ.grow(C);
T.ok('a chawl grows by a storey', G.frame.storeys === 3 && G.frame.bodies[0].hs.length === 3 && G.interior.bodies[0].levels.length === 3, G.frame.storeys);
T.ok('the grown chawl keeps every rule', JJ.validate(G).length === 0, JJ.validate(G).join('; '));
T.ok('the grown house has its new windows', JJ.winFaces(G.frame, G.frame.bodies[0]).every(f => G.slots['win.main.' + f + '.2']));
const Y = JJ.grow(JJ.house({ wealth: 'poor', frame: 'yard', seed: 12 }));
T.ok('a yard house grows a room over its cell, its vault become a terrace with spouts', Y.frame.storeys === 2 && Y.slots['roof.main'] !== 'vaultBrick' && (!JJ.PARTS[Y.slots['roof.main']].flat || Y.slots.gutter === 'spouts'), Y.slots['roof.main']);
T.ok('the grown yard house keeps every rule', JJ.validate(Y).length === 0, JJ.validate(Y).join('; '));
const Tw = JJ.house({ wealth: 'middle', frame: 'tower', storeys: 5, seed: 8 });
T.ok('a five-storey tower does not grow', JJ.grow(Tw) === Tw);
T.ok('a haveli does not grow', (H => JJ.grow(H) === H)(JJ.house({ wealth: 'rich', frame: 'haveli', seed: 2 })));

/* the interior item */
for (const f of Object.keys(JJ.FRAMES)) {
  const w = JJ.FRAMES[f][0], H = JJ.house({ wealth: w, frame: f, ward: f === 'strand' || f === 'handu' || f === 'kiln' ? f : null, seed: 101 });
  const I = H.interior, b0 = I.bodies[0];
  T.ok(`${f}: the item is a jimjam residence with a body per range`, I.culture === 'jimjam' && I.residence && I.bodies.length === H.frame.bodies.length && I.units === H.frame.households);
  T.ok(`${f}: every body has a door on its wall line, levels for its storeys and a program a level`,
    I.bodies.every((b, i) => { const fb = H.frame.bodies[i]; return b.doors.length === fb.doors.length && b.levels.length === fb.hs.length && b.program.length === fb.hs.length &&
      b.doors.every(d => { const [x, z] = d.at; const xs = b.poly.map(p => p[0]), zs = b.poly.map(p => p[1]);
        const onX = Math.abs(x - Math.min(...xs)) < 1e-3 || Math.abs(x - Math.max(...xs)) < 1e-3, onZ = Math.abs(z - Math.min(...zs)) < 1e-3 || Math.abs(z - Math.max(...zs)) < 1e-3; return onX || onZ; }); }));
  T.ok(`${f}: the top level is a full storey, the rest a slab less`, b0.levels[b0.levels.length - 1].h === H.frame.bodies[0].hs[0] && (b0.levels.length < 2 || Math.abs(b0.levels[0].h - (H.frame.bodies[0].hs[0] - JJ.SLAB)) < 1e-6));
}

T.ok('one seed in two frames gives two item keys (the page caches a plan by key)', JJ.house({ wealth: 'rich', frame: 'haveli', seed: 9 }).interior.key !== JJ.house({ wealth: 'rich', frame: 'villa', seed: 9 }).interior.key);
T.ok('a grown house has a new item key', G.interior.key !== C.interior.key);

/* the pinned digest over the default houses */
const dig = crypto.createHash('sha256');
for (const w of WEALTHS) for (let i = 0; i < 40; i++) dig.update(JSON.stringify(JJ.house({ wealth: w, seed: i * 97 + 1 })));
const D = dig.digest('hex').slice(0, 16);
console.log('digest', D);
T.ok('the default houses are pinned', D === '706d9f16a920b64e', D);

/* negatives: a fault each rule catches, and its fix */
const base = () => JJ.house({ wealth: 'middle', frame: 'shophouse', seed: 55 });
const broke = rule => H => { const v = JJ.validate(H); if (v.some(x => x.indexOf(rule) === 0)) throw new Error(v.join('; ')); return true; };
const ed = (d) => JJ.edit(base(), d);
T.neg('an open doorway is refused', broke('no black voids'), ed({ slot: 'door.main.0', part: 'doorOpen' }), ed({ slot: 'door.main.0', part: 'doorPlank' }));
T.neg('an open window is refused', broke('no black voids'), ed({ slot: 'win.main.F.1', part: 'winOpen' }), ed({ slot: 'win.main.F.1', part: 'winShutter' }));
T.neg('glass above the shop front of a middle house is refused', broke('glass on'), ed({ slot: 'win.main.F.1', part: 'winPane' }), ed({ slot: 'win.main.F.1', part: 'winGut' }));
T.neg('a marble podium on a middle house is refused', broke('marble is trim'), ed({ slot: 'plinth', part: 'plinthMarble' }), ed({ slot: 'plinth', part: 'plinthBrick' }));
T.neg('marble walls are refused', broke('marble is trim'), ed({ style: 'walls', value: 'marble' }), ed({ style: 'walls', value: 'red' }));
T.neg('scrap is refused', broke('no scrap'), ed({ style: 'scrap', value: 1 }), ed({ style: 'scrap', value: 0 }));
T.neg('a flat roof with no spouts is refused', broke('spouts'), ed({ slot: 'gutter', part: 'gutterNone' }), ed({ slot: 'gutter', part: 'spouts' }));
T.neg('a kiln on a shophouse is refused', broke('the frame'), ed({ slot: 'feat.1', part: 'kilnClamp' }), ed({ slot: 'feat.1', part: null }));
T.neg('a missing window slot is refused', broke('every door and window'), ed({ slot: 'win.main.F.1', part: null }), ed({ slot: 'win.main.F.1', part: 'winJali' }));
T.neg('an unknown birth-reading is refused', broke('the fired'), ed({ style: 'fired', value: 'gold' }), ed({ style: 'fired', value: 'crown' }));
T.neg('an abandoned house is refused', broke('worn only'), ed({ style: 'state', value: 'abandoned' }), ed({ style: 'state', value: 'worn' }));
T.ok('the base house keeps every rule', JJ.validate(base()).length === 0, JJ.validate(base()).join('; '));
{
  const H = base();
  const V = JSON.parse(JSON.stringify(JJ.house({ wealth: 'rich', frame: 'villa', seed: 5 }))); V.frame.party = true;
  const V0 = JJ.house({ wealth: 'rich', frame: 'villa', seed: 5 });
  T.neg('party walls on a villa are refused', broke('party walls'), V, V0);
  const Ch = JSON.parse(JSON.stringify(JJ.house({ wealth: 'poor', frame: 'chawl', seed: 5 }))); const Ch2 = JSON.parse(JSON.stringify(Ch)); Ch.frame.households = 9;
  T.neg('a chawl of nine households is refused', broke('chawl households'), Ch, Ch2);
  const Lt = JSON.parse(JSON.stringify(H)); Lt.lot.w = Lt.need.w - 1;
  T.neg('a house wider than its lot is refused', broke('on its lot'), Lt, H);
  const Dm = JJ.house({ wealth: 'rich', frame: 'villa', seed: 5 }); const Dm2 = JSON.parse(JSON.stringify(Dm)); Dm2.frame.bodies[0].program[1] = [];
  T.neg('a dome over no room is refused', broke('a dome over'), Dm2, Dm);
}
T.done();
