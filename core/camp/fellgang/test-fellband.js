// node core/camp/fellgang/test-fellband.js: the Fellgang raider bands (53-camp-fellband.js, 54-camp-fellband-sim.js;
// kits/tungang/PLAN-FELLBANDS.md FB0 and FB4). Every written band passes its own rules and builds a fell-fire that keeps the
// outlaw HQ contract over every stage and many seeds; its sub-camp row is 12-30 and hides from its road; the sim side picks
// targets by the house web, shares out in autumn, settles and puts out (tools/ktest.js).
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core', 'camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));
load('core/camp/fellgang/52-camp-fellgang.js');
const rows = Object.keys(KCAMP.CULTURES).length;
load('core/camp/fellgang/53-camp-fellband.js');
load('core/camp/fellgang/54-camp-fellband-sim.js');
const FB = KCAMP.fellBand, IDS = Object.keys(KCAMP.FELLBANDS).sort();
T.ok('53 writes three bands and a sub-camp row for each', IDS.join(',') === 'fb-kraghoul,fb-skalphorn,fb-wildcat' &&
  Object.keys(KCAMP.CULTURES).length === rows + 3 && IDS.every(id => !!KCAMP.CULTURES[id]), IDS.join(','));

// ---- the records: their own rules, and the worked example as agreed
T.ok('every written band keeps its own rules', IDS.every(id => FB.validate(FB.draw(id, 1)).length === 0),
  IDS.map(id => FB.validate(FB.draw(id, 1)).join('; ')).join(' | '));
const W = FB.draw('fb-wildcat', 1);
T.ok('Wildcat\'s Pack: t\'Wildcat is Black Annis, the code is the gorge-rope, the token the Feather, the fire the Cat\'s Bowl',
  W.title === 't\'Wildcat' && W.bigun.name === 'Black Annis Twa-Horn' && W.code.sign.id === 'never-cut-a-gorge-rope' &&
  W.token.id === 'wildcats-feather' && W.fellfire.name === 'the Cat\'s Bowl' && W.fellfire.px.join() === '432,1428');
T.ok('the Pack\'s fire holds 137 (1,145 x 0.12)', FB.census(W) === 137, FB.census(W));
const drawn = [];
for (let w = 0; w < 500; w++) for (const id of IDS) { const b = FB.draw(id, w); drawn.push(b); }
T.ok('drawn fields: 2-3 common rules, a temper and a ransom, refugees under 10 % (1,500 draws)', drawn.every(b =>
  b.code.rules.length >= 2 && b.code.rules.length <= 3 && FB.TEMPERS.indexOf(b.temper) >= 0 && b.ransom > 0 && b.refugees.share < 0.1));
T.ok('a draw is the same for the same world and differs across worlds', JSON.stringify(FB.draw('fb-kraghoul', 7)) === JSON.stringify(FB.draw('fb-kraghoul', 7)) &&
  new Set(drawn.filter(b => b.id === 'fb-kraghoul').map(b => b.code.rules.join())).size > 3);
const kimrHi = drawn.filter(b => b.id === 'fb-skalphorn'), heroShare = bs => bs.reduce((s, b) => s + b.code.rules.filter(r => FB.CODE_POOL.find(c => c.id === r).kind === 'hero').length, 0) / bs.reduce((s, b) => s + b.code.rules.length, 0);
const lowKimr = []; for (let w = 0; w < 500; w++) lowKimr.push(FB.draw(Object.assign({}, KCAMP.FELLBANDS['fb-skalphorn'], { id: 'fb-test-low', kimr: 0.1 }), w));
T.ok('a high Kimr share draws more heroic rules than a low one', heroShare(kimrHi) > heroShare(lowKimr) + 0.15, heroShare(kimrHi).toFixed(2) + ' vs ' + heroShare(lowKimr).toFixed(2));

// ---- the fell-fire: every band, every band stage, 2,000 seeds a band
const bad = [];
let n = 0;
for (const id of IDS) for (const stage of Object.keys(FB.STAGES)) for (let w = 0; w < 400; w++) {
  const R = FB(id, { world: w, stage }); n++;
  if (R.error) bad.push(id + ' ' + stage + ' ' + w + ': ' + R.error);
}
T.ok('every fell-fire keeps the outlaw HQ contract (' + n + ' builds)', bad.length === 0, bad.slice(0, 3).join(' | '));
const H = FB('fb-wildcat', { world: 3 }), by = {};
H.hq.slots.forEach(s => { by[s.kind] = s; });
T.ok('the Pack\'s fire fills the contract with the Fellgang pieces and its own five slots',
  by.boss.fill.key === 'fg-mod-hero' && by.cages.fill.key === 'fg-ff-pen' && by.tribute.fill.key === 'fg-ff-featherpost' &&
  ['fgb_fire', 'fgb_boast', 'fgb_ring', 'fgb_deeds', 'fgb_trophies'].every(k => by[k] && by[k].at), Object.keys(by).join(','));
T.ok('its census is 137, its cages hold the captives, its beds the rest', H.hq.census.total === 137 &&
  by.beds.need.beds + by.cages.need.captives === 137, JSON.stringify(H.hq.census.roles));
T.ok('a band put out keeps every slot with nobody in it', FB('fb-wildcat', { world: 3, stage: 'put out' }).hq.census.total === 0);
const K = FB('fb-kraghoul', { world: 5 });
T.ok('the Crag Drove\'s Notch is a canyon, its gate at the mouth', K.hq.form === 'canyon' && K.hq.slots.find(s => s.kind === 'gate').at.s0 === 0);

// ---- the sub-camp: 12 to 30, out of sight of its road, the token's post pitched
const R0 = KCAMP.CULTURES['fb-wildcat'], pops = [];
for (let w = 0; w < 200; w++) pops.push(KCAMP.census({ id: 'fb-sub-' + w, world: w, culture: 'fb-wildcat', program: R0.program }).pop);
T.ok('a sub-camp holds 12 to 30 (200 seeds)', pops.every(p => p >= 12 && p <= 30), Math.min(...pops) + '-' + Math.max(...pops));
const G = (x, z) => 40 * Math.exp(-Math.pow((x - 250) / 40, 2)) + (x > 250 ? 25 : 0);
const road = []; for (let z = -400; z <= 400; z += 20) road.push([0, z]);
const OC = KCAMP.outlawCamp({ id: 'fb-sub-ice', world: 7, culture: 'fb-wildcat', road, ground: { h: G, ok: () => true },
  cover: (x, z) => (x > 120 && x < 240 ? 0.7 : 0.1), box: { x0: 40, z0: -300, x1: 420, z1: 300 } });
T.ok('the sledge-road camp pitches out of sight with the Feather post', !OC.error && OC.camp.records.some(r => r.key === 'fg-ff-featherpost') &&
  KCAMP.check(OC.camp).overlaps === 0, OC.error || OC.camp.records.map(r => r.key).join(','));

// ---- the sim (54): targets by the house web, the Share-out, settled and put out
const S = KCAMP.fellBandSim;
const tg = S.targets(W, { season: 'winter' });
T.ok('the Pack\'s winter targets: its ffiwd first, never its mara, the ice road in season', tg[0].ffiwd && tg.every(t => !t.mara) &&
  tg.some(t => t.id === 'wr.road.ice') && !tg.some(t => t.id === 'dalab.road'), tg.map(t => t.id).join(','));
T.neg('a band whose targets name its mara is caught', b => FB.validate(b).length === 0,
  Object.assign({}, W, { targets: W.targets.concat([{ id: 'fb-skalphorn', kind: 'band' }]) }), W);
T.neg('a band with no signature rule is caught', b => FB.validate(b).length === 0, Object.assign({}, W, { code: { rules: W.code.rules } }), W);
const st = S.state(W, { world: 1 });
S.take(st, { salt: 120, grain: 400 }, 200);
T.ok('spoils sit at the fire until autumn', S.shareOut(st, 210).moved === null && st.store.salt === 120);
const so = S.shareOut(st, 275);
T.ok('the autumn Share-out moves the spoils to the pueblo\'s books, by hands', so.moved && so.moved.salt === 120 && st.store.salt === 0 && so.hands > 0, JSON.stringify(so));
T.ok('a second Share-out the same autumn moves nothing', S.shareOut(st, 290).moved === null);
const p = S.settle(st, { payer: 'dalab', silver: 300, days: 180, day: 300 });
T.ok('settled: the fire banked, no raid while the term runs, out again after', p.ok && st.stage === 'settled' && !S.canRaid(st, 400) && S.canRaid(st, 481) && st.stage === 'out');
T.neg('a settlement with no payer is refused', o => S.settle(S.state(W, { world: 1 }), o).ok, { silver: 300, days: 180, day: 0 }, { payer: 'blakhed', silver: 300, days: 180, day: 0 });
S.putOut(st, 500);
T.ok('put out: no raids, and a new Boast relights it lit after its cooldown', st.stage === 'put out' && !S.canRaid(st, 520) && S.relight(st, 520) === false &&
  S.relight(st, 500 + S.TUNE.relightDays) === true && st.stage === 'lit');
const sd = S.stance(W);
T.ok('stance is per band: the Feather makes a pass holder with the Pack only', sd.start === 'hostile' && S.withToken(sd, 'wildcats-feather') === 'pass_holder' &&
  S.withToken(S.stance(FB.draw('fb-kraghoul', 1)), 'wildcats-feather') === 'hostile');
const ch = S.challenge(W);
T.ok('a bigun with more Boasts made good than failed is not challenged', ch === false &&
  S.challenge(Object.assign({}, W, { bigun: Object.assign({}, W.bigun, { deeds: [10, 4] }) })) === true);
/* the sub-camps: every leg of every band pitched hidden behind a ridge from its road, its token's post by the road */
const ridge = (x, z) => 1 + 16 * Math.exp(-(((z - 40) / 22) ** 2)), ROAD = [[-180, 90], [180, 90]];
const SUBO = {world: 8530, road: ROAD, ground: {h: ridge}, box: {x0: -150, z0: -120, x1: 150, z1: 70}, grid: 10, campGap: 60, lookReach: 220, lookouts: 2, reach: 400,
  dims: k => ({'fg-halt-chief': {w: 5.4, d: 4.2, h: 2.8}, 'fg-bender': {w: 4.4, d: 3.6, h: 2.2}, 'fg-halt': {w: 4.2, d: 3.2, h: 2.3}, 'fg-store': {w: 8, d: 6, h: 4.5},
               'fg-ff-featherpost': {w: 2.2, d: 1.2, h: 3.2}, 'fg-pens': {w: 14, d: 12, h: 1.4}})[k]};
const subs = [].concat(...Object.keys(KCAMP.FELLBANDS).sort().map(id => KCAMP.FELLBANDS[id].subs.map(s => KCAMP.fellBand.subCamp(id, s.id, SUBO))));
const postOf = c => c.camp && c.camp.records.find(r => r.key === 'fg-ff-featherpost');
T.ok('every sub-camp leg pitched: hidden, 12-30 people, two lookouts, the token post on the road',
  subs.length === 7 && subs.every(c => !c.error && c.census.people.length >= 12 && c.census.people.length <= 30 && c.lookouts.length === 2 &&
    postOf(c) && postOf(c).byRoad && Math.abs(postOf(c).z - 84) < 0.01), subs.map(c => c.id + ' ' + (c.error || (c.census.people.length + ' people'))).join('; '));
T.neg('a leg the band does not have is refused', leg => !KCAMP.fellBand.subCamp('fb-wildcat', leg, SUBO).error, 'hall-road', 'sledge-road');
T.ok('the Chimes stair leg keeps the peace (Feathers only)', subs.find(c => c.id === 'fb-wildcat:chimes-stair').sub.peace === true &&
  subs.filter(c => c.sub.peace).length === 1);
T.done();
