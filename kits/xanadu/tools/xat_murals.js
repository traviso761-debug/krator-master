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
  carnival:{ ground: 0xd8372c, a: 0x3ab04a, b: 0x2a4fc8, c: 0xf2c12e, d: 0x2ab8b0, e: 0xe85aa0, f: 0x2a2420 },   /* the Palopo harlequin: red, green, blue, yellow, teal, pink */
  guatape: { ground: 0xc8302a, a: 0xf2c12e, b: 0x2f9a5a, c: 0x2f5fc0, d: 0xf4f2ea, e: 0xe8483a },   /* Guatape's dado: red foot, yellow band, green roundels, blue cap */
  favela:  { ground: 0xf4f2ea, a: 0xf05aa0, b: 0xf08a2a, c: 0xf2c12e, d: 0xf4f2ea, e: 0xd8372c },   /* Santa Marta: pink, orange, yellow, red, white between */
  favelag: { ground: 0xf4f2ea, a: 0x3ab04a, b: 0x2ab8c0, c: 0xa8d040, d: 0xf4f2ea, e: 0x2f5fc0 },   /* Santa Marta's greens: green, turquoise, lime, blue */
  catarina:{ ground: 0xf4f2ea, a: 0x1f4fc0, b: 0x22b0c8, c: 0x6a3aa8, d: 0x2aa06a, e: 0x0f2a78 },   /* Santa Catarina Palopo: indigo, turquoise, purple, green on white */
  catalake:{ ground: 0xf4f2ea, a: 0x0f2a78, b: 0x1f6fd0, c: 0x6a3aa8, d: 0x22b0c8, e: 0x2aa06a },   /* its lake: deep blue to turquoise */
  raquira: { ground: 0xd8372c, a: 0x2f4fae, b: 0xf2c12e, c: 0x3aa84a, d: 0xf4f2ea, e: 0x1f3f8a },   /* Raquira: red ground, white dot triangles, blue rope */
  vista:   { ground: 0xf5ecd8, a: 0x224a9e, b: 0x1ea8b8, c: 0x2e8a52, d: 0xf0b830, e: 0xd85232, f: 0xfbf9f2 }, /* volcano-lake vista: warm sky, indigo peak, teal lake, pine green, sun gold, coral, cloud */
  botanical:{ ground: 0xf4efe2, a: 0x247a48, b: 0x4eb868, c: 0xd83a34, d: 0xf2b82e, e: 0x1e6eb8, f: 0x5c3a24 },/* botanical vine: warm limewash, deep & jade leaf, crimson & gold blossom, azure bird, stem */
  harvest: { ground: 0x263f88, a: 0x389c52, b: 0xf2c230, c: 0xe87428, d: 0xf5f0e2, e: 0xb83828 },   /* maize & sun harvest: indigo night/wash, stalk green, maize gold, marigold orange, cream, terracotta */
  reedlake:{ ground: 0x1b4d7e, a: 0x289eb0, b: 0xf6f4ec, c: 0xe86a92, d: 0x389852, e: 0xf2c234 },   /* herons & lotus: deep lake blue, teal ripple, white heron, lotus pink, reed green, stamen gold */
  greca_ochre:{ ground: 0xf4eee0, a: 0x1d3f8c, b: 0xd99426, c: 0x209eb0, d: 0xc4422a, e: 0x28221e },/* stepped-fret geometric: cream wash, indigo, saffron ochre, turquoise, terracotta, charcoal */
  fiesta:  { ground: 0x1e3378, a: 0xe64882, b: 0xf2c02e, c: 0x24b4b8, d: 0xf6f3ea, e: 0x38a852 },   /* kaleido huipil star: deep cobalt, magenta-rose, gold, turquoise, white, emerald */
  loom:    { ground: 0x1b2d68, a: 0xf0b228, b: 0xc8382c, c: 0x22a8b0, d: 0xf5efe0, e: 0x121936 },   /* Weaver geometric weave: indigo ground, saffron warp, crimson weft, turquoise brocade, cream yarn, shadow */
  kubladome:{ ground: 0xf5ebd4, a: 0xe6a828, b: 0x1c468c, c: 0x28b2c4, d: 0xeef9fc, e: 0x9e322a, f: 0x2c7c50 },/* Kubla Khan pleasure-dome & caves of ice: sunlit sky, gold dome, cavern lapis, glacier cyan, frost white, maroon, garden green */
  kublariver:{ ground: 0x1a3168, a: 0x24a8bc, b: 0xf4efe0, c: 0x2e8c52, d: 0xf0b62c, e: 0xc44832, f: 0x0e1836 },/* Kubla Khan sacred Alph & incense trees: twilight blue, Alph teal, white foam, emerald leaf, gold blossom, gorge red, sunless sea */
  harboursails:{ ground: 0xf6edd8, a: 0x1b4588, b: 0x24a4b8, c: 0xf0b22c, d: 0xc8422e, e: 0xf7f5ee, f: 0x563420 },/* Pher harbour sails & fishery: morning sky, deep lake blue, turquoise wave, saffron sail, crimson stripe, foam/fish white, hull timber */
  cacaoharvest:{ ground: 0x1c3370, a: 0x2c8e50, b: 0x52b868, c: 0xf0b228, d: 0xc83e2e, e: 0xf5efe0, f: 0x623b24 },/* Pher cacao pods & fair: indigo ground, deep & bright cacao leaf, golden pod, ripe crimson pod, blossom cream, branch bark */
  sulfurexpedition:{ ground: 0x1a2f64, a: 0xf4c424, b: 0x26a8bc, c: 0xd85428, d: 0xf6f3e8, e: 0x465068, f: 0x5c3620 },/* Thalaba sulfur kilns & Gadz-Phol expedition: mountain indigo, sulfur yellow, cataract teal, kiln ember orange, mist white, gorge slate, mule timber */
  springterraces:{ ground: 0xf5eedb, a: 0x209eb4, b: 0x2f8e4e, c: 0xebc032, d: 0xe86888, e: 0xfaf8f2, f: 0x5c3a24 },/* Thalaba Sipringz & Siteps: warm limewash, spring turquoise, terrace emerald, barley gold, apricot blossom pink, foam white, stone/bark */
  honeyhive:{ ground: 0x1b3374, a: 0xf0b224, b: 0xfad854, c: 0xc8542e, d: 0xf8f5ec, e: 0x349c52, f: 0x241a16 },    /* Hani-Dyu honeycomb & bees: royal indigo, amber comb, bright honey, terracotta skep, blossom white, leaf green, bee dark */
  mulberrysilk:{ ground: 0xf5eedb, a: 0x28864a, b: 0x8e245c, c: 0xecb428, d: 0xfaf8f2, e: 0x1e4692, f: 0x5c3822 }, /* Phloting-Her mulberry & silk: warm limewash, mulberry leaf, berry purple, spun gold silk, white cocoon, cobalt reel, bark */
  cacaodrying:{ ground: 0xf5ebd4, a: 0x6e3222, b: 0xeca824, c: 0x2a8a4c, d: 0x229eb2, e: 0xc84e30, f: 0xfaf7ef },  /* Milk-Paradais cacao drying floors: sunlit cream, roasted bean, golden pod, shade green, lake teal, court terracotta, stone */
  crescentnets:{ ground: 0x182e68, a: 0xf2be2c, b: 0x24a8bc, c: 0xf4f2ea, d: 0xd84632, e: 0x683e24, f: 0x10204a }, /* Wening-Mun crescent & nets: twilight lapis, moon/twine gold, wave teal, silver fish, coral float, frame timber, deep water */
  riverestuary:{ ground: 0xf5ecd6, a: 0x20448c, b: 0x22a2b6, c: 0xd89638, d: 0xf9f7f0, e: 0x2c864e, f: 0xb8422c }, /* Romantik-Kazam estuary & bridge: morning cream, chasm indigo, stream teal, bridge ochre, foam white, bank pine, cured fish */
  ancestralruins:{ ground: 0x1c2f66, a: 0xdca24a, b: 0x329854, c: 0x24a4b8, d: 0xf5f1e4, e: 0xd84438, f: 0x4a3628 },/* Ansestral-Bhois old town ruins: evening indigo, sandstone arch, vine emerald, shore teal, sail cream, blossom red, mortar */
  indigocloths:{ ground: 0xf6efe0, a: 0x1b3b8c, b: 0xc8342e, c: 0xf0b428, d: 0x20a4b0, e: 0x9e4e2a, f: 0x4a2e1e }, /* Dalsimar dye vats & cloths: sunwash cream, indigo cloth, madder red, saffron gold, verdigris teal, copper vat, line timber */
  shipwright:{ ground: 0xf5edd8, a: 0x1a3e84, b: 0x8b4c28, c: 0xc8823c, d: 0x22a2b4, e: 0xd23e2e, f: 0xf9f7f0 },   /* Sanles-Si boatyard: sunlit cream, deep navy, cedar hull, oak rib ochre, cove teal, pennant crimson, sail white */
  saffroncrocus:{ ground: 0x1c2d6b, a: 0x8244b8, b: 0xb074e0, c: 0xdc3024, d: 0xf2b828, e: 0x2e9450, f: 0xf6f2e6 },/* Insens-Bering saffron: indigo wash, royal violet petal, lavender inner petal, fiery crimson stigma, stamen gold, leaf emerald, stone cream */
  kilnware:{ ground: 0xf4ece0, a: 0xc4482c, b: 0x1e4490, c: 0xebaa28, d: 0x249ca8, e: 0x4a2e20, f: 0xfaf7f0 },     /* Plezhar-Dom pottery: claywash cream, terracotta vessel, cobalt glaze, ochre slip, turquoise band, kiln charcoal, smoke white */
  teagarden:{ ground: 0xf5efe0, a: 0x227844, b: 0x4eb464, c: 0x1e8ca0, d: 0xd8882c, e: 0xfaf8f2, f: 0x4e3220 },    /* Sani-Grinari tea terraces: mist cream, deep tea green, young flush green, lake teal, bronze kettle, camellia white, bark/stone */
  hotbath:{ ground: 0x19346e, a: 0x26b0c0, b: 0xf4f1e6, c: 0xf2c62c, d: 0xd85634, e: 0x76d6dc, f: 0x3b4862 },      /* Maiti-Phauntan hot baths: twilight lapis, mineral turquoise, marble cream, sulfur crystal gold, terracotta dome, steam cyan, slate */
  alphgrain:{ ground: 0xf6eed8, a: 0xe8a824, b: 0x1d468e, c: 0x24a0b2, d: 0xc4462e, e: 0x328e4e, f: 0x583822 },    /* Sekrid-Ribhar alph-head: sunlit wash, golden wheat, cobalt sky/trim, Alph river teal, mill roof red, bank green, mill timber */
  citrongarden:{ ground: 0xf4eee0, a: 0x229eb0, b: 0x288448, c: 0xf2be28, d: 0xc84432, e: 0x1e3f86, f: 0x5a3822 }, /* Gardans-Brait garden: limewash cream, rill fountain turquoise, foliage green, ripe citron gold, wall brick red, tile lapis, trunk */
  quarrystone:{ ground: 0x1e3572, a: 0xf2ece0, b: 0xd8a248, c: 0x8e98a8, d: 0xc8422e, e: 0x24a2b2, f: 0x4e321e },  /* Dansing-Rak quarry: mountain cobalt, dressed white ashlar, warm sandstone, chisel steel/slate, pulley red, shore teal, derrick timber */
  pomegranate:{ ground: 0xf5eedc, a: 0x267e46, b: 0xc82e34, c: 0xf09e28, d: 0x621824, e: 0x1e488e, f: 0x5a3822 },  /* Sidarn-Kabhar orchard: warm cream, cedar/leaf green, pomegranate crimson,hive/blossom gold, ruby aril dark, trim cobalt, bough bark */
  lotusmarsh:{ ground: 0x173b6c, a: 0x24a2b4, b: 0xdeb044, c: 0xea6690, d: 0x329652, e: 0xf7f4eb, f: 0x9c6e24 },   /* Sinyuas-Rilz lotus: marsh navy, sinuous channel teal, golden woven reed, lotus pink, pad emerald, egret/petal white, reed shadow */
  fishmarket:{ ground: 0x1a3474, a: 0xdce6ee, b: 0x26a8bc, c: 0xe85238, d: 0xf0b82c, e: 0xf8f5ec, f: 0x5c3822 },   /* Mingal-Mejar fish-market: harbour cobalt, silver trout, wave turquoise, coral fin/canopy, brass scale gold, foam white, dugout timber */
  seastack:{ ground: 0xf4ecd8, a: 0x263858, b: 0x1e5694, c: 0x26a6b8, d: 0xfaf8f2, e: 0xd85032, f: 0xe8ae2c }      /* Chaph-Phlel stack: sea-sky cream, basalt crag dark, deep water blue, cove turquoise, surf/gull white, boat hull red, beacon gold */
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
const DIAMOND5 = ['..a..', '.aba.', 'abcba', '.aba.', '..a..'];

/* ---------------------------------------------------------------- the sprite maker (the owner, 2026-12-08: pixel sprites, 
   "more cohesive creatures or heroic figures", on San Juan's cobalt ground). Original figures, built from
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

    const f = figure(T, QUETZAL, x, y, cx, cy - .02, .075, 1);
    if (f) return f === 'e' ? 'ground' : f === 'c' ? 'e' : f === 'b' ? 'b' : 'a';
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
  },
  /* the harlequin wall (the Palopo street of diamonds): tall rhombi, each split down its middle into two colours, so the
     field reads as faceted gems; no outline, the colours meet. Colour per half from the cell, periodic in the tile */
  harlequin(T, P, x, y) {
    const n = Math.max(2, Math.round(T.W / 1.2)), m = Math.max(2, Math.round(T.H / .72)), a = T.W / n, b = T.H / m;
    const u = x / a + y / b, v = x / a - y / b, iu = Math.floor(u), iv = Math.floor(v);
    const cu = iu + .5, cv = iv + .5, cx = (cu + cv) / 2 * a, side = x < cx ? 0 : 1;
    /* a cell's key up to the tile's repeat: (W, 0) moves (iu, iv) by (n, n), (0, H) by (m, -m), so s = iu + iv mod 2n, d = iu - iv mod 2m */
    const K = ['ground', 'a', 'b', 'c', 'd', 'e'], s2 = iu + iv, d2 = iu - iv;
    const h = KRAND.hash(T.seed, 'harl', ((s2 % (2 * n)) + 2 * n) % (2 * n), ((d2 % (2 * m)) + 2 * m) % (2 * m), side);
    const k = KRAND.unit(h) * 6 | 0;
    /* the two halves differ: the right one steps on round the palette */
    return K[side ? (k + 1 + (KRAND.unit(KRAND.hash(h, 1)) * 4 | 0)) % 6 : k];
  },
  /* the honeycomb (the hexes over the Palopo shopfront): bright hexes of every colour, a dark grout line between */
  hex(T, P, x, y) {
    const n = Math.max(1, Math.round(T.W / (3 * .11))), r = T.W / (3 * n), m = Math.max(1, Math.round(T.H / (Math.sqrt(3) * r))), rh = T.H / m;
    const cand = [];
    for (const off of [0, 1]) {
      const ox = off * 1.5 * r, oy = off * rh / 2, i = Math.round((x - ox) / (3 * r)), j = Math.round((y - oy) / rh);
      for (const di of [-1, 0, 1]) for (const dj of [-1, 0, 1]) {
        const cx = ox + (i + di) * 3 * r, cy = oy + (j + dj) * rh;
        cand.push([Math.hypot(x - cx, (y - cy) * (Math.sqrt(3) * r / rh)), ((i + di) % n + n) % n, ((j + dj) % m + m) % m, off]);
      }
    }
    cand.sort((p, q) => p[0] - q[0]);
    if (cand[1][0] - cand[0][0] < .012) return 'f';
    const c = cand[0];
    return ['a', 'b', 'c', 'd', 'e', 'ground'][KRAND.unit(KRAND.hash(T.seed, 'hex', c[1], c[2], c[3])) * 6 | 0];
  },
  /* the zocalo (Guatape's dado): a red foot, a yellow band of panels framed in white, a green spoked roundel in each, a blue
     cap with a white bead row */
  zocalo(T, P, x, y) {
    const H = T.H, w = T.W / Math.max(1, Math.round(T.W / .6)), i = Math.floor(x / w), u = x - (i + .5) * w;
    if (y < .14 * H) return 'ground';
    if (y > .84 * H) { const bu = (((x / .1) % 1 + 1) % 1 - .5) * .1, bv = y - .92 * H; return bu * bu + bv * bv < .018 * .018 ? 'd' : 'c'; }
    if (y < .18 * H || y > .8 * H || Math.abs(u) > w / 2 - .025) return 'd';
    const v = y - .49 * H, r = Math.hypot(u, v), R = Math.min(w, .62 * H) * .4, an = Math.atan2(v, u);
    if (r < R && r > R * .8) return 'b';
    if (r < R * .22) return 'b';
    if (r < R * .8 && Math.abs(((an / (Math.PI / 4)) % 1 + 1) % 1 - .5) > .4) return 'b';
    return 'a';
  },
  /* the rays (the Santa Marta hill): broad diagonal bands of colour with white bands between, house-sized, rising to the right */
  rays(T, P, x, y) {
    const s = x / T.W + y / T.H, f = ((s % 1) + 1) % 1;
    const B = [['a', .2], ['d', .07], ['b', .2], ['d', .07], ['c', .2], ['d', .07], ['e', .12], ['d', .07]];
    let t = 0; for (const [k, wd] of B) { t += wd; if (f < t) return k; }
    return 'd';
  },
  /* Santa Catarina Palopo's huipil band, a wall high: rows of stepped brocade diamonds side by side (concentric, colour on
     colour), a zigzag band between the rows, a thin line under each */
  rombos(T, P, x, y) {
    const H = T.H, rows = Math.max(1, Math.round(H / 1.2)), rh = H / rows, rj = Math.floor(y / rh), ry = y - rj * rh;
    if (ry < .2 * rh) {   /* the zigzag band */
      const zp = T.W / Math.max(1, Math.round(T.W / .3)), f = ((x / zp) % 1 + 1) % 1, zz = .04 * rh + .12 * rh * Math.abs(f - .5) * 2;
      if (Math.abs(ry - zz) < .025) return 'b';
      if (Math.abs(ry - zz - .05) < .012) return 'c';
      return 'ground';
    }
    if (Math.abs(ry - .22 * rh) < .012) return 'a';
    const n = Math.max(1, Math.round(T.W / .8)), w = T.W / n, i = Math.floor(x / w), u = Math.abs(x - (i + .5) * w), v = Math.abs(ry - .61 * rh);
    const s = .045, d = (Math.floor(u / s) + Math.floor(v / s)) * s, R = Math.min(w / 2, .38 * rh);
    if (d > R) return 'ground';
    const ring = Math.floor(d / (s * 1.5));
    const K = (i + rj) % 2 ? ['e', 'ground', 'a', 'b', 'ground', 'c'] : ['c', 'ground', 'b', 'a', 'ground', 'd'];
    return K[ring % 6];
  },
  /* Santa Catarina's lake: stacked zigzag bands, the waves, deep blue to turquoise and back, a white line in each trough */
  waves(T, P, x, y) {
    const zp = T.W / Math.max(1, Math.round(T.W / .9)), f = ((x / zp) % 1 + 1) % 1, off = .18 * Math.abs(f - .5) * 2;
    const bh = T.H / Math.max(1, Math.round(T.H / .22)), k = Math.floor((y + off) / bh), fy = (y + off) / bh - k;
    if (fy < .12) return 'ground';
    return ['a', 'b', 'd', 'b', 'a', 'c'][((k % 6) + 6) % 6];
  },
  /* the huipil's eight-point star flower in a grid, alternate cells in two colourways, a stepped diamond at each crossing */
  stars(T, P, x, y) {
    const n = Math.max(1, Math.round(T.W / .7)), m = Math.max(1, Math.round(T.H / .7)), w = T.W / n, h = T.H / m;
    const i = Math.floor(x / w), j = Math.floor(y / h), u = x - (i + .5) * w, v = y - (j + .5) * h, r = Math.hypot(u, v), a = Math.atan2(v, u);
    const alt = (i + j) % 2, s = .035;
    const cu = T.dx(x, 0), cv = T.dy(y, 0), ga = Math.round(x / w) * w, gb = Math.round(y / h) * h, gd = Math.floor(Math.abs(x - ga) / s) + Math.floor(Math.abs(y - gb) / s);
    if (gd < 3) return gd < 1 ? 'e' : 'd';
    const R = .26 * Math.min(w, h) / .7 * 1.0, petal = R * (.55 + .45 * Math.abs(Math.cos(4 * a)));
    if (r < R * .16) return alt ? 'e' : 'c';
    if (r < petal * .62 && Math.abs(Math.cos(4 * a)) > .5) return alt ? 'b' : 'a';
    if (r < petal) return alt ? 'a' : 'c';
    if (r < petal + .02) return 'b';
    return 'ground';
  },
  /* the beads (Raquira's walls): rows of hanging triangles of white dots on a red ground, a blue rope line above each row */
  beads(T, P, x, y) {
    const H = T.H, rows = 2, rh = H / rows, rj = Math.floor(y / rh), ry = y - rj * rh;
    if (Math.abs(ry - .9 * rh) < .02) return 'a';
    const w = T.W / Math.max(1, Math.round(T.W / .55)), i = Math.floor(x / w), u = x - (i + .5) * w, v = .82 * rh - ry;
    const p = .045, row = Math.round(v / p);
    if (row < 0 || row > 7) return 'ground';
    const half = (7 - row) / 2, col = Math.round(u / p + half) - half;
    if (Math.abs(col) > half + .01) return 'ground';
    const du = u - col * p, dv = v - row * p;
    return du * du + dv * dv < (.014) * (.014) ? (row % 3 === 2 ? 'b' : 'd') : 'ground';
  },
  /* Naturalistic 1 — twin volcanic peaks over shimmering Lake Atitlan/Erehwon waters, radiant sun halo, clouds, and shoreline reeds */
  volcanolake(T, P, x, y) {
    const W = T.W, H = T.H, u = x / W, v = y / H;
    /* foreground shoreline reeds rising from the bottom border */
    const nReed = 16, rx = u * nReed, ri = Math.floor(rx), rf = rx - ri - .5;
    const sway = Math.sin(v * 9 + ri * 1.7) * .12, rh = .16 + ((ri * 7) % 5) * .022;
    if (v < rh && Math.abs(rf - sway * (v / rh)) < .055 * (1 - v / (rh * 1.35))) return ri % 3 === 0 ? 'd' : 'c';
    if (v < rh + .035 && v >= rh - .02 && ri % 2 === 0 && Math.abs(rf - sway) < .085) return 'e';
    /* shimmering lake bands (lower 34% of tile) */
    if (v < .34) {
      const wave = Math.sin(u * Math.PI * 8 + Math.floor(v * 22) * 1.3) * .009;
      const band = Math.floor((v + wave) * 24);
      if (Math.abs(T.dx(x, W * .62)) < .32 * (1 - v / .38) && band % 2 === 0) return 'd'; /* golden sun reflection */
      return band % 3 === 0 ? 'a' : band % 3 === 1 ? 'b' : 'f';
    }
    /* twin volcano cones + distant ridge (periodic in u) */
    const cone = (cu, baseW, pkH) => {
      const du = Math.abs(T.dx(u * W, cu * W)) / W;
      return .34 + Math.max(0, pkH * (1 - Math.pow(du / baseW, .88)));
    };
    const h1 = cone(.28, .34, .46), h2 = cone(.74, .30, .38), ridge = .34 + .09 * (.5 + .5 * Math.sin(u * Math.PI * 4 + .6));
    const mTop = Math.max(h1, h2, ridge);
    if (v < mTop) {
      const jag = Math.sin(u * Math.PI * 24) * .018;
      if ((h1 >= h2 && v > .66 + jag) || (h2 > h1 && v > .60 + jag)) return 'f'; /* jagged summit snow/cloud cap */
      const slopeShade = T.dx(u * W, (h1 >= h2 ? .28 : .74) * W) > 0;
      const foothill = .42 + .035 * Math.sin(u * Math.PI * 12);
      if (v < foothill) return slopeShade ? 'c' : 'b';
      return slopeShade ? 'a' : 'c';
    }
    /* golden sun disc + scalloped rays in upper sky */
    const sx = T.dx(x, W * .62), sy = y - H * .79, sr = Math.hypot(sx, sy), sa = Math.atan2(sy, sx);
    if (sr < .22) return 'e';
    if (sr < .31) return 'd';
    if (sr < .48 && Math.cos(sa * 12) > .35) return 'd';
    /* stylized layered folk-art clouds */
    for (const [cx, cy, cw] of [[.16, .82, .36], [.88, .86, .28]]) {
      const cu = T.dx(x, cx * W), cv = y - cy * H;
      if (cv > -.06 && cv < .14 && (cu * cu) / (cw * cw) + (cv * cv) / (.13 * .13) < 1) return 'f';
      if (cv > .02 && cv < .18 && ((cu - .12) * (cu - .12)) / (.18 * .18) + ((cv - .05) * (cv - .05)) / (.11 * .11) < 1) return 'f';
    }
    return 'ground';
  },
  /* Naturalistic 2 — climbing highland botanical vines, stem-attached veined leaves, crimson/gold blossoms, and perched birds */
  floravine(T, P, x, y) {
    const W = T.W, H = T.H, cols = 2, cw = W / cols, ci = Math.floor(x / cw), lx = x - (ci + .5) * cw;
    const stemAt = yy => Math.sin((yy / H) * Math.PI * 2 + (ci % 2) * Math.PI) * (cw * .22);
    const nNodes = 4, nh = H / nNodes, ni0 = Math.floor(y / nh);
    /* 1. Foreground: perched songbird/quetzal or 6-petal hibiscus blossom at branch tip */
    for (const dni of [-1, 0, 1]) {
      const ni = ((ni0 + dni) % nNodes + nNodes) % nNodes, yNode = (ni + .5) * nh, ny = T.dy(y, yNode);
      const side = ((ni + ci) % 2) ? 1 : -1, sxN = stemAt(yNode), bx = sxN + side * cw * .22, by = .04 * nh;
      if ((ni + ci) % 2 === 0) {
        const du = lx - bx, dv = ny - by, r = Math.hypot(du, dv), a = Math.atan2(dv, du);
        if (r < .065) return 'd';
        if (r < .095) return 'f';
        const pet = .22 * (.58 + .42 * Math.cos(6 * a));
        if (r < pet) return r > pet - .028 ? 'd' : 'c';
      } else {
        const f = figure(T, QUETZAL, x, y, (ci + .5) * cw + bx, yNode + by + .10, .042, side);
        if (f) return f === 'e' ? 'ground' : f === 'a' ? 'e' : f === 'b' ? 'c' : 'd';
      }
    }
    /* 2. Botanical leaves attached directly by their petiole base onto the main vine stem (periodic across node boundaries) */
    for (const dni of [-1, 0, 1]) {
      const ni = ((ni0 + dni) % nNodes + nNodes) % nNodes, yNode = (ni + .5) * nh, ny = T.dy(y, yNode);
      const side = ((ni + ci) % 2) ? 1 : -1;
      for (const [lyOff, ls] of [[-.26 * nh, -side], [.24 * nh, side]]) {
        const yBase = yNode + lyOff, sxL = stemAt(yBase);
        const dx = (lx - sxL) * ls, dy = ny - lyOff;
        const ca = .819, sa = .574;
        const ru = dx * ca + dy * sa, rv = -dx * sa + dy * ca;
        if (ru >= -.02 && ru <= .075 && Math.abs(rv) < .018) return 'f';
        const Llen = .39;
        if (ru >= .045 && ru <= Llen) {
          const tL = (ru - .045) / (Llen - .045);
          const halfW = .125 * Math.pow(Math.sin(tL * Math.PI), .78) * (1 - .22 * tL);
          if (Math.abs(rv) < halfW) {
            if (Math.abs(rv) < .012 && tL < .88) return ls > 0 ? 'b' : 'a';
            const vein = Math.abs((((ru - Math.abs(rv) * .85) * 14) % 1 + 1) % 1 - .5);
            if (vein < .085 && Math.abs(rv) < halfW * .78) return 'b';
            return ls > 0 ? 'a' : 'b';
          }
        }
      }
    }
    /* 3. Main climbing vine stem & curving lateral twig out to blossom/bird */
    if (Math.abs(lx - stemAt(y)) < .036) return 'f';
    for (const dni of [-1, 0, 1]) {
      const ni = ((ni0 + dni) % nNodes + nNodes) % nNodes, yNode = (ni + .5) * nh, ny = T.dy(y, yNode);
      const side = ((ni + ci) % 2) ? 1 : -1, sxN = stemAt(yNode), bx = sxN + side * cw * .22, by = .04 * nh;
      const tBr = (lx - sxN) / (bx - sxN || 1e-6);
      if (tBr > 0 && tBr < 1) {
        const brY = Math.sin(tBr * Math.PI) * .09 * nh + by * tBr;
        if (Math.abs(ny - brY) < .024) return 'f';
      }
    }
    /* 4. Scattered small 4-petal blossoms in the open field between vines */
    for (const [fx, fy] of [[.50, .24], [.50, .74], [.0, .49]]) {
      const du = T.dx(x, fx * W), dv = T.dy(y, fy * H), r = Math.hypot(du, dv), a = Math.atan2(dv, du);
      if (r < .048) return 'c';
      if (r < .16 * (.55 + .45 * Math.abs(Math.cos(2 * a)))) return 'd';
    }
    return 'ground';
  },
  /* Naturalistic 3 — Xanadu highland grain harvest mural: nodding golden vale-rice sheaves & amaranth plumes flanking a sun medallion */
  grainsun(T, P, x, y) {
    const W = T.W, H = T.H, u = x / W, v = y / H;
    /* stepped terracotta & gold terrace border at foot and top */
    if (v < .08 || v > .93) return (Math.floor(u * 16) + Math.floor(v * 24)) % 2 ? 'e' : 'b';
    if (Math.abs(v - .095) < .012 || Math.abs(v - .915) < .012) return 'd';
    /* central radiant sun medallion */
    const sx = T.dx(x, W * .5), sy = y - H * .55, sr = Math.hypot(sx, sy), sa = Math.atan2(sy, sx);
    if (sr < .24) {
      if (sr > .175 && sr < .205) return 'e';
      if (sr < .085) return 'c';
      return 'b';
    }
    if (sr < .34) return Math.floor(((sa / (Math.PI * 2) + 1) * 16)) % 2 ? 'c' : 'd';
    if (sr < .52 && Math.cos(sa * 16) > .38) return 'b';
    /* paired bundles of golden vale-rice grain ears (left & right of the sun, nodding inward toward the sun) */
    for (const [mx, dir] of [[.17 * W, 1], [.83 * W, -1]]) {
      for (const [xOff, hTop, lean] of [[-.055, .80, .22], [.0, .85, .30], [.055, .76, .38]]) {
        const bx = mx + xOff * dir, dx = (T.dx(x, bx)) * dir;
        /* slender curving culm (grain stem) from v=0.10 up to panicle base v0 */
        const v0 = hTop - .24;
        if (v >= .10 && v <= v0) {
          const tS = (v - .10) / (v0 - .10), stemCurve = lean * .32 * tS * tS;
          if (Math.abs(dx - stemCurve) < .017) return 'a';
        }
        /* arching bearded grain ear (chevron rows of golden spikelets along curved rachis from v0 to hTop) */
        if (v >= v0 - .02 && v <= hTop + .05) {
          const tE = Math.max(0, Math.min(1.12, (v - v0) / (hTop - v0)));
          const rCurve = lean * (.32 + .78 * Math.pow(tE, 1.35));
          const dr = dx - rCurve;
          if (tE <= 1.0 && Math.abs(dr) < .013) return 'b'; /* golden rachis */
          /* 7 paired chevron grain kernels + fine golden awns along the ear */
          for (let k = 0; k < 7; k++) {
            const tk = (k + .5) / 7.2, yk = (v0 + tk * (hTop - v0)) * H;
            const xk = lean * (.32 + .78 * Math.pow(tk, 1.35));
            const tanX = lean * .78 * 1.35 * Math.pow(Math.max(.05, tk), .35), tanY = (hTop - v0) * H;
            const tl = Math.hypot(tanX, tanY), tx = tanX / tl, ty = tanY / tl;
            for (const gs of [-1, 1]) {
              const ang = Math.atan2(ty, tx) + gs * .52;
              const ku = (dx - xk) * Math.cos(ang) + (y - yk) * Math.sin(ang);
              const kv = -(dx - xk) * Math.sin(ang) + (y - yk) * Math.cos(ang);
              const sc = 1 - .35 * tk;
              /* plump grain kernel */
              if (ku >= .01 && ku <= .115 * sc) {
                const kw = .028 * sc * Math.sin(((ku - .01) / (.105 * sc)) * Math.PI);
                if (Math.abs(kv) < kw) return k % 2 ? 'b' : 'c';
              }
              /* delicate golden beard/awn extending past kernel tip */
              if (ku > .10 * sc && ku <= .19 * sc && Math.abs(kv) < .007) return 'd';
            }
          }
        }
      }
      /* sweeping grass-blade leaves attached directly onto the main culm at lower nodes */
      const dx0 = T.dx(x, mx) * dir;
      for (const [tv, sd] of [[.22, -1], [.32, 1], [.42, -1]]) {
        const stemAtN = leanNode => .30 * .32 * Math.pow((tv - .10) / .51, 2);
        const lx = (dx0 - stemAtN(tv)) * sd, ly = y - tv * H;
        if (lx >= -.01 && lx < .38) {
          const tB = Math.max(0, lx / .38), arc = .14 * Math.sin(tB * Math.PI * .85) - .04 * tB * tB;
          if (Math.abs(ly - arc) < .030 * (1 - tB * .85)) return 'a';
        }
      }
    }
    /* four small 4-point stars/diamonds in the indigo sky */
    for (const [px, py] of [[.36, .24], [.64, .24], [.36, .82], [.64, .82]]) {
      const du = Math.abs(T.dx(x, px * W)), dv = Math.abs(y - py * H);
      if (du + dv < .075 && (du < .020 || dv < .020)) return 'd';
    }
    return 'ground';
  },
  /* Naturalistic 4 — Lake herons/egrets wading among blooming pink water-lotuses, lily pads, and reeds */
  herons(T, P, x, y) {
    const W = T.W, H = T.H, u = x / W, v = y / H;
    /* 1. Two graceful wading white herons per tile (drawn in foreground first so pads/ripples never clip them) */
    for (const [hx, hy, fl] of [[.30, .46, 1], [.78, .48, -1]]) {
      const du = T.dx(x, hx * W) * fl, dv = y - hy * H;
      if (du >= .20 && du <= .35 && Math.abs(dv - .355 + (du - .20) * .12) < .022 * (1 - (du - .20) / .17)) return 'e';
      if (Math.hypot(du - .16, dv - .36) < .054) return Math.hypot(du - .176, dv - .368) < .015 ? 'ground' : 'b';
      const ny = dv - .04;
      if (ny >= 0 && ny <= .32) {
        const nx = .13 + Math.sin((ny / .32) * Math.PI * 1.25) * .065;
        if (Math.abs(du - nx) < .031 * (1 - ny / .54)) return 'b';
      }
      const bu = du * .92 + dv * .25, bv = -du * .25 + dv * .92;
      if ((bu * bu) / (.23 * .23) + (bv * bv) / (.108 * .108) < 1) return bv < -.032 && bu < .05 ? 'a' : 'b';
      if (dv > -.32 && dv < .02 && (Math.abs(du + .03) < .016 || Math.abs(du - .04 - dv * .12) < .016)) return 'e';
    }
    /* 2. Blooming multi-petal pink & gold water-lotuses */
    for (const [lx, ly] of [[.53, .26], [.14, .28], [.54, .72]]) {
      const du = T.dx(x, lx * W), dv = y - ly * H;
      if (dv > -.03 && dv < .24) {
        for (let k = -2; k <= 2; k++) {
          const ang = k * .38, px = Math.sin(ang) * .09, py = Math.cos(ang) * .08;
          const ru = (du - px) * Math.cos(ang) - (dv - py) * Math.sin(ang);
          const rv = (du - px) * Math.sin(ang) + (dv - py) * Math.cos(ang);
          if ((ru * ru) / (.048 * .048) + (rv * rv) / (.12 * .12) < 1) return Math.abs(k) === 0 ? 'e' : k % 2 ? 'b' : 'c';
        }
      }
    }
    /* 3. Floating notched lily pads (positioned clear of the two herons) */
    for (const [px, py, pr] of [[.14, .20, .22], [.53, .18, .25], [.88, .22, .20], [.54, .64, .21], [.14, .74, .19]]) {
      const du = T.dx(x, px * W), dv = T.dy(y, py * H) * 1.7, r = Math.hypot(du, dv), a = Math.atan2(dv, du);
      if (r < pr && !(a > -.35 && a < .35 && r > pr * .25)) return r > pr - .025 ? 'e' : 'd';
    }
    /* 4. Vertical swaying reed clusters */
    for (const rx0 of [.03, .065, .96]) {
      const du = T.dx(x, rx0 * W), sw = Math.sin(v * 7 + rx0 * 20) * .028;
      if (v < .82 && Math.abs(du - sw) < .018) return 'd';
    }
    /* 5. Thin wavy water-ripple lines */
    const wf = ((v * 11 + Math.sin(u * Math.PI * 6) * .16) % 1 + 1) % 1;
    if (wf < .075 && Math.sin(u * Math.PI * 4 + v * 19) > -.2) return 'a';
    return 'ground';
  },
  /* Geometric 5 — Mesoamerican/Andean interlocking stepped-fret (xicalcoliuhqui) spirals & terraced diamond bands */
  fretwork(T, P, x, y) {
    const W = T.W, H = T.H, rows = 2, rh = H / rows, rj = Math.floor(y / rh), ry = y - rj * rh;
    /* top and bottom terraced border bands */
    if (ry < .11 * rh || ry > .89 * rh) return 'a';
    if (ry < .16 * rh || ry > .84 * rh) return 'b';
    /* central stepped-fret spiral grid (12x8 sub-cells per panel) */
    const cols = 3, cw = W / cols, ci = Math.floor(x / cw), rx = (ci + rj) % 2 ? (cw - (x - ci * cw)) : (x - ci * cw);
    const gx = Math.floor((rx / cw) * 12), gy = Math.floor(((ry - .16 * rh) / (.68 * rh)) * 8);
    const F = [
      'aaaaaaaaaaaa',
      'a..........a',
      'a.cccccccc.a',
      'a.c......c.a',
      'a.c.dddd.c.a',
      'a.c.d..c.c.a',
      'a.c.dddd.c.a',
      'a..........a'
    ];
    if (gy >= 0 && gy < 8 && gx >= 0 && gx < 12) {
      const ch = F[gy][gx];
      if (ch !== '.') return ch;
    }
    return 'ground';
  },
  /* Geometric 6 — Kaleidoscopic woven huipil octagonal star-mandalas framed by jagged mountain-chevron borders */
  kaleido(T, P, x, y) {
    const W = T.W, H = T.H, n = 2, m = 2, cw = W / n, ch = H / m;
    const i = Math.floor(x / cw), j = Math.floor(y / ch), u = x - (i + .5) * cw, v = y - (j + .5) * ch;
    const au = Math.abs(u), av = Math.abs(v), s = .045;
    /* stepped diamond frame along cell borders */
    const bd = Math.min(cw / 2 - au, ch / 2 - av);
    if (bd < .09) return Math.floor((au + av) / .09) % 2 ? 'b' : 'd';
    /* concentric 8-point woven mandala */
    const dOct = Math.max(au, av, (au + av) * .7071), dMan = au + av;
    const alt = (i + j) % 2;
    if (dOct < .12) return 'd';
    if (dOct < .22) return alt ? 'a' : 'b';
    if (dMan < .42 && (au < .11 || av < .11 || Math.abs(au - av) < .085)) return 'd';
    if (dOct < .44) return alt ? 'c' : 'a';
    if (dOct < .52) return 'b';
    if (dMan < .76) {
      const ring = Math.floor(dOct / s) % 3;
      return ring === 0 ? 'e' : ring === 1 ? 'a' : 'c';
    }
    return 'ground';
  },
  /* Town motif (Weaver / Thrais-Wibh) — Interlocking over-and-under geometric warp-and-weft diamond-twill weave */
  weave(T, P, x, y) {
    const W = T.W, H = T.H, nx = 3, ny = 3;
    const u = nx * x / W + ny * y / H, v = nx * x / W - ny * y / H;
    const iu = Math.floor(u), iv = Math.floor(v);
    const fu = u - iu - .5, fv = v - iv - .5;
    const au = Math.abs(fu), av = Math.abs(fv);
    const rw = .22, sh = .26;
    const inU = au < rw, shU = au < sh;
    const inV = av < rw, shV = av < sh;
    const uCol = ((iu % 2) + 2) % 2 === 0 ? 'a' : 'c';
    const vCol = ((iv % 2) + 2) % 2 === 0 ? 'b' : 'd';
    const thread = (f, col) => {
      const af = Math.abs(f);
      if (af < .032) return col === 'd' ? 'b' : 'd';
      if (af > .155 && af < .185) return 'd';
      return col;
    };
    const uOver = (((iu + iv) % 2) + 2) % 2 === 0;
    if (inU && inV) return uOver ? thread(fu, uCol) : thread(fv, vCol);
    if (uOver) {
      if (inU) return thread(fu, uCol);
      if (shU && inV) return 'e';
      if (inV) return thread(fv, vCol);
    } else {
      if (inV) return thread(fv, vCol);
      if (shV && inU) return 'e';
      if (inU) return thread(fu, uCol);
    }
    if (shU || shV) return 'e';
    /* stepped brocade shuttle eye in the diamond window between woven ribbons */
    const dm = Math.max(au, av), ds = au + av;
    if (dm < .09) return uOver ? 'd' : 'a';
    if (ds < .20) return uOver ? 'b' : 'c';
    if (dm < .17 && (Math.abs(fu) < .045 || Math.abs(fv) < .045)) return 'd';
    return 'ground';
  },
  /* Kubla Khan 1 — "A sunny pleasure-dome with caves of ice!" */
  pleasuredome(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H, cx = W * .5, dx = T.dx(x, cx);
    /* base subterranean Alph ripples */
    if (yn < .08) {
      const wv = .04 + .014 * Math.sin(x * Math.PI * 6 / W);
      if (Math.abs(yn - wv) < .012) return 'd';
      return yn < wv ? 'b' : 'c';
    }
    /* lower register (0.08..0.42): three vaulted Caves of Ice with hanging frost stalactites and rising crystal spires */
    if (yn < .42) {
      const bw = W / 3, bi = Math.floor(x / bw), bu = x - (bi + .5) * bw, abu = Math.abs(bu);
      const archY = .12 + .25 * Math.sqrt(Math.max(0, 1 - Math.pow(abu / (bw * .44), 2)));
      if (yn > archY + .032) return yn > .395 ? 'e' : 'b';
      if (yn > archY) return 'c';
      /* hanging ice stalactites from the cave vault */
      const ns = 5, sw = (bw * .80) / ns, si = Math.round(bu / sw);
      if (Math.abs(si) <= 2) {
        const su = Math.abs(bu - si * sw), sLen = (.15 - .025 * Math.abs(si)) * H;
        const topY = archY * H;
        if (y <= topY && y >= topY - sLen) {
          const frac = (topY - y) / sLen;
          if (su < .075 * (1 - frac)) return su < .038 * (1 - frac) ? 'd' : 'c';
        }
      }
      /* rising crystal ice-spires from the cavern floor */
      for (const sp of [-.24, 0, .24]) {
        const pu = Math.abs(bu - sp * bw), pH = (sp === 0 ? .13 : .09) * H, base = .08 * H;
        if (y >= base && y <= base + pH) {
          const frac = (y - base) / pH;
          if (pu < .085 * (1 - frac)) return pu < .042 * (1 - frac) ? 'd' : 'c';
        }
      }
      return 'b';
    }
    /* imperial terrace plinth & golden balustrade between dome and ice caves */
    if (yn < .47) {
      if (yn < .432 || yn > .458) return 'e';
      return Math.floor(x / (W / 24)) % 2 === 0 ? 'a' : 'e';
    }
    /* upper register (0.47..1.0): sunny pleasure-dome, flanking chhatri pavilions, garden trees, and sun rays */
    const adx = Math.abs(dx);
    /* finials & main scalloped onion/lotus pleasure-dome */
    if (yn >= .88 && yn < .95 && adx < .035 * (1 - (yn - .88) / .07) + .012) return 'a';
    if (Math.hypot(dx, y - .88 * H) < .055) return 'e';
    if (yn >= .64 && yn <= .88) {
      const t = (yn - .64) / .24;
      const domeW = (.23 * Math.sin(Math.PI * Math.pow(t, .72)) + .16 * (1 - t)) * W * .5;
      if (adx < domeW) {
        if (adx > domeW - .035) return 'e';
        const rib = Math.abs((dx / Math.max(.08, domeW)) * 4 - Math.round((dx / Math.max(.08, domeW)) * 4));
        if (rib < .11) return 'e';
        return 'a';
      }
    }
    /* colonnaded pavilion drum under the main dome */
    if (yn >= .47 && yn < .65 && adx < W * .19) {
      if (yn > .625) return 'a';
      const colU = ((dx + W * .19) / (W * .38)) * 5, cf = colU - Math.floor(colU);
      if (cf < .24 || cf > .76) return 'e';
      const archTop = .585 - .04 * Math.pow((cf - .5) * 2.5, 2);
      return yn < archTop ? 'b' : 'e';
    }
    /* two flanking chhatri cupolas & lush Xanadu garden crowns */
    for (const sx of [-1, 1]) {
      const px = cx + sx * W * .31, pdx = Math.abs(T.dx(x, px));
      if (yn >= .61 && yn <= .72) {
        const ct = (yn - .61) / .11, cw = .075 * W * Math.cos(ct * Math.PI * .5);
        if (pdx < cw) return ct > .82 ? 'e' : 'a';
      }
      if (yn >= .47 && yn < .61 && pdx < W * .062) {
        if (yn > .59) return 'e';
        return (pdx > W * .042 || pdx < W * .014) ? 'e' : 'ground';
      }
      /* emerald garden foliage mounds */
      const gx = cx + sx * W * .44, gdx = T.dx(x, gx);
      if (yn >= .47 && Math.hypot(gdx / (.09 * W), (yn - .49) / .16) < 1) {
        return Math.hypot(gdx / (.04 * W), (yn - .55) / .06) < 1 ? 'a' : 'f';
      }
    }
    /* radiant sun halo & rays behind the dome */
    const sr = Math.hypot(dx, y - .77 * H), sa = Math.atan2(y - .77 * H, dx);
    if (sr < .44 * H && sr > .24 * H && yn > .52) {
      const ray = Math.floor(((sa / (2 * Math.PI)) + 1) * 24) % 2;
      if (ray === 0 && sr < .38 * H) return 'd';
    }
    return 'ground';
  },
  /* Kubla Khan 2 — "Where Alph, the sacred river, ran / Through caverns measureless to man / Down to a sunless sea" */
  sacredalph(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    /* periodic sinuous sacred river Alph winding top-to-bottom */
    const rCx = W * .5 + W * .13 * Math.sin(2 * Math.PI * yn);
    const rDx = T.dx(x, rCx), arDx = Math.abs(rDx);
    const rHalf = W * (.095 + .025 * Math.cos(2 * Math.PI * yn));
    /* lower register (0..0.35): vaulted stone cavern mouth swallowing Alph into the dark sunless sea */
    if (yn < .35) {
      const mDx = Math.abs(T.dx(x, W * .5 + W * .04));
      const archInner = W * .29 * Math.sqrt(Math.max(0, 1 - Math.pow(yn / .31, 2)));
      const archOuter = W * .35 * Math.sqrt(Math.max(0, 1 - Math.pow(yn / .345, 2)));
      if (mDx >= archOuter) {
        if (yn > .332) return 'd';
        const strata = Math.floor(yn * 16 + Math.abs(T.dx(x, W * .5)) * 1.2) % 3;
        return strata === 0 ? 'e' : 'f';
      }
      if (mDx >= archInner) return 'e';
      /* inside the dark cavern vault: sunless sea ripples & plunging sacred river */
      for (const ry of [.055, .115, .175]) {
        const wv = ry + .012 * Math.sin(x * Math.PI * 6 / W + ry * 30);
        if (Math.abs(yn - wv) < .008) return arDx < rHalf * 1.15 ? 'b' : 'a';
      }
      if (arDx < rHalf * .88) {
        if (arDx > rHalf * .88 - .032) return 'b';
        return 'a';
      }
      return 'f';
    }
    /* garden terrace ridge above the caverns (0.35..0.39) */
    if (yn < .385 && arDx >= rHalf) return yn < .365 ? 'e' : 'c';
    /* the sacred river & surging white fountain crests */
    if (arDx < rHalf) {
      if (arDx > rHalf - .035) return 'b';
      const ripple = Math.sin(2 * Math.PI * (3 * yn - rDx * 2.0));
      if (ripple > .74 && arDx < rHalf - .065) return 'b';
      return 'a';
    }
    /* surging fountain plumes near upper bend (yn ~ 0.80..0.92) */
    for (const s of [-1, 1]) {
      const fx = rCx + s * (rHalf + .15), fy = .84 * H;
      const fu = T.dx(x, fx), fv = T.dy(y, fy);
      const arch = fv + 1.9 * Math.pow(fu - s * .07, 2);
      if (Math.abs(arch) < .038 && Math.abs(fu) < .19) return 'b';
    }
    /* blossoming incense-bearing trees rooted on the emerald banks (canopy drawn in front of trunk) */
    for (const tr of [[W * .19, .66 * H], [W * .81, .69 * H]]) {
      const tx = tr[0], ty = tr[1], tu = T.dx(x, tx), tv = y - ty;
      let inCanopy = false;
      for (const lb of [[0, .06, .34, .22], [-.20, -.04, .24, .17], [.20, -.03, .24, .17]]) {
        const lu = tu - lb[0], lv = tv - lb[1] * H;
        if ((lu * lu) / (lb[2] * lb[2]) + (lv * lv) / (lb[3] * lb[3]) < 1) inCanopy = true;
      }
      if (inCanopy) {
        for (const bl of [[0, .11], [-.18, .01], [.17, .02], [-.09, -.07], [.10, -.06]]) {
          const bu = tu - bl[0], bv = tv - bl[1] * H, br = Math.hypot(bu, bv), ba = Math.atan2(bv, bu);
          if (br < .030) return 'e';
          if (br < .080 * (.68 + .32 * Math.cos(5 * ba))) return 'd';
        }
        return 'c';
      }
      if (y >= .385 * H && tv <= 0 && Math.abs(tu - .035 * Math.sin(tv * 5)) < .048) return 'e';
    }
    /* starry diamond glints in the twilight sky */
    for (const st of [[.12, .91], [.88, .92], [.31, .90], [.72, .46]]) {
      if (Math.abs(T.dx(x, st[0] * W)) + Math.abs(T.dy(y, st[1] * H)) < .05) return 'd';
    }
    return 'ground';
  },
  /* Pher 1 — North-Shore Harbour lateen cargo launches, Gret-Ail island silhouette, & leaping lake fish */
  harboursails(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    const wvTop = .46 + .018 * Math.sin(2 * Math.PI * x / W * 3);
    /* lateen-rigged lake barges / launches in foreground (drawn over water & horizon) */
    for (const bt of [[W * .26, .43 * H, 1.0, 1], [W * .76, .47 * H, .86, -1]]) {
      const bx = bt[0], by = bt[1], sc = bt[2], dir = bt[3];
      const u = T.dx(x, bx) / sc, v = (y - by) / sc;
      /* curved wooden hull + sheer strake + white bow foam */
      if (v >= -.13 && v <= .05) {
        const halfL = .52 + .22 * ((v + .13) / .18);
        const bow = u * dir;
        if (Math.abs(u) <= halfL) {
          if (v > .012) return 'c';
          if (v > -.025 && Math.abs(u) < halfL * .82) return 'd';
          return 'f';
        }
        if (v < -.08 && bow > halfL && bow < halfL + .16 && Math.abs(v + .105) < .026) return 'e';
      }
      /* mast & pennant */
      if (v > .04 && v < .98 && Math.abs(u + .03 * dir) < .024) return 'f';
      if (v >= .91 && v <= .99) {
        const pu = (u + .03 * dir) * (-dir);
        if (pu >= 0 && pu < .22 && Math.abs(v - .95) < .04 * (1 - pu / .24)) return 'd';
      }
      /* billowing lateen triangular sail with yardarm & saffron/crimson/cream stripes */
      const su = u * dir;
      const yardV = .18 + .74 * ((su + .44) / .96);
      const footV = .11 + .05 * Math.sin((su + .44) * 3.1);
      const bellyR = .48 - .14 * Math.pow((v - .48), 2);
      if (su >= -.44 && su <= .52 && v >= footV && v <= yardV && su <= bellyR) {
        if (Math.abs(v - yardV) < .032) return 'f';
        const band = Math.floor((su + v * .85 + 2) * 5.2) % 4;
        return band === 0 ? 'd' : (band === 2 ? 'e' : 'c');
      }
    }
    /* lower register: leaping silver-cream lake fish & scalloped harbour waves */
    if (yn < wvTop) {
      for (const fs of [[W * .51, .21 * H, 1], [W * .03, .16 * H, -1]]) {
        const fu = T.dx(x, fs[0]) * fs[2], fv = y - fs[1];
        const arc = fv - (.085 - .95 * fu * fu);
        const bodyW = .088 * Math.max(0, 1 - Math.pow(fu / .26, 2));
        if (Math.abs(fu) < .25 && Math.abs(arc) < bodyW) {
          if (fu > .13 && Math.hypot(fu - .17, arc - .015) < .022) return 'a';
          if (Math.abs(fu) < .09 && Math.abs(fu * 14 - Math.round(fu * 14)) < .18 && Math.abs(arc) < bodyW * .65) return 'b';
          return 'e';
        }
        /* forked tail fin */
        if (fu <= -.22 && fu >= -.35) {
          const tu = -fu - .22, tailY = .085 - .95 * .24 * .24;
          if (Math.abs(Math.abs(fv - tailY) - tu * .55) < .032) return 'c';
        }
      }
      for (const wy of [.08, .19, .30, .40]) {
        const cy = wy + .018 * Math.sin(2 * Math.PI * (x / W * 4 + wy * 5));
        if (Math.abs(yn - cy) < .012) return 'e';
        if (yn < cy && yn > cy - .042) return 'b';
      }
      return 'a';
    }
    /* distant Gret-Ail oblong monastery island on the horizon + golden sun disc */
    const sunR = Math.hypot(T.dx(x, W * .52), y - .80 * H);
    if (sunR < .11 * H) return 'c';
    if (sunR < .155 * H && sunR > .128 * H) return 'd';
    const ix = Math.abs(T.dx(x, W * .52));
    const isleH = .46 + .13 * Math.max(0, 1 - Math.pow(ix / (W * .22), 2)) + .035 * Math.cos(ix * 11 / W);
    if (ix < W * .22 && yn >= wvTop && yn < isleH) {
      if (ix < .035 * W && yn > isleH - .03) return 'c';
      return yn > isleH - .025 ? 'b' : 'a';
    }
    /* morning clouds */
    for (const cl of [[.16, .84, .11], [.86, .82, .10]]) {
      const cu = T.dx(x, cl[0] * W), cv = y - cl[1] * H;
      if (cv > -.02 * H && (Math.hypot(cu / (cl[2] * W), cv / (.055 * H)) < 1 || Math.hypot((cu - .05 * W) / (.07 * W), (cv + .01 * H) / (.045 * H)) < 1)) return 'e';
    }
    return 'ground';
  },
  /* Pher 2 — Cacao harvest branches, ribbed golden/crimson cacao pods, blossoms & North-Shore Fair borders */
  cacaoharvest(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    /* top and bottom North-Shore Fair geometric awning borders */
    if (yn < .105 || yn > .895) {
      const by = yn < .5 ? yn / .105 : (1 - yn) / .105;
      if (by > .84) return 'c';
      const cell = (x / W) * 12, fx = Math.abs((cell % 1 + 1) % 1 - .5) * 2;
      const d = Math.abs(fx - .5) + Math.abs(by * .84 - .42);
      if (d < .20) return 'e';
      if (d < .36) return Math.floor(cell) % 2 ? 'd' : 'c';
      return 'b';
    }
    /* two periodic horizontal-sinuous cacao boughs kept well inside the fair borders */
    for (let bi = 0; bi < 2; bi++) {
      const baseY = (bi === 0 ? .425 : .745) * H, ph = bi * Math.PI;
      const bY = x0 => baseY + .046 * H * Math.sin(2 * Math.PI * x0 / W + ph);
      const bSlope = x0 => (.046 * H * 2 * Math.PI / W) * Math.cos(2 * Math.PI * x0 / W + ph);
      /* 5-petal cream cacao cauliflorous blossoms on open bough segments (drawn in front of bark) */
      for (const bx0 of (bi === 0 ? [.04, .60] : [.21, .76])) {
        const flx = bx0 * W, fly = bY(flx) + (bi === 0 ? .045 : -.042) * H;
        const fu = T.dx(x, flx), fv = y - fly, fr = Math.hypot(fu, fv), fa = Math.atan2(fv, fu);
        if (fr < .017 * W) return 'd';
        if (fr < .048 * W * (.64 + .36 * Math.cos(5 * fa))) return 'e';
      }
      /* hanging ribbed cacao pods suspended by short woody stems right below branch nodes */
      const podXs = bi === 0 ? [.16, .48, .82] : [.33, .66, .97];
      for (let pi = 0; pi < podXs.length; pi++) {
        const px = (podXs[pi] * W) % W, anchorY = bY(px);
        const podCy = anchorY - .142 * H;
        const u = T.dx(x, px), v = y - podCy;
        /* pointed oval cacao pod silhouette + longitudinal ribs */
        const pr = .098 * H, pw = .060 * W * (1 - .18 * (v / pr));
        const norm = Math.hypot(u / Math.max(.01, pw), v / pr) + .14 * Math.pow(Math.abs(v) / pr, 3);
        if (norm < 1.0) {
          const isRipe = (pi + bi) % 2 === 0;
          if (norm > .89) return 'f';
          const rib = Math.cos((u / Math.max(.015, pw)) * Math.PI * 3.0);
          if (rib < -.58 && norm < .83) return isRipe ? 'f' : 'd';
          if (rib > .72 && norm < .70) return 'e';
          return isRipe ? 'c' : 'd';
        }
        /* woody peduncle stem strictly connecting branch centreline down into pod crown */
        if (y <= anchorY && y >= podCy + pr * .72 && Math.abs(u) < .017 * W) return 'f';
      }
      /* paired pointed cacao leaves attached cleanly at branch nodes via short petioles */
      const leafNodes = bi === 0
        ? [[.31, 1, .46], [.31, -1, -.44], [.66, 1, .44], [.96, -1, -.46]]
        : [[.11, 1, .36], [.49, 1, .34], [.49, -1, -.44], [.84, 1, .36]];
      for (const lf of leafNodes) {
        const nx = (lf[0] * W) % W, ny = bY(nx), side = lf[1], ang = Math.atan(bSlope(nx)) + lf[2];
        const dx = T.dx(x, nx), dy = y - ny;
        const ca = Math.cos(ang), sa = Math.sin(ang);
        const lu = dx * ca + dy * sa, lv = (-dx * sa + dy * ca) * side;
        const s = (lu - .038 * W) / (.185 * W);
        if (s >= 0 && s <= 1.0) {
          const halfW = .054 * W * Math.sin(Math.PI * Math.pow(s, .78));
          if (Math.abs(lv) <= halfW) {
            if (Math.abs(lv) < .007 * W && s < .88) return 'e';
            const vein = Math.abs(((s * 5.5 - Math.abs(lv) / (.054 * W) * 1.1) % 1 + 1) % 1 - .5);
            if (vein < .08 && s > .12 && s < .86) return 'b';
            return lv >= 0 ? 'a' : 'b';
          }
        }
        /* short petiole from (0,0) on branch to leaf base */
        if (lu >= 0 && lu <= .046 * W && Math.abs(lv) < .011 * W) return 'f';
      }
      /* main woody cacao bough */
      const yd = Math.abs(y - bY(x));
      if (yd < .022 * H) return 'f';
    }
    return 'ground';
  },
  /* Thalaba 1 — Godshearth cataract gorge (Gadz-Phol), domed Calcarone sulfur kiln, golden sulfur loaves & expedition pack-mule train */
  sulfurexpedition(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    /* lower expedition stone trail border & stepped chevron curb (0..0.14) */
    if (yn < .14) {
      if (yn > .115) return 'a';
      if (yn < .03) return 'f';
      const cell = (x / W) * 16, fx = Math.abs((cell % 1 + 1) % 1 - .5) * 2;
      return (fx + (yn - .03) / .085 < 1.0) ? 'e' : 'f';
    }
    /* foreground pack-mule expedition figures marching right toward the gorge (x ~ 0.62*W & 0.85*W, sitting on yn = 0.14) */
    for (const mx0 of [.63, .85]) {
      const u = (T.dx(x, mx0 * W)) / (.16 * W), v = (yn - .14) / .24;
      if (u >= -.62 && u <= .72 && v >= 0 && v <= 1.15) {
        /* golden sulfur pannier pack & saddle cloth on mule's back */
        if (Math.hypot(u / .30, (v - .66) / .20) < 1.0) {
          return v > .62 ? 'a' : 'c';
        }
        /* mule torso */
        if (Math.hypot(u / .38, (v - .48) / .16) < 1.0) return 'f';
        /* neck, head & long upright ears facing right (+u) */
        if (u > .24 && u < .54 && v > .48 && v < .86 && Math.abs(u - (.28 + (v - .48) * .45)) < .095) return 'f';
        if (Math.hypot((u - .54) / .14, (v - .80) / .085) < 1.0) return 'f';
        if (v >= .86 && v <= 1.05 && (Math.abs(u - .46) < .032 || Math.abs(u - .53) < .032)) return 'f';
        /* tail & 4 sturdy walking legs */
        if (u < -.35 && u > -.50 && v > .28 && v < .52 && Math.abs(u + .37 + ( .52 - v) * .35) < .035) return 'f';
        for (const lx of [-.27, -.15, .14, .26]) {
          const tilt = (lx === -.15 || lx === .26) ? (v - .36) * .12 : -(v - .36) * .08;
          if (v >= 0 && v <= .38 && Math.abs(u - lx - tilt) < .042) return 'f';
        }
      }
    }
    /* foreground left: domed masonry Calcarone sulfur kiln (x ~ 0.23*W, yn = 0.14..0.52) + stacked golden sulfur loaves */
    {
      const kx = .22 * W, ku = T.dx(x, kx), aku = Math.abs(ku);
      /* pyramid of 6 cast golden sulfur ingot loaves beside the kiln (x ~ 0.41*W) */
      const loaves = [[-.05, 0], [0, 0], [.05, 0], [-.025, 1], [.025, 1], [0, 2]];
      for (const lf of loaves) {
        const lx = (.42 + lf[0]) * W, ly = (.162 + lf[1] * .042) * H;
        const lu = Math.abs(T.dx(x, lx)), lv = y - ly;
        if (lv >= 0 && lv <= .038 * H && lu <= (.022 - .004 * (lv / (.038 * H))) * W) {
          return lv > .028 * H ? 'd' : 'a';
        }
      }
      /* curling sulfur vapor & mist plume rising from kiln crown (yn = 0.50..0.88) */
      if (yn >= .49 && yn <= .88) {
        const sw = .032 * W * Math.sin((yn - .49) * 15);
        const pw = (.022 + .048 * ((yn - .49) / .39)) * W;
        const pu = Math.abs(ku - sw);
        if (pu < pw) return pu < pw * .48 ? 'd' : 'a';
      }
      /* domed circular calcarone stone chamber + glowing orange tap-arch */
      if (yn >= .14 && yn <= .50) {
        const kw = yn < .28 ? .135 * W : .135 * W * Math.sqrt(Math.max(0, 1 - Math.pow((yn - .28) / .22, 2)));
        if (aku <= kw) {
          /* glowing molten sulfur & ember tap-hole arch */
          const tapTop = .14 + .12 * Math.sqrt(Math.max(0, 1 - Math.pow(aku / (.042 * W), 2)));
          if (yn < tapTop) return aku < .024 * W && yn < tapTop - .025 ? 'a' : 'c';
          if (aku > kw - .014 * W || Math.abs((yn - .14) * 18 - Math.round((yn - .14) * 18)) < .14) return 'd';
          return 'e';
        }
      }
    }
    /* background right-center: Godshearth spillway canyon & plunging white cataract Gadz-Phol (x ~ 0.73*W, yn = 0.42..0.94, clear of mule ears & left seam) */
    {
      const gx = .73 * W, gu = T.dx(x, gx), agu = Math.abs(gu);
      /* turquoise plunge-pool basin & white spray cloud at cataract foot (yn = 0.42..0.50) */
      if (yn >= .42 && yn <= .50 && agu < .17 * W) {
        for (const sp of [-.065, 0, .065]) {
          if (Math.hypot((gu - sp * W) / (.052 * W), (yn - .475) / .036) < 1.0) return 'd';
        }
        return yn > .48 ? 'd' : 'b';
      }
      /* plunging vertical white & turquoise cataract column */
      const catW = (.046 + .016 * (1 - yn)) * W;
      if (yn >= .47 && yn <= .85 && agu < catW) {
        const streak = Math.sin(gu / catW * Math.PI * 3 + yn * 22);
        return (agu < catW * .65 && streak > -.2) ? 'd' : 'b';
      }
      /* twin stepped basalt gorge cliffs flanking the spillway notch */
      const rimH = agu < .058 * W ? .85 : (.89 - .42 * Math.max(0, (agu - .08 * W) / (.17 * W)));
      if (yn >= .42 && yn <= rimH && agu < .24 * W) {
        if (yn > rimH - .022) return 'a';
        const strata = Math.floor(yn * 15) % 3;
        return strata === 0 ? 'ground' : 'e';
      }
    }
    /* golden sun / sulfur-star medallion & mountain stars in upper sky */
    const sr = Math.hypot(T.dx(x, .47 * W), y - .82 * H);
    if (sr < .085 * H) return 'a';
    if (sr < .125 * H && sr > .102 * H) return 'c';
    return 'ground';
  },
  /* Thalaba 2 — Sipringz & Siteps: stepped stone spring baoli fountain, cascading turquoise rill, barley terraces & apricot blossoms */
  springterraces(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    /* central sinuous spring rill & stepped waterfall cascading down from the upper baoli basin */
    const rCx = W * .5 + W * .075 * Math.sin(2 * Math.PI * yn);
    const rDx = T.dx(x, rCx), arDx = Math.abs(rDx);
    /* upper register (yn = 0.68..0.94): arched stone springhead pavilion & stepped baoli basin */
    if (yn >= .68 && yn <= .95) {
      const bu = Math.abs(T.dx(x, W * .5));
      /* stepped stone baoli tank rim */
      if (yn >= .68 && yn < .75 && bu < .22 * W) {
        if (bu < .16 * W && yn > .70) return yn > .732 ? 'e' : 'a';
        return 'f';
      }
      /* arched spring pavilion canopy & gushing fountain jet */
      const domeTop = .83 + .10 * Math.sqrt(Math.max(0, 1 - Math.pow(bu / (.15 * W), 2)));
      if (yn >= .75 && yn <= domeTop && bu < .155 * W) {
        if (yn > .83) return yn > domeTop - .02 ? 'c' : 'a';
        if (bu > .12 * W || (bu > .042 * W && bu < .065 * W)) return 'f';
        /* central white-and-turquoise surging spring jet */
        if (bu < .036 * W && yn < .82) return bu < .016 * W ? 'e' : 'a';
      }
    }
    /* framing apricot blossom boughs arching cleanly from left & right edges in upper corners (yn = 0.58..0.96) */
    for (const side of [-1, 1]) {
      const rootX = side < 0 ? 0 : W;
      const u = T.dx(x, rootX) * (-side); /* distance inward from tile side edge, 0..0.34*W */
      if (u >= -.02 * W && u <= .35 * W && yn >= .56) {
        const bY = (.74 + .12 * Math.sin((u / (.34 * W)) * 1.4)) * H;
        /* 5-petal pink-and-cream apricot blossoms anchored directly on the bough & twig tips */
        for (const bl of [[.11, .035], [.22, .052], [.31, .012], [.17, -.045]]) {
          const bx = bl[0] * W, by = (.74 + .12 * Math.sin((bl[0] / .34) * 1.4) + bl[1]) * H;
          const fu = u - bx, fv = y - by, fr = Math.hypot(fu, fv), fa = Math.atan2(fv, fu);
          if (fr < .016 * W) return 'c';
          if (fr < .048 * W * (.66 + .34 * Math.cos(5 * fa))) return fr < .026 * W ? 'e' : 'd';
          /* twig stem connecting bough directly to blossom center */
          const anchorY = (.74 + .12 * Math.sin((bl[0] / .34) * 1.4)) * H;
          if (Math.abs(fu) < .010 * W && y >= Math.min(anchorY, by) && y <= Math.max(anchorY, by)) return 'f';
        }
        /* paired emerald leaves attached directly to bough nodes */
        for (const lf of [[.06, 1], [.15, -1], [.26, 1]]) {
          const lx = lf[0] * W, ly = (.74 + .12 * Math.sin((lf[0] / .34) * 1.4)) * H;
          const ang = lf[1] * .55, du = u - lx, dv = y - ly;
          const lu = du * Math.cos(ang) + dv * Math.sin(ang);
          const lv = -du * Math.sin(ang) + dv * Math.cos(ang);
          const s = lu / (.095 * W);
          if (s >= 0 && s <= 1 && Math.abs(lv) <= .028 * W * Math.sin(Math.PI * s)) return 'b';
        }
        if (Math.abs(y - bY) < .016 * H && u <= .32 * W) return 'f';
      }
    }
    /* bottom & top stone band so vertical seam never bleeds cyan */
    if (yn < .04 || yn > .965) return 'f';
    /* cascading central turquoise rill & white step-foam bars (yn = 0.04..0.70) */
    const rHalf = (.055 + .018 * (1 - yn)) * W;
    if (yn >= .04 && yn <= .70 && arDx < rHalf) {
      if (arDx > rHalf - .012 * W) return 'f';
      const stepFoam = Math.abs(((yn * 5) % 1) - .14) < .055;
      if (stepFoam || arDx < .014 * W && Math.sin(yn * 36) > .2) return 'e';
      return 'a';
    }
    /* 4 contoured Siteps terraces of alternating emerald irrigated beds & ripe golden barley ears (yn = 0.04..0.66) */
    if (yn >= .04 && yn < .66) {
      const arch = .045 * Math.cos(2 * Math.PI * (x / W));
      const ty = (yn - .04 + arch);
      const tier = Math.floor(ty / .155);
      const tf = ((ty / .155) % 1 + 1) % 1;
      if (tier >= 0 && tier < 4) {
        /* dry-stone retaining wall course at base of each terrace */
        if (tf < .15) {
          const joint = Math.abs(((x / W * 18 + tier * .5) % 1) - .5) < .06;
          return joint ? 'e' : 'f';
        }
        /* emerald irrigated terrace bed + rooted green stems topped by solid golden barley grain ears */
        if (tf < .42) return 'b';
        const sx = ((x / W * 20) % 1 + 1) % 1 - .5;
        const sh = (tf - .42) / .58;
        if (sh < .30 && Math.abs(sx) < .065) return 'b';
        if (sh >= .26 && sh < .84) {
          const earS = (sh - .26) / .58;
          const earW = .175 * Math.sin(Math.PI * Math.pow(earS, .75));
          if (Math.abs(sx) < earW) return Math.abs(sx) < .028 ? 'f' : 'c';
        }
      }
    }
    return 'ground';
  },
  /* Hani-Dyu (hive) — golden periodic honeycomb cells, arched terracotta clay skep, blossoms & banded honeybees */
  honeycombbees(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'c';
    if (yn < .065 || yn > .935) return 'a';
    /* 3 flying banded honeybees with translucent white wings in upper & side sky */
    for (const bee of [[.22, .78, 1], [.78, .80, -1], [.50, .87, 1]]) {
      const bx = bee[0] * W, by = bee[1] * H, dir = bee[2];
      const u = T.dx(x, bx) * dir, v = y - by;
      /* wings */
      if (Math.hypot((u + .012 * W) / (.038 * W), (v - .038 * H) / (.026 * H)) < 1.0) return 'd';
      if (Math.hypot((u - .018 * W) / (.030 * W), (v - .032 * H) / (.022 * H)) < 1.0) return 'd';
      /* oval striped bee body & head */
      if (Math.hypot(u / (.055 * W), v / (.030 * H)) < 1.0) {
        const stripe = Math.floor((u / (.055 * W) + 1) * 3.5) % 2;
        return stripe === 0 ? 'b' : 'f';
      }
      if (Math.hypot((u - .058 * W) / (.022 * W), (v + .004 * H) / (.020 * H)) < 1.0) return 'f';
    }
    /* rooted wildflower stems & 5-petal white blossoms flanking the central skep */
    for (const fl of [[.15, .64, -.02], [.30, .58, .02], [.70, .58, -.02], [.85, .64, .02]]) {
      const fx = fl[0] * W, fy = fl[1] * H;
      const fu = T.dx(x, fx), fv = y - fy, fr = Math.hypot(fu, fv), fa = Math.atan2(fv, fu);
      if (fr < .017 * W) return 'a';
      if (fr < .050 * W * (.66 + .34 * Math.cos(5 * fa))) return 'd';
      /* stem & attached paired leaves down to honeycomb band */
      if (y >= .36 * H && y <= fy) {
        const t = (y - .36 * H) / Math.max(1e-4, fy - .36 * H);
        const sx = fx + fl[2] * W * Math.sin(Math.PI * t);
        const su = T.dx(x, sx);
        for (const sd of [-1, 1]) {
          const ly = (.36 + (.10 + (sd > 0 ? .05 : 0))) * H;
          const du = su * sd, dv = y - ly, ang = .45;
          const lu = du * Math.cos(ang) + dv * Math.sin(ang), lv = -du * Math.sin(ang) + dv * Math.cos(ang);
          const ls = lu / (.075 * W);
          if (ls >= 0 && ls <= 1 && Math.abs(lv) <= .022 * W * Math.sin(Math.PI * ls)) return 'e';
        }
        if (Math.abs(su) < .009 * W) return 'e';
      }
    }
    /* central arched terracotta clay hive-skep dome (x = 0.5*W, yn = 0.40..0.76) */
    {
      const su = Math.abs(T.dx(x, .5 * W));
      const skepW = yn < .52 ? .13 * W : .13 * W * Math.sqrt(Math.max(0, 1 - Math.pow((yn - .52) / .24, 2)));
      if (yn >= .40 && yn <= .76 && su <= skepW) {
        if (yn < .50 && su < .032 * W * Math.sqrt(Math.max(0, 1 - Math.pow(Math.max(0, yn - .43) / .07, 2)))) return 'f';
        if (Math.abs(((yn - .40) * 18) - Math.round((yn - .40) * 18)) < .16) return 'a';
        return 'c';
      }
    }
    /* lower register (yn = 0.065..0.41): exact periodic hexagonal honeycomb lattice */
    if (yn <= .41) {
      const cols = 10, cw = W / cols, ch = cw / Math.sqrt(3) * 1.5;
      const row = Math.floor(y / ch), u0 = (x + (row % 2) * cw * .5);
      const col = Math.floor(u0 / cw);
      let best = 1e9, bi = 0, bj = 0;
      for (let dj = -1; dj <= 1; dj++) {
        const rj = row + dj, cy = (rj + .5) * ch;
        for (let di = -1; di <= 1; di++) {
          const ci = col + di, cx = ((ci + .5) * cw - (rj % 2) * cw * .5);
          const dx = Math.abs(T.dx(x, ((cx % W) + W) % W)), dy = Math.abs(y - cy);
          /* flat-topped / pointy-topped hex metric */
          const hd = Math.max(dx, dx * .5 + dy * (Math.sqrt(3) * .5));
          if (hd < best) { best = hd; bi = ((ci % cols) + cols) % cols; bj = rj; }
        }
      }
      const rad = cw * .5;
      if (best > rad * .84) return 'a';
      if (best > rad * .72) return 'c';
      const glint = ((bi * 7 + bj * 13) % 3) === 0;
      return (glint || best < rad * .36) ? 'b' : 'a';
    }
    return 'ground';
  },
  /* Phloting-Her (mulberry) — arching mulberry boughs with attached leaves, purple berries, white cocoons & silk reel wheel */
  mulberrysilk(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'e';
    if (yn < .065 || yn > .935) return 'c';
    /* lower register (yn = 0.08..0.42): golden silk skein waves & central spoked cobalt reeling wheel */
    {
      const wu = T.dx(x, .5 * W), wv = y - .25 * H, wr = Math.hypot(wu, wv), wa = Math.atan2(wv, wu);
      if (wr < .155 * H) {
        if (wr > .128 * H) return 'e';
        if (wr > .108 * H) return 'c';
        if (wr < .034 * H) return wr < .016 * H ? 'c' : 'e';
        const spoke = Math.abs(Math.sin(4 * wa)) * wr;
        if (spoke < .011 * H) return 'e';
      }
      /* taut & billowing golden silk threads feeding from left/right into the reel wheel */
      for (const sgn of [-1, 1]) {
        const sy = (.25 + sgn * .055 * Math.sin(2 * Math.PI * (x / W))) * H;
        if (Math.abs(y - sy) < .014 * H) return 'c';
        const sy2 = (.14 + .025 * Math.cos(4 * Math.PI * (x / W) + sgn)) * H;
        if (Math.abs(y - sy2) < .012 * H) return 'c';
      }
    }
    /* upper register (yn = 0.44..0.90): periodic sinuous mulberry bough, serrated leaves, ripe berries & white cocoons */
    const bY = x0 => (.69 + .065 * Math.sin(2 * Math.PI * (x0 / W))) * H;
    /* leaves, berries & cocoons anchored at 4 periodic nodes across the bough */
    for (let k = 0; k < 4; k++) {
      const nx = (k + .5) * .25 * W, ny = bY(nx), sd = k % 2 === 0 ? 1 : -1;
      /* upward & downward leaves attached directly by petiole at (nx, ny) */
      for (const ldir of [1, -1]) {
        const ang = ldir * (.65 + .15 * sd), du = T.dx(x, nx) * (ldir > 0 ? 1 : -1), dv = y - ny;
        const lu = du * Math.cos(ang) + dv * Math.sin(ang), lv = -du * Math.sin(ang) + dv * Math.cos(ang);
        if (lu >= 0 && lu <= .03 * W && Math.abs(lv) < .007 * W) return 'f';
        const s = (lu - .02 * W) / (.125 * W);
        if (s >= 0 && s <= 1) {
          const tooth = 1 + .10 * Math.sin(s * Math.PI * 7);
          const hw = .048 * W * Math.sin(Math.PI * Math.pow(s, .72)) * tooth;
          if (Math.abs(lv) <= hw) return Math.abs(lv) < .005 * W && s < .82 ? 'c' : 'a';
        }
      }
      /* hanging ripe purple-crimson mulberry cluster on short stem below node */
      const mx = nx + sd * .035 * W, my = ny - .085 * H;
      const mu = T.dx(x, mx), mv = y - my;
      if (Math.abs(mu) < .007 * W && y >= my && y <= bY(mx)) return 'f';
      for (const dr of [[0, .022], [-.014, .008], [.014, .008], [-.015, -.008], [.015, -.008], [0, -.006], [0, -.022]]) {
        if (Math.hypot(mu - dr[0] * W, mv - dr[1] * H) < .014 * W) return 'b';
      }
      /* plump white silkworm cocoon with crisp golden-bark outline suspended in clear gap */
      const cx = nx - sd * .082 * W, cy = ny - .118 * H;
      const cu = T.dx(x, cx), cv = y - cy;
      const cr = Math.hypot(cu / (.025 * W), cv / (.040 * H));
      if (Math.abs(cu) < .005 * W && y >= cy && y <= bY(cx)) return 'c';
      if (cr < 1.0) {
        if (cr > .83) return 'f';
        return Math.abs(((cv / (.036 * H)) * 3.5) - Math.round((cv / (.036 * H)) * 3.5)) < .11 ? 'c' : 'd';
      }
    }
    if (Math.abs(y - bY(x)) < .016 * H) return 'f';
    return 'ground';
  },
  /* Milk-Paradais (cocoa) — sunny stone drying floor with raked cacao beans under emerald shade boughs & golden cacao pods */
  cacaodrying(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    /* upper canopy (yn = 0.62..0.96): periodic overarching shade-tree bough, leaves & ribbed golden cacao pods */
    const bY = x0 => (.83 + .045 * Math.cos(2 * Math.PI * (x0 / W))) * H;
    for (let k = 0; k < 3; k++) {
      const px = (k + .5) * (W / 3), py = bY(px) - .11 * H;
      const pu = T.dx(x, px), pv = y - py;
      /* pod stem cleanly linking pod crown to bough */
      if (Math.abs(pu) < .009 * W && y >= py + .05 * H && y <= bY(px)) return 'a';
      /* pointed ribbed golden cacao pod */
      const ps = (pv + .075 * H) / (.15 * H);
      if (ps >= 0 && ps <= 1) {
        const pw = .044 * W * Math.sin(Math.PI * Math.pow(ps, .82));
        if (Math.abs(pu) <= pw) {
          const rib = Math.abs(Math.sin((pu / Math.max(1e-4, pw)) * Math.PI * 2.5)) < .20;
          return rib ? 'e' : 'b';
        }
      }
      /* paired shade leaves flanking each pod on the bough */
      for (const sd of [-1, 1]) {
        const lx = px + sd * .045 * W, ly = bY(lx);
        const du = T.dx(x, lx) * sd, dv = y - ly, ang = -.28;
        const lu = du * Math.cos(ang) + dv * Math.sin(ang), lv = -du * Math.sin(ang) + dv * Math.cos(ang);
        const ls = lu / (.12 * W);
        if (ls >= 0 && ls <= 1 && Math.abs(lv) <= .038 * W * Math.sin(Math.PI * ls)) {
          return Math.abs(lv) < .005 * W && ls < .85 ? 'b' : 'c';
        }
      }
    }
    if (Math.abs(y - bY(x)) < .017 * H) return 'a';
    /* middle band (yn = 0.48..0.58): sparkling turquoise Lake Erehwon horizon */
    if (yn >= .48 && yn <= .57) {
      const rip = Math.sin(2 * Math.PI * (x / W) * 4 + yn * 35);
      return (yn > .545 || rip > .68) ? 'f' : 'd';
    }
    /* lower register (yn = 0.04..0.48): paved stone drying court & raked furrows of roasted cacao beans */
    if (yn < .48) {
      if (yn > .445 || yn < .075) return 'f';
      /* wooden bean-turning rake leaning across center court */
      const ru = T.dx(x, .5 * W), rv = yn - .26;
      const ha = .38, hu = ru * Math.cos(ha) + (rv * H) * Math.sin(ha), hv = -ru * Math.sin(ha) + (rv * H) * Math.cos(ha);
      if (Math.abs(hu) < .009 * W && hv >= -.13 * H && hv <= .15 * H) return 'f';
      if (Math.abs(hv + .13 * H) < .014 * H && Math.abs(hu) < .065 * W) return 'f';
      /* raked sinusoidal rows of oval cacao beans on sunlit terracotta-cream patio */
      const fy = yn + .018 * Math.sin(2 * Math.PI * (x / W) * 3);
      const band = ((fy - .09) / .072);
      const bf = (band % 1 + 1) % 1;
      if (band >= 0 && band < 4.8 && bf < .58) {
        /* packed cacao beans inside furrow */
        const bx = ((x / W * 22 + Math.floor(band) * .37) % 1 + 1) % 1 - .5;
        const by = (bf / .58) - .5;
        if (Math.hypot(bx / .38, by / .42) < 1.0) return 'a';
        return 'b';
      }
      /* court paving joints */
      const jx = Math.abs(((x / W * 8) % 1) - .5) < .03, jy = Math.abs(((yn * 10) % 1) - .5) < .04;
      return (jx || jy) ? 'f' : 'e';
    }
    return 'ground';
  },
  /* Wening-Mun (net) — golden waning crescent moon, diamond fishing nets hung on timber drying poles & silver lake fish */
  crescentnets(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    /* upper sky: golden waning crescent moon (left-lit C-crescent!) & stars */
    {
      const mu = T.dx(x, .5 * W), mv = y - .80 * H;
      const rOuter = Math.hypot(mu, mv), rCut = Math.hypot(mu - .048 * W, mv - .012 * H);
      if (rOuter < .115 * H && rCut > .098 * H) return 'a';
      for (const st of [[.18, .83], [.32, .75], [.68, .75], [.82, .83]]) {
        const su = Math.abs(T.dx(x, st[0] * W)), sv = Math.abs(y - st[1] * H);
        if ((su < .007 * W && sv < .026 * H) || (sv < .007 * H && su < .022 * W) || Math.hypot(su, sv) < .011 * W) return 'c';
      }
    }
    /* lower register (yn = 0.04..0.28): scalloped turquoise lake waves & 2 leaping silver fish */
    if (yn <= .29) {
      for (const fs of [[.25, .15, 1], [.75, .15, -1]]) {
        const fu = T.dx(x, fs[0] * W) * fs[2], fv = y - fs[1] * H;
        /* tail fin */
        if (fu < -.048 * W && fu > -.082 * W && Math.abs(fv) < (-.036 * W - fu) * .95) return 'c';
        /* sleek fish body & eye */
        if (Math.hypot(fu / (.056 * W), fv / (.025 * H)) < 1.0) {
          if (Math.hypot(fu - .032 * W, fv - .005 * H) < .006 * W) return 'f';
          return fv > .006 * H ? 'a' : 'c';
        }
      }
      const wTop = .25 + .024 * Math.sin(2 * Math.PI * (x / W) * 4);
      if (yn <= wTop) {
        if (yn > wTop - .022) return 'c';
        const crest = Math.sin(2 * Math.PI * (x / W) * 5 + yn * 28);
        return crest > .55 ? 'c' : crest < -.45 ? 'f' : 'b';
      }
    }
    /* middle register (yn = 0.24..0.68): 2 periodic timber drying posts & catenary diamond-mesh net spans */
    for (const px of [0, .5]) {
      const pu = Math.abs(T.dx(x, px * W));
      if (yn >= .23 && yn <= .68 && pu < .018 * W) return pu > .012 * W ? 'a' : 'e';
      if (yn >= .66 && yn <= .70 && pu < .028 * W) return 'a';
    }
    /* two catenary net spans between posts x=0..0.5*W and x=0.5*W..W */
    const spanU = ((x / (.5 * W)) % 1 + 1) % 1; /* 0..1 across each half-tile span */
    const topRope = .65 - .085 * Math.sin(Math.PI * spanU);
    const botRope = .31 - .055 * Math.sin(Math.PI * spanU);
    /* coral-red net floats strung along the top headline */
    for (let fk = 1; fk <= 5; fk++) {
      const fu0 = fk / 6, fx0 = (Math.floor(x / (.5 * W)) * .5 + fu0 * .5) * W;
      const fy0 = (.65 - .085 * Math.sin(Math.PI * fu0)) * H;
      if (Math.hypot(T.dx(x, ((fx0 % W) + W) % W) / (.014 * W), (y - fy0) / (.019 * H)) < 1.0) return 'd';
    }
    if (Math.abs(yn - topRope) < .010 || Math.abs(yn - botRope) < .009) return 'a';
    if (yn < topRope && yn > botRope) {
      /* crisp diagonal diamond twine mesh */
      const mu = (x / W) * 18, mv = yn * 14;
      const d1 = Math.abs((mu + mv) - Math.round(mu + mv)), d2 = Math.abs((mu - mv) - Math.round(mu - mv));
      if (d1 < .11 || d2 < .11) return 'a';
    }
    return 'ground';
  },
  /* Romantik-Kazam (mouth) — chasm hills, mountain stream under stone arch footbridge meeting lake waves & fish racks */
  riverestuary(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    const cu = T.dx(x, .5 * W), acu = Math.abs(cu);
    /* foreground left & right banks (yn = 0.20..0.46): timber fish-drying racks with hanging red-gold cured fish */
    for (const rx of [.16, .84]) {
      const ru = T.dx(x, rx * W), aru = Math.abs(ru);
      if (yn >= .22 && yn <= .44 && Math.abs(aru - .085 * W) < .011 * W) return 'a';
      if (Math.abs(yn - .43) < .011 && aru <= .096 * W) return 'a';
      for (const fo of [-.05, 0, .05]) {
        const fu = ru - fo * W;
        if (Math.abs(fu) < .004 * W && yn >= .39 && yn <= .43) return 'a';
        if (yn >= .29 && yn <= .395 && Math.hypot(fu / (.014 * W), (yn - .345) / .048) < 1.0) return 'f';
      }
    }
    /* central stone arch footbridge (xa_bridge) spanning the estuary mouth (yn = 0.36..0.54, acu <= 0.24*W) */
    if (acu <= .24 * W) {
      const deckTop = .51 - .14 * Math.pow(acu / (.24 * W), 2);
      const archOpen = .35 + .105 * Math.sqrt(Math.max(0, 1 - Math.pow(acu / (.135 * W), 2)));
      if (yn <= deckTop && yn >= (acu < .135 * W ? archOpen : .35)) {
        if (yn > deckTop - .022) return 'f';
        const voussoir = Math.abs(((acu / W * 28) % 1) - .5) < .08 || Math.abs(((yn * 22) % 1) - .5) < .10;
        return voussoir ? 'd' : 'c';
      }
    }
    /* lower lake estuary basin (yn = 0.04..0.24) + cascading chasm stream down center */
    const streamHalf = (.055 + .11 * Math.max(0, .62 - yn)) * W;
    if (yn <= .22 || (yn <= .78 && acu < streamHalf)) {
      if (yn <= .22) {
        const wv = Math.sin(2 * Math.PI * (x / W) * 5 + yn * 34);
        return (Math.abs(yn - .21) < .014 || wv > .58) ? 'd' : wv < -.5 ? 'a' : 'b';
      }
      const foam = Math.sin((cu / Math.max(1e-4, streamHalf)) * Math.PI * 2.5 + yn * 28);
      return (acu > streamHalf - .010 * W || foam > .48) ? 'd' : 'b';
    }
    /* twin romantic chasm hills & pines framing the river gorge (yn = 0.22..0.84) */
    const hillTop = .36 + .46 * Math.sin(Math.PI * Math.min(1, Math.max(0, (acu - .05 * W) / (.45 * W))));
    if (yn >= .22 && yn <= hillTop) {
      if (yn > hillTop - .024) return 'c';
      return yn > hillTop - .15 ? 'a' : 'e';
    }
    /* golden morning sun rising over the chasm notch */
    const sr = Math.hypot(cu, y - .83 * H);
    if (sr < .08 * H) return 'c';
    if (sr < .115 * H && sr > .095 * H) return 'f';
    return 'ground';
  },
  /* Ansestral-Bhois (old-thalaba) — vine-draped roofless sandstone serai arches above tranquil lake shore & lone dugout */
  ancestralruins(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    /* lower register (yn = 0.04..0.26): lone moored fishing dugout on turquoise ripples */
    if (yn <= .26) {
      const bu = T.dx(x, .5 * W), bv = yn - .19;
      /* dugout mast & furled cream pennant */
      if (Math.abs(bu + .02 * W) < .007 * W && yn >= .19 && yn <= .32) return 'a';
      if (bu >= -.013 * W && bu <= .065 * W && yn >= .25 && yn <= .31 && Math.abs(yn - .28) < .028 * (1 - (bu + .013 * W) / (.085 * W))) return 'e';
      /* curved dugout hull */
      if (Math.abs(bu) < .135 * W && bv >= -.038 && bv <= .008) {
        const keel = -.036 * Math.cos((bu / (.135 * W)) * Math.PI * .5);
        if (bv >= keel) return bv > -.006 ? 'd' : 'a';
      }
      const wTop = .20 + .016 * Math.sin(2 * Math.PI * (x / W) * 4);
      if (yn <= wTop) {
        const r = Math.sin(2 * Math.PI * (x / W) * 5 + yn * 32);
        return (yn > wTop - .016 || r > .60) ? 'd' : 'c';
      }
    }
    /* middle/upper register (yn = 0.26..0.82): 3 roofless weathered stone arches & broken stepped gables of Old Thalaba */
    const bayW = W / 3, bi = Math.floor(x / bayW), bx = (bi + .5) * bayW;
    const u = T.dx(x, bx), au = Math.abs(u);
    /* climbing emerald vines & crimson blossoms rooted directly along the stone piers (au ~ 0.125*W) */
    for (const ps of [-1, 1]) {
      const pierX = bx + ps * (bayW * .5), pu = T.dx(x, ((pierX % W) + W) % W);
      const vineTop = (bi === 1 ? .76 : .68) * H;
      if (y >= .26 * H && y <= vineTop + .035 * H) {
        const vx = .018 * W * Math.sin(Math.min(yn, vineTop / H) * 22 + bi);
        const vu = pu - vx;
        if (Math.hypot(vu, y - vineTop) < .022 * W) return Math.hypot(vu, y - vineTop) < .008 * W ? 'a' : 'e';
        if (y <= vineTop) {
          for (const lk of [.38, .50, .62]) {
            if (lk * H > vineTop - .03 * H) continue;
            const lsd = (Math.round(lk * 10) % 2) ? 1 : -1;
            const vxAt = .018 * W * Math.sin(lk * 22 + bi);
            const du = (pu - vxAt) * lsd, dv = y - lk * H, ang = .42;
            const lu = du * Math.cos(ang) + dv * Math.sin(ang), lv = -du * Math.sin(ang) + dv * Math.cos(ang);
            const ls = lu / (.058 * W);
            if (ls >= 0 && ls <= 1 && Math.abs(lv) <= .020 * W * Math.sin(Math.PI * ls)) return 'b';
          }
          if (Math.abs(vu) < .008 * W) return 'b';
        }
      }
    }
    /* broken roofless masonry facade with open sky seen right through the arches! */
    const wallTop = (bi === 1 ? .80 : .71) - .07 * Math.floor((au / (bayW * .5)) * 3) * .35;
    const archH = .54 + (bi === 1 ? .05 : 0);
    const archR = bayW * .30;
    const inOpening = au < archR && yn < (yn < archH - .09 ? archH : (archH - .09) + .09 * Math.sqrt(Math.max(0, 1 - Math.pow(au / archR, 2))));
    if (yn >= .26 && yn <= wallTop && !inOpening) {
      /* stone blocks & mortar joints */
      const course = Math.floor(yn * 22);
      const jv = Math.abs((yn * 22) - Math.round(yn * 22)) < .11;
      const jh = Math.abs(((x / W * 15 + (course % 2) * .5) % 1) - .5) < .055;
      if (au < archR + .020 * W && yn > archH - .10 && yn < archH + .035) return 'd';
      return (jv || jh) ? 'f' : 'a';
    }
    /* evening stars twinkling through the roofless arches & upper sky */
    for (const st of [[.17, .86], [.50, .89], [.83, .85], [.50, .48]]) {
      const su = Math.abs(T.dx(x, st[0] * W)), sv = Math.abs(y - st[1] * H);
      if (Math.hypot(su, sv) < .010 * W || (su < .005 * W && sv < .020 * H) || (sv < .005 * H && su < .018 * W)) return 'd';
    }
    return 'ground';
  },
  /* Dalsimar (dyer) — steaming hammered-copper dye vats & colourful billowing festoons of dyed cloth on lines */
  indigocloths(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    /* lower register (yn = 0.04..0.34): 3 steaming copper dye vats over glowing hearths & rising dye vapour */
    {
      const vw = W / 3, vi = Math.floor(x / vw), vx = (vi + .5) * vw;
      const vu = T.dx(x, vx), avu = Math.abs(vu);
      const dyeCol = ['a', 'b', 'd'][vi % 3];
      /* rising steam wisps from vat surface (yn = 0.27..0.41) */
      if (yn >= .27 && yn <= .40) {
        const sw = .018 * W * Math.sin((yn - .27) * 28 + vi);
        if (Math.abs(vu - sw) < .016 * W * (1 - (yn - .27) / .16)) return dyeCol;
      }
      /* flared copper cauldron vat & dyed liquor meniscus (yn = 0.11..0.28) */
      if (yn >= .11 && yn <= .28) {
        const rad = (.085 + .032 * ((yn - .11) / .17)) * W;
        if (avu <= rad) {
          if (yn > .252) return avu < rad - .012 * W ? dyeCol : 'c';
          /* hearth arch at cauldron base */
          if (yn < .165 && avu < .030 * W) return avu < .016 * W ? 'c' : 'b';
          if (Math.abs(yn - .20) < .010) return 'c';
          return 'e';
        }
      }
      if (yn < .11) return yn > .09 ? 'c' : 'd';
    }
    /* upper & middle registers: timber posts + two tiers of drying lines hung with dyed cloths */
    for (const px of [0, .5]) {
      const pu = Math.abs(T.dx(x, px * W));
      if (yn >= .34 && yn <= .92 && pu < .014 * W) return 'f';
    }
    for (const tier of [[.89, .65, 0], [.60, .37, 2]]) {
      const yLine = tier[0] - .025 * Math.sin(2 * Math.PI * (x / W));
      if (Math.abs(yn - yLine) < .008) return 'f';
      /* 4 billowing dyed cloth banners hung cleanly from yLine down to tier[1] */
      const nC = 4, cw = W / nC, ci = Math.floor(x / cw), cx = (ci + .5) * cw;
      const cu = T.dx(x, cx), sway = .012 * W * Math.sin((yLine - yn) * 14 + ci);
      const acu = Math.abs(cu - sway);
      const col = ['a', 'b', 'c', 'd'][(ci + tier[2]) % 4];
      const acc = ['c', 'd', 'b', 'a'][(ci + tier[2]) % 4];
      const bot = tier[1] + .012 * Math.cos(cu / (.08 * W) * Math.PI);
      if (yn <= yLine && yn >= bot && acu <= .088 * W) {
        /* wooden cloth pegs at top line */
        if (yn > yLine - .020 && Math.abs(Math.abs(cu) - .055 * W) < .010 * W) return 'f';
        /* woven Xanadu border stripes near hem */
        if (yn < bot + .038 && yn > bot + .016) return acc;
        if (yn < bot + .062 && yn > bot + .050) return 'ground';
        return col;
      }
    }
    return 'ground';
  },
  /* Sanles-Si (boatyard) — ribbed cedar hull on slipway stocks with mast, lateen yard, crimson pennant & cove waves */
  shipwrightstocks(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    const cu = T.dx(x, .5 * W), acu = Math.abs(cu);
    /* lower register (yn = 0.04..0.24): slipway keel blocks dipping into turquoise cove waves */
    if (yn <= .23) {
      for (let k = -3; k <= 3; k++) {
        const bx = k * .09 * W;
        if (Math.abs(cu - bx) < .022 * W && yn >= .17 && yn <= .26) return 'b';
      }
      const wTop = .19 + .018 * Math.sin(2 * Math.PI * (x / W) * 5);
      if (yn <= wTop) {
        const wv = Math.sin(2 * Math.PI * (x / W) * 6 + yn * 30);
        return (yn > wTop - .018 || wv > .58) ? 'f' : wv < -.48 ? 'a' : 'd';
      }
    }
    /* upper mast, billowing white lateen sail & crimson shipwright pennant (yn = 0.46..0.90) */
    if (Math.abs(cu) < .011 * W && yn >= .44 && yn <= .89) return 'b';
    if (cu >= .011 * W && cu <= .14 * W && yn >= .83 && yn <= .89 && Math.abs(yn - .86) < .028 * (1 - (cu - .011 * W) / (.14 * W))) return 'e';
    /* lateen yard & furled/set triangular sail */
    {
      const yardY = .66 + .36 * (cu / W);
      if (cu >= -.24 * W && cu <= .26 * W && Math.abs(yn - yardY) < .012) return 'c';
      const sailBot = .50 + .03 * Math.sin(Math.PI * ((cu + .22 * W) / (.46 * W)));
      if (cu >= -.22 * W && cu <= .24 * W && yn <= yardY - .012 && yn >= sailBot) {
        if (Math.abs(yn - sailBot - .025) < .012) return 'e';
        return Math.abs(((cu / W * 16) % 1) - .5) < .06 ? 'c' : 'f';
      }
    }
    /* central ribbed cedar hull on timber shores/stocks (yn = 0.24..0.50, acu <= 0.35*W) */
    if (acu <= .36 * W && yn >= .23 && yn <= .54) {
      const sheer = .46 + .075 * Math.pow(acu / (.35 * W), 2.1);
      const keel = .25 + .15 * Math.pow(acu / (.35 * W), 2.6);
      if (yn <= sheer && yn >= keel) {
        if (yn > sheer - .022 || yn < keel + .022) return 'a';
        /* exposed oak shipwright ribs inside upper strake + cedar planking below */
        const rib = Math.abs(((cu / W * 22) % 1 + 1) % 1 - .5) < .14;
        if (yn > sheer - .075) return rib ? 'c' : 'f';
        const strake = Math.abs(((yn * 26) % 1) - .5) < .10;
        return strake ? 'a' : rib ? 'c' : 'b';
      }
      /* diagonal shipwright shoring struts under the bilge */
      for (const sx of [-.22, -.11, .11, .22]) {
        const sLine = .19 + (sx < 0 ? 1.1 : -1.1) * ((cu / W) - sx);
        if (yn >= .18 && yn <= keel + .01 && Math.abs(yn - sLine) < .015) return 'c';
      }
    }
    /* corner crossed shipwright adze / compass rosettes */
    for (const rx of [.10, .90]) {
      const ru = T.dx(x, rx * W), rv = y - .76 * H, rr = Math.hypot(ru, rv);
      if (rr < .055 * W) return rr < .020 * W ? 'e' : rr > .042 * W ? 'a' : 'c';
    }
    return 'ground';
  },
  /* Insens-Bering (saffron) — stepped stone crocus terraces crowned with blooming violet saffron flowers & crimson triple-stigmas */
  saffroncrocus(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'd';
    /* lower stepped dry-stone terrace bands (yn = 0.04..0.28) */
    if (yn <= .26) {
      const step = yn < .15 ? 0 : 1;
      const topY = step === 0 ? .145 : .255;
      if (Math.abs(yn - topY) < .014) return 'e';
      const jv = Math.abs((yn * 24) - Math.round(yn * 24)) < .12;
      const jh = Math.abs(((x / W * 14 + step * .5) % 1) - .5) < .06;
      return (jv || jh) ? 'ground' : 'f';
    }
    /* 3 large hero saffron crocus blooms rising cleanly from the upper terrace (cx = 1/6, 3/6, 5/6 W) */
    const nB = 3, bw = W / nB, bi = Math.floor(x / bw), bx = (bi + .5) * bw;
    const u = T.dx(x, bx), au = Math.abs(u);
    const base = .26 * H;
    /* slender grassy crocus leavesarching cleanly from stem base */
    for (const lf of [[-1, .52, .11], [1, .55, .11], [-1, .42, .15], [1, .44, .15]]) {
      const hLeaf = lf[1] * H;
      if (y >= base && y <= hLeaf) {
        const t = (y - base) / (hLeaf - base);
        const lx = lf[0] * lf[2] * W * Math.pow(t, 1.45);
        if (Math.abs(u - lx) < .011 * W * (1 - .55 * t)) return 'e';
      }
    }
    /* pale stem tube connecting terrace to chalice (yn = 0.26..0.48) */
    const cupY = ((bi % 2) ? .50 : .46) * H;
    if (y >= base && y <= cupY + .03 * H && au < .014 * W) return 'f';
    /* 3 fiery crimson saffron stigma threads arching proudly out of the cup + golden anthers */
    for (const sg of [-1, 0, 1]) {
      const sTop = cupY + (.27 - .02 * Math.abs(sg)) * H;
      if (y >= cupY + .04 * H && y <= sTop) {
        const t = (y - (cupY + .04 * H)) / (sTop - (cupY + .04 * H));
        const sx = sg * .082 * W * Math.pow(t, 1.35);
        const rad = (.007 + .006 * t) * W;
        if (Math.abs(u - sx) < rad) return 'c';
      }
    }
    for (const an of [-.022, .022]) {
      if (y >= cupY + .03 * H && y <= cupY + .13 * H && Math.abs(u - an * W) < .008 * W) return 'd';
    }
    /* 6-petal violet & lavender crocus chalice (outer & inner petals overlapping cleanly at cupY) */
    for (const pet of [[0, .23, .052, 'b'], [-.048, .21, .046, 'a'], [.048, .21, .046, 'a'], [-.085, .17, .038, 'b'], [.085, .17, .038, 'b']]) {
      const py = cupY + pet[1] * .5 * H, tilt = pet[0] * 1.9;
      const du = u - pet[0] * W, dv = y - py;
      const ru = du * Math.cos(tilt) - dv * Math.sin(tilt), rv = du * Math.sin(tilt) + dv * Math.cos(tilt);
      if ((ru * ru) / Math.pow(pet[2] * W, 2) + (rv * rv) / Math.pow(pet[1] * .55 * H, 2) < 1.0) {
        return Math.abs(ru) < .006 * W && rv < .04 * H ? 'd' : pet[3];
      }
    }
    /* upper saffron-sun border */
    if (Math.abs(yn - .90) < .012) return 'd';
    return 'ground';
  },
  /* Plezhar-Dom (pottery) — cobalt-and-terracotta glazed amphorae with handles beside beehive brick dome kiln */
  kilnamphorae(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'b';
    /* lower sherd-mosaic dado band (yn = 0.04..0.16) */
    if (yn <= .15) {
      if (yn > .134) return 'b';
      const d = Math.abs((((x / W) * 12) % 1) - .5) + Math.abs(((yn - .09) / .10));
      return d < .42 ? 'a' : d < .56 ? 'c' : 'd';
    }
    /* central brick beehive pottery kiln with glowing fire-mouth & white smoke wisp (x ~ 0.5*W) */
    const ku = T.dx(x, .5 * W), aku = Math.abs(ku);
    if (yn >= .56 && yn <= .90) {
      const sw = .028 * W * Math.sin((yn - .56) * 22);
      if (Math.abs(ku - sw) < .024 * W * (1 - (yn - .56) / .42)) return 'f';
    }
    if (yn >= .15 && yn <= .58 && aku <= .17 * W) {
      const domeTop = .24 + .33 * Math.sqrt(Math.max(0, 1 - Math.pow(aku / (.165 * W), 2)));
      if (yn <= domeTop) {
        if (aku < .035 * W && yn > domeTop - .03) return 'e';
        if (yn <= .30 && aku < .052 * W && yn < .15 + .14 * Math.sqrt(Math.max(0, 1 - Math.pow(aku / (.052 * W), 2)))) {
          return aku < .028 * W && yn < .24 ? 'c' : 'e';
        }
        const brk = Math.abs((yn * 26) - Math.round(yn * 26)) < .12 || Math.abs(((ku / W * 16 + Math.floor(yn * 26) * .5) % 1) - .5) < .07;
        return brk ? 'e' : 'a';
      }
    }
    /* twin hero painted Xanadu amphorae flanking the kiln (x = 0.18*W and 0.82*W) */
    for (const ax of [.18, .82]) {
      const u = T.dx(x, ax * W), au = Math.abs(u);
      if (yn >= .15 && yn <= .78 && au <= .15 * W) {
        /* curved loop handles attached cleanly from shoulder (yn=0.56) to neck (yn=0.70) */
        for (const hs of [-1, 1]) {
          const hu = u - hs * .078 * W, hv = (yn - .625) * H;
          const hr = Math.hypot(hu / (.046 * W), hv / (.075 * H));
          if (hr <= 1.0 && hr >= .58 && hu * hs > -.01 * W) return 'a';
        }
        /* lathe silhouette profile of amphora */
        let rad = 0;
        if (yn < .20) rad = .048 + (.20 - yn) * .35;
        else if (yn < .58) rad = .042 + .078 * Math.sin(Math.PI * ((yn - .17) / .44));
        else if (yn < .72) rad = .036 + .018 * Math.pow((yn - .65) / .07, 2);
        else rad = .062;
        if (au <= rad * W) {
          if (yn > .74 || (yn > .15 && yn < .18)) return 'b';
          if (Math.abs(yn - .43) < .048) {
            /* turquoise & cobalt wave-fret belly band */
            const wf = Math.abs((((u / W) * 18) % 1 + 1) % 1 - .5);
            return Math.abs(yn - .43) > .034 ? 'b' : wf < .24 ? 'b' : 'd';
          }
          if (Math.abs(yn - .53) < .014 || Math.abs(yn - .33) < .014) return 'c';
          return ax < .5 ? 'a' : 'b';
        }
      }
    }
    return 'ground';
  },
  /* Sani-Grinari (tea-terraces) — contoured emerald tea-bush benches, white tea-camellia blossoms & steaming bronze kettle */
  teasteps(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    const cu = T.dx(x, .5 * W), acu = Math.abs(cu);
    /* central medallion (yn = 0.50..0.88): steaming bronze pilgrim tea-kettle framed by white camellia-tea blossoms */
    if (yn >= .52 && yn <= .92 && acu <= .24 * W) {
      /* rising fragrant tea steam directly from the kettle spout tip (cu ~ +0.138*W, yn = 0.71..0.89) */
      if (yn >= .71 && yn <= .89 && Math.abs((cu - .138 * W) - .016 * W * Math.sin((yn - .71) * 28)) < .015 * W) return 'c';
      /* kettle overhead bail handle */
      const hr = Math.hypot(cu / (.075 * W), (yn - .72) / .085);
      if (yn >= .71 && hr <= 1.0 && hr >= .76) return 'f';
      /* curved kettle spout (right) */
      if (cu >= .06 * W && cu <= .138 * W) {
        const sy = .63 + .95 * ((cu / W) - .06);
        if (Math.abs(yn - sy) < .016) return 'd';
      }
      /* rounded bronze kettle body & lid knob */
      if (Math.hypot(cu / (.085 * W), (yn - .64) / .075) < 1.0) {
        if (Math.abs(yn - .69) < .010) return 'f';
        return Math.abs(yn - .64) < .012 ? 'e' : 'd';
      }
      if (Math.hypot(cu / (.018 * W), (yn - .725) / .018) < 1.0) return 'd';
    }
    /* twin 5-petal white camellia-tea flowers IN FRONT of their attached emerald tea leaves (x = 0.18*W, 0.82*W, y = 0.72*H) */
    for (const fx of [.18, .82]) {
      const fu = T.dx(x, fx * W), fv = y - .72 * H, fr = Math.hypot(fu, fv), fa = Math.atan2(fv, fu);
      if (fr < .020 * W) return 'd';
      if (fr < .060 * W * (.72 + .28 * Math.cos(5 * fa))) return 'e';
      for (const la of [-.55, 2.55]) {
        const lu = fu * Math.cos(la) + fv * Math.sin(la), lv = -fu * Math.sin(la) + fv * Math.cos(la);
        const ls = lu / (.115 * W);
        if (ls >= 0 && ls <= 1 && Math.abs(lv) <= .036 * W * Math.sin(Math.PI * ls)) {
          return Math.abs(lv) < .004 * W ? 'b' : 'a';
        }
      }
    }
    /* lower & middle registers (yn = 0.04..0.50): 4 contoured stepped benches of sculpted tea bushes */
    for (let k = 3; k >= 0; k--) {
      const base = .05 + k * .105 + .022 * Math.sin(2 * Math.PI * (x / W) * 2 + k);
      const bushTop = base + .078 + .018 * Math.abs(Math.sin(2 * Math.PI * (x / W) * 9 + k * 1.7));
      if (yn <= bushTop && yn >= base) {
        if (yn < base + .020) return 'f'; /* stone terrace riser */
        return yn > bushTop - .022 ? 'b' : 'a'; /* young light-green flush over deep tea crown */
      }
    }
    if (yn < .08) return 'c';
    return 'ground';
  },
  /* Maiti-Phauntan (hot-bath) — domed marble bath pavilion over gushing turquoise mineral fountain & golden sulfur crystals */
  thermalfountain(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'c';
    const cu = T.dx(x, .5 * W), acu = Math.abs(cu);
    /* lower register (yn = 0.04..0.25): stepped marble bathing pool with turquoise thermal water & flanking sulfur crystals */
    for (const sx of [.12, .88]) {
      const su = T.dx(x, sx * W);
      for (const cr of [[-.028, .25, .018], [0, .30, .022], [.028, .24, .017]]) {
        const du = Math.abs(su - cr[0] * W), top = cr[1];
        if (yn >= .16 && yn <= top && du <= cr[2] * W * Math.min(1, (top - yn) / .045)) return 'c';
      }
    }
    if (yn <= .20) {
      if (Math.abs(yn - .195) < .014 || acu > .36 * W) return 'b';
      const rip = Math.sin(2 * Math.PI * (x / W) * 6 + yn * 34);
      return rip > .52 ? 'e' : 'a';
    }
    /* central mighty gushing mineral fountain jet & cascading symmetric arcs inside the bath arch (yn = 0.20..0.62) */
    if (acu < .026 * W && yn >= .20 && yn <= .60) return acu < .011 * W ? 'b' : 'e';
    for (const jet of [[.13, .56], [.21, .46]]) {
      const arcY = jet[1] - 6.5 * Math.pow((acu / W) - jet[0] * .5, 2);
      if (acu >= .01 * W && acu <= jet[0] * W && yn >= .20 && Math.abs(yn - arcY) < .018) return 'e';
    }
    /* rising cyan thermal steam plumes flanking the dome (yn = 0.44..0.88) */
    for (const stx of [-.29, .29]) {
      const sw = stx * W + .020 * W * Math.sin((yn - .40) * 20);
      if (yn >= .38 && yn <= .86 && Math.abs(cu - sw) < .018 * W * (1 - (yn - .38) / .55)) return 'e';
    }
    /* marble spring-house arcade & terracotta dome crowning the fountain (yn = 0.20..0.88) */
    if (acu <= .25 * W) {
      /* finial spire */
      if (acu < .012 * W && yn >= .83 && yn <= .90) return 'c';
      /* terracotta ribbed dome (yn = 0.66..0.84) */
      if (yn >= .66 && yn <= .84) {
        const dR = .21 * W * Math.cos(((yn - .66) / .18) * Math.PI * .5);
        if (acu <= dR) return Math.abs((((cu / W * 20) % 1 + 1) % 1) - .5) < .10 ? 'c' : 'd';
      }
      if (Math.abs(yn - .65) < .016 && acu <= .24 * W) return 'c';
      /* marble columns & cusped arch framing the fountain */
      if (yn >= .20 && yn <= .64) {
        const archY = .48 + .13 * Math.sqrt(Math.max(0, 1 - Math.pow(acu / (.165 * W), 2)));
        const inArch = acu < .165 * W && yn < archY;
        if (!inArch && acu <= .23 * W) {
          return (Math.abs(acu - .195 * W) < .020 * W && yn < .48) ? 'b' : yn > .61 ? 'c' : 'b';
        }
      }
    }
    return 'ground';
  },
  /* Sekrid-Ribhar (alph-head) — four-sail ridge windmills turning above golden wheat sheaves & Sacred Alph outflow waves */
  windmillsgrain(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'b';
    /* lower register (yn = 0.04..0.22): Sacred Alph river outflow waves */
    if (yn <= .20) {
      const wTop = .18 + .018 * Math.sin(2 * Math.PI * (x / W) * 4);
      if (yn <= wTop) {
        const r = Math.sin(2 * Math.PI * (x / W) * 6 + yn * 32);
        return (yn > wTop - .016 || r > .56) ? 'b' : 'c';
      }
    }
    /* twin four-sail tower windmills at x = 0.25*W and 0.75*W, flanked by tied golden wheat sheaves at x = 0, 0.5*W */
    for (const sx of [0, .5]) {
      const su = T.dx(x, sx * W), asu = Math.abs(su);
      /* bound golden wheat sheaf (yn = 0.22..0.56) */
      if (yn >= .22 && yn <= .56 && asu <= .095 * W) {
        const waist = .034 + .055 * Math.pow((yn - .36) / .18, 2);
        if (asu <= waist * W) {
          if (Math.abs(yn - .36) < .016) return 'd'; /* crimson tie band */
          const stalk = Math.abs((((su / W * 36) % 1 + 1) % 1) - .5) < .16;
          return (yn > .46 && stalk) ? 'f' : 'a';
        }
      }
    }
    for (const mx of [.25, .75]) {
      const u = T.dx(x, mx * W), au = Math.abs(u);
      const hubY = .68 * H;
      /* 4 diagonal lattice windmill sails rotated at 45 deg around (mx*W, hubY) */
      const dv = y - hubY;
      for (const ang of [Math.PI * .25, Math.PI * .75, -Math.PI * .25, -Math.PI * .75]) {
        const ru = u * Math.cos(ang) + dv * Math.sin(ang), rv = -u * Math.sin(ang) + dv * Math.cos(ang);
        if (ru >= .015 * W && ru <= .21 * W && Math.abs(rv) < .007 * W) return 'f';
        if (ru >= .045 * W && ru <= .20 * W && rv >= .007 * W && rv <= .044 * W) {
          const slat = Math.abs(((ru / W * 28) % 1) - .5) < .14;
          return slat ? 'f' : 'a';
        }
      }
      if (Math.hypot(u, dv) < .020 * W) return 'd';
      /* battered white-stone windmill tower & conical red cap (yn = 0.22..0.77) */
      if (yn >= .22 && yn <= .66) {
        const tw = (.082 - .024 * ((yn - .22) / .44)) * W;
        if (au <= tw) {
          if (yn < .33 && au < .024 * W) return 'f';
          return Math.abs(yn - .48) < .022 && au < .018 * W ? 'b' : 'b';
        }
      }
      if (yn > .66 && yn <= .77 && au <= .064 * W * (1 - (yn - .66) / .11)) return 'd';
    }
    /* green riverbank sward under mills & sheaves */
    if (yn >= .18 && yn <= .23) return 'e';
    return 'ground';
  },
  /* Gardans-Brait (garden) — turquoise stepped rill fountain channel between garden walls & golden fruit-laden citron trees */
  citronrill(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'e';
    const cu = T.dx(x, .5 * W), acu = Math.abs(cu);
    /* lower crenellated brick garden wall & lapis tile coping (yn = 0.04..0.22) */
    if (yn <= .20 && acu > .11 * W) {
      const merlon = Math.abs((((x / W) * 10) % 1) - .5) < .28;
      if (yn <= (.16 + (merlon ? .04 : 0))) {
        return yn > (.14 + (merlon ? .04 : 0)) ? 'e' : 'd';
      }
    }
    /* central char-bagh stepped rill fountain & octagonal lotus basin (x ~ 0.5*W, yn = 0.04..0.88) */
    if (yn >= .58 && yn <= .86) {
      const oct = Math.max(acu / (.15 * W), Math.abs(yn - .72) / .13, (acu / (.15 * W) + Math.abs(yn - .72) / .13) * .72);
      if (oct <= 1.0) {
        if (oct > .84) return 'e';
        const jet = Math.hypot(cu / (.035 * W), (yn - .72) / .04);
        return jet < 1.0 ? (jet < .45 ? 'ground' : 'c') : 'a';
      }
    }
    if (yn >= .04 && yn <= .60 && acu <= .095 * W) {
      if (acu > .074 * W) return 'e';
      const cascade = Math.abs(((yn * 14) % 1) - .5) < .13;
      return cascade ? 'ground' : 'a';
    }
    /* twin sculpted citron trees heavy with golden citrons flanking the rill (x = 0.20*W and 0.80*W) */
    for (const tx of [.20, .80]) {
      const u = T.dx(x, tx * W), au = Math.abs(u);
      /* trunk & branches rooted cleanly on wall terrace (yn = 0.20..0.52) */
      if (yn >= .20 && yn <= .50 && au <= (.026 - .010 * ((yn - .20) / .30)) * W) return 'f';
      /* golden citron fruits hanging with short stems inside lush emerald crown (yn = 0.44..0.84) */
      for (const fr of [[-.07, .54], [.07, .55], [-.04, .68], [.05, .70], [0, .59]]) {
        const fu = u - fr[0] * W, fv = y - fr[1] * H;
        if (Math.abs(fu) < .004 * W && fv >= .018 * H && fv <= .038 * H) return 'f';
        if (Math.hypot(fu / (.024 * W), fv / (.032 * H)) < 1.0) return 'c';
      }
      const cr = Math.hypot(u / (.155 * W), (yn - .63) / .19) - .06 * Math.cos(6 * Math.atan2(yn - .63, u / W));
      if (cr < 1.0) return cr > .88 ? 'e' : 'b';
    }
    return 'ground';
  },
  /* Dansing-Rak (quarry) — stepped white ashlar quarry face, timber shear-leg derrick hoisting a dressed block & lake barge */
  ashlarquarry(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    const cu = T.dx(x, .5 * W);
    /* lower turquoise shore & stone-slip quay (yn = 0.04..0.20) */
    if (yn <= .18) {
      if (yn > .15 && Math.abs(cu) < .32 * W) return 'b';
      const wv = Math.sin(2 * Math.PI * (x / W) * 5 + yn * 30);
      return wv > .55 ? 'a' : 'e';
    }
    /* stepped white & warm-ochre quarry benches rising across left & right flanks (yn = 0.18..0.82) */
    const stepIdx = Math.min(4, Math.floor(Math.abs(cu) / (.10 * W)));
    const benchTop = .28 + stepIdx * .125;
    /* central shear-leg timber derrick hoisting a freshly dressed white ashlar block (yn = 0.28..0.90) */
    {
      const apexY = .88;
      for (const s of [-1, 1]) {
        const legX = s * .18 * W * (1 - (yn - .28) / (apexY - .28));
        if (yn >= .28 && yn <= apexY && Math.abs(cu - legX) < .014 * W) return 'f';
      }
      /* pulley block, hoist rope & suspended white ashlar block */
      if (Math.hypot(cu / (.022 * W), (yn - .84) / .026) < 1.0) return 'd';
      if (Math.abs(cu) < .006 * W && yn >= .56 && yn <= .84) return 'b';
      if (yn >= .43 && yn <= .56 && Math.abs(cu) <= .075 * W) {
        if (Math.abs(cu) > .063 * W || yn > .542 || yn < .448) return 'c';
        return 'a';
      }
      /* iron quarry sling hooks gripping the ashlar block */
      if (yn >= .52 && yn <= .59 && Math.abs(Math.abs(cu) - .045 * W * (1 - (yn - .52) / .08)) < .008 * W) return 'd';
    }
    if (yn >= .18 && yn <= benchTop) {
      if (yn > benchTop - .018) return 'b';
      const course = Math.floor(yn * 18);
      const jv = Math.abs((yn * 18) - Math.round(yn * 18)) < .11;
      const jh = Math.abs(((x / W * 12 + (course % 2) * .5) % 1) - .5) < .06;
      if (jv || jh) return 'c';
      return ((course + stepIdx) % 3 === 0) ? 'b' : 'a';
    }
    return 'ground';
  },
  /* Sidarn-Kabhar (orchard) — arching pomegranate boughs with attached leaves, split ruby pomegranates & orchard beehives */
  pomegranateboughs(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'e';
    /* lower register (yn = 0.04..0.28): woven golden skep beehives on stone orchard wall */
    if (yn <= .12) return yn > .102 ? 'e' : 'f';
    for (const hx of [.25, .75]) {
      const hu = T.dx(x, hx * W), ahu = Math.abs(hu);
      if (yn >= .12 && yn <= .29) {
        const rad = .072 * W * Math.cos(((yn - .12) / .17) * Math.PI * .48);
        if (ahu <= rad) {
          if (yn < .17 && ahu < .020 * W) return 'd';
          return Math.abs(((yn * 36) % 1) - .5) < .16 ? 'f' : 'c';
        }
      }
    }
    /* periodic sinuous cedar/pomegranate bough arching cleanly across yn = 0.56..0.72 */
    const boughY = (.64 + .08 * Math.sin(2 * Math.PI * (x / W))) * H;
    const boughSlope = (.08 * 2 * Math.PI / W) * Math.cos(2 * Math.PI * (x / W)) * H;
    /* 3 hanging ripe crimson pomegranates with calyces & ruby aril windows IN FRONT of leaves, stems attached directly to boughY! */
    for (const px of [.19, .50, .81]) {
      const py0 = (.64 + .08 * Math.sin(2 * Math.PI * px)) * H;
      const fy = py0 - .145 * H;
      const u = T.dx(x, px * W), au = Math.abs(u), dv = y - fy;
      /* 3-tooth pomegranate crown calyx at bottom of hanging fruit */
      if (dv <= -.058 * H && dv >= -.088 * H && au <= .028 * W) {
        if ((((u / W * 55) % 1 + 1) % 1) < .58) return 'b';
      }
      /* globe fruit with split ruby-seed aril crescent */
      if (Math.hypot(u / (.068 * W), dv / (.068 * H)) < 1.0) {
        if (Math.hypot((u - .014 * W) / (.030 * W), (dv + .005 * H) / (.038 * H)) < 1.0) {
          const seed = Math.abs((((u / W * 58) % 1 + 1) % 1) - .5) < .24 && Math.abs(((yn * 58) % 1) - .5) < .24;
          return seed ? 'c' : 'd';
        }
        return 'b';
      }
      /* woody stem from bough right down into fruit top */
      if (au < .008 * W && y <= py0 && y >= fy + .05 * H) return 'f';
    }
    /* opposite-paired lance leaves attached directly at their petiole base along the bough! */
    for (let k = 0; k < 8; k++) {
      const lx0 = (k + .5) / 8 * W;
      const ly0 = (.64 + .08 * Math.sin(2 * Math.PI * (lx0 / W))) * H;
      const du = T.dx(x, lx0), dv = y - ly0;
      for (const side of [-1, 1]) {
        const ang = (side > 0 ? .85 : -.95) + ((k % 2) ? .15 : -.15);
        const lu = du * Math.cos(ang) + dv * Math.sin(ang), lv = -du * Math.sin(ang) + dv * Math.cos(ang);
        const s = lu / (.125 * W);
        if (s >= 0 && s <= 1 && Math.abs(lv) <= .034 * W * Math.sin(Math.PI * Math.pow(s, .85))) {
          return Math.abs(lv) < .004 * W ? 'c' : 'a';
        }
      }
    }
    if (Math.abs(y - boughY) < (.015 + .003 * Math.abs(boughSlope)) * H) return 'f';
    return 'ground';
  },
  /* Sinyuas-Rilz (lotus) — woven golden reed-mat herringbone frieze, sinuous marsh rills, lilypads & blooming pink lotuses */
  reedlotus(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'b';
    /* lower register (yn = 0.04..0.28): woven golden reed-mat herringbone twill panel (xa_mat_shed craft!) */
    if (yn <= .27) {
      if (yn > .252) return 'e';
      const u = Math.floor((x / W) * 32), v = Math.floor(yn * 28);
      const zig = ((u + ((v % 4 < 2) ? v : -v)) % 4 + 4) % 4;
      return zig < 2 ? 'b' : 'f';
    }
    /* 3 floating emerald lilypads & tall pink lotus crowns rising IN FRONT OF the water rills */
    const nL = 3, lw = W / nL, li = Math.floor(x / lw), lx = (li + .5) * lw;
    const u = T.dx(x, lx), au = Math.abs(u);
    const padY = ((li % 2) ? .43 : .39) * H;
    const bloomY = ((li % 2) ? .74 : .70) * H;
    /* multi-petal pink & white lotus blossom with golden seed-pod heart at bloomY */
    {
      const dv = y - bloomY;
      if (Math.hypot(u / (.032 * W), (dv - .015 * H) / (.024 * H)) < 1.0) return 'b';
      for (const pet of [[0, .13, .036, 'e'], [-.036, .12, .034, 'c'], [.036, .12, .034, 'c'], [-.072, .095, .032, 'e'], [.072, .095, .032, 'e'], [-.102, .065, .028, 'c'], [.102, .065, .028, 'c']]) {
        const tilt = pet[0] * 4.2, pu = u - pet[0] * W, pv = dv - pet[1] * .35 * H;
        const ru = pu * Math.cos(tilt) - pv * Math.sin(tilt), rv = pu * Math.sin(tilt) + pv * Math.cos(tilt);
        if ((ru * ru) / Math.pow(pet[2] * W, 2) + (rv * rv) / Math.pow(pet[1] * .55 * H, 2) < 1.0) return pet[3];
      }
    }
    /* upright green lotus stem rising cleanly from pad center up to bloomY */
    if (au < .009 * W && y >= padY && y <= bloomY) return 'd';
    /* notched floating emerald lilypad at padY */
    {
      const du = u, dv = y - padY;
      const notch = du > 0 && Math.abs(dv) < du * .38;
      if (!notch && Math.hypot(du / (.125 * W), dv / (.042 * H)) < 1.0) {
        return Math.hypot(du / (.110 * W), dv / (.033 * H)) > 1.0 ? 'b' : 'd';
      }
    }
    /* middle sinuous turquoise rills winding across the marsh navy ground behind the pads & stems */
    for (const rY of [.35, .49]) {
      const wy = rY + .030 * Math.sin(2 * Math.PI * (x / W) * 2 + rY * 10);
      if (Math.abs(yn - wy) < .022) return Math.abs(yn - wy) < .007 ? 'e' : 'a';
    }
    return 'ground';
  },
  /* Mingal-Mejar (fish-market) — brass balance market scales over leaping silver-and-coral lake trout & market waves */
  silvercatch(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'd';
    const cu = T.dx(x, .5 * W), acu = Math.abs(cu);
    /* upper market-stall scalloped coral-and-cream canopy valance (yn = 0.84..0.96) */
    {
      const sc = .86 + .028 * Math.abs(Math.cos(Math.PI * (x / W) * 8));
      if (yn >= sc) return (Math.floor((x / W) * 16) % 2) ? 'c' : 'e';
    }
    /* central brass fish-market balance scale (yn = 0.50..0.82) */
    if (acu < .010 * W && yn >= .52 && yn <= .82) return 'd';
    if (yn >= .76 && yn <= .785 && acu <= .22 * W) return 'd';
    if (Math.hypot(cu / (.024 * W), (yn - .775) / .028) < 1.0) return 'c';
    for (const ps of [-.20, .20]) {
      const pu = cu - ps * W, apu = Math.abs(pu);
      /* 2 suspension chains from beam tip (yn=0.77) down to scale pan (yn=0.58) */
      if (yn >= .58 && yn <= .77 && Math.abs(apu - .055 * W * (1 - (yn - .58) / .19)) < .006 * W) return 'd';
      if (yn >= .54 && yn <= .585 && apu <= .068 * W) {
        const panBot = .54 + .04 * Math.pow(apu / (.068 * W), 2);
        if (yn >= panBot) return 'd';
      }
    }
    /* school of 4 sleek silver-and-coral lake trout swimming above turquoise harbour waves (yn = 0.22..0.48) */
    for (const tr of [[.18, .38, 1], [.50, .33, -1], [.82, .39, 1], [.34, .63, 1], [.66, .63, -1]]) {
      const fu = T.dx(x, tr[0] * W) * tr[2], fv = y - tr[1] * H;
      /* forked coral tail fin */
      if (fu <= -.070 * W && fu >= -.115 * W) {
        const sp = (-.060 * W - fu) * .85;
        if (Math.abs(fv) <= sp && Math.abs(fv) >= sp * .28) return 'c';
      }
      /* dorsal fin */
      if (fu >= -.025 * W && fu <= .025 * W && fv >= .028 * H && fv <= .055 * H * (1 - Math.abs(fu) / (.03 * W))) return 'c';
      /* streamlined silver body, coral lateral stripe & crisp dark eye */
      if (Math.hypot(fu / (.080 * W), fv / (.034 * H)) < 1.0) {
        if (Math.hypot(fu - .048 * W, fv - .006 * H) < .008 * W) return 'ground';
        if (Math.abs(fv) < .007 * H) return 'c';
        return fv > 0 ? 'a' : 'e';
      }
    }
    /* lower harbour waves (yn = 0.04..0.22) */
    if (yn <= .21) {
      const wTop = .19 + .020 * Math.sin(2 * Math.PI * (x / W) * 5);
      if (yn <= wTop) {
        const wv = Math.sin(2 * Math.PI * (x / W) * 6 + yn * 30);
        return (yn > wTop - .018 || wv > .56) ? 'e' : 'b';
      }
    }
    return 'ground';
  },
  /* Chaph-Phlel (stack) — columnar basalt sea-stack crag rising from white breakers, lee fishing dugout & soaring gulls */
  craggulls(T, P, x, y) {
    const W = T.W, H = T.H, yn = y / H;
    if (yn < .04 || yn > .96) return 'a';
    const cu = T.dx(x, .46 * W), acu = Math.abs(cu);
    /* soaring white lake gulls in upper sky (clear of stack peak!) */
    for (const gl of [[.16, .80, .055], [.24, .72, .042], [.78, .82, .055], [.86, .73, .044]]) {
      const gu = T.dx(x, gl[0] * W), agu = Math.abs(gu);
      if (agu <= gl[2] * W) {
        const wingY = gl[1] + .026 * Math.sin(Math.PI * (agu / (gl[2] * W)));
        if (Math.abs(yn - wingY) < .009) return 'a';
      }
    }
    /* golden beacon shrine lantern on stack summit + golden sun disk to right */
    if (Math.hypot(T.dx(x, .78 * W), y - .58 * H) < .065 * W) return 'f';
    /* lee-cove crimson fishing dugout at right foot of the stack (x ~ 0.78*W, yn = 0.20..0.34) */
    {
      const bu = T.dx(x, .78 * W), bv = yn - .24;
      if (Math.abs(bu) < .006 * W && yn >= .24 && yn <= .38) return 'a';
      if (bu >= 0 && bu <= .075 * W && yn >= .27 && yn <= .37 && bu <= (.38 - yn) * .72 * W) return 'd';
      if (Math.abs(bu) <= .095 * W && bv <= .008 && bv >= -.034 * Math.cos((bu / (.095 * W)) * Math.PI * .5)) return 'e';
    }
    /* lower crashing white surf & deep turquoise-blue waves (yn = 0.04..0.24) */
    if (yn <= .23) {
      const surf = .21 + .022 * Math.sin(2 * Math.PI * (x / W) * 6) + (acu < .24 * W ? .025 : 0);
      if (yn <= surf) {
        if (yn > surf - .024) return 'd';
        const r = Math.sin(2 * Math.PI * (x / W) * 5 + yn * 32);
        return r > .52 ? 'd' : yn < .12 ? 'b' : 'c';
      }
    }
    /* towering columnar basalt sea-stack crag & natural sea-arch at water's edge (x ~ 0.46*W, yn = 0.20..0.84) */
    if (yn >= .19 && yn <= .84 && acu <= .24 * W) {
      const cragW = (.22 - .12 * Math.pow((yn - .19) / .65, 1.3) + .022 * Math.sin(yn * 26)) * W;
      const arch = cu > .03 * W && cu < .14 * W && yn < .31 && Math.hypot((cu - .085 * W) / (.048 * W), (yn - .19) / .11) < 1.0;
      if (acu <= cragW && !arch) {
        if (yn > .80 && acu < .032 * W) return 'f'; /* summit shrine lantern */
        /* vertical columnar basalt joints */
        const col = Math.abs(((cu / W * 28) % 1 + 1) % 1 - .5) < .11;
        return col ? 'b' : 'a';
      }
    }
    return 'ground';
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
