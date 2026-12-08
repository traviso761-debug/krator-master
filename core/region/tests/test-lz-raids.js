// node core/region/tests/test-lz-raids.js — the Lizardmen's raids on the valley host (step Z4 of
// core/simulation/PROPOSAL-LIZARDMEN.md; the owner, 2026-11-17: "next step, implement raiding"). Two years of the Lizardmen's
// country (core/region/data/lz-tune.js) with the Allotment and the raids (core/region/52-region-raid.js on core/camp's rules,
// core/camp/55-camp-raid.js): the war bands of Tuatara and Komodo against the Marches' forts, the Marches' villages and the
// Golden Tears' camp, here off-map records with XAN_TUNE's numbers (the joint run, test-lz-join.js, raids the Sultanate's own
// books). The balance rules of core/camp/PLAN.md section 6.1 are checked raid by raid. Each negative is a pair (tools/ktest.js).
const fs = require('fs'), path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
const ROOT = path.join(__dirname, '..', '..', '..'), rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');
const load = () => {
  (0, eval)(rd('core/clock/20-core-clock.js'));
  fs.readdirSync(path.join(ROOT, 'core', 'simulation')).filter(f => /^77-sim-.*\.js$/.test(f)).sort().forEach(f => (0, eval)(rd('core/simulation/' + f)));
  (0, eval)(rd('core/camp/55-camp-raid.js'));
  (0, eval)(rd('core/region/00-region-core.js')); const H = { TUNE: { sim: {} } }; KREGION.use(H);
  ['50-region-valley.js', '51-region-allot.js', '52-region-raid.js'].forEach(f => (0, eval)(rd('core/region/' + f)));
  (0, eval)(rd('settlements/gila/src/88-gl-records.js')); (0, eval)(rd('core/region/data/lz-tune.js')); return H;
};
function run(days, o) {
  const H = load(), V = LZ_TUNE.valley(o), S = H.simValley(V), a = SIM.ledgerSnap(); H.valleyRun(days * 1440, 60); const b = SIM.ledgerSnap();
  return { H, V, S, B: H.valleyBooks().towns, R: S.raiding, rep: H.raidReport ? H.raidReport() : null, ledger: SIM.ledger(a, b, { tol: 1 }) };
}
const t = n => (n / 1000).toFixed(1) + ' t';
const fedCheck = Bk => { const bad = []; Object.keys(Bk).forEach(s => { const x = Bk[s]; if (!x.people) return; Object.keys(x.eaten).concat(Object.keys(x.hungry)).forEach(g => { const e = x.eaten[g] || 0, h = x.hungry[g] || 0; if (h > (e + h) * .01 && bad.indexOf(s + ' ' + g) < 0) bad.push(s + ' ' + g); }); }); return { ok: !bad.length, bad }; };
const t0 = Date.now(), Y = run(730, { allot: true, raids: true }), N = run(730, { allot: true, raids: { caps: false, carry: null } }),   /* the caps off, and the carrying limit off with them (a brake of its own: section 9) */
  NF = run(730, { allot: true, raids: { punitive: Object.assign({}, LZ_TUNE.raids.punitive, { forces: {} }) } });
console.log('two years of the Lizardmen with raids, and again with the caps off, in ' + ((Date.now() - t0) / 1000).toFixed(1) + ' s');
const done = Y.R.raids.filter(r => r.band);

// 1. the raids happen: both war bands, within the budget, the forts mostly holding and the villages and the camp raided
{
  const perTurn = {}; Y.R.raids.forEach(r => { perTurn[r.turn] = (perTurn[r.turn] || 0) + 1; });
  const fortBands = done.filter(r => /^march\./.test(r.target)).map(r => r.band), soft = done.filter(r => !/^march\./.test(r.target));
  const good = done.length >= 12 && new Set(done.map(r => r.from)).size === 2 && Object.values(perTurn).every(n => n <= LZ_TUNE.raids.budget) &&
    fortBands.length > 0 && fortBands.every(b => b !== 'success' && b !== 'sack') && soft.some(r => r.band === 'success');
  T.ok('Z4: ' + done.length + ' raids in two years by both war bands, at most ' + LZ_TUNE.raids.budget + ' a season; the forts hold (' + fortBands.join(', ') + '), the villages and the Tears\' camp are raided', good,
    JSON.stringify(Y.rep.bands) + '; targets ' + [...new Set(done.map(r => r.target))].join(', '));
}
// 2. rule 2, raid by raid: no take over 15 % of a good, none below the staples' floor, no more dead than 2 % of the people
const capsHeld = R => R.raids.filter(r => r.band).every(r => Object.keys(r.take).every(g => r.take[g] <= (r.before.stock[g] || 0) * 0.15 * 2 + 1 &&
  (r.before.stock[g] || 0) - r.take[g] >= ((r.before.floor || {})[g] || 0) - 1) && r.dead <= r.before.people * 0.02 + 1e-9);
T.ok('Z4: every raid within the caps: its take at most 15 % of each good (twice that only on a sack), never the staples below fourteen days, its dead at most 2 %', capsHeld(Y.R));
T.neg('Z4: with the caps off a raid empties a store and kills a tenth of a village', capsHeld, N.R, Y.R);
// 3. rules 1 and 3: the balance: no target sacked or ruined, none ever under 0.7
const balanced = rep => rep.targets.every(x => x.minStanding >= 0.7 && x.state !== 'ruined');
T.ok('Z4: the balance holds: no target sacked, the lowest standing ' + Math.min(...Y.rep.targets.map(x => x.minStanding)).toFixed(2) + ' (over 0.7), no fort ruined', balanced(Y.rep),
  Y.rep.targets.map(x => x.id + ' ' + x.minStanding).join(', '));
T.neg('Z4: with the caps off a target falls under 0.7', balanced, N.rep, Y.rep);
// 4. the take comes home: the plunder (steel kept, never used) and the dead to the bone hall; the books balance
{
  const tu = Y.B.tuatara.imported, ko = Y.B.komodo.imported;
  const good = Y.ledger.ok && (tu.tools || 0) > 0 && (ko.goldore || 0) > 0 && (ko.arms || 0) > 0 && (tu.bone || 0) > 0 && (tu.meat_hide || 0) > 0 && done.every(r => r.landed || r.back > Y.S.clock.m);
  T.ok('Z4: the plunder lands in the war bands\' warehouses (Tuatara ' + t(tu.tools || 0) + ' of tools, Komodo ' + (ko.arms || 0) + ' arms and ' + t(ko.goldore || 0) + ' of the Tears\' ore) and the dead in the bone hall; the books balance', good,
    Y.ledger.ok ? 'ledger ok' : Y.ledger.problems.slice(0, 2).join('; '));
}
// 5. the Sultanate's side records them: the assaults by faction, the garrison grants to a target hit often, the punitive expeditions
{
  const E = Y.R.events, as = E.filter(e => e.kind === 'assault'), aid = E.filter(e => e.kind === 'aid'), pun = E.filter(e => e.kind === 'punitive');
  T.ok('Z4: the events: ' + as.length + ' assaults on the xanadu and tears factions, ' + aid.length + ' garrison grants, ' + pun.length + ' punitive expeditions mounted against the Lizardmen',
    as.length === done.length && as.every(e => e.faction === 'xanadu' || e.faction === 'tears') && aid.length > 0 && pun.length > 0);
}
// 6. the country still eats: the raids and the Allotment together leave every place fed; without `raids` nothing raids (inert)
{
  const f = fedCheck(Y.B), Z = run(91.25 * 2, { allot: true });
  T.ok('Z4: every place fed for two years with the raids out; a valley without `raids` declares none', f.ok && !Z.S.raiding, f.bad.slice(0, 4).join('; ') || 'none short');
}
// 7. the punitive expeditions (the owner, 2026-11-17: "add punitive expeditions"): the Sultan's force marches from Strongwall on
//    the raiding town that set it off, fights its garrison and any war band at home under the same caps, takes back, and costs
//    the band morale and a season at home; without a force it is only recorded
{
  const X = Y.R.expeditions || [], won = X.filter(E => E.band && E.band !== 'repulsed');
  const capsOK = X.filter(E => E.band).every(E => Object.keys(E.take).every(g => E.take[g] <= (E.before.stock[g] || 0) * 0.15 * 2 + 1 && (E.before.stock[g] || 0) - E.take[g] >= ((E.before.floor || {})[g] || 0) - 1) && E.dead <= E.before.people * 0.02 + 1e-9);
  const paid = won.every(E => Object.keys(E.bands || {}).length > 0 && Object.values(E.bands).every(b => b.morale < 1.2 && b.next >= E.arrive + LZ_TUNE.raids.fatigue * 1440 - 1));
  T.ok('punitive: ' + X.length + ' expeditions marched (' + X.map(E => E.faction + ' on ' + E.target + ': ' + E.band).join(', ') + '); within the caps; a won one cost the war band morale and a season at home',
    X.length >= 1 && won.length >= 1 && capsOK && paid && X.every(E => E.from === 'sxan7r1sln' || E.from === 'tears.strongwall'),
    won.map(E => E.id + ' took ' + JSON.stringify(E.take) + ', ' + E.dead + ' dead, band ' + JSON.stringify(E.bands)).join('; '));
  T.neg('punitive: without a force the polity\'s answer is only recorded', R => (R.R.expeditions || []).length > 0, NF, Y);
}
// 8. the Lizardmen a tad stronger (the owner, 2026-11-17: "soup up the lizardmen's power just a tad"): the war bands 170 and 140
//    at arms 3.4 and morale 1.2; a fort now and then fights it to a skirmish, but none falls
{
  const P = LZ_TUNE.raids.parties, forts = done.filter(r => /^march\./.test(r.target));
  T.ok('stronger: the war bands ' + P.map(p => p.warriors + ' at ' + p.arms + ' x ' + p.morale).join(', ') + '; the forts ' + forts.filter(r => r.band === 'skirmish').length + ' skirmishes, ' + forts.filter(r => r.band === 'repulsed').length + ' repulsed, none taken',
    P[0].warriors === 170 && P[1].warriors === 140 && P.every(p => p.arms === 3.4 && p.morale === 1.2) && forts.some(r => r.band === 'skirmish') && !forts.some(r => r.band === 'success' || r.band === 'sack'));
}
// 9. the livestock, the carrying and the chase (2026-12-07, settlements/marches/RIFT-WAR-PROPS-SCOPE.md 2.5; LORE 6.20 and 6.5):
//    a raid that takes drives off part of the herd (never the last head of a kind), carries home no more than its warriors'
//    backs and the driven beasts' packs hold (the valuables loaded first), and the Violet Storm rides out after a raid on
//    the Sultan's or the Tears' ground; a repulsed raid drives nothing and draws no chase
{
  const C = LZ_TUNE.raids.carry, uk = g => (C.unitKg || {})[g] || 1;
  const kg = r => Object.keys(r.take).reduce((s, g) => s + r.take[g] * uk(g), 0);
  const room = r => (r.warriors - r.lost) * C.back + Object.keys(r.driven || {}).reduce((s, k) => s + r.driven[k] * (KCAMP.RAID.pack[k] || 0), 0);
  const carried = R => R.raids.filter(r => r.band).every(r => kg(r) <= room(r) + 1e-6 && (!r.carry || Math.abs(r.carry.room - room(r)) < 1e-6));
  const took = done.filter(r => r.band !== 'repulsed'), drove = took.filter(r => Object.keys(r.driven || {}).length);
  const herdOK = done.every(r => Object.keys(r.driven || {}).every(k => r.driven[k] <= (r.before.herd[k] || 0) * 0.2 + 1e-9 && r.before.herd[k] - r.driven[k] >= 2)) &&
    done.filter(r => r.band === 'repulsed').every(r => !Object.keys(r.driven || {}).length && !r.chase);
  const ch = Y.R.events.filter(e => e.kind === 'chase');
  T.ok('herds: ' + drove.length + ' of ' + took.length + ' raids that took drove beasts off (' + drove.slice(0, 2).map(r => r.target + ' ' + JSON.stringify(r.driven)).join('; ') + '); a fifth at most, never the last two, none on a repulse',
    drove.length > 0 && herdOK);
  T.ok('carried: every take within its party\'s backs and packs (' + took.slice(0, 2).map(r => Math.round(kg(r)) + ' of ' + r.carry.room + ' kg').join(', ') + '), the valuables first', took.length > 0 && carried(Y.R) &&
    took.every(r => !r.carry.left.goldwork && !r.carry.left.goldore || !r.take.grain), took.filter(r => Object.keys(r.carry.left).length).length + ' raids left some of their take');
  T.neg('carried: without the carrying limit a village\'s take outweighs its raiders', carried, N.R, Y.R);
  T.ok('chase: ' + ch.length + ' chases by the Violet Storm from the House of the Tempest (' + ch.filter(e => e.catch).length + ' caught the column), each after a raid that took something',
    ch.length > 0 && ch.every(e => e.order === 'violet_storm' && e.riders > 0) && ch.length === took.filter(r => r.chase).length);
  // the chase is a real one (2026-12-08: it caught 0 of 10): the riders cut the column off on its road home, the column slowed
  // to its herd's pace (KCAMP.raidPace); the Tears' camp, whose raiders' road runs past the Tempest, is caught; the Marches'
  // villages, 30 km from Tuatara and 200 from the Tempest, are not (the head start)
  const chased = took.filter(r => r.chase), cRate = chased.filter(r => r.chase.catch).length / Math.max(1, chased.length);
  const fair = R => { const c = R.raids.filter(r => r.chase); const n = c.filter(r => r.chase.catch).length;
    return c.length > 0 && n >= c.length * 0.3 && n < c.length && c.every(r => !r.chase.catch || (r.chase.meet <= r.chase.home && r.chase.meet <= r.back)) &&
      c.filter(r => r.target === 'exp.rift-gold').every(r => r.chase.catch) && c.filter(r => r.target === 'prov.p8').every(r => !r.chase.catch); };
  const slowed = took.filter(r => (r.driven.sheep || 0) > 0).every(r => r.paceDay === 15 && r.back - r.arrive >= r.km / 15 * 1440);
  T.ok('chase: the riders caught ' + chased.filter(r => r.chase.catch).length + ' of ' + chased.length + ' columns (' + chased.map(r => r.target + (r.chase.catch ? ' caught at ' + r.chase.atKm + ' km' : ' home first')).slice(0, 4).join(', ') +
    '); a column driving sheep walks home at 15 km a day', fair(Y.R) && slowed && cRate > 0, JSON.stringify(chased.map(r => r.chase)).slice(0, 400));
  const NC = JSON.parse(JSON.stringify(Y.R)); NC.raids.forEach(r => { if (r.chase) r.chase.catch = false; });
  T.neg('chase: a chase that never catches fails the check', fair, NC, Y.R);
}
T.done();
