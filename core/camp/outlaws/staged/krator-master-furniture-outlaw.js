/* ======================================================================
   STAGED, NOT YET IN THE CATALOG (2026-12-14; core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md section 3.2, step W5).
   A new file in kits/catalog/ is read by every page that bundles all cultures (kits/catalog/build.py and
   furniture_bundle.py take every krator-master-furniture-*.js), and even a new folder there changes the listing 166
   build runs recorded (tools/check_stale.py), so this waits for the next all-builds rebuild (TODO.md, "Ride along").
   Then: move this file to kits/catalog/krator-master-furniture-outlaw.js; add 'outlaw' to FURN_CULTURES in
   core/catalog/krator-furniture-core.js and to core/tags/52-core-tags-vocab.js; add it to the two hand-written lists in
   kits/interiors/src/00-head.html and src-sets/00-head.html; add the 'ol_' and 'ge_' prefixes to tools/vehicles_pack.py's
   allowlist and re-export catalog-props.glb; land outlaw-interiors.js (beside this file) where its header says.
   Until then nothing live names the culture: the bands furnish from their hosts' chains.
   Checks: node core/camp/outlaws/staged/test-outlaw-furniture.js, and the catalog's own tests through
   core/camp/outlaws/staged/stage-preload.js (that file's header has the commands).

   Outlaw furniture: the shared bandit HQ (KCAMP.outlawHQ's slots, core/camp/52-camp-outlaw-hq.js) and the bands' rows.
     Shared (no band): what every HQ slot needs and no host culture has. The ransom cages (stocks, a standing cage, a
     hanging cage: the `cages` slot), loot containers with their inside measured (the `vault` slot: each states `inside`
     {w, d, h} in metres, `cap_m3` and `cap_kg`, the container spec KCAMP.outlawHQ and godot/krator/CARGO.md read), the
     fence's booth and counter, the toll steelyard and tribute table (the `tribute` slot), the raid table with its map
     (drawn marks only), a rack of looted arms of mixed peoples, bunk racks (`beds`), the lookout's stool and brazier, and
     the boss's seat in three grades (poor, common, court).
     Band rows (`band: 'BF-xx'`): the Reivers' pay chest and colours (BF-04), Dry-Tongue's salt-block seat (BF-05), the
     Glass-Eaters' 15 (BF-06, keys ge_*, folded in from kits/yuni/furniture/), the Goldclaws' gorget stand and shade
     screen (BF-13: bronze and bone only, no iron, no woven plant cloth), the Ostler's lacquer bench (BF-14).
   Laws:
     - Nothing here carries writing: marks are drawn (the raid map's rivers, hills and arrows; chalk tallies; the
       Reivers' turned disc; the Glass-Eaters' cracked retort). No English, no script.
     - What outlaws own is stolen or made rough: caravan plank, bar iron, rope, hide; court tier is looted finery.
     - Every container in the vault slot says what it holds (inside, cap_m3, cap_kg).
   Room kinds (outlaw-interiors.js): ol_boss, ol_vault, ol_cages, ol_fence; pieces also list the ordinary kinds.
   Tiers: poor (raiders), common (lieutenants, the fence), court (a boss who has taken a great house's things).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('outlaw', { name: 'Outlaws (bandit HQ)', pack: null,
  influences: 'shared bandit and pirate HQs: caravan loot, looted court finery, bar-iron cages; band rows for the Reivers, Salt-Thirsters, Glass-Eaters, Goldclaws and Ifrilen',
  materials: 'crate plank, rough timber, bar iron, rope, hide, canvas, looted bronze, brass and gilt, salt block, bone, abyss-lac, smoked and retort glass',
  palette: {
    timber: 0x7a5a3c, timberDark: 0x5a4028, timberPale: 0x9c7c56, timberGrey: 0x6e665a,
    plankRaw: 0x9a7a56, plankDark: 0x6a5038, plankSoot: 0x4a3c30, crateStencil: 0x7d6446,
    iron: 0x3c3a37, ironDark: 0x272523, ironBar: 0x3a3633, ironRust: 0x7a4a30, rustDeep: 0x5e3422,
    bronze: 0xa8783a, bronzeDark: 0x6e4e24, brass: 0xc0a050, gilt: 0xd4a83a, giltDark: 0xa07c28, silver: 0xbcbab0,
    bone: 0xd8ccb0, boneDark: 0xb0a07c, hornDark: 0x4e3e30,
    hideTan: 0x9a7650, hideDark: 0x6b5139, hidePale: 0xb89a74, leather: 0x5e4030, fur: 0x8a7058, furDark: 0x5a4838,
    rope: 0x9c8660, straw: 0xc4ac6c, strawDark: 0x9c8450,
    canvasRaw: 0xb0a080, canvasDark: 0x857658,
    clothRed: 0x8a3028, clothOchre: 0xb08a40, clothIndigo: 0x34405a, clothGreen: 0x4e5a3a, velvet: 0x5a1e2a,
    smokedWool: 0x4a4440, woolRaw: 0xb8ac94,
    chalk: 0xe8e4d8, raddle: 0xb84a38,
    stone: 0x7a756c, stoneDark: 0x55514b,
    salt: 0xe4ddd0, saltGrey: 0xc8c0b0, saltPink: 0xd8c4b8, saltCrust: 0xbab09c,
    lacquer: 0x9a2a22, lacquerDark: 0x5a1a16, lacquerBlack: 0x241a18,
    mapHide: 0xc8a878, ink: 0x2a2420, inkBlue: 0x2e4a5e,
    coal: 0x2a2826, ash: 0x6a6660,
    basalt: 0x45423e, basaltLight: 0x5a5650,
    feltRaw: 0x8a7a62, feltSoot: 0x5a5248,
    clayJar: 0xa8683c, clayDark: 0x7a4a2a, clayGlaze: 0x5a3a24,
    smokedGlass: 0x6b5a44, retortGreen: 0x5f7a52, retortPale: 0x8aa080, culletAmber: 0x8a7a4a, culletBlue: 0x4e6a5a,
    soot: 0x2e2a26, sulfur: 0xc8b040, sulfurPale: 0xdcc860, naphtha: 0x3a2e1e, copper: 0xa86a40,
    flame: 0xffa838, ember: 0xe26422, rugRed: 0x7a3426, rugOchre: 0xa87a3a,
    cheese: 0xd8b860, meat: 0x8a4a38
  } });
/* END PALETTE */

/* The culture's helpers: every one draws through F.* only. */
const OLF = {
  /* a closed turned post standing on y: foot, waist, shaft, collar, a domed top */
  post: function (F, x, y, z, r, h, col, fam) {
    F.lathe(x, y, z, [[0, 0], [r, 0], [r, h * 0.05], [r * 0.8, h * 0.08], [r * 0.84, h * 0.5], [r * 0.76, h * 0.9],
      [r * 0.96, h * 0.93], [r * 0.96, h * 0.97], [r * 0.55, h], [0, h]], 0, col, fam, { nu: 12 });
  },
  /* an arc of tube about (cx, cy, cz): radii a (first axis) and b (second); plane 'xy' (faces z), 'xz' (lies flat), 'yz' (faces x) */
  loop: function (F, cx, cy, cz, a, b, r, col, fam, plane, n, t0, t1) {
    n = n || 14; t0 = t0 == null ? 0 : t0; t1 = t1 == null ? F.TAU : t1;
    const pts = [];
    for (let i = 0; i <= n; i++) {
      const t = t0 + (t1 - t0) * i / n, u = Math.cos(t) * a, v = Math.sin(t) * b;
      pts.push(plane === 'xz' ? [cx + u, cy, cz + v] : plane === 'yz' ? [cx, cy + v, cz + u] : [cx + u, cy + v, cz]);
    }
    F.tube(pts, r, col, fam, { seg: 6 });
  },
  /* a chain of interlocking oval links from a to b */
  chain: function (F, ax, ay, az, bx, by, bz, link, r, col) {
    const dx = bx - ax, dy = by - ay, dz = bz - az, L = Math.hypot(dx, dy, dz), n = Math.max(1, Math.round(L / (link * 0.78)));
    const ux = dx / L, uy = dy / L, uz = dz / L;
    let px = -uz, pz = ux; if (Math.hypot(px, pz) < 1e-6) { px = 1; pz = 0; }
    const pl = Math.hypot(px, pz); px /= pl; pz /= pl;
    const qx = uy * pz, qy = uz * px - ux * pz, qz = -uy * px;
    const step = L / n;
    for (let i = 0; i < n; i++) {
      const cx = ax + ux * step * (i + 0.5), cy = ay + uy * step * (i + 0.5), cz = az + uz * step * (i + 0.5);
      const wx = i % 2 ? px : qx, wy = i % 2 ? 0 : qy, wz = i % 2 ? pz : qz, pts = [];
      for (let k = 0; k <= 12; k++) {
        const t = k / 12 * F.TAU, c = Math.cos(t) * link * 0.5, s = Math.sin(t) * link * 0.3;
        pts.push([cx + ux * c + wx * s, cy + uy * c + wy * s, cz + uz * c + wz * s]);
      }
      F.tube(pts, r, col, 'metal', { seg: 5 });
    }
  },
  /* a padlock hung on a staple: its back on the plane z, its body's foot at y */
  padlock: function (F, x, y, z, col, colB) {
    F.box(x, y, z + 0.016, 0.06, 0.07, 0.03, 0, col, 'metal');
    F.ell(x, y + 0.03, z + 0.033, 0.012, 0.016, 0.01, 0, colB, 'bronze');
    OLF.loop(F, x, y + 0.07, z + 0.016, 0.02, 0.03, 0.005, col, 'metal', 'xy', 10, 0, Math.PI);
  },
  /* a stud or rivet head on a face (a small domed head, about 2 cm across) */
  stud: function (F, x, y, z, col, fam) { F.ell(x, y, z, 0.011, 0.011, 0.01, 0, col, fam || 'metal'); },
  studs: function (F, x0, x1, y, z, n, col, fam) {
    for (let i = 0; i < n; i++) OLF.stud(F, x0 + (x1 - x0) * (n > 1 ? i / (n - 1) : 0.5), y, z, col, fam);
  },
  /* a tied sack standing on y: body, gathered neck, its cord */
  sack: function (F, x, y, z, r, h, col, cord, fam) {
    F.ell(x, y + h * 0.4, z, r, h * 0.4, r * 0.9, 0, col, fam || 'cloth');
    F.lathe(x, y + h * 0.74, z, [[0, 0], [r * 0.4, 0], [r * 0.22, h * 0.12], [r * 0.38, h * 0.26], [0, h * 0.26]], 0, col, fam || 'cloth', { nu: 10 });
    OLF.loop(F, x, y + h * 0.85, z, r * 0.25, r * 0.25, 0.006, cord, 'rope', 'xz', 10);
  },
  /* a heap of coin standing on y */
  coins: function (F, x, y, z, r, h, col) {
    F.lathe(x, y, z, [[0, 0], [r, 0], [r * 0.95, h * 0.25], [r * 0.55, h * 0.75], [0, h]], 0, col, 'gold', { nu: 14 });
  },
  /* a closed jar standing on y: foot, belly, shoulder, neck, rim, folded into the mouth */
  jar: function (F, x, y, z, r, h, col, fam) {
    F.lathe(x, y, z, [[0, 0], [r * 0.6, 0], [r * 0.95, h * 0.3], [r, h * 0.5], [r * 0.7, h * 0.8], [r * 0.45, h * 0.9], [r * 0.5, h],
      [r * 0.38, h], [r * 0.38, h * 0.88], [0, h * 0.88]], 0, col, fam || 'terracotta', { nu: 14 });
  },
  /* a drop handle on a side face at x (s = +1 the right face, -1 the left): its plate and a D-ring hanging */
  handle: function (F, x, y, z, s, col) {
    F.box(x + s * 0.01, y - 0.03, z, 0.02, 0.06, 0.12, 0, col, 'metal');
    OLF.loop(F, x + s * 0.026, y, z, 0.05, 0.05, 0.007, col, 'metal', 'yz', 10, Math.PI, F.TAU);
  }
};

/* ================================================================
   THE CAGES SLOT: stocks, a standing cage, a hanging cage
   ================================================================ */
FURN({
  key: 'ol_poor_ransom_stocks', name: 'Ransom stocks with a bench and a leg chain', culture: 'outlaw', tier: 'poor',
  type: 'pen', role: 'stocks', setting: 'both', rooms: ['ol_cages', 'cell', 'yard', 'court', 'guard'],
  anchor: 'floor', clearance: { front: 0.8, back: 0.6 }, materials: ['timber', 'metal', 'thatch', 'bronze', 'rustSteel'], w: 1.5, d: 0.7, h: 1.05, variants: 1,
  build: function (F) {
    const T = F.col('timberGrey'), TD = F.col('timberDark'), I = F.col('iron'), R = F.col('ironRust');
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0, 0, 0.14, 0.1, 0.7, 0, TD, 'wood');                                        /* the sole */
      F.box(sx, 0.1, 0, 0.1, 0.9, 0.1, 0, T, 'wood');                                         /* the upright, tenoned into it */
      F.box(sx, 1.0, 0, 0.12, 0.05, 0.12, 0, TD, 'wood');                                     /* its cap */
      for (const sz of [-1, 1]) F.beam(sx, 0.1, sz * 0.3, sx, 0.42, sz * 0.05, 0.06, 0.05, TD, 'wood');   /* the braces */
      F.rod(sx, 0.86, 0.04, sx, 0.86, 0.065, 0.012, TD, 'wood');                              /* the peg through the tenon */
    }
    F.box(0, 0.3, 0, 1.13, 0.2, 0.07, 0, T, 'wood');                                          /* the lower board */
    F.box(0, 0.5, 0, 1.13, 0.2, 0.07, 0, T, 'wood');                                          /* the upper board, lifted on its hinge */
    const holes = (top) => function (g, W, H) {
      g.fillStyle = F.css(T); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(F.col('soot'));
      for (const u of [0.2, 0.4, 0.6, 0.8]) { g.beginPath(); g.arc(u * W, top ? 0 : H, H * 0.62, 0, Math.PI * 2); g.fill(); }
      g.globalAlpha = 0.25; g.fillStyle = F.css(TD); for (let i = 0; i < 6; i++) g.fillRect(0, (i + 0.3) * H / 6, W, 1); g.globalAlpha = 1;
    };
    F.decal(0, 0.36, 0.037, 0.96, 0.14, 0, 'ol_stocks_holes_lo', holes(true), 'wood');      /* the leg holes, worn black */
    F.decal(0, 0.5, 0.037, 0.96, 0.14, 0, 'ol_stocks_holes_hi', holes(false), 'wood');
    for (const sx of [-0.42, 0.42]) F.box(sx, 0.52, 0.046, 0.04, 0.16, 0.02, 0, I, 'metal');   /* straps over the upper board */
    OLF.studs(F, -0.42, 0.42, 0.65, 0.058, 2, I);
    F.box(-0.52, 0.44, 0.046, 0.06, 0.18, 0.02, 0, R, 'rust');                                 /* the hinge strap */
    OLF.loop(F, -0.55, 0.5, 0.05, 0.025, 0.025, 0.008, R, 'rust', 'yz', 8);
    F.box(0.5, 0.42, 0.046, 0.04, 0.16, 0.02, 0, I, 'metal');                                  /* the hasp, and its lock */
    OLF.padlock(F, 0.5, 0.36, 0.056, I, F.col('brass'));
    for (const sx of [-0.4, 0.4]) F.box(sx, 0, -0.22, 0.12, 0.3, 0.2, 0, TD, 'wood');          /* the bench the held man sits on */
    F.box(0, 0.3, -0.22, 1.0, 0.05, 0.22, 0, T, 'wood');
    F.box(0.53, 1.0, 0, 0.04, 0.05, 0.04, 0, I, 'metal');                                      /* a staple, and the leg chain */
    OLF.chain(F, 0.57, 0.86, -0.03, 0.3, 0.37, -0.2, 0.05, 0.005, I);
    OLF.loop(F, 0.26, 0.362, -0.2, 0.045, 0.045, 0.008, I, 'metal', 'xz', 10);
    for (let i = 0; i < 5; i++) F.blob(-0.5 + i * 0.25, 0.012, 0.22 - (i % 2) * 0.05, 0.09, 0.022, i * 0.7, F.col(i % 2 ? 'straw' : 'strawDark'), 'thatch');
  }
});

FURN({
  key: 'ol_common_ransom_cage', name: 'Standing ransom cage of bar iron on a timber sill', culture: 'outlaw', tier: 'common',
  type: 'pen', role: 'cage', setting: 'both', rooms: ['ol_cages', 'cell', 'yard', 'store', 'guard'],
  anchor: 'floor', clearance: { front: 0.9 }, materials: ['timber', 'metal', 'thatch', 'terracotta', 'bronze', 'rustSteel'], w: 1.3, d: 1.3, h: 2.1, variants: 2,
  build: function (F) {
    const T = F.col(F.variant ? 'timberGrey' : 'timberDark'), I = F.col('iron'), R = F.col('ironRust');
    F.box(0, 0, 0.6, 1.3, 0.14, 0.1, 0, T, 'wood'); F.box(0, 0, -0.6, 1.3, 0.14, 0.1, 0, T, 'wood');   /* the sill, halved at the corners */
    for (const sx of [-0.6, 0.6]) F.box(sx, 0.005, 0, 0.1, 0.13, 1.1, 0, T, 'wood');
    for (let i = 0; i < 5; i++) F.box(-0.44 + i * 0.22, 0.1, 0, 0.205, 0.035, 1.1, 0, F.col(i % 2 ? 'plankDark' : 'plankRaw'), 'plank');   /* the floor */
    for (const sx of [-0.6, 0.6]) for (const sz of [-0.6, 0.6]) F.box(sx, 0.14, sz, 0.1, 1.84, 0.1, 0, T, 'wood');   /* the corner posts */
    F.box(0, 1.98, 0.6, 1.3, 0.12, 0.1, 0, T, 'wood'); F.box(0, 1.98, -0.6, 1.3, 0.12, 0.1, 0, T, 'wood');      /* the head frame */
    for (const sx of [-0.6, 0.6]) F.box(sx, 1.985, 0, 0.1, 0.11, 1.1, 0, T, 'wood');
    const bars = [-0.49, -0.35, -0.21, -0.07, 0.07, 0.21, 0.35, 0.49];
    for (const b of bars) {
      F.rod(b, 0.12, -0.6, b, 2.0, -0.6, 0.013, I, 'metal');                                   /* back */
      F.rod(-0.6, 0.12, b, -0.6, 2.0, b, 0.013, I, 'metal'); F.rod(0.6, 0.12, b, 0.6, 2.0, b, 0.013, I, 'metal');
      if (Math.abs(b) > 0.3) F.rod(b, 0.12, 0.6, b, 2.0, 0.6, 0.013, I, 'metal');             /* front, beside the door */
      F.rod(-0.56, 2.04, b, 0.56, 2.04, b, 0.012, I, 'metal');                                  /* the roof bars */
    }
    F.box(0, 1.02, -0.6, 1.1, 0.04, 0.03, 0, I, 'metal');                                       /* the flat-iron mid bands */
    F.box(-0.6, 1.025, 0, 0.03, 0.04, 1.1, 0, I, 'metal'); F.box(0.6, 1.025, 0, 0.03, 0.04, 1.1, 0, I, 'metal');
    /* the door: its own flat-iron frame and bars, hung on two loops on the left */
    for (const y of [0.2, 1.02, 1.86]) F.box(0, y, 0.6, 0.6, 0.04, 0.03, 0, I, 'metal');
    for (const sx of [-0.29, 0.29]) F.box(sx, 0.19, 0.6, 0.035, 1.72, 0.036, 0, I, 'metal');
    for (const b of [-0.15, 0, 0.15]) F.rod(b, 0.22, 0.6, b, 1.88, 0.6, 0.012, I, 'metal');
    for (const y of [0.4, 1.6]) OLF.loop(F, -0.32, y, 0.6, 0.03, 0.03, 0.008, R, 'rust', 'xz', 8);
    OLF.padlock(F, 0.29, 0.98, 0.615, I, F.col('brass'));
    for (let i = 0; i < 7; i++) F.blob(-0.35 + (i % 3) * 0.25, 0.16, -0.35 + Math.floor(i / 3) * 0.22, 0.16, 0.05, i * 0.9, F.col(i % 2 ? 'straw' : 'strawDark'), 'thatch');
    F.lathe(0.35, 0.135, 0.3, [[0, 0], [0.08, 0], [0.11, 0.06], [0.1, 0.066], [0.07, 0.022], [0, 0.022]], 0, F.col('clayJar'), 'terracotta', { nu: 14 });   /* the water bowl */
    OLF.chain(F, -0.55, 0.9, -0.55, -0.25, 0.2, -0.3, 0.05, 0.005, I);                              /* the chain and its manacle */
    OLF.loop(F, -0.22, 0.19, -0.28, 0.045, 0.045, 0.008, I, 'metal', 'xz', 10);
  }
});

FURN({
  key: 'ol_court_hanging_cage', name: 'Hanging cage on a chain, for a hostage of rank', culture: 'outlaw', tier: 'court',
  type: 'pen', role: 'cage', setting: 'both', rooms: ['ol_cages', 'ol_boss', 'hall', 'yard', 'court'],
  anchor: 'ceiling', clearance: { front: 0.8 }, materials: ['metal', 'bronze', 'thatch'], w: 0.9, d: 0.9, h: 2.4, variants: 1,
  build: function (F) {
    const I = F.col('iron'), D = F.col('ironDark'), B = F.col('brass');
    F.lathe(0, 0, 0, [[0, 0], [0.02, 0.008], [0.07, 0.035], [0.07, 0.04], [0, 0.04]], 0, D, 'metal', { nu: 12 });   /* the spike under it */
    F.cyl(0, 0.04, 0, 0.385, 0.03, 0, I, 'metal');                                                   /* the floor plate */
    const prof = [[0.38, 0.07], [0.405, 0.4], [0.41, 0.9], [0.395, 1.35], [0.34, 1.6], [0.21, 1.78], [0.07, 1.86]];
    for (let k = 0; k < 12; k++) {
      const a = (k + 0.5) * F.TAU / 12;
      F.tube(prof.map(p => [Math.cos(a) * p[0], p[1], Math.sin(a) * p[0]]), 0.01, I, 'metal', { seg: 6 });
    }
    OLF.loop(F, 0, 0.07, 0, 0.39, 0.39, 0.014, D, 'metal', 'xz', 28);                                  /* the hoops */
    OLF.loop(F, 0, 0.8, 0, 0.422, 0.422, 0.012, D, 'metal', 'xz', 28);
    OLF.loop(F, 0, 1.4, 0, 0.398, 0.398, 0.012, D, 'metal', 'xz', 28);
    F.lathe(0, 1.84, 0, [[0, 0], [0.08, 0], [0.08, 0.035], [0.045, 0.075], [0.03, 0.1], [0, 0.11]], 0, B, 'bronze', { nu: 12 });   /* the brass boss */
    OLF.loop(F, 0, 1.985, 0, 0.032, 0.035, 0.008, D, 'metal', 'xy', 12);                               /* the eye */
    OLF.chain(F, 0, 2.02, 0, 0, 2.33, 0, 0.055, 0.0055, D);
    OLF.loop(F, 0, 2.355, 0, 0.03, 0.03, 0.008, D, 'metal', 'yz', 8, Math.PI, F.TAU);                 /* the ceiling staple and plate */
    F.box(0, 2.36, 0, 0.24, 0.04, 0.24, 0, I, 'metal');
    OLF.studs(F, -0.09, 0.09, 2.365, 0.12, 2, D);
    F.box(0, 0.72, 0.405, 0.04, 0.16, 0.02, 0, D, 'metal');                                            /* the door's hasp and lock */
    OLF.padlock(F, 0, 0.66, 0.405, I, B);
    F.blob(0.05, 0.09, -0.05, 0.2, 0.04, 0.4, F.col('strawDark'), 'thatch');
    F.lathe(-0.2, 0.07, 0.12, [[0, 0], [0.04, 0], [0.045, 0.09], [0.036, 0.09], [0.034, 0.01], [0, 0.01]], 0, F.col('silver'), 'metal', { nu: 12 });   /* a tin cup */
  }
});

/* ================================================================
   THE VAULT SLOT: loot crate, loot chest, strongbox (each states what it holds)
   ================================================================ */
FURN({
  key: 'ol_poor_loot_crate', name: 'Rope-handled loot crate off a caravan', culture: 'outlaw', tier: 'poor',
  type: 'storage', role: 'chest', setting: 'both', rooms: ['ol_vault', 'store', 'yard', 'barracks', 'magazine'],
  anchor: 'floor', clearance: { front: 0.5 }, materials: ['timber', 'rope'], w: 0.8, d: 0.56, h: 0.57, variants: 2,
  inside: { w: 0.71, d: 0.47, h: 0.455 }, cap_m3: 0.15, cap_kg: 120,
  build: function (F) {
    const P = F.col(F.variant ? 'crateStencil' : 'plankRaw'), PD = F.col('plankDark'), RP = F.col('rope');
    for (const sz of [-0.2, 0.2]) F.box(0, 0, sz, 0.76, 0.04, 0.06, 0, PD, 'plank');                    /* the skids */
    F.box(0, 0.04, 0, 0.71, 0.025, 0.47, 0, PD, 'plank');                                             /* the floor */
    for (let i = 0; i < 3; i++) {
      const y = 0.04 + i * 0.16;
      for (const sz of [-1, 1]) F.box(0, y, sz * 0.2475, 0.76, 0.154, 0.025, 0, P, 'plank');          /* front and back boards */
      for (const sx of [-1, 1]) F.box(sx * 0.3675, y, 0, 0.025, 0.154, 0.47, 0, P, 'plank');          /* end boards */
    }
    for (const sx of [-1, 1]) for (const sz of [-1, 1]) F.box(sx * 0.355, 0.04, sz * 0.27, 0.05, 0.48, 0.02, 0, PD, 'plank');   /* corner battens */
    for (let i = 0; i < 3; i++) F.box(0, 0.52, -0.172 + i * 0.172, 0.76, 0.025, 0.168, 0, P, 'plank');  /* the lid boards */
    for (const sx of [-0.3, 0.3]) F.box(sx, 0.545, 0, 0.06, 0.02, 0.5, 0, PD, 'plank');                /* its cleats */
    for (const sx of [-1, 1]) {
      OLF.loop(F, sx * 0.392, 0.38, 0, 0.08, 0.06, 0.009, RP, 'rope', 'yz', 10, Math.PI, F.TAU);       /* rope handles through beckets */
      for (const sz of [-0.08, 0.08]) F.ell(sx * 0.388, 0.385, sz, 0.012, 0.016, 0.016, 0, RP, 'rope');
    }
    F.decal(0.05, 0.215, 0.2615, 0.5, 0.13, 0, 'ol_crate_marks_' + F.variant, function (g, W, H) {   /* a caravan house's mark, and a chalk tally over it */
      g.fillStyle = F.css(P); g.fillRect(0, 0, W, H);
      g.strokeStyle = F.css(F.col('soot')); g.lineWidth = 3;
      g.beginPath(); g.moveTo(W * 0.2, H * 0.15); g.lineTo(W * 0.3, H * 0.5); g.lineTo(W * 0.2, H * 0.85); g.lineTo(W * 0.1, H * 0.5); g.closePath(); g.stroke();
      g.beginPath(); g.arc(W * 0.2, H * 0.5, 3, 0, Math.PI * 2); g.fillStyle = F.css(F.col('soot')); g.fill();
      g.strokeStyle = F.css(F.col('chalk')); g.lineWidth = 2;
      for (let i = 0; i < 4; i++) { g.beginPath(); g.moveTo(W * (0.5 + i * 0.07), H * 0.2); g.lineTo(W * (0.5 + i * 0.07), H * 0.8); g.stroke(); }
      g.beginPath(); g.moveTo(W * 0.46, H * 0.7); g.lineTo(W * 0.76, H * 0.3); g.stroke();
    }, 'plank');
  }
});

FURN({
  key: 'ol_common_loot_chest', name: 'Iron-bound loot chest with a coopered lid', culture: 'outlaw', tier: 'common',
  type: 'storage', role: 'chest', setting: 'indoor', rooms: ['ol_vault', 'ol_boss', 'bedroom', 'store', 'barracks', 'hall'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['timber', 'metal', 'bronze'], w: 1.0, d: 0.6, h: 0.72, variants: 2,
  inside: { w: 0.84, d: 0.44, h: 0.5 }, cap_m3: 0.185, cap_kg: 160,
  build: function (F) {
    const P = F.col(F.variant ? 'timberDark' : 'timber'), PD = F.col('timberDark'), I = F.col('iron'), D = F.col('ironDark');
    for (const sx of [-0.4, 0.4]) for (const sz of [-0.26, 0.16]) F.box(sx, 0, sz, 0.08, 0.06, 0.08, 0, PD, 'wood');   /* the feet */
    F.box(0, 0.06, -0.05, 0.88, 0.38, 0.5, 0, P, 'wood');                                              /* the carcass, its back on the wall */
    for (let i = 0; i < 3; i++) F.box(0, 0.062 + i * 0.127, 0.2125, 0.88, 0.122, 0.025, 0, P, 'plank');  /* the front boards */
    F.rod(-0.45, 0.44, -0.04, 0.45, 0.44, -0.04, 0.245, P, 'wood');                                    /* the lid, eight staves round */
    for (const bx of [-0.43, -0.28, 0.28, 0.43]) F.rod(bx - 0.022, 0.44, -0.04, bx + 0.022, 0.44, -0.04, 0.257, I, 'metal');   /* its bands */
    for (const bx of [-0.3, 0.3]) { F.box(bx, 0.06, 0.235, 0.05, 0.38, 0.02, 0, I, 'metal');            /* the front straps, riveted */
      for (let j = 0; j < 4; j++) OLF.stud(F, bx, 0.1 + j * 0.1, 0.25, D); }
    for (const sx of [-1, 1]) { F.box(sx * 0.435, 0.06, 0.235, 0.05, 0.38, 0.02, 0, I, 'metal'); F.box(sx * 0.45, 0.06, 0.1975, 0.02, 0.38, 0.055, 0, I, 'metal'); }   /* the corner angles */
    F.box(0, 0.33, 0.235, 0.05, 0.12, 0.02, 0, D, 'metal');                                            /* the hasp, and its strap over the lid */
    const strap = []; for (let k = 0; k <= 8; k++) { const t = k / 8 * 1.3; strap.push([0, 0.44 + Math.sin(t) * 0.257, -0.04 + Math.cos(t) * 0.257]); }
    F.tube(strap, 0.012, D, 'metal', { seg: 6 });
    OLF.padlock(F, 0, 0.27, 0.245, I, F.col('brass'));
    for (const sx of [-1, 1]) OLF.handle(F, sx * 0.44, 0.36, -0.05, sx, I);
  }
});

FURN({
  key: 'ol_court_strongbox', name: 'Riveted strongbox with two locks on a stand', culture: 'outlaw', tier: 'court',
  type: 'storage', role: 'strongbox', setting: 'indoor', rooms: ['ol_vault', 'ol_boss', 'study', 'store', 'bedroom'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['metal', 'timber', 'bronze', 'cloth', 'gold', 'rope'], w: 0.76, d: 0.6, h: 0.74, variants: 1,
  inside: { w: 0.6, d: 0.44, h: 0.32 }, cap_m3: 0.084, cap_kg: 400,
  build: function (F) {
    const I = F.col('iron'), D = F.col('ironDark'), T = F.col('timberDark'), B = F.col('brass');
    for (const sx of [-0.32, 0.32]) for (const sz of [-0.24, 0.24]) F.lathe(sx, 0, sz, [[0, 0], [0.05, 0], [0.06, 0.04], [0.045, 0.1], [0, 0.1]], 0, T, 'wood', { nu: 12 });   /* bun feet */
    F.box(0, 0.1, 0, 0.76, 0.06, 0.6, 0, T, 'wood');                                                    /* the stand */
    F.box(0, 0.16, -0.05, 0.66, 0.36, 0.5, 0, I, 'metal');                                              /* the box */
    F.box(0, 0.17, 0.21, 0.64, 0.34, 0.02, 0, D, 'metal');                                              /* its front plate */
    for (const sx of [-0.31, 0.31]) F.box(sx, 0.16, 0.23, 0.04, 0.36, 0.02, 0, I, 'metal');            /* the edge straps */
    for (const y of [0.16, 0.48]) F.box(0, y, 0.232, 0.58, 0.04, 0.02, 0, I, 'metal');
    for (const sx of [-0.31, 0.31]) for (let j = 0; j < 5; j++) OLF.stud(F, sx, 0.22 + j * 0.06, 0.245, D);
    for (const y of [0.18, 0.5]) OLF.studs(F, -0.25, 0.25, y, 0.247, 6, D);
    F.box(0, 0.52, -0.05, 0.68, 0.06, 0.5, 0, I, 'metal');                                              /* the lid */
    for (const sx of [-0.25, 0.25]) F.box(sx, 0.58, -0.05, 0.04, 0.02, 0.5, 0, D, 'metal');
    F.box(0, 0.578, -0.05, 0.68, 0.026, 0.04, 0, D, 'metal');
    for (const sx of [-0.15, 0.15]) {                                                                    /* two hasps, two locks: the boss and his second */
      F.box(sx, 0.42, 0.234, 0.05, 0.16, 0.02, 0, D, 'metal');
      OLF.padlock(F, sx, 0.34, 0.244, I, B);
      F.ell(sx, 0.3, 0.226, 0.018, 0.024, 0.01, 0, B, 'bronze');                                       /* the keyhole escutcheons */
    }
    for (const sx of [-1, 1]) OLF.loop(F, sx * 0.338, 0.36, -0.05, 0.045, 0.045, 0.009, D, 'metal', 'yz', 10, Math.PI, F.TAU);   /* lifting rings */
    OLF.sack(F, 0.16, 0.6, -0.08, 0.07, 0.14, F.col('leather'), F.col('rope'), 'cloth');                /* a purse and an ingot on the lid */
    F.frustum(-0.14, 0.6, -0.1, 0.06, 0.045, 0.035, 0.2, F.col('silver'), 'metal', 4);
    F.frustum(-0.16, 0.635, -0.04, 0.05, 0.038, 0.03, -0.3, F.col('gilt'), 'gold', 4);
  }
});

/* ================================================================
   THE FENCE SLOT: the fence's counter and booth
   ================================================================ */
FURN({
  key: 'ol_common_fence_counter', name: "The fence's counter with a balance and the week's goods", culture: 'outlaw', tier: 'common',
  type: 'counter', role: 'counter', setting: 'both', rooms: ['ol_fence', 'shop', 'market', 'tavern', 'store'],
  anchor: 'floor', clearance: { front: 0.8, back: 0.7 }, materials: ['timber', 'bronze', 'cloth', 'metal', 'gold', 'emissive', 'rope'], w: 1.9, d: 0.75, h: 1.45, variants: 2,
  build: function (F) {
    const T = F.col('timber'), TD = F.col('timberDark'), B = F.col('brass');
    F.box(0, 0, -0.02, 1.84, 0.08, 0.6, 0, TD, 'wood');                                                 /* the plinth */
    for (let i = 0; i < 7; i++) F.box(-0.78 + i * 0.26, 0.08, 0.2825, 0.248, 0.82, 0.025, 0, F.col(i % 2 ? 'plankDark' : 'plankRaw'), 'plank');   /* the front boards, off a dozen crates */
    for (const sx of [-1, 1]) { F.box(sx * 0.905, 0.08, -0.02, 0.03, 0.82, 0.58, 0, TD, 'wood'); OLF.post(F, sx * 0.87, 0.08, 0.33, 0.04, 0.82, T, 'wood'); }
    F.box(0, 0.4, -0.05, 1.76, 0.03, 0.5, 0, TD, 'wood');                                              /* the shelf under it */
    F.box(0, 0.9, 0, 1.9, 0.05, 0.75, 0, T, 'wood');                                                    /* the top */
    F.rod(-0.88, 0.875, 0.33, 0.88, 0.875, 0.33, 0.015, TD, 'wood');
    /* the balance: a turned post, its beam and two pans hung on cords */
    F.lathe(0.6, 0.95, -0.15, [[0, 0], [0.09, 0], [0.09, 0.02], [0.03, 0.05], [0.025, 0.42], [0.04, 0.44], [0, 0.46]], 0, B, 'bronze', { nu: 12 });
    F.rod(0.4, 1.37, -0.15, 0.8, 1.37, -0.15, 0.008, B, 'bronze');
    for (const px of [0.42, 0.78]) {
      for (let k = 0; k < 3; k++) { const a = k * F.TAU / 3; F.rod(px, 1.37, -0.15, px + Math.cos(a) * 0.07, 1.06, -0.15 + Math.sin(a) * 0.07, 0.0025, F.col('rope'), 'rope'); }
      F.lathe(px, 1.04, -0.15, [[0, 0], [0.03, 0], [0.08, 0.02], [0.075, 0.024], [0.03, 0.008], [0, 0.008]], 0, B, 'bronze', { nu: 14 });
    }
    F.rod(-0.75, 1.01, 0.05, -0.35, 1.01, 0.05, 0.06, F.col(F.variant ? 'clothRed' : 'clothIndigo'), 'cloth');   /* a bolt of cloth */
    F.lathe(-0.12, 0.95, 0.12, [[0, 0], [0.06, 0], [0.06, 0.02], [0.02, 0.04], [0.018, 0.2], [0.04, 0.22], [0.04, 0.235], [0, 0.235]], 0, B, 'bronze', { nu: 12 });   /* a candlestick */
    F.lathe(0.12, 0.95, -0.12, [[0, 0], [0.05, 0], [0.08, 0.08], [0.06, 0.16], [0.035, 0.2], [0.045, 0.24], [0.035, 0.24], [0, 0.22]], 0, F.col('silver'), 'metal', { nu: 14 });   /* a silver ewer */
    OLF.loop(F, -0.1, 0.957, -0.15, 0.09, 0.06, 0.006, F.col('gilt'), 'gold', 'xz', 16);              /* a chain of gilt */
    OLF.coins(F, 0.28, 0.95, 0.15, 0.08, 0.04, F.col('gilt'));
  }
});

FURN({
  key: 'ol_common_fence_booth', name: "The fence's booth under a canvas awning", culture: 'outlaw', tier: 'common',
  type: 'stall', role: 'stall', setting: 'both', rooms: ['ol_fence', 'market', 'yard', 'shop', 'court'],
  anchor: 'floor', clearance: { front: 1.0 }, materials: ['timber', 'cloth', 'rope', 'terracotta', 'metal', 'emissive', 'glass', 'wicker'], w: 2.2, d: 1.6, h: 2.45, variants: 2,
  build: function (F) {
    const T = F.col('timber'), TD = F.col('timberDark'), C = F.col('canvasRaw'), RP = F.col('rope');
    for (const sx of [-1.0, 1.0]) { OLF.post(F, sx, 0, 0.7, 0.05, 2.15, T, 'wood'); OLF.post(F, sx, 0, -0.7, 0.05, 2.4, T, 'wood'); }
    F.rod(-1.0, 2.12, 0.7, 1.0, 2.12, 0.7, 0.03, TD, 'wood'); F.rod(-1.0, 2.37, -0.7, 1.0, 2.37, -0.7, 0.03, TD, 'wood');
    for (const sx of [-1.0, 1.0]) F.rod(sx, 2.37, -0.7, sx, 2.12, 0.7, 0.028, TD, 'wood');
    for (const sx of [-1.0, 1.0]) for (const sz of [-0.7, 0.7]) F.ell(sx, sz > 0 ? 2.12 : 2.37, sz, 0.045, 0.03, 0.045, 0, RP, 'rope');   /* lashings */
    F.beam(0, 2.415, -0.74, 0, 2.165, 0.76, 2.12, 0.025, C, 'cloth');                                   /* the awning */
    for (let i = 0; i < 8; i++) F.box(-0.92 + i * 0.263, 2.0, 0.765, 0.25, 0.14, 0.02, 0, F.col(i % 2 ? 'clothRed' : 'canvasRaw'), 'cloth');   /* its valance */
    F.box(0, 0.25, -0.74, 1.94, 2.0, 0.02, 0, F.col('canvasDark'), 'cloth');                         /* the back cloth */
    for (const y of [0.9, 1.4]) { F.box(0, y, -0.62, 1.8, 0.035, 0.22, 0, TD, 'plank');                 /* back shelves on brackets */
      for (const sx of [-0.8, 0, 0.8]) F.beam(sx, y - 0.15, -0.72, sx, y, -0.55, 0.04, 0.03, TD, 'wood'); }
    for (let i = 0; i < 5; i++) OLF.jar(F, -0.7 + i * 0.35, 0.935, -0.62, 0.07, 0.18, F.col(i % 2 ? 'clayJar' : 'clayGlaze'), 'terracotta');
    for (let i = 0; i < 3; i++) F.rod(-0.6 + i * 0.5, 1.48, -0.6, -0.3 + i * 0.5, 1.48, -0.6, 0.045, F.col(['clothOchre', 'clothGreen', 'clothRed'][i]), 'cloth');
    for (const sx of [-0.7, 0.7]) { F.beam(sx, 0, 0.3, sx, 0.8, 0.5, 0.06, 0.05, TD, 'wood'); F.beam(sx, 0, 0.7, sx, 0.8, 0.5, 0.06, 0.05, TD, 'wood'); }   /* the trestles */
    F.box(0, 0.8, 0.5, 1.8, 0.05, 0.42, 0, T, 'plank');                                                  /* the trade board */
    F.lathe(-0.5, 0.85, 0.5, [[0, 0], [0.12, 0], [0.16, 0.12], [0.15, 0.125], [0.11, 0.015], [0, 0.015]], 0, F.col('strawDark'), 'wicker', { nu: 16 });   /* a basket of oddments */
    for (let i = 0; i < 4; i++) F.beam(0.1 + i * 0.12, 0.862, 0.42, 0.14 + i * 0.12, 0.862, 0.62, 0.025, 0.02, F.col('iron'), 'metal');   /* knives laid out */
    OLF.jar(F, 0.75, 0.85, 0.5, 0.06, 0.16, F.col('retortGreen'), 'glass');
    F.box(0, 1.6, 0.715, 0.6, 0.3, 0.03, 0, TD, 'wood');                                               /* the sign: a hand and a coin, drawn */
    for (const sx of [-0.25, 0.25]) F.rod(sx, 1.9, 0.715, sx, 2.1, 0.7, 0.004, RP, 'rope');
    F.decal(0, 1.62, 0.732, 0.54, 0.26, 0, 'ol_fence_sign', function (g, W, H) {
      g.fillStyle = F.css(TD); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(F.col('chalk'));
      g.fillRect(W * 0.2, H * 0.45, W * 0.22, H * 0.35);
      for (let i = 0; i < 4; i++) g.fillRect(W * (0.2 + i * 0.055), H * 0.2, W * 0.04, H * 0.3);
      g.fillRect(W * 0.38, H * 0.5, W * 0.12, H * 0.08);
      g.fillStyle = F.css(F.col('gilt')); g.beginPath(); g.arc(W * 0.68, H * 0.5, H * 0.26, 0, Math.PI * 2); g.fill();
      g.strokeStyle = F.css(TD); g.lineWidth = 2; g.beginPath(); g.arc(W * 0.68, H * 0.5, H * 0.15, 0, Math.PI * 2); g.stroke();
    }, 'wood');
    F.rod(0.5, 2.12, 0.65, 0.5, 1.92, 0.65, 0.004, F.col('iron'), 'metal');                           /* a hanging lantern */
    F.lathe(0.5, 1.7, 0.65, [[0, 0], [0.06, 0], [0.06, 0.02], [0.05, 0.03], [0.05, 0.16], [0.06, 0.17], [0.03, 0.22], [0, 0.22]], 0, F.col('smokedGlass'), 'glass', { nu: 10 });
    F.cone(0.5, 1.75, 0.65, 0.015, 0.05, 0, F.col('flame'), 'glow');
    F.lamp(0.5, 1.8, 0.65, 0.6, 6);
    F.lathe(0.0, 0, 0.0, [[0, 0], [0.14, 0], [0.12, 0.4], [0.16, 0.42], [0.16, 0.45], [0, 0.45]], 0, TD, 'wood', { nu: 12 });   /* the fence's stool */
  }
});

/* ================================================================
   THE TRIBUTE SLOT: the toll steelyard and the tribute table
   ================================================================ */
FURN({
  key: 'ol_common_toll_steelyard', name: 'Toll steelyard on a gallows frame, a tolled sack on its pan', culture: 'outlaw', tier: 'common',
  type: 'workstation', role: 'steelyard', setting: 'both', rooms: ['ol_fence', 'yard', 'market', 'store', 'court'],
  anchor: 'floor', clearance: { front: 0.9 }, materials: ['timber', 'metal', 'bronze', 'cloth', 'rope'], w: 1.6, d: 1.0, h: 2.3, variants: 1,
  build: function (F) {
    const T = F.col('timberGrey'), TD = F.col('timberDark'), I = F.col('iron'), B = F.col('bronze');
    for (const sx of [-0.7, 0.7]) {
      F.box(sx, 0, 0, 0.14, 0.1, 0.95, 0, TD, 'wood');
      F.box(sx, 0.1, 0, 0.12, 2.05, 0.12, 0, T, 'wood');
      for (const sz of [-1, 1]) F.beam(sx, 0.1, sz * 0.42, sx, 0.62, sz * 0.06, 0.07, 0.06, TD, 'wood');
      F.beam(sx, 1.72, 0, sx * 0.72 / 0.7 - sx * 0.3, 2.15, 0, 0.06, 0.06, TD, 'wood');                 /* the knee braces */
    }
    F.box(0, 2.15, 0, 1.56, 0.14, 0.14, 0, T, 'wood');                                                 /* the crossbeam */
    F.rod(-0.1, 2.15, 0, -0.1, 2.09, 0, 0.012, I, 'metal');
    OLF.chain(F, -0.1, 2.09, 0, -0.1, 1.8, 0, 0.05, 0.005, I);
    F.tube([[-0.34, 1.76, 0], [-0.1, 1.76, 0], [0.3, 1.76, 0], [0.64, 1.76, 0]], (t) => 0.022 - t * 0.012, I, 'metal', { seg: 8 });   /* the steelyard */
    F.rod(-0.1, 1.735, 0, -0.1, 1.785, 0, 0.03, F.col('ironDark'), 'metal');
    for (let i = 0; i < 7; i++) F.ell(0.05 + i * 0.08, 1.78, 0, 0.01, 0.01, 0.012, 0, B, 'bronze');     /* the graduation pins */
    OLF.chain(F, -0.28, 1.745, 0, -0.28, 1.32, 0, 0.05, 0.005, I);                                    /* the short arm's hook, cords and pan */
    for (let k = 0; k < 3; k++) { const a = (k + 0.25) * F.TAU / 3; F.rod(-0.28, 1.3, 0, -0.28 + Math.cos(a) * 0.29, 0.68, Math.sin(a) * 0.29, 0.004, F.col('rope'), 'rope'); }
    F.lathe(-0.28, 0.62, 0, [[0, 0], [0.12, 0], [0.31, 0.05], [0.3, 0.06], [0.1, 0.02], [0, 0.02]], 0, B, 'bronze', { nu: 18 });
    OLF.sack(F, -0.28, 0.64, 0, 0.16, 0.32, F.col('canvasRaw'), F.col('rope'), 'cloth');
    OLF.loop(F, -0.28, 0.77, 0, 0.162, 0.146, 0.009, F.col('chalk'), 'cloth', 'xz', 18);              /* the chalk stripe: paid */
    OLF.loop(F, 0.48, 1.76, 0, 0.03, 0.03, 0.006, I, 'metal', 'yz', 10);                              /* the poise on its loop */
    F.rod(0.48, 1.73, 0, 0.48, 1.62, 0, 0.005, I, 'metal');
    F.lathe(0.48, 1.44, 0, [[0, 0], [0.05, 0.02], [0.07, 0.07], [0.05, 0.14], [0.02, 0.18], [0, 0.18]], 0, B, 'bronze', { nu: 12 });
    F.box(0.45, 0, 0.25, 0.3, 0.22, 0.24, 0, TD, 'wood');                                              /* the toll box, a slot in its lid */
    F.box(0.45, 0.22, 0.25, 0.32, 0.03, 0.26, 0, T, 'wood');
    F.box(0.45, 0.25, 0.25, 0.12, 0.02, 0.04, 0, F.col('brass'), 'bronze');
    OLF.padlock(F, 0.45, 0.1, 0.37, I, F.col('brass'));
  }
});

FURN({
  key: 'ol_common_tribute_table', name: 'Trestle tribute table piled with what the road paid', culture: 'outlaw', tier: 'common',
  type: 'table', role: 'table', setting: 'both', rooms: ['ol_fence', 'ol_boss', 'yard', 'hall', 'court', 'store'],
  anchor: 'floor', clearance: { front: 0.7, back: 0.6 }, materials: ['timber', 'cloth', 'rope', 'terracotta', 'gold', 'wicker', 'food'], w: 1.7, d: 0.9, h: 1.1, variants: 2,
  build: function (F) {
    const T = F.col('timber'), TD = F.col('timberDark');
    for (const sx of [-0.62, 0.62]) {
      F.box(sx, 0, 0, 0.08, 0.06, 0.78, 0, TD, 'wood');                                                /* the trestle's foot */
      for (const sz of [-1, 1]) F.beam(sx, 0.06, sz * 0.32, sx, 0.68, sz * 0.05, 0.07, 0.05, T, 'wood');
      F.box(sx, 0.68, 0, 0.1, 0.06, 0.62, 0, TD, 'wood');                                              /* its head */
    }
    F.box(0, 0.28, 0, 1.34, 0.06, 0.05, 0, TD, 'wood');                                                 /* the stretcher, wedged */
    for (const sx of [-1, 1]) F.box(sx * 0.7, 0.27, 0, 0.03, 0.08, 0.07, 0.3, T, 'wood');
    for (let i = 0; i < 3; i++) F.box(0, 0.74, -0.3 + i * 0.3, 1.7, 0.045, 0.29, 0, i % 2 ? TD : T, 'plank');   /* the top */
    OLF.sack(F, -0.6, 0.785, -0.2, 0.13, 0.3, F.col('canvasRaw'), F.col('rope'), 'cloth');
    OLF.sack(F, -0.38, 0.785, -0.25, 0.11, 0.24, F.col(F.variant ? 'canvasDark' : 'woolRaw'), F.col('rope'), 'cloth');
    for (let i = 0; i < 5; i++) F.rod(-0.2, 0.805 + (i > 2 ? 0.035 : 0), 0.15 + (i % 3) * 0.042 + (i > 2 ? 0.02 : 0), 0.0, 0.805 + (i > 2 ? 0.035 : 0), 0.15 + (i % 3) * 0.042 + (i > 2 ? 0.02 : 0), 0.02, F.col('gilt'), 'gold');   /* rolled coin */
    OLF.jar(F, 0.25, 0.785, -0.2, 0.1, 0.2, F.col('clayJar'), 'terracotta');
    F.rod(0.1, 0.845, 0.22, 0.5, 0.845, 0.22, 0.06, F.col(F.variant ? 'clothGreen' : 'clothOchre'), 'cloth');
    F.lathe(0.62, 0.785, -0.05, [[0, 0], [0.12, 0], [0.15, 0.1], [0.14, 0.105], [0.11, 0.012], [0, 0.012]], 0, F.col('straw'), 'wicker', { nu: 16 });   /* a basket of cheeses */
    for (const c of [[0.56, 0.797, -0.11], [0.67, 0.797, -0.03], [0.6, 0.844, -0.06]]) F.cyl(c[0], c[1], c[2], 0.05, 0.045, 0, F.col('cheese'), 'food');
    F.ell(0.6, 0.83, 0.25, 0.12, 0.05, 0.07, 0.4, F.col('meat'), 'food');                               /* a ham */
  }
});

/* ================================================================
   THE BOSS SLOT: the raid table and the three seats
   ================================================================ */
FURN({
  key: 'ol_common_raid_table', name: 'Raid table with a drawn hide map, pins and tokens', culture: 'outlaw', tier: 'common',
  type: 'table', role: 'raid_table', setting: 'indoor', rooms: ['ol_boss', 'hall', 'war_room', 'study', 'guard'],
  anchor: 'floor', clearance: { front: 0.8, back: 0.8, left: 0.6, right: 0.6 }, materials: ['timber', 'hide', 'stone', 'metal', 'terracotta', 'emissive', 'bronze', 'bone'], w: 2.0, d: 1.2, h: 0.96, variants: 2,
  build: function (F) {
    const T = F.col('timberDark'), TP = F.col('timber'), INK = F.col('ink'), RD = F.col('raddle');
    for (const sx of [-0.85, 0.85]) for (const sz of [-0.48, 0.48]) OLF.post(F, sx, 0, sz, 0.06, 0.72, TP, 'wood');
    for (const sz of [-0.48, 0.48]) F.box(0, 0.6, sz, 1.6, 0.1, 0.04, 0, T, 'wood');                     /* aprons */
    for (const sx of [-0.85, 0.85]) { F.box(sx, 0.6, 0, 0.04, 0.1, 0.84, 0, T, 'wood'); F.box(sx, 0.12, 0, 0.05, 0.05, 0.84, 0, T, 'wood'); }
    F.box(0, 0.125, 0, 1.64, 0.05, 0.05, 0, T, 'wood');                                                 /* the stretchers */
    for (let i = 0; i < 4; i++) F.box(0, 0.72, -0.45 + i * 0.3, 2.0, 0.05, 0.295, 0, i % 2 ? T : TP, 'plank');   /* the top */
    const y0 = 0.77;
    F.pillow(0, y0 + 0.0035, 0, 1.5, 0.007, 0.9, 0, F.col('mapHide'), 'hide', { puff: 0.2, round: 8, pinch: 0.02 });   /* the map, a scraped hide */
    const Y = y0 + 0.009, flat = (pts, r, c) => F.tube(pts.map(p => [p[0], Y, p[1]]), r, c, 'hide', { seg: 5 });
    const riv = []; for (let i = 0; i <= 12; i++) { const x = -0.7 + i * 0.12; riv.push([x, -0.15 + Math.sin(i * 0.9) * 0.08 + i * 0.012]); }
    flat(riv, 0.005, F.col('inkBlue'));                                                                 /* the river */
    flat([[0.0, -0.08], [0.05, 0.05], [0.0, 0.18], [0.06, 0.38]], 0.004, F.col('inkBlue'));             /* its tributary */
    for (let i = 0; i < 9; i++) flat([[-0.65 + i * 0.13, 0.28 - i * 0.01], [-0.58 + i * 0.13, 0.27 - i * 0.01]], 0.004, INK);   /* the road, dashed */
    for (let i = 0; i < 7; i++) F.lathe(-0.55 + (i % 4) * 0.12, Y - 0.003, -0.33 + Math.floor(i / 4) * 0.08, [[0, 0], [0.035, 0], [0.01, 0.012], [0, 0.014]], 0, INK, 'hide', { nu: 10 });   /* the hills */
    for (const p of [[0.35, 0.22], [-0.3, 0.05], [0.55, -0.25]]) {                                       /* the places: a ring with a dot */
      OLF.loop(F, p[0], Y, p[1], 0.03, 0.03, 0.004, INK, 'hide', 'xz', 12);
      F.lathe(p[0], Y - 0.003, p[1], [[0, 0], [0.01, 0], [0, 0.006]], 0, INK, 'hide', { nu: 8 });
    }
    flat([[0.35, 0.22], [0.2, 0.15], [0.05, 0.12], [-0.12, 0.1], [-0.27, 0.06]], 0.006, RD);            /* the raid's line, in red chalk, and its head */
    flat([[-0.27, 0.06], [-0.2, 0.11]], 0.006, RD); flat([[-0.27, 0.06], [-0.21, 0.01]], 0.006, RD);
    const pawn = [[0, 0], [0.022, 0], [0.022, 0.008], [0.012, 0.02], [0.014, 0.05], [0.02, 0.058], [0, 0.072]];
    for (const p of [[0.32, 0.26], [0.38, 0.19], [0.1, 0.11]]) F.lathe(p[0], Y, p[1], pawn, 0, F.col(F.variant ? 'bone' : 'timberPale'), F.variant ? 'bone' : 'wood', { nu: 10 });   /* the riders */
    for (const p of [[-0.32, 0.02], [0.52, -0.28]]) { F.rod(p[0], Y, p[1], p[0], Y + 0.07, p[1], 0.003, F.col('iron'), 'metal'); F.ell(p[0], Y + 0.075, p[1], 0.012, 0.012, 0.012, 0, RD, 'terracotta'); }   /* pins */
    for (const p of [[-0.74, -0.44], [0.74, 0.44], [-0.74, 0.44]]) F.blob(p[0], y0 + 0.03, p[1], 0.05, 0.06, p[0], F.col('stone'), 'stone');   /* stones on the corners */
    F.beam(0.74, 0.77, -0.44, 0.74, 0.96, -0.44, 0.025, 0.02, F.col('iron'), 'metal');                 /* a knife stood in the last corner */
    F.box(0.74, 0.86, -0.44, 0.07, 0.02, 0.025, 0, F.col('brass'), 'bronze');
    F.tube([[0.74, 0.87, -0.44], [0.74, 0.95, -0.44]], 0.014, F.col('leather'), 'hide', { seg: 8 });
    F.lathe(-0.85, 0.77, 0.0, [[0, 0], [0.05, 0], [0.06, 0.03], [0.05, 0.04], [0.015, 0.045], [0.01, 0.06], [0, 0.06]], 0, F.col('clayDark'), 'terracotta', { nu: 12 });   /* the oil lamp */
    F.cone(-0.85, 0.83, 0.0, 0.012, 0.04, 0, F.col('flame'), 'glow');
    F.lamp(-0.85, 0.88, 0.0, 0.6, 5);
  }
});

FURN({
  key: 'ol_poor_boss_seat', name: "A raider chief's seat: crates, a hide and a broken cart wheel", culture: 'outlaw', tier: 'poor',
  type: 'chair', role: 'throne', setting: 'both', rooms: ['ol_boss', 'hall', 'yard', 'court'],
  anchor: 'wall', clearance: { front: 0.9 }, materials: ['timber', 'metal', 'hide', 'bone'], w: 1.6, d: 0.85, h: 1.55, variants: 2,
  build: function (F) {
    const P = F.col('plankRaw'), PD = F.col('plankDark'), T = F.col('timberDark'), I = F.col('iron');
    /* the wheel behind it: rim, hub, spokes (one snapped off) */
    OLF.loop(F, 0, 0.78, -0.39, 0.74, 0.74, 0.03, T, 'wood', 'xy', 40);
    OLF.loop(F, 0, 0.78, -0.39, 0.765, 0.765, 0.008, I, 'metal', 'xy', 40);
    F.rod(0, 0.78, -0.425, 0, 0.78, -0.32, 0.09, T, 'wood');
    for (let k = 0; k < 12; k++) { if (k === 4) continue; const a = k * F.TAU / 12; F.rod(Math.cos(a) * 0.09, 0.78 + Math.sin(a) * 0.09, -0.39, Math.cos(a) * 0.72, 0.78 + Math.sin(a) * 0.72, -0.39, 0.02, T, 'wood'); }
    F.rod(Math.cos(4 * F.TAU / 12) * 0.09, 0.78 + Math.sin(4 * F.TAU / 12) * 0.09, -0.39, Math.cos(4 * F.TAU / 12) * 0.3, 0.78 + Math.sin(4 * F.TAU / 12) * 0.3, -0.39, 0.02, T, 'wood');
    /* a horned skull on the hub */
    F.ell(0, 0.86, -0.25, 0.07, 0.06, 0.08, 0, F.col('bone'), 'bone');
    for (const sx of [-1, 1]) F.tube([[sx * 0.05, 0.9, -0.27], [sx * 0.14, 0.96, -0.28], [sx * 0.2, 1.06, -0.26], [sx * 0.19, 1.14, -0.22]], (t) => 0.022 - t * 0.016, F.col('hornDark'), 'bone', { seg: 6 });
    /* two loot crates for the seat */
    for (const sx of [-0.28, 0.28]) {
      F.box(sx, 0, 0.04, 0.54, 0.44, 0.6, 0, F.variant ? PD : P, 'plank');
      for (let i = 0; i < 3; i++) F.box(sx, 0.01 + i * 0.145, 0.35, 0.56, 0.135, 0.02, 0, P, 'plank');
      for (const cx of [-0.25, 0.25]) F.box(sx + cx, 0, 0.36, 0.04, 0.44, 0.02, 0, PD, 'plank');
    }
    F.box(0, 0.44, 0.04, 1.12, 0.04, 0.62, 0, T, 'plank');                                                /* the seat board */
    F.pillow(0, 0.5, 0.06, 1.0, 0.05, 0.62, 0, F.col('fur'), 'fur', { puff: 0.4, side: 0.2 });           /* a hide thrown over */
    F.pillow(0.0, 0.62, -0.28, 0.9, 0.06, 0.24, 0, F.col('furDark'), 'fur', { puff: 0.5, rx: -1.2 });
  }
});

FURN({
  key: 'ol_common_boss_seat', name: "A lieutenant-chief's high seat with horns and a taken shield", culture: 'outlaw', tier: 'common',
  type: 'chair', role: 'throne', setting: 'indoor', rooms: ['ol_boss', 'hall', 'audience', 'war_room'],
  anchor: 'wall', clearance: { front: 0.9 }, materials: ['timber', 'hide', 'bone', 'metal', 'bronze'], w: 1.1, d: 0.9, h: 1.9, variants: 2,
  build: function (F) {
    const T = F.col(F.variant ? 'timber' : 'timberDark'), TD = F.col('timberDark'), I = F.col('iron');
    for (const sx of [-0.45, 0.45]) { OLF.post(F, sx, 0, -0.38, 0.055, 1.78, T, 'wood'); F.ball(sx, 1.8, -0.38, 0.05, F.col('brass'), 'bronze');
      OLF.post(F, sx, 0, 0.36, 0.05, 0.95, T, 'wood'); }
    for (const sz of [-0.38, 0.36]) { F.box(0, 0.4, sz, 0.84, 0.08, 0.05, 0, TD, 'wood'); F.box(0, 0.1, sz, 0.84, 0.05, 0.04, 0, TD, 'wood'); }
    for (const sx of [-0.45, 0.45]) { F.box(sx, 0.4, -0.01, 0.05, 0.08, 0.68, 0, TD, 'wood'); F.box(sx, 0.1, -0.01, 0.04, 0.05, 0.68, 0, TD, 'wood'); }
    F.pillow(0, 0.5, -0.01, 0.84, 0.07, 0.7, 0, F.col('hideTan'), 'hide', { puff: 0.35, side: 0.25 });      /* the slung hide seat */
    for (const sx of [-0.45, 0.45]) { F.box(sx, 0.92, -0.01, 0.07, 0.05, 0.82, 0, TD, 'wood'); F.ball(sx, 0.97, 0.37, 0.035, T, 'wood'); }   /* the arms */
    for (const sx of [-0.25, 0, 0.25]) F.box(sx, 0.5, -0.385, 0.16, 1.12, 0.03, 0, T, 'plank');            /* the back boards */
    F.box(0, 1.62, -0.38, 0.84, 0.12, 0.05, 0, TD, 'wood');                                                /* the crest rail */
    for (const sx of [-1, 1]) F.tube([[sx * 0.06, 1.72, -0.38], [sx * 0.2, 1.76, -0.37], [sx * 0.3, 1.84, -0.34], [sx * 0.29, 1.9, -0.3]], (t) => 0.03 - t * 0.022, F.col('bone'), 'bone', { seg: 7 });   /* the horns on it */
    F.ell(0, 1.73, -0.36, 0.06, 0.05, 0.03, 0, F.col('boneDark'), 'bone');
    F.rod(0, 1.12, -0.37, 0, 1.12, -0.34, 0.22, F.col('clothRed'), 'hide');                               /* a taken round shield */
    OLF.loop(F, 0, 1.12, -0.335, 0.22, 0.22, 0.012, I, 'metal', 'xy', 28);
    F.ell(0, 1.12, -0.335, 0.06, 0.06, 0.03, 0, F.col('bronze'), 'bronze');
    for (let k = 0; k < 8; k++) { const a = k * F.TAU / 8; OLF.stud(F, Math.cos(a) * 0.15, 1.12 + Math.sin(a) * 0.15, -0.335, F.col('bronze'), 'bronze'); }
  }
});

FURN({
  key: 'ol_court_boss_seat', name: "A boss's looted court throne on a dais, a taken standard by it", culture: 'outlaw', tier: 'court',
  type: 'chair', role: 'throne', setting: 'indoor', rooms: ['ol_boss', 'hall', 'audience', 'court'],
  anchor: 'wall', clearance: { front: 1.1 }, materials: ['timber', 'gold', 'cloth', 'bronze', 'metal', 'hide'], w: 1.4, d: 1.15, h: 2.3, variants: 2,
  build: function (F) {
    const T = F.col('timberDark'), G = F.col('gilt'), GD = F.col('giltDark'), V = F.col(F.variant ? 'clothIndigo' : 'velvet');
    F.box(0, 0, -0.1, 1.4, 0.12, 0.95, 0, T, 'wood');                                                      /* the dais and its step */
    F.box(0, 0, 0.475, 1.2, 0.06, 0.2, 0, T, 'wood');
    F.pillow(0, 0.123, 0.05, 1.2, 0.006, 0.6, 0, F.col('rugRed'), 'cloth', { puff: 0.15, round: 8 });
    const y0 = 0.12, cab = (lx, lz, sx, sz) => {                                                            /* a cabriole leg, knee out, pad foot */
      const pts = []; for (let k = 0; k <= 6; k++) { const t = k / 6, bulge = Math.sin(Math.PI * t * 0.9) * 0.05 - t * 0.02;
        pts.push([lx + sx * bulge, y0 + 0.42 * (1 - t) + 0.02, lz + sz * bulge]); }
      F.tube(pts, (t) => 0.035 - 0.015 * Math.sin(Math.PI * t), G, 'gold', { seg: 8 });
      F.ell(lx + sx * 0.0, y0 + 0.018, lz, 0.035, 0.018, 0.035, 0, GD, 'gold');
    };
    for (const sx of [-1, 1]) { cab(sx * 0.4, 0.15, sx, 1); cab(sx * 0.4, -0.45, sx, -1); }
    F.box(0, y0 + 0.44, -0.15, 0.92, 0.1, 0.72, 0, G, 'gold');                                             /* the seat rail */
    F.pillow(0, y0 + 0.59, -0.13, 0.84, 0.1, 0.64, 0, V, 'cloth', { puff: 0.6, side: 0.3 });              /* the cushion */
    for (const sx of [-0.43, 0.43]) {
      OLF.post(F, sx, y0 + 0.54, -0.48, 0.05, 1.5, G, 'gold');                                             /* the back posts, finials */
      F.lathe(sx, y0 + 2.04, -0.48, [[0, 0], [0.04, 0], [0.05, 0.05], [0.02, 0.1], [0.03, 0.12], [0, 0.14]], 0, GD, 'gold', { nu: 12 });
      F.box(sx, y0 + 0.84, -0.13, 0.06, 0.05, 0.62, 0, G, 'gold');                                         /* the arms, scrolled at the front */
      OLF.loop(F, sx, y0 + 0.82, 0.19, 0.05, 0.05, 0.02, GD, 'gold', 'yz', 12, -Math.PI / 2, Math.PI);
      F.beam(sx, y0 + 0.54, 0.15, sx, y0 + 0.8, 0.18, 0.04, 0.04, G, 'gold');
    }
    F.box(0, y0 + 0.7, -0.485, 0.8, 1.2, 0.04, 0, V, 'cloth');                                             /* the velvet back */
    for (const sx of [-1, 1]) F.box(sx * 0.39, y0 + 0.69, -0.46, 0.04, 1.22, 0.03, 0, G, 'gold');
    F.box(0, y0 + 1.9, -0.48, 0.86, 0.1, 0.06, 0, G, 'gold');                                              /* the cresting */
    F.lathe(0, y0 + 2.0, -0.48, [[0, 0], [0.06, 0], [0.08, 0.05], [0.05, 0.1], [0.03, 0.16], [0, 0.18]], 0, GD, 'gold', { nu: 12 });
    OLF.studs(F, -0.35, 0.35, y0 + 0.58, 0.215, 8, F.col('brass'), 'bronze');
    /* a sword laid across the arms */
    F.rod(-0.48, y0 + 0.9, 0.05, 0.4, y0 + 0.9, 0.05, 0.018, F.col('leather'), 'hide');
    F.rod(-0.52, y0 + 0.9, 0.05, -0.48, y0 + 0.9, 0.05, 0.03, F.col('brass'), 'bronze');
    /* the taken standard, its butt on the dais */
    F.lathe(0.62, y0, -0.4, [[0, 0], [0.025, 0], [0.022, 2.0], [0.03, 2.04], [0, 2.12]], 0, T, 'wood', { nu: 10 });
    F.rod(0.47, y0 + 1.86, -0.38, 0.69, y0 + 1.86, -0.38, 0.012, T, 'wood');
    F.decal(0.58, y0 + 1.02, -0.37, 0.22, 0.84, 0, 'ol_court_taken_standard_' + F.variant, function (g, W, H) {
      g.fillStyle = F.css(F.col(F.variant ? 'clothGreen' : 'clothIndigo')); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(G); g.fillRect(0, 0, W, H * 0.06); g.fillRect(0, H * 0.94, W, H * 0.06);
      g.beginPath(); g.arc(W * 0.5, H * 0.35, W * 0.28, 0, Math.PI * 2); g.fill();
      g.fillStyle = F.css(F.col('soot')); g.globalAlpha = 0.6; g.fillRect(W * 0.1, H * 0.6, W * 0.7, H * 0.08); g.globalAlpha = 1;   /* torn and scorched */
    }, 'cloth');
  }
});

/* ================================================================
   THE BEDS, THE LOOKOUTS AND THE ARMS
   ================================================================ */
FURN({
  key: 'ol_common_arms_rack', name: 'Rack of looted arms of many peoples', culture: 'outlaw', tier: 'common',
  type: 'rack', role: 'rack', setting: 'indoor', rooms: ['ol_boss', 'ol_vault', 'barracks', 'armoury', 'guard', 'hall'],
  anchor: 'wall', clearance: { front: 0.7 }, materials: ['timber', 'metal', 'bronze', 'hide', 'bone', 'cloth'], w: 1.7, d: 0.42, h: 1.95, variants: 1,
  build: function (F) {
    const T = F.col('timberDark'), TP = F.col('timber'), S = F.col('silver'), I = F.col('iron'), L = F.col('leather'), B = F.col('brass');
    for (const sx of [-0.8, 0.8]) F.box(sx, 0, -0.18, 0.08, 1.95, 0.06, 0, T, 'wood');                      /* the uprights */
    for (let i = 0; i < 7; i++) F.box(-0.6514 + i * 0.2171, 0.02, -0.2, 0.215, 1.86, 0.02, 0, F.col(i % 2 ? 'plankDark' : 'plankRaw'), 'plank');   /* the back boards */
    F.box(0, 1.5, -0.165, 1.52, 0.08, 0.05, 0, T, 'wood');                                                 /* the rails and the butt trough */
    F.box(0, 0.98, -0.165, 1.52, 0.06, 0.05, 0, T, 'wood');
    F.box(0, 0.06, -0.1, 1.52, 0.04, 0.18, 0, T, 'wood'); F.box(0, 0.1, -0.01, 1.52, 0.08, 0.02, 0, T, 'wood');
    const peg = (x, y) => F.rod(x, y, -0.14, x, y, -0.02, 0.012, TP, 'wood');
    /* a Free-Clan broadsword, hilt up on two pegs */
    peg(-0.68, 1.54); peg(-0.52, 1.54);
    F.beam(-0.6, 0.3, -0.06, -0.6, 1.52, -0.06, 0.05, 0.02, S, 'metal');
    F.cone(-0.6, 0.22, -0.06, 0.025, 0.08, 0, S, 'metal');
    F.rod(-0.72, 1.53, -0.06, -0.48, 1.53, -0.06, 0.012, I, 'metal');
    F.tube([[-0.6, 1.54, -0.06], [-0.6, 1.72, -0.06]], 0.017, L, 'hide', { seg: 8 });
    F.ell(-0.6, 1.75, -0.06, 0.035, 0.035, 0.015, 0, B, 'bronze');
    /* a curved sabre of the desert */
    peg(-0.3, 1.54);
    const sab = []; for (let i = 0; i <= 6; i++) { const t = i / 6; sab.push([-0.3 + 0.09 * t * t, 1.5 - t * 0.95, -0.06]); }
    for (let i = 0; i < 6; i++) F.beam(sab[i][0], sab[i][1], -0.06, sab[i + 1][0], sab[i + 1][1], -0.06, 0.04 - i * 0.003, 0.02, S, 'metal');
    OLF.loop(F, -0.27, 1.6, -0.06, 0.05, 0.08, 0.006, B, 'bronze', 'xy', 10, -Math.PI / 2, Math.PI / 2);
    F.tube([[-0.3, 1.52, -0.06], [-0.31, 1.68, -0.06]], 0.016, F.col('clothRed'), 'cloth', { seg: 8 });
    F.ell(-0.31, 1.7, -0.06, 0.025, 0.02, 0.02, 0, B, 'bronze');
    /* a bronze leaf spear of the marsh people, butt in the trough */
    F.rod(0.0, 0.12, -0.06, 0.0, 1.7, -0.08, 0.016, TP, 'wood');
    F.lathe(0.0, 1.66, -0.08, [[0, 0], [0.024, 0], [0.02, 0.08], [0, 0.09]], 0, F.col('bronze'), 'bronze', { nu: 10 });
    F.ell(0.0, 1.82, -0.08, 0.035, 0.11, 0.01, 0, F.col('bronze'), 'bronze');
    /* a Republic trade musket */
    F.beam(0.3, 0.12, -0.07, 0.3, 0.7, -0.07, 0.07, 0.04, TP, 'wood');
    F.beam(0.3, 0.7, -0.07, 0.3, 1.55, -0.07, 0.035, 0.035, TP, 'wood');
    F.rod(0.3, 0.68, -0.045, 0.3, 1.85, -0.045, 0.012, I, 'metal');
    F.box(0.3, 0.655, -0.045, 0.02, 0.08, 0.04, 0, I, 'metal');
    for (const y of [1.0, 1.35]) OLF.loop(F, 0.3, y, -0.06, 0.03, 0.03, 0.005, B, 'bronze', 'xz', 10);
    /* a fell axe of the north, head on the pegs */
    peg(0.52, 1.01); peg(0.62, 1.01);
    F.rod(0.57, 0.2, -0.06, 0.57, 1.06, -0.06, 0.017, TP, 'wood');
    F.beam(0.57, 1.03, -0.06, 0.7, 0.98, -0.06, 0.1, 0.02, I, 'metal');
    /* a quiver of arrows of the steppe */
    peg(0.74, 1.54);
    F.lathe(0.74, 0.9, -0.08, [[0, 0], [0.05, 0], [0.06, 0.55], [0.055, 0.58], [0, 0.58]], 0, L, 'hide', { nu: 10 });
    for (let i = 0; i < 5; i++) { const x = 0.72 + (i % 3) * 0.02, z = -0.09 + Math.floor(i / 3) * 0.025; F.rod(x, 1.45, z, x, 1.72, z, 0.005, TP, 'wood'); F.ell(x, 1.72, z, 0.012, 0.025, 0.012, 0, F.col('bone'), 'bone'); }
  }
});

FURN({
  key: 'ol_poor_bunk_rack', name: 'Three-tier bunk rack, rope-laced, straw pallets', culture: 'outlaw', tier: 'poor',
  type: 'bed', role: 'bunk', setting: 'indoor', rooms: ['barracks', 'dormitory', 'bedroom', 'ol_boss'],
  anchor: 'wall', clearance: { front: 0.6, left: 0.5 }, materials: ['timber', 'rope', 'thatch', 'cloth', 'hide'], w: 1.0, d: 2.0, h: 2.15, variants: 2,
  build: function (F) {
    const T = F.col('timberGrey'), TD = F.col('timberDark'), RP = F.col('rope');
    for (const sx of [-0.46, 0.46]) for (const sz of [-0.96, 0.96]) F.box(sx, 0, sz, 0.08, 2.15, 0.08, 0, T, 'wood');
    for (const y of [0.22, 0.92, 1.62]) {
      for (const sx of [-0.46, 0.46]) F.box(sx, y, 0, 0.06, 0.1, 1.84, 0, TD, 'wood');
      for (const sz of [-0.96, 0.96]) F.box(0, y, sz, 0.84, 0.1, 0.06, 0, TD, 'wood');
      for (let i = 0; i < 9; i++) F.rod(-0.43, y + 0.08, -0.84 + i * 0.21, 0.43, y + 0.08, -0.84 + i * 0.21, 0.008, RP, 'rope');
      for (const sx of [-0.2, 0.2]) F.rod(sx, y + 0.07, -0.93, sx, y + 0.07, 0.93, 0.008, RP, 'rope');
      F.pillow(0, y + 0.13, 0, 0.8, 0.08, 1.8, 0, F.col('straw'), 'thatch', { puff: 0.3, side: 0.3 });
      F.pillow(0, y + 0.18, 0.3, 0.78, 0.025, 1.0, 0, F.col(((y * 10) | 0) % 2 ^ F.variant ? 'feltRaw' : 'clothRed'), 'cloth', { puff: 0.2, side: 0.5 });
      F.bolster(0, y + 0.21, -0.75, 0.6, 0.07, 0, F.col('hideTan'), 'hide');
    }
    for (const y of [0.6, 1.3]) F.rod(-0.42, y, 0.96, 0.42, y, 0.96, 0.018, TD, 'wood');                 /* rungs at the foot */
    OLF.sack(F, 0.22, 1.82, 0.62, 0.09, 0.3, F.col('canvasDark'), RP, 'cloth');                          /* a kit bag on the top pallet */
    for (const sx of [-0.15, 0.05]) { F.box(sx, 0, 0.7, 0.1, 0.18, 0.24, 0, F.col('leather'), 'hide'); }   /* boots under */
  }
});

FURN({
  key: 'ol_poor_lookout_stool', name: "Lookout's tall three-legged stool with a horn", culture: 'outlaw', tier: 'poor',
  type: 'seating', role: 'stool', setting: 'both', rooms: ['guard', 'yard', 'hall', 'barracks', 'ol_fence'],
  anchor: 'floor', clearance: { front: 0.5 }, materials: ['timber', 'hide', 'metal', 'bone'], w: 0.56, d: 0.56, h: 0.95, variants: 1,
  build: function (F) {
    const T = F.col('timber'), TD = F.col('timberDark');
    const legs = [0, 1, 2].map(k => { const a = (k + 0.25) * F.TAU / 3; return [Math.cos(a), Math.sin(a)]; });
    for (const [c, s] of legs) F.rod(c * 0.11, 0.86, s * 0.11, c * 0.25, 0.015, s * 0.25, 0.022, TD, 'wood');
    for (let k = 0; k < 3; k++) { const a = legs[k], b = legs[(k + 1) % 3], r = 0.25 - 0.14 * 0.3 / 0.845; F.rod(a[0] * r, 0.3, a[1] * r, b[0] * r, 0.3, b[1] * r, 0.012, T, 'wood'); }
    OLF.loop(F, 0, 0.45, 0, 0.178, 0.178, 0.01, F.col('iron'), 'metal', 'xz', 20);                         /* the foot ring */
    F.lathe(0, 0.86, 0, [[0, 0], [0.17, 0], [0.2, 0.02], [0.2, 0.05], [0.17, 0.06], [0, 0.06]], 0, T, 'wood', { nu: 16 });   /* the seat */
    F.cyl(0, 0.92, 0, 0.15, 0.025, 0, F.col('hideTan'), 'hide');
    const h = legs[0], hr = 0.2;                                                                            /* the horn, hung on a thong from a leg */
    F.tube([[h[0] * hr + 0.02, 0.62, h[1] * hr], [h[0] * hr + 0.05, 0.52, h[1] * hr + 0.02], [h[0] * hr + 0.06, 0.42, h[1] * hr - 0.02], [h[0] * hr + 0.03, 0.36, h[1] * hr - 0.06]], (t) => 0.008 + t * 0.022, F.col('hornDark'), 'bone', { seg: 8 });
    F.rod(h[0] * 0.19, 0.66, h[1] * 0.19, h[0] * hr + 0.02, 0.62, h[1] * hr, 0.004, F.col('leather'), 'hide');
  }
});

FURN({
  key: 'ol_common_lookout_brazier', name: "Lookout's iron brazier on scrolled legs", culture: 'outlaw', tier: 'common',
  type: 'brazier', role: 'brazier', setting: 'both', rooms: ['guard', 'yard', 'hall', 'barracks', 'court', 'ol_fence', 'ol_boss'],
  anchor: 'floor', clearance: { front: 0.6, back: 0.4, left: 0.4, right: 0.4 }, materials: ['metal', 'stone', 'emissive', 'wicker'], w: 0.7, d: 0.7, h: 1.12, variants: 1,
  build: function (F) {
    const I = F.col('iron'), D = F.col('ironDark');
    for (let k = 0; k < 3; k++) {
      const a = (k + 0.25) * F.TAU / 3, c = Math.cos(a), s = Math.sin(a), pts = [];
      for (let i = 0; i <= 8; i++) { const t = i / 8, r = 0.2 + 0.1 * Math.sin(t * Math.PI / 2); pts.push([c * r, 0.78 - t * 0.72, s * r]); }
      for (let i = 1; i <= 5; i++) { const t = i / 5 * 1.6 * Math.PI, r = 0.3 + 0.015 * (1 - Math.cos(t)); pts.push([c * r, 0.06 - 0.03 * Math.sin(t), s * r]); }
      F.tube(pts, 0.014, I, 'metal', { seg: 6 });
    }
    F.lathe(0, 0.72, 0, [[0, 0], [0.05, 0], [0.18, 0.08], [0.25, 0.2], [0.26, 0.22], [0.22, 0.215], [0.17, 0.1], [0, 0.06]], 0, D, 'metal', { nu: 18 });   /* the bowl */
    for (const x of [-0.12, 0, 0.12]) F.rod(x, 0.94, -0.22, x, 0.94, 0.22, 0.008, I, 'metal');             /* the grill */
    F.lathe(0, 0.78, 0, [[0, 0], [0.2, 0], [0.12, 0.07], [0, 0.09]], 0, F.col('coal'), 'stone', { nu: 14 });
    for (let i = 0; i < 5; i++) F.ell(Math.cos(i * 1.3) * 0.1, 0.85, Math.sin(i * 1.3) * 0.1, 0.03, 0.02, 0.03, 0, F.col('ember'), 'glow');
    for (let i = 0; i < 3; i++) F.cone(Math.cos(i * 2.1) * 0.05, 0.86, Math.sin(i * 2.1) * 0.05, 0.06 - i * 0.012, 0.24 - i * 0.04, 0, F.col('flame'), 'glow');
    F.lamp(0, 1.0, 0, 1.2, 8);
    F.rod(0.31, 0.02, -0.08, 0.16, 0.95, -0.05, 0.008, I, 'metal');                                       /* a poker leant on it */
    OLF.loop(F, 0.155, 0.98, -0.05, 0.02, 0.03, 0.005, I, 'metal', 'xy', 8);
    F.lathe(-0.15, 0, 0.24, [[0, 0], [0.09, 0], [0.1, 0.13], [0.092, 0.135], [0.08, 0.012], [0, 0.012]], 0, F.col('strawDark'), 'wicker', { nu: 14 });   /* a basket of dung cakes */
    for (let i = 0; i < 3; i++) F.cyl(-0.15 + (i - 1) * 0.04, 0.012 + i * 0.03, 0.24, 0.05, 0.025, 0, F.col('ash'), 'stone');
  }
});

/* ================================================================
   BAND ROWS
   ================================================================ */
/* BF-04, the Red-Chalk Reivers (kits/highlands/PLAN-REIVERS.md): the company's pay chest, the captain's and the
   sergeant's locks, a red-chalk stripe on what is paid; and the colours, the pennant hung upside down, the turned disc */
FURN({
  key: 'ol_bf04_pay_chest', name: "The Reivers' pay chest with two locks and a red-chalk stripe", culture: 'outlaw', band: 'BF-04', tier: 'common',
  type: 'storage', role: 'coffer', setting: 'indoor', rooms: ['ol_vault', 'ol_boss', 'store', 'hall', 'barracks'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['timber', 'metal', 'bronze'], w: 0.97, d: 0.6, h: 0.64, variants: 1,
  inside: { w: 0.85, d: 0.44, h: 0.44 }, cap_m3: 0.16, cap_kg: 200,
  build: function (F) {
    const T = F.col('timber'), TD = F.col('timberDark'), I = F.col('iron'), D = F.col('ironDark');
    for (const sx of [-0.4, 0.4]) F.box(sx, 0, -0.05, 0.1, 0.06, 0.5, 0, TD, 'wood');                     /* the plinth rails */
    F.box(0, 0.06, -0.05, 0.9, 0.48, 0.5, 0, T, 'wood');                                                   /* the carcass */
    for (let i = 0; i < 3; i++) F.box(0, 0.062 + i * 0.159, 0.2125, 0.91, 0.154, 0.025, 0, i % 2 ? TD : T, 'plank');
    F.box(0, 0.54, -0.04, 0.95, 0.05, 0.52, 0, TD, 'wood');                                               /* the lid and breadboard ends */
    for (const sx of [-1, 1]) F.box(sx * 0.45, 0.59, -0.04, 0.05, 0.03, 0.52, 0, T, 'wood');
    F.box(0, 0.59, -0.05, 0.16, 0.02, 0.05, 0, F.col('brass'), 'bronze');                                  /* the pay slot's plate */
    F.cyl(0.2, 0.59, -0.1, 0.06, 0.025, 0, F.col('bronze'), 'bronze');                                     /* the turned disc, face down */
    for (const sx of [-1, 1]) { F.box(sx * 0.43, 0.06, 0.235, 0.05, 0.48, 0.02, 0, I, 'metal'); F.box(sx * 0.465, 0.06, 0.2, 0.02, 0.48, 0.05, 0, I, 'metal'); }
    for (const sx of [-0.2, 0.2]) { F.box(sx, 0.42, 0.235, 0.05, 0.14, 0.02, 0, D, 'metal'); OLF.padlock(F, sx, 0.35, 0.245, I, F.col('brass')); }
    F.decal(0, 0.12, 0.227, 0.55, 0.2, 0, 'ol_bf04_pay_stripe', function (g, W, H) {                     /* the stripe and the sergeant's tally */
      g.fillStyle = F.css(T); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(F.col('raddle')); g.globalAlpha = 0.85; g.fillRect(0, H * 0.38, W, H * 0.26); g.globalAlpha = 1;
      g.strokeStyle = F.css(F.col('chalk')); g.lineWidth = 2;
      for (let b = 0; b < 3; b++) { for (let i = 0; i < 4; i++) { g.beginPath(); g.moveTo(W * (0.1 + b * 0.3 + i * 0.05), H * 0.08); g.lineTo(W * (0.1 + b * 0.3 + i * 0.05), H * 0.32); g.stroke(); }
        g.beginPath(); g.moveTo(W * (0.07 + b * 0.3), H * 0.28); g.lineTo(W * (0.3 + b * 0.3), H * 0.1); g.stroke(); }
    }, 'plank');
    for (const sx of [-1, 1]) OLF.handle(F, sx * 0.45, 0.4, -0.05, sx, I);
  }
});

FURN({
  key: 'ol_bf04_colours', name: "The Reivers' colours: the pennant hung upside down, the turned disc on the pole", culture: 'outlaw', band: 'BF-04', tier: 'common',
  type: 'banner', role: 'colours', setting: 'both', rooms: ['ol_boss', 'hall', 'yard', 'court', 'barracks'],
  anchor: 'floor', clearance: { front: 0.6 }, materials: ['timber', 'cloth', 'stone', 'bronze', 'rope'], w: 1.0, d: 0.8, h: 2.9, variants: 1,
  build: function (F) {
    const T = F.col('timberDark'), RD = F.col('raddle');
    for (let i = 0; i < 9; i++) { const a = i * 0.7, r = i < 6 ? 0.28 : 0.14, s = i < 6 ? 0.13 : 0.11; F.blob(Math.cos(a) * r, i < 6 ? s * 0.5 : 0.21, Math.sin(a) * r * 0.9, s, s, a, F.col(i % 2 ? 'stone' : 'stoneDark'), 'stone'); }   /* the cairn */
    F.lathe(0, 0, 0, [[0, 0], [0.04, 0], [0.036, 1.4], [0.03, 2.8], [0.034, 2.83], [0, 2.9]], 0, T, 'wood', { nu: 12 });   /* the pole */
    for (const y of [1.9, 2.05, 2.2]) F.cyl(0, y, 0, 0.0345, 0.05, 0, RD, 'wood');                         /* red chalk rings */
    F.rod(-0.45, 2.62, 0, 0.45, 2.62, 0, 0.018, T, 'wood');                                                /* the crosspiece */
    for (const sx of [-0.4, 0.4]) F.rod(sx, 2.61, 0.0, sx, 2.56, 0.045, 0.004, F.col('rope'), 'rope');
    F.decal(0, 1.5, 0.05, 0.84, 1.06, 0, 'ol_bf04_colours_inverted', function (g, W, H) {                 /* the pennant, upside down: sett cut away, raddle bands */
      g.fillStyle = F.css(F.col('smokedWool')); g.fillRect(0, 0, W, H);
      g.fillStyle = F.css(F.col('woolRaw'));
      for (let i = 0; i < 4; i++) g.fillRect(W * (0.12 + i * 0.22), H * 0.45, W * 0.08, H * 0.5);         /* where the sett was cut out */
      g.fillStyle = F.css(RD); for (const v of [0.12, 0.3]) g.fillRect(0, H * v, W, H * 0.07);
      g.beginPath(); g.moveTo(W * 0.5, H * 0.04); g.lineTo(W * 0.62, H * 0.1); g.lineTo(W * 0.5, H * 0.16); g.lineTo(W * 0.38, H * 0.1); g.closePath();   /* the band's mark, turned over */
      g.fillStyle = F.css(F.col('bronze')); g.fill();
      g.fillStyle = F.css(F.col('soot')); g.beginPath(); g.moveTo(0, H); g.lineTo(W * 0.5, H * 0.86); g.lineTo(W, H); g.fill();
    }, 'cloth');
    F.rod(0, 1.34, 0.035, 0, 1.34, 0.055, 0.07, F.col('bronze'), 'bronze');                               /* the turned disc, its face to the pole */
    OLF.loop(F, 0.45, 2.5, 0, 0.04, 0.1, 0.012, RD, 'cloth', 'xy', 10);                                  /* a red-chalked skein tied on */
  }
});

/* BF-05, the Salt-Thirsters (kits/salt-thirsters/PLAN.md): Dry-Tongue's seat cut from salt blocks, his cracked waterskin */
FURN({
  key: 'ol_bf05_salt_block_seat', name: "Dry-Tongue's seat of cut salt blocks, the cracked waterskin hung on it", culture: 'outlaw', band: 'BF-05', tier: 'court',
  type: 'chair', role: 'throne', setting: 'both', rooms: ['ol_boss', 'hall', 'court', 'yard'],
  anchor: 'wall', clearance: { front: 1.0 }, materials: ['stone', 'hide', 'timber', 'rope'], w: 1.3, d: 0.9, h: 1.7, variants: 1,
  build: function (F) {
    const C = ['salt', 'saltGrey', 'saltPink'], col = (i) => F.col(C[i % 3]);
    for (let i = 0; i < 3; i++) F.box(-0.3 + i * 0.3, 0, 0.0, 0.29, 0.22, 0.52, (i - 1) * 0.02, col(i), 'stone');   /* the lower course */
    for (let i = 0; i < 2; i++) F.box(-0.15 + i * 0.3, 0.22, 0.02, 0.29, 0.2, 0.5, (i ? -1 : 1) * 0.025, col(i + 1), 'stone');   /* the upper, crossing the joints */
    for (const sx of [-1, 1]) { F.box(sx * 0.53, 0, 0.0, 0.22, 0.62, 0.5, sx * 0.03, col(sx + 1), 'stone'); F.box(sx * 0.53, 0.62, 0.02, 0.24, 0.1, 0.46, 0, F.col('saltCrust'), 'stone'); }   /* the arms */
    for (let i = 0; i < 3; i++) F.box((i - 1) * 0.3, 0, -0.355, 0.29, 0.5, 0.18, 0, col(i + 2), 'stone');  /* the back, slab on slab */
    for (let i = 0; i < 2; i++) F.box(-0.15 + i * 0.3, 0.5, -0.355, 0.29, 0.5, 0.18, (i ? 1 : -1) * 0.02, col(i), 'stone');
    F.box(0, 1.0, -0.36, 0.62, 0.4, 0.16, 0, F.col('salt'), 'stone');
    for (const sx of [-0.2, 0.2]) F.box(sx, 1.4, -0.36, 0.16, 0.22, 0.14, 0, F.col('saltGrey'), 'stone');   /* the crown, notched */
    F.lathe(0, 1.4, -0.36, [[0, 0], [0.06, 0], [0, 0.3]], 0, F.col('saltPink'), 'stone', { nu: 10 });     /* a salt cone between */
    F.pillow(0, 0.45, 0.04, 0.6, 0.06, 0.5, 0, F.col('hideTan'), 'hide', { puff: 0.35, side: 0.2 });
    for (let i = 0; i < 6; i++) F.blob(-0.5 + i * 0.2, 0.015, 0.36, 0.1, 0.03, i, F.col('saltCrust'), 'stone');   /* crust at the foot */
    /* the cracked waterskin on its peg */
    F.rod(0.42, 1.12, -0.27, 0.42, 1.12, -0.2, 0.014, F.col('timberDark'), 'wood');
    F.ell(0.42, 0.92, -0.2, 0.1, 0.16, 0.06, 0.2, F.col('hidePale'), 'hide');
    F.lathe(0.42, 1.06, -0.2, [[0, 0], [0.03, 0], [0.02, 0.06], [0.028, 0.08], [0, 0.08]], 0, F.col('hideDark'), 'hide', { nu: 10 });
    F.rod(0.42, 1.12, -0.2, 0.42, 1.08, -0.2, 0.004, F.col('rope'), 'rope');
    F.tube([[0.35, 0.98, -0.15], [0.39, 0.92, -0.142], [0.37, 0.86, -0.145], [0.41, 0.8, -0.152]], 0.006, F.col('soot'), 'hide', { seg: 5 });   /* the crack */
  }
});

/* BF-13, the Goldclaws (kits/lizardmen/PLAN-GOLDCLAWS.md): bronze and bone only, no iron, no woven plant cloth */
FURN({
  key: 'ol_bf13_gorget_stand', name: "The Interdictor's gorget on a bone stand, oracle bones hung by it", culture: 'outlaw', band: 'BF-13', tier: 'court',
  type: 'rack', role: 'armour_stand', setting: 'indoor', rooms: ['ol_boss', 'hall', 'shrine', 'audience'],
  anchor: 'floor', clearance: { front: 0.7 }, materials: ['bronze', 'bone'], w: 0.7, d: 0.5, h: 1.75, variants: 1,
  build: function (F) {
    const B = F.col('bronze'), BD = F.col('bronzeDark'), BN = F.col('bone'), BK = F.col('boneDark');
    F.lathe(0, 0, 0, [[0, 0], [0.24, 0], [0.235, 0.03], [0.12, 0.06], [0.06, 0.1], [0, 0.1]], 0, BD, 'bronze', { nu: 18 });   /* the cast foot */
    F.lathe(0, 0.1, 0, [[0, 0], [0.055, 0], [0.06, 0.06], [0.035, 0.15], [0.03, 0.6], [0.035, 1.1], [0.05, 1.22], [0.045, 1.3], [0, 1.32]], 0, BN, 'bone', { nu: 12 });   /* the long bone */
    F.rod(-0.28, 1.36, 0, 0.28, 1.36, 0, 0.022, BK, 'bone');                                                /* the yoke */
    for (const sx of [-1, 1]) F.ell(sx * 0.29, 1.36, 0, 0.028, 0.028, 0.028, 0, B, 'bronze');
    /* the gorget: three bronze crescents, the leiwen band of teeth on the middle one, one tooth missing */
    for (const R of [0.13, 0.165, 0.2]) OLF.loop(F, 0, 1.4, 0.06, R, R * 0.85, 0.016, R === 0.165 ? BD : B, 'bronze', 'xy', 16, Math.PI * 1.12, Math.PI * 1.88);
    for (let k = 0; k < 11; k++) { if (k === 7) continue; const a = Math.PI * (1.17 + k * 0.066); F.ell(Math.cos(a) * 0.165, 1.4 + Math.sin(a) * 0.14, 0.078, 0.011, 0.011, 0.01, a, B, 'bronze'); }
    for (const sx of [-1, 1]) OLF.loop(F, sx * 0.17, 1.37, 0.03, 0.02, 0.02, 0.005, B, 'bronze', 'yz', 8);   /* its bronze hangers */
    for (const sx of [-1, 1]) for (let i = 0; i < 2; i++) {                                                /* oracle bones on bronze rings */
      const x = sx * (0.22 + i * 0.04);
      OLF.loop(F, x, 1.31, 0, 0.012, 0.03, 0.004, B, 'bronze', 'xy', 8);
      F.ell(x, 1.2 - i * 0.05, 0, 0.03, 0.07, 0.01, 0, i ? BK : BN, 'bone');
    }
  }
});

FURN({
  key: 'ol_bf13_shade_screen', name: 'Three-leaf shade screen of bone lattice in bronze frames', culture: 'outlaw', band: 'BF-13', tier: 'common',
  type: 'screen', role: 'screen', setting: 'both', rooms: ['ol_boss', 'hall', 'yard', 'court', 'bedroom'],
  anchor: 'floor', clearance: { front: 0.4 }, materials: ['bronze', 'bone'], w: 1.8, d: 0.5, h: 1.75, variants: 1,
  build: function (F) {
    const B = F.col('bronze'), BN = F.col('bone'), BK = F.col('boneDark');
    const leaf = (x0, z0, ang, first) => {                                                                            /* a leaf from its hinge, turned back by ang */
      const W = 0.58, c = Math.cos(ang), s = Math.sin(ang), at = (u) => [x0 + c * u, z0 - s * u];
      const [x1, z1] = at(W);
      for (const [x, z] of (first ? [[x0, z0], [x1, z1]] : [[x1, z1]])) { F.rod(x, 0.06, z, x, 1.68, z, 0.018, B, 'bronze'); F.ell(x, 1.7, z, 0.026, 0.026, 0.026, 0, B, 'bronze');
        F.lathe(x, 0, z, [[0, 0], [0.04, 0], [0.03, 0.06], [0, 0.07]], 0, F.col('bronzeDark'), 'bronze', { nu: 10 }); }
      for (const y of [0.12, 1.62]) F.rod(x0, y, z0, x1, y, z1, 0.014, B, 'bronze');
      for (let i = 0; i < 7; i++) {                                                                             /* the lattice, both ways */
        const u0 = i * W / 6;
        const a = at(u0), b = at(Math.min(W, u0 + W / 3)), e = at(Math.max(0, u0 - W / 3));
        if (i < 6) F.rod(a[0], 0.14, a[1], b[0], 0.14 + (Math.min(W, u0 + W / 3) - u0) * 4.5, b[1], 0.007, i % 2 ? BN : BK, 'bone');
        if (i > 0) F.rod(a[0], 0.14, a[1], e[0], 0.14 + (u0 - Math.max(0, u0 - W / 3)) * 4.5, e[1], 0.007, i % 2 ? BK : BN, 'bone');
      }
      for (let j = 1; j < 6; j++) F.rod(x0, 0.12 + j * 0.25, z0, x1, 0.12 + j * 0.25, z1, 0.008, BN, 'bone');
    };
    leaf(-0.29, 0.1, 0, true); leaf(0.29, 0.1, 0.35, false); leaf(-0.29, 0.1, Math.PI - 0.35, false);
  }
});

/* BF-14, the Ifrilen (kits/eastern-abyssal/PLAN-IFRILEN.md): the Ostler's bench, abyss-lac, the red lacquered scale */
FURN({
  key: 'ol_bf14_lacquer_bench', name: "The Ostler's crimson lacquer bench with red-scale plaques", culture: 'outlaw', band: 'BF-14', tier: 'court',
  type: 'bench', role: 'bench', setting: 'indoor', rooms: ['ol_boss', 'hall', 'living', 'stable', 'audience'],
  anchor: 'floor', clearance: { front: 0.7 }, materials: ['lacquer', 'timber', 'bronze', 'hide'], w: 1.6, d: 0.6, h: 0.86, variants: 1,
  build: function (F) {
    const L = F.col('lacquer'), LD = F.col('lacquerDark'), LB = F.col('lacquerBlack'), B = F.col('bronze');
    for (const sx of [-0.68, 0.68]) for (const sz of [-0.18, 0.18]) {                                         /* cabriole legs, black lac */
      const pts = []; for (let k = 0; k <= 6; k++) { const t = k / 6, b = Math.sin(Math.PI * t * 0.9) * 0.04; pts.push([sx + Math.sign(sx) * b, 0.4 - t * 0.38, sz + Math.sign(sz) * b]); }
      F.tube(pts, (t) => 0.03 - 0.012 * Math.sin(Math.PI * t), LB, 'lacquer', { seg: 8 });
      F.ell(sx, 0.018, sz, 0.03, 0.018, 0.03, 0, B, 'bronze');
    }
    F.box(0, 0.32, 0, 1.4, 0.05, 0.04, 0, LD, 'lacquer');                                                     /* the stretcher */
    F.box(0, 0.4, 0, 1.6, 0.06, 0.5, 0, L, 'lacquer');                                                      /* the seat */
    F.rod(-0.8, 0.43, 0.25, 0.8, 0.43, 0.25, 0.02, LB, 'lacquer');
    F.pillow(0, 0.48, 0.02, 1.3, 0.05, 0.4, 0, F.col('hideTan'), 'hide', { puff: 0.3, side: 0.3 });
    for (let i = 0; i < 6; i++) F.lathe(-0.62 + i * 0.248, 0.46, -0.22, [[0, 0], [0.02, 0], [0.016, 0.06], [0.022, 0.15], [0.014, 0.28], [0, 0.3]], 0, LB, 'lacquer', { nu: 10 });   /* the spindles */
    F.box(0, 0.76, -0.22, 1.5, 0.08, 0.05, 0, L, 'lacquer');                                                 /* the crest rail */
    for (let i = 0; i < 9; i++) F.ell(-0.6 + i * 0.15, 0.8, -0.192, 0.03, 0.035, 0.01, 0, i % 2 ? LD : L, 'lacquer');   /* the red scales */
    for (const sx of [-1, 1]) F.ell(sx * 0.75, 0.8, -0.22, 0.03, 0.03, 0.03, 0, B, 'bronze');
    F.rod(-0.4, 0.54, 0.12, 0.25, 0.53, 0.08, 0.01, F.col('timberDark'), 'wood');                          /* a riding goad laid on it */
    F.cone(0.25, 0.525, 0.08, 0.014, 0.05, 0, B, 'bronze');
    const coil = []; for (let i = 0; i <= 24; i++) { const t = i / 24 * F.TAU * 2, r = 0.06 + i * 0.002; coil.push([0.5 + Math.cos(t) * r, 0.53 + i * 0.0008, -0.02 + Math.sin(t) * r]); }
    F.tube(coil, 0.008, F.col('leather'), 'hide', { seg: 6 });                                               /* a coiled lead */
  }
});

/* BF-06, the Glass-Eaters (kits/yuni/PLAN-GLASS-EATERS.md; folded in from kits/yuni/furniture/, 2026-12-14):
   runaways from the Locus retort-works and Yuni's lamp-oil trade under Cracked Davo, who boil naphtha and kerosene from
   stolen crude and chew retort glass to swear in. What they own is what they stole or made at the retorts: caravan plank,
   bar iron, basalt, hide and felt, clay jars, smoked glass and the works' cracked retorts. Glass is waste, never a pane
   they could sell (only Davo's court pieces carry whole smoked panes); soot near every flame, sulfur on the works'
   pieces; no letters, no Yuni dress: their one sign is the cracked retort. */
const OLGE = {
  nail: function (F, x, y, z) { F.ell(x, y, z, 0.011, 0.011, 0.01, 0, F.col('ironBar'), 'metal'); },
  /* the cracked retort, their mark: a bulb, its neck bent down, a crack across, drawn in soot on a panel */
  mark: function (F, g, W, H, ground) {
    g.fillStyle = F.css(F.col(ground)); g.fillRect(0, 0, W, H);
    g.strokeStyle = F.css(F.col('soot')); g.lineWidth = Math.max(2, W / 40);
    g.beginPath(); g.arc(W * 0.4, H * 0.58, Math.min(W, H) * 0.24, 0, Math.PI * 2); g.stroke();
    g.beginPath(); g.moveTo(W * 0.55, H * 0.42); g.lineTo(W * 0.78, H * 0.22); g.lineTo(W * 0.86, H * 0.4); g.stroke();
    g.beginPath(); g.moveTo(W * 0.3, H * 0.4); g.lineTo(W * 0.38, H * 0.55); g.lineTo(W * 0.33, H * 0.66); g.lineTo(W * 0.44, H * 0.8); g.stroke();
  }
};

FURN({
  key: 'ge_poor_plank_pallet', name: 'Crate-plank pallet on basalt blocks', culture: 'outlaw', band: 'BF-06', tier: 'poor',
  type: 'bed', role: 'bed', setting: 'indoor', rooms: ['bedroom', 'cottage', 'dormitory', 'barracks', 'living'],
  anchor: 'wall', clearance: { front: 0.5 }, materials: ['stone', 'timber', 'hide', 'cloth', 'terracotta', 'metal'], w: 0.95, d: 2.0, h: 0.5, variants: 2,
  build: function (F) {
    for (const sx of [-0.36, 0.36]) for (const sz of [-0.86, 0, 0.86]) F.box(sx, 0, sz, 0.2, 0.14, 0.22, (sz + sx) * 0.05, F.col(sz ? 'basalt' : 'basaltLight'), 'stone');
    for (const sx of [-0.36, 0.36]) F.box(sx, 0.14, 0, 0.08, 0.04, 1.94, 0, F.col('plankDark'), 'plank');   /* the bearers */
    for (let i = 0; i < 6; i++) F.box(0, 0.18, -0.83 + i * 0.332, 0.92, 0.025, 0.32, 0, F.col(i % 2 ? 'plankRaw' : 'crateStencil'), 'plank');
    for (let i = 0; i < 6; i++) for (const sx of [-0.36, 0.36]) OLGE.nail(F, sx, 0.205, -0.83 + i * 0.332);
    F.pillow(0, 0.245, 0.08, 0.82, 0.08, 1.7, 0, F.col(F.variant ? 'hideDark' : 'hideTan'), 'hide', { side: 0.3, puff: 0.2 });
    F.bolster(0, 0.33, -0.82, 0.7, 0.08, 0, F.col('feltSoot'), 'cloth');
  }
});

FURN({
  key: 'ge_poor_iron_bunk', name: 'Two-tier bunk of crate plank and bar iron', culture: 'outlaw', band: 'BF-06', tier: 'poor',
  type: 'bed', role: 'bunk', setting: 'indoor', rooms: ['dormitory', 'barracks', 'bedroom'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['metal', 'timber', 'hide', 'rustSteel', 'cloth', 'terracotta'], w: 0.95, d: 2.3, h: 1.7, variants: 1,
  build: function (F) {
    const I = F.col('ironBar'), R = F.col('ironRust');
    for (const sx of [-0.44, 0.44]) for (const sz of [-1.12, 1.12]) F.box(sx, 0, sz, 0.05, 1.7, 0.05, 0, I, 'metal');
    for (const y of [0.3, 1.15]) {
      for (const sx of [-0.44, 0.44]) F.box(sx, y - 0.05, 0, 0.04, 0.05, 2.2, 0, I, 'metal');                 /* the angle-iron rails */
      for (const sz of [-1.12, 1.12]) F.box(0, y - 0.05, sz, 0.84, 0.05, 0.04, 0, I, 'metal');
      for (let i = 0; i < 7; i++) F.box(0, y, -0.94 + i * 0.313, 0.84, 0.025, 0.3, 0, F.col(i % 2 ? 'plankDark' : 'plankRaw'), 'plank');
      F.pillow(0, y + 0.065, 0.05, 0.8, 0.07, 1.95, 0, F.col('hideTan'), 'hide', { side: 0.3, puff: 0.2 });
      F.pillow(0, y + 0.11, 0.45, 0.78, 0.02, 1.0, 0, F.col('feltRaw'), 'cloth', { side: 0.5, puff: 0.2 });
    }
    for (const sx of [0.2, 0.36]) F.rod(sx, 0, 1.142, sx, 1.4, 1.142, 0.011, R, 'rust');                     /* the ladder */
    for (let i = 0; i < 5; i++) F.rod(0.2, 0.2 + i * 0.27, 1.142, 0.36, 0.2 + i * 0.27, 1.142, 0.009, R, 'rust');
    OLF.jar(F, -0.3, 0, -0.95, 0.09, 0.22, F.col('clayJar'), 'terracotta');
  }
});

FURN({
  key: 'ge_court_davo_bed', name: "Cracked Davo's iron bedstead with smoked-glass studs", culture: 'outlaw', band: 'BF-06', tier: 'court',
  type: 'bed', role: 'bed', setting: 'indoor', rooms: ['bedroom', 'cottage', 'living', 'ol_boss'],
  anchor: 'wall', clearance: { front: 0.7 }, materials: ['metal', 'glass', 'cloth', 'hide', 'rustSteel'], w: 1.5, d: 2.1, h: 1.3, variants: 1,
  build: function (F) {
    const I = F.col('ironBar'), R = F.col('ironRust');
    for (const sx of [-0.7, 0.7]) {
      F.box(sx, 0, -1.0, 0.06, 1.2, 0.06, 0, I, 'metal'); F.box(sx, 0, 1.0, 0.06, 0.7, 0.06, 0, I, 'metal');
      F.lathe(sx, 1.2, -1.0, [[0, 0], [0.035, 0], [0.045, 0.04], [0.025, 0.07], [0, 0.1]], 0, F.col('smokedGlass'), 'glass', { nu: 10 });   /* smoked-glass knobs */
      F.lathe(sx, 0.7, 1.0, [[0, 0], [0.035, 0], [0.045, 0.04], [0.025, 0.07], [0, 0.1]], 0, F.col('smokedGlass'), 'glass', { nu: 10 });
    }
    for (const sx of [-0.7, 0.7]) F.box(sx, 0.28, 0, 0.04, 0.06, 1.94, 0, I, 'metal');                     /* the side rails */
    for (const sz of [-1.0, 1.0]) F.box(0, 0.28, sz, 1.34, 0.06, 0.04, 0, I, 'metal');
    for (let i = 0; i < 5; i++) F.rod(-0.66, 0.31, -0.8 + i * 0.4, 0.66, 0.31, -0.8 + i * 0.4, 0.012, I, 'metal');   /* the slats */
    F.box(0, 0.6, -1.0, 1.34, 0.55, 0.03, 0, R, 'rust');                                                     /* the headboard */
    for (let i = 0; i < 9; i++) for (let j = 0; j < 2; j++) F.ball(-0.6 + i * 0.15, 0.78 + j * 0.24, -0.965, 0.03, F.col(i % 2 ? 'smokedGlass' : 'culletAmber'), 'glass');
    for (const sx of [-1, 1]) F.tube([[sx * 0.1, 1.15, -1.0], [sx * 0.25, 1.22, -1.0], [sx * 0.4, 1.17, -1.0], [sx * 0.5, 1.22, -1.0], [sx * 0.62, 1.18, -1.0]], 0.012, I, 'metal', { seg: 6 });   /* bar-iron scroll on the crest */
    F.box(0, 0.4, 1.0, 1.34, 0.25, 0.03, 0, I, 'metal');                                                     /* the footboard */
    F.pillow(0, 0.4, 0.02, 1.36, 0.14, 1.9, 0, F.col('feltRaw'), 'cloth', { side: 0.35, puff: 0.3 });
    F.pillow(0, 0.485, 0.3, 1.38, 0.03, 1.2, 0, F.col('rugRed'), 'cloth', { side: 0.5, puff: 0.05 });
    F.bolster(0, 0.56, -0.8, 1.1, 0.1, 0, F.col('hideDark'), 'hide');
  }
});

FURN({
  key: 'ge_poor_crate_table', name: 'Loot crate with a plank top', culture: 'outlaw', band: 'BF-06', tier: 'poor',
  type: 'table', role: 'table', setting: 'indoor', rooms: ['living', 'cottage', 'hall', 'dormitory', 'kitchen', 'store'],
  anchor: 'floor', clearance: { front: 0.5, back: 0.5, left: 0.4, right: 0.4 }, materials: ['timber', 'metal', 'terracotta', 'glass'], w: 1.1, d: 0.7, h: 0.92, variants: 2,
  build: function (F) {
    const P = F.col('crateStencil'), PD = F.col('plankDark');
    F.box(0, 0, 0, 0.76, 0.64, 0.56, 0, P, 'plank');                                                          /* the crate */
    for (const sz of [-1, 1]) for (const sx of [-1, 1]) F.box(sx * 0.37, 0, sz * 0.29, 0.04, 0.64, 0.02, 0, PD, 'plank');   /* its corner battens */
    for (const y of [0.1, 0.52]) F.box(0, y, 0.29, 0.66, 0.04, 0.02, 0, F.col('ironBar'), 'metal');
    F.decal(0, 0.18, 0.282, 0.3, 0.3, 0, 'ge_crate_mark', function (g, W, H) { OLGE.mark(F, g, W, H, 'crateStencil'); }, 'plank');
    F.box(0, 0.64, 0, 1.1, 0.05, 0.7, 0, F.col('plankSoot'), 'plank');
    OLF.jar(F, -0.3, 0.69, 0.1, 0.07, 0.17, F.col('clayJar'), 'terracotta');
    if (F.variant) F.lathe(0.28, 0.69, -0.1, [[0, 0], [0.04, 0], [0.08, 0.05], [0.07, 0.12], [0.02, 0.17], [0.015, 0.23], [0, 0.23]], 0, F.col('retortGreen'), 'glass', { nu: 12 });
  }
});

FURN({
  key: 'ge_poor_jar_stool', name: 'Upturned cracked jar stool', culture: 'outlaw', band: 'BF-06', tier: 'poor',
  type: 'seating', role: 'seating', setting: 'indoor', rooms: ['living', 'cottage', 'hall', 'dormitory', 'kitchen', 'workshop', 'study'],
  anchor: 'floor', clearance: { front: 0.4 }, materials: ['terracotta', 'hide'], w: 0.42, d: 0.42, h: 0.46, variants: 2,
  build: function (F) {
    F.lathe(0, 0, 0, [[0, 0], [0.12, 0], [0.13, 0.03], [0.11, 0.06], [0.19, 0.16], [0.2, 0.24], [0.15, 0.38], [0.13, 0.42], [0, 0.42]], 0, F.col(F.variant ? 'clayDark' : 'clayJar'), 'terracotta', { nu: 14 });
    F.cyl(0, 0.42, 0, 0.14, 0.03, 0, F.col('hideTan'), 'hide');
    F.tube([[0.17, 0.3, 0.1], [0.185, 0.24, 0.085], [0.18, 0.18, 0.1], [0.172, 0.12, 0.09]], 0.004, F.col('soot'), 'terracotta', { seg: 5 });   /* the crack */
  }
});

FURN({
  key: 'ge_common_retort_lamp', name: 'Cracked-retort naphtha lamp on an iron tripod', culture: 'outlaw', band: 'BF-06', tier: 'common',
  type: 'lamp', role: 'lamp', setting: 'both', rooms: ['living', 'cottage', 'bedroom', 'dormitory', 'hall', 'workshop', 'store', 'study'],
  anchor: 'floor', clearance: { front: 0.3 }, materials: ['metal', 'glass', 'emissive', 'food', 'rustSteel'], w: 0.45, d: 0.45, h: 1.42, variants: 1,
  build: function (F) {
    const I = F.col('ironBar');
    for (let k = 0; k < 3; k++) { const a = k * F.TAU / 3; F.tube([[Math.cos(a) * 0.2, 0.01, Math.sin(a) * 0.2], [Math.cos(a) * 0.16, 0.3, Math.sin(a) * 0.16], [Math.cos(a) * 0.08, 0.98, Math.sin(a) * 0.08]], 0.012, I, 'metal', { seg: 6 });
      F.ell(Math.cos(a) * 0.205, 0.012, Math.sin(a) * 0.205, 0.022, 0.012, 0.022, 0, I, 'metal'); }
    OLF.loop(F, 0, 0.4, 0, 0.152, 0.152, 0.008, I, 'metal', 'xz', 16);
    F.cyl(0, 0.98, 0, 0.1, 0.03, 0, F.col('ironRust'), 'rust');
    F.lathe(0, 1.01, 0, [[0, 0], [0.06, 0], [0.11, 0.06], [0.12, 0.14], [0.06, 0.22], [0.025, 0.28], [0.025, 0.3], [0, 0.3]], 0, F.col('retortGreen'), 'glass', { nu: 14 });
    F.lathe(0, 1.02, 0, [[0, 0], [0.09, 0], [0.1, 0.05], [0, 0.06]], 0, F.col('naphtha'), 'food', { nu: 14 });
    F.tube([[0.05, 1.15, 0.096], [0.07, 1.1, 0.09], [0.06, 1.05, 0.098]], 0.003, F.col('soot'), 'glass', { seg: 4 });   /* the crack */
    F.cone(0, 1.31, 0, 0.022, 0.07, 0, F.col('flame'), 'glow');
    F.lamp(0, 1.34, 0, 0.8, 7);
  }
});

FURN({
  key: 'ge_common_strap_chest', name: 'Caravan chest strapped in bar iron, a new hasp riveted on', culture: 'outlaw', band: 'BF-06', tier: 'common',
  type: 'storage', role: 'chest', setting: 'indoor', rooms: ['bedroom', 'cottage', 'living', 'store', 'dormitory', 'ol_vault'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['timber', 'metal', 'rustSteel', 'bronze'], w: 0.92, d: 0.6, h: 0.58, variants: 2,
  inside: { w: 0.84, d: 0.44, h: 0.4 }, cap_m3: 0.14, cap_kg: 120,
  build: function (F) {
    const P = F.col(F.variant ? 'plankDark' : 'plankRaw'), I = F.col('ironBar'), R = F.col('ironRust');
    F.box(0, 0, -0.04, 0.88, 0.45, 0.48, 0, P, 'plank');
    for (let i = 0; i < 3; i++) F.box(0, 0.005 + i * 0.148, 0.2125, 0.9, 0.144, 0.025, 0, P, 'plank');
    F.box(0, 0.45, -0.04, 0.92, 0.1, 0.52, 0, F.col('plankSoot'), 'plank');
    for (const sx of [-0.3, 0.3]) { F.box(sx, 0.0, 0.235, 0.06, 0.45, 0.02, 0, I, 'metal'); F.box(sx, 0.55, -0.04, 0.06, 0.02, 0.52, 0, I, 'metal');
      F.box(sx, 0.45, 0.23, 0.06, 0.1, 0.02, 0, I, 'metal'); for (let j = 0; j < 4; j++) OLF.stud(F, sx, 0.06 + j * 0.13, 0.248, R); }
    F.box(0.14, 0.3, 0.235, 0.1, 0.1, 0.02, 0, R, 'rust');                                                    /* the old lock, broken off */
    F.box(0, 0.38, 0.238, 0.05, 0.14, 0.02, 0, I, 'metal');                                                   /* the new hasp */
    OLF.studs(F, -0.015, 0.015, 0.5, 0.25, 2, I);
    OLF.padlock(F, 0, 0.32, 0.248, I, F.col('copper'));
  }
});

FURN({
  key: 'ge_common_jar_shelf', name: 'Plank shelves of jars and retort bulbs', culture: 'outlaw', band: 'BF-06', tier: 'common',
  type: 'shelf', role: 'shelf', setting: 'indoor', rooms: ['store', 'kitchen', 'cottage', 'workshop', 'living'],
  anchor: 'wall', clearance: { front: 0.6 }, materials: ['timber', 'stone', 'terracotta', 'glass'], w: 1.4, d: 0.4, h: 1.85, variants: 2,
  build: function (F) {
    for (const sx of [-0.66, 0.66]) F.box(sx, 0, -0.18, 0.06, 1.85, 0.04, 0, F.col('plankDark'), 'plank');   /* the wall battens */
    for (const y of [0.0, 0.55, 1.1]) {
      F.box(0, y + 0.42, -0.015, 1.4, 0.05, 0.35, 0, F.col('plankDark'), 'plank');
      for (const sx of [-0.56, 0.56]) F.box(sx, y + 0.27, -0.12, 0.14, 0.15, 0.16, 0, F.col('basalt'), 'stone');
      for (let i = 0; i < 4; i++) {
        const x = -0.5 + i * 0.33;
        if ((i + y * 10 + F.variant) % 3 === 0) F.lathe(x, y + 0.47, 0, [[0, 0], [0.04, 0], [0.09, 0.06], [0.085, 0.13], [0.03, 0.19], [0.02, 0.25], [0, 0.25]], 0, F.col(i % 2 ? 'retortGreen' : 'culletBlue'), 'glass', { nu: 12 });
        else OLF.jar(F, x, y + 0.47, 0, 0.1, 0.24, F.col(i % 2 ? 'clayJar' : 'clayGlaze'), 'terracotta');
      }
    }
  }
});

FURN({
  key: 'ge_poor_cullet_bin', name: 'Plank bin of sorted cullet', culture: 'outlaw', band: 'BF-06', tier: 'poor',
  type: 'supply', role: 'supply', setting: 'both', rooms: ['store', 'workshop', 'yard'],
  anchor: 'wall', clearance: { front: 0.5 }, materials: ['timber', 'glass'], w: 1.2, d: 0.6, h: 0.7, variants: 1,
  build: function (F) {
    F.box(0, 0, -0.27, 1.2, 0.7, 0.06, 0, F.col('plankRaw'), 'plank');
    for (let i = 0; i < 3; i++) F.box(0, 0.002 + i * 0.168, 0.27, 1.12, 0.162, 0.06, 0, F.col(i % 2 ? 'plankDark' : 'plankRaw'), 'plank');
    for (const sx of [-0.57, 0, 0.57]) F.box(sx, 0, 0, 0.06, 0.56, 0.48, 0, F.col('plankDark'), 'plank');
    const C = ['retortGreen', 'culletAmber', 'culletBlue', 'smokedGlass'];
    for (let b = 0; b < 2; b++) {
      F.box(-0.285 + b * 0.57, 0, 0, 0.5, 0.34, 0.48, 0, F.col('soot'), 'plank');                          /* the bin's fill under the glass */
      for (let i = 0; i < 9; i++) F.box(-0.285 + b * 0.57 + (i % 3 - 1) * 0.13, 0.35 + (i > 5 ? 0.04 : i > 2 ? 0.02 : 0), (Math.floor(i / 3) - 1) * 0.12, 0.09, 0.05, 0.07, i * 0.7 + b, F.col(C[(b * 2 + i) % 4]), 'glass');
    }
  }
});

FURN({
  key: 'ge_common_pan_hearth', name: 'Iron fire-pan hearth on basalt, a pot on the crane', culture: 'outlaw', band: 'BF-06', tier: 'common',
  type: 'stove', role: 'hearth', setting: 'indoor', rooms: ['cottage', 'living', 'kitchen', 'hall', 'dormitory'],
  anchor: 'wall', clearance: { front: 0.9 }, materials: ['stone', 'metal', 'emissive', 'terracotta', 'rustSteel'], w: 1.0, d: 0.8, h: 1.4, variants: 1,
  build: function (F) {
    for (let i = 0; i < 2; i++) for (let j = 0; j < 3; j++) F.box(-0.335 + j * 0.335, i * 0.15, 0, 0.33, 0.15, 0.8, (i + j) % 2 ? 0.0 : 0.0, F.col((i + j) % 2 ? 'basalt' : 'basaltLight'), 'stone');
    F.lathe(0, 0.3, 0.05, [[0, 0], [0.2, 0], [0.32, 0.06], [0.33, 0.08], [0.29, 0.075], [0, 0.03]], 0, F.col('ironBar'), 'metal', { nu: 18 });
    F.lathe(0, 0.33, 0.05, [[0, 0], [0.26, 0], [0.12, 0.05], [0, 0.06]], 0, F.col('coal'), 'stone', { nu: 14 });
    for (let i = 0; i < 4; i++) F.ell(Math.cos(i * 1.6) * 0.12, 0.37, 0.05 + Math.sin(i * 1.6) * 0.12, 0.04, 0.02, 0.04, 0, F.col('ember'), 'glow');
    F.lamp(0, 0.5, 0.05, 0.7, 5);
    F.rod(-0.4, 0.3, -0.3, -0.4, 1.35, -0.3, 0.015, F.col('ironBar'), 'metal');                            /* the crane */
    F.rod(-0.4, 1.3, -0.3, 0.05, 1.3, 0.05, 0.012, F.col('ironBar'), 'metal');
    F.rod(-0.4, 0.95, -0.3, -0.1, 1.3, -0.09, 0.01, F.col('ironBar'), 'metal');
    F.rod(0.05, 1.3, 0.05, 0.05, 0.8, 0.05, 0.006, F.col('ironRust'), 'rust');
    F.lathe(0.05, 0.62, 0.05, [[0, 0], [0.08, 0], [0.13, 0.08], [0.11, 0.15], [0.12, 0.17], [0.1, 0.17], [0, 0.14]], 0, F.col('clayGlaze'), 'terracotta', { nu: 14 });   /* the pot, its bail */
    OLF.loop(F, 0.05, 0.78, 0.05, 0.12, 0.04, 0.005, F.col('ironRust'), 'rust', 'xy', 10, 0, Math.PI);
    F.box(0, 0.3, -0.39, 0.9, 1.1, 0.02, 0, F.col('soot'), 'stone');                                          /* the soot up the wall */
  }
});

FURN({
  key: 'ge_common_bench_still', name: 'Bench alembic over a naphtha lamp', culture: 'outlaw', band: 'BF-06', tier: 'common',
  type: 'workstation', role: 'workstation', setting: 'indoor', rooms: ['workshop', 'store', 'study', 'cottage'],
  anchor: 'wall', clearance: { front: 0.8 }, materials: ['timber', 'glass', 'metal', 'terracotta', 'emissive', 'stone'], w: 1.5, d: 0.6, h: 1.22, variants: 1,
  build: function (F) {
    for (const sx of [-0.68, 0.68]) for (const sz of [-0.25, 0.24]) F.box(sx, 0, sz, 0.08, 0.8, 0.08, 0, F.col('plankDark'), 'plank');
    for (const sx of [-0.68, 0.68]) F.box(sx, 0.15, 0, 0.05, 0.05, 0.42, 0, F.col('plankDark'), 'plank');   /* stretchers */
    F.box(0, 0.15, -0.25, 1.28, 0.05, 0.05, 0, F.col('plankDark'), 'plank');
    F.box(0, 0.8, 0, 1.5, 0.06, 0.6, 0, F.col('plankSoot'), 'plank');
    F.lathe(-0.35, 0.86, 0, [[0, 0], [0.08, 0], [0.08, 0.06], [0.03, 0.08], [0, 0.08]], 0, F.col('ironBar'), 'metal', { nu: 12 });
    F.cone(-0.35, 0.94, 0, 0.02, 0.05, 0, F.col('flame'), 'glow');
    F.lamp(-0.35, 0.98, 0, 0.5, 4);
    for (let k = 0; k < 3; k++) { const a = k * F.TAU / 3; F.rod(-0.35 + Math.cos(a) * 0.12, 0.86, Math.sin(a) * 0.12, -0.35 + Math.cos(a) * 0.09, 1.02, Math.sin(a) * 0.09, 0.008, F.col('ironBar'), 'metal'); }
    F.lathe(-0.35, 1.02, 0, [[0, 0], [0.06, 0], [0.1, 0.05], [0.1, 0.12], [0.04, 0.18], [0.025, 0.2], [0, 0.2]], 0, F.col('retortPale'), 'glass', { nu: 12 });   /* the alembic */
    F.tube([[-0.35, 1.2, 0], [-0.2, 1.17, 0], [0.05, 1.08, 0], [0.28, 1.0, 0]], 0.012, F.col('retortPale'), 'glass', { seg: 6 });
    OLF.jar(F, 0.28, 0.86, 0, 0.09, 0.16, F.col('clayJar'), 'terracotta');                                  /* the receiver */
    F.lathe(0.55, 0.86, 0.05, [[0, 0], [0.08, 0], [0.085, 0.1], [0.075, 0.12], [0, 0.12]], 0, F.col('clayDark'), 'terracotta', { nu: 12 });   /* the sulfur crock */
    F.lathe(0.55, 0.98, 0.05, [[0, 0], [0.07, 0], [0, 0.025]], 0, F.col('sulfur'), 'stone', { nu: 12 });
  }
});

FURN({
  key: 'ge_common_loot_rack', name: 'Bar-iron loot rack', culture: 'outlaw', band: 'BF-06', tier: 'common',
  type: 'rack', role: 'rack', setting: 'indoor', rooms: ['store', 'living', 'hall', 'bedroom'],
  anchor: 'wall', clearance: { front: 0.5 }, materials: ['timber', 'metal', 'cloth', 'hide', 'terracotta', 'rope'], w: 1.4, d: 0.3, h: 1.7, variants: 2,
  build: function (F) {
    for (const sx of [-0.6, 0.6]) F.box(sx, 0.3, -0.13, 0.08, 1.3, 0.04, 0, F.col('plankDark'), 'plank');    /* the wall battens */
    F.box(0, 1.3, -0.085, 1.4, 0.12, 0.05, 0, F.col('plankDark'), 'plank');
    for (let i = 0; i < 5; i++) {
      const x = -0.56 + i * 0.28;
      F.rod(x, 1.36, -0.06, x, 1.36, 0.1, 0.01, F.col('ironBar'), 'metal');
      F.rod(x, 1.36, 0.1, x, 1.41, 0.12, 0.009, F.col('ironBar'), 'metal');
      if ((i + F.variant) % 2) F.box(x, 0.6, 0.06, 0.24, 0.74, 0.02, 0, F.col(i % 3 ? 'rugOchre' : 'hideTan'), i % 3 ? 'cloth' : 'hide');
      else { F.rod(x, 1.36, 0.07, x, 1.3, 0.07, 0.004, F.col('rope'), 'rope'); OLF.jar(F, x, 1.0, 0.07, 0.07, 0.3, F.col('clayGlaze'), 'terracotta'); }
    }
  }
});

FURN({
  key: 'ge_common_soot_rug', name: 'Felt rug, its border sooted, the cracked retort at its heart', culture: 'outlaw', band: 'BF-06', tier: 'common',
  type: 'rug', role: 'rug', setting: 'indoor', rooms: ['living', 'cottage', 'bedroom', 'hall'],
  anchor: 'floor', clearance: {}, materials: ['cloth'], w: 2.0, d: 1.4, h: 0.03, variants: 2,
  build: function (F) {
    F.pillow(0, 0.004, 0, 2.0, 0.008, 1.4, 0, F.col('soot'), 'cloth', { puff: 0.15, side: 0.5, round: 8, pinch: 0.01 });
    F.pillow(0, 0.006, 0, 1.8, 0.012, 1.2, 0, F.col(F.variant ? 'rugRed' : 'feltRaw'), 'cloth', { puff: 0.15, side: 0.5, round: 8, pinch: 0.01 });
    OLF.loop(F, -0.05, 0.016, 0.02, 0.16, 0.16, 0.006, F.col('soot'), 'cloth', 'xz', 20);                   /* the mark, stitched in soot-black */
    F.tube([[0.08, 0.016, -0.1], [0.25, 0.016, -0.3], [0.32, 0.016, -0.15]], 0.006, F.col('soot'), 'cloth', { seg: 5 });
    F.tube([[-0.16, 0.017, -0.1], [-0.08, 0.017, 0.0], [-0.13, 0.017, 0.07], [-0.02, 0.017, 0.15]], 0.005, F.col('soot'), 'cloth', { seg: 5 });
  }
});

FURN({
  key: 'ge_court_retort_chair', name: "Cracked Davo's retort-studded chair", culture: 'outlaw', band: 'BF-06', tier: 'court',
  type: 'seating', role: 'throne', setting: 'indoor', rooms: ['hall', 'living', 'study', 'ol_boss'],
  anchor: 'wall', clearance: { front: 0.8 }, materials: ['metal', 'timber', 'glass', 'hide'], w: 0.9, d: 0.8, h: 1.92, variants: 1,
  build: function (F) {
    const I = F.col('ironBar');
    for (const sx of [-0.4, 0.4]) { F.box(sx, 0, 0.32, 0.06, 0.48, 0.06, 0, I, 'metal'); F.box(sx, 0, -0.34, 0.06, 1.82, 0.06, 0, I, 'metal');
      F.lathe(sx, 1.82, -0.34, [[0, 0], [0.035, 0], [0.045, 0.04], [0.025, 0.07], [0, 0.1]], 0, F.col('smokedGlass'), 'glass', { nu: 10 });
      F.box(sx, 0.12, 0, 0.04, 0.04, 0.62, 0, I, 'metal'); F.box(sx, 0.72, 0, 0.05, 0.04, 0.72, 0, I, 'metal'); F.box(sx, 0.48, 0.32, 0.06, 0.24, 0.06, 0, I, 'metal'); }   /* stretchers, arms on the front posts */
    F.box(0, 0.45, -0.01, 0.74, 0.06, 0.62, 0, F.col('plankDark'), 'plank');
    F.pillow(0, 0.53, 0.0, 0.7, 0.08, 0.58, 0, F.col('hideDark'), 'hide', { side: 0.3, puff: 0.2 });
    F.box(0, 0.55, -0.34, 0.74, 1.15, 0.04, 0, F.col('plankSoot'), 'plank');
    for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
      F.ball(-0.24 + i * 0.24, 0.8 + j * 0.3, -0.29, 0.055, F.col(j === 1 ? 'retortGreen' : 'culletAmber'), 'glass');
      OLF.loop(F, -0.24 + i * 0.24, 0.8 + j * 0.3, -0.305, 0.06, 0.06, 0.007, I, 'metal', 'xy', 12);
    }
    F.box(0, 1.7, -0.33, 0.5, 0.16, 0.02, 0, F.col('smokedGlass'), 'glass');                                  /* the smoked pane in its frame */
    for (const y of [1.69, 1.86]) F.box(0, y, -0.33, 0.56, 0.02, 0.03, 0, I, 'metal');
    for (const sx of [-0.27, 0.27]) F.box(sx, 1.71, -0.33, 0.02, 0.15, 0.03, 0, I, 'metal');
  }
});

FURN({
  key: 'ge_poor_sulfur_crock', name: 'Lidded sulfur crock with its scoop', culture: 'outlaw', band: 'BF-06', tier: 'poor',
  type: 'vessel', role: 'vessel', setting: 'both', rooms: ['store', 'workshop', 'kitchen'],
  anchor: 'wall', clearance: { front: 0.3 }, materials: ['terracotta', 'stone', 'timber'], w: 0.5, d: 0.5, h: 0.66, variants: 1,
  build: function (F) {
    F.lathe(0, 0, 0, [[0, 0], [0.16, 0], [0.23, 0.2], [0.22, 0.42], [0.15, 0.52], [0.16, 0.54], [0, 0.54]], 0, F.col('clayDark'), 'terracotta', { nu: 14 });
    F.lathe(0, 0.54, 0, [[0, 0], [0.17, 0], [0.17, 0.025], [0.05, 0.04], [0.04, 0.07], [0, 0.075]], 0, F.col('plankRaw'), 'plank', { nu: 14 });
    F.lathe(0.12, 0.47, 0.1, [[0, 0], [0.05, 0], [0.03, 0.04], [0, 0.05]], 0, F.col('sulfur'), 'stone', { nu: 8 });   /* the yellow at the lip */
    F.rod(-0.1, 0.58, 0.0, 0.05, 0.64, 0.05, 0.012, F.col('plankDark'), 'plank');
    F.box(0, 0.0, -0.235, 0.24, 0.1, 0.03, 0, F.col('plankDark'), 'plank');                                   /* the chock it stands against the wall on */
  }
});
