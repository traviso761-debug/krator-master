/* ================================================================= BLAKHED — WORLD, KGROUND, WATER, TRI-KIT HOLLOW BUILD & HAZARDS
   [draw] Standalone core/engine world builder for Blakhed:
     1. KratorSky + ATMOS (3,653 m bench, Autumn Fair morning day 262, 09:36);
     2. Four scale-model terrain extents (`town` 10 m, `stair` 12 m, `country` 50 m, `far` 500 m) dressed with KGROUND's
        8-layer DataTexture2DArray (`bkTurf`, `bkPeat`, `bkTilled`, `bkDirt`, `bkYard`, `bkShingle`, `bkRuts`, `bkFlag`) and KDRAWN;
     3. Blak Riba river, Icegarth leat, and 6 winter ice ponds on `core/water` (`WATER.drawFlow`, `WATER.still`);
     4. Tri-kit settlement & hollow interiors inside `WORLD`:
          - Fellgang + `FGMOD` (`place: 'blakhed'`) via `TG.fg.draw` + `svfDryBegin`/`svfDryFlush` + `KDOOR` + `KWALK`
          - Revamped Dalab Mission (20 buildings + `DMOD`) + Stairhead Toll Post (6 buildings + `DMOD`) via `BK_VERN` (`ixOn = true`)
          - Golden Tears Compound (19 buildings + `XMOD`) via `BK_VERN` (`ixOn = true`)
     5. `KHAZ` hazards (`drown` along Blak Riba & ice ponds, `fall` along gorge switchback stair) registered on `SVTAGS`;
     6. `BK_FLORA` (`biomes/riftrim` veiled rim `w`) and `BK_LIFE` (live `BK_SIM` citizens & sledges). */

if (typeof groundM !== 'undefined' && groundM && groundM.parent) {
  groundM.parent.remove(groundM);
}

camera.near = 0.5;
camera.far = 90000;
camera.updateProjectionMatrix();
SKY.hour = 9.6;
SKY.day = 262;
SKY.dens = 1.0;
scene.fog.density = 0.000016;
KratorSky.attach(skyScene, 7000);

function bkSkyTick() {
  KratorSky.update(camera.position, SKY.hour, SKY.day, SKY.dens);
  const L = KratorSky.lighting();
  LIGHTDIR.copy(L.sunDir.y > 0.02 ? L.sunDir : new THREE.Vector3(0.3, 0.6, -0.4).normalize());
  sun.intensity = L.sunDir.y > 0.02 ? L.sunIntensity * 1.05 : 0.06;
  sun.color.copy(L.sunColor);
  hemi.intensity = 0.26 + L.ambient * 0.72;
  scene.fog.color.copy(L.fog);
  scene.fog.density = 0.000016;
  renderer.setClearColor(L.fog);
}
FRAME_HOOKS.push(() => bkSkyTick());
bkSkyTick();

/* ---- 1. KGROUND 8-layer DataTexture2DArray Terrain & KDRAWN ---- */
const BK_T0 = performance.now();
const BK_EXT = {
  town: { x0: -3000, x1: 3000, z0: -3000, z1: 3000, cell: 10 },
  stair: { x0: 14000, x1: 20000, z0: -20000, z1: -12000, cell: 12 },
  country: { x0: -14000, x1: 22000, z0: -22000, z1: 6000, cell: 50 }
};

function bkPainter(E) {
  const W = E.x1 - E.x0, H = E.z1 - E.z0, PX = 4096 / Math.max(W, H);
  const gx = x => (x - E.x0) * PX, gz = z => (z - E.z0) * PX;
  const mk = () => { const c = document.createElement('canvas'); c.width = Math.ceil(W * PX); c.height = Math.ceil(H * PX); return c; };
  const P = { E, W, H, PX, gx, gz, cv: mk(), ma: mk(), mb: mk(), mc: mk() };
  P.g = P.cv.getContext('2d'); P.a = P.ma.getContext('2d'); P.b = P.mb.getContext('2d'); P.c = P.mc.getContext('2d');
  for (const c of [P.a, P.b, P.c]) { c.fillStyle = '#000'; c.fillRect(0, 0, P.ma.width, P.ma.height); c.globalCompositeOperation = 'lighter'; }
  for (const c of [P.g, P.a, P.b, P.c]) { c.lineCap = 'round'; c.lineJoin = 'round'; }
  P.g.fillStyle = '#626750'; P.g.fillRect(0, 0, P.cv.width, P.cv.height);
  P.poly = (c, Q) => { c.beginPath(); Q.forEach((p, i) => i ? c.lineTo(gx(p[0]), gz(p[1])) : c.moveTo(gx(p[0]), gz(p[1]))); c.closePath(); c.fill(); };
  P.line = (c, Q, w) => { c.lineWidth = Math.max(1, w * PX); c.beginPath(); Q.forEach((p, i) => i ? c.lineTo(gx(p[0]), gz(p[1])) : c.moveTo(gx(p[0]), gz(p[1]))); c.stroke(); };
  P.disc = (c, x, z, r) => { c.beginPath(); c.arc(gx(x), gz(z), Math.max(0.5, r * PX), 0, Math.PI * 2); c.fill(); };
  P.box = (c, x, z, w, d, ry) => {
    const cs = Math.cos(bkD(ry, 0)), sn = Math.sin(bkD(ry, 0));
    const Q = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [x + a * w / 2 * cs + b * d / 2 * sn, z - a * w / 2 * sn + b * d / 2 * cs]);
    P.poly(c, Q);
  };
  P.inE = (x, z, m) => x > E.x0 - m && x < E.x1 + m && z > E.z0 - m && z < E.z1 + m;
  return P;
}

const BK_COL = {
  turf: '#626750', dirt: '#6e6555', flag: '#726d66', till: '#665848', crop: '#847e56',
  fallow: '#74735e', meadow: '#6e7856', peat: '#48433a', yard: '#6c6150', ruts: '#686052', shingle: '#7e7970'
};

function bkPaint(P) {
  const G = BK_GROUND, T = BK_TOWN, E = P.E;
  {
    const st = E.x1 - E.x0 > 20000 ? 200 : 60;
    for (let x = E.x0; x < E.x1; x += st) {
      for (let z = E.z0; z < E.z1; z += st) {
        const h = terrainH(x, z), r = (terrainH(x + st, z) + terrainH(x - st, z) + terrainH(x, z + st) + terrainH(x, z - st)) / 4;
        if (r - h > 0.6 && (bkHash('peat:' + x + ':' + z) % 3)) {
          P.b.fillStyle = 'rgb(160,0,0)'; P.g.fillStyle = BK_COL.peat;
          const R = st * (0.5 + (r - h) * 0.15);
          for (const c of [P.g, P.b]) P.disc(c, x, z, Math.min(st * 0.9, R));
        }
      }
    }
  }
  for (const f of BK_FIELDS) {
    if (!P.inE(f.c[0], f.c[1], 80)) continue;
    const v = (bkHash(f.id) % 15) - 7;
    P.g.fillStyle = f.kind === 'crop' ? 'rgb(' + (132 + v) + ',' + (126 + v) + ',86)' :
      f.kind === 'tilled' ? 'rgb(' + (104 + v) + ',' + (90 + v) + ',' + (74 + v) + ')' :
      f.kind === 'fallow' ? 'rgb(' + (116 + v) + ',' + (115 + v) + ',' + (94 + v) + ')' : 'rgb(' + (110 + v) + ',' + (122 + v) + ',86)';
    P.poly(P.g, f.poly);
    if (f.kind !== 'meadow') {
      P.a.fillStyle = f.kind === 'crop' ? 'rgb(0,200,0)' : f.kind === 'tilled' ? 'rgb(0,255,0)' : 'rgb(0,110,0)';
      P.poly(P.a, f.poly);
    }
  }
  for (const b of T.BLOCKS) {
    if (b.use === 'market') {
      const Wm = T.frame.W, sPoly = [Wm(-40.6, -30.6), Wm(40.6, -30.6), Wm(40.6, 30.6), Wm(-40.6, 30.6)];
      P.g.fillStyle = '#787268'; P.poly(P.g, sPoly); P.a.fillStyle = 'rgb(255,0,0)'; P.poly(P.a, sPoly);
      P.g.strokeStyle = '#867e72'; P.line(P.g, [Wm(-40.2, 0), Wm(40.2, 0)], 7.6); P.line(P.g, [Wm(0, -30.2), Wm(0, 30.2)], 7.6);
      P.g.fillStyle = '#888072'; P.disc(P.g, 0, 0, 9.2); P.g.fillStyle = '#6e675c'; P.disc(P.g, 0, 0, 6.6);
      continue;
    }
    if (b.use === 'dalab') { P.g.fillStyle = '#786d5c'; P.poly(P.g, b.poly); P.a.fillStyle = 'rgb(190,0,150)'; P.poly(P.a, b.poly); continue; }
    if (b.j >= 4 && b.use === 'houses') continue;
    P.g.fillStyle = b.use === 'folds' || b.use === 'yard' ? BK_COL.yard : '#686554'; P.poly(P.g, b.poly);
    if (b.use === 'folds' || b.use === 'yard') { P.b.fillStyle = 'rgb(0,190,0)'; P.poly(P.b, b.poly); }
    else { P.a.fillStyle = b.j <= 1 ? 'rgb(0,0,130)' : b.j === 2 ? 'rgb(0,0,95)' : 'rgb(0,0,70)'; P.poly(P.a, b.poly); }
  }
  for (const q of T.QUARTERS) {
    if (q.id === 'dalab' || q.id === 'winterings' || q.id === 'fairfell') continue;
    const yard = q.id === 'tears';
    P.g.fillStyle = yard ? BK_COL.yard : BK_COL.dirt; P.poly(P.g, q.poly);
    if (yard) { P.b.fillStyle = 'rgb(0,170,0)'; P.poly(P.b, q.poly); }
    else { P.a.fillStyle = 'rgb(0,0,200)'; P.poly(P.a, q.poly); }
  }
  if (BK_PLAN && BK_PLAN.camps) {
    for (const cp of BK_PLAN.camps) {
      P.g.fillStyle = BK_COL.meadow; P.disc(P.g, cp.x, cp.z, cp.R + 24);
      if (cp.paddock) P.disc(P.g, cp.paddock.x, cp.paddock.z, 16);
    }
    for (const cp of BK_PLAN.camps) {
      const R0 = cp.R + 2.6, Q = [];
      for (let k = 0; k <= 28; k++) { const a = k / 28 * Math.PI * 2; Q.push([cp.x + Math.cos(a) * R0, cp.z + Math.sin(a) * R0]); }
      P.g.strokeStyle = BK_COL.ruts; P.line(P.g, Q, 6.5); P.b.strokeStyle = 'rgb(0,140,220)'; P.line(P.b, Q, 6.5);
      P.g.fillStyle = BK_COL.dirt; P.disc(P.g, cp.x, cp.z, 5.6); P.a.fillStyle = 'rgb(0,0,220)'; P.disc(P.a, cp.x, cp.z, 5.6);
      const mth = [cp.x + cp.way[0] * (cp.R + 9), cp.z + cp.way[1] * (cp.R + 9)];
      P.g.strokeStyle = BK_COL.ruts; P.line(P.g, [[cp.x + cp.way[0] * 4, cp.z + cp.way[1] * 4], mth], 4.5);
      P.b.strokeStyle = 'rgb(0,0,220)'; P.line(P.b, [[cp.x + cp.way[0] * 4, cp.z + cp.way[1] * 4], mth], 4.5);
      if (cp.paddock) {
        const pd = cp.paddock;
        P.g.fillStyle = BK_COL.yard; P.box(P.g, pd.x, pd.z, pd.w, pd.d, pd.ry);
        P.b.fillStyle = 'rgb(0,210,0)'; P.box(P.b, pd.x, pd.z, pd.w, pd.d, pd.ry);
      }
    }
  }
  {
    const F = T.FAIR, Q = [], Q2 = [];
    for (let k = 0; k < 48; k++) {
      const a = k / 48 * Math.PI * 2;
      Q.push([F.c[0] + Math.cos(a) * F.rx, F.c[1] + Math.sin(a) * F.rz]);
      Q2.push([F.c[0] + 10 + Math.cos(a) * (F.rx + 92), F.c[1] + 18 + Math.sin(a) * (F.rz + 78)]);
    }
    P.g.fillStyle = BK_COL.yard; P.poly(P.g, Q2); P.b.fillStyle = 'rgb(0,130,0)'; P.poly(P.b, Q2);
    P.g.fillStyle = BK_COL.dirt; P.poly(P.g, Q); P.a.fillStyle = 'rgb(0,0,255)'; P.poly(P.a, Q);
  }
  const apron = (r, m) => {
    const rw = bkD(r.w, 10) + m, rd = bkD(r.d, 10) + m;
    if (r.quarter === 'houses') {
      P.g.fillStyle = '#686454'; P.disc(P.g, r.x, r.z, Math.max(rw, rd) * 0.78 + 3);
      P.a.fillStyle = 'rgb(0,0,80)'; P.disc(P.a, r.x, r.z, Math.max(rw, rd) * 0.72 + 2);
    }
    P.g.fillStyle = BK_COL.dirt; P.box(P.g, r.x, r.z, rw, rd, r.ry);
    P.a.fillStyle = 'rgb(0,0,150)'; P.box(P.a, r.x, r.z, rw, rd, r.ry);
  };
  if (BK_PLAN) {
    for (const r of BK_PLAN.records) if (P.inE(r.x, r.z, 40)) apron(r, r.kind === 'icehouse' ? 10 : 4);
  }
  for (const V of BK_VILLAGES) {
    for (const r of (V.records || [])) if (P.inE(r.x, r.z, 40)) apron(r, 4);
  }
  for (const t of BK_TOLL) {
    if (P.inE(t.x, t.z, 60)) {
      const D = bkDims(t.key);
      if (D) apron({ x: t.x, z: t.z, w: D.w, d: D.d, ry: t.ry }, 6);
    }
  }
  for (const V of BK_VILLAGES) {
    for (const l of (V.lanes || [])) {
      const pts = l.pts || l;
      if (!Array.isArray(pts) || pts.length < 2 || !Array.isArray(pts[0])) continue;
      P.g.strokeStyle = BK_COL.dirt; P.line(P.g, pts, 5.2); P.a.strokeStyle = 'rgb(0,0,120)'; P.line(P.a, pts, 5.2);
      P.g.strokeStyle = BK_COL.ruts; P.line(P.g, pts, 3.4); P.b.strokeStyle = 'rgb(0,0,210)'; P.line(P.b, pts, 3.4);
    }
  }
  for (const w of T.WAYS) {
    const wd = bkD(T.WIDTH[w.cls], 5);
    P.g.strokeStyle = BK_COL.dirt; P.line(P.g, w.pts, wd + 2.6); P.a.strokeStyle = 'rgb(0,0,130)'; P.line(P.a, w.pts, wd + 2.6);
    P.g.strokeStyle = BK_COL.ruts; P.line(P.g, w.pts, wd); P.b.strokeStyle = 'rgb(0,0,245)'; P.line(P.b, w.pts, wd);
  }
  if (BK_RINGS) {
    P.g.strokeStyle = BK_COL.ruts; P.line(P.g, BK_RINGS.stair.pts, BK_RINGS.stair.w + 1);
    P.b.strokeStyle = 'rgb(0,0,255)'; P.line(P.b, BK_RINGS.stair.pts, BK_RINGS.stair.w + 1);
  }
  {
    const R = G.river.pts, Q = R.map(p => [p.x, p.z]);
    P.g.strokeStyle = BK_COL.shingle; P.line(P.g, Q, R[0].w + 10); P.c.strokeStyle = 'rgb(255,0,0)'; P.line(P.c, Q, R[0].w + 10);
  }
  P.g.strokeStyle = BK_COL.dirt; P.line(P.g, G.leat, 5); P.a.strokeStyle = 'rgb(0,0,255)'; P.line(P.a, G.leat, 5);
  for (const p of G.ponds) {
    P.g.fillStyle = BK_COL.shingle; P.box(P.g, p.x, p.z, p.w + 8, p.d + 8, p.ry);
    P.c.fillStyle = 'rgb(255,0,0)'; P.box(P.c, p.x, p.z, p.w + 8, p.d + 8, p.ry);
  }
}

const BK_GROUND_TEX = {};
function bkGroundTex(k) {
  if (BK_GROUND_TEX[k]) return BK_GROUND_TEX[k];
  const L = KMAT.mode === 'lib' && KMAT.packed ? KMAT.packed('blakhed', k) : null;
  const T = L ? KMAT.textures(L, { aniso: TEXANISO }) : null;
  const t = (T && T.map) || (MAT.stone && MAT.stone.map) || null;
  if (t) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.anisotropy = 8; t.needsUpdate = true; BK_GROUND_TEX[k] = t; }
  return t;
}

const BK_KGARRAY = !/[?&]kgarray=0\b/.test(location.search);
function bkGroundMat(P, key) {
  const T = c => { const t = new THREE.CanvasTexture(c); t.encoding = THREE.LinearEncoding; t.anisotropy = 4; return t; };
  const tex = new THREE.CanvasTexture(P.cv); tex.encoding = THREE.sRGBEncoding; tex.anisotropy = 8;
  const sc = k => { const L = KMAT.packed && KMAT.packed('blakhed', k); return 1 / (L && L.scale ? L.scale[0] : 3); };
  const U = { tMA: { value: T(P.ma) }, tMB: { value: T(P.mb) }, tMC: { value: T(P.mc) } };
  const mat = new THREE.MeshStandardMaterial({ map: tex, roughness: 0.95, metalness: 0 });
  mat.onBeforeCompile = sh => {
    Object.assign(sh.uniforms, U);
    sh.fragmentShader = sh.fragmentShader.replace('#include <common>', '#include <common>\nuniform sampler2D tMA,tMB,tMC;')
      .replace('#include <map_fragment>', [
        '#ifdef USE_MAP',
        'vec4 bkT=mapTexelToLinear(texture2D(map,vUv));vec3 mA=texture2D(tMA,vUv).rgb,mB=texture2D(tMB,vUv).rgb,mC=texture2D(tMC,vUv).rgb;',
        '/*KGROUND*/',
        'diffuseColor.rgb*=bkT.rgb*4.6;',
        '#endif'
      ].join('\n'));
  };
  if (key === 'country') { mat.polygonOffset = true; mat.polygonOffsetFactor = 1; mat.polygonOffsetUnits = 2; }
  mat.customProgramCacheKey = () => 'blakhed-ground-' + key;
  const L = (k, w, x) => Object.assign({ map: bkGroundTex(k), k: sc(k), w, lin: 'srgb', name: k }, x);
  KGROUND.hook(mat, {
    layers: [
      L('bkTurf', '1.0'), L('bkPeat', 'mB.r'), L('bkTilled', 'mA.g'), L('bkDirt', 'mA.b'),
      L('bkYard', 'mB.g'), L('bkShingle', 'mC.r'),
      L('bkRuts', 'mB.b', { turn: { m: [0.8, -0.6, 0.6, 0.8], scale: 0.41, off: [0.37, 0.71], mix: 0.45 } }),
      L('bkFlag', 'mA.r')
    ],
    hex: false, far: false, blend: 0, array: BK_KGARRAY || null, key: 'bk'
  });
  return mat;
}

const bkIn = (E, x, z, m) => x > E.x0 + m && x < E.x1 - m && z > E.z0 + m && z < E.z1 - m;
function bkGroundMesh(E, name, mat, over, sink, colour) {
  const nx = Math.round((E.x1 - E.x0) / E.cell), nz = Math.round((E.z1 - E.z0) / E.cell), W = E.x1 - E.x0, Hh = E.z1 - E.z0;
  const geo = new THREE.PlaneGeometry(W, Hh, nx, nz), p = geo.attributes.position, uv = geo.attributes.uv;
  const cx = (E.x0 + E.x1) / 2, cz = (E.z0 + E.z1) / 2, hs = new Float32Array(p.count);
  const col = colour ? new Float32Array(p.count * 3) : null;
  for (let i = 0; i < p.count; i++) {
    const x = p.getX(i) + cx, z = -p.getY(i) + cz;
    let y = terrainH(x, z);
    if (E.cell >= 25) {
      const rn = BK_GROUND.river.near(x, z);
      if (rn && rn.d < E.cell * 0.9 + rn.w * 0.5) y = Math.min(y, rn.bed);
    }
    if (over && over.some(O => bkIn(O, x, z, E.cell))) y -= sink;
    p.setZ(i, y); hs[i] = y;
    uv.setXY(i, (x - E.x0) / W, 1 - (z - E.z0) / Hh);
    if (col) { const c = colour(x, z, y); col[i * 3] = c[0]; col[i * 3 + 1] = c[1]; col[i * 3 + 2] = c[2]; }
  }
  if (col) geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
  geo.computeVertexNormals();
  const m = new THREE.Mesh(geo, mat);
  m.rotation.x = -Math.PI / 2; m.position.set(cx, 0, cz); m.receiveShadow = E.cell <= 50;
  m.userData.isGround = true; m.userData.ground = true; m.userData.probeSkip = true; m.name = name;
  scene.add(m);
  if (typeof KDRAWN !== 'undefined') KDRAWN.add(KDRAWN.grid({ x0: E.x0, z0: E.z0, dx: W / nx, dz: Hh / nz, nx, nz, h: hs }));
  return m;
}

if (typeof KDRAWN !== 'undefined') KDRAWN.clear();
const BK_PT = bkPainter(BK_EXT.town); bkPaint(BK_PT);
const BK_TOWNG = bkGroundMesh(BK_EXT.town, 'terrain', bkGroundMat(BK_PT, 'town'), null, 0);
const BK_PS = bkPainter(BK_EXT.stair); bkPaint(BK_PS);
const BK_STAIRG = bkGroundMesh(BK_EXT.stair, 'terrain: the Stairhead', bkGroundMat(BK_PS, 'stair'), null, 0);
const BK_PC = bkPainter(BK_EXT.country); bkPaint(BK_PC);
const BK_COUNTRY = bkGroundMesh(BK_EXT.country, 'terrain: the country', bkGroundMat(BK_PC, 'country'), [BK_EXT.town, BK_EXT.stair], 6);

const bkLin = c => { const k = new THREE.Color(c).convertSRGBToLinear(); return [k.r, k.g, k.b]; };
const BK_FCOL = { basin: bkLin(0x5c6e44), scarp: bkLin(0x625a4c), bench: bkLin(0x626750), fell: bkLin(0x5b5b4c), high: bkLin(0x74726a), snow: bkLin(0xe4e8ee), rock: bkLin(0x4c4844) };
const bkMixC = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
const bkFarColour = (x, z, y) => {
  const e = 500, gx = (terrainH(x + e, z) - terrainH(x - e, z)) / (2 * e), gz = (terrainH(x, z + e) - terrainH(x, z - e)) / (2 * e), sl = Math.hypot(gx, gz);
  let c = y < 2500 ? BK_FCOL.basin : y < 3300 ? BK_FCOL.scarp : y < 3900 ? BK_FCOL.bench : y < 4400 ? BK_FCOL.fell : y < 4750 ? BK_FCOL.high : BK_FCOL.snow;
  if (sl > 0.16 && y < 4750) c = bkMixC(c, BK_FCOL.rock, Math.min(1, (sl - 0.16) * 3));
  return c;
};
const BK_FAR = bkGroundMesh(
  { x0: -60000, x1: 60000, z0: -60000, z1: 60000, cell: 500 },
  'terrain: the far land',
  new THREE.MeshStandardMaterial({ map: bkGroundTex('bkTurf'), vertexColors: true, roughness: 1, metalness: 0 }),
  [BK_EXT.country], 14, bkFarColour
);
BK_FAR.userData.lodSkip = true;
window._worldMs = Math.round(performance.now() - BK_T0);

/* ---- 2. Core Water: Blak Riba, Icegarth Leat & 6 Ice Ponds ---- */
const bkLinC = c => new THREE.Color(c).convertSRGBToLinear();
const BKWATER = (function () {
  const out = { flows: [], stills: [] };
  WATER.surfaces.length = 0;
  if (WATER.drawn) WATER.drawn.length = 0;
  try {
    const R = BK_GROUND.river.pts, P = [], Wd = [];
    for (let i = 0; i < R.length; i++) { P.push([R[i].x, R[i].z, R[i].surf]); Wd.push(R[i].w + 6); }
    const S = WATER.flow({ name: 'The Blak Riba', pts: P, width: Wd, speed: 2.2, rapids: [0.02, 0.1], densify: 25 });
    const D = WATER.drawFlow(S, { THREE, scene, shallow: bkLinC(0x6a7a72), deep: bkLinC(0x2e4448), color: 0xffffff, roughness: 0.14, metalness: 0.05, envMapIntensity: 0.45, step: 16, across: 6, margin: 4, renderOrder: 2 });
    if (D.mesh.material) { D.mesh.material.polygonOffset = true; D.mesh.material.polygonOffsetFactor = -1; D.mesh.material.polygonOffsetUnits = -2; }
    D.mesh.userData.inspectLabel = 'The Blak Riba (r116: ~31 m3/s past the town, 40 at the falls; falls 3,070 m to 1,230 m)';
    D.mesh.userData.probeSkip = true;
    out.flows.push({ S, D, n: P.length });
  } catch (e) { reportErr('the Blak Riba: ' + ((e && e.stack) || e)); }
  try {
    const S = WATER.flow({ name: 'The Icegarth\'s leat', pts: BK_GROUND.leat.map(p => [p[0], p[1], p[2] + 0.4]), width: 2.0, speed: 0.6 });
    const D = WATER.drawFlow(S, { THREE, scene, shallow: bkLinC(0x6a7a6e), deep: bkLinC(0x3a4a46), color: 0xffffff, roughness: 0.12, metalness: 0.05, envMapIntensity: 0.45, step: 4, across: 2, margin: 0.2 });
    if (D.mesh.material) { D.mesh.material.polygonOffset = true; D.mesh.material.polygonOffsetFactor = -1; D.mesh.material.polygonOffsetUnits = -2; }
    D.mesh.userData.inspectLabel = S.name;
    D.mesh.userData.probeSkip = true;
    out.flows.push({ S, D, n: BK_GROUND.leat.length });
  } catch (e) { reportErr('the leat: ' + ((e && e.stack) || e)); }
  for (const p of BK_GROUND.ponds) {
    const Q = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [p.x + p.tx * a * p.w / 2 + p.nx * b * p.d / 2, p.z + p.tz * a * p.w / 2 + p.nz * b * p.d / 2]);
    out.stills.push(WATER.still({ name: 'An ice pond of the Icegarth (' + p.id + ')', level: p.level, poly: Q }));
  }
  const pos = [], nor = [], idx = [];
  out.stills.forEach(S => {
    const o = pos.length / 3, P = S.poly;
    for (const q of P) { pos.push(q[0], S.level, q[1]); nor.push(0, 1, 0); }
    idx.push(o, o + 2, o + 1, o, o + 3, o + 2, o, o + 1, o + 2, o, o + 2, o + 3);
  });
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3));
  g.setIndex(idx); g.computeBoundingSphere();
  const mesh = new THREE.Mesh(g, WATER.stillMaterial({ color: bkLinC(0x2c4446), roughness: 0.06, metalness: 0.12, envMapIntensity: 0.5 }));
  mesh.name = 'water:still'; mesh.userData.probeSkip = true; mesh.userData.inspectLabel = 'The six Icegarth ponds (filled from the leat; cut when frozen)';
  mesh.renderOrder = 1; scene.add(mesh);
  out.stillMesh = mesh;
  return out;
})();
window._bkWater = { flows: BKWATER.flows.length, stills: BKWATER.stills.length, riverPts: BKWATER.flows[0] ? BKWATER.flows[0].n : 0, leat: BK_GROUND.leat.length };

/* ---- 3. Tri-Kit Settlement World Builder + Default-ON Hollow Interiors + KHAZ Hazards ---- */
const BK_IX_ON = !/[?&]interiors=0\b/.test(location.search);
const BK_FURN_ON = !/[?&]furniture=0\b/.test(location.search);
const BK_GROUPS = [], BK_TOWN_RECS = {}, BK_CUT_UNITS = [], BK_XA_STAIRS = [], BK_DA_STAIRS = [];
let BK_TEARS_LIST = [], BK_DALAB_LIST = [], BK_DRAW = null, BK_PAGE = null, BK_FL = { ok: false, ms: 0 };

const bkSphere = (list, pad) => {
  let x0 = 1e9, z0 = 1e9, x1 = -1e9, z1 = -1e9, y0 = 1e9, y1 = -1e9;
  for (const r of list) {
    x0 = Math.min(x0, r.x - pad); x1 = Math.max(x1, r.x + pad);
    z0 = Math.min(z0, r.z - pad); z1 = Math.max(z1, r.z + pad);
    const y = terrainH(r.x, r.z); y0 = Math.min(y0, y - 10); y1 = Math.max(y1, y + 20);
  }
  return new THREE.Sphere(new THREE.Vector3((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Math.hypot(x1 - x0, y1 - y0, z1 - z0) / 2 + 10);
};

const bkBaseBuildWorld = buildWorld;
buildWorld = function () {
  const BK_B0 = performance.now();
  const W0 = bkBaseBuildWorld();
  BK_GROUPS.length = 0; BK_CUT_UNITS.length = 0; BK_XA_STAIRS.length = 0; BK_DA_STAIRS.length = 0;
  for (const k in BK_TOWN_RECS) delete BK_TOWN_RECS[k];
  BK_DRAW = { recs: 0, tris: 0, missing: {}, lights: [], halls: [], draws: 0, errors: [], furniture: 0, doors: 0, stairs: [], hoists: 0 };
  BK_PAGE = { steps: 0, wall: 0, dalabWall: 0, truceKerb: 0, hazards: 0 };

  if (typeof BK_VERN !== 'undefined') BK_VERN.bindMats(KMAT);

  /* Register Fellgang buildings, pieces, villages, foreign compounds & KHAZ hazards in SVTAGS before drawing */
  if (SVTAGS) {
    const bkVernTypes = key => {
      if (/temple/.test(key)) return ['religious'];
      if (/serai|inn|teahouse/.test(key)) return ['tavern', 'inn'];
      if (/warehouse|seed_bank/.test(key)) return ['industry'];
      if (/shops/.test(key)) return ['market', 'shop'];
      if (/barracks|watch/.test(key)) return ['military'];
      if (/healers|scribes|giant_hall|bath|well/.test(key)) return ['civic'];
      if (/pens/.test(key)) return ['farm'];
      if (/rowhouse|tenement|compound/.test(key)) return ['dwelling-multi'];
      return ['dwelling-single'];
    };
    const regRec = (r, name, culture, frag, defCls) => {
      const D = DEFS[r.key], B = bkDims(r.key) || (D && { w: D.w, d: D.d, h: D.h }) || { w: 2, d: 2, h: 2 };
      const cls = D && D.cls ? D.cls : (defCls || 'building');
      const baseTags = Object.assign({}, (D && D.tags) || {}, { culture });
      if (cls === 'building' && (!baseTags.types || !baseTags.types.length)) baseTags.types = bkVernTypes(r.key || '');
      SVTAGS.add({
        'class': cls,
        kind: r.key,
        key: r.key,
        name: name,
        at: [r.x, terrainH(r.x, r.z), r.z],
        ry: bkD(r.ry, 0),
        size: [B.w, B.d, B.h],
        tags: baseTags,
        note: r.quarter || r.kind || '',
        frag: frag
      });
    };
    if (BK_PLAN) {
      for (const r of BK_PLAN.records) {
        const cult = r.set === 'xa' ? 'xanadu' : r.set === 'dalab' ? 'dalab' : 'fellgang';
        regRec(r, r.name || ('Blakhed: ' + r.key), cult, 'settlements/blakhed (core/city)', 'building');
      }
      for (const p of BK_PLAN.pieces) regRec(p, p.name || ('Blakhed: ' + p.key), 'fellgang', 'settlements/blakhed (pieces)', 'prop');
    }
    if (BK_RINGS) {
      for (const h of (BK_RINGS.hoists || [])) regRec(h, h.name || h.key, 'fellgang', 'settlements/blakhed (stairhead)', 'infrastructure');
      for (const t of BK_TOLL) regRec(t, t.name || t.key, 'dalab', 'settlements/blakhed (toll)', 'building');
    }
    for (const V of BK_VILLAGES) {
      if (V.drawn) {
        for (const r of (V.records || [])) regRec(r, V.name + ': ' + ((DEFS[r.key] && DEFS[r.key].name) || r.key), 'fellgang', 'settlements/blakhed (core/hamlet)', 'building');
      }
    }
    /* KHAZ Hazards (`drown` on ice ponds & Blak Riba ford/lip, `fall` along the 1,840 m gorge switchback stair) */
    if (typeof KHAZ !== 'undefined' && KHAZ.make) {
      for (const p of BK_GROUND.ponds) {
        SVTAGS.add({
          'class': 'feature', kind: 'pond', key: p.id, name: 'Ice pond ' + p.id + ' (freezing water)',
          at: [p.x, p.level, p.z], ry: p.ry, size: [p.w, p.d, 2.2],
          tags: { hazard: KHAZ.make({ kind: 'drown', effect: 'drown', danger: 0.65, shape: { type: 'box', w: p.w, d: p.d, y0: -1.8, y1: 1.2 } }) },
          frag: 'settlements/blakhed (hazards)'
        });
        BK_PAGE.hazards++;
      }
      const rPin = BK_GROUND.river.along(BK_GROUND.river.sPin, 0);
      SVTAGS.add({
        'class': 'feature', kind: 'river', key: 'bk.hazard.riba', name: 'Blak Riba snowmelt current',
        at: [rPin.x, rPin.surf, rPin.z], ry: Math.atan2(rPin.tx, rPin.tz), size: [rPin.w, 600, 2.6],
        tags: { hazard: KHAZ.make({ kind: 'drown', effect: 'drown', danger: 0.72, shape: { type: 'box', w: rPin.w, d: 600, y0: -2.0, y1: 1.4 } }) },
        frag: 'settlements/blakhed (hazards)'
      });
      BK_PAGE.hazards++;
      if (BK_RINGS && BK_RINGS.stair && BK_RINGS.stair.pts.length) {
        const sp = BK_RINGS.stair.pts[0];
        SVTAGS.add({
          'class': 'feature', kind: 'cliff', key: 'bk.hazard.gorge-stair', name: 'Blak Riba Gorge Switchback Precipice (1,840 m drop)',
          at: [sp[0], sp[2], sp[1]], ry: 0, r: 45, h: 12,
          tags: { hazard: KHAZ.make({ kind: 'fall', danger: 0.95, shape: { type: 'cyl', r: 45, y0: -12, y1: 6 } }) },
          frag: 'settlements/blakhed (hazards)'
        });
        BK_PAGE.hazards++;
      }
    }
  }

  /* Draw Fellgang chunks via TG.fg.draw + svfDryBegin/svfDryFlush */
  function bkFg(list, o, range, name) {
    if (!list.length) return null;
    try {
      const doFurn = o.furnish !== false && BK_FURN_ON && typeof svfDryBegin === 'function';
      if (doFurn) svfDryBegin();
      const D = TG.fg.draw(
        { records: list, id: o.id || name, focus: o.focus, census: o.census },
        Object.assign({ scene: W0, ground: terrainH, label: name, place: 'blakhed', furnish: false }, o)
      );
      const fOut = doFurn ? svfDryFlush(D.group) : { placed: 0, tris: 0 };
      D.group.name = 'chunk:' + name;
      D.group.traverse(m => { if (m.isMesh) { m.castShadow = true; m.receiveShadow = true; m.userData.fgChunk = true; } });
      BK_DRAW.recs += D.recs.length;
      BK_DRAW.tris += D.tris + fOut.tris;
      BK_DRAW.draws++;
      Object.assign(BK_DRAW.missing, D.missing);
      BK_DRAW.lights.push(...(D.lights || []));
      for (const sm of (D.smokes || [])) SMOKES.push(sm);
      BK_DRAW.furniture += fOut.placed;
      BK_DRAW.doors += D.doorLeaves | 0;
      for (const rec of D.recs) {
        if (rec.id) BK_TOWN_RECS[rec.id] = rec;
        if (rec.stair) BK_DRAW.stairs.push(rec);
      }
      BK_GROUPS.push({ G: D.group, sphere: bkSphere(list, 30), range, name, n: list.length });
      return D;
    } catch (e) {
      if (typeof svfDryFlush === 'function') svfDryFlush(null);
      BK_DRAW.errors.push(name + ': ' + ((e && e.message) || e));
      reportErr('blakhed: ' + name + ': ' + ((e && e.stack) || e));
      return null;
    }
  }

  if (BK_PLAN) {
    const fgRecs = BK_PLAN.records.filter(r => r.set === 'fg');
    const townOpt = { walk: BK_IX_ON && typeof KWALK !== 'undefined', doors: BK_IX_ON, steps: BK_IX_ON, furnish: BK_IX_ON && BK_FURN_ON };
    for (const r of fgRecs.filter(r => r.kind === 'hall')) {
      const D = bkFg([r], Object.assign({ seed: BK.SEED + 3, variant: r.variant, pegs: 72, slats: 48, id: 'blakhed.doublehall' }, townOpt), 1e9, r.name);
      if (D) BK_DRAW.halls.push(Object.assign({ variant: r.variant }, (D.recs[0] && D.recs[0].fg) || {}));
    }
    const CH = {};
    for (const r of fgRecs) {
      if (r.kind === 'hall') continue;
      const k = Math.floor(r.x / 300) + ',' + Math.floor(r.z / 300);
      (CH[k] = CH[k] || []).push(r);
    }
    for (const k of Object.keys(CH).sort()) {
      bkFg(CH[k], Object.assign({ seed: BK.SEED + 10, id: 'blakhed.town' }, townOpt), 2800, 'Blakhed: the town (' + k + ')');
    }
    if (BK_IX_ON) {
      const ord = fgRecs.slice().sort((a, b) => (a.quarter === 'houses') - (b.quarter === 'houses'));
      for (const r of ord) {
        const D = DEFS[r.key], rec = BK_TOWN_RECS[r.id];
        if (!D || !D.cut || !rec) continue;
        BK_CUT_UNITS.push({
          id: 'fg.' + r.id,
          name: r.name || (D.name + ' (' + r.quarter + ')'),
          key: r.key,
          x: r.x, z: r.z, ry: bkD(r.ry, 0), w: r.w + 0.8, d: r.d + 0.8,
          levels: [{ y: rec.y, h: r.h, name: 'room' }]
        });
      }
    }
    try {
      const doPF = BK_FURN_ON && typeof svfDryBegin === 'function';
      if (doPF) svfDryBegin();
      const P = TG.fg.pieces(BK_PLAN.pieces, { scene: W0, ground: terrainH, label: 'Blakhed: wagons, halts, lanterns, ice tools, Fair hurdles, peace stone and road signs' });
      const pfOut = doPF ? svfDryFlush(P.group) : { placed: 0 };
      P.group.name = 'chunk:pieces';
      P.group.traverse(m => { if (m.isMesh) m.userData.fgChunk = true; });
      BK_DRAW.pieces = P.recs.length;
      BK_DRAW.lights.push(...(P.lights || []));
      BK_DRAW.furniture += pfOut.placed;
      BK_GROUPS.push({ G: P.group, sphere: bkSphere(BK_PLAN.pieces, 10), range: 1900, name: 'pieces', n: P.recs.length });
    } catch (e) {
      if (typeof svfDryFlush === 'function') svfDryFlush(null);
      BK_DRAW.errors.push('pieces: ' + e.message);
      reportErr('blakhed pieces: ' + ((e && e.stack) || e));
    }
  }

  if (BK_RINGS && BK_RINGS.hoists && BK_RINGS.hoists.length) {
    try {
      const H = TG.fg.pieces(BK_RINGS.hoists, { scene: W0, ground: terrainH, label: 'The Stairhead: three gin wheels and lowering frames' });
      H.group.name = 'chunk:hoists';
      H.group.traverse(m => { if (m.isMesh) { m.castShadow = true; m.receiveShadow = true; m.userData.fgChunk = true; } });
      BK_DRAW.hoists = H.recs.length;
      BK_GROUPS.push({ G: H.group, sphere: bkSphere(BK_RINGS.hoists, 25), range: 3800, name: 'hoists', n: H.recs.length });
    } catch (e) {
      BK_DRAW.errors.push('hoists: ' + e.message);
      reportErr('blakhed hoists: ' + ((e && e.stack) || e));
    }
  }

  for (const V of BK_VILLAGES) {
    if (V.drawn && V.records && V.records.length) {
      bkFg(
        V.records.map(r => Object.assign({}, r)),
        {
          seed: BK.SEED + 20 + (bkHash(V.id) % 97),
          id: V.id,
          focus: V.focus === 'ice' ? 'ice' : V.focus,
          census: V.census,
          place: V.focus === 'ice' ? 'icecutters' : 'blakhed',
          character: V.focus === 'ice' ? 'low' : null,
          furnish: V.kind !== 'hamlet' && BK_IX_ON && BK_FURN_ON,
          steps: V.kind !== 'hamlet'
        },
        V.kind === 'hamlet' ? 5200 : 3800,
        V.name
      );
    }
  }

  /* ---- Foreign Missions via BK_VERN (Golden Tears + XMOD, Dalab Mission + DMOD, Stairhead Toll Post + DMOD) ---- */
  BK_TEARS_LIST = BK_PLAN ? BK_PLAN.records.filter(r => r.quarter === 'tears') : [];
  BK_DALAB_LIST = BK_PLAN ? BK_PLAN.records.filter(r => r.quarter === 'dalab') : [];

  if (typeof BK_VERN !== 'undefined') {
    const V = BK_VERN;
    V.reset(terrainH);
    const bkWood = V.xC(0x6a5a46), bkStone = V.xC(0x7a766c);

    function bkSeatVern(p) {
      const D = V.VERN.defs[p.key] || { w: 10, d: 10 };
      const w = bkD(D.fw, D.w) + 0.3, d = bkD(D.fd, D.d) + 0.3, ry = bkD(p.ry, 0), c = Math.cos(ry), s = Math.sin(ry);
      let hi = terrainH(p.x, p.z), lo = hi;
      const C = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [p.x + a * w / 2 * c + b * d / 2 * s, p.z - a * w / 2 * s + b * d / 2 * c]);
      for (let i = 0; i < 4; i++) {
        const a = C[i], b = C[(i + 1) % 4], ha = terrainH(a[0], a[1]), hm = terrainH((a[0] + b[0]) / 2, (a[1] + b[1]) / 2);
        hi = Math.max(hi, ha, hm); lo = Math.min(lo, ha, hm);
      }
      return { D, y: hi, lo, w: bkD(D.w, 10), d: bkD(D.d, 10), fw: bkD(D.fw, bkD(D.w, 10)), fd: bkD(D.fd, bkD(D.d, 10)) };
    }

    function bkPodiumVern(p, S) {
      const ry = bkD(p.ry, 0), f = [Math.sin(ry), Math.cos(ry)], u = [Math.cos(ry), -Math.sin(ry)];
      if (S.y - S.lo > 0.2) {
        V.TSTAT.cur = 'bk_podium/0';
        V.vB('vStone', p.x, S.lo - 0.4, p.z, S.w + 0.3, S.y - S.lo + 0.4, S.d + 0.3, ry, bkStone);
        V.vB('vStone', p.x, S.y - 0.24, p.z, S.w + 0.5, 0.24, S.d + 0.5, ry, V.xC(0x948e82));
      }
      if (typeof KWALK !== 'undefined' && (p.set === 'xa' || p.set === 'dalab')) {
        const fw = S.w + 0.45;
        const Q = [[-fw / 2, -S.d / 2 - 0.25], [fw / 2, -S.d / 2 - 0.25], [fw / 2, S.d / 2 + 0.45], [-fw / 2, S.d / 2 + 0.45]]
          .map(([sx, tz]) => [p.x + u[0] * sx + f[0] * tz, p.z + u[1] * sx + f[1] * tz, S.y]);
        KWALK.poly({ pts: Q, name: p.id + '.apron', tag: 'blakhed:podium:' + p.id });
        if (p.key === 'xa_serai') {
          const cw = 19.8;
          const CQ = [[-cw, -cw], [cw, -cw], [cw, cw], [-cw, cw]].map(([sx, tz]) => [p.x + u[0] * sx + f[0] * tz, p.z + u[1] * sx + f[1] * tz, S.y + 0.35]);
          KWALK.poly({ pts: CQ, name: p.id + '.court', tag: 'blakhed:podium:' + p.id });
        }
        const dz = S.d / 2 + 0.9, fx1 = p.x + f[0] * (S.d / 2 + 0.2), fz1 = p.z + f[1] * (S.d / 2 + 0.2), g0 = terrainH(p.x + f[0] * dz, p.z + f[1] * dz);
        if (S.y - g0 >= 0.24) {
          const run = Math.min(4.8, Math.max(0.8, (S.y - g0) * 1.6)), fx0 = p.x + f[0] * (S.d / 2 + 0.2 + run), fz0 = p.z + f[1] * (S.d / 2 + 0.2 + run), y0 = terrainH(fx0, fz0);
          const n = Math.max(1, Math.ceil((S.y - y0) / 0.19)), go = run / n;
          V.TSTAT.cur = 'bk_podium/0';
          for (let i = 0; i < n; i++) {
            const t = (i + 0.5) / n, cx = fx0 + (fx1 - fx0) * t, cz = fz0 + (fz1 - fz0) * t, top = y0 + (S.y - y0) * (i + 1) / n;
            const gb = Math.min(terrainH(cx, cz), y0 + (S.y - y0) * i / n) - 0.35;
            if (top > gb + 0.04) V.vB('vStone', cx, gb, cz, 2.6, top - gb, go + 0.03, ry, bkStone);
          }
          KWALK.strip({ a: [fx0, fz0, y0], b: [fx1, fz1, S.y], w: 2.6, name: p.id + '.steps', tag: 'blakhed:steps:' + p.id });
          const st = { id: p.id, key: p.key, n, x0: fx0, z0: fz0, y0, x1: fx1, z1: fz1, y1: S.y };
          p.stair = st;
          if (p.set === 'xa') BK_XA_STAIRS.push(st);
          else BK_DA_STAIRS.push(st);
        }
      }
    }

    function bkRails(P, step, h, closed) {
      const Q = closed ? P.concat([P[0]]) : P;
      for (let i = 0; i + 1 < Q.length; i++) {
        const a = Q[i], b = Q[i + 1], L = Math.hypot(b[0] - a[0], b[1] - a[1]), n = Math.max(1, Math.round(L / step)), ry = Math.atan2(b[0] - a[0], b[1] - a[1]) + Math.PI / 2;
        for (let k = 0; k < n; k++) {
          const t = (k + 0.5) / n, x = a[0] + (b[0] - a[0]) * t, z = a[1] + (b[1] - a[1]) * t, y = terrainH(x, z);
          V.vB('vWood', x, y - 0.3, z, 0.16, h + 0.3, 0.16, 0, bkWood);
          for (const hh of [h * 0.45, h * 0.9]) V.vB('vWood', x, y + hh, z, L / n + 0.1, 0.09, 0.07, ry, bkWood);
        }
      }
    }

    function bkBakeVern(name, list, extra, range, ixOn) {
      const G = new THREE.Group(); G.name = 'chunk:' + name; W0.add(G);
      V.setInteriors(!!ixOn && BK_FURN_ON);
      for (const p of list) {
        const S = bkSeatVern(p);
        bkPodiumVern(p, S);
        V.TSTAT.cur = p.key + '/0';
        const o = { v: p.seed != null ? (p.seed % 8) : 0, y: S.y };
        if (p.seed != null) o.seed = p.seed;
        const g = V.VERN.place(G, p.key, p.x, p.z, bkD(p.ry, 0), o);
        if (g) {
          p.G = g;
          p.floorY = S.y;
          p.ix = !!(ixOn && g.userData && g.userData.interior);
          g.userData.inspectLabel = p.name || p.key;
        }
      }
      if (extra) extra();
      V.TSTAT.cur = null;
      V.bakeGroup(G, name);
      const pts = list.length ? list : [{ x: extra && extra.at ? extra.at[0] : 0, z: extra && extra.at ? extra.at[1] : 0 }];
      BK_GROUPS.push({ G, sphere: bkSphere(pts, 95), range: bkD(range, 3200), name, n: list.length });
      return G;
    }

    if (BK_PLAN) {
      /* 1. The Golden Tears Compound (19 Xanadu + XMOD buildings, hollow interiors ON by default!) */
      const T = BK_TOWN.TEARS;
      bkBakeVern('the Golden Tears', BK_TEARS_LIST, () => {
        V.TSTAT.cur = 'bk_tears_wall/0';
        const cs = Math.cos(T.ry), sn = Math.sin(T.ry), at = (lx, lz) => [T.c[0] + lx * cs + lz * sn, T.c[1] - lx * sn + lz * cs];
        const hw = T.w / 2 - 4, hd = T.d / 2 - 4;
        const C = [at(-hw, -hd), at(hw, -hd), at(hw, hd), at(-hw, hd)];
        for (let i = 0; i < 4; i++) {
          const a = C[i], b = C[(i + 1) % 4], L = Math.hypot(b[0] - a[0], b[1] - a[1]), ry = Math.atan2(b[0] - a[0], b[1] - a[1]) + Math.PI / 2, n = Math.ceil(L / 8);
          for (let k = 0; k < n; k++) {
            const t = (k + 0.5) / n;
            if (i === 1 && Math.abs(t - 0.5) < 0.06) continue;
            const x = a[0] + (b[0] - a[0]) * t, z = a[1] + (b[1] - a[1]) * t;
            V.vB('xEarthB', x, terrainH(x, z) - 0.4, z, L / n + 0.05, 3.6, 0.7, ry, V.xC(0xb8a27e));
            BK_PAGE.wall++;
          }
        }
      }, 3400, BK_IX_ON);

      /* 2. The Dalab Mission (20 revamped Dalab + DMOD buildings, hollow interiors ON by default!) */
      const D = BK_TOWN.DALAB;
      bkBakeVern('the Dalab mission', BK_DALAB_LIST, () => {
        V.TSTAT.cur = 'bk_dalab_wall/0';
        const Q = D.poly, ec = V.dCol(V.DPAL.earth), ed = V.dCol(V.DPAL.earthDark), sc = V.dCol(V.DPAL.stone);
        for (let i = 0; i < Q.length; i++) {
          const a = Q[i], b = Q[(i + 1) % Q.length], dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz), ry = Math.atan2(dx, dz) + Math.PI / 2, n = Math.max(3, Math.ceil(L / 7.5));
          const hasGate = i === 3 || i === 2;
          for (let k = 0; k < n; k++) {
            const t = (k + 0.5) / n, x = a[0] + dx * t, z = a[1] + dz * t, y = terrainH(x, z);
            if (hasGate && Math.abs(t - 0.5) < 0.11) {
              if (Math.abs(Math.abs(t - 0.5) - 0.08) < 0.04) {
                V.vB('vStone', x, y - 0.35, z, 1.5, 3.4, 1.3, ry, sc);
                V.dnReliefBand(x, y + 0.5, z, ry, 1.1, 2.2, sc);
                V.dnBannerPole(x, y, z, ry, 5.8, V.dCol(i === 3 ? V.DPAL.red : V.DPAL.turq));
              }
              continue;
            }
            V.vB('dEarth', x, y - 0.35, z, L / n + 0.06, 2.4, 0.75, ry, ec);
            V.vB('dEarth', x, y + 1.98, z, L / n + 0.1, 0.22, 0.88, ry, ed);
            BK_PAGE.dalabWall++;
          }
        }
      }, 3400, BK_IX_ON);

      /* 3. The Market Sanctuary Perimeter, Thresholds, Peace Ring & Truce Bell */
      {
        const Wm = BK_TOWN.frame.W, U = BK_TOWN.frame.U, N = BK_TOWN.frame.N, yawU = Math.atan2(U[0], U[1]), yawN = Math.atan2(N[0], N[1]);
        const cDark = V.xC(0x46484c), cCap = V.xC(0x948e82), cIron = V.xC(0x363432);
        const mkTruce = () => {
          V.TSTAT.cur = 'bk_market_truce/0';
          const corners = [[-40.2, -30.2], [40.2, -30.2], [40.2, 30.2], [-40.2, 30.2]];
          for (let s = 0; s < 4; s++) {
            const c0 = corners[s], c1 = corners[(s + 1) % 4], a = Wm(c0[0], c0[1]), b = Wm(c1[0], c1[1]);
            const dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz), ry = Math.atan2(dx, dz) + Math.PI / 2, n = Math.ceil(L / 3.2);
            for (let k = 0; k < n; k++) {
              const t = (k + 0.5) / n, mu = c0[0] + (c1[0] - c0[0]) * t, mv = c0[1] + (c1[1] - c0[1]) * t;
              if ((s % 2 === 0 && Math.abs(mu) < 5.8) || (s % 2 === 1 && Math.abs(mv) < 5.8)) continue;
              if (Math.hypot(Math.abs(mu) - 40.2, Math.abs(mv) - 30.2) < 1.4 || ((s % 2 === 0) && (Math.abs(Math.abs(mu) - 22.5) < 1.3))) continue;
              const x = a[0] + dx * t, z = a[1] + dz * t, y = terrainH(x, z);
              V.vB('vStone', x, y - 0.28, z, L / n + 0.05, 0.62, 0.62, ry, bkStone);
              V.vB('vStone', x, y + 0.34, z, L / n + 0.08, 0.1, 0.74, ry, cCap);
              BK_PAGE.truceKerb++;
            }
          }
          for (const [gu, gv, ry] of [[-40.2, 0, yawU], [40.2, 0, yawU], [0, -30.2, yawN], [0, 30.2, yawN]]) {
            const p = Wm(gu, gv), y = terrainH(p[0], p[1]);
            V.vB('vStone', p[0], y - 0.18, p[1], 9.2, 0.25, 1.55, ry + Math.PI / 2, cDark);
            V.vB('vStone', p[0], y + 0.07, p[1], 8.8, 0.03, 0.28, ry + Math.PI / 2, cCap);
          }
          const nr = 36, R = 7.4;
          for (let k = 0; k < nr; k++) {
            const ang = (k + 0.5) / nr * Math.PI * 2, cu = Math.cos(ang), sv = Math.sin(ang);
            if (Math.abs(cu) < 0.22 || Math.abs(sv) < 0.22) continue;
            const p = Wm(cu * R, sv * R), p2 = Wm(Math.cos(ang + 0.08) * R, Math.sin(ang + 0.08) * R), ry = Math.atan2(p2[0] - p[0], p2[1] - p[1]) + Math.PI / 2, y = terrainH(p[0], p[1]);
            V.vB('vStone', p[0], y - 0.25, p[1], 1.28, 0.72, 0.58, ry, bkStone);
            V.vB('vStone', p[0], y + 0.47, p[1], 1.34, 0.09, 0.68, ry, cCap);
            if (k % 2 === 0) {
              const bp = Wm(cu * (R - 1.05), sv * (R - 1.05)), by = terrainH(bp[0], bp[1]);
              V.vB('vStone', bp[0], by - 0.2, bp[1], 1.05, 0.56, 0.44, ry, cDark);
              V.vB('vWood', bp[0], by + 0.36, bp[1], 1.18, 0.07, 0.5, ry, bkWood);
            }
            BK_PAGE.truceKerb++;
          }
          const bf = Wm(-4.4, -2.6), by = terrainH(bf[0], bf[1]);
          V.vB('vStone', bf[0], by - 0.25, bf[1], 2.1, 0.52, 1.25, yawN, bkStone);
          for (const s of [-0.76, 0.76]) { const pp = Wm(-4.4 + s, -2.6); V.vPst('vPost', pp[0], by + 0.26, pp[1], 0.1, 2.85, bkWood); }
          V.vB('vWood', bf[0], by + 2.95, bf[1], 2.1, 0.16, 0.2, yawN, bkWood);
          V.vB('vWood', bf[0], by + 3.11, bf[1], 2.35, 0.1, 0.32, yawN, cCap);
          V.vPst('vIron', bf[0], by + 2.25, bf[1], 0.28, 0.48, V.xC(0xa67c38));
          V.vPst('vIron', bf[0], by + 2.18, bf[1], 0.36, 0.12, V.xC(0xb88c42));
          V.vPst('vIron', bf[0], by + 2.72, bf[1], 0.04, 0.25, cIron);
        };
        mkTruce.at = [0, 0];
        bkBakeVern('the Market truce ring', [], mkTruce, 2800, false);
      }
    }

    /* 4. Dalab's Stairhead Toll Post (6 revamped Dalab + DMOD buildings, hollow interiors ON by default!) + Gorge Stair */
    if (BK_RINGS) {
      bkBakeVern('Dalab\'s toll post and the stair', BK_TOLL, () => {
        V.TSTAT.cur = 'bk_stair/0';
        const S = BK_RINGS.stair.pts;
        for (let i = 0; i + 1 < S.length; i++) {
          const a = S[i], b = S[i + 1], L = Math.hypot(b[0] - a[0], b[1] - a[1]), ry = Math.atan2(b[0] - a[0], b[1] - a[1]), n = Math.max(1, Math.round(L / 1.4));
          for (let k = 0; k < n; k++) {
            const t = (k + 0.5) / n, x = a[0] + (b[0] - a[0]) * t, z = a[1] + (b[1] - a[1]) * t;
            V.vB('vStone', x, terrainH(x, z) - 0.35, z, BK_RINGS.stair.w, 0.5, 1.2, ry, bkStone);
            BK_PAGE.steps++;
          }
        }
        bkRails(S.map(p => [p[0] + 1.6, p[1]]), 4, 1.1, false);
      }, 3800, BK_IX_ON);
    }

    if (BK_IX_ON) {
      V.finishWalk();
      for (const u of V.units) BK_CUT_UNITS.push(u);
    }
  } else if (BK_IX_ON && typeof KDOOR !== 'undefined' && typeof KWALK !== 'undefined') {
    KDOOR.walk(KWALK);
    window._doorwaysCleared = KDOOR.clearDoorways(KWALK);
  }

  /* ---- Rift Rim Veiled-Rim Flora (`BK_FLORA`) ---- */
  if (typeof BK_FLORA !== 'undefined') {
    const F = BK_FLORA, B = F.BIO, ft0 = performance.now();
    const TILE = 64, CELL = 2, N = TILE / CELL, tiles = new Map();
    const mask = (x, z) => {
      const i = Math.floor(x / TILE), j = Math.floor(z / TILE), k = i + ',' + j;
      let t = tiles.get(k);
      if (!t) {
        t = new Float32Array(N * N);
        for (let b = 0; b < N; b++) for (let a = 0; a < N; a++) t[b * N + a] = bkBioMask(i * TILE + (a + 0.5) * CELL, j * TILE + (b + 0.5) * CELL);
        tiles.set(k, t);
      }
      const a = Math.min(N - 1, Math.floor((x - i * TILE) / CELL)), b = Math.min(N - 1, Math.floor((z - j * TILE) / CELL));
      return t[b * N + a];
    };
    const H = BK_RINGS ? (BK_RINGS.stairhead.site || { x: BK_RINGS.hoists[0].x, z: BK_RINGS.hoists[0].z }) : { x: 18000, z: -16000 };
    const bkWaterH = (x, z) => {
      const p = BK_GROUND.pondAt(x, z, 0);
      if (p) return p.level;
      const rn = BK_GROUND.river.near(x, z);
      return (rn && rn.d < rn.w * 0.5 + 1) ? rn.surf : -1e9;
    };
    try {
      B.init({
        tags: null, THREE, scene: W0, terrainH: (x, z) => terrainH(x, z), waterH: bkWaterH, mask, obstacles: [],
        ticks: fn => { FRAME_HOOKS.push((dt, now) => fn(dt, now / 1000)); },
        seed: 44140,
        origin: [[-1200, 150], [-500, 80], [0, 0], [600, -200], [1300, -500], [H.x, H.z]],
        center: [0, 0], fields: BK_FIELDS_FN,
        lod: { hero: 650, mid: 3600, far: 3800, floor: [420, 980] },
        windows: { water: [-2400, -2400, 2400, 2400] },
        eye: () => [camera.position.x, camera.position.y, camera.position.z],
        err: m => console.warn('blakhed flora: ' + m)
      });
      if (B.setSun) B.setSun([-0.5, 0.76, 0.52]);
      F.RRIM.biome('w'); F.RRIM.WIND = [-0.6, 0.8]; F.RRIM.AUTUMN = true;
      BK_FL.build = F.RRIM.build({ rim: 'w', R: 2250, quality: 0.58 });
      BK_FL.plantedSites = (F.plantSites && typeof BK_VERN !== 'undefined' && BK_VERN.plantings)
        ? F.plantSites(BK_VERN.plantings) : 0;
      BK_FL.bake = B.bake();
      if (B.setA2C && typeof renderer !== 'undefined') B.setA2C(renderer);
      if (B.lodTick) FRAME_HOOKS.push(() => B.lodTick(camera));
      if (B.impostorLook) B.impostorLook({ gain: 3.6, wrap: 1 });
      if (B.bakeImpostors && typeof renderer !== 'undefined') {
        try { B.bakeImpostors(renderer, { wait: 180 }); } catch (e) { reportErr('blakhed flora impostors: ' + ((e && e.message) || e)); }
      }
      if (B.IMP && B.IMP.readLights) FRAME_HOOKS.push(() => B.IMP.readLights());
      BK_FL.ok = true; BK_FL.tiles = tiles.size;
    } catch (e) { reportErr('blakhed flora: ' + ((e && e.stack) || e)); }
    BK_FL.ms = Math.round(performance.now() - ft0);
  }
  window._bkFlora = BK_FL;

  /* ---- Simulation Clock & State Stepper (`BK_LIFE`, zero stand-in citizen/fauna meshes) ---- */
  if (typeof bkStartLife === 'function') bkStartLife();

  /* ---- Frustum + Range Chunk Culling ---- */
  const bkFr = new THREE.Frustum(), bkPm = new THREE.Matrix4();
  FRAME_HOOKS.push(() => {
    camera.updateMatrixWorld();
    bkPm.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse);
    bkFr.setFromProjectionMatrix(bkPm);
    const P = camera.position;
    let shown = 0;
    for (const e of BK_GROUPS) {
      const d = P.distanceTo(e.sphere.center) - e.sphere.radius;
      const v = d < e.range && bkFr.intersectsSphere(e.sphere);
      e.G.visible = v;
      if (v) shown++;
    }
    window._chunksShown = shown;
  });

  const vernStats = typeof BK_VERN !== 'undefined' ? BK_VERN.stats() : { xa: null, da: null, instances: 0 };
  window._instances = vernStats.instances;
  window._chunks = BK_GROUPS.length;
  window._buildMs = Math.round(performance.now() - BK_B0);

  window._bkInteriors = {
    on: BK_IX_ON,
    fgFurn: BK_DRAW.furniture,
    fgDoors: BK_DRAW.doors,
    fgStairs: BK_DRAW.stairs.length,
    xaStairs: BK_XA_STAIRS.length,
    daStairs: BK_DA_STAIRS.length,
    cutUnits: BK_CUT_UNITS.length,
    xa: vernStats.xa,
    da: vernStats.da,
    tearsIx: BK_TEARS_LIST.filter(p => p.ix).length,
    dalabIx: BK_DALAB_LIST.filter(p => p.ix).length,
    tollIx: BK_TOLL.filter(p => p.ix).length
  };

  window._blakhed = Object.assign(window._blakhedPlan || {}, {
    drawn: BK_DRAW.recs,
    draws: BK_DRAW.draws,
    tris: BK_DRAW.tris,
    missing: BK_DRAW.missing,
    halls: BK_DRAW.halls,
    pieces: bkD(BK_DRAW.pieces, 0),
    hoists: BK_DRAW.hoists,
    lights: BK_DRAW.lights.length,
    errors: BK_DRAW.errors.concat(typeof BK_VERN !== 'undefined' ? BK_VERN.errors.slice(0, 5) : []),
    chunks: BK_GROUPS.length,
    page: BK_PAGE,
    interiors: window._bkInteriors,
    dalab: BK_DALAB_LIST.map(r => r.key),
    tears: BK_TEARS_LIST.map(r => r.key),
    toll: BK_TOLL.map(t => t.key),
    ddims: BK_PLAN && typeof BK_VERN !== 'undefined' ? Object.keys(BK_TOWN.DDIMS).map(k => {
      const D = BK_VERN.VERN.defs[k], X = BK_TOWN.DDIMS[k];
      return D ? [k, Math.abs(D.w - X[0]) < 0.01 && Math.abs(D.d - X[1]) < 0.01] : [k, false];
    }) : [],
    xdims: BK_PLAN && typeof BK_VERN !== 'undefined' ? Object.keys(BK_TOWN.XDIMS).map(k => {
      const D = BK_VERN.VERN.defs[k], X = BK_TOWN.XDIMS[k];
      return D ? [k, Math.abs(D.w - X[0]) < 0.01 && Math.abs(D.d - X[1]) < 0.01] : [k, false];
    }) : []
  });

  return W0;
};
