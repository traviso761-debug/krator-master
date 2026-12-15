/* ======================================================================
   STAGED, NOT YET IN THE CATALOG (2026-12-15). A new file in kits/catalog reaches about 700 pages (every page that bundles
   all cultures), so this waits for the next all-builds rebuild (TODO.md, "Ride along"): then move it to
   kits/catalog/krator-master-furniture-ancient-ruins.js, list it in core/catalog/files.json, bring it under
   kits/catalog/verify.py --assert, give the 'delvers' culture its interiors chain, and drop RUIN_FURN_FILE from
   kits/ancients/build.py. Until then two pages bundle it: kits/ancients targets `guarded` and `xpsites`
   (build.py RUIN_FURN_TARGETS), where core/delve's dressing records (core/delve/22-core-delve-dress.js) place it.

   The guarded ruins' furniture (40 pieces), two cultures:
     'ancient' (anr_*): what the Ancients left in the battery, the vent station, the depot, the dish, the optics works, the
       weather works and the timing station, and the dressing of their keepers and traps: consoles, racks, cradles and docks,
       pumps and manifolds, tanks and benches, prisms, placards. Joins the catalog's Ancient set (ancients_*), which the
       dressing reuses for lockers, desks, shelves, server racks and the rest.
     'delvers' (dv_*): what people who go into ruins leave behind: the dead and their packs, the prodder's marker stakes,
       a raided cart, the Historians' cordon (seal posts, rope, lectern, brazier, watch shelter).
   Laws:
     - Ancient pieces are white alloy, grey paint, black glass and cyan or amber light; ruin shows as dust, a cracked pane,
       a door hanging, a lamp dead. English is allowed only on Ancient plates (kits/catalog/CLAUDE.md); the placards here are
       pictograms and dials.
     - A piece that holds a find holds it as drawn units, sized by the cargo rule (CLAUDE.md, "Goods have real storage"):
       a rocket rack holds eight rockets, a capacitor bank one cell, a clock rack one tube, a grow tank three boules.
     - Remains are bones and cloth, never gore.
   Each piece stays inside its w, d, h (origin: footprint centre at the floor, +z front, a wall piece's back at z = -d/2).
   ====================================================================== */
/* PALETTE */
FURN_CULTURE('ancient', { palette: {
  hazardYellow: 0xd8a228, hazardBlack: 0x24221f, signRed: 0xb3392a, signWhite: 0xeeeae0,
  concreteDust: 0xb7b1a4, cableBlack: 0x1d1e20, oilStain: 0x2b2824, opalBlue: 0x8fe2ea, opalFire: 0xf0a8d8,
  shellBrass: 0xb88a3c, shellGrey: 0x6c6f68, panelGrey: 0xa4a69f, insulator: 0x9a6a48, caesiumGlass: 0x9fc8d8, rubberBlack: 0x262626
} });
FURN_CULTURE('delvers', { name: 'Delvers', pack: null,
  influences: 'looters, relic hunters, guides and the Historians who cordon what they cannot keep',
  materials: 'bone, rag, hide, rope, iron, ash-grey timber, bronze seals, canvas',
  palette: {
    bone: 0xd6cbad, boneDark: 0xa89a78, rag: 0x8a7a62, ragRed: 0x8a3a2c, ragBlue: 0x3e5a6e, hide: 0x8e6a48, hideDark: 0x5e4630,
    rope: 0xa48a5c, iron: 0x3c3a37, ironRust: 0x7a4a30, timberGrey: 0x8c8274, timberDark: 0x5e5246, char: 0x1f1c1a, ash: 0x8d8a84,
    canvas: 0xbfb294, bronzeSeal: 0xa8783a, sealWax: 0x9a2a22, ember: 0xe0642a, flame: 0xffb040, ink: 0x2a2622, paper: 0xe2d8bc
  } });
/* END PALETTE */

/* the pictograms the Ancients put on their walls, and the Historians' seal: painted once per key, 128 px a metre */
function anrPicto(kind) {
  return function (c, W, H) {
    c.fillStyle = kind === 'seal' ? '#e2d8bc' : '#eeeae0'; c.fillRect(0, 0, W, H);
    const m = Math.min(W, H), cx = W / 2, cy = H / 2;
    if (kind === 'seal') {   /* the Historians' seal: a ring, an open eye, a stylus under it */
      c.strokeStyle = '#7a2a22'; c.lineWidth = m * 0.06; c.beginPath(); c.arc(cx, cy, m * 0.4, 0, Math.PI * 2); c.stroke();
      c.beginPath(); c.ellipse(cx, cy - m * 0.05, m * 0.22, m * 0.11, 0, 0, Math.PI * 2); c.stroke();
      c.fillStyle = '#7a2a22'; c.beginPath(); c.arc(cx, cy - m * 0.05, m * 0.06, 0, Math.PI * 2); c.fill();
      c.fillRect(cx - m * 0.18, cy + m * 0.16, m * 0.36, m * 0.04); return;
    }
    c.fillStyle = '#d8a228'; c.beginPath(); c.moveTo(cx, cy - m * 0.42); c.lineTo(cx + m * 0.44, cy + m * 0.36); c.lineTo(cx - m * 0.44, cy + m * 0.36); c.closePath(); c.fill();
    c.strokeStyle = '#24221f'; c.lineWidth = m * 0.05; c.stroke(); c.fillStyle = '#24221f';
    if (kind === 'bolt') { c.beginPath(); c.moveTo(cx + m * 0.05, cy - m * 0.24); c.lineTo(cx - m * 0.12, cy + m * 0.06); c.lineTo(cx + m * 0.02, cy + m * 0.06); c.lineTo(cx - m * 0.06, cy + m * 0.28); c.lineTo(cx + m * 0.14, cy - m * 0.02); c.lineTo(cx, cy - m * 0.02); c.closePath(); c.fill(); }
    else if (kind === 'fall') { c.fillRect(cx - m * 0.2, cy + m * 0.18, m * 0.4, m * 0.04); c.beginPath(); c.arc(cx + m * 0.02, cy - m * 0.12, m * 0.06, 0, Math.PI * 2); c.fill(); c.fillRect(cx - m * 0.02, cy - m * 0.06, m * 0.05, m * 0.18); }
    else if (kind === 'beam') { c.fillRect(cx - m * 0.3, cy + m * 0.02, m * 0.6, m * 0.04); c.beginPath(); c.arc(cx - m * 0.3, cy + m * 0.04, m * 0.06, 0, Math.PI * 2); c.fill(); }
    else if (kind === 'air') { for (let i = 0; i < 3; i++) { c.beginPath(); c.arc(cx, cy + m * 0.2, m * (0.08 + i * 0.08), Math.PI * 1.15, Math.PI * 1.85); c.stroke(); } }
    else { c.fillRect(cx - m * 0.035, cy - m * 0.2, m * 0.07, m * 0.3); c.beginPath(); c.arc(cx, cy + m * 0.2, m * 0.045, 0, Math.PI * 2); c.fill(); }   /* '!' */
  };
}
/* a dial face for gauges and the clock racks */
function anrDial(c, W, H) {
  c.fillStyle = '#e8e6de'; c.fillRect(0, 0, W, H); const m = Math.min(W, H), cx = W / 2, cy = H / 2;
  c.strokeStyle = '#24221f'; c.lineWidth = m * 0.04;
  for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; c.beginPath(); c.moveTo(cx + Math.cos(a) * m * 0.34, cy + Math.sin(a) * m * 0.34); c.lineTo(cx + Math.cos(a) * m * 0.44, cy + Math.sin(a) * m * 0.44); c.stroke(); }
  c.strokeStyle = '#b3392a'; c.beginPath(); c.moveTo(cx, cy); c.lineTo(cx + m * 0.3, cy - m * 0.16); c.stroke();
}

/* ---------------------------------------------------------------- 'ancient': rooms */

/* 1. the operators' console bank: a sloped desk of black glass under a shelf of screens */
FURN({
  key: 'anr_console_bank', name: 'Operators\' console bank', culture: 'ancient', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['study', 'workshop', 'office'], anchor: 'wall', clearance: { front: 1.0 }, materials: ['metal', 'glass', 'emissive'],
  w: 2.4, d: 0.9, h: 1.7, variants: 3, variantNames: ['dead', 'one screen lit', 'smashed'],
  build: function (F) {
    const W = F.col('alloy'), P = F.col('panelGrey'), G = F.col('glassBlack'), v = F.variant;
    F.box(0, 0, -0.1, 2.4, 0.72, 0.7, 0, W, 'metal');
    F.beam(-1.2, 0.86, -0.28, 1.2, 0.86, -0.28, 0.06, 0.06, P, 'metal');   /* the sill the slope hinges on */
    for (const sx of [-0.6, 0.6]) F.beam(sx, 0.72, 0.25, sx, 0.98, -0.3, 1.12, 0.06, G, 'glass');   /* the sloped desk, two panes */
    F.box(0, 0.98, -0.38, 2.4, 0.66, 0.12, 0, P, 'metal');   /* the screen shelf */
    for (let i = 0; i < 4; i++) {
      const x = -0.9 + i * 0.6, lit = v === 1 && i === 2, broke = v === 2 && i % 2 === 0;
      F.box(x, 1.04, -0.315, 0.5, 0.52, 0.01, 0, lit ? F.col('electric') : G, lit ? 'glow' : 'glass');
      if (broke) F.beam(x - 0.2, 1.08, -0.3, x + 0.18, 1.5, -0.3, 0.012, 0.01, F.col('glassSky'), 'glass');   /* the crack */
    }
    for (let i = 0; i < 10; i++) F.cyl(-1.05 + i * 0.23, 0.72, 0.28, 0.025, 0.02, 0, i % 3 ? F.col('unlit') : F.col(v === 1 ? 'amber' : 'unlit'), i % 3 || v !== 1 ? 'plastic' : 'glow');
    F.tube([[-1.1, 0.05, -0.43], [-1.15, 0.4, -0.43], [-1.12, 0.9, -0.44]], 0.03, F.col('cableBlack'), 'rubber');
  }
});

/* 2. an operator's seat on a turned pedestal (upright, or toppled on its side where the room was left in a hurry) */
FURN({
  key: 'anr_operator_seat', name: 'Operator\'s pedestal seat', culture: 'ancient', tier: 'common', type: 'chair', setting: 'indoor',
  rooms: ['study', 'workshop', 'office'], anchor: 'floor', clearance: { front: 0.4 }, materials: ['metal', 'plastic'],
  w: 0.62, d: 0.62, h: 1.0, variants: 2, variantNames: ['upright', 'toppled'], variantDims: [{ w: 0.62, d: 0.62, h: 1.0 }, { w: 1.0, d: 0.62, h: 0.62 }],
  build: function (F) {
    const W = F.col('alloy'), S = F.col('panelGrey');
    if (F.variant === 1) {   /* on its side: the pedestal along x, the seat's disc standing */
      F.rod(-0.48, 0.3, 0, 0.05, 0.3, 0, 0.05, W, 'metal');
      F.cyl(-0.46, 0.0, 0, 0.3, 0.04, 0, F.col('steel'), 'metal');
      F.beam(0.12, 0.02, -0.26, 0.12, 0.58, -0.26, 0.5, 0.08, S, 'plastic');   /* the seat stood on its edge */
      F.beam(0.2, 0.02, 0.0, 0.48, 0.02, 0.0, 0.5, 0.06, S, 'plastic');        /* the back flat on the floor */
      return;
    }
    F.lathe(0, 0, 0, [[0.28, 0], [0.28, 0.03], [0.06, 0.05], [0.045, 0.2], [0.04, 0.44], [0.07, 0.46]], 0, F.col('steel'), 'metal');
    F.lathe(0, 0.46, 0, [[0.05, 0], [0.27, 0.02], [0.29, 0.07], [0.27, 0.1], [0, 0.1]], 0, S, 'plastic');
    F.beam(0, 0.56, -0.24, 0, 0.98, -0.28, 0.46, 0.06, S, 'plastic');
  }
});

/* 3. the plotting table: a light table of black glass ruled with the Rift's grid, a plate held in its frame */
FURN({
  key: 'anr_plot_table', name: 'Plotting table', culture: 'ancient', tier: 'common', type: 'table', setting: 'indoor',
  rooms: ['study', 'office'], anchor: 'floor', clearance: { front: 0.8, back: 0.8, left: 0.6, right: 0.6 }, materials: ['metal', 'glass'],
  w: 2.2, d: 1.4, h: 0.95, variants: 2, variantNames: ['with its plate', 'plate gone'], holds: { n: 1, item: 'ancient_rift_plot_plate' },
  build: function (F) {
    const W = F.col('alloy'), G = F.col('glassBlack');
    for (const sx of [-0.95, 0.95]) for (const sz of [-0.55, 0.55]) F.cyl(sx, 0, sz, 0.05, 0.86, 0, F.col('steel'), 'metal');
    F.box(0, 0.78, 0, 2.2, 0.12, 1.4, 0, W, 'metal');
    F.box(0, 0.9, 0, 2.0, 0.01, 1.2, 0, G, 'glass');
    for (let i = 0; i <= 8; i++) F.box(-0.9 + i * 0.225, 0.91, 0, 0.008, 0.003, 1.1, 0, F.col('glassSky'), 'glow');   /* the grid, ruled in light */
    for (let i = 0; i <= 5; i++) F.box(0, 0.91, -0.5 + i * 0.2, 1.8, 0.003, 0.008, 0, F.col('glassSky'), 'glow');
    for (let i = 0; i < 6; i++) F.beam(-0.7 + i * 0.25, 0.915, 0.3 - 0.3 * Math.sin(i * 0.8), -0.45 + i * 0.25, 0.915, 0.3 - 0.3 * Math.sin((i + 1) * 0.8), 0.012, 0.012, F.col('electric'), 'glow');   /* the plotted track */
    if (F.variant === 0) F.box(0.55, 0.92, 0.1, 0.6, 0.03, 0.45, 0.2, F.col('pewter'), 'metal');   /* the plate */
  }
});
/* 4. the magazine's shell rack: a cradle of AA rounds nose-out in three rows, some gone */
FURN({
  key: 'anr_shell_rack', name: 'Rack of anti-air rounds', culture: 'ancient', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['store', 'armoury'], anchor: 'wall', clearance: { front: 0.9 }, materials: ['metal'],
  w: 2.0, d: 0.8, h: 1.6, variants: 2, variantNames: ['full', 'half taken'],
  build: function (F) {
    const P = F.col('panelGrey'), B = F.col('shellBrass');
    for (const sx of [-0.96, 0.96]) F.box(sx, 0, 0, 0.08, 1.6, 0.8, 0, P, 'metal');
    for (let r = 0; r < 3; r++) {
      const y = 0.18 + r * 0.5;
      F.box(0, y - 0.06, 0, 1.84, 0.04, 0.76, 0, P, 'metal');
      for (let i = 0; i < 6; i++) {
        if (F.variant === 1 && (i + r) % 2 === 0) continue;
        const x = -0.75 + i * 0.3;
        F.rod(x, y + 0.12, -0.36, x, y + 0.12, 0.2, 0.11, B, 'brass');            /* the case */
        F.beam(x, y + 0.12, 0.2, x, y + 0.12, 0.38, 0.12, 0.12, F.col('shellGrey'), 'metal');   /* the projectile */
        F.cyl(x, y + 0.1, 0.38, 0.03, 0.04, 0, F.col('hazardYellow'), 'paint');
      }
    }
  }
});

/* 5. the ammunition hoist: a chain track up the wall with its trays, the motor box at its foot */
FURN({
  key: 'anr_ammo_hoist', name: 'Ammunition hoist', culture: 'ancient', tier: 'common', type: 'tool', setting: 'indoor',
  rooms: ['store', 'armoury', 'workshop'], anchor: 'wall', clearance: { front: 1.0 }, materials: ['metal'],
  w: 1.1, d: 0.7, h: 3.0,
  build: function (F) {
    const P = F.col('panelGrey'), S = F.col('steel');
    for (const sx of [-0.4, 0.4]) F.box(sx, 0, -0.25, 0.1, 3.0, 0.2, 0, P, 'metal');
    F.box(0, 0, -0.05, 1.1, 0.6, 0.6, 0, P, 'metal');
    F.cyl(0.35, 0.6, -0.05, 0.14, 0.24, 0, S, 'metal');
    for (let i = 0; i < 6; i++) { const y = 0.75 + i * 0.38; F.box(0, y, -0.12, 0.7, 0.04, 0.34, 0, S, 'metal'); F.beam(-0.33, y, -0.29, -0.33, y + 0.2, -0.12, 0.03, 0.03, S, 'metal'); }
    F.decal(0, 0.15, 0.252, 0.36, 0.36, 0, 'anr-picto-warn', anrPicto('warn'), 'paint');
  }
});

/* 6. a wasp's cradle on the hangar wall: two clamp arms, a charge plate and its cable; the drone stood in it */
FURN({
  key: 'anr_wasp_cradle', name: 'Drone charging cradle', culture: 'ancient', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['workshop', 'store'], anchor: 'wall', clearance: { front: 1.2 }, materials: ['metal', 'emissive', 'rubber'],
  w: 1.4, d: 0.9, h: 2.2, variants: 2, variantNames: ['charging', 'dead'],
  build: function (F) {
    const W = F.col('alloy'), S = F.col('steel'), lit = F.variant === 0;
    F.box(0, 0.4, -0.4, 1.2, 1.6, 0.1, 0, F.col('panelGrey'), 'metal');
    F.box(0, 1.05, -0.34, 0.5, 0.5, 0.02, 0, lit ? F.col('electric') : F.col('unlit'), lit ? 'glow' : 'plastic');
    for (const sx of [-1, 1]) {
      F.beam(sx * 0.5, 1.5, -0.35, sx * 0.55, 1.5, 0.3, 0.1, 0.1, W, 'metal');
      F.beam(sx * 0.55, 1.5, 0.3, sx * 0.32, 1.25, 0.42, 0.08, 0.08, S, 'metal');
      F.beam(sx * 0.5, 0.75, -0.35, sx * 0.5, 0.75, 0.15, 0.08, 0.08, W, 'metal');
    }
    F.box(0, 0, -0.1, 1.0, 0.1, 0.7, 0, S, 'metal');   /* the drip tray */
    F.tube([[0.55, 0.45, -0.42], [0.62, 0.2, -0.3], [0.5, 0.05, -0.1]], 0.035, F.col('cableBlack'), 'rubber');
    F.cyl(0, 2.0, -0.36, 0.06, 0.06, 0, lit ? F.col('amber') : F.col('unlit'), lit ? 'glow' : 'plastic');
  }
});

/* 7. a keeper's dock: the alcove a mender or sweeper backs into to charge, with its tool arm and its drip of oil */
FURN({
  key: 'anr_mender_dock', name: 'Keeper\'s maintenance dock', culture: 'ancient', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop', 'store'], anchor: 'wall', clearance: { front: 1.4 }, materials: ['metal', 'emissive', 'rubber'],
  w: 1.6, d: 1.1, h: 2.4, variants: 2, variantNames: ['in use', 'dead'],
  build: function (F) {
    const W = F.col('alloy'), P = F.col('panelGrey'), S = F.col('steel'), lit = F.variant === 0;
    for (const sx of [-0.74, 0.74]) F.box(sx, 0, -0.1, 0.12, 2.4, 1.0, 0, W, 'metal');
    F.box(0, 2.25, -0.1, 1.6, 0.15, 1.0, 0, W, 'metal');
    F.box(0, 0, -0.5, 1.36, 2.25, 0.1, 0, P, 'metal');
    for (let i = 0; i < 3; i++) F.box(-0.4 + i * 0.4, 1.0, -0.44, 0.22, 0.6, 0.02, 0, lit ? F.col('electric') : F.col('glassBlack'), lit ? 'glow' : 'glass');
    F.rod(0.5, 2.2, 0.0, 0.5, 1.8, 0.2, 0.04, S, 'metal'); F.rod(0.5, 1.8, 0.2, 0.2, 1.55, 0.35, 0.035, S, 'metal');   /* the tool arm */
    F.cone(0.2, 1.4, 0.35, 0.05, 0.15, 0, F.col('steelLight'), 'metal');
    F.cyl(0, 0, 0.0, 0.5, 0.012, 0, F.col('oilStain'), 'rubber');   /* the stain where it stands */
    F.tube([[-0.6, 2.0, -0.44], [-0.62, 1.2, -0.4], [-0.5, 0.3, -0.36]], 0.04, F.col('cableBlack'), 'rubber');
    F.cyl(0, 2.42 - 0.1, 0.38, 0.05, 0.06, 0, lit ? F.col('amber') : F.col('unlit'), lit ? 'glow' : 'plastic');
  }
});

/* 8. the keeper's cache of parts: three stacked totes of sorted salvage */
FURN({
  key: 'anr_parts_bin', name: 'Totes of sorted parts', culture: 'ancient', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['workshop', 'store'], anchor: 'floor', clearance: { front: 0.6 }, materials: ['plastic', 'metal'],
  w: 1.2, d: 0.7, h: 0.9, variants: 2, variantNames: ['three', 'two and a spill'],
  build: function (F) {
    const T = [F.col('panelGrey'), F.col('alloy'), F.col('hazardYellow')];
    const n = F.variant === 1 ? 2 : 3;
    for (let i = 0; i < n; i++) {
      const y = i < 2 ? 0 : 0.42, x = i < 2 ? -0.3 + i * 0.6 : 0;
      F.box(x, y, 0, 0.56, 0.4, 0.66, 0, T[i % 3], 'plastic');
      for (let k = 0; k < 5; k++) F.ball(x - 0.18 + k * 0.09, y + 0.4, -0.1 + (k % 2) * 0.2, 0.04, k % 2 ? F.col('steel') : F.col('redCopper'), 'metal');
    }
    if (n === 2) for (let k = 0; k < 7; k++) F.cyl(-0.4 + k * 0.13, 0, 0.28, 0.025, 0.04, 0, F.col('steelLight'), 'metal');
  }
});

/* 9. a heavy workbench with its vice and the hoist arm over it */
FURN({
  key: 'anr_tool_bench', name: 'Heavy workbench with a vice', culture: 'ancient', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop'], anchor: 'wall', clearance: { front: 1.0 }, materials: ['metal'],
  w: 2.2, d: 0.85, h: 2.1,
  build: function (F) {
    const W = F.col('alloy'), S = F.col('steel'), P = F.col('panelGrey');
    for (const sx of [-1.0, 1.0]) for (const sz of [-0.32, 0.32]) F.box(sx, 0, sz, 0.08, 0.86, 0.08, 0, P, 'metal');
    F.box(0, 0.2, 0, 2.1, 0.04, 0.7, 0, P, 'metal');
    F.box(0, 0.86, 0, 2.2, 0.08, 0.85, 0, S, 'metal');
    F.box(0.7, 0.94, 0.25, 0.2, 0.14, 0.24, 0, F.col('blackIron'), 'metal'); F.rod(0.55, 1.0, 0.36, 0.85, 1.0, 0.36, 0.015, S, 'metal');
    F.box(0, 0.94, -0.38, 2.0, 1.1, 0.04, 0, P, 'metal');   /* the tool board */
    for (let i = 0; i < 8; i++) F.beam(-0.85 + i * 0.24, 1.2, -0.34, -0.85 + i * 0.24, 1.2 + 0.2 + (i % 3) * 0.08, -0.34, 0.03, 0.02, S, 'metal');
    F.rod(-0.9, 0.94, -0.36, -0.9, 2.05, -0.36, 0.04, W, 'metal'); F.rod(-0.9, 2.05, -0.36, -0.2, 2.05, 0.1, 0.035, W, 'metal');
    F.rod(-0.2, 2.05, 0.1, -0.2, 1.4, 0.1, 0.008, F.col('cableBlack'), 'rubber'); F.cone(-0.2, 1.3, 0.1, 0.04, 0.1, 0, S, 'metal');
  }
});

/* 10. a cable drum on its stand */
FURN({
  key: 'anr_cable_drum', name: 'Cable drum on a stand', culture: 'ancient', tier: 'common', type: 'stack', setting: 'both',
  rooms: ['workshop', 'store'], anchor: 'floor', clearance: { front: 0.4 }, materials: ['metal', 'rubber'],
  w: 1.4, d: 0.9, h: 1.45,
  build: function (F) {
    const S = F.col('steel'), P = F.col('panelGrey');
    for (const sx of [-0.62, 0.62]) { F.beam(sx, 0, -0.4, sx, 0.75, 0, 0.08, 0.08, P, 'metal'); F.beam(sx, 0, 0.4, sx, 0.75, 0, 0.08, 0.08, P, 'metal'); }
    F.rod(-0.66, 0.75, 0, 0.66, 0.75, 0, 0.05, S, 'metal');
    for (const sx of [-0.5, 0.5]) F.rod(sx - 0.03, 0.75, 0, sx + 0.03, 0.75, 0, 0.68, S, 'metal');
    F.rod(-0.46, 0.75, 0, 0.46, 0.75, 0, 0.55, F.col('cableBlack'), 'rubber');
    F.tube([[0.3, 1.25, 0.2], [0.35, 0.6, 0.42], [0.5, 0.05, 0.42]], 0.035, F.col('cableBlack'), 'rubber');
  }
});

/* 11. a fallen ceiling panel: the slab, its strip light hanging out, the cable spilled */
FURN({
  key: 'anr_ceiling_fall', name: 'Fallen ceiling panel', culture: 'ancient', tier: 'common', type: 'debris', setting: 'indoor',
  rooms: ['hall', 'workshop', 'store'], anchor: 'floor', clearance: {}, materials: ['concrete', 'metal', 'rubber'],
  w: 2.4, d: 1.8, h: 0.7,
  build: function (F) {
    const C = F.col('concreteDust');
    F.beam(-1.1, 0.06, -0.2, 1.0, 0.5, -0.1, 1.2, 0.1, C, 'concrete');
    F.beam(-0.9, 0.05, 0.55, 0.3, 0.05, 0.7, 0.5, 0.08, F.shade(C, -0.08), 'concrete');
    F.beam(-1.0, 0.18, -0.6, 0.9, 0.6, -0.55, 0.06, 0.04, F.col('unlit'), 'plastic');   /* the dead strip */
    F.tube([[0.9, 0.55, -0.4], [0.6, 0.1, 0.2], [0.1, 0.03, 0.5], [-0.6, 0.03, 0.3]], 0.03, F.col('cableBlack'), 'rubber');
    for (let i = 0; i < 6; i++) F.blob(-0.8 + F.rnd() * 1.6, 0.06, -0.7 + F.rnd() * 1.4, 0.08 + F.rnd() * 0.06, 0.1, 0, F.shade(C, -0.05), 'concrete');
  }
});

/* 12. a pump set on its plinth: the casing, the motor, the valve wheel, the pipes into the floor */
FURN({
  key: 'anr_pump_set', name: 'Pump set on a plinth', culture: 'ancient', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop'], anchor: 'floor', clearance: { front: 0.8, back: 0.6 }, materials: ['metal', 'concrete'],
  w: 2.4, d: 1.2, h: 1.6,
  build: function (F) {
    const P = F.col('panelGrey'), S = F.col('steel');
    F.box(0, 0, 0, 2.4, 0.25, 1.2, 0, F.col('concreteDust'), 'concrete');
    F.lathe(-0.55, 0.25, 0, [[0.36, 0], [0.42, 0.1], [0.44, 0.5], [0.4, 0.72], [0.18, 0.8], [0, 0.8]], 0, P, 'metal');   /* the volute */
    F.rod(-0.1, 0.62, 0, 0.9, 0.62, 0, 0.26, S, 'metal');   /* the motor */
    F.rod(0.9, 0.62, 0, 1.0, 0.62, 0, 0.18, P, 'metal');
    F.tube([[-0.55, 1.05, 0], [-0.55, 1.4, 0], [-0.9, 1.5, 0], [-1.15, 1.5, 0], [-1.15, 0.25, 0]], 0.1, S, 'metal');
    F.rod(-0.55, 1.2, 0.08, -0.55, 1.2, 0.18, 0.02, S, 'metal');
    F.lathe(-0.55, 1.2, 0.18, [[0.18, 0], [0.18, 0.03], [0, 0.03]], 0, F.col('signRed'), 'paint');
  }
});

/* 13. a valve manifold: a header pipe along the wall, its handwheels and two dials */
FURN({
  key: 'anr_valve_manifold', name: 'Valve manifold', culture: 'ancient', tier: 'common', type: 'tool', setting: 'indoor',
  rooms: ['workshop'], anchor: 'wall', clearance: { front: 0.8 }, materials: ['metal'],
  w: 2.0, d: 0.45, h: 2.0,
  build: function (F) {
    const S = F.col('steel'), P = F.col('panelGrey');
    F.rod(-1.0, 1.3, -0.1, 1.0, 1.3, -0.1, 0.12, S, 'metal');
    for (let i = 0; i < 4; i++) {
      const x = -0.75 + i * 0.5;
      F.rod(x, 0, -0.1, x, 1.3, -0.1, 0.07, S, 'metal');
      F.box(x - 0.09, 0.85, -0.19, 0.18, 0.2, 0.18, 0, P, 'metal');
      F.rod(x, 0.95, -0.1, x, 0.95, 0.12, 0.02, S, 'metal');
      F.rod(x - 0.14, 0.95, 0.14, x + 0.14, 0.95, 0.14, 0.015, F.col('signRed'), 'paint');
      F.rod(x, 0.81, 0.14, x, 1.09, 0.14, 0.015, F.col('signRed'), 'paint');
    }
    for (const sx of [-0.5, 0.5]) { F.rod(sx, 1.42, -0.1, sx, 1.62, -0.1, 0.02, S, 'metal'); F.cyl(sx, 1.62, -0.1, 0.12, 0.08, 0, P, 'metal'); F.decal(sx, 1.66, -0.015, 0.2, 0.2, 0, 'anr-dial', anrDial, 'paint'); }
  }
});

/* 14. the fan's control cabinet: a tall locker of breakers with its great lever and an amber lamp */
FURN({
  key: 'anr_fan_panel', name: 'Fan control cabinet', culture: 'ancient', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop'], anchor: 'wall', clearance: { front: 1.0 }, materials: ['metal', 'emissive'],
  w: 1.5, d: 0.6, h: 2.2, variants: 2, variantNames: ['live', 'dead'],
  build: function (F) {
    const P = F.col('panelGrey'), W = F.col('alloy'), lit = F.variant === 0;
    F.box(0, 0, 0, 1.5, 2.0, 0.6, 0, P, 'metal');
    F.box(-0.37, 0.1, 0.3, 0.7, 1.8, 0.02, 0, W, 'metal'); F.box(0.37, 0.1, 0.3, 0.7, 1.8, 0.02, 0, W, 'metal');
    F.box(0.6, 0.7, 0.32, 0.12, 0.5, 0.1, 0, F.col('steel'), 'metal');
    F.beam(0.6, 0.95, 0.4, 0.6, 1.5, 0.6 - 0.02, 0.05, 0.05, F.col('steel'), 'metal'); F.ball(0.6, 1.5, 0.56, 0.05, F.col('signRed'), 'plastic');
    F.cyl(0, 2.0, 0.1, 0.1, 0.18, 0, lit ? F.col('amber') : F.col('unlit'), lit ? 'glow' : 'plastic');
    F.decal(-0.37, 1.3, 0.312, 0.4, 0.4, 0, 'anr-picto-air', anrPicto('air'), 'paint');
  }
});

/* 15. a cable tray along a gallery wall, its bundled cables sagging out of it */
FURN({
  key: 'anr_cable_tray', name: 'Wall cable tray', culture: 'ancient', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['hall', 'workshop'], anchor: 'wall', clearance: { front: 0.6 }, materials: ['metal', 'rubber'],
  w: 3.0, d: 0.4, h: 2.4,
  build: function (F) {
    const S = F.col('steel');
    for (const y of [1.6, 2.2]) {
      F.box(0, y, -0.02, 3.0, 0.03, 0.36, 0, S, 'metal'); F.box(0, y, 0.15, 3.0, 0.1, 0.02, 0, S, 'metal');
      for (let i = 0; i < 4; i++) F.rod(-1.5, y + 0.05 + (i % 2) * 0.05, -0.12 + i * 0.07, 1.5, y + 0.05 + (i % 2) * 0.05, -0.12 + i * 0.07, 0.025, F.col('cableBlack'), 'rubber');
    }
    for (const sx of [-1.2, 0, 1.2]) F.box(sx, 1.4, -0.19, 0.06, 1.0, 0.02, 0, S, 'metal');
    F.tube([[0.4, 1.62, 0.12], [0.55, 1.1, 0.16], [0.75, 1.0, 0.16], [0.9, 1.62, 0.12]], 0.025, F.col('cableBlack'), 'rubber');
  }
});

/* 16. the dish's tracking desk: a curved desk round a round scope that followed the Station, a slate slot in its lip */
FURN({
  key: 'anr_tracking_desk', name: 'Tracking desk with its scope', culture: 'ancient', tier: 'common', type: 'desk', setting: 'indoor',
  rooms: ['study', 'office'], anchor: 'floor', clearance: { front: 1.0 }, materials: ['metal', 'glass', 'emissive'],
  w: 2.6, d: 1.6, h: 1.4, variants: 2, variantNames: ['slate in its slot', 'slot empty'], holds: { n: 1, item: 'ancient_station_ephemeris' },
  build: function (F) {
    const W = F.col('alloy'), G = F.col('glassBlack');
    for (let i = 0; i < 7; i++) { const a = -0.9 + i * 0.3, x = Math.sin(a) * 1.0, z = Math.cos(a) * 1.0 - 0.6;
      F.box(x, 0, z, 0.38, 0.76, 0.5, -a, W, 'metal'); F.box(x, 0.76, z + 0.05, 0.4, 0.04, 0.6, -a, G, 'glass'); }
    F.lathe(0, 0, -0.4, [[0.4, 0], [0.4, 0.8], [0.44, 0.84], [0.38, 0.9], [0, 0.9]], 0, F.col('panelGrey'), 'metal');
    F.cyl(0, 0.9, -0.4, 0.36, 0.012, 0, F.col('glassSky'), 'glass');
    for (let i = 0; i < 3; i++) F.ball(-0.1 + i * 0.12, 0.92, -0.45 + i * 0.06, 0.018, F.col('electric'), 'glow');
    if (F.variant === 0) F.box(0.9, 0.8, 0.0, 0.24, 0.02, 0.32, -0.6, F.col('pewter'), 'metal');
    F.box(0, 0.9, -0.78, 1.0, 0.5, 0.04, 0, G, 'glass');
  }
});

/* ---------------------------------------------------------------- 'ancient': Nowt, the optics works */

/* 17. a grow tank: a glass column on a ringed foot, three opal boules on their seed rods, lit or cracked and dark */
FURN({
  key: 'anr_grow_tank', name: 'Opal grow tank', culture: 'ancient', tier: 'common', type: 'vessel', setting: 'indoor',
  rooms: ['workshop'], anchor: 'floor', clearance: { front: 0.6, back: 0.4, left: 0.4, right: 0.4 }, materials: ['glass', 'metal', 'emissive'],
  w: 1.2, d: 1.2, h: 2.4, variants: 2, variantNames: ['growing', 'cracked'], holds: { n: 3, item: 'photonic_opal_boule' },
  build: function (F) {
    const W = F.col('alloy'), lit = F.variant === 0;
    F.lathe(0, 0, 0, [[0.6, 0], [0.6, 0.2], [0.52, 0.26], [0.5, 0.4], [0, 0.4]], 0, W, 'metal');
    F.lathe(0, 0.4, 0, [[0.46, 0], [0.46, 1.7]], 0, F.col('caesiumGlass'), 'glass', { double: true });
    F.lathe(0, 2.1, 0, [[0.5, 0], [0.52, 0.12], [0.3, 0.26], [0.1, 0.3], [0, 0.3]], 0, W, 'metal');
    for (let i = 0; i < 3; i++) { const a = i / 3 * F.TAU, x = Math.cos(a) * 0.22, z = Math.sin(a) * 0.22;
      F.rod(x, 0.4, z, x, 1.6 + i * 0.12, z, 0.012, F.col('steel'), 'metal');
      F.ell(x, 1.25 + i * 0.12, z, 0.07, 0.11, 0.07, 0, lit ? F.col('opalBlue') : F.col('opalFire'), lit ? 'glow' : 'glass'); }
    if (!lit) F.beam(0.3, 0.6, 0.36, 0.38, 1.3, 0.28, 0.02, 0.01, F.col('glassBlack'), 'glass');
  }
});

/* 18. a cutting bench: a saw disc under its guard, the lens jig, the slurry trough */
FURN({
  key: 'anr_cutting_bench', name: 'Opal cutting bench', culture: 'ancient', tier: 'common', type: 'workstation', setting: 'indoor',
  rooms: ['workshop'], anchor: 'wall', clearance: { front: 1.0 }, materials: ['metal', 'glass'],
  w: 1.8, d: 0.9, h: 1.6, variants: 2, variantNames: ['a lens in the jig', 'jig empty'], holds: { n: 1, item: 'ancient_opal_lens' },
  build: function (F) {
    const W = F.col('alloy'), S = F.col('steel');
    F.box(0, 0, -0.05, 1.8, 0.86, 0.8, 0, W, 'metal');
    F.box(0, 0.86, 0, 1.8, 0.05, 0.9, 0, S, 'metal');
    F.rod(-0.4, 1.06, -0.1, -0.4, 1.06, 0.04, 0.24, F.col('steelLight'), 'metal');
    F.lathe(-0.4, 0.92, -0.1, [[0.3, 0], [0.3, 0.32], [0, 0.32]], 0, F.col('glassSky'), 'glass', { double: true });
    F.box(0.45, 0.91, 0.05, 0.36, 0.25, 0.3, 0, F.col('panelGrey'), 'metal');
    if (F.variant === 0) F.ell(0.45, 1.22, 0.05, 0.1, 0.04, 0.1, 0, F.col('opalBlue'), 'glow');
    F.box(0, 0.91, -0.4, 1.7, 0.08, 0.06, 0, F.col('oilStain'), 'rubber');
    F.box(0, 1.0, -0.44, 1.8, 0.6, 0.02, 0, F.col('panelGrey'), 'metal');
  }
});

/* 19. the clean room's gowning bench, its hooks and two suits still hanging */
FURN({
  key: 'anr_gowning_bench', name: 'Gowning bench and suit hooks', culture: 'ancient', tier: 'common', type: 'bench', setting: 'indoor',
  rooms: ['workshop', 'bath'], anchor: 'wall', clearance: { front: 0.8 }, materials: ['metal', 'cloth'],
  w: 2.2, d: 0.7, h: 2.1,
  build: function (F) {
    const W = F.col('alloy');
    F.box(0, 0, 0.12, 2.2, 0.42, 0.42, 0, W, 'metal');
    F.box(0, 1.75, -0.32, 2.2, 0.06, 0.06, 0, F.col('steel'), 'metal');
    for (let i = 0; i < 4; i++) { const x = -0.82 + i * 0.55; F.rod(x, 1.78, -0.32, x, 1.78, -0.2, 0.015, F.col('steel'), 'metal');
      if (i === 1 || i === 2) { F.beam(x, 1.72, -0.2, x, 0.75, -0.2, 0.44, 0.1, F.col('signWhite'), 'cloth');   /* a suit on its hook */
        F.beam(x - 0.12, 0.75, -0.2, x - 0.12, 0.5, -0.18, 0.16, 0.09, F.col('signWhite'), 'cloth'); F.beam(x + 0.12, 0.75, -0.2, x + 0.12, 0.5, -0.18, 0.16, 0.09, F.col('signWhite'), 'cloth'); } }
    F.decal(0.8, 1.2, -0.345, 0.3, 0.3, 0, 'anr-picto-warn', anrPicto('warn'), 'paint');
  }
});

/* 20. the airlock's air shower: a walk-through frame of nozzles */
FURN({
  key: 'anr_air_shower', name: 'Air shower frame', culture: 'ancient', tier: 'common', type: 'screen', setting: 'indoor',
  rooms: ['bath', 'workshop'], anchor: 'floor', clearance: { front: 0.8, back: 0.8 }, materials: ['metal'],
  w: 1.8, d: 1.0, h: 2.5,
  build: function (F) {
    const W = F.col('alloy'), S = F.col('steel');
    for (const sx of [-0.8, 0.8]) { F.box(sx, 0, 0, 0.2, 2.4, 1.0, 0, W, 'metal');
      for (let i = 0; i < 5; i++) F.rod(sx * 0.9, 0.5 + i * 0.35, 0.0, sx * 0.72, 0.5 + i * 0.35, 0.0, 0.03, S, 'metal'); }
    F.box(0, 2.4, 0, 1.8, 0.1, 1.0, 0, W, 'metal');
    F.box(0, 0, 0, 1.4, 0.03, 1.0, 0, F.col('steel'), 'metal');
  }
});

/* ---------------------------------------------------------------- 'ancient': the weather works and the timing station */

/* 21. a seeding-rocket rack: eight slim rockets fin-down in a frame (the cargo rule: a rack holds what its cradles hold) */
FURN({
  key: 'anr_rocket_rack', name: 'Seeding-rocket rack', culture: 'ancient', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['store', 'armoury'], anchor: 'wall', clearance: { front: 1.0 }, materials: ['metal'],
  w: 2.0, d: 0.6, h: 2.1, variants: 2, variantNames: ['full', 'five left'], holds: { n: 8, item: 'ancient_seeding_rocket' },
  build: function (F) {
    const P = F.col('panelGrey'), S = F.col('steel'), n = F.variant === 1 ? 5 : 8;
    for (const sx of [-0.95, 0.95]) F.box(sx, 0, 0, 0.08, 2.1, 0.6, 0, P, 'metal');
    for (const y of [0.15, 1.5]) F.box(0, y, -0.05, 1.84, 0.05, 0.4, 0, P, 'metal');
    for (let i = 0; i < 8; i++) { const x = -0.8 + i * 0.23; if (i >= n) continue;
      F.lathe(x, 0.2, 0, [[0.06, 0], [0.065, 1.4], [0.04, 1.6], [0, 1.7]], 0, i % 2 ? F.col('signWhite') : F.col('alloy'), 'metal');
      for (let k = 0; k < 3; k++) { const a = k / 3 * F.TAU; F.box(x + Math.cos(a) * 0.07, 0.2, Math.sin(a) * 0.07, 0.02, 0.22, 0.08, -a, F.col('signRed'), 'paint'); } }
  }
});

/* 22. a capacitor bank: a cabinet of stacked cells behind a mesh door, insulators on its roof, its glow (holds one cell drawn) */
FURN({
  key: 'anr_capacitor_bank', name: 'Capacitor bank', culture: 'ancient', tier: 'common', type: 'storage', setting: 'indoor',
  rooms: ['store', 'workshop'], anchor: 'wall', clearance: { front: 1.2 }, materials: ['metal', 'ceramic', 'emissive'],
  w: 1.6, d: 0.9, h: 2.4, variants: 2, variantNames: ['charged', 'one cell out'], holds: { n: 1, item: 'ancient_capacitor_cell' },
  build: function (F) {
    const P = F.col('panelGrey'), S = F.col('steel');
    F.box(0, 0, -0.05, 1.6, 2.0, 0.8, 0, P, 'metal');
    for (let r = 0; r < 4; r++) for (let k = 0; k < 3; k++) { if (F.variant === 1 && r === 1 && k === 1) continue;
      F.box(-0.48 + k * 0.48, 0.15 + r * 0.46, 0.0, 0.4, 0.38, 0.66, 0, F.col('blackIron'), 'metal');
      F.box(-0.48 + k * 0.48, 0.42 + r * 0.46, 0.335, 0.3, 0.04, 0.01, 0, F.col('electric'), 'glow'); }
    for (let i = 0; i < 9; i++) F.rod(-0.78 + i * 0.195, 0.05, 0.37, -0.78 + i * 0.195, 1.95, 0.37, 0.006, S, 'metal');
    for (const sx of [-0.45, 0.45]) F.lathe(sx, 2.0, 0, [[0.1, 0], [0.1, 0.05], [0.07, 0.08], [0.11, 0.12], [0.07, 0.16], [0.1, 0.2], [0.06, 0.25], [0.06, 0.4], [0, 0.4]], 0, F.col('insulator'), 'ceramic');
    F.decal(0.55, 1.55, 0.41, 0.3, 0.3, 0, 'anr-picto-bolt', anrPicto('bolt'), 'paint');
  }
});

/* 23. a clock rack: the cradle for a caesium beam tube, its dials, the dead count of its displays */
FURN({
  key: 'anr_clock_rack', name: 'Caesium clock rack', culture: 'ancient', tier: 'common', type: 'rack', setting: 'indoor',
  rooms: ['study', 'workshop'], anchor: 'wall', clearance: { front: 1.0 }, materials: ['metal', 'glass'],
  w: 1.2, d: 0.8, h: 2.0, variants: 2, variantNames: ['tube in its cradle', 'cradle empty'], holds: { n: 1, item: 'ancient_caesium_tube' },
  build: function (F) {
    const W = F.col('alloy'), S = F.col('steel'), G = F.col('glassBlack');
    F.box(0, 0, -0.05, 1.2, 2.0, 0.7, 0, F.col('panelGrey'), 'metal');
    F.box(0, 0.8, 0.3, 1.0, 0.04, 0.12, 0, W, 'metal');
    if (F.variant === 0) F.rod(-0.42, 0.92, 0.18, 0.42, 0.92, 0.18, 0.08, F.col('caesiumGlass'), 'glass');
    for (const sx of [-0.4, 0.4]) F.box(sx - 0.03, 0.82, 0.12, 0.06, 0.1, 0.14, 0, S, 'metal');
    F.box(0, 1.35, 0.305, 1.0, 0.24, 0.01, 0, G, 'glass');
    for (let i = 0; i < 6; i++) F.box(-0.4 + i * 0.16, 1.4, 0.312, 0.1, 0.14, 0.004, 0, F.col('amber'), 'glow');
    for (const sx of [-0.3, 0.3]) F.decal(sx, 1.65, 0.302, 0.22, 0.22, 0, 'anr-dial', anrDial, 'paint');
  }
});

/* 24. a hand winch the Order set by the leat: a capstan of spokes on an Ancient gear housing, for winding the Dawdler when
   the water is slack */
FURN({
  key: 'anr_hand_winch', name: 'Hand winch for the slack season', culture: 'ancient', tier: 'common', type: 'tool', setting: 'indoor',
  rooms: ['workshop'], anchor: 'floor', clearance: { front: 1.2, back: 1.2, left: 1.2, right: 1.2 }, materials: ['metal', 'timber', 'rope'],
  w: 2.2, d: 2.2, h: 1.3,
  build: function (F) {
    F.box(0, 0, 0, 0.9, 0.5, 0.9, 0, F.col('panelGrey'), 'metal');
    F.lathe(0, 0.5, 0, [[0.22, 0], [0.22, 0.6], [0.26, 0.62], [0.26, 0.7], [0, 0.7]], 0, F.col('bronze'), 'bronze');
    for (let i = 0; i < 6; i++) { const a = i / 6 * F.TAU; F.rod(0, 1.05, 0, Math.cos(a) * 1.05, 1.05, Math.sin(a) * 1.05, 0.04, F.col('timberOak'), 'wood'); }
    for (let k = 0; k < 4; k++) F.lathe(0, 0.62 + k * 0.1, 0, [[0.24, 0], [0.24, 0.06], [0, 0.06]], 0, F.col('clothOchre'), 'rope');
  }
});

/* ---------------------------------------------------------------- 'ancient': traps, signs and the sentry's dressing */

/* 25. a hazard placard: an enamel plate with a pictogram (hung at eye height) */
FURN({
  key: 'anr_hazard_placard', name: 'Hazard placard', culture: 'ancient', tier: 'common', type: 'art', setting: 'both', hung: 'eye',
  rooms: ['hall', 'workshop', 'store'], anchor: 'wall', clearance: {}, materials: ['metal'],
  w: 0.6, d: 0.04, h: 0.6, variants: 5, variantNames: ['warning', 'lightning', 'fall', 'beam', 'bad air'],
  build: function (F) {
    const k = ['warn', 'bolt', 'fall', 'beam', 'air'][F.variant] || 'warn';
    F.box(0, 0, -0.02, 0.6, 0.6, 0.02, 0, F.col('alloy'), 'metal');
    F.decal(0, 0.03, 0.002, 0.54, 0.54, 0, 'anr-picto-' + k, anrPicto(k), 'paint');
  }
});

/* 26. a warning post outside: a striped post with the plate on it, leaning a little */
FURN({
  key: 'anr_warning_post', name: 'Striped warning post', culture: 'ancient', tier: 'common', type: 'board', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: {}, materials: ['metal', 'concrete'],
  w: 0.7, d: 0.4, h: 2.4, variants: 4, variantNames: ['warning', 'lightning', 'fall', 'bad air'],
  build: function (F) {
    const k = ['warn', 'bolt', 'fall', 'air'][F.variant] || 'warn';
    F.lathe(0, 0, 0, [[0.18, 0], [0.18, 0.18], [0.08, 0.22], [0, 0.22]], 0, F.col('concreteDust'), 'concrete');
    for (let i = 0; i < 7; i++) F.cyl(0, 0.22 + i * 0.25, 0, 0.05, 0.25, 0, i % 2 ? F.col('hazardBlack') : F.col('hazardYellow'), 'paint');
    F.box(0, 1.6, 0.06, 0.64, 0.64, 0.03, 0, F.col('alloy'), 'metal');
    F.decal(0, 1.63, 0.076, 0.58, 0.58, 0, 'anr-picto-' + k, anrPicto(k), 'paint');
  }
});

/* 27. the sentry's feed hopper: the belt box that fed the gun on the roof, its belt run to the mount */
FURN({
  key: 'anr_sentry_hopper', name: 'Sentry feed hopper', culture: 'ancient', tier: 'common', type: 'supply', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: { front: 0.6 }, materials: ['metal'],
  w: 1.4, d: 1.0, h: 1.3,
  build: function (F) {
    const P = F.col('panelGrey'), S = F.col('steel');
    F.box(0, 0, 0, 1.0, 0.9, 0.8, 0, P, 'metal'); F.box(0, 0.9, 0, 1.04, 0.08, 0.84, 0, S, 'metal');
    F.beam(0.5, 0.75, 0, 0.68, 1.25, 0, 0.14, 0.12, S, 'metal');
    for (let i = 0; i < 6; i++) F.rod(0.52 + i * 0.03, 0.8 + i * 0.08, -0.05, 0.52 + i * 0.03, 0.8 + i * 0.08, 0.05, 0.02, F.col('shellBrass'), 'brass');
    F.decal(-0.2, 0.3, 0.402, 0.36, 0.36, 0, 'anr-picto-warn', anrPicto('warn'), 'paint');
  }
});

/* 28. spent casings: a drift of brass where a gun or a rack let go */
FURN({
  key: 'anr_shell_casings', name: 'Drift of spent casings', culture: 'ancient', tier: 'common', type: 'debris', setting: 'both',
  rooms: ['yard', 'store'], anchor: 'floor', clearance: {}, materials: ['metal'],
  w: 1.8, d: 1.4, h: 0.25,
  build: function (F) {
    for (let i = 0; i < 22; i++) { const x = (F.rnd() - 0.5) * 1.6, z = (F.rnd() - 0.5) * 1.2, a = F.rnd() * F.TAU, L = 0.18 + F.rnd() * 0.16;
      F.rod(x - Math.cos(a) * L / 2, 0.05, z - Math.sin(a) * L / 2, x + Math.cos(a) * L / 2, 0.05, z + Math.sin(a) * L / 2, 0.045, i % 5 ? F.col('shellBrass') : F.col('shellGrey'), 'brass'); }
  }
});

/* 29. a beam prism on a tripod: the glass that turns a trap's beam (move it and the line goes elsewhere) */
FURN({
  key: 'anr_prism_stand', name: 'Beam prism on a tripod', culture: 'ancient', tier: 'common', type: 'tool', setting: 'indoor',
  rooms: ['hall', 'workshop'], anchor: 'floor', clearance: {}, materials: ['metal', 'glass', 'emissive'],
  w: 0.6, d: 0.6, h: 1.3,
  build: function (F) {
    const S = F.col('steel');
    for (let i = 0; i < 3; i++) { const a = i / 3 * F.TAU; F.rod(Math.cos(a) * 0.26, 0, Math.sin(a) * 0.26, 0, 0.95, 0, 0.018, S, 'metal'); }
    F.cyl(0, 0.95, 0, 0.08, 0.06, 0, F.col('alloy'), 'metal');
    F.cone(0, 1.01, 0, 0.12, 0.24, F.TAU / 6, F.col('opalBlue'), 'glass');
    F.ball(0, 1.1, 0, 0.03, F.col('signRed'), 'glow');
  }
});

/* ---------------------------------------------------------------- 'delvers': what people who go in leave behind */

/* 30. remains: bones in what is left of their clothes, a hand still out (sprawled, crushed flat under a door, scorched) */
FURN({
  key: 'dv_remains', name: 'Remains of a delver', culture: 'delvers', tier: 'poor', type: 'debris', setting: 'both',
  rooms: ['hall', 'yard'], anchor: 'floor', clearance: {}, materials: ['bone', 'cloth', 'hide'],
  w: 1.9, d: 0.9, h: 0.3, variants: 3, variantNames: ['sprawled', 'crushed', 'scorched'],
  build: function (F) {
    const v = F.variant, B = v === 2 ? F.col('boneDark') : F.col('bone'), C = v === 2 ? F.col('char') : F.col(F.pick(['rag', 'ragRed', 'ragBlue'])), fl = v === 1 ? 0.35 : 1;
    F.ell(0.58, 0.09 * fl, 0.02, 0.1, 0.09 * fl, 0.12, 0, B, 'bone');   /* the skull */
    F.pillow(0.1, 0.06 * fl, 0, 0.6, 0.1 * fl, 0.42, 0.08, C, 'cloth', { side: 0.2, puff: 0.3 });   /* the coat over the ribs */
    for (let i = 0; i < 5; i++) F.rod(0.3 - i * 0.1, 0.07 * fl, -0.16, 0.3 - i * 0.1, 0.07 * fl, 0.16, 0.012, B, 'bone');
    F.rod(-0.2, 0.05 * fl, -0.1, -0.78, 0.04 * fl, -0.2, 0.025, B, 'bone'); F.rod(-0.2, 0.05 * fl, 0.1, -0.74, 0.04 * fl, 0.28, 0.025, B, 'bone');   /* the legs */
    F.rod(0.38, 0.05 * fl, 0.18, 0.7, 0.04 * fl, 0.38, 0.018, B, 'bone');   /* the arm reaching */
    F.rod(0.38, 0.05 * fl, -0.18, 0.1, 0.04 * fl, -0.38, 0.018, B, 'bone');
    F.box(-0.92, 0, -0.26, 0.14, 0.1 * fl, 0.26, 0.2, F.col('hideDark'), 'hide');   /* a boot */
    if (v === 2) for (let i = 0; i < 4; i++) F.cyl(-0.5 + i * 0.4, 0, 0.3 - i * 0.1, 0.22, 0.006, 0, F.col('char'), 'cloth');   /* the scorch */
  }
});

/* 31. a pack dropped or spilled: hide bag, rope coil, a lamp, the prodder that tests the ground */
FURN({
  key: 'dv_pack', name: 'Dropped pack with rope and lamp', culture: 'delvers', tier: 'poor', type: 'supply', setting: 'both',
  rooms: ['hall', 'yard'], anchor: 'floor', clearance: {}, materials: ['hide', 'rope', 'metal', 'timber'],
  w: 1.6, d: 0.9, h: 0.5, variants: 2, variantNames: ['dropped', 'spilled'],
  build: function (F) {
    F.blob(-0.3, 0.2, 0, 0.32, 0.4, 0.3, F.col('hide'), 'hide');
    F.box(-0.32, 0.36, -0.05, 0.36, 0.06, 0.3, 0.3, F.col('hideDark'), 'hide');
    F.lathe(0.32, 0, -0.18, [[0.2, 0], [0.22, 0.04], [0.2, 0.08], [0.22, 0.12], [0.18, 0.15], [0.09, 0.15], [0.09, 0], [0.2, 0]], 0, F.col('rope'), 'rope');
    F.cyl(0.38, 0, 0.22, 0.06, 0.16, 0, F.col('iron'), 'metal'); F.ball(0.38, 0.2, 0.22, 0.05, F.col('ironRust'), 'metal');   /* the lamp */
    F.rod(-0.75, 0.02, 0.36, 0.75, 0.02, 0.3, 0.015, F.col('timberGrey'), 'wood'); F.cone(0.75, 0.01, 0.3, 0.02, 0.06, 0, F.col('iron'), 'metal');   /* the prodder */
    if (F.variant === 1) for (let i = 0; i < 5; i++) F.box(-0.1 + i * 0.12, 0, 0.1 + (i % 2) * 0.1, 0.08, 0.05, 0.06, i, F.col(F.pick(['paper', 'rag', 'iron'])), 'cloth');
  }
});

/* 32. a prodder's marker: a stake with a rag tied on, where someone found the ground safe (or a mine) */
FURN({
  key: 'dv_mine_marker', name: 'Prodder\'s marker stake', culture: 'delvers', tier: 'poor', type: 'board', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: {}, materials: ['timber', 'cloth'],
  w: 0.3, d: 0.3, h: 1.0, variants: 2, variantNames: ['white rag: safe', 'red rag: a mine'],
  build: function (F) {
    F.rod(0, 0, 0, 0.03, 0.95, 0.01, 0.02, F.col('timberGrey'), 'wood');
    F.beam(0.03, 0.88, 0.02, 0.12, 0.72, 0.1, 0.1, 0.01, F.variant === 1 ? F.col('ragRed') : F.col('paper'), 'cloth');
  }
});

/* 33. a raided cart: on its side with a wheel off, the shafts snapped, a torn awning */
FURN({
  key: 'dv_wreck_cart', name: 'Wrecked caravan cart', culture: 'delvers', tier: 'poor', type: 'debris', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: {}, materials: ['timber', 'metal', 'cloth'],
  w: 3.4, d: 2.4, h: 1.5,
  build: function (F) {
    const T = F.col('timberDark'), I = F.col('iron');
    F.box(-0.1, 0, -0.3, 2.2, 1.25, 0.08, 0, T, 'plank');               /* the bed, tipped on its long side, its floor standing */
    F.box(-0.1, 0, 0.12, 2.2, 0.06, 0.8, 0, F.shade(T, 0.08), 'plank');  /* the lower side board, flat on the ground */
    F.box(-0.1, 1.17, 0.12, 2.2, 0.08, 0.8, 0, F.shade(T, 0.08), 'plank'); /* the upper side board, out over the spill */
    for (const sx of [-1.17, 0.97]) F.box(sx, 0, 0.12, 0.06, 1.25, 0.8, 0, T, 'plank');
    F.rod(-0.6, 0.62, -0.34, -0.6, 0.62, -0.86, 0.05, I, 'metal');   /* the axle */
    F.rod(-0.6, 0.62, -0.86, -0.6, 0.62, -0.96, 0.6, T, 'wood'); F.rod(-0.6, 0.62, -0.97, -0.6, 0.62, -1.0, 0.62, I, 'metal');   /* the wheel still on, upright */
    F.rod(0.9, 0.06, 0.6, 0.9, 0.16, 0.6, 0.55, T, 'wood');   /* the wheel off, flat */
    F.rod(1.0, 0.1, -0.2, 1.65, 0.05, 0.3, 0.05, T, 'wood'); F.rod(1.0, 0.1, 0.0, 1.45, 0.05, 0.9, 0.05, T, 'wood');
    F.pillow(-0.1, 0.04, 0.8, 1.4, 0.06, 0.6, 0.2, F.col('canvas'), 'canvasB', { side: 0.1, puff: 0.2 });
  }
});

/* 34. a beast's bones: the ribs of a draught animal and its skull, picked clean */
FURN({
  key: 'dv_beast_bones', name: 'Bones of a draught beast', culture: 'delvers', tier: 'poor', type: 'debris', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: {}, materials: ['bone'],
  w: 2.6, d: 1.4, h: 0.7,
  build: function (F) {
    const B = F.col('bone');
    F.rod(-1.0, 0.12, 0, 0.8, 0.12, 0, 0.05, B, 'bone');
    for (let i = 0; i < 8; i++) { const x = -0.6 + i * 0.16, s = i % 2 ? 1 : -1; F.tube([[x, 0.14, 0], [x, 0.5, s * 0.25], [x, 0.3, s * 0.55], [x, 0.02, s * 0.6]], 0.02, B, 'bone'); }
    F.ell(1.05, 0.14, 0.05, 0.24, 0.12, 0.14, 0.3, B, 'bone');
    F.tube([[1.05, 0.2, -0.08], [1.0, 0.45, -0.3], [0.9, 0.6, -0.36]], 0.025, F.col('boneDark'), 'horn');
    F.tube([[1.05, 0.2, 0.18], [1.0, 0.45, 0.4], [0.9, 0.6, 0.46]], 0.025, F.col('boneDark'), 'horn');
  }
});

/* 35. the Historians' seal post: a stone post with a bronze seal plate, a chain stub either side */
FURN({
  key: 'dv_cordon_seal', name: 'Historians\' seal post', culture: 'delvers', tier: 'common', type: 'monument', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: {}, materials: ['stone', 'bronze', 'metal'],
  w: 0.6, d: 0.6, h: 1.5,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.26, 0], [0.26, 0.1], [0.18, 0.14], [0.16, 1.25], [0.2, 1.3], [0.2, 1.4], [0.1, 1.48], [0, 1.48]], 0, F.col('ash'), 'stone');
    F.cyl(0, 1.0, 0.16, 0.13, 0.02, 0, F.col('bronzeSeal'), 'bronze');
    F.decal(0, 0.9, 0.185, 0.22, 0.22, 0, 'dv-seal', anrPicto('seal'), 'bronze');
    for (const sx of [-1, 1]) F.rod(sx * 0.16, 1.1, 0, sx * 0.28, 0.95, 0, 0.015, F.col('iron'), 'metal');
  }
});

/* 36. the cordon's rope: four metres of rope on short stakes between seal posts, red rags on it */
FURN({
  key: 'dv_cordon_rope', name: 'Cordon rope on stakes', culture: 'delvers', tier: 'common', type: 'board', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: {}, materials: ['rope', 'timber', 'cloth'],
  w: 4.0, d: 0.2, h: 1.0,
  build: function (F) {
    for (const sx of [-1.9, 0, 1.9]) F.rod(sx, 0, 0, sx, 0.95, 0, 0.03, F.col('timberGrey'), 'wood');
    F.tube([[-1.9, 0.9, 0], [-0.95, 0.74, 0], [0, 0.9, 0], [0.95, 0.74, 0], [1.9, 0.9, 0]], 0.015, F.col('rope'), 'rope');
    for (const sx of [-0.95, 0.95]) F.beam(sx, 0.73, 0, sx, 0.52, 0.03, 0.12, 0.01, F.col('ragRed'), 'cloth');
  }
});

/* 37. the Historians' log lectern: a slope with the cordon's book chained to it */
FURN({
  key: 'dv_lectern', name: 'Cordon log lectern', culture: 'delvers', tier: 'common', type: 'desk', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: { front: 0.6 }, materials: ['timber', 'paper', 'metal'],
  w: 0.7, d: 0.6, h: 1.25,
  build: function (F) {
    F.lathe(0, 0, 0, [[0.24, 0], [0.24, 0.05], [0.06, 0.08], [0.05, 1.0], [0.08, 1.04], [0, 1.04]], 0, F.col('timberDark'), 'wood');
    F.beam(0, 1.02, -0.22, 0, 1.2, 0.18, 0.6, 0.04, F.col('timberDark'), 'plank');
    F.beam(0, 1.06, -0.18, 0, 1.22, 0.16, 0.46, 0.03, F.col('paper'), 'paper');
    F.tube([[0.2, 1.1, 0.0], [0.28, 0.8, 0.1], [0.06, 0.6, 0.05]], 0.008, F.col('iron'), 'metal');
  }
});

/* 38. an iron brazier on three legs: lit for the cordon's night, or cold ash */
FURN({
  key: 'dv_brazier', name: 'Iron brazier', culture: 'delvers', tier: 'poor', type: 'brazier', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: { front: 0.6, back: 0.6, left: 0.6, right: 0.6 }, materials: ['metal'],
  w: 0.8, d: 0.8, h: 1.1, variants: 2, variantNames: ['lit', 'cold'],
  build: function (F) {
    const I = F.col('iron');
    for (let i = 0; i < 3; i++) { const a = i / 3 * F.TAU; F.rod(Math.cos(a) * 0.36, 0, Math.sin(a) * 0.36, Math.cos(a) * 0.22, 0.7, Math.sin(a) * 0.22, 0.025, I, 'metal'); }
    F.lathe(0, 0.6, 0, [[0.12, 0], [0.3, 0.1], [0.34, 0.3], [0.32, 0.3], [0.28, 0.12], [0.1, 0.03]], 0, I, 'metal', { double: true });
    if (F.variant === 0) { F.blob(0, 0.82, 0, 0.24, 0.1, 0, F.col('ember'), 'glow'); F.cone(0, 0.85, 0, 0.14, 0.24, 0, F.col('flame'), 'glow'); F.lamp(0, 1.0, 0, 1.2, 8); }
    else F.blob(0, 0.8, 0, 0.25, 0.08, 0, F.col('ash'), 'stone');
  }
});

/* 39. the cordon's watch shelter: canvas on four poles, three sides closed, a bench under it */
FURN({
  key: 'dv_watch_shelter', name: 'Cordon watch shelter', culture: 'delvers', tier: 'common', type: 'shelter', setting: 'outdoor',
  rooms: ['yard'], anchor: 'floor', clearance: { front: 1.0 }, materials: ['timber', 'cloth'],
  w: 2.6, d: 2.0, h: 2.4,
  build: function (F) {
    const T = F.col('timberGrey'), C = F.col('canvas');
    for (const sx of [-1.2, 1.2]) for (const sz of [-0.9, 0.9]) F.rod(sx, 0, sz, sx, sz < 0 ? 2.0 : 2.35, sz, 0.05, T, 'wood');
    F.beam(-1.25, 2.08, -0.95, -1.25, 2.4, 0.95, 0.02, 0.05, T, 'wood'); F.beam(1.25, 2.08, -0.95, 1.25, 2.4, 0.95, 0.02, 0.05, T, 'wood');
    F.beam(0, 2.05, -0.92, 0, 2.37, 0.95, 2.5, 0.04, C, 'canvasB');   /* the roof */
    F.box(0, 0.3, -0.92, 2.4, 1.72, 0.03, 0, C, 'canvasB');            /* the back */
    for (const sx of [-1.22, 1.22]) F.box(sx, 0.3, 0, 0.03, 1.72, 1.8, 0, F.shade(C, -0.06), 'canvasB');
    F.box(0, 0, -0.6, 1.8, 0.45, 0.4, 0, F.col('timberDark'), 'plank');
    F.blob(0.5, 0.55, -0.6, 0.3, 0.16, 0, F.col('hide'), 'hide');
  }
});

/* 40. a bedroll left rolled, its cord round it */
FURN({
  key: 'dv_bedroll', name: 'Rolled bedroll', culture: 'delvers', tier: 'poor', type: 'bed', setting: 'both',
  rooms: ['yard', 'hall'], anchor: 'floor', clearance: {}, materials: ['cloth', 'hide', 'rope'],
  w: 0.9, d: 0.4, h: 0.32,
  build: function (F) {
    F.bolster(0, 0.16, 0, 0.86, 0.15, 0, F.col('rag'), 'felt');
    for (const sx of [-0.25, 0.25]) F.rod(sx - 0.015, 0.16, 0, sx + 0.015, 0.16, 0, 0.156, F.col('rope'), 'rope');
  }
});
