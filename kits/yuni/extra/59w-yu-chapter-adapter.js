/* ============================== THE ORDER'S CHAPTERHOUSE ON THE YUNI ENGINE: the adapter ==============================
   [draw] Step C3 of core/hall/PLAN-CHAPTERHOUSES.md (the owner, 2026-12-07: "do yuni engine chapters"). core/hall's
   KHALL.drawChapter (80-core-hall-chapter-draw.js) draws a chapter through an adapter; this is the adapter for the Yuni engine's
   asset frame F (settlements/yuni/src/53-assets.js, and Locus's fork, which carries the same F), so Yuni's, Ostrukh's and Locus's
   chapters are core/hall's record drawn with the Yuni lineage's own primitives, families and fixtures (F.window, F.door: core/door).
     ychDraw(F, E, H, D, o)   draw the chapter H of spec E in the dress D (KHALL.drawChapter's dress; its hooks may use F and
                              ychP's P) at the asset frame F; o.cut 'ground' | 'upper'. Returns the drawing's record.
     ychP(F, oz, fam, lift)   the adapter: core/hall's materials to the engine's families (fam: a dress's own map); oz shifts the
                              chapter's own z so its footprint is centred on the asset's origin (an ASSET's footprint is centred);
                              lift raises the whole chapter (o.lift of ychDraw: Locus on its piles; the dress draws what holds it up)
     ychFoot(H)               the record's footprint {w, d, h, oz}: an ASSET's w, d, h
   The cut's catalog pieces (the Order's Oidong pieces) go to VNH_FURN in the world's frame and the record to VNH_SITES, the names
   the Vernacular's halls use, so the halls' checks (kits/iziz-vernacular/hall_verify.py) and the furnishing pass (59z here) read
   them unchanged. YUHALL is Yuni's spec on core/hall. */
var VNH_SITES = [], VNH_FURN = [];
var YUHALL = KHALL.spec({ name:'YUHALL', kitId:'yuni-hall', idPrefix:'yuhall-', idHead:'yu.', culture:'yuni', reuse:false,
  parts:{ 'gate.arch':{ name:'parabolic arch between mosaic pylons' }, 'crown.roof':{ name:'banco parapet over the gate' }, 'band.rich':{ name:'toron rows under the parapet' },
          'band.paint':{ name:'lime band' }, 'win.wide':{ name:'small deep window under a relief hood' } },
  emblem:{ order:0x2a56a8 }, pieces:{} });
/* the page wraps its code in BUILD(): the halls' checks read these two from the window */
if(typeof window!=='undefined'){ window.YUHALL=YUHALL; window.VNH_SITES=VNH_SITES; }
var YCH_FAM = { wall:'adobe', inner:'plaster', plinth:'adobe', stone:'relief', wood:'timber', timber:'timber', plaster:'plaster', cloth:'cloth',
  metal:'iron', bronze:'metal', glass:'glass', water:'glass', tile:'tile', roof:'adobe', earth:'adobe' };
function ychFoot(H){ var F=H.frame, zs=F.ranges.map(function(g){ return g.z0; }).concat([F.court.z0]), z0=Math.min.apply(null,zs), z1=F.court.z1;
  var xs=F.ranges.map(function(g){ return Math.max(Math.abs(g.x0),Math.abs(g.x1)); }).concat([Math.abs(F.court.x0),Math.abs(F.court.x1)]), hx=Math.max.apply(null,xs);
  return { w:Math.ceil(hx*2+2), d:Math.ceil(z1-z0+2), h:Math.ceil(F.chapter.tower.h+6), oz:-(z0+z1)/2 }; }
function ychP(F, oz, fam, lift){ fam=fam||YCH_FAM; lift=lift||0; var f=function(m){ return fam[m]||'adobe'; };
  return {
    box:function(m,x,y,z,w,h,d,ry,c){ F.box(x,y+lift,z+oz,w,h,d,ry||0,c,f(m)); },
    cyl:function(m,x,y,z,r,h,c,o){ o=o||{};
      if(o.open){ var n=o.seg||36, t=Math.max(.08,Math.min(.18,r*.04)); for(var k=0;k<n;k++){ var a=(k+.5)/n*Math.PI*2;   /* no caps: a ring of staves */
        F.box(x+Math.sin(a)*(r-t/2),y+lift,z+oz+Math.cos(a)*(r-t/2),2*Math.PI*r/n+.02,h,t,a,c,f(m)); } return; }
      F.cyl(x,y+lift,z+oz,r,h,0,c,f(m)); },
    cone:function(m,x,y,z,r,h,c){ F.cone(x,y+lift,z+oz,r,h,0,c,f(m)); },
    ball:function(m,x,y,z,r,c){ F.ball(x,y+lift,z+oz,r,c,f(m)); },
    beam:function(m,a,b,w,c){ F.beam(a[0],a[1]+lift,a[2]+oz,b[0],b[1]+lift,b[2]+oz,w,w,c,f(m)); },
    disc:function(m,x,y,z,ry,r,t,c){ F.disc(x,y+lift,z+oz,Math.sin(ry),Math.cos(ry),r,t,c,f(m)); },
    window:function(x,y,z,ry,w,h){ F.window(x,y+lift+h/2,z+oz,Math.sin(ry),Math.cos(ry),w,h); },
    door:function(x,y,z,ry,w,h,c){ F.door(x,z+oz,Math.sin(ry),Math.cos(ry),w,h,null,y+lift); }
  }; }
function ychDraw(F, E, H, D, o){ o=o||{}; var ft=ychFoot(H), cut=o.cut||null, Hc=cut?Object.assign({},H,{ id:H.id+'.'+cut }):H, L=E.layout(H);
  var lift=o.lift||0, P=ychP(F, ft.oz, D.fam, lift), out=KHALL.drawChapter(H, L, P, D, { cut:cut }), site={ id:Hc.id, H:Hc, cut:cut, pieces:0, layout:L };
  for(var i=0;i<out.pieces.length;i++){ var p=out.pieces[i], q=F.p(p.x, p.z+ft.oz);
    VNH_FURN.push({ key:p.key, layer:'hall', x:q[0], z:q[1], ry:p.ry+F.ry, floorY:F.y+lift+p.y, ceilingY:F.y+lift+p.ceiling, hall:Hc.id }); site.pieces++; }
  VNH_SITES.push(site); return out; }
