// prefix: is
/* ================================================================= THE ORDER'S CHAPTERHOUSE AT KAUTOA (HM-12)
   [draw] core/hall/PLAN-CHAPTERHOUSES.md, the row HM-12: "Sumba: the drum hall's cone becomes the spire roof over a thatch skirt
   (the one place the cone gives way: the spire is the mast); on piles; carved ancestor-free posts; woven walls on the
   galleries"; its own room the chroniclers' room for Region 87 (they go radio-free into the Beast Rider lands).
   core/hall's record (KHALL.chapter, node HM-12; seed 39211) drawn by KHALL.drawChapter (core/hall 80) through the core/engine
   adapter (core/hall/host/90, hceDraw) in Kautoa's dress, with this kit's own helpers:
     the whole house on a plank deck on a grid of piles (o.lift 1.8 m), a flight up to the gate between two carved posts
     (geometric bands, lozenges and the white moon: no ancestor figures);
     bamboo walls, golden grass thatch hips (isHip) on every range;
     the drum under a Sumba spire (isSpire): a skirt that drops past the wall head, then the tall tower of thatch to its short
     ridge, and out of the ridge the mast (the aerial, an iron rod with a brass ball: the lightning rod a visitor sees);
     the tower over the whisper cell a timber tower with a thatch skirt round its waist and a thatch cap over the Order's bell;
     woven panels (patWeave) on the upper galleries' fronts round the court.
   ISHALL is the kit's spec on core/hall (KHALL.spec on KMODHOUSE). The def is on the chapters page only
   (build.py --chapters: dist/islanders-chapters.html); the kit's sheet is unchanged. Variants: 0 whole, 1 ground cut,
   2 upper cut (the cut storey's rooms opened and furnished with the Order's Oidong pieces). */
const ISHALL = KHALL.spec({ name:'ISHALL', kitId:'islanders-hall', idPrefix:'ishall-', idHead:'is.', culture:'islander', reuse:false,
  parts:{ 'gate.arch':{ name:'parabolic arch between carved pylons, up a flight from the street' }, 'crown.roof':{ name:'thatch hip over the gate' },
          'band.paint':{ name:'woven panel band' }, 'win.wide':{ name:'window with bamboo shutters' } },
  emblem:{ order:0x2a56a8 }, pieces:{} });
if (typeof window !== 'undefined') window.ISHALL = ISHALL;
/* a carved post with no ancestor on it: painted rings, lozenge studs between them, the white moon on its top */
function isHcPost(x, y, z, h, r) {
  const c = P('carvN');
  W(x, y, z, 0, () => { cyl('carved', 0, 0, 0, r, h, c, 10);
    const n = Math.max(2, Math.floor(h / .7));
    for (let k = 1; k < n; k++) { const yy = k * h / n;
      cyl('plain', 0, yy - .04, 0, r * 1.06, .08, P(k % 2 ? 'red' : 'black'), 10);
      for (let j = 0; j < 4; j++) { const a = j * PI / 2 + (k % 2) * PI / 4;
        box('plain', Math.sin(a) * r * .97, yy + h / n * .32, Math.cos(a) * r * .97, r * .34, r * .34, .05, P(k % 3 ? 'white' : 'ochre'), a, 0, PI / 4); } }
    cyl('carved', 0, h, 0, r * 1.15, .12, c, 10);
    isMoonDisc(0, h + .12 + r * 1.25, 0, 0, r * 1.25); });
}
/* Kautoa's dress for KHALL.drawChapter; oz and lift are hceDraw's (the record's z shift, the deck's height) */
function isHcDress(H, oz, lift) {
  const Fr = H.frame, Cp = Fr.chapter, ht = Fr.heights, pl = ht.plinth, thatch = P('thatchE');
  const at = (x, y, z, fn) => W(x, y + lift, z + oz, 0, fn);   /* the kit's helpers draw in the record's frame, raised on the deck */
  return {
    mk:{ wall:'bamboo', inner:'mat', plinth:'coral', stone:'coral', wood:'planks', timber:'wood', plaster:'plain', cloth:'tapa', metal:'iron',
         bronze:'brass', glass:'glass', water:'water', tile:'thatchR', roof:'thatchR', earth:'earth', weave:'patWeave' },
    cols:() => ({ wall:0xc8b080, inner:0xd8c49a, stone:0xd8ccb4, dark:0x3a2a20, tim:0x7a5a3a, band:0xc08a30, white:0xece4d0, roof:0xc8b080 }),
    drumMat:'wall', drumWall:0xbca474,
    /* every range under a golden grass hip, its ridge along the range's length */
    roof:(g, y) => { const w = g.x1 - g.x0, d = g.z1 - g.z0, hw = w / 2 + .9, hd = d / 2 + .9, lx = w >= d, rise = Math.max(2.2, Math.min(w, d) * .5);
      at((g.x0 + g.x1) / 2, y - .25, (g.z0 + g.z1) / 2, () => isHip({ hw, hd, eaveY:0, topY:rise, topS:lx ? Math.max(.05, 1 - hd / hw * .96) : .03,
        topS2:lx ? .03 : Math.max(.05, 1 - hw / hd * .96), mk:'thatchR', col:thatch, th:.3 })); },
    /* a window with its bamboo shutters thrown open either side */
    win:(x, y, z, ry, w, h, A) => { A.window(x, y, z, ry, w, h); const s = Math.sin(ry), q = Math.cos(ry);
      for (const sg of [-1, 1]) { const off = sg * (w * .75 + .04); A.box('wood', x + q * off + s * .07, y, z - s * off + q * .07, w / 2, h, .04, ry, 0xbca474); } },
    /* the drum's Sumba spire: the skirt drops past the wall head, the tower of thatch rises to its short ridge; the mast out of it */
    drumRoof:(dr, y) => { const R = dr.r + 1.3, Ht = Math.max(8.5, dr.cone * 1.8);
      at(dr.x, y, dr.z, () => { const S = isSpire({ hw:R, hd:R, sq:2.6, prof:[[1, 1, -.6], [.62, .62, 1.0], [.42, .42, 1.6], [.36, .36, 1.6 + Ht * .45], [.22, .2, 1.6 + Ht * .85], [.12, .05, 1.6 + Ht]],
          mk:'thatchR', col:thatch, th:.34, nu:48, sub:3 });
        cyl('iron', 0, S.top + .1, 0, .04, 3.2, 0x5a5a5a, 6); sph('brass', 0, S.top + 3.35, 0, .11, P('brass')); }); },
    /* the tower over the whisper cell: timber posts and bamboo walls, a thatch skirt at its waist, a deck under the Order's bell
       and a thatch cap over it (the aerial rising through the cap is the finial) */
    tower:(t, A, col) => { const tx = (t.x0 + t.x1) / 2, tz = (t.z0 + t.z1) / 2, tw = t.x1 - t.x0, yS = pl + ht.h0 + (Fr.storeys > 1 ? ht.h1 : 0);
      A.box('wall', tx, pl, tz, tw - .4, t.h - pl, tw - .4, 0, col.wall);
      for (const s of [-1, 1]) for (const u of [-1, 1]) A.box('timber', tx + s * (tw / 2 - .2), pl, tz + u * (tw / 2 - .2), .36, t.h - pl, .36, 0, col.dark);
      at(tx, yS, tz, () => isSpire({ hw:tw / 2 + 1.1, hd:tw / 2 + 1.1, sq:8, prof:[[1, 1, -.5], [.7, .7, 1.1]], cap:false, mk:'thatchR', col:thatch, th:.3, nu:32, sub:2 }));
      A.box('wood', tx, t.h - .2, tz, tw + .2, .2, tw + .2, 0, col.tim);
      at(tx, t.h + .1 + 1.98, tz, () => isHip({ hw:tw * .45, hd:tw * .45, eaveY:0, topY:1.6, topS:.04, topS2:.04, cap:false, mk:'thatchR', col:thatch, th:.22 })); },
    /* the deck on its piles, the flight up to the gate between the carved posts, the woven panels on the upper galleries */
    court:(F, A, col, H2, cutLv) => { const c = F.court, I = Cp.inner, gal = F.gallery ? F.gallery.w : 2.2, pas = Cp.passage, g = F.gate, gx = (g.x0 + g.x1) / 2;
      const x0 = Math.min.apply(null, F.ranges.map(r => r.x0).concat([c.x0])) - .4, x1 = Math.max.apply(null, F.ranges.map(r => r.x1).concat([c.x1])) + .4;
      const z0 = Math.min.apply(null, F.ranges.map(r => r.z0).concat([c.z0])) - .4, z1 = c.z1 + .4;
      W(0, 0, oz, 0, () => {
        isPiles(isSpan(x0 + .3, x1 - .3, Math.max(2, Math.round((x1 - x0) / 3) + 1)), isSpan(z0 + .3, z1 - .3, Math.max(2, Math.round((z1 - z0) / 3) + 1)), lift - IS_T,
          { r:.17, mk:'wood', col:P('wood'), beamY:lift * .45 });
        isDeck(x1 - x0, z1 - z0, lift, { x:(x0 + x1) / 2, z:(z0 + z1) / 2, col:P('planks') });
        if (cutLv == null || cutLv === 0) { const run = isStair(gx, z1, 0, 0, lift, 2.6);
          for (const s of [-1, 1]) isHcPost(gx + s * 1.9, 0, z1 + run * .55, lift + 3.0, .2); } });
      if (cutLv !== 0 && F.storeys > 1) { const gy = pl + ht.h0;
        for (const s of [['N', I.z0], ['S', I.z1], ['W', I.x0], ['E', I.x1]]) { const f = s[0], ax = f === 'N' || f === 'S', a0 = ax ? I.x0 : I.z0, a1 = ax ? I.x1 : I.z1;
          const line = s[1] + (f === 'N' || f === 'W' ? gal : -gal), segs = f === 'S' ? [[a0, -pas.x1], [pas.x1, a1]] : [[a0, a1]];
          for (const q of segs) { const l = q[1] - q[0] - .5, m = (q[0] + q[1]) / 2; if (l <= .2) continue;
            A.box('weave', ax ? m : line, gy + .02, ax ? line : m, ax ? l : .05, .84, ax ? .05 : l, 0, 0xffffff); } } } }
  };
}
(function () {
  const lift = 1.8, H = ISHALL.hall({ node:'HM-12', seed:39211 }), ft = KHALL.chapterFoot(H), cuts = [null, 'ground', 'upper'];
  const zFront = H.frame.court.z1 + ft.oz + .4 + 2.6;   /* the foot of the flight up to the gate */
  defBuilding({ key:'ie-order-chapter', name:'Order of Historians chapterhouse at Kautoa', seed:39201, w:ft.w + 2, d:ft.d + 6, h:ft.h + lift + 4, budget:900000,
    tags:{ types:['civic', 'religious'], wealth:'rich', style:'east', role:'chapterhouse of the Order of Historians' },
    front:{ x:0, z:zFront, yaw:0 },
    note:'the Order of Historians at Kautoa (HM-12): core/hall\'s chapter on piles in Kautoa\'s dress; the drum under a Sumba spire that is the mast; variants: whole, ground cut, upper cut',
    build(o) { hceDraw(ISHALL, H, isHcDress(H, ft.oz, lift), { cut:cuts[(o.v | 0) % cuts.length], lift }); } });
})();
