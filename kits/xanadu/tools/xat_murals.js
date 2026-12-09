#!/usr/bin/env node
/* kits/xanadu/tools/xat_murals.js: the procedural mural painter for the Atitlan block houses (kits/xanadu/ATITLAN.md).
   The owner, 2026-12-08: the lake towns' walls painted as Santa Catarina Palopo's and San Juan La Laguna's are, in the huipils'
   brocade (stepped chevrons round a bird, rows of birds and deer, rombo lattices, triangle friezes), "with some shared Xanadu
   flourishes" (the eight-spoke wheel, the lotus band, the maroon and gold), and "a procedural mural generator, can pull code from
   the Hill Talei kit". Hill Talei's painter (godot/hill_talei/ht_patterns.gd) paints ink masks into buffers and a shader inks
   them; its lessons kept here: every motif is a pure function of the tile's own coordinates and the set's seed (KRAND, never
   draw order), the tile is exactly periodic (a motif's distance is taken to its nearest periodic image, as Talei's tiles meet
   their neighbours), and the paint is hand-laid (a periodic domain warp wobbles every edge; a streaked grain lies in the paint).
   Unlike Talei's, the painter is not a twin in two engines: bake_murals.py runs it once and tools/textures/process.py makes each
   tile a library set (core/materials/patterns/xanadu-atitlan/<id>), so the kit's sheet and the Godot pack read the same images.
   The recipes (the set table, XATMOD.MURALS in extra/88ob-xat-record.js: gen, pal, tile) are this file's PAINT; the palettes PAL.

     node kits/xanadu/tools/xat_murals.js OUT_DIR [id ...] [--px 1024]   writes OUT_DIR/<id>.png, one tile a set
   Deterministic: the same id, the same bytes. */
'use strict';
const fs = require('fs'), path = require('path'), zlib = require('zlib');
const ROOT = path.join(__dirname, '..', '..', '..');
require(path.join(ROOT, 'core', 'rand', '08-core-rand.js'));
const KRAND = globalThis.KRAND;

/* ---------------------------------------------------------------- the palettes (sRGB, as a painter mixes them; the Palopo walls) */
const hex = h => [((h >> 16) & 255) / 255, ((h >> 8) & 255) / 255, (h & 255) / 255];
const PAL = {
  palopo:  { ground: 0xf2f0ea, a: 0x2a62c8, b: 0x2fc0c8, c: 0x74b8ea, d: 0x1f3f8a, e: 0xe8483a },   /* white, cobalt, turquoise, sky */
  lake:    { ground: 0x2ab8c0, a: 0x1f3f8a, b: 0xf2c12e, c: 0xf07aa8, d: 0xf2f0ea, e: 0x3aa84a },   /* turquoise, lapis, yellow, pink */
  sanjuan: { ground: 0x2f4fae, a: 0xf07aa8, b: 0x3cc8c8, c: 0x3aa84a, d: 0xf2f0ea, e: 0xe8483a },   /* cobalt, pink, turquoise, green */
  sunset:  { ground: 0xf08a2a, a: 0xf2c12e, b: 0xc83a2e, c: 0x2f4fae, d: 0xf2f0ea, e: 0x3aa84a },   /* orange, yellow, red, cobalt */
  frieze:  { ground: 0x2f5fc0, a: 0xf2c12e, b: 0x3aa84a, c: 0xf4f2ea, d: 0x2ab8c0, e: 0xe8483a },   /* blue, yellow, green, white */
  xanadu:  { ground: 0xe8a030, a: 0x6e2a2a, b: 0x2aa5a0, c: 0xd4a030, d: 0xf4efe4, e: 0x1e3f8a },   /* saffron, maroon, turquoise, gold */
  /* the pixel-sprite wall (the owner, 2026-12-08: "pseudo pixelated pseudo sprites" in the manner of an old terminal game's
     tiles): a deep teal ground, a faint dot grid, figures in one colour and one detail colour */
  sprite:  { ground: 0x0f3b3a, a: 0xbcd4cc, b: 0xb59a6a, c: 0x22a82e, d: 0xd8521e, e: 0xd46ad8, g: 0x3aaee0, f: 0x4f7f7a, h: 0xf2f0ea }
};

/* ---------------------------------------------------------------- the brocade's figures (huipil birds and deer are laid on a
   grid, so they are cells): a letter a cell's palette key, '.' none */
const QUETZAL = [
  '.....aa.........',
  '....aaaa........',
  '...aaeaaa.......',
  '...aaaaacc......',
  '....aaaa........',
  '...bbbbbb.......',
  '..bbbbbbbb......',
  '.bbaabbbaa......',
  'ccaaaabbaaa.....',
  'cc...aaaaaa.....',
  'c.....a..a......',
  '.....aa..aa.....'];
const DEER = [
  '.c.c........',
  '..c.........',
  '.aaa........',
  'aeaa........',
  '.aaaa.......',
  '..aaaaaaaa.a',
  '..aaaaaaaaa.',
  '..aa....aa..',
  '..a.a..a.a..',
  '.a...a.a..a.'];
const TUFT = ['c...c..c', '.c.c..c.', '.c.c.c..', '..c..c..'];
const DIAMOND5 = ['..a..', '.aba.', 'abcba', '.aba.', '..a..'];

/* ---------------------------------------------------------------- the sprite maker (the owner, 2026-12-08: pixel sprites as
   another Palopo figure, "more cohesive creatures or heroic figures", on San Juan's cobalt ground). Original figures, built from
   the kit's own templates below (m the body, x the garment, w white, k the accent) and dressed from a seed: a hero takes a spear,
   a shield, a staff or a banner and a crest, horns or a hood; a creature its markings. The colours are palette keys chosen per
   figure. sprite(seed, 'hero' | 'beast') returns rows of palette keys ('.' none), facing right */
const HERO = [
  '.....mmm......', '....mmmmm.....', '....mmm.mm....', '....mmmmmm....', '.....mmm......', '...xxxxxxx....',
  '..mxxxxxxxm...', '..mmxxxxxmm...', '..m.xxxxx.mm..', '..m.wwwww..m..', '..m.xxxxx..m..', '....xxxxx.....',
  '....mm.mm.....', '....mm..mm....', '...mm....mm...', '..mmm....mmm..'];
const SAGE = [
  '.....mmm......', '....mmmmm.....', '....mmm.mm....', '....mmmmmm....', '.....mmm......', '....xxxxx.....',
  '...xxxxxxx....', '..mxxxxxxxm...', '..mxxwxxxxmm..', '..m.xwxxx..m..', '....xwxxxx....', '...xxwxxxxx...',
  '...xxwxxxxx...', '..xxxwxxxxxx..', '..xxxwxxxxxx..', '...mm....mm...'];
const BEASTS = {
  stag: ['...........kk', '..........k.k', '..........mmm', '.........mm.m', '.........mmmm', '.mmmmmmmmmm..', 'mmxxmmmxxmm..',
    '.mmmmmmmmm...', '.mm.mm..mm.m.', '.m..m....m.m.', '.m..m....m..m', 'mm.mm...mm.mm'],
  jaguar: ['..........mm.', '.........mmmm', '.........mm.m', '.m.......mmmmw', 'm.mmmmmmmmmm.', 'm.mxmmxmmxmm.', '.mmmmxmmxmmm.',
    '..mmmmmmmmm..', '..mm.m..mm.m.', '..m..m...m..m', '.mm.mm..mm.mm'],
  bird: ['.......kk....', '......kmm....', '......mm.m...', '......mmmmkk.', '.....mmmm....', '...xxxxxmm...', '.xxxxxxxmmm..',
    'xxwwxxxxmmm..', 'x..wwxxmmm...', '......mmm....', '......k.k....', '.....kk.kk...'],
  serpent: ['..........mm.', '.........mm.mk', '.........mmmm.', '........mm....', '..mmm...mm....', '.mmxmm..mxm...', 'mm..mm.mm.....',
    'm....mxmm.....', '.......m......', '.............'],
  hound: ['...........mm', '..........mm.m', '.m........mmmm', 'm.........mm..', 'm.mmmmmmmmmm..', '.mmxxxxxxmmm..', '..mmmmmmmmm...',
    '..m.m...m.m...', '..m..m..m..m..', '.mm.mm.mm.mm..']
};
const SPRITE_W = 14, SPRITES = new Map();
function sprite(seed, kind) {
  const key = seed + ':' + kind; if (SPRITES.has(key)) return SPRITES.get(key);
  const R = KRAND.stream(seed), cols = ['a', 'b', 'c'], m = R.pick(cols), x = R.pick(cols.filter(c => c !== m).concat(['d']));
  let g;
  if (kind === 'beast') { g = R.pick(Object.keys(BEASTS).map(k => BEASTS[k])).map(r => r.split('')); }
  else {
    const sage = R.chance(.3); g = (sage ? SAGE : HERO).map(r => r.split(''));
    const set = (cx, cy, k) => { if (cy >= 0 && cy < g.length && cx >= 0 && cx < SPRITE_W) g[cy][cx] = k; };
    const head = R.pick(['crest', 'horns', 'hood', 'plain']);
    if (head === 'crest') { set(6, 0, 'k'); set(5, 0, 'k'); g.unshift('...kk.........'.split('')); g.pop(); }
    else if (head === 'horns') { set(4, 0, 'w'); set(8, 0, 'w'); g[0][3] = 'w'; g[0][9] = 'w'; }
    else if (head === 'hood') { for (let r = 0; r < 4; r++) { set(3, r + 1, 'x'); } set(4, 0, 'x'); set(5, 0, 'x'); }
    const hand = sage ? R.pick(['staff', 'staff', 'banner']) : R.pick(['spear', 'spear', 'banner', 'staff']);
    const col = 12;
    if (hand === 'spear') { for (let r = 1; r < 16; r++) set(col, r, 'k'); set(col, 0, 'w'); set(col - 1, 1, 'w'); set(col + 1, 1, 'w'); }
    else if (hand === 'staff') { for (let r = 2; r < 16; r++) set(col, r, 'k'); set(col - 1, 1, 'w'); set(col, 1, 'w'); set(col + 1, 1, 'w'); set(col, 0, 'w'); }
    else { for (let r = 0; r < 16; r++) set(col, r, 'k'); for (let r = 0; r < 4; r++) { set(col + 1, r, 'x'); if (r < 3) set(col - 1 + 0, r, 'k'); } }
    if (!sage && R.chance(.6)) { for (let r = 6; r <= 10; r++) for (let c = 0; c <= 2; c++) set(c, r, 'k'); set(1, 8, 'w'); }
  }
  const map = { m, x, w: 'd', k: 'e' };
  const out = g.map(r => r.map(ch => ch === '.' ? '.' : map[ch] || m).join('')); SPRITES.set(key, out); return out;
}

/* a sprite's main colour: its most common key */
const spriteMain = sp => { if (sp._main) return sp._main; const n = {}; for (const r of sp) for (const ch of r) if (ch !== '.') n[ch] = (n[ch] || 0) + 1;
  return (sp._main = Object.keys(n).sort((p, q) => n[q] - n[p])[0]); };

/* ---------------------------------------------------------------- periodic helpers (metres; a tile W x H) */
function Tile(W, H, seed) {
  const T = { W, H, seed };
  /* the signed offset from c to x on a circle of period P: the nearest periodic image */
  T.dx = (x, cx) => { let d = x - cx; d -= W * Math.round(d / W); return d; };
  T.dy = (y, cy) => { let d = y - cy; d -= H * Math.round(d / H); return d; };
  /* periodic value noise: n cells across the tile, smooth, in [0, 1) */
  T.noise = (x, y, n, salt, m) => {
    const nx = Math.max(1, Math.round(n * W)), ny = Math.max(1, Math.round((m == null ? n : m) * H)), fx = x / W * nx, fy = y / H * ny;
    const ix = Math.floor(fx), iy = Math.floor(fy), tx = fx - ix, ty = fy - iy, s = t => t * t * (3 - 2 * t);
    const v = (i, j) => KRAND.unit(KRAND.hash(seed, salt, ((i % nx) + nx) % nx, ((j % ny) + ny) % ny));
    const a = v(ix, iy), b = v(ix + 1, iy), c = v(ix, iy + 1), d = v(ix + 1, iy + 1);
    return a + (b - a) * s(tx) + (c - a) * s(ty) + (a - b - c + d) * s(tx) * s(ty);
  };
  return T;
}
/* a cell figure: the palette key at (x, y) of a figure centred at (cx, cy), cell c metres, flipped when fl < 0, else null */
function figure(T, F, x, y, cx, cy, c, fl) {
  const rows = F.length, cols = F[0].length, u = T.dx(x, cx) * (fl < 0 ? -1 : 1), v = T.dy(y, cy);
  const col = Math.floor(u / c + cols / 2), row = Math.floor(rows / 2 - v / c);
  if (row < 0 || row >= rows || col < 0 || col >= cols) return null;
  const ch = F[row][col];
  return ch === '.' ? null : ch;
}
/* in a triangle (x0, y0 the base's left, w wide, h tall; h < 0 points down) */
const inTri = (u, v, w, h) => { if (h < 0) { v = -v; h = -h; } if (v < 0 || v > h) return false; const half = w / 2 * (1 - v / h); return Math.abs(u - w / 2) <= half; };

/* ---------------------------------------------------------------- the recipes: (T, P, x, y) -> a palette key ('ground' etc.).
   x across the tile, y UP the wall, both in metres from the tile's bottom left */
const PAINT = {
  /* the Palopo wall: concentric stepped diamonds round a brocade bird, each tile's diamonds meeting its neighbours' in chevrons */
  chevron(T, P, x, y) {
    const cx = T.W / 2, cy = T.H / 2, s = .08, du = T.dx(x, cx), dv = T.dy(y, cy);
    if (T.set.fig === 'sprite') {   /* the pixel sprite in the bird's place (the owner, 2026-12-08: another Palopo figure) */
      const sp = sprite(KRAND.child(T.seed, 'fig'), 'hero'), k = figure(T, sp, x, y, cx, cy, .075, 1);
      if (k) return k === spriteMain(sp) ? 'd' : 'e';   /* the palette's dark key, the detail in its accent */
    } else {
      const f = figure(T, QUETZAL, x, y, cx, cy - .02, .075, 1);
      if (f) return f === 'e' ? 'ground' : f === 'c' ? 'e' : f === 'b' ? 'b' : 'a';
    }
    const d = (Math.floor(Math.abs(du) / s) + Math.floor(Math.abs(dv) / s)) * s;
    if (d < .62) return 'ground';
    const k = Math.floor((d - .62) / .09) % 6;
    return ['a', 'ground', 'b', 'ground', 'c', 'ground'][k];
  },
  /* San Juan's rows: a band of big brocade birds, a zigzag line, a row of small deer, a line, the birds again */
  birds(T, P, x, y) {
    const H = T.H, band = y / H;
    if (band > .42) {   /* the birds, alternating colour and facing, two a tile */
      const cy = H * .71, i = Math.floor((x / T.W) * 2), cx = (i + .5) * T.W / 2, fl = i % 2 ? -1 : 1;
      const f = figure(T, QUETZAL, x, y, cx, cy, .1, fl);
      if (f) return f === 'e' ? 'ground' : f === 'a' ? (i % 2 ? 'b' : 'a') : f === 'b' ? 'd' : 'e';
      return 'ground';
    }
    /* the zigzag line between the rows */
    const zp = T.W / Math.round(T.W / .6), zz = .36 * H + .12 * Math.abs(((x / zp) % 1 + 1) % 1 - .5) * 2;
    if (Math.abs(y - zz) < .035) return 'd';
    if (band < .3) {    /* the deer, four a tile, under a stepped diamond each */
      const i = Math.floor((x / T.W) * 4), cx = (i + .5) * T.W / 4, f = figure(T, DEER, x, y, cx, H * .15, .045, 1);
      if (f) return f === 'e' ? 'ground' : f === 'a' ? 'c' : 'd';
      const g = figure(T, DIAMOND5, x, y, Math.round(x / (T.W / 4)) * T.W / 4, H * .15, .05, 1);
      if (g) return g === 'a' ? 'b' : g === 'b' ? 'a' : 'd';
    }
    if (Math.abs(y - .03 * H) < .02) return 'e';
    return 'ground';
  },
  /* the rombo lattice: dark lines on a diagonal grid, a stepped diamond in each cell, yellow and pink in turn */
  lattice(T, P, x, y) {
    const a = T.W / 4, b = T.H / 4, u = x / a + y / b, v = x / a - y / b;
    const fu = u - Math.floor(u), fv = v - Math.floor(v), w = .07;
    if (fu < w || fu > 1 - w || fv < w || fv > 1 - w) return 'a';
    const cu = Math.floor(u) + .5, cv = Math.floor(v) + .5, cx = (cu + cv) / 2 * a, cy = (cu - cv) / 2 * b;
    const k = ((Math.floor(u) + Math.floor(v)) % 2 + 2) % 2;
    const g = figure(T, DIAMOND5, x, y, cx, cy, .07, 1);
    if (g) return g === 'a' ? (k ? 'b' : 'c') : g === 'b' ? 'd' : 'a';
    return 'ground';
  },
  /* the stepped chevron stripes (the blue and white wall beside the Palopo bird) */
  stripes(T, P, x, y) {
    const b = T.H / (6 * Math.max(1, Math.round(T.H / .66))), s = T.W / (2 * Math.round(T.W / .2)), du = Math.floor(Math.abs(T.dx(x, T.W / 2)) / s) * s, v = du + y;
    return ['a', 'ground', 'b', 'ground', 'c', 'ground'][((Math.floor(v / b) % 6) + 6) % 6];
  },
  /* the sprite wall, laid as San Juan's: on the cobalt ground a band of heroes, two a tile facing each other, a white zigzag
     line, a row of small creatures with a stepped diamond between each, a red line at the foot. A frieze (under 1.2 m) is the
     creatures' row alone between two white lines */
  sprites(T, P, x, y) {
    const H = T.H, frieze = H < 1.2;
    const beasts = (yc, cell, pitch) => {
      const n = Math.max(2, Math.round(T.W / pitch)), i = Math.min(n - 1, Math.floor(x / T.W * n)), cx = (i + .5) * T.W / n;
      const f = figure(T, sprite(KRAND.child(T.seed, 'beast' + i), 'beast'), x, y, cx, yc, cell, 1);
      if (f) return f;
      const g = figure(T, DIAMOND5, x, y, Math.round(x / (T.W / n)) * T.W / n, yc, cell * 1.2, 1);
      if (g) return g === 'a' ? 'b' : g === 'b' ? 'a' : 'd';
      return null;
    };
    if (frieze) {
      if (Math.abs(y - .9 * H) < .025 || Math.abs(y - .1 * H) < .025) return 'd';
      return beasts(H / 2, H * .55 / 12, .6) || 'ground';
    }
    if (y / H > .42) {
      const i = Math.floor(x / T.W * 2), cx = (i + .5) * T.W / 2;
      const f = figure(T, sprite(KRAND.child(T.seed, 'hero' + i), 'hero'), x, y, cx, H * .71, H * .5 / 16, i % 2 ? -1 : 1);
      return f || 'ground';
    }
    const zp = T.W / Math.round(T.W / .6), zz = .36 * H + .12 * Math.abs(((x / zp) % 1 + 1) % 1 - .5) * 2;
    if (Math.abs(y - zz) < .035) return 'd';
    if (y / H < .3) { const b = beasts(H * .15, .04, 1.0); if (b) return b; }
    if (Math.abs(y - .03 * H) < .02) return 'e';
    return 'ground';
  },
  /* the Xanadu flourish: the eight-spoke wheel over a lotus, on saffron, a small four-petal flower at the tile's corners */
  wheel(T, P, x, y) {
    const du = T.dx(x, T.W / 2), dv = T.dy(y, T.H / 2 + .1), r = Math.hypot(du, dv), a = Math.atan2(dv, du);
    if (r < .09) return 'e';
    if (r < .14) return 'c';
    if (r > .58 && r < .66) return 'a';
    if (r > .52 && r <= .58) return 'c';
    if (r >= .66 && r < .74) { const k = Math.floor((a / (2 * Math.PI) + 1) * 16) % 2; return k ? 'd' : 'a'; }
    if (r < .52) { const sp = Math.abs(((a / (Math.PI / 4)) % 1 + 1) % 1 - .5); if (sp > .42 && r > .14) return 'c'; return 'b'; }
    /* the lotus under the wheel: five petals rising from the base */
    const lu = T.dx(x, T.W / 2), lv = y - (T.H / 2 - .95);
    for (let i = -2; i <= 2; i++) { const pa = i * .42, px = Math.sin(pa) * .32, py = Math.cos(pa) * .32, ru = lu - px, rv = lv - py;
      const cu = ru * Math.cos(pa) - rv * Math.sin(pa), cv = ru * Math.sin(pa) + rv * Math.cos(pa);
      if ((cu * cu) / (.11 * .11) + (cv * cv) / (.3 * .3) < 1) return i % 2 ? 'b' : 'a'; }
    const fu = T.dx(x, 0), fv = T.dy(y, 0), fr = Math.hypot(fu, fv), fa = Math.atan2(fv, fu);
    if (fr < .05) return 'c';
    if (fr < .22 * Math.abs(Math.cos(2 * fa))) return 'a';
    return 'ground';
  },
  /* the triangle frieze (the San Pedro bands): a white line, a row of triangles up in yellow, green and white in turn, their
     white outline, a white line */
  tri(T, P, x, y) {
    const H = T.H;
    if (Math.abs(y - .9 * H) < .025 || Math.abs(y - .1 * H) < .025) return 'c';
    const w = T.W / 5, i = Math.floor(x / w), u = x - i * w, v = y - .18 * H, h = .64 * H;
    if (inTri(u, v, w, h)) { const inner = inTri(u - w * .08, v - h * .06, w * .84, h * .86); return inner ? ['a', 'b', 'd', 'a', 'b'][((i % 5) + 5) % 5] : 'c'; }
    /* the down triangles between, half a step on */
    const j = Math.floor((x - w / 2) / w), u2 = x - w / 2 - j * w;
    if (inTri(u2, v - h, w, -h) && inTri(u2 - w * .1, v - h + h * .1, w * .8, -h * .8)) return 'e';
    return 'ground';
  },
  /* the Xanadu lotus band: gold petals on maroon between turquoise lines, a white bead row */
  lotus(T, P, x, y) {
    const H = T.H;
    if (Math.abs(y - .88 * H) < .03 || Math.abs(y - .12 * H) < .03) return 'b';
    const w = T.W / 6, i = Math.floor(x / w), u = x - (i + .5) * w, v = y - .22 * H;
    if (Math.abs(y - .2 * H) < .04 && Math.abs(((x / .08) % 1 + 1) % 1 - .5) < .25) return 'd';
    const pe = (pu, pv, a, b) => (pu * pu) / (a * a) + (pv * pv) / (b * b) < 1;
    if (pe(u, v - .26 * H, w * .2, .3 * H)) return 'c';
    if (pe(u - w * .2, v - .18 * H, w * .15, .22 * H) || pe(u + w * .2, v - .18 * H, w * .15, .22 * H)) return 'b';
    return 'a';
  },
  /* the greca: a stepped key band, white on cobalt, a pink step beneath */
  greca(T, P, x, y) {
    const H = T.H, s = H / 8, sx = T.W / (10 * Math.max(1, Math.round(T.W / (10 * s)))), cx = Math.floor(x / sx), cy = Math.floor(y / s);
    if (cy <= 0 || cy >= 7) return 'a';
    const k = ((cx % 10) + 10) % 10, r = cy - 1;
    const G = ['dddddddd..', 'd......d..', 'd.dddd.d..', 'd.d..d.d..', 'd.d.dd.d..', 'd.d....ddd'];
    const ch = (G[5 - r] || '........')[k];
    return ch === 'd' ? 'd' : 'ground';
  }
};

/* ---------------------------------------------------------------- the painter: supersampled, warped, grained */
function paint(set, px) {
  const [W, H] = set.tile, P = PAL[set.pal], fn = PAINT[set.gen];
  if (!P || !fn) throw new Error('xat_murals: no recipe ' + set.gen + ' / palette ' + set.pal);
  const seed = KRAND.child(36901, 'xat-mural:' + set.id);
  const T = Tile(W, H, seed); T.set = set; const PW = px, PH = Math.max(8, Math.round(px * H / W)), out = new Uint8Array(PW * PH * 3);
  const col = {}; for (const k in P) col[k] = hex(P[k]);
  const SS = 3, amp = .009;
  for (let j = 0; j < PH; j++) for (let i = 0; i < PW; i++) {
    let r = 0, g = 0, b = 0;
    for (let sj = 0; sj < SS; sj++) for (let si = 0; si < SS; si++) {
      const x = (i + (si + .5) / SS) / PW * W, y = (1 - (j + (sj + .5) / SS) / PH) * H;
      /* the hand's wobble: a periodic warp about 9 mm */
      const wx = x + (T.noise(x, y, 7, 1) - .5) * 2 * amp, wy = y + (T.noise(x, y, 7, 2) - .5) * 2 * amp;
      const c = col[fn(T, P, ((wx % W) + W) % W, ((wy % H) + H) % H) || 'ground'];
      r += c[0]; g += c[1]; b += c[2];
    }
    const n = SS * SS, x = (i + .5) / PW * W, y = (1 - (j + .5) / PH) * H;
    /* the paint's grain: brush streaks across, a slow mottle, a fine speckle */
    const g0 = 1 + (T.noise(x, y, 30, 3, 6) - .5) * .07 + (T.noise(x, y, 1.5, 4) - .5) * .08 + (KRAND.unit(KRAND.hash(seed, 5, i, j)) - .5) * .05;
    const o = (j * PW + i) * 3;
    out[o] = Math.max(0, Math.min(255, Math.round(r / n * g0 * 255)));
    out[o + 1] = Math.max(0, Math.min(255, Math.round(g / n * g0 * 255)));
    out[o + 2] = Math.max(0, Math.min(255, Math.round(b / n * g0 * 255)));
  }
  return { w: PW, h: PH, rgb: out };
}

/* ---------------------------------------------------------------- a PNG (RGB, 8 bit), no dependency */
const CRC = (() => { const t = new Int32Array(256); for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; t[n] = c; } return t; })();
function crc32(buf) { let c = -1; for (let i = 0; i < buf.length; i++) c = CRC[(c ^ buf[i]) & 255] ^ (c >>> 8); return (c ^ -1) >>> 0; }
function chunk(type, data) { const l = Buffer.alloc(4); l.writeUInt32BE(data.length); const td = Buffer.concat([Buffer.from(type, 'ascii'), data]); const c = Buffer.alloc(4); c.writeUInt32BE(crc32(td)); return Buffer.concat([l, td, c]); }
function png(img) {
  const raw = Buffer.alloc((img.w * 3 + 1) * img.h);
  for (let y = 0; y < img.h; y++) { raw[y * (img.w * 3 + 1)] = 0; Buffer.from(img.rgb.buffer, y * img.w * 3, img.w * 3).copy(raw, y * (img.w * 3 + 1) + 1); }
  const hd = Buffer.alloc(13); hd.writeUInt32BE(img.w, 0); hd.writeUInt32BE(img.h, 4); hd[8] = 8; hd[9] = 2; hd[10] = 0; hd[11] = 0; hd[12] = 0;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', hd), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}

/* the generated sets of the record's table */
function sets() {
  global.KRAND = KRAND;
  const X = require(path.join(__dirname, '..', 'extra', '88ob-xat-record.js'));
  return Object.values(X.MURAL).filter(m => m.gen);
}
module.exports = { PAL, PAINT, paint, png, sets };

if (require.main === module) {
  const a = process.argv.slice(2), pi = a.indexOf('--px'), px = pi >= 0 ? +a.splice(pi, 2)[1] : 1024, out = a.shift();
  if (!out) { console.error('usage: xat_murals.js OUT_DIR [id ...] [--px 1024]'); process.exit(2); }
  fs.mkdirSync(out, { recursive: true });
  for (const s of sets()) {
    if (a.length && a.indexOf(s.id) < 0) continue;
    const img = paint(s, px);
    fs.writeFileSync(path.join(out, s.id + '.png'), png(img));
    console.log(s.id + ': ' + img.w + ' x ' + img.h + ' (' + s.gen + ', ' + s.pal + ', ' + s.tile.join(' x ') + ' m)');
  }
}
