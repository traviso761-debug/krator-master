/* core/simulation/params/golden-parity.gen.js: writes golden-parity.json, the vectors the Godot twins are held to
   (State, step 4: the parity test). node core/simulation/params/golden-parity.gen.js
   Re-cut only on purpose, when the rule or its parameters change: test-params.js fails while the golden's inputs differ
   from the live table. Rows so far: encounter.rule (KPARAMS.encounterRate) over the four kinds. */
'use strict';
const fs = require('fs'), path = require('path');
const P = JSON.parse(fs.readFileSync(path.join(__dirname, 'params.json'), 'utf8'));
const D = JSON.parse(fs.readFileSync(path.join(__dirname, 'danger.json'), 'utf8'));
const K = require('./kparams.js').load(P);
const trunk = D.regions['xanadu-sphere'].sources.find(s => s.id === 'bf07.trunk');
const SRC = {
  bandits: trunk,
  predators: { id: 'golden.predators', kind: 'predators', groups: 6, size: [1, 3], area_km2: 400 },
  patrols: { id: 'golden.patrols', kind: 'patrols', groups: 3, size: [4, 8], along: [[841, 1507.9], [870, 1530], [922, 1595]], reach_km: 2 },
  raids: { id: 'golden.raids', kind: 'raids', groups: 1, size: [10, 20], along: [[912, 1640], [955, 1608]], reach_km: 5 }
};
const CTX = [{}, { hour: 0 }, { hour: 5, party: 1 }, { hour: 18, party: 8, kmh: 10.8 }, { hour: 23, party: 3, hidden: 0.6, kmh: 4.2 },
  { hour: 12, party: 20, hidden: 0.95, kmh: 15 }, { hour: 7, party: 4, hidden: 2, kmh: 0 }];
const rows = [];
for (const [kind, src] of Object.entries(SRC)) for (const c of CTX) {
  const r = K.encounterRate(src, c);
  rows.push({ kind, src, ctx: c, rate: r, p_hour: 1 - Math.exp(-r) });
}
const out = { about: 'Golden vectors for the Godot twins of core/simulation/params (State, step 4). Written by golden-parity.gen.js; do not edit by hand. kinds and party are the inputs the rows were cut with.',
  encounter: { kinds: K.get('encounter.kinds'), party: K.get('encounter.party'), rows } };
fs.writeFileSync(path.join(__dirname, 'golden-parity.json'), JSON.stringify(out, null, 1) + '\n');
console.log('golden-parity.json: ' + rows.length + ' encounter rows');
