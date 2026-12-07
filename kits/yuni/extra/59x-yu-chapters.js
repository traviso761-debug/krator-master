/* ============================== THE ORDER'S CHAPTERHOUSES ON THE YUNI ENGINE: Yuni (HM-08) and Ostrukh (HM-07) ==============================
   [draw] Step C3 of core/hall/PLAN-CHAPTERHOUSES.md. The record is core/hall's (KHALL.chapter, frame 'chapter'), drawn by
   KHALL.drawChapter through the Yuni engine's frame (59w, ychDraw) in YUNI'S DRESS: the chapterhouse at Yuni is the original
   ("the chapterhouses at Yuni, Iziz, Dalab, Ys and Verge are one building"), and this is it generated: battered banco walls in
   the valley's adobe, flat roofs behind parapets with pinnacle-buttresses rising past them (gilt balls on the corners), toron rows
   under the parapets and at the floor line, trencadis mosaic on the gate's pylons, Gaudi wrought-iron rails on the gallery deck,
   the drum in banco under the Order's terracotta cone, and the tower a Sankore spire: battered banco stages bristling with torons,
   the Order's bell frame on its top. Ostrukh (the backdoor priory on the mule trail, 18 monks) is the same dress on one storey;
   its Xanadu terraces are its site's (C5), not drawn here.
   Each asset's variants are the chapter whole, cut at the ground and (Yuni) cut at the upper storey: the cuts open the rooms and
   the cut drum, the whisper cell under the spire stays shut. Seeds: the records 39101 (Yuni), 39111 (Ostrukh). */
reseed(591001);
function yuChapterDress(F, oz, H){
  var Cp=H.frame.chapter, pas=Cp.passage, wall=F.pick(ADOBEC), dark=shade(wall,-0.16), gilt=Array.isArray(BRASSC)?BRASSC[0]:BRASSC;
  var face=function(g){ return g.id==='front'?'S':g.id==='left'?'W':g.id==='right'?'E':g.id==='back'?'N':g.id==='ward'?'E':null; };
  /* points along a range's outer face every `step` metres (the front's passage left clear): [x, z, nx, nz] */
  var along=function(g, step, inset){ var f=face(g); if(!f) return []; var ax=(f==='N'||f==='S'), a0=ax?g.x0:g.z0, a1=ax?g.x1:g.z1, n=step==='windows'?Math.max(1,Math.floor((a1-a0)/3.4)):Math.max(1,Math.round((a1-a0)/step)), out=[];   /* 'windows': the drawer's window grid's divisions, so a pier falls between two windows */
    for(var i=0;i<=n;i++){ var a=a0+(a1-a0)*i/n; if(inset && (i===0||i===n)) continue; if(g.id==='front' && Math.abs(a)<pas.x1+.8) continue;
      out.push(ax ? [a, f==='S'?g.z1:g.z0, 0, f==='S'?1:-1] : [f==='E'?g.x1:g.x0, a, f==='E'?1:-1, 0]); }
    return out; };
  return {
    cols:function(){ return { wall:wall, inner:0xe8d6b0, stone:dark, dark:PLANKC[3], tim:TORONC[0], band:dark, white:WHITEC[0], roof:wall }; },
    drumMat:'wall', drumWall:wall,
    /* a flat roof: the deck inside a parapet; the pinnacle-buttresses rise from the ground past it on the outer face */
    roof:function(g, y){ var w=g.x1-g.x0, d=g.z1-g.z0, cx=(g.x0+g.x1)/2, cz=(g.z0+g.z1)/2+oz, t=.32;
      F.box(cx, y, cz, w-.1, .14, d-.1, 0, shade(wall,-0.06), 'adobe');
      F.box(cx, y, g.z0+oz+t/2, w, .8, t, 0, wall, 'adobe'); F.box(cx, y, g.z1+oz-t/2, w, .8, t, 0, wall, 'adobe');
      F.box(g.x0+t/2, y, cz, t, .8, d-2*t, 0, wall, 'adobe'); F.box(g.x1-t/2, y, cz, t, .8, d-2*t, 0, wall, 'adobe');
      along(g, 'windows', false).forEach(function(p, i, all){ var corner=(i===0||i===all.length-1), k=corner?1.15:0.9;
        F.fr5(p[0]+p[2]*.2, 0, p[1]+p[3]*.2+oz, .95*k, y+1.0, .95*k, 0, wall, 'adobe');
        F.cone(p[0]+p[2]*.2, y+.95, p[1]+p[3]*.2+oz, .3*k, 1.15*k, 0, wall, 'adobe');
        if(corner) F.ball(p[0]+p[2]*.2, y+2.25, p[1]+p[3]*.2+oz, .14, gilt, 'metal'); }); },
    /* toron rows: under the parapet and at the floor line between the storeys */
    band:function(g, y){ var H0=H.frame.heights, rows=[y-.55]; if(g.levels.length>1) rows.push(H0.plinth+g.levels[0]-.25);
      rows.forEach(function(ry){ along(g, 1.15, true).forEach(function(p){ F.toron(p[0], ry, p[1]+oz, p[2], p[3], .85); }); }); },
    /* the Sankore spire: battered banco stages, torons on every face, the top square for the Order's bell frame */
    tower:function(t){ var tx=(t.x0+t.x1)/2, tz=(t.z0+t.z1)/2+oz, tw=t.x1-t.x0, pl=H.frame.heights.plinth, Ht=t.h-pl, fr=[.36,.26,.2,.18], wf=[1,.9,.8,.74], y=pl;
      for(var k=0;k<4;k++){ var h=Ht*fr[k], w=tw*wf[k];
        if(k<3) F.fr8(tx, y, tz, w, h, w, 0, wall, 'adobe'); else F.box(tx, y, tz, w, h, w, 0, wall, 'adobe');
        for(var s=0;s<4;s++){ var nx=[0,1,0,-1][s], nz=[1,0,-1,0][s], hw=w*(k<3?.46:.5);
          for(var j=-1;j<=1;j+=2) F.toron(tx+nx*hw+nz*j*w*.22, y+h*.6, tz+nz*hw-nx*j*w*.22, nx, nz, .7); }
        y+=h; }
      F.box(tx, t.h-.12, tz, tw*.8, .12, tw*.8, 0, dark, 'adobe'); },
    /* trencadis on the gate's pylons; Gaudi wrought-iron rails on the gallery deck */
    court:function(Fr, P, col, H2, cutLv){ var g=Fr.gate, gx=(g.x0+g.x1)/2, ph=g.h+1.6;
      if(cutLv==null||cutLv===0) [-1,1].forEach(function(sx){ var px=gx+sx*(g.w/2+.7);
        F.box(px+sx*.72, .5, g.z-.3+oz, .04, ph-1, 1.0, 0, F.pick(MOSBLUEC), 'mosaic');
        F.box(px, ph-.5, g.z-.3+oz, 1.46, .4, 1.26, 0, F.pick(MOSWARMC), 'mosaic'); });
      if(Fr.storeys>1 && cutLv!==0){ var I=Cp.inner, gal=Fr.gallery?Fr.gallery.w:2.2, gy=Fr.heights.plinth+Fr.heights.h0, iron=0x2e2a28;
        [['N',I.z0],['S',I.z1],['W',I.x0],['E',I.x1]].forEach(function(s){ var f=s[0], ax=(f==='N'||f==='S'), a0=ax?I.x0:I.z0, a1=ax?I.x1:I.z1,
            line=s[1]+((f==='N'||f==='W')?gal:-gal)+((f==='N'||f==='W')?-.08:.08), n=Math.round((a1-a0)/.45), prev=null;
          for(var k=0;k<=n;k++){ var a=a0+(a1-a0)*k/n, x=ax?a:line, z=(ax?line:a)+oz;
            F.box(x, gy, z, .04, .86, .04, 0, iron, 'iron');
            var p=[x, gy+.42+.16*Math.sin(k*.9), z]; if(prev) F.beam(prev[0],prev[1],prev[2], p[0],p[1],p[2], .035, .035, iron, 'iron'); prev=p; } }); } }
  }; }
/* the assets: a chapter's record made once, each variant one view of it */
function yuChapterAsset(key, name, node, seed, cuts){
  var H=YUHALL.hall({ node:node, seed:seed }), ft=ychFoot(H);
  if(typeof BUILDING_TAGS!=='undefined') BUILDING_TAGS[key]=['order', ['civic','religious']];
  ASSET({ key:key, name:name, family:'chapter', districts:['civic'], wealth:[0.6,0.8], w:ft.w, d:ft.d, h:ft.h, variants:cuts.length,
    variantNames:cuts.map(function(c){ return c ? c+' cut' : 'whole'; }),
    build:function(F){ ychDraw(F, YUHALL, H, yuChapterDress(F, ft.oz, H), { cut:cuts[F.variant%cuts.length] }); } }); }
yuChapterAsset('yu_order_chapter', "The Order's chapterhouse (the chapter at Yuni)", 'HM-08', 39101, [null,'ground','upper']);
yuChapterAsset('yu_ostrukh_priory', "The Order's priory at Ostrukh-on-Water", 'HM-07', 39111, [null,'ground']);
