/* ================================================================= XANADU ATITLAN: the stone houses' frame and the defs (kits/xanadu/ATITLAN.md)
   [draw]. xatDraw(H, O) draws a record (88ob, XATMOD.house) with its lot centred at O {x, y, z} (y the street's ground at the lot's
   front): the skirt of block or stone below the ground (a slope shows it), the plinth, the storeys of rubble stone (a party wall is bare
   stone on the lot line), the painted render skins on the front, the open sides and a rich house's back (a wall mural in place of
   the render on the painted span), the string courses, a bare storey's quoins, the dado, the stripe or the Xanadu frieze, the frieze
   and panel murals, then every slot through its part (88oc, XATMOD_DRAW), the roof and its tops.
   The defs xa_atl_poor, xa_atl_middle, xa_atl_rich take o.seed (else o.v mapped to a seed by KRAND), o.id, o.world, o.frame, o.mix,
   o.drop, or o.house (a record, an edit of one); kit_pack's menu options reach them through XMOD_PROTO_OPTS (frame, mix, drop).
   A def's origin is its street floor: a flat house's front ground, a slope form's uphill street (its downhill front F.drop below).
   xa_atl_wall is the retaining wall (o.len, o.hgt, o.fin: XATMOD.RETAIN). The record rides
   on the group (G.userData.xatmod). xa_atl_street is the sheet's showcase: two rows of houses wall to wall climbing a slope, a
   retaining wall between them.
   HOLLOW (the owner, 2026-12-09: "do interiors"): with the interiors on (VERN.interiors, the Vernacular's hollow bodies 69e on the
   page: targets/atitlan/89z-rows.js), every storey a body of the record's interior holds (88ob XATMOD.interior: the undercroft, the
   house or its flats) is drawn through vnBody, four rubble walls cut where its doors and windows stand, and the item's planned
   storeys (floors, partitions, the inside stair) are drawn inside it (69e vnIxStructure); the render and mural skins are cut round
   the same openings, a slab closes each flat's floor over the one below. A cellar stays solid. The item is the record's moved to
   the house's place in the def (xatIxAt), keyed by it; the furnishing pass (targets/atitlan/94a) takes VHOLLOW.jobs. Every
   planned outside door is counted cut in KDOORCUT['xanadu-atitlan'] (kits/interiors/API.md section 7).
   Seeds 36201-36299 (the helpers' own picks, by the house's seed). */
function xatCols(H){const S=H.style,K=KRAND.child(H.seed,'xat-col'),pick=(a,s)=>a[Math.floor(KRAND.unit(KRAND.hash(K,s))*a.length)%a.length];
 const iron=xC(pick([0xb83228,0xe07a2a,0x1a1614,0x2a5aa8],1));
 return{wall:xC(XAT_COL[S.wall]||XAT_COL.white),trim:xC(XAT_COL[S.trim]||XAT_COL.blue),trim2:xC(XAT_COL[S.trim]||XAT_COL.blue),
  block:xC(pick([0xf2eee6,0xe8e2d6,0xdcd6ca],2)),slab:xC(pick([0xe8e2d4,0xdcd4c2],8)),base:S.base==='stone'?xC(pick(XPAL.rubble,3)):xC(0xe8e2d6),
  frame:xC(XAT_COL[S.trim]||XAT_COL.blue),door:xC(pick([0xb02a22,0xb02a22,0x2a5aa8,0x2f8a4a],4)),iron,stone:xC(pick(XPAL.stone,9)),gold:xC(pick(XPAL.gold,10)),
  sheet:xC(XAT_SHEET[S.sheet]||0xffffff),sheetItem:S.sheet==='rust'?'xatSheetRB':'xatSheetB',tank:xC(pick([0xffffff,0xe8f0ea],5)),
  cloth:xC(pick(XPAL.cloth,6)),tim:xC(pick(XPAL.timber,7))};}
const xatRendered=(H,i)=>H.style.finish==='render'||(H.style.finish==='part'&&i<H.frame.storeys-1);
const XAT_DOOR_W={door:1.0,door2:1.6,store:1.9,tienda:2.6};
/* the record's interior moved to the house's place in the def (O: its lot's centre; y the street ground at its front), keyed by it */
function xatIxAt(H,O){const it=JSON.parse(JSON.stringify(H.interior)),q=v=>Math.round(v*1000)/1000,mv=p=>[q(p[0]+O.x),q(p[1]+O.z)];
 for(const B of it.bodies){B.poly=B.poly.map(mv);B.y=q(B.y+O.y);for(const L of B.levels)if(L.poly)L.poly=L.poly.map(mv);for(const d of B.doors)d.at=mv(d.at);for(const d of B.exits||[])d.at=mv(d.at);}
 if(O.x||O.y||O.z)it.key+='@'+[O.x,O.y,O.z].map(q).join(',');return it;}
/* a skin (render or mural, a thin box proud of a face) over a hollow storey, cut round the openings the slots made in that face of its
   body (B.ops: u along the face as 69e's vnFaceOf measures it, y0 and y1 over the body's floor); face 0 front +z, 1 back, 2 east, 3 west */
function xatSkinCut(S){const B=S.B,along=S.face<2,sg=S.face===0||S.face===3?1:-1,c0=along?S.x-B.x:S.z-B.z,half=(along?S.w:S.d)/2;
 const lo=sg>0?c0-half:-(c0+half),hi=lo+2*half,y0=S.y-B.y,y1=y0+S.h;
 const ops=B.ops.filter(o=>o.face===S.face&&o.u+o.w/2>lo&&o.u-o.w/2<hi&&o.y1>y0&&o.y0<y1);
 const box=(a,b,ya,yb)=>{if(b-a<.02||yb-ya<.02)return;const m=(a+b)/2,cu=sg>0?m:-m;
  if(along)vB(S.item,B.x+cu,B.y+ya,S.z,b-a,yb-ya,S.d,0,S.c);else vB(S.item,S.x,B.y+ya,B.z+cu,S.w,yb-ya,b-a,0,S.c);};
 if(!ops.length){vB(S.item,S.x,S.y,S.z,S.w,S.h,S.d,0,S.c);return;}
 const cuts=[lo,hi];for(const o of ops){cuts.push(Math.max(lo,o.u-o.w/2),Math.min(hi,o.u+o.w/2));}cuts.sort((a,b)=>a-b);
 for(let i=0;i+1<cuts.length;i++){const a=cuts[i],b=cuts[i+1];if(b-a<.02)continue;const m=(a+b)/2,hs=ops.filter(o=>o.u-o.w/2<m&&o.u+o.w/2>m).map(o=>[Math.max(y0,o.y0),Math.min(y1,o.y1)]).sort((p,q)=>p[0]-q[0]);
  let y=y0;for(const h of hs){box(a,b,y,h[0]);y=Math.max(y,h[1]);}box(a,b,y,y1);}}

function xatDraw(H,O){O=O||{x:0,y:0,z:0};reseed(36201+(H.seed%9973));
 const F=H.frame,S=H.style,col=xatCols(H),P=F.plinth,g=O.y,W=F.W,n=F.bays,cx=F.cx+O.x,cz=F.cz+O.z,mural=S.muralSet?xatMurKey(S.muralSet)+'B':null,sideMur=S.sideMuralSet?xatMurKey(S.sideMuralSet)+'B':null;
 const partyW=F.party==='W'||F.party==='both',partyE=F.party==='E'||F.party==='both',baseIt=S.base==='stone'?'xRubB':'xatBlockB',openPaint=S.finish!=='bare';
 /* a proud strip across the front: its x run stops short of a party wall's lot line (no neighbour's z-fight) */
 const run=(o)=>{const x0=cx-W/2+(partyW?0:-o),x1=cx+W/2+(partyE?0:o);return[(x0+x1)/2,x1-x0];};
 vnReg('Atitlan stone house, '+H.wealth+' ('+F.kind+(F.nd?', '+F.dropKind+' down the slope':'')+', '+n+' bays, '+F.storeys+' storeys, '+S.finish+')',cx,cz,Math.max(W,F.D)/2,g+XATMOD.heightOf(H));
 /* the skirt and the plinth */
 vB(baseIt,cx,g-F.skirt,cz,W,F.skirt,F.D,0,col.base);vB(baseIt,cx,g,cz,W,P,F.D,0,col.base);
 /* the storeys: hollow where the record's interior plans them (the interiors on, 69e on the page), else a solid block */
 const C=VERN.cur,HX=C&&C.hollow&&H.interior&&typeof vnBody==='function'?xatIxAt(H,O):null,BOD={},SKIN=[];
 /* 69e5 queues a stoop for every door on a hollow face (drawn at the def's end by 71c's vnStoop, a step at the sill, after the door's
    own step:false is forgotten): a house's doors have their own flights (88oc xatFlight) or the roof stair's landings, so the stoops
    it queued are dropped at its end (a stoop under an upper flat's door hung 3 cm under its landing, over the flight below) */
 const stoop0=C&&C._stoops?C._stoops.length:0;
 if(HX){C.hollow.length=0;for(const B of HX.bodies)for(let s=B.storeys[0];s<=B.storeys[1];s++)BOD[s]={B,t:B.wall};}
 const sk=(item,s,face,x,yy,z,w,h,d,c)=>{if(BOD[s])SKIN.push({item,s,face,x,y:yy,z,w,h,d,c});else vB(item,x,yy,z,w,h,d,0,c);};
 const ST=[];let y=g+P;
 for(let i=0;i<F.storeys;i++){const h=F.hs[i],top=i===F.storeys-1,sb=F.kind==='step'&&top?F.setback:0,d=F.D-sb,z=cz-sb/2,fz=z+d/2;
  ST.push({y,h,cx,cz:z,w:W,d});
  if(BOD[i]){BOD[i].body=vnBody('xatBlockB',cx,y,z,W,h,d,0,col.block,{t:BOD[i].t,floor:false});
   /* a flat's floor over the storey below it (the planned floors inside one household are 69e's, a cellar's top is solid) */
   if(i>0&&BOD[i-1]&&BOD[i-1].B!==BOD[i].B){const tt=BOD[i].t-.01;vB('xatSlabB',cx,y-.2,z,W-2*tt,.2,d-2*tt,0,col.slab);}}
  else vB('xatBlockB',cx,y,z,W,h,d,0,col.block);
  const ren=xatRendered(H,i),painted=ren&&mural&&S.mural==='wall'&&(S.muralSpan==='all'||i===0);
  if(ren){/* the front's skin: the render, or the wall mural */
   if(painted)sk(mural,i,0,cx,y,fz+.015,W,h-.2,.03,xC(0xffffff));else sk('xatRenderB',i,0,cx,y,fz+.015,W,h-.2,.03,col.wall);}
  else{/* a bare storey: dressed quoins at its open corners, long and short in turn, proud of the rubble */
   for(const sd of[-1,1]){if(sd<0?partyW:partyE)continue;for(let q=0;q<Math.floor((h-.2)/.3);q++){const L=q%2?.32:.52;vB('xatSlabB',cx+sd*(W/2-L/2+.02),y+q*.3,fz+.02,L,.29,.05,0,col.slab);}}}
  /* open sides & exposed back storeys: painted lime-render on every non-bare house so no whole empty brick side faces the street */
  if(openPaint){
   if(!partyW&&!XATMOD.sideMuralOn(F,S,'W',i))sk('xatRenderB',i,3,cx-W/2-.015,y,z,.03,h-.2,d,col.wall);
   if(!partyE&&!XATMOD.sideMuralOn(F,S,'E',i))sk('xatRenderB',i,2,cx+W/2+.015,y,z,.03,h-.2,d,col.wall);
   if(i>=F.nd)sk('xatRenderB',i,1,cx,y,z-d/2-.015,W,h-.2,.03,col.wall);}
  /* the slab's edge at the storey's top (the next storey's floor, or the roof's), the stripe band on a painted house */
  const r=run(.05);vB(ren&&S.band==='stripe'?'xatRenderB':'xatSlabB',r[0],y+h-.2,fz+.05,r[1],.2,.1,0,ren&&S.band==='stripe'?col.trim:ren?col.wall:col.slab);
  if(!partyW&&!(sideMur&&XATMOD.sideMuralOn(F,S,'W',i)&&XATMOD.sideMuralOn(F,S,'W',i+1)))vB(openPaint&&S.band==='stripe'?'xatRenderB':'xatSlabB',cx-W/2-.05,y+h-.2,z,.1,.2,d,0,openPaint?(S.band==='stripe'?col.trim:col.wall):col.slab);
  if(!partyE&&!(sideMur&&XATMOD.sideMuralOn(F,S,'E',i)&&XATMOD.sideMuralOn(F,S,'E',i+1)))vB(openPaint&&S.band==='stripe'?'xatRenderB':'xatSlabB',cx+W/2+.05,y+h-.2,z,.1,.2,d,0,openPaint?(S.band==='stripe'?col.trim:col.wall):col.slab);
  y+=h;}
 /* seamless full-bleed geometric & naturalistic murals on exposed open side gables (end, endw, free) */
 if(sideMur&&openPaint){
  for(const[fId,sd]of[['W',-1],['E',1]]){if(sd<0?partyW:partyE)continue;
   let m0=-1,m1=-1;for(let i=0;i<F.storeys;i++)if(XATMOD.sideMuralOn(F,S,fId,i)){if(m0<0)m0=i;m1=i;}
   if(m0>=0){const yA=ST[m0].y,yB=ST[m1].y+ST[m1].h-.2,hM=yB-yA;
    vnReg('painted side mural ('+S.sideMuralSet+')',cx+sd*(W/2+.02),ST[m0].cz,ST[m0].d/2,yB);
    vB(sideMur,cx+sd*(W/2+.018),yA,ST[m0].cz,.03,hM,ST[m0].d,0,xC(0xffffff));}}}
 const T=ST[ST.length-1],front0=ST[0].cz+ST[0].d/2;
 if(HX){C.hollow.reverse();
  /* a stepped house's terrace: the slab over the storey below's front strip, where the top storey stands back */
  if(F.kind==='step'&&BOD[F.storeys-2]){const s0=ST[F.storeys-2],tt=BOD[F.storeys-2].t-.01,z0=T.cz+T.d/2-tt,z1=s0.cz+s0.d/2-tt;
   if(z1-z0>.05)vB('xatSlabB',cx,s0.y+s0.h-.2,(z0+z1)/2,W-2*tt,.2,z1-z0,0,col.slab);}}
 /* the dado on a painted ground storey; the frieze mural at the painted span's top; the panel beside the door */
 if(xatRendered(H,0)&&S.dado!=='none'){const r=run(.03);sk('xatRenderB',0,0,r[0],ST[0].y,front0+.04,r[1],.95,.03,col.trim2);}
 if(S.frieze){const m=XATMOD.MURAL[S.frieze],th=m.tile[1],top=S.mural==='wall'&&S.muralSpan==='all'?ST.filter((s,i)=>xatRendered(H,i)).pop():ST[0],r=run(.04);
  if(top){vnReg('painted frieze ('+S.frieze+')',cx,top.cz+top.d/2,W/2,top.y+top.h);vB(xatMurKey(S.frieze)+'B',r[0],top.y+top.h-.2-th-.06,top.cz+top.d/2+.05,r[1],th,.03,0,xC(0xffffff));}}
 if(S.mural==='panel'&&n>=2){const m=XATMOD.MURAL[S.muralSet],db=S.doorBay,nb=db===n-1?db-1:db+1,bw=F.bayW,dw=Math.min(XAT_DOOR_W[H.slots['F.0.'+db]]||1,bw-.45),ww=Math.min(1.2,bw-.9);
  const gap=bw-dw/2-ww/2-.5,w=Math.min(1.8,gap);if(w>=.8){const h=w*m.tile[1]/m.tile[0],x=cx-W/2+bw*(Math.max(db,nb));
   vnReg('painted panel ('+S.muralSet+')',x,front0,w/2,ST[0].y+1.1+h);vB(mural,x,ST[0].y+1.05,front0+.04,w,h,.03,0,xC(0xffffff));}}
 if(S.band==='xanadu'){const r=run(.04);vnReg('star frieze',cx,T.cz+T.d/2,W/2,T.y+T.h);vB('xFriezeC',r[0],T.y+T.h-.68,T.cz+T.d/2+.05,r[1],.45,.04,0,xC(0xffffff));}
 /* every slot through its part */
 const ctx0={col,H,P,g,cx};
 for(const slot of Object.keys(H.slots)){const id=H.slots[slot];if(slot==='F.roof'||slot.startsWith('top.'))continue;
  const fn=XATMOD_DRAW[id];if(!fn){reportErr('xatmod: no part '+id+' for '+slot);continue;}
  const m=slot.split('.');let c=null;
  if(slot.startsWith('F.bal.')){const s=+m[2],st=ST[s];c=Object.assign({},ctx0,{slot,x:cx+(partyW&&!partyE?.15:(!partyW&&partyE?-.15:0)),z:st.cz+st.d/2+.03,ry:0,y:st.y,h:st.h,s,w:W-(partyW?.3:0)-(partyE?.3:0),sides:true});}
  else if(slot==='F.terr'){const st=ST[ST.length-2];c=Object.assign({},ctx0,{slot,x:cx,z:st.cz+st.d/2,ry:0,y:st.y+st.h,h:1,s:st,w:W-.3,d:F.setback,sides:true});
   vB('xTilesB',cx,st.y+st.h,st.cz+st.d/2-F.setback/2,W-.3,.03,F.setback-.1,0,xC(0xb8694a));}
  else if(slot.startsWith('F.awn.')){const b=+m[2],st=ST[0],bw=W/n;c=Object.assign({},ctx0,{slot,x:cx-W/2+bw*(b+.5),z:st.cz+st.d/2+.03,ry:0,y:st.y,h:st.h,bw,s:0});}
  else{const face=m[0],s=+m[1],b=+m[2],st=ST[s];if(!st)continue;const sill=s?.85:.95;
   if(face==='F'){const bw=W/n;c=Object.assign({},ctx0,{slot,x:cx-W/2+bw*(b+.5),z:st.cz+st.d/2+.03,ry:0,y:st.y,h:st.h,bw,s,sill});}
   /* the back: a slope house's uphill door opens onto the roof stair's foot landing (the west end), a window behind the flights */
   /* with a roof stair, the back's openings stand at its west end over the landing (a window 0.6 m wide), clear of the flights,
      the newel wall and the east landing, which pass at mid-storey (the walk audit checks it) */
   else if(face==='B')c=Object.assign({},ctx0,{slot,x:F.stair?cx-W/2+.5:cx+W*.2,z:st.cz-st.d/2-(H.wealth==='rich'?.03:.005),ry:Math.PI,y:st.y,h:st.h,bw:F.stair?1.5:2.2,s,sill});
   else{const fc=F.faces.find(q=>q.id===face);if(!fc)continue;const bw=st.d/fc.bays;
    c=Object.assign({},ctx0,{slot,x:cx+fc.side*(W/2+.03),z:st.cz-st.d/2+bw*(b+.5),ry:fc.side*Math.PI/2,y:st.y,h:st.h,bw,s,sill});}}
  fn(c);}
 /* the roof and its tops */
 const R={cx,cz:T.cz,w:W,d:T.d,y:T.y+T.h,gap:F.stair?1.0:0},rc=Object.assign({},ctx0,{slot:'F.roof',x:cx,z:T.cz+T.d/2,ry:0});
 vnReg(XATMOD.PARTS[H.slots['F.roof']].name+' (F.roof)',cx,T.cz,Math.max(W,T.d)/2,R.y+XATMOD.ROOF_H[H.slots['F.roof']]);
 const D=xatRoofs[H.slots['F.roof']](rc,R);xatTops(rc,R,D);
 if(F.stair)xatStair(H,ST,D.y,cx,cz,O,col);
 if(HX){for(const s of SKIN){const b=BOD[s.s].body;if(b)xatSkinCut(Object.assign(s,{B:b}));else vB(s.item,s.x,s.y,s.z,s.w,s.h,s.d,0,s.c);}
  /* every planned outside door against the openings the slots cut in its storey's face (within 0.3 m along it, or inside a wider one) */
  const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{})['xanadu-atitlan']=(globalThis.KDOORCUT||{})['xanadu-atitlan']||{planned:0,cut:0,uncut:0,first:[]};
  for(const B of HX.bodies)for(const d of B.doors.concat(B.exits||[])){const s=B.storeys[0]+(d.level|0),b=BOD[s].body;K.planned++;
   const f=Math.abs(d.at[1]-(ST[s].cz+ST[s].d/2))<.05?0:1,u=f===0?d.at[0]-b.x:-(d.at[0]-b.x);
   if(b.ops.some(o=>o.door&&o.face===f&&Math.abs(o.u-u)<=Math.max(.3,o.w/2-d.w/2+.05)))K.cut++;else{K.uncut++;if(K.first.length<12)K.first.push({key:HX.key,room:B.id,door:d.id||'street',at:d.at,why:'no door drawn in the '+(f?'back':'front')+' wall'});}}
  vnHollowFlush(C);if(typeof KratorInteriors!=='undefined'&&KratorInteriors.sets)vnIxStructure(C,HX);C.hollow.length=0;if(C._stoops)C._stoops.length=stoop0;}
 return ST;}

/* the roof stair (XATMOD.STAIR; the owner, 2026-12-08: a used roof is walked to): an open masonry switchback in the back light well,
   across the lot's width. A storey is a half flight up the inner lane (along the back wall) eastward, a landing across both lanes
   at the east end, a half flight up the outer lane westward, a landing at the west end on the next floor; the last lands on the
   roof deck, through the parapet's gap at its west end. A newel wall between the lanes, an iron rail on the open edges. Every
   step is a stone slab (0.12 m under its tread), so the flight above clears the one below by its storey less a riser */
function xatStair(H,ST,Dy,cx,cz,O,col){const F=H.frame,S=XATMOD.STAIR,W=F.W,zb=cz-F.D/2,xW=cx-W/2,xE=cx+W/2;
 /* the landings run 2 cm into the back wall: no crack at the wall to step through */
 /* the flights stand at the house body's east end (xW..xE, flush with the building's side walls so no deck sticks out sideways):
    the landing at each floor takes the spare width, a porch at the floor's level before its back door, the half landing between
    floors at least 0.90 m (XATMOD.stairN fits the run) */
 const t=S.tread,n=XATMOD.stairN(H).n,xs=Math.max(xW+S.landing,xE-S.landing-n*t),zA=zb-.05-S.lane/2,zAw=zA-.05,zW=zb-.1-S.lane,zB=zb-.15-S.lane*1.5,zO=zb-.15-2*S.lane,zL=(zb+.02+zO)/2,dL=zb+.02-zO;
 vnReg('roof stair',(xW+xE)/2,zL,W/2,Dy+1);
 /* every flight of the stair takes the same count of steps (the tallest storey's), so the flights stack: a shorter storey's steps
    stand under the next one's, never a step short (the walk audit found 1.94 m of headroom where they did not) */
 const xe=xs+n*t;
 /* a timber back porch (the owner, 2026-12-09: the concrete stair read too modern; the wooden alley porches of the photos): posts from
    the yard to the roof, plank landings on joists, open flights of treads on two stringers, picket rails. The path, the landings'
    tops, the flights' lines and the rooms are the stone stair's (the walk audit, the as-built read): only what carries them changed */
 const wood='vWood',wc=xC(H.wealth==='poor'?0x8a8275:H.wealth==='middle'?0xa38a60:0xbfa271),PK=.3,TT=.045;
 const post=(x,y0p,y1p,z)=>vB(wood,x,y0p,z,.1,y1p-y0p,.1,0,wc);
 /* a rail: a top rail and a mid rail; between the lanes (pk 0) the top rail alone; every open perimeter / outer flight edge (default pk 1)
    gets a picket rail, bottom rail and baluster every PK so no deck edge is left unfenced */
 const rail=(a,b,pk)=>{if(pk===undefined)pk=1;vBeam([a[0],a[1]+1,a[2]],[b[0],b[1]+1,b[2]],.05,wc,wood);if(pk!==0)vBeam([a[0],a[1]+(pk?.1:.5),a[2]],[b[0],b[1]+(pk?.1:.5),b[2]],.04,wc,wood);if(!pk)return;
  const L=Math.hypot(b[0]-a[0],b[2]-a[2]),nb=Math.max(1,Math.round(L/PK));for(let i=1;i<nb;i++){const u=i/nb;vB(wood,lerp(a[0],b[0],u),lerp(a[1],b[1],u)+.1,lerp(a[2],b[2],u),.035,.9,.035,0,wc);}};
 /* a deck of planks, its top at y, on joists across it (1.2 m apart at most) and a rim beam on its open edge */
 const deck=(x0,x1,y)=>{const w=x1-x0;if(w<=.05)return;vB(wood,(x0+x1)/2,y-TT,zL,w,TT,dL,0,wc);vB(wood,(x0+x1)/2,y-TT-.18,zO+.05,w,.18,.1,0,wc);
  const nj=Math.max(2,Math.ceil(w/1.2)+1);for(let j=0;j<nj;j++)vB(wood,x0+.04+(w-.08)*j/(nj-1),y-TT-.18,zL,.05,.18,dL-.1,0,wc);};
 /* a flight: a tread on every step (its top the stone step's), two stringers under the nosings */
 const flight=(xa,ya_,xb,yb_,zc)=>{const sg=Math.sign(xb-xa),run=Math.abs(xb-xa),rise=yb_-ya_,r=rise/n;
  for(let i=0;i<n;i++)vB(wood,xa+sg*(i+.5)*t,ya_+(i+1)*r-TT,zc,t+.03,TT,S.lane-.04,0,wc);
  const th=Math.atan2(rise,run),L=Math.hypot(run,rise),dd=r*Math.cos(th)-.15,mx=(xa+xb)/2,my=(ya_+yb_)/2;
  for(const e of[-1,1])kput(wood,[mx-sg*Math.sin(th)*dd,my+Math.cos(th)*dd,zc+e*(S.lane/2-.03)],qEuler(0,0,sg*th),[L,.3,.05],wc);};
 /* the foot: a slope house's is level with the uphill street (its street floor); a flat lot's yard lies the plinth below, so the
    foot rises to the back door in timber steps toward the wall, the top one the landing */
 const y0=ST[F.nd].y,gb=F.nd?y0:O.y,nf=Math.max(0,Math.ceil((y0-gb)/S.riser-1e-9)),rf=nf?(y0-gb)/nf:0;
 if(!nf)deck(xW,xs,y0);
 else for(let k=0;k<nf;k++){const z0=zO+k*t,z1=k<nf-1?z0+t:zb+.02;vB(wood,(xW+xs)/2,gb+(k+1)*rf-TT,(z0+z1)/2,xs-xW,TT,z1-z0,0,wc);
  for(const sx of[xW+.03,xs-.03])vB(wood,sx,gb,(z0+z1)/2,.05,(k+1)*rf-TT,z1-z0,0,wc);}
 if(nf||F.nd){rail([xW+.03,y0,zO],[xW+.03,y0,zb-.05],1);rail([xs-.03,y0,zO],[xs-.03,y0,zW],1);}
 /* the posts: the porch's four corners on its open edge, and the newel line's two, from the yard up past every deck they carry to the
    porch roof over the top landing (the owner, 2026-12-09: a post carries a deck or a roof, never ends bare above the porch): a lean-to
    against the back wall, 2.4 m clear over the roof landing at its outer edge, sheeted as the house's sheet roofs, on a header beam */
 const rL=Dy+2.4,rH=Dy+2.7,rY=z=>rL+(rH-rL)*(z-zO)/(zb-zO);
 for(const px of[xW+.06,xs,xe,xE-.06])post(px,gb,rL,zO+.06);for(const px of[xs,xe])post(px,gb,rY(zW),zW);
 vB(wood,(xW+xE)/2,rL-.16,zO+.06,W,.16,.12,0,wc);vB(wood,(xW+xE)/2,rY(zW)-.16,zW,W,.16,.1,0,wc);
 {const a=Math.atan2(rH-rL,zb-zO);kput(col.sheetItem||'vCorr',[(xW+xE)/2,(rL+rH)/2+.02,(zO+zb)/2-.1],qEuler(-a,0,0),[W+.16,.04,Math.hypot(zb-zO,rH-rL)+.3],col.sheet||wc);}
 /* the walk the audit takes (verify.py atitlan-stair-walk): the foot, each storey's two flights and landings, out through the
    parapet's gap onto the deck and across it toward the roof's middle (a pavilion, pergola or garden), in the group's frame */
 const xp=(xW+xs)/2,xm=(xE+xe)/2,xg=xW+.5,pts=nf?[[xp,gb+rf,zO+t/2],[xp,y0,zO+(nf-.5)*t],[xp,y0,zAw]]:[[xp,y0,zO+.1],[xp,y0,zAw]];
 for(let s=F.nd;s<F.storeys;s++){const ya=ST[s].y,yb=s<F.storeys-1?ST[s+1].y:Dy,half=(yb-ya)/2,ym=ya+half;
  flight(xs,ya,xe,ym,zA);flight(xe,ym,xs,yb,zB);
  pts.push([xs,ya,zAw],[xe,ym,zAw],[xm,ym,zAw],[xm,ym,zB],[xe,ym,zB],[xs,yb,zB],[xp,yb,zB]);if(s<F.storeys-1)pts.push([xp,yb,zAw]);
  /* the east landing, the west landing at the next floor (the roof deck at the top) */
  deck(xe,xE,ym);deck(xW,xs,yb);
  /* the rails: between the lanes (each flight's own), the outer flight, the landings' open edges and ends, and the top landing's stairwell drop */
  rail([xs,ya,zW],[xe,ym,zW],0);rail([xe,ym,zW-.06],[xs,yb,zW-.06],0);
  rail([xe,ym,zO+.03],[xs,yb,zO+.03],1);rail([xe,ym,zO+.03],[xE,ym,zO+.03],1);rail([xE-.03,ym,zO],[xE-.03,ym,zb-.05],1);
  rail([xs,yb,zO+.03],[xW,yb,zO+.03],1);rail([xW+.03,yb,zO],[xW+.03,yb,zb-.05],1);
  if(s===F.storeys-1){rail([xs-.03,yb,zW],[xs-.03,yb,zb-.05],1);if(H.slots['F.roof']==='flat'&&xs>xW+1.05)rail([xW+1.02,yb,zb-.03],[xs-.03,yb,zb-.03],1);}}
 /* through the parapet's gap onto the deck; from there the audit floods the deck for each walked top's reach (XAT_TOPS) */
 pts.push([xg+.1,Dy,zB],[xg+.1,Dy,zb+.6]);const dk=XAT_DECK||{cx,cz,w:W,d:F.D};
 /* the stair's rooms for the as-built read-back (tools/asbuilt/adapters/xanadu-atitlan.js), in the group's frame: the landings and
    the deck (their floors checked), the flights (stair rooms, their floor a slope a->b), linked foot to deck */
 const RM=[],q3=v=>Math.round(v*1000)/1000,rm=(id,name,y,x0,x1,z0,z1,o)=>RM.push(Object.assign({id,name,y:q3(y),box:[x0,z0,x1,z1].map(q3)},o||{}));
 const zAl=zb-.05-S.lane,top=F.storeys-1;
 for(let s=F.nd;s<F.storeys;s++){const ya=ST[s].y,yb=s<top?ST[s+1].y:Dy,ym=ya+(yb-ya)/2,w='w'+s,wn=s<top?'w'+(s+1):'wtop';
  if(s===F.nd)rm(w,'stair foot',y0,xW,xs,zO,zb,{entry:true,links:['fa'+s],slope:nf?{a:[xp,gb+rf,zO+t/2],b:[xp,y0,zO+(nf-.5)*t]}:null});
  rm('fa'+s,'flight up '+(s-F.nd+1)+'a',ya,xs,xe,zAl,zb-.05,{stair:true,links:[w,'e'+s],slope:{a:[xs,ya,zA],b:[xe,ym,zA]}});
  rm('e'+s,'half landing '+(s-F.nd+1),ym,xe,xE,zO,zb,{links:['fa'+s,'fb'+s]});
  rm('fb'+s,'flight up '+(s-F.nd+1)+'b',ym,xs,xe,zO,zW-.05,{stair:true,links:['e'+s,wn],slope:{a:[xe,ym,zB],b:[xs,yb,zB]}});
  rm(wn,s<top?'landing, storey '+(s+2):'roof landing',yb,xW,xs,zO,zb,{links:s<top?['fb'+s,'fa'+(s+1)]:['fb'+s,'deck']});}
 rm('deck','roof deck',Dy,dk.cx-dk.w/2,dk.cx+dk.w/2,dk.cz-dk.d/2,dk.cz+dk.d/2,{links:['wtop'],roof:true});
 if(XAT_WALKS)XAT_WALKS.push({rooms:RM,house:{x0:xW,x1:xE,z0:Math.min(zO,O.z-H.lot.d/2),z1:O.z+H.lot.d/2,ys:ST.map(q=>q3(q.y)).concat([q3(Dy)])},name:'roof stair, '+H.wealth+' '+F.kind+(F.nd?' +'+F.dropKind:'')+' #'+H.seed,pts:pts.map(p=>p.map(v=>Math.round(v*1000)/1000)),
  deck:[dk.cx-dk.w/2,dk.cz-dk.d/2,dk.cx+dk.w/2,dk.cz+dk.d/2,Dy],tops:(XAT_TOPS||[]).map(q=>({k:q.k,at:q.at.map(v=>Math.round(v*1000)/1000),r:q.r})),
  box:[xW-.2,y0-2,zO-.3,xE+.2,Dy+3,cz+F.D/2],well:[xW-.2,y0-1,zO-.3,xE+.2,Dy+1.5,zb+.5],out:[0,0,-1]});}
let XAT_WALKS=null;   /* the open builder's list of stair walks (G.userData.xatwalks) */

/* a packer's town options for the next proto (tools/kit_pack.py's _xProto sets XMOD_PROTO_OPTS around one XAK.proto call: the
   menu's option entries, kits/xanadu/mod-menu.json); the def's own o wins */
function xatBuild(wealth,G,o){const P=(typeof XMOD_PROTO_OPTS!=='undefined'&&XMOD_PROTO_OPTS)||null;
 if(P){o=Object.assign({},o);for(const k of['frame','mix','drop'])if(o[k]==null&&P[k]!=null)o[k]=P[k];}
 const H=o.house||XATMOD.forDef(wealth,o.v|0,{seed:o.seed,id:o.id,world:o.world,frame:o.frame,mix:o.mix,drop:o.drop});
 /* the origin is the street floor: a slope form's front ground stands its drop below */
 XAT_WALKS=[];G.userData.xatmod=H;xatDraw(H,{x:0,y:-H.frame.drop,z:0});G.userData.xatwalks=XAT_WALKS;XAT_WALKS=null;}
function buildXatPoor(G,o){reseed(36211+(o.v|0));xatBuild('poor',G,o);}
function buildXatMiddle(G,o){reseed(36221+(o.v|0));xatBuild('middle',G,o);}
function buildXatRich(G,o){reseed(36231+(o.v|0));xatBuild('rich',G,o);}
{const D=XATMOD.MOD_DIMS;
 XA.def({key:'xa_atl_poor',name:'Atitlan stone house',family:'Atitlan stone houses (modular) - poor',tags:XTAG_DW('poor'),w:D.xa_atl_poor.w,d:D.xa_atl_poor.d,h:D.xa_atl_poor.h,fw:D.xa_atl_poor.w,fd:D.xa_atl_poor.d,nv:8,build:buildXatPoor});
 XA.def({key:'xa_atl_middle',name:'Atitlan stone house',family:'Atitlan stone houses (modular) - middle',tags:XTAG_DW('middle'),w:D.xa_atl_middle.w,d:D.xa_atl_middle.d,h:D.xa_atl_middle.h,fw:D.xa_atl_middle.w,fd:D.xa_atl_middle.d,nv:8,build:buildXatMiddle});
 XA.def({key:'xa_atl_rich',name:'Atitlan stone house',family:'Atitlan stone houses (modular) - rich',tags:XTAG_DW('rich'),w:D.xa_atl_rich.w,d:D.xa_atl_rich.d,h:D.xa_atl_rich.h,fw:D.xa_atl_rich.w,fd:D.xa_atl_rich.d,nv:8,build:buildXatRich});}

/* ---------------------------------------------------------------- the showcase: a lake town's slope. Two rows of lots wall to
   wall (a row's first house's west party wall stands bare, its last is an end house open to the east), the lower row's ground
   climbing 0.7 m a lot, the upper row 3.4 m above it behind a stone retaining wall, the lane in front of each row stepped. The
   def's lot: 42 x 34 m, the lower row's fronts at z 15 */
const XAT_STREET=[{z:15,dy:0,rise:.7,lots:['middle','poor','poor','middle','rich']},{z:-1.2,dy:3.4,rise:.7,lots:['poor','middle','poor','poor','middle','poor']}];
function buildXatStreet(G,o){const v=o.v|0,out=[];reseed(36291+v);XAT_WALKS=[];
 XAT_STREET.forEach((row,ri)=>{const wsum=row.lots.reduce((a,w)=>a+XATMOD.LOTS[w].w,0);let x=-wsum/2;
  row.lots.forEach((w,i)=>{const L=XATMOD.LOTS[w],frame=i===row.lots.length-1?'end':'row',g=row.dy+row.rise*i,lx=x+L.w/2,lz=row.z-L.d/2;
   const H=XATMOD.forDef(w,(v*31+ri*7+i)%24,{frame,id:'xa_atl_street#'+v+'.'+ri+'.'+i});out.push(H);
   /* the lane in front: a strip of stone flags at the lot's ground; under the upper row, the retaining wall */
   vnReg('lane ('+ri+'.'+i+')',lx,row.z+1.2,L.w/2,g+.1);vB('xatSlabB',lx,g-.25,row.z+1.2,L.w,.25,2.4,0,xC(0xa8a49a));
   if(ri===1){const low=XAT_STREET[0].rise*i;vnReg('retaining wall ('+i+')',lx,row.z+2.6,L.w/2,g);vB('xRubB',lx,low-2,row.z+2.55,L.w,g-low+2.1,.5,0,xC(XPAL.rubble[i%4]));
    vB('xEarthB',lx,low-2,row.z+.3-L.d/2,L.w,g-low+1.7,L.d+.6,0,xC(0x8a7458));}
   xatDraw(H,{x:lx,y:g,z:lz});x+=L.w;});});
 G.userData.xatmod=out;G.userData.xatwalks=XAT_WALKS;XAT_WALKS=null;}
XA.def({key:'xa_atl_street',name:'Atitlan slope, two rows',family:'Atitlan stone houses - street',tags:XTAG_DW('middle'),w:42,d:34,h:22,fw:41,fd:33,nv:2,build:buildXatStreet});

/* ---------------------------------------------------------------- the retaining wall (XATMOD.RETAIN; sphere 02's brief): a terrace
   edge between rows, a garden plot's. o.len along x, o.hgt above its foot (the lower ground, y 0), its face +z (downhill), the upper
   ground behind at its top; o.fin rubble (dark lake stone, a dressed coping) or render (lime, a rubble foot, a painted band). A
   footing runs 0.6 m under the foot, weep holes a metre and a half apart near it. Darker than the sandstone ashlar of the plinths */
function xatWallDraw(O,len,hgt,fin,v){const R=XATMOD.RETAIN,t=R.thick,ox=O.x,oy=O.y,oz=O.z;
 const K=KRAND.child(36281,'xat-wall:'+len+':'+hgt+':'+fin+':'+v),pick=(a,s)=>a[Math.floor(KRAND.unit(KRAND.hash(K,s))*a.length)%a.length];
 const stone=xC(pick([0x6e665a,0x77705f,0x655e54,0x7a7262],1)),cope=xC(pick([0x8a8476,0x7e786a],2));
 vnReg('retaining wall ('+fin+', '+len+' x '+hgt+' m)',ox,oz,len/2,oy+hgt);
 /* the footing, the wall, the coping */
 vB('xRubB',ox,oy-.6,oz-.05,len,.6,t+.2,0,stone);
 vB('xRubB',ox,oy,oz,len,Math.min(hgt,fin==='render'?.5:hgt),t,0,stone);
 if(fin==='render'&&hgt>.5){const band=xC(pick([0xc8b89a,0xb8a888,0xd2c4a6],3)),trim=xC(pick([0x2f5fc0,0xb83228,0x2f8a4a],4));
  vB('xatRenderB',ox,oy+.5,oz-.02,len,hgt-.5,t-.04,0,band);vB('xatRenderB',ox,oy+.5,oz+t/2-.02+.012,len,.18,.025,0,trim);}
 vB('xatSlabB',ox,oy+hgt,oz-.03,len+.02,.12,t+.12,0,cope);
 for(let x=-len/2+.75;x<len/2-.2;x+=1.5)vB('vDarkB',ox+x,oy+.25,oz+t/2+.005,.09,.09,.02,0,xC(0x111111));
 /* the upper ground's fill behind it, to the wall's top, a metre deep (the plan's terrain meets it) */
 vB('xEarthB',ox,oy-.6,oz-t/2-.5,len,hgt+.55,1.0,0,xC(0x6e5a44));}
function buildXatWall(G,o){reseed(36281+(o.v|0));const PO=(typeof XMOD_PROTO_OPTS!=='undefined'&&XMOD_PROTO_OPTS)||null;if(PO){o=Object.assign({},o);for(const k of['len','hgt','fin'])if(o[k]==null&&PO[k]!=null)o[k]=PO[k];}
 const len=o.len!=null?+o.len:4,hgt=o.hgt!=null?+o.hgt:2,fin=o.fin||'rubble',v=o.v|0;
 xatWallDraw({x:0,y:0,z:0},len,hgt,fin,v);G.userData.xatwall={len,hgt,fin,thick:XATMOD.RETAIN.thick};}
{const R=XATMOD.RETAIN;XA.def({key:'xa_atl_wall',name:'Atitlan retaining wall',family:'Atitlan stone houses - retaining walls',tags:XTAG_DW('poor'),
 w:Math.max.apply(null,R.len),d:R.thick+1.2,h:Math.max.apply(null,R.hgt)+.2,fw:4,fd:R.thick,nv:1,build:buildXatWall});}

/* ---------------------------------------------------------------- the hillside showcase (sphere 02's brief): a 35 degree slope (grade
   0.7), two rows of lots along the contour, each house the slope form its lot's drop across its depth takes (XATMOD.takes: the
   largest form not over the drop), stood as a town's plan stands it: its street floor at the uphill street behind it. The lower row
   fronts a lane at y 0; the contour street behind it serves the lower row's back doors and the upper row's fronts; the upper row's
   uphill street above. Earth under the lots, stepped a metre at a time; retaining walls at the rows' open east ends. 48 x 40 m */
const XAT_HILL={grade:.7,rows:[['poor','middle','poor','middle','poor','rich'],['middle','poor','poor','rich','poor']],street:4};
function buildXatHill(G,o){const v=o.v|0,s=XAT_HILL.grade,out=[];reseed(36295+v);XAT_WALKS=[];let zf=18,y0=0;
 XAT_HILL.rows.forEach((row,ri)=>{const wsum=row.reduce((a,w)=>a+XATMOD.LOTS[w].w,0);let x=-wsum/2,dmax=0;
  vnReg('lane ('+ri+')',0,zf+XAT_HILL.street/2,wsum/2,y0+.1);vB('xatSlabB',0,y0-.3,zf+XAT_HILL.street/2,wsum+.4,.3,XAT_HILL.street,0,xC(0x8e887c));
  /* the hill under a contour street, down to the lane below */
  if(y0>0)vB('xEarthB',0,-1,zf+XAT_HILL.street/2,wsum+.4,y0-.3+1,XAT_HILL.street,0,xC(0x7a6650));
  row.forEach((w,i)=>{const L=XATMOD.LOTS[w],drop=s*L.d,T=XATMOD.takes(w);let form='flat';for(const k in T)if(T[k].take[0]<=drop+1e-9&&drop<T[k].take[1])form=k;
   const frame=i===row.length-1?'end':'row',H=XATMOD.forDef(w,(v*29+ri*11+i*5)%24,{frame,drop:form,id:'xa_atl_hill#'+v+'.'+ri+'.'+i});out.push(H);
   const lx=x+L.w/2,lz=zf-L.d/2,street=y0+drop;
   /* the earth under the lot, stepped up the slope a metre at a time; under the house it stops at its ground floor (the undercroft's
      rooms stand in the cut: the interiors, 2026-12-09), round it (an end house's open side) it climbs on */
   const HF=H.frame,hx0=lx+HF.cx-HF.W/2,hx1=lx+HF.cx+HF.W/2,hz0=lz+HF.cz-HF.D/2,hz1=lz+HF.cz+HF.D/2,floor=street-HF.drop+HF.plinth;
   const earth=(x0,x1,z0,z1,top)=>{if(x1-x0>.01&&z1-z0>.01&&top>y0-1+.01)vB('xEarthB',(x0+x1)/2,y0-1,(z0+z1)/2,x1-x0,top-y0+1,z1-z0,0,xC(0x7a6650));};
   for(let k=0;k<Math.ceil(L.d);k++){const d0=k,d1=Math.min(L.d,k+1),top=y0+s*d1,z0=zf-d1,z1=zf-d0,a=Math.max(z0,hz0),b=Math.min(z1,hz1);
    if(b<=a){earth(x,x+L.w,z0,z1,top);continue;}
    earth(x,x+L.w,z0,a,top);earth(x,x+L.w,b,z1,top);earth(x,hx0,a,b,top);earth(hx1,x+L.w,a,b,top);earth(hx0,hx1,a,b,Math.min(top,floor));}
   vnReg('lot ('+ri+'.'+i+', '+form+', drop '+Math.round(drop*100)/100+' m)',lx,lz,L.w/2,street);
   xatDraw(H,{x:lx,y:street-H.frame.drop,z:lz});dmax=Math.max(dmax,drop);x+=L.w;});
  /* the retaining walls at the row's open east end: a garden terrace stepping up beside the end house */
  const xe=x+2.2,steps=Math.ceil(dmax/2);for(let k=0;k<steps;k++){const h=Math.min(2,dmax-2*k);if(h<=.3)break;const zw=zf-.6-k*2.4;xatWallDraw({x:xe,y:y0+2*k,z:zw},4,h,ri?'render':'rubble',v+k);
   /* the terrace the wall holds: earth to its top, back to the next wall */
   vB('xEarthB',xe,y0-1,zw-XATMOD.RETAIN.thick/2-1.2,4,2*k+h+1,2.4,0,xC(0x7a6650));}
  /* the next row fronts the contour street behind this one */
  const dd=Math.max.apply(null,row.map(w=>XATMOD.LOTS[w].d));y0+=s*dd;zf-=dd+XAT_HILL.street;});
 G.userData.xatmod=out;G.userData.xatwalks=XAT_WALKS;XAT_WALKS=null;}
XA.def({key:'xa_atl_hill',name:'Atitlan hillside, the slope forms',family:'Atitlan stone houses - street',tags:XTAG_DW('middle'),w:48,d:40,h:34,fw:46,fd:38,nv:2,build:buildXatHill});
