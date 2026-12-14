#!/usr/bin/env node
/* Archmen modular-house record test (kits/archmen/PLAN.md, step A0) on tools/ktest.js.
   Over many seeds on each ground and standing: every rule holds (menus, no black voids, no glass, style by ground, the spire
   mark, the chief's seat, the lake platform, thatch pitch, doors a body passes, herds on the plateau only, scarce metal,
   a household's rooms, the triangle cap); the grounds build their own frames; variety; determinism; a one-slot edit; and
   negatives, each a fault the rules catch and its fix they pass. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
const AM = require(path.join(__dirname, '..', 'src', '88p-am-mod-record.js'));

const N = +process.argv[2] || 3000;
const frames = {};
for (const ground of AM.GROUNDS) {
  for (const standing of AM.STANDINGS) {
    const broken = [], sigs = new Set(), states = {};
    let rooms = 0, herds = 0;
    for (let i = 0; i < N; i++) {
      const H = AM.house({ standing, ground, seed: 700001 * i + 31, id: `am-${ground}-${standing}-${i}` });
      const v = AM.validate(H);
      if (v.length && broken.length < 4) broken.push(`${H.id} (${H.frame.kind}): ${v.join('; ')}`);
      if (i < 500) sigs.add(AM.signature(H));
      const fk = ground + '/' + H.frame.kind; frames[fk] = (frames[fk] || 0) + 1;
      states[H.state] = (states[H.state] || 0) + 1;
      rooms += H.interior.rooms.length;
      if (H.slots.yard === 'herdKraal') herds++;
    }
    console.log(`  ${ground}/${standing}: ${sigs.size}/500 distinct; rooms ${(rooms / N).toFixed(2)} a house; states ${JSON.stringify(states)}; herds ${herds}`);
    T.ok(`${ground}/${standing}: every house keeps every rule (${N} seeds)`, broken.length === 0, broken.join(' | '));
    T.ok(`${ground}/${standing}: varied (over 300 of 500 distinct)`, sigs.size > 300, `${sigs.size}/500`);
    if (ground !== 'laterite') T.ok(`${ground}/${standing}: no herds off the plateau`, herds === 0, herds);
  }
}
console.log('  frames: ' + JSON.stringify(frames));
T.ok('each ground builds its own frames', ['strand/cone', 'laterite/compound', 'laterite/tower', 'laterite/dome', 'lake/apse'].every(k => frames[k] > 0) &&
  !frames['strand/apse'] && !frames['lake/cone'] && !frames['strand/compound'], JSON.stringify(frames));
let lh = 0; for (let i = 0; i < 400; i++) { const H = AM.house({ standing: 'lineage', ground: 'laterite', seed: 9100 + i, work: 'herder' }); if (H.slots.yard === 'herdKraal') lh++; }
T.ok('herders keep a kraal on the laterite plateau', lh === 400, lh);

/* determinism and a one-slot edit */
const A = AM.house({ standing: 'lineage', ground: 'strand', seed: 4242 }), B = AM.house({ standing: 'lineage', ground: 'strand', seed: 4242 });
T.ok('deterministic in (standing, ground, seed)', JSON.stringify(A) === JSON.stringify(B));
const E = AM.edit(A, { slot: 'paint', part: 'paintBands' });
const changed = Object.keys(E.slots).filter(k => E.slots[k] !== A.slots[k]);
T.ok('a one-slot edit changes that slot only', changed.length <= 1 && E.slots.paint === 'paintBands', changed.join(','));
const C1 = AM.house({ standing: 'chief', ground: 'lake', seed: 77 });
T.ok('a chief on the lake builds three na round a patio on a platform', C1.frame.nas.length === 3 && C1.style.plinthH >= AM.LAKE_PLATFORM, C1.frame.nas.length + ' na, ' + C1.style.plinthH + ' m');
T.ok('an abandoned house plans no rooms', AM.house({ standing: 'commoner', ground: 'strand', seed: 5, state: 'abandoned' }).interior.skip != null);

/* negatives: the fault fails the rules, the fix passes */
const ok0 = h => AM.validate(h).length === 0;
const door0 = Object.keys(A.slots).find(k => k.indexOf('door.') === 0);
T.neg('an open hole for a door is a black void, refused', ok0, AM.edit(A, { slot: door0, part: 'openDoor' }), A);
T.neg('a glazed vent is refused', ok0, AM.edit(A, { slot: 'vent.main', part: 'glassVent' }), A);
const lake = AM.house({ standing: 'commoner', ground: 'lake', seed: 31 });
T.neg('a lake house below the platform height fails', ok0, AM.edit(lake, { style: 'plinthH', value: 0.4 }), lake);
T.neg('a lived house without its spire fails', ok0, AM.edit(A, { slot: 'top', part: 'topNone' }), A);
const chief = AM.house({ standing: 'chief', ground: 'strand', seed: 12 });
T.neg('a chief without carved jambs fails', ok0, AM.edit(chief, { slot: 'jamb', part: 'plainJamb' }), chief);
const herd = AM.house({ standing: 'lineage', ground: 'laterite', seed: 9100, work: 'herder' });
const strandHerd = AM.house({ standing: 'lineage', ground: 'strand', seed: 9100 });
T.neg('a herd kraal on the strand fails', ok0, AM.edit(strandHerd, { slot: 'yard', part: 'herdKraal' }), strandHerd);
T.ok('the plateau herd passes', ok0(herd), AM.validate(herd).join('; '));
const poor = AM.house({ standing: 'commoner', ground: 'strand', seed: 8, frame: 'cone' });
T.neg('a cone of shallow pitch fails (the Arch\'s rain)', ok0, (() => { const h = JSON.parse(JSON.stringify(poor)); h.frame.huts[0].roofH = 1.2; return h; })(), poor);
T.neg('a cone roof on a lake house fails (style by ground)', ok0, AM.edit(lake, { slot: 'roof', part: 'coneThatch' }), lake);
T.done();
