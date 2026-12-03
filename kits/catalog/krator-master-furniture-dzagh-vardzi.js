/* ======================================================================
   Petty Gorge-Kingdoms of Dzagh-Vardzi (Vardzieti / Crookwash, K1-K7;
   kits/dzagh-vardzi/PLAN.md, LORE.md §6.26):
     - Seven archaic lateral gorge-kingdoms carved into apricot-rose volcanic
       tuff and charcoal columnar basalt (ablaq masonry), capped in dark
       mountain slate, crimson-tuff corbels, and 12-pleat patinated verdigris
       copper Akhtamar gumbat spires.
     - HARD CULTURAL LAWS:
       * ZERO snow-white quartz (quartz belongs strictly to the Hush-Kin!).
       * ZERO gunpowder, firearms, artillery, or industrial machinery.
       * ZERO English prose on decals — geometric Bolnisi/khachkar cross-vine
         interlace and wordless Ashugh-Gmiri Lay neume staves only!
       * All wall hangings obey FURN_HEM >= 1.1 m floor clearance.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('dzagh-vardzi', { name: 'Petty Gorge-Kingdoms of Dzagh-Vardzi', pack: null,
  influences: 'Georgian Vardzia & Svaneti koshki towers, Armenian Ani apricot-tuff & basalt ablaq masonry, Akhtamar 12-pleat verdigris gumbat spires, Colchian golden-fleece & Kakhetian qvevri',
  materials: 'apricot-rose & crimson volcanic tuff, charcoal columnar basalt, dark mountain slate, sawn emerald nephrite, mountain walnut & red-cypress timber, heirloom tin-bronze & magnetite scale, patinated verdigris copper, unglazed qvevri terracotta, golden beeswax, madder-crimson & saffron wool carpets, sheepskin fleece',
  palette: {
    tuffApricot: 0xd8835a, tuffCrimson: 0x9e382c, tuffOchre: 0xc9934c,
    basaltCharcoal: 0x2c2b30, basaltSlate: 0x45464e, slateDark: 0x363a42,
    nephriteDeep: 0x1f6e4e, nephriteBright: 0x369a70, nephritePale: 0x6ebc96,
    walnutDark: 0x482e1e, walnutWarm: 0x6e472c, cypressRed: 0x86442a, walnutLight: 0x9e734e,
    tinBronze: 0xb0843c, bronzeBright: 0xd4aa4e, verdigris: 0x3c8c78, magnetiteIron: 0x323338,
    qvevriClay: 0xa85234, qvevriDark: 0x743622, beeswaxGold: 0xe0a832, beeswaxAmber: 0xc28422,
    woolMadder: 0x9c2628, woolApricot: 0xd87644, woolSaffron: 0xdba434, woolIndigo: 0x283858, woolUnbleached: 0xe2d6be,
    fleeceCream: 0xdfd4ba, fleeceGold: 0xd8b24c, hideTanned: 0x7c5234, ropeHemp: 0xa68e64,
    wineSaperavi: 0x4e1624, breadTonis: 0xc89248, emberTuff: 0xe25c22, flameHearth: 0xffb244
  } });
/* END PALETTE */

const DZAGH_VARDZI_COMMON = {
  sym: 'dzaghcross',
  emblem: { field: 'woolMadder', edge: 'woolSaffron', band: 'basaltCharcoal', disc: 'tuffApricot', ink: 'nephriteBright', ink2: 'woolSaffron' },
  wood: 'walnutWarm', woodDark: 'walnutDark', woodLight: 'walnutLight', woodFam: 'wood',
  cloth: ['woolMadder', 'woolApricot', 'woolSaffron', 'woolIndigo'], clothFam: 'cloth',
  accent: 'nephriteBright', accentFam: 'jade', metal: 'tinBronze', metalFam: 'bronze',
  clay: 'qvevriClay', clayFam: 'terracotta', stone: 'tuffApricot', stoneFam: 'stone', rope: 'ropeHemp',
  flame: 'flameHearth', ember: 'emberTuff', lampCol: 'beeswaxGold',
  legs: 'turned', motif: 'arch', bedBase: 'box', seat: 'cushion', finial: 'cone',
  hearth: 'stone', fire: 'brazier', lamp: 'candelabra', rug: 'knotted', screen: 'carved', store: 'jars',
  shelfFill: 'pots', rack: 'pegs', art: 'plate', art2: 'shield', statue: 'pillar', tapestry: 'medallion',
  canopy: false, board: 'carved'
};

const DZAGH_VARDZI_COURT = Object.assign({}, DZAGH_VARDZI_COMMON, {
  emblem: { field: 'woolMadder', edge: 'bronzeBright', band: 'nephriteDeep', disc: 'basaltCharcoal', ink: 'bronzeBright', ink2: 'nephriteBright' },
  wood: 'cypressRed', woodDark: 'walnutDark', woodFam: 'wood',
  cloth: ['woolMadder', 'woolSaffron', 'woolApricot', 'woolIndigo'],
  accent: 'bronzeBright', accentFam: 'gold', stone: 'basaltCharcoal',
  finial: 'spire', rug: 'medallion', tapestry: 'arch', canopy: true
});

FK.set({ culture: 'dzagh-vardzi', tier: 'common', S: DZAGH_VARDZI_COMMON, names: {
  bed: 'Mountain walnut box-bed with madder wool quilt',
  bench: 'Carved gorge-walnut hall bench',
  chair: 'Svaneti chip-carved walnut elder chair',
  stool: 'Three-legged walnut hearth stool',
  table: 'Red-cypress trestle supra table',
  low_table: 'Octagonal walnut khoncha tray-table',
  desk: 'Monastic gorge-scribe\'s walnut lectern',
  chest: 'Iron-strapped walnut dowry kidobani chest',
  bookcase: 'Apricot-tuff & walnut chronicle shelves',
  wall_shelves: 'Carved walnut qvevri-cup wall rack',
  store: 'Wax-stoppered qvevri wine jars and grain sacks',
  hearth: 'Apricot-tuff & basalt corner hearth',
  fire: 'Tin-bronze gorge brazier',
  lamp: 'Tall tin-bronze beeswax taper stand',
  candle: 'Clustered golden beeswax tapers',
  hanging: 'Patinated verdigris-copper hanging choros lamp',
  rug: 'Gorge-woven madder & apricot cross-medallion rug',
  screen: 'Chip-carved red-cypress arcade screen',
  counter: 'Bridge-customs walnut & nephrite counter',
  workbench: 'Gorge bronze-scale & woodcarver\'s bench',
  loom: 'Upright gorge-carpet frame loom',
  rack: 'Carved walnut cloak & horn-cup pegs',
  ladder: 'Koshki tower notched walnut ladder',
  board: 'Incised slate & walnut reckoning board',
  art: 'Embossed tin-bronze Bolnisi medallion plate',
  banner: 'Crimson gorge-retinue cross banner',
  scroll: 'Illuminated vellum Lay neume scroll',
  pennants: 'Dyed madder & saffron bridge pennants',
  bowl: 'Turned mountain-walnut fruit bowl',
  jug: 'Terracotta khelada wine-jug and horn kantsi cups',
  books: 'Tooled leather Lay songbooks'
} });

FK.set({ culture: 'dzagh-vardzi', tier: 'court', S: DZAGH_VARDZI_COURT, names: {
  bed: 'Mep\'e canopied red-cypress & madder-brocade bed',
  throne: 'Mep\'e chip-carved cypress & emerald-nephrite high seat',
  divan: 'Supra feast-hall carpeted walnut takhti divan',
  table: 'Grand Mep\'e supra banquet table',
  low_table: 'Nephrite-inlaid cypress wine table',
  desk: 'Chivalric chronicle & weregild-charter desk',
  cabinet: 'Verdigris-mounted cypress reliquary cupboard',
  bookcase: 'Royal rock-monastery vellum & Lay archive',
  hearth: 'Royal ablaq apricot-tuff & basalt hooded hearth',
  fire: 'Gilt-bronze twelve-lobed court brazier',
  lamp: 'Gilt-bronze & nephrite standing candelabrum',
  candelabra: 'Seven-branch tin-bronze beeswax menorah-taper',
  hanging: 'Twelve-light verdigris & gilt-bronze polycandelon',
  carpet: 'Great Vardzieti dragon-and-cross court carpet',
  screen: 'Pierced cypress & emerald-nephrite lattice screen',
  tapestry: 'Woven Ashugh-Gmiri champions\' sky-bridge tapestry',
  banner: 'Mep\'e nephrite-cross & gold-fringe standard',
  frieze: 'Carved apricot-tuff grapevine & interlace frieze',
  wall_rug: 'Heirloom Vardzieti madder medallion wall-carpet',
  scroll: 'Gilt-bordered chivalric Lay pedigree scroll',
  painted_hanging: 'Painted hide & linen sky-bridge duel chronicle',
  art: 'Heirloom tin-bronze & nephrite champion\'s buckler',
  statue: 'Carved apricot-tuff & basalt ancestor cross-pillar',
  jug: 'Silver-gilt azarphesha ladle and nephrite wine-goblets',
  bowl: 'Repousse gilt-bronze pomegranate supra bowl'
} });

FK.set({ culture: 'dzagh-vardzi', tier: 'common', roles: 'trade', prefix: 'dzagh_vardzi_trade_', S: DZAGH_VARDZI_COMMON, names: {
  forge: 'Heirloom tin-bronze & magnetite scale-armourer\'s hearth',
  anvil: 'Basalt-mounted bronze-worker\'s stake anvil',
  trough: 'Carved apricot-tuff mountain spring trough',
  stall: 'Destrier & mountain-tur walnut stable stall',
  hayrack: 'Alpine clover & cypress-pole hayrack',
  display: 'Sawn nephrite & beeswax gorge-pedlar\'s display',
  armour_stand: '300-year-old tin-bronze & magnetite scale hauberk stand',
  weapon_rack: 'Duelling broadsword, kite-buckler & horn-bow rack',
  vat: 'Madder-root & walnut-husk wool-dyeing vat',
  still: 'Copper chacha grape-pomace alembic still',
  bin: 'Apricot-tuff & walnut spelt-grain bins',
  larder: 'cliff-cellar smoked tur, cheese & walnut hanging larder',
  bunk: 'Cousin-retinue koshki watch-tower bunk',
  locker: 'Iron-hasped walnut retinue gear locker',
  lathe: 'Foot-treadle panduri & horn-cup wood lathe',
  press: 'Walnut screw grape-must & beeswax press',
  kiln: 'Subterranean qvevri & red-tuff pottery kiln',
  grindstone: 'Flume-turned basalt & sand-slurry whetstone',
  altar: 'Roadside apricot-tuff & nephrite cross-altar',
  barrel: 'Cradled red-cypress wine & grape-must casks'
} });

/* ======================================================================
   Canonical Dzagh-Vardzi geometric epigraphy & interlace canvas helpers
   (0 English letters, 0 snow-white quartz, 0 gunpowder)
   ====================================================================== */
function dvKhachkarPaint(g, W, H, bgCol, crossCol, vineCol, rimCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.max(4, Math.min(W, H) * 0.08);
  g.strokeStyle = rimCol;
  g.lineWidth = Math.max(2, Math.min(W, H) * 0.035);
  g.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
  /* Interlace cable border dots */
  const nDots = 10;
  g.fillStyle = vineCol;
  for (let i = 0; i <= nDots; i++) {
    const u = pad * 1.45 + (W - pad * 2.9) * (i / nDots);
    g.beginPath(); g.arc(u, pad * 1.45, Math.max(1.6, pad * 0.18), 0, Math.PI * 2); g.fill();
    g.beginPath(); g.arc(u, H - pad * 1.45, Math.max(1.6, pad * 0.18), 0, Math.PI * 2); g.fill();
  }
  /* Flaring Bolnisi / khachkar cross with sprouting pomegranate vine-scrolls */
  const cx = W * 0.5, cy = H * 0.46, R = Math.min(W, H) * 0.30;
  g.fillStyle = crossCol;
  for (let k = 0; k < 4; k++) {
    g.save();
    g.translate(cx, cy);
    g.rotate(k * Math.PI * 0.5);
    const arm = (k === 2) ? R * 1.18 : R * 0.92;
    g.beginPath();
    g.moveTo(-R * 0.12, -R * 0.14);
    g.lineTo(-R * 0.32, -arm);
    g.quadraticCurveTo(0, -arm * 0.84, R * 0.32, -arm);
    g.lineTo(R * 0.12, -R * 0.14);
    g.closePath();
    g.fill();
    g.restore();
  }
  /* Lower stepped Golgotha rosette & twin upward vine curls */
  g.strokeStyle = vineCol;
  g.lineWidth = Math.max(1.8, R * 0.09);
  g.beginPath();
  g.arc(cx, H * 0.80, R * 0.30, 0, Math.PI * 2);
  g.stroke();
  for (const sx of [-1, 1]) {
    g.beginPath();
    g.moveTo(cx, H * 0.68);
    g.bezierCurveTo(cx + sx * R * 0.95, H * 0.72, cx + sx * R * 0.95, H * 0.42, cx + sx * R * 0.48, H * 0.48);
    g.stroke();
  }
}

function dvLayNeumePaint(g, W, H, bgCol, staveCol, neumeCol, goldCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const pad = Math.max(4, Math.min(W, H) * 0.09);
  g.strokeStyle = goldCol;
  g.lineWidth = Math.max(2, Math.min(W, H) * 0.035);
  g.strokeRect(pad, pad, W - pad * 2, H - pad * 2);
  /* Four wordless Ashugh-Gmiri Lay musical neume registers with Georgian/Armenian-inspired khaz hooks */
  for (let row = 0; row < 4; row++) {
    const ry = pad * 2.0 + (H - pad * 4.0) * (row / 3.2);
    g.strokeStyle = staveCol;
    g.lineWidth = 1.2;
    for (let s = 0; s < 3; s++) {
      g.beginPath();
      g.moveTo(pad * 1.6, ry + s * 4);
      g.lineTo(W - pad * 1.6, ry + s * 4);
      g.stroke();
    }
    g.strokeStyle = neumeCol;
    g.lineWidth = Math.max(1.8, Math.min(W, H) * 0.028);
    g.lineCap = 'round';
    for (let k = 0; k < 5; k++) {
      const nx = pad * 2.1 + (W - pad * 4.2) * (k / 4);
      const dir = ((row + k) % 2 === 0) ? -1 : 1;
      g.beginPath();
      g.moveTo(nx - 4, ry + 4);
      g.quadraticCurveTo(nx, ry + 4 + dir * 9, nx + 5, ry + 2 - dir * 5);
      g.stroke();
      g.fillStyle = goldCol;
      g.beginPath(); g.arc(nx - 4, ry + 4, 2.0, 0, Math.PI * 2); g.fill();
    }
  }
}

/* ======================================================================
   Sculpted Bespoke Masterwork Pieces (F.lathe / F.tube / F.decal)
   ====================================================================== */

/* 1. Ashugh-Gmiri panduri lute rack with Lay neume lectern */
FURN({
  key: 'dzagh_vardzi_court_panduri_lute_rack',
  name: 'Ashugh-Gmiri carved walnut panduri lute rack and Lay neume stand',
  culture: 'dzagh-vardzi', tier: 'court', type: 'rack', role: 'bookcase', setting: 'indoor',
  rooms: ['hall', 'court', 'tavern', 'living', 'study'], anchor: 'wall',
  clearance: { front: 0.65, left: 0.2, right: 0.2 },
  materials: ['timber', 'jade', 'bronze', 'cloth', 'bone'], w: 1.32, d: 0.48, h: 1.68, variants: 2,
  build: function (F) {
    /* Stepped walnut & apricot-tuff base plinth + twin carved uprights */
    F.box(0, 0, -0.02, 1.28, 0.10, 0.42, 0, F.col('walnutDark'), 'wood');
    F.box(0, 0.10, -0.14, 1.22, 1.44, 0.06, 0, F.col('walnutWarm'), 'wood');
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0.10, -0.02, 0.08, 1.50, 0.34, 0, F.col('walnutDark'), 'wood');
      F.lathe(sx, 1.60, -0.02, [[0.045, 0], [0.052, 0.03], [0.018, 0.08], [0, 0.085]], 0, F.col('nephriteBright'), 'jade', { nu: 10 });
    }
    F.box(0, 1.52, -0.02, 1.26, 0.08, 0.36, 0, F.col('cypressRed'), 'wood');
    /* Illuminated Lay neume scroll decal centred on upper back-panel */
    const cBg = F.css(F.col('woolUnbleached')), cSt = F.css(F.col('walnutWarm')),
      cNm = F.css(F.col('woolMadder')), cGd = F.css(F.col('tinBronze'));
    F.decal(0, 0.92, -0.104, 0.46, 0.50, 0, 'dv_lay_rack_' + F.variant, function (g, W, H) {
      dvLayNeumePaint(g, W, H, cBg, cSt, cNm, cGd);
    }, 'cloth');
    /* Three sculpted 3-string panduri / chonguri lutes cradling in padded yokes */
    for (const lx of [-0.36, 0.36]) {
      /* Pear-bellied lathe-turned walnut soundbox + pale spruce soundboard + curved neck tube */
      F.lathe(lx, 0.22, 0.05, [[0.02, 0], [0.13, 0.09], [0.14, 0.22], [0.09, 0.36], [0.035, 0.46]], 0, F.col('cypressRed'), 'wood', { nu: 14 });
      F.ell(lx, 0.42, 0.13, 0.095, 0.16, 0.022, 0, F.col('walnutLight'), 'wood');
      F.ell(lx, 0.44, 0.152, 0.028, 0.028, 0.008, 0, F.col('nephriteDeep'), 'jade');
      F.tube([[lx, 0.66, 0.06], [lx, 1.02, 0.04], [lx, 1.28, 0.00]], 0.022, F.col('walnutDark'), 'wood', { seg: 8 });
      for (const px of [-0.035, 0.035]) {
        F.rod(lx, 1.22, 0.01, lx + px, 1.25, 0.01, 0.008, F.col('woolUnbleached'), 'bone');
      }
      F.rod(lx, 0.30, 0.155, lx, 1.22, 0.025, 0.004, F.col('bronzeBright'), 'bronze');
    }
    /* Lower madder-velvet plectrum & rosin cushion */
    F.pillow(0, 0.14, 0.06, 0.38, 0.07, 0.22, 0, F.col('woolMadder'), 'cloth', { puff: 0.35 });
  }
});

/* 2. Beeswax-sealed subterranean Mep'e-Qvevri amphora plinth */
FURN({
  key: 'dzagh_vardzi_court_mepe_qvevri_plinth',
  name: 'Beeswax-sealed subterranean Mep\'e-Qvevri marani amphora plinth',
  culture: 'dzagh-vardzi', tier: 'court', type: 'vessel', role: 'store', setting: 'both', job: 'brewing',
  rooms: ['kitchen', 'larder', 'storage', 'tavern', 'hall', 'court', 'cellar'], anchor: 'floor',
  clearance: { front: 0.6, left: 0.3, right: 0.3 },
  materials: ['stone', 'terracotta', 'gold', 'jade', 'timber'], w: 1.08, d: 1.08, h: 1.12, variants: 2,
  build: function (F) {
    /* Octagonal polychrome ablaq curb (alternating apricot-tuff & charcoal-basalt courses) */
    F.cyl(0, 0, 0, 0.52, 0.14, 0, F.col('basaltCharcoal'), 'stone');
    F.cyl(0, 0.14, 0, 0.49, 0.14, 0.2, F.col('tuffApricot'), 'stone');
    F.cyl(0, 0.28, 0, 0.47, 0.12, 0, F.col('basaltCharcoal'), 'stone');
    F.cyl(0, 0.40, 0, 0.50, 0.06, 0.2, F.col('tuffCrimson'), 'stone');
    /* Exposed upper belly, corded ribs, and collared rim of buried giant terracotta qvevri */
    F.lathe(0, 0.44, 0, [
      [0.39, 0.00], [0.42, 0.14], [0.36, 0.30], [0.24, 0.44], [0.28, 0.50], [0.27, 0.55], [0.21, 0.55]
    ], 0, F.col('qvevriClay'), 'terracotta', { nu: 18 });
    /* Stamped golden beeswax marani dome-seal & inlaid emerald-nephrite Mep'e signet boss */
    F.lathe(0, 0.96, 0, [[0.23, 0], [0.24, 0.04], [0.16, 0.09], [0, 0.105]], 0, F.col('beeswaxGold'), 'gold', { nu: 16 });
    F.cyl(0, 1.055, 0, 0.075, 0.025, 0, F.col('nephriteDeep'), 'jade');
    /* Long-handled walnut orsima wine-dipper resting across rim */
    F.tube([[-0.42, 0.92, 0.16], [0.0, 1.03, 0.14], [0.38, 1.10, 0.08]], 0.016, F.col('walnutWarm'), 'wood', { seg: 8 });
    F.lathe(-0.42, 0.84, 0.16, [[0.02, 0], [0.055, 0.04], [0.05, 0.09]], 0, F.col('qvevriDark'), 'terracotta', { nu: 10 });
  }
});

/* 3. Sawn emerald-nephrite weregild display stand */
FURN({
  key: 'dzagh_vardzi_court_nephrite_weregild_stand',
  name: 'Sawn emerald-nephrite blood-price weregild slab display stand',
  culture: 'dzagh-vardzi', tier: 'court', type: 'monument', role: 'statue', setting: 'both',
  rooms: ['court', 'hall', 'study', 'shrine', 'gatehouse'], anchor: 'floor',
  clearance: { front: 0.75, left: 0.35, right: 0.35 },
  materials: ['stone', 'jade', 'bronze', 'timber'], w: 1.04, d: 0.62, h: 1.56, variants: 2,
  build: function (F) {
    /* Ablaq stepped pedestal (charcoal basalt + apricot tuff) */
    F.box(0, 0, 0, 1.00, 0.14, 0.58, 0, F.col('basaltCharcoal'), 'stone');
    F.box(0, 0.14, 0, 0.88, 0.14, 0.48, 0, F.col('tuffApricot'), 'stone');
    F.box(0, 0.28, 0, 0.78, 0.08, 0.40, 0, F.col('basaltSlate'), 'stone');
    /* Twin tin-bronze dragon-scroll cradle brackets */
    for (const sx of [-0.30, 0.30]) {
      F.tube([[sx, 0.36, 0.14], [sx, 0.54, 0.10], [sx, 0.76, 0.04]], 0.028, F.col('tinBronze'), 'bronze', { seg: 8 });
      F.tube([[sx, 0.36, -0.14], [sx, 0.54, -0.10], [sx, 0.76, -0.04]], 0.028, F.col('tinBronze'), 'bronze', { seg: 8 });
    }
    /* Upright wire-sawn translucent emerald-nephrite weregild tally slab */
    F.box(0, 0.40, 0, 0.66, 1.06, 0.09, 0, F.col(F.variant ? 'nephriteBright' : 'nephriteDeep'), 'jade');
    F.hipRoof(0, 1.46, 0, 0.70, 0.10, 0.13, 0, F.col('tinBronze'), 'bronze');
    const cBg = F.css(F.col('nephriteDeep')), cCr = F.css(F.col('nephritePale')),
      cVn = F.css(F.col('bronzeBright')), cRm = F.css(F.col('tinBronze'));
    F.decal(0, 0.48, 0.048, 0.54, 0.90, 0, 'dv_weregild_slab_' + F.variant, function (g, W, H) {
      dvKhachkarPaint(g, W, H, cBg, cCr, cVn, cRm);
    }, 'jade');
    /* Walnut witness-mallet on lower ledge */
    F.rod(0.18, 0.38, 0.16, 0.34, 0.38, 0.14, 0.014, F.col('walnutDark'), 'wood');
    F.cyl(0.16, 0.36, 0.16, 0.032, 0.07, 0.3, F.col('tinBronze'), 'bronze');
  }
});

/* 4. Polychrome apricot-tuff / charcoal-basalt ablaq hearth */
FURN({
  key: 'dzagh_vardzi_court_ablaq_hearth',
  name: 'Polychrome apricot-tuff and charcoal-basalt ablaq vaulted hearth',
  culture: 'dzagh-vardzi', tier: 'court', type: 'stove', role: 'hearth', setting: 'indoor',
  rooms: ['hall', 'court', 'kitchen', 'tavern', 'living', 'cottage'], anchor: 'wall',
  clearance: { front: 0.9, left: 0.3, right: 0.3 },
  materials: ['stone', 'jade', 'bronze', 'terracotta', 'emissive'], w: 1.58, d: 0.88, h: 1.88, variants: 2,
  build: function (F) {
    /* Coursed ablaq hearth base & twin jamb piers */
    F.box(0, 0, -0.02, 1.54, 0.16, 0.84, 0, F.col('basaltCharcoal'), 'stone');
    for (let c = 0; c < 5; c++) {
      const col = (c % 2 === 0) ? F.col('tuffApricot') : F.col('basaltCharcoal');
      for (const sx of [-0.56, 0.56]) {
        F.box(sx, 0.16 + c * 0.17, -0.06, 0.34, 0.17, 0.68, 0, col, 'stone');
      }
    }
    F.box(0, 0.16, -0.32, 0.80, 0.85, 0.16, 0, F.col('basaltSlate'), 'stone');
    /* Crimson-tuff lintel with inlaid emerald-nephrite cross-medallion & stepped basalt chimney hood */
    F.box(0, 1.01, -0.04, 1.54, 0.16, 0.72, 0, F.col('tuffCrimson'), 'stone');
    F.cyl(0, 1.09, 0.33, 0.085, 0.03, Math.PI * 0.5, F.col('nephriteBright'), 'jade');
    F.box(0, 1.17, -0.06, 1.12, 0.28, 0.62, 0, F.col('tuffApricot'), 'stone');
    F.box(0, 1.45, -0.08, 0.84, 0.24, 0.52, 0, F.col('basaltCharcoal'), 'stone');
    F.box(0, 1.69, -0.10, 0.64, 0.19, 0.44, 0, F.col('tuffApricot'), 'stone');
    /* Glowing hearth bed + suspended tin-bronze cauldron on curved trammel hook */
    F.ell(0, 0.20, 0.02, 0.30, 0.06, 0.22, 0, F.col('emberTuff'), 'glow');
    F.tube([[0, 0.98, 0.02], [0, 0.62, 0.02], [0.05, 0.56, 0.02]], 0.014, F.col('magnetiteIron'), 'bronze', { seg: 6 });
    F.lathe(0, 0.32, 0.02, [[0.06, 0], [0.19, 0.08], [0.18, 0.20], [0.14, 0.24]], 0, F.col('tinBronze'), 'bronze', { nu: 14 });
    F.lamp(0, 0.38, 0.16, 1.0, 8);
  }
});

/* 5. 12-pleat patinated verdigris-copper Akhtamar gumbat reliquary shrine */
FURN({
  key: 'dzagh_vardzi_court_gumbat_shrine',
  name: 'Twelve-pleat verdigris-copper Akhtamar gumbat and nephrite khachkar shrine',
  culture: 'dzagh-vardzi', tier: 'court', type: 'shrine', role: 'shrine', setting: 'both', job: 'worship',
  rooms: ['shrine', 'temple', 'court', 'hall'], anchor: 'floor',
  clearance: { front: 0.85, left: 0.4, right: 0.4 },
  materials: ['stone', 'jade', 'bronze', 'gold', 'emissive'], w: 1.14, d: 1.14, h: 2.24, variants: 2,
  build: function (F) {
    /* Stepped ablaq drum base */
    F.cyl(0, 0, 0, 0.55, 0.16, 0, F.col('basaltCharcoal'), 'stone');
    F.cyl(0, 0.16, 0, 0.48, 0.16, 0.25, F.col('tuffApricot'), 'stone');
    F.cyl(0, 0.32, 0, 0.44, 0.10, 0, F.col('tuffCrimson'), 'stone');
    /* Six slender apricot-tuff colonnettes framing an emerald-nephrite cross-reliquary core */
    for (let k = 0; k < 6; k++) {
      const a = (k / 6) * F.TAU;
      const cx = Math.cos(a) * 0.33, cz = Math.sin(a) * 0.33;
      F.lathe(cx, 0.42, cz, [[0.052, 0], [0.042, 0.08], [0.038, 0.66], [0.056, 0.74]], 0, F.col('tuffApricot'), 'stone', { nu: 10 });
    }
    F.box(0, 0.46, 0, 0.26, 0.62, 0.10, 0, F.col('nephriteDeep'), 'jade');
    F.ell(0, 0.78, 0.065, 0.045, 0.045, 0.02, 0, F.col('flameHearth'), 'glow');
    /* Octagonal tholobate drum + canonical 12-pleat patinated verdigris-copper umbrella gumbat spire! */
    F.cyl(0, 1.16, 0, 0.42, 0.28, 0, F.col('tuffApricot'), 'stone');
    F.lathe(0, 1.44, 0, [
      [0.46, 0.00], [0.38, 0.22], [0.22, 0.46], [0.07, 0.64], [0.0, 0.70]
    ], 0, F.col('verdigris'), 'bronze', { nu: 24, lobes: { n: 12, amp: 0.075 } });
    /* Gilt-bronze Bolnisi finial cross */
    F.rod(0, 2.12, 0, 0, 2.24, 0, 0.012, F.col('bronzeBright'), 'gold');
    F.rod(-0.05, 2.19, 0, 0.05, 2.19, 0, 0.010, F.col('bronzeBright'), 'gold');
    F.lamp(0, 0.82, 0.14, 0.85, 7);
  }
});

/* 6. Colchian Golden-Fleece domestic wash-bench & walnut ewer stand */
FURN({
  key: 'dzagh_vardzi_common_fleece_wash_stand',
  name: 'Mountain walnut wash-trough draped with combed placer-gold sheepskin fleece',
  culture: 'dzagh-vardzi', tier: 'common', type: 'workstation', role: 'workbench', setting: 'both', job: 'mining',
  rooms: ['workshop', 'kitchen', 'cottage', 'living', 'yard'], anchor: 'floor',
  clearance: { front: 0.65 },
  materials: ['timber', 'hide', 'stone', 'gold', 'terracotta'], w: 1.24, d: 0.66, h: 0.94, variants: 2,
  build: function (F) {
    for (const sx of [-0.50, 0.50]) for (const sz of [-0.24, 0.24]) {
      F.beam(sx, 0, sz, sx * 0.92, 0.74, sz * 0.92, 0.06, 0.06, F.col('walnutDark'), 'wood');
    }
    F.box(0, 0.72, 0, 1.20, 0.14, 0.58, 0, F.col('walnutWarm'), 'wood');
    /* Draped lanolin-rich sheepskin fleece glinting with trapped placer-gold flecks */
    F.pillow(-0.12, 0.81, 0.02, 0.78, 0.07, 0.48, 0.04, F.col('fleeceCream'), 'fur', { puff: 0.4 });
    for (const [gx, gz] of [[-0.28, -0.06], [-0.08, 0.08], [0.10, -0.04]]) {
      F.ell(gx, 0.855, gz, 0.026, 0.012, 0.022, 0, F.col('fleeceGold'), 'gold');
    }
    /* Terracotta pouring pitcher + basalt riffle pebble */
    F.lathe(0.40, 0.79, 0, [[0.06, 0], [0.095, 0.06], [0.065, 0.13], [0.075, 0.15]], 0, F.col('qvevriClay'), 'terracotta', { nu: 12 });
    F.ell(0.24, 0.81, 0.10, 0.05, 0.03, 0.04, 0, F.col('basaltCharcoal'), 'stone');
  }
});
