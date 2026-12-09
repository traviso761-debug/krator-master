// node core/simulation/test-earmark.js — a store's earmark (SIM.earmark, 77-sim-6-economy.js): a good a works' store holds for
// its own batches. No other draw (SIM.supply), take (SIM.economyTake), stock count (SIM.stockOf) or road sees it; its own
// batch claims it first. The brocade's gold at Erehwon (core/region/data/xan-tune.js, road.er-qb's cuts) is the first user.
const fs = require('fs'), path = require('path');
global.window = global;
const T = require('../../tools/ktest.js')(__filename);
const FILES = ['77-sim-0-core.js', '77-sim-1-world.js', '77-sim-2-places.js', '77-sim-3-actors.js', '77-sim-4-nav.js', '77-sim-5-motion.js', '77-sim-5r-routes.js',
  '77-sim-6-economy.js', '77-sim-6-govern.js', '77-sim-6-items.js', '77-sim-7-ledger.js', '77-sim-7-lod.js'];
(0, eval)(fs.readFileSync(path.join(__dirname, '..', 'clock', '20-core-clock.js'), 'utf8'));

/* a town of two warehouses: the looms (5 kg of gold in their own store) and the treasury (3 kg) */
function town(earmark) {
  FILES.forEach(f => (0, eval)(fs.readFileSync(path.join(__dirname, f), 'utf8')));
  const S = window.SIM, clock = { h: 0, d: 0, t: 0 };
  S.init({ seed: 1, hour: () => clock.h, day: () => clock.d, t: () => clock.t });
  S.faction({ id: 'v' }); S.settlement({ id: 'v', faction: 'v', name: 'the town' });
  S.place({ id: 'looms', kind: 'works', x: 0, z: 0, settlement: 'v' });
  S.place({ id: 'treasury', kind: 'store', x: 0, z: 0, settlement: 'v' });
  const out = {};
  S.withEcon('v', () => {
    S.economy({ goods: { gold: {}, silk: {} }, every: 60 });
    S.store('looms', { kind: 'warehouse' }); S.store('treasury', { kind: 'warehouse' });
    S.R.place.looms.stock.gold = 5; S.R.place.looms.stock.silk = 4; S.R.place.treasury.stock.gold = 3;
    if (earmark) out.marked = S.earmark('looms', ['gold']);
    out.count = S.stockOf('gold'); out.silk = S.stockOf('silk');
    out.got = S.supply('gold', 6);
    out.took = S.economyTake('gold', 6);
    out.left = S.R.place.looms.stock.gold;
  });
  out.S = S; return out;
}

const M = town(true);
T.ok('an earmarked good is not in the town\'s count (SIM.stockOf), its other goods are', M.marked && M.count === 3 && M.silk === 4, 'count ' + M.count + ', silk ' + M.silk);
T.ok('no other works draws it (SIM.supply takes only the treasury\'s 3 of 6)', M.got === 3, 'got ' + M.got);
T.ok('no road or cut takes it (SIM.economyTake finds none left)', M.took === 0 && M.left === 5, 'took ' + M.took + ', the looms keep ' + M.left);
T.ok('an earmark on a store that is not there is refused', M.S.withEcon('v', () => M.S.earmark('nowhere', ['gold'])) === false);
T.neg('without the earmark the looms\' gold is the town\'s (the check fails on an unmarked town, passes on a marked one)',
  o => o.count === 3 && o.left === 5, town(false), town(true));
T.done();
