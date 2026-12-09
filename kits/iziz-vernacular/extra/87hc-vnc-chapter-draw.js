/* ================================================================= THE VERNACULAR'S HELPER LAYER: an Order chapterhouse, drawn (vncDraw)
   [draw] Step C2 of core/hall/PLAN-CHAPTERHOUSES.md (the owner, 2026-12-07: "commence build"). A chapter's record (core/hall
   KHALL.chapter, set out by 70-core-hall-chapter-plan.js as frame 'chapter') drawn for every kit on the Vernacular's helpers, as
   87ha's vnhDraw draws their guild halls, with the same DRESS (walls, roofs, windows, doors, band) and two more of its own:
     D.tower(t, col, H)   the tower over the whisper cell in the host's form (t: {x0, x1, z0, z1, h}); without it, a plain
                          square tower with a stepped cornice
     D.drumWall           the drum hall's wall colour where the host's differs from its walls (default col.wall)
     D.cone               the cone's colour where the host cannot have terracotta (Roketstad's slate: PLAN-CHAPTERHOUSES.md question 3)
     D.drum               the drum hall's wall items, {closed, open}, where the host builds it in its own material (Dilihan's brick);
                          without it, the Order's plastered drum (vncDrum, vncDrumO)
     D.pylon              the gate pylons' colour, in stone, where the host's differ from its walls (Dalab's grey andesite)
     D.pool(p, col, H)    the forecourt's pool in the host's form (p: {x, z, r}; Dilihan's turquoise impluvium); without it the blue pool
     D.court(F, col, H, cutLv)  the host's accents in the court and the forecourt, drawn last (Dilihan's shade sails and zeer jars)
   THE ORDER'S PARTS are drawn the same in every host (PLAN-CHAPTERHOUSES.md section 1): the parabolic gate between two pylons with
   glyph panels and saffron banners, the street wall, the forecourt with the blue pool and the stele of the vow, the court's round
   walk, the arcaded galleries on the court's faces with the blue-and-white band over them, the drum hall under its terracotta cone
   with relief rings, round windows and the eight-post lantern, the Order's bell on the tower. The colours of those parts are the
   Order's (VNC), not the host's: the blue only in mosaic and glass, saffron only in cloth, the cone terracotta.
   o.cut 'ground' | 'upper' opens a storey as vnhDraw does (the drum opens on the ground cut). Sites go to VNH_SITES and the catalog
   pieces of the cuts to VNH_FURN, so the halls' furnishing pass (94h) and checks read the chapter too. Seeds: the dress's + 50. */
const VNC={blue:0x2a56a8,white:0xf2eee2,tile:0xb8633a,brass:0xb08a3a,glyph:0x7a5c40,saffron:0xe0952a,water:0x3a78a8};
kdef('vncDrum',new THREE.CylinderGeometry(1,1,1,36,1).translate(0,.5,0),MAT.plaster);
kdef('vncDrumO',new THREE.CylinderGeometry(1,1,1,36,1,true).translate(0,.5,0),MAT.plaster);   /* open: the cut drum's low wall */
kdef('vncCone',new THREE.ConeGeometry(1,1,36).translate(0,.5,0),MAT.clay);
kdef('vncRing',new THREE.TorusGeometry(1,.06,5,40).rotateX(Math.PI/2),MAT.plaster);
kdef('vncDisc',new THREE.CylinderGeometry(1,1,1,40,1).translate(0,.5,0),MAT.stone);
/* the furniture and stand-ins of one room, without the room's walls (the drum is round) */
function vncItems(H,D,col,q,L,site,C,oy){for(const i of L.items){if(i.room!==q.id)continue;
 if(i.kind==='piece'){const p=loc(C.x,C.z,i.x,i.z,C.ry);VNH_FURN.push({key:i.key,layer:'hall',x:p[0],z:p[1],ry:i.ry+C.ry,floorY:oy+i.y,ceilingY:oy+i.y+q.h,hall:H.id});site.pieces++;}
 else vnhBlock(i,col,D);}}
/* a parabolic arch from (x0, y) to (x1, y), rising h, in the plane z, of segments n, thickness t, depth d */
function vncParabola(x0,x1,y,z,h,t,d,c,item){const n=12,w=x1-x0;let prev=null;
 for(let k=0;k<=n;k++){const u=k/n,x=x0+w*u,yy=y+h*(1-Math.pow(2*u-1,2));const p=[x,yy,z];if(prev)vBeam(prev,p,t,c,item||'vStone');prev=p;}
 vB(item||'vStone',x0-t/2,y,z,t,.05,d,0,c);}
function vncDraw(G,E,H,D,o){o=o||{};reseed(D.seed+50+(H.seed%97));const F=H.frame,Cp=F.chapter,P=F.prog,col=D.cols(H),ht=F.heights,pl=ht.plinth,cut=o.cut||null,C=VERN.cur,oy=C.o.y==null?0:C.o.y;
 const cutLv=cut==='ground'?0:cut==='upper'?1:null,L=E.layout(H),site={id:H.id,H,cut,pieces:0,layout:L};VNH_SITES.push(site);
 const blue=vC(VNC.blue),white=vC(VNC.white),tile=vC(VNC.tile),brass=vC(VNC.brass),glyph=vC(VNC.glyph),saffron=vC(VNC.saffron),W=D.it.wall,c=F.court,I=Cp.inner,dr=Cp.drum;
 vnReg(P.name,0,(F.court.z1+Math.min(...F.ranges.map(g=>g.z0)))/2,Math.max(F.span,F.depth)/2,Cp.tower.h);
 /* the ground: the forecourt's paving, the court's paving and its round walk */
 vB('vStone',(c.x0+c.x1)/2,0,(c.z0+c.z1)/2,c.x1-c.x0,.12,c.z1-c.z0,0,col.stone);
 vB('vStone',0,0,(I.z0+I.z1)/2,I.x1-I.x0+.2,pl*.6,I.z1-I.z0+.2,0,col.stone);
 kput('vncDisc',[0,pl*.6,I.cz],null,[I.r,.05,I.r],white);kput('vncDisc',[0,pl*.6+.01,I.cz],null,[dr.r+2.4,.05,dr.r+2.4],col.stone);
 /* the ranges: a storey a block (the front range parted at the inner passage), or opened by the cut */
 const yTop=g=>pl+g.levels.reduce((a,b)=>a+b,0),pas=Cp.passage;
 for(const g of F.ranges){if(g.id==='drum'||g.id==='tower')continue;const w=g.x1-g.x0,d=g.z1-g.z0,cx=(g.x0+g.x1)/2,gz=(g.z0+g.z1)/2;
  vB(D.it.plinth,cx,0,gz,w+.3,pl,d+.3,0,col.stone);
  const block=(y,h)=>{if(g.id==='front'){vB(W,(g.x0+pas.x0)/2,y,gz,pas.x0-g.x0,h,d,0,col.wall);vB(W,(pas.x1+g.x1)/2,y,gz,g.x1-pas.x1,h,d,0,col.wall);
    if(y>pl+.01)vB(W,0,y,gz,pas.x1-pas.x0,h,d,0,col.wall);else vB(W,0,y+3.2,gz,pas.x1-pas.x0,h-3.2,d,0,col.wall);}else vB(W,cx,y,gz,w,h,d,0,col.wall);};
  let y=pl,roofed=true;
  for(let lv=0;lv<g.levels.length;lv++){const h=g.levels[lv];
   if(cutLv==null||lv<cutLv)block(y,h);else if(lv===cutLv){for(const q of F.rooms.filter(r=>r.range===g.id&&r.level===lv))vnhRoom(H,D,col,q,L,site,C,oy,1);roofed=false;}
   y+=h;}
  if(cutLv!=null&&cutLv>=g.levels.length)roofed=true;if(!roofed)continue;
  const longX=w>=d;D.roof(cx,yTop(g),gz,longX?w:d,longX?d:w,longX?0:Math.PI/2,col,H,g);
  if(cutLv!=null)continue;
  if(D.band)D.band(g,yTop(g),col,H,true);
  /* windows on the faces that look out; doors from the court (or the lane) */
  const outs=g.id==='front'?['S']:g.id==='left'?['W']:g.id==='right'?['E']:g.id==='back'?['N']:g.id==='ward'?['E']:[];
  let yy=pl;for(let lv=0;lv<g.levels.length;lv++){for(const f of outs){const ax=f==='N'||f==='S',l=ax?w:d,n=Math.max(1,Math.floor(l/3.4)),fx=f==='E'?g.x1:g.x0,fz=f==='S'?g.z1:g.z0;
    for(let i=0;i<n;i++){const a=(ax?g.x0:g.z0)+l*(i+.5)/n,x=ax?a:fx,z=ax?fz:a;if(g.id==='front'&&Math.abs(x)<pas.x1+.6)continue;D.win(x,yy+1.15,z,vnhRy(f),.8,1.15,col,H,false);}}
   yy+=g.levels[lv];}
  for(const q of F.rooms.filter(r=>r.range===g.id&&r.level===0)){const f=q.face,sg=f==='S'||f==='E'?1:-1,ax=f==='N'||f==='S';
   D.door(q.door[0]+(ax?0:sg*.02),q.y,q.door[1]+(ax?sg*.02:0),vnhRy(f),Math.min(1.2,(ax?q.x1-q.x0:q.z1-q.z0)-.6),Math.min(2.1,q.h-.4),col,H);}}
 /* the galleries: an arcade on the court's four faces, a deck over it where the ranges have two storeys, the Order's band above */
 const gal=F.gallery?F.gallery.w:2.2,two=F.storeys>1,gy=pl+ht.h0;
 if(cutLv!==0)for(const s of[['N',I.z0],['S',I.z1],['W',I.x0],['E',I.x1]]){const f=s[0],ax=f==='N'||f==='S',a0=ax?I.x0:I.z0,a1=ax?I.x1:I.z1,l=a1-a0,n=Math.max(2,Math.round(l/3.2));
  const inn=f==='N'||f==='W'?gal:-gal,line=s[1]+inn;
  for(let k=0;k<=n;k++){const a=a0+l*k/n;if(f==='S'&&Math.abs(a)<pas.x1)continue;const x=ax?a:line,z=ax?line:a;vB(W,x,pl*.6,z,.42,ht.h0-.25,.42,0,col.wall);}
  const cx=ax?(a0+a1)/2:line,cz=ax?line:(a0+a1)/2;
  vB(W,cx,pl+ht.h0-.45,cz,ax?l:.5,.45,ax?.5:l,0,col.wall);
  vB('vPlaster',cx+(ax?0:(f==='W'?.26:-.26)),pl+ht.h0-.38,cz+(ax?(f==='N'?.26:-.26):0),ax?l:.04,.16,ax?.04:l,0,blue);
  vB('vPlaster',cx+(ax?0:(f==='W'?.26:-.26)),pl+ht.h0-.22,cz+(ax?(f==='N'?.26:-.26):0),ax?l:.04,.08,ax?.04:l,0,white);
  if(two){const dcx=ax?cx:(s[1]+line)/2,dcz=ax?(s[1]+line)/2:cz;vB('vWood',dcx,gy-.18,dcz,ax?l:gal,.18,ax?gal:l,0,col.dark);
   vB('vWood',cx,gy+.9,cz,ax?l:.06,.06,ax?.06:l,0,col.tim);}
  else vnShedRoof(ax?cx:(s[1]+line)/2,gy,ax?(s[1]+line)/2:cz,ax?l:gal,ax?gal:l,.5,ax?(f==='N'?Math.PI:0):(f==='W'?Math.PI/2:-Math.PI/2),'vClayB',tile,.2);}
 if(F.stair&&cutLv!==0){const st=F.stair,n=Math.max(4,Math.round((st.y1-st.y0)/.19)),rise=(st.y1-st.y0)/n,tr=(st.x1-st.x0)/n;
  for(let k=0;k<n;k++)vB('vWood',st.x0+tr*(k+.5),pl*.6,(st.z0+st.z1)/2,tr+.01,st.y0-pl*.6+rise*(k+1),st.z1-st.z0,0,col.dark);}
 /* the drum hall: its wall, the relief rings, the round windows, the cone and its lantern; or, cut, its floor and what it holds */
 {const dq=F.rooms.find(q=>q.range==='drum'),dw=D.drumWall?vC(D.drumWall):col.wall,R=dr.r,h=dr.h;
  vnReg(dq.name,dr.x,dr.z,R,pl+h+R*.75+2);
  if(cutLv===0){kput('vncDisc',[dr.x,pl*.6,dr.z],null,[R-.1,pl*.4+.02,R-.1],col.inner);kput(D.drum?D.drum.open:'vncDrumO',[dr.x,pl,dr.z],null,[R,1,R],dw);vncItems(H,D,col,dq,L,site,C,oy);}
  else{kput('vncDrum',[dr.x,pl*.6,dr.z],null,[R+.25,pl*.4,R+.25],col.stone);kput(D.drum?D.drum.closed:'vncDrum',[dr.x,pl,dr.z],null,[R,h,R],dw);
   for(const y of[pl+h*.42,pl+h-.6])kput('vncRing',[dr.x,y,dr.z],null,[R+.04,1,R+.04],white);
   kput('vncDrum',[dr.x,pl+h-.55,dr.z],null,[R+.02,.22,R+.02],blue);
   const nw=Math.max(6,Math.round(R*1.4));for(let k=0;k<nw;k++){const a=(k+.5)/nw*Math.PI*2;if(Math.abs(Math.sin(a)-1)<.05)continue;const x=dr.x+Math.sin(a)*(R+.02),z=dr.z+Math.cos(a)*(R+.02);
    kput('vncRing',[x,pl+h*.62,z],vQ(a,Math.PI/2,0),[.55,1,.55],white);kput('vncDisc',[x,pl+h*.62,z],vQ(a,Math.PI/2,0),[.48,.06,.48],vC(0x1c2a3a));}
   vnDoor(dr.x,pl,dr.z+R+.04,0,1.6,2.6,'vStone',white,col.dark,false);
   const cone=dr.cone,ct=D.cone==null?tile:vC(D.cone);kput('vncCone',[dr.x,pl+h,dr.z],null,[R+.7,cone,R+.7],ct);
   const lr=Math.max(.9,R*.16),ly=pl+h+cone*Math.max(.62,1-(lr+.25)/(R+.7));   /* the lantern stands where the cone has narrowed inside its posts */for(let k=0;k<8;k++){const a=k/8*Math.PI*2;vPst('vPost',dr.x+Math.sin(a)*lr,ly,dr.z+Math.cos(a)*lr,.07,1.4,col.dark);}
   kput('vncDisc',[dr.x,ly,dr.z],null,[lr+.1,.12,lr+.1],col.dark);kput('vncCone',[dr.x,ly+1.4,dr.z],null,[lr+.35,1.1,lr+.35],ct);vBall('vBall',dr.x,ly+2.65,dr.z,.22,brass);
   if(vLit())vBall('vBulb',dr.x,ly+.7,dr.z,.3);}}
 /* the tower over the whisper cell: the host's form, the Order's bell, the finial that is the aerial; the sealed cell is not opened */
 {const t=Cp.tower,tx=(t.x0+t.x1)/2,tz=(t.z0+t.z1)/2,tw=t.x1-t.x0;vnReg('the tower ('+(t.form||'the chapter\'s')+')',tx,tz,tw/2,t.h+2);
  vB(D.it.plinth,tx,0,tz,tw+.3,pl,tw+.3,0,col.stone);
  if(cutLv===0)vB(W,tx,pl,tz,tw,ht.h0,tw,0,col.wall);   /* the whisper cell stays shut in every cut */
  else if(D.tower)D.tower(t,col,H);
  else{vB(W,tx,pl,tz,tw,t.h-pl,tw,0,col.wall);vnCornice('vStone',tx,t.h-.64,tz,tw,tw,0,col.stone,2);}
  if(cutLv!==0){const by=t.h+.1;for(const s of[-1,1])for(const u of[-1,1])vPst('vPost',tx+s*tw*.3,by,tz+u*tw*.3,.09,1.8,col.dark);
   vB('vWood',tx,by+1.8,tz,tw*.7,.18,tw*.7,0,col.dark);vBall('vBall',tx,by+1.05,tz,.42,brass,1.2);vPst('vPipeC',tx,by+1.98,tz,.035,2.6,null);vBall('vBall',tx,by+4.6,tz,.1,brass);}}
 /* the street wall and the gate: two pylons, the parabolic arch, the glyph panels, the saffron banners; the porter's lodge inside */
 if(cutLv==null||cutLv===0){const g=F.gate,gx=(g.x0+g.x1)/2,z=g.z,wh=3.2,t=.5;
  const wall=(x0,x1,z0,z1)=>{if(x1-x0<.05&&z1-z0<.05)return;vB(W,(x0+x1)/2,0,(z0+z1)/2,Math.max(t,x1-x0),wh,Math.max(t,z1-z0),0,col.wall);};
  wall(c.x0,g.x0-1.4,z-t,z);wall(g.x1+1.4,c.x1,z-t,z);wall(c.x0,c.x0+t,c.z0,c.z1);wall(c.x1-t,c.x1,c.z0,c.z1);
  const PW=D.pylon!=null?'vStone':W,pc=D.pylon!=null?vC(D.pylon):col.wall;
  for(const sx of[-1,1]){const px=gx+sx*(g.w/2+.7),ph=g.h+1.6;vB(PW,px,0,z-.3,1.4,ph,1.2,0,pc);vB(PW,px,ph,z-.3,1.1,.35,.9,0,pc);
   for(let k=0;k<3;k++)vB('vPlaster',px,.8+k*((ph-1.4)/3),z+.31,.8,.5,.04,0,k%2?glyph:blue);
   vB('vClothB',px,ph-2.6,z+.34,.7,2.1,.03,0,saffron);}
  vncParabola(g.x0,g.x1,0,z-.3,g.h,.38,1.2,col.wall,W);vB('vPlaster',gx,g.h+.05,z+.32,1.1,1.1,.05,0,blue);vBall('vBall',gx,g.h+.6,z+.36,.32,brass,.25);
  for(let i=0;i<Math.floor((c.x1-c.x0)/2.4);i++){const x=c.x0+1.2+i*2.4;if(Math.abs(x-gx)<g.w/2+1.6)continue;vB('vPlaster',x,1.2,z+.01,.9,.9,.04,0,i%3?glyph:blue);}}
 /* the forecourt: the blue pool, the stele of the vow, a tree and a bench */
 if(cutLv==null||cutLv===0){const p=Cp.pool,s=Cp.stele;if(D.pool)D.pool(p,col,H);else{kput('vncDisc',[p.x,0,p.z],null,[p.r+.35,.4,p.r+.35],blue);kput('vncDisc',[p.x,.02,p.z],null,[p.r,.4,p.r],vC(VNC.water));}
  vB('vStone',s.x,0,s.z,1.1,.4,.7,0,col.stone);vB('vStone',s.x,.4,s.z,.8,2.3,.24,0,col.stone);vB('vPlaster',s.x,1.4,s.z+.13,.5,.5,.02,0,blue);
  const tx=-s.x;vPst('vPost',tx,0,s.z,.18,2.4,col.dark);vBall('vBallW',tx,2.8,s.z,1.4,vC(0x4a6a3a),.8);vB('vWood',tx+1.6,0,s.z,1.8,.45,.45,0,col.tim);}
 if(D.court)D.court(F,col,H,cutLv);
 return site;}
