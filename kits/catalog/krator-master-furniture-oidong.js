/* ======================================================================
   Oidong furniture: the Order of Historians at Longsong (the Oidong valley), and the Order's houses
   elsewhere (the chapterhouses, the Keepwell monastery). Ported 2026-12-07 from the Godot-only GLB
   builders (the owner: "move oidong furniture to shared catalog"), so three.js pages and the
   catalog -> Godot export path can place them:
     godot/tools/build_longsong_world_props.py   the operations, affairs, economy and trade kits
     godot/tools/build_longsong_centerpieces.py  the Krator map table, the seal pedestal and one seal plaque
     godot/tools/build_xanadu_oidong_trailside_kit.py  the Zen triad and mani wall, the courier relay stele,
                                                 the quiet-vault stele, the paper-drying boards (outdoor)
   Each piece keeps its builder's footprint (w x d x h) and parts; the GLBs' Pivot_* and Socket_* nodes are
   drawn here as static geometry in their rest pose (the bell hangs, the needle points up, the pendulum
   is at rest), and two pieces the GLB drew with their working face hidden inside a solid block (the
   anomaly meter's dial behind its entablature, the radio console's tube bay and the cipher desk's
   pigeonholes inside solid boxes) are hollowed so the parts show. The radio console and cipher desk
   faced -X in Godot; here, as every catalog piece, their front is +Z.
   Script: the Order writes Xanadui (the Sound-Grid aksaras, lore/tongues-of-krator.html "Xanadui") on
   labels, banners and steles, and its book hand (rounded joined lines, never legible English here)
   with the evidence marks in the margin: seen (a ringed dot), said (a broken ring), inferred (a
   triangle). Pre-Cataclysm English stencils appear ONLY on the salvaged radio faceplates (FREQ, GAIN,
   TX, RX), beside a taped Xanadui callsign; the anomaly dial, the procrastinator's tag and the seal
   plaque, which carried English in the GLBs, carry Xanadui and ticks only.
   NOT PORTED (not furniture, or another kit's domain): the 14 m radio aerial mast, the diplomatic
   pavilion, the cart-yard bay, the pilgrim tent (kits/tents), the Procrastinator wheel, the cham stage,
   the Shingkha Geomancers' lodge (buildings and set-pieces); the woodblock press and the hall-of-hours
   water clock: use the catalog's xanadu_common_press and xanadu_common_water_clock.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('oidong', { name: 'Oidong (the Order of Historians at Longsong)', pack: 'xanadu',
  influences: 'Tibetan monastic joinery and Xanadu lacquer; the Order of Historians\' instruments, salvaged Ancient radio and brass horology; Japanese and Tibetan stone gardens',
  materials: 'mahogany, rosewood, walnut, cedar, teak and larch; crimson and Order-blue lacquer; polished brass, cast bronze, spun copper, paktong, lead; granite, basalt, travertine, obsidian, slate; bakelite, quartz glass; saffron and crimson silk, parchment, wax, yak butter, hemp rope, bamboo',
  palette: {
    timberMahogany: 0x703824, rosewood: 0x61291f, timberWalnut: 0x754f30, timberCedar: 0x9e6b40, timberTeak: 0x8a5a32,
    larch: 0x8c6a48, timberPale: 0xc9a878, lacquerCrimson: 0xa81f1c, lacquerBlue: 0x1f3f78,
    lacquerGold: 0xcc9a26, lacquerAzure: 0x2460a4, lacquerViolet: 0x603080,
    brass: 0xe0b047, gilt: 0xd8b040, bronze: 0xb87a3d, bronzeVerdigris: 0x5a9a84, copper: 0xd67340,
    iron: 0x5c636b, paktong: 0xadbdc2, lead: 0x6e7276,
    granite: 0x8f8c87, graniteMoss: 0x7c8470, basaltDark: 0x3d4047, travertine: 0xd1c2a3, gravelWhite: 0xe0ddd2,
    sand: 0xcfc2a0, slate: 0x4a5058, obsidian: 0x1c1a22, porcelainBlue: 0xe8eef4, bakelite: 0x29211f, quartz: 0xc2ebf5,
    dialCream: 0xece4ce, glowEmber: 0xff7a1f, glowButter: 0xffc847, glowAmber: 0xff6b24, glowTeal: 0x5ce0c8,
    silkSaffron: 0xe69424, silkCrimson: 0xbd2429, silkTurquoise: 0x29a8b8, carpetSaffron: 0xd67024,
    paperParchment: 0xe6d4ab, paperWet: 0xeeeee4, pulpSlurry: 0xe4e2d6, ink: 0x2a1a16, inkCrimson: 0x8a2220,
    waxRed: 0xc22924, ghee: 0xf0d16b, ropeHemp: 0xbd9961, bambooCulm: 0x9aa05a, leather: 0x6b4026,
    mapSea: 0x2c5a6e, mapLand: 0x9c8a5c, mapHigh: 0xb8a888, mapRim: 0x6e5e48, mapLake: 0x4a8aa0
  } });
/* END PALETTE */

/* ---------------------------------------------------------------- helpers (all through F)
   The GLB builders give a box or cylinder by its CENTRE; the catalog's F.box and F.cyl stand on their bottom.
   oif_bx / oif_cy take the builder's centre so each part ports line for line. */
function oif_bx(F, cx, cy, cz, w, h, d, c, fam, ry) { F.box(cx, cy - h / 2, cz, w, h, d, ry == null ? 0 : ry, c, fam); }
/* an upright turned cylinder, tapered r0 (bottom) to r1 (top), centred at cy; closed both ends */
function oif_cy(F, cx, cy, cz, r0, r1, h, c, fam, nu) {
  F.lathe(cx, cy - h / 2, cz, [[0, 0], [r0, 0], [r1, h], [0, h]], 0, c, fam, { nu: nu == null ? 14 : nu, nv: 3 });
}
/* a ring (the builders' torus): centre, major radius R, tube r; axis 'y' lies flat, 'z' faces +z, 'x' faces +x */
function oif_ring(F, cx, cy, cz, R, r, axis, c, fam, n, a0, a1, seg) {
  n = n == null ? 20 : n; a0 = a0 == null ? 0 : a0; a1 = a1 == null ? F.TAU : a1;
  const pts = [];
  for (let i = 0; i <= n; i++) {
    const a = a0 + (a1 - a0) * i / n, u = Math.cos(a) * R, v = Math.sin(a) * R;
    pts.push(axis === 'y' ? [cx + u, cy, cz + v] : axis === 'x' ? [cx, cy + v, cz + u] : [cx + u, cy + v, cz]);
  }
  F.tube(pts, r, c, fam, { seg: seg == null ? 6 : seg });
}
/* a tapered rod from a to b (radius r0 at a, r1 at b) */
function oif_taper(F, a, b, r0, r1, c, fam, seg) {
  F.tube([a, b], t => r0 + (r1 - r0) * t, c, fam, { seg: seg == null ? 10 : seg });
}
/* a drum lying along an axis ('x' or 'z'): an open tube and a disc at each end (a flat cone 1 mm deep) */
function oif_drum(F, cx, cy, cz, r, len, axis, c, fam, seg) {
  const s = seg == null ? 16 : seg, h = len / 2;
  const P = t => axis === 'x' ? [cx + t, cy, cz] : [cx, cy, cz + t];
  F.tube([P(-h), P(h)], r, c, fam, { seg: s });
  F.tube([P(h - 0.001), P(h)], (t, i) => i ? r : 0.004, c, fam, { seg: s });
  F.tube([P(-h + 0.001), P(-h)], (t, i) => i ? r : 0.004, c, fam, { seg: s });
}
/* a slab tilted about x: centre c, height h along the tilt, w across, d thick; tilt > 0 leans its top toward +z */
function oif_tilt(F, cx, cy, cz, w, h, d, tilt, c, fam) {
  const uy = Math.cos(tilt) * h / 2, uz = Math.sin(tilt) * h / 2;
  F.beam(cx, cy - uy, cz - uz, cx, cy + uy, cz + uz, w, d, c, fam);
}

/* ---------------------------------------------------------------- the Order's scripts (canvas painters)
   Xanadui Sound-Grid aksaras as the Longsong builders draw them (one 64 x 88 cell per syllable, SVG-like
   strokes: M, L, Q); the vowel signs and the retroflex hook; the 8-spoked wheel that closes a line. */
const OIF_XC = {
  k: 'M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38 Q56 41 52 46', g: 'M6 64 L26 22 L50 64 M18 22 L36 22',
  q: 'M12 22 L12 62 L46 62 L46 36 Q46 24 34 28 L22 40', x: 'M8 22 L48 64 M48 22 Q20 34 16 62',
  c: 'M48 22 L20 22 Q10 22 10 34 L10 50 Q10 62 22 62 L48 62 M30 62 L30 38', t: 'M10 22 L46 22 M28 22 L28 50 Q28 62 40 62 Q50 60 48 50',
  d: 'M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62', n: 'M6 62 L50 62 M28 62 L28 22 L16 22',
  p: 'M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22', b: 'M12 22 L48 22 L48 62 L12 62 L12 22 M12 22 L4 14',
  m: 'M8 22 Q28 70 50 22 M28 48 L28 62 M12 62 L44 62', y: 'M8 22 Q8 44 28 44 Q48 44 48 22 M28 22 L28 62',
  r: 'M38 16 Q14 30 28 42 Q42 54 22 66', l: 'M10 22 L10 50 Q10 62 22 62 L48 62 L48 40',
  sh: 'M6 62 L26 22 L48 62 M14 46 L40 46 M26 22 L26 12', s: 'M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22 M46 40 L18 40'
};
const OIF_XV = { aa: 'M50 22 L58 22 L58 38', i: 'M24 18 Q28 4 42 10', ii: 'M14 16 Q26 0 44 8 L48 16', u: 'M28 66 L28 78 L38 78',
  e: 'M20 18 L12 8', o: 'M20 18 L12 8 M50 22 L58 22 L58 38' };
const OIF_RET = 'M14 22 Q4 16 8 8 L16 6';
function oif_path(g, d, tx, ty, sc) {
  const t = d.match(/[MLQ]|-?\d+(?:\.\d+)?/g) || [];
  let i = 0;
  g.beginPath();
  while (i < t.length) {
    const op = t[i];
    if (op === 'M') { g.moveTo(tx + t[i + 1] * sc, ty + t[i + 2] * sc); i += 3; }
    else if (op === 'L') { g.lineTo(tx + t[i + 1] * sc, ty + t[i + 2] * sc); i += 3; }
    else if (op === 'Q') { g.quadraticCurveTo(tx + t[i + 1] * sc, ty + t[i + 2] * sc, tx + t[i + 3] * sc, ty + t[i + 4] * sc); i += 5; }
    else i++;
  }
  g.stroke();
}
function oif_wheel(g, cx, cy, r, ink, lw) {
  g.strokeStyle = ink; g.lineWidth = lw; g.lineCap = 'round';
  g.beginPath(); g.arc(cx, cy, r, 0, Math.PI * 2); g.stroke();
  g.beginPath(); g.arc(cx, cy, r * 0.28, 0, Math.PI * 2); g.stroke();
  for (let k = 0; k < 8; k++) {
    const a = k * Math.PI / 4;
    g.beginPath(); g.moveTo(cx + Math.cos(a) * r * 0.28, cy + Math.sin(a) * r * 0.28); g.lineTo(cx + Math.cos(a) * r, cy + Math.sin(a) * r); g.stroke();
  }
}
/* a row of syllables: seq = [[consonant, vowel or null, retroflex], ...]; x0, y0 its top left, cell its height */
function oif_row(g, seq, x0, y0, cell, ink, lw, wheel) {
  const sc = cell / 88;
  let cx = x0;
  g.strokeStyle = ink; g.lineCap = 'round'; g.lineJoin = 'round';
  for (const [k, v, ret] of seq) {
    g.lineWidth = lw; oif_path(g, OIF_XC[k] || OIF_XC.k, cx, y0, sc);
    g.lineWidth = Math.max(1, lw - 1);
    if (ret) oif_path(g, OIF_RET, cx, y0, sc);
    if (v && OIF_XV[v]) oif_path(g, OIF_XV[v], cx, y0, sc);
    else if (!v) oif_path(g, 'M46 68 L56 80', cx, y0, sc);
    cx += 58 * sc;
  }
  if (wheel) { const r = cell * 0.24; oif_wheel(g, cx + r + 4, y0 + cell * 0.45, r, ink, Math.max(1, lw - 1)); cx += 2 * r + 12; }
  return cx;
}
/* the evidence marks of the Order's margins (lore: seen, said, inferred) */
function oif_mark(g, kind, cx, cy, r, ink, lw) {
  g.strokeStyle = ink; g.fillStyle = ink; g.lineWidth = lw;
  if (kind === 'seen') { g.beginPath(); g.arc(cx, cy, r, 0, Math.PI * 2); g.stroke(); g.beginPath(); g.arc(cx, cy, r * 0.4, 0, Math.PI * 2); g.fill(); }
  else if (kind === 'said') { for (let a = 0; a < 8; a++) { g.beginPath(); g.arc(cx, cy, r, a * Math.PI / 4, a * Math.PI / 4 + 0.45); g.stroke(); } }
  else { g.beginPath(); g.moveTo(cx, cy - r); g.lineTo(cx + r * 0.95, cy + r * 0.82); g.lineTo(cx - r * 0.95, cy + r * 0.82); g.closePath(); g.stroke(); }
}
/* the Order's book hand: rounded joined loops along ruled lines (a copyist's run, not legible words), each line
   closed by an evidence mark in the margin; k picks the run (integer arithmetic, so the page is the same everywhere) */
function oif_hand(g, x, y, w, h, lines, ink, mark, k) {
  const lh = h / lines, MK = ['seen', 'said', 'inferred'];
  let s = (k * 7919 + 17) >>> 0;
  const nx = () => { s = (Math.imul(s, 1103515245) + 12345) >>> 0; return (s >>> 8) / 16777216; };
  g.strokeStyle = ink; g.lineWidth = Math.max(1, lh * 0.08); g.lineCap = 'round'; g.lineJoin = 'round';
  for (let l = 0; l < lines; l++) {
    const by = y + (l + 0.72) * lh, end = x + w * (l === lines - 1 ? 0.55 : 0.84) - lh * 0.6;
    let px = x;
    g.beginPath(); g.moveTo(px, by);
    while (px < end) {
      const a = lh * (0.22 + 0.3 * nx()), st = lh * (0.18 + 0.16 * nx());
      g.quadraticCurveTo(px + st * 0.5, by - a * 2, px + st, by);
      px += st;
      if (nx() < 0.12) { px += lh * 0.3; g.moveTo(px, by); }
    }
    g.stroke();
    oif_mark(g, MK[(l + k) % 3], x + w - lh * 0.45, by - lh * 0.25, lh * 0.22, mark, Math.max(1, lh * 0.07));
  }
}
/* pre-Cataclysm stencil capitals: ONLY for the salvaged radio faceplates (the cell's strokes in 0..1) */
const OIF_STEN = {
  F: [[0.16, 0.08, 0.16, 0.92], [0.28, 0.08, 0.84, 0.08], [0.28, 0.48, 0.72, 0.48]],
  R: [[0.18, 0.08, 0.18, 0.92], [0.30, 0.08, 0.74, 0.14], [0.74, 0.14, 0.82, 0.32], [0.82, 0.32, 0.72, 0.48], [0.72, 0.48, 0.30, 0.50], [0.52, 0.56, 0.84, 0.92]],
  E: [[0.16, 0.08, 0.16, 0.92], [0.28, 0.08, 0.84, 0.08], [0.28, 0.50, 0.72, 0.50], [0.28, 0.92, 0.84, 0.92]],
  Q: [[0.44, 0.08, 0.16, 0.28], [0.16, 0.36, 0.16, 0.64], [0.16, 0.72, 0.44, 0.92], [0.56, 0.92, 0.84, 0.72], [0.84, 0.64, 0.84, 0.36], [0.84, 0.28, 0.56, 0.08], [0.56, 0.64, 0.88, 0.94]],
  G: [[0.80, 0.20, 0.48, 0.08], [0.38, 0.08, 0.14, 0.30], [0.14, 0.38, 0.14, 0.68], [0.14, 0.74, 0.46, 0.92], [0.56, 0.92, 0.84, 0.76], [0.84, 0.76, 0.84, 0.52], [0.54, 0.52, 0.84, 0.52]],
  A: [[0.12, 0.92, 0.44, 0.08], [0.88, 0.92, 0.56, 0.08], [0.26, 0.58, 0.74, 0.58]],
  I: [[0.26, 0.08, 0.74, 0.08], [0.50, 0.18, 0.50, 0.82], [0.26, 0.92, 0.74, 0.92]],
  N: [[0.16, 0.92, 0.16, 0.08], [0.26, 0.14, 0.74, 0.86], [0.84, 0.92, 0.84, 0.08]],
  T: [[0.10, 0.08, 0.90, 0.08], [0.50, 0.20, 0.50, 0.92]],
  X: [[0.14, 0.08, 0.44, 0.44], [0.56, 0.56, 0.86, 0.92], [0.86, 0.08, 0.56, 0.44], [0.44, 0.56, 0.14, 0.92]]
};
function oif_stencil(g, text, x, y, h, ink, lw) {
  const cw = h * 0.66;
  g.strokeStyle = ink; g.lineWidth = lw; g.lineCap = 'butt';
  let cx = x;
  for (const ch of text) {
    for (const s of OIF_STEN[ch] || []) { g.beginPath(); g.moveTo(cx + s[0] * cw, y + s[1] * h); g.lineTo(cx + s[2] * cw, y + s[3] * h); g.stroke(); }
    cx += cw * 1.15;
  }
}
/* a zigzag endless-knot band between two rules (banners, cabinet friezes) */
function oif_knot(g, y0, y1, x0, x1, ink, lw) {
  const hb = y1 - y0, st = Math.max(12, hb), yc = (y0 + y1) / 2, r = hb * 0.3;
  g.strokeStyle = ink; g.lineWidth = lw;
  g.beginPath(); g.moveTo(x0, y0 + lw); g.lineTo(x1, y0 + lw); g.moveTo(x0, y1 - lw); g.lineTo(x1, y1 - lw); g.stroke();
  for (let x = x0 + 4; x < x1 - st / 2; x += st) {
    g.beginPath(); g.moveTo(x, yc); g.lineTo(x + st / 2, yc - r); g.lineTo(x + st - 3, yc); g.lineTo(x + st / 2, yc + r); g.closePath(); g.stroke();
  }
}
/* the Order's own lines, as Xanadui syllables (the builders' sequences) */
const OIF_SEQ = {
  fealty: [['s', 'u', 0], ['l', null, 0], ['t', 'aa', 1], ['n', null, 0]],
  esteem: [['x', 'aa', 0], ['n', 'a', 0], ['d', 'u', 1]],
  seen: [['s', 'i', 0], ['n', null, 0]], said: [['s', 'e', 0], ['q', 'a', 0]], inferred: [['t', 'a', 1], ['r', 'i', 0]],
  callsign: [['d', 'o', 1], ['sh', 'i', 0], ['p', null, 0]], dispatch: [['d', 'o', 1], ['s', 'u', 0], ['t', 'aa', 0], ['r', null, 0]],
  calib: [['t', 'i', 1], ['y', 'o', 0], ['d', 'i', 1], ['g', 'aa', 0]], meter: [['s', 'i', 0], ['t', 'aa', 1], ['q', 'o', 0], ['l', null, 0]],
  gloss: [['x', 'aa', 0], ['n', 'a', 0], ['s', 'i', 0]], mani: [['m', 'a', 0], ['n', 'i', 0], ['p', 'aa', 0], ['d', 'e', 1], ['m', null, 0]],
  quiet: [['n', 'o', 0], ['k', 'aa', 0], ['l', null, 0], ['d', 'u', 1], ['r', null, 0]], mile: [['l', 'ii', 0], ['g', 'a', 0], ['b', null, 0]],
  wardens: [['r', 'a', 0], ['k', 'i', 0], ['y', 'aa', 0]], paper: [['sh', 'o', 0], ['g', 'u', 0], ['r', null, 0]]
};

/* ====================================================================== the operations wing */

/* 1. The Lizardmen anomaly meter (LizardmenAnomalyMeter, 1.80 x 1.20 x 2.35 m) */
FURN({
  key: 'oidong_anomaly_meter', name: 'Anomaly meter (needle, chime and slow pendulum on a mahogany pier)', culture: 'oidong', tier: 'court',
  type: 'workstation', role: 'instrument', setting: 'indoor', rooms: ['signals', 'study', 'vault', 'workshop', 'war_room'], anchor: 'floor',
  clearance: { front: 0.9 }, materials: ['stone', 'timber', 'bronze', 'metal', 'emissive', 'glass'],
  w: 1.8, d: 1.2, h: 2.35,
  build: function (F) {
    const gran = F.col('granite'), mah = F.col('timberMahogany'), brass = F.col('brass'), bronze = F.col('bronze');
    /* the stepped granite isolation plinth and its levelling feet */
    oif_bx(F, 0, 0.08, 0, 1.80, 0.16, 1.20, gran, 'stone');
    oif_bx(F, 0, 0.22, 0, 1.62, 0.12, 1.04, mah, 'wood');
    oif_bx(F, 0, 0.29, 0, 1.56, 0.02, 0.98, F.shade(mah, -0.1), 'wood');
    for (const sx of [-0.76, 0.76]) for (const sz of [-0.48, 0.48]) F.lathe(sx, 0.14, sz, [[0, 0], [0.055, 0], [0.06, 0.03], [0.045, 0.08], [0, 0.08]], 0, brass, 'bronze', { nu: 12, nv: 4 });
    F.decal(0, 0.185, 0.522, 0.9, 0.07, 0, 'oidong_meter_plinth', (g, W, H) => {
      g.fillStyle = F.css(F.shade(mah, -0.15)); g.fillRect(0, 0, W, H);
      oif_row(g, OIF_SEQ.meter, W * 0.32, H * 0.08, H * 0.84, F.css(brass), 2, true);
    }, 'wood');
    /* the twin piers, their brass bands and capitals, the rear spine */
    for (const sx of [-0.64, 0.64]) {
      oif_bx(F, sx, 1.11, -0.04, 0.22, 1.66, 0.34, mah, 'wood');
      for (const y of [0.36, 1.88]) oif_bx(F, sx, y, -0.04, 0.25, 0.06, 0.37, brass, 'bronze');
      for (const fx of [-0.06, 0, 0.06]) oif_bx(F, sx + fx, 1.11, 0.135, 0.025, 1.36, 0.01, F.shade(mah, -0.12), 'wood');
    }
    oif_bx(F, 0, 1.06, -0.24, 1.10, 1.56, 0.14, F.shade(mah, -0.05), 'wood');
    /* the crown entablature (set back so the dial stands in front of it), the brass cornice and the turned finial */
    oif_bx(F, 0, 2.04, -0.14, 1.68, 0.24, 0.40, mah, 'wood');
    oif_bx(F, 0, 2.18, -0.14, 1.72, 0.05, 0.44, brass, 'bronze');
    F.lathe(0, 2.18, -0.14, [[0, 0], [0.28, 0], [0.2, 0.06], [0.12, 0.12], [0.08, 0.17], [0, 0.17]], 0, mah, 'wood', { nu: 16 });
    /* the brass dial drum and its cream face (ticks, the red band, Xanadui calibration notes, the seen mark) */
    oif_drum(F, 0, 1.92, 0.13, 0.38, 0.16, 'z', brass, 'bronze', 28);
    oif_ring(F, 0, 1.92, 0.21, 0.35, 0.026, 'z', brass, 'bronze', 28, 0, F.TAU, 8);
    F.decal(0, 1.66, 0.213, 0.52, 0.52, 0, 'oidong_meter_dial', (g, W, H) => {
      const cx = W / 2, cy = H / 2, R = W * 0.47;
      g.fillStyle = F.css(brass); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(F.col('dialCream')); g.beginPath(); g.arc(cx, cy, R, 0, Math.PI * 2); g.fill();
      for (let k = 0; k <= 36; k++) {
        const a = (-210 + k * 240 / 36) * Math.PI / 180, r0 = R * (k % 6 ? 0.8 : 0.72);
        g.strokeStyle = F.css(k >= 28 ? F.col('inkCrimson') : F.col('ink')); g.lineWidth = k % 6 ? 1.5 : 3;
        g.beginPath(); g.moveTo(cx + Math.cos(a) * r0, cy + Math.sin(a) * r0); g.lineTo(cx + Math.cos(a) * R * 0.9, cy + Math.sin(a) * R * 0.9); g.stroke();
      }
      oif_row(g, OIF_SEQ.meter, W * 0.22, H * 0.64, H * 0.13, F.css(F.col('inkCrimson')), 2, true);
      oif_mark(g, 'seen', cx, cy - H * 0.2, H * 0.04, F.css(F.col('inkCrimson')), 2);
    }, 'bronze');
    /* the fixed needle (Pivot_FixedNeedle at rest): its boss and the copper pointer */
    F.rod(0, 1.92, 0.214, 0, 1.92, 0.254, 0.026, brass, 'bronze');
    oif_taper(F, [0, 1.86, 0.236], [0, 2.13, 0.236], 0.012, 0.004, F.col('copper'), 'bronze', 8);
    /* the chime gantry, its tuned bronze bell (Pivot_ChimeRack) and striker (Pivot_ChimeStriker), hanging still */
    oif_bx(F, -0.34, 1.68, 0.16, 0.38, 0.04, 0.28, brass, 'bronze');
    F.rod(-0.38, 1.66, 0.22, -0.38, 1.56, 0.22, 0.008, brass, 'bronze');
    F.lathe(-0.38, 1.64, 0.22, [[0, -0.07], [0.02, -0.07], [0.075, -0.10], [0.095, -0.22], [0.125, -0.30], [0.105, -0.30], [0.075, -0.20]], 0, bronze, 'bronze', { nu: 18, double: true });
    F.rod(-0.17, 1.66, 0.22, -0.17, 1.39, 0.22, 0.008, brass, 'bronze');
    F.rod(-0.21, 1.39, 0.22, -0.15, 1.39, 0.22, 0.022, brass, 'bronze');
    /* the slow pendulum (Pivot_SlowPendulum at rest): three brass rods and the paktong bob in its brass ring */
    for (const o of [-0.024, 0, 0.024]) F.rod(0.18 + o, 1.56, 0.22, 0.18 + o, 0.68, 0.22, 0.007, brass, 'bronze');
    oif_bx(F, 0.18, 1.58, 0.17, 0.14, 0.04, 0.14, brass, 'bronze');
    oif_drum(F, 0.18, 0.68, 0.22, 0.145, 0.065, 'z', F.col('paktong'), 'metal', 24);
    oif_ring(F, 0.18, 0.68, 0.22, 0.145, 0.016, 'z', brass, 'bronze', 24);
    /* the ember lamp on its arm off the right pier (Socket_EmberGlow) */
    oif_taper(F, [0.64, 1.14, 0.13], [0.64, 1.14, 0.36], 0.022, 0.018, brass, 'bronze', 10);
    F.lathe(0.64, 0, 0.36, [[0, 1.12], [0.08, 1.13], [0.11, 1.2], [0.06, 1.22]], 0, brass, 'bronze', { nu: 14, double: true });
    F.ball(0.64, 1.2, 0.36, 0.045, F.col('glowEmber'), 'glow');
    F.lamp(0.64, 1.3, 0.36, 0.5, 4);
    /* the front guard rail framing the pendulum bay */
    for (const sx of [-0.64, 0.64]) {
      oif_cy(F, sx, 0.5, 0.44, 0.024, 0.024, 0.44, brass, 'bronze', 10);
      F.ball(sx, 0.73, 0.44, 0.03, brass, 'bronze');
    }
    F.rod(-0.64, 0.7, 0.44, 0.64, 0.7, 0.44, 0.02, brass, 'bronze');
    /* a quartz sight glass over the needle's boss */
    F.ball(0, 1.92, 0.258, 0.03, F.col('quartz'), 'glass');
  }
});

/* 2. The salvaged radio console (RadioConsole: 2.40 wide x 1.25 deep x 2.15 m; its front turned to +z) */
FURN({
  key: 'oidong_radio_console', name: 'Salvaged Ancient radio console (bakelite and brass transceiver, Morse key, headphones)', culture: 'oidong', tier: 'court',
  type: 'workstation', role: 'radio', setting: 'indoor', rooms: ['signals', 'study', 'war_room', 'vault'], anchor: 'floor',
  clearance: { front: 0.9 }, materials: ['metal', 'plastic', 'bronze', 'timber', 'glass', 'emissive', 'cloth', 'rope'],
  w: 2.4, d: 1.25, h: 2.15,
  build: function (F) {
    const bak = F.col('bakelite'), brass = F.col('brass'), mah = F.col('timberMahogany'), iron = F.col('iron');
    /* the transceiver cabinet: iron base, the bakelite body in two parts round the open tube bay, the brass cap */
    F.box(0, 0, -0.275, 2.4, 0.12, 0.7, 0, iron, 'metal');
    F.box(0, 0.12, -0.275, 2.34, 1.4, 0.66, 0, bak, 'plastic');
    F.box(0, 1.52, -0.3775, 2.34, 0.46, 0.455, 0, F.shade(bak, -0.1), 'plastic');
    for (const sx of [-1.15, 1.15]) F.box(sx, 1.52, -0.275, 0.04, 0.46, 0.66, 0, bak, 'plastic');
    F.box(0, 1.98, -0.275, 2.34, 0.08, 0.66, 0, bak, 'plastic');
    F.box(0, 2.06, -0.275, 2.38, 0.09, 0.7, 0, brass, 'bronze');
    /* louvred vents low on the front */
    for (let i = 0; i < 6; i++) F.box(0, 0.24 + i * 0.07, 0.058, 1.6, 0.018, 0.012, 0, brass, 'bronze');
    /* the operator's mahogany desk ledge on three stanchions with brass shoes */
    F.box(0, 0.72, 0.325, 2.36, 0.06, 0.6, 0, mah, 'wood');
    for (const sx of [-1.12, 0, 1.12]) {
      F.box(sx, 0, 0.32, 0.08, 0.72, 0.56, 0, mah, 'wood');
      F.box(sx, 0, 0.32, 0.12, 0.05, 0.6, 0, brass, 'bronze');
    }
    /* three etched faceplates (the only pre-Cataclysm English in the Order's rooms: FREQ, GAIN, TX, RX, beside the
       taped Xanadui callsign), each with two vernier knobs */
    for (const sx of [-0.74, 0, 0.74]) {
      F.decal(sx, 0.84, 0.062, 0.68, 0.64, 0, 'oidong_radio_faceplate', (g, W, H) => {
        const gold = F.css(brass), ink = F.css(F.col('ink'));
        g.fillStyle = F.css(F.shade(bak, 0.05)); g.fillRect(0, 0, W, H);
        g.strokeStyle = gold; g.lineWidth = 5; g.strokeRect(4, 4, W - 8, H - 8);
        [[W * 0.27, 'FREQ'], [W * 0.73, 'GAIN']].forEach(([dx, lbl], j) => {
          const r = W * 0.15, cy = H * 0.3;
          g.fillStyle = F.css(F.col('dialCream')); g.beginPath(); g.arc(dx, cy, r, 0, Math.PI * 2); g.fill();
          g.strokeStyle = gold; g.lineWidth = 3; g.stroke();
          g.strokeStyle = ink; g.lineWidth = 1;
          for (let t = 0; t < 13; t++) { const a = (-165 + t * 15) * Math.PI / 180; g.beginPath(); g.moveTo(dx + Math.cos(a) * r * 0.68, cy + Math.sin(a) * r * 0.68); g.lineTo(dx + Math.cos(a) * r * 0.88, cy + Math.sin(a) * r * 0.88); g.stroke(); }
          g.strokeStyle = F.css(F.col('inkCrimson')); g.lineWidth = 2; g.beginPath(); g.moveTo(dx, cy); g.lineTo(dx + Math.cos(-0.9 + j) * r * 0.65, cy + Math.sin(-0.9 + j) * r * 0.65); g.stroke();
          oif_stencil(g, lbl, dx - W * 0.11, H * 0.5, H * 0.075, F.css(F.col('paperParchment')), 2);
        });
        oif_stencil(g, 'TX', W * 0.12, H * 0.68, H * 0.085, gold, 2);
        oif_stencil(g, 'RX', W * 0.3, H * 0.68, H * 0.085, gold, 2);
        g.fillStyle = F.css(F.col('paperParchment')); g.fillRect(W * 0.54, H * 0.64, W * 0.38, H * 0.2);
        oif_row(g, OIF_SEQ.callsign, W * 0.56, H * 0.66, H * 0.14, F.css(F.col('ink')), 2, true);
      }, 'plastic');
      for (const dz of [-0.18, 0.18]) {
        F.rod(sx + dz, 1.3, 0.062, sx + dz, 1.3, 0.098, 0.055, brass, 'bronze');
        F.rod(sx + dz, 1.3, 0.098, sx + dz, 1.3, 0.14, 0.04, bak, 'plastic');
      }
    }
    /* the open tube bay: brass rails, four companion valves and the amber signal tube in the middle */
    for (const y of [1.52, 1.96]) F.box(0, y, 0.025, 2.24, 0.04, 0.06, 0, brass, 'bronze');
    for (const tx of [-0.84, -0.42, 0.42, 0.84]) {
      oif_cy(F, tx, 1.59, -0.06, 0.052, 0.048, 0.06, brass, 'bronze', 12);
      F.lathe(tx, 1.62, -0.06, [[0, 0], [0.044, 0], [0.041, 0.16], [0.03, 0.21], [0, 0.22]], 0, F.col('quartz'), 'glass', { nu: 14 });
      oif_cy(F, tx, 1.72, -0.06, 0.018, 0.016, 0.13, F.col('glowAmber'), 'glow', 8);
    }
    oif_cy(F, 0, 1.6, -0.06, 0.062, 0.056, 0.07, brass, 'bronze', 14);
    F.ell(0, 1.75, -0.06, 0.058, 0.122, 0.058, 0, F.col('glowAmber'), 'glow');
    F.lamp(0, 1.75, 0.2, 0.4, 3);
    /* the brass Morse key */
    F.box(-0.32, 0.78, 0.34, 0.14, 0.025, 0.22, 0, mah, 'wood');
    F.rod(-0.32, 0.82, 0.28, -0.32, 0.835, 0.43, 0.009, brass, 'bronze');
    oif_cy(F, -0.32, 0.845, 0.43, 0.026, 0.024, 0.018, bak, 'plastic', 12);
    /* the callsign ledger (parchment, a crimson ribbon) and the operator's headphones */
    F.box(0.05, 0.78, 0.34, 0.26, 0.006, 0.34, 0, F.col('paperParchment'), 'cloth');
    F.box(0.05, 0.786, 0.34, 0.012, 0.003, 0.34, 0, F.col('inkCrimson'), 'cloth');
    for (const hx of [0.39, 0.57]) F.rod(hx - 0.016, 0.835, 0.34, hx + 0.016, 0.835, 0.34, 0.05, bak, 'plastic');
    oif_ring(F, 0.48, 0.835, 0.34, 0.09, 0.01, 'z', brass, 'bronze', 14, 0, Math.PI, 6);
    /* the braided cloth cable from the headphones down the ledge to the rack */
    F.tube([[0.56, 0.8, 0.34], [0.74, 0.58, 0.54], [0.96, 0.28, 0.42], [1.12, 0.14, 0.08]], 0.016, F.col('ropeHemp'), 'rope', { seg: 6 });
  }
});

/* 3. The cipher triage desk (CipherTriageDesk: 2.20 wide x 1.15 deep x 1.45 m; front to +z) */
FURN({
  key: 'oidong_cipher_desk', name: 'Cipher triage desk (pigeonholes, the three evidence trays, cipher wheel and wax brazier)', culture: 'oidong', tier: 'court',
  type: 'desk', role: 'cipher_desk', setting: 'indoor', rooms: ['signals', 'study', 'library', 'war_room'], anchor: 'floor',
  clearance: { front: 0.85 }, materials: ['timber', 'bronze', 'lacquer', 'cloth', 'emissive', 'hide'],
  w: 2.2, d: 1.15, h: 1.45,
  build: function (F) {
    const rose = F.col('rosewood'), mah = F.col('timberMahogany'), brass = F.col('brass'), parch = F.col('paperParchment');
    /* six turned rosewood legs on brass shoes, the low shelf and the top */
    for (const x of [-1.03, 0, 1.03]) for (const z of [-0.51, 0.51]) {
      F.lathe(x, 0, z, [[0, 0], [0.044, 0], [0.04, 0.06], [0, 0.06]], 0, brass, 'bronze', { nu: 10, nv: 3 });
      F.lathe(x, 0.06, z, [[0, 0], [0.04, 0], [0.032, 0.05], [0.046, 0.1], [0.03, 0.26], [0.042, 0.5], [0.048, 0.62], [0.048, 0.68], [0, 0.68]], 0, rose, 'wood', { nu: 12, nv: 8 });
    }
    F.box(0, 0.195, 0, 2.08, 0.05, 1.02, 0, rose, 'wood');
    F.box(0, 0.74, 0, 2.2, 0.07, 1.15, 0, rose, 'wood');
    /* the carved apron under the top, its plaque in book hand */
    F.box(0, 0.64, 0.5, 2.0, 0.1, 0.03, 0, F.shade(rose, -0.1), 'wood');
    F.decal(0, 0.65, 0.517, 0.7, 0.08, 0, 'oidong_cipher_apron', (g, W, H) => {
      g.fillStyle = F.css(F.shade(rose, -0.2)); g.fillRect(0, 0, W, H);
      oif_hand(g, W * 0.04, H * 0.05, W * 0.92, H * 0.9, 1, F.css(brass), F.css(brass), 3);
    }, 'wood');
    /* the two-tier pigeonhole gallery at the back: ends, shelf, back and cap, seven dividers, rolled scrolls */
    F.box(0, 0.81, -0.555, 2.16, 0.61, 0.03, 0, F.shade(rose, -0.08), 'wood');
    for (const sx of [-1.07, 1.07]) F.box(sx, 0.81, -0.37, 0.03, 0.61, 0.39, 0, rose, 'wood');
    F.box(0, 1.106, -0.36, 2.12, 0.028, 0.38, 0, mah, 'wood');
    F.box(0, 1.4, -0.37, 2.16, 0.02, 0.39, 0, rose, 'wood');
    F.box(0, 1.42, -0.37, 2.18, 0.03, 0.41, 0, brass, 'bronze');
    for (let i = 0; i < 7; i++) {
      const pz = -0.92 + i * 0.92 / 3;
      F.box(pz, 0.81, -0.37, 0.025, 0.59, 0.36, 0, mah, 'wood');
      F.rod(pz + 0.08, 0.838, -0.37, pz + 0.08, 0.838, -0.11, 0.028, parch, 'cloth');
      F.rod(pz - 0.06, 1.16, -0.36, pz - 0.06, 1.16, -0.12, 0.025, F.shade(parch, -0.08), 'cloth');
    }
    /* the three evidence trays: seen (gold), said (azure), inferred (violet), each with its standing label card */
    [[-0.42, 'lacquerGold', 'seen', brass, 'bronze'], [-0.04, 'lacquerAzure', 'said', F.col('silkTurquoise'), 'cloth'],
     [0.34, 'lacquerViolet', 'inferred', F.col('lacquerCrimson'), 'lacquer']].forEach(([tx, bed, kind, rim, rimFam]) => {
      F.box(tx, 0.81, 0.22, 0.28, 0.045, 0.36, 0, rim, rimFam);
      F.box(tx, 0.84, 0.22, 0.24, 0.018, 0.32, 0, F.col(bed), 'lacquer');
      F.box(tx + 0.01, 0.858, 0.24, 0.18, 0.006, 0.24, 0.12, parch, 'cloth');
      F.decal(tx, 0.856, 0.05, 0.2, 0.07, 0, 'oidong_tray_' + kind, (g, W, H) => {
        g.fillStyle = F.css(F.col(bed)); g.fillRect(0, 0, W, H);
        const ink = F.css(F.col('paperParchment'));
        oif_mark(g, kind, H * 0.5, H * 0.5, H * 0.28, ink, 2);
        oif_row(g, OIF_SEQ[kind], H * 1.05, H * 0.1, H * 0.8, ink, 2, true);
      }, 'lacquer');
    });
    /* the brass cipher wheel between its two cheeks, banded with seven copper rings */
    for (const dz of [-0.12, 0.12]) F.box(0.68 + dz, 0.81, 0.22, 0.025, 0.16, 0.08, 0, brass, 'bronze');
    oif_drum(F, 0.68, 0.92, 0.22, 0.062, 0.21, 'x', brass, 'bronze', 20);
    for (let k = 0; k < 7; k++) oif_ring(F, 0.59 + k * 0.03, 0.92, 0.22, 0.064, 0.005, 'x', F.col('copper'), 'bronze', 12, 0, F.TAU, 4);
    /* the wax-seal warming brazier with its ember, the seal stamp and a stick of crimson wax */
    F.lathe(0.94, 0, 0.24, [[0, 0.81], [0.065, 0.82], [0.075, 0.88], [0.055, 0.9]], 0, F.col('bronze'), 'bronze', { nu: 14, double: true });
    F.ball(0.94, 0.89, 0.24, 0.035, F.col('glowEmber'), 'glow');
    F.lathe(0.92, 0.81, 0.38, [[0, 0], [0.022, 0], [0.018, 0.02], [0.012, 0.06], [0.016, 0.09], [0, 0.09]], 0, brass, 'bronze', { nu: 10 });
    F.box(0.84, 0.811, 0.38, 0.025, 0.018, 0.09, 0, F.col('waxRed'), 'cloth');
    /* the open reference folio: a leather cover and two pages */
    F.box(-0.82, 0.81, 0.24, 0.4, 0.012, 0.3, 0, F.col('leather'), 'hide');
    for (const s of [-1, 1]) F.box(-0.82 + s * 0.095, 0.822, 0.24, 0.18, 0.014, 0.27, 0, parch, 'cloth');
  }
});

/* ====================================================================== the affairs of the house */

/* 4. The bronze incense brazier (BronzeIncenseBrazier, 1.45 x 1.45 x 1.65 m) */
FURN({
  key: 'oidong_incense_brazier', name: 'Cloud-scroll tripod incense brazier with pierced lotus lid', culture: 'oidong', tier: 'court',
  type: 'brazier', role: 'incense_brazier', setting: 'both', rooms: ['shrine', 'temple', 'court', 'hall', 'audience'], anchor: 'floor',
  clearance: { front: 0.6, back: 0.4, left: 0.4, right: 0.4 }, materials: ['stone', 'bronze', 'gold', 'emissive'],
  w: 1.45, d: 1.45, h: 1.65, surface: false,
  build: function (F) {
    const bronze = F.col('bronze'), brass = F.col('brass');
    /* the carved granite plinth and its travertine lotus step */
    F.lathe(0, 0, 0, [[0, 0], [0.7, 0], [0.7, 0.04], [0.66, 0.16], [0, 0.16]], 0, F.col('granite'), 'stone', { nu: 16, nv: 4 });
    F.lathe(0, 0.16, 0, [[0, 0], [0.6, 0], [0.56, 0.06], [0.54, 0.1], [0, 0.1]], 0, F.col('travertine'), 'stone', { nu: 16, nv: 4, lobes: { n: 16, amp: 0.02 } });
    /* three cast cloud-scroll cabriole legs, each with its brass knee ball */
    for (let k = 0; k < 3; k++) {
      const a = k * F.TAU / 3 + Math.PI / 6, c = Math.cos(a), s = Math.sin(a);
      F.tube([[0.48 * c, 0.25, 0.48 * s], [0.56 * c, 0.4, 0.56 * s], [0.54 * c, 0.52, 0.54 * s], [0.42 * c, 0.68, 0.42 * s]], t => 0.085 - 0.02 * t, bronze, 'bronze', { seg: 10 });
      F.ball(0.53 * c, 0.42, 0.53 * s, 0.095, brass, 'bronze');
      F.ball(0.47 * c, 0.27, 0.47 * s, 0.06, bronze, 'bronze');
    }
    /* the deep cauldron belly, its brass belt and gilt lip */
    F.lathe(0, 0, 0, [[0, 0.56], [0.32, 0.58], [0.54, 0.74], [0.56, 0.94], [0.48, 1.05], [0.53, 1.09], [0.44, 1.1]], 0, bronze, 'bronze', { nu: 24, nv: 6, double: true });
    oif_ring(F, 0, 0.86, 0, 0.565, 0.025, 'y', brass, 'bronze', 24, 0, F.TAU, 6);
    oif_ring(F, 0, 1.09, 0, 0.53, 0.018, 'y', F.col('gilt'), 'gold', 24, 0, F.TAU, 4);
    /* the twin cloud-scroll ear handles, out to the full 1.45 m */
    for (const sx of [-1, 1]) {
      oif_ring(F, sx * 0.552, 0.96, 0, 0.145, 0.028, 'z', brass, 'bronze', 12, 0, F.TAU, 6);
      oif_ring(F, 0, 0.94, sx * 0.566, 0.135, 0.024, 'x', bronze, 'bronze', 12, 0, F.TAU, 6);
    }
    /* the embers and the six coals glowing in the smoke-vent gap */
    F.lathe(0, 1.03, 0, [[0, 0], [0.38, 0], [0.34, 0.08], [0, 0.08]], 0, F.col('glowEmber'), 'glow', { nu: 16, nv: 3 });
    for (let k = 0; k < 6; k++) { const a = k * F.TAU / 6; F.ball(0.18 * Math.cos(a), 1.11, 0.18 * Math.sin(a), 0.065, F.col('glowButter'), 'glow'); }
    F.lamp(0, 1.15, 0, 0.6, 5);
    /* four vent struts and the pierced lotus-dome lid with its brass finial */
    for (let k = 0; k < 4; k++) { const a = k * Math.PI / 2 + 0.4; oif_cy(F, 0.4 * Math.cos(a), 1.14, 0.4 * Math.sin(a), 0.02, 0.02, 0.12, brass, 'bronze', 8); }
    F.lathe(0, 0, 0, [[0.48, 1.18], [0.44, 1.3], [0.3, 1.44], [0.12, 1.53], [0.03, 1.56]], 0, bronze, 'bronze', { nu: 24, nv: 4, double: true, lobes: { n: 8, amp: 0.05 } });
    F.lathe(0, 1.52, 0, [[0, 0], [0.05, 0], [0.065, 0.06], [0.03, 0.11], [0, 0.13]], 0, brass, 'bronze', { nu: 12 });
  }
});

/* 5. The tiered butter-lamp stand (TieredButterLampStand, 1.85 x 0.65 x 1.75 m: 21 lamps on three tiers) */
FURN({
  key: 'oidong_butter_lamp_stand', name: 'Tiered butter-lamp altar (21 brass lamps on three stepped tiers)', culture: 'oidong', tier: 'common',
  type: 'altar', role: 'lamp_altar', setting: 'indoor', rooms: ['shrine', 'temple', 'hall', 'library'], anchor: 'wall',
  clearance: { front: 0.8 }, materials: ['lacquer', 'bronze', 'food', 'emissive'],
  w: 1.85, d: 0.65, h: 1.75,
  build: function (F) {
    const lac = F.col('lacquerCrimson'), brass = F.col('brass'), flame = F.col('glowButter');
    /* the lacquered altar cabinet with its brass top, a penjung frieze and Xanadui band on its front */
    F.box(0, 0, 0, 1.85, 0.12, 0.65, 0, F.shade(lac, -0.1), 'lacquer');
    F.box(0, 0.12, 0.02, 1.76, 0.64, 0.58, 0, lac, 'lacquer');
    F.box(0, 0.75, 0.02, 1.82, 0.04, 0.62, 0, brass, 'bronze');
    F.decal(0, 0.3, 0.313, 1.5, 0.36, 0, 'oidong_lamp_altar_front', (g, W, H) => {
      const gold = F.css(brass);
      g.fillStyle = F.css(F.shade(lac, -0.05)); g.fillRect(0, 0, W, H);
      oif_knot(g, 2, H * 0.22, 0, W, gold, 2);
      oif_wheel(g, W * 0.5, H * 0.58, H * 0.2, gold, 2);
      oif_row(g, OIF_SEQ.fealty, W * 0.1, H * 0.4, H * 0.36, gold, 2, false);
      oif_row(g, OIF_SEQ.esteem, W * 0.64, H * 0.4, H * 0.36, gold, 2, false);
    }, 'lacquer');
    /* three stepped offering tiers, seven turned brass lamps on each: butter, wick flame */
    [[0.84, 0.16], [1.08, -0.02], [1.32, -0.2]].forEach(([ty, tz]) => {
      F.box(0, 0.76, tz, 1.78, ty - 0.76, 0.2, 0, lac, 'lacquer');
      F.box(0, ty - 0.0175, tz, 1.82, 0.035, 0.23, 0, brass, 'bronze');
      for (let i = 0; i < 7; i++) {
        const lx = -0.74 + i * 0.74 / 3;
        F.lathe(lx, ty, tz, [[0, 0.015], [0.038, 0.02], [0.018, 0.055], [0.054, 0.095], [0.048, 0.115]], 0, brass, 'bronze', { nu: 8, nv: 4, double: true });
        F.lathe(lx, ty + 0.095, tz, [[0, 0], [0.044, 0], [0.044, 0.012], [0, 0.016]], 0, F.col('ghee'), 'food', { nu: 8, nv: 3 });
        F.lathe(lx, ty + 0.112, tz, [[0, 0], [0.018, 0.018], [0.012, 0.048], [0, 0.072]], 0, flame, 'glow', { nu: 6, nv: 3 });
      }
    });
    F.lamp(0, 1.25, 0.15, 0.7, 5);
    /* the carved back-screen crest: the gilt wheel, its spokes and the jewel on top */
    F.box(0, 1.33, -0.295, 1.78, 0.34, 0.06, 0, lac, 'lacquer');
    oif_ring(F, 0, 1.6, -0.25, 0.14, 0.02, 'z', brass, 'bronze', 20, 0, F.TAU, 8);
    for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; F.rod(0, 1.6, -0.258, Math.cos(a) * 0.13, 1.6 + Math.sin(a) * 0.13, -0.258, 0.007, brass, 'bronze'); }
    F.ball(0, 1.71, -0.25, 0.04, brass, 'bronze');
    for (const sx of [-0.8, 0.8]) F.lathe(sx, 1.67, -0.295, [[0, 0], [0.03, 0], [0.025, 0.04], [0, 0.07]], 0, brass, 'bronze', { nu: 8 });
  }
});

/* 6. The canonical bell in its belfry (CanonicalBellRoot, 2.60 x 2.20 x 3.60 m; the yoke and striker at rest) */
FURN({
  key: 'oidong_canonical_bell', name: 'Canonical hours bell in a lacquered belfry (bronze bell with wheel medallions, hung striker log)', culture: 'oidong', tier: 'court',
  type: 'monument', role: 'bell', setting: 'outdoor', rooms: ['court', 'yard', 'temple', 'garden'], anchor: 'floor',
  clearance: { front: 1.0 }, materials: ['stone', 'lacquer', 'bronze', 'gold', 'timber', 'rope', 'cloth'],
  w: 2.6, d: 2.2, h: 3.6,
  build: function (F) {
    const lac = F.col('lacquerCrimson'), brass = F.col('brass'), bronze = F.col('bronze'), cop = F.col('copper');
    /* four battered posts on granite plinths, the side tie-beams, the two lintels and the striker's outrigger */
    for (const sx of [-0.98, 0.98]) {
      for (const sz of [-0.72, 0.72]) {
        F.box(sx, 0, sz, 0.34, 0.24, 0.34, 0, F.col('granite'), 'stone');
        oif_taper(F, [sx, 0.22, sz], [sx * 0.9, 2.86, sz * 0.84], 0.095, 0.082, lac, 'lacquer', 12);
      }
      oif_bx(F, sx * 0.92, 2.68, 0, 0.14, 0.16, 1.42, lac, 'lacquer');
    }
    for (const sz of [-0.58, 0.58]) oif_bx(F, 0, 2.78, sz, 2.18, 0.2, 0.22, lac, 'lacquer');
    for (const sx of [-0.78, 0.78]) oif_bx(F, sx, 2.72, 0.82, 0.12, 0.14, 0.56, lac, 'lacquer');
    oif_bx(F, 0, 2.74, 1.02, 1.72, 0.14, 0.14, lac, 'lacquer');
    F.decal(0, 2.69, 1.092, 0.9, 0.1, 0, 'oidong_bell_beam', (g, W, H) => {
      g.fillStyle = F.css(F.shade(lac, -0.1)); g.fillRect(0, 0, W, H);
      oif_row(g, OIF_SEQ.calib, W * 0.25, H * 0.06, H * 0.88, F.css(F.col('gilt')), 2, true);
    }, 'lacquer');
    /* the canopy slab and the copper hipped roof with upturned eaves and its finial to 3.60 m */
    F.box(0, 2.88, 0, 2.6, 0.12, 2.2, 0, F.shade(lac, -0.08), 'lacquer');
    F.pyrRoof(0, 3.0, 0, 2.5, 0.5, 2.1, 0, cop, 'bronze');
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.tube([[sx * 1.2, 3.01, sz * 1.0], [sx * 1.27, 3.04, sz * 1.06], [sx * 1.29, 3.11, sz * 1.08]], t => 0.03 - 0.015 * t, cop, 'bronze', { seg: 6 });
    F.lathe(0, 3.46, 0, [[0, 0], [0.09, 0], [0.06, 0.05], [0.04, 0.1], [0.012, 0.14]], 0, F.col('gilt'), 'gold', { nu: 12 });
    /* the yoke (Pivot_BellYoke at rest), seated into the side tie-beams, its brass hanger ring */
    oif_bx(F, 0, 2.64, -0.06, 1.84, 0.16, 0.2, lac, 'lacquer');
    oif_ring(F, 0, 2.5, -0.06, 0.11, 0.028, 'z', brass, 'bronze', 16, 0, F.TAU, 8);
    /* the bronze bell, with the 8-spoked wheel embossed front and back */
    F.lathe(0, 2.64, -0.06, [[0, -0.17], [0.08, -0.18], [0.28, -0.24], [0.34, -0.52], [0.39, -0.88], [0.46, -1.16], [0.41, -1.18], [0.33, -0.86]], 0, bronze, 'bronze', { nu: 24, double: true });
    for (const s of [-1, 1]) {
      const z = -0.06 + s * 0.367;
      oif_ring(F, 0, 1.96, z, 0.13, 0.015, 'z', brass, 'bronze', 18, 0, F.TAU, 6);
      for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; F.rod(0, 1.96, z, 0.12 * Math.cos(a), 1.96 + 0.12 * Math.sin(a), z, 0.008, brass, 'bronze'); }
    }
    /* the striker log (Pivot_StrikerBeam at rest), slung on two rope bridles from the lintel and the front beam */
    for (const sz of [-0.16, 0.16]) for (const sx of [-0.06, 0.06]) F.rod(sx, 2.68, 0.8 + sz, 0, 1.79, 0.8 + sz, 0.012, F.col('ropeHemp'), 'rope');
    oif_drum(F, 0, 1.74, 0.8, 0.088, 0.56, 'z', F.col('timberWalnut'), 'wood', 14);
    oif_drum(F, 0, 1.74, 0.55, 0.092, 0.06, 'z', brass, 'bronze', 14);
  }
});

/* 7. The debate carpet (DebateSaffronCarpet, 4.20 x 6.40 x 0.05 m: a woven runner and four pairs of cushions) */
FURN({
  key: 'oidong_debate_carpet', name: 'Saffron debate carpet with paired debaters\' cushions', culture: 'oidong', tier: 'common',
  type: 'rug', role: 'carpet', setting: 'both', rooms: ['court', 'hall', 'shrine', 'yard', 'school'], anchor: 'floor',
  clearance: {}, materials: ['cloth'], w: 4.2, d: 6.4, h: 0.05, surface: false,
  build: function (F) {
    const crim = F.col('silkCrimson'), saf = F.col('carpetSaffron'), turq = F.col('silkTurquoise');
    F.box(0, 0, 0, 4.2, 0.014, 6.4, 0, crim, 'cloth');
    F.box(0, 0, 0, 3.72, 0.018, 5.88, 0, saf, 'cloth');
    /* the inner turquoise border, a lozenge (endless-knot) chain down the centre, the woven medallion */
    for (const sx of [-1.7, 1.7]) F.box(sx, 0.0005, 0, 0.06, 0.018, 5.5, 0, turq, 'cloth');
    for (const sz of [-2.72, 2.72]) F.box(0, 0.0005, sz, 3.46, 0.018, 0.06, 0, turq, 'cloth');
    for (let i = -6; i <= 6; i++) if (i % 3) F.box(0, 0.0008, i * 0.42, 0.18, 0.018, 0.18, Math.PI / 4, crim, 'cloth');
    F.lathe(0, 0.0008, 0, [[0, 0], [0.4, 0], [0.4, 0.018], [0, 0.018]], 0, crim, 'cloth', { nu: 24, nv: 3, lobes: { n: 8, amp: 0.12 } });
    F.lathe(0, 0.001, 0, [[0, 0], [0.22, 0], [0.22, 0.018], [0, 0.018]], 0, turq, 'cloth', { nu: 16, nv: 3 });
    /* eight low quilted cushions, saffron and crimson facing pairs */
    for (const cz of [-2.1, -0.7, 0.7, 2.1]) for (const [sx, key] of [[-0.95, 'silkSaffron'], [0.95, 'silkCrimson']]) {
      F.box(sx, 0.016, cz, 0.68, 0.03, 0.68, 0, F.col(key), 'cloth');
      F.box(sx, 0.046, cz, 0.6, 0.004, 0.6, 0, F.shade(F.col(key), 0.06), 'cloth');
      F.lathe(sx, 0.046, cz, [[0, 0], [0.03, 0], [0, 0.004]], 0, F.col('silkTurquoise'), 'cloth', { nu: 8, nv: 2 });
    }
  }
});

/* 8. The debate bell stand (DebateBellStand, 0.95 x 0.75 x 1.55 m) */
FURN({
  key: 'oidong_debate_bell_stand', name: 'Debate bell on a lacquered tripod over a granite clapping-stone', culture: 'oidong', tier: 'common',
  type: 'monument', role: 'bell', setting: 'both', rooms: ['court', 'shrine', 'hall', 'school', 'yard'], anchor: 'floor',
  clearance: { front: 0.6 }, materials: ['stone', 'bronze', 'lacquer', 'timber', 'metal'],
  w: 0.95, d: 0.75, h: 1.55,
  build: function (F) {
    const brass = F.col('brass'), lac = F.col('lacquerCrimson'), gran = F.col('granite');
    /* the clapping-stone plinth, its polished basalt top and a carved Xanadui line on its face */
    F.box(0, 0, 0, 0.62, 0.28, 0.52, 0, gran, 'stone');
    F.box(0, 0.28, 0.04, 0.44, 0.06, 0.36, 0, F.col('basaltDark'), 'stone');
    F.decal(0, 0.06, 0.262, 0.5, 0.16, 0, 'oidong_debate_stone', (g, W, H) => {
      g.fillStyle = F.css(F.shade(gran, -0.05)); g.fillRect(0, 0, W, H);
      oif_row(g, OIF_SEQ.gloss, W * 0.12, H * 0.12, H * 0.76, F.css(F.col('basaltDark')), 3, true);
    }, 'stone');
    /* three lacquered tripod legs on brass shoes, joined at the crown ring */
    for (const [lx, lz] of [[-0.44, -0.34], [0.44, -0.34], [0, 0.34]]) {
      oif_cy(F, lx, 0.03, lz, 0.035, 0.03, 0.06, brass, 'bronze', 10);
      oif_taper(F, [lx, 0.05, lz], [lx * 0.24, 1.42, lz * 0.24], 0.036, 0.028, lac, 'lacquer', 10);
    }
    oif_ring(F, 0, 1.42, 0, 0.16, 0.022, 'y', brass, 'bronze', 18, 0, F.TAU, 8);
    F.ball(0, 1.495, 0, 0.055, brass, 'bronze');
    /* the cast-brass debate bell on its hanger, and the rosewood striker on a hook off the right rear leg */
    F.rod(0, 1.37, 0, 0, 1.44, 0, 0.012, brass, 'bronze');
    F.lathe(0, 0, 0, [[0, 1.38], [0.02, 1.38], [0.09, 1.3], [0.13, 1.12], [0.17, 0.98], [0.15, 0.98]], 0, brass, 'bronze', { nu: 18, double: true });
    F.rod(0.189, 1.08, -0.146, 0.24, 1.2, -0.12, 0.006, F.col('iron'), 'metal');
    F.lathe(0.24, 0.91, -0.12, [[0, 0], [0.018, 0], [0.022, 0.2], [0.024, 0.3], [0.015, 0.34], [0, 0.34]], 0, F.col('rosewood'), 'wood', { nu: 10 });
  }
});

/* 9. The wardens' sparring post (WardenSparringPost, 0.85 x 0.85 x 2.05 m) */
FURN({
  key: 'oidong_sparring_post', name: 'Wardens\' rope-wrapped sparring post with parrying arms', culture: 'oidong', tier: 'common',
  type: 'workstation', role: 'training_dummy', setting: 'both', rooms: ['yard', 'court', 'barracks', 'drill'], anchor: 'floor',
  clearance: { front: 1.2, left: 0.4, right: 0.4 }, materials: ['stone', 'bronze', 'timber', 'rope'],
  w: 0.85, d: 0.85, h: 2.05, surface: false,
  build: function (F) {
    const wal = F.col('timberWalnut'), rose = F.col('rosewood'), rope = F.col('ropeHemp');
    /* the octagonal granite base, the brass collar and the ironwood trunk with its rounded cap */
    F.lathe(0, 0, 0, [[0, 0], [0.425, 0], [0.39, 0.28], [0, 0.28]], 0, F.col('granite'), 'stone', { nu: 8, nv: 3 });
    oif_cy(F, 0, 0.31, 0, 0.15, 0.14, 0.08, F.col('brass'), 'bronze', 16);
    oif_cy(F, 0, 1.17, 0, 0.125, 0.118, 1.72, wal, 'wood', 16);
    F.ell(0, 2.01, 0, 0.118, 0.04, 0.118, 0, wal, 'wood');
    /* the two coiled hemp-rope striking pads (ten turns each, the ribs of one lathe) */
    for (const [y0, y1] of [[0.82, 1.16], [1.36, 1.68]]) {
      const P = [[0, 0]];
      for (let i = 0; i <= 20; i++) P.push([i % 2 ? 0.146 : 0.13, (y1 - y0) * i / 20]);
      P.push([0, y1 - y0]);
      F.lathe(0, y0, 0, P, 0, rope, 'rope', { nu: 16, nv: P.length - 1 });
    }
    /* three mortised parrying arms and the low sweep-kick leg */
    oif_taper(F, [-0.1, 1.52, -0.18], [-0.28, 1.48, 0.38], 0.036, 0.026, rose, 'wood', 10);
    oif_taper(F, [0.1, 1.46, -0.18], [0.28, 1.42, 0.38], 0.036, 0.026, rose, 'wood', 10);
    oif_taper(F, [0, 1.18, -0.18], [0, 1.12, 0.4], 0.038, 0.028, rose, 'wood', 10);
    F.tube([[0, 0.62, 0.08], [0, 0.56, 0.28], [0, 0.38, 0.39]], t => 0.044 - 0.012 * t, rose, 'wood', { seg: 10 });
  }
});

/* 10. The wardens' polearm rack (WardenPolearmRack, 2.40 x 0.75 x 1.85 m: three staves, two maces, two halberds) */
FURN({
  key: 'oidong_polearm_rack', name: 'Wardens\' polearm rack (khakkhara staves, flanged maces, crescent halberds)', culture: 'oidong', tier: 'common',
  type: 'rack', role: 'weapon_rack', setting: 'both', rooms: ['barracks', 'armoury', 'guard', 'yard'], anchor: 'floor',
  clearance: { front: 0.8 }, materials: ['timber', 'lacquer', 'bronze', 'metal', 'cloth'],
  w: 2.4, d: 0.75, h: 1.85, surface: false,
  build: function (F) {
    const wal = F.col('timberWalnut'), lac = F.col('lacquerCrimson'), rose = F.col('rosewood'), brass = F.col('brass'), pak = F.col('paktong');
    /* the A-frame end trestles, the base board and the top rail with its plaque */
    for (const sx of [-1.12, 1.12]) {
      F.box(sx, 0, 0, 0.14, 0.08, 0.75, 0, wal, 'wood');
      oif_taper(F, [sx, 0.06, -0.3], [sx, 1.38, -0.06], 0.042, 0.036, lac, 'lacquer', 8);
      oif_taper(F, [sx, 0.06, 0.3], [sx, 1.38, 0.06], 0.042, 0.036, lac, 'lacquer', 8);
      F.ball(sx, 1.38, 0, 0.05, brass, 'bronze');
    }
    F.box(0, 0.18, 0, 2.4, 0.08, 0.26, 0, wal, 'wood');
    F.box(0, 1.205, 0, 2.4, 0.07, 0.16, 0, lac, 'lacquer');
    F.decal(0, 1.215, 0.082, 0.6, 0.05, 0, 'oidong_rack_rail', (g, W, H) => {
      g.fillStyle = F.css(F.shade(lac, -0.1)); g.fillRect(0, 0, W, H);
      oif_row(g, OIF_SEQ.wardens, W * 0.3, H * 0.05, H * 0.9, F.css(F.col('gilt')), 1, true);
    }, 'lacquer');
    /* seven upright weapons */
    for (let i = 0; i < 7; i++) {
      const x = -0.9 + i * 0.3;
      oif_cy(F, x, 1.281, 0, 0.032, 0.032, 0.012, brass, 'bronze', 10);
      if (i === 0 || i === 3 || i === 6) {
        /* a brass-shod Order quarterstaff with its khakkhara ring and three jingle rings */
        oif_cy(F, x, 0.98, 0, 0.02, 0.018, 1.56, rose, 'wood', 10);
        oif_cy(F, x, 0.24, 0, 0.024, 0.022, 0.14, brass, 'bronze', 10);
        oif_ring(F, x, 1.79, 0, 0.052, 0.01, 'z', brass, 'bronze', 14, 0, F.TAU, 6);
        for (const o of [-0.03, 0.03]) oif_ring(F, x + o, 1.76, 0, 0.016, 0.004, 'x', brass, 'bronze', 8, 0, F.TAU, 4);
      } else if (i === 1 || i === 5) {
        /* an octagonal flanged mace */
        oif_cy(F, x, 0.88, 0, 0.02, 0.018, 1.36, wal, 'wood', 10);
        F.lathe(x, 1.54, 0, [[0, 0], [0.04, 0], [0.056, 0.05], [0.056, 0.19], [0.048, 0.24], [0, 0.24]], 0, F.col('iron'), 'metal', { nu: 8, flute: { n: 8, amp: 0.25, sharp: 4 } });
        F.ball(x, 1.8, 0, 0.028, brass, 'bronze');
      } else {
        /* a crescent halberd with its crimson silk tassel */
        oif_cy(F, x, 0.94, 0, 0.021, 0.019, 1.48, rose, 'wood', 10);
        F.lathe(x, 1.47, 0, [[0, 0], [0.018, 0], [0.042, 0.06], [0.03, 0.1], [0, 0.1]], 0, F.col('silkCrimson'), 'cloth', { nu: 10, flute: { n: 10, amp: 0.15 } });
        F.lathe(x, 0, 0, [[0, 1.56], [0.022, 1.56], [0.032, 1.68], [0.004, 1.85], [0, 1.85]], 0, pak, 'metal', { nu: 8 });
        const s = i === 2 ? 1 : -1;
        F.box(x + s * 0.07, 1.55, 0, 0.14, 0.22, 0.012, 0, pak, 'metal');
        F.tube([[x + s * 0.13, 1.55, 0], [x + s * 0.17, 1.62, 0], [x + s * 0.17, 1.7, 0], [x + s * 0.13, 1.77, 0]], 0.008, pak, 'metal', { seg: 4 });
      }
    }
  }
});

/* ====================================================================== the economy of the house */

/* 11. The chrono-artisan's workbench (ChronoArtisanWorkbench, 2.40 x 0.95 x 1.65 m; flywheel and screw barrel at rest) */
FURN({
  key: 'oidong_chrono_workbench', name: 'Chrono-artisan\'s workbench (mandrel lathe, flywheel, loupe arm, gear trays, procrastinator casings)', culture: 'oidong', tier: 'common',
  type: 'workstation', role: 'workbench', setting: 'indoor', rooms: ['workshop', 'study', 'signals'], anchor: 'wall',
  clearance: { front: 0.9 }, materials: ['timber', 'bronze', 'metal', 'glass', 'cloth'],
  w: 2.4, d: 0.95, h: 1.65,
  build: function (F) {
    const wal = F.col('timberWalnut'), mah = F.col('timberMahogany'), brass = F.col('brass'), iron = F.col('iron'), cop = F.col('copper');
    /* the heavy walnut bench: nine legs, stretchers, the mahogany top and the drawer apron with four drawers */
    for (const sx of [-1.12, 0, 1.12]) {
      for (const sz of [-0.41, 0.41]) F.box(sx, 0, sz, 0.09, 0.82, 0.09, 0, wal, 'wood');
      F.box(sx, 0.145, 0, 0.08, 0.07, 0.78, 0, wal, 'wood');
    }
    F.box(0, 0.145, -0.36, 2.28, 0.07, 0.08, 0, wal, 'wood');
    F.box(0, 0.8, 0, 2.4, 0.07, 0.95, 0, mah, 'wood');
    F.box(0, 0.62, -0.04, 2.24, 0.18, 0.72, 0, F.shade(mah, -0.06), 'wood');
    for (let i = 0; i < 4; i++) {
      const x = -0.84 + i * 0.56;
      F.box(x, 0.64, 0.325, 0.5, 0.14, 0.012, 0, mah, 'wood');
      F.rod(x - 0.05, 0.71, 0.342, x + 0.05, 0.71, 0.342, 0.008, brass, 'bronze');
    }
    /* the back tool rack: board, brass cap, shelf, a pinned calibration sheet in book hand, hung tools */
    F.box(0, 0.87, -0.43, 2.36, 0.78, 0.08, 0, mah, 'wood');
    F.box(0, 1.61, -0.41, 2.38, 0.04, 0.12, 0, brass, 'bronze');
    F.box(0, 1.26, -0.34, 2.32, 0.04, 0.22, 0, mah, 'wood');
    F.decal(0.6, 0.94, -0.388, 0.5, 0.3, 0, 'oidong_chrono_sheet', (g, W, H) => {
      g.fillStyle = F.css(F.col('paperParchment')); g.fillRect(0, 0, W, H);
      const ink = F.css(F.col('ink'));
      g.strokeStyle = ink; g.lineWidth = 1;
      for (let k = 0; k < 12; k++) { const a = k * Math.PI / 6; g.beginPath(); g.moveTo(H * 0.5 + Math.cos(a) * H * 0.18, H * 0.5 + Math.sin(a) * H * 0.18); g.lineTo(H * 0.5 + Math.cos(a) * H * 0.36, H * 0.5 + Math.sin(a) * H * 0.36); g.stroke(); }
      g.beginPath(); g.arc(H * 0.5, H * 0.5, H * 0.38, 0, Math.PI * 2); g.stroke();
      oif_hand(g, H * 1.0, H * 0.08, W - H * 1.08, H * 0.84, 4, ink, F.css(F.col('inkCrimson')), 5);
    }, 'cloth');
    for (let i = 0; i < 6; i++) {
      const x = -1.0 + i * 0.12;
      F.rod(x, 1.1, -0.39, x, 1.1, -0.36, 0.006, brass, 'bronze');
      F.rod(x, 1.09, -0.365, x, 0.94 + (i % 3) * 0.03, -0.365, 0.007, iron, 'metal');
    }
    /* the jeweller's mandrel lathe: iron bed, brass head- and tailstock, the axle out to the flywheel */
    F.box(-0.7, 0.87, -0.04, 0.52, 0.05, 0.16, 0, iron, 'metal');
    F.box(-0.78, 0.92, -0.04, 0.07, 0.24, 0.14, 0, brass, 'bronze');
    F.box(-0.48, 0.92, -0.04, 0.06, 0.2, 0.12, 0, brass, 'bronze');
    F.rod(-0.48, 1.08, -0.04, -0.745, 1.08, -0.04, 0.008, iron, 'metal');
    F.rod(-0.81, 1.12, -0.04, -0.97, 1.12, -0.04, 0.012, iron, 'metal');
    /* the spoked flywheel (Pivot_Flywheel at rest) */
    oif_ring(F, -0.94, 1.12, -0.04, 0.145, 0.018, 'x', brass, 'bronze', 22, 0, F.TAU, 8);
    F.rod(-0.97, 1.12, -0.04, -0.91, 1.12, -0.04, 0.032, brass, 'bronze');
    for (let k = 0; k < 6; k++) { const a = k * F.TAU / 6; F.rod(-0.94, 1.12, -0.04, -0.94, 1.12 + 0.14 * Math.sin(a), -0.04 + 0.14 * Math.cos(a), 0.009, brass, 'bronze'); }
    /* the screw-barrel pedestal and its banded barrel (Pivot_ScrewBarrel at rest) */
    oif_cy(F, -0.16, 0.92, -0.04, 0.08, 0.06, 0.1, iron, 'metal', 12);
    F.rod(-0.16, 0.97, -0.04, -0.16, 1.04, -0.04, 0.014, iron, 'metal');
    oif_cy(F, -0.16, 1.11, -0.04, 0.068, 0.068, 0.16, brass, 'bronze', 16);
    for (const dy of [-0.05, 0, 0.05]) oif_ring(F, -0.16, 1.11 + dy, -0.04, 0.072, 0.008, 'y', cop, 'bronze', 18, 0, F.TAU, 4);
    /* the articulating loupe arm */
    oif_cy(F, 0.18, 0.9, -0.22, 0.05, 0.04, 0.06, brass, 'bronze', 12);
    F.tube([[0.18, 0.92, -0.22], [0.18, 1.22, -0.14], [0.24, 1.16, 0.08]], 0.012, brass, 'bronze', { seg: 6 });
    oif_ring(F, 0.24, 1.15, 0.12, 0.065, 0.01, 'y', brass, 'bronze', 16, 0, F.TAU, 6);
    F.cyl(0.24, 1.144, 0.12, 0.058, 0.012, 0, F.col('quartz'), 'glass');
    /* the compartmented gear tray with four mainspring coils */
    F.box(0.48, 0.87, 0.12, 0.34, 0.035, 0.26, 0, brass, 'bronze');
    for (const [gx, gz] of [[0.4, 0.06], [0.56, 0.06], [0.4, 0.18], [0.56, 0.18]]) oif_ring(F, gx, 0.912, gz, 0.038, 0.006, 'y', cop, 'bronze', 12, 0, F.TAU, 4);
    /* two half-assembled mini-procrastinator casings */
    for (const sx of [0.78, 1.02]) {
      F.box(sx, 0.87, 0.04, 0.2, 0.04, 0.2, 0, mah, 'wood');
      F.cyl(sx, 0.91, 0.04, 0.065, 0.16, 0, F.col('quartz'), 'glass');
      oif_ring(F, sx, 0.99, 0.04, 0.082, 0.01, 'z', brass, 'bronze', 16, 0, F.TAU, 6);
    }
  }
});

/* 12. The scriptorium folio bench (ScriptoriumFolioBench, 2.20 x 1.00 x 1.05 m) */
FURN({
  key: 'oidong_scriptorium_bench', name: 'Scriptorium copying bench (sloped lacquer desk, pecha bundles, inkstone, kneeling cushions)', culture: 'oidong', tier: 'common',
  type: 'desk', role: 'writing_desk', setting: 'indoor', rooms: ['library', 'study', 'school', 'shrine'], anchor: 'floor',
  clearance: { front: 0.5 }, materials: ['lacquer', 'bronze', 'cloth', 'timber', 'stone', 'bamboo'],
  w: 2.2, d: 1.0, h: 1.05,
  build: function (F) {
    const lac = F.col('lacquerCrimson'), brass = F.col('brass'), saf = F.col('silkSaffron');
    /* three lacquered side panels on brass shoes, the rear gallery shelf and its back board */
    for (const sx of [-1.02, 0, 1.02]) {
      F.box(sx, 0, -0.1, 0.1, 0.72, 0.72, 0, lac, 'lacquer');
      F.box(sx, 0, -0.1, 0.12, 0.05, 0.76, 0, brass, 'bronze');
    }
    F.box(0, 0.85, -0.36, 2.2, 0.06, 0.28, 0, lac, 'lacquer');
    F.box(0, 0.89, -0.47, 2.2, 0.16, 0.06, 0, F.shade(lac, -0.08), 'lacquer');
    F.decal(0, 0.93, -0.438, 1.6, 0.09, 0, 'oidong_scriptorium_back', (g, W, H) => {
      g.fillStyle = F.css(F.shade(lac, -0.12)); g.fillRect(0, 0, W, H);
      oif_knot(g, 1, H - 1, 0, W * 0.3, F.css(F.col('gilt')), 1);
      oif_row(g, OIF_SEQ.gloss, W * 0.38, H * 0.06, H * 0.88, F.css(F.col('gilt')), 1, true);
      oif_knot(g, 1, H - 1, W * 0.7, W, F.css(F.col('gilt')), 1);
    }, 'lacquer');
    /* the sloped copying plane, falling to the front */
    oif_tilt(F, 0, 0.78, 0.04, 2.2, 0.56, 0.05, -Math.PI / 2 + 0.2, lac, 'lacquer');
    F.box(0, 0.742, 0.31, 2.2, 0.03, 0.03, 0, brass, 'bronze');
    /* an open pecha leaf pinned on the slope */
    oif_tilt(F, -0.4, 0.807, 0.046, 0.6, 0.18, 0.006, -Math.PI / 2 + 0.2, F.col('paperParchment'), 'cloth');
    /* two saffron kneeling cushions */
    for (const sx of [-0.55, 0.55]) F.pillow(sx, 0.045, 0.34, 0.58, 0.09, 0.32, 0, saf, 'cloth', { side: 0.4, puff: 0.55 });
    /* three woodblock pecha bundles wrapped in saffron silk */
    for (const px of [-0.74, -0.26, 0.28]) {
      F.box(px, 0.91, -0.35, 0.38, 0.025, 0.14, 0, F.col('rosewood'), 'wood');
      F.box(px, 0.935, -0.35, 0.36, 0.075, 0.13, 0, F.col('paperParchment'), 'cloth');
      F.box(px, 1.01, -0.35, 0.38, 0.02, 0.14, 0, F.col('rosewood'), 'wood');
      F.box(px, 0.927, -0.35, 0.1, 0.106, 0.145, 0, saf, 'cloth');
    }
    /* the basalt inkstone, the brass water-dropper and two bamboo brushes */
    F.box(0.76, 0.91, -0.35, 0.18, 0.032, 0.13, 0, F.col('basaltDark'), 'stone');
    F.lathe(0.94, 0.91, -0.36, [[0, 0], [0.025, 0], [0.036, 0.03], [0.02, 0.06], [0.006, 0.08], [0, 0.08]], 0, brass, 'bronze', { nu: 10 });
    for (const bz of [-0.39, -0.33]) F.rod(0.65, 0.955, bz, 0.87, 0.955, bz, 0.006, F.col('bambooCulm'), 'bamboo');
  }
});

/* 13. The tribute silk standard (Banner_GiftsOfFealty / Banner_GiftsOfEsteem, 0.75 x 0.15 x 2.85 m) */
FURN({
  key: 'oidong_silk_standard', name: 'Tribute silk standard', culture: 'oidong', tier: 'court',
  type: 'banner', role: 'standard', setting: 'both', rooms: ['hall', 'audience', 'court', 'antechamber', 'yard'], anchor: 'floor', hung: false,
  clearance: { front: 0.3 }, materials: ['bronze', 'lacquer', 'metal', 'cloth'],
  w: 0.75, d: 0.15, h: 2.85, variants: 2, variantNames: ['Gifts of Fealty (crimson)', 'Gifts of Esteem (turquoise)'], surface: false,
  build: function (F) {
    const esteem = F.variant === 1, brass = F.col('brass');
    const bg = esteem ? F.col('silkTurquoise') : F.col('silkCrimson'), trim = F.col('gilt');
    /* the weighted bronze pedestal and the pole (crimson lacquer for fealty, paktong for esteem) */
    F.box(0, 0, 0, 0.58, 0.07, 0.15, 0, F.col('bronze'), 'bronze');
    F.lathe(0, 0.07, -0.02, [[0, 0], [0.06, 0], [0.04, 0.05], [0, 0.05]], 0, brass, 'bronze', { nu: 12, nv: 3 });
    oif_cy(F, 0, 1.38, -0.02, 0.026, 0.02, 2.68, esteem ? F.col('paktong') : F.col('lacquerCrimson'), esteem ? 'metal' : 'lacquer', 12);
    /* the gilt wheel finial and the brass crossbar with its two tassel drops */
    oif_ring(F, 0, 2.77, -0.02, 0.068, 0.012, 'z', brass, 'bronze', 16, 0, F.TAU, 6);
    for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; F.rod(0, 2.77, -0.02, 0.06 * Math.cos(a), 2.77 + 0.06 * Math.sin(a), -0.02, 0.005, brass, 'bronze'); }
    F.ball(0, 2.835, -0.02, 0.022, brass, 'bronze');
    F.rod(-0.375, 2.52, 0.02, 0.375, 2.52, 0.02, 0.016, brass, 'bronze');
    for (const sx of [-0.35, 0.35]) F.lathe(sx, 2.31, 0.025, [[0, 0], [0.008, 0], [0.018, 0.12], [0.01, 0.18], [0, 0.18]], 0, brass, 'bronze', { nu: 8 });
    /* the silk banner: endless-knot bands, the 8-spoked wheel, the Xanadui line of the gift */
    F.decal(0, 0.89, 0.025, 0.68, 1.62, 0, 'oidong_standard_' + (esteem ? 'esteem' : 'fealty'), (g, W, H) => {
      const gold = F.css(trim);
      g.fillStyle = F.css(bg); g.fillRect(0, 0, W, H);
      g.strokeStyle = gold; g.lineWidth = 4; g.strokeRect(6, 6, W - 12, H - 12);
      oif_knot(g, 14, 34, 10, W - 10, gold, 2);
      oif_knot(g, H - 34, H - 14, 10, W - 10, gold, 2);
      oif_wheel(g, W * 0.5, H * 0.34, W * 0.28, gold, 3);
      const seq = esteem ? OIF_SEQ.esteem : OIF_SEQ.fealty;
      oif_row(g, seq, W * 0.08, H * 0.56, W * 0.18, gold, 2, true);
    }, 'cloth');
    F.box(0, 0.84, 0.025, 0.7, 0.06, 0.025, 0, esteem ? F.col('silkTurquoise') : brass, esteem ? 'cloth' : 'bronze');
  }
});

/* 14. The tribute chest (Chest_FealtyTribute / Chest_EsteemTribute, 1.10 x 0.70 x 0.78 m) */
FURN({
  key: 'oidong_tribute_chest', name: 'Tribute chest', culture: 'oidong', tier: 'court',
  type: 'storage', role: 'chest', setting: 'indoor', rooms: ['store', 'hall', 'audience', 'vault', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.7 }, materials: ['lacquer', 'timber', 'bronze', 'metal', 'cloth'],
  w: 1.1, d: 0.7, h: 0.78, variants: 2, variantNames: ['Fealty (crimson lacquer and brass)', 'Esteem (cedar and paktong)'],
  build: function (F) {
    const esteem = F.variant === 1;
    const body = esteem ? F.col('timberCedar') : F.col('lacquerCrimson'), bodyFam = esteem ? 'wood' : 'lacquer';
    const trim = esteem ? F.col('paktong') : F.col('brass'), trimFam = esteem ? 'metal' : 'bronze';
    /* bracket feet, the body, the waist band, the cambered lid and its raised top panel */
    for (const sx of [-0.49, 0.49]) for (const sz of [-0.29, 0.29]) F.box(sx, 0, sz, 0.12, 0.1, 0.12, 0, trim, trimFam);
    F.box(0, 0.08, 0, 1.06, 0.5, 0.66, 0, body, bodyFam);
    F.box(0, 0.565, 0, 1.1, 0.05, 0.7, 0, trim, trimFam);
    F.box(0, 0.61, 0, 1.08, 0.12, 0.68, 0, body, bodyFam);
    F.box(0, 0.73, 0, 0.94, 0.05, 0.56, 0, trim, trimFam);
    F.lathe(0, 0.78, 0, [[0, 0], [0.03, 0], [0.02, 0.012], [0, 0.015]], 0, trim, trimFam, { nu: 8, nv: 3 });
    /* the reinforcing straps, corner mounts and side carrying rings */
    for (const sx of [-0.34, 0.34]) F.box(sx, 0.08, 0, 0.055, 0.64, 0.69, 0, trim, trimFam);
    for (const sx of [-0.52, 0.52]) for (const sz of [-0.32, 0.32]) F.box(sx, 0.08, sz, 0.035, 0.5, 0.035, 0, trim, trimFam);
    for (const sx of [-1, 1]) {
      oif_ring(F, sx * 0.54, 0.4, 0, 0.065, 0.012, 'x', trim, trimFam, 14, 0, F.TAU, 6);
      F.box(sx * 0.533, 0.44, 0, 0.012, 0.05, 0.05, 0, trim, trimFam);
    }
    /* the front seal plaque: the gift's silk, its wheel and Xanadui line */
    F.decal(0, 0.3, 0.333, 0.28, 0.24, 0, 'oidong_chest_' + (esteem ? 'esteem' : 'fealty'), (g, W, H) => {
      const gold = F.css(F.col('gilt'));
      g.fillStyle = F.css(esteem ? F.col('silkTurquoise') : F.col('silkCrimson')); g.fillRect(0, 0, W, H);
      g.strokeStyle = gold; g.lineWidth = 3; g.strokeRect(3, 3, W - 6, H - 6);
      oif_wheel(g, W * 0.5, H * 0.36, H * 0.2, gold, 2);
      oif_row(g, esteem ? OIF_SEQ.esteem : OIF_SEQ.fealty, W * 0.1, H * 0.62, H * 0.28, gold, 1, false);
    }, 'cloth');
    F.rod(0, 0.56, 0.33, 0, 0.56, 0.342, 0.03, F.col('waxRed'), 'cloth');
  }
});

/* 15. The customs tally desk (CartYard_CustomsTallyDesk, 2.20 x 1.40 x 2.40 m) */
FURN({
  key: 'oidong_customs_tally_desk', name: 'Canopied customs tally desk (steelyard, abacus, tally-stick rack, tariff placard)', culture: 'oidong', tier: 'common',
  type: 'counter', role: 'customs_counter', job: 'customs', setting: 'both', rooms: ['market', 'yard', 'court', 'store', 'shop'], anchor: 'floor',
  clearance: { front: 1.0, back: 0.8 }, materials: ['stone', 'lacquer', 'timber', 'bronze', 'metal', 'cloth'],
  w: 2.2, d: 1.4, h: 2.4,
  build: function (F) {
    const lac = F.col('lacquerCrimson'), wal = F.col('timberWalnut'), brass = F.col('brass');
    /* four lacquered posts on granite plinths (the back pair taller) under the sloped timber-and-copper canopy */
    for (const sx of [-0.98, 0.98]) for (const sz of [-0.58, 0.58]) {
      F.box(sx, 0, sz, 0.2, 0.14, 0.2, 0, F.col('granite'), 'stone');
      const hp = sz < 0 ? 2.26 : 2.04;
      oif_cy(F, sx, 0.12 + hp / 2, sz, 0.055, 0.05, hp, lac, 'lacquer', 10);
    }
    const sn = Math.sin(0.16), cs = Math.cos(0.16);
    F.beam(0, 2.24 + 0.7 * sn, -0.7 * cs, 0, 2.24 - 0.7 * sn, 0.7 * cs, 2.2, 0.08, wal, 'wood');
    F.beam(0, 2.289 + 0.7 * sn, 0.008 - 0.7 * cs, 0, 2.289 - 0.7 * sn, 0.008 + 0.7 * cs, 2.2, 0.04, F.col('copper'), 'bronze');
    /* the heavy counter, its mahogany top and the tariff placard (the Order's wheel, the dispatch line) */
    F.box(0, 0, 0.1, 1.96, 0.88, 0.72, 0, wal, 'wood');
    F.box(0, 0.87, 0.1, 2.06, 0.06, 0.84, 0, F.col('timberMahogany'), 'wood');
    F.decal(0, 0.22, 0.462, 0.72, 0.52, 0, 'oidong_customs_placard', (g, W, H) => {
      const cr = F.css(F.col('inkCrimson'));
      g.fillStyle = F.css(F.col('timberCedar')); g.fillRect(0, 0, W, H);
      g.strokeStyle = cr; g.lineWidth = 4; g.strokeRect(8, 8, W - 16, H - 16);
      oif_wheel(g, W * 0.5, H * 0.34, H * 0.16, cr, 3);
      oif_row(g, OIF_SEQ.dispatch, W * 0.12, H * 0.58, H * 0.22, F.css(F.col('ink')), 2, true);
    }, 'wood');
    /* the suanpan abacus: frame, seven brass rods, three beads a rod */
    F.box(-0.48, 0.93, 0.1, 0.38, 0.03, 0.22, 0, F.col('rosewood'), 'wood');
    for (let i = 0; i < 7; i++) {
      const x = -0.62 + i * 0.28 / 6;
      F.rod(x, 0.962, 0.01, x, 0.962, 0.19, 0.004, brass, 'bronze');
      for (const z of [0.03, 0.07, 0.15]) F.rod(x, 0.962, z - 0.008, x, 0.962, z + 0.008, 0.011, F.col('timberPale'), 'wood');
    }
    /* the notched tally-stick rack */
    F.box(0.52, 0.93, -0.14, 0.44, 0.22, 0.16, 0, F.col('timberCedar'), 'wood');
    for (let i = 0; i < 6; i++) oif_cy(F, 0.36 + i * 0.064, 1.12, -0.14, 0.01, 0.01, 0.28, F.col('timberPale'), 'wood', 6);
    /* the hanging brass steelyard from the front eave: the hanger, the beam, the pan on three chains, the poise */
    F.rod(0, 2.15, 0.38, 0, 1.62, 0.38, 0.008, brass, 'bronze');
    oif_taper(F, [-0.28, 1.62, 0.38], [0.28, 1.62, 0.38], 0.012, 0.01, brass, 'bronze', 8);
    F.lathe(-0.22, 0, 0.38, [[0, 1.38], [0.14, 1.4], [0.16, 1.44]], 0, brass, 'bronze', { nu: 14, double: true });
    for (let k = 0; k < 3; k++) { const a = k * F.TAU / 3; F.rod(-0.22 + 0.15 * Math.cos(a), 1.44, 0.38 + 0.15 * Math.sin(a), -0.27, 1.615, 0.38, 0.003, brass, 'bronze'); }
    F.rod(0.2, 1.61, 0.38, 0.2, 1.56, 0.38, 0.003, brass, 'bronze');
    F.ball(0.2, 1.54, 0.38, 0.03, F.col('iron'), 'metal');
  }
});

/* ====================================================================== the trade goods */

/* 16. The chapterhouse sutra crate (chapterhouse_sutra_crate.glb, 0.54 x 0.40 x 0.38 m) */
FURN({
  key: 'oidong_sutra_crate', name: 'Wax-sealed sutra dispatch crate', culture: 'oidong', tier: 'common',
  type: 'storage', role: 'crate', setting: 'indoor', rooms: ['store', 'library', 'study', 'signals'], anchor: 'floor',
  clearance: { front: 0.4 }, materials: ['lacquer', 'timber', 'rope', 'cloth'],
  w: 0.54, d: 0.4, h: 0.38,
  build: function (F) {
    const lac = F.col('lacquerCrimson'), cedar = F.col('timberCedar'), rope = F.col('ropeHemp');
    for (const sx of [-0.21, 0.21]) F.box(sx, 0, 0, 0.08, 0.03, 0.4, 0, lac, 'lacquer');
    F.box(0, 0.03, 0, 0.52, 0.31, 0.38, 0, cedar, 'wood');
    for (const sx of [-0.245, 0.245]) for (const sz of [-0.175, 0.175]) F.box(sx, 0.03, sz, 0.035, 0.31, 0.035, 0, F.shade(cedar, -0.15), 'wood');
    F.box(0, 0.34, 0, 0.54, 0.04, 0.4, 0, lac, 'lacquer');
    /* the hemp binding round it both ways, and the Order's wax seal on the lid */
    for (const sx of [-0.16, 0.16]) F.tube([[sx, 0.03, 0.2], [sx, 0.383, 0.203], [sx, 0.383, -0.203], [sx, 0.03, -0.2]], 0.009, rope, 'rope', { seg: 5 });
    F.lathe(0, 0.372, 0, [[0, 0], [0.048, 0], [0.042, 0.016], [0, 0.016]], 0, F.col('waxRed'), 'cloth', { nu: 14, nv: 3 });
    /* the stamped front: the 8-spoked sigil and the dispatch line */
    F.decal(0, 0.09, 0.193, 0.26, 0.2, 0, 'oidong_sutra_stamp', (g, W, H) => {
      const cr = F.css(F.col('inkCrimson'));
      g.fillStyle = F.css(cedar); g.fillRect(0, 0, W, H);
      g.strokeStyle = cr; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      oif_wheel(g, W * 0.5, H * 0.36, H * 0.18, cr, 2);
      oif_row(g, OIF_SEQ.dispatch, W * 0.1, H * 0.6, H * 0.24, F.css(F.col('ink')), 1, true);
    }, 'wood');
  }
});

/* 17. The mini procrastinator in its transit cradle (mini_procrastinator.glb, 0.56 x 0.48 x 0.62 m; the drum at rest) */
FURN({
  key: 'oidong_mini_procrastinator', name: 'Mini procrastinator in its transit cradle (brass escapement drum, quartz resonators, copper coils)', culture: 'oidong', tier: 'court',
  type: 'monument', role: 'relic', setting: 'indoor', rooms: ['vault', 'workshop', 'store', 'study', 'signals'], anchor: 'floor',
  clearance: { front: 0.5 }, materials: ['timber', 'bronze', 'metal', 'glass', 'cloth'],
  w: 0.56, d: 0.48, h: 0.62, surface: false,
  build: function (F) {
    const mah = F.col('timberMahogany'), brass = F.col('brass'), cop = F.col('copper');
    /* the shock-mounted mahogany cradle base and its brass tray */
    F.box(0, 0, 0, 0.56, 0.06, 0.48, 0, mah, 'wood');
    F.box(0, 0.06, 0, 0.52, 0.03, 0.44, 0, brass, 'bronze');
    /* four brass stanchions, the bearing bars and the top plate with its carrying handle */
    for (const sx of [-0.23, 0.23]) {
      for (const sz of [-0.19, 0.19]) oif_cy(F, sx, 0.3, sz, 0.022, 0.018, 0.44, brass, 'bronze', 10);
      F.box(sx, 0.335, 0, 0.02, 0.03, 0.38, 0, brass, 'bronze');
    }
    F.box(0, 0.5125, 0, 0.5, 0.035, 0.42, 0, brass, 'bronze');
    oif_ring(F, 0, 0.53, 0, 0.075, 0.015, 'z', brass, 'bronze', 12, 0, Math.PI, 6);
    /* two hexagonal quartz resonators and the twin copper coils */
    for (const sz of [-0.13, 0.13]) F.lathe(0, 0.09, sz, [[0, 0], [0.042, 0], [0.042, 0.12], [0, 0.16]], 0, F.col('quartz'), 'glass', { nu: 6, nv: 3 });
    for (const sx of [-0.17, 0.17]) {
      oif_ring(F, sx, 0.24, 0, 0.075, 0.024, 'x', cop, 'bronze', 16, 0, F.TAU, 8);
      F.rod(sx - 0.03, 0.24, 0, sx + 0.03, 0.24, 0, 0.05, F.col('iron'), 'metal');
    }
    /* the escapement drum (Pivot_MiniWheelDrum at rest) on its axle across the bearing bars */
    F.rod(-0.23, 0.36, 0, 0.23, 0.36, 0, 0.008, brass, 'bronze');
    oif_ring(F, 0, 0.36, 0, 0.092, 0.012, 'x', brass, 'bronze', 20, 0, F.TAU, 6);
    F.rod(-0.035, 0.36, 0, 0.035, 0.36, 0, 0.035, cop, 'bronze');
    for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; F.rod(0, 0.36, 0, 0, 0.36 + 0.09 * Math.sin(a), 0.09 * Math.cos(a), 0.006, brass, 'bronze'); }
    /* the front apron plate and the monks' calibration tag (Xanadui only) */
    F.box(0, 0.08, 0.226, 0.24, 0.13, 0.01, 0, brass, 'bronze');
    F.decal(0, 0.09, 0.2325, 0.22, 0.11, 0, 'oidong_procrastinator_tag', (g, W, H) => {
      g.fillStyle = F.css(F.col('paperParchment')); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(F.col('inkCrimson')); g.lineWidth = 2; g.strokeRect(2, 2, W - 4, H - 4);
      oif_row(g, OIF_SEQ.calib, W * 0.06, H * 0.12, H * 0.72, F.css(F.col('inkCrimson')), 1, true);
    }, 'cloth');
  }
});

/* ====================================================================== the centrepieces */

/* 18. The Krator world map table (KratorWorldMapTable, 4.80 x 2.80 x 1.25 m): the relief crater slab and its 12 theatre pins */
const OIF_PINS = [[-0.8, 0.2], [0.1, 0.7], [-0.4, -0.5], [-0.9, -0.7], [0.5, 0.5], [0.4, -0.3], [-1.5, -0.6], [0.9, 0.6], [-0.2, -0.2], [-1.6, 0.5], [1.4, -0.2], [1.5, 0.8]];
FURN({
  key: 'oidong_map_table', name: 'The Krator map table (teak and brass, the relief crater under twelve theatre pins)', culture: 'oidong', tier: 'court',
  type: 'table', role: 'map_table', task: ['reading'], setting: 'indoor', rooms: ['study', 'war_room', 'library', 'hall', 'audience'], anchor: 'floor',
  clearance: { front: 1.0, back: 1.0, left: 0.8, right: 0.8 }, materials: ['timber', 'bronze', 'gold', 'lacquer', 'cloth', 'stone', 'emissive', 'ceramic'],
  w: 4.8, d: 2.8, h: 1.25, surface: false,
  build: function (F) {
    const teak = F.col('timberTeak'), brass = F.col('brass'), lac = F.col('lacquerCrimson'), gilt = F.col('gilt');
    /* six turned teak lotus-baluster legs with brass collars */
    for (const lx of [-2.24, 0, 2.24]) for (const lz of [-1.24, 1.24]) {
      F.lathe(lx, 0, lz, [[0, 0], [0.13, 0], [0.13, 0.06], [0.09, 0.11], [0.115, 0.32], [0.075, 0.52], [0.125, 0.72], [0.14, 0.84], [0, 0.84]], 0, teak, 'wood', { nu: 10, nv: 8 });
      oif_ring(F, lx, 0.72, lz, 0.13, 0.014, 'y', brass, 'bronze', 12, 0, F.TAU, 4);
    }
    /* mortised stretchers */
    for (const lz of [-1.24, 1.24]) F.box(0, 0.175, lz, 4.48, 0.07, 0.08, 0, teak, 'wood');
    for (const lx of [-2.24, 0, 2.24]) F.box(lx, 0.175, 0, 0.08, 0.07, 2.48, 0, teak, 'wood');
    /* the drawer apron: teak carcass, crimson lacquer band, six chart drawers with brass pulls */
    F.box(0, 0.78, 0, 4.66, 0.21, 2.66, 0, teak, 'wood');
    F.box(0, 0.81, 0, 4.58, 0.15, 2.7, 0, lac, 'lacquer');
    for (const s of [-1, 1]) for (const dx of [-1.52, 0, 1.52]) {
      F.box(dx, 0.83, s * 1.355, 1.16, 0.11, 0.025, 0, teak, 'wood');
      oif_ring(F, dx, 0.885, s * 1.375, 0.045, 0.009, 'z', brass, 'bronze', 8, 0, F.TAU, 4);
    }
    for (const s of [-1, 1]) F.decal(s * 2.332, 0.83, 0, 2.2, 0.11, s * Math.PI / 2, 'oidong_map_table_end', (g, W, H) => {
      g.fillStyle = F.css(F.shade(lac, -0.08)); g.fillRect(0, 0, W, H);
      oif_knot(g, 1, H - 1, 0, W * 0.3, F.css(gilt), 1);
      oif_row(g, OIF_SEQ.gloss, W * 0.36, H * 0.06, H * 0.88, F.css(gilt), 1, true);
      oif_knot(g, 1, H - 1, W * 0.7, W, F.css(gilt), 1);
    }, 'lacquer');
    /* the cornice and the brocade trim under it */
    F.box(0, 0.93, 0, 4.8, 0.06, 2.8, 0, teak, 'wood');
    F.box(0, 0.87, 0, 4.72, 0.06, 2.72, 0, F.col('silkSaffron'), 'cloth');
    /* the coaming round the 4.10 x 2.05 m map well, its vernier strips and corner bosses */
    for (const s of [-1, 1]) {
      F.box(0, 0.99, s * 1.2125, 4.8, 0.09, 0.375, 0, teak, 'wood');
      F.box(0, 1.07, s * 1.095, 4.26, 0.024, 0.14, 0, brass, 'bronze');
      F.box(s * 2.225, 0.99, 0, 0.35, 0.09, 2.05, 0, teak, 'wood');
      F.box(s * 2.12, 1.07, 0, 0.14, 0.024, 2.05, 0, brass, 'bronze');
    }
    for (const sx of [-2.28, 2.28]) for (const sz of [-1.28, 1.28]) F.box(sx, 0.997, sz, 0.24, 0.096, 0.24, 0, gilt, 'gold');
    /* the brass compass rose on the north-east bezel */
    oif_ring(F, 2.29, 1.088, 0.82, 0.08, 0.008, 'y', brass, 'bronze', 20, 0, F.TAU, 4);
    for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4, r = k % 2 ? 0.05 : 0.08; F.rod(2.29, 1.087, 0.82, 2.29 + r * Math.cos(a), 1.087, 0.82 + r * Math.sin(a), 0.006, brass, 'bronze'); }
    /* the vernier rail and its sighting carriage along the back, to 1.25 m */
    for (const sx of [-2.12, 2.12]) oif_cy(F, sx, 1.166, -1.16, 0.036, 0.03, 0.168, brass, 'bronze', 14);
    F.box(0, 1.218, -1.16, 4.36, 0.032, 0.055, 0, brass, 'bronze');
    F.box(-0.74, 1.206, -1.16, 0.18, 0.044, 0.09, 0, gilt, 'gold');
    F.rod(-0.74, 1.206, -1.14, -0.74, 1.04, -0.66, 0.003, brass, 'bronze');
    /* the relief crater: the sea floor of the well, the land within the rim, the ringed crater wall, its lakes and peaks */
    F.box(0, 0.99, 0, 4.1, 0.012, 2.05, 0, F.col('mapSea'), 'ceramic');
    /* each land a flat turned disc drawn out into an oval (two lobes) with a ragged coast (seven) */
    const land = (x, y, z, a, b, h, key, ph) => F.lathe(x, y, z, [[0, 0], [(a + b) / 2, 0], [(a + b) / 2 * 0.97, h], [0, h]], 0, F.col(key), key === 'mapLake' ? 'ceramic' : 'stone', { nu: 20, nv: 3, lobes: { n: 2, amp: (a - b) / (a + b) }, flute: { n: 7, amp: 0.06, sharp: 1 } });
    land(0, 1.002, 0, 1.95, 0.95, 0.007, 'mapLand', 0);
    land(-0.6, 1.009, -0.2, 0.9, 0.5, 0.003, 'mapHigh', 1);
    land(0.9, 1.009, 0.25, 0.7, 0.45, 0.003, 'mapHigh', 2);
    const rim = [];
    for (let i = 0; i <= 36; i++) { const a = i * F.TAU / 36, r = 1 + 0.035 * Math.cos(5 * a) + 0.02 * Math.cos(11 * a + 1); rim.push([Math.cos(a) * 1.86 * r, 1.008, Math.sin(a) * 0.9 * r]); }
    F.tube(rim, 0.012, F.col('mapRim'), 'stone', { seg: 4 });
    for (const [lx, lz, rx, rz] of [[-0.9, -0.55, 0.28, 0.14], [0.2, 0.1, 0.34, 0.16], [1.2, 0.55, 0.2, 0.1]]) land(lx, 1.0125, lz, rx, rz, 0.0015, 'mapLake', 3);
    for (const [px, pz, ph] of [[-1.3, -0.3, 0.012], [-1.1, 0.4, 0.01], [0.6, -0.5, 0.011], [1.55, -0.05, 0.012], [-0.3, 0.55, 0.009]]) F.cone(px, 1.006, pz, 0.06, ph, 0, F.col('mapRim'), 'stone');
    /* Longsong's golden stupa in miniature, and the twelve theatre pins (gilt shafts, glowing finials, enamelled flags) */
    F.lathe(-0.74, 1.0185, -0.66, [[0, 0], [0.032, 0], [0.024, 0.03], [0.012, 0.05], [0.008, 0.075], [0, 0.075]], 0, gilt, 'gold', { nu: 12 });
    OIF_PINS.forEach(([px, pz], i) => {
      F.lathe(px, 1.02, pz, [[0, 0], [0.026, 0], [0.028, 0.012], [0.008, 0.018], [0.006, 0.125], [0.022, 0.142], [0, 0.162]], 0, gilt, 'gold', { nu: 6, nv: 6 });
      F.ball(px, 1.165, pz, 0.018, i % 2 ? F.col('glowTeal') : F.col('glowAmber'), 'glow');
      F.box(px + 0.03, 1.109, pz, 0.055, 0.032, 0.006, 0, i % 3 ? F.col('bronzeVerdigris') : lac, i % 3 ? 'bronze' : 'lacquer');
    });
  }
});

/* 19. The seal pedestal (SealPedestal_Base, 3.20 x 3.20 x 0.35 m): the engraved obsidian and brass seal floor medallion */
FURN({
  key: 'oidong_seal_pedestal', name: 'Seal pedestal (obsidian floor medallion, bronze and verdigris rings, gilt stasis spokes)', culture: 'oidong', tier: 'court',
  type: 'monument', role: 'seal', setting: 'indoor', rooms: ['vault', 'shrine', 'hall'], anchor: 'floor',
  clearance: {}, materials: ['obsidian', 'bronze', 'gold'],
  w: 3.2, d: 3.2, h: 0.35, surface: false,
  build: function (F) {
    const obs = F.col('obsidian'), gilt = F.col('gilt');
    /* the cross-cut obsidian curb in the 3.20 m square */
    F.box(0, 0, 0, 3.2, 0.14, 2.26, 0, obs, 'obsidian');
    F.box(0, 0, 0, 2.26, 0.14, 3.2, 0, obs, 'obsidian');
    /* the bronze outer ring and the verdigris inner ring, stepped */
    F.lathe(0, 0, 0, [[1.18, 0.08], [1.54, 0.08], [1.54, 0.24], [1.18, 0.24], [1.18, 0.08]], 0, F.col('bronze'), 'bronze', { nu: 36, nv: 4 });
    F.lathe(0, 0, 0, [[0.92, 0.2], [1.22, 0.2], [1.22, 0.31], [0.92, 0.31], [0.92, 0.2]], 0, F.col('bronzeVerdigris'), 'bronze', { nu: 36, nv: 4 });
    /* the obsidian drum, its eight gilt stasis spokes and the gilt ring */
    F.lathe(0, 0, 0, [[0, 0], [0.96, 0], [0.92, 0.35], [0, 0.35]], 0, F.shade(obs, 0.04), 'obsidian', { nu: 36, nv: 3 });
    for (let k = 0; k < 8; k++) { const a = k * F.TAU / 8; F.box(0.42 * Math.sin(a), 0.33, 0.42 * Math.cos(a), 0.09, 0.02, 0.84, a, gilt, 'gold'); }
    oif_ring(F, 0, 0.335, 0, 0.92, 0.025, 'y', gilt, 'gold', 36, 0, F.TAU, 6);
    F.lathe(0, 0.35, 0, [[0, 0], [0.1, 0], [0.08, 0.004], [0, 0.004]], 0, gilt, 'gold', { nu: 16, nv: 3 });
  }
});

/* 20. The seal plaque (SealPlaque_LS00n, its register lectern; the accents of each seal stay with the vault's rooms) */
FURN({
  key: 'oidong_seal_plaque', name: 'Seal register plaque on its bronze lectern (a sealed thing\'s ward and number)', culture: 'oidong', tier: 'court',
  type: 'monument', role: 'seal_register', setting: 'indoor', rooms: ['vault', 'shrine', 'hall', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.7 }, materials: ['obsidian', 'bronze', 'gold', 'cloth'],
  w: 0.7, d: 0.48, h: 1.26, surface: false,
  build: function (F) {
    const obs = F.col('obsidian'), gilt = F.col('gilt'), tilt = -0.42;
    F.box(0, 0, 0, 0.68, 0.1, 0.48, 0, obs, 'obsidian');
    F.decal(0, 0.012, 0.242, 0.6, 0.076, 0, 'oidong_seal_base', (g, W, H) => {
      g.fillStyle = F.css(F.shade(obs, 0.05)); g.fillRect(0, 0, W, H);
      oif_row(g, OIF_SEQ.quiet, W * 0.2, H * 0.08, H * 0.84, F.css(gilt), 1, true);
    }, 'obsidian');
    oif_cy(F, 0, 0.49, 0, 0.075, 0.06, 0.88, F.col('bronze'), 'bronze', 12);
    F.lathe(0, 0.86, 0, [[0, 0], [0.065, 0], [0.11, 0.06], [0, 0.07]], 0, F.col('bronze'), 'bronze', { nu: 12 });
    /* the tilted obsidian slab in its gilt frame, the brass serial plate with its wheel, the paper ward strip with its
       seal marks (u runs up the slab, n out of its face) */
    const uy = Math.cos(tilt), uz = Math.sin(tilt), ny = -Math.sin(tilt), nz = Math.cos(tilt);
    const at = (x, u, n) => [x, 0.98 + u * uy + n * ny, u * uz + n * nz];
    let c = at(0, 0, -0.03); oif_tilt(F, 0, c[1], c[2], 0.7, 0.6, 0.04, tilt, gilt, 'gold');
    c = at(0, 0, 0); oif_tilt(F, 0, c[1], c[2], 0.66, 0.56, 0.06, tilt, obs, 'obsidian');
    c = at(-0.08, 0, 0.035); oif_tilt(F, -0.08, c[1], c[2], 0.42, 0.42, 0.01, tilt, F.col('brass'), 'bronze');
    c = at(0.22, 0, 0.035); oif_tilt(F, 0.22, c[1], c[2], 0.12, 0.42, 0.01, tilt, F.col('paperParchment'), 'cloth');
    for (const o of [-0.12, 0, 0.12]) { c = at(0.22, o, 0.042); oif_tilt(F, 0.22, c[1], c[2], 0.08, 0.02, 0.004, tilt, F.col('inkCrimson'), 'cloth'); }
    const w0 = at(-0.08, 0.02, 0.044), ring = [];
    for (let i = 0; i <= 24; i++) { const a = i * F.TAU / 24; ring.push([-0.08 + 0.1 * Math.cos(a), w0[1] + 0.1 * Math.sin(a) * uy, w0[2] + 0.1 * Math.sin(a) * uz]); }
    F.tube(ring, 0.008, gilt, 'gold', { seg: 4 });
    for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; F.rod(-0.08, w0[1], w0[2], -0.08 + 0.09 * Math.cos(a), w0[1] + 0.09 * Math.sin(a) * uy, w0[2] + 0.09 * Math.sin(a) * uz, 0.005, gilt, 'gold'); }
  }
});

/* ====================================================================== the trailside (outdoor) */

/* 21. The Zen granite triad and mani wall (Oidong_ZenGraniteTriadAndManiWall, 2.80 x 1.60 x 1.90 m) */
FURN({
  key: 'oidong_zen_triad_mani_wall', name: 'Raked-gravel terrace with the granite triad, a mani wall and a stone lantern', culture: 'oidong', tier: 'common',
  type: 'shrine', role: 'mani_wall', setting: 'outdoor', rooms: ['court', 'yard', 'garden', 'road'], anchor: 'floor',
  clearance: { front: 0.8 }, materials: ['stone', 'emissive'],
  w: 2.8, d: 1.6, h: 1.9, surface: false,
  build: function (F) {
    const moss = F.col('graniteMoss'), slate = F.col('slate');
    /* the raked white gravel in its granite kerb */
    F.box(0, 0, 0, 2.68, 0.09, 1.48, 0, F.col('gravelWhite'), 'stone');
    for (let i = 0; i < 9; i++) F.box(-0.62, 0.09, -0.6 + i * 0.15, 1.4, 0.006, 0.02, 0, F.shade(F.col('gravelWhite'), -0.08), 'stone');
    for (const sz of [-0.75, 0.75]) F.box(0, 0, sz, 2.8, 0.12, 0.1, 0, moss, 'stone');
    for (const sx of [-1.35, 1.35]) F.box(sx, 0, 0, 0.1, 0.12, 1.4, 0, moss, 'stone');
    /* the standing-stone triad: Heaven 1.90 m, Earth 1.28 m, Man 0.78 m */
    for (const [x, z, r, h, n] of [[-0.76, -0.08, 0.31, 1.82, 3], [-1.06, 0.22, 0.25, 1.2, 4], [-0.42, 0.28, 0.23, 0.7, 5]]) {
      F.lathe(x, 0.08, z, [[0, 0], [r * 0.9, 0], [r, h * 0.18], [r * 0.92, h * 0.6], [r * 0.6, h * 0.9], [0, h]], 0, moss, 'stone', { nu: 9, lobes: { n: n, amp: 0.14, ph: x } });
    }
    /* the mani wall: granite courses, the carved slate cap, twelve votive tablets leaning back to back, the chorten */
    F.box(0.22, 0.08, -0.14, 1.28, 0.18, 0.58, 0, moss, 'stone');
    F.box(0.22, 0.26, -0.14, 1.18, 0.44, 0.48, 0, moss, 'stone');
    F.box(0.22, 0.7, -0.14, 1.24, 0.08, 0.54, 0, slate, 'stone');
    F.decal(0.22, 0.33, 0.102, 1.0, 0.3, 0, 'oidong_mani_wall', (g, W, H) => {
      g.fillStyle = F.css(F.shade(moss, -0.05)); g.fillRect(0, 0, W, H);
      const ink = F.css(F.shade(slate, -0.2));
      oif_row(g, OIF_SEQ.mani, W * 0.06, H * 0.12, H * 0.76, ink, 3, true);
      oif_row(g, OIF_SEQ.mani, W * 0.54, H * 0.12, H * 0.76, ink, 3, true);
    }, 'stone');
    for (let i = 0; i < 6; i++) {
      const x = 0.22 - 0.48 + i * 0.192;
      oif_tilt(F, x, 0.93, -0.03, 0.18, 0.34, 0.04, -0.28, slate, 'stone');
      oif_tilt(F, x, 0.93, -0.25, 0.18, 0.34, 0.04, 0.28, slate, 'stone');
    }
    F.lathe(0.22, 0, -0.14, [[0, 1.08], [0.1, 1.08], [0.08, 1.18], [0.03, 1.26], [0, 1.3]], 0, moss, 'stone', { nu: 8 });
    /* the stone lantern: hexagonal post and base, the fire-box's six posts round its flame, the kasa roof and jewel */
    F.lathe(1.04, 0, 0.26, [[0, 0.08], [0.24, 0.08], [0.21, 0.22], [0.11, 0.26], [0.1, 0.72], [0.22, 0.8], [0.22, 0.86], [0, 0.86]], 0, moss, 'stone', { nu: 6 });
    for (let k = 0; k < 6; k++) { const a = k * F.TAU / 6; oif_cy(F, 1.04 + 0.15 * Math.sin(a), 0.99, 0.26 + 0.15 * Math.cos(a), 0.022, 0.022, 0.26, moss, 'stone', 6); }
    F.lathe(1.04, 0.89, 0.26, [[0, 0], [0.055, 0], [0.045, 0.14], [0, 0.14]], 0, F.col('glowButter'), 'glow', { nu: 10, nv: 3 });
    F.lathe(1.04, 0, 0.26, [[0, 1.12], [0.3, 1.12], [0.31, 1.16], [0.14, 1.3], [0.08, 1.33], [0.09, 1.38], [0.04, 1.44], [0, 1.47]], 0, moss, 'stone', { nu: 6 });
  }
});

/* 22. The courier relay stele (Oidong_CourierRelayStele, 1.80 x 0.90 x 2.20 m) */
FURN({
  key: 'oidong_courier_relay_stele', name: 'Courier relay stele (mile stele, hitching rail, dispatch lockbox, arrival gong)', culture: 'oidong', tier: 'common',
  type: 'monument', role: 'relay_post', setting: 'outdoor', rooms: ['road', 'yard', 'court', 'street'], anchor: 'floor',
  clearance: { front: 1.0 }, materials: ['stone', 'ceramic', 'bronze', 'timber', 'metal', 'rope', 'lacquer', 'cloth'],
  w: 1.8, d: 0.9, h: 2.2, surface: false,
  build: function (F) {
    const moss = F.col('graniteMoss'), brass = F.col('brass'), larch = F.col('larch'), iron = F.col('iron'), rope = F.col('ropeHemp');
    /* the mile stele: stepped base, shaft, the Order's blue-and-white porcelain band, the hipped cap and finial */
    F.box(-0.52, 0, 0, 0.68, 0.2, 0.64, 0, moss, 'stone');
    F.box(-0.52, 0.2, 0, 0.54, 0.16, 0.5, 0, moss, 'stone');
    F.box(-0.52, 0.36, 0, 0.38, 1.54, 0.32, 0, moss, 'stone');
    F.box(-0.52, 1.34, 0, 0.41, 0.38, 0.35, 0, F.col('porcelainBlue'), 'ceramic');
    for (const y of [1.33, 1.73]) oif_bx(F, -0.52, y, 0, 0.42, 0.03, 0.36, brass, 'bronze');
    F.decal(-0.52, 1.36, 0.177, 0.37, 0.34, 0, 'oidong_relay_band', (g, W, H) => {
      const blue = F.css(F.col('lacquerBlue'));
      g.fillStyle = F.css(F.col('porcelainBlue')); g.fillRect(0, 0, W, H);
      g.strokeStyle = blue; g.lineWidth = 3; g.strokeRect(4, 4, W - 8, H - 8);
      oif_wheel(g, W * 0.5, H * 0.33, H * 0.17, blue, 2);
      oif_row(g, OIF_SEQ.mile, W * 0.14, H * 0.58, H * 0.26, blue, 2, true);
    }, 'ceramic');
    F.lathe(-0.52, 0, 0, [[0, 1.9], [0.3, 1.9], [0.31, 1.95], [0.12, 2.1], [0, 2.12]], Math.PI / 4, moss, 'stone', { nu: 4 });
    F.ball(-0.52, 2.155, 0, 0.045, brass, 'bronze');
    /* the hitching rail between two larch posts, its iron tether rings and a coiled lead rope */
    for (const [x, h] of [[0.02, 1.18], [0.74, 1.92]]) { F.box(x, 0, 0, 0.28, 0.12, 0.28, 0, moss, 'stone'); F.box(x, 0.06, 0, 0.11, h, 0.11, 0, larch, 'wood'); }
    F.rod(-0.1, 1.06, 0, 0.86, 1.06, 0, 0.042, larch, 'wood');
    for (const rx of [0.18, 0.54]) oif_ring(F, rx, 1.01, 0.045, 0.048, 0.009, 'z', iron, 'metal', 14, 0, F.TAU, 6);
    oif_ring(F, 0.18, 0.94, 0.065, 0.075, 0.016, 'z', rope, 'rope', 16, 0, F.TAU, 6);
    /* the Order's blue lockbox on its bracket: the brass-sheathed lid, the hasp and a cinnabar wax seal */
    F.box(0.36, 1.1, 0.06, 0.06, 0.05, 0.16, 0, larch, 'wood');
    F.box(0.36, 1.15, 0.1, 0.36, 0.3, 0.26, 0, F.col('lacquerBlue'), 'lacquer');
    oif_tilt(F, 0.36, 1.47, 0.1, 0.4, 0.3, 0.04, -Math.PI / 2 + 0.12, brass, 'bronze');
    oif_bx(F, 0.36, 1.32, 0.24, 0.05, 0.09, 0.02, brass, 'bronze');
    F.rod(0.36, 1.24, 0.23, 0.36, 1.24, 0.242, 0.024, F.col('waxRed'), 'cloth');
    /* the gallows arm and brace, the two chains, the hammered-brass arrival gong and its boss */
    oif_bx(F, 0.52, 1.94, 0, 0.58, 0.08, 0.09, larch, 'wood');
    F.rod(0.74, 1.66, 0, 0.48, 1.92, 0, 0.026, larch, 'wood');
    for (const cx of [0.32, 0.48]) F.rod(cx, 1.9, 0, cx, 1.79, 0, 0.005, iron, 'metal');
    oif_drum(F, 0.4, 1.64, 0, 0.19, 0.036, 'z', brass, 'bronze', 28);
    F.ell(0.4, 1.64, 0.02, 0.055, 0.055, 0.03, 0, brass, 'bronze');
    /* the striker mallet hung by the right post */
    F.rod(0.74, 1.72, 0.06, 0.68, 1.56, 0.08, 0.004, rope, 'rope');
    F.rod(0.68, 1.56, 0.08, 0.68, 1.34, 0.08, 0.012, larch, 'wood');
    F.rod(0.6425, 1.34, 0.08, 0.7175, 1.34, 0.08, 0.032, F.col('waxRed'), 'cloth');
  }
});

/* 23. The paper-drying boards (Darling_PaperDryingBoards, 2.40 x 1.50 x 1.75 m) */
FURN({
  key: 'oidong_paper_drying_boards', name: 'Paper-drying boards and pulp vat (sun-drying pecha sheets)', culture: 'oidong', tier: 'common',
  type: 'workstation', role: 'drying_rack', setting: 'outdoor', rooms: ['yard', 'workshop', 'court'], anchor: 'floor',
  clearance: { front: 0.9 }, materials: ['timber', 'bamboo', 'cloth', 'plaster', 'stone'],
  w: 2.4, d: 1.5, h: 1.75, surface: false,
  build: function (F) {
    const larch = F.col('larch'), bam = F.col('bambooCulm'), wet = F.col('paperWet'), t = 0.24;
    /* three A-frames with their bamboo cross-rods, the bamboo ridge pole */
    for (const lx of [-1.04, 0, 1.04]) {
      F.rod(lx, 0.02, -0.66, lx, 1.72, -0.22, 0.032, larch, 'wood');
      F.rod(lx, 0.02, 0.16, lx, 1.72, -0.22, 0.032, larch, 'wood');
      F.rod(lx, 0.56, -0.52, lx, 0.56, 0.02, 0.024, bam, 'bamboo');
    }
    F.rod(-1.18, 1.71, -0.22, 1.18, 1.71, -0.22, 0.03, bam, 'bamboo');
    /* the drying boards on both slopes, wet sheets plastered on each */
    for (const bx of [-0.76, 0, 0.76]) {
      oif_tilt(F, bx, 0.92, -0.02, 0.7, 1.56, 0.035, -t, larch, 'wood');
      [-0.52, -0.17, 0.18, 0.53].forEach((sy, si) => {
        const y = 0.92 + sy * Math.cos(t) + 0.021 * Math.sin(t), z = -0.02 - sy * Math.sin(t) + 0.021 * Math.cos(t);
        oif_tilt(F, bx + 0.015 * ((si % 2) - 0.5), y, z, 0.58, 0.27, 0.006, -t, wet, 'cloth');
      });
      oif_tilt(F, bx, 0.9, -0.42, 0.68, 1.5, 0.032, t, larch, 'wood');
      for (const sy of [-0.42, 0, 0.42]) {
        const y = 0.9 + sy * Math.cos(t) + 0.02 * Math.sin(t), z = -0.42 + sy * Math.sin(t) - 0.02 * Math.cos(t);
        oif_tilt(F, bx, y, z, 0.56, 0.27, 0.006, t, wet, 'cloth');
      }
    }
    /* the pulp vat: base, walls, lashed bamboo rails, the milky slurry, the deckle mould and the paddle */
    const vx = -0.16, vz = 0.44;
    F.box(vx, 0, vz, 1.68, 0.1, 0.54, 0, larch, 'wood');
    for (const s of [-1, 1]) {
      F.box(vx, 0.1, vz + s * 0.245, 1.68, 0.42, 0.05, 0, larch, 'wood');
      F.box(vx + s * 0.815, 0.1, vz, 0.05, 0.42, 0.44, 0, larch, 'wood');
      F.rod(vx - 0.88, 0.5, vz + s * 0.28, vx + 0.88, 0.5, vz + s * 0.28, 0.026, bam, 'bamboo');
    }
    F.decal(vx, 0.2, vz + 0.272, 0.6, 0.2, 0, 'oidong_paper_vat', (g, W, H) => {
      g.fillStyle = F.css(larch); g.fillRect(0, 0, W, H);
      oif_row(g, OIF_SEQ.paper, W * 0.2, H * 0.1, H * 0.8, F.css(F.col('ink')), 2, true);
    }, 'wood');
    F.box(vx, 0.435, vz, 1.58, 0.03, 0.44, 0, F.col('pulpSlurry'), 'plaster');
    F.box(vx + 0.32, 0.525, vz, 0.64, 0.03, 0.36, 0.14, bam, 'bamboo');
    F.box(vx + 0.32, 0.555, vz, 0.56, 0.006, 0.28, 0.14, wet, 'cloth');
    F.rod(vx - 0.55, 0.22, vz, vx - 0.78, 0.86, vz + 0.16, 0.02, bam, 'bamboo');
    /* a stack of pressed damp sheets on a bamboo stool, weighted with a stone */
    F.box(0.92, 0, 0.44, 0.42, 0.22, 0.34, 0, bam, 'bamboo');
    F.box(0.92, 0.22, 0.44, 0.36, 0.16, 0.26, 0, wet, 'cloth');
    F.ell(0.92, 0.43, 0.44, 0.09, 0.05, 0.08, 0, F.col('graniteMoss'), 'stone');
  }
});

/* 24. The quiet-vault stele (Longsong_QuietVaultStele, 0.90 x 0.70 x 1.85 m) */
FURN({
  key: 'oidong_quiet_vault_stele', name: 'Quiet-vault threshold stele (lead-sheathed, damped pull-bell, sand urn)', culture: 'oidong', tier: 'court',
  type: 'monument', role: 'warning_stele', setting: 'outdoor', rooms: ['vault', 'court', 'road', 'antechamber'], anchor: 'floor',
  clearance: { front: 0.8 }, materials: ['stone', 'metal', 'bronze', 'rope', 'lacquer'],
  w: 0.9, d: 0.7, h: 1.85, surface: false,
  build: function (F) {
    const bas = F.col('basaltDark'), lead = F.col('lead'), brass = F.col('brass'), iron = F.col('iron');
    /* the basalt isolation plinth and its lead sheet */
    F.box(0, 0, 0, 0.88, 0.14, 0.66, 0, bas, 'stone');
    F.box(0, 0.14, 0, 0.8, 0.04, 0.58, 0, lead, 'metal');
    /* the lead-sheathed octagonal stele */
    F.lathe(-0.14, 0, -0.02, [[0, 0.18], [0.26, 0.18], [0.26, 0.3], [0.22, 0.34], [0.22, 1.56], [0.25, 1.6], [0.25, 1.65], [0.1, 1.8], [0, 1.85]], 0, lead, 'metal', { nu: 8 });
    /* the framed warning plaque (no clocks beyond this threshold: the barred escapement and the Xanadui line) and the slate panel */
    F.box(-0.14, 0.69, 0.2, 0.31, 0.74, 0.03, 0, brass, 'bronze');
    F.box(-0.14, 0.71, 0.205, 0.27, 0.7, 0.035, 0, F.shade(lead, -0.05), 'metal');
    F.box(-0.14, 0.36, 0.205, 0.27, 0.32, 0.035, 0, F.col('slate'), 'stone');
    F.decal(-0.14, 0.73, 0.2245, 0.25, 0.66, 0, 'oidong_quiet_plaque', (g, W, H) => {
      const ink = F.css(F.col('paperParchment')), cr = F.css(F.col('inkCrimson'));
      g.fillStyle = F.css(F.shade(lead, -0.05)); g.fillRect(0, 0, W, H);
      const cx = W / 2, cy = H * 0.24, r = W * 0.3;
      g.strokeStyle = ink; g.lineWidth = 2;
      g.beginPath(); g.arc(cx, cy, r, 0, Math.PI * 2); g.stroke();
      for (let k = 0; k < 10; k++) { const a = k * Math.PI / 5; g.beginPath(); g.moveTo(cx + Math.cos(a) * r, cy + Math.sin(a) * r); g.lineTo(cx + Math.cos(a + 0.2) * r * 1.2, cy + Math.sin(a + 0.2) * r * 1.2); g.stroke(); }
      g.strokeStyle = cr; g.lineWidth = 4; g.beginPath(); g.moveTo(cx - r * 1.2, cy + r * 1.2); g.lineTo(cx + r * 1.2, cy - r * 1.2); g.stroke();
      oif_row(g, OIF_SEQ.quiet.slice(0, 2), W * 0.14, H * 0.48, W * 0.32, ink, 2, false);
      oif_row(g, OIF_SEQ.quiet.slice(2), W * 0.08, H * 0.7, W * 0.28, ink, 2, true);
    }, 'metal');
    F.decal(-0.14, 0.37, 0.2245, 0.25, 0.3, 0, 'oidong_quiet_slate', (g, W, H) => {
      g.fillStyle = F.css(F.col('slate')); g.fillRect(0, 0, W, H);
      oif_hand(g, W * 0.08, H * 0.08, W * 0.84, H * 0.84, 4, F.css(F.col('paperParchment')), F.css(F.col('paperParchment')), 9);
    }, 'stone');
    /* the damped pull-bell on its iron bracket, the braided cord and the blue grip */
    F.box(0.25, 0.18, -0.08, 0.06, 1.46, 0.06, 0, iron, 'metal');
    F.box(0.25, 1.56, 0.04, 0.05, 0.04, 0.26, 0, iron, 'metal');
    F.lathe(0.25, 0, 0.12, [[0, 1.56], [0.03, 1.56], [0.065, 1.48], [0.095, 1.38], [0.088, 1.38], [0.055, 1.47], [0, 1.54]], 0, brass, 'bronze', { nu: 20 });
    F.rod(0.25, 1.42, 0.12, 0.25, 0.865, 0.12, 0.006, F.col('ropeHemp'), 'rope');
    oif_cy(F, 0.25, 0.82, 0.12, 0.018, 0.022, 0.09, F.col('lacquerBlue'), 'lacquer', 12);
    /* the ribbed basalt sand-damping urn, its lead band and the heaped quartz sand */
    F.lathe(0.23, 0, 0.1, [[0, 0.18], [0.13, 0.18], [0.18, 0.34], [0.19, 0.52], [0.15, 0.64], [0.17, 0.68], [0.14, 0.7], [0.13, 0.62], [0, 0.62]], 0, bas, 'stone', { nu: 20, flute: { n: 12, amp: 0.04 } });
    F.lathe(0.23, 0, 0.1, [[0.2, 0.44], [0.205, 0.47], [0.2, 0.5]], 0, lead, 'metal', { nu: 20 });
    F.ell(0.23, 0.65, 0.1, 0.135, 0.047, 0.135, 0, F.col('sand'), 'stone');
  }
});
