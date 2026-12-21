// node core/delve/export-godot.js — writes godot/data/delve/world_sites.json: the ten Ancient sites across the crater
// (sites/32-delve-world.js) as KDELVE.export records (format 'krator-delve', version 1), for the Godot builder
// (godot/krator/delve/kdelve_site.gd, the scene res://ancient_sites.tscn). Rerun after editing the site file or its traps.
'use strict';
const fs = require('fs'), path = require('path');
const C = p => path.join(__dirname, '..', p);
require(C('rand/08-core-rand.js'));
require(C('tags/50-core-tags.js')); require(C('tags/52-core-tags-vocab.js'));
for (const f of ['biome/37-core-traps.js', 'hazard/20-core-hazard.js', 'hazard/25-core-hazard-ancient.js', 'hazard/27-core-hazard-world.js',
  'delve/20-core-delve.js', 'delve/sites/32-delve-world.js']) eval(fs.readFileSync(C(f), 'utf8'));
const D = globalThis.KDELVE;
const sites = D.SITES.world().map(s => { const a = D.audit(s); if (!a.ok) throw new Error(s.id + ': ' + JSON.stringify(a.fails)); return D.export(s); });
const out = path.join(__dirname, '..', '..', 'godot', 'data', 'delve', 'world_sites.json');
fs.mkdirSync(path.dirname(out), { recursive: true });
fs.writeFileSync(out, JSON.stringify({ format: 'krator-delve-set', version: 1, set: 'world', source: 'core/delve/sites/32-delve-world.js', sites }, null, 1) + '\n');
console.log('wrote', path.relative(process.cwd(), out), sites.length, 'sites');
