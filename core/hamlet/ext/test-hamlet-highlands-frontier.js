// node core/hamlet/ext/test-hamlet-highlands-frontier.js: the highlander frontier row (ext/26) makes villages, every key a declared
// box, and KHAMLET.highlandsFrontier gives each house and civic record the options that draw the same building on every build
const fs = require('fs'), path = require('path'), vm = require('vm');
const T = require('../../../tools/ktest.js')(__filename);
const ROOT = path.join(__dirname, '..', '..', '..'), ctx = {console, Math}; ctx.globalThis = ctx; vm.createContext(ctx);
const load = f => vm.runInContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), ctx, {filename: f});
load('core/rand/08-core-rand.js');
fs.readdirSync(path.join(ROOT, 'core', 'hamlet')).filter(f => /^\d\d-hamlet-.*\.js$/.test(f)).sort().forEach(f => load('core/hamlet/' + f));
load('core/space/20-core-space.js'); load('core/city/33-city-strategies.js');
const before = Object.keys(ctx.KHAMLET.CULTURES).sort().join();
load('core/hamlet/ext/26-hamlet-highlands-frontier.js');
const H = ctx.KHAMLET, row = H.CULTURES.highlands_frontier;
/* the kit's record and civic modules (plain data), as the Highlands frontier page reads them */
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.NBHULK = require(path.join(ROOT, 'kits', 'north-basin', 'src', '40-nb-hulk-record.js'));
const M = global.HLFR_MOD = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88p-hl-fr-mod-record.js'));
global.HLFRPLAN = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88q-hl-fr-mod-plan.js'));
const CV = require(path.join(ROOT, 'kits', 'highlands', 'extra', '88s-hl-fr-civic.js'));

const spec = (focus, o) => Object.assign({id: 'hlfr-' + focus, world: 11, culture: 'highlands_frontier', focus, site: {x: 0, z: 0}, link: {x: 400, z: 0}, resource: {x: -150, z: 80}}, o || {});
const keys = r => [r.religious, r.civic, r.general, r.food, r.warehouse].concat(...Object.values(r.houses).filter(Array.isArray).map(a => a.map(h => h[0]))).concat(...Object.values(r.works).map(a => a.map(w => w.key)));
const missing = r => keys(r).filter(k => !r.pending[k]);
T.neg('every key of the row has a declared box', r => !missing(r).length, Object.assign({}, row, {pending: {}}), row);

/* the declared boxes are the kit's lots (88p WEALTH lot, the civic def's), so a stand-in holds the house it gives way to */
const LOTS = {}; ['poor', 'middle', 'rich'].forEach(w => { const h = M.house({wealth: w, seed: 1}); LOTS['hl_fr_' + w] = [h.lot.w, h.lot.d]; });
T.ok('the house boxes hold the kit\'s lots', Object.keys(LOTS).every(k => row.pending[k].w >= LOTS[k][0] && row.pending[k].d >= LOTS[k][1]));
T.ok('the civic box holds every civic lot', CV.KINDS.every(k => CV.LOT[k].w <= row.pending.hl_fr_civic.w && CV.LOT[k].d <= row.pending.hl_fr_civic.d));

const FOCI = Object.keys(row.works);
const V = {};
FOCI.forEach(f => { V[f] = H.highlandsFrontier(H.village(spec(f)), spec(f)); });
const noErr = v => !v.error && v.records.length > 6;
T.neg('a village for every focus, no error', s => noErr(H.village(s)), spec('farming', {culture: 'nonesuch'}), spec('farming'));
T.ok('farming, ranch, fishing and salvage villages', FOCI.every(f => noErr(V[f])), FOCI.map(f => f + ' ' + (V[f].error || V[f].records.length)).join(', '));

const recs = [].concat(...FOCI.map(f => V[f].records.filter(Boolean)));
const ours = recs.filter(r => /^hl_fr_/.test(r.key));
T.ok('every kit record is given its frontier options', ours.length > 20 && ours.every(r => r.frontier), ours.filter(r => !r.frontier).map(r => r.id).join(', '));

/* the same village twice draws the same houses; the options are the record id's, not the draw order */
const sig = v => v.records.filter(Boolean).map(r => r.id + '=' + JSON.stringify(r.frontier || null)).join('|');
T.ok('the same spec twice gives the same options', FOCI.every(f => sig(H.highlandsFrontier(H.village(spec(f)), spec(f))) === sig(V[f])));
T.neg('another world gives other seeds', w => { const s = spec('farming', {world: w}); return sig(H.highlandsFrontier(H.village(s), s)) === sig(V.farming); }, 12, 11);
const one = V.farming.records.find(r => r && r.key === 'hl_fr_middle');
const alone = H.highlandsFrontier({records: [Object.assign({}, one, {frontier: undefined})]}, spec('farming'));
T.ok('a record alone gets the options it gets in its village (no draw order)', JSON.stringify(alone.records[0].frontier) === JSON.stringify(one.frontier));

/* who lives there: the focus's occupant, a share of outlaws among the poor and veterans among the rich */
const occ = new Set(ours.filter(r => r.frontier.occupant).map(r => r.frontier.occupant));
T.ok('the four foci\'s occupants all appear', ['farmer', 'herder', 'fisher', 'salvager'].every(o => occ.has(o)), [...occ].join(', '));
T.ok('every occupant, ground and lean is one the record knows', ours.filter(r => r.frontier.wealth).every(r => M.OCCUPANTS.includes(r.frontier.occupant) && M.GROUNDS.includes(r.frontier.ground) && M.LEANS.includes(r.frontier.lean)));
const pinned = spec('ranch', {frontier: {ground: 'basalt', wet: 0.1, lean: 'jimjam'}});
T.ok('a spec may pin ground, wet and lean', H.highlandsFrontier(H.village(pinned), pinned).records.filter(r => r && r.frontier && r.frontier.wealth).every(r => r.frontier.ground === 'basalt' && r.frontier.wet === 0.1 && r.frontier.lean === 'jimjam'));

/* the options draw: each house valid on its lot with a stable key, each civic building planned */
let bad = [];
for (const r of ours) {
  if (r.frontier.wealth) {
    const h = M.house(r.frontier), h2 = M.house(r.frontier), v = M.validate(h);
    if (v.length) bad.push(r.id + ' ' + v.join('; '));
    if (M.keyOf(h) !== M.keyOf(h2)) bad.push(r.id + ' key moves');
  } else {
    const C = CV.civic(r.frontier.kind, r.frontier.seed);
    if (!C || C.kind !== r.frontier.kind) bad.push(r.id + ' no civic ' + r.frontier.kind);
  }
}
T.ok('every house validates and keeps its key, every civic building is made', !bad.length, bad.slice(0, 4).join(' | '));
T.ok('the row is added, not swapped: the core rows are all still there', before.split(',').every(k => H.CULTURES[k]) && !!H.CULTURES.highlands_frontier);
T.done();
