/* ================================================================= core/hall 80: an Order chapterhouse drawn through any engine (KHALL.drawChapter)
   [G data]: no three.js, no DOM. Steps C3-C4 of PLAN-CHAPTERHOUSES.md (the owner, 2026-12-07: "do yuni engine chapters and other
   remaining chapters"). kits/iziz-vernacular/extra/87hc (vncDraw) draws a chapter on the Ancients core and the Vernacular helpers;
   the Yuni engine, core/engine and the catalog's asset engine have their own primitives, so this is the same drawing written once
   against an ADAPTER, and each engine gives only the adapter. The Order's parts and colours live here, as in vncDraw.
     KHALL.chapterFoot(H)              {w, d, h, oz}: the footprint, and the z shift that centres it on an engine's origin
     KHALL.drawChapter(H, L, P, D, o)   H a chapter's record (frame 'chapter'), L its layout (spec.layout(H)), P the adapter, D the
                                        host's dress, o {cut: 'ground' | 'upper'}; returns {id, cut, pieces: [catalog pieces of the cut],
                                        blocks, prims}
   Everything is in the chapter's own frame: metres, y up from the ground, +z the street. Colours are hex numbers; materials are
   the names below, which the adapter maps to its engine's families.
     materials  wall, inner, plinth, stone, wood, timber, plaster, cloth, metal, bronze, glass, water, tile, roof, earth
   THE ADAPTER (P): every call is (material, ... , colour); y is a shape's base.
     P.box(m, x, y, z, w, h, d, ry, c)          a box; ry about y
     P.cyl(m, x, y, z, r, h, c, o)              a vertical cylinder; o.open: no caps; o.seg
     P.cone(m, x, y, z, r, h, c)                a vertical cone
     P.ball(m, x, y, z, r, c)                   a sphere centred at (x, y, z)
     P.beam(m, a, b, w, c)                      a square bar from a to b ([x, y, z])
     P.disc(m, x, y, z, ry, r, t, c)            optional: a disc standing in a wall facing ry (a round window's frame); else a thin box
     P.hip(m, x, y, z, w, d, rise, ry, c)       optional: a hipped roof over w x d from y; else three stepped boxes
     P.window(x, y, z, ry, w, h)                optional: a window in a wall facing ry, sill at y; else a dark pane
     P.door(x, y, z, ry, w, h, c)               optional: a door facing ry; else a dark leaf
     P.reg(name, x, z, r, h)                    optional: a named volume (the inspector, core/tags)
   THE DRESS (D): the host's colours and forms; any hook left out takes the Order's default.
     D.cols(H)            {wall, inner, stone, dark, tim, band, white, roof}: hex
     D.roof(g, y, P, col, H)   a range's roof over g ({x0, x1, z0, z1}) from y
     D.win(x, y, z, ry, w, h, P, col, H)   D.door(x, y, z, ry, w, h, P, col, H)   D.band(g, y, P, col, H)
     D.tower(t, P, col, H)     the tower over the whisper cell (t: {x0, x1, z0, z1, h}); the Order's bell frame is drawn on it
     D.drumWall, D.cone, D.pylon (hex), D.drumMat (a material for the drum's wall), D.pool(p, P, col, H), D.court(F, P, col, H, cutLv)
     D.drumRoof(dr, y, P, col, H)   the drum's roof in the host's form instead of the Order's cone and lantern (Kautoa's Sumba spire:
                          PLAN-CHAPTERHOUSES.md question 3); dr the drum {x, z, r, h, cone}, y its wall's top
     D.noTower            the Order's forms muted where the host cannot have a tower (Lux): the whisper cell stays sealed in a
                          plain block, no bell frame
     D.noBand             no blue-and-white band (Lux): none on the galleries, none round the drum
     D.noGlyphs           no glyph panels, banners or blue plaques on the gate, the street wall and the stele (Lux: the gate's curve
                          kept, its bronze boss the only mark)
     D.storey(g, lv, col, H)   optional: {m, c}, the material and colour of range g's storey lv (Silkhead: an ashlar ground storey
                          under a timber one); else 'wall' and col.wall
     D.galMat, D.galCol   optional: the galleries' piers, arches and the beam over them in another material and colour (Silkhead's
                          timber galleries); else 'wall' and col.wall */
(function(root){
 'use strict';
 const K=root.KHALL||(typeof KHALL!=='undefined'?KHALL:null);if(!K)throw new Error('core/hall: 10-core-hall.js first');
 const VNC={blue:0x2a56a8,white:0xf2eee2,tile:0xb8633a,brass:0xb08a3a,glyph:0x7a5c40,saffron:0xe0952a,water:0x3a78a8,dark:0x1c2a3a,tree:0x4a6a3a};
 const RY={N:Math.PI,S:0,E:Math.PI/2,W:-Math.PI/2};
 /* the stand-ins of a layout's blocks: a footprint-sized box of a height and a colour by what it is (the pieces go to the adapter) */
 const BLOCK={seat:[.45,'wood'],bed:[.55,'wood'],bunk:[1.75,'wood'],strongbox:[1,'metal'],paychest:[.7,'wood'],rack:[1.9,'wood'],counter:[1,'wood'],
  desk:[.8,'wood'],scale:[1.5,'metal'],forge:[.9,'stone'],still:[1.4,'bronze'],workbench:[.9,'wood'],stall:[1.4,'wood'],shelf:[1.9,'wood'],
  gun:[1.1,'metal'],wain:[2.2,'wood'],walker:[5,'metal'],hull:[2,'wood'],booth:[2.2,'cloth'],cell:[2.2,'stone'],tent:[2,'cloth'],stack:[1.2,'wood'],
  lane:[.03,'earth'],standard:[2.8,'cloth'],perch:[3,'wood'],hanglamp:[.2,'bronze'],feature:[1.2,'stone']};
 function drawChapter(H,L,P,D,o){o=o||{};D=D||{};
  const F=H.frame;if(!F||F.kind!=='chapter')throw new Error('KHALL.drawChapter: a chapter record (frame chapter) only');
  const Cp=F.chapter,ht=F.heights,pl=ht.plinth,cut=o.cut||null,cutLv=cut==='ground'?0:cut==='upper'?1:null,c=F.court,I=Cp.inner,dr=Cp.drum,pas=Cp.passage;
  const col=Object.assign({wall:0xd8c8a8,inner:0xe6d8bc,stone:0x9a9082,dark:0x4a3a2a,tim:0x7a5a3a,band:0xb08a5a,white:0xf2eee2,roof:0xa85a3a},D.cols?D.cols(H):{});
  const out={id:H.id+(cut?'.'+cut:''),cut,pieces:[],blocks:0,prims:0};
  const n=()=>{out.prims++;};
  const box=(m,x,y,z,w,h,d,ry,cl)=>{if(!(w>0&&h>0&&d>0))return;P.box(m,x,y,z,w,h,d,ry||0,cl);n();};
  const cyl=(m,x,y,z,r,h,cl,oo)=>{P.cyl(m,x,y,z,r,h,cl,oo||{});n();};
  const cone=(m,x,y,z,r,h,cl)=>{P.cone(m,x,y,z,r,h,cl);n();};
  const ball=(m,x,y,z,r,cl)=>{P.ball(m,x,y,z,r,cl);n();};
  const beam=(m,a,b,w,cl)=>{P.beam(m,a,b,w,cl);n();};
  const reg=(name,x,z,r,h)=>{if(P.reg)P.reg(name,x,z,r,h);};
  const disc=(m,x,y,z,ry,r,t,cl)=>{if(P.disc){P.disc(m,x,y,z,ry,r,t,cl);n();}else box(m,x,y-r,z,ry===0||ry===Math.PI?r*2:t,r*2,ry===0||ry===Math.PI?t:r*2,0,cl);};
  const hip=(m,x,y,z,w,d,rise,ry,cl)=>{if(P.hip){P.hip(m,x,y,z,w,d,rise,ry,cl);n();return;}for(let k=0;k<3;k++){const f=1-k*.3;box(m,x,y+k*rise/3,z,w*f,rise/3,d*f,ry,cl);}};
  const win=(x,y,z,ry,w,h)=>{if(D.win)D.win(x,y,z,ry,w,h,P,col,H);else if(P.window){P.window(x,y,z,ry,w,h);n();}else{const s=.06;box('glass',x+Math.sin(ry)*s,y,z+Math.cos(ry)*s,Math.abs(Math.cos(ry))*w+.04,h,Math.abs(Math.sin(ry))*w+.04,0,VNC.dark);}};
  const door=(x,y,z,ry,w,h)=>{if(D.door)D.door(x,y,z,ry,w,h,P,col,H);else if(P.door){P.door(x,y,z,ry,w,h,col.dark);n();}else{const s=.05;box('wood',x+Math.sin(ry)*s,y,z+Math.cos(ry)*s,Math.abs(Math.cos(ry))*w+.04,h,Math.abs(Math.sin(ry))*w+.04,0,col.dark);}};
  /* a parabolic arch in the plane z (ax 'x') or x (ax 'z'), from a0 to a1 along it, rising h from y; bars of width t */
  const parab=(ax,a0,a1,y,pc,h,t,cl,m)=>{const N=12;let prev=null;for(let k=0;k<=N;k++){const u=k/N,a=a0+(a1-a0)*u,yy=y+h*(1-Math.pow(2*u-1,2)),p=ax==='x'?[a,yy,pc]:[pc,yy,a];if(prev)beam(m||'wall',prev,p,t,cl);prev=p;}};
  reg(F.prog.name,0,(c.z1+Math.min.apply(null,F.ranges.map(g=>g.z0)))/2,Math.max(F.span,F.depth)/2,Cp.tower.h);
  /* the ground: the forecourt's paving, the court's paving, its round walk */
  box('stone',(c.x0+c.x1)/2,0,(c.z0+c.z1)/2,c.x1-c.x0,.12,c.z1-c.z0,0,col.stone);
  box('stone',0,0,(I.z0+I.z1)/2,I.x1-I.x0+.2,pl*.6,I.z1-I.z0+.2,0,col.stone);
  cyl('plaster',0,pl*.6,I.cz,I.r,.05,VNC.white);cyl('stone',0,pl*.6+.01,I.cz,dr.r+2.4,.05,col.stone);
  /* the ranges, a storey a block (the front range parted at the inner passage), or opened by the cut */
  const yTop=g=>pl+g.levels.reduce((a,b)=>a+b,0);
  for(const g of F.ranges){if(g.id==='drum'||g.id==='tower')continue;const w=g.x1-g.x0,d=g.z1-g.z0,cx=(g.x0+g.x1)/2,gz=(g.z0+g.z1)/2;
   box('plinth',cx,0,gz,w+.3,pl,d+.3,0,col.stone);
   const block=(y,h,lv)=>{const sm=D.storey?D.storey(g,lv,col,H)||{}:{},bm=sm.m||'wall',bc=sm.c==null?col.wall:sm.c;
    if(g.id==='front'){box(bm,(g.x0+pas.x0)/2,y,gz,pas.x0-g.x0,h,d,0,bc);box(bm,(pas.x1+g.x1)/2,y,gz,g.x1-pas.x1,h,d,0,bc);
     if(y>pl+.01)box(bm,0,y,gz,pas.x1-pas.x0,h,d,0,bc);else box(bm,0,y+3.2,gz,pas.x1-pas.x0,h-3.2,d,0,bc);}else box(bm,cx,y,gz,w,h,d,0,bc);};
   let y=pl,roofed=true;
   for(let lv=0;lv<g.levels.length;lv++){const h=g.levels[lv];
    if(cutLv==null||lv<cutLv)block(y,h,lv);else if(lv===cutLv){for(const q of F.rooms.filter(r=>r.range===g.id&&r.level===lv))room(q);roofed=false;}
    y+=h;}
   if(cutLv!=null&&cutLv>=g.levels.length)roofed=true;if(!roofed)continue;
   if(D.roof)D.roof(g,yTop(g),P,col,H);else{const lx=w>=d;hip('roof',cx,yTop(g),gz,lx?w+1.2:d+1.2,lx?d+1.2:w+1.2,Math.max(1.4,Math.min(w,d)*.3),lx?0:Math.PI/2,col.roof);}
   if(cutLv!=null)continue;
   if(D.band)D.band(g,yTop(g),P,col,H);
   const outs=g.id==='front'?['S']:g.id==='left'?['W']:g.id==='right'?['E']:g.id==='back'?['N']:g.id==='ward'?['E']:[];
   let yy=pl;for(let lv=0;lv<g.levels.length;lv++){for(const f of outs){const ax=f==='N'||f==='S',l=ax?w:d,nn=Math.max(1,Math.floor(l/3.4)),fx=f==='E'?g.x1:g.x0,fz=f==='S'?g.z1:g.z0;
     for(let i=0;i<nn;i++){const a=(ax?g.x0:g.z0)+l*(i+.5)/nn,x=ax?a:fx,z=ax?fz:a;if(g.id==='front'&&Math.abs(x)<pas.x1+.6)continue;win(x,yy+1.15,z,RY[f],.8,1.15);}}
    yy+=g.levels[lv];}
   for(const q of F.rooms.filter(r=>r.range===g.id&&r.level===0)){const f=q.face,ax=f==='N'||f==='S';
    door(q.door[0],q.y,q.door[1],RY[f],Math.min(1.2,(ax?q.x1-q.x0:q.z1-q.z0)-.6),Math.min(2.1,q.h-.4));}}
  /* a room opened: its floor, a metre of its walls with the door's gap, what the layout sets down in it */
  function room(q){const qw=q.x1-q.x0,qd=q.z1-q.z0,qx=(q.x0+q.x1)/2,qz=(q.z0+q.z1)/2,t=.22,wh=1,y=q.y;reg(q.name,qx,qz,Math.max(qw,qd)/2,y+2);
   box('wood',qx,y-.06,qz,qw,.06,qd,0,q.own?col.tim:col.inner);
   for(const f of['N','S','E','W']){const ax=f==='N'||f==='S',len=ax?qw:qd,px=f==='E'?q.x1-t/2:f==='W'?q.x0+t/2:qx,pz=f==='S'?q.z1-t/2:f==='N'?q.z0+t/2:qz;
    if(f===q.face){const dw=Math.min(1.2,len-.6),h2=(len-dw)/2;for(const sg of[-1,1]){const off=sg*(dw/2+h2/2);box('inner',ax?px+off:px,y,ax?pz:pz+off,ax?h2:t,wh,ax?t:h2,0,col.inner);}}
    else box('inner',px,y,pz,ax?len:t,wh,ax?t:len,0,col.inner);}
   items(q);}
  function items(q){for(const i of L.items){if(i.room!==q.id)continue;
   if(i.kind==='piece'){out.pieces.push({key:i.key,x:i.x,y:i.y,z:i.z,ry:i.ry,room:q.id,ceiling:i.y+q.h});continue;}
   if(i.block==='hanglamp')continue;   /* a cut opens the ceiling it hangs from: not drawn, floating (its record and light stay in the layout) */
   const b=BLOCK[i.block]||[1,'wood'],h=i.block==='bed'||i.block==='seat'||i.block==='desk'||i.block==='workbench'?b[0]:Math.min(b[0],i.h||b[0]);
   box(b[1],i.x,i.y,i.z,i.w,h,i.d,0,i.block==='seat'||i.block==='bed'?col.tim:b[1]==='cloth'?VNC.saffron:b[1]==='metal'?0x4a4a4e:b[1]==='stone'?col.stone:col.dark);out.blocks++;}}
  /* the galleries: parabolic arches on piers round the court, a deck over them where the ranges have two storeys, the Order's band */
  const gal=F.gallery?F.gallery.w:2.2,two=F.storeys>1,gy=pl+ht.h0,gm=D.galMat||'wall',gc=D.galCol==null?col.wall:D.galCol;
  if(cutLv!==0)for(const s of[['N',I.z0],['S',I.z1],['W',I.x0],['E',I.x1]]){const f=s[0],ax=f==='N'||f==='S',a0=ax?I.x0:I.z0,a1=ax?I.x1:I.z1,l=a1-a0,nb=Math.max(2,Math.round(l/3.2));
   const inn=f==='N'||f==='W'?gal:-gal,line=s[1]+inn,bw=l/nb;
   for(let k=0;k<=nb;k++){const a=a0+l*k/nb;if(f==='S'&&Math.abs(a)<pas.x1)continue;box(gm,ax?a:line,pl*.6,ax?line:a,.42,ht.h0-.25,.42,0,gc);}
   for(let k=0;k<nb;k++){const b0=a0+bw*k+.21,b1=a0+bw*(k+1)-.21;if(f==='S'&&Math.abs((b0+b1)/2)<pas.x1)continue;parab(ax?'x':'z',b0,b1,pl*.6+ht.h0*.42,line,ht.h0*.5-.5,.2,gc,gm);}
   const cx=ax?(a0+a1)/2:line,cz=ax?line:(a0+a1)/2;
   box(gm,cx,pl+ht.h0-.45,cz,ax?l:.5,.45,ax?.5:l,0,gc);
   if(!D.noBand){const off=f==='N'||f==='W'?.26:-.26;box('plaster',cx+(ax?0:off),pl+ht.h0-.38,cz+(ax?off:0),ax?l:.04,.16,ax?.04:l,0,VNC.blue);box('plaster',cx+(ax?0:off),pl+ht.h0-.22,cz+(ax?off:0),ax?l:.04,.08,ax?.04:l,0,VNC.white);}
   if(two){box('timber',ax?cx:(s[1]+line)/2,gy-.18,ax?(s[1]+line)/2:cz,ax?l:gal,.18,ax?gal:l,0,col.dark);box('timber',cx,gy+.9,cz,ax?l:.06,.06,ax?.06:l,0,col.tim);}
   else hip('roof',ax?cx:(s[1]+line)/2,gy,ax?(s[1]+line)/2:cz,ax?l:gal+.4,ax?gal+.4:l,.5,0,col.roof);}
  if(F.stair&&cutLv!==0){const st=F.stair,nn=Math.max(4,Math.round((st.y1-st.y0)/.19)),rise=(st.y1-st.y0)/nn,tr=(st.x1-st.x0)/nn;
   for(let k=0;k<nn;k++)box('timber',st.x0+tr*(k+.5),pl*.6,(st.z0+st.z1)/2,tr+.01,st.y0-pl*.6+rise*(k+1),st.z1-st.z0,0,col.dark);}
  /* the drum hall: its wall, the relief rings, the round windows, the cone and its lantern; or, cut, its floor and what it holds */
  {const dq=F.rooms.find(q=>q.range==='drum'),dw=D.drumWall==null?col.wall:D.drumWall,dm=D.drumMat||'plaster',R=dr.r,h=dr.h;
   reg(dq.name,dr.x,dr.z,R,pl+h+R*.75+2);
   if(cutLv===0){cyl('wood',dr.x,pl*.6,dr.z,R-.1,pl*.4+.02,col.inner);cyl(dm,dr.x,pl,dr.z,R,1,dw,{open:true,seg:36});items(dq);}
   else{cyl('stone',dr.x,pl*.6,dr.z,R+.25,pl*.4,col.stone);cyl(dm,dr.x,pl,dr.z,R,h,dw,{seg:36});
    for(const y of[pl+h*.42,pl+h-.6])cyl('plaster',dr.x,y,dr.z,R+.06,.12,VNC.white,{open:true,seg:36});
    if(!D.noBand)cyl('plaster',dr.x,pl+h-.55,dr.z,R+.03,.22,VNC.blue,{open:true,seg:36});
    const nw=Math.max(6,Math.round(R*1.4));for(let k=0;k<nw;k++){const a=(k+.5)/nw*Math.PI*2;if(Math.abs(Math.sin(a)-1)<.05)continue;
     disc('plaster',dr.x+Math.sin(a)*(R+.06),pl+h*.62,dr.z+Math.cos(a)*(R+.06),a,.55,.08,VNC.white);disc('glass',dr.x+Math.sin(a)*(R+.1),pl+h*.62,dr.z+Math.cos(a)*(R+.1),a,.42,.04,VNC.dark);}
    door(dr.x,pl,dr.z+R+.04,0,1.6,2.6);
    if(D.drumRoof)D.drumRoof(dr,pl+h,P,col,H);else{
    const cn=dr.cone,ct=D.cone==null?VNC.tile:D.cone;cone('tile',dr.x,pl+h,dr.z,R+.7,cn,ct);
    const lr=Math.max(.9,R*.16),ly=pl+h+cn*Math.max(.62,1-(lr+.25)/(R+.7));   /* the lantern stands where the cone has narrowed inside its posts */for(let k=0;k<8;k++){const a=k/8*Math.PI*2;box('timber',dr.x+Math.sin(a)*lr,ly,dr.z+Math.cos(a)*lr,.14,1.4,.14,0,col.dark);}
    cyl('timber',dr.x,ly,dr.z,lr+.1,.12,col.dark);cone('tile',dr.x,ly+1.4,dr.z,lr+.35,1.1,ct);ball('bronze',dr.x,ly+2.65,dr.z,.22,VNC.brass);}}}
  /* the tower over the whisper cell: the host's form, the Order's bell, the finial that is the aerial; the sealed cell is not opened */
  {const t=Cp.tower,tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0;reg('the tower ('+(t.form||'the chapter\'s')+')',tx,tz,tw/2,t.h+2);
   box('plinth',tx,0,tz,tw+.3,pl,tw+.3,0,col.stone);
   if(D.noTower||cutLv===0)box('wall',tx,pl,tz,tw,D.noTower&&cutLv!==0?ht.h0+(two?ht.h1:0):ht.h0,tw,0,col.wall);
   else if(D.tower)D.tower(t,P,col,H);
   else{box('wall',tx,pl,tz,tw,t.h-pl,tw,0,col.wall);for(let k=0;k<2;k++)box('stone',tx,t.h-.64+k*.32,tz,tw+.3-k*.2,.32,tw+.3-k*.2,0,col.stone);}
   if(cutLv!==0&&!D.noTower){const by=t.h+.1;for(const s of[-1,1])for(const u of[-1,1])box('timber',tx+s*tw*.3,by,tz+u*tw*.3,.18,1.8,.18,0,col.dark);
    box('timber',tx,by+1.8,tz,tw*.7,.18,tw*.7,0,col.dark);ball('bronze',tx,by+1.05,tz,.42,VNC.brass);cyl('metal',tx,by+1.98,tz,.035,2.6,0x7a7a7a,{seg:6});ball('bronze',tx,by+4.6,tz,.1,VNC.brass);}}
  /* the street wall and the gate: two pylons, the parabolic arch, the glyph panels, the saffron banners */
  if(cutLv==null||cutLv===0){const g=F.gate,gx=(g.x0+g.x1)/2,z=g.z,wh=3.2,t=.5,pc=D.pylon==null?col.wall:D.pylon,pm=D.pylon==null?'wall':'stone';
   const wall=(x0,x1,z0,z1)=>{if(x1-x0<.05&&z1-z0<.05)return;box('wall',(x0+x1)/2,0,(z0+z1)/2,Math.max(t,x1-x0),wh,Math.max(t,z1-z0),0,col.wall);};
   wall(c.x0,g.x0-1.4,z-t,z);wall(g.x1+1.4,c.x1,z-t,z);wall(c.x0,c.x0+t,c.z0,c.z1);wall(c.x1-t,c.x1,c.z0,c.z1);
   for(const sx of[-1,1]){const px=gx+sx*(g.w/2+.7),ph=g.h+1.6;box(pm,px,0,z-.3,1.4,ph,1.2,0,pc);box(pm,px,ph,z-.3,1.1,.35,.9,0,pc);
    if(!D.noGlyphs){for(let k=0;k<3;k++)box('plaster',px,.8+k*((ph-1.4)/3),z+.31,.8,.5,.04,0,k%2?VNC.glyph:VNC.blue);
     box('cloth',px,ph-2.6,z+.34,.7,2.1,.03,0,VNC.saffron);}}
   parab('x',g.x0,g.x1,0,z-.3,g.h,.38,col.wall,'wall');box('wall',g.x0-.19,0,z-.3,.38,.05,1.2,0,col.wall);
   if(!D.noGlyphs)box('plaster',gx,g.h+.05,z+.32,1.1,1.1,.05,0,VNC.blue);ball('bronze',gx,g.h+.6,z+.36,.32,VNC.brass);
   if(!D.noGlyphs)for(let i=0;i<Math.floor((c.x1-c.x0)/2.4);i++){const x=c.x0+1.2+i*2.4;if(Math.abs(x-gx)<g.w/2+1.6)continue;box('plaster',x,1.2,z+.01,.9,.9,.04,0,i%3?VNC.glyph:VNC.blue);}}
  /* the forecourt: the blue pool, the stele of the vow, a tree and a bench */
  if(cutLv==null||cutLv===0){const p=Cp.pool,s=Cp.stele;
   if(D.pool)D.pool(p,P,col,H);else{cyl('plaster',p.x,0,p.z,p.r+.35,.4,VNC.blue,{seg:40});cyl('water',p.x,.02,p.z,p.r,.4,VNC.water,{seg:40});}
   box('stone',s.x,0,s.z,1.1,.4,.7,0,col.stone);box('stone',s.x,.4,s.z,.8,2.3,.24,0,col.stone);if(!D.noGlyphs)box('plaster',s.x,1.4,s.z+.13,.5,.5,.02,0,VNC.blue);
   const tx=-s.x;cyl('timber',tx,0,s.z,.18,2.4,col.dark,{seg:8});ball('wood',tx,2.8,s.z,1.4,VNC.tree);box('timber',tx+1.6,0,s.z,1.8,.45,.45,0,col.tim);}
  if(D.court)D.court(F,P,col,H,cutLv);
  return out;}
 /* a chapter's footprint for an engine that centres a building on its origin: {w, d, h} and oz, the shift of the record's z that
    centres it (the record's own z runs from the back range to the street) */
 function chapterFoot(H){const F=H.frame,z0=Math.min.apply(null,F.ranges.map(g=>g.z0).concat([F.court.z0])),z1=F.court.z1;
  const hx=Math.max.apply(null,F.ranges.map(g=>Math.max(Math.abs(g.x0),Math.abs(g.x1))).concat([Math.abs(F.court.x0),Math.abs(F.court.x1)]));
  return {w:Math.ceil(hx*2+2),d:Math.ceil(z1-z0+2),h:Math.ceil(F.chapter.tower.h+6),oz:-(z0+z1)/2};}
 K.drawChapter=drawChapter;K.chapterFoot=chapterFoot;K.CHAPTER_COLOURS=VNC;
 if(typeof module!=='undefined'&&module.exports)module.exports=K;
})(typeof window!=='undefined'?window:typeof globalThis!=='undefined'?globalThis:this);
