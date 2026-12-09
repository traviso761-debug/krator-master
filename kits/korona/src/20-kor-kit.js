// prefix: kor
/* ======================================================================
   kits/korona 20-kor-kit.js ([draw] — Shared Architectural & Acoustic Toolkit)
   Registers 'korona' onto ASSET_CULTURES, converts sRGB palettes to linear RGB
   (matching kits/beast-riders brmLin), and provides:
     - zero-Z-fight trimmed wall rings (korWalls, korRun) with real doorway/window portals
     - swung-open 3D door leaves + KDOOR registration (when KDOOR is present)
     - grounded plinths (min_y === 0.000), stairs, amphibious ramps & pile decks
     - 3D carved 6-tone Hām resonance groove bands (korHamBand — 0 alphabet letters!)
     - braided liana lashings, catenary wild-silk cables & spider-silk canopies
     - stone-weighted Hoar-Table cold-turf roofs & Toad-Men bundled-reed barrel vaults
   ====================================================================== */

if (typeof ASSET_CULTURES !== 'undefined' && ASSET_CULTURES.indexOf('korona') < 0) {
  ASSET_CULTURES.push('korona');
}
if (typeof ASSET_CULTURES !== 'undefined' && ASSET_CULTURES.indexOf('silkhead') < 0) {
  ASSET_CULTURES.push('silkhead');
}

function korLin(v) {
  return Array.isArray(v) ? v.map(korLin) : new THREE.Color(v).convertSRGBToLinear().getHex();
}

const KOR_SRGB = {
  // KT7 Tepui orthoquartzite, black crust, obsidian, coin-tree wood, liana & wild silk
  tepui: [0xc8947e, 0xbc8872, 0xd4a08a],
  tepuiPale: [0xdfd0c2, 0xd4c4b4],
  tepuiDark: [0x6e544c, 0x5c4640],
  blackCrust: [0x383536, 0x2e2b2d, 0x444042],
  mossLine: [0x4c6b3c, 0x3f5c32],
  obsidian: [0x1c2026, 0x16191f, 0x242930],
  pumice: [0x9e9a92, 0x8e8a82],
  coinWood: [0x78563a, 0x6a4a30, 0x866244],
  coinBark: [0x584230, 0x4c3828],
  liana: [0x5c5436, 0x4e472c, 0x6a6140],
  wildSilk: [0xeae2c8, 0xdfd5b8, 0xf2ebd6],
  basket: [0xd6c8a2, 0xc8ba94],
  pitcherCrim: [0x8e2834, 0x7a202b],
  pitcherDew: [0xc8d89a, 0xb6c888],
  laceWhite: [0xf0eee6, 0xe4e0d6],
  // K7 Hoar-Table (+3,825 m) cold-turf, sphagnum, frost-stone, black peat & orchil dye
  hoarStone: [0x8a8884, 0x7c7a76, 0x989690],
  hoarTurf: [0x58683e, 0x4c5c34, 0x647448],
  sphagnum: [0x8a7e44, 0x7a6c38],
  peat: [0x2c2420, 0x241d1a, 0x362c26],
  orchil: [0x7c2454, 0x6c1c48, 0x8e2e62],
  lichenGrey: [0xa8b09c, 0x98a28c],
  frostSlate: [0x646c72, 0x565e64],
  // K4/K5 Toad-Men inner-lake stilt piles, bundled reeds, cane mats & river clay
  pileWood: [0x4e3c2c, 0x423224, 0x5a4634],
  reedGold: [0xc4aa6a, 0xb69c5e, 0xd0b676],
  reedAged: [0x9a8452, 0x8c7848],
  caneMat: [0xd2bc84, 0xc6b078],
  lakeClay: [0x7c624c, 0x6e5642],
  algaeGreen: [0x3c5e3e, 0x325034],
  // KH6 Silkhead Guild Entrepôt ashlar, cedar, lacquer, spider-silk, bronze, jade & potash
  ashlar: [0xe4dccb, 0xd8cfc0, 0xede6d8],
  porphyry: [0x7c322e, 0x6e2a26],
  flagstone: [0xa8a296, 0x9a9488],
  plaster: [0xf0ebe0, 0xe6e0d4],
  cedar: [0x8a5c3a, 0x7c5032, 0x966642],
  lacquer: [0xb22a20, 0xa02218],
  bronze: [0xb08242, 0xa07438, 0xbe8e4c],
  verdigris: [0x4a8874, 0x3e7866],
  jade: [0x3c8666, 0x307658],
  lodestone: [0x34383e, 0x2a2e34],
  potash: [0xebe8e0, 0xdfdcd2],
  brine: [0x587e84, 0x4c7076],
  silkGold: [0xe2b648, 0xd4a83c],
  silkAmber: [0xd89834, 0xca8c2a],
  silkCrimson: [0xb4262a, 0xa21e22],
  silkTeal: [0x2c8a90, 0x247a80],
  terracotta: [0xb65c3c, 0xa65034],
  // Warm lantern & hearth cores (rendered on MeshStandardMaterial with emissive glow — zero Basic/Lambert!)
  lanternWarm: 0xf4c874,
  bioGlow: 0xa8e8b8,
  emberWarm: 0xe86a24
};

const KOR = {};
for (const k in KOR_SRGB) KOR[k] = korLin(KOR_SRGB[k]);

/* Material family pairs ('texFamily/renderFamily'): BOTH halves exist in kits/korona/materials.json
   AND kits/catalog/materials.json AND CATALOG_MATERIALS (0 unknown families anywhere). */
const KF = {
  tepui: 'stone',
  blackRock: 'slate/stone',
  corbel: 'brick/stone',
  flag: 'tile/stone',
  plaster: 'plaster',
  clay: 'clay/terracotta',
  terracotta: 'terracotta',
  ceramic: 'ceramic',
  obsidian: 'obsidian',
  jade: 'jade',
  lodestone: 'tgOre/stone',
  potash: 'tgCrystal/stone',
  carve: 'paint/stone',
  wood: 'wood',
  plank: 'plank/wood',
  timber: 'tgTimber/wood',
  cedar: 'mahogany/wood',
  lacquer: 'lacquer',
  bark: 'bark',
  rope: 'rope',
  lash: 'ropeTwist/rope',
  reed: 'reed',
  mat: 'wicker',
  thatch: 'thatch',
  turf: 'roof',
  silk: 'cloth',
  cable: 'linen/cloth',
  peat: 'ash/stone',
  moss: 'plant',
  lichen: 'fungus/leafy',
  orchil: 'leafy',
  bronze: 'bronze',
  verdigris: 'bronzePatina/bronze',
  bone: 'bone',
  hide: 'hide',
  wax: 'wax/ceramic'
};

function korCentre(F) {
  const c = (KOR_CENTRE[F.asset.key] || [])[F.variant || 0];
  if (c) F.shift(-c[0], -c[1]);
}

/* Emissive MeshStandardMaterial helper for lantern cores, hearths & smudge embers
   (avoids MeshBasicMaterial 'glow' and MeshLambertMaterial — 100% PBR MeshStandardMaterial) */
const _korEmissiveCache = new Map();
function korEmissiveMat(baseHex, emHex, emInt, fam) {
  const key = baseHex + '|' + emHex + '|' + emInt + '|' + fam;
  if (_korEmissiveCache.has(key)) return _korEmissiveCache.get(key);
  const m = mat(baseHex, fam || KF.wax).clone();
  m.emissive = new THREE.Color(emHex).convertSRGBToLinear();
  m.emissiveIntensity = emInt == null ? 0.65 : emInt;
  m.roughness = 0.42;
  m.userData = Object.assign({}, mat(baseHex, fam || KF.wax).userData);
  _korEmissiveCache.set(key, m);
  return m;
}

function korGlowBox(F, lx, ly, lz, w, h, d, ry2, baseHex, emHex, emInt, fam) {
  const c = Math.cos(F.ry), s = Math.sin(F.ry);
  const wx = F.x + lx * c + lz * s, wz = F.z - lx * s + lz * c;
  const m = new THREE.Mesh(
    new THREE.BoxGeometry(Math.max(w, 0.02), Math.max(h, 0.02), Math.max(d, 0.02)),
    korEmissiveMat(baseHex, emHex, emInt, fam || KF.wax)
  );
  m.position.set(wx, F.y + ly + h / 2, wz);
  m.rotation.y = F.ry + (ry2 || 0);
  return _add(m);
}

function korGlowCyl(F, lx, ly, lz, r, h, baseHex, emHex, emInt, fam) {
  const c = Math.cos(F.ry), s = Math.sin(F.ry);
  const wx = F.x + lx * c + lz * s, wz = F.z - lx * s + lz * c;
  const m = new THREE.Mesh(
    new THREE.CylinderGeometry(Math.max(r, 0.015), Math.max(r, 0.015), Math.max(h, 0.02), 10),
    korEmissiveMat(baseHex, emHex, emInt, fam || KF.wax)
  );
  m.position.set(wx, F.y + ly + h / 2, wz);
  return _add(m);
}

/* Grounded foundation plinth (min_y === 0.000) with optional front threshold steps */
function korPlinth(F, x0, x1, z0, z1, h, o) {
  o = o || {};
  const cx = (x0 + x1) / 2, cz = (z0 + z1) / 2, pad = o.pad == null ? 0.35 : o.pad;
  const rockCol = o.col == null ? KOR.blackCrust[0] : o.col;
  const rockFam = o.fam || KF.blackRock;
  const floorH = Math.min(0.06, h * 0.25);
  F.box(cx, 0, cz, (x1 - x0) + pad * 2, h - floorH, (z1 - z0) + pad * 2, 0, rockCol, rockFam);
  F.box(cx, h - floorH, cz, (x1 - x0) + pad * 0.6, floorH, (z1 - z0) + pad * 0.6, 0, o.topCol == null ? KOR.flagstone[0] : o.topCol, o.topFam || KF.flag);
  if (o.steps !== false && h > 0.22) {
    const n = Math.max(1, Math.ceil(h / 0.20));
    const sw = (o.stepW == null ? 2.0 : o.stepW), sx = o.stepX == null ? cx : o.stepX, run = (o.stepRun == null ? 0.34 : o.stepRun);
    for (let i = 0; i < n; i++) {
      const sh = h * (n - i) / n;
      F.box(sx, 0, z1 + pad + (i + 0.5) * run, sw, sh, run + 0.02, 0, rockCol, rockFam);
    }
  }
  return h;
}

/* Segmented wall run a -> b with rectangular doorway & window openings:
   openings: [{ at (metres from a), y0 (above y, default 0), w, h }] */
function korRun(F, ax, az, bx, bz, y, h, t, col, fam, openings) {
  const L = Math.hypot(bx - ax, bz - az);
  if (L < 0.04 || h < 0.04) return;
  const ux = (bx - ax) / L, uz = (bz - az) / L, ry = Math.atan2(-uz, ux);
  const seg = function (s0, s1, y0, hh) {
    if (s1 - s0 < 0.03 || hh < 0.03) return;
    const m = (s0 + s1) / 2;
    F.box(ax + ux * m, y + y0, az + uz * m, s1 - s0, hh, t, ry, col, fam);
  };
  const ops = (openings || [])
    .map(function (g) {
      const s0 = Math.max(0, g.at - g.w / 2), s1 = Math.min(L, g.at + g.w / 2);
      return { s0: s0, s1: s1, y0: g.y0 || 0, y1: Math.min(h, (g.y0 || 0) + g.h) };
    })
    .filter(function (g) { return g.s1 - g.s0 > 0.04; })
    .sort(function (p, q) { return p.s0 - q.s0; });
  let cur = 0;
  for (let i = 0; i < ops.length; i++) {
    const g = ops[i];
    if (g.s0 > cur) seg(cur, g.s0, 0, h);
    if (g.y0 > 0.03) seg(g.s0, g.s1, 0, g.y0);
    if (h - g.y1 > 0.03) seg(g.s0, g.s1, g.y1, h - g.y1);
    cur = Math.max(cur, g.s1);
  }
  if (cur < L) seg(cur, L, 0, h);
}

/* Four orthogonal walls round [x0..x1, z0..z1] with trimmed side walls (d - 2*t -> zero corner Z-fighting!),
   framed doorways/windows, swung-open 3D door leaves, and KDOOR record registration on F.doors */
function korWalls(F, x0, x1, z0, z1, y, h, o) {
  o = o || {};
  const t = o.t == null ? 0.34 : o.t;
  const col = o.col == null ? KOR.tepui[0] : o.col;
  const fam = o.fam || KF.tepui;
  const trimCol = o.trimCol == null ? KOR.blackCrust[0] : o.trimCol;
  const trimFam = o.trimFam || KF.blackRock;
  const leafCol = o.leafCol == null ? KOR.coinWood[0] : o.leafCol;
  const leafFam = o.leafFam || KF.plank;
  const sides = o.sides || 'fblr';
  const openings = o.openings || [];

  const defs = {
    f: { a: [x0, z1 - t / 2], b: [x1, z1 - t / 2], n: [0, -1], out: [0, 1] },
    b: { a: [x1, z0 + t / 2], b: [x0, z0 + t / 2], n: [0, 1], out: [0, -1] },
    /* Trim side walls by t at front & back so corners meet cleanly without coplanar overlap! */
    l: { a: [x0 + t / 2, z0 + t], b: [x0 + t / 2, z1 - t], n: [1, 0], out: [-1, 0] },
    r: { a: [x1 - t / 2, z1 - t], b: [x1 - t / 2, z0 + t], n: [-1, 0], out: [1, 0] }
  };

  for (let si = 0; si < sides.length; si++) {
    const sd = sides[si], S = defs[sd];
    if (!S) continue;
    const L = Math.hypot(S.b[0] - S.a[0], S.b[1] - S.a[1]);
    const ux = (S.b[0] - S.a[0]) / L, uz = (S.b[1] - S.a[1]) / L, ry = Math.atan2(-uz, ux);
    const sideOps = openings.filter(function (g) { return g.side === sd; }).map(function (g) {
      return {
        kind: g.kind || 'door',
        at: L / 2 + (g.at || 0),
        y0: g.y0 || 0,
        w: g.w == null ? 1.35 : g.w,
        h: g.h == null ? 2.2 : g.h,
        leaf: g.leaf !== false,
        ham: g.ham || null
      };
    });
    korRun(F, S.a[0], S.a[1], S.b[0], S.b[1], y, h, t, col, fam, sideOps);

    for (let gi = 0; gi < sideOps.length; gi++) {
      const g = sideOps[gi];
      const px = S.a[0] + ux * g.at, pz = S.a[1] + uz * g.at;
      /* Jambs & lintel proud by 4 cm */
      for (const e of [-1, 1]) {
        F.box(px + ux * e * (g.w / 2 + 0.09), y + g.y0, pz + uz * e * (g.w / 2 + 0.09), 0.18, g.h + 0.08, t + 0.08, ry, trimCol, trimFam);
      }
      F.box(px, y + g.y0 + g.h, pz, g.w + 0.44, 0.22, t + 0.12, ry, trimCol, trimFam);
      if (g.kind === 'win') {
        F.box(px, y + g.y0 - 0.09, pz, g.w + 0.36, 0.09, t + 0.14, ry, trimCol, trimFam);
        /* Wooden or stone mullion bars */
        const nMul = Math.max(1, Math.floor(g.w / 0.48));
        for (let mi = 1; mi <= nMul; mi++) {
          const mx = -g.w / 2 + (g.w * mi) / (nMul + 1);
          F.box(px + ux * mx, y + g.y0, pz + uz * mx, 0.05, g.h, 0.06, ry, leafCol, leafFam);
        }
      } else {
        /* Doorway: optional Hām carved lintel + swung-open leaf (74 deg inward, keeping passage 100% clear) */
        if (g.ham) {
          korHamBand(F, px + S.out[0] * (t / 2 + 0.065), y + g.y0 + g.h + 0.02, pz + S.out[1] * (t / 2 + 0.065), g.w + 0.3, 0.18, ry, g.ham);
        }
        if (g.leaf) {
          const ang = 1.28;
          const hx = px - ux * (g.w / 2 - 0.03) + S.n[0] * (t / 2 + 0.02);
          const hz = pz - uz * (g.w / 2 - 0.03) + S.n[1] * (t / 2 + 0.02);
          const dx = ux * Math.cos(ang) + S.n[0] * Math.sin(ang);
          const dz = uz * Math.cos(ang) + S.n[1] * Math.sin(ang);
          const lw = Math.min(g.w * 0.88, 1.25);
          F.box(hx + dx * lw / 2, y + g.y0 + 0.02, hz + dz * lw / 2, lw, g.h - 0.06, 0.065, Math.atan2(-dz, dx), leafCol, leafFam);
        }
        (F.doors || (F.doors = [])).push({
          side: sd, x: +px.toFixed(3), y: +(y + g.y0).toFixed(3), z: +pz.toFixed(3),
          w: g.w, h: g.h, ry: +ry.toFixed(4)
        });
      }
    }
  }
}

/* 3D Carved Six-Tone Hām Resonance Groove Frieze / Plaque (0 alphabet letters!)
   Draws a recessed dark quartzite/obsidian tablet with the moss horizon ridge, pitched
   syllable tone bars (6 tones), vowel-colour cupules, nasal hooks & vertical stop notches. */
function korHamBand(F, cx, y0, cz, w, h, ry, phrase, o) {
  o = o || {};
  const parsed = korHamParse(phrase || 'Sōn ko, pí no ko.');
  const items = parsed.items;
  const nx = -Math.sin(ry || 0), nz = Math.cos(ry || 0); // local +z outward normal of rotated box
  const ux = Math.cos(ry || 0), uz = -Math.sin(ry || 0); // local +x tangent along band
  const backCol = o.backCol == null ? KOR.blackCrust[1] : o.backCol;
  const backFam = o.backFam || KF.carve;
  const grooveCol = o.grooveCol == null ? KOR.tepuiPale[0] : o.grooveCol;
  const mossCol = o.mossCol == null ? KOR.mossLine[0] : o.mossCol;

  /* Backing recessed stone strip */
  F.box(cx, y0, cz, w, h, 0.05, ry, backCol, backFam);
  /* Continuous central moss horizon line */
  const yc = y0 + h * 0.5;
  F.box(cx + nx * 0.028, yc - 0.012, cz + nz * 0.028, w * 0.94, 0.024, 0.025, ry, mossCol, KF.moss);

  /* Lay out syllables along [-0.44*w .. +0.44*w] */
  let units = 0;
  for (let i = 0; i < items.length; i++) {
    units += items[i].kind === 'syll' ? 1.0 : items[i].kind === 'gap' ? 0.45 : 0.35;
  }
  const scaleU = (w * 0.88) / Math.max(units, 1);
  let cur = -w * 0.44;
  for (let i = 0; i < items.length; i++) {
    const it = items[i];
    const span = (it.kind === 'syll' ? 1.0 : it.kind === 'gap' ? 0.45 : 0.35) * scaleU;
    const mid = cur + span * 0.5;
    if (it.kind === 'stop' || it.kind === 'pause') {
      const nh = it.kind === 'stop' ? h * 0.72 : h * 0.38;
      F.box(cx + ux * mid + nx * 0.032, yc - nh / 2, cz + uz * mid + nz * 0.032, Math.max(0.024, span * 0.32), nh, 0.03, ry, grooveCol, KF.tepui);
    } else if (it.kind === 'syll') {
      const s0 = cur + span * 0.1, s1 = cur + span * 0.86;
      const ay = yc + it.y0 * h * 0.78, by = yc + it.y1 * h * 0.78;
      F.beam(
        cx + ux * s0 + nx * 0.034, ay, cz + uz * s0 + nz * 0.034,
        cx + ux * s1 + nx * 0.034, by, cz + uz * s1 + nz * 0.034,
        Math.max(0.026, h * 0.11), 0.03, grooveCol, KF.tepui
      );
      /* Vowel colour cupules */
      for (let di = 0; di < it.dots.length; di++) {
        const dt = it.dots[di], ds = s0 + (s1 - s0) * dt[0];
        const dy = ay + (by - ay) * dt[0] + dt[1] * h * 0.16;
        F.box(cx + ux * ds + nx * 0.036, dy - 0.016, cz + uz * ds + nz * 0.036, 0.032, 0.032, 0.028, ry, grooveCol, KF.tepui);
      }
      /* Closing nasal hook (m / n) */
      if (it.nasal) {
        F.box(cx + ux * (s1 + span * 0.06) + nx * 0.034, by - h * 0.16, cz + uz * (s1 + span * 0.06) + nz * 0.034, 0.026, h * 0.16, 0.028, ry, grooveCol, KF.tepui);
      }
    }
    cur += span;
  }
}

/* Braided liana collar-lashing ring round a timber post or beam joint (zero metal!) */
function korLianaWrap(F, x, y, z, r, h, col) {
  const n = Math.max(2, Math.round((h || 0.18) / 0.055));
  const c = col == null ? KOR.liana[0] : col;
  for (let i = 0; i < n; i++) {
    F.cyl(x, y + i * 0.055, z, r + 0.022, 0.042, 0, i % 2 ? shade(c, 0.08) : c, KF.lash);
  }
}

/* Catenary rope/cable between two 3D points A and B with sag `sag` */
function korCatenary(F, A, B, sag, r, col, fam, segs) {
  const n = segs || 10, pts = [];
  for (let i = 0; i <= n; i++) {
    const t = i / n;
    pts.push([
      A[0] + (B[0] - A[0]) * t,
      A[1] + (B[1] - A[1]) * t - 4 * sag * t * (1 - t),
      A[2] + (B[2] - A[2]) * t
    ]);
  }
  F.tube(pts, r || 0.035, col == null ? KOR.wildSilk[0] : col, fam || KF.cable, { seg: 6 });
  return pts;
}

/* Tensioned catenary spider-silk / wild-silk canopy sheet over [x0..x1, z0..z1] */
function korSilkCanopy(F, x0, x1, z0, z1, yCorner, sag, col, fam, o) {
  o = o || {};
  const nu = (o.nu == null ? 8 : o.nu), nv = (o.nv == null ? 8 : o.nv);
  const c = Math.cos(F.ry), s = Math.sin(F.ry);
  const lift = o.ridgeLift || 0;
  const geo = _surfGeo(nu, nv, function (u, v) {
    const lx = x0 + (x1 - x0) * u, lz = z0 + (z1 - z0) * v;
    const dip = sag * 4 * u * (1 - u) * 0.55 + sag * 4 * v * (1 - v) * 0.65;
    const ridge = lift * Math.sin(Math.PI * u) * Math.sin(Math.PI * v);
    const ly = yCorner - dip + ridge;
    return [F.x + lx * c + lz * s, F.y + ly, F.z - lx * s + lz * c];
  }, false);
  /* Assign clean planar UVs for detailize() */
  const pos = geo.attributes.position, uv = new Float32Array(pos.count * 2);
  for (let j = 0; j <= nv; j++) {
    for (let i = 0; i <= nu; i++) {
      const k = (j * (nu + 1) + i) * 2;
      uv[k] = i / nu * ((x1 - x0) / 1.4);
      uv[k + 1] = j / nv * ((z1 - z0) / 1.4);
    }
  }
  geo.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
  const m = new THREE.Mesh(geo, _matDbl(col == null ? KOR.wildSilk[0] : col, fam || KF.silk));
  return _add(m);
}

/* Stone-weighted K7 Hoar-Table insulated cold-turf hip roof */
function korTurfRoof(F, cx, y, cz, w, rise, d, o) {
  o = o || {};
  /* Timber eave plate + thick turf hip + sphagnum ridge cap + liana-tied wind-stones */
  F.box(cx, y - 0.14, cz, w + 0.12, 0.16, d + 0.12, 0, KOR.hoarStone[1], KF.corbel);
  F.hipRoof(cx, y, cz, w + 0.5, rise, d + 0.5, 0, o.col == null ? KOR.hoarTurf[0] : o.col, KF.turf);
  const alongX = w >= d, rLen = Math.max(0.6, Math.abs(w - d));
  F.box(cx, y + rise - 0.12, cz, alongX ? rLen : 0.55, 0.2, alongX ? 0.55 : rLen, 0, KOR.sphagnum[0], KF.moss);
  /* Tied quartzite wind-ballast stones along eaves */
  const nS = Math.max(3, Math.round((alongX ? w : d) / 1.8));
  for (let i = 0; i < nS; i++) {
    const t = (i + 0.5) / nS - 0.5;
    for (const sgn of [-1, 1]) {
      const sx = alongX ? cx + t * (w - 0.6) : cx + sgn * (w * 0.44);
      const sz = alongX ? cz + sgn * (d * 0.44) : cz + t * (d - 0.6);
      F.box(sx, y + 0.08, sz, 0.34, 0.2, 0.34, 0.2 * i, KOR.hoarStone[0], KF.tepui);
    }
  }
}

/* Toad-Men K4/K5 arched bundled-reed barrel vault (Mudhif-style ribbed arch roof) */
function korReedVault(F, cx, y0, cz, w, lenZ, archH, nRibs) {
  const hw = w / 2, hl = lenZ / 2, ribs = nRibs || 5;
  const segs = 12;
  /* Continuous woven reed-mat barrel shell */
  const c = Math.cos(F.ry), s = Math.sin(F.ry);
  const geo = _surfGeo(segs, ribs * 2, function (u, v) {
    const th = Math.PI * u; // 0..PI from +x eave over crown to -x eave
    const lx = cx + Math.cos(th) * hw;
    const ly = y0 + Math.sin(th) * archH;
    const lz = cz - hl + lenZ * v;
    return [F.x + lx * c + lz * s, F.y + ly, F.z - lx * s + lz * c];
  }, false);
  const pos = geo.attributes.position, uv = new Float32Array(pos.count * 2);
  for (let j = 0; j <= ribs * 2; j++) {
    for (let i = 0; i <= segs; i++) {
      const k = (j * (segs + 1) + i) * 2;
      uv[k] = (i / segs) * (w * 1.1);
      uv[k + 1] = (j / (ribs * 2)) * (lenZ / 1.2);
    }
  }
  geo.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
  _add(new THREE.Mesh(geo, _matDbl(KOR.reedGold[0], KF.thatch)));

  /* Thick bundled-reed structural arch ribs bound with liana rings */
  for (let r = 0; r < ribs; r++) {
    const rz = cz - hl + (r / Math.max(1, ribs - 1)) * lenZ;
    const pts = [];
    for (let i = 0; i <= 10; i++) {
      const th = Math.PI * (i / 10);
      pts.push([cx + Math.cos(th) * (hw + 0.09), y0 + Math.sin(th) * (archH + 0.09), rz]);
    }
    F.tube(pts, 0.16, r % 2 ? KOR.reedGold[1] : KOR.reedGold[0], KF.reed, { seg: 8 });
  }
  /* Crown ridge reed bundle */
  F.rod(cx, y0 + archH + 0.12, cz - hl - 0.35, cx, y0 + archH + 0.12, cz + hl + 0.35, 0.15, KOR.reedAged[0], KF.reed);
}

/* Grounded hardwood stilt-pile deck (min_y === 0.000) with diagonal liana cross-bracing */
function korPileDeck(F, x0, x1, z0, z1, deckY, nx, nz, o) {
  o = o || {};
  const rPile = (o.r == null ? 0.16 : o.r);
  for (let ix = 0; ix < nx; ix++) {
    const px = x0 + (nx === 1 ? (x1 - x0) / 2 : (ix / (nx - 1)) * (x1 - x0));
    for (let iz = 0; iz < nz; iz++) {
      const pz = z0 + (nz === 1 ? (z1 - z0) / 2 : (iz / (nz - 1)) * (z1 - z0));
      /* Silt stone pad at y=0 so min_y === 0.000 */
      F.cyl(px, 0, pz, rPile * 1.38, 0.12, 0, KOR.blackCrust[0], KF.blackRock);
      /* Water-line algae darkening at pile base + upper hardwood shaft */
      F.cyl(px, 0.12, pz, rPile, Math.min(0.65, deckY * 0.4), 0, KOR.algaeGreen[0], KF.bark);
      F.cyl(px, 0.12, pz, rPile * 0.96, deckY - 0.24, 0, KOR.pileWood[0], KF.bark);
      korLianaWrap(F, px, deckY - 0.38, pz, rPile, 0.16);
    }
  }
  /* Diagonal cross-braces on outer pile bays */
  if (deckY > 1.0 && nx >= 2 && nz >= 2) {
    F.rod(x0, 0.25, z0, x1, deckY - 0.28, z0, 0.065, KOR.pileWood[1], KF.timber);
    F.rod(x1, 0.25, z0, x0, deckY - 0.28, z0, 0.065, KOR.pileWood[1], KF.timber);
    F.rod(x0, 0.25, z1, x0, deckY - 0.28, z0, 0.065, KOR.pileWood[1], KF.timber);
    F.rod(x1, 0.25, z1, x1, deckY - 0.28, z0, 0.065, KOR.pileWood[1], KF.timber);
  }
  /* Bearer joists + plank & woven-cane deck */
  for (let iz = 0; iz < nz; iz++) {
    const pz = z0 + (nz === 1 ? (z1 - z0) / 2 : (iz / (nz - 1)) * (z1 - z0));
    F.beam(x0 - 0.2, deckY - 0.18, pz, x1 + 0.2, deckY - 0.18, pz, 0.18, 0.2, KOR.pileWood[0], KF.timber);
  }
  const cx = (x0 + x1) / 2, cz = (z0 + z1) / 2;
  F.box(cx, deckY - 0.1, cz, (x1 - x0) + 0.4, 0.1, (z1 - z0) + 0.4, 0, o.deckCol == null ? KOR.coinWood[1] : o.deckCol, KF.plank);
}

/* Walkable stepped timber/reed boarding ramp rising from (x, 0, zFoot) to (x, deckY, zTop) */
function korBoardingRamp(F, cx, zFoot, zTop, deckY, w, o) {
  o = o || {};
  const col = o.col == null ? KOR.pileWood[0] : o.col;
  /* Grounded stone threshold block at y = 0 */
  F.box(cx, 0, zFoot, w + 0.24, 0.14, 0.48, 0, KOR.blackCrust[0], KF.blackRock);
  for (const s of [-1, 1]) {
    F.beam(cx + s * (w / 2 - 0.08), 0.1, zFoot, cx + s * (w / 2 - 0.08), deckY - 0.06, zTop, 0.14, 0.18, col, KF.timber);
    /* Handrail posts + liana rope rail */
    F.cyl(cx + s * (w / 2 - 0.06), 0, zFoot, 0.065, 0.98, 0, col, KF.timber);
    F.cyl(cx + s * (w / 2 - 0.06), deckY - 0.1, zTop, 0.065, 0.98, 0, col, KF.timber);
    korCatenary(F, [cx + s * (w / 2 - 0.06), 0.92, zFoot], [cx + s * (w / 2 - 0.06), deckY + 0.82, zTop], 0.08, 0.03, KOR.liana[0], KF.rope, 6);
  }
  const steps = Math.max(4, Math.ceil(deckY / 0.19));
  for (let i = 0; i < steps; i++) {
    const t = (i + 0.5) / steps;
    const sy = 0.08 + (deckY - 0.12) * t;
    const sz = zFoot + (zTop - zFoot) * t;
    F.box(cx, sy, sz, w - 0.12, 0.08, Math.abs(zTop - zFoot) / steps + 0.04, 0, KOR.coinWood[0], KF.plank);
  }
}

/* Straight stone-and-timber exterior flight rising along X or Z from y0 to y1 */
function korStairFlight(F, ax, az, bx, bz, y0, y1, w, o) {
  o = o || {};
  const L = Math.hypot(bx - ax, bz - az), ux = (bx - ax) / L, uz = (bz - az) / L, ry = Math.atan2(-uz, ux);
  const nx = -uz, nz = ux;
  const n = Math.max(4, Math.ceil((y1 - y0) / 0.21));
  const tread = L / n, rise = (y1 - y0) / n;
  for (let i = 0; i < n; i++) {
    const m = (i + 0.5) * tread;
    const topY = y0 + (i + 1) * rise;
    if (o.solid) {
      F.box(ax + ux * m, y0, az + uz * m, tread + 0.02, topY - y0, w, ry, o.col == null ? KOR.ashlar[1] : o.col, o.fam || KF.corbel);
    } else {
      F.box(ax + ux * m, topY - 0.08, az + uz * m, tread + 0.04, 0.08, w, ry, o.col == null ? KOR.cedar[0] : o.col, o.fam || KF.plank);
    }
  }
  if (!o.solid) {
    for (const s of [-1, 1]) {
      const ox = nx * s * (w / 2 - 0.07), oz = nz * s * (w / 2 - 0.07);
      F.beam(ax + ox, y0 + 0.06, az + oz, bx + ox, y1 - 0.06, bz + oz, 0.12, 0.18, KOR.cedar[1], KF.timber);
    }
  }
}

/* Hanging oiled wild-silk or lace-pitcher lantern (metalFree=true for KT7/Toad-Men; bronze cap for KH6) */
function korLantern(F, x, yTop, z, drop, o) {
  o = o || {};
  const metalFree = o.metalFree !== false;
  const capCol = metalFree ? KOR.coinWood[1] : KOR.bronze[0];
  const capFam = metalFree ? KF.wood : KF.bronze;
  const bodyH = (o.h == null ? 0.42 : o.h), bodyR = (o.r == null ? 0.16 : o.r);
  const yBot = yTop - drop;
  F.rod(x, yTop, z, x, yBot + bodyH + 0.06, z, 0.018, KOR.wildSilk[0], KF.rope);
  F.cone(x, yBot + bodyH, z, bodyR * 1.28, 0.12, 0, capCol, capFam);
  korGlowCyl(F, x, yBot + 0.06, z, bodyR, bodyH - 0.06, o.bio ? KOR.laceWhite[0] : KOR.wildSilk[0], o.bio ? 0x8ef0b4 : 0xffbe5c, 0.72, KF.wax);
  F.cyl(x, yBot, z, bodyR * 0.85, 0.06, 0, capCol, capFam);
}
