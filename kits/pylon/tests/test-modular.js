#!/usr/bin/env node
/* kits/pylon/tests/test-modular.js: Pylon modular houses (PYLMOD, extra/88p-pyl-mod-record.js).
   Verifies across 30,000 seeds (10,000 per wealth tier: poor, middle, rich):
     - every generated house passes PYLMOD.validate(H), stays on its lot, and stays under CAP[wealth];
     - strictly flat parapets, parabolic barrel vaults, hex pods, or geodesic/hex-lattice caps (zero pitched thatch/shingle/tile);
     - strictly white render / board-formed ferrocrete / orange / saffron / gunmetal / rust palette (zero red adobe);
     - single locked geometric profile family ('tombstone', 'stadium', or 'pointed_hex') across all portals, windows, and fins;
     - mandatory procedural industrial rigging on every poor, folk_banded_box, and crawler_workshop building;
     - lockedSlots ['frame', 'F.roof', 'profile', 'rig'] and opt-in cross-kit detailMix grafts forbidding colonial/floral/thatch/classical. */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KRAND = globalThis.KRAND;
const KMH = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
require(path.join(ROOT, 'core', 'modhouse', '20-modhouse-donors.js'));
const P = require(path.join(__dirname, '..', 'extra', '88p-pyl-mod-record.js'));

const N_PER_WEALTH = +process.argv[2] || 10000; /* 30,000 seeds total across poor, middle, rich */
const sound = H => P.validate(H).length === 0;

let totalSeeds = 0;
for (const wealth of ['poor', 'middle', 'rich']) {
  const bad = [], sigs = new Set(), kinds = {}, profiles = {};
  let tmax = 0, tsum = 0;
  for (let i = 0; i < N_PER_WEALTH; i++) {
    totalSeeds++;
    const dm = i % 10 === 0 ? { rate: 0.45, donors: { shell: 0.5, 'iziz-vernacular': 0.4, dilihan: 0.2, marr: 0.4, talia: 0.4 } } : undefined;
    const H = P.house({ wealth, seed: 1000003 * i + 41, id: wealth + '-' + i, detailMix: dm });
    const v = P.validate(H);
    if (v.length && bad.length < 5) bad.push(i + ': ' + v.slice(0, 3).join('; '));
    else if (v.length) bad.push(null);
    sigs.add(P.signature(H));
    kinds[H.frame.kind] = (kinds[H.frame.kind] || 0) + 1;
    profiles[H.style.profile] = (profiles[H.style.profile] || 0) + 1;
    tmax = Math.max(tmax, H.tris); tsum += H.tris;
  }
  T.ok(wealth + ': every house passes all rules (' + N_PER_WEALTH + ' seeds)', bad.length === 0,
    bad.filter(Boolean).join(' | ') + (bad.length > 5 ? ' ... ' + bad.length + ' in all' : ''));
  console.log('  ' + wealth + ': ' + sigs.size + ' distinct of ' + N_PER_WEALTH + '; frames ' + JSON.stringify(kinds) +
    '; profiles ' + JSON.stringify(profiles) + '; tris mean ' + Math.round(tsum / N_PER_WEALTH) + ', max ' + tmax + ' (cap ' + P.CAP[wealth] + ')');

  const expectedFrames = P.WEALTH[wealth].frame.map(e => e[0]);
  const missingFrames = expectedFrames.filter(fk => !kinds[fk]);
  T.ok(wealth + ': every frame morphology in menu is generated', missingFrames.length === 0, missingFrames.join(', '));
  T.ok(wealth + ': all 3 profile families (tombstone, stadium, pointed_hex) generated',
    profiles.tombstone > 0 && profiles.stadium > 0 && profiles.pointed_hex > 0);
}
T.ok('ran at least 30,000 seeds across poor/middle/rich', totalSeeds >= 30000, 'total=' + totalSeeds);

const H0 = P.house({ wealth: 'middle', seed: 9191, id: 'p-9191' });
T.ok('deterministic in (wealth, seed) and plain JSON data',
  JSON.stringify(H0) === JSON.stringify(P.house({ wealth: 'middle', seed: 9191, id: 'p-9191' })) &&
  JSON.stringify(JSON.parse(JSON.stringify(H0))) === JSON.stringify(H0));
T.ok('lockedSlots locks frame, F.roof, profile, rig',
  ['frame', 'F.roof', 'profile', 'rig'].every(s => P.LOCKED.indexOf(s) >= 0));

const find = (w, pred) => {
  for (let i = 0; i < 4000; i++) {
    const h = P.house({ wealth: w, seed: 7919 * i + 13 });
    if (pred(h)) return h;
  }
  throw new Error('no house found for ' + w);
};

/* Negatives: pitched thatch/tile roof, red adobe, mixed profiles, missing industrial rig, locked-slot & colonial/floral/classical grafts */
const folk = find('middle', h => h.frame.kind === 'folk_banded_box' && h.style.profile === 'tombstone');
const badPitchedRoof = P.edit(folk, { slot: 'F.roof', part: 'pitchedThatchGable' });
T.neg('pitched thatch/clay-tile roof is refused', sound, badPitchedRoof, folk);

const badAdobe = KMH.clone(folk); badAdobe.style.wallTone = 'red_adobe';
T.neg('red adobe wallTone is refused', sound, badAdobe, folk);

const badMixedProfile = P.edit(folk, { slot: 'F.win', part: 'winStadium' });
T.neg('mixing stadium window onto tombstone-locked building is refused', sound, badMixedProfile, folk);

const richSlab = find('rich', h => h.frame.kind === 'pill_fin_slab' && h.style.profile === 'stadium');
const badMixedFin = P.edit(richSlab, { slot: 'F.fin', part: 'finPointedHex' });
T.neg('mixing pointed_hex fin onto stadium-locked slab is refused', sound, badMixedFin, richSlab);

const workshop = find('middle', h => h.frame.kind === 'crawler_workshop');
const badNoRig = P.edit(workshop, { slot: 'rig', part: 'rigNone' });
T.neg('removing industrial rigging on crawler_workshop is refused', sound, badNoRig, workshop);

const poorRing = find('poor', h => h.frame.kind === 'ring_portal_house');
const badPoorNoRig = P.edit(poorRing, { slot: 'rig', part: 'rigNone' });
T.neg('removing industrial rigging on poor salvage house is refused', sound, badPoorNoRig, poorRing);

const goodGraft = P.edit(workshop, { graft: 'G.awning', part: 'shell:blast_visor' });
const badLockedGraft = P.edit(workshop, { graft: 'profile', part: 'shell:blast_visor' });
T.neg('grafting locked slot profile is refused', sound, badLockedGraft, goodGraft);

const badColonialGraft = P.edit(workshop, { graft: 'G.door_trim', part: 'marr:cantera_stoop' });
T.neg('grafting colonial marr:cantera_stoop onto Pylon house is refused', sound, badColonialGraft, goodGraft);

const badClassicalGraft = P.edit(workshop, { graft: 'G.window_grill', part: 'talia:lotus_jali' });
const goodGrillGraft = P.edit(workshop, { graft: 'G.window_grill', part: 'shell:spiked_bars' });
T.neg('grafting classical talia:lotus_jali onto Pylon house is refused', sound, badClassicalGraft, goodGrillGraft);

T.done();
