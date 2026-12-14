/* tools/modhouse/adapters/yuni-frontier.js: the Yuni frontier homesteads (YFMOD, kits/yuni/src/59f-59h) on the draw list
   (core/modhouse/70-modhouse-drawlist.js; P7). The drawer speaks the Yuni engine's frame, so it runs on the recording frame
   as Yuni's own houses do (adapters/yuni.js), hollow (four walls a cell, cut round the openings: F.hollow). No shell runs: the
   walls stay primitives, so two edits that take away the same wall piece are refused together, and every pair the pack
   accepts is drawn for real at export (export_drawlists.js, exactPairs). The menu is the sheet's: yu_fr_<wealth>#<v>, the
   occupant (or civic building) by variant, as 59h regDef builds it.
   node tools/modhouse/export_drawlists.js --kit yuni-frontier */
'use strict';
const path = require('path'), fs = require('fs');
const ROOT = path.join(__dirname, '..', '..', '..');
const DL = require('../drawlist_env.js')(ROOT);

const ev = (f, tail) => (0, eval)(fs.readFileSync(path.join(ROOT, f), 'utf8') + (tail || ''));
ev('settlements/yuni/src/05-palette.js', ';globalThis.PAL=PAL;');
globalThis.FAMMAT = globalThis.FAMMAT || { iron: { tex: null } };
globalThis.ROOMC = globalThis.ROOMC == null ? 0x6e5a46 : globalThis.ROOMC;
if (typeof globalThis.ASSET !== 'function') globalThis.ASSET = () => {};
const YFMOD = globalThis.YFMOD = require(path.join(ROOT, 'kits/yuni/src/59f-yu-frontier-record.js'));
ev('kits/yuni/src/59g-yu-frontier-parts.js', ';globalThis.YFMOD_DRAW=YFMOD_DRAW;');
ev('kits/yuni/src/59h-yu-frontier-houses.js');

/* the interior: kits/interiors plans the record's item as the sheet does (the Yuni adapter's planner, memoised) */
const Y = require('./yuni.js');
const PLANS = new Map();
function plan(H) { if (!H.interior) return null; const k = JSON.stringify(H.interior); if (PLANS.has(k)) return PLANS.get(k);
  let B = null; try { B = Y.inst(H.interior).buildings[0] || null; } catch (e) { B = null; }
  if (PLANS.size > 4000) PLANS.clear(); PLANS.set(k, B); return B; }

const SEED = { poor: 591101, middle: 591201, rich: 591301, civic: 591401 };
const VAR = { poor: 5, middle: 5, rich: 4, civic: YFMOD.CIVIC.length };

module.exports = {
  kit: 'yuni-frontier', E: YFMOD, DL,
  draw: (F, H) => { F.hollow = true; globalThis.yfmodDraw(F, H); },
  plan,
  ixStyle: () => ({ col: 0xd8c8a8, fam: 'adobe', floorCol: 0x6e5a40, floorFam: 'timber' }),
  menu(per) { const out = [];
    for (const wealth of ['poor', 'middle', 'rich', 'civic']) for (let v = 0; v < Math.min(per, VAR[wealth]); v++) out.push({ wealth, v, id: 'yu_fr_' + wealth + '#' + v });
    return out; },
  house(m) { const o = { wealth: m.wealth, seed: globalThis.KMODHOUSE.seedFor(SEED[m.wealth], m.v, 0), id: m.id };
    if (m.wealth === 'civic') o.building = YFMOD.CIVIC[m.v % YFMOD.CIVIC.length]; else o.occupant = YFMOD.OCC[m.v % (m.wealth === 'rich' ? 4 : 5)];
    return YFMOD.house(o); },
  styleAxes: (E, H) => { const M = (E.WEALTH || {})[H.wealth] || {}, out = {};
    for (const k of Object.keys(H.style || {})) { const L = M[k]; if (Array.isArray(L) && L.length && Array.isArray(L[0])) out[k] = L.map(x => x[0]).filter(x => typeof x === 'string'); }
    return out; },
  /* the defs' own per-variant default: the exporter's default menu size for this kit */
  per: 2, budget: 6000
};
