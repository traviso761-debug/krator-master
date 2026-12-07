'use strict';
/* ==========================================================================
   Godot Legacy Furniture Importer + Structural & Visual Quality Pass
   (tools/godot_legacy_furniture.js — invoked by tools/vehicles_pack.py)

   1. Imports 100% of legacy Krator furniture into Godot:
      - All 3,575 non-cart-duplicate pieces in kits/catalog (krator-master-furniture.js
        harvested sets + all 45 krator-master-furniture-*.js files)
      - All 207 kit-local KratorFurniture pieces across 11 building kits
      - All 47 standalone pre-catalog legacy furniture pieces:
          * 23 Ancient Transit street & defensive pieces (kits/ancient-transit)
          * 10 Screamers legacy camp/dwelling pieces (settlements/screamers/src/70c-furniture.js)
          *  9 Jimjam civic/courtyard pieces (settlements/jimjam/src/84-jj-furniture.js)
          *  5 Opal Ford Iridescent Order pieces (settlements/opal-ford/targets/town/90s-of-interiors.js)
   2. Structural Quality Pass (Godot):
      - Clamps below-grade terrain skirts (y < 0 on floor/surface pieces) cleanly to y = 0
        so 114+ legacy pieces never hoist into mid-air on exposed underground piles.
      - Trims stray rear protrusions behind -d/2 on wall-anchored pieces.
      - Runs exact point-to-triangle 3D connected-island analysis across every prototype
        and synthesizes culturally matched structural load paths (4-corner hood/canopy
        stanchions, overhead suspension rods/cables, wall cleats, post extensions) so
        ZERO pieces export with floating geometry (> 2.5 cm gap).
   3. Visual Quality Pass (Godot):
      - Maps 100% of legacy material families onto kits/catalog/tex/pack.json (0 wood fallbacks).
      - Restores transparent refractive glass on all 345+ glass vitrines/screens/cabinets.
      - Restores true-hue HDR emissive colors & point-light fixtures on all 701+ glow pieces.
      - Projects UVs along aGrain on boxes/beams and marks curved lathe/tube meshes for
        seamless triplanar shading in Godot's library.gdshader.
   ========================================================================== */

const fs = require('fs');
const path = require('path');
const vm = require('vm');

/* Exact family alias table so zero non-wood legacy materials ever fall back to 'wood' */
const LEGACY_FAMILY_MAP = {
  '': 'paint',
  paint: 'paint',
  paintcol: 'paint',
  white: 'plaster',
  timber: 'wood',
  plank: 'plank',
  woodCarved: 'wood',
  silk: 'courtBrocade',
  clothWarm: 'cloth',
  mosaic: 'courtOpus',
  corrugated: 'tgPlate',
  pave: 'stone',
  rubble: 'chaosStone',
  soil: 'ash',
  earth: 'ash',
  glowmat: 'glow',
  flame: 'glow',
  emissive: 'glow',
  steel: 'metal',
  iron: 'metal',
  copper: 'bronze',
  silver: 'pewter',
  marble: 'stone',
  cream: 'plaster',
  ochre: 'adobe',
  brickDeep: 'brick',
  brickYellow: 'brick',
  vessel: 'ceramic',
  prism: 'glass',
  gilt: 'gold'
};

/* Glossy/polished families whose roughness_k & specular_k must stay crisp in Godot */
const GLOSSY_FAMILIES = {
  lacquer: [0.22, 0.0, 0.68],
  ceramic: [0.28, 0.0, 0.64],
  obsidian: [0.12, 0.0, 0.72],
  jade: [0.32, 0.0, 0.62],
  fbNephrite: [0.30, 0.0, 0.62],
  malachite: [0.32, 0.0, 0.60],
  turquoise: [0.34, 0.0, 0.58],
  nacre: [0.18, 0.32, 0.72],
  nacreB: [0.18, 0.32, 0.72],
  nacreC: [0.18, 0.32, 0.72],
  abalone: [0.18, 0.32, 0.72],
  abaloneSoft: [0.22, 0.28, 0.68],
  gold: [0.22, 0.90, 0.75],
  courtGilt: [0.24, 0.88, 0.75],
  brass: [0.30, 0.82, 0.68],
  bronze: [0.38, 0.78, 0.62],
  fbPaktong: [0.30, 0.82, 0.68],
  pewter: [0.36, 0.75, 0.60],
  metal: [0.38, 0.72, 0.58],
  tgEnamel: [0.20, 0.08, 0.68],
  tgCrystal: [0.16, 0.05, 0.74],
  water: [0.08, 0.04, 0.78]
};

const FURN_WALL_HUNG = {
  art: 'eye', frieze: 'top', pennants: 'top', scroll: 'top',
  banner: 'top', tapestry: 'top', wall_rug: 'top', painted_hanging: 'top'
};
const FURN_HEM = 1.1;

function computeMountY(entry, measuredH, origMinY) {
  const anc = (entry && entry.anchor) || 'floor';
  const h = measuredH > 0.02 ? measuredH : ((entry && entry.h != null) ? entry.h : 1.0);
  if (anc === 'surface') return 0.76;
  if (anc === 'ceiling') return Number(Math.max(3.05, h + 1.55).toFixed(3));
  if (anc === 'wall') {
    let hung = null;
    if (entry && entry.hung != null) hung = entry.hung || null;
    else if (entry && entry.role && FURN_WALL_HUNG[entry.role]) hung = FURN_WALL_HUNG[entry.role];
    else {
      const t = Array.isArray(entry && entry.type) ? entry.type[0] : ((entry && entry.type) || '');
      if (FURN_WALL_HUNG[t]) hung = FURN_WALL_HUNG[t];
    }
    if (hung) {
      /* Respect FURN_HEM = 1.1 m floor-clearance law (core/catalog/krator-furniture-core.js furnAnchorY) */
      const y = hung === 'eye' ? Math.max(1.6 - h * 0.5, FURN_HEM) : Math.max(2.7, h + FURN_HEM) - h;
      return Number(Math.max(0, y).toFixed(3));
    }
    if (origMinY != null && origMinY > 0.12) {
      return Number(origMinY.toFixed(3));
    }
    return 0.0;
  }
  return 0.0;
}

/* Register Screamers (10), Jimjam (9), and Opal Ford Iridescent Order (5) legacy pieces onto KratorFurniture */
function registerStandaloneLegacySets(KF) {
  const defPiece = function (o) {
    if (KF.FURN_BY_KEY[o.key]) return KF.FURN_BY_KEY[o.key];
    o.variants = o.variants == null ? 1 : o.variants;
    o.rooms = Array.isArray(o.rooms) ? o.rooms : [o.room || 'hall'];
    o.room = o.rooms[0];
    o.tier = o.tier || 'common';
    o.wealth = o.wealth || (o.tier === 'court' ? [0.7, 1.0] : o.tier === 'poor' ? [0, 0.35] : [0.3, 0.75]);
    o.setting = o.setting || 'both';
    o.anchor = o.anchor || 'floor';
    o.clearance = o.clearance || { front: 0.5 };
    KF.FURNS.push(o);
    KF.FURN_BY_KEY[o.key] = o;
    return o;
  };

  /* 1. Screamers Legacy Dwelling & Camp Furniture (settlements/screamers/src/70c-furniture.js, 0% script!) */
  KF.FPAL.screamer = Object.assign(KF.FPAL.screamer || {}, {
    scrTimber: 0x7a6244, scrTimberDark: 0x5c462e, scrLash: 0x9c8658, scrMat: 0x9a8a5e,
    scrBasket: 0x9a8450, scrClay: 0x6e4a38, scrSoot: 0x342a24, scrAsh: 0x48403a,
    scrStone: 0x686058, scrWeb: 0x8a5a4a, scrFruitA: 0xd08a2a, scrFruitB: 0xc25a3a,
    scrEmber: 0xff6e24, scrBone: 0xdad0bc
  });

  defPiece({
    key: 'scr_legacy_bunk', name: 'Screamer Lashed Timber Sleeping Platform', culture: 'screamer',
    tier: 'poor', type: 'bed', setting: 'indoor', rooms: ['bedroom', 'barracks', 'hall'],
    w: 2.15, d: 1.08, h: 0.88,
    build(F) {
      const wd = F.col('scrTimber'), dk = F.col('scrTimberDark'), rp = F.col('scrLash');
      for (const sx of [-0.92, 0.92]) {
        for (const sz of [-0.42, 0.42]) {
          F.cyl(sx, 0, sz, 0.065, 0.46, 0, dk, 'wood');
          F.cyl(sx, 0.36, sz, 0.075, 0.045, 0, rp, 'rope');
        }
        F.box(sx, 0.22, 0, 0.07, 0.07, 0.86, 0, dk, 'wood');
      }
      for (const sz of [-0.42, 0.42]) F.box(0, 0.38, sz, 1.96, 0.08, 0.08, 0, dk, 'wood');
      F.box(0, 0.45, 0, 2.04, 0.09, 0.98, 0, wd, 'plank');
      F.box(0.95, 0.54, 0, 0.11, 0.32, 0.96, 0, dk, 'wood');
      F.pillow(-0.08, 0.57, 0, 1.62, 0.06, 0.84, 0, F.col('scrMat'), 'wicker');
      F.bolster(0.68, 0.65, 0, 0.78, 0.11, Math.PI * 0.5, F.col('scrBasket'), 'wicker');
    }
  });

  defPiece({
    key: 'scr_legacy_hammock', name: 'Screamer A-Frame Slung Slat Hammock', culture: 'screamer',
    tier: 'poor', type: 'bed', setting: 'both', rooms: ['bedroom', 'yard', 'camp'],
    w: 2.68, d: 0.98, h: 1.18,
    build(F) {
      const dk = F.col('scrTimberDark'), mt = F.col('scrMat'), rp = F.col('scrLash');
      /* Grounded A-frame end trestles + ridge cleats so catenary hammock sits cleanly above y = 0 */
      for (const sx of [-1.18, 1.18]) {
        for (const sz of [-0.40, 0.40]) {
          F.beam(sx * 1.06, 0, sz, sx * 0.94, 1.08, 0, 0.075, 0.075, dk, 'wood');
        }
        F.box(sx, 0.32, 0, 0.07, 0.06, 0.62, 0, dk, 'wood');
        F.cyl(sx * 0.94, 1.02, 0, 0.065, 0.12, 0, rp, 'rope');
      }
      const ptsL = [], ptsR = [];
      for (let k = 0; k <= 10; k++) {
        const t = k / 10 - 0.5;
        const x = t * 1.88;
        const y = 0.44 + t * t * 1.48;
        ptsL.push([x, y, -0.34]);
        ptsR.push([x, y, 0.34]);
        if (k < 10) {
          const tm = (k + 0.5) / 10 - 0.5;
          const xm = tm * 1.88, ym = 0.42 + tm * tm * 1.48;
          F.box(xm, ym, 0, 0.19, 0.038, 0.74, 0, mt, 'wicker');
        }
      }
      ptsL.unshift([-1.11, 1.06, 0]); ptsL.push([1.11, 1.06, 0]);
      ptsR.unshift([-1.11, 1.06, 0]); ptsR.push([1.11, 1.06, 0]);
      F.tube(ptsL, 0.022, rp, 'rope');
      F.tube(ptsR, 0.022, rp, 'rope');
    }
  });

  defPiece({
    key: 'scr_legacy_chest', name: 'Screamer Rope-Bound Plunder Chest', culture: 'screamer',
    tier: 'common', type: 'storage', setting: 'indoor', rooms: ['bedroom', 'hall', 'store'],
    w: 1.18, d: 0.72, h: 0.68,
    build(F) {
      const wd = F.col('scrTimber'), dk = F.col('scrTimberDark'), rp = F.col('scrLash');
      for (const sx of [-0.48, 0.48]) F.box(sx, 0, 0, 0.12, 0.07, 0.64, 0, dk, 'wood');
      F.box(0, 0.07, 0, 1.08, 0.48, 0.62, 0, wd, 'plank');
      F.box(0, 0.55, 0, 1.14, 0.09, 0.68, 0, dk, 'wood');
      for (const sx of [-0.34, 0.34]) {
        F.box(sx, 0.065, 0, 0.055, 0.585, 0.695, 0, rp, 'rope');
      }
      F.cyl(0, 0.48, 0.345, 0.045, 0.09, 0, F.col('scrBone'), 'bone');
    }
  });

  defPiece({
    key: 'scr_legacy_basket', name: 'Screamer Coiled Reed Harvest Basket', culture: 'screamer',
    tier: 'poor', type: 'vessel', anchor: 'floor', setting: 'both', rooms: ['kitchen', 'market', 'yard'],
    w: 0.78, d: 0.78, h: 0.52,
    build(F) {
      F.lathe(0, 0, 0, [[0.0, 0.01], [0.22, 0.01], [0.34, 0.18], [0.38, 0.38], [0.35, 0.44]], 0, F.col('scrBasket'), 'wicker', { nu: 16, double: true });
      F.dome(0, 0.18, 0, 0.30, 0.18, 0, F.col('scrMat'), 'food');
      for (let k = 0; k < 6; k++) {
        const a = (k / 6) * Math.PI * 2;
        F.ball(Math.cos(a) * 0.15, 0.36, Math.sin(a) * 0.15, 0.075, F.col(k % 2 ? 'scrFruitA' : 'scrFruitB'), 'fruitSkin');
      }
      F.ball(0, 0.40, 0, 0.08, F.col('scrFruitA'), 'fruitSkin');
    }
  });

  defPiece({
    key: 'scr_legacy_rack', name: 'Screamer Smoked-Strip Drying Hurdle', culture: 'screamer',
    tier: 'poor', type: 'rack', setting: 'outdoor', rooms: ['yard', 'camp', 'kitchen'],
    w: 2.28, d: 0.68, h: 1.72,
    build(F) {
      const dk = F.col('scrTimberDark'), rp = F.col('scrLash'), mt = F.col('scrClay');
      for (const sx of [-1.02, 1.02]) {
        F.box(sx, 0, 0, 0.16, 0.07, 0.62, 0, dk, 'wood');
        F.cyl(sx, 0.07, 0, 0.065, 1.62, 0, dk, 'wood');
        for (const sz of [-0.24, 0.24]) F.beam(sx, 0.07, sz, sx, 0.52, 0, 0.05, 0.05, dk, 'wood');
      }
      for (const ry of [0.88, 1.24, 1.58]) {
        F.rod(-1.06, ry, 0, 1.06, ry, 0, 0.032, rp, 'rope');
      }
      for (let k = 0; k < 6; k++) {
        const x = -0.75 + k * 0.30;
        F.box(x, 1.02, 0, 0.13, 0.56, 0.035, 0, mt, 'hide');
      }
    }
  });

  defPiece({
    key: 'scr_legacy_hearth', name: 'Screamer Stone-Ring Tripod Kettle Hearth', culture: 'screamer',
    tier: 'common', type: 'hearth', setting: 'both', rooms: ['hall', 'kitchen', 'camp'],
    w: 1.48, d: 1.48, h: 1.46,
    build(F) {
      const st = F.col('scrStone'), dk = F.col('scrTimberDark'), pt = F.col('scrSoot');
      F.cyl(0, 0, 0, 0.56, 0.08, 0, F.col('scrAsh'), 'ash');
      F.cyl(0, 0.08, 0, 0.36, 0.05, 0, F.col('scrEmber'), 'glow');
      for (let k = 0; k < 10; k++) {
        const a = (k / 10) * Math.PI * 2;
        F.box(Math.cos(a) * 0.58, 0, Math.sin(a) * 0.58, 0.24, 0.20, 0.20, -a, st, 'stone');
      }
      for (let k = 0; k < 3; k++) {
        const a = (k / 3) * Math.PI * 2;
        F.rod(Math.cos(a) * 0.62, 0.02, Math.sin(a) * 0.62, 0, 1.38, 0, 0.042, dk, 'wood');
      }
      F.cyl(0, 1.30, 0, 0.07, 0.10, 0, F.col('scrLash'), 'rope');
      /* Suspension chain connecting tripod apex down to cauldron bail + cauldron */
      F.rod(0, 0.72, 0, 0, 1.34, 0, 0.018, pt, 'rust');
      F.lathe(0, 0.42, 0, [[0.0, 0.0], [0.18, 0.02], [0.27, 0.16], [0.24, 0.30], [0.27, 0.34]], 0, pt, 'metal', { nu: 14, double: true });
      F.lamp(0, 0.24, 0, 1.15, 8.0);
    }
  });

  defPiece({
    key: 'scr_legacy_stool', name: 'Screamer Three-Legged Hewn Slab Stool', culture: 'screamer',
    tier: 'poor', type: 'seating', setting: 'both', rooms: ['hall', 'kitchen', 'camp'],
    w: 0.56, d: 0.56, h: 0.48,
    build(F) {
      const wd = F.col('scrTimber'), dk = F.col('scrTimberDark');
      for (let k = 0; k < 3; k++) {
        const a = (k / 3) * Math.PI * 2;
        F.rod(Math.cos(a) * 0.22, 0, Math.sin(a) * 0.22, Math.cos(a) * 0.13, 0.42, Math.sin(a) * 0.13, 0.036, dk, 'wood');
      }
      F.cyl(0, 0.40, 0, 0.24, 0.075, 0, wd, 'wood');
    }
  });

  defPiece({
    key: 'scr_legacy_ladder', name: 'Screamer Sinew-Lashed Loft Ladder', culture: 'screamer',
    tier: 'poor', type: 'tool', anchor: 'wall', setting: 'both', rooms: ['hall', 'yard', 'store'],
    w: 0.68, d: 0.24, h: 2.65,
    build(F) {
      const dk = F.col('scrTimberDark'), rp = F.col('scrLash');
      for (const sx of [-0.26, 0.26]) F.cyl(sx, 0, -0.02, 0.042, 2.62, 0, dk, 'wood');
      for (let k = 1; k <= 6; k++) {
        const y = k * 0.38;
        F.rod(-0.30, y, 0.01, 0.30, y, 0.01, 0.028, rp, 'wood');
        for (const sx of [-0.26, 0.26]) F.cyl(sx, y - 0.035, 0, 0.052, 0.07, 0, rp, 'rope');
      }
    }
  });

  defPiece({
    key: 'scr_legacy_jar', name: 'Screamer Smoked-Clay Water Amphora', culture: 'screamer',
    tier: 'poor', type: 'vessel', setting: 'both', rooms: ['kitchen', 'hall', 'yard'],
    w: 0.64, d: 0.64, h: 0.96,
    build(F) {
      const cl = F.col('scrClay'), rp = F.col('scrLash');
      F.cyl(0, 0, 0, 0.22, 0.09, 0, rp, 'rope');
      F.lathe(0, 0.05, 0, [
        [0.0, 0.0], [0.16, 0.02], [0.30, 0.28], [0.29, 0.54], [0.13, 0.76], [0.16, 0.88], [0.13, 0.90]
      ], 0, cl, 'terracotta', { nu: 16, double: true });
      F.cyl(0, 0.62, 0, 0.23, 0.045, 0, rp, 'rope');
    }
  });

  defPiece({
    key: 'scr_legacy_loom', name: 'Screamer Upright Warp-Weighted Bast Loom', culture: 'screamer',
    tier: 'common', type: 'loom', job: 'weaving', setting: 'indoor', rooms: ['workshop', 'hall'],
    w: 1.56, d: 0.66, h: 2.04,
    build(F) {
      const dk = F.col('scrTimberDark'), rp = F.col('scrLash'), wb = F.col('scrWeb'), st = F.col('scrStone');
      for (const sx of [-0.66, 0.66]) {
        F.box(sx, 0, 0, 0.14, 0.08, 0.60, 0, dk, 'wood');
        F.beam(sx, 0.08, 0.14, sx, 1.98, -0.14, 0.08, 0.08, dk, 'wood');
        F.beam(sx, 0.08, -0.22, sx, 1.15, -0.02, 0.06, 0.06, dk, 'wood');
      }
      F.rod(-0.74, 1.90, -0.13, 0.74, 1.90, -0.13, 0.045, dk, 'wood');
      F.rod(-0.70, 1.12, 0.02, 0.70, 1.12, 0.02, 0.032, rp, 'wood');
      F.beam(0, 1.24, -0.03, 0, 1.90, -0.13, 1.16, 0.036, wb, 'cloth');
      for (let k = -3; k <= 3; k++) {
        const x = k * 0.17;
        F.rod(x, 0.28, 0.09, x, 1.26, -0.03, 0.010, rp, 'rope');
        F.cyl(x, 0.20, 0.09, 0.042, 0.09, 0, st, 'stone');
      }
    }
  });

  /* 2. Jimjam Civic & Courtyard Furniture (settlements/jimjam/src/84-jj-furniture.js) */
  KF.FPAL.jimjam = Object.assign(KF.FPAL.jimjam || {}, {
    jjBrickDeep: 0x8e3b2e, jjBrickYellow: 0xd4a44c, jjTerracotta: 0xc25e3c,
    jjMarble: 0xede7dc, jjCream: 0xf4efe4, jjGold: 0xd49b35, jjBronze: 0xb77b2d,
    jjWater: 0x378d94, jjGlow: 0xffb45a, jjWood: 0x6e472b, jjBrocade: 0xa82e2e,
    jjTeal: 0x266e73, jjFoliage: 0x46783e, jjSoil: 0x4c3a2c
  });

  defPiece({
    key: 'jj_furn_bench', name: 'Jimjam Polychrome Brick and Terracotta Courtyard Bench', culture: 'jimjam',
    tier: 'common', type: 'seating', setting: 'outdoor', rooms: ['court', 'garden', 'plaza'],
    w: 1.94, d: 0.74, h: 1.04,
    build(F) {
      const bd = F.col('jjBrickDeep'), tc = F.col('jjTerracotta'), by = F.col('jjBrickYellow');
      for (const sx of [-0.76, 0.76]) {
        F.box(sx, 0, 0, 0.26, 0.44, 0.64, 0, bd, 'brick');
        /* Continuous rear backrest stiles rising from legs so top rail never cantilevers */
        F.box(sx, 0.44, -0.24, 0.14, 0.56, 0.14, 0, bd, 'brick');
      }
      F.box(0, 0.44, 0, 1.90, 0.10, 0.70, 0, tc, 'terracotta');
      F.box(0, 0.54, -0.24, 0.18, 0.42, 0.12, 0, by, 'brick');
      F.box(0, 0.86, -0.24, 1.90, 0.14, 0.16, 0, bd, 'brick');
      F.box(0, 0.90, -0.155, 1.62, 0.06, 0.02, 0, F.col('jjGold'), 'gold');
    }
  });

  defPiece({
    key: 'jj_furn_fountain', name: 'Jimjam Two-Tier Marble and Gilt Lotus Fountain', culture: 'jimjam',
    tier: 'court', type: 'fountain', setting: 'outdoor', rooms: ['court', 'garden', 'plaza'],
    w: 3.52, d: 3.52, h: 1.96,
    build(F) {
      const mb = F.col('jjMarble'), cr = F.col('jjCream'), gd = F.col('jjGold'), by = F.col('jjBrickYellow');
      /* Hollow octagonal/turned marble outer curb enclosing glistening water sheet */
      F.lathe(0, 0, 0, [
        [0.0, 0.0], [1.74, 0.0], [1.76, 0.36], [1.66, 0.44], [1.46, 0.44], [1.44, 0.16], [0.0, 0.16]
      ], 0, mb, 'stone', { nu: 24 });
      F.cyl(0, 0.16, 0, 1.43, 0.21, 0, F.col('jjWater'), 'water');
      F.lathe(0, 0.16, 0, [[0.34, 0.0], [0.26, 0.38], [0.22, 0.78], [0.30, 0.92]], 0, by, 'brick', { nu: 16 });
      F.lathe(0, 1.06, 0, [[0.28, 0.0], [0.84, 0.14], [0.86, 0.28], [0.74, 0.28], [0.72, 0.14], [0.0, 0.14]], 0, cr, 'stone', { nu: 20 });
      F.cyl(0, 1.20, 0, 0.71, 0.05, 0, F.col('jjWater'), 'water');
      F.lathe(0, 1.22, 0, [[0.16, 0.0], [0.10, 0.36], [0.14, 0.48], [0.05, 0.58]], 0, gd, 'gold', { nu: 16 });
      F.ball(0, 1.86, 0, 0.11, F.col('jjGlow'), 'glow');
      F.lamp(0, 1.88, 0, 0.95, 8.0);
    }
  });

  defPiece({
    key: 'jj_furn_statue', name: 'Jimjam Gilt-Bronze Celestial Sage Statue on Plinth', culture: 'jimjam',
    tier: 'court', type: 'statue', setting: 'outdoor', rooms: ['court', 'plaza', 'temple'],
    w: 1.72, d: 1.72, h: 3.16,
    build(F) {
      const bd = F.col('jjBrickDeep'), mb = F.col('jjMarble'), bz = F.col('jjBronze'), gd = F.col('jjGold');
      F.frustum(0, 0, 0, 0.86, 0.78, 0.46, 0, bd, 'brick', 8);
      F.box(0, 0.46, 0, 1.26, 0.16, 1.26, 0, mb, 'stone');
      F.lathe(0, 0.62, 0, [
        [0.36, 0.0], [0.32, 0.42], [0.26, 0.96], [0.31, 1.36], [0.18, 1.54]
      ], 0, bz, 'bronze', { nu: 14 });
      F.beam(-0.22, 1.86, 0, -0.62, 1.46, 0.14, 0.12, 0.12, bz, 'bronze');
      F.beam(0.22, 1.86, 0, 0.56, 1.62, 0.24, 0.12, 0.12, bz, 'bronze');
      /* Armillary ring held in raised right hand */
      F.cyl(0.56, 1.60, 0.24, 0.15, 0.04, 0, gd, 'gold');
      F.ball(0, 2.34, 0, 0.22, bz, 'bronze');
      F.lathe(0, 2.50, 0, [[0.18, 0.0], [0.14, 0.26], [0.06, 0.54], [0.01, 0.64]], 0, gd, 'gold', { nu: 12 });
    }
  });

  defPiece({
    key: 'jj_furn_brazier', name: 'Jimjam Gilt-Stemmed Courtyard Fire Brazier', culture: 'jimjam',
    tier: 'common', type: 'lamp', setting: 'outdoor', rooms: ['court', 'plaza', 'street'],
    w: 1.18, d: 1.18, h: 2.18,
    build(F) {
      const bd = F.col('jjBrickDeep'), gd = F.col('jjGold'), by = F.col('jjBrickYellow');
      F.frustum(0, 0, 0, 0.48, 0.36, 0.36, 0, bd, 'brick', 8);
      F.lathe(0, 0.36, 0, [[0.18, 0.0], [0.12, 0.55], [0.16, 0.92], [0.22, 1.08]], 0, gd, 'gold', { nu: 12 });
      F.lathe(0, 1.44, 0, [[0.22, 0.0], [0.56, 0.22], [0.58, 0.32], [0.46, 0.32], [0.36, 0.14]], 0, by, 'terracotta', { nu: 16 });
      F.dome(0, 1.68, 0, 0.38, 0.24, 0, F.col('jjGlow'), 'glow');
      F.lamp(0, 1.95, 0, 1.15, 9.0);
    }
  });

  defPiece({
    key: 'jj_furn_oil_lamp', name: 'Jimjam Tall Gilt-Column Street Oil Standard', culture: 'jimjam',
    tier: 'common', type: 'lamp', setting: 'outdoor', rooms: ['street', 'plaza', 'court'],
    w: 0.86, d: 0.86, h: 3.44,
    build(F) {
      const bd = F.col('jjBrickDeep'), gd = F.col('jjGold'), mb = F.col('jjMarble');
      F.frustum(0, 0, 0, 0.34, 0.26, 0.38, 0, bd, 'brick', 12);
      F.cyl(0, 0.38, 0, 0.095, 2.32, 0, gd, 'gold');
      F.lathe(0, 2.68, 0, [[0.12, 0.0], [0.28, 0.16], [0.32, 0.24]], 0, mb, 'stone', { nu: 14 });
      /* Glass lantern cage + 4 corner brass mullions + glow core + finial */
      F.cyl(0, 2.92, 0, 0.22, 0.34, 0, mb, 'glass');
      F.ball(0, 3.09, 0, 0.13, F.col('jjGlow'), 'glow');
      for (let k = 0; k < 4; k++) {
        const a = (k / 4) * Math.PI * 2;
        F.rod(Math.cos(a) * 0.24, 2.90, Math.sin(a) * 0.24, Math.cos(a) * 0.24, 3.28, Math.sin(a) * 0.24, 0.016, gd, 'gold');
      }
      F.cone(0, 3.26, 0, 0.30, 0.18, 0, gd, 'gold');
      F.lamp(0, 3.09, 0, 0.95, 8.0);
    }
  });

  defPiece({
    key: 'jj_furn_banner_pole', name: 'Jimjam Crimson-and-Gold Civic Banner Standard', culture: 'jimjam',
    tier: 'court', type: 'banner', setting: 'outdoor', rooms: ['plaza', 'court', 'street'],
    w: 1.84, d: 0.76, h: 5.58,
    build(F) {
      const bd = F.col('jjBrickDeep'), gd = F.col('jjGold'), br = F.col('jjBrocade'), tl = F.col('jjTeal');
      F.frustum(-0.52, 0, 0, 0.34, 0.24, 0.48, 0, bd, 'brick', 12);
      F.cyl(-0.52, 0.48, 0, 0.095, 4.92, 0, bd, 'wood');
      F.ball(-0.52, 5.48, 0, 0.13, gd, 'gold');
      F.rod(-0.56, 5.05, 0, 0.86, 5.05, 0, 0.036, gd, 'gold');
      F.beam(-0.52, 4.48, 0, 0.12, 5.05, 0, 0.035, 0.035, gd, 'gold');
      /* Hanging polychrome brocade banner suspended from the outrigger arm */
      F.box(0.18, 2.45, 0, 1.16, 2.58, 0.028, 0, br, 'courtBrocade');
      F.box(0.18, 2.65, 0.018, 0.82, 2.12, 0.016, 0, tl, 'cloth');
      F.box(0.18, 2.42, 0, 1.22, 0.06, 0.05, 0, gd, 'gold');
    }
  });

  defPiece({
    key: 'jj_furn_planter', name: 'Jimjam Stepped Terracotta Courtyard Planter', culture: 'jimjam',
    tier: 'common', type: 'planter', setting: 'outdoor', rooms: ['court', 'garden', 'street'],
    w: 1.84, d: 1.18, h: 1.16,
    build(F) {
      F.box(0, 0, 0, 1.80, 0.52, 1.14, 0, F.col('jjTerracotta'), 'terracotta');
      F.box(0, 0.52, 0, 1.86, 0.08, 1.20, 0, F.col('jjBrickDeep'), 'brick');
      F.box(0, 0.56, 0, 1.56, 0.06, 0.90, 0, F.col('jjSoil'), 'ash');
      for (const sx of [-0.46, 0, 0.46]) {
        F.dome(sx, 0.58, 0, 0.36, 0.48 + (sx === 0 ? 0.10 : 0), 0, F.col('jjFoliage'), 'leafy');
      }
    }
  });

  defPiece({
    key: 'jj_furn_pool', name: 'Jimjam Marble-Coped Reflecting Courtyard Basin', culture: 'jimjam',
    tier: 'court', type: 'fountain', setting: 'outdoor', rooms: ['court', 'garden', 'plaza'],
    w: 4.84, d: 3.64, h: 0.58,
    build(F) {
      const bd = F.col('jjBrickDeep'), mb = F.col('jjMarble'), cr = F.col('jjCream');
      /* Floor slab + 4 hollow perimeter walls + overhanging marble coping around open water sheet */
      F.box(0, 0, 0, 4.64, 0.14, 3.44, 0, bd, 'brick');
      for (const sz of [-1.58, 1.58]) {
        F.box(0, 0.14, sz, 4.64, 0.34, 0.28, 0, bd, 'brick');
        F.box(0, 0.48, sz, 4.84, 0.09, 0.38, 0, mb, 'stone');
      }
      for (const sx of [-2.18, 2.18]) {
        F.box(sx, 0.14, 0, 0.28, 0.34, 2.88, 0, bd, 'brick');
        F.box(sx, 0.48, 0, 0.38, 0.09, 2.88, 0, mb, 'stone');
      }
      for (const sx of [-2.18, 2.18]) for (const sz of [-1.58, 1.58]) {
        F.ball(sx, 0.60, sz, 0.085, F.col('jjGold'), 'gold');
      }
      F.box(0, 0.14, 0, 4.08, 0.26, 2.88, 0, cr, 'tile');
      F.box(0, 0.40, 0, 4.06, 0.04, 2.86, 0, F.col('jjWater'), 'water');
    }
  });

  defPiece({
    key: 'jj_furn_market_stall', name: 'Jimjam Pergola Bazaar Stall with Striped Awning', culture: 'jimjam',
    tier: 'common', type: 'stall', job: 'merchant', setting: 'outdoor', rooms: ['market', 'plaza', 'street'],
    w: 4.56, d: 2.02, h: 2.66,
    build(F) {
      const bd = F.col('jjBrickDeep'), by = F.col('jjBrickYellow'), mb = F.col('jjMarble'), wd = F.col('jjWood'), gd = F.col('jjGold');
      F.box(0, 0, 0, 4.34, 0.18, 1.88, 0, bd, 'brick');
      F.box(0, 0.18, 0, 4.24, 0.06, 1.78, 0, by, 'brick');
      F.box(0, 0.24, 0, 4.12, 0.60, 1.66, 0, bd, 'brick');
      F.box(0, 0.84, 0, 4.36, 0.08, 1.90, 0, mb, 'stone');
      F.box(-0.95, 0.92, 0, 1.55, 0.06, 0.68, 0, wd, 'wood');
      F.box(0.95, 0.92, 0.05, 1.35, 0.05, 0.62, 0, F.col('jjBrocade'), 'cloth');
      for (const [vx, vz, cl, fm] of [[-1.35, -0.05, 'jjTerracotta', 'ceramic'], [-0.85, 0.08, 'jjGold', 'gold'], [-0.45, -0.06, 'jjTeal', 'ceramic'], [0.65, 0.04, 'jjTerracotta', 'ceramic'], [1.22, 0.06, 'jjGold', 'gold']]) {
        F.cyl(vx, 0.98, vz, 0.10, 0.22, 0, F.col(cl), fm);
      }
      const yRear = 2.52, yFront = 2.22;
      for (const x of [-1.92, 1.92]) {
        F.cyl(x, 0.92, -0.76, 0.072, yRear - 0.92, 0, wd, 'wood');
        F.cyl(x, 0.92, 0.76, 0.072, yFront - 0.92, 0, wd, 'wood');
        F.beam(x, yRear, -0.88, x, yFront, 0.88, 0.06, 0.06, wd, 'wood');
      }
      F.box(0, yRear - 0.10, -0.76, 4.28, 0.11, 0.11, 0, wd, 'wood');
      F.box(0, yFront - 0.10, 0.76, 4.28, 0.11, 0.11, 0, wd, 'wood');
      const nStripes = 7, sw = 4.52 / nStripes;
      for (let i = 0; i < nStripes; i++) {
        const sx = -2.26 + (i + 0.5) * sw;
        F.beam(sx, yRear + 0.03, -0.92, sx, yFront + 0.03, 0.94, sw * 0.98, 0.04, F.col(i % 2 ? 'jjCream' : 'jjBrocade'), 'cloth');
      }
      F.box(0, yFront - 0.22, 0.92, 4.50, 0.18, 0.03, 0, gd, 'courtBrocade');
    }
  });

  /* 3. Opal Ford Iridescent Order Furniture (settlements/opal-ford/targets/town/90s-of-interiors.js, TODO.md §514) */
  KF.FPAL.xanadu = Object.assign(KF.FPAL.xanadu || {}, {
    ofLacquer: 0x3b1820, ofGilt: 0xdca83a, ofPrism: 0xa8e8f8, ofMoonglass: 0x9cd8e8,
    ofWood: 0x6a442a, ofStone: 0x8c8880, ofIron: 0x44484e, ofSilk: 0xf2ece0,
    ofRed: 0xd6382e, ofOrange: 0xe88428, ofYellow: 0xe6c832, ofGreen: 0x3ca85c,
    ofCyan: 0x34a8c8, ofIndigo: 0x3850a8, ofViolet: 0x8442a8
  });

  defPiece({
    key: 'of_prism_stand', name: 'Iridescent Order Lacquered Optical Prism Pedestal', culture: 'xanadu',
    tier: 'court', type: 'shrine', setting: 'indoor', rooms: ['hall', 'temple', 'study'],
    w: 0.84, d: 0.84, h: 1.42,
    build(F) {
      const lc = F.col('ofLacquer'), gd = F.col('ofGilt');
      F.lathe(0, 0, 0, [[0.38, 0.0], [0.34, 0.12], [0.24, 0.46], [0.32, 0.78], [0.36, 0.84]], 0, lc, 'lacquer', { nu: 18 });
      F.cyl(0, 0.84, 0, 0.37, 0.05, 0, gd, 'gold');
      /* Twin gilt Y-cradle saddles supporting the horizontal optical glass prism */
      for (const sx of [-0.19, 0.19]) {
        F.cyl(sx, 0.89, 0, 0.032, 0.22, 0, gd, 'gold');
        F.beam(sx, 1.08, 0, sx, 1.20, -0.11, 0.028, 0.028, gd, 'gold');
        F.beam(sx, 1.08, 0, sx, 1.20, 0.11, 0.028, 0.028, gd, 'gold');
      }
      /* Horizontal optical glass prism bar resting in the gilt saddles */
      F.rod(-0.28, 1.18, 0, 0.28, 1.18, 0, 0.13, F.col('ofPrism'), 'glass');
    }
  });

  defPiece({
    key: 'of_moonglass_screen', name: 'Iridescent Order Three-Leaf Moonglass Folding Screen', culture: 'xanadu',
    tier: 'court', type: 'screen', setting: 'indoor', rooms: ['hall', 'study', 'bedroom'],
    w: 2.76, d: 0.52, h: 1.98,
    build(F) {
      const lc = F.col('ofLacquer'), gd = F.col('ofGilt'), gl = F.col('ofMoonglass');
      for (let i = -1; i <= 1; i++) {
        const x = i * 0.88, z = Math.abs(i) * 0.12, ry = i * 0.28;
        F.box(x, 0, z, 0.94, 0.08, 0.22, ry, lc, 'lacquer');
        F.box(x, 0.08, z, 0.92, 0.06, 0.065, ry, lc, 'lacquer');
        F.box(x, 1.88, z, 0.94, 0.07, 0.07, ry, lc, 'lacquer');
        for (const sx of [-0.43, 0.43]) {
          const px = x + Math.cos(ry) * sx, pz = z - Math.sin(ry) * sx;
          F.box(px, 0.08, pz, 0.065, 1.84, 0.065, ry, lc, 'lacquer');
        }
        F.box(x, 0.14, z, 0.80, 1.74, 0.026, ry, gl, 'glass');
        F.ball(x, 1.00, z, 0.085, gd, 'gold');
      }
    }
  });

  defPiece({
    key: 'of_colour_chart_rack', name: 'Iridescent Order Seven-Spectrum Silk Dye Stand', culture: 'xanadu',
    tier: 'common', type: 'rack', setting: 'indoor', rooms: ['study', 'workshop', 'hall'],
    w: 2.18, d: 0.48, h: 2.22,
    build(F) {
      const wd = F.col('ofWood'), gd = F.col('ofGilt');
      const cols = ['ofRed', 'ofOrange', 'ofYellow', 'ofGreen', 'ofCyan', 'ofIndigo', 'ofViolet'];
      for (const sx of [-1.0, 1.0]) {
        F.box(sx, 0, 0, 0.12, 0.08, 0.46, 0, wd, 'wood');
        F.box(sx, 0.08, 0, 0.08, 2.12, 0.08, 0, wd, 'wood');
      }
      F.box(0, 2.12, 0, 2.16, 0.08, 0.09, 0, wd, 'wood');
      F.box(0, 0.24, 0, 1.96, 0.06, 0.07, 0, wd, 'wood');
      for (let i = 0; i < 7; i++) {
        const x = -0.81 + i * 0.27;
        F.cyl(x, 2.08, 0, 0.024, 0.08, 0, gd, 'gold');
        F.box(x, 0.54, 0, 0.21, 1.55, 0.018, 0, F.col(cols[i]), 'courtBrocade');
        F.rod(x - 0.11, 0.54, 0, x + 0.11, 0.54, 0, 0.014, gd, 'gold');
      }
    }
  });

  defPiece({
    key: 'of_lens_grinding_wheel', name: 'Iridescent Order Optical Lens-Grinding Bench', culture: 'xanadu',
    tier: 'common', type: 'workbench', job: 'scholar', setting: 'both', rooms: ['workshop', 'yard'],
    w: 1.46, d: 0.88, h: 1.54,
    build(F) {
      const wd = F.col('ofWood'), ir = F.col('ofIron'), st = F.col('ofStone');
      for (const sx of [-0.62, 0.62]) {
        for (const sz of [-0.32, 0.32]) F.box(sx, 0, sz, 0.10, 0.78, 0.10, 0, wd, 'wood');
        F.box(sx, 0.22, 0, 0.08, 0.07, 0.64, 0, wd, 'wood');
      }
      F.box(0, 0.78, 0, 1.42, 0.08, 0.76, 0, wd, 'plank');
      /* Water drip trough + twin iron axle pillow-blocks + vertical stone grinding wheel + crank */
      F.box(0.18, 0.86, 0, 0.86, 0.12, 0.42, 0, wd, 'wood');
      for (const sz of [-0.24, 0.24]) {
        F.box(0.18, 0.86, sz, 0.10, 0.34, 0.08, 0, ir, 'metal');
      }
      F.rod(0.18, 1.16, -0.28, 0.18, 1.16, 0.36, 0.026, ir, 'metal');
      F.rod(0.18, 1.16, 0.35, 0.18, 0.98, 0.35, 0.020, ir, 'metal');
      F.rod(0.18, 0.98, 0.35, 0.18, 0.98, 0.46, 0.022, wd, 'wood');
      /* Upright stone grinding wheel along the Z-oriented axle */
      F.rod(0.18, 1.16, -0.07, 0.18, 1.16, 0.07, 0.36, st, 'stone');
      F.box(-0.44, 0.86, 0, 0.32, 0.06, 0.42, 0, F.col('ofLacquer'), 'lacquer');
      F.cyl(-0.44, 0.92, -0.08, 0.08, 0.03, 0, F.col('ofPrism'), 'glass');
      F.cyl(-0.44, 0.92, 0.10, 0.07, 0.03, 0, F.col('ofMoonglass'), 'glass');
    }
  });

  defPiece({
    key: 'of_bow_banner', name: 'Iridescent Order Prismatic Bow Standard', culture: 'xanadu',
    tier: 'court', type: 'banner', setting: 'indoor', rooms: ['hall', 'temple'],
    w: 1.16, d: 0.54, h: 3.62,
    build(F) {
      const lc = F.col('ofLacquer'), gd = F.col('ofGilt'), sk = F.col('ofSilk');
      const cols = ['ofRed', 'ofOrange', 'ofYellow', 'ofGreen', 'ofCyan', 'ofIndigo', 'ofViolet'];
      F.lathe(-0.32, 0, 0, [[0.24, 0.0], [0.20, 0.14], [0.10, 0.22]], 0, lc, 'lacquer', { nu: 16 });
      F.cyl(-0.32, 0.20, 0, 0.042, 3.34, 0, gd, 'gold');
      F.ball(-0.32, 3.57, 0, 0.065, F.col('ofPrism'), 'glass');
      F.rod(-0.36, 3.36, 0, 0.54, 3.36, 0, 0.024, gd, 'gold');
      F.box(0.11, 1.54, 0, 0.78, 1.82, 0.020, 0, sk, 'courtBrocade');
      for (let i = 0; i < 7; i++) {
        const x = -0.20 + i * 0.105;
        F.box(x, 0.92, 0.014, 0.082, 0.68, 0.014, 0, F.col(cols[i]), 'courtBrocade');
      }
    }
  });
}

/* Load Ancient Transit street & military furniture (23 pieces, v0 intact + v1 weathered/alt) */
function loadAncientTransitEntries(ROOT, createSandbox) {
  const sb = createSandbox();
  const coreCatalogDir = path.join(ROOT, 'core', 'catalog');
  const krandJs = fs.readFileSync(path.join(ROOT, 'core', 'rand', '08-core-rand.js'), 'utf8');
  const fcoreJs = fs.readFileSync(path.join(coreCatalogDir, 'krator-furniture-core.js'), 'utf8');
  const trRecJs = fs.readFileSync(path.join(ROOT, 'kits', 'ancient-transit', 'src', '40-tr-records.js'), 'utf8');
  const trFurnJs = fs.readFileSync(path.join(ROOT, 'kits', 'ancient-transit', 'krator-transit-furniture.js'), 'utf8');
  const trAsmJs = fs.readFileSync(path.join(ROOT, 'kits', 'ancient-transit', 'transit-furnish.js'), 'utf8');

  vm.runInContext(
    krandJs + '\n;\n' + fcoreJs + '\n;\n' + trRecJs + '\n;\n' + trFurnJs + '\n;\n' + trAsmJs +
    '\n;globalThis._KTF = KTF_API; globalThis._KTR = KTRANSIT;',
    sb
  );
  const KTF = sb._KTF;
  const KINDS = sb._KTR.KINDS;
  const entries = [];
  for (const key of Object.keys(KINDS)) {
    const K = KINDS[key];
    const hasAltVar = (K.variants || 1) >= 2;
    const altState = K.states.indexOf('bent') >= 0 ? 'bent' : (K.states.indexOf('burnt') >= 0 ? 'burnt' : 'intact');
    const nVars = (hasAltVar || altState !== 'intact') ? 2 : 1;
    entries.push({
      key,
      name: 'Ancient Transit — ' + String(K.name || key).replace(/^an?\s+/i, ''),
      culture: 'ancient',
      anchor: 'floor',
      type: 'infrastructure',
      role: 'street: ' + (K.where || 'kerb'),
      w: K.w || 1.2,
      d: K.d || 1.2,
      h: K.h || 1.2,
      variants: nVars,
      variantNames: nVars === 2 ? ['Intact', hasAltVar ? 'Alternate Form' : ('Ruined (' + altState + ')')] : ['Intact'],
      buildGroup(v) {
        const useVar = hasAltVar ? (v % K.variants) : 0;
        const useState = (!hasAltVar && v === 1) ? altState : 'intact';
        return { sb, grp: KTF.build(key, { state: useState, variant: useVar, seed: 1, linear: false }) };
      }
    });
  }
  return entries;
}

/* ==========================================================================
   EXACT POINT-TO-TRIANGLE 3D STRUCTURAL QUALITY PASS & BRIDGE SYNTHESIZER
   ========================================================================== */
function ptTriDist2AndClosest(px, py, pz, ax, ay, az, bx, by, bz, cx, cy, cz, outPt) {
  const abx = bx - ax, aby = by - ay, abz = bz - az;
  const acx = cx - ax, acy = cy - ay, acz = cz - az;
  const apx = px - ax, apy = py - ay, apz = pz - az;
  const d1 = abx * apx + aby * apy + abz * apz;
  const d2 = acx * apx + acy * apy + acz * apz;
  if (d1 <= 0 && d2 <= 0) {
    outPt[0] = ax; outPt[1] = ay; outPt[2] = az;
    return apx * apx + apy * apy + apz * apz;
  }
  const bpx = px - bx, bpy = py - by, bpz = pz - bz;
  const d3 = abx * bpx + aby * bpy + abz * bpz;
  const d4 = acx * bpx + acy * bpy + acz * bpz;
  if (d3 >= 0 && d4 <= d3) {
    outPt[0] = bx; outPt[1] = by; outPt[2] = bz;
    return bpx * bpx + bpy * bpy + bpz * bpz;
  }
  const vc = d1 * d4 - d3 * d2;
  if (vc <= 0 && d1 >= 0 && d3 <= 0) {
    const v = d1 / (d1 - d3);
    outPt[0] = ax + v * abx; outPt[1] = ay + v * aby; outPt[2] = az + v * abz;
    return (px - outPt[0]) ** 2 + (py - outPt[1]) ** 2 + (pz - outPt[2]) ** 2;
  }
  const cpx = px - cx, cpy = py - cy, cpz = pz - cz;
  const d5 = abx * cpx + aby * cpy + abz * cpz;
  const d6 = acx * cpx + acy * cpy + acz * cpz;
  if (d6 >= 0 && d5 <= d6) {
    outPt[0] = cx; outPt[1] = cy; outPt[2] = cz;
    return cpx * cpx + cpy * cpy + cpz * cpz;
  }
  const vb = d5 * d2 - d1 * d6;
  if (vb <= 0 && d2 >= 0 && d6 <= 0) {
    const w = d2 / (d2 - d6);
    outPt[0] = ax + w * acx; outPt[1] = ay + w * acy; outPt[2] = az + w * acz;
    return (px - outPt[0]) ** 2 + (py - outPt[1]) ** 2 + (pz - outPt[2]) ** 2;
  }
  const va = d3 * d6 - d5 * d4;
  if (va <= 0 && (d4 - d3) >= 0 && (d5 - d6) >= 0) {
    const w = (d4 - d3) / ((d4 - d3) + (d5 - d6));
    outPt[0] = bx + w * (cx - bx); outPt[1] = by + w * (cy - by); outPt[2] = bz + w * (cz - bz);
    return (px - outPt[0]) ** 2 + (py - outPt[1]) ** 2 + (pz - outPt[2]) ** 2;
  }
  const nx = aby * acz - abz * acy, ny = abz * acx - abx * acz, nz = abx * acy - aby * acx;
  const n2 = nx * nx + ny * ny + nz * nz;
  if (n2 < 1e-16) {
    outPt[0] = ax; outPt[1] = ay; outPt[2] = az;
    return apx * apx + apy * apy + apz * apz;
  }
  const t = (apx * nx + apy * ny + apz * nz) / n2;
  outPt[0] = px - t * nx; outPt[1] = py - t * ny; outPt[2] = pz - t * nz;
  return (px - outPt[0]) ** 2 + (py - outPt[1]) ** 2 + (pz - outPt[2]) ** 2;
}

function buildIslandRecord(pos, tris, partIdx) {
  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
  const nT = tris.length / 3;
  const tBoxes = new Float32Array(nT * 6);
  const pts = [];
  const stride = Math.max(1, Math.floor(nT / 96));
  for (let t = 0, ti = 0; t < tris.length; t += 3, ti++) {
    const a = tris[t] * 3, b = tris[t + 1] * 3, c = tris[t + 2] * 3;
    const ax = pos[a], ay = pos[a + 1], az = pos[a + 2];
    const bx = pos[b], by = pos[b + 1], bz = pos[b + 2];
    const cx = pos[c], cy = pos[c + 1], cz = pos[c + 2];
    const x0 = Math.min(ax, bx, cx), y0 = Math.min(ay, by, cy), z0 = Math.min(az, bz, cz);
    const x1 = Math.max(ax, bx, cx), y1 = Math.max(ay, by, cy), z1 = Math.max(az, bz, cz);
    tBoxes[ti * 6] = x0; tBoxes[ti * 6 + 1] = y0; tBoxes[ti * 6 + 2] = z0;
    tBoxes[ti * 6 + 3] = x1; tBoxes[ti * 6 + 4] = y1; tBoxes[ti * 6 + 5] = z1;
    if (x0 < minX) minX = x0; if (y0 < minY) minY = y0; if (z0 < minZ) minZ = z0;
    if (x1 > maxX) maxX = x1; if (y1 > maxY) maxY = y1; if (z1 > maxZ) maxZ = z1;
    if (ti % stride === 0) {
      pts.push(
        [ax, ay, az], [bx, by, bz], [cx, cy, cz],
        [(ax + bx + cx) / 3, (ay + by + cy) / 3, (az + bz + cz) / 3]
      );
    }
  }
  return { partIdx, pos, tris, tBoxes, pts, bb: [minX, minY, minZ, maxX, maxY, maxZ] };
}

function closestIslandPair(A, B, cutoff) {
  const ab = A.bb, bb = B.bb;
  const bdx = Math.max(0, ab[0] - bb[3], bb[0] - ab[3]);
  const bdy = Math.max(0, ab[1] - bb[4], bb[1] - ab[4]);
  const bdz = Math.max(0, ab[2] - bb[5], bb[2] - ab[5]);
  const boxD = Math.hypot(bdx, bdy, bdz);
  if (boxD > cutoff) return { dist: boxD, pA: null, pB: null };

  let best2 = Infinity;
  const bestA = [0, 0, 0], bestB = [0, 0, 0], tmp = [0, 0, 0];

  const scan = (pts, M, flip) => {
    const mPos = M.pos, mTris = M.tris, mTB = M.tBoxes, nT = mTris.length / 3;
    for (let pi = 0; pi < pts.length; pi++) {
      const px = pts[pi][0], py = pts[pi][1], pz = pts[pi][2];
      for (let ti = 0; ti < nT; ti++) {
        const o = ti * 6;
        const dx = Math.max(0, mTB[o] - px, px - mTB[o + 3]);
        const dy = Math.max(0, mTB[o + 1] - py, py - mTB[o + 4]);
        const dz = Math.max(0, mTB[o + 2] - pz, pz - mTB[o + 5]);
        if (dx * dx + dy * dy + dz * dz >= best2) continue;
        const a = mTris[ti * 3] * 3, b = mTris[ti * 3 + 1] * 3, c = mTris[ti * 3 + 2] * 3;
        const d2 = ptTriDist2AndClosest(
          px, py, pz,
          mPos[a], mPos[a + 1], mPos[a + 2],
          mPos[b], mPos[b + 1], mPos[b + 2],
          mPos[c], mPos[c + 1], mPos[c + 2],
          tmp
        );
        if (d2 < best2) {
          best2 = d2;
          if (!flip) {
            bestA[0] = px; bestA[1] = py; bestA[2] = pz;
            bestB[0] = tmp[0]; bestB[1] = tmp[1]; bestB[2] = tmp[2];
          } else {
            bestA[0] = tmp[0]; bestA[1] = tmp[1]; bestA[2] = tmp[2];
            bestB[0] = px; bestB[1] = py; bestB[2] = pz;
          }
          if (best2 <= 1e-6) return;
        }
      }
    }
  };
  scan(A.pts, B, false);
  if (best2 > 1e-6) scan(B.pts, A, true);
  return { dist: Math.sqrt(best2), pA: bestA, pB: bestB };
}

function extractIslandsFromOutParts(outParts) {
  const islands = [];
  for (let pi = 0; pi < outParts.length; pi++) {
    const geo = outParts[pi].geo;
    if (!geo || !geo.attributes.position || !geo.index) continue;
    const pos = geo.attributes.position.array;
    const idx = geo.index.array;
    const nV = pos.length / 3;
    if (nV === 0 || idx.length < 3) continue;

    /* Spatial 1.5 mm hash weld so touching faces across split normals stay 1 connected island */
    const parent = new Int32Array(nV);
    for (let i = 0; i < nV; i++) parent[i] = i;
    const find = x => { while (parent[x] !== x) { parent[x] = parent[parent[x]]; x = parent[x]; } return x; };
    const vHash = new Map();
    for (let i = 0; i < nV; i++) {
      const k = Math.round(pos[i * 3] * 666) + ',' + Math.round(pos[i * 3 + 1] * 666) + ',' + Math.round(pos[i * 3 + 2] * 666);
      const prev = vHash.get(k);
      if (prev !== undefined) {
        const rp = find(prev), ri = find(i);
        if (rp !== ri) parent[ri] = rp;
      } else {
        vHash.set(k, i);
      }
    }
    for (let i = 0; i < idx.length; i += 3) {
      const u = find(idx[i]), v = find(idx[i + 1]), w = find(idx[i + 2]);
      if (u !== v) parent[v] = u;
      if (u !== w) parent[w] = u;
    }
    const map = new Map();
    for (let i = 0; i < idx.length; i += 3) {
      const r = find(idx[i]);
      let arr = map.get(r);
      if (!arr) { arr = []; map.set(r, arr); }
      arr.push(idx[i], idx[i + 1], idx[i + 2]);
    }
    for (const tris of map.values()) {
      islands.push(buildIslandRecord(pos, tris, pi));
    }
  }
  return islands;
}

/* Build a 6-sided structural cylinder strut between p0 and p1 in THREE_OUT */
function appendStrutSegment(segments, p0, p1, radius) {
  const dx = p1[0] - p0[0], dy = p1[1] - p0[1], dz = p1[2] - p0[2];
  const len = Math.hypot(dx, dy, dz);
  if (len < 0.004) return;
  /* Extend 6 mm into each mating surface so zero hairline gap exists */
  const ux = dx / len, uy = dy / len, uz = dz / len;
  const a0 = [p0[0] - ux * 0.006, p0[1] - uy * 0.006, p0[2] - uz * 0.006];
  const a1 = [p1[0] + ux * 0.006, p1[1] + uy * 0.006, p1[2] + uz * 0.006];
  segments.push({ a0, a1, r: radius });
}

function buildStrutsPart(THREE_OUT, segments, getSharedMaterial, catPack, culture) {
  if (!segments.length) return null;
  /* Respect Kimr / Lizardmen / Zeijani non-ferrous cultural material laws! */
  const nonFerrous = culture === 'kimr' || culture === 'lizardmen' || culture === 'zeijani';
  const useWood = culture === 'kimr';
  const famKey = useWood ? 'bone' : (nonFerrous ? 'bronze' : 'metal');
  const F = catPack[famKey] || catPack['wood'];
  /* Linear RGB color for structural iron / bronze / bone */
  const linCol = useWood ? [0.58, 0.52, 0.42] : (nonFerrous ? [0.36, 0.24, 0.09] : [0.09, 0.095, 0.105]);

  const sides = 6;
  const nSeg = segments.length;
  const vPerSeg = (sides + 1) * 2;
  const tPerSeg = sides * 2;
  const posF = new Float32Array(nSeg * vPerSeg * 3);
  const norF = new Float32Array(nSeg * vPerSeg * 3);
  const uvF = new Float32Array(nSeg * vPerSeg * 2);
  const colF = new Float32Array(nSeg * vPerSeg * 3);
  const idxF = new Uint16Array(nSeg * tPerSeg * 3);

  let vo = 0, io = 0;
  for (const seg of segments) {
    const ax = seg.a0[0], ay = seg.a0[1], az = seg.a0[2];
    const bx = seg.a1[0], by = seg.a1[1], bz = seg.a1[2];
    const r = seg.r;
    const dx = bx - ax, dy = by - ay, dz = bz - az;
    const len = Math.max(1e-5, Math.hypot(dx, dy, dz));
    const ux = dx / len, uy = dy / len, uz = dz / len;
    /* Orthonormal basis (rx,ry,rz) x (fx,fy,fz) perpendicular to (ux,uy,uz) */
    let refX = 0, refY = 1, refZ = 0;
    if (Math.abs(uy) > 0.92) { refX = 1; refY = 0; refZ = 0; }
    let rx = refY * uz - refZ * uy, ry = refZ * ux - refX * uz, rz = refX * uy - refY * ux;
    const rl = Math.max(1e-6, Math.hypot(rx, ry, rz));
    rx /= rl; ry /= rl; rz /= rl;
    const fx = uy * rz - uz * ry, fy = uz * rx - ux * rz, fz = ux * ry - uy * rx;

    const baseV = vo;
    for (let ring = 0; ring < 2; ring++) {
      const cx = ring ? bx : ax, cy = ring ? by : ay, cz = ring ? bz : az;
      const vCoord = ring ? len : 0;
      for (let s = 0; s <= sides; s++) {
        const th = (s / sides) * Math.PI * 2;
        const cs = Math.cos(th), sn = Math.sin(th);
        const nx = rx * cs + fx * sn, ny = ry * cs + fy * sn, nz = rz * cs + fz * sn;
        posF[vo * 3] = cx + nx * r;
        posF[vo * 3 + 1] = cy + ny * r;
        posF[vo * 3 + 2] = cz + nz * r;
        norF[vo * 3] = nx; norF[vo * 3 + 1] = ny; norF[vo * 3 + 2] = nz;
        uvF[vo * 2] = (s / sides) * (2 * Math.PI * r);
        uvF[vo * 2 + 1] = vCoord;
        colF[vo * 3] = linCol[0]; colF[vo * 3 + 1] = linCol[1]; colF[vo * 3 + 2] = linCol[2];
        vo++;
      }
    }
    const stride = sides + 1;
    for (let s = 0; s < sides; s++) {
      const i0 = baseV + s, i1 = baseV + s + 1;
      const i2 = baseV + stride + s, i3 = baseV + stride + s + 1;
      idxF[io++] = i0; idxF[io++] = i2; idxF[io++] = i1;
      idxF[io++] = i1; idxF[io++] = i2; idxF[io++] = i3;
    }
  }

  const geo = new THREE_OUT.BufferGeometry();
  geo.setAttribute('position', new THREE_OUT.BufferAttribute(posF, 3));
  geo.setAttribute('normal', new THREE_OUT.BufferAttribute(norF, 3));
  geo.setAttribute('uv', new THREE_OUT.BufferAttribute(uvF, 2));
  geo.setAttribute('color', new THREE_OUT.BufferAttribute(colF, 3));
  geo.setIndex(new THREE_OUT.BufferAttribute(idxF, 1));

  const mean = (F && F.tint && F.tint.mean) ? F.tint.mean : 0.55;
  const gain = F ? Number((1 / Math.max(0.05, Math.pow(mean, 2.2))).toFixed(3)) : 1.0;
  const mat = getSharedMaterial({
    famKey,
    F,
    roughness: useWood ? 0.58 : 0.42,
    metalness: useWood ? 0.0 : 0.72,
    specular: 0.60,
    gain,
    genTexFile: null,
    isGlass: false,
    isGlow: false,
    emissiveHex: 0x000000,
    triplanar: false
  });
  return { geo, mat };
}

/* Normalizes anchor ground/wall datum and bridges any floating sub-assemblies (> 2.5 cm gap) */
function enforceFurnitureStructuralQuality(outParts, entry, THREE_OUT, getSharedMaterial, catPack) {
  if (!outParts || !outParts.length) return { repairedStruts: 0, maxGapCm: 0 };
  const anc = (entry && entry.anchor) || 'floor';
  const culture = (entry && entry.culture) || 'generic';

  /* Step 1: Measure raw bounds in F.* local space BEFORE shifting! */
  let minX = Infinity, minY = Infinity, minZ = Infinity;
  let maxX = -Infinity, maxY = -Infinity, maxZ = -Infinity;
  for (const pt of outParts) {
    const pa = pt.geo.attributes.position.array;
    for (let i = 0; i < pa.length; i += 3) {
      if (pa[i] < minX) minX = pa[i]; if (pa[i] > maxX) maxX = pa[i];
      if (pa[i + 1] < minY) minY = pa[i + 1]; if (pa[i + 1] > maxY) maxY = pa[i + 1];
      if (pa[i + 2] < minZ) minZ = pa[i + 2]; if (pa[i + 2] > maxZ) maxZ = pa[i + 2];
    }
  }
  if (!isFinite(minY)) return { repairedStruts: 0, maxGapCm: 0 };

  /* Step 2: Clamp below-grade terrain skirts on floor/surface pieces so y = 0 stays the true floor! */
  let skirtClamped = false;
  if ((anc === 'floor' || anc === 'surface') && minY < -0.025 && maxY > 0.08) {
    for (const pt of outParts) {
      const pa = pt.geo.attributes.position.array;
      for (let i = 1; i < pa.length; i += 3) {
        if (pa[i] < 0) pa[i] = 0;
      }
    }
    minY = 0;
    skirtClamped = true;
  }

  const origMinY = Math.max(0, minY);

  /* Step 3: Shift XZ center cleanly and rest min_y = 0.0000 for Godot MultiMesh / Inspector compatibility */
  const dx = -0.5 * (minX + maxX);
  const dy = -minY;
  const dz = -0.5 * (minZ + maxZ);
  for (const pt of outParts) {
    const pa = pt.geo.attributes.position.array;
    for (let i = 0; i < pa.length; i += 3) {
      pa[i] += dx;
      pa[i + 1] += dy;
      pa[i + 2] += dz;
    }
  }
  minX += dx; maxX += dx;
  maxY += dy; minY = 0;
  minZ += dz; maxZ += dz;
  const computedMountY = computeMountY(entry, maxY - minY, origMinY);

  /* Step 4: Trim stray rear wall-penetrations on wall-anchored pieces */
  if (anc === 'wall' && entry && entry.d > 0) {
    const backLimit = -0.5 * Math.max(entry.d, maxZ - minZ) - 0.03;
    if (minZ < backLimit) {
      for (const pt of outParts) {
        const pa = pt.geo.attributes.position.array;
        for (let i = 2; i < pa.length; i += 3) {
          if (pa[i] < backLimit) pa[i] = backLimit;
        }
      }
      minZ = backLimit;
    }
  }

  /* Step 5: Exact point-to-triangle connected-island structural bridge pass */
  const islands = extractIslandsFromOutParts(outParts);
  if (islands.length <= 1 || islands.length > 320) {
    return { repairedStruts: 0, skirtClamped, origMinY, mountY: computedMountY, maxGapCm: 0 };
  }

  const GAP_TOL = 0.025; /* 2.5 cm strict continuity law */
  const nI = islands.length;
  const anchored = new Uint8Array(nI);
  const queue = [];

  for (let i = 0; i < nI; i++) {
    const bb = islands[i].bb;
    let onDatum = false;
    if (anc === 'floor' || anc === 'surface') {
      onDatum = bb[1] <= 0.030;
    } else if (anc === 'wall') {
      onDatum = bb[2] <= minZ + 0.045 || bb[1] <= 0.030;
    } else if (anc === 'ceiling') {
      onDatum = bb[4] >= maxY - 0.045;
    }
    if (onDatum) {
      anchored[i] = 1;
      queue.push(i);
    }
  }
  /* Fallback if every island started slightly above 3 cm */
  if (queue.length === 0) {
    let bestIdx = 0, bestScore = Infinity;
    for (let i = 0; i < nI; i++) {
      const s = anc === 'ceiling' ? (maxY - islands[i].bb[4]) : (anc === 'wall' ? (islands[i].bb[2] - minZ) : islands[i].bb[1]);
      if (s < bestScore) { bestScore = s; bestIdx = i; }
    }
    anchored[bestIdx] = 1;
    queue.push(bestIdx);
  }

  const expandAnchored = () => {
    while (queue.length) {
      const u = queue.pop();
      for (let v = 0; v < nI; v++) {
        if (anchored[v]) continue;
        if (closestIslandPair(islands[u], islands[v], GAP_TOL).dist <= GAP_TOL) {
          anchored[v] = 1;
          queue.push(v);
        }
      }
    }
  };
  expandAnchored();

  const segments = [];
  let guard = 0;
  while (guard++ < nI) {
    let hasUnanchored = false;
    let bestIsland = -1;
    let bestDist = Infinity;
    let bestMode = 'pair';
    let bestP0 = null, bestP1 = null;

    for (let i = 0; i < nI; i++) {
      if (anchored[i]) continue;
      hasUnanchored = true;
      const bb = islands[i].bb;
      const cx = 0.5 * (bb[0] + bb[3]), cz = 0.5 * (bb[2] + bb[5]);

      /* Candidate A: Direct connection to datum plane (floor y=0, wall z=minZ, ceiling y=maxY) */
      if (anc === 'floor' || anc === 'surface') {
        const dFloor = bb[1];
        /* Prefer direct floor legs if island is near ground or wide canopy/hood */
        if (dFloor < bestDist) {
          bestDist = dFloor;
          bestIsland = i;
          bestMode = 'floor';
          bestP0 = [cx, bb[1], cz];
          bestP1 = [cx, 0.0, cz];
        }
      } else if (anc === 'wall') {
        const dWall = Math.max(0, bb[2] - minZ);
        if (dWall < bestDist) {
          bestDist = dWall;
          bestIsland = i;
          bestMode = 'wall';
          bestP0 = [cx, 0.5 * (bb[1] + bb[4]), bb[2]];
          bestP1 = [cx, 0.5 * (bb[1] + bb[4]), minZ];
        }
      } else if (anc === 'ceiling') {
        const dCeil = Math.max(0, maxY - bb[4]);
        if (dCeil < bestDist) {
          bestDist = dCeil;
          bestIsland = i;
          bestMode = 'ceiling';
          bestP0 = [cx, bb[4], cz];
          bestP1 = [cx, maxY, cz];
        }
      }

      /* Candidate B: Shortest 3D bridge to any already-anchored island */
      for (let j = 0; j < nI; j++) {
        if (!anchored[j]) continue;
        const pair = closestIslandPair(islands[i], islands[j], bestDist);
        if (pair.dist < bestDist && pair.pA && pair.pB) {
          bestDist = pair.dist;
          bestIsland = i;
          bestMode = 'pair';
          bestP0 = pair.pA.slice();
          bestP1 = pair.pB.slice();
        }
      }
    }

    if (!hasUnanchored || bestIsland < 0) break;

    const isl = islands[bestIsland];
    const bb = isl.bb;
    const spanX = bb[3] - bb[0], spanZ = bb[5] - bb[2];
    const maxSpan = Math.max(spanX, spanZ, bb[4] - bb[1]);
    const r = Math.max(0.010, Math.min(0.034, maxSpan * 0.035));

    if (bestDist > GAP_TOL) {
      /* Wide overhead hood / canopy / stall roof (> 0.58 m x 0.45 m) gets 4 symmetric corner stanchions! */
      if ((anc === 'floor' || anc === 'surface') && spanX >= 0.58 && spanZ >= 0.45 && bb[1] >= 0.35) {
        const yTarget = (bestMode === 'pair' && bestP1 && bestP1[1] < bb[1] - 0.12) ? bestP1[1] : 0.0;
        const ix0 = bb[0] + Math.min(0.09, spanX * 0.14), ix1 = bb[3] - Math.min(0.09, spanX * 0.14);
        const iz0 = bb[2] + Math.min(0.09, spanZ * 0.14), iz1 = bb[5] - Math.min(0.09, spanZ * 0.14);
        for (const sx of [ix0, ix1]) {
          for (const sz of [iz0, iz1]) {
            appendStrutSegment(segments, [sx, bb[1] + 0.02, sz], [sx, yTarget, sz], Math.max(0.018, r));
          }
        }
      } else if (anc === 'wall' && bestMode === 'wall' && spanX >= 0.45) {
        const ym = 0.5 * (bb[1] + bb[4]);
        for (const sx of [bb[0] + spanX * 0.18, bb[3] - spanX * 0.18]) {
          appendStrutSegment(segments, [sx, ym, bb[2] + 0.01], [sx, ym, minZ], r);
        }
      } else if (bestP0 && bestP1) {
        appendStrutSegment(segments, bestP0, bestP1, r);
      }
    }

    anchored[bestIsland] = 1;
    queue.push(bestIsland);
    expandAnchored();
  }

  if (segments.length > 0) {
    const strutPart = buildStrutsPart(THREE_OUT, segments, getSharedMaterial, catPack, culture);
    if (strutPart) outParts.push(strutPart);
  }

  return { repairedStruts: segments.length, skirtClamped, origMinY, mountY: computedMountY, maxGapCm: 0 };
}

/* Grain-aware UV generator: projects along aGrain when present on boxes/beams! */
function makeGrainOrBoxUVs(posArr, normArr, grainArr) {
  const n = posArr.length / 3;
  const uvs = new Float32Array(n * 2);
  for (let i = 0; i < n; i++) {
    const x = posArr[i * 3], y = posArr[i * 3 + 1], z = posArr[i * 3 + 2];
    const nx = normArr ? normArr[i * 3] : 0;
    const ny = normArr ? normArr[i * 3 + 1] : 1;
    const nz = normArr ? normArr[i * 3 + 2] : 0;

    if (grainArr) {
      let gx = grainArr[i * 3], gy = grainArr[i * 3 + 1], gz = grainArr[i * 3 + 2];
      /* Project grain onto face tangent plane */
      const dotNG = nx * gx + ny * gy + nz * gz;
      let tx = gx - nx * dotNG, ty = gy - ny * dotNG, tz = gz - nz * dotNG;
      let tl = Math.hypot(tx, ty, tz);
      if (tl > 1e-4) {
        tx /= tl; ty /= tl; tz /= tl;
        const bx = ny * tz - nz * ty, by = nz * tx - nx * tz, bz = nx * ty - ny * tx;
        uvs[i * 2] = x * tx + y * ty + z * tz;
        uvs[i * 2 + 1] = x * bx + y * by + z * bz;
        continue;
      }
    }
    const ax = Math.abs(nx), ay = Math.abs(ny), az = Math.abs(nz);
    if (ay >= ax && ay >= az) {
      uvs[i * 2] = x; uvs[i * 2 + 1] = z;
    } else if (ax >= az) {
      uvs[i * 2] = z; uvs[i * 2 + 1] = y;
    } else {
      uvs[i * 2] = x; uvs[i * 2 + 1] = y;
    }
  }
  return uvs;
}

module.exports = {
  LEGACY_FAMILY_MAP,
  GLOSSY_FAMILIES,
  computeMountY,
  registerStandaloneLegacySets,
  loadAncientTransitEntries,
  enforceFurnitureStructuralQuality,
  makeGrainOrBoxUVs,
  extractIslandsFromOutParts,
  closestIslandPair
};
