// node core/delve/test-delve.js — delve sites (20-core-delve.js) and the guarded ruins of Greater Xanadu (sites/30-delve-xanadu.js);
// each check with a negative.
'use strict';
const fs = require('fs'), path = require('path');
const T = require('../../tools/ktest.js')(__filename);
const C = p => path.join(__dirname, '..', p);
require(C('rand/08-core-rand.js'));
const KT = require(C('tags/50-core-tags.js')); require(C('tags/52-core-tags-vocab.js'));
for (const f of ['biome/37-core-traps.js', 'hazard/20-core-hazard.js', 'hazard/22-core-hazard-bore.js', 'hazard/25-core-hazard-ancient.js',
  'delve/20-core-delve.js', 'delve/sites/30-delve-xanadu.js']) eval(fs.readFileSync(C(f), 'utf8'));
const D = globalThis.KDELVE, H = globalThis.KHAZ;
const clone = o => JSON.parse(JSON.stringify(o));
const rules = a => a.fails.map(f => f.rule);

const S = D.SITES.xanadu();
T.ok('five sites', S.length === 5, S.map(s => s.id));
T.ok('ids are the plan\'s', S.map(s => s.id).join() === 'gr-gunprow,gr-stack,gr-kennels,gr-bowl,gr-nowt');
S.forEach(s => {
  const a = D.audit(s);
  T.ok(s.id + ' passes the audit', a.ok, a.fails);
});

// the scale model points and heights read 2026-12-14 (PLAN-GUARDED-RUINS.md section 1)
const PX = { 'gr-gunprow': [890, 1572, 1515], 'gr-stack': [958, 1523, 2631], 'gr-kennels': [1110, 1475, 3453], 'gr-bowl': [1170, 1600, 3791], 'gr-nowt': [1034, 1650, 2715] };
T.ok('every site stands on its planned point and height', S.every(s => s.px[0] === PX[s.id][0] && s.px[1] === PX[s.id][1] && s.elev === PX[s.id][2]));
T.ok('they keep clear of the Black Ninth\'s Dry Hollow and the Goldclaws\' ravine (20 km at least)',
  S.every(s => [[1038, 1552], [942, 1623]].every(p => Math.hypot(s.px[0] - p[0], s.px[1] - p[1]) * 2 >= 20)));

const gp = S[0];
// openings: no void doorway
T.neg('a void doorway fails the openings rule', s => !rules(D.audit(s)).includes('openings'),
  (() => { const s = clone(gp); s.links[0].opening.kind = 'hole'; return s; })(), clone(gp));
// reach
T.neg('a cell no link reaches fails the reach rule', s => !rules(D.audit(s)).includes('reach'),
  (() => { const s = clone(gp); s.cells.push({ id: 'cut-off', kind: 'room', at: [0, 0, 0], size: [3, 3, 3], inside: true, light: 'dark' }); return s; })(), clone(gp));
T.ok('reach walks links both ways', Object.keys(D.reach(gp)).length === gp.cells.length);
// entrances
T.neg('an entrance inside fails', s => !rules(D.audit(s)).includes('entrances'),
  (() => { const s = clone(gp); s.entrances = ['command']; return s; })(), clone(gp));
// size
T.neg('more than eight rooms inside is not a small ruin', s => !rules(D.audit(s)).includes('size'),
  (() => { const s = clone(gp); for (let i = 0; i < 4; i++) { s.cells.push({ id: 'x' + i, kind: 'room', at: [0, -6, 0], size: [3, 3, 3], inside: true, light: 'dark' }); s.links.push({ a: 'gallery', b: 'x' + i, opening: { kind: 'door', state: 'open' } }); } return s; })(), clone(gp));
// tells
T.neg('a hazard with no tell fails', s => !rules(D.audit(s)).includes('tells'),
  (() => { const s = clone(gp); s.hazards[2].hazard.tell = { colour: '#000', fx: null, sound: null, sign: null }; return s; })(), clone(gp));
T.neg('a minefield with no sign fails', s => !rules(D.audit(s)).includes('tells'),
  (() => { const s = clone(gp); delete s.hazards[0].field.sign; return s; })(), clone(gp));
// guardians
T.neg('an unknown guardian key fails', s => !rules(D.audit(s)).includes('guardians'),
  (() => { const s = clone(gp); s.guardians[0].key = 'an_dragon'; return s; })(), clone(gp));
const st = S[1];
T.neg('a feigner without its tell fails', s => !rules(D.audit(s)).includes('feigner'),
  (() => { const s = clone(st); delete s.guardians.find(g => g.role === 'feigner').tell; return s; })(), clone(st));
T.ok('the Stack has two feigners among its keepers', st.guardians.filter(g => g.role === 'feigner').length === 2);
// finds: the cargo rule
T.neg('a find with no mass fails', s => !rules(D.audit(s)).includes('finds'),
  (() => { const s = clone(gp); s.finds[0].kg = 0; return s; })(), clone(gp));
T.ok('the Prow\'s barrels are a cargo job (tonnes)', gp.finds.find(f => f.id === 'gp-barrel').kg * 3 > 10000);
// portals and the Station
const bb = S[3];
T.ok('the Begging Bowl has a tear that opens on a Station pass', bb.portals.length === 1 && bb.portals[0].opens === 'station-pass');
T.neg('a portal with an unknown opener fails', s => !rules(D.audit(s)).includes('portal'),
  (() => { const s = clone(bb); s.portals[0].opens = 'whenever'; return s; })(), clone(bb));
T.ok('the portal is shut with the Station below 10 degrees, flickers to 30, opens above',
  D.portalState(-20) === 'shut' && D.portalState(5) === 'shut' && D.portalState(15) === 'flicker' && D.portalState(45) === 'open');
T.ok('extraplanar things stand only at the Bowl (the owner\'s default: one site)',
  S.filter(s => s.guardians.some(g => g.key.indexOf('xp') === 0)).map(s => s.id).join() === 'gr-bowl');
// the Kennels never name Hub 01
const kn = S[2];
T.neg('the Kennels never name Hub 01 (the author\'s secret)', s => JSON.stringify(s).toLowerCase().indexOf('hub 01') < 0 && JSON.stringify(s).toLowerCase().indexOf('hub01') < 0,
  (() => { const s = clone(kn); s.lore.push('the cable runs to Hub 01'); return s; })(), clone(kn));
// malformed records are refused
T.neg('duplicate ids are refused', o => { try { D.site(o); return true; } catch (e) { return false; } },
  (() => { const s = clone(gp); s.finds[0].id = 'roof'; return s; })(), clone(gp));
T.neg('a link to an unknown cell is refused', o => { try { D.site(o); return true; } catch (e) { return false; } },
  (() => { const s = clone(gp); s.links.push({ a: 'roof', b: 'nowhere', opening: { kind: 'door' } }); return s; })(), clone(gp));

// register: every record in core/tags before drawing; the minefield laid by cell
const R = KT.create({ build: 'delve-test' });
const out = D.register(R, gp, { origin: [1000, 0, 2000], world: 7, ground: () => 0 });
const mines = out.byId['gp-mines'];
T.ok('the minefield is laid as mine records', Array.isArray(mines) && mines.length > 20 && mines.every(m => H.of(m).kind === 'mine'), mines && mines.length);
T.ok('the mines lie in the field, in world coordinates', mines.every(m => m.at[0] >= 1100 && m.at[0] <= 1245 && Math.abs(m.at[2] - 2000) <= 45));
const R2 = KT.create({ build: 'delve-test-2' });
const again = D.register(R2, gp, { origin: [1000, 0, 2000], world: 7, ground: () => 0 }).byId['gp-mines'];
T.ok('the same world seed lays the same field', JSON.stringify(again.map(m => m.at)) === JSON.stringify(mines.map(m => m.at)));
T.ok('the sentry is a registered hazard at the roof', H.of(out.byId['gp-sentry']).trigger.by === 'near' && out.byId['gp-sentry'].at[0] === 1040);
T.ok('every guardian, find and cell is registered', gp.guardians.concat(gp.finds, gp.cells).every(x => out.byId[x.id] && out.byId[x.id].id));
const tb = out.byId['gr-gunprow:taboo'];
T.ok('the Lizardmen\'s taboo is a record that bars them and no one else',
  tb && H.forbids(1000, 2000, 'lizardmen', R).length === 1 && H.forbids(1000, 2000, 'xanadui', R).length === 0);
T.neg('a register call with no registry throws', r => { try { D.register(r, gp); return true; } catch (e) { return false; } }, null, KT.create({ build: 'x' }));

// export
const ex = D.export(bb);
T.ok('export is JSON-safe and stamped', ex.format === 'krator-delve' && ex.version === 1 && JSON.stringify(JSON.parse(JSON.stringify(ex))) === JSON.stringify(ex));
T.done();
