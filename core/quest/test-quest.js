/* core/quest/test-quest.js: KQUEST's records and the sites' hooks.
     node core/quest/test-quest.js
   Validates every core/quest/hooks/*.json, resolves every Pinnacle Rock hook against godot/data/pinnacle_rock/plan.json,
   and checks each negative fails on a fault and passes on its fix. */
'use strict';
const fs = require('fs');
const path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const KQUEST = require('./quest.js');

const ROOT = path.resolve(__dirname, '..', '..');
const HOOKS = path.join(__dirname, 'hooks');
const read = p => JSON.parse(fs.readFileSync(p, 'utf8'));

const files = fs.readdirSync(HOOKS).filter(f => f.endsWith('.json')).sort();
T.ok('there is a hooks file', files.length > 0, 'none in ' + HOOKS);
const all = [];
for (const f of files) {
  const list = read(path.join(HOOKS, f));
  const site = f.replace(/\.json$/, '');
  const errs = KQUEST.validateAll(list);
  T.ok(f + ': every hook is a sound record', errs.length === 0, errs.slice(0, 5).join('; '));
  T.ok(f + ': every hook is for site ' + site, KQUEST.bySite(list, site).length === list.length);
  const missing = [];
  for (const h of list) for (const r of h.refs || []) if (!fs.existsSync(path.join(ROOT, r))) missing.push(h.id + ' ' + r);
  T.ok(f + ': every ref is a file in the repo', missing.length === 0, missing.join('; '));
  for (const h of list) all.push(h);
}
const ids = all.map(h => h.id);
T.ok('hook ids are unique across every site', new Set(ids).size === ids.length);

/* Pinnacle Rock, against its plan */
const planPath = path.join(ROOT, 'godot', 'data', 'pinnacle_rock', 'plan.json');
const plan = fs.existsSync(planPath) ? read(planPath) : null;
T.ok('the Pinnacle Rock plan is there', !!plan, planPath);
const pin = read(path.join(HOOKS, 'pinnacle-rock.json'));
T.ok('Pinnacle Rock has 10 to 12 hooks', pin.length >= 10 && pin.length <= 12, 'got ' + pin.length);
const resolve = at => KQUEST.resolveAt(at, plan) != null;
const perr = KQUEST.validateAll(pin, resolve);
T.ok('every Pinnacle Rock giver and step resolves on the plan', perr.length === 0, perr.slice(0, 5).join('; '));
const kinds = new Set(pin.map(h => h.kind));
T.ok('Pinnacle Rock hooks span at least eight kinds', kinds.size >= 8, [...kinds].join(','));
const usesXyz = pin.some(h => KQUEST.ats(h).some(([, at]) => KQUEST.atKey(at)[0] === 'xyz'));
T.ok('no Pinnacle Rock hook falls back on coordinates', !usesXyz);
const GOODS = ['grain', 'roasted_meat', 'cured_hides', 'glow_fungus', 'fungus_ale', 'silk_cloth', 'cordage',
  'leather_tack', 'scrap_iron', 'bone_spears', 'lamp_oil', 'dried_fish'];
const badGoods = pin.flatMap(h => Object.keys((h.rewards && h.rewards.goods) || {})).filter(g => GOODS.indexOf(g) < 0);
T.ok('reward goods are the town\'s goods', badGoods.length === 0, badGoods.join(','));
const p0 = KQUEST.resolveAt({lot: 'town.0'}, plan);
T.ok('a lot resolves to its position', p0 && p0.z === -358 && p0.y > 200, JSON.stringify(p0));
const foot = KQUEST.resolveAt({lift: 'lift-north', end: 'foot'}, plan), top = KQUEST.resolveAt({lift: 'lift-north'}, plan);
T.ok('a lift resolves to its capstan and its foot', foot && top && top.y - foot.y > 100, JSON.stringify([top, foot]));
const ch = KQUEST.resolveAt({cavern: 'hall'}, plan), cd = KQUEST.resolveAt({cavern: 'door'}, plan);
T.ok('the Deep Root resolves its hall under the top and its door on it', ch && cd && cd.y - ch.y > 15, JSON.stringify([ch, cd]));
const xyz = KQUEST.resolveAt({xyz: [1, 2, 3]}, plan);
T.ok('xyz resolves as given', xyz && xyz.x === 1 && xyz.y === 2 && xyz.z === 3);

/* negatives: each fails on the fault and passes on the fix */
const good = JSON.parse(JSON.stringify(pin[0]));
const clone = o => JSON.parse(JSON.stringify(o));
const sound = list => KQUEST.validateAll(list).length === 0;
const other = Object.assign(clone(good), {id: 'q-pinnacle-rock-other'});
T.neg('a duplicate id is caught', sound, [good, clone(good)], [good, other]);
T.neg('a bad kind is caught', sound, [Object.assign(clone(good), {kind: 'smuggle'})], [good]);
T.neg('an unresolvable lot is caught', list => KQUEST.validateAll(list, resolve).length === 0,
  [Object.assign(clone(good), {giver: {role: 'nobody', at: {lot: 'town.99999'}}})], [good]);
T.neg('a missing premise is caught', sound, [Object.assign(clone(good), {premise: ''})], [good]);
T.neg('an at naming two references is caught', sound,
  [Object.assign(clone(good), {giver: {role: 'x', at: {lot: 'town.0', deck: 'deck-fin-n0'}}})], [good]);
T.neg('an id off its site is caught', sound, [Object.assign(clone(good), {id: 'q-girder-lift-rope'})], [good]);
T.done();
