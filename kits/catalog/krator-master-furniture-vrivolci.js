/* ======================================================================
   Free Giants / Vrivolci furniture: Tallwalls (Talodunon / Da-Talwal) on the
   five flood-basalt mare terraces of Greenstep (biomes/greenstep/PLAN.md;
   lore/tongues-of-krator.html "Wi Vrivolci, no Labgedoi!").
   Three-and-a-half-metre four-armed and two-armed escaped Dalabi & Shumari Giants
   sharing sanctuary halls with human Vothic (Nazarite, Wingman, Chichani) and
   Dalabi freedmen. Architectural and material synthesis:
     - Underlying Dalab cyclopean basalt/earth & Shumari battered ishigaki +
       horizontal ablaq (dark flood-basalt, pale highland travertine, ironstone);
     - Eagerly adopted Gaulish / Talovolci timber, wicker, bronze torcs, checked
       weld-yellow / woad-blue / madder-red breacan wool, and clockwise right-handed
       spirals (+1) carved over chiselled-out Dalab Eyes and Voth Sun-Diamonds;
     - Dual-scale furniture (3.5 m Giant benches/beds/anvils paired with stepped
       human-freedman seats and steps) and 100% warm hearth, rille-forge & oil-lamp
       firelight (explicitly rejecting Dalab's cold teal God-light).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('vrivolci', { name: 'Free Giants (Vrivolci)', pack: null,
  influences: 'Gaulish / Talovolci spiral timberwork and checked breacan wool over Dalab cyclopean basalt and Shumari battered ablaq; dual-scale Giant + human runaway sanctuary',
  materials: 'dark flood-basalt, pale travertine ablaq, red ironstone, tier-cedar, spiral-fern thatch, checked weld/woad/madder wool, cast bronze torcs, forged rille-steel, millipede chitin, warm firelight',
  palette: {
    basalt: 0x32353c, basaltDark: 0x202228, basaltLight: 0x4a4e57,
    travertine: 0xd8cdb8, travertinePale: 0xe6decb, ironstone: 0x7e2d28,
    cedar: 0x6e472b, cedarDark: 0x462d1b, cedarPale: 0x9c7650,
    wicker: 0xa28454, wickerDark: 0x725938, thatch: 0x9c8b62,
    weld: 0xd8b634, woad: 0x314e86, madder: 0xa63628, woolCream: 0xe0d6c0, woolBrown: 0x624d3a,
    hide: 0x9a7450, fleece: 0xdfd5bf, chitin: 0x3c2b24,
    bronze: 0xb6842c, bronzeDark: 0x78561c, gold: 0xdca834,
    iron: 0x3c3f44, steel: 0x7c8690,
    clay: 0x9c5c3c, earth: 0x7c6850, ash: 0x86837c,
    bread: 0xc89654, meat: 0x8a382e, mead: 0xc8982e, linen: 0xe8e0cf,
    flame: 0xffa63c, ember: 0xd96824
  } });
if (typeof PAL === 'object' && PAL) PAL.vrivolci = FPAL.vrivolci;
/* END PALETTE */

const VRIVOLCI_FX = {
  /* Outward clockwise right-handed spirla (+1): "Dagod no si wi; spirla si wi" */
  spiral: function (F, a, b, c, R, turns, r, col, fam, axis) {
    const n = Math.max(12, Math.round(turns * 18)), pts = [];
    for (let i = 0; i <= n; i++) {
      const t = i / n, rad = R * (0.10 + 0.90 * t), an = t * turns * F.TAU;
      pts.push(axis === 'y'
        ? [a + Math.cos(an) * rad, b, c + Math.sin(an) * rad]
        : [a + Math.cos(-an) * rad, b + Math.sin(-an) * rad, c]);
    }
    F.tube(pts, r, col, fam, { seg: 6 });
  },
  /* Shumari/Dalab horizontal ablaq courses (flood-basalt, cream travertine, crimson ironstone) */
  ablaq: function (F, x, y, z, w, h, d, n) {
    const cnt = n == null ? 4 : n, ch = h / cnt;
    for (let i = 0; i < cnt; i++) {
      const k = i % 2 === 0 ? 'basalt' : (i === cnt - 1 && cnt > 3 ? 'ironstone' : 'travertine');
      const ins = i % 2 === 0 ? 0 : 0.008;
      F.box(x, y + i * ch, z, w - ins, ch, d - ins, 0, F.col(k), 'stone');
    }
  },
  /* Open-ended Freedman's Torc ring on plane 'y' or 'z' */
  torc: function (F, cx, cy, cz, R, r, col, fam, axis) {
    const pts = [];
    for (let i = 0; i <= 18; i++) {
      const a = Math.PI * 0.66 + (i / 18) * (F.TAU - Math.PI * 0.32);
      pts.push(axis === 'y'
        ? [cx + Math.cos(a) * R, cy, cz + Math.sin(a) * R]
        : [cx + Math.cos(a) * R, cy + Math.sin(a) * R, cz]);
    }
    F.tube(pts, r, col, fam, { seg: 6 });
    for (const sx of [-1, 1]) {
      const a = sx < 0 ? Math.PI * 0.66 : (Math.PI * 0.66 + F.TAU - Math.PI * 0.32);
      if (axis === 'y') F.ball(cx + Math.cos(a) * R, cy, cz + Math.sin(a) * R, r * 1.65, col, fam);
      else F.ball(cx + Math.cos(a) * R, cy + Math.sin(a) * R, cz, r * 1.65, col, fam);
    }
  },
  /* Checked Gaulish breacan plaid canvas painter */
  check: function (g, W, H, ground, a, b, n) {
    g.fillStyle = ground; g.fillRect(0, 0, W, H);
    g.globalAlpha = 0.84; g.fillStyle = a;
    for (let i = 0; i < n; i++) g.fillRect(0, (i + 0.24) * H / n, W, H / n * 0.30);
    g.fillStyle = b;
    for (let i = 0; i < n; i++) g.fillRect((i + 0.58) * W / n, 0, W / n * 0.20, H);
    g.globalAlpha = 1;
  }
};

/* ================================================================
   POOR: Newly arrived runaways, terrace herders & charcoal-burners
   ================================================================ */

FURN({
  key: 'vrivolci_poor_giant_bed', name: 'Basalt-kerbed Giant fern-thatch and breacan bed', culture: 'vrivolci', tier: 'poor',
  type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'living', 'cottage', 'barracks', 'dormitory'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['stone', 'timber', 'thatch', 'hide', 'cloth'], w: 1.85, d: 3.35, h: 0.92, variants: 1,
  build: function (F) {
    /* Battered basalt ishigaki kerb (Dalab/Shumari substrate) + cedar headboard with carved spiral */
    F.box(0, 0, 0, 1.82, 0.34, 3.30, 0, F.col('basalt'), 'stone');
    F.box(0, 0.34, -1.58, 1.84, 0.58, 0.12, 0, F.col('cedarDark'), 'wood');
    VRIVOLCI_FX.spiral(F, 0, 0.64, -1.512, 0.18, 2.0, 0.011, F.col('cedarPale'), 'wood', 'z');
    F.box(0, 0.34, 0.04, 1.66, 0.20, 3.12, 0, F.col('thatch'), 'thatch');
    F.box(0, 0.54, 0.10, 1.68, 0.07, 2.95, 0, F.col('fleece'), 'fur');
    F.box(0, 0.61, 0.45, 1.70, 0.05, 2.15, 0, F.pick(['madder', 'woad', 'weld']), 'cloth');
    for (let i = 0; i < 5; i++) F.box(0, 0.662, -0.35 + i * 0.38, 1.70, 0.006, 0.09, 0, F.col(i % 2 ? 'weld' : 'woolCream'), 'cloth');
    F.bolster(0, 0.68, -1.25, 1.32, 0.15, 0, F.col('woolCream'), 'cloth');
  }
});

FURN({
  key: 'vrivolci_poor_freedman_bunk', name: 'Runaway freedman cedar-and-plaid twin bunk', culture: 'vrivolci', tier: 'poor',
  type: 'bed', setting: 'indoor',
  rooms: ['bedroom', 'barracks', 'dormitory', 'cottage', 'living'], anchor: 'wall', clearance: { front: 0.75 },
  materials: ['timber', 'cloth', 'thatch'], w: 1.12, d: 2.08, h: 1.68, variants: 1,
  build: function (F) {
    /* Human-scale (2.08 m) two-tier cedar bunk for escaped Vothic & Dalabi freedmen */
    for (const sx of [-0.50, 0.50]) for (const sz of [-0.98, 0.98]) {
      F.box(sx, 0, sz, 0.10, 1.68, 0.10, 0, F.col('cedarDark'), 'wood');
    }
    for (const y of [0.32, 1.14]) {
      F.box(0, y, 0, 1.06, 0.08, 2.00, 0, F.col('cedar'), 'wood');
      F.box(0, y + 0.08, 0, 0.96, 0.12, 1.90, 0, F.col('thatch'), 'thatch');
      F.box(0, y + 0.20, 0.22, 0.98, 0.04, 1.42, 0, F.col(y > 0.8 ? 'woad' : 'madder'), 'cloth');
      F.bolster(0, y + 0.25, -0.76, 0.74, 0.09, 0, F.col('woolCream'), 'cloth');
    }
    /* Climbing rungs on front right post */
    for (let k = 0; k < 4; k++) F.rod(0.50, 0.42 + k * 0.24, 0.62, 0.50, 0.42 + k * 0.24, 0.98, 0.018, F.col('cedarPale'), 'wood');
  }
});

FURN({
  key: 'vrivolci_poor_dual_bench', name: 'Dual-scale Giant and freedman hearth bench', culture: 'vrivolci', tier: 'poor',
  type: 'bench', setting: 'both',
  rooms: ['living', 'hall', 'cottage', 'tavern', 'kitchen', 'court', 'yard'], anchor: 'floor', clearance: { front: 0.85 },
  materials: ['stone', 'timber', 'cloth'], w: 2.80, d: 0.92, h: 0.78, variants: 1,
  build: function (F) {
    /* Left 1.75 m at Giant seat height (0.74 m) + right 1.05 m stepped down to human seat height (0.46 m) with footstep */
    F.box(-0.50, 0, 0, 1.72, 0.66, 0.82, 0, F.col('basalt'), 'stone');
    F.box(-0.50, 0.66, 0, 1.78, 0.08, 0.88, 0, F.col('cedar'), 'wood');
    F.box(-0.50, 0.74, 0, 1.62, 0.04, 0.72, 0, F.col('weld'), 'cloth');
    F.box(0.88, 0, 0, 1.02, 0.38, 0.80, 0, F.col('travertine'), 'stone');
    F.box(0.88, 0.38, 0, 1.06, 0.08, 0.86, 0, F.col('cedar'), 'wood');
    F.box(0.88, 0.46, 0, 0.94, 0.035, 0.70, 0, F.col('madder'), 'cloth');
  }
});

/* ================================================================
   COMMON: Tallwalls terrace households, rille-artisans & taverns
   ================================================================ */

FURN({
  key: 'vrivolci_common_ablaq_hearth', name: 'Ablaq basalt and bronze-cauldron roundhouse hearth', culture: 'vrivolci', tier: 'common',
  type: 'stove', setting: 'indoor',
  rooms: ['living', 'hall', 'kitchen', 'cottage', 'tavern'], anchor: 'floor', clearance: { front: 1.0, back: 0.8, left: 0.8, right: 0.8 },
  materials: ['stone', 'bronze', 'metal', 'timber', 'food', 'emissive'], w: 1.95, d: 1.95, h: 2.28, variants: 1,
  build: function (F) {
    /* Octagonal Shumari/Dalab basalt-and-travertine kerb + Gaulish iron tripod & spiral-embossed bronze cauldron */
    F.frustum(0, 0, 0, 0.96, 0.88, 0.22, 0, F.col('basalt'), 'stone', 8);
    F.frustum(0, 0.22, 0, 0.88, 0.84, 0.08, 0, F.col('travertine'), 'stone', 8);
    F.cyl(0, 0.26, 0, 0.68, 0.04, 0, F.col('ash'), 'stone');
    F.cyl(0, 0.30, 0, 0.44, 0.04, 0, F.col('ember'), 'glow');
    F.cone(0, 0.34, 0, 0.28, 0.42, 0, F.col('flame'), 'glow');
    for (let i = 0; i < 3; i++) {
      const a = i * F.TAU / 3 + 0.35;
      F.rod(Math.cos(a) * 0.82, 0.28, Math.sin(a) * 0.82, Math.cos(a) * 0.05, 2.22, Math.sin(a) * 0.05, 0.042, F.col('iron'), 'metal');
    }
    F.rod(0, 2.20, 0, 0, 1.32, 0, 0.016, F.col('iron'), 'metal');
    F.lathe(0, 0.68, 0, [[0.20, 0], [0.44, 0.14], [0.52, 0.36], [0.48, 0.58], [0.52, 0.64]], 0, F.col('bronze'), 'bronze', { nu: 20 });
    F.cyl(0, 1.26, 0, 0.46, 0.02, 0, F.col('meat'), 'food');
    F.lamp(0, 0.62, 0, 0.85, 7);
  }
});

FURN({
  key: 'vrivolci_common_feast_table', name: 'Ablaq-pier Giant and freedman feasting board', culture: 'vrivolci', tier: 'common',
  type: 'table', setting: 'indoor',
  rooms: ['living', 'hall', 'tavern', 'kitchen', 'court'], anchor: 'floor', clearance: { front: 0.95, back: 0.95 },
  materials: ['stone', 'timber', 'bronze', 'terracotta', 'food'], w: 3.10, d: 1.18, h: 0.92, variants: 1,
  build: function (F) {
    for (const sx of [-1.12, 1.12]) {
      VRIVOLCI_FX.ablaq(F, sx, 0, 0, 0.42, 0.78, 0.92, 4);
    }
    F.box(0, 0.78, 0, 3.08, 0.11, 1.16, 0, F.col('cedar'), 'wood');
    VRIVOLCI_FX.spiral(F, -0.95, 0.895, 0.32, 0.16, 2.0, 0.009, F.col('bronze'), 'bronze', 'y');
    VRIVOLCI_FX.spiral(F, 0.95, 0.895, -0.32, 0.16, 2.0, 0.009, F.col('bronze'), 'bronze', 'y');
    F.lathe(0.55, 0.89, -0.18, [[0.09, 0], [0.14, 0.10], [0.12, 0.24], [0.06, 0.34]], 0, F.col('bronze'), 'bronze', { nu: 14 });
    F.ell(-0.25, 0.96, 0.04, 0.32, 0.10, 0.20, 0.2, F.col('meat'), 'food');
    F.blob(0.18, 0.95, 0.22, 0.14, 0.10, 0, F.col('bread'), 'food');
    F.frustum(-0.85, 0.89, 0.15, 0.09, 0.13, 0.16, 0, F.col('clay'), 'terracotta', 12);
  }
});

FURN({
  key: 'vrivolci_common_chest', name: 'Basalt-footed cedar chest with bronze torc hasp', culture: 'vrivolci', tier: 'common',
  type: 'storage', role: 'chest', setting: 'indoor',
  rooms: ['bedroom', 'living', 'hall', 'store', 'cottage', 'barracks'], anchor: 'wall', clearance: { front: 0.8 },
  materials: ['stone', 'timber', 'metal', 'bronze'], w: 1.72, d: 0.82, h: 1.02, variants: 1,
  build: function (F) {
    for (const sx of [-0.68, 0.68]) F.box(sx, 0, 0, 0.24, 0.16, 0.78, 0, F.col('basalt'), 'stone');
    F.box(0, 0.16, 0, 1.68, 0.74, 0.78, 0, F.col('cedar'), 'wood');
    F.box(0, 0.90, 0, 1.72, 0.12, 0.82, 0, F.col('cedarDark'), 'wood');
    for (const sx of [-0.56, 0.56]) F.box(sx, 0.16, 0.396, 0.07, 0.86, 0.016, 0, F.col('iron'), 'metal');
    VRIVOLCI_FX.torc(F, 0, 0.58, 0.405, 0.16, 0.018, F.col('bronze'), 'bronze', 'z');
  }
});

FURN({
  key: 'vrivolci_common_fire_brazier', name: 'Warm rille-iron and basalt tripod fire-stand', culture: 'vrivolci', tier: 'common',
  type: 'lamp', setting: 'both',
  rooms: ['hall', 'living', 'bedroom', 'shrine', 'court', 'workshop', 'barracks', 'cottage'], anchor: 'floor', clearance: { front: 0.5 },
  materials: ['stone', 'metal', 'bronze', 'emissive'], w: 0.76, d: 0.76, h: 2.10, variants: 1,
  build: function (F) {
    /* Warm amber fire-basket (strictly warm hearth/oil light, zero Dalab teal!) */
    F.frustum(0, 0, 0, 0.34, 0.26, 0.28, 0, F.col('basalt'), 'stone', 6);
    F.rod(0, 0.28, 0, 0, 1.72, 0, 0.028, F.col('iron'), 'metal');
    VRIVOLCI_FX.torc(F, 0, 1.15, 0, 0.12, 0.016, F.col('bronze'), 'bronze', 'y');
    F.frustum(0, 1.72, 0, 0.14, 0.28, 0.24, 0, F.col('iron'), 'metal', 8);
    F.cyl(0, 1.90, 0, 0.22, 0.04, 0, F.col('ember'), 'glow');
    F.cone(0, 1.94, 0, 0.14, 0.24, 0, F.col('flame'), 'glow');
    F.lamp(0, 2.02, 0, 0.75, 6.5);
  }
});

FURN({
  key: 'vrivolci_court_banner', name: 'Checked breacan banner of the Unchained Spiral', culture: 'vrivolci', tier: 'court',
  type: 'banner', setting: 'indoor',
  rooms: ['hall', 'court', 'shrine', 'vr_unchained_hall', 'vr_council_hall', 'bedroom', 'living'], anchor: 'wall', hung: 'top', clearance: { front: 0.3 },
  materials: ['cloth', 'timber', 'bronze'], w: 1.78, d: 0.09, h: 2.35, variants: 2,
  variantNames: ['madder-red and weld-yellow breacan', 'woad-blue and weld-yellow breacan'],
  build: function (F) {
    const v = F.variant | 0, c = F.css;
    F.rod(-0.86, 2.28, 0, 0.86, 2.28, 0, 0.032, F.col('cedarDark'), 'wood');
    for (const sx of [-0.86, 0.86]) F.ball(sx, 2.28, 0, 0.052, F.col('bronze'), 'bronze');
    F.box(0, 0.18, -0.012, 1.64, 2.06, 0.014, 0, F.col(v ? 'woad' : 'madder'), 'cloth');
    F.decal(0, 0.22, 0.002, 1.58, 1.98, 0, 'vrivolci-banner-' + v, function (g, W, H) {
      VRIVOLCI_FX.check(g, W, H, c(F.col(v ? 'woad' : 'madder')), c(F.col('weld')), c(F.col('woolCream')), 8);
      if (typeof SYMBOLS !== 'undefined' && SYMBOLS.vrivolci) {
        g.fillStyle = 'rgba(32,34,40,0.78)';
        g.beginPath(); g.arc(W * 0.5, H * 0.48, W * 0.30, 0, Math.PI * 2); g.fill();
        SYMBOLS.vrivolci(g, W * 0.5, H * 0.48, W * 0.26, c(F.col('gold')), c(F.col('woolCream')));
      }
    }, 'cloth');
  }
});

/* ================================================================
   HERO PIECES: Hall of the Unchained, Council of Torcs & Rille-Forges
   ================================================================ */

FURN({
  key: 'vrivolci_hero_torc_hearth', name: "Freedman's Torc collar-melting hearth", culture: 'vrivolci', tier: 'court',
  type: 'stove', role: 'torc_hearth', setting: 'indoor',
  rooms: ['vr_unchained_hall', 'hall', 'shrine', 'smithy'], anchor: 'floor', clearance: { front: 1.1, back: 0.8, left: 0.8, right: 0.8 },
  materials: ['stone', 'bronze', 'gold', 'metal', 'emissive'], w: 2.15, d: 1.85, h: 1.92, variants: 1,
  build: function (F) {
    /* Battered Dalab-massing basalt hearth where iron slave-collars are melted and recast into open bronze/gold torcs */
    F.frustum(0, 0, 0, 1.05, 0.92, 0.54, Math.PI / 4, F.col('basaltDark'), 'stone', 4);
    VRIVOLCI_FX.ablaq(F, 0, 0.54, 0, 1.72, 0.32, 1.48, 3);
    F.box(0, 0.86, 0, 1.36, 0.06, 1.12, 0, F.col('ember'), 'glow');
    F.cone(-0.18, 0.92, 0, 0.28, 0.48, 0, F.col('flame'), 'glow');
    /* Crucible in the coals + pile of snapped iron shackles on left + newly cast gleaming gold/bronze torcs on right anvil-block */
    F.frustum(-0.18, 0.90, 0.04, 0.14, 0.20, 0.26, 0, F.col('clay'), 'stone', 12);
    F.cyl(-0.18, 1.14, 0.04, 0.16, 0.03, 0, F.col('gold'), 'glow');
    for (let k = 0; k < 4; k++) {
      F.rod(-0.66, 0.90 + k * 0.05, -0.22 + k * 0.14, -0.44, 0.92 + k * 0.05, -0.10 + k * 0.14, 0.022, F.col('iron'), 'metal');
    }
    F.box(0.54, 0.86, 0, 0.42, 0.24, 0.42, 0, F.col('basalt'), 'stone');
    VRIVOLCI_FX.torc(F, 0.54, 1.13, 0, 0.16, 0.024, F.col('gold'), 'gold', 'y');
    VRIVOLCI_FX.torc(F, 0.54, 1.18, 0.02, 0.13, 0.020, F.col('bronze'), 'bronze', 'y');
    /* Hooded iron chimney canopy suspended on four corner bars */
    for (const sx of [-0.74, 0.74]) for (const sz of [-0.58, 0.58]) {
      F.rod(sx, 0.86, sz, sx * 0.72, 1.56, sz * 0.72, 0.024, F.col('iron'), 'metal');
    }
    F.frustum(0, 1.56, 0, 0.68, 0.32, 0.36, Math.PI / 4, F.col('iron'), 'metal', 4);
    VRIVOLCI_FX.spiral(F, 0, 1.72, 0.48, 0.13, 1.8, 0.010, F.col('bronze'), 'bronze', 'z');
    F.lamp(0, 1.18, 0, 0.95, 8);
  }
});

FURN({
  key: 'vrivolci_hero_four_arm_forge', name: 'Four-arm Giant twin-anvil and rille-forge workstation', culture: 'vrivolci', tier: 'common',
  type: 'workstation', role: 'four_arm_forge', job: 'smithing', surface: false, setting: 'both',
  rooms: ['vr_rille_forge', 'smithy', 'workshop', 'armoury'], anchor: 'floor', clearance: { front: 1.0, left: 0.6, right: 0.6 },
  materials: ['stone', 'timber', 'metal', 'bronze', 'emissive'], w: 2.35, d: 1.25, h: 1.62, variants: 1,
  build: function (F) {
    /* Stepped upper (1.28 m) & lower (0.86 m) horned steel anvils mounted on Giant cedar-and-basalt blocks for 4-armed smiths */
    F.cyl(-0.56, 0, 0, 0.42, 0.84, 0, F.col('cedarDark'), 'wood');
    F.cyl(-0.56, 0.74, 0, 0.43, 0.05, 0, F.col('iron'), 'metal');
    F.box(-0.56, 0.84, 0, 0.54, 0.24, 0.28, 0, F.col('steel'), 'metal');
    F.cone(-0.96, 0.96, 0, 0.11, 0.28, F.TAU / 4, F.col('steel'), 'metal');
    F.cyl(0.24, 0, -0.06, 0.38, 0.58, 0, F.col('basalt'), 'stone');
    F.box(0.24, 0.58, -0.06, 0.48, 0.22, 0.26, 0, F.col('iron'), 'metal');
    /* Glowing white-orange billet + heavy four-arm tongs & hammers + basalt quench trough on right */
    F.box(-0.52, 1.08, 0, 0.36, 0.04, 0.08, 0.18, F.col('flame'), 'glow');
    for (let i = 0; i < 4; i++) {
      F.rod(-0.14 + i * 0.12, 0.12, 0.42, -0.10 + i * 0.12, 1.18, 0.28, 0.022, F.col('cedar'), 'wood');
      F.box(-0.10 + i * 0.12, 1.18, 0.28, 0.14, 0.08, 0.09, 0, F.col('iron'), 'metal');
    }
    F.box(0.84, 0, 0.08, 0.54, 0.62, 0.88, 0, F.col('basaltDark'), 'stone');
    F.box(0.84, 0.56, 0.08, 0.42, 0.04, 0.74, 0, F.col('woad'), 'stone');
  }
});

FURN({
  key: 'vrivolci_hero_excision_table', name: 'Runaway subdermal-marker excision surgical table', culture: 'vrivolci', tier: 'court',
  type: 'table', role: 'excision_table', job: 'healing', surface: false, setting: 'indoor',
  rooms: ['vr_unchained_hall', 'workshop', 'hall', 'study'], anchor: 'floor', clearance: { front: 0.95, back: 0.8, left: 0.6, right: 0.6 },
  materials: ['stone', 'timber', 'cloth', 'bronze', 'metal', 'emissive'], w: 2.38, d: 1.12, h: 1.38, variants: 1,
  build: function (F) {
    /* Scrubbed travertine-and-basalt table where Vothic & Dalabi tracking/gene-tag shards are excised under warm oil-lamp light */
    VRIVOLCI_FX.ablaq(F, -0.18, 0, 0, 1.86, 0.78, 0.96, 4);
    F.box(-0.18, 0.78, 0, 1.94, 0.08, 1.02, 0, F.col('travertinePale'), 'stone');
    F.box(-0.18, 0.86, 0, 1.76, 0.06, 0.84, 0, F.col('linen'), 'cloth');
    F.bolster(-0.88, 0.95, 0, 0.66, 0.09, F.TAU / 4, F.col('linen'), 'cloth');
    /* Instrument side-pedestal with bronze scalpels, boiled-herb jar, bronze bowl of shattered markers & warm oil lamp */
    F.box(0.94, 0, 0, 0.42, 0.92, 0.72, 0, F.col('cedarDark'), 'wood');
    F.lathe(0.94, 0.92, -0.16, [[0.09, 0], [0.12, 0.06], [0.10, 0.10]], 0, F.col('bronze'), 'bronze', { nu: 12 });
    for (let i = 0; i < 4; i++) F.rod(0.82 + i * 0.06, 0.93, 0.06, 0.82 + i * 0.06, 0.93, 0.28, 0.007, F.col('bronze'), 'bronze');
    F.rod(0.94, 0.92, -0.28, 0.72, 1.34, -0.08, 0.018, F.col('bronzeDark'), 'bronze');
    F.cone(0.72, 1.28, -0.08, 0.05, 0.10, 0, F.col('flame'), 'glow');
    F.lamp(0.72, 1.28, -0.08, 0.65, 5.5);
  }
});

FURN({
  key: 'vrivolci_hero_council_throne', name: 'Council of Torcs dual-scale Giant and freedman speaker seat', culture: 'vrivolci', tier: 'court',
  type: 'chair', role: 'council_throne', setting: 'indoor',
  rooms: ['vr_council_hall', 'hall', 'court', 'audience'], anchor: 'floor', clearance: { front: 1.25 },
  materials: ['stone', 'timber', 'cloth', 'hide', 'bronze', 'gold'], w: 2.25, d: 1.18, h: 2.28, variants: 1,
  build: function (F) {
    /* Giant speaker throne (left, seat y=0.78) + stepped co-equal human freedman speaker chair at arm height (right, platform y=0.52) */
    VRIVOLCI_FX.ablaq(F, -0.36, 0, 0, 1.36, 0.72, 1.06, 4);
    F.box(-0.36, 0.72, 0.02, 1.32, 0.10, 0.96, 0, F.col('fleece'), 'fur');
    F.box(-0.36, 0.72, -0.46, 1.34, 1.44, 0.14, 0, F.col('cedarDark'), 'wood');
    F.box(-0.36, 0.84, -0.38, 1.06, 1.14, 0.03, 0, F.col('madder'), 'cloth');
    VRIVOLCI_FX.torc(F, -0.36, 1.62, -0.355, 0.28, 0.026, F.col('gold'), 'gold', 'z');
    VRIVOLCI_FX.spiral(F, -0.36, 1.60, -0.355, 0.16, 2.0, 0.012, F.col('bronze'), 'bronze', 'z');
    /* Stepped human freedman co-speaker dais on right so human & 3.5 m Giant speakers sit eye-to-shoulder */
    F.box(0.68, 0, 0.18, 0.74, 0.26, 0.92, 0, F.col('basalt'), 'stone');
    F.box(0.68, 0.26, -0.06, 0.74, 0.28, 0.68, 0, F.col('travertine'), 'stone');
    F.box(0.68, 0.54, -0.10, 0.66, 0.44, 0.56, 0, F.col('cedar'), 'wood');
    F.box(0.68, 0.98, -0.10, 0.62, 0.06, 0.52, 0, F.col('weld'), 'cloth');
    F.box(0.68, 0.98, -0.35, 0.66, 0.64, 0.10, 0, F.col('cedarDark'), 'wood');
  }
});

FURN({
  key: 'vrivolci_hero_defaced_lintel_shrine', name: 'Chiselled-Eye oath monolith and broken-shackle wall shrine', culture: 'vrivolci', tier: 'court',
  type: 'shrine', role: 'defaced_lintel', setting: 'indoor',
  rooms: ['vr_unchained_hall', 'vr_council_hall', 'shrine', 'hall', 'court'], anchor: 'wall', clearance: { front: 0.9 },
  materials: ['stone', 'bronze', 'gold', 'metal', 'emissive'], w: 1.76, d: 0.58, h: 2.32, variants: 1,
  build: function (F) {
    /* Salvaged Dalab battered monolith whose central Eye has been gouged flat with chisels and overlaid with a clockwise bronze spirla */
    F.box(0, 0, 0.0, 1.70, 0.24, 0.52, 0, F.col('basaltDark'), 'stone');
    F.box(0, 0.24, -0.01, 1.56, 0.68, 0.48, 0, F.col('basalt'), 'stone');
    F.box(0, 0.92, -0.02, 1.44, 0.66, 0.44, 0, F.col('basalt'), 'stone');
    F.box(0, 1.58, -0.02, 1.34, 0.60, 0.40, 0, F.col('basalt'), 'stone');
    F.box(0, 2.18, -0.01, 1.48, 0.14, 0.46, 0, F.col('travertine'), 'stone');
    /* Rough chiselled scar across the old Eye oval + bright bronze clockwise spiral nailed over it */
    F.ell(0, 1.38, 0.18, 0.38, 0.22, 0.04, 0, F.col('travertine'), 'stone');
    F.box(0, 1.38, 0.205, 0.72, 0.05, 0.02, 0.28, F.col('ironstone'), 'stone');
    F.box(0, 1.38, 0.205, 0.72, 0.05, 0.02, -0.28, F.col('ironstone'), 'stone');
    VRIVOLCI_FX.spiral(F, 0, 1.38, 0.225, 0.28, 2.3, 0.018, F.col('gold'), 'gold', 'z');
    /* Broken iron slave-chains hung from bronze pegs on either side + warm votive oil flames */
    for (const sx of [-0.52, 0.52]) {
      for (let k = 0; k < 5; k++) F.box(sx, 0.72 + k * 0.14, 0.20, 0.05, 0.10, 0.02, (k % 2) * 0.6, F.col('iron'), 'metal');
      F.cone(sx * 0.75, 0.26, 0.18, 0.032, 0.09, 0, F.col('flame'), 'glow');
    }
    F.lamp(0, 0.55, 0.22, 0.65, 5.5);
  }
});

FURN({
  key: 'vrivolci_hero_millipede_tack', name: 'Lava-tube giant-millipede chitin pack-saddle and harness rack', culture: 'vrivolci', tier: 'common',
  type: 'rack', role: 'millipede_tack', job: 'herding', setting: 'both',
  rooms: ['vr_millipede_barn', 'stable', 'store', 'yard', 'workshop'], anchor: 'wall', clearance: { front: 0.75 },
  materials: ['timber', 'hide', 'stone', 'bronze', 'metal', 'cloth'], w: 1.82, d: 0.72, h: 1.88, variants: 1,
  build: function (F) {
    /* Heavy A-frame cedar saddle-trestle holding an articulated 3-segment dorsal pannier harness for lava-tube giant millipedes */
    for (const sx of [-0.76, 0.76]) {
      F.box(sx, 0, 0, 0.14, 0.16, 0.68, 0, F.col('basalt'), 'stone');
      F.rod(sx, 0.16, -0.28, sx, 1.62, 0, 0.045, F.col('cedarDark'), 'wood');
      F.rod(sx, 0.16, 0.28, sx, 1.62, 0, 0.045, F.col('cedarDark'), 'wood');
    }
    F.rod(-0.84, 1.58, 0, 0.84, 1.58, 0, 0.055, F.col('cedar'), 'wood');
    /* Three articulated chitin-and-hide dorsal saddle arches with checked breacan pad & bronze coupling rings */
    for (const sx of [-0.46, 0, 0.46]) {
      F.ell(sx, 1.56, 0, 0.22, 0.28, 0.30, 0, F.col('chitin'), 'hide');
      F.box(sx, 1.34, 0, 0.38, 0.24, 0.56, 0, F.col('hide'), 'hide');
      F.box(sx, 1.28, 0, 0.34, 0.08, 0.58, 0, F.col('weld'), 'cloth');
      F.cyl(sx, 1.82, 0, 0.045, 0.04, 0, F.col('bronze'), 'bronze');
    }
  }
});

/* Vrivolci trade, works & training sets (warm hearth/forge lit, serving Tallwalls rille-workshops, dyeworks, granaries & sanctuaries) */
const VRIVOLCI_COMMON_KIT = {
  emblem: { field: 'madder', edge: 'weld', band: 'woad', ink: 'gold', ink2: 'basalt' },
  wood: 'cedar', woodDark: 'cedarDark', woodLight: 'cedarPale', woodFam: 'wood',
  cloth: ['madder', 'weld', 'woad', 'woolCream'], clothFam: 'cloth',
  accent: 'bronze', accentFam: 'bronze', metal: 'iron', metalFam: 'metal',
  clay: 'clay', clayFam: 'terracotta', stone: 'basalt', stoneFam: 'stone', rope: 'thatch',
  flame: 'flame', ember: 'ember',
  legs: 'block', motif: 'spiral', bedBase: 'plank', seat: 'hide', finial: 'ball',
  hearth: 'stone', fire: 'bowl', lamp: 'oil', rug: 'woven', screen: 'carved', store: 'barrels'
};
FK.set({ culture: 'vrivolci', tier: 'common', roles: 'training', prefix: 'vrivolci_training_', S: VRIVOLCI_COMMON_KIT, names: {
  training_dummy: 'Basalt-weighted four-arm striking pell', archery_butt: 'Gorge-defence javelin and sling butt' } });
FK.set({ culture: 'vrivolci', tier: 'common', roles: 'trade', prefix: 'vrivolci_trade_', S: VRIVOLCI_COMMON_KIT, names: {
  forge: 'Hollow-Way rille-water forge hearth', anvil: 'Heavy rille-steel horn anvil', trough: 'Flood-basalt beast trough', stall: 'Caravan-truce breacan market stall', hayrack: 'Giant-fern fodder rack', display: 'Freedman trade counter', armour_stand: 'Four-arm lamellar and torc stand', weapon_rack: 'Giant cleaver and long-spear rack', vat: 'Madder, weld and woad basalt dye vat', still: 'Greenstep grain-spirit copper still', bin: 'Terrace paddy rice and millet bin', larder: 'Smoked boar and mushroom larder', bunk: 'Sanctuary cedar bunk', locker: 'Iron-bound basalt-foot chest', lathe: 'Water-rille timber lathe', press: 'Sprawl-oak cork and oil press', kiln: 'Battered basalt pottery kiln', grindstone: 'Clodosriba water-driven grindstone', altar: 'Unchained Spiral hearth shrine', barrel: 'Cedar-stave terrace ale tun' } });
FK.set({ culture: 'vrivolci', tier: 'common', roles: 'works', prefix: 'vrivolci_works_', S: VRIVOLCI_COMMON_KIT, names: {
  bread_oven: 'Battered basalt-and-clay bread oven', butcher_block: 'Giant cedar butcher block', meat_rack: 'Rille-smoke curing rack', herb_bench: 'Runaway healer herb bench', sickbed: 'Sanctuary recovery bed', scribe_desk: 'Dual-script Ogham and folk-letter desk', hull_stocks: 'Rille-barge timber stocks', quarry_block: 'Columnar flood-basalt mason block', weigh_scale: 'Caravan-truce bronze steelyard', tally_board: 'Truce-court notch tally board', churn: 'Terrace butter churn', cheese_press: 'Basalt-weight cheese press' } });
