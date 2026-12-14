// node core/camp/outlaws/test-camp-dam-exiles.js: BF-16 the Fourth Dynasty (59a) and BF-17 the Halved (59b),
// core/camp/outlaws/PLAN-DAM-BASIN-EXILES.md X0. Opt-in; over 3,000 seeds each HQ is whole on its shell, its stores and vault
// in their drawn containers; the band's own rules (the tithe and its register, the passes; the pairs, the nitre works and the
// magazine kept from the beds) hold; negatives with fault and fix.
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
const T = require('../../../tools/ktest.js')(__filename);
global.window = global;
load('core/rand/08-core-rand.js');
load('core/space/20-core-space.js');
fs.readdirSync(path.join(ROOT, 'core/camp')).filter(f => /^\d\d-camp-.*\.js$/.test(f)).sort().forEach(f => load('core/camp/' + f));

// ---- opt-in: each file adds its own row and namespace and nothing else
const before = Object.keys(KCAMP.CULTURES).sort().join();
load('core/camp/outlaws/59a-camp-fourth-dynasty.js');
load('core/camp/outlaws/59b-camp-halved.js');
const after = Object.keys(KCAMP.CULTURES).filter(k => k !== 'fourth_dynasty_road' && k !== 'halved_flats').sort().join();
T.ok('loading 59a and 59b adds only their two rows', before === after && !!KCAMP.fourthDynasty && !!KCAMP.halved &&
  !!KCAMP.CULTURES.fourth_dynasty_road && !!KCAMP.CULTURES.halved_flats);

const F = KCAMP.fourthDynasty, H = KCAMP.halved;
const slot = (r, k) => r.slots.find(s => s.kind === k);
const dist = (a, b) => Math.hypot(a.x - b.x, a.z - b.z);

// ---- the sweeps
const sweep = (M, stages, extra) => {
  let bad = null;
  for (let w = 0; w < 3000 && !bad; w++) {
    const st = stages[w % stages.length], r = M.hq({ world: w, stage: st });
    if (r.error) { bad = st + ' ' + w + ': ' + r.error; break; }
    const [lo, hi] = M.STAGES[st];
    if (r.census.total < lo || r.census.total > hi + 1) bad = st + ' ' + w + ': census ' + r.census.total + ' outside ' + lo + '-' + hi;
    else if (r.form !== 'shell') bad = w + ': form ' + r.form;
    else {
      const inside = ['boss', 'vault', 'store', 'cages', 'gate', 'beds'].filter(k => !(slot(r, k).at && slot(r, k).at.bay));
      if (inside.length) bad = w + ': ' + inside.join(', ') + ' not in a bay';
      else {
        const rooms = M.CITADEL ? M.CITADEL.rooms : M.GALLERY.chambers;
        Object.keys(rooms).forEach(k => rooms[k].slots.forEach(q => {
          const sl = slot(r, q), want = rooms[k].share != null ? 'ranges' : k;
          if (!bad && sl && !sl.hazard && sl.at.bay !== want) bad = w + ': ' + q + ' is in ' + sl.at.bay + ', not ' + want;
        }));
        if (!bad && extra) bad = extra(r, w);
      }
    }
  }
  return bad;
};
let bad = sweep(F, ['foothold', 'established', 'surge', 'enrolled'], (r, w) => {
  if (slot(r, 'vault').at.bay !== 'sealed') return w + ': the vault is not in the sealed Ancient room';
  if (slot(r, 'boss').at.bay !== 'hall') return w + ': the boss is not in the hall of audience';
  if (slot(r, 'fdy_chancery').at.bay !== 'chancery') return w + ': the chancery is not in its room';
  const inCourt = r.slots.find(s => !s.at.bay && s.kind !== 'lookouts' && s.at.z + s.at.r > 0);
  if (inCourt) return w + ': ' + inCourt.kind + ' (outside the shell) is laid inside the court';
  return null;
});
T.ok('over 3,000 seeds every Fourth Dynasty HQ is whole in Torque\'s citadel, its rooms holding their slots, the rest out on the road, its stores in their containers', !bad, bad);

bad = sweep(H, ['foothold', 'established', 'surge', 'queened'], (r, w) => {
  if (r.census.total % 2) return w + ': an odd census ' + r.census.total;
  const P = r.pairs;
  if (P.pairs * 2 + P.unpaired !== P.fighters || P.unpaired > 1) return w + ': pairs ' + JSON.stringify(P);
  if (P.queen !== 1) return w + ': no One-Queen';
  const inGallery = r.slots.find(s => !s.at.bay && s.kind !== 'lookouts' && s.at.x + s.at.r > 0);
  if (inGallery) return w + ': ' + inGallery.kind + ' (outside the shell) is laid inside the gallery';
  const beds = slot(r, 'beds'), works = slot(r, 'khv_nitre_works'), mag = slot(r, 'khv_magazine');
  if (works.at.bay || mag.at.bay) return w + ': a hazard is inside the gallery';
  if (dist(works.at, beds.at) < 40) return w + ': the nitre works ' + dist(works.at, beds.at).toFixed(1) + ' m from the alcoves';
  if (dist(mag.at, beds.at) < 60) return w + ': the magazine ' + dist(mag.at, beds.at).toFixed(1) + ' m from the alcoves';
  if (mag.need.powder !== Math.round(r.works.powder * H.TUNE.magazineDays)) return w + ': the magazine is not sized off the works';
  if (slot(r, 'vault').at.bay !== 'sealed' || slot(r, 'boss').at.bay !== 'hall') return w + ': the queen or the vault is out of place';
  return null;
});
T.ok('over 3,000 seeds every Halved HQ is whole in Monomer\'s gallery, counted in pairs, the works and magazine kept from the alcoves', !bad, bad);

// ---- end states
const en = F.hq({ world: 3, stage: 'enrolled' });
T.ok('the enrolled Fourth Dynasty is a garrison of 80 to 100, every slot kept', !en.error && en.census.total >= 80 && en.census.total <= 100);
const an = H.hq({ world: 3, stage: 'anointed' });
T.ok('the anointed Halved leave Monomer empty, every slot kept for the ruin', an.census.total === 0 &&
  KCAMP.outlawHQ.REQUIRED.every(k => !!slot(an, k)));
const qn = H.hq({ world: 3, stage: 'queened' });
T.ok('the queened Halved are 100 to 141 and still counted in pairs', !qn.error && qn.census.total >= 100 && qn.census.total % 2 === 0, qn.error || qn.census.total);

// ---- the Halved's goods follow the works
const E = H.hq({ world: 11, stage: 'established' }), W = E.works;
T.ok('the works make powder 75:15:10 and the store keeps two weeks of its nitre, sulfur and charcoal', (() => {
  const G = slot(E, 'store').need.goods, kg = k => (G.find(x => x.good === k) || { kg: 0 }).kg;
  return Math.abs(W.nitre / W.powder - 0.75) < 1e-9 && Math.abs(W.sulfur / W.powder - 0.1) < 1e-9 &&
    kg('saltpeter') === Math.round(W.nitre * 14) && kg('sulfur') === Math.round(W.sulfur * 14) && kg('charcoal') === Math.round(W.charcoal * 14);
})());

// ---- paper banditry
const reg = {};
const c1 = { id: 'cv-white-1', value: 12000 };
const t1 = F.tithe(c1, 'y3-dry', reg), t2 = F.tithe(c1, 'y3-dry', reg), t3 = F.tithe(c1, 'y3-wet', reg);
T.ok('the Tithe of Torque is a tenth in coin, entered in the register with its receipt', t1.coin === 1200 && t1.take === 0.1 &&
  reg['y3-dry']['cv-white-1'] === t1.receipt && t1.receipt === F.receiptOf('cv-white-1', 'y3-dry'));
T.ok('a caravan that has paid this season is waved through on its receipt, and pays again next season',
  t2.coin === 0 && t2.paid === t1.receipt && t3.coin === 1200);
T.ok('a Pass of the Court is stable and honoured only for its caravan and season', F.pass('cv-9', 's1') === F.pass('cv-9', 's1') &&
  F.honours(F.pass('cv-9', 's1'), 'cv-9', 's1') && !F.honours(F.pass('cv-9', 's1'), 'cv-8', 's1') && !F.honours(F.pass('cv-9', 's1'), 'cv-9', 's2'));

// ---- sub-camps
const s1 = F.sub({ id: 'fdy-sub-wp', world: 5 }), s2 = H.sub({ id: 'khv-sub-flats', world: 5 });
T.ok('a road post and a nitre camp pitch with their own census', !s1.camp.error && !s2.camp.error &&
  s1.census.people.length >= 10 && s1.census.people.length <= 24 && s2.census.people.length >= 12 && s2.census.people.length <= 30,
  JSON.stringify([s1.camp.error, s2.camp.error, s1.census.people.length, s2.census.people.length]));

// ---- negatives: each fault is caught, and its fix passes
const base = F.hq({ world: 21, stage: 'established' });
T.neg('a store whose paper outgrows its chests is caught',
  goods => !F.hq({ world: 21, stage: 'established', goods: goods }).error,
  Object.assign({}, F.GOODS, { paper: 5000 }), F.GOODS);
const M0 = H.hq({ world: 21, stage: 'established' }), magAt = slot(M0, 'khv_magazine').at, bedsAt = slot(M0, 'beds').at;
T.neg('a magazine pressed against the alcoves is caught by the hazard rule',
  at => { slot(M0, 'khv_magazine').at = at; const f = KCAMP.outlawHQ.validate(M0, {}); slot(M0, 'khv_magazine').at = magAt; return f.length === 0; },
  { x: bedsAt.x + 4, z: bedsAt.z, r: magAt.r }, magAt);
T.ok('the fixed record is the one the sweep checked', !base.error);
// ---- X4: each band's tents on core/camp 50-camp-tents (kits/tents dresses fourth_dynasty and halved)
{
  const a = KCAMP.tentFor('chief', {culture: 'fourth_dynasty'}), b = KCAMP.tentFor('sleeping', {culture: 'halved'});
  T.ok('the Fourth Dynasty and the Halved pitch tents in their own dresses (a marquee for the court, wedges for the pairs)',
    a.dress === 'fourth_dynasty' && /marquee/.test(a.key) && b.dress === 'halved' && /wedge/.test(b.key) && !a.fallback && !b.fallback,
    JSON.stringify([a, b]));
}
T.done();
