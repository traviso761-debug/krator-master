#!/usr/bin/env node
/* Negative-paired unit tests (`tools/ktest.js`) for Lower Lake settlement layout additions & critique fixes:
   - Shel-Hīru (`glyptodont`, rounded whitewashed Kimr-Xanadu pueblo pad + circular ring road)
   - Shāh-Isṭabal (`stud`, mixed Xanadu Crown + East Bowl Dasri + West/Inland Free Dasri & Royal Stud)
   - Krimsan-Grōbh (`lacquer`, Public Lacquer-Panel Park + elaborate Temple Precinct + asymmetric West Yard / East Wharf)
   - Strict invariants: 0 wet hits, 0 way hits, 0 lamp hits, 0 missing keys, flat hero pads (< 0.05 m spread),
     open gate/garden/corral collider flags, clear_r >= cornerRadius + 2 m, and Godot 4 CW winding checks on
     both procedural hero builders (`xa_kimr_pueblo.gd`, `xa_lacquer_park.gd`).
*/
'use strict';

const fs = require('fs');
const path = require('path');
const REPO = path.resolve(__dirname, '..', '..');
const T = require(path.join(REPO, 'tools', 'ktest.js'))(__filename);
const lay = require(path.join(__dirname, 'world', 'lay_lower_villages.js'));

const Hraw = (x, z) => (z <= 0 ? -2.0 + z * 0.05 : 0.4 + z * 0.035);
const maskAt = (x, z) => (z <= 0 ? 1 : 0);

function sampleCutH(cutBin, x, z, half, step, gn) {
  const fx = Math.max(0, Math.min(gn - 1.001, (x + half) / step));
  const fz = Math.max(0, Math.min(gn - 1.001, (z + half) / step));
  const ix = Math.floor(fx), iz = Math.floor(fz);
  const tx = fx - ix, tz = fz - iz;
  const q = (a, b) => cutBin.readInt16LE((b * gn + a) * 2) * 0.1;
  return (q(ix, iz) * (1 - tx) + q(ix + 1, iz) * tx) * (1 - tz) +
         (q(ix, iz + 1) * (1 - tx) + q(ix + 1, iz + 1) * tx) * tz;
}

// 1. Shel-Hīru (glyptodont)
{
  const missing = new Set();
  const vmeta = {
    key: 'shel-hirw', id: 'll.shel-hirw', name: 'Shel-Hīru', pop: 700, trade: 'glyptodont',
    origin_sphere: [-226729, -56422], rot_rad: 0, datum_m: -780.48, city_dist_m: 858.5,
  };
  const res = lay.layoutVillage(vmeta, Hraw, maskAt, { missing });
  const v = res.village;
  T.ok('Shel-Hīru zero missing/wet/way/lamp hits', missing.size === 0 && res.wetHits === 0 && res.wayHits === 0 && res.lampHits === 0,
    `miss=${missing.size} wet=${res.wetHits} way=${res.wayHits} lamp=${res.lampHits}`);
  T.ok('Shel-Hīru declares kimr_xanadu_pueblo with clear_r >= 35 & ry == 0',
    !!v.hero_pueblo && v.hero_pueblo.kind === 'kimr_xanadu_pueblo' && v.hero_pueblo.clear_r >= 35.0 && v.hero_pueblo.ry === 0);

  let lo = 1e9, hi = -1e9;
  for (let x = -25; x <= 25; x += 4) {
    for (let z = 73; z <= 123; z += 4) {
      if (Math.hypot(x, z - 98) > 25.5) continue;
      const h = sampleCutH(res.cutBin, x, z, 260, 4, 131);
      if (h < lo) lo = h;
      if (h > hi) hi = h;
    }
  }
  T.ok('Shel-Hīru pueblo hero pad flat (< 0.05 m)', hi - lo < 0.05, `spread=${(hi - lo).toFixed(3)} m`);
  const inside = v.lots.filter(L => !L.water && Math.hypot(L.x - v.hero_pueblo.x, L.z - v.hero_pueblo.z) < v.hero_pueblo.clear_r);
  T.ok('Shel-Hīru ring road & zero lots inside hero_pueblo clear_r',
    v.ways.some(w => w.id.endsWith('.ring') && w.pts.length >= 12) && inside.length === 0, `inside=${inside.length}`);
  const corrals = v.lots.filter(L => L.key === 'xa_corral');
  T.ok('Shel-Hīru places 2 enterable corral:true paddocks & 2 beast stables',
    corrals.length === 2 && corrals.every(L => L.corral === true) && v.lots.filter(L => L.key === 'xa_beast_stable').length >= 2);
}

// 2. Shāh-Isṭabal (stud)
{
  const missing = new Set();
  const vmeta = {
    key: 'shahi-istabal', id: 'll.shahi-istabal', name: 'Shāh-Isṭabal', pop: 2000, trade: 'stud',
    origin_sphere: [-225520, -55060], rot_rad: 0, datum_m: -780.48, city_dist_m: 740.0,
  };
  const res = lay.layoutVillage(vmeta, Hraw, maskAt, { missing });
  const v = res.village;
  T.ok('Shāh-Isṭabal zero missing/wet/way/lamp hits & 3 quays',
    missing.size === 0 && res.wetHits === 0 && res.wayHits === 0 && res.lampHits === 0 && v.lots.filter(L => L.kind === 'quay').length === 3,
    `miss=${missing.size} wet=${res.wetHits} way=${res.wayHits} lamp=${res.lampHits}`);
  const badJabal = v.lots.filter(L => L.key.startsWith('ds_jabal_') && (L.z <= 30 || (Math.abs(L.x) <= 42 && L.z <= 100)));
  const badEastVil = v.lots.filter(L => (L.key === 'ds_vil_saqiya_well' || L.key === 'ds_vil_shade_loggia') && L.x > 0);
  T.ok('Shāh-Isṭabal cultural zoning: 0 Jabal towers on waterfront/Crown core, all saqiya/loggia west',
    badJabal.length === 0 && badEastVil.length === 0, `badJabal=${badJabal.length} badEastVil=${badEastVil.length}`);
  const bg = v.lots.find(L => L.key === 'ds_jabal_bazaar_gate');
  const gardenLots = v.lots.filter(L => L.key === 'xa_baradari' || L.key === 'xa_stepped_tank');
  const corrals = v.lots.filter(L => L.key === 'xa_corral');
  T.ok('Shāh-Isṭabal gate/garden/corral collider flags & mixed Dasri share',
    !!bg && bg.gate === true && gardenLots.length === 2 && gardenLots.every(L => L.garden === true) &&
    corrals.length === 3 && corrals.every(L => L.corral === true) && v.lots.filter(L => L.kit === 'dasri').length >= 25);
}

// 3. Krimsan-Grōbh (lacquer)
{
  const missing = new Set();
  const vmeta = {
    key: 'timbar', id: 'll.timbar', name: 'Krimsan-Grōbh', pop: 2200, trade: 'lacquer',
    origin_sphere: [-226260, -54980], rot_rad: -0.1963, datum_m: -780.48, city_dist_m: 807.8,
  };
  const res = lay.layoutVillage(vmeta, Hraw, maskAt, { missing });
  const v = res.village;
  T.ok('Krimsan-Grōbh zero missing/wet/way/lamp hits',
    missing.size === 0 && res.wetHits === 0 && res.wayHits === 0 && res.lampHits === 0,
    `miss=${missing.size} wet=${res.wetHits} way=${res.wayHits} lamp=${res.lampHits}`);
  const cornerR = v.hero_park ? Math.hypot(v.hero_park.w * 0.5, v.hero_park.d * 0.5) : 99;
  T.ok('Krimsan-Grōbh standardized 52x42 hero_park with clear_r >= cornerR + 2 m',
    !!v.hero_park && v.hero_park.kind === 'lacquer_panel_park' && v.hero_park.w === 52 && v.hero_park.d === 42 && v.hero_park.clear_r >= cornerR + 2.0,
    `w=${v.hero_park && v.hero_park.w} d=${v.hero_park && v.hero_park.d} clear_r=${v.hero_park && v.hero_park.clear_r}`);

  let lo = 1e9, hi = -1e9;
  for (let x = -26; x <= 26; x += 4) {
    for (let z = 75; z <= 117; z += 4) {
      const h = sampleCutH(res.cutBin, x, z, 260, 4, 131);
      if (h < lo) lo = h;
      if (h > hi) hi = h;
    }
  }
  T.ok('Krimsan-Grōbh lacquer park hero pad flat (< 0.05 m)', hi - lo < 0.05, `spread=${(hi - lo).toFixed(3)} m`);
  const gate = v.lots.find(L => L.key === 'xa_garden_gate');
  const temple = v.lots.find(L => L.key === 'xa_temple_palopo');
  T.ok('Krimsan-Grōbh protected 3-beat axis: open garden_gate, south temple walk & axial temple',
    !!gate && gate.garden === true && gate.x === 0 && v.ways.some(w => w.id.endsWith('.park_to_temple')) &&
    !!temple && temple.x === 0 && temple.z >= 156);
  const lw = v.lots.filter(L => L.key === 'xa_lacquer_works');
  const wh = v.lots.filter(L => L.key === 'xa_warehouse');
  T.ok('Krimsan-Grōbh asymmetric craft/wharf zoning (4 west lacquer works, 2 east warehouses, 2 shops_palopo, 1 shrine)',
    lw.length === 4 && lw.every(L => L.x < -50) && wh.length === 2 && wh.every(L => L.x > 50) &&
    v.lots.filter(L => L.key === 'xa_shops_palopo').length === 2 && v.lots.filter(L => L.key === 'xa_wayside_shrine').length === 1);
}

// 4. Godot 4 CW winding & collider static audit on hero builders
{
  const checkCwQuad = src => {
    const m = src.match(/static func _quad\([\s\S]*?\n\n/);
    if (!m) return false;
    const verts = [...m[0].matchAll(/st\.add_vertex\(([abcd])\)/g)].map(x => x[1]);
    return verts.join(',') === 'a,c,b,a,d,c';
  };
  const stripComments = src => src.replace(/#[^\n]*/g, '');
  const ps = fs.readFileSync(path.join(REPO, 'godot/xanadu/xa_kimr_pueblo.gd'), 'utf8');
  const ks = fs.readFileSync(path.join(REPO, 'godot/xanadu/xa_lacquer_park.gd'), 'utf8');
  T.ok('XaKimrPueblo uses Godot 4 CW winding, 0 trimesh colliders & open council firepit',
    checkCwQuad(ps) && !stripComments(ps).includes('ConcavePolygonShape3D') && ps.includes('xanadu_common_fire') &&
    ps.includes('st.add_vertex(c_top)\n\t\tst.set_uv(Vector2(1.0, 1.0))\n\t\tst.add_vertex(p0t)'));
  T.ok('XaLacquerPark uses Godot 4 CW winding, 0 trimesh colliders & UV clearcoat lacquer materials',
    checkCwQuad(ks) && !stripComments(ks).includes('ConcavePolygonShape3D') && ks.includes('make_uv_material') &&
    ks.includes('st.add_vertex(ct)\n\t\tst.set_uv(Vector2(1.0, 1.0))\n\t\tst.add_vertex(t0)'));

  // Negative-paired checks proving our guards catch real faults
  T.neg('CW winding guard catches inverted CCW _quad', checkCwQuad,
    'static func _quad(st, a, b, c, d):\n\tst.add_vertex(a)\n\tst.add_vertex(b)\n\tst.add_vertex(c)\n\tst.add_vertex(a)\n\tst.add_vertex(c)\n\tst.add_vertex(d)\n\n',
    ps);
  T.neg('Boat placement guard refuses boats when shore has zero water',
    mFn => lay.layoutVillage(
      { key: 'dry', id: 'll.dry', name: 'Dry', pop: 700, trade: 'glyptodont', origin_sphere: [0, 0], rot_rad: 0, datum_m: -780.48, city_dist_m: 900 },
      () => 2.0, mFn
    ).village.boats.length > 0,
    () => 0,
    (x, z) => (z <= 0 ? 1 : 0));
}

T.done();
