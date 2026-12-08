/* kits/interiors/tests/test-vault.js: a room's vaulted ceiling (20-rooms IX.normVault, IX.ceilAt) and the placer keeping every
   piece under it (45-placer vaultLow): Erewhon's citadel put 81 pieces into its barrels and cornices (78n xcCeiling) before
   the rooms carried their vaults (sets/xanadu-citadel.js vaultOf, 2026-12-07).
     node kits/interiors/tests/test-vault.js                                                                              */
'use strict';
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const HERE = path.resolve(__dirname, '..');
const ctx = { console, Math, JSON, Float32Array, Uint16Array, Uint32Array, Set, Map, Object, Array };
ctx.window = ctx; ctx.globalThis = ctx; vm.createContext(ctx);
const core = fs.readdirSync(path.join(HERE, 'src')).filter(f => /^\d/.test(f) && f.endsWith('.js') && f < '50').sort();
for (const f of core) vm.runInContext(fs.readFileSync(path.join(HERE, 'src', f), 'utf8'), ctx, { filename: f });
const IX = vm.runInContext('KratorInteriors', ctx);

/* a fake catalog: tall cupboards that fit under the crown but not at the springing, and a hung lamp */
IX.PROGRAMS.vtest = { require: [{ need: 'cupboards', types: ['storage'], n: 3 }], optional: [{ types: ['lamp'], anchor: 'ceiling', max: 2 }], extra: 0 };
const P = [
  { key: 'v_cup', culture: 'x', type: 'storage', setting: 'indoor', rooms: ['vtest'], anchor: 'floor', clearance: { front: 0.4 }, variants: 1, dims: [[1.0, 0.6, 3.5]] },
  { key: 'v_lamp', culture: 'x', type: 'lamp', setting: 'indoor', rooms: ['vtest'], anchor: 'ceiling', clearance: {}, variants: 1, dims: [[0.6, 0.6, 0.8]] }
];
const BY = {}; P.forEach(d => { BY[d.key] = d; });
const cat = { list: () => P, dims: k => { const a = BY[k].dims[0]; return { w: a[0], d: a[1], h: a[2] }; },
  anchorY: (k, v, at) => BY[k].anchor === 'ceiling' ? at.ceilingY - BY[k].dims[0][2] : at.floorY, build: () => null };

/* 6 m across, 10 m long, 5 m to the crown; the barrel runs along z and springs 1.8 m under the top */
const VAULT = { rise: 1.8, span: 6, axis: [0, 1], c: [3, 5] };
const room = vault => IX.normRoom({ id: 't.vault', kind: 'vtest', poly: [[0, 0], [6, 0], [6, 10], [0, 10]], h: 5, culture: 'x', doors: [{ at: [3, 10], to: 'street', w: 1.2 }], vault: vault });
const R = room(VAULT);
T.ok('the barrel springs rise under the top at the walls and reaches the top at the crown',
  Math.abs(IX.ceilAt(R, 0, 5) - 3.2) < 1e-6 && Math.abs(IX.ceilAt(R, 6, 2) - 3.2) < 1e-6 && Math.abs(IX.ceilAt(R, 3, 7) - 5) < 1e-6);
T.ok('the pointed section is lower than a round one halfway up its side', IX.ceilAt(R, 1.5, 5) < 3.2 + 1.8 * Math.sqrt(0.75));
T.ok('a cornice hangs within its band of every wall and nowhere else', (function () {
  const C = room({ cornice: 0.95, band: 1.0 });
  return Math.abs(IX.ceilAt(C, 0.5, 5) - 4.05) < 1e-6 && Math.abs(IX.ceilAt(C, 3, 9.5) - 4.05) < 1e-6 && IX.ceilAt(C, 3, 5) === 5;
})());

/* every placed piece's top under the vault over its footprint's corners and centre */
const clips = (Rm, plan) => plan.placements.filter(function (p) {
  const d = BY[p.key], h = d.dims[0][2], c = Math.cos(p.ry || 0), s = Math.sin(p.ry || 0), hw = d.dims[0][0] / 2, hd = d.dims[0][1] / 2;
  let lo = 1e9;
  for (const [a, b] of [[-hw, -hd], [hw, -hd], [hw, hd], [-hw, hd], [0, 0]]) lo = Math.min(lo, IX.ceilAt(R, p.x + a * c + b * s, p.z - a * s + b * c));
  return p.y + h > lo + 0.03;
});
const furnish = Rm => IX.furnishRoom(Rm, cat, { seed: 3 });
T.neg('a room without its vault stands cupboards into the barrel; with it, none', Rm => clips(Rm, furnish(Rm)).length === 0, room(null), room(VAULT));
const plan = furnish(R);
T.ok('the cupboards the room requires still stand (under the crown)', plan.placements.filter(p => p.key === 'v_cup').length === 3, plan.report && plan.report.missing);
const lamps = plan.placements.filter(p => p.key === 'v_lamp');
T.ok('a hung lamp hangs from the vault over it, not from the crown line in the air', lamps.length > 0 && lamps.every(p => p.y + 0.8 <= IX.ceilAt(R, p.x, p.z) + 1e-3));

/* a set item's vault turns with the item (48b-sets) */
T.ok('an item placed a quarter turn round carries its barrel along x', (function () {
  const it = { key: 't_vault_item', culture: 'x', bodies: [], rooms: [{ id: 'v', kind: 'vtest', poly: [[0, 0], [6, 0], [6, 10], [0, 10]], h: 5, vault: VAULT, doors: [{ at: [3, 10] }] }] };
  const inst = IX.sets.instantiate(it, 0, 0, Math.PI / 2, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  const v = inst.rooms[0].vault;
  return !!v && Math.abs(Math.abs(v.axis[0]) - 1) < 1e-6 && Math.abs(v.axis[1]) < 1e-6;
})());
T.done();
