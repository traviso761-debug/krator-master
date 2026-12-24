/* tools/modhouse/adapters/glass-eaters.js: the Glass-Eaters' houses (GEMOD, kits/yuni/src/59i-59k; PLAN-GLASS-EATERS.md G5) on
   the draw list (core/modhouse/70-modhouse-drawlist.js; P7), as adapters/yuni-frontier.js: GEMOD is a frontier outlaw house the
   band made its own, drawn by the frontier's drawer (59h yfmodDraw) with the band's parts (59j), so it runs on the recording frame
   hollow like the frontier. The menu is the sheet's: yu_ge_<wealth>#<v>, the frame by variant as 59k regHouse builds it. The HQ's
   fixed pieces (yu_ge_gatewall ...) are not modular and are not on the draw list.
   Needs the draw-list tools of PR 34 (tools/modhouse/drawlist_env.js, export_drawlists.js): until they are on this branch it
   is the row to run once they land.
     node tools/modhouse/export_drawlists.js --kit glass-eaters [--check 30] */
'use strict';
const path = require('path'), fs = require('fs');
const ROOT = path.join(__dirname, '..', '..', '..');
const DL = require('../drawlist_env.js')(ROOT);

const ev = (f, tail) => (0, eval)(fs.readFileSync(path.join(ROOT, f), 'utf8') + (tail || ''));
ev('settlements/yuni/src/05-palette.js', ';globalThis.PAL=PAL;');
globalThis.FAMMAT = globalThis.FAMMAT || { iron: { tex: null } };
globalThis.ROOMC = globalThis.ROOMC == null ? 0x6e5a46 : globalThis.ROOMC;
if (typeof globalThis.ASSET !== 'function') globalThis.ASSET = () => {};
const YFMOD = globalThis.YFMOD = globalThis.YFMOD || require(path.join(ROOT, 'kits/yuni/src/59f-yu-frontier-record.js'));
if (typeof globalThis.YFMOD_DRAW === 'undefined') ev('kits/yuni/src/59g-yu-frontier-parts.js', ';globalThis.YFMOD_DRAW=YFMOD_DRAW;');
if (typeof globalThis.yfmodDraw !== 'function') ev('kits/yuni/src/59h-yu-frontier-houses.js');
const GEMOD = globalThis.GEMOD = require(path.join(ROOT, 'kits/yuni/src/59i-yu-glasseater-record.js'));
ev('kits/yuni/src/59j-yu-glasseater-parts.js');

const Y = require('./yuni.js');
const PLANS = new Map();
function plan(H) { if (!H.interior) return null; const k = JSON.stringify(H.interior); if (PLANS.has(k)) return PLANS.get(k);
  let B = null; try { B = Y.inst(H.interior).buildings[0] || null; } catch (e) { B = null; }
  if (PLANS.size > 4000) PLANS.clear(); PLANS.set(k, B); return B; }

/* 59k regHouse: the seed bases and the frame by variant */
const SEED = { poor: 592101, middle: 592201, rich: 592301 };
const KIND = { poor: ['ledge', 'cave', 'claim'], middle: ['ledge', 'towerhouse'], rich: ['towerhouse'] };
const VAR = { poor: 3, middle: 4, rich: 3 };

module.exports = {
  kit: 'glass-eaters', E: GEMOD, DL,
  draw: (F, H) => { F.hollow = true; globalThis.yfmodDraw(F, H); },
  plan,
  ixStyle: () => ({ col: 0x6a645c, fam: 'basalt', floorCol: 0x5a4a38, floorFam: 'timber' }),
  menu(per) { const out = [];
    for (const wealth of ['poor', 'middle', 'rich']) for (let v = 0; v < Math.min(per, VAR[wealth]); v++) out.push({ wealth, v, id: 'yu_ge_' + wealth + '#' + v });
    return out; },
  house(m) { const K = KIND[m.wealth];
    return GEMOD.house({ wealth: m.wealth, seed: globalThis.KMODHOUSE.seedFor(SEED[m.wealth], m.v, 0), kind: K[m.v % K.length], id: m.id }); },
  styleAxes: () => ({}),
  per: 3, budget: 6000
};
