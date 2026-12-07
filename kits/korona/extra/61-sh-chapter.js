// prefix: sh
/* ======================================================================
   kits/korona extra/61-sh-chapter.js ([draw] — the Order's chapterhouse at Silkhead, HM-14)
   Step C4 of core/hall/PLAN-CHAPTERHOUSES.md: "Silkhead, the large northern HQ ... timber and stone, 'fortified'; 140 monks,
   regional; owed a kit: timber galleries on a stone drum, palisaded court, a press house". The Korona kit's KH6 set is that kit:
   core/hall's record (KHALL.chapter, node HM-14: a regional chapter, so a ward with the workshop and the mule stable across a
   lane; its own room the expedition yard store for the Ria Valley parties' kit) drawn by KHALL.drawChapter through the catalog
   engine's adapter (core/hall/host/91, hccDraw) in SILKHEAD'S DRESS (src/60-sh-silkhead.js):
     - the ranges timber and stone: a cream ashlar ground storey (the godowns' carved ashlar) under a cedar-framed upper storey
       limewashed in potash white, braced bays between the windows, a moulded cedar jetty beam at the floor line; porphyry-framed
       windows with cedar mullions below, cedar frames above; crimson-lacquer doors
     - the roofs Silkhead's own (shHipRoof): terracotta hips on a crimson-lacquer fascia, verdigris ridge crests, bronze finials
     - the galleries timber: cedar piers and arches (drawChapter's galMat), the upper gallery under a terracotta pent roof on cedar
       posts, dyed spider-silk veils (gold, crimson, teal, amber) hung between them
     - the drum stone: the Order's drum hall in dressed ashlar under the Order's terracotta cone and lantern (drumRoof: the cone
       stops at the lantern's ring so the lantern shows)
     - the tower a fortified timber watch tower: an ashlar base, a cedar-framed shaft, a jettied fighting gallery on brackets, the
       Order's bell frame standing on its deck (the finial the aerial)
     - the court palisaded: sharpened cedar stakes on the street wall, timber corner bastions, and the expedition yard before the
       ward closed by a stake palisade with its kit (crates, silk-cable bales, a pack-saddle rack)
     - the press house in the forecourt: an open cedar shed with a screw press, the screw cast bronze
     - a lodestone benchmark in the gate passage (the magnet assayers' compass rose, bronze and jade)
   Silkhead is iron-poor: every 'metal' the drawer asks for is cast bronze here (the aerial, the console's hardware is the
   catalog piece's), and the page's check holds the structure to no ferrous family. Built on the chapters page only
   (build.py --chapters: dist/korona-chapters.html); the kit's sheet is unchanged. The record's seed 39761.
   ====================================================================== */

var SHHALL = KHALL.spec({ name: 'SHHALL', kitId: 'silkhead-hall', idPrefix: 'shhall-', idHead: 'sh.', culture: 'korona', reuse: false,
  parts: { 'gate.arch': { name: 'parabolic arch between ashlar pylons' }, 'crown.roof': { name: 'terracotta hip on a crimson-lacquer fascia' },
    'band.rich': { name: 'cedar framing over an ashlar storey' }, 'band.paint': { name: 'potash limewash' },
    'win.wide': { name: 'porphyry-framed window with cedar mullions' } },
  emblem: { order: 0x2a56a8 }, pieces: {} });
if (typeof window !== 'undefined') window.SHHALL = SHHALL;

/* the families: core/hall's materials to the Korona kit's (KF), plus the dress's own names; 'metal' is bronze (iron-poor) */
const SH_CH_FAM = { wall: KF.corbel, inner: KF.plaster, plinth: KF.corbel, stone: KF.flag, wood: KF.plank, timber: KF.timber, plaster: KF.plaster,
  cloth: KF.silk, metal: KF.bronze, bronze: KF.bronze, glass: KF.obsidian, water: 'glass', tile: KF.terracotta, roof: KF.terracotta, earth: KF.clay,
  trim: KF.tepui, lacquer: KF.lacquer, cable: KF.cable, jade: KF.jade, verdigris: KF.verdigris };

function shChapterDress(F, oz, H) {
  const Fr = H.frame, Cp = Fr.chapter, ht = Fr.heights, pl = ht.plinth, two = Fr.storeys > 1, upY = pl + ht.h0;
  const s = (k, i) => { const v = KOR_SRGB[k]; return Array.isArray(v) ? v[(i == null ? 0 : i)] : v; };   /* sRGB: the adapter makes them linear */
  const C = { ashlar: s('ashlar'), ashlar2: s('ashlar', 1), porphyry: s('porphyry'), cedar: s('cedar'), cedarDk: 0x4e3424, potash: s('potash'),
    lacquer: s('lacquer'), bronze: s('bronze'), jade: s('jade'), obsidian: s('obsidian'), flag: s('flagstone'), terracotta: s('terracotta'),
    silk: [s('silkGold'), s('silkCrimson'), s('silkTeal'), s('silkAmber')], wildSilk: s('wildSilk'), cable: s('silkGold', 1) };
  const outFace = g => g.id === 'front' ? 'S' : g.id === 'left' ? 'W' : g.id === 'right' ? 'E' : g.id === 'back' ? 'N' : null;
  /* a wall face of a range: points along it (a) at height y, proud by `off` of the face */
  const faceOf = (g, f) => { const ax = f === 'N' || f === 'S';
    return { ax: ax, a0: ax ? g.x0 : g.z0, a1: ax ? g.x1 : g.z1, fx: f === 'E' ? g.x1 : g.x0, fz: f === 'S' ? g.z1 : g.z0,
      n: f === 'S' ? [0, 1] : f === 'N' ? [0, -1] : f === 'E' ? [1, 0] : [-1, 0] }; };
  const at = (q, a, off) => q.ax ? [a, q.fz + q.n[1] * off] : [q.fx + q.n[0] * off, a];
  /* a cedar member on a face: a post (vertical), a rail (horizontal from a to b), a brace (a diagonal) */
  const post = (P, q, a, y0, y1, w) => { const p = at(q, a, .06); P.box('timber', p[0], y0, p[1], q.ax ? w : .12, y1 - y0, q.ax ? .12 : w, 0, C.cedar); };
  const rail = (P, q, a, b, y, h, off, c) => { const p = at(q, (a + b) / 2, off == null ? .06 : off), l = Math.abs(b - a);
    P.box('timber', p[0], y, p[1], q.ax ? l : .12 + ((off == null ? 0 : off)), h, q.ax ? .12 + ((off == null ? 0 : off)) : l, 0, c == null ? C.cedar : c); };
  const brace = (P, q, a, ya, b, yb) => { const A = at(q, a, .06), B = at(q, b, .06); P.beam('timber', [A[0], ya, A[1]], [B[0], yb, B[1]], .14, C.cedar); };
  /* the upper storey's timber framing on a face: jetty beam, wall plate, posts at the window grid's divisions and beside each
     window, a brace in each half bay; the court face and the ends: posts and plates only */
  const frame = (P, g, f, wins) => { const q = faceOf(g, f), y0 = pl + g.levels[0], y1 = y0 + g.levels[1], l = q.a1 - q.a0, pas = Cp.passage;
    rail(P, q, q.a0, q.a1, y0 - .16, .3, .14, C.cedarDk);
    rail(P, q, q.a0, q.a1, y1 - .26, .22, .1);
    if (wins) { const nn = Math.max(1, Math.floor(l / 3.4));
      for (let i = 0; i <= nn; i++) post(P, q, q.a0 + l * i / nn + (i === 0 ? .1 : i === nn ? -.1 : 0), y0 + .14, y1 - .26, .22);
      for (let i = 0; i < nn; i++) { const c = q.a0 + l * (i + .5) / nn, d0 = q.a0 + l * i / nn, d1 = q.a0 + l * (i + 1) / nn;
        const winHere = !(g.id === 'front' && Math.abs(c) < pas.x1 + .6);
        if (!winHere) { brace(P, q, d0 + .2, y0 + .2, c, y1 - .3); brace(P, q, d1 - .2, y0 + .2, c, y1 - .3); post(P, q, c, y0 + .14, y1 - .26, .2); continue; }
        post(P, q, c - .74, y0 + .14, y1 - .26, .18); post(P, q, c + .74, y0 + .14, y1 - .26, .18);
        if (c - .74 - d0 > .9) brace(P, q, d0 + .2, y0 + .22, c - .84, y1 - .34);
        if (d1 - c - .74 > .9) brace(P, q, d1 - .2, y0 + .22, c + .84, y1 - .34);
        rail(P, q, c - .66, c + .66, y0 + 1.0, .1, .08); } }
    else { const n = Math.max(1, Math.round(l / 1.8)); for (let i = 0; i <= n; i++) post(P, q, q.a0 + l * i / n + (i === 0 ? .1 : i === n ? -.1 : 0), y0 + .14, y1 - .26, .2); } };
  const opp = { N: 'S', S: 'N', E: 'W', W: 'E' };
  return {
    fam: SH_CH_FAM,
    cols: () => ({ wall: C.ashlar, inner: s('plaster'), stone: C.flag, dark: C.cedarDk, tim: C.cedar, band: C.porphyry, white: s('plaster'), roof: C.terracotta }),
    /* timber and stone: the ground storey ashlar, the upper storey potash limewash between the cedar framing (band) */
    storey: (g, lv) => (lv >= 1 ? { m: 'plaster', c: C.potash } : null),
    galMat: 'wood', galCol: C.cedar,
    drumMat: 'plinth', drumWall: C.ashlar2,
    /* the Order's terracotta cone and eight-post lantern, unchanged in form, but the cone stops where the lantern stands so the
       lantern shows (drawChapter's own lantern stands at 0.62 of the cone's height, inside a cone as wide as this drum's) */
    drumRoof: (dr, y, P) => { const R = dr.r + .7, cn = dr.cone, lr = Math.max(.9, dr.r * .16), rt = lr + .35, hc = cn * (1 - rt / R), tile = KHALL.CHAPTER_COLOURS.tile;
      F.lathe(dr.x, y, dr.z + oz, [[0, 0], [R, 0], [R, 0], [rt, hc], [rt, hc], [0, hc]], 0, hccLin(tile), KF.terracotta, { nu: 36, nv: 5 });
      const ly = y + hc; for (let k = 0; k < 8; k++) { const a = k / 8 * Math.PI * 2; P.box('timber', dr.x + Math.sin(a) * lr, ly, dr.z + Math.cos(a) * lr, .14, 1.4, .14, 0, C.cedarDk); }
      P.cyl('glass', dr.x, ly, dr.z, lr - .1, .9, C.obsidian, { seg: 16 });
      P.cyl('timber', dr.x, ly + 1.4, dr.z, lr + .1, .12, C.cedarDk); P.cone('tile', dr.x, ly + 1.52, dr.z, lr + .35, 1.1, tile);
      P.ball('bronze', dr.x, ly + 2.77, dr.z, .22, KHALL.CHAPTER_COLOURS.brass); },
    /* Silkhead's hip: terracotta on a crimson-lacquer fascia, a verdigris crest and bronze finials */
    roof: (g, y) => { const w = g.x1 - g.x0, d = g.z1 - g.z0; shHipRoof(F, (g.x0 + g.x1) / 2, y, (g.z0 + g.z1) / 2 + oz, w, Math.max(1.4, Math.min(w, d) * .3), d, { over: .6 }); },
    band: (g, y, P) => { if (g.levels.length < 2) return; const f = outFace(g); if (!f) return;
      frame(P, g, f, true); frame(P, g, opp[f], false);
      if (g.id === 'front') { frame(P, g, 'W', false); frame(P, g, 'E', false); }
      if (g.id === 'back') frame(P, g, 'E', false); },
    win: (x, y, z, ry, w, h, P) => { const up = y > upY + .01, sn = Math.sin(ry), q = Math.cos(ry), ax = Math.abs(q) > .5, tc = up ? C.cedar : C.porphyry, tm = up ? 'wood' : 'trim';
      const o = (k, dx, dz) => [x + sn * k + (ax ? dx : 0), z + q * k + (ax ? 0 : dx)];
      let p = o(.04, 0); P.box('glass', p[0], y, p[1], ax ? w : .06, h, ax ? .06 : w, 0, C.obsidian);
      for (const e of [-1, 1]) { p = o(.08, e * (w / 2 + .08)); P.box(tm, p[0], y - .1, p[1], ax ? .16 : .14, h + .2, ax ? .14 : .16, 0, tc); }
      p = o(.09, 0); P.box(tm, p[0], y + h, p[1], ax ? w + .44 : .18, .2, ax ? .18 : w + .44, 0, tc);
      p = o(.1, 0); P.box(tm, p[0], y - .14, p[1], ax ? w + .36 : .22, .1, ax ? .22 : w + .36, 0, tc);
      p = o(.09, 0); P.box('wood', p[0], y, p[1], ax ? .05 : .05, h, ax ? .05 : .05, 0, C.cedar); },
    door: (x, y, z, ry, w, h, P) => { const sn = Math.sin(ry), q = Math.cos(ry), ax = Math.abs(q) > .5;
      P.door(x, y, z, ry, w, h, C.lacquer);
      for (const e of [-1, 1]) { const px = x + sn * .08 + (ax ? e * (w / 2 + .1) : 0), pz = z + q * .08 + (ax ? 0 : e * (w / 2 + .1));
        P.box('trim', px, y, pz, ax ? .18 : .14, h + .06, ax ? .14 : .18, 0, C.porphyry); }
      P.box('trim', x + sn * .09, y + h, z + q * .09, ax ? w + .44 : .18, .22, ax ? .18 : w + .44, 0, C.porphyry); },
    /* a fortified timber watch tower: ashlar base, cedar-framed shaft, a jettied fighting gallery on brackets; the Order's bell
       frame stands on its deck at t.h */
    tower: (t, P) => { const tx = (t.x0 + t.x1) / 2, tz = (t.z0 + t.z1) / 2, tw = t.x1 - t.x0, yb = upY + .6, yd = t.h - .3, sw = tw - .9, hw = tw / 2 + .8;
      P.box('plinth', tx, pl, tz, tw + .4, .9, tw + .4, 0, C.ashlar2);
      P.box('plinth', tx, pl + .9, tz, tw, yb - pl - .9, tw, 0, C.ashlar);
      P.box('trim', tx, yb - .3, tz, tw + .16, .3, tw + .16, 0, C.porphyry);
      P.box('plaster', tx, yb, tz, sw, yd - yb, sw, 0, C.potash);
      for (const sx of [-1, 1]) for (const sz of [-1, 1]) P.box('timber', tx + sx * (sw / 2 - .1), yb, tz + sz * (sw / 2 - .1), .4, yd - yb, .4, 0, C.cedar);
      const tiers = 3, th = (yd - yb) / tiers;
      for (const f of ['N', 'S', 'E', 'W']) { const ax = f === 'N' || f === 'S', sg = f === 'S' || f === 'E' ? 1 : -1, off = sw / 2 + .06;
        const pt = (a, y) => ax ? [tx + a, y, tz + sg * off] : [tx + sg * off, y, tz + a];
        for (let k = 0; k < tiers; k++) { const y0 = yb + th * k, y1 = y0 + th;
          P.beam('timber', pt(-sw / 2 + .3, y0 + .2), pt(sw / 2 - .3, y1 - .2), .16, C.cedar); P.beam('timber', pt(sw / 2 - .3, y0 + .2), pt(-sw / 2 + .3, y1 - .2), .16, C.cedar);
          const r = pt(0, y1 - .12); P.box('timber', r[0], r[1], r[2], ax ? sw : .14, .2, ax ? .14 : sw, 0, C.cedarDk); }
        /* the brackets under the fighting gallery */
        for (const a of [-sw / 2 + .5, 0, sw / 2 - .5]) { const A = pt(a, yd - 1.5), B = ax ? [tx + a, yd - .05, tz + sg * (hw - .2)] : [tx + sg * (hw - .2), yd - .05, tz + a];
          P.beam('timber', A, B, .2, C.cedarDk); } }
      /* the fighting gallery: its deck, a plank breastwork with loopholes, posts, a crimson rail */
      P.box('timber', tx, yd, tz, hw * 2, .3, hw * 2, 0, C.cedarDk);
      for (const f of ['N', 'S', 'E', 'W']) { const ax = f === 'N' || f === 'S', sg = f === 'S' || f === 'E' ? 1 : -1, L = hw * 2;
        const bx = ax ? tx : tx + sg * (hw - .06), bz = ax ? tz + sg * (hw - .06) : tz;
        P.box('wood', bx, t.h, bz, ax ? L : .12, .55, ax ? .12 : L, 0, C.cedar);
        const n = 6; for (let k = 0; k < n; k++) { const a = -hw + .25 + (L - .5) * k / (n - 1), px = ax ? tx + a : bx, pz = ax ? bz : tz + a;
          P.box('wood', px, t.h + .55, pz, ax ? .3 : .12, .5, ax ? .12 : .3, 0, C.cedar); }
        P.box('lacquer', bx, t.h + 1.05, bz, ax ? L : .14, .1, ax ? .14 : L, 0, C.lacquer); }
      for (const sx of [-1, 1]) for (const sz of [-1, 1]) { const px = tx + sx * (hw - .1), pz = tz + sz * (hw - .1);
        P.cyl('wood', px, t.h, pz, .09, 2.6, C.cedar, { seg: 8 }); P.cone('bronze', px, t.h + 2.6, pz, .12, .3, C.bronze);
        if (sx * sz > 0) P.box('cloth', px - sx * .45, t.h + 1.6, pz, .8, .9, .03, 0, C.silk[(sx + 1) / 2]); } },
    court: (Fr2, P, col, H2, cutLv) => {
      const c = Fr2.court, g = Fr2.gate, I = Cp.inner, gal = Fr2.gallery ? Fr2.gallery.w : 2.2;
      if (cutLv == null || cutLv === 0) {
        /* the timber corner bastions on the forecourt's front corners */
        const bas = [[c.x0 + 1.5, c.z1 - 1.5], [c.x1 - 1.5, c.z1 - 1.5]], bs = 2.6, lodge = Fr2.ranges.find(r => r.id === 'lodge');
        const inBas = (x, z) => bas.some(b => Math.abs(x - b[0]) < bs / 2 + .3 && Math.abs(z - b[1]) < bs / 2 + .3) ||
          !!(lodge && x > lodge.x0 - .9 && x < lodge.x1 + .9 && z > lodge.z0 - .3);   /* no stake through the porter's lodge roof */
        /* the palisade: sharpened cedar stakes on the street wall (3.2 m) and on the forecourt's side walls */
        const stakes = (x0, z0, x1, z1, y, h, r, step, skip) => { const L = Math.hypot(x1 - x0, z1 - z0), n = Math.max(1, Math.round(L / step));
          for (let k = 0; k <= n; k++) { const x = x0 + (x1 - x0) * k / n, z = z0 + (z1 - z0) * k / n; if (skip && skip(x, z)) continue;
            P.cyl('timber', x, y, z, r, h, C.cedar, { seg: 7 }); P.cone('timber', x, y + h, z, r * 1.05, .34, C.cedarDk); }
          const ux = (x1 - x0) / L, uz = (z1 - z0) / L;
          for (const yy of [y + .3, y + h - .35]) P.beam('timber', [x0 + uz * (r + .05), yy, z0 - ux * (r + .05)], [x1 + uz * (r + .05), yy, z1 - ux * (r + .05)], .1, C.cedarDk); };
        const zs = g.z - .25;
        stakes(c.x0 + .25, zs, g.x0 - 1.5, zs, 3.2, 1.6, .11, .3, inBas); stakes(g.x1 + 1.5, zs, c.x1 - .25, zs, 3.2, 1.6, .11, .3, inBas);
        stakes(c.x0 + .25, c.z0 + .2, c.x0 + .25, c.z1 - .5, 3.2, 1.6, .11, .3, inBas); stakes(c.x1 - .25, c.z1 - .5, c.x1 - .25, c.z0 + .2, 3.2, 1.6, .11, .3, inBas);
        for (const b of bas) { const yd = 4.8, hb = bs / 2;
          for (const sx of [-1, 1]) for (const sz of [-1, 1]) P.box('timber', b[0] + sx * (hb - .15), 0, b[1] + sz * (hb - .15), .3, 7.2, .3, 0, C.cedar);
          P.box('timber', b[0], yd, b[1], bs + .3, .22, bs + .3, 0, C.cedarDk);
          for (const f of [0, 1, 2, 3]) { const ax = f < 2, sg = f % 2 ? 1 : -1;
            P.box('wood', ax ? b[0] : b[0] + sg * (hb + .09), yd + .22, ax ? b[1] + sg * (hb + .09) : b[1], ax ? bs + .3 : .12, 1.0, ax ? .12 : bs + .3, 0, C.cedar); }
          P.box('lacquer', b[0], 7.2, b[1], bs + .5, .14, bs + .5, 0, C.lacquer);
          P.hip('roof', b[0], 7.34, b[1], bs + 1.1, bs + 1.1, 1.4, 0, C.terracotta);
          P.cone('bronze', b[0], 8.72, b[1], .12, .36, C.bronze);
          /* a ladder up from the court */
          const lz = b[1] - hb - .35;
          for (const sx of [-.3, .3]) P.beam('timber', [b[0] + sx, 0, lz - .5], [b[0] + sx, yd + .2, lz], .08, C.cedarDk);
          for (let k = 1; k < 16; k++) { const tt = k / 16; P.box('timber', b[0], (yd + .2) * tt - .03, lz - .5 + .5 * tt, .64, .06, .06, 0, C.cedarDk); } }
        if (P.reg) P.reg('the palisade and the corner bastions (Silkhead\'s fortified court)', 0, c.z1, (c.x1 - c.x0) / 2, 8.7);
        /* the expedition yard before the ward, closed by a stake palisade: the Ria Valley parties' kit */
        const ward = Fr2.ranges.find(r => r.id === 'ward');
        if (ward) { const xE = ward.x1 - .2, x0y = c.x1 + .1, gx0 = (ward.x0 + ward.x1) / 2 - 1.6, gx1 = gx0 + 3.2;
          stakes(x0y, zs, gx0, zs, 0, 3.4, .12, .3); stakes(gx1, zs, xE, zs, 0, 3.4, .12, .3); stakes(xE, zs, xE, ward.z1 + .2, 0, 3.4, .12, .3);
          for (const gx of [gx0 - .1, gx1 + .1]) { P.box('timber', gx, 0, zs, .34, 4.2, .34, 0, C.cedarDk); }
          P.box('timber', (gx0 + gx1) / 2, 3.9, zs, gx1 - gx0 + .6, .3, .34, 0, C.cedarDk);
          const yx = (x0y + xE) / 2, yz = (ward.z1 + zs) / 2;
          for (let i = 0; i < 6; i++) P.box('wood', xE - 1.6 - (i % 3) * 1.05, i < 3 ? 0 : .8, ward.z1 + 1.4 + (i < 3 ? 0 : .1), .95, .8, .8, 0, i % 2 ? C.cedar : C.cedarDk);
          for (let i = 0; i < 4; i++) P.cyl('cable', xE - 1.4 - i * .95, 0, ward.z1 + 3.4, .42, .75, i % 2 ? C.cable : C.wildSilk, { seg: 12 });
          /* a pack-saddle rack and a hitching rail */
          for (const px of [x0y + 1.2, x0y + 4.4]) P.box('timber', px, 0, yz + 2, .16, 1.2, .16, 0, C.cedarDk);
          P.box('timber', x0y + 2.8, 1.05, yz + 2, 3.4, .14, .14, 0, C.cedar);
          for (let i = 0; i < 3; i++) P.box('cable', x0y + 1.8 + i * 1, .9, yz + 2, .7, .34, .6, 0, C.silk[i]);
          if (P.reg) P.reg('the expedition yard (the Ria Valley parties\' kit)', yx, yz, (xE - x0y) / 2, 4); }
        /* the press house: an open cedar shed in the forecourt's west corner with a screw press, the screw cast bronze */
        { const x0 = c.x0 + .62, x1 = x0 + 4.6, z0 = c.z0 + 1.2, z1 = z0 + 4.6, cx = (x0 + x1) / 2, cz = (z0 + z1) / 2, y = .4, hh = 3.1;
          P.box('plinth', cx, 0, cz, x1 - x0 + .3, y, z1 - z0 + .3, 0, C.ashlar2);
          for (const px of [x0 + .12, cx, x1 - .12]) for (const pz of [z0 + .12, z1 - .12]) P.box('timber', px, y, pz, .24, hh, .24, 0, C.cedar);
          P.box('plaster', x0 + .1, y, cz, .16, hh, z1 - z0 - .24, 0, C.potash);
          P.box('plaster', cx, y, z0 + .1, x1 - x0 - .24, hh, .16, 0, C.potash);
          P.box('plaster', (x0 + cx) / 2, y, z1 - .1, cx - x0 - .24, hh, .16, 0, C.potash);
          P.box('lacquer', cx, y + hh - .3, z1 + .02, x1 - x0, .3, .2, 0, C.lacquer);
          P.box('timber', x1 - .02, y + hh - .3, cz, .2, .3, z1 - z0, 0, C.cedarDk);
          shHipRoof(F, cx, y + hh, cz + oz, x1 - x0, 1.5, z1 - z0, { over: .4 });
          /* the screw press: bed, cheeks, crosshead, the bronze screw and bar, the platen */
          const px = cx - .3, pz = cz - .4;
          P.box('wood', px, y, pz, 1.7, .85, .8, 0, C.cedarDk);
          for (const sx of [-1, 1]) P.box('timber', px + sx * .95, y, pz, .22, 2.4, .3, 0, C.cedar);
          P.box('timber', px, y + 2.2, pz, 2.1, .26, .34, 0, C.cedar);
          P.cyl('bronze', px, y + 1.4, pz, .07, .8, C.bronze, { seg: 10 });
          P.beam('bronze', [px - .55, y + 1.85, pz], [px + .55, y + 1.85, pz], .05, C.bronze);
          P.box('wood', px, y + 1.25, pz, 1.0, .14, .62, 0, C.cedar);
          P.box('wood', px, y + .85, pz, 1.2, .04, .7, 0, C.wildSilk);
          /* the type case, and printed sheets of silk paper drying on a cord */
          P.box('wood', x0 + .55, y, cz + .9, .7, 1.0, 1.6, 0, C.cedar);
          P.beam('cable', [x0 + .3, y + 2.5, z1 - .6], [x1 - .4, y + 2.5, z1 - .6], .025, C.cable);
          for (let i = 0; i < 6; i++) P.box('cloth', x0 + .7 + i * .6, y + 2.05, z1 - .6, .42, .45, .02, 0, C.wildSilk);
          if (P.reg) P.reg('the press house (the chapter\'s printing press)', cx, cz, 2.6, y + hh + 1.5); }
        /* the lodestone benchmark in the gate passage: the magnet assayers' compass rose, bronze and jade */
        { const bz = g.z - 1.4, gx = (g.x0 + g.x1) / 2;
          P.cyl('bronze', gx, .12, bz, .62, .03, C.bronze, { seg: 16 }); P.cyl('jade', gx, .15, bz, .42, .02, C.jade, { seg: 16 });
          P.box('verdigris', gx, .17, bz, .08, .015, .76, 0, s('verdigris')); P.box('verdigris', gx, .17, bz, .76, .015, .08, 0, s('verdigris'));
          if (P.reg) P.reg('the lodestone benchmark (a compass rose of bronze and jade)', gx, bz, .7, .3); } }
      /* the upper gallery: cedar posts carrying a terracotta pent roof down from the ranges, dyed spider-silk veils between them */
      if (cutLv == null && two) { const gy = pl + ht.h0, yTop = pl + ht.h0 + ht.h1, yp = yTop - .9;
        for (const sd of [['N', I.z0], ['S', I.z1], ['W', I.x0], ['E', I.x1]]) { const f = sd[0], ax = f === 'N' || f === 'S', a0 = ax ? I.x0 : I.z0, a1 = ax ? I.x1 : I.z1, l = a1 - a0;
          const sg = f === 'N' || f === 'W' ? 1 : -1, line = sd[1] + sg * gal, nb = Math.max(2, Math.round(l / 3.2));
          for (let k = 0; k <= nb; k++) { const a = a0 + l * k / nb; P.box('timber', ax ? a : line, gy, ax ? line : a, .22, yp - gy, .22, 0, C.cedar); }
          P.box('timber', ax ? (a0 + a1) / 2 : line, yp, ax ? line : (a0 + a1) / 2, ax ? l : .24, .24, ax ? .24 : l, 0, C.cedarDk);
          /* the pent roof: a slab from the range's wall head over the post line */
          const hiA = sd[1] - sg * .05, loA = line + sg * .45, yHi = yTop - .05, yLo = yp + .16, m = (a0 + a1) / 2;
          if (ax) F.beam(m, yHi, hiA + oz, m, yLo, loA + oz, l + .6, .1, KOR.terracotta[0], KF.terracotta);
          else F.beam(hiA, yHi, m + oz, loA, yLo, m + oz, .1, l + .6, KOR.terracotta[0], KF.terracotta);
          P.box('lacquer', ax ? m : loA + sg * .02, yLo - .16, ax ? loA + sg * .02 : m, ax ? l + .6 : .08, .16, ax ? .08 : l + .6, 0, C.lacquer);
          for (let k = 0; k < nb; k++) { if (k % 2) continue; const a = a0 + l * (k + .5) / nb, bw = l / nb - .5;
            P.box('cloth', ax ? a : line + sg * .14, gy + 1.05, ax ? line + sg * .14 : a, ax ? bw : .03, yp - gy - 1.1, ax ? .03 : bw, 0, C.silk[(k / 2) % 4]); } } }
    }
  };
}

/* the chapter: core/hall's record made once (node HM-14, seed 39761), each variant one view of it */
const SH_CHAPTER_H = SHHALL.hall({ node: 'HM-14', seed: 39761 }), SH_CHAPTER_FOOT = KHALL.chapterFoot(SH_CHAPTER_H), SH_CHAPTER_CUTS = [null, 'ground', 'upper'];
ASSET({
  key: 'sh_order_chapter',
  name: 'The Order\'s chapterhouse at Silkhead (HM-14, the large northern house)',
  culture: 'korona',
  job: 'scholarship',
  family: 'chapter',
  types: ['civic', 'religious'],
  districts: ['silkhead', 'KH6'],
  wealth: [0.6, 0.9],
  w: SH_CHAPTER_FOOT.w, d: SH_CHAPTER_FOOT.d, h: SH_CHAPTER_FOOT.h,
  variants: 3,
  variantNames: ['whole', 'ground cut', 'upper cut'],
  build: function (F) {
    hccDraw(F, SHHALL, SH_CHAPTER_H, shChapterDress(F, SH_CHAPTER_FOOT.oz, SH_CHAPTER_H), { cut: SH_CHAPTER_CUTS[F.variant % 3] });
  }
});
