#!/usr/bin/env node
/* kits/yuni/tests/test-site-rooms.js: the sites' buildings as rooms (extra/59u-yu-sites-rooms.js, YSROOMS; Travis, 2026-12-15:
   "build interiors"): every block's cells sit in its footprint and apart, every street door is on an outer face, every doorway
   on a wall two rooms share, every room is reached from the street, a home has a bed for each unit and a hearth or kitchen,
   the interior item is one body a cell with its doors on the cell's outline; and each rule catches its fault.
     node kits/yuni/tests/test-site-rooms.js */
'use strict';
const path = require('path');
const T = require('../../../tools/ktest.js')(__filename);
const R = require(path.join(__dirname, '..', 'extra', '59u-yu-sites-rooms.js'));
require(path.join(__dirname, '..', '..', '..', 'core', 'rand', '08-core-rand.js'));
const Y = require(path.join(__dirname, '..', 'extra', '59s-yu-sites-record.js'));

const keys = R.keys();
const bad = [].concat.apply([], keys.map(R.check));
T.ok('every block keeps its rules (' + keys.length + ' blocks)', bad.length === 0, bad.join(' | '));
T.ok('every block a site places is a 59u block, with the same footprint', keys.every(k => Y.DIMS[k] && Y.DIMS[k][0] === R.BLOCKS[k].w && Y.DIMS[k][1] === R.BLOCKS[k].d),
  keys.filter(k => !Y.DIMS[k] || Y.DIMS[k][0] !== R.BLOCKS[k].w || Y.DIMS[k][1] !== R.BLOCKS[k].d).join());
const sites = [Y.rangerHQ(), Y.lasso()];
const LIVED = ['hall', 'commander', 'officers', 'stores', 'smithy', 'families', 'surgeon', 'barracks', 'lodging', 'counting-house', 'survey-house', 'workshop', 'hands'];
const lived = [].concat.apply([], sites.map(S => S.pieces.filter(p => LIVED.indexOf(p.role) >= 0)));
T.ok('every building people live or work in at both sites has rooms (' + lived.length + ')', lived.length === 21 && lived.every(p => R.BLOCKS[p.key]),
  lived.filter(p => !R.BLOCKS[p.key]).map(p => p.id).join());
const HQ = sites[0], guard = HQ.pieces.filter(p => p.key === 'site_watch_tower' || p.key === 'site_fort_gate');
T.ok('the six watch towers and the gate have guard rooms', guard.length === 7 && guard.every(p => R.BLOCKS[p.key]));
/* a tower's back door clears the wall runs at every corner: the door's way out (1.2 m past it) lies inside the fort, off every wall piece */
const inFort = (x, z) => x > -64.6 && x < 64.6 && z > -52.6 && z < 52.6;
const offWalls = (x, z) => !HQ.pieces.some(p => p.key === 'site_wall' && Math.abs(x - p.x) < (Math.abs(Math.sin(p.ry)) > 0.5 ? p.d : p.w) / 2 + 0.6 && Math.abs(z - p.z) < (Math.abs(Math.sin(p.ry)) > 0.5 ? p.w : p.d) / 2 + 0.6);
T.ok('every guard room door opens into the fort, clear of the walls', guard.every(p => R.doors(p.key).every(d => {
  const lx = d.x + d.n[0] * 1.2, lz = d.z + d.n[1] * 1.2, c = Math.cos(p.ry), s = Math.sin(p.ry), x = p.x + lx * c + lz * s, z = p.z - lx * s + lz * c;
  return inFort(x, z) && offWalls(x, z); })));
const onOutline = (b, at) => { const P = b.poly, xs = P.map(p => p[0]), zs = P.map(p => p[1]), x0 = Math.min(...xs), x1 = Math.max(...xs), z0 = Math.min(...zs), z1 = Math.max(...zs);
  return (Math.abs(at[0] - x0) < 1e-6 || Math.abs(at[0] - x1) < 1e-6) && at[1] >= z0 && at[1] <= z1 || (Math.abs(at[1] - z0) < 1e-6 || Math.abs(at[1] - z1) < 1e-6) && at[0] >= x0 && at[0] <= x1; };
T.ok('the interior item is one body a cell, every door on its body\'s outline', keys.every(k => { const it = R.interior(k);
  return it.bodies.length === R.cells(k).length && it.bodies.every(b => b.doors.length > 0 && b.doors.every(d => onOutline(b, d.at))); }));
T.ok('a doorway is listed by both its rooms', keys.every(k => R.links(k).every(l => R.interior(k).bodies.filter(b => b.doors.some(d => d.link === l.id)).length === 2)));
T.ok('windows keep clear of the doors and the corners', keys.every(k => R.windows(k).every(w => w.y1 > w.y0 && w.y1 <= 2.2)));
T.ok('the records are the same on every run', JSON.stringify(keys.map(R.interior)) === JSON.stringify(R.keys().map(R.interior)));

const B0 = JSON.parse(JSON.stringify(R.BLOCKS));
const withBlock = (k, f) => () => { const b = JSON.parse(JSON.stringify(B0[k])); f(b); R.BLOCKS[k] = b; const out = R.check(k); R.BLOCKS[k] = JSON.parse(JSON.stringify(B0[k])); return out; };
const fix = k => () => R.check(k);
T.neg('a room outside the footprint is caught', f => f().length === 0, withBlock('site_barracks', b => { b.cells[0][1] = -16; }), fix('site_barracks'));
T.neg('two rooms on one spot are caught', f => f().length === 0, withBlock('site_smithy', b => { b.cells[1][1] = 0; }), fix('site_smithy'));
T.neg('a doorway between rooms that share no wall is caught', f => f().length === 0, withBlock('site_rangers_hall', b => { b.links.push(['records', 'arms']); }), fix('site_rangers_hall'));
T.neg('a room no door reaches is caught', f => f().length === 0, withBlock('site_officers_house', b => { b.links = b.links.filter(l => l[1] !== 'store'); }), fix('site_officers_house'));
T.neg('a street door opening into another room is caught', f => f().length === 0, withBlock('site_family_row', b => { b.doors[0] = ['home_a', 'N', 0, 1.0, 2.1]; }), fix('site_family_row'));
T.neg('a home with no bed is caught', f => f().length === 0, withBlock('site_commander_house', b => { b.cells[2][6] = 'store'; }), fix('site_commander_house'));
T.neg('an unknown room kind is caught', f => f().length === 0, withBlock('site_caravanserai', b => { b.cells[0][6] = 'saloon'; }), fix('site_caravanserai'));
T.done();
