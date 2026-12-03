// node core/region/tools/export-ehighlands.js [out.json] — run a 365-day year of the unified Eastern Highlands
// regional economy (EHIGHLANDS_TUNE: all 6 Guari towns + 5 Hill Talei settlements + 4 border gateways) and write
// godot/data/ehighlands-world/ehighlands_sim.json for the Godot overworld and settlement inspection.
const fs = require('fs'), path = require('path');
global.window = global;
const ROOT = path.join(__dirname, '..', '..', '..');
const rd = p => fs.readFileSync(path.join(ROOT, p), 'utf8');

(0, eval)(rd('core/clock/20-core-clock.js'));
fs.readdirSync(path.join(ROOT, 'core', 'simulation'))
  .filter(f => /^77-sim-.*\.js$/.test(f))
  .sort()
  .forEach(f => (0, eval)(rd('core/simulation/' + f)));
(0, eval)(rd('core/region/00-region-core.js'));
const H = { TUNE: { sim: {} } };
KREGION.use(H);
(0, eval)(rd('core/region/50-region-valley.js'));
(0, eval)(rd('core/region/data/ehighlands-tune.js'));

const V = EHIGHLANDS_TUNE.valley({});
const S = H.simValley(V);
const snap0 = SIM.ledgerSnap();
const t0 = Date.now();
for (let d = 0; d < 365; d++) H.valleyRun(1440, 60);
const ledger = SIM.ledger(snap0, SIM.ledgerSnap(), { tol: 1 });
const B = H.valleyBooks().towns;
const TR = SIM.tradeReport() || {};

const round = o => {
  const r = {};
  for (const g in o || {}) {
    const n = o[g];
    if (Math.abs(n) >= 0.05) r[g] = Math.round(n * 10) / 10;
  }
  return r;
};

const byId = {};
EHIGHLANDS_TUNE.places.forEach(p => { byId[p.id] = p; });
EHIGHLANDS_TUNE.gateways.forEach(g => { byId[g.id] = g; });

const out = {
  schema: 'krator.ehighlands_sim.v1',
  generated: new Date().toISOString().slice(0, 10),
  days: 365,
  secs: Math.round((Date.now() - t0) / 1000),
  ledger_ok: ledger.ok,
  origin_px: EHIGHLANDS_TUNE.ORIGIN_PX,
  m_per_px: EHIGHLANDS_TUNE.M_PER_PX,
  factions: V.factions,
  goods: V.goods,
  settlements: V.settlements.map(s => {
    const b = B[s.id] || {};
    const src = byId[s.id] || {};
    return {
      id: s.id,
      name: s.name,
      faction: s.faction,
      people: s.people,
      px: src.px != null ? [src.px, src.py] : [EHIGHLANDS_TUNE.ORIGIN_PX[0], EHIGHLANDS_TUNE.ORIGIN_PX[1]],
      elev_m: src.elev_m != null ? src.elev_m : 0,
      scene: src.scene || null,
      made: round(b.made),
      imported: round(b.imported),
      exported: round(b.exported),
      eaten: round(b.eaten),
      hungry: round(b.hungry),
      stock: round(b.stock),
    };
  }),
  roads: V.roads.map(r => {
    const tr = TR[r.id] || {};
    const landed = {};
    Object.keys(tr.landed || {}).forEach(k => { landed[k] = round(tr.landed[k]); });
    const srcA = byId[r.from] || {};
    const srcB = byId[r.to] || {};
    return {
      id: r.id,
      from: r.from,
      to: r.to,
      from_px: [srcA.px, srcA.py],
      to_px: [srcB.px, srcB.py],
      km: r.km,
      days: r.legDays,
      carriers: r.carriers,
      cap: r.cap,
      goods: r.goods,
      landed: landed,
    };
  }),
  cuts: Object.keys(S.cuts || {}).map(k => ({ road: k, taken: round(S.cuts[k].taken) })),
  gateways: EHIGHLANDS_TUNE.gateways,
};

const OUT = process.argv[2] || path.join(ROOT, 'godot', 'data', 'ehighlands-world', 'ehighlands_sim.json');
fs.mkdirSync(path.dirname(OUT), { recursive: true });
fs.writeFileSync(OUT, JSON.stringify(out, null, 2));
console.log('wrote ' + OUT + ': ' + out.settlements.length + ' settlements/gates, ' + out.roads.length +
  ' routes, ledger_ok=' + out.ledger_ok + ', year in ' + out.secs + ' s');
