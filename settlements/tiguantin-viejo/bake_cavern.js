#!/usr/bin/env node
// Station 7 KCAVERN geometry + works baker (mirrors biomes/ehighlands/stations/tiguantin/89zt-host-tiguantin.js).
// Writes godot/data/tiguantin-viejo/cavern.json + cavern.bin.
// Pass --check to verify the baked files are up-to-date.
'use strict';

const fs = require('fs');
const path = require('path');
const vm = require('vm');
const { ROOT, META, ground } = require('./tv-load.js');

vm.runInThisContext(fs.readFileSync(path.join(ROOT, 'core/terrain/39-core-cavern.js'), 'utf8'), {
  filename: 'core/terrain/39-core-cavern.js',
});

const check = process.argv.includes('--check');
const outDir = path.join(ROOT, 'godot/data/tiguantin-viejo');
const jsonPath = path.join(outDir, 'cavern.json');
const binPath = path.join(outDir, 'cavern.bin');

const tig = META.tiguantin;
if (!tig || !tig.skylight || !tig.vault || !tig.tube) {
  console.error('ground.json missing tiguantin station 7 metadata');
  process.exit(1);
}

const TAU = Math.PI * 2;
const W = 61138;
const U = (a, b, c, tag) => KRAND.unit(KRAND.hash(W, a, b, c, tag));
const sm = (e0, e1, x) => {
  const t = Math.max(0, Math.min(1, (x - e0) / ((e1 - e0) || 1e-9)));
  return t * t * (3 - 2 * t);
};

// Replicate station 7's landform frame parameters for cisterns & cloud terraces
const T = {
  ramp0: 2480, rampK: 0.055, vd: 34, wv: 100, G: 78, bench: 8, cw: 13, riser: 3.0, nTer: 4,
  shift: Number(tig.datum_shift_m || 0),
  WIN: { s0: -380, s1: 420, t0: -330, t1: 260 },
};
T.ramp = s => T.ramp0 + T.rampK * s + T.shift;
T.C = s => T.ramp(s) - T.vd * Math.exp(-((T.G - T.bench) ** 2) / (T.wv * T.wv));
T.TS = s => 24 * Math.sin(s * 0.0016 + 0.6) + 8 * Math.sin(s * 0.0041 + 1.1);
T.dvAt = (s, h) => {
  const k = (T.ramp(s) - h) / T.vd;
  return k >= 1 ? 0 : k <= 1e-6 ? 1e9 : T.wv * Math.sqrt(-Math.log(k));
};

const D = tig.tube.dir;
const V = { id: tig.vault.id, x: tig.vault.x, z: tig.vault.z, floor: tig.vault.floor_y, rx: tig.vault.rx, rz: tig.vault.rz, h: tig.vault.h };
const SKY = tig.skylight;
const gS = ground(SKY.x, SKY.z);

// ---------------------------------------------------------------- KCAVERN build (89zt lines 106-117)
const C = KCAVERN.create({
  ground,
  cell: 1.5,
  chunk: 24,
  seed: KRAND.hash(W, 92, 1, 0xCA7E),
  minRock: 0.8,
});

const tubeAt = u => {
  const x = V.x + D[0] * u;
  const z = V.z + D[1] * u;
  return [x, T.ramp(x) + 3.5, z];
};

{
  const pts = [];
  for (let u = tig.tube.from; u < tig.tube.to; u += 30) pts.push(tubeAt(u));
  pts.push(tubeAt(tig.tube.to));
  for (let i = 1; i < pts.length; i++) {
    C.tube({
      id: tig.tube.id + '#' + i,
      owner: 'tiguantin',
      pts: [pts[i - 1], pts[i]],
      w: tig.tube.w,
      h: tig.tube.h,
      spring: 0.45,
      ledge: { v: 4, d: 1.2 },
      blend: 4,
      rock: 'basalt',
      finish: 'raw',
    });
  }
}

C.hall({
  id: V.id,
  owner: 'tiguantin',
  c: [V.x, V.floor, V.z],
  rx: V.rx,
  rz: V.rz,
  h: V.h,
  belly: 0.22,
  blend: 6,
});

C.shaft({
  id: SKY.id,
  owner: 'tiguantin',
  c: [SKY.x, SKY.z],
  y0: V.floor + 10,
  y1: gS + 8,
  r0: SKY.r + 1.5,
  r1: SKY.r,
});

C.opening({
  id: SKY.id + ':well',
  c: [SKY.x, SKY.z],
  r: SKY.r,
  rim: SKY.rim,
  kind: 'well',
});

const CONE = [];
for (let k = 0; k < 4; k++) {
  const r = 13 - k * 3.1;
  const top = V.floor + 1.4 + k * 1.6;
  const poly = [];
  for (let a = 0; a < 10; a++) {
    const q = (a / 10) * TAU + k * 0.3;
    const rr = r * (0.85 + 0.3 * U(k, a, 1, 0xB1));
    poly.push([SKY.x + Math.cos(q) * rr, SKY.z + Math.sin(q) * rr]);
  }
  CONE.push({ r, top });
  C.monolith({
    id: 'breakdown-' + k,
    owner: 'tiguantin',
    poly,
    y0: V.floor - 2,
    y1: top,
    taper: 0.15,
    cap: 1.2,
    block: false,
  });
}

C.build();
const meshes = C.meshAll();
const cavernHash = KCAVERN.hash(meshes);
const ex = C.export();

const floorAt = (x, z, y0) => {
  for (let y = y0 + 6; y > y0 - 10; y -= 0.25) {
    if (C.sdf(x, y, z) <= 0) return y + 0.25;
  }
  return null;
};

// ---------------------------------------------------------------- Station 7 works: winches, lamps, cells, racks, cisterns
const round3 = v => Math.round(v * 1000) / 1000;
const LAMPS = [];

const WIN = [];
{
  const a0 = Math.atan2(V.z - SKY.z, V.x - SKY.x) + Math.PI;
  const coneTop = V.floor + 1.4 + CONE.length * 1.6 - 1;
  for (let k = 0; k < 3; k++) {
    const a = a0 + (k * TAU) / 3 + (U(k, 0, 2, 0xA1) - 0.5) * 0.4;
    const c = Math.cos(a), s = Math.sin(a);
    const foot = [SKY.x + c * (SKY.r + 3.2), SKY.z + s * (SKY.r + 3.2)];
    const apex = [SKY.x + c * (SKY.r - 1.6), SKY.z + s * (SKY.r - 1.6)];
    const gy = ground(foot[0], foot[1]);
    const fa = floorAt(apex[0], apex[1], V.floor + 4);
    const ropeTo = Math.max(coneTop, fa == null ? V.floor : fa);
    const w = {
      a: round3(a), c: round3(c), s: round3(s),
      foot: [round3(foot[0]), round3(foot[1])],
      apex: [round3(apex[0]), round3(apex[1])],
      gy: round3(gy), top: round3(gy + 6.8), ropeTo: round3(ropeTo),
    };
    WIN.push(w);
    for (let y = w.top - 4; y > w.ropeTo + 2; y -= 7) {
      LAMPS.push([round3(apex[0]), round3(y), round3(apex[1]), 'rope']);
    }
  }
}

const CELLS = [];
const CELL_STONES = [];
const CH = 0.5;
for (let k = 0; k < 6; k++) {
  const cx = V.x - 42 + k * 15;
  const row = k % 2 ? 1 : -1;
  const cz = V.z + row * 13;
  if (Math.hypot(cx - SKY.x, cz - SKY.z) < 20) continue;
  const y = floorAt(cx, cz, V.floor);
  if (y == null) continue;
  const cell = { x: round3(cx), z: round3(cz), y: round3(y), w: 7, d: 5.5, door: row };
  CELLS.push(cell);
  LAMPS.push([round3(cx), round3(y + 2.2), round3(cz), 'cell']);
  const hw = cell.w / 2, hd = cell.d / 2;
  const sides = [[-hw, -hd, hw, -hd], [hw, -hd, hw, hd], [hw, hd, -hw, hd], [-hw, hd, -hw, -hd]];
  for (let wi = 0; wi < 4; wi++) {
    const L = sides[wi];
    const len = Math.hypot(L[2] - L[0], L[3] - L[1]);
    const nB = Math.max(2, Math.round(len / 0.9));
    const ax = (L[2] - L[0]) / len, az = (L[3] - L[1]) / len;
    const hRun = 0.5 + 2 * U(k, wi, 0, 0xE1);
    for (let b = 0; b < nB; b++) {
      const f = (b + 0.5) / nB;
      const doorWall = (row < 0 && wi === 2) || (row > 0 && wi === 0);
      if (doorWall && Math.abs(f - 0.5) < 0.18) continue;
      const sx = cx + L[0] + (L[2] - L[0]) * f;
      const sz = cz + L[1] + (L[3] - L[1]) * f;
      const g = floorAt(sx, sz, y);
      if (g == null) continue;
      const nC = Math.max(1, Math.round((hRun * (0.6 + 0.8 * U(k, wi, b, 0xE2))) / CH));
      for (let i = 0; i < nC; i++) {
        CELL_STONES.push([
          round3(sx), round3(g - 0.25 + (i + 0.5) * CH), round3(sz),
          round3(len / nB + 0.02), CH, 0.6, round3(Math.atan2(-az, ax)),
        ]);
      }
    }
  }
}

const RACKS = [];
for (let k = 0; k < 8; k++) {
  const rx = V.x - 40 + k * 11;
  const rz = V.z + (k % 2 ? 27 : -27);
  const y = floorAt(rx, rz, V.floor);
  if (y == null || Math.hypot(rx - SKY.x, rz - SKY.z) < 18) continue;
  const side = k % 2 ? 1 : -1;
  RACKS.push({ x: round3(rx), z: round3(rz), y: round3(y), side });
  LAMPS.push([round3(rx), round3(y + 2.6), round3(rz - side * 1.6), 'rack']);
}

const topLamps = LAMPS
  .slice()
  .sort((a, b) => (a[3] === 'rope' ? 1 : 0) - (b[3] === 'rope' ? 1 : 0))
  .slice(0, 12)
  .map(p => [p[0], p[1], p[2]]);

// Organic warp / inverse from bake_station7_ground.py so station 7's surface cisterns & terraces track Viejo's warped north flank
const warpDelta = (x, z) => {
  const wx = 18.0 * Math.sin(z * 0.0053 + 0.7) + 8.0 * Math.sin(z * 0.0131 - 1.2) + 4.0 * Math.cos(x * 0.0097 + z * 0.0113);
  const wz = 14.0 * Math.sin(x * 0.0049 - 0.4) + 6.0 * Math.cos(x * 0.0127 + 0.9) + 3.5 * Math.sin(x * 0.0103 - z * 0.0089);
  const dk = Math.hypot(x - SKY.x, z - SKY.z);
  const k = dk < 30 ? 0 : (dk > 90 ? 1 : (dk - 30) / 60);
  return [wx * k, wz * k];
};
const unwarp = (qx, qz) => {
  let x = qx, z = qz;
  for (let it = 0; it < 3; it++) {
    const d = warpDelta(x, z);
    x = qx - d[0];
    z = qz - d[1];
  }
  return [x, z];
};

// 4 contact-spring cisterns & kerb stones on the north flank (unwarped onto Viejo's terrain)
const CISTERNS = [];
const KERBS = [];
for (let q = 0; q < 4; q++) {
  const s = -260 + q * 170 + 40 * (U(q, 0, 0, 0xD1) - 0.5);
  const lvl = q % 2 ? 1 : 0;
  const h = T.C(s) - lvl * T.riser;
  const dv = lvl ? T.dvAt(s, h + 0.4 * T.riser) : T.G - T.bench * 0.45;
  const t = T.TS(s) - dv;
  const [nx, nz] = unwarp(s, t);
  const [nx1, nz1] = unwarp(s + 1.0, T.TS(s + 1.0) - dv);
  const ang = Math.atan2(nz1 - nz, nx1 - nx);
  const yg = ground(nx, nz);
  const w = 4.2, d = 2.4;
  CISTERNS.push({ x: round3(nx), z: round3(nz), y: round3(yg), a: round3(ang), w, d, level: round3(yg + 0.32) });
  const ca = Math.cos(ang), sa = Math.sin(ang);
  const P = (u, v) => [nx + ca * u - sa * v, nz + sa * u + ca * v];
  for (let u = -w / 2; u < w / 2; u += 0.8) {
    for (const sd of [-1, 1]) {
      const p = P(u + 0.4, sd * (d / 2 + 0.2));
      KERBS.push([round3(p[0]), round3(ground(p[0], p[1]) + 0.16), round3(p[1]), 0.8, 0.62, 0.4, round3(-ang)]);
    }
  }
  for (let v = -d / 2; v < d / 2; v += 0.8) {
    for (const sd of [-1, 1]) {
      const p = P(sd * (w / 2 + 0.2), v + 0.4);
      KERBS.push([round3(p[0]), round3(ground(p[0], p[1]) + 0.16), round3(p[1]), 0.4, 0.62, 0.8, round3(-ang)]);
    }
  }
}

// Ancient carbonate-shelf cloud-terrace walls (k=1..4) along the north flank, unwarped onto Viejo's terrain
const TERRACE_BLOCKS = [];
const terWin = (s, tm) => sm(T.WIN.s0, T.WIN.s0 + 60, s) * sm(T.WIN.s1, T.WIN.s1 - 60, s) * sm(T.WIN.t0, T.WIN.t0 + 60, tm) * sm(T.WIN.t1, T.WIN.t1 - 60, tm);
const terK = (s, tm) => {
  const dvv = tm - T.TS(s);
  return dvv < 0 ? terWin(s, tm) * sm(-16, -28, dvv) : 0;
};
for (let k = 1; k <= T.nTer; k++) {
  const ds = 2.4;
  for (let s = T.WIN.s0 + 70; s < T.WIN.s1 - 70; s += ds) {
    const hl = T.C(s) - k * T.riser;
    const hu = hl + T.riser;
    const dF = T.dvAt(s, hl + 0.78 * T.riser) - 0.5;
    const dB = T.dvAt(s, hu) + 0.7;
    if (!(dF > 28 && dB < T.G)) continue;
    const tF = T.TS(s) - dF, tB = T.TS(s) - dB, tm = (tF + tB) * 0.5;
    if (terK(s, tm) < 0.97) continue;
    const P0 = unwarp(s - ds * 0.5, T.TS(s - ds * 0.5) - (dF + dB) * 0.5);
    const P1 = unwarp(s + ds * 0.5, T.TS(s + ds * 0.5) - (dF + dB) * 0.5);
    const c = unwarp(s, tm);
    const ax = P1[0] - P0[0], az = P1[1] - P0[1];
    const len = Math.hypot(ax, az);
    const yaw = Math.atan2(-az, ax);
    const dep = Math.max(0.55, dB - dF);
    const n = KRAND.vnoise(s * 0.018 + k * 7.1, k * 3.3, 0, 6620 + k);
    if (n < 0.33) continue;
    const fa = unwarp(s - ds * 0.5, tF), fb = unwarp(s + ds * 0.5, tF);
    const yb = Math.min(ground(fa[0], fa[1]), ground(fb[0], fb[1])) - 0.25;
    const hTop = Math.max(yb + 0.6, ground(c[0], c[1]) + (n < 0.45 ? 0.5 : 1.2));
    TERRACE_BLOCKS.push([
      round3(c[0]), round3((yb + hTop) * 0.5), round3(c[1]),
      round3(len + 0.04), round3(hTop - yb), round3(dep),
      round3(yaw + (U(0, k, Math.round(s * 10), 0xC1) - 0.5) * 0.03),
    ]);
  }
}

// ---------------------------------------------------------------- Pack binary chunks (oriented for Godot Vulkan front face)
let byteCursor = 0;
const binParts = [];
const chunkHeaders = [];
let totalTris = 0;
let totalVerts = 0;
let flippedTris = 0;

for (const ch of meshes) {
  const nv = ch.pos.length / 3;
  const ni = ch.idx.length;
  if (nv === 0 || ni === 0) continue;

  const pos = new Float32Array(ch.pos);
  const nrm = new Float32Array(ch.nrm);
  const col = new Float32Array(nv * 4);
  for (let i = 0; i < nv; i++) {
    col[i * 4 + 0] = ch.occ[i];
    col[i * 4 + 1] = ch.ground[i];
    col[i * 4 + 2] = ch.hue[i];
    col[i * 4 + 3] = ch.mat[i] / 8.0;
  }
  const w = new Float32Array(ch.w);

  const idx = new Int32Array(ni);
  for (let t = 0; t < ni; t += 3) {
    const a = ch.idx[t];
    let b = ch.idx[t + 1];
    let c = ch.idx[t + 2];
    const abx = pos[b * 3] - pos[a * 3], aby = pos[b * 3 + 1] - pos[a * 3 + 1], abz = pos[b * 3 + 2] - pos[a * 3 + 2];
    const acx = pos[c * 3] - pos[a * 3], acy = pos[c * 3 + 1] - pos[a * 3 + 1], acz = pos[c * 3 + 2] - pos[a * 3 + 2];
    const cx = aby * acz - abz * acy;
    const cy = abz * acx - abx * acz;
    const cz = abx * acy - aby * acx;
    const nsumx = nrm[a * 3] + nrm[b * 3] + nrm[c * 3];
    const nsumy = nrm[a * 3 + 1] + nrm[b * 3 + 1] + nrm[c * 3 + 1];
    const nsumz = nrm[a * 3 + 2] + nrm[b * 3 + 2] + nrm[c * 3 + 2];
    if (cx * nsumx + cy * nsumy + cz * nsumz > 0) {
      const tmp = b;
      b = c;
      c = tmp;
      flippedTris++;
    }
    idx[t] = a;
    idx[t + 1] = b;
    idx[t + 2] = c;
  }

  const posBuf = Buffer.from(pos.buffer);
  const nrmBuf = Buffer.from(nrm.buffer);
  const colBuf = Buffer.from(col.buffer);
  const wBuf = Buffer.from(w.buffer);
  const idxBuf = Buffer.from(idx.buffer);

  chunkHeaders.push({
    key: ch.key,
    origin: ch.origin.map(round3),
    nv,
    ni,
    byte_offset: byteCursor,
  });

  binParts.push(posBuf, nrmBuf, colBuf, wBuf, idxBuf);
  byteCursor += posBuf.length + nrmBuf.length + colBuf.length + wBuf.length + idxBuf.length;
  totalTris += ni / 3;
  totalVerts += nv;
}

const binBuf = Buffer.concat(binParts);
const jsonObj = {
  format: 'krator-cavern-baked',
  version: 1,
  hash: cavernHash,
  bin_file: 'cavern.bin',
  cell: ex.cell,
  chunk: ex.chunk,
  seed: ex.seed,
  stats: {
    chunks: chunkHeaders.length,
    verts: totalVerts,
    tris: totalTris,
    flipped_tris: flippedTris,
    bytes: binBuf.length,
  },
  export: ex,
  chunks: chunkHeaders,
  works: {
    skylight: { id: SKY.id, x: SKY.x, z: SKY.z, y: round3(gS), r: SKY.r, rim: SKY.rim },
    vault: { id: V.id, x: V.x, z: V.z, floor_y: round3(V.floor), rx: V.rx, rz: V.rz, h: V.h },
    cone_top: round3(V.floor + 1.4 + CONE.length * 1.6),
    winches: WIN,
    cells: CELLS,
    cell_stones: CELL_STONES,
    racks: RACKS,
    lamps: LAMPS,
    top_lamps: topLamps,
    cisterns: CISTERNS,
    kerbs: KERBS,
    terrace_blocks: TERRACE_BLOCKS,
  },
};
const jsonText = JSON.stringify(jsonObj, null, 2) + '\n';

if (check) {
  let ok = true;
  if (!fs.existsSync(jsonPath) || fs.readFileSync(jsonPath, 'utf8') !== jsonText) {
    console.error('STALE: ' + path.relative(ROOT, jsonPath));
    ok = false;
  }
  if (!fs.existsSync(binPath) || Buffer.compare(fs.readFileSync(binPath), binBuf) !== 0) {
    console.error('STALE: ' + path.relative(ROOT, binPath));
    ok = false;
  }
  if (!ok) process.exit(1);
  console.log('fresh: godot/data/tiguantin-viejo/cavern.{json,bin} (' + chunkHeaders.length + ' chunks, ' + totalTris + ' tris, hash ' + cavernHash + ')');
  process.exit(0);
}

fs.mkdirSync(outDir, { recursive: true });
fs.writeFileSync(jsonPath, jsonText, 'utf8');
fs.writeFileSync(binPath, binBuf);
console.log(
  'wrote godot/data/tiguantin-viejo/cavern.{json,bin}: '
  + chunkHeaders.length + ' chunks, '
  + totalTris + ' tris (' + flippedTris + ' wound for Godot), '
  + (binBuf.length / 1024).toFixed(1) + ' KB bin, '
  + WIN.length + ' winches, ' + CELLS.length + ' cells (' + CELL_STONES.length + ' stones), '
  + RACKS.length + ' racks, ' + CISTERNS.length + ' cisterns, hash=' + cavernHash
);
