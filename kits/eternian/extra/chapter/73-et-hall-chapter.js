// prefix: et
/* ================================================================= THE ORDER'S CHAPTERHOUSE AT LUX (HM-16)
   [draw] core/hall/PLAN-CHAPTERHOUSES.md, the row HM-16: "keep et_historians_house and give it the walled court: inward,
   Censorate-watched: Eternian stone, the Order's forms muted (the gate's curve and the drum only, no band), no tower; the console
   behind a false wall"; its own room the bricked cellar.
   core/hall's record (KHALL.chapter, node HM-16; seed 39311) drawn by KHALL.drawChapter (core/hall 80) through the core/engine
   adapter (core/hall/host/90, hceDraw) in Lux's dress, muted: D.noTower (the whisper cell sealed in a plain block of the back
   range's height, no bell frame), D.noBand (no blue-and-white band on the galleries or round the drum), D.noGlyphs (no glyph
   panels, banners or blue plaques: the gate keeps its parabolic curve between dark stone pylons, and its bronze boss; the pool a
   grey stone basin, not the Order's blue tile).
   Eternian stone: dressed block walls on dark stone plinths, grey tile hips with their rolls (etHip) on the ranges, lancets
   (etLancet) for the windows; the drum in the pale brick of the Historians' house under a grey tile cone and lantern. The
   Censorate watches from a stone sentry box outside the gate. et_historians_house (src/63-et-faith.js) is unchanged and stays on
   the kit's sheet: this is the full chapter record the plan's walled court round it amounts to (kits/eternian/README.md).
   ETHALL is the kit's spec on core/hall. The def is on the chapters page only (build.py --chapters:
   dist/eternian-chapters.html). Variants: 0 whole, 1 ground cut, 2 upper cut. */
const ETHALL = KHALL.spec({ name:'ETHALL', kitId:'eternian-hall', idPrefix:'ethall-', idHead:'et.', culture:'eternian', reuse:false,
  parts:{ 'gate.arch':{ name:'parabolic arch between dark stone pylons, unmarked' }, 'win.wide':{ name:'lancet in a stone frame' } },
  emblem:{ order:0x2a56a8 }, pieces:{} });
if (typeof window !== 'undefined') window.ETHALL = ETHALL;
/* Lux's dress for KHALL.drawChapter; oz is hceDraw's (the record's z shift) */
function etHcDress(H, oz) {
  const Fr = H.frame, tile = P('tile');
  const at = (x, y, z, ry, fn) => W(x, y, z + oz, ry, fn);
  return {
    mk:{ wall:'block', inner:'lime', plinth:'stone', stone:'stone', wood:'timber', timber:'timber', plaster:'lime', cloth:'flag', metal:'iron',
         bronze:'bronze', glass:'glass', water:'water', tile:'tile', roof:'tile', earth:'earth', brick:'brick' },
    cols:() => ({ wall:0xd4ccb8, inner:0xe8e2d4, stone:0x8e8a82, dark:0x4a4a50, tim:0x6a5038, band:0xc8c0ae, white:0xece6d8, roof:0x6a6e72 }),
    noTower:true, noBand:true, noGlyphs:true,
    drumMat:'brick', drumWall:0xd9cdb4, cone:0x6a6e72, pylon:0x6e6e74,
    /* the pool a grey stone basin of dark water: the Order's blue tile is not shown at Lux */
    pool:(p, A) => { A.cyl('stone', p.x, 0, p.z, p.r + .35, .4, 0x8e8a82, { seg:40 }); A.cyl('water', p.x, .02, p.z, p.r, .4, ET_WATER, { seg:40 }); },
    /* every range under a grey tile hip with its rolls */
    roof:(g, y) => { const w = g.x1 - g.x0, d = g.z1 - g.z0;
      at((g.x0 + g.x1) / 2, y, (g.z0 + g.z1) / 2, 0, () => etHip(w, d, 0, Math.max(1.6, Math.min(w, d) * .34), { mk:'tile', col:tile, ribs:.35, ov:.45 })); },
    /* a lancet in its stone frame, glazed, for every window of the ranges */
    win:(x, y, z, ry, w, h) => at(x, y, z, ry, () => { etLancet(0, 0, 0, w * .85, h * 1.4, { light:'glass' }); windowAt(0, 0, .02, 0, w * .85, h * 1.4, 0); }),
    /* the Censorate's sentry box outside the gate, its slit on the gate */
    court:(F, A, col, H2, cutLv) => { if (cutLv != null && cutLv !== 0) return; const g = F.gate, z = F.court.z1 + 1.5, x = g.x1 + 4.2;
      A.box('plinth', x, 0, z, 2.3, .3, 2.3, 0, 0x4a4a50); A.box('wall', x, .3, z, 1.9, 2.5, 1.9, 0, col.wall);
      A.box('glass', x - .96, 1.5, z, .04, .5, .14, 0, 0x1c2a3a);
      at(x, 2.8, z, 0, () => etHip(2.0, 2.0, 0, .8, { mk:'tile', col:tile, ov:.25 })); }
  };
}
(function () {
  const H = ETHALL.hall({ node:'HM-16', seed:39311 }), ft = KHALL.chapterFoot(H), cuts = [null, 'ground', 'upper'];
  defBuilding({ key:'et_hall_chapter', name:'Order of Historians chapterhouse at Lux', seed:39301, cut:false, w:ft.w + 2, d:ft.d + 6, h:ft.h, budget:600000,
    tags:{ types:['religious'], wealth:'middle', style:'ministry' },
    front:{ x:0, z:H.frame.court.z1 + ft.oz, yaw:0 },
    note:'the Order of Historians at Lux (HM-16): core/hall\'s chapter muted, in Eternian stone and grey tile; no tower, no band, the gate\'s curve and the drum kept; the console sealed behind a false wall; the Censorate\'s sentry box at the gate; variants: whole, ground cut, upper cut',
    build(o) { hceDraw(ETHALL, H, etHcDress(H, ft.oz), { cut:cuts[(o.v | 0) % cuts.length] }); } });
})();
