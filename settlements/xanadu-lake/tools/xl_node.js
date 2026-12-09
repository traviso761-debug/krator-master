'use strict';
/* The lake towns' plans in node, without the page (as tests/test-xl-towns.js loads them): core/rand, core/space, core/tags,
   core/city with its closure globals as KCITY.lib, kits/crops in one closure, the Xanadu kit's boxes from its XA.def records,
   the modular houses (core/modhouse, XMOD, XMODCITY) and the Godot seed menu, then the town's fragments.
     const XLN = require('./xl_node.js');  XLN.run('mouth')  -> XL_TOWN;  XLN.keys() -> the specified towns
   Used by tools/lake_mod_menu.js and tools/export_godot_lake_towns.js. */
const fs = require('fs'), path = require('path'), vm = require('vm');
const ROOT = path.join(__dirname, '..', '..', '..');
const load = f => vm.runInThisContext(fs.readFileSync(path.join(ROOT, f), 'utf8'), { filename: f });
global.window = global;
global.XAN_TUNE = require(path.join(ROOT, 'core', 'region', 'data', 'xan-tune.js'));
['core/rand/08-core-rand.js', 'core/space/20-core-space.js', 'core/tags/50-core-tags.js', 'core/tags/52-core-tags-vocab.js'].forEach(load);
fs.readdirSync(path.join(ROOT, 'core', 'city')).filter(f => /^\d\d-city-.*\.js$/.test(f) && !/host/.test(f)).sort().forEach(f => load('core/city/' + f));
KCITY.lib = { SL, plan: () => PLAN, KSPACE, Raster, OCC, obb, obbCorners };
vm.runInThisContext('(function(){' + ['10-crop-core.js', '20-crop-records.js', '22-crop-material.js', '40-crop-query.js']
  .map(f => fs.readFileSync(path.join(ROOT, 'kits', 'crops', 'src', f), 'utf8')).join('\n') + '\n})();', { filename: 'kits/crops (bundled)' });
global.XL_KIT_DIMS = {};
for (const d of ['src', 'extra']) for (const f of fs.readdirSync(path.join(ROOT, 'kits', 'xanadu', d)).filter(f => f.endsWith('.js'))) {
  const s = fs.readFileSync(path.join(ROOT, 'kits', 'xanadu', d, f), 'utf8'), re = /XA\.def\(\{/g; let m;
  while ((m = re.exec(s))) { const h0 = s.slice(m.index, m.index + 1500), nx = h0.indexOf('XA.def({', 8), head = nx > 0 ? h0.slice(0, nx) : h0, k = /key:\s*'([^']+)'/.exec(head), b = /\bw:\s*([\d.]+),\s*d:\s*([\d.]+)(?:,\s*h:\s*([\d.]+))?/.exec(head);
    const nv = /\bnv:\s*(\d+)/.exec(head);   /* the def's variant count: the plan takes a work's v mod it, as the page's VERN.defs */
    if (k && b) XL_KIT_DIMS[k[1]] = { w: +b[1], d: +b[2], h: b[3] == null ? 8 : +b[3], nv: nv ? +nv[1] : null }; }
}
global.KMODHOUSE = require(path.join(ROOT, 'core', 'modhouse', '10-core-modhouse.js'));
global.XMOD = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88p-xa-mod-record.js'));
global.XMODCITY = require(path.join(ROOT, 'kits', 'xanadu', 'extra', '88rc-xa-mod-city.js'));
const MENU = path.join(ROOT, 'kits', 'xanadu', 'mod-menu.json');
global.XA_MOD_MENU = process.env.XL_NO_MENU ? null : JSON.parse(fs.readFileSync(MENU, 'utf8'));
/* the Atitlan houses' lot table (kits/xanadu/atitlan-lots.json, XATMOD's): a town with layout.atitlan lays them */
global.XAT_LOTS = JSON.parse(fs.readFileSync(path.join(ROOT, 'kits', 'xanadu', 'atitlan-lots.json'), 'utf8'));
const TOWN = 'settlements/xanadu-lake/targets/town/';
['89zl-xl-specs.js', '89zm-xl-fit.js', '89zp-xl-site.js', '89zq-xl-plan.js'].forEach(f => load(TOWN + f));
module.exports = { ROOT, MENU, keys: () => Object.keys(XL.SPECS), run: key => xlRun(key), XL };
