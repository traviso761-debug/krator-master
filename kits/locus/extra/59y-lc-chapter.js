/* ============================== THE ORDER'S CELL AT LOCUS, the Yuni desk (HM-08b) ==============================
   [draw] Step C3 of core/hall/PLAN-CHAPTERHOUSES.md: core/hall's record (KHALL.chapter at rank 'cell': six monks, one storey, the
   drum their reading room, no whisper cell: the cells have none) drawn by KHALL.drawChapter through the Yuni engine's frame on
   LOCUS'S FORK (kits/yuni/extra/59w, the adapter, read in place) in Locus's dress: "Yuni's form in the Abyss's pastel limewash on
   piles over the delta; the spire clad in tin mirror; canvas shades over the court". The whole house stands on a timber deck on
   piles (the adapter's lift); flat roofs behind a low parapet, the walls in the Abyss's blush limewash and the parapets in its other
   washes (mint, sky, cream), the drum in cream wash under the Order's terracotta cone, the tower a battered Yuni spire sheathed in tin plate, canvas
   shades on poles over the court's corners. Its own room is the instrument room it shares with the Geomancers' chapterhouse next
   door. The asset is in the sub-kit 'locus-chapter' (the chapters page, build.py --chapters); the record's seed 39121. */
reseed(591201);
var LC_WASH = [0xe9cfc6, 0xcfe3d6, 0xcfdcea, 0xeee3c8];
function lcChapterDress(F, oz, H, lift){
  var Cp=H.frame.chapter, tin=0xc9cdd2, pile=0x5a4632, deck=0x8a6a48, ri=0;
  return {
    fam:Object.assign({}, YCH_FAM, { wall:'plaster', plinth:'timber', roof:'plaster' }),
    cols:function(){ return { wall:LC_WASH[0], inner:0xf0e8d8, stone:0x8a8478, dark:0x4a3a2a, tim:0x7a5a3a, band:0xb8b0a0, white:0xf4f0e6, roof:LC_WASH[3] }; },
    drumMat:'wall', drumWall:0xf2ead8,
    /* each range its own wash; a flat roof behind a low parapet */
    roof:function(g, y, P){ var w=g.x1-g.x0, d=g.z1-g.z0, cx=(g.x0+g.x1)/2, cz=(g.z0+g.z1)/2, c=LC_WASH[1+(ri++)%(LC_WASH.length-1)], t=.24;   /* the parapets in the other washes */
      P.box('wall', cx, y, cz, w-.05, .12, d-.05, 0, 0xd8d0c0);
      P.box('wall', cx, y, g.z0+t/2, w, .5, t, 0, c); P.box('wall', cx, y, g.z1-t/2, w, .5, t, 0, c);
      P.box('wall', g.x0+t/2, y, cz, t, .5, d-2*t, 0, c); P.box('wall', g.x1-t/2, y, cz, t, .5, d-2*t, 0, c); },
    /* the spire sheathed in tin: battered stages of tin plate, a tin cap on which the Order's bell frame stands */
    tower:function(t, P){ var tx=(t.x0+t.x1)/2, tz=(t.z0+t.z1)/2, tw=t.x1-t.x0, pl=H.frame.heights.plinth, Ht=t.h-pl, fr=[.4,.3,.3], wf=[1,.86,.74], y=pl;
      for(var k=0;k<3;k++){ var h=Ht*fr[k], w=tw*wf[k]; P.box('metal', tx, y, tz, w, h, w, 0, tin); P.box('metal', tx, y+h-.12, tz, w+.16, .12, w+.16, 0, 0xb8bcc2); y+=h; } },
    /* the deck on its piles; canvas shades on poles over the court's corners */
    court:function(Fr, P, col, H2, cutLv){ var I=Cp.inner, c=Fr.court, gal=Fr.gallery?Fr.gallery.w:2.2, x0=c.x0, x1=c.x1,
        zs=Fr.ranges.map(function(g){ return g.z0; }).concat([c.z0]), z0=Math.min.apply(null,zs)-.6, z1=c.z1+.6;
      P.box('wood', (x0+x1)/2, -.25, (z0+z1)/2, x1-x0+1.2, .25, z1-z0, 0, deck);
      for(var x=x0;x<=x1+.01;x+=3) for(var z=z0+.3;z<=z1-.3+.01;z+=3) P.box('wood', x, -lift, z, .32, lift-.25, .32, 0, pile);
      if(cutLv==null){ var hx=(I.x1-I.x0)/2, hz=(I.z1-I.z0)/2, s=Math.min(3.6, Math.min(hx,hz)-gal-.6-(Cp.drum.r+1)/Math.SQRT2);
        if(s>=1.4) [-1,1].forEach(function(sx){ [-1,1].forEach(function(sz){ var cx=sx*(hx-gal-.4-s/2), cz=I.cz+sz*(hz-gal-.4-s/2), y=Fr.heights.plinth+2.6;
          P.box('cloth', cx, y, cz, s, .04, s, 0, sx*sz>0?0xf0e8d8:0xd8a86a);
          [-1,1].forEach(function(px){ [-1,1].forEach(function(pz){ P.box('timber', cx+px*s/2, Fr.heights.plinth*.6, cz+pz*s/2, .08, y-Fr.heights.plinth*.6, .08, 0, pile); }); }); }); }); } }
  }; }
(function(){
  var lift=1.6, H=YUHALL.hall({ node:'HM-08b', seed:39121 }), ft=ychFoot(H), cuts=[null,'ground'];
  if(typeof BUILDING_TAGS!=='undefined') BUILDING_TAGS.lc_order_cell=['order', ['civic','religious']];
  ASSET({ key:'lc_order_cell', name:"The Order's cell at Locus (the Yuni desk)", kit:'locus-chapter', group:'chapter', family:'chapter', culture:'order', types:['civic','religious'], districts:['civic'],
    wealth:[0.5,0.7], w:ft.w, d:ft.d, h:ft.h+lift, variants:cuts.length, variantNames:['whole','ground cut'],
    build:function(F){ ychDraw(F, YUHALL, H, lcChapterDress(F, ft.oz, H, lift), { cut:cuts[F.variant%cuts.length], lift:lift }); } });
})();
