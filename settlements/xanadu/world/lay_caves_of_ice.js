#!/usr/bin/env node
/* node settlements/xanadu/world/lay_caves_of_ice.js
   [G data] SELF-CONTAINED RELOCATABLE CAVES OF ICE SANCTUARY UNIT (`er.caves`).
   Everything in `godot/data/caves-of-ice/site-laid.json` is authored in a local north-aligned
   sanctuary frame `(0, 0)` on `godot/data/caves-of-ice/site-ground.{json,bin}`:
     - `(0, +22)` facing `-Z` (`ry = Math.PI`): `xa_ice_cave` (`xanadu-garden.glb`), mouth opening downhill
       onto the cold meltwater pool and paved sanctuary forecourt;
     - Flanking contemplative pavilions & shrines (`xa_lhakhang`, `xa_stupa`, `xa_kiosk`, `xa_wayside_shrine`,
       `xa_planters` chabutra & `xa_screen_wall` lamp-niche sanctuary screen);
     - Self-contained animated hero station & delve setpiece sockets (`dlv_ancient_cell_door_socket_rig`,
       `dlv_expedition_camp_map_brazier_rig`, `Ruin_AncientDoorPoweredCyan`, `Longsong_QuietVaultStele`,
       `Pilgrim_XanaduCircuitChortenPillar`).
   To move the Caves of Ice to ANY new pin in the Xanadu Sphere open world later, change only
   `pin_sphere` in `godot/data/caves-of-ice/site-laid.json` (or pass a pin override to `XaCavesOfIceMount`)! */
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..', '..');
const OUT_DIR = path.join(ROOT, 'godot', 'data', 'caves-of-ice');
const G = JSON.parse(fs.readFileSync(path.join(OUT_DIR, 'site-ground.json'), 'utf8'));
const GB = fs.readFileSync(path.join(OUT_DIR, 'site-ground.bin'));

function gAt(ix, iz) {
  const cx = Math.max(0, Math.min(G.nx - 1, ix));
  const cz = Math.max(0, Math.min(G.nz - 1, iz));
  const q = GB.readInt16LE((cz * G.nx + cx) * 2);
  return q === -32768 ? 0 : q * 0.1;
}

function H(x, z) {
  const fx = (x - G.x0) / G.step;
  const fz = (z - G.z0) / G.step;
  const ix = Math.floor(fx), iz = Math.floor(fz);
  if (ix < 0 || iz < 0 || ix >= G.nx - 1 || iz >= G.nz - 1) return gAt(ix, iz);
  const tx = fx - ix, tz = fz - iz;
  return (gAt(ix, iz) * (1 - tx) + gAt(ix + 1, iz) * tx) * (1 - tz) +
         (gAt(ix, iz + 1) * (1 - tx) + gAt(ix + 1, iz + 1) * tx) * tz;
}

const r3 = v => Math.round(v * 1000) / 1000;

function lotRange(x, z, ry, w, d) {
  const c = Math.cos(ry), s = Math.sin(ry), hw = w * 0.5, hd = d * 0.5;
  const pts = [
    [x, z],
    [x - hw * c - hd * s, z + hw * s - hd * c],
    [x + hw * c - hd * s, z - hw * s - hd * c],
    [x + hw * c + hd * s, z - hw * s + hd * c],
    [x - hw * c + hd * s, z + hw * s + hd * c],
  ];
  let lo = 1e9, hi = -1e9;
  for (const [qx, qz] of pts) {
    const h = H(qx, qz);
    if (h < lo) lo = h;
    if (h > hi) hi = h;
  }
  return { lo, hi };
}

const lots = [];
function addLot(id, kit, key, v, x, z, ry, w, d, h, kind, extra) {
  const gr = lotRange(x, z, ry, w, d);
  const y = r3(key === 'xa_ice_cave' ? H(x, z - 8) + 0.05 : gr.hi + 0.06);
  lots.push(Object.assign({
    id, kit, key, v,
    x: r3(x), z: r3(z), ry: r3(ry),
    y,
    w, d, h, kind
  }, extra || {}));
}

// 1. The Caves of Ice Cavern (local +z mouth turned to face -Z downhill onto the Sanctuary Forecourt)
addLot('ice:cave:0', 'xanadu-garden', 'xa_ice_cave', 0, 0.0, 24.0, Math.PI, 30, 32, 12, 'landmark');

// 2. Sanctuary Keeper's Chapel (xa_lhakhang), Meltwater Kiosk, Votive Stupa & Lamp-Niche Screen Walls
addLot('ice:chapel:0', 'xanadu-garden', 'xa_lhakhang', 0, -24.0, 2.0, Math.PI * 0.5, 16, 14, 10, 'sacred');
addLot('ice:kiosk:0', 'xanadu-garden', 'xa_kiosk', 1, 22.0, 2.0, -Math.PI * 0.5, 8, 8, 6, 'garden', { garden: true });
addLot('ice:stupa:0', 'xanadu-garden', 'xa_stupa', 0, 20.0, -14.0, 0.0, 8, 8, 9, 'sacred');
addLot('ice:chabutra:0', 'xanadu-garden', 'xa_planters', 2, -20.0, -14.0, 0.0, 8, 8, 8, 'garden', { garden: true });
addLot('ice:gate:0', 'xanadu-garden', 'xa_garden_gate', 2, 0.0, -26.0, Math.PI, 8, 4, 9, 'civic', { garden: true });
addLot('ice:screen:w', 'xanadu-garden', 'xa_screen_wall', 1, -8.5, -26.0, Math.PI, 9, 2, 3, 'garden', { garden: true });
addLot('ice:screen:e', 'xanadu-garden', 'xa_screen_wall', 1, 8.5, -26.0, Math.PI, 9, 2, 3, 'garden', { garden: true });
addLot('ice:shrine:0', 'xanadu', 'xa_wayside_shrine', 0, -9.5, -42.0, Math.PI * 0.35, 6, 6, 4, 'sacred');

// 3. Approach walk & forecourt flagstone path (all clear of lot footprints)
const ways = [
  {
    cls: 'avenue',
    w: 5.0,
    tag: 'Caves of Ice Sanctuary Approach',
    pts: [
      [0.0, -115.0],
      [0.0, -75.0],
      [0.0, -45.0],
      [0.0, -28.0],
      [0.0, -24.0],
      [0.0, 4.0]
    ]
  },
  {
    cls: 'lane',
    w: 3.5,
    tag: 'Sanctuary Forecourt Walk',
    pts: [
      [-13.0, 2.0],
      [0.0, 2.0],
      [14.0, 2.0]
    ]
  }
];

// 4. Embedded Hero Stations & Setpieces (all relative to (0, 0) so they move with the pin!)
const stations = [
  {
    id: 'dlv_ancient_cell_door_socket_rig',
    name: 'CryoVaultSocket',
    x: -3.2, z: 27.5, ry: Math.PI, half: 1.2, y_off: 0.08
  },
  {
    id: 'dlv_expedition_camp_map_brazier_rig',
    name: 'IceExpeditionBrazier',
    x: 11.5, z: -6.5, ry: -Math.PI * 0.35, half: 1.3, y_off: 0.0
  }
];

const setpieces = [
  {
    glb: 'res://data/props/world/ruins_delve_setpieces_kit.glb',
    root: 'Ruin_AncientDoorPoweredCyan',
    name: 'CryoVaultBulkhead',
    x: 0.0, z: 31.2, ry: Math.PI, box: [4.2, 3.8, 1.2], y_off: 0.05
  },
  {
    glb: 'res://data/xanadu/xanadu_oidong_trailside_kit.glb',
    root: 'Longsong_QuietVaultStele',
    name: 'IceCaveQuietVaultStele',
    x: -7.5, z: 7.5, ry: Math.PI * 0.15, box: [1.4, 2.6, 1.4], y_off: 0.0
  },
  {
    glb: 'res://data/props/world/pilgrimage_diplomacy_trailside_kit.glb',
    root: 'Pilgrim_XanaduCircuitChortenPillar',
    name: 'SanctuaryThresholdChorten',
    x: 8.5, z: -34.0, ry: -Math.PI * 0.25, box: [2.2, 4.2, 2.2], y_off: 0.0
  }
];

const lamps = [
  [-5.5, -24.0], [5.5, -24.0],
  [-6.5, -6.0],  [6.5, -6.0],
  [-6.0, 8.0],   [6.0, 8.0]
];

const out = {
  format: 'krator-relocatable-site-laid',
  version: 1,
  id: 'er.caves',
  name: 'The Caves of Ice',
  relocatable: true,
  frame: {
    pin_sphere: G.default_pin_sphere,
    auto_orient_uphill: true,
    rot_rad: 0.0,
    note: 'Change pin_sphere to drop the entire Caves of Ice sanctuary + local ground cut + stations at any new mountain coordinate.'
  },
  lots,
  ways,
  stations,
  setpieces,
  lamps,
  meltwater_rill: [[0.0, 20.0], [0.0, 7.0], [5.8, 4.5], [6.4, -10.0], [6.4, -42.0], [5.5, -90.0]]
};

const outPath = path.join(OUT_DIR, 'site-laid.json');
fs.writeFileSync(outPath, JSON.stringify(out, null, 2) + '\n', 'utf8');
console.log(`Wrote self-contained Caves of Ice layout: ${lots.length} lots, ${stations.length} stations, ${setpieces.length} setpieces -> ${outPath}`);
