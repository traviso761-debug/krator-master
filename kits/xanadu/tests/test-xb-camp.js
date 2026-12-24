#!/usr/bin/env node
/* The Black Ninth's HQ on core/camp's shared outlaw HQ contract (kits/xanadu/extra/88zi-xb-camp.js, XBCAMP; PLAN-BANDITS.md XB3)
   on tools/ktest.js. Over N worlds (default 1,000) a stage: the HQ is laid with no fault; the Tower of the Ninth Spoke's bay holds
   the boss, the vault and the store, the caves' bay the cages, and nothing else falls into either; the forge and the smoke-pot store
   stand downwind beyond their gaps; every fill names a piece the page draws. The sub-camps' row (KCAMP.CULTURES.xb_outlaw) is a
   band of 12-30. Negatives: a caves bay as big as the tower's takes the boss (the sizing rule matters); a smoke store hard by the
   beds is caught by the contract's hazard rule.
     node kits/xanadu/tests/test-xb-camp.js [N] */
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const T = require(path.join(ROOT, 'tools', 'ktest.js'))(__filename);
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
load('core/rand/08-core-rand.js');
['10-camp-cultures.js', '20-camp-census.js', '50-camp-outlaw.js', '52-camp-outlaw-hq.js'].forEach(f => load('core/camp/' + f));
const XB = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88zi-xb-camp.js'));
const N = +process.argv[2] || 1000;
const DRAWN = /^(xb_(bazaar|forge|corral|lhato|gate|tally|wheelhouse|cistern|court|smoke)|xa_xb_(raider|sworn|tower)(\.[a-z]+)?)$/;
const WANT = { boss: 'tower', vault: 'tower', store: 'tower', cages: 'caves' };
for (const stage of ['foothold', 'established', 'surge', 'shattered']) {
  const bad = [];
  for (let w = 0; w < N; w++) {
    const R = XB.hq({ world: w, stage });
    if (R.error) { bad.push(w + ': ' + R.error); continue; }
    for (const s of R.slots) {
      const bay = s.at && s.at.bay, want = WANT[s.kind] || null;
      /* a slot that needs no room (the shattered stage's empty beds) may stand anywhere */
      if ((bay || null) !== want && s.need.area > 0) bad.push(w + ': ' + s.kind + ' in ' + bay);
      const key = s.fill.fill === 'piece' ? s.fill.key : s.fill.house;
      if (!DRAWN.test(key)) bad.push(w + ': ' + s.kind + ' fill ' + key + ' is drawn by nothing');
    }
    const by = {}; R.slots.forEach(s => by[s.kind] = s);
    for (const k of ['forge', 'xb_smoke']) if (!(by[k].at.x > 20)) bad.push(w + ': ' + k + ' not downwind (x ' + by[k].at.x.toFixed(1) + ')');
  }
  T.ok(stage + ': ' + N + ' HQs laid, the tower holds the boss, the vault and the store, the caves the cages, the hazards downwind',
    !bad.length, bad.slice(0, 3).join(' | '));
}
T.ok('determinism: the same world lays the same HQ', JSON.stringify(XB.hq({ world: 7 })) === JSON.stringify(XB.hq({ world: 7 })));
const row = KCAMP.CULTURES.xb_outlaw;
T.ok('the sub-camps row: KCAMP.CULTURES.xb_outlaw, a band of 12-30', !!row && row.band[0] === 12 && row.band[1] === 30);
/* negative: the sizing rule. Bays sized by hand (a caves bay nearly as big as the tower's) put the boss in the caves (the contract fills the
   smallest bay that holds); XBCAMP.hq's sizing keeps it in the tower */
{
  const bossBay = O => KCAMP.outlawHQ(O).slots.find(s => s.kind === 'boss').at.bay;
  const hand = XB.opts({ world: 3 }); hand.goods = { tea: 240, salt: 120, iron: 300 }; hand.shell[0].area = 60; hand.shell[1].area = 55;
  T.neg('the boss is in the tower (bays sized by hand put it in the caves)', o => (o.rec ? o.rec.slots.find(s => s.kind === 'boss').at.bay : bossBay(o.opts)) === 'tower',
    { opts: hand }, { rec: XB.hq({ world: 3 }) });
}
/* negative: a smoke-pot store moved onto the beds is caught by the contract's hazard rule; as laid it is clean */
{
  const O = XB.opts({ world: 5 }); O.goods = { tea: 240, salt: 120, iron: 300 };
  const laid = KCAMP.outlawHQ(O), moved = JSON.parse(JSON.stringify(laid));
  const sm = moved.slots.find(s => s.kind === 'xb_smoke'), beds = moved.slots.find(s => s.kind === 'beds');
  sm.at = { x: beds.at.x, z: beds.at.z, r: sm.at.r };
  T.neg('the smoke store keeps its gap from the beds', R => KCAMP.outlawHQ.validate(R, O).length === 0, moved, laid);
}
T.done();
