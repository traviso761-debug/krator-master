#!/usr/bin/env node
'use strict';
/* The lake towns' combinations into the Godot seed menu (PLAN-MODULAR-CITIES.md MC3, "fill kits/xanadu/mod-menu.json first").
   Lays every specified lake town with a menu that lists every option set (so each modular lot reports the options it asks for),
   collects the distinct {frame, trade, small} sets by wealth, and writes them into kits/xanadu/mod-menu.json's options (sorted,
   the json's other fields kept). Then the pack (tools/kit_pack.py --export-glb xanadu) and the rooms (tools/kit_rooms.py --xa-mod)
   hold <key>~<tag>#0..option_n-1, and the towns' lots name them.
     node settlements/xanadu-lake/tools/lake_mod_menu.js            # write the menu
     node settlements/xanadu-lake/tools/lake_mod_menu.js --check    # exit 1 when the menu lacks a combination the towns use */
const fs = require('fs');
const XLN = require('./xl_node.js');
const XL = XLN.XL;
const menu = JSON.parse(fs.readFileSync(XLN.MENU, 'utf8'));
/* every option set listed: lotPick then names each lot's own tag in gkey */
XL.MOD_MENU = { n: menu.n, option_n: menu.option_n, options: new Proxy({}, { get: () => ({ some: () => true }) }) };
const used = {}, count = {};
for (const key of XLN.keys()) {
  const T = XLN.run(key);
  for (const p of T.place) {
    if (!p.gkey || p.gkey.indexOf('~') < 0) continue;
    const base = p.key, o = {};
    if (p.frame) o.frame = p.frame;
    if (p.trade) o.trade = p.trade;
    if (p.o && p.o.small) o.small = true;
    const tag = XMODCITY.menuTag(o);
    (used[base] = used[base] || {})[tag] = o;
    count[base + '~' + tag] = (count[base + '~' + tag] || 0) + 1;
  }
}
const out = {};
for (const base of Object.keys(menu.options)) out[base] = Object.keys(used[base] || {}).sort().map(t => used[base][t]);
for (const base of Object.keys(used)) if (!out[base]) out[base] = Object.keys(used[base]).sort().map(t => used[base][t]);
const listed = (m, base, tag) => (m.options[base] || []).some(e => XMODCITY.menuTag(e) === tag);
const missing = Object.keys(count).filter(k => { const [b, t] = k.split('~'); return !listed(menu, b, t); });
if (process.argv.includes('--check')) {
  console.log(missing.length ? 'the menu lacks: ' + missing.join(', ') : 'the menu holds every combination the lake towns use');
  process.exit(missing.length ? 1 : 0);
}
menu.options = out;
fs.writeFileSync(XLN.MENU, JSON.stringify(menu, null, 2) + '\n', { encoding: 'utf8' });
let n = 0;
for (const b of Object.keys(out)) { n += out[b].length; console.log(b + ': ' + out[b].map(o => XMODCITY.menuTag(o)).join(', ')); }
console.log(n + ' option sets x ' + menu.option_n + ' entries = ' + n * menu.option_n + ' protos; lots by set: ' + JSON.stringify(count));
