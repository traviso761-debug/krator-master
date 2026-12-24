#!/usr/bin/env node
/* Salt-Thirsters shack record test (kits/salt-thirsters/PLAN.md, step S1) on tools/ktest.js.
   Over many seeds at each site and standing: every rule holds (menus, no black voids, frames by site, the bay fits its barrel,
   Dry-Tongue's mark on the court, doors a body passes, stores bounded by their containers, a household's rooms, the triangle
   cap); the sites build their own frames; scrap sheet stays scarce; variety; determinism; a one-slot edit; and negatives,
   each a fault the rules catch and its fix they pass. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const S = require(path.join(__dirname, '..', 'src', '88p-sth-mod-record.js'));

const N = +process.argv[2] || 3000;
const frames = {};
let scrap = 0, roofed = 0;
for (const site of S.SITES) {
  for (const standing of S.STANDINGS) {
    const broken = [], sigs = new Set(), wears = {};
    let rooms = 0;
    for (let i = 0; i < N; i++) {
      const H = S.house({ standing, site, seed: 700001 * i + 53, id: `sth-${site}-${standing}-${i}` });
      const v = S.validate(H);
      if (v.length && broken.length < 4) broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
      if (i < 500) sigs.add(S.signature(H));
      const fk = site + '/' + H.frame.kind; frames[fk] = (frames[fk] || 0) + 1;
      wears[H.wear] = (wears[H.wear] || 0) + 1;
      rooms += H.interior.rooms.length;
      if (H.frame.kind === 'leanto' || H.frame.kind === 'cartshack') { roofed++; if (H.slots.roof === 'sheetRoof') scrap++; }
    }
    console.log(`  ${site}/${standing}: ${sigs.size}/500 distinct; rooms ${(rooms / N).toFixed(2)} a house; wear ${JSON.stringify(wears)}`);
    T.ok(`${site}/${standing}: every house keeps every rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
    const want = standing === 'court' ? 40 : 150;   /* the court is one household: fewer menus */
    T.ok(`${site}/${standing}: varied (over ${want} of 500 distinct)`, sigs.size > want, `${sigs.size}/500`);
  }
}
console.log('  frames: ' + JSON.stringify(frames));
T.ok('each site builds its own frames', ['culvert/bay', 'culvert/leanto', 'highway/cartshack', 'highway/tentshack', 'solta/sackhut'].every(k => frames[k] > 0) &&
  !frames['highway/bay'] && !frames['solta/bay'] && !frames['culvert/sackhut'] && !frames['highway/sackhut'], JSON.stringify(frames));
T.ok('scrap sheet is scarce (at most one shack in six that could take it)', scrap / roofed <= 1 / 6 + 0.02, (scrap / roofed).toFixed(3));
let kh = 0; for (let i = 0; i < 2000; i++) { const H = S.house({ standing: 'raider', site: 'highway', seed: 300 + i }); if (H.slots.wall === 'kershefWall') kh++; }
T.ok('no kershef on the highway camp', kh === 0, kh);

/* determinism and a one-slot edit */
const A = S.house({ standing: 'sworn', site: 'highway', seed: 4242, frame: 'cartshack' }), B = S.house({ standing: 'sworn', site: 'highway', seed: 4242, frame: 'cartshack' });
T.ok('deterministic in (standing, site, seed)', JSON.stringify(A) === JSON.stringify(B));
const E = S.edit(A, { slot: 'dress', part: 'skins' });
const changed = Object.keys(E.slots).filter(k => E.slots[k] !== A.slots[k]);
T.ok('a one-slot edit changes that slot only', changed.length <= 1 && E.slots.dress === 'skins', changed.join(','));
const court = S.house({ standing: 'court', site: 'culvert', seed: 77, frame: 'bay' });
T.ok('Dry-Tongue\'s bay is two cells under the barrel with the cracked waterskin', court.frame.cells.length === 2 && court.slots.dress === 'waterskin' && court.slots.roof === 'shellRoof', JSON.stringify(court.slots));
T.ok('a failing shack plans no rooms', S.house({ standing: 'raider', site: 'highway', seed: 5, wear: 'failing' }).interior.skip != null);
const jars = S.house({ standing: 'raider', site: 'culvert', seed: 1, frame: 'leanto' });
const withJars = S.edit(jars, { slot: 'annex', part: 'waterJars' });
T.ok('an annex reports what it holds, by good and container', S.holds(withJars).length === 1 && S.holds(withJars)[0].good === 'water');

/* negatives: the fault fails the rules, the fix passes */
const ok0 = h => S.validate(h).length === 0;
T.neg('an open hole for a door is a black void, refused', ok0, S.edit(A, { slot: 'door.c0', part: 'openDoor' }), A);
T.neg('a bare window hole is refused', ok0, S.edit(A, { slot: 'win.c0', part: 'openVent' }), A);
const road = S.house({ standing: 'raider', site: 'highway', seed: 31, frame: 'leanto' });
T.neg('kershef on the highway camp fails', ok0, S.edit(road, { slot: 'wall', part: 'kershefWall' }), road);
T.neg('Dry-Tongue\'s house without the cracked waterskin fails', ok0, S.edit(court, { slot: 'dress', part: 'cloak' }), court);
T.neg('a bay that leaves no passage fails', ok0, (() => { const h = JSON.parse(JSON.stringify(court)); h.frame.cells[0].z1 = h.frame.cells[0].z0 + 4.4; return h; })(), court);
T.neg('a cart-bed roof on a tent fails (roofs by frame)', ok0, (() => { const t = S.house({ standing: 'sworn', site: 'highway', seed: 9, frame: 'tentshack' }); return S.edit(t, { slot: 'roof', part: 'cartRoof' }); })(),
  S.house({ standing: 'sworn', site: 'highway', seed: 9, frame: 'tentshack' }));
const store = S.edit(S.edit(S.house({ standing: 'sworn', site: 'solta', seed: 12, frame: 'sackhut' }), { slot: 'annex', part: 'saltSacks' }), { style: 'annexN', value: 3 });
T.neg('an annex counting more sacks than its slab takes fails (the cargo rule)', ok0, S.edit(store, { style: 'annexN', value: 12 }), store);
T.done();
