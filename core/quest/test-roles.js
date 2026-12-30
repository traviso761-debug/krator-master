/* core/quest/test-roles.js: validates core/quest/role_flags.json and core/quest/roles/*.json (with negatives).
     node core/quest/test-roles.js */
'use strict';
const fs = require('fs');
const path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const R = require('./roles.js');

const ROOT = path.resolve(__dirname, '..', '..');
const FLAGS_PATH = path.join(__dirname, 'role_flags.json');
const ROLES_DIR = path.join(__dirname, 'roles');
const read = p => JSON.parse(fs.readFileSync(p, 'utf8'));

const flags = read(FLAGS_PATH);
const ferrs = R.validateFlags(flags);
T.ok('role_flags.json is sound', ferrs.length === 0, ferrs.slice(0, 5).join('; '));
T.ok('every flag defaults to false', flags.every(f => f.default === false));

const missingRefs = [];
for (const f of flags) for (const r of f.refs || []) if (!fs.existsSync(path.join(ROOT, r))) missingRefs.push(f.id + ' ' + r);
T.ok('every flag ref exists in repo', missingRefs.length === 0, missingRefs.join('; '));

const files = fs.readdirSync(ROLES_DIR).filter(f => f.endsWith('.json')).sort();
T.ok('site role gate files exist', files.length >= 3, files.join(', '));
const allGates = [];
for (const f of files) {
  const site = f.replace(/\.json$/, '');
  const gates = read(path.join(ROLES_DIR, f));
  const errs = R.validateGates(gates, flags);
  T.ok(f + ': every gate is sound and references registered flags', errs.length === 0, errs.slice(0, 5).join('; '));
  T.ok(f + ': every gate matches site ' + site, gates.every(g => g.site === site));
  for (const g of gates) allGates.push(g);
}
T.ok('gate_ids are unique across all sites', new Set(allGates.map(g => g.gate_id)).size === allGates.length);

/* evaluation: default empty flags NEVER trigger any role gate */
T.ok('empty flags {} trigger zero role gates (generic stranger default)', allGates.every(g => !R.evaluateGate(g, {})));
const gihonAudience = allGates.find(g => g.gate_id === 'gihon.heir_private_audience');
T.ok('granting quest.gihon_heir_summons unlocks gihon.heir_private_audience',
  R.evaluateGate(gihonAudience, {'quest.gihon_heir_summons': true}));
T.ok('forbids flag event.gihon_mint_fugitive blocks gihon.heir_private_audience even with summons',
  !R.evaluateGate(gihonAudience, {'quest.gihon_heir_summons': true, 'event.gihon_mint_fugitive': true}));

/* negatives */
const clone = o => JSON.parse(JSON.stringify(o));
const goodFlag = clone(flags[0]);
T.neg('a flag defaulting to true is caught', list => R.validateFlags(list).length === 0,
  [Object.assign(clone(goodFlag), {default: true})], [goodFlag]);
T.neg('a mismatched flag id prefix is caught', list => R.validateFlags(list).length === 0,
  [Object.assign(clone(goodFlag), {id: 'event.fulcrum_sibling'})], [goodFlag]);
const goodGate = clone(allGates[0]);
T.neg('a gate referencing an unregistered flag is caught', list => R.validateGates(list, flags).length === 0,
  [Object.assign(clone(goodGate), {requires_any: ['quest.unregistered_fake']})], [goodGate]);
T.neg('a gate missing generic fallback dialogue is caught', list => R.validateGates(list, flags).length === 0,
  [Object.assign(clone(goodGate), {fallback: {dialogue_key: '', behavior: ''}})], [goodGate]);

T.done();
