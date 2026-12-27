#!/usr/bin/env node
/**
 * Generate Erehwon's laid town plan (godot/data/erewhon/erewhon-laid.json) for R1.
 * Reads baked near.bin + kits-manifest.json so every lot sits cleanly on dry terrain
 * with exact Xanadu / Xanadu-Citadel piece keys and zero overlapping footprints.
 *
 *   node settlements/xanadu/tools/lay_erewhon.js
 */
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const ER_DIR = path.join(ROOT, 'godot', 'data', 'erewhon');
const MANIFEST_PATH = path.join(ROOT, 'godot', 'data', 'kits', 'kits-manifest.json');

const gdoc = JSON.parse(fs.readFileSync(path.join(ER_DIR, 'ground.json'), 'utf8'));
const manifest = JSON.parse(fs.readFileSync(MANIFEST_PATH, 'utf8')).kits;
const nearBuf = fs.readFileSync(path.join(ER_DIR, gdoc.near.file));
const nearF32 = new Float32Array(nearBuf.buffer, nearBuf.byteOffset, nearBuf.byteLength / 4);
const N_NEAR = gdoc.near.n;
const C_NEAR = gdoc.near.cell;
const H_NEAR = gdoc.near.half;
const LAKE_LVL = gdoc.lake.level_m;

function heightAt(x, z) {
  const fx = (x + H_NEAR) / C_NEAR;
  const fz = (z + H_NEAR) / C_NEAR;
  const i = Math.max(0, Math.min(N_NEAR - 2, Math.floor(fx)));
  const j = Math.max(0, Math.min(N_NEAR - 2, Math.floor(fz)));
  const tx = Math.max(0, Math.min(1, fx - i));
  const tz = Math.max(0, Math.min(1, fz - j));
  const a0 = nearF32[j * N_NEAR + i];
  const b0 = nearF32[j * N_NEAR + i + 1];
  const c0 = nearF32[(j + 1) * N_NEAR + i];
  const d0 = nearF32[(j + 1) * N_NEAR + i + 1];
  return (a0 + (b0 - a0) * tx) * (1 - tz) + (c0 + (d0 - c0) * tx) * tz;
}

function dimsFor(kit, key) {
  const k = manifest[kit];
  if (!k || !k.pieces || !k.pieces[key]) {
    throw new Error(`Missing piece ${kit}:${key} in kits-manifest.json`);
  }
  const p = k.pieces[key];
  return { w: Number(p.w || 10), d: Number(p.d || 10), h: Number(p.h || 8) };
}

function footY(x, z, ry, w, d) {
  const c = Math.cos(ry), s = Math.sin(ry);
  let lo = heightAt(x, z);
  for (const [ux, vz] of [[-0.45, -0.45], [0.45, -0.45], [0.45, 0.45], [-0.45, 0.45]]) {
    const u = ux * w, v = vz * d;
    lo = Math.min(lo, heightAt(x + u * c + v * s, z - u * s + v * c));
  }
  return Number((lo - 0.05).toFixed(2));
}

function obbRadius(w, d, ry) {
  const c = Math.abs(Math.cos(ry)), s = Math.abs(Math.sin(ry));
  return { hw: (w * c + d * s) * 0.5, hd: (w * s + d * c) * 0.5 };
}

// Track occupied footprint rectangles + street corridors
const lots = [];
const occupied = [];

function collides(x, z, hw, hd, pad = 2.0) {
  for (const o of occupied) {
    if (Math.abs(x - o.x) < hw + o.hw + pad && Math.abs(z - o.z) < hd + o.hd + pad) {
      return true;
    }
  }
  return false;
}

function placeLot(spec, force = false) {
  const kit = spec.kit || 'xanadu';
  const dm = dimsFor(kit, spec.key);
  const ry = Number(spec.ry || 0);
  const { hw, hd } = obbRadius(dm.w, dm.d, ry);
  if (!force && collides(spec.x, spec.z, hw, hd, spec.pad !== undefined ? spec.pad : 2.2)) {
    return false;
  }
  const y = spec.seat !== undefined ? spec.seat : footY(spec.x, spec.z, ry, dm.w, dm.d);
  if (!spec.allowWet && y < LAKE_LVL - 0.25) {
    return false;
  }
  const id = `er.lot.${lots.length}`;
  lots.push({
    id,
    kit,
    key: spec.key,
    v: spec.v || 0,
    cls: spec.cls || 'middle',
    civic: Boolean(spec.civic),
    x: Number(spec.x.toFixed(2)),
    z: Number(spec.z.toFixed(2)),
    y,
    ry: Number(ry.toFixed(4)),
    w: dm.w,
    d: dm.d,
    h: dm.h,
    people: spec.people !== undefined ? spec.people : 6,
    // a lot whose floors must meet the ground made for it is set at a height of its own (er_town.gd _plan_lots): any other is set down
    // on the lowest ground under it when the town is built, whatever its y says here
    ...(spec.seat !== undefined ? { seat: spec.seat } : {}),
  });
  occupied.push({ x: spec.x, z: spec.z, hw, hd });
  return true;
}

// Streets (defined early so residential placer respects wide road strips)
const ways = [
  // Grand Avenue from Harbour Quay through the palace gate to the Golden Way's foot (it goes on from the Way's balcony: below)
  { cls: 'avenue', w: 14.0, pts: [[0, -82], [0, 0], [0, 80], [0, 175], [0, 230.5]] },
  // Waterfront Promenade along the curved south bay
  { cls: 'avenue', w: 12.0, pts: [[-290, -84], [-180, -78], [-80, -76], [0, -78], [100, -76], [210, -82], [285, -94]] },
  // Market & Caravan East-West Avenue
  { cls: 'avenue', w: 11.0, pts: [[-345, 145], [-235, 130], [-115, 70], [0, 48], [115, 58], [240, 35], [340, 35]] },
  // Mid Terrace Boulevard
  { cls: 'main', w: 8.5, pts: [[-260, -10], [-140, -12], [0, -12], [140, -12], [250, -5]] },
  { cls: 'main', w: 8.5, pts: [[-240, 155], [-110, 155], [0, 155], [110, 155], [220, 165]] },
  // Caves of Ice Sanctuary path
  { cls: 'main', w: 7.5, pts: [[145, 78], [210, 175], [248, 255], [275, 310]] },
  // Citadel upper court cross-path
  { cls: 'main', w: 9.0, pts: [[-105, 345], [0, 315], [95, 350]] },
  // Pleasure Dome of the Bay Islet landing path
  { cls: 'main', w: 6.5, pts: [[-20, -563.5], [-20, -588]] },
];

function nearStreet(x, z, clearance = 8.5) {
  for (const w of ways) {
    const halfW = w.w * 0.5 + clearance;
    for (let i = 0; i < w.pts.length - 1; i++) {
      const [ax, az] = w.pts[i], [bx, bz] = w.pts[i + 1];
      const dx = bx - ax, dz = bz - az;
      const l2 = dx * dx + dz * dz || 1;
      const t = Math.max(0, Math.min(1, ((x - ax) * dx + (z - az) * dz) / l2));
      const d = Math.hypot(x - (ax + t * dx), z - (az + t * dz));
      if (d < halfW) return true;
    }
  }
  return false;
}

// ----------------------------------------------------------------- 1. Citadel Precinct (-482 m plateau)
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_palace', cls: 'civic', civic: true, x: 0, z: 375, ry: 0, people: 24 }, true);
placeLot({ kit: 'xanadu', key: 'xa_pleasure_dome', cls: 'civic', civic: true, x: -115, z: 345, ry: Math.PI / 2, people: 18 }, true);
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_temple', cls: 'civic', civic: true, x: 108, z: 365, ry: -Math.PI / 2, people: 14 }, true);
// The Golden Way is a court between two terraces 18 m apart, its lanes climbing back and forth ACROSS the slope: its gate court
// (0.45 m over its seat) opens on the forecourt, towards the lake, its balcony (18.3 m) on the Citadel's terrace, towards the
// palace. Its z and both grounds are the bake's (bake_erewhon_ground.py GW_Z, GW_FRONT -499.85, GW_TOP -482)
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_golden_way', cls: 'civic', civic: true, x: 0, z: 239.6, ry: 0, people: 4, seat: -500.05 }, true);
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_vizier', cls: 'civic', civic: true, x: -64, z: 295, ry: 0, people: 10 }, true);
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_treasurer', cls: 'civic', civic: true, x: 64, z: 295, ry: 0, people: 10 }, true);
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_chancellor', cls: 'civic', civic: true, x: -120, z: 420, ry: 0, people: 8 }, true);
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_envoys', cls: 'civic', civic: true, x: 118, z: 422, ry: 0, people: 8 }, true);
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_barracks', cls: 'civic', civic: true, x: -158, z: 280, ry: 0.25, people: 16 }, true);
placeLot({ kit: 'xanadu-citadel', key: 'xa_cit_kitchens', cls: 'civic', civic: true, x: 148, z: 286, ry: -0.2, people: 8 }, true);
// its face to the avenue (local +z), its stair behind; its floor a hand over the avenue's crown
placeLot({ kit: 'xanadu', key: 'xa_palace_gate', cls: 'civic', civic: true, x: 0, z: 205, ry: Math.PI, people: 4, seat: -500.21 }, true);
// Citadel flank slate walls & bastions
for (const bx of [-36, 36]) {
  placeLot({ kit: 'xanadu-citadel', key: 'xa_slate_wall', cls: 'civic', civic: true, x: bx, z: 212, ry: 0, people: 0 }, true);
}
for (const bx of [-75, 75]) {
  placeLot({ kit: 'xanadu-citadel', key: 'xa_slate_bastion', cls: 'civic', civic: true, x: bx, z: 215, ry: 0, people: 2 }, true);
}

// ----------------------------------------------------------------- 2. Pleasure Dome of the Bay Islet (-20, -613)
placeLot({ kit: 'xanadu', key: 'xa_pleasure_dome_bay', cls: 'civic', civic: true, x: -20, z: -618, ry: 0, people: 16 }, true);
placeLot({ kit: 'xanadu', key: 'xa_ghat', cls: 'harbour', civic: true, x: -20, z: -560, ry: Math.PI, people: 2, allowWet: true }, true);
placeLot({ kit: 'xanadu', key: 'xa_teahouse', cls: 'civic', civic: true, x: -64, z: -592, ry: 0.4, people: 4 }, true);
placeLot({ kit: 'xanadu', key: 'xa_wayside_shrine', cls: 'civic', civic: true, x: 26, z: -582, ry: -0.4, people: 2 }, true);

// ----------------------------------------------------------------- 3. Caves of Ice Sanctuary (285, 325)
placeLot({ kit: 'xanadu', key: 'xa_ice_cave', cls: 'civic', civic: true, x: 290, z: 332, ry: -0.45, people: 4 }, true);
placeLot({ kit: 'xanadu', key: 'xa_temple', cls: 'civic', civic: true, x: 245, z: 285, ry: -0.5, people: 6 }, true);
placeLot({ kit: 'xanadu', key: 'xa_wayside_shrine', cls: 'civic', civic: true, x: 242, z: 235, ry: -0.3, people: 1 }, true);

// ----------------------------------------------------------------- 4. Waterfront & Harbour Quays (z ~ -101..-68)
placeLot({ kit: 'xanadu', key: 'xa_harbour_quay', cls: 'harbour', civic: true, x: 0, z: -101, ry: Math.PI, people: 6, allowWet: true }, true);
placeLot({ kit: 'xanadu', key: 'xa_quay', cls: 'harbour', civic: true, x: -46, z: -101, ry: Math.PI, people: 4, allowWet: true }, true);
placeLot({ kit: 'xanadu', key: 'xa_quay', cls: 'harbour', civic: true, x: 46, z: -101, ry: Math.PI, people: 4, allowWet: true }, true);
placeLot({ kit: 'xanadu', key: 'xa_ghat', cls: 'harbour', civic: true, x: -88, z: -101, ry: Math.PI, people: 2, allowWet: true }, true);
placeLot({ kit: 'xanadu', key: 'xa_ghat', cls: 'harbour', civic: true, x: 88, z: -101, ry: Math.PI, people: 2, allowWet: true }, true);
placeLot({ kit: 'xanadu', key: 'xa_lighthouse', cls: 'harbour', civic: true, x: 290, z: -102, ry: -0.3, people: 3, allowWet: true }, true);
placeLot({ kit: 'xanadu', key: 'xa_harbour_warehouse', cls: 'trade', civic: true, x: 142, z: -92, ry: Math.PI, people: 6 }, true);
placeLot({ kit: 'xanadu', key: 'xa_boatshed', cls: 'harbour', civic: true, x: 186, z: -95, ry: Math.PI, people: 4 }, true);
placeLot({ kit: 'xanadu', key: 'xa_boatshed', cls: 'harbour', civic: true, x: -135, z: -94, ry: Math.PI, people: 4 }, true);
placeLot({ kit: 'xanadu', key: 'xa_fish_racks', cls: 'trade', civic: false, x: -170, z: -95, ry: 0, people: 3 }, true);
placeLot({ kit: 'xanadu', key: 'xa_fish_racks', cls: 'trade', civic: false, x: 222, z: -96, ry: 0, people: 3 }, true);
placeLot({ kit: 'xanadu', key: 'xa_net_loft', cls: 'trade', civic: false, x: 252, z: -95, ry: Math.PI, people: 4 }, true);
placeLot({ kit: 'xanadu', key: 'xa_warehouse', cls: 'trade', civic: true, x: -206, z: -92, ry: Math.PI, people: 5 }, true);

// ----------------------------------------------------------------- 5. Main Market, Baths, Temples & Gardens
placeLot({ kit: 'xanadu', key: 'xa_governor', cls: 'civic', civic: true, x: 52, z: -38, ry: Math.PI, people: 10 });
placeLot({ kit: 'xanadu', key: 'xa_customs_house', cls: 'civic', civic: true, x: -50, z: -38, ry: Math.PI, people: 6 });
placeLot({ kit: 'xanadu', key: 'xa_grand_temple', cls: 'civic', civic: true, x: 122, z: 98, ry: -Math.PI / 2, people: 14 });
placeLot({ kit: 'xanadu', key: 'xa_grand_bath', cls: 'civic', civic: true, x: -118, z: 96, ry: Math.PI / 2, people: 12 });
placeLot({ kit: 'xanadu', key: 'xa_bath', cls: 'civic', civic: true, x: 64, z: 162, ry: Math.PI, people: 8 });
placeLot({ kit: 'xanadu', key: 'xa_garden', cls: 'civic', civic: true, x: -52, z: 42, ry: 0, people: 4 });
placeLot({ kit: 'xanadu', key: 'xa_parterre', cls: 'civic', civic: true, x: 52, z: 42, ry: 0, people: 4 });
placeLot({ kit: 'xanadu', key: 'xa_guild_spicer', cls: 'trade', civic: true, x: -58, z: 108, ry: 0, people: 8 });

// Market Bazaar shops & teahouses
placeLot({ kit: 'xanadu', key: 'xa_shops', cls: 'shop', civic: false, x: -28, z: -4, ry: Math.PI / 2, people: 5 });
placeLot({ kit: 'xanadu', key: 'xa_shops', cls: 'shop', civic: false, x: 28, z: -4, ry: -Math.PI / 2, people: 5 });
placeLot({ kit: 'xanadu', key: 'xa_shop_turk_a', cls: 'shop', civic: false, x: -28, z: 72, ry: Math.PI / 2, people: 5 });
placeLot({ kit: 'xanadu', key: 'xa_shop_turk_b', cls: 'shop', civic: false, x: 28, z: 72, ry: -Math.PI / 2, people: 5 });
placeLot({ kit: 'xanadu', key: 'xa_teahouse', cls: 'shop', civic: false, x: -26, z: 132, ry: Math.PI / 2, people: 5 });
placeLot({ kit: 'xanadu', key: 'xa_teahouse', cls: 'shop', civic: false, x: 26, z: 132, ry: -Math.PI / 2, people: 5 });
placeLot({ kit: 'xanadu', key: 'xa_shops', cls: 'shop', civic: false, x: -102, z: 16, ry: 0, people: 5 });
placeLot({ kit: 'xanadu', key: 'xa_shops', cls: 'shop', civic: false, x: 102, z: 16, ry: 0, people: 5 });

// Craft & Industrial Works
placeLot({ kit: 'xanadu', key: 'xa_granary', cls: 'trade', civic: true, x: -162, z: 18, ry: 0, people: 4 });
placeLot({ kit: 'xanadu', key: 'xa_granary', cls: 'trade', civic: true, x: 158, z: -36, ry: 0, people: 4 });
placeLot({ kit: 'xanadu', key: 'xa_smithy', cls: 'trade', civic: false, x: -195, z: -36, ry: 0, people: 5 });
// (its yard is level under it, bake_erewhon_ground.py YARDS -513.5: not set down on the slope beside it)
placeLot({ kit: 'xanadu', key: 'xa_smithy', cls: 'trade', civic: false, x: 196, z: -36, ry: 0, people: 5, seat: -513.55 });
placeLot({ kit: 'xanadu', key: 'xa_dye_works', cls: 'trade', civic: false, x: 222, z: -4, ry: 0, people: 6 });
placeLot({ kit: 'xanadu', key: 'xa_loom_house', cls: 'trade', civic: false, x: 166, z: 22, ry: Math.PI / 2, people: 6 });
placeLot({ kit: 'xanadu', key: 'xa_reeling_house', cls: 'trade', civic: false, x: 215, z: 62, ry: 0, people: 6 });
placeLot({ kit: 'xanadu', key: 'xa_tea_factory', cls: 'trade', civic: false, x: 256, z: 112, ry: -Math.PI / 2, people: 7 });
placeLot({ kit: 'xanadu', key: 'xa_saffron_house', cls: 'trade', civic: false, x: 196, z: 145, ry: 0, people: 4 });
placeLot({ kit: 'xanadu', key: 'xa_fermentary', cls: 'trade', civic: false, x: -232, z: 32, ry: Math.PI / 2, people: 6 });

// ----------------------------------------------------------------- 6. Great Caravan Halt (-320, 145)
placeLot({ kit: 'xanadu', key: 'xa_caravanserai', cls: 'civic', civic: true, x: -322, z: 102, ry: 0, people: 14 });
placeLot({ kit: 'xanadu', key: 'xa_serai', cls: 'civic', civic: true, x: -242, z: 186, ry: Math.PI, people: 10 });
placeLot({ kit: 'xanadu', key: 'xa_warehouse', cls: 'trade', civic: false, x: -378, z: 184, ry: Math.PI, people: 5 });
placeLot({ kit: 'xanadu', key: 'xa_teahouse', cls: 'shop', civic: false, x: -268, z: 105, ry: Math.PI, people: 5 });

// ----------------------------------------------------------------- 7. Residential Quarters (rich, mid, poor)
const richPool = ['xa_rich_a', 'xa_rich_b', 'xa_rich_c', 'xa_rich_a_badgir', 'xa_andean_rich'];
const midPool = ['xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_house_turk_a', 'xa_house_turk_b', 'xa_andean_mid'];
const poorPool = ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_andean_poor'];

function hash(ix, iz) {
  let h = ((ix * 73856093) ^ (iz * 19349663) ^ 0x5bd1e995) >>> 0;
  h = ((h ^ (h >>> 13)) * 1274126177) >>> 0;
  return ((h ^ (h >>> 16)) & 0xffff) / 65535.0;
}

const dirs = [0, Math.PI * 0.5, Math.PI, -Math.PI * 0.5];
let rIdx = 0;
for (let gz = -48; gz <= 215; gz += 26) {
  for (let gx = -320; gx <= 310; gx += 26) {
    // Exclude Alph ravine around x ~ 195..255
    if (gx > 175 && gx < 245 && gz > 15 && gz < 240) continue;
    // Exclude Citadel ramp corridor around |x|<36, z>155
    if (Math.abs(gx) < 38 && gz > 155) continue;
    const jx = gx + (hash(gx, gz) - 0.5) * 6.0;
    const jz = gz + (hash(gz, gx + 13) - 0.5) * 6.0;
    if (nearStreet(jx, jz, 7.0)) continue;
    const distCenter = Math.hypot(jx * 0.85, (jz - 45) * 1.0);
    let cls, key, ppl;
    const pick = hash(gx + 7, gz + 31);
    if (jz > 115 && Math.abs(jx) < 170) {
      cls = 'rich';
      key = richPool[Math.floor(pick * richPool.length)];
      ppl = 8;
    } else if (distCenter < 185) {
      cls = 'middle';
      key = midPool[Math.floor(pick * midPool.length)];
      ppl = 6;
    } else {
      cls = 'poor';
      key = poorPool[Math.floor(pick * poorPool.length)];
      ppl = 5;
    }
    const ry = dirs[rIdx % 4];
    rIdx += 1;
    placeLot({ kit: 'xanadu', key, cls, civic: false, x: jx, z: jz, ry, people: ppl, pad: 2.5 });
  }
}

// Set down where they belong once everything is placed, so the greedy placement above (and with it every id) stays as it was:
// the isle's landing stair with its foot in the lake (its stair ran at the hill), the garden clear of the east-west avenue and
// along it (its front half stood in the road)
for (const m of [
  { was: [-20, -560], key: 'xa_ghat', x: -20, z: -552, ry: 0 },
  { was: [-52, 42], key: 'xa_garden', x: -50.9, z: 31.3, ry: 0.189 },
]) {
  const l = lots.find((o) => o.key === m.key && o.x === m.was[0] && o.z === m.was[1]);
  Object.assign(l, { x: m.x, z: m.z, y: footY(m.x, m.z, m.ry, l.w, l.d), ry: m.ry });
}

// The ways laid after the lots (the residential placer keeps off the ones above; the indices of those are read by the town)
ways.push(
  // the Grand Avenue again, from the Golden Way's balcony over the Citadel's terrace to the palace plaza
  { cls: 'avenue', w: 14.0, pts: [[0, 249], [0, 315]] },
  // footpaths over the Alph's rill, each to a door or a house beyond it (the town bridges every way that crosses the rill):
  // the caves path to the east quarter's upper houses, the caves path to the tea factory, the boulevard to the gate in the
  // middle of the smithy's fence
  { cls: 'side', w: 3.0, pts: [[234.2, 226], [252, 227.2], [278, 227.2], [292.5, 223.2]] },
  { cls: 'side', w: 3.0, pts: [[171.5, 118.5], [203, 124.8], [229, 112.4], [240, 112]] },
  { cls: 'side', w: 3.0, pts: [[196, -8.3], [196, -25.6]] },
);

// Add garden plots / courtyard monuments outside Citadel/temple
const usedXanadu = new Set();
const usedCitadel = new Set();
let totalPop = 0;
const byKey = {};
for (const l of lots) {
  totalPop += l.people;
  byKey[l.key] = (byKey[l.key] || 0) + 1;
  if (l.kit === 'xanadu-citadel') usedCitadel.add(l.key);
  else usedXanadu.add(l.key);
}

const laid = {
  format: 'krator-laid-town',
  version: 1,
  from: 'settlements/xanadu/tools/lay_erewhon.js',
  frame: "metres east (x) and south (z) of Erehwon's pin px 841.0,1507.9; y metres above sea level",
  ground: 'godot/data/erewhon/ground.json',
  census: {
    buildings: lots.length,
    people: totalPop,
    byKey,
  },
  centre: [0, 45],
  lots,
  ways,
  wall: [],
  gates: [],
  towers: [],
  fields: [],
  extras: [
    { id: 'er.halt', kind: 'caravan-halt', x: -320, z: 145 },
    { id: 'er.bay.islet', kind: 'pleasure-islet', x: -20, z: -613 },
    { id: 'er.caves', kind: 'caves-of-ice', x: 290, z: 332 },
  ],
};

fs.writeFileSync(path.join(ER_DIR, 'erewhon-laid.json'), JSON.stringify(laid), 'utf8');
console.log(`Laid Erehwon: ${lots.length} lots, pop=${totalPop}, xanadu_keys=${usedXanadu.size}, citadel_keys=${usedCitadel.size}`);
console.log('xanadu keys:', [...usedXanadu].sort().join(','));
console.log('citadel keys:', [...usedCitadel].sort().join(','));
