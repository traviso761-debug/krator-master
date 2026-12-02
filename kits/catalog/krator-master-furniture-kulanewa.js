/* ======================================================================
   The Kulanewa Free-Towns (Karum-Al-Ma, Ikki-Linna & Suudme-Karum;
   kits/kulanewa/PLAN.md):
     - Tri-borough non-monarchical free-town league uniting Baltic Hanseatic
       Suurgild oak-and-amber counting houses, Assyrian karum 64-sign
       ampala-kiri clay-envelope archives, Finnic-Uralic valge-vask ("white
       copper") Uncrowned Bell covenants, Babylonian cobalt-lapis glazed
       Ishtar brick reliefs, and Suudme paktong & five-headed Uktena braziers.
     - HARD CULTURAL LAWS:
       * ZERO royal crowns — bells are flat-sheared Uncrowned Bells!
       * ZERO English prose on decals — 64-sign ampala-kiri wedge-seal grids
         and geometric Suurgild house-marks only!
       * Zero key collisions with kits/kulanewa/src/39-kl-furn.js.
       * All wall hangings obey FURN_HEM >= 1.1 m floor clearance.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('kulanewa', { name: 'The Kulanewa Free-Towns', pack: null,
  influences: 'Tallinn Suurgild Hanseatic oak & Baltic amber halls, Old Assyrian Kanesh karum clay-tablet archives, Babylonian Ishtar cobalt-glazed brick, Finnic Sampo & Kiyomizu timber cantilevers, Southeastern Uktena serpent metalwork',
  materials: 'smoked bog-oak & tarred river-pine timber, Baltic honey & cherry amber, valge-vask white-copper & paktong nickel-brass, Babylonian cobalt-lapis & turquoise glazed brick, baked ampala-kiri clay envelopes, crimson broadcloth & flax linen, beeswax',
  palette: {
    oakSmoked: 0x3b2a1e, oakHeart: 0x68482e, pineRiver: 0x8e6944, birchPale: 0xc8ad82,
    valgevask: 0xd6dcd8, paktong: 0xc4cac2, paktongShadow: 0x828a86, bronzeGilt: 0xd4a43c, ironWrought: 0x32353a,
    amberHoney: 0xd8881e, amberSun: 0xf0b236, amberCherry: 0x9e361c,
    glazeLapis: 0x1e3f7a, glazeCobalt: 0x2b589e, glazeTurquoise: 0x288c8a, glazeGold: 0xdca83a,
    clayAmpala: 0xc69868, clayBulla: 0xa47448, waxSealRed: 0x9c2824,
    clothSuurgild: 0x8e2428, clothLapis: 0x26426e, clothFlax: 0xe4dac4, clothSaffron: 0xd89e2e,
    uktenaEmerald: 0x289468, crystalCrest: 0x7ee8dc, hideLedger: 0x5c3a24, ropeTarred: 0x6e5a40,
    stoneLimestone: 0xb8b2a2, stoneGranite: 0x585a60, coalEmber: 0xe25e22, flameClear: 0xffb848
  } });
/* END PALETTE */

const KULANEWA_COMMON = {
  sym: 'uncrownedbell',
  emblem: { field: 'glazeLapis', edge: 'amberSun', band: 'clothSuurgild', disc: 'oakSmoked', ink: 'valgevask', ink2: 'amberSun' },
  wood: 'oakHeart', woodDark: 'oakSmoked', woodLight: 'birchPale', woodFam: 'wood',
  cloth: ['clothSuurgild', 'clothLapis', 'clothFlax', 'clothSaffron'], clothFam: 'cloth',
  accent: 'amberHoney', accentFam: 'gold', metal: 'paktong', metalFam: 'metal',
  clay: 'clayAmpala', clayFam: 'terracotta', stone: 'stoneLimestone', stoneFam: 'stone', rope: 'ropeTarred',
  flame: 'flameClear', ember: 'coalEmber', lampCol: 'amberSun',
  legs: 'turned', motif: 'panel', bedBase: 'box', seat: 'plank', finial: 'disc',
  hearth: 'brick', fire: 'brazier', lamp: 'lantern', rug: 'woven', screen: 'panel', store: 'barrels',
  shelfFill: 'books', rack: 'pegs', art: 'plate', art2: 'shield', statue: 'pillar', tapestry: 'stripes',
  canopy: false, board: 'slate'
};

const KULANEWA_COURT = Object.assign({}, KULANEWA_COMMON, {
  emblem: { field: 'glazeLapis', edge: 'bronzeGilt', band: 'clothSuurgild', disc: 'glazeTurquoise', ink: 'valgevask', ink2: 'amberSun' },
  wood: 'oakSmoked', woodDark: 'oakSmoked', woodLight: 'oakHeart', woodFam: 'wood',
  cloth: ['glazeLapis', 'clothSuurgild', 'clothSaffron', 'clothFlax'],
  accent: 'valgevask', accentFam: 'metal', stone: 'glazeLapis', stoneFam: 'ceramic',
  finial: 'ball', rug: 'medallion', tapestry: 'medallion', canopy: true
});

FK.set({ culture: 'kulanewa', tier: 'common', S: KULANEWA_COMMON, names: {
  bed: 'Smoked-oak Hanseatic alcove box-bed',
  bench: 'Suurgild panelled bog-oak guild bench',
  chair: 'Turned river-oak alderman\'s chair',
  stool: 'Three-legged wharf-clerk\'s stool',
  table: 'Karum oak factor\'s dining table',
  low_table: 'Tarred-pine river-barge chest-table',
  desk: 'Karum factor\'s sloped tablet-and-ledger desk',
  chest: 'Paktong-bound Baltic oak sea-chest',
  bookcase: 'Pigeonhole shelf of ampala-kiri clay envelopes',
  wall_shelves: 'Oak & pewter tankard wall-rack',
  store: 'Stamped herring casks and flax-wrapped amber bales',
  hearth: 'Glazed-tile & Reval-limestone corner stove',
  fire: 'Paktong wharf-watchman\'s brazier',
  lamp: 'Amber-paned paktong standing lantern',
  candle: 'Valge-vask pricket beeswax candlestick',
  hanging: 'Paktong ship\'s gimballed hall lantern',
  rug: 'Baltic flax-and-madder geometric runner',
  screen: 'Panelled bog-oak & linen draught screen',
  counter: 'Karum clearing-house oak & slate counter',
  workbench: 'Amber-turner & seal-cutter\'s bench',
  loom: 'Horizontal sailcloth & flax-linen treadle loom',
  rack: 'Oak cloak-rail with paktong house-mark hooks',
  ladder: 'Warehouse loft oak companionway ladder',
  board: 'Waxed birch-bark & slate wharf tally-board',
  art: 'Paktong guild house-mark escutcheon plate',
  banner: 'Uncrowned Bell covenant hall banner',
  scroll: 'Sealed ampala-kiri treaty parchment roll',
  pennants: 'Tri-borough blue, crimson & saffron wharf pennants',
  bowl: 'Turned birch & amber-rim salt bowl',
  jug: 'Valge-vask lidded flagon and beakers',
  books: 'Leather-bound naruqqum venture ledgers'
} });

FK.set({ culture: 'kulanewa', tier: 'court', S: KULANEWA_COURT, names: {
  bed: 'Alderman\'s bog-oak & crimson-broadcloth tester bed',
  throne: 'Uncrowned Syndic\'s high-backed oak & amber bench-seat',
  divan: 'Karum treaty-chamber cushioned oak settle',
  table: 'Suurgild great covenant council table',
  low_table: 'Amber-marquetry & paktong tea-and-seal table',
  desk: 'Tooka-Hoov clearing-master\'s double counting desk',
  cabinet: 'Amber-inlaid bog-oak charter & seal press',
  bookcase: 'Grand Kanesh-style clay-tablet & ledger archive',
  hearth: 'Cobalt-lapis glazed brick & limestone hall stove',
  fire: 'Bimetallic paktong & gilt-bronze syndicate brazier',
  lamp: 'Tall valge-vask & honey-amber beacon stand',
  candelabra: 'Five-branch valge-vask guildhall candelabrum',
  hanging: 'Suurgild valge-vask wheel-chandelier',
  carpet: 'Suudme lapis, turquoise & saffron treaty carpet',
  screen: 'Glazed-tile & bog-oak diplomatic screen',
  tapestry: 'Tri-borough Uncrowned Covenant wool tapestry',
  banner: 'Tooka-Hoov lapis & valge-vask clearing standard',
  frieze: 'Glazed cobalt-brick rosette & wave frieze',
  wall_rug: 'Knotted Karum syndicate emblem wall-carpet',
  scroll: 'Golden-amber-sealed river-truce charter scroll',
  painted_hanging: 'Painted sailcloth river-estuary soundings chart',
  art: 'Amber-mounted valge-vask Uncrowned Bell plaque',
  statue: 'Glazed-brick & limestone covenant boundary pillar',
  jug: 'Gilt-lined valge-vask welcome Pokal and goblets',
  bowl: 'Carved honey-amber & paktong presentation tazza'
} });

FK.set({ culture: 'kulanewa', tier: 'common', roles: 'trade', prefix: 'kulanewa_trade_', S: KULANEWA_COMMON, names: {
  forge: 'Ikki-Linna valge-vask & paktong assay hearth',
  anvil: 'White-copper bell-founder\'s horn anvil',
  trough: 'Granite river-wharf draught trough',
  stall: 'Wharf-teamster\'s tarred-oak stall',
  hayrack: 'Estuary meadow-hay wharf rack',
  display: 'Graded Baltic honey-amber & cylinder-seal display',
  armour_stand: 'Town-watch paktong brigandine & kettle-helm stand',
  weapon_rack: 'Wharf-guard halberd, boat-hook & crossbow rack',
  vat: 'Woad-indigo & madder broadcloth dye-vat',
  still: 'Spiced caraway-aquavit copper wharf still',
  bin: 'Baltic rye & malted-barley oak granary bins',
  larder: 'Smoked river-eel, herring & salt-pork larder',
  bunk: 'River-cog & warehouse-watchman\'s oak bunk',
  locker: 'Bonded Karum customs seal-locker',
  lathe: 'Amber-bead & seal-cylinder bow lathe',
  press: 'Screw seal-press for clay bullae & flax bales',
  kiln: 'Lapis-glaze brick & ampala-tablet muffle kiln',
  grindstone: 'Treadle amber-polishing & cutlery wheel',
  altar: 'Uncrowned Bell & Three-River oath stone',
  barrel: 'Branded Suurgild pitch, herring & beer casks'
} });

/* ======================================================================
   Canonical Kulanewa 64-sign ampala-kiri & Babylonian Ishtar glaze helpers
   (0 English prose, 0 royal crowns)
   ====================================================================== */
function klAmpalaGridPaint(g, W, H, bgCol, cellCol, wedgeCol, sealCol) {
  g.fillStyle = bgCol;
  g.fillRect(0, 0, W, H);
  const cols = 8, rows = 8; /* 8x8 = 64 canonical ampala-kiri syllabic/logographic signs */
  const padX = W * 0.06, padY = H * 0.07;
  const cw = (W - padX * 2) / cols, ch = (H - padY * 2) / rows;
  for (let r = 0; r < rows; r++) {
    for (let c = 0; c < cols; c++) {
      const x = padX + c * cw, y = padY + r * ch;
      g.fillStyle = cellCol;
      g.fillRect(x + 1.5, y + 1.5, cw - 3, ch - 3);
      /* Clay tablet & wedge-impression glyph inside pigeonhole */
      const idx = r * 8 + c;
      g.fillStyle = ((idx * 5 + r) % 7 === 0) ? sealCol : wedgeCol;
      const mx = x + cw * 0.5, my = y + ch * 0.5, s = Math.min(cw, ch) * 0.28;
      g.beginPath();
      g.moveTo(mx - s, my - s * 0.5);
      g.lineTo(mx + s * 0.9, my);
      g.lineTo(mx - s, my + s * 0.5);
      g.closePath();
      g.fill();
      if (idx % 3 === 0) {
        g.fillRect(mx - s * 0.2, my - s * 0.9, s * 0.32, s * 1.8);
      }
    }
  }
}

function klIshtarGlazePaint(g, W, H, lapisCol, turqCol, goldCol, creamCol) {
  g.fillStyle = lapisCol;
  g.fillRect(0, 0, W, H);
  /* Glazed brick mortar grid */
  g.strokeStyle = turqCol;
  g.lineWidth = 1;
  const rows = 12;
  for (let r = 1; r < rows; r++) {
    const y = (H * r) / rows;
    g.beginPath(); g.moveTo(0, y); g.lineTo(W, y); g.stroke();
  }
  /* Top & bottom Babylonian 12-petal glazed rosette bands */
  for (const bandY of [H * 0.12, H * 0.88]) {
    g.fillStyle = turqCol;
    g.fillRect(0, bandY - H * 0.07, W, H * 0.14);
    const nR = Math.max(3, Math.round(W / Math.max(18, H * 0.16)));
    for (let i = 0; i < nR; i++) {
      const rx = W * (i + 0.5) / nR, rr = Math.min(W / nR, H * 0.11) * 0.38;
      g.fillStyle = creamCol;
      for (let p = 0; p < 8; p++) {
        const a = (p / 8) * Math.PI * 2;
        g.beginPath();
        g.arc(rx + Math.cos(a) * rr * 0.65, bandY + Math.sin(a) * rr * 0.65, rr * 0.34, 0, Math.PI * 2);
        g.fill();
      }
      g.fillStyle = goldCol;
      g.beginPath(); g.arc(rx, bandY, rr * 0.36, 0, Math.PI * 2); g.fill();
    }
  }
  /* Central striding golden-ochre serpent-dragon / mushhushshu & stepped arch motif */
  const cx = W * 0.5, cy = H * 0.50, R = Math.min(W * 0.40, H * 0.26);
  g.strokeStyle = goldCol;
  g.lineWidth = Math.max(2.2, R * 0.14);
  g.beginPath();
  g.arc(cx, cy, R * 0.85, Math.PI, 0);
  g.lineTo(cx + R * 0.85, cy + R * 0.80);
  g.lineTo(cx - R * 0.85, cy + R * 0.80);
  g.closePath();
  g.stroke();
  /* Coiled serpent-dragon emblem within the glazed arch */
  g.strokeStyle = goldCol;
  g.lineCap = 'round';
  g.beginPath();
  g.moveTo(cx - R * 0.45, cy + R * 0.48);
  g.bezierCurveTo(cx - R * 0.10, cy + R * 0.48, cx + R * 0.35, cy + R * 0.15, cx - R * 0.05, cy - R * 0.15);
  g.quadraticCurveTo(cx - R * 0.25, cy - R * 0.38, cx + R * 0.22, cy - R * 0.45);
  g.stroke();
  g.fillStyle = creamCol;
  g.beginPath(); g.arc(cx + R * 0.24, cy - R * 0.46, R * 0.10, 0, Math.PI * 2); g.fill();
}

/* ======================================================================
   Sculpted Bespoke Masterwork Pieces (F.lathe / F.tube / F.decal)
   ====================================================================== */

/* 1. ampala-kiri 64-sign clay-envelope pigeonhole chest */
FURN({
  key: 'kulanewa_court_ampala_pigeonhole_chest',
  name: 'Karum 64-sign ampala-kiri clay-envelope pigeonhole archive chest',
  culture: 'kulanewa', tier: 'court', type: 'shelf', role: 'bookcase', setting: 'indoor', job: 'scribing',
  rooms: ['study', 'shop', 'court', 'hall', 'storage'], anchor: 'wall',
  clearance: { front: 0.75, left: 0.2, right: 0.2 },
  materials: ['timber', 'terracotta', 'metal', 'gold'], w: 1.46, d: 0.54, h: 1.82, variants: 2,
  build: function (F) {
    /* Lower paktong-strapped bog-oak strongbox base + upper 64-cell pigeonhole cabinet */
    F.box(0, 0, -0.01, 1.44, 0.56, 0.52, 0, F.col('oakSmoked'), 'wood');
    for (const sx of [-0.68, 0.0, 0.68]) {
      F.box(sx, 0.02, 0.0, 0.05, 0.52, 0.54, 0, F.col('paktong'), 'metal');
    }
    F.box(0, 0.56, 0.01, 1.46, 0.05, 0.54, 0, F.col('oakHeart'), 'wood');
    F.box(0, 0.61, -0.05, 1.40, 1.12, 0.40, 0, F.col('oakSmoked'), 'wood');
    F.box(0, 1.73, -0.03, 1.46, 0.09, 0.46, 0, F.col('oakHeart'), 'wood');
    /* 8x8 = 64-sign ampala-kiri clay-envelope pigeonhole matrix decal */
    const cBg = F.css(F.col('oakSmoked')), cCell = F.css(F.col('oakHeart')),
      cWedge = F.css(F.col('clayAmpala')), cSeal = F.css(F.col('amberHoney'));
    F.decal(0, 0.65, 0.155, 1.28, 1.02, 0, 'kl_ampala_64_' + F.variant, function (g, W, H) {
      klAmpalaGridPaint(g, W, H, cBg, cCell, cWedge, cSeal);
    }, 'terracotta');
    /* Protruding baked-clay envelopes, amber cylinder-seal rollers & wax bullae on sorting ledge */
    for (const tx of [-0.44, -0.14, 0.18, 0.46]) {
      F.box(tx, 0.585, 0.19, 0.14, 0.035, 0.11, tx * 0.2, F.col('clayAmpala'), 'terracotta');
      F.cyl(tx + 0.05, 0.605, 0.21, 0.014, 0.045, Math.PI * 0.5, F.col('amberHoney'), 'gold');
    }
  }
});

/* 2. valge-vask Uncrowned Bell covenant stand */
FURN({
  key: 'kulanewa_court_uncrowned_bell_stand',
  name: 'Ikki-Linna valge-vask Uncrowned Bell tri-borough covenant stand',
  culture: 'kulanewa', tier: 'court', type: 'monument', role: 'shrine', setting: 'both', job: 'worship',
  rooms: ['court', 'hall', 'shrine', 'civic', 'study'], anchor: 'floor',
  clearance: { front: 0.85, left: 0.4, right: 0.4 },
  materials: ['stone', 'timber', 'metal', 'gold'], w: 1.18, d: 0.82, h: 1.94, variants: 2,
  build: function (F) {
    /* Reval-limestone plinth + twin mortised bog-oak A-frame trestle posts */
    F.box(0, 0, 0, 1.14, 0.16, 0.78, 0, F.col('stoneLimestone'), 'stone');
    for (const sx of [-0.44, 0.44]) {
      F.beam(sx, 0.16, 0, sx, 1.78, 0, 0.11, 0.13, F.col('oakSmoked'), 'wood');
      F.beam(sx, 0.16, -0.28, sx, 0.88, -0.04, 0.07, 0.08, F.col('oakHeart'), 'wood');
      F.beam(sx, 0.16, 0.28, sx, 0.88, 0.04, 0.07, 0.08, F.col('oakHeart'), 'wood');
    }
    /* Heavy horizontal yoke beam — flat-topped valge-vask Uncrowned Bell (strictly 0 crown loop!) */
    F.box(0, 1.72, 0, 1.16, 0.14, 0.18, 0, F.col('oakHeart'), 'wood');
    F.box(0, 1.62, 0, 0.34, 0.10, 0.22, 0, F.col('paktong'), 'metal');
    F.lathe(0, 0.78, 0, [
      [0.36, 0.00], [0.33, 0.08], [0.24, 0.28], [0.19, 0.62], [0.18, 0.84], [0.0, 0.84]
    ], 0, F.col('valgevask'), 'metal', { nu: 20 });
    /* Amber-inlaid covenant band & suspended clapper + side paktong oath-hammer */
    F.lathe(0, 0.86, 0, [[0.345, 0], [0.335, 0.045]], 0, F.col('amberSun'), 'gold', { nu: 20 });
    F.ell(0, 0.74, 0, 0.055, 0.075, 0.055, 0, F.col('bronzeGilt'), 'gold');
    F.tube([[0.46, 1.16, 0.12], [0.46, 0.86, 0.16]], 0.014, F.col('oakHeart'), 'wood', { seg: 6 });
    F.cyl(0.46, 0.84, 0.16, 0.036, 0.09, 0, F.col('paktong'), 'metal');
  }
});

/* 3. Suurgild amber-inlaid counting table */
FURN({
  key: 'kulanewa_court_suurgild_amber_table',
  name: 'Suurgild Baltic-amber-inlaid bog-oak counting and clearing table',
  culture: 'kulanewa', tier: 'court', type: 'table', role: 'table', setting: 'indoor', job: 'customs',
  rooms: ['court', 'hall', 'study', 'shop', 'tavern'], anchor: 'floor',
  clearance: { front: 0.85, back: 0.7, left: 0.4, right: 0.4 },
  materials: ['timber', 'gold', 'metal', 'cloth', 'terracotta'], w: 1.92, d: 0.98, h: 1.08, variants: 2,
  build: function (F) {
    /* Four bulbous lathe-turned Hanseatic bog-oak legs + stretcher rails */
    for (const sx of [-0.80, 0.80]) for (const sz of [-0.36, 0.36]) {
      F.lathe(sx, 0, sz, [
        [0.065, 0], [0.05, 0.14], [0.095, 0.36], [0.055, 0.58], [0.07, 0.72]
      ], 0, F.col('oakSmoked'), 'wood', { nu: 12 });
    }
    F.box(0, 0.16, 0, 1.66, 0.06, 0.74, 0, F.col('oakHeart'), 'wood');
    F.box(0, 0.72, 0, 1.90, 0.09, 0.96, 0, F.col('oakSmoked'), 'wood');
    /* Recessed crimson-broadcloth tally cloth + Baltic honey/cherry amber marquetry border + abacus rods */
    F.box(-0.32, 0.81, 0, 0.96, 0.016, 0.74, 0, F.col('clothSuurgild'), 'cloth');
    for (const sz of [-0.41, 0.41]) {
      F.box(0, 0.812, sz, 1.76, 0.018, 0.06, 0, F.col('amberHoney'), 'gold');
    }
    for (let r = -2; r <= 2; r++) {
      const rz = r * 0.11;
      F.rod(0.28, 0.825, rz, 0.78, 0.825, rz, 0.006, F.col('paktong'), 'metal');
      for (let b = 0; b < 3; b++) {
        F.ell(0.38 + b * 0.14 + (r % 2) * 0.04, 0.825, rz, 0.022, 0.016, 0.022, 0,
          F.col((b + r) % 2 ? 'amberSun' : 'amberCherry'), 'gold');
      }
    }
    /* Valge-vask assay balance pillar & clay ampala-kiri contract tablet */
    F.rod(-0.62, 0.82, -0.22, -0.62, 1.06, -0.22, 0.012, F.col('valgevask'), 'metal');
    F.rod(-0.76, 1.04, -0.22, -0.48, 1.04, -0.22, 0.008, F.col('valgevask'), 'metal');
    F.box(-0.18, 0.825, 0.12, 0.18, 0.028, 0.14, 0.12, F.col('clayAmpala'), 'terracotta');
  }
});

/* 4. Suudme paktong & Babylonian lapis-glazed Ishtar room-screen */
FURN({
  key: 'kulanewa_court_ishtar_glazed_screen',
  name: 'Suudme paktong-framed Babylonian cobalt-lapis glazed Ishtar screen',
  culture: 'kulanewa', tier: 'court', type: 'screen', role: 'screen', setting: 'indoor',
  rooms: ['court', 'hall', 'bedroom', 'study', 'tavern'], anchor: 'floor',
  clearance: { front: 0.45, back: 0.35 },
  materials: ['ceramic', 'metal', 'timber', 'gold'], w: 1.74, d: 0.36, h: 1.78, variants: 2,
  build: function (F) {
    const panels = [[-0.56, -0.05, 0.18], [0, 0.03, 0], [0.56, -0.05, -0.18]];
    const cLap = F.css(F.col('glazeLapis')), cTurq = F.css(F.col('glazeTurquoise')),
      cGold = F.css(F.col('glazeGold')), cCream = F.css(F.col('clothFlax'));
    for (let i = 0; i < panels.length; i++) {
      const [px, pz, ry] = panels[i];
      F.box(px, 0, pz, 0.56, 0.08, 0.24, ry, F.col('oakSmoked'), 'wood');
      F.box(px, 0.08, pz, 0.54, 1.58, 0.06, ry, F.col('paktong'), 'metal');
      F.box(px, 0.13, pz, 0.46, 1.46, 0.075, ry, F.col('glazeLapis'), 'ceramic');
      /* Crenellated Babylonian stepped merlon crest in turquoise & gilt */
      for (const mx of [-0.14, 0, 0.14]) {
        F.box(px + Math.cos(ry) * mx, 1.66, pz - Math.sin(ry) * mx, 0.10, 0.10, 0.07, ry, F.col('glazeTurquoise'), 'ceramic');
      }
      if (i === 1) {
        F.decal(px, 0.16, pz + 0.042, 0.44, 1.40, ry, 'kl_ishtar_screen_' + F.variant, function (g, W, H) {
          klIshtarGlazePaint(g, W, H, cLap, cTurq, cGold, cCream);
        }, 'ceramic');
      }
    }
  }
});

/* 5. Uktena five-headed serpent bimetallic paktong & gilt brazier */
FURN({
  key: 'kulanewa_court_uktena_brazier',
  name: 'Tooka-Hoov five-headed Uktena bimetallic paktong and gilt-bronze brazier',
  culture: 'kulanewa', tier: 'court', type: 'brazier', role: 'fire', setting: 'both',
  rooms: ['court', 'hall', 'shrine', 'temple', 'tavern'], anchor: 'floor',
  clearance: { front: 0.65, left: 0.45, right: 0.45 },
  materials: ['metal', 'gold', 'stone', 'jade', 'emissive'], w: 1.02, d: 1.02, h: 1.18, variants: 2,
  build: function (F) {
    /* Pentagonal granite base + lathe-turned bimetallic paktong & gilt-bronze fire-basin */
    F.cyl(0, 0, 0, 0.42, 0.12, 0, F.col('stoneGranite'), 'stone');
    F.lathe(0, 0.12, 0, [
      [0.32, 0.00], [0.18, 0.22], [0.22, 0.38], [0.42, 0.56], [0.46, 0.68], [0.38, 0.70]
    ], 0, F.col('paktong'), 'metal', { nu: 20 });
    F.lathe(0, 0.64, 0, [[0.45, 0], [0.47, 0.05]], 0, F.col('bronzeGilt'), 'gold', { nu: 20 });
    F.ell(0, 0.76, 0, 0.34, 0.07, 0.34, 0, F.col('coalEmber'), 'glow');
    /* Five outward-arching horned Uktena serpent protomes with glowing ulunsuti forehead crystals */
    for (let k = 0; k < 5; k++) {
      const a = (k / 5) * F.TAU, ca = Math.cos(a), sa = Math.sin(a);
      F.tube([
        [ca * 0.36, 0.66, sa * 0.36],
        [ca * 0.48, 0.86, sa * 0.48],
        [ca * 0.42, 1.06, sa * 0.42],
        [ca * 0.49, 1.12, sa * 0.49]
      ], 0.032, F.col(k % 2 ? 'paktong' : 'bronzeGilt'), k % 2 ? 'metal' : 'gold', { seg: 8 });
      /* Twin swept horns + luminous crystal brow cabochon */
      F.ell(ca * 0.46, 1.14, sa * 0.46, 0.022, 0.022, 0.022, a, F.col('crystalCrest'), 'glow');
      F.ell(ca * 0.40, 0.96, sa * 0.40, 0.024, 0.024, 0.024, a, F.col('uktenaEmerald'), 'jade');
    }
    F.lamp(0, 0.88, 0, 1.0, 8);
  }
});

/* 6. Karum wharf strongbox-bench with amber studs & clay seal-tags */
FURN({
  key: 'kulanewa_common_karum_bale_bench',
  name: 'Karum tarred-oak wharf strongbox-bench with Baltic amber studs',
  culture: 'kulanewa', tier: 'common', type: 'bench', role: 'bench', setting: 'both',
  rooms: ['hall', 'shop', 'tavern', 'living', 'cottage', 'storage'], anchor: 'floor',
  clearance: { front: 0.6 },
  materials: ['timber', 'metal', 'gold', 'cloth', 'terracotta'], w: 1.54, d: 0.56, h: 0.62, variants: 2,
  build: function (F) {
    F.box(0, 0, 0, 1.50, 0.44, 0.52, 0, F.col('oakSmoked'), 'wood');
    F.box(0, 0.44, 0, 1.54, 0.05, 0.56, 0, F.col('oakHeart'), 'wood');
    for (const sx of [-0.62, 0, 0.62]) {
      F.box(sx, 0.02, 0, 0.045, 0.43, 0.54, 0, F.col('paktong'), 'metal');
      F.ell(sx, 0.26, 0.275, 0.022, 0.022, 0.012, 0, F.col('amberSun'), 'gold');
    }
    F.pillow(0, 0.52, 0, 1.36, 0.08, 0.46, 0, F.col(F.variant ? 'clothLapis' : 'clothSuurgild'), 'cloth', { puff: 0.3 });
    /* Hanging clay bulla seal-tag on front hasp */
    F.cyl(0.18, 0.22, 0.278, 0.032, 0.016, Math.PI * 0.5, F.col('clayBulla'), 'terracotta');
  }
});
