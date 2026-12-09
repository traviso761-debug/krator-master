/* ================================================================= THE VERNACULAR'S HELPER LAYER: a guild hall or a mercenary hall, drawn (vnhDraw)
   [draw] Step H3 of core/modhouse/PLAN-GUILD-AND-MERCENARY-HALLS.md (the owner, 2026-12-07: "do h3"). One drawer for every kit
   that draws through the Vernacular's helpers (69c: vB, vPst, vnDoor, vnWin, the roofs): the Iziz Vernacular (87hs-iz-halls.js)
   and the Iron Republic (kits/highlands/extra/87hs-rep-halls.js) read it in place. core/hall says what a hall holds, where
   each room stands and what is set down in it (KHALL: the kit's engine E is a KHALL.spec); this draws that record. A kit gives
   a DRESS and nothing else:
     D.seed            the base of the drawer's seeds (a kit's own range)
     D.cols(H)         the colours: wall, inner, em (the owner's emblem), band, white, stone, dark, tim, gold, earth, straw,
                       bronze, iron, roof, anc (an Ancient shell's concrete)
     D.it              the kit items: wall, inner, plinth, yard (the yard wall), shed (a shed's wall), earth
     D.roof(x, y, z, w, d, ry, col, H, g)      a range's roof on its wall head: w along the ridge, d the span
     D.win(x, y, z, ry, w, h, col, H, slit)    a window on a face, its sill at y
     D.door(x, y, z, ry, w, h, col, H)         a door on a face
     D.band(g, y, col, H, rich)                the band under a range's eaves (optional)
   The bodies are solid; a cut shows the rooms (o.cut 'ground' | 'upper' | 'top': the storeys below it solid, that storey's
   rooms opened with a metre of their walls and everything the layout sets down, nothing above). A catalog piece is handed to
   the page's furnishing pass (VNH_FURN: 94h-vnh-hall-furnish.js); whatever the catalog does not hold is a plain stand-in.
   THE REUSE FRAME (frame.shell): the Ancient shell is drawn from the record's own measure with the Ancients core's surfaces
   (gridSurface, MAT.concrete: the hexagon of the Watch, the waved drum of the Reliquary, a floor at a time), with its own
   yard wall, wing and tower where it has them. It is the shell's MEASURE, not the Ancients kit's piece: the decay, the glass
   and the arcade are that kit's (kits/ancients 73-police.js, 89-lab.js), which Iziz's city draws (settlements/iziz/src
   77-anc-guilds.js). The settlers' ranges behind are in the kit's dress.
   VNH_SITES: every hall drawn on a page, {id, H, cut, pieces, layout}: the page's checks read it. */
const VNH_SITES=[],VNH_FURN=[];
const vnhRy=f=>f==='S'?0:f==='N'?Math.PI:f==='E'?Math.PI/2:-Math.PI/2;
/* a box on a wall's face: (x, z) on the face, out along its normal by o; face 'N' -z, 'S' +z, 'E' +x, 'W' -x; w along the wall */
function vnhFace(item,face,x,y,z,w,h,t,o,c){const ax=face==='N'||face==='S',s=face==='S'||face==='E'?1:-1;
 if(ax)vB(item,x,y,z+s*(o+t/2),w,h,t,0,c);else vB(item,x+s*(o+t/2),y,z,t,h,w,0,c);}
/* what the layout names and the catalog does not hold, as plain stand-ins (a piece role with no catalog key included) */
function vnhBlock(i,col,D){const x=i.x,y=i.y,z=i.z,w=i.w,d=i.d,b=i.block,lw=w>=d,W=D.it.wall;
 if(b==='seat'){vB('vWood',x,y,z,w*.9,.42,d*.9,0,col.tim);vB('vClothB',x,y+.42,z,w*.8,.05,d*.8,0,col.em);}
 else if(b==='bed'){vB('vWood',x,y,z,w,i.h*.5,d,0,col.tim);vB('vClothB',x,y+i.h*.5,z,w*.94,.14,d*.94,0,col.white);}
 else if(b==='bunk'){for(const sx of[-1,1])for(const sz of[-1,1])vB('vWood',x+sx*(w/2-.04),y,z+sz*(d/2-.04),.08,1.75,.08,0,col.dark);
  for(const yy of[.3,1.25]){vB('vWood',x,y+yy,z,w,.08,d,0,col.tim);vB('vClothB',x,y+yy+.08,z,w*.9,.1,d*.92,0,col.white);}}
 else if(b==='strongbox'){for(const yy of[0,.52]){vB('vIron',x,y+yy,z,w,.48,d,0,col.iron);vB('vIron',x,y+yy+.2,z,w+.03,.07,d+.03,0,col.bronze);}}
 else if(b==='paychest'){vB('vWood',x,y,z,w,.7,d,0,col.dark);for(const s of[-1,1])vB('vIron',x+(lw?s*w*.3:0),y,z+(lw?0:s*d*.3),lw?.07:w+.03,.72,lw?d+.03:.07,0,col.iron);}
 else if(b==='rack'){vB('vWood',x,y,z,lw?w:.08,1.9,lw?.08:d,0,col.dark);for(let k=0;k<5;k++){const t=(k+.5)/5-.5;vB('vIron',x+(lw?t*w:0),y+.3,z+(lw?0:t*d),.04,1.5,.04,0,col.iron);}}
 else if(b==='counter'){vB('vWood',x,y,z,w,.95,d,0,col.tim);vB('vWood',x,y+.95,z,w+.08,.06,d+.08,0,col.dark);}
 else if(b==='desk'){vB('vWood',x,y+.74,z,w,.06,d,0,col.dark);for(const sx of[-1,1])for(const sz of[-1,1])vB('vWood',x+sx*(w/2-.06),y,z+sz*(d/2-.06),.07,.74,.07,0,col.tim);vB('vClothB',x,y+.8,z,w*.4,.03,d*.5,0,col.white);}
 else if(b==='scale'){vPst('vPost',x,y,z,.04,1.5,col.iron);vB('vIron',x,y+1.4,z,lw?w*.9:.04,.04,lw?.04:d*.9,0,col.iron);
  for(const s of[-1,1])vB('vIron',x+(lw?s*w*.4:0),y+.95,z+(lw?0:s*d*.4),.28,.03,.28,0,col.bronze);}
 else if(b==='forge'){vB('vStone',x,y,z,w,.85,d,0,col.stone);vB('vEmber',x,y+.85,z,w*.5,.06,d*.5,0);vB('vIron',x,y+1.9,z,w*.8,.5,d*.8,0,col.iron);}
 else if(b==='still'){vPst('vPost',x,y,z,Math.min(w,d)*.42,1.0,col.bronze);vBall('vBallW',x,y+1.15,z,Math.min(w,d)*.3,col.bronze);vBeam([x,y+1.4,z],[x+(lw?w*.45:0),y+.7,z+(lw?0:d*.45)],.06,col.bronze,'vIron');}
 else if(b==='workbench'){vB('vWood',x,y+i.h-.08,z,w,.08,d,0,col.tim);for(const sx of[-1,1])for(const sz of[-1,1])vB('vWood',x+sx*(w/2-.08),y,z+sz*(d/2-.08),.08,i.h-.08,.08,0,col.dark);}
 else if(b==='stall'){vB(D.it.earth,x,y,z,w*.96,.04,d*.96,0,col.straw);vB('vWood',x+(lw?0:-w/2+.04),y,z+(lw?-d/2+.04:0),lw?w:.08,i.h,lw?.08:d,0,col.tim);
  vB('vWood',x+(lw?-w/2+.04:0),y,z+(lw?0:-d/2+.04),lw?.08:w,i.h*.8,lw?d:.08,0,col.tim);}
 else if(b==='shelf'){vB('vWood',x,y,z,w,i.h,d,0,col.dark);for(let k=0;k<3;k++)vB('vClothB',x,y+.25+k*i.h/3.4,z,w*.92,i.h/5,d*1.04,0,k%2?col.em:col.straw);}
 else if(b==='gun'){vBeam([x,y+.75,z-d/2+.3],[x,y+.85,z+d/2-.2],.16,col.bronze,'vIron');for(const sx of[-1,1])vB('vWood',x+sx*(w/2-.08),y,z+.2,.1,1.1,1.1,0,col.dark);vB('vWood',x,y+.3,z-d/2+.5,.5,.2,1.6,0,col.tim);}
 else if(b==='wain'){vB('vWood',x,y+.6,z,w*.8,1.1,d*.9,0,col.tim);for(const sx of[-1,1])for(const sz of[-1,1])vB('vWood',x+sx*(w/2-.1),y,z+sz*d*.3,.12,1.1,1.1,0,col.dark);
  for(let k=0;k<3;k++)vBeam([x-w*.25+k*w*.25,y+1.7,z-d*.4],[x-w*.25+k*w*.25,y+2.3,z+d*.4],.12,col.iron);}
 else if(b==='walker'){for(const sx of[-1,1])vB('vIron',x+sx*w*.28,y,z,.7,i.h*.55,1.1,0,col.iron);vB('vIron',x,y+i.h*.55,z,w*.7,i.h*.33,d*.6,0,col.iron);vB('vIron',x,y+i.h*.88,z+d*.1,w*.3,i.h*.12,d*.3,0,col.dark);}
 else if(b==='hull'){vB('vWood',x,y+.3,z,w*.8,1.2,d*.8,0,col.tim);vB('vWood',x,y+.3,z+d*.44,w*.4,1.2,d*.12,0,col.tim);vB('vWood',x,y+.3,z-d*.44,w*.4,1.2,d*.12,0,col.tim);vPst('vPost',x,y+1.5,z,.08,5,col.dark);}
 else if(b==='booth'){vB('vWood',x,y+.8,z,w*.8,.08,d*.4,0,col.tim);for(const sx of[-1,1])vPst('vPost',x+sx*w*.42,y,z-d*.4,.05,2.2,col.dark);vB('vClothB',x,y+2.1,z-d*.1,w,.06,d*.8,0,col.em);}
 else if(b==='cell'){vB(W,x,y,z-d/2+.05,w,2.2,.1,0,col.stone);for(let k=0;k<=5;k++)vPst('vPost',x-w/2+w*k/5,y,z+d/2-.05,.025,2.2,col.iron);}
 else if(b==='tent'){vB('vClothB',x,y,z,w*.9,1.3,d*.9,0,col.white);vB('vClothB',x,y+1.3,z,w*.5,.7,d*.5,0,col.em);}
 else if(b==='stack'){for(let k=0;k<3;k++)vB('vWood',x,y+k*.4,z,w*(1-k*.2),.38,d,0,col.tim);}
 else if(b==='lane'){vB(D.it.earth,x,y+.005,z,w*.9,.02,d,0,col.earth);}
 else if(b==='standard'){vPst('vPost',x,y,z,.035,i.h,col.dark);vB('vClothB',x,y+i.h-1.1,z,.5,1,.03,0,col.em);}
 else if(b==='perch'){vPst('vPost',x,y,z,.12,i.h,col.tim);vB('vWood',x,y+i.h,z,w*.8,.14,.14,0,col.tim);}
 else if(b==='hanglamp'){vPst('vPost',x,y,z,.1,.18,col.bronze);vBall('vBulb',x,y+.08,z,.07);}
 else vB('vStone',x,y,z,w,Math.max(.1,i.h),d,0,col.stone);}
/* a ring of a shell's plan as a surface: a wall from y0 to y1 (grow: metres out from the floor's outline to the skin), or a floor */
function vnhRing(G,P,y0,y1,grow,flat){const N=P.length,pt=u=>{const p=P[Math.round(u*N)%N],r=Math.hypot(p[0],p[1])||1,k=(r+grow)/r;return[p[0]*k,p[1]*k];};
 const geo=flat?gridSurface((u,v)=>{const p=pt(u);return[p[0]*v,y0,p[1]*v];},N,1,{uS:N/4,vS:4}):gridSurface((u,v)=>{const p=pt(u);return[p[0],y0+v*(y1-y0),p[1]];},N,1,{uS:N/4,vS:(y1-y0)/3});
 return mesh(geo,MAT.concrete,G);}
/* the Ancient shell of a reuse hall: solid floors below the cut, the cut floor open, the passage and the stair, the door */
function vnhShell(G,H,D,col,cutLv,site,L,C){const F=H.frame,S=F.shell,LV=S.levels,b=S.bay,oy=C.o.y==null?0:C.o.y;
 vnReg(S.name+' (the shell, to its measure)',0,0,Math.hypot(S.skin[0][0],S.skin[0][1]),S.top);
 for(let lv=0;lv<LV.length;lv++){const q=LV[lv],top=lv+1<LV.length?LV[lv+1].y:S.top,O=S.outline[lv];
  if(cutLv!=null&&lv>cutLv)break;
  if(cutLv===lv){   /* this floor opened: its slab, a metre of the skin, the passage, each room and what it holds */
   vnhRing(G,O,q.y-.02,0,.35,true);vnhRing(G,O,lv?LV[lv-1].y+LV[lv-1].h:0,q.y+1,.35,false);vnhRing(G,O,q.y,q.y+1,.05,false);
   vB('vStone',0,q.y-.01,(S.passage.z0+S.passage.z1)/2,b-.2,.03,S.passage.z1-S.passage.z0,0,col.stone);
   vB('vStone',0,q.y,(F.stair.z0+F.stair.z1)/2,b-.3,.5,b-.3,0,col.dark);vnReg('the shell\'s stair',0,(F.stair.z0+F.stair.z1)/2,b/2,q.y+q.h);
   for(const r of F.rooms.filter(r=>r.range==='shell'&&r.level===lv))vnhRoom(H,D,col,r,L,site,C,oy,F.scale==null?1:F.scale);}
  else{vnhRing(G,O,lv?q.y-.3:0,top,.35,false);   /* a solid floor: its skin, a dark band where the Ancients' glass ran */
   vnhRing(G,O,q.y+q.h*.38,q.y+q.h*.38+.02,.37,false);
   if(lv+1===LV.length||cutLv===lv+1)vnhRing(G,O,top,0,.35,true);}}
 if(cutLv==null||cutLv>0){const dr=S.door,th=Math.atan2(dr.z,dr.x),ry=Math.PI/2-th;D.door(dr.x*1.03,LV[0].y,dr.z*1.03,ry,dr.w,dr.h,col,H);}
 if(cutLv==null&&S.tower){const t=S.tower;vPst('vPost',t.x,t.y,t.z,.7,t.h,col.anc);vBall('vBallW',t.x,t.y+t.h,t.z,1.6,col.anc,.7);vnReg(t.name,t.x,t.z,2,t.y+t.h+2);}}
/* a room opened: its floor, a metre of its walls with the door's gap, what the layout sets down in it */
function vnhRoom(H,D,col,q,L,site,C,oy,s){const qw=q.x1-q.x0,qd=q.z1-q.z0,qx=(q.x0+q.x1)/2,qz=(q.z0+q.z1)/2,t=.22,wh=1.0*s,y=q.y;
 vnReg(q.name,qx,qz,Math.max(qw,qd)/2,y+2);vB('vWood',qx,y-.06,qz,qw,.06,qd,0,q.own?col.tim:col.inner);
 for(const f of['N','S','E','W']){const ax=f==='N'||f==='S',len=ax?qw:qd,px=f==='E'?q.x1-t/2:f==='W'?q.x0+t/2:qx,pz=f==='S'?q.z1-t/2:f==='N'?q.z0+t/2:qz;
  if(f===q.face){const dw=Math.min(1.2*s,len-.6),h2=(len-dw)/2;for(const sg of[-1,1]){const off=sg*(dw/2+h2/2);vB(D.it.inner,ax?px+off:px,y,ax?pz:pz+off,ax?h2:t,wh,ax?t:h2,0,col.inner);}}
  else vB(D.it.inner,px,y,pz,ax?len:t,wh,ax?t:len,0,col.inner);}
 for(const i of L.items){if(i.room!==q.id)continue;
  if(i.kind==='piece'){const p=loc(C.x,C.z,i.x,i.z,C.ry);VNH_FURN.push({key:i.key,layer:'hall',x:p[0],z:p[1],ry:i.ry+C.ry,floorY:oy+i.y,ceilingY:oy+i.y+q.h,hall:H.id});site.pieces++;}
  else vnhBlock(i,col,D);}}
function vnhDraw(G,E,H,D,o){o=o||{};reseed(D.seed+(H.seed%97));const F=H.frame,P=F.prog,col=D.cols(H),ht=F.heights,pl=ht.plinth,s=F.scale==null?1:F.scale,cut=o.cut||null,C=VERN.cur,oy=C.o.y==null?0:C.o.y;
 const nLv=F.shell?F.shell.levels.length:F.storeys,cutLv=cut==='ground'?0:cut==='upper'?Math.min(1,nLv-1):cut==='top'?nLv-1:null;
 const L=E.layout(H),site={id:H.id,H,cut,pieces:0,layout:L};VNH_SITES.push(site);
 const zmin=Math.min.apply(null,F.ranges.map(g=>g.z0).concat([F.court.z0])),zmax=Math.max.apply(null,F.ranges.map(g=>g.z1).concat([F.court.z1])),cz=(zmin+zmax)/2,W=D.it.wall;
 vnReg(P.name,0,cz,Math.max(F.span,zmax-zmin)/2,pl+ht.h0+(F.storeys>1?ht.h1:0)+1);
 /* the yard's paving */
 vB('vStone',(F.court.x0+F.court.x1)/2,0,(F.court.z0+F.court.z1)/2,F.court.x1-F.court.x0,Math.min(.22,pl*.5),F.court.z1-F.court.z0,0,col.stone);
 const yFl=Math.min(.22,pl*.5),yTop=g=>pl+g.levels.reduce((a,b)=>a+b,0),up=g=>g.levels.length>1,host=g=>!g.shell;
 if(F.shell)vnhShell(G,H,D,col,cutLv,site,L,C);
 for(const g of F.ranges){if(g.id==='shell')continue;const w=g.x1-g.x0,d=g.z1-g.z0,cx=(g.x0+g.x1)/2,gz=(g.z0+g.z1)/2,front=g.id==='front',gt=F.gate,anc=!host(g),shed=/^shed|^apart/.test(g.id);
  const wi=anc?'vStone':shed?D.it.shed:W,wc=anc?col.anc:col.wall;
  vB(anc?'vStone':D.it.plinth,cx,0,gz,w+.3,pl,d+.3,0,anc?col.anc:col.stone);
  const solid=(lv,y,h)=>{   /* a storey as a block; the front range's ground storey leaves the gate's passage where it runs through */
   if(front&&lv===0&&gt.x0>g.x0+.05&&gt.x1<g.x1-.05){vB(wi,(g.x0+gt.x0)/2,y,gz,gt.x0-g.x0,h,d,0,wc);vB(wi,(gt.x1+g.x1)/2,y,gz,g.x1-gt.x1,h,d,0,wc);
    vB(wi,(gt.x0+gt.x1)/2,y+gt.h,gz,gt.w,h-gt.h,d,0,wc);}else vB(wi,cx,y,gz,w,h,d,0,wc);};
  const open=(lv,y)=>{for(const q of F.rooms.filter(r=>r.range===g.id&&r.level===lv))vnhRoom(H,D,col,q,L,site,C,oy,s);
   for(const lg of F.loggias.filter(r=>r.range===g.id&&r.level===lv)){vB('vStone',(lg.x0+lg.x1)/2,y-.06,(lg.z0+lg.z1)/2,lg.x1-lg.x0,.06,lg.z1-lg.z0,0,col.stone);
    for(const px of[lg.x0+.3,lg.x1-.3])for(const pz of[lg.z0+.3,lg.z1-.3])vPst('vPost',px,y,pz,.14,1.0*s,col.tim);}};
  let y=pl,roofed=true;
  for(let lv=0;lv<g.levels.length;lv++){const h=g.levels[lv];
   if(cutLv==null)solid(lv,y,h);else if(lv<cutLv)solid(lv,y,h);else if(lv===cutLv){open(lv,y);roofed=false;}
   y+=h;}
  if(cutLv!=null&&cutLv>=g.levels.length)roofed=true;   /* a range lower than the cut keeps its roof */
  if(!roofed)continue;
  if(anc){vB('vStone',cx,yTop(g),gz,w+.2,.25,d+.2,0,col.anc);
   if(g.id==='wing'){const n=Math.max(2,Math.round(d/7));for(let k=0;k<n;k++)vnhFace('vDarkB','E',g.x1,pl,g.z0+d*(k+.5)/n,Math.min(3.2,d/n-1),g.levels[0]*.8,.06,0,null);vnReg(F.shell.wing.name,cx,gz,Math.max(w,d)/2,yTop(g));}
   continue;}
  const longX=w>=d;D.roof(cx,yTop(g),gz,longX?w:d,longX?d:w,longX?0:Math.PI/2,col,H,g);
  if(cutLv!=null)continue;
  /* the band under the eaves, the windows on the faces that look out, the doors on the court */
  if(D.band&&!shed)D.band(g,yTop(g),col,H,H.slots.band===E.ID('band.rich'));
  const outs=g.id==='front'?['S']:g.id==='left'?['W']:g.id==='right'?['E']:/^added/.test(g.id)?['N']:['E','W','N'],slit=H.slots.win==='win.slit';let yy=pl;
  for(let lv=0;lv<g.levels.length;lv++){for(const f of outs){const ax=f==='N'||f==='S',len=ax?w:d,n=Math.max(1,Math.floor(len/3.2)),fx=f==='E'?g.x1:g.x0,fz=f==='S'?g.z1:g.z0;
    for(let i=0;i<n;i++){const a=(ax?g.x0:g.z0)+len*(i+.5)/n,x=ax?a:fx,z=ax?fz:a;
     if(gt&&f==='S'&&front&&x>gt.x0-.8&&x<gt.x1+.8)continue;
     D.win(x,yy+1.15*s,z,vnhRy(f),slit?.24:.8*s,slit?1.1*s:1.15*s,col,H,slit);}}
   yy+=g.levels[lv];}
  for(const q of F.rooms.filter(r=>r.range===g.id&&r.level===0)){const f=q.face,sg=f==='S'||f==='E'?1:-1,ax=f==='N'||f==='S';
   D.door(q.door[0]+(ax?0:sg*.02),q.y,q.door[1]+(ax?sg*.02:0),vnhRy(f),Math.min(1.2*s,(ax?q.x1-q.x0:q.z1-q.z0)-.6),Math.min(2.1*s,q.h-.4),col,H);}}
 /* the yard's wall where no range stands: an Ancient shell's own wall where it has one, the kit's elsewhere */
 if(cutLv==null||cutLv===0){const c=F.court,t=.5,has=id=>F.ranges.some(g=>g.id===id),S=F.shell,own=S&&S.yard,gt=F.gate;
  const wall=(x0,x1,z0,z1,a)=>{if(x1-x0<.05&&z1-z0<.05)return;const it=a?'vStone':D.it.yard,cc=a?col.anc:col.wall,wh=a?S.yard.wall:2.6*s;
   vB(it,(x0+x1)/2,yFl,(z0+z1)/2,Math.max(t,x1-x0),wh,Math.max(t,z1-z0),0,cc);};
  if(own){const Y=S.yard,gx0=gt.x0,gx1=gt.x1;
   wall(Y.x0,gx0,Y.z1-t,Y.z1,true);wall(gx1,Y.x1,Y.z1-t,Y.z1,true);wall(Y.x0,Y.x0+t,Y.z0,Y.z1,true);
   wall(Y.x1-t,Y.x1,Y.z0,S.wing?Math.min(Y.z1,S.wing.z0):Y.z1,true);if(S.wing&&S.wing.z1<Y.z1)wall(Y.x1-t,Y.x1,S.wing.z1,Y.z1,true);
   if(c.z0<Y.z0-.05){wall(c.x0,c.x0+t,c.z0,Y.z0,false);wall(c.x1-t,c.x1,c.z0,Y.z0,false);if(!F.ranges.some(g=>/^added/.test(g.id)))wall(c.x0,c.x1,c.z0-t,c.z0,false);}
   else if(!F.ranges.some(g=>/^added/.test(g.id)))wall(Y.x0,Y.x1,Y.z0,Y.z0+t,true);}
  else{if(!has('left'))wall(c.x0-t,c.x0,c.z0,c.z1,false);if(!has('right'))wall(c.x1,c.x1+t,c.z0,S?gt.z:c.z1,false);
   if(!F.ranges.some(g=>/^added/.test(g.id)))for(const sg of[-1,1]){const a=sg<0?c.x0:(c.x0+c.x1)/2+1.6,bb=sg<0?(c.x0+c.x1)/2-1.6:c.x1;wall(a,bb,c.z0-t,c.z0,false);}}}
 /* the gate: its jambs, its lintel or arch, the two leaves standing open, the sign and what crowns it */
 {const g=F.gate,gx=(g.x0+g.x1)/2,z=g.z,S=F.shell,beside=F.kind==='hallyard'||!!S,anc=!!(S&&g.own),gi=anc?'vStone':W,gc=anc?col.anc:col.wall,low=cutLv==null||cutLv===0;
  if(beside&&low){for(const x of anc?[g.x0-.3,g.x1+.3]:[g.x1+.3])vB(gi,x,0,z-.4,.6,g.h+1.2,.8,0,gc);vB(gi,gx,g.h,z-.4,g.w+.6,1.2,.8,0,gc);}
  if(low){if(H.slots.gate===E.ID('gate.arch'))for(const sg of[-1,1]){vB(gi,gx+sg*(g.w/2-.25),g.h-.5,z-.05,.5,.5,.2,0,gc);vB(gi,gx+sg*(g.w/2-.55),g.h-.22,z-.05,.3,.22,.2,0,gc);}
   else vB('vWood',gx,g.h-.28,z-.05,g.w+.5,.28,.3,0,col.dark);
   for(const sg of[-1,1])vB('vWood',gx+sg*(g.w/2-.05),yFl,z-.2-g.w*.24,.09,g.h-.4,g.w*.48,0,col.dark);}
  if(cutLv==null){const sy=g.h+(beside?.25:.6);
   if(H.slots.sign===E.ID('sign.roundel')){vB(W,gx,sy,z+.03,1.3,1.3,.06,0,col.gold);vB(W,gx,sy+.12,z+.07,1.06,1.06,.05,0,col.em);}
   else{vB('vWood',gx,sy,z+.03,Math.min(g.w,2.6),.7,.06,0,col.dark);vB(W,gx,sy+.08,z+.07,Math.min(g.w,2.6)-.2,.54,.04,0,col.em);}
   const fr=F.ranges[0],top=beside?g.h+1.2:pl+fr.levels.reduce((a,b)=>a+b,0)+.2;
   if(H.slots.gatecrown===E.ID('crown.roof')){const gd=beside?1.4:F.D+.6,gzc=beside?z-.4:z-F.D/2;
    if(beside){D.roof(gx,top,gzc,g.w+1.8,gd,0,col,H,{id:'gate',x0:g.x0,x1:g.x1,z0:gzc-gd/2,z1:gzc+gd/2,levels:[1]});}
    else{vB(W,gx,top,gzc,g.w+2.4,1.6,F.D+.2,0,col.wall);D.roof(gx,top+1.6,gzc,gd,g.w+2.4,Math.PI/2,col,H,{id:'gate',x0:g.x0,x1:g.x1,z0:gzc-gd/2,z1:gzc+gd/2,levels:[1]});}}
   else if(beside)vB(gi,gx,top,z-.4,g.w+1.2,.5,.9,0,gc);}}
 /* the gallery to the rooms upstairs along the court's faces, and the flight */
 if(F.gallery&&cutLv!==0){const gy=F.gallery.y,gw=F.gallery.w,c=F.court;
  for(const g of F.ranges.filter(up)){const front=g.id==='front',left=g.id==='left';
   if(front){vB('vWood',(c.x0+c.x1)/2,gy-.18,c.z1-gw/2,c.x1-c.x0,.18,gw,0,col.dark);vB('vWood',(c.x0+c.x1)/2,gy+.9,c.z1-gw,c.x1-c.x0,.07,.07,0,col.band);
    for(let k=0;k<=Math.round((c.x1-c.x0)/3);k++)vPst('vPost',c.x0+(c.x1-c.x0)*k/Math.max(1,Math.round((c.x1-c.x0)/3)),yFl,c.z1-gw,.09,gy-yFl-.18,col.tim);}
   else{const x=left?c.x0+gw/2:c.x1-gw/2,xe=left?c.x0+gw:c.x1-gw;vB('vWood',x,gy-.18,(c.z0+c.z1)/2,gw,.18,c.z1-c.z0,0,col.dark);vB('vWood',xe,gy+.9,(c.z0+c.z1)/2,.07,.07,c.z1-c.z0,0,col.band);
    for(let k=0;k<=Math.round((c.z1-c.z0)/3);k++)vPst('vPost',xe,yFl,c.z0+(c.z1-c.z0)*k/Math.max(1,Math.round((c.z1-c.z0)/3)),.09,gy-yFl-.18,col.tim);}}
  const st=F.stair,n=Math.max(4,Math.round((st.y1-st.y0)/.19)),rise=(st.y1-st.y0)/n,tr=(st.x1-st.x0)/n;
  for(let k=0;k<n;k++)vB('vWood',st.x0+tr*(k+.5),yFl,(st.z0+st.z1)/2,tr+.01,st.y0-yFl+rise*(k+1),st.z1-st.z0,0,col.dark);}
 /* what a visitor remembers, where it stands outside: the owner's standard in the yard, on a stone foot */
 if(cutLv==null){const c=F.court,S=F.shell,mx=S?(S.yard?c.x0+4:(c.x0+c.x1)/2):(c.x0+c.x1)/2,mz=S&&S.yard?c.z1-4:(c.z0+c.z1)/2,big=H.style.kind!=='guild',hh=(big?9:5)*Math.max(1,s*.8);
  vnReg('what a visitor remembers: '+P.show.name,mx,mz,2,hh);vB('vStone',mx,yFl,mz,1.2,.4,1.2,0,col.stone);vPst('vPost',mx,yFl+.4,mz,big?.08:.06,hh,col.dark);
  vB('vClothB',mx+(big?.9:.55),yFl+.4+hh-(big?2.4:1.4),mz,big?1.7:1.0,big?2.2:1.2,.04,0,col.em);}
 return site;}
