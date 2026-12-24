// TARGET: reivers — BF-04 the Red-Chalk Reivers' camp kit (kits/highlands/build.py --reivers; PLAN-REIVERS.md steps R2 to R5).
// [G data]. RVMOD houses (88p) laid out by RVPLAN (88q) and drawn by 88r: the shielings, the bastles by role (the ransom house,
// the loot store, the officers'), the crownless half-peels, each through the company's five stages; the code's pieces and the
// camp gear (88s RVCODE); the lie-ups (sub-camps); and the hold in the gorge at each stage (88u RVHOLD on KCAMP.outlawHQ).

const SHEET = {
  title: 'Red-Chalk Reivers (BF-04) - bastles, half-peels and the hold',
  build: 'highlands-reivers',
  ground: 'meadow',
  groundRepeat: 400,
  haze: 0.0004,
  gap: 6,
  owns: function (k) { return /^rv_/.test(k); },
  panes: [],
  budget: { showcase: { tris: 2500000, calls: 500 } },
  rows: []
};
(function () {
  const STAGES = ['foothold', 'established', 'surge', 'bought-back', 'shattered'];
  const byStage = (family, key, o, label) => SHEET.rows.push({ family: family,
    keys: STAGES.map(function (st, v) { return { key: key, o: Object.assign({ v: v, stage: st }, o), label: label + ' (' + st + ')' }; }) });
  byStage('Poor - shielings through the stages', 'rv_house_poor', {}, 'Shieling');
  SHEET.rows.push({ family: 'Middle - bastles by role (established)',
    keys: ['ransom', 'loot', 'officer', 'officer', 'officer'].map(function (r, v) { return { key: 'rv_house_middle', o: { v: v, role: r, stage: 'established' }, label: 'Bastle (' + r + ') #' + v }; }) });
  byStage('Middle - bastles through the stages', 'rv_house_middle', { role: 'officer' }, 'Bastle');
  byStage('Rich - half-peels through the stages', 'rv_house_rich', {}, 'Half-peel');
  const K = ['toll', 'arrears', 'disc', 'duel', 'yield', 'foundry', 'gun', 'bell', 'booth', 'barmkin', 'tent', 'lookout', 'kitchen', 'picket', 'store', 'vault'];
  SHEET.rows.push({ family: 'The code and the camp gear', keys: K.slice(0, 8).map(function (k, v) { return { key: 'rv_code', o: { v: v, kind: k }, label: k }; }) });
  SHEET.rows.push({ family: 'The code and the camp gear (2)', keys: K.slice(8).map(function (k, v) { return { key: 'rv_code', o: { v: v + 8, kind: k }, label: k }; }) });
  SHEET.rows.push({ family: 'Lie-ups (sub-camps of 12 to 30)',
    keys: [0, 1, 2].map(function (v) { return { key: 'rv_lieup', o: { v: v, visit: v }, label: 'Lie-up, visit ' + v }; }) });
  STAGES.forEach(function (st, v) {
    SHEET.rows.push({ family: 'The hold in the gorge - ' + st, keys: [{ key: 'rv_hold', o: { v: v, stage: st }, label: 'Hold (' + st + ')' }] });
  });
})();
