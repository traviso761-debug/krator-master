// node core/delve/export-godot.js — writes godot/data/delve/world_sites.json: the ten Ancient sites across the crater
// (sites/32-delve-world.js) as KDELVE.export records (format 'krator-delve', version 1), for the Godot builder
// (godot/krator/delve/kdelve_site.gd, the scene res://ancient_sites.tscn). Rerun after editing the site file or its traps.
'use strict';
const fs = require('fs'), path = require('path');
const C = p => path.join(__dirname, '..', p);
require(C('rand/08-core-rand.js'));
require(C('tags/50-core-tags.js')); require(C('tags/52-core-tags-vocab.js'));
for (const f of ['biome/37-core-traps.js', 'hazard/20-core-hazard.js', 'hazard/25-core-hazard-ancient.js', 'hazard/27-core-hazard-world.js',
  'delve/20-core-delve.js', 'delve/22-core-delve-dress.js', 'delve/sites/32-delve-world.js', 'delve/sites/33-delve-world-dress.js'])
  eval(fs.readFileSync(C(f), 'utf8'));
const D = globalThis.KDELVE;
// the ruins' prop kit's sizes (godot/tools/build_ancient_ruins_props.py writes them): dims [w, d, h] by `<key>__v<n>`
const PROPS = JSON.parse(fs.readFileSync(path.join(__dirname, '..', '..', 'godot', 'data', 'props', 'ruins', 'ruin_props.json'), 'utf8')).pieces;
const dims = (key, v) => { const r = PROPS[key + '__v' + v] || PROPS[key + '__v0']; return r ? { w: r.dims[0], d: r.dims[1], h: r.dims[2], cap: 0 } : null; };
const sites = D.SITES.world().map(s => {
  const a = D.audit(s); if (!a.ok) throw new Error(s.id + ': ' + JSON.stringify(a.fails));
  const res = D.dress(s, { dims }), da = D.dressAudit(s, res, { dims });
  if (!da.ok) throw new Error(s.id + ' dress: ' + JSON.stringify(da.fails.slice(0, 6)));
  const e = D.export(s); e.dress = res.pieces; e.held = res.held; e.setpieces = D.SETPIECES[s.id] || [];
  return e; });
const out = path.join(__dirname, '..', '..', 'godot', 'data', 'delve', 'world_sites.json');
fs.mkdirSync(path.dirname(out), { recursive: true });
fs.writeFileSync(out, JSON.stringify({ format: 'krator-delve-set', version: 1, set: 'world', source: 'core/delve/sites/32-delve-world.js, 33-delve-world-dress.js', sites }, null, 1) + '\n');
console.log('wrote', path.relative(process.cwd(), out), sites.length, 'sites,', sites.reduce((n, s) => n + s.dress.length, 0), 'dress pieces');
