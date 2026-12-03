/* ======================================================================
   Fleet-Born (cFlīt-qBōn, 16 pieces) & Shore-Kin (8 pieces) Masterwork
   Catalog Furniture (24 pieces total):
     - Fleet-Born ('fleet-born', 16): Pelagic Ark-Fleet & Deep-Ward
       fittings — whale-rib hammock berths, gimbaled paktong saloon tables,
       vertebra & ray-hide deck stools, Chain-Syndic whalebone chairs,
       catechu & paktong-wave-scale sea chests, kelp & smoked-roe larder
       casks, gimbaled whale-oil galley stoves, sawn-nephrite weight &
       harpoon racks, trench-pilot bathymetric chart & knotted-token tally
       desks, sève-bleue & golden sea-byssus ward screens, brucite
       marine-soap post-dive soak-tubs, frost-coral & clickporpoise ward
       shrines, 7-bar sawn-nephrite & phonolite syzygy lithophones,
       gimbaled frost-coral storm lamps, paktong assay & smelt benches,
       and signal-flag-patchwork clan banners.
     - Shore-Kin ('shore-kin', 8): Arch Half-Diver & Hinterland Client
       Village fittings — steamed mangrove & pandan sleeping platforms,
       Agathis kauri spar-offcut trestle tables, mangrove-knee byssus
       stools, catechu & kauri-gum sea chests, sill-pan salted-mullet jar
       racks, serpentinite & kauri-pitch hearths, golden sea-byssus
       combing & reeling benches, and Arch paktong customs tally desks.
   HARD CULTURAL LAWS:
     - 0% FERROUS IRON / STEEL (0 rust, 0 wrought iron): 100% silvery
       paktong (Cu-Ni-Zn), bronze, sawn green nephrite (Fleet-Born only;
       0 Crookshore nephrite on hinterland Shore-Kin pieces), whalebone,
       ray-hide / sharkskin, frost-coral, catechu, sève-bleue, & sea-byssus.
     - 0 ENGLISH PROSE ON DECALS: Unwritten at sea — recorded on knotted
       catechu-cord, sea-bone, paktong 3-ring & byssus token boards!
     - Wall hangings obey FURN_HEM >= 1.1 m floor clearance.
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('fleet-born', { name: 'The Fleet-Born (cFlīt-qBōn)', pack: null,
  influences: 'Polynesian / Bajau / Micronesian pelagic twin-hulled arks, Haida-scale whalebone & drift-cypress joinery, Ming/Canton silvery paktong (Cu-Ni-Zn) marine hardware, Maori sawn green nephrite, and Deep-Ward Lost-City brucite & frost-coral dive craft',
  materials: 'brushed silvery paktong, paktong wave-scale plate, sawn green nephrite & dark phonolite, dense sperm-whale jawbone & baleen, drift-teak & red cypress, catechu sailcloth, sève-bleue indigo batik, golden sea-byssus, oiled bull-kelp skin, bruised-indigo stingray & shark hide, brucite marine-soap, luminescent cyan frost-coral',
  palette: {
    paktong: 0xd4dcdf, paktongBright: 0xe6edf0, paktongDark: 0x8b959a, waveScale: 0xb8c4c9,
    bronze: 0xa87e40,
    nephrite: 0x267954, nephritePale: 0x4ca37a, nephriteDark: 0x184b35, phonolite: 0x3b434a,
    driftTeak: 0x76563b, driftDark: 0x493322, redCypress: 0x8c4732, cypressPale: 0xb57c58,
    whalebone: 0xe7dfd0, boneAged: 0xc8bda8, baleenDark: 0x262428, nacre: 0xf1ece4,
    catechuCloth: 0x9c3426, seveBleue: 0x245672, signalPatch: 0xd47b2c,
    seaByssus: 0xd6a63e, byssusGold: 0xe8c05c, kelpOilskin: 0x394a34,
    rayHide: 0x3d3552, sharkHide: 0x6e7378, coirRope: 0xb6955e,
    serpentinite: 0x385244, tuffBrick: 0x7c6e62, bruciteSoap: 0xe4dfd2,
    frostCoral: 0x78e8e2, coralWhite: 0xdcf4f2, coralGlow: 0x56f2ea, lampGlow: 0xffc266, emberGlow: 0xf46e28,
    roeSmoked: 0xb44c2e
  } });

FURN_CULTURE('shore-kin', { name: 'Shore-Kin', pack: null,
  influences: 'Four-strand Arch coastal creole (Low-Ria flood-socle stilt joinery, Eternian Farside limewash & brucite screens, Hueru-Kuran sharkskin & whale-craft, and Fleet-Born silvery paktong & sea-byssus workshops)',
  materials: 'Agathis kauri & Araucaria spar timber, steamed & tarred mangrove knees, ohia hardwood, green serpentinite, red laterite, brucite travertine, pumice, plaited pandanus, Melaleuca paperbark, catechu sailcloth, golden sea-byssus, silvery paktong, bronze, turbo-shell nacre, kauri-gum pitch',
  palette: {
    paktong: 0xd5dde0, paktongBright: 0xe7eef1, paktongDark: 0x8c969b, waveScale: 0xb9c5ca,
    bronze: 0xa67a3e,
    araucaria: 0x8a6443, kauri: 0xa87f52, mangrove: 0x5b3f2e, tarMangrove: 0x2b221d, ohia: 0x6e3528,
    serpentinite: 0x3b5847, laterite: 0x9c472c, brucite: 0xe5dfd0, pumice: 0xc4bdb0,
    terracotta: 0xbe5636, verdigrisGlaze: 0x4c947e, kauriGum: 0xc98428, bitumen: 0x1e1c1a,
    catechuCloth: 0x8e3526, seveBleue: 0x2a5c78, seaByssus: 0xd8ad48, byssusGold: 0xebc462,
    kelpOilskin: 0x3c4d36, pandanus: 0xc2ab78, paperbark: 0xd8ccb8, coirRope: 0xb89860,
    rayHide: 0x423a56, sharkHide: 0x948d7e, shellNacre: 0xf0ebe2, coralWhite: 0xdef2f0, frostCoral: 0x76e4de,
    saltWhite: 0xf4f1ea, emberGlow: 0xf26c26, lampGlow: 0xffc260
  } });
/* END PALETTE */

/* Deterministic pure-canvas knotted catechu / paktong 3-ring / bone / byssus token-board painter (0 English!). */
function fbFurn_paintKnotTally(bgCss, borderCss, cordCss, ringCss, jadeCss, byssusCss, cords, variant) {
  return function (ctx, W, H) {
    ctx.fillStyle = bgCss;
    ctx.fillRect(0, 0, W, H);
    const pad = Math.max(3, Math.min(W, H) * 0.07);
    ctx.strokeStyle = borderCss;
    ctx.lineWidth = Math.max(2, Math.min(W, H) * 0.045);
    ctx.strokeRect(pad, pad, W - pad * 2, H - pad * 2);

    /* Top interlocked three-ring cFlīt-qBōn / Arch covenant header bar */
    const barY = pad + H * 0.14;
    ctx.strokeStyle = byssusCss;
    ctx.lineWidth = Math.max(2, H * 0.025);
    ctx.beginPath();
    ctx.moveTo(pad * 1.6, barY);
    ctx.lineTo(W - pad * 1.6, barY);
    ctx.stroke();

    const rRing = Math.max(4, Math.min(W, H) * 0.068);
    for (let k = -1; k <= 1; k++) {
      ctx.strokeStyle = k === 0 ? jadeCss : ringCss;
      ctx.lineWidth = Math.max(1.8, rRing * 0.28);
      ctx.beginPath();
      ctx.arc(W * 0.5 + k * rRing * 1.25, barY, rRing, 0, Math.PI * 2);
      ctx.stroke();
    }

    /* Hanging knotted catechu & byssus tally cords with paktong rings and bone/jade beads */
    const n = Math.max(3, cords || 6);
    const spanW = W - pad * 3.2;
    for (let i = 0; i < n; i++) {
      const cx = pad * 1.6 + (i + 0.5) * (spanW / n);
      const y0 = barY + rRing * 1.05;
      const y1 = H - pad * 1.5 - ((i + variant) % 3) * (H * 0.07);
      ctx.strokeStyle = i % 3 === 1 ? byssusCss : cordCss;
      ctx.lineWidth = Math.max(1.6, W * 0.016);
      ctx.beginPath();
      ctx.moveTo(cx, y0);
      ctx.lineTo(cx, y1);
      ctx.stroke();

      const knots = 2 + ((i * 3 + variant) % 4);
      for (let j = 1; j <= knots; j++) {
        const ky = y0 + (y1 - y0) * (j / (knots + 0.7));
        const kr = Math.max(2.2, Math.min(W, H) * 0.028);
        if ((i + j) % 3 === 0) {
          ctx.strokeStyle = ringCss;
          ctx.lineWidth = Math.max(1.4, kr * 0.45);
          ctx.beginPath();
          ctx.arc(cx, ky, kr * 1.15, 0, Math.PI * 2);
          ctx.stroke();
        } else {
          ctx.fillStyle = (i + j) % 2 === 0 ? jadeCss : cordCss;
          ctx.beginPath();
          ctx.arc(cx, ky, kr, 0, Math.PI * 2);
          ctx.fill();
        }
      }
    }
  };
}

/* Signal-flag-patchwork & three-ring storm-semaphore banner painter (0 English!). */
function fbFurn_paintSignalBanner(catechuCss, bleueCss, signalCss, byssusCss, paktongCss, jadeCss) {
  return function (ctx, W, H) {
    ctx.fillStyle = bleueCss;
    ctx.fillRect(0, 0, W, H);
    const cols = 3, rows = 4;
    const cw = W / cols, ch = (H * 0.72) / rows;
    const swatches = [catechuCss, signalCss, bleueCss, byssusCss];
    for (let r = 0; r < rows; r++) {
      for (let c = 0; c < cols; c++) {
        ctx.fillStyle = swatches[(r * 2 + c) % swatches.length];
        ctx.fillRect(c * cw + 2, r * ch + 2, cw - 4, ch - 4);
        if ((r + c) % 2 === 0) {
          ctx.fillStyle = swatches[(r + c + 1) % swatches.length];
          ctx.beginPath();
          ctx.moveTo(c * cw + 4, r * ch + 4);
          ctx.lineTo((c + 1) * cw - 4, r * ch + 4);
          ctx.lineTo(c * cw + 4, (r + 1) * ch - 4);
          ctx.closePath();
          ctx.fill();
        }
      }
    }
    /* Catechu three-ring lower border band */
    const by = H * 0.72;
    ctx.fillStyle = catechuCss;
    ctx.fillRect(0, by, W, H - by);
    ctx.strokeStyle = byssusCss;
    ctx.lineWidth = Math.max(2, H * 0.018);
    ctx.strokeRect(4, 4, W - 8, H - 8);
    const rr = Math.min(W * 0.13, (H - by) * 0.30);
    const cy = by + (H - by) * 0.5;
    for (let k = -1; k <= 1; k++) {
      ctx.strokeStyle = k === 0 ? jadeCss : paktongCss;
      ctx.lineWidth = Math.max(2.2, rr * 0.28);
      ctx.beginPath();
      ctx.arc(W * 0.5 + k * rr * 1.32, cy, rr, 0, Math.PI * 2);
      ctx.stroke();
    }
  };
}

/* ================================================================ 1. FLEET-BORN MASTERWORK FURNITURE (16) */

/* 1. Curved Whale-Rib & Catechu Slung Double Hammock Berth */
FURN({
  key: 'fb_whale_rib_hammock_berth', name: 'Whale-Rib and Catechu Slung Hammock Berth',
  culture: 'fleet-born', tier: 'common', type: 'bed', role: 'bunk',
  setting: 'indoor', rooms: ['bedroom', 'dormitory', 'barracks', 'cottage', 'fb_ark_cabin'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'bone', 'metal', 'cloth', 'rope'],
  w: 2.08, d: 1.02, h: 1.76, variants: 2, variantNames: ['catechu-ward', 'seve-bleue-pilot'],
  build: function (F) {
    const mainCloth = F.variant === 0 ? F.col('catechuCloth') : F.col('seveBleue');
    const trimCloth = F.variant === 0 ? F.col('seveBleue') : F.col('seaByssus');
    /* Drift-teak deck sole runners & paktong heel-cups */
    for (const sx of [-0.92, 0.92]) {
      F.box(sx, 0, 0, 0.14, 0.07, 0.94, 0, F.col('driftDark'), 'wood');
      for (const sz of [-0.38, 0.38]) {
        F.lathe(sx, 0.07, sz, [[0.052, 0], [0.048, 0.08], [0.056, 0.14]], 0, F.col('paktong'), 'metal', { nu: 10 });
        /* Sweeping sperm-whale rib A-frame arch */
        F.tube([
          [sx, 0.18, sz],
          [sx * 0.98, 0.76, sz * 1.08],
          [sx * 0.94, 1.34, sz * 0.72],
          [sx * 0.90, 1.70, 0]
        ], (t) => 0.042 - 0.012 * t, F.col('whalebone'), 'bone', { seg: 8 });
      }
      F.lathe(sx * 0.90, 1.64, 0, [[0.055, 0], [0.062, 0.05], [0.042, 0.11]], 0, F.col('paktongBright'), 'metal', { nu: 10 });
    }
    /* Longitudinal paktong ridge-bar & drift-teak stretcher */
    F.rod(-0.84, 1.70, 0, 0.84, 1.70, 0, 0.024, F.col('paktong'), 'metal');
    F.box(0, 0.10, -0.40, 1.76, 0.06, 0.08, 0, F.col('driftTeak'), 'wood');

    /* Lower & upper catenary slung sea-hammocks */
    for (const [hy, cl] of [[0.52, mainCloth], [1.22, trimCloth]]) {
      const steps = 9;
      for (let i = 0; i < steps; i++) {
        const u0 = -0.68 + (1.36 * i) / steps, u1 = -0.68 + (1.36 * (i + 1)) / steps;
        const xm = (u0 + u1) * 0.5;
        const sag = 0.09 * (1 - (xm / 0.70) * (xm / 0.70));
        F.box(xm, hy - sag, 0, (1.36 / steps) + 0.012, 0.045, 0.66 - 0.08 * (xm * xm), 0, cl, 'cloth');
      }
      /* Spreader battens & braided coir clew-lines to paktong gimbal rings */
      for (const sx of [-1, 1]) {
        F.box(sx * 0.70, hy + 0.01, 0, 0.04, 0.035, 0.58, 0, F.col('redCypress'), 'wood');
        for (const sz of [-0.22, 0, 0.22]) {
          F.rod(sx * 0.70, hy + 0.025, sz, sx * 0.90, hy + 0.16, 0, 0.010, F.col('coirRope'), 'rope');
        }
        F.cyl(sx * 0.90, hy + 0.14, 0, 0.036, 0.03, 0, F.col('paktongDark'), 'metal');
      }
      F.bolster(-0.52, hy + 0.05, 0, 0.48, 0.075, Math.PI / 2, F.col('seaByssus'), 'cloth');
    }
  }
});

/* 2. Gimbaled Paktong & Sawn-Nephrite Ark Saloon Table */
FURN({
  key: 'fb_gimbaled_paktong_saloon_table', name: 'Gimbaled Paktong and Nephrite Saloon Table',
  culture: 'fleet-born', tier: 'court', type: 'table',
  setting: 'indoor', rooms: ['hall', 'tavern', 'living', 'study', 'fb_ward_moot', 'fb_ark_cabin'],
  anchor: 'floor', clearance: { front: 0.55, back: 0.55 },
  materials: ['jade', 'metal', 'timber', 'bone'],
  w: 1.76, d: 1.04, h: 0.78, variants: 2, variantNames: ['drift-teak', 'red-cypress'],
  build: function (F) {
    const topWood = F.variant === 0 ? F.col('driftTeak') : F.col('redCypress');
    /* Heavy sawn green-nephrite ballast base ring & four whale-rib feet */
    F.lathe(0, 0, 0, [[0.38, 0], [0.40, 0.06], [0.32, 0.12], [0.20, 0.18]], 0, F.col('nephrite'), 'jade', { nu: 16 });
    for (let i = 0; i < 4; i++) {
      const a = (i + 0.5) * (F.TAU / 4);
      F.tube([
        [Math.cos(a) * 0.18, 0.16, Math.sin(a) * 0.16],
        [Math.cos(a) * 0.46, 0.08, Math.sin(a) * 0.34],
        [Math.cos(a) * 0.58, 0.02, Math.sin(a) * 0.40]
      ], (t) => 0.040 - 0.010 * t, F.col('whalebone'), 'bone', { seg: 8 });
      F.tube([
        [Math.cos(a) * 0.22, 0.20, Math.sin(a) * 0.18],
        [Math.cos(a) * 0.48, 0.54, Math.sin(a) * 0.30],
        [Math.cos(a) * 0.62, 0.68, Math.sin(a) * 0.36]
      ], 0.022, F.col('paktong'), 'metal', { seg: 8 });
    }
    /* Central paktong cardan column & concentric gimbal ring */
    F.lathe(0, 0.18, 0, [[0.11, 0], [0.075, 0.16], [0.095, 0.32], [0.07, 0.48]], 0, F.col('paktong'), 'metal', { nu: 14 });
    const ringPts = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU;
      ringPts.push([Math.cos(a) * 0.34, 0.52 + 0.03 * Math.sin(a * 2), Math.sin(a) * 0.26]);
    }
    F.tube(ringPts, 0.018, F.col('paktongBright'), 'metal', { seg: 8 });

    /* Drift-teak mess tabletop with sea-fiddle storm rails & paktong corner knees */
    F.box(0, 0.67, 0, 1.68, 0.055, 0.96, 0, topWood, 'plank');
    for (const sz of [-0.47, 0.47]) F.box(0, 0.725, sz, 1.72, 0.042, 0.036, 0, F.col('driftDark'), 'wood');
    for (const sx of [-0.84, 0.84]) F.box(sx, 0.725, 0, 0.036, 0.042, 0.90, 0, F.col('driftDark'), 'wood');
    for (const sx of [-0.83, 0.83]) for (const sz of [-0.46, 0.46]) {
      F.box(sx, 0.68, sz, 0.09, 0.092, 0.09, 0, F.col('waveScale'), 'metal');
    }
    /* Inlaid 3-ring paktong & nephrite centre compass medallion (stepped >= 3 mm proud) */
    F.cyl(0, 0.728, 0, 0.16, 0.010, 0, F.col('paktongBright'), 'metal');
    F.cyl(0, 0.739, 0, 0.10, 0.008, 0, F.col('nephritePale'), 'jade');
  }
});

/* 3. Turned Whale-Vertebra & Stingray-Hide Deck Stool */
FURN({
  key: 'fb_vertebra_rayhide_deck_stool', name: 'Whale-Vertebra and Stingray-Hide Deck Stool',
  culture: 'fleet-born', tier: 'common', type: 'seating',
  setting: 'both', rooms: ['hall', 'tavern', 'living', 'study', 'workshop', 'fb_ward_moot', 'fb_ark_cabin'],
  anchor: 'floor', clearance: { front: 0.40 },
  materials: ['bone', 'metal', 'skin', 'cloth', 'rope'],
  w: 0.56, d: 0.56, h: 0.48, variants: 1,
  build: function (F) {
    /* Sculpted hourglass cetacean vertebra spool */
    F.lathe(0, 0, 0, [
      [0.23, 0], [0.24, 0.04], [0.16, 0.12], [0.13, 0.20], [0.17, 0.29], [0.23, 0.36]
    ], 0, F.col('whalebone'), 'bone', { nu: 14, lobes: { n: 6, amp: 0.06, ph: 0 } });
    /* Six exterior paktong turnbuckle lashing rods */
    for (let i = 0; i < 6; i++) {
      const a = (i / 6) * F.TAU;
      F.rod(Math.cos(a) * 0.21, 0.03, Math.sin(a) * 0.21, Math.cos(a) * 0.21, 0.36, Math.sin(a) * 0.21, 0.010, F.col('paktong'), 'metal');
    }
    F.lathe(0, 0.36, 0, [[0.235, 0], [0.245, 0.03], [0.22, 0.055]], 0, F.col('coirRope'), 'rope', { nu: 14 });
    /* Bruised-indigo stingray-hide drum cushion w/ golden byssus piping */
    F.pillow(0, 0.435, 0, 0.44, 0.085, 0.44, 0, F.col('rayHide'), 'skin');
    F.cyl(0, 0.468, 0, 0.048, 0.012, 0, F.col('seaByssus'), 'cloth');
  }
});

/* 4. Chain-Syndic Whale-Jawbone & Paktong Three-Ring Chair */
FURN({
  key: 'fb_chain_syndic_whalebone_chair', name: 'Chain-Syndic Whalebone and Paktong Chair',
  culture: 'fleet-born', tier: 'court', type: 'chair', role: 'throne',
  setting: 'indoor', rooms: ['hall', 'audience', 'study', 'shrine', 'fb_ward_moot'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'bone', 'metal', 'jade', 'cloth'],
  w: 0.88, d: 0.82, h: 1.38, variants: 1,
  build: function (F) {
    /* Drift-teak box-stretcher base shod in paktong */
    for (const sx of [-0.34, 0.34]) for (const sz of [-0.30, 0.30]) {
      F.lathe(sx, 0, sz, [[0.048, 0], [0.038, 0.08], [0.044, 0.24], [0.050, 0.42]], 0, F.col('driftTeak'), 'wood', { nu: 10 });
      F.cyl(sx, 0, sz, 0.054, 0.04, 0, F.col('paktong'), 'metal');
    }
    F.box(0, 0.16, -0.30, 0.62, 0.05, 0.05, 0, F.col('driftDark'), 'wood');
    F.box(0, 0.16, 0.30, 0.62, 0.05, 0.05, 0, F.col('driftDark'), 'wood');
    F.box(0, 0.42, 0, 0.76, 0.06, 0.68, 0, F.col('driftTeak'), 'plank');
    F.pillow(0, 0.50, 0.02, 0.68, 0.09, 0.58, 0, F.col('seveBleue'), 'cloth');

    /* Sweeping curved sperm-whale jawbone back arch & baleen armrests */
    for (const sx of [-1, 1]) {
      F.tube([
        [sx * 0.35, 0.44, -0.28],
        [sx * 0.39, 0.84, -0.33],
        [sx * 0.31, 1.18, -0.30],
        [sx * 0.12, 1.34, -0.26]
      ], (t) => 0.042 - 0.012 * t, F.col('whalebone'), 'bone', { seg: 8 });
      F.tube([
        [sx * 0.36, 0.68, -0.28],
        [sx * 0.38, 0.69, 0.04],
        [sx * 0.35, 0.62, 0.28]
      ], 0.028, F.col('baleenDark'), 'bone', { seg: 8 });
      F.rod(sx * 0.35, 0.46, 0.24, sx * 0.35, 0.62, 0.24, 0.022, F.col('paktong'), 'metal');
    }
    /* Backrest panel in catechu three-ring cloth + interlocked paktong/nephrite crest */
    F.box(0, 0.60, -0.30, 0.58, 0.54, 0.04, 0, F.col('catechuCloth'), 'cloth');
    for (const [rx, rc, rf] of [[-0.12, 'paktongBright', 'metal'], [0, 'nephrite', 'jade'], [0.12, 'paktongBright', 'metal']]) {
      F.cyl(rx, 1.24, -0.27, 0.075, 0.028, Math.PI / 2, F.col(rc), rf);
    }
  }
});

/* 5. Cambered Drift-Teak & Paktong Wave-Scale Ark Sea Chest */
FURN({
  key: 'fb_catechu_paktong_ark_sea_chest', name: 'Paktong Wave-Scale and Drift-Teak Ark Sea-Chest',
  culture: 'fleet-born', tier: 'common', type: 'storage', role: 'chest',
  setting: 'indoor', rooms: ['bedroom', 'dormitory', 'cottage', 'hall', 'store', 'fb_ark_cabin', 'fb_ward_moot'],
  anchor: 'floor', clearance: { front: 0.50 },
  materials: ['timber', 'metal', 'jade', 'rope', 'cloth'],
  w: 1.28, d: 0.64, h: 0.68, variants: 2, variantNames: ['wave-scale-straps', 'catechu-panel'],
  build: function (F) {
    /* Tumbled-home cambered sea-chest body on raised deck skids */
    for (const sx of [-0.48, 0.48]) F.box(sx, 0, 0, 0.14, 0.07, 0.58, 0, F.col('driftDark'), 'wood');
    F.frustum(0, 0.07, 0, 0.30, 0.28, 0.44, 0, F.col('driftTeak'), 'wood', 4);
    F.box(0, 0.08, 0, 1.20, 0.43, 0.56, 0, F.variant === 0 ? F.col('driftTeak') : F.col('redCypress'), 'plank');
    /* Cambered water-shedding lid & paktong wave-scale binding straps */
    F.box(0, 0.51, 0, 1.24, 0.09, 0.60, 0, F.col('driftDark'), 'wood');
    F.box(0, 0.60, 0, 1.14, 0.055, 0.48, 0, F.col('redCypress'), 'plank');
    for (const sx of [-0.44, 0, 0.44]) {
      F.box(sx, 0.075, 0, 0.065, 0.59, 0.612, 0, F.col('waveScale'), 'metal');
    }
    /* Sawn-nephrite & paktong non-ferrous lock plate + knotted tally plaque */
    F.box(0, 0.34, 0.292, 0.16, 0.16, 0.026, 0, F.col('nephrite'), 'jade');
    F.cyl(0, 0.40, 0.308, 0.036, 0.022, Math.PI / 2, F.col('paktongBright'), 'metal');
    F.decal(-0.22, 0.18, 0.286, 0.26, 0.24, 0, 'fb_chest_tally_' + F.variant,
      fbFurn_paintKnotTally(F.css(F.col('baleenDark')), F.css(F.col('paktong')), F.css(F.col('catechuCloth')),
        F.css(F.col('paktongBright')), F.css(F.col('nephritePale')), F.css(F.col('seaByssus')), 4, F.variant), 'cloth');
    /* Braided coir rope beckets at ends */
    for (const sx of [-1, 1]) {
      F.tube([
        [sx * 0.605, 0.36, -0.12],
        [sx * 0.635, 0.26, 0],
        [sx * 0.605, 0.36, 0.12]
      ], 0.016, F.col('coirRope'), 'rope', { seg: 8 });
    }
  }
});

/* 6. Brined Roe, Landkelp & Bull-Kelp Freshwater Larder Rack */
FURN({
  key: 'fb_kelp_cured_roe_larder_cask', name: 'Brined Roe Casks and Kelp-Bladder Larder Rack',
  culture: 'fleet-born', tier: 'common', type: 'storage', role: 'store',
  setting: 'both', rooms: ['kitchen', 'store', 'cottage', 'living', 'shop', 'fb_ark_cabin', 'fb_smelt_hold'],
  anchor: 'floor', clearance: { front: 0.50 },
  materials: ['timber', 'metal', 'jade', 'cloth', 'food', 'rope'],
  w: 1.24, d: 0.62, h: 1.18, variants: 1,
  build: function (F) {
    /* Braced drift-teak sea-cradle */
    for (const sx of [-0.54, 0.54]) {
      F.box(sx, 0, 0, 0.09, 1.12, 0.54, 0, F.col('driftDark'), 'wood');
    }
    F.box(0, 0.12, 0, 1.04, 0.06, 0.48, 0, F.col('driftTeak'), 'plank');
    F.box(0, 0.72, 0, 1.04, 0.055, 0.46, 0, F.col('driftTeak'), 'plank');
    F.rod(-0.54, 1.08, 0, 0.54, 1.08, 0, 0.022, F.col('paktong'), 'metal');

    /* Two coopered red-cypress brine casks hooped in paktong w/ nephrite bung stones */
    for (const cx of [-0.26, 0.26]) {
      F.lathe(cx, 0.18, 0, [
        [0.16, 0], [0.21, 0.12], [0.22, 0.26], [0.20, 0.40], [0.16, 0.48]
      ], 0, F.col('redCypress'), 'wood', { nu: 14 });
      for (const hy of [0.24, 0.54]) {
        F.lathe(cx, hy, 0, [[0.214, 0], [0.218, 0.022], [0.214, 0.036]], 0, F.col('paktong'), 'metal', { nu: 14 });
      }
      F.cyl(cx, 0.662, 0, 0.055, 0.032, 0, F.col('nephrite'), 'jade');
    }
    /* Upper shelf: oiled bull-kelp freshwater bladders & smoked pelagic roe slabs */
    for (const bx of [-0.32, 0.0]) {
      F.ell(bx, 0.90, 0.02, 0.12, 0.13, 0.11, 0, F.col('kelpOilskin'), 'cloth');
      F.cyl(bx, 1.02, 0.02, 0.026, 0.05, 0, F.col('paktongBright'), 'metal');
      F.rod(bx, 1.05, 0.02, bx, 1.09, 0, 0.010, F.col('coirRope'), 'rope');
    }
    for (let k = 0; k < 3; k++) {
      F.box(0.32, 0.78 + k * 0.055, 0, 0.24, 0.048, 0.30, 0.08 * k, F.col('roeSmoked'), 'food');
    }
  }
});

/* 7. Gimbaled Paktong & Serpentinite Whale-Oil Galley Stove */
FURN({
  key: 'fb_gimbaled_whaleoil_galley_stove', name: 'Gimbaled Paktong and Tuff Whale-Oil Galley Stove',
  culture: 'fleet-born', tier: 'common', type: 'stove', role: 'hearth',
  setting: 'both', rooms: ['kitchen', 'cottage', 'living', 'hall', 'workshop', 'smithy', 'fb_ark_cabin', 'fb_smelt_hold'],
  anchor: 'floor', clearance: { front: 0.65 },
  materials: ['stone', 'metal', 'bronze', 'bone', 'emissive'],
  w: 1.16, d: 0.86, h: 1.32, variants: 1,
  build: function (F) {
    /* Serpentinite & fire-tuff deck coaming sandbox */
    F.box(0, 0, 0, 1.12, 0.14, 0.82, 0, F.col('serpentinite'), 'stone');
    F.box(0, 0.14, 0, 0.98, 0.06, 0.68, 0, F.col('tuffBrick'), 'stone');
    /* Twin paktong trunnion standards */
    for (const sx of [-0.44, 0.44]) {
      F.box(sx, 0.20, 0, 0.08, 0.56, 0.12, 0, F.col('paktongDark'), 'metal');
      F.cyl(sx, 0.66, 0, 0.052, 0.04, Math.PI / 2, F.col('paktongBright'), 'metal');
    }
    /* Gimbaled cylindrical paktong & bronze firebox + glowing whale-oil burner */
    F.lathe(0, 0.28, 0, [
      [0.28, 0], [0.34, 0.10], [0.35, 0.32], [0.32, 0.46]
    ], 0, F.col('paktong'), 'metal', { nu: 16 });
    F.box(0, 0.42, 0.33, 0.22, 0.14, 0.05, 0, F.col('emberGlow'), 'glow');
    /* Turned bronze broth kettle in anti-roll sea-ring + hooded paktong flue */
    F.lathe(0, 0.74, 0, [[0.20, 0], [0.25, 0.09], [0.22, 0.20], [0.16, 0.24]], 0, F.col('bronze'), 'bronze', { nu: 14 });
    F.cone(0, 0.98, -0.10, 0.26, 0.16, 0, F.col('paktongDark'), 'metal');
    F.cyl(0, 1.14, -0.10, 0.085, 0.18, 0, F.col('paktong'), 'metal');
    /* Whalebone utensil rail across front */
    F.rod(-0.42, 0.70, 0.36, 0.42, 0.70, 0.36, 0.014, F.col('whalebone'), 'bone');
    F.lamp(0, 0.52, 0.36, 1.05, 7.5);
  }
});

/* 8. Sawn-Nephrite Jettison Weight, Goggle & Paktong Harpoon Rack */
FURN({
  key: 'fb_nephrite_weight_harpoon_rack', name: 'Nephrite Dive-Weight and Paktong Harpoon Rack',
  culture: 'fleet-born', tier: 'common', type: 'rack',
  setting: 'indoor', rooms: ['barracks', 'armoury', 'bedroom', 'dormitory', 'workshop', 'store', 'guard', 'fb_ark_cabin', 'fb_dive_locker'],
  anchor: 'wall', clearance: { front: 0.50 },
  materials: ['timber', 'jade', 'metal', 'bone', 'rope'],
  w: 1.46, d: 0.44, h: 1.84, variants: 1,
  build: function (F) {
    /* Flush drift-teak wall backboard (back at z = -0.215, inside -d/2 = -0.22) */
    F.box(0, 0.10, -0.185, 1.40, 1.62, 0.06, 0, F.col('driftDark'), 'wood');
    for (const sx of [-0.66, 0.66]) {
      F.box(sx, 0, -0.01, 0.07, 1.74, 0.38, 0, F.col('driftTeak'), 'wood');
    }
    F.box(0, 0.16, 0.01, 1.30, 0.06, 0.34, 0, F.col('driftTeak'), 'plank');
    F.box(0, 0.88, -0.02, 1.30, 0.05, 0.28, 0, F.col('redCypress'), 'plank');
    F.box(0, 1.56, -0.04, 1.34, 0.06, 0.24, 0, F.col('paktongDark'), 'metal');

    /* Four grooved green-nephrite quick-jettison free-dive weights on lower tray */
    for (const wx of [-0.45, -0.15, 0.15, 0.45]) {
      F.lathe(wx, 0.22, 0.04, [[0.075, 0], [0.088, 0.08], [0.062, 0.14], [0.082, 0.20], [0.055, 0.25]], 0,
        wx < 0 ? F.col('nephrite') : F.col('nephritePale'), 'jade', { nu: 12 });
      F.cyl(wx, 0.472, 0.04, 0.028, 0.024, Math.PI / 2, F.col('coirRope'), 'rope');
    }
    /* Three carved whalebone & horn pressure-free dive-goggles on mid shelf */
    for (const gx of [-0.36, 0, 0.36]) {
      F.box(gx, 0.93, 0.04, 0.19, 0.065, 0.09, 0, F.col('whalebone'), 'bone');
    }
    /* Four barbed silvery paktong toggle-harpoons standing upright */
    for (const hx of [-0.48, -0.18, 0.18, 0.48]) {
      F.rod(hx, 0.22, -0.07, hx, 1.66, -0.07, 0.015, F.col('cypressPale'), 'wood');
      F.cone(hx, 1.66, -0.07, 0.032, 0.16, 0, F.col('paktongBright'), 'metal');
      F.beam(hx, 1.72, -0.07, hx + 0.045, 1.67, -0.05, 0.02, 0.02, F.col('paktong'), 'metal');
    }
  }
});

/* 9. Trench-Pilot Sawn-Nephrite Chart & Knotted Catechu Tally Desk */
FURN({
  key: 'fb_trench_chart_knot_tally_desk', name: 'Trench-Pilot Nephrite Chart and Knotted Tally Desk',
  culture: 'fleet-born', tier: 'court', type: 'desk', job: 'scribing',
  setting: 'indoor', rooms: ['study', 'school', 'hall', 'signals', 'war_room', 'shop', 'fb_ward_moot', 'fb_dive_locker'],
  anchor: 'floor', clearance: { front: 0.65 },
  materials: ['timber', 'jade', 'stone', 'metal', 'bone', 'cloth', 'rope'],
  w: 1.38, d: 0.76, h: 1.46, variants: 2, variantNames: ['deep-ward-trench', 'arcoforte-moot'],
  build: function (F) {
    /* Turned whale-bone & drift-teak desk standards */
    for (const sx of [-0.58, 0.58]) {
      F.box(sx, 0, 0, 0.12, 0.08, 0.68, 0, F.col('driftDark'), 'wood');
      for (const sz of [-0.26, 0.24]) {
        F.lathe(sx, 0.08, sz, [[0.048, 0], [0.036, 0.24], [0.046, 0.48], [0.042, 0.68]], 0, F.col('driftTeak'), 'wood', { nu: 10 });
      }
    }
    F.box(0, 0.24, -0.18, 1.12, 0.05, 0.32, 0, F.col('driftTeak'), 'plank');
    F.box(0, 0.76, 0.02, 1.34, 0.065, 0.70, 0, F.col('redCypress'), 'plank');

    /* Inset carved green-nephrite -85 m graben bathymetric chart slab + paktong sounding reel */
    F.box(-0.16, 0.826, 0.06, 0.72, 0.032, 0.46, 0, F.col('nephrite'), 'jade');
    F.box(-0.16, 0.859, 0.08, 0.54, 0.016, 0.18, -0.12, F.col('nephriteDark'), 'jade');
    F.lathe(0.42, 0.826, 0.10, [[0.075, 0], [0.055, 0.05], [0.085, 0.12], [0.045, 0.16]], 0, F.col('paktongBright'), 'metal', { nu: 12 });

    /* Upright drift-slate & whalebone frame holding knotted catechu/paktong/bone token ledger */
    for (const sx of [-0.56, 0.56]) {
      F.rod(sx, 0.82, -0.26, sx, 1.42, -0.26, 0.030, F.col('whalebone'), 'bone');
    }
    F.box(0, 1.40, -0.26, 1.24, 0.055, 0.08, 0, F.col('paktong'), 'metal');
    F.box(0, 0.86, -0.27, 1.04, 0.52, 0.04, 0, F.col('phonolite'), 'stone');
    F.decal(0, 0.88, -0.247, 1.00, 0.48, 0, 'fb_desk_knot_ledger_' + F.variant,
      fbFurn_paintKnotTally(F.css(F.col('phonolite')), F.css(F.col('paktong')), F.css(F.col('catechuCloth')),
        F.css(F.col('paktongBright')), F.css(F.col('nephritePale')), F.css(F.col('seaByssus')), 7, F.variant), 'cloth');
  }
});

/* 10. Sève-Bleue Batik & Golden Sea-Byssus Three-Leaf Ward Screen */
FURN({
  key: 'fb_seve_bleue_byssus_ward_screen', name: 'Seve-Bleue Batik and Golden Sea-Byssus Ward Screen',
  culture: 'fleet-born', tier: 'court', type: 'screen',
  setting: 'indoor', rooms: ['hall', 'bedroom', 'living', 'shrine', 'study', 'fb_ward_moot', 'fb_ark_cabin'],
  anchor: 'floor', clearance: { front: 0.30 },
  materials: ['timber', 'cloth', 'metal', 'bone'],
  w: 1.72, d: 0.36, h: 1.78, variants: 1,
  build: function (F) {
    const panels = [
      { cx: -0.54, cz: 0.04, ry: 0.24, cloth: 'seveBleue' },
      { cx: 0, cz: -0.05, ry: 0, cloth: 'catechuCloth' },
      { cx: 0.54, cz: 0.04, ry: -0.24, cloth: 'seveBleue' }
    ];
    for (const p of panels) {
      F.box(p.cx, 0, p.cz, 0.56, 0.06, 0.18, p.ry, F.col('driftDark'), 'wood');
      F.box(p.cx, 0.06, p.cz, 0.54, 1.56, 0.05, p.ry, F.col('redCypress'), 'wood');
      F.box(p.cx, 0.14, p.cz, 0.44, 1.38, 0.058, p.ry, F.col(p.cloth), 'cloth');
      F.box(p.cx, 0.82, p.cz, 0.45, 0.12, 0.064, p.ry, F.col('seaByssus'), 'cloth');
      /* Curved whalebone wave-crest finial */
      F.tube([
        [p.cx - 0.22 * Math.cos(p.ry), 1.62, p.cz + 0.22 * Math.sin(p.ry)],
        [p.cx, 1.74, p.cz],
        [p.cx + 0.22 * Math.cos(p.ry), 1.62, p.cz - 0.22 * Math.sin(p.ry)]
      ], 0.022, F.col('whalebone'), 'bone', { seg: 8 });
    }
    for (const hx of [-0.27, 0.27]) {
      for (const hy of [0.36, 1.32]) F.cyl(hx, hy, 0, 0.024, 0.08, 0, F.col('paktongBright'), 'metal');
    }
  }
});

/* 11. Coopered Cypress & Brucite Marine-Soap Post-Dive Soak Tub */
FURN({
  key: 'fb_brucite_marine_soap_soak_tub', name: 'Brucite Marine-Soap and Paktong Dive Soak-Tub',
  culture: 'fleet-born', tier: 'common', type: 'vessel', role: 'bathtub',
  setting: 'both', rooms: ['bath', 'workshop', 'bedroom', 'cottage', 'fb_dive_locker', 'fb_ark_cabin'],
  anchor: 'floor', clearance: { front: 0.55 },
  materials: ['timber', 'metal', 'stone', 'jade', 'glass', 'bone'],
  w: 1.36, d: 0.88, h: 0.80, variants: 1,
  build: function (F) {
    /* Drift-teak deck duckboard & oval coopered red-cypress tub */
    F.box(0, 0, 0, 1.30, 0.06, 0.82, 0, F.col('driftDark'), 'wood');
    const staves = 18;
    for (let i = 0; i < staves; i++) {
      const a = (i / staves) * F.TAU;
      const sx = Math.cos(a) * 0.58, sz = Math.sin(a) * 0.36;
      F.box(sx, 0.06, sz, 0.14, 0.62, 0.055, -a + Math.PI / 2, i % 2 ? F.col('redCypress') : F.col('driftTeak'), 'wood');
    }
    /* Twin non-ferrous paktong tension hoops */
    for (const hy of [0.18, 0.50]) {
      const pts = [];
      for (let i = 0; i <= 24; i++) {
        const a = (i / 24) * F.TAU;
        pts.push([Math.cos(a) * 0.615, hy, Math.sin(a) * 0.395]);
      }
      F.tube(pts, 0.018, F.col('paktong'), 'metal', { seg: 8 });
    }
    /* Milky alkaline brucite-soap freshwater bath surface + nephrite soap tray */
    F.ell(0, 0.54, 0, 0.54, 0.04, 0.33, 0, F.col('frostCoral'), 'glass');
    F.box(0.32, 0.68, 0, 0.22, 0.045, 0.78, 0, F.col('whalebone'), 'bone');
    F.box(0.32, 0.726, -0.14, 0.13, 0.032, 0.16, 0, F.col('nephrite'), 'jade');
    F.ell(0.32, 0.768, -0.14, 0.045, 0.024, 0.055, 0, F.col('bruciteSoap'), 'stone');
  }
});

/* 12. Luminous Frost-Coral & Sounder-Hound Clickporpoise Ward Shrine */
FURN({
  key: 'fb_frost_coral_clickporpoise_shrine', name: 'Frost-Coral and Sounder-Hound Porpoise Ward Shrine',
  culture: 'fleet-born', tier: 'court', type: 'shrine', job: 'worship',
  setting: 'both', rooms: ['shrine', 'hall', 'living', 'study', 'fb_ward_moot', 'fb_dive_locker'],
  anchor: 'wall', clearance: { front: 0.60 },
  materials: ['jade', 'stone', 'metal', 'bone', 'nacre', 'cloth', 'emissive'],
  w: 1.24, d: 0.56, h: 1.68, variants: 1,
  build: function (F) {
    /* Stepped serpentinite & sawn-nephrite altar plinth flush to z = -0.27 */
    F.box(0, 0, -0.01, 1.20, 0.16, 0.52, 0, F.col('serpentinite'), 'stone');
    F.box(0, 0.16, -0.02, 1.08, 0.64, 0.46, 0, F.col('nephriteDark'), 'jade');
    F.box(0, 0.28, 0.215, 0.88, 0.42, 0.025, 0, F.col('seveBleue'), 'cloth');
    F.box(0, 0.80, 0, 1.22, 0.07, 0.54, 0, F.col('nephrite'), 'jade');
    /* Tall arched paktong & nephrite reredos back-plate */
    F.box(0, 0.87, -0.22, 0.96, 0.74, 0.08, 0, F.col('phonolite'), 'stone');
    F.tube([[-0.48, 0.87, -0.17], [-0.42, 1.46, -0.17], [0, 1.65, -0.17], [0.42, 1.46, -0.17], [0.48, 0.87, -0.17]],
      0.026, F.col('paktongBright'), 'metal', { seg: 8 });

    /* Sacred leaping clickporpoise (Sounder-Hound) sculpted in whalebone & paktong */
    F.rod(-0.18, 0.87, 0.02, -0.18, 1.08, 0.02, 0.018, F.col('paktong'), 'metal');
    F.tube([
      [-0.42, 1.06, 0.04],
      [-0.28, 1.24, 0.06],
      [-0.08, 1.28, 0.06],
      [0.08, 1.18, 0.04]
    ], (t) => 0.032 + 0.052 * Math.sin(Math.PI * t), F.col('whalebone'), 'bone', { seg: 10 });
    /* Acoustic melon forehead & flukes */
    F.ell(0.06, 1.20, 0.04, 0.065, 0.055, 0.052, -0.3, F.col('nacre'), 'nacre');
    F.box(-0.44, 1.05, 0.04, 0.06, 0.02, 0.18, 0.3, F.col('paktongBright'), 'metal');

    /* Branching luminescent cyan frost-coral reliquary cluster */
    F.lathe(0.32, 0.87, 0.04, [[0.09, 0], [0.11, 0.06], [0.08, 0.11]], 0, F.col('paktong'), 'metal', { nu: 12 });
    for (const [dx, dz, dh] of [[0, 0, 0.42], [-0.08, 0.05, 0.30], [0.09, -0.04, 0.34]]) {
      F.tube([[0.32, 0.98, 0.04], [0.32 + dx * 0.6, 1.14, 0.04 + dz * 0.6], [0.32 + dx, 0.98 + dh, 0.04 + dz]],
        (t) => 0.028 - 0.012 * t, F.col('coralGlow'), 'glow', { seg: 8 });
    }
    F.lamp(0.32, 1.24, 0.08, 1.1, 7.0);
  }
});

/* 13. Seven-Bar Sawn-Nephrite & Phonolite Syzygy Lithophone */
FURN({
  key: 'fb_syzygy_nephrite_lithophone', name: 'Seven-Bar Nephrite and Phonolite Syzygy Lithophone',
  culture: 'fleet-born', tier: 'court', type: 'altar', job: 'worship',
  setting: 'both', rooms: ['shrine', 'hall', 'tavern', 'study', 'fb_ward_moot'],
  anchor: 'floor', clearance: { front: 0.65 },
  materials: ['bone', 'jade', 'stone', 'metal', 'rope', 'cloth'],
  w: 1.64, d: 0.62, h: 1.62, variants: 1,
  build: function (F) {
    /* Sawn-phonolite base shoes & twin curved sperm-whale rib A-frames */
    for (const sx of [-0.70, 0.70]) {
      F.box(sx, 0, 0, 0.16, 0.09, 0.56, 0, F.col('phonolite'), 'stone');
      for (const sz of [-0.22, 0.22]) {
        F.tube([[sx, 0.09, sz], [sx * 0.96, 0.84, sz * 0.62], [sx * 0.92, 1.52, 0]],
          (t) => 0.040 - 0.010 * t, F.col('whalebone'), 'bone', { seg: 8 });
      }
      F.lathe(sx * 0.92, 1.48, 0, [[0.055, 0], [0.065, 0.06], [0.040, 0.12]], 0, F.col('paktongBright'), 'metal', { nu: 10 });
    }
    /* Paktong cross-beam & golden sea-byssus valance */
    F.box(0, 1.50, 0, 1.52, 0.07, 0.11, 0, F.col('paktong'), 'metal');
    F.box(0, 1.41, 0, 1.26, 0.08, 0.04, 0, F.col('seaByssus'), 'cloth');

    /* 7 graduated suspended sawn-nephrite & phonolite syzygy chime bars */
    for (let i = 0; i < 7; i++) {
      const bx = -0.51 + i * 0.17;
      const bh = 0.94 - i * 0.065;
      const yTop = 1.36;
      F.rod(bx, yTop, 0, bx, 1.50, 0, 0.008, F.col('coirRope'), 'rope');
      F.box(bx, yTop - bh, 0, 0.115, bh, 0.046, 0,
        i % 2 === 0 ? F.col('nephrite') : (i === 3 ? F.col('nephritePale') : F.col('phonolite')),
        i % 2 === 0 || i === 3 ? 'jade' : 'stone');
    }
    /* Lower mallet tray w/ twin whalebone-shafted nephrite strikers */
    F.box(0, 0.24, 0.14, 0.68, 0.04, 0.14, 0, F.col('whalebone'), 'bone');
    for (const mx of [-0.14, 0.14]) {
      F.rod(mx - 0.10, 0.275, 0.14, mx + 0.10, 0.275, 0.14, 0.010, F.col('whalebone'), 'bone');
      F.cyl(mx + 0.10, 0.26, 0.14, 0.026, 0.04, 0, F.col('nephritePale'), 'jade');
    }
  }
});

/* 14. Ceiling-Hung Gimbaled Paktong & Frost-Coral Storm Lamp */
FURN({
  key: 'fb_gimbaled_frost_coral_oil_lamp', name: 'Gimbaled Paktong and Frost-Coral Storm Lamp',
  culture: 'fleet-born', tier: 'common', type: 'lamp',
  setting: 'indoor', rooms: ['hall', 'bedroom', 'living', 'tavern', 'shrine', 'study', 'workshop', 'fb_ward_moot', 'fb_ark_cabin', 'fb_dive_locker'],
  anchor: 'ceiling', clearance: { front: 0 },
  materials: ['metal', 'jade', 'glass', 'emissive'],
  w: 0.58, d: 0.58, h: 0.92, variants: 2, variantNames: ['frost-coral-cyan', 'whale-oil-amber'],
  build: function (F) {
    /* Ceiling rose at y = 0.88..0.92 so top touches ceiling cleanly */
    F.lathe(0, 0.84, 0, [[0.04, 0], [0.09, 0.05], [0.11, 0.08]], 0, F.col('paktong'), 'metal', { nu: 12 });
    for (let i = 0; i < 3; i++) {
      const a = (i / 3) * F.TAU;
      F.rod(0, 0.85, 0, Math.cos(a) * 0.22, 0.44, Math.sin(a) * 0.22, 0.009, F.col('paktongDark'), 'metal');
    }
    /* Outer & inner paktong cardan gimbal rings */
    const ringOuter = [];
    for (let i = 0; i <= 20; i++) {
      const a = (i / 20) * F.TAU;
      ringOuter.push([Math.cos(a) * 0.25, 0.36, Math.sin(a) * 0.25]);
    }
    F.tube(ringOuter, 0.016, F.col('paktongBright'), 'metal', { seg: 8 });
    /* Sawn-nephrite ballast acorn at bottom (y = 0..0.14) + glowing lantern core */
    F.lathe(0, 0, 0, [[0.018, 0], [0.075, 0.09], [0.14, 0.18], [0.15, 0.26]], 0, F.col('nephrite'), 'jade', { nu: 14 });
    F.lathe(0, 0.26, 0, [[0.14, 0], [0.16, 0.12], [0.13, 0.24]], 0, F.col('frostCoral'), 'glass', { nu: 14 });
    F.ell(0, 0.38, 0, 0.095, 0.11, 0.095, 0, F.variant === 0 ? F.col('coralGlow') : F.col('lampGlow'), 'glow');
    F.cone(0, 0.50, 0, 0.18, 0.12, 0, F.col('paktong'), 'metal');
    F.lamp(0, 0.36, 0, 1.0, 8.0);
  }
});

/* 15. Paktong Ingot-Notching Assay & Sharkskin Bellows Smelt Bench */
FURN({
  key: 'fb_paktong_assay_smelt_bench', name: 'Paktong Assay Anvil and Sharkskin Bellows Bench',
  culture: 'fleet-born', tier: 'common', type: 'workstation', role: 'workbench', job: 'smithing',
  setting: 'both', rooms: ['workshop', 'smithy', 'shop', 'store', 'fb_smelt_hold', 'fb_dive_locker'],
  anchor: 'floor', clearance: { front: 0.65 },
  materials: ['stone', 'timber', 'metal', 'skin', 'terracotta'],
  w: 1.54, d: 0.78, h: 1.16, variants: 1,
  build: function (F) {
    /* Heavy serpentinite & drift-teak smelt-barge bench */
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0, 0, 0.18, 0.72, 0.68, 0, F.col('serpentinite'), 'stone');
    }
    F.box(0, 0.24, 0, 1.08, 0.06, 0.56, 0, F.col('driftDark'), 'plank');
    F.box(0, 0.72, 0, 1.50, 0.08, 0.74, 0, F.col('driftTeak'), 'plank');
    F.box(-0.36, 0.80, 0, 0.58, 0.04, 0.56, 0, F.col('tuffBrick'), 'stone');

    /* Non-ferrous cast-paktong assay horn-anvil & fireclay crucible */
    F.box(0.38, 0.80, 0, 0.26, 0.14, 0.18, 0, F.col('paktongDark'), 'metal');
    F.box(0.38, 0.94, 0, 0.34, 0.08, 0.16, 0, F.col('paktongBright'), 'metal');
    F.cone(0.60, 0.96, 0, 0.048, 0.16, Math.PI / 2, F.col('paktongBright'), 'metal');
    F.lathe(-0.14, 0.84, -0.12, [[0.065, 0], [0.095, 0.10], [0.085, 0.20]], 0, F.col('tuffBrick'), 'terracotta', { nu: 12 });

    /* Oiled sharkskin rocker hand-bellows w/ paktong tuyere nozzle */
    F.box(-0.44, 0.84, 0.06, 0.38, 0.04, 0.28, 0, F.col('redCypress'), 'wood');
    F.ell(-0.44, 0.95, 0.06, 0.17, 0.08, 0.12, 0, F.col('sharkHide'), 'skin');
    F.box(-0.44, 1.03, 0.06, 0.38, 0.04, 0.28, 0.14, F.col('redCypress'), 'wood');
    F.rod(-0.25, 0.92, 0.06, -0.10, 0.90, -0.04, 0.020, F.col('paktong'), 'metal');

    /* Lower rack of silvery notched paktong export ingots */
    for (let i = -2; i <= 2; i++) {
      F.box(i * 0.18, 0.305, 0, 0.13, 0.075, 0.38, 0, F.col('paktongBright'), 'metal');
    }
  }
});

/* 16. Signal-Flag-Patchwork & Three-Ring Storm-Semaphore Wall Banner */
FURN({
  key: 'fb_signal_patchwork_clan_banner', name: 'Signal-Flag Patchwork and Three-Ring Clan Banner',
  culture: 'fleet-born', tier: 'common', type: 'banner', role: 'banner',
  setting: 'indoor', rooms: ['hall', 'tavern', 'shrine', 'barracks', 'study', 'fb_ward_moot', 'fb_ark_cabin'],
  anchor: 'wall', clearance: { front: 0 },
  materials: ['bone', 'metal', 'jade', 'cloth'],
  w: 1.04, d: 0.12, h: 1.22, variants: 1,
  build: function (F) {
    /* Top whalebone yardarm at y = 1.14..1.20, flush wall brackets at z = -0.055 (FURN_HEM >= 1.1 m safe!) */
    for (const sx of [-0.40, 0.40]) {
      F.box(sx, 1.12, -0.03, 0.06, 0.08, 0.06, 0, F.col('paktongDark'), 'metal');
    }
    F.rod(-0.50, 1.17, 0.01, 0.50, 1.17, 0.01, 0.022, F.col('whalebone'), 'bone');
    for (const sx of [-0.50, 0.50]) {
      F.cyl(sx, 1.15, 0.01, 0.032, 0.04, Math.PI / 2, F.col('paktongBright'), 'metal');
    }
    /* Backing cloth & signal-patchwork decal panel (bottom at y = 0.06, never below 0) */
    F.box(0, 0.08, -0.025, 0.88, 1.06, 0.025, 0, F.col('signalPatch'), 'cloth');
    F.decal(0, 0.09, -0.008, 0.86, 1.04, 0, 'fb_signal_patch_banner',
      fbFurn_paintSignalBanner(F.css(F.col('catechuCloth')), F.css(F.col('seveBleue')), F.css(F.col('signalPatch')),
        F.css(F.col('seaByssus')), F.css(F.col('paktongBright')), F.css(F.col('nephritePale'))), 'cloth');
    /* Bottom weighted nephrite & paktong batten rod */
    F.rod(-0.45, 0.06, 0.0, 0.45, 0.06, 0.0, 0.018, F.col('paktong'), 'metal');
    for (const kx of [-0.30, 0, 0.30]) {
      F.cyl(kx, 0.01, 0.0, 0.028, 0.045, 0, kx === 0 ? F.col('nephrite') : F.col('paktongBright'), kx === 0 ? 'jade' : 'metal');
    }
  }
});

/* ================================================================ 2. SHORE-KIN MASTERWORK FURNITURE (8) */

/* 17. Steamed Mangrove-Knee & Plaited Pandanus Sleeping Platform */
FURN({
  key: 'sk_pandan_mangrove_sleep_platform', name: 'Steamed Mangrove-Knee and Pandanus Sleeping Platform',
  culture: 'shore-kin', tier: 'common', type: 'bed',
  setting: 'indoor', rooms: ['bedroom', 'dormitory', 'cottage', 'sk_stilt_home'],
  anchor: 'floor', clearance: { front: 0.50 },
  materials: ['timber', 'reed', 'cloth', 'metal'],
  w: 1.92, d: 0.98, h: 0.68, variants: 2, variantNames: ['catechu-bolster', 'byssus-trim'],
  build: function (F) {
    /* Four curved steamed mangrove-knee cabriole legs w/ paktong flood-ferrules */
    for (const sx of [-0.84, 0.84]) for (const sz of [-0.38, 0.38]) {
      F.cyl(sx, 0, sz, 0.048, 0.04, 0, F.col('paktongDark'), 'metal');
      F.tube([
        [sx, 0.04, sz],
        [sx * 1.03, 0.16, sz * 1.06],
        [sx * 0.96, 0.28, sz * 0.96]
      ], 0.040, F.col('mangrove'), 'wood', { seg: 8 });
    }
    F.box(0, 0.26, 0, 1.86, 0.07, 0.92, 0, F.col('araucaria'), 'plank');
    /* Curved ohia headboard rail */
    F.tube([[-0.84, 0.33, -0.38], [-0.88, 0.64, -0.02], [-0.84, 0.33, 0.38]], 0.032, F.col('ohia'), 'wood', { seg: 8 });
    F.box(-0.85, 0.35, 0, 0.04, 0.24, 0.72, 0, F.col('paperbark'), 'cloth');
    /* Woven pandanus sleeping mat + catechu/byssus bolster */
    F.box(0.03, 0.33, 0, 1.72, 0.055, 0.84, 0, F.col('pandanus'), 'reed');
    F.bolster(-0.62, 0.44, 0, 0.68, 0.085, Math.PI / 2,
      F.variant === 0 ? F.col('catechuCloth') : F.col('seaByssus'), 'cloth');
  }
});

/* 18. Agathis Kauri Spar-Offcut & Steamed-Mangrove Trestle Table */
FURN({
  key: 'sk_kauri_offcut_trestle_table', name: 'Kauri Spar-Offcut and Mangrove-Knee Trestle Table',
  culture: 'shore-kin', tier: 'common', type: 'table',
  setting: 'both', rooms: ['hall', 'living', 'tavern', 'shop', 'cottage', 'sk_stilt_home', 'sk_client_moot'],
  anchor: 'floor', clearance: { front: 0.55, back: 0.55 },
  materials: ['timber', 'metal', 'nacre', 'terracotta'],
  w: 1.72, d: 0.88, h: 0.78, variants: 1,
  build: function (F) {
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0, 0, 0.14, 0.07, 0.74, 0, F.col('tarMangrove'), 'wood');
      /* Curved steamed mangrove-knee trestle arches */
      for (const sz of [-1, 1]) {
        F.tube([
          [sx, 0.07, sz * 0.30],
          [sx, 0.38, sz * 0.14],
          [sx, 0.68, sz * 0.26]
        ], 0.042, F.col('mangrove'), 'wood', { seg: 8 });
      }
    }
    /* Tusk-tenoned ohia stretcher & heavy Agathis kauri two-plank top */
    F.box(0, 0.34, 0, 1.46, 0.07, 0.09, 0, F.col('ohia'), 'wood');
    F.box(0, 0.68, -0.21, 1.70, 0.065, 0.40, 0, F.col('kauri'), 'plank');
    F.box(0, 0.68, 0.21, 1.70, 0.065, 0.40, 0, F.col('araucaria'), 'plank');
    /* Non-ferrous paktong butterfly cleats + turbo-shell & terracotta vessels */
    for (const cx of [-0.46, 0.46]) F.box(cx, 0.746, 0, 0.11, 0.012, 0.06, 0, F.col('paktongBright'), 'metal');
    F.lathe(-0.28, 0.745, -0.08, [[0.06, 0], [0.10, 0.025], [0.08, 0.035]], 0, F.col('shellNacre'), 'nacre', { nu: 12 });
    F.lathe(0.32, 0.745, 0.10, [[0.05, 0], [0.075, 0.03], [0.055, 0.035]], 0, F.col('terracotta'), 'terracotta', { nu: 12 });
  }
});

/* 19. Steamed Mangrove-Root & Golden Byssus Woven Stool */
FURN({
  key: 'sk_steamed_mangrove_byssus_stool', name: 'Steamed Mangrove-Root and Sea-Byssus Stool',
  culture: 'shore-kin', tier: 'common', type: 'seating',
  setting: 'both', rooms: ['hall', 'living', 'tavern', 'shop', 'workshop', 'study', 'cottage', 'sk_stilt_home', 'sk_client_moot'],
  anchor: 'floor', clearance: { front: 0.40 },
  materials: ['timber', 'cloth', 'reed', 'metal'],
  w: 0.54, d: 0.54, h: 0.48, variants: 1,
  build: function (F) {
    for (let i = 0; i < 3; i++) {
      const a = (i / 3) * F.TAU;
      F.tube([
        [Math.cos(a) * 0.22, 0.0, Math.sin(a) * 0.22],
        [Math.cos(a) * 0.14, 0.22, Math.sin(a) * 0.14],
        [Math.cos(a) * 0.18, 0.40, Math.sin(a) * 0.18]
      ], 0.032, F.col('mangrove'), 'wood', { seg: 8 });
      F.rod(Math.cos(a) * 0.15, 0.18, Math.sin(a) * 0.15, 0, 0.18, 0, 0.014, F.col('paktong'), 'metal');
    }
    F.lathe(0, 0.39, 0, [[0.22, 0], [0.24, 0.04], [0.21, 0.065]], 0, F.col('kauri'), 'wood', { nu: 14 });
    F.cyl(0, 0.456, 0, 0.19, 0.024, 0, F.col('seaByssus'), 'cloth');
    F.cyl(0, 0.481, 0, 0.11, 0.008, 0, F.col('pandanus'), 'reed');
  }
});

/* 20. Kauri-Gum Varnished & Paktong-Bound Shore-Kin Sea Chest */
FURN({
  key: 'sk_catechu_kauri_gum_sea_chest', name: 'Kauri-Gum and Paktong Shore-Kin Sea-Chest',
  culture: 'shore-kin', tier: 'common', type: 'storage', role: 'chest',
  setting: 'indoor', rooms: ['bedroom', 'dormitory', 'cottage', 'hall', 'store', 'shop', 'sk_stilt_home', 'sk_client_moot'],
  anchor: 'floor', clearance: { front: 0.50 },
  materials: ['timber', 'cloth', 'metal', 'rope'],
  w: 1.24, d: 0.62, h: 0.66, variants: 1,
  build: function (F) {
    for (const sx of [-0.46, 0.46]) F.box(sx, 0, 0, 0.14, 0.08, 0.56, 0, F.col('tarMangrove'), 'wood');
    F.box(0, 0.08, 0, 1.18, 0.46, 0.54, 0, F.col('kauri'), 'plank');
    F.box(0, 0.15, 0.275, 0.98, 0.30, 0.02, 0, F.col('catechuCloth'), 'cloth');
    F.box(0, 0.54, 0, 1.22, 0.09, 0.58, 0, F.col('araucaria'), 'plank');
    F.box(0, 0.63, 0, 1.06, 0.03, 0.42, 0, F.col('ohia'), 'wood');
    /* Non-ferrous paktong straps & hasp */
    for (const sx of [-0.42, 0, 0.42]) {
      F.box(sx, 0.085, 0, 0.055, 0.555, 0.595, 0, F.col('paktong'), 'metal');
    }
    F.cyl(0, 0.44, 0.305, 0.038, 0.024, Math.PI / 2, F.col('paktongBright'), 'metal');
    for (const sx of [-1, 1]) {
      F.tube([[sx * 0.59, 0.36, -0.11], [sx * 0.62, 0.26, 0], [sx * 0.59, 0.36, 0.11]], 0.015, F.col('coirRope'), 'rope', { seg: 8 });
    }
  }
});

/* 21. Sill-Pan Salted-Mullet Jar & Brucite Salt-Cone Rack */
FURN({
  key: 'sk_sill_pan_salted_mullet_jar_rack', name: 'Sill-Pan Salted-Mullet Jar and Salt-Cone Rack',
  culture: 'shore-kin', tier: 'common', type: 'storage', role: 'store', job: 'salt',
  setting: 'both', rooms: ['kitchen', 'store', 'shop', 'cottage', 'living', 'sk_stilt_home', 'sk_harbour_works'],
  anchor: 'wall', clearance: { front: 0.50 },
  materials: ['timber', 'terracotta', 'ceramic', 'stone', 'reed'],
  w: 1.42, d: 0.56, h: 1.52, variants: 1,
  build: function (F) {
    /* Flush back-slats at z = -0.25 (inside -d/2 = -0.28) */
    for (const hy of [0.36, 0.96, 1.38]) {
      F.box(0, hy, -0.25, 1.34, 0.07, 0.04, 0, F.col('araucaria'), 'plank');
    }
    for (const sx of [-0.64, 0.64]) for (const sz of [-0.22, 0.22]) {
      F.box(sx, 0, sz, 0.08, 1.48, 0.08, 0, F.col('tarMangrove'), 'wood');
    }
    for (const yShelf of [0.16, 0.82]) {
      F.box(0, yShelf, 0, 1.24, 0.055, 0.48, 0, F.col('kauri'), 'plank');
    }
    /* Lower tier: three turned terracotta & verdigris-glazed salted-mullet jars w/ brucite lids */
    for (let i = -1; i <= 1; i++) {
      const jx = i * 0.38;
      F.lathe(jx, 0.215, 0.02, [
        [0.10, 0], [0.15, 0.14], [0.16, 0.28], [0.12, 0.40], [0.13, 0.45]
      ], 0, i === 0 ? F.col('verdigrisGlaze') : F.col('terracotta'), i === 0 ? 'ceramic' : 'terracotta', { nu: 14 });
      F.cyl(jx, 0.668, 0.02, 0.105, 0.036, 0, F.col('brucite'), 'stone');
    }
    /* Upper tier: woven pandan solar-salt cones & white sill-pan salt mounds */
    for (let i = -1; i <= 1; i++) {
      const cx = i * 0.38;
      F.frustum(cx, 0.875, 0.02, 0.10, 0.15, 0.34, 0, F.col('pandanus'), 'reed', 10);
      F.cone(cx, 1.215, 0.02, 0.135, 0.20, 0, F.col('saltWhite'), 'stone');
    }
  }
});

/* 22. Serpentinite, Laterite & Bronze Kauri-Pitch Hearth */
FURN({
  key: 'sk_serpentinite_kauri_pitch_hearth', name: 'Serpentinite and Laterite Kauri-Pitch Hearth',
  culture: 'shore-kin', tier: 'common', type: 'stove', role: 'hearth',
  setting: 'both', rooms: ['kitchen', 'cottage', 'living', 'hall', 'workshop', 'smithy', 'sk_stilt_home', 'sk_harbour_works'],
  anchor: 'floor', clearance: { front: 0.65 },
  materials: ['stone', 'terracotta', 'bronze', 'metal', 'emissive'],
  w: 1.18, d: 1.06, h: 1.14, variants: 1,
  build: function (F) {
    /* Stepped serpentinite & red-laterite hearth ring */
    F.lathe(0, 0, 0, [[0.52, 0], [0.50, 0.16], [0.44, 0.20]], 0, F.col('serpentinite'), 'stone', { nu: 16 });
    F.lathe(0, 0.20, 0, [[0.43, 0], [0.40, 0.28], [0.44, 0.36]], 0, F.col('laterite'), 'terracotta', { nu: 16 });
    F.box(0, 0.22, 0.40, 0.26, 0.18, 0.08, 0, F.col('emberGlow'), 'glow');
    /* Non-ferrous cast-bronze & paktong-lugged kauri-gum / broth cauldron on twin paktong crane standards */
    for (const sx of [-0.46, 0.46]) {
      F.rod(sx, 0.18, -0.06, sx, 1.08, -0.06, 0.024, F.col('paktongDark'), 'metal');
    }
    F.rod(-0.48, 1.08, -0.06, 0.48, 1.08, -0.06, 0.022, F.col('paktongBright'), 'metal');
    F.rod(0, 0.84, -0.06, 0, 1.08, -0.06, 0.014, F.col('paktong'), 'metal');
    F.lathe(0, 0.50, 0, [[0.24, 0], [0.35, 0.12], [0.33, 0.28], [0.36, 0.33]], 0, F.col('bronze'), 'bronze', { nu: 16 });
    F.cyl(0, 0.80, 0, 0.29, 0.028, 0, F.col('kauriGum'), 'stone');
    F.lamp(0, 0.36, 0.42, 1.05, 7.5);
  }
});

/* 23. Golden Sea-Byssus Paktong-Combed Washing & Reeling Loom Bench */
FURN({
  key: 'sk_byssus_combing_reeling_bench', name: 'Golden Sea-Byssus Combing and Reeling Frame',
  culture: 'shore-kin', tier: 'court', type: 'loom', job: 'weaving',
  setting: 'both', rooms: ['workshop', 'shop', 'hall', 'living', 'cottage', 'sk_stilt_home', 'sk_harbour_works'],
  anchor: 'floor', clearance: { front: 0.60 },
  materials: ['timber', 'metal', 'cloth', 'nacre', 'stone'],
  w: 1.44, d: 0.72, h: 1.48, variants: 1,
  build: function (F) {
    for (const sx of [-0.60, 0.60]) {
      F.box(sx, 0, 0, 0.14, 0.10, 0.64, 0, F.col('mangrove'), 'wood');
      F.box(sx, 0.10, -0.12, 0.09, 1.32, 0.10, 0, F.col('araucaria'), 'wood');
      F.beam(sx, 0.14, 0.24, sx, 0.68, -0.10, 0.07, 0.07, F.col('mangrove'), 'wood');
    }
    /* Lower work-bench w/ shell-lime rinsing basin & paktong hackle-combs */
    F.box(0, 0.66, 0.08, 1.36, 0.06, 0.46, 0, F.col('kauri'), 'plank');
    F.lathe(-0.34, 0.72, 0.12, [[0.10, 0], [0.15, 0.07], [0.14, 0.12]], 0, F.col('shellNacre'), 'nacre', { nu: 14 });
    F.box(0.28, 0.72, 0.12, 0.34, 0.04, 0.14, 0, F.col('ohia'), 'wood');
    for (let t = -3; t <= 3; t++) {
      F.rod(0.28 + t * 0.042, 0.76, 0.12, 0.28 + t * 0.042, 0.85, 0.12, 0.006, F.col('paktongBright'), 'metal');
    }
    /* Upper turned yarn beam & shimmering golden sea-byssus warp sheet */
    F.rod(-0.66, 1.38, -0.12, 0.66, 1.38, -0.12, 0.036, F.col('ohia'), 'wood');
    F.rod(-0.62, 0.86, -0.12, 0.62, 0.86, -0.12, 0.028, F.col('paktong'), 'metal');
    F.box(0, 0.88, -0.12, 0.98, 0.48, 0.032, 0, F.col('seaByssus'), 'cloth');
    F.lathe(0.42, 1.33, -0.12, [[0.08, 0], [0.10, 0.05], [0.08, 0.10]], Math.PI / 2, F.col('byssusGold'), 'cloth', { nu: 12 });
  }
});

/* 24. Arch Harbour Paktong Steelyard & Knotted Tally Customs Desk */
FURN({
  key: 'sk_arch_paktong_customs_tally_desk', name: 'Arch Harbour Paktong Balance and Tally Desk',
  culture: 'shore-kin', tier: 'court', type: 'desk', job: 'customs',
  setting: 'both', rooms: ['study', 'shop', 'hall', 'school', 'workshop', 'sk_client_moot', 'sk_harbour_works'],
  anchor: 'floor', clearance: { front: 0.65 },
  materials: ['stone', 'timber', 'metal', 'nacre', 'cloth', 'rope'],
  w: 1.42, d: 0.78, h: 1.34, variants: 1,
  build: function (F) {
    /* Pierced brucite-travertine & serpentinite cheek pedestals (0 Crookshore nephrite!) */
    for (const sx of [-0.56, 0.56]) {
      F.box(sx, 0, 0, 0.16, 0.12, 0.68, 0, F.col('serpentinite'), 'stone');
      F.box(sx, 0.12, 0, 0.14, 0.62, 0.62, 0, F.col('brucite'), 'stone');
    }
    F.box(0, 0.28, -0.16, 0.98, 0.055, 0.34, 0, F.col('araucaria'), 'plank');
    F.box(0, 0.74, 0, 1.40, 0.065, 0.74, 0, F.col('kauri'), 'plank');

    /* Tall silvery paktong assay balance standard & twin nacre/paktong pans */
    F.lathe(-0.28, 0.805, 0.04, [[0.09, 0], [0.06, 0.06], [0.032, 0.46], [0.05, 0.52]], 0, F.col('paktong'), 'metal', { nu: 12 });
    F.rod(-0.54, 1.29, 0.04, -0.02, 1.29, 0.04, 0.014, F.col('paktongBright'), 'metal');
    for (const px of [-0.50, -0.06]) {
      F.rod(px, 1.02, 0.04, px, 1.29, 0.04, 0.007, F.col('coirRope'), 'rope');
      F.cyl(px, 0.99, 0.04, 0.09, 0.028, 0, F.col('shellNacre'), 'nacre');
    }

    /* Four-strand Shore-Kin knotted catechu & byssus tally frame on right */
    for (const sx of [0.12, 0.58]) {
      F.rod(sx, 0.805, -0.22, sx, 1.28, -0.22, 0.022, F.col('ohia'), 'wood');
    }
    F.box(0.35, 1.26, -0.22, 0.52, 0.045, 0.06, 0, F.col('paktong'), 'metal');
    F.box(0.35, 0.84, -0.23, 0.42, 0.41, 0.03, 0, F.col('tarMangrove'), 'wood');
    F.decal(0.35, 0.85, -0.212, 0.40, 0.39, 0, 'sk_customs_knot_board',
      fbFurn_paintKnotTally(F.css(F.col('tarMangrove')), F.css(F.col('paktong')), F.css(F.col('catechuCloth')),
        F.css(F.col('paktongBright')), F.css(F.col('verdigrisGlaze')), F.css(F.col('seaByssus')), 5, 1), 'cloth');
  }
});
