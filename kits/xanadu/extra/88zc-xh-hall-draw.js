/* ================================================================= XANADU: guild halls and mercenary halls, drawn (xhDraw; the defs xa_hall_*)
   [draw] A hall's record (88za, XHALL) and its layout (core/hall's) drawn in the kit's own matt wash (XT_MATTE, 88x): each range a
   plain block a storey with a flat earth roof behind its parapet (xtFlatRoof), the gate through or beside the front range,
   doors onto the court, a timber gallery and one flight to the rooms upstairs, the yard's wall where no range stands, sheds
   and whatever stands apart behind. Solid, as the temples are; a cut shows the rooms:
     o.cut 'ground'   the ground storey's rooms opened: floors, walls a metre high, everything the layout sets down in them
     o.cut 'upper'    the ground storey solid, the upper storey's rooms opened on it, the gallery and the flight
   A catalog piece is handed to the page's furnishing pass (XT_FURN, as the temples' halls hand theirs: targets/temples/94t);
   everything else the layout names (a seat, a stall, a shelf, a gun, a walker) is drawn here as a plain stand-in.
   The defs take o.kind ('guild' | 'company' | 'bourse'), o.trade, o.tradition, o.bourse, o.rank, o.seed or o.v, o.cut:
     xa_hall_lodge, xa_hall_town, xa_hall_great   a guild's lodge, hall and great hall
     xa_hall_company                              a mercenary band's lodge or a company's hall
     xa_hall_bourse                               a hiring bourse
   XH_SITES: every hall drawn on a page, {id, H, cut, pieces}: the page's checks read it. Seeds 36301-36399. */
const XH_SITES=[];
function xhCols(H){const W=xC(XPAL.white),E=xC(0x8c7c6a);return{wall:xC(0xefe8da).lerp(E,.08),inner:xC(0xe6dccb).lerp(E,.1),em:xC(H.style.emblem).lerp(E,.15),band:xC(0x6e2a2a),white:W,
 stone:xC(xPick(XPAL.stone)),dark:xC(xPick(XPAL.dark)),tim:xC(xPick(XPAL.timber)),gold:xC(xPick(XPAL.gold)),earth:xC(0xa89a80),straw:xC(0xc8b070),bronze:xC(0x9a7a3a),iron:xC(0x4a4a4e)};}
/* a box on a wall's face: (x, z) on the face, out along its normal by o; face 'N' -z, 'S' +z, 'E' +x, 'W' -x; w along the wall */
function xhFace(item,face,x,y,z,w,h,t,o,c){const ax=face==='N'||face==='S',s=face==='S'||face==='E'?1:-1;
 if(ax)vB(item,x,y,z+s*(o+t/2),w,h,t,0,c);else vB(item,x+s*(o+t/2),y,z,t,h,w,0,c);}
function xhWindows(H,g,face,y,col,s){const ax=face==='N'||face==='S',L=ax?g.x1-g.x0:g.z1-g.z0,n=Math.max(1,Math.floor(L/3.2)),slit=H.slots.win==='win.slit';
 const fx=face==='E'?g.x1:g.x0,fz=face==='S'?g.z1:g.z0;
 for(let i=0;i<n;i++){const a=(ax?g.x0:g.z0)+L*(i+.5)/n,x=ax?a:fx,z=ax?fz:a,w=slit?.22:.7*s,h=slit?1.1*s:1.1*s;
  if(H.frame.gate&&face==='S'&&g.id==='front'&&x>H.frame.gate.x0-.8&&x<H.frame.gate.x1+.8)continue;
  xhFace(XT_MATTE,face,x,y+1.2*s,z,w,h,.05,0,col.dark);if(!slit){xhFace(XT_MATTE,face,x,y+1.2*s-.08,z,w+.3,.08,.07,0,col.white);xhFace(XT_MATTE,face,x,y+1.2*s+h,z,w+.4,.14,.1,0,col.band);}}}
/* what the layout names and the catalog does not hold, as plain stand-ins */
function xhBlock(i,col){const x=i.x,y=i.y,z=i.z,w=i.w,d=i.d,b=i.block;
 if(b==='seat'){vB('vClothB',x,y,z,w*.9,.12,d*.9,0,col.em);}
 else if(b==='bed'){vB('vWood',x,y,z,w,i.h*.5,d,0,col.tim);vB('vClothB',x,y+i.h*.5,z,w*.94,.14,d*.94,0,col.white);}
 else if(b==='workbench'){vB('vWood',x,y+i.h-.08,z,w,.08,d,0,col.tim);for(const sx of[-1,1])for(const sz of[-1,1])vB('vWood',x+sx*(w/2-.08),y,z+sz*(d/2-.08),.08,i.h-.08,.08,0,col.dark);}
 else if(b==='stall'){vB('xEarthB',x,y,z,w*.96,.04,d*.96,0,col.straw);const lw=w>=d;vB('vWood',x+(lw?0:-w/2+.04),y,z+(lw?-d/2+.04:0),lw?w:.08,i.h,lw?.08:d,0,col.tim);
  vB('vWood',x+(lw?-w/2+.04:0),y,z+(lw?0:-d/2+.04),lw?.08:w,i.h*.8,lw?d:.08,0,col.tim);}
 else if(b==='shelf'){vB('vWood',x,y,z,w,i.h,d,0,col.dark);for(let k=0;k<3;k++)vB('vClothB',x,y+.25+k*i.h/3.4,z,w*.92,i.h/5,d*1.04,0,k%2?col.em:col.straw);}
 else if(b==='gun'){vBeam([x,y+.75,z-d/2+.3],[x,y+.85,z+d/2-.2],.16,col.bronze,'xGoldB');for(const sx of[-1,1])vB('vWood',x+sx*(w/2-.08),y,z+.2,.1,1.1,1.1,0,col.dark);vB('vWood',x,y+.3,z-d/2+.5,.5,.2,1.6,0,col.tim);}
 else if(b==='wain'){vB('vWood',x,y+.6,z,w*.8,1.1,d*.9,0,col.tim);for(const sx of[-1,1])for(const sz of[-1,1])vB('vWood',x+sx*(w/2-.1),y,z+sz*d*.3,.12,1.1,1.1,0,col.dark);for(let k=0;k<3;k++)vBeam([x-w*.25+k*w*.25,y+1.7,z-d*.4],[x-w*.25+k*w*.25,y+2.3,z+d*.4],.12,col.iron);}
 else if(b==='walker'){for(const sx of[-1,1])vB(XT_MATTE,x+sx*w*.28,y,z,.7,i.h*.55,1.1,0,col.iron);vB(XT_MATTE,x,y+i.h*.55,z,w*.7,i.h*.33,d*.6,0,col.iron);vB(XT_MATTE,x,y+i.h*.88,z+d*.1,w*.3,i.h*.12,d*.3,0,col.dark);}
 else if(b==='hull'){vB('vWood',x,y+.3,z,w*.8,1.2,d*.8,0,col.tim);vB('vWood',x,y+.3,z+d*.44,w*.4,1.2,d*.12,0,col.tim);vB('vWood',x,y+.3,z-d*.44,w*.4,1.2,d*.12,0,col.tim);vPst(XT_SHAFT,x,y+1.5,z,.08,5,col.dark);}
 else if(b==='booth'){vB('vWood',x,y+.8,z,w*.8,.08,d*.4,0,col.tim);for(const sx of[-1,1])vPst(XT_SHAFT,x+sx*w*.42,y,z-d*.4,.05,2.2,col.dark);vB('vClothB',x,y+2.1,z-d*.1,w,.06,d*.8,0,col.em);}
 else if(b==='cell'){vB(XT_MATTE,x,y,z-d/2+.05,w,2.3,.1,0,col.stone);for(let k=0;k<=5;k++)vPst(XT_SHAFT,x-w/2+w*k/5,y,z+d/2-.05,.025,2.3,col.iron);}
 else if(b==='tent'){vB('vClothB',x,y,z,w*.9,1.3,d*.9,0,col.white);vB('vClothB',x,y+1.3,z,w*.5,.7,d*.5,0,col.em);}
 else if(b==='stack'){for(let k=0;k<3;k++)vB('vWood',x,y+k*.4,z,w*(1-k*.2),.38,d,0,col.tim);}
 else if(b==='lane'){vB(XT_MATTE,x,y+.005,z,w*.9,.02,d,0,col.earth);}
 else if(b==='standard'){vPst(XT_SHAFT,x,y,z,.035,i.h,col.dark);vB('vClothB',x,y+i.h-1.1,z,.5,1,.03,0,col.em);}
 else if(b==='perch'){vPst(XT_SHAFT,x,y,z,.12,i.h,col.tim);vB('vWood',x,y+i.h,z,w*.8,.14,.14,0,col.tim);}
 else if(b==='hanglamp'){vPst('xColG',x,y,z,.11,.2,col.gold);vBall('vBulb',x,y+.1,z,.07);}
 else vB('vStone',x,y,z,w,Math.max(.1,i.h),d,0,col.stone);}
function xhDraw(H,o){o=o||{};reseed(36301+(H.seed%97));const F=H.frame,P=F.prog,col=xhCols(H),ht=F.heights,pl=ht.plinth,s=F.scale==null?1:F.scale,cut=o.cut||null,C=VERN.cur,oy=C.o.y==null?0:C.o.y;
 const L=XHALL.layout(H),site={id:H.id,H,cut,pieces:0,layout:L};XH_SITES.push(site);
 const zs=F.ranges.map(g=>g.z0),zmin=Math.min.apply(null,zs.concat([F.court.z0])),zmax=F.court.z1+F.D,cz=(zmin+zmax)/2;
 xtReg(P.name,0,cz,Math.max(F.span,zmax-zmin)/2,pl+ht.h0+(F.storeys>1?ht.h1:0)+1);
 /* the ground it stands on: a stone plinth under the ranges, the yard's paving */
 vB('vStone',(F.court.x0+F.court.x1)/2,0,(F.court.z0+F.court.z1)/2,F.court.x1-F.court.x0,pl*.5,F.court.z1-F.court.z0,0,col.stone);
 const up=g=>g.levels.length>1,yTop=g=>pl+g.levels.reduce((a,b)=>a+b,0);
 for(const g of F.ranges){const w=g.x1-g.x0,d=g.z1-g.z0,cx=(g.x0+g.x1)/2,gz=(g.z0+g.z1)/2,front=g.id==='front',gt=F.gate;
  vB('vStone',cx,0,gz,w+.3,pl,d+.3,0,col.stone);
  const solid=(lv,y,h)=>{   /* a storey as a block; the front range's ground storey leaves the gate's passage where it runs through */
   if(front&&lv===0&&gt.x0>g.x0+.05&&gt.x1<g.x1-.05){vB(XT_MATTE,(g.x0+gt.x0)/2,y,gz,gt.x0-g.x0,h,d,0,col.wall);vB(XT_MATTE,(gt.x1+g.x1)/2,y,gz,g.x1-gt.x1,h,d,0,col.wall);
    vB(XT_MATTE,(gt.x0+gt.x1)/2,y+gt.h,gz,gt.w,h-gt.h,d,0,col.wall);}else vB(XT_MATTE,cx,y,gz,w,h,d,0,col.wall);};
  const open=(lv,y)=>{   /* a storey cut: each room's floor and a metre of its walls, and what the layout sets down in it */
   for(const q of F.rooms.filter(r=>r.range===g.id&&r.level===lv)){const qw=q.x1-q.x0,qd=q.z1-q.z0,qx=(q.x0+q.x1)/2,qz=(q.z0+q.z1)/2,t=.22,wh=1.0*s;
    xtReg(q.name,qx,qz,Math.max(qw,qd)/2,y+2);vB('vWood',qx,y-.06,qz,qw,.06,qd,0,q.own?col.tim:col.inner);
    for(const f of['N','S','E','W']){const ax=f==='N'||f==='S',len=ax?qw:qd,px=f==='E'?q.x1-t/2:f==='W'?q.x0+t/2:qx,pz=f==='S'?q.z1-t/2:f==='N'?q.z0+t/2:qz;
     if(f===q.face){const dw=Math.min(1.2*s,len-.6),h2=(len-dw)/2;for(const sg of[-1,1]){const off=sg*(dw/2+h2/2);vB(XT_MATTE,ax?px+off:px,y,ax?pz:pz+off,ax?h2:t,wh,ax?t:h2,0,col.inner);}}
     else vB(XT_MATTE,px,y,pz,ax?len:t,wh,ax?t:len,0,col.inner);}
    for(const i of L.items){if(i.room!==q.id)continue;
     if(i.kind==='piece'){const p=loc(C.x,C.z,i.x,i.z,C.ry);XT_FURN.push({key:i.key,layer:'hall',x:p[0],z:p[1],ry:i.ry+C.ry,floorY:oy+i.y,ceilingY:oy+i.y+q.h,hall:H.id});site.pieces++;}
     else xhBlock(i,col);}}
   for(const lg of F.loggias.filter(r=>r.range===g.id&&r.level===lv)){const lw=lg.x1-lg.x0,ld=lg.z1-lg.z0;vB('vStone',(lg.x0+lg.x1)/2,y-.06,(lg.z0+lg.z1)/2,lw,.06,ld,0,col.stone);
    for(const px of[lg.x0+.3,lg.x1-.3])for(const pz of[lg.z0+.3,lg.z1-.3])vPst(XT_SHAFT,px,y,pz,.14,1.0*s,col.tim);}};
  let y=pl;
  for(let lv=0;lv<g.levels.length;lv++){const h=g.levels[lv];
   if(cut==='ground'){if(lv===0)open(0,y);}
   else if(cut==='upper'){if(lv===0)solid(0,y,h);else open(1,y);}
   else solid(lv,y,h);
   y+=h;}
  if(cut==='upper'&&!up(g)){xtFlatRoof(cx,yTop(g),gz,w,d,0,col.wall,{});}
  if(!cut){   /* the roof, the band under it, the windows on the faces that look out, the doors on the court */
   xtFlatRoof(cx,yTop(g),gz,w,d,0,col.wall,H.slots.band==='kemar'&&!/^shed|^apart/.test(g.id)?{band:true,gold:true}:{});
   if(H.slots.band==='paint'&&!/^shed|^apart/.test(g.id))for(const f of['N','S','E','W'])xhFace(XT_MATTE,f,f==='E'?g.x1:f==='W'?g.x0:cx,yTop(g)-.7,f==='S'?g.z1:f==='N'?g.z0:gz,(f==='N'||f==='S'?w:d)+.02,.45,.03,0,col.em);
   const outs=g.id==='front'?['S']:g.id==='left'?['W']:g.id==='right'?['E']:['E','W','N'];let yy=pl;
   for(let lv=0;lv<g.levels.length;lv++){for(const f of outs)xhWindows(H,g,f,yy,col,s);yy+=g.levels[lv];}
   for(const q of F.rooms.filter(r=>r.range===g.id&&r.level===0)){const f=q.face,ry=f==='S'?0:f==='N'?Math.PI:f==='E'?Math.PI/2:-Math.PI/2,sg=f==='S'||f==='E'?1:-1,ax=f==='N'||f==='S';
    vnDoor(q.door[0]+(ax?0:sg*.02),q.y,q.door[1]+(ax?sg*.02:0),ry,Math.min(1.2*s,(ax?q.x1-q.x0:q.z1-q.z0)-.6),Math.min(2.1*s,q.h-.4),XT_MATTE,col.band,col.dark,false);}}}
 /* the yard's wall where no range stands, its back gate */
 if(!cut||cut==='ground'){const c=F.court,wh=2.6*s,t=.5,has=id=>F.ranges.some(g=>g.id===id);
  if(!has('left'))vB(XT_MATTE,c.x0-t/2+.0,pl*.5,(c.z0+c.z1)/2,t,wh,c.z1-c.z0,0,col.wall);
  if(!has('right'))vB(XT_MATTE,c.x1+t/2,pl*.5,(c.z0+c.z1)/2,t,wh,c.z1-c.z0,0,col.wall);
  for(const sg of[-1,1]){const a=sg<0?c.x0:1.6,b=sg<0?-1.6:c.x1;if(b-a>.2)vB(XT_MATTE,(a+b)/2,pl*.5,c.z0-t/2,b-a,wh,t,0,col.wall);}}
 /* the gate: its passage's jambs, its lintel or arch, the two leaves standing open, the sign and the crown over it */
 {const g=F.gate,gx=(g.x0+g.x1)/2,z=g.z,beside=F.kind==='hallyard';
  if(beside&&cut!=='upper'){for(const x of[g.x1+.3])vB(XT_MATTE,x,0,z-.4,.6,g.h+1.2,.8,0,col.wall);vB(XT_MATTE,gx,g.h,z-.4,g.w+.6,1.2,.8,0,col.wall);}
  if(cut!=='upper'){if(H.slots.gate==='gate.arch')for(const sg of[-1,1]){vB(XT_MATTE,gx+sg*(g.w/2-.25),g.h-.5,z-.05,.5,.5,.2,0,col.wall);vB(XT_MATTE,gx+sg*(g.w/2-.55),g.h-.22,z-.05,.3,.22,.2,0,col.wall);}
   else vB('vWood',gx,g.h-.28,z-.05,g.w+.5,.28,.3,0,col.dark);
   for(const sg of[-1,1])vB('vWood',gx+sg*(g.w/2-.05),pl*.5,z-.2-g.w*.24,.09,g.h-.4,g.w*.48,0,col.dark);}
  if(!cut){const sy=g.h+(beside?.25:.6);if(H.slots.sign==='sign.roundel'){vB(XT_MATTE,gx,sy,z+.03,1.3,1.3,.06,0,col.gold);vB(XT_MATTE,gx,sy+.12,z+.07,1.06,1.06,.05,0,col.em);}
   else{vB('vWood',gx,sy,z+.03,Math.min(g.w,2.6),.7,.06,0,col.dark);vB(XT_MATTE,gx,sy+.08,z+.07,Math.min(g.w,2.6)-.2,.54,.04,0,col.em);}
   const fr=F.ranges[0],top=beside?g.h+1.2:pl+fr.levels.reduce((a,b)=>a+b,0)+.9;
   if(H.slots.gatecrown==='crown.gilt'){vB(XT_MATTE,gx,top,z-F.D*.5*(beside?0:1)-(beside?.4:0),g.w+1.6,.9,beside?1.2:2.4,0,col.wall);xtFlatRoof(gx,top+.9,z-F.D*.5*(beside?0:1)-(beside?.4:0),g.w+1.6,beside?1.2:2.4,0,col.gold,{parapet:.2,corner:'gold'});}
   else if(!beside)vB(XT_MATTE,gx,top,z-.4,g.w+1.2,.6,.8,0,col.wall);}}
 /* the gallery to the rooms upstairs along the court's faces, and the flight */
 if(F.gallery&&cut!=='ground'){const gy=F.gallery.y,gw=F.gallery.w,c=F.court;
  for(const g of F.ranges.filter(up)){const front=g.id==='front',left=g.id==='left';
   if(front){vB('vWood',(c.x0+c.x1)/2,gy-.18,c.z1-gw/2,c.x1-c.x0,.18,gw,0,col.dark);vB(XT_MATTE,(c.x0+c.x1)/2,gy+.9,c.z1-gw,c.x1-c.x0,.07,.07,0,col.band);
    for(let k=0;k<=Math.round((c.x1-c.x0)/3);k++)vPst(XT_SHAFT,c.x0+(c.x1-c.x0)*k/Math.max(1,Math.round((c.x1-c.x0)/3)),pl*.5,c.z1-gw,.09,gy-pl*.5-.18,col.tim);}
   else{const x=left?c.x0+gw/2:c.x1-gw/2,xe=left?c.x0+gw:c.x1-gw;vB('vWood',x,gy-.18,(c.z0+c.z1)/2,gw,.18,c.z1-c.z0,0,col.dark);vB(XT_MATTE,xe,gy+.9,(c.z0+c.z1)/2,.07,.07,c.z1-c.z0,0,col.band);
    for(let k=0;k<=Math.round((c.z1-c.z0)/3);k++)vPst(XT_SHAFT,xe,pl*.5,c.z0+(c.z1-c.z0)*k/Math.max(1,Math.round((c.z1-c.z0)/3)),.09,gy-pl*.5-.18,col.tim);}}
  const st=F.stair,n=Math.max(4,Math.round((st.y1-st.y0)/.19)),rise=(st.y1-st.y0)/n,tr=(st.x1-st.x0)/n;
  for(let k=0;k<n;k++)vB('vWood',st.x0+tr*(k+.5),pl*.5,(st.z0+st.z1)/2,tr+.01,st.y0-pl*.5+rise*(k+1),st.z1-st.z0,0,col.dark);}
 /* what a visitor remembers, where it stands outside: a standard in a company's or a bourse's yard; a guild's own on the street or in its court */
 if(!cut){const c=F.court,mx=(c.x0+c.x1)/2,mz=(c.z0+c.z1)/2,k=H.style.owner;xtReg('what a visitor remembers: '+P.show.name,mx,mz,2,4);
  if(H.style.kind!=='guild'){vPst(XT_SHAFT,mx,pl*.5,mz,.08,9*Math.max(1,s*.8),col.dark);vB('vClothB',mx+.9,pl*.5+6.4*Math.max(1,s*.8),mz,1.7,2.2,.04,0,col.em);vB('vStone',mx,pl*.5,mz,1.2,.4,1.2,0,col.stone);}
  else if(k==='masons'){for(let i=0;i<12;i++)vB('vStone',c.x0+1+(c.x1-c.x0-2)*(i+.5)/12,pl*.5,c.z0+1,.5,.5+.12*(i%4),.5,0,col.stone);}
  else if(k==='farmers'||k==='goldsmiths'){const g=F.gate,x=g.x0-2.2;for(const sx of[-1,1])for(const sz of[0,1])vPst(XT_SHAFT,x+sx*.9,0,g.z+.5+sz*1.4,.07,2.6,col.tim);vB('vClothB',x,2.6,g.z+1.2,2.2,.08,1.9,0,col.em);vB('vWood',x,0,g.z+1.2,1.3,1.0,.6,0,col.dark);vB('xGoldB',x,1.0,g.z+1.2,.9,.5,.08,0,col.gold);}
  else if(k==='alchemists'){const a=F.rooms.find(q=>q.apart!=null);if(a)vB('xEarthB',(a.x0+a.x1)/2,0,a.z1+4,Math.max(a.x1-a.x0,F.span*.7),2.4,3,0,col.earth);}
  else if(k==='miners'){vB('vWood',mx,pl*.5+1,c.z0+.1,Math.min(6,c.x1-c.x0-1),1.6,.08,0,col.dark);for(let i=0;i<40;i++)vB('xGoldB',mx-2.6+(i%10)*.58,pl*.5+1.15+Math.floor(i/10)*.36,c.z0+.15,.12,.12,.03,0,col.gold);}
  else{vPst(XT_SHAFT,mx,pl*.5,mz,.06,4,col.dark);vB('vClothB',mx+.5,pl*.5+2.8,mz,.9,1.1,.04,0,col.em);}}
 return site;}
function xhBuild(G,o,dflt){o=Object.assign({},dflt,o);const v=o.v|0;
 const H=o.hall||XHALL.hall({kind:o.kind,trade:o.trade,rank:o.rank,tradition:o.tradition,bourse:o.bourse,atm:o.atm,masters:o.masters,seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(36301,v,0),
  id:o.id!=null?o.id:undefined,world:o.world});
 const Hc=o.cut?Object.assign({},H,{id:H.id+'.'+o.cut}):H;G.userData.xhall=Hc;xhDraw(Hc,o);}
XA.def({key:'xa_hall_lodge',name:'Guild lodge',family:'Guild and mercenary halls',tags:XTAG_GUILD,w:26,d:52,h:8,fw:25,fd:51,nv:2,build:(G,o)=>{reseed(36311+(o.v|0));xhBuild(G,o,{kind:'guild',trade:'masons',rank:'lodge'});}});
XA.def({key:'xa_hall_town',name:'Guild hall',family:'Guild and mercenary halls',tags:XTAG_GUILD,w:28,d:62,h:11,fw:27,fd:61,nv:2,build:(G,o)=>{reseed(36321+(o.v|0));xhBuild(G,o,{kind:'guild',trade:'masons',rank:'hall'});}});
XA.def({key:'xa_hall_great',name:'Great guild hall',family:'Guild and mercenary halls',tags:XTAG_GUILD,w:52,d:96,h:12,fw:51,fd:95,nv:2,build:(G,o)=>{reseed(36331+(o.v|0));xhBuild(G,o,{kind:'guild',trade:'masons',rank:'great'});}});
XA.def({key:'xa_hall_company',name:'Mercenary company\'s hall',family:'Guild and mercenary halls',tags:XTAG_MIL(['multi-family dwelling']),w:46,d:112,h:12,fw:45,fd:111,nv:2,build:(G,o)=>{reseed(36341+(o.v|0));xhBuild(G,o,{kind:'company',tradition:'MC-03',rank:'hall'});}});
XA.def({key:'xa_hall_bourse',name:'Hiring bourse',family:'Guild and mercenary halls',tags:XTAG_MIL(['multi-family dwelling']),w:40,d:60,h:12,fw:39,fd:59,nv:1,build:(G,o)=>{reseed(36351+(o.v|0));xhBuild(G,o,{kind:'bourse',bourse:'two-horns-courts'});}});
