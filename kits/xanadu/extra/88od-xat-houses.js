/* ================================================================= XANADU ATITLAN: the block houses' frame and the defs (kits/xanadu/ATITLAN.md)
   [draw]. xatDraw(H, O) draws a record (88ob, XATMOD.house) with its lot centred at O {x, y, z} (y the street's ground at the lot's
   front): the skirt of block or stone below the ground (a slope shows it), the plinth, the storeys as block (a party wall is bare
   block on the lot line), the painted render skins on the front, the open sides and a rich house's back (a wall mural in place of
   the render on the painted span), the slab edges, a bare storey's columns, the dado, the stripe or the Xanadu frieze, the frieze
   and panel murals, then every slot through its part (88oc, XATMOD_DRAW), the roof and its tops.
   The defs xa_atl_poor, xa_atl_middle, xa_atl_rich take o.seed (else o.v mapped to a seed by KRAND), o.id, o.world, o.frame, o.mix,
   or o.house (a record, an edit of one); kit_pack's menu options reach them through XMOD_PROTO_OPTS (frame, mix). The record rides
   on the group (G.userData.xatmod). xa_atl_street is the sheet's showcase: two rows of houses wall to wall climbing a slope, a
   retaining wall between them. No interiors yet (ATITLAN.md, "Follow-ups"): a door is its leaf before a dark recess.
   Seeds 36201-36299 (the helpers' own picks, by the house's seed). */
function xatCols(H){const S=H.style,K=KRAND.child(H.seed,'xat-col'),pick=(a,s)=>a[Math.floor(KRAND.unit(KRAND.hash(K,s))*a.length)%a.length];
 const iron=xC(pick([0xb83228,0xe07a2a,0x1a1614,0x2a5aa8],1));
 return{wall:xC(XAT_COL[S.wall]||XAT_COL.white),trim:xC(XAT_COL[S.trim]||XAT_COL.blue),trim2:xC(XAT_COL[S.trim]||XAT_COL.blue),
  block:xC(pick([0x9a9890,0xa29f96,0x92918a],2)),slab:xC(0xb4b0a6),base:S.base==='stone'?xC(pick(XPAL.rubble,3)):xC(0x9a9890),
  frame:xC(XAT_COL[S.trim]||XAT_COL.blue),door:xC(pick([0xb02a22,0xb02a22,0x2a5aa8,0x2f8a4a],4)),iron,rebar:xC(0x6a4030),
  sheet:xC(XAT_SHEET[S.sheet]||0xffffff),sheetItem:S.sheet==='rust'?'xatSheetRB':'xatSheetB',tank:xC(pick([0x1a1a1c,0x2a4a9a],5)),
  cloth:xC(pick(XPAL.cloth,6)),tim:xC(pick(XPAL.timber,7))};}
const xatRendered=(H,i)=>H.style.finish==='render'||(H.style.finish==='part'&&i<H.frame.storeys-1);
const XAT_DOOR_W={door:1.0,door2:1.6,store:1.9,tienda:2.6};

function xatDraw(H,O){O=O||{x:0,y:0,z:0};reseed(36201+(H.seed%9973));
 const F=H.frame,S=H.style,col=xatCols(H),P=F.plinth,g=O.y,W=F.W,n=F.bays,cx=F.cx+O.x,cz=F.cz+O.z,mural=S.muralSet?xatMurKey(S.muralSet)+'B':null;
 const partyW=F.party!=='none',partyE=F.party==='both',baseIt=S.base==='stone'?'xRubB':'xatBlockB';
 /* a proud strip across the front: its x run stops short of a party wall's lot line (no neighbour's z-fight) */
 const run=(o)=>{const x0=cx-W/2+(partyW?0:-o),x1=cx+W/2+(partyE?0:o);return[(x0+x1)/2,x1-x0];};
 vnReg('Atitlan block house, '+H.wealth+' ('+F.kind+', '+n+' bays, '+F.storeys+' storeys, '+S.finish+')',cx,cz,Math.max(W,F.D)/2,XATMOD.heightOf(H));
 /* the skirt and the plinth */
 vB(baseIt,cx,g-F.skirt,cz,W,F.skirt,F.D,0,col.base);vB(baseIt,cx,g,cz,W,P,F.D,0,col.base);
 /* the storeys */
 const ST=[];let y=g+P;
 for(let i=0;i<F.storeys;i++){const h=F.hs[i],top=i===F.storeys-1,sb=F.kind==='step'&&top?F.setback:0,d=F.D-sb,z=cz-sb/2,fz=z+d/2;
  ST.push({y,h,cx,cz:z,w:W,d});
  vB('xatBlockB',cx,y,z,W,h,d,0,col.block);
  const ren=xatRendered(H,i),painted=ren&&mural&&S.mural==='wall'&&(S.muralSpan==='all'||i===0);
  if(ren){/* the front's skin: the render, or the wall mural; the open sides render; a rich house's back */
   if(painted)vB(mural,cx,y,fz+.015,W,h-.2,.03,0,xC(0xffffff));else vB('xatRenderB',cx,y,fz+.015,W,h-.2,.03,0,col.wall);
   if(!partyW)vB('xatRenderB',cx-W/2-.015,y,z,.03,h-.2,d,0,col.wall);
   if(!partyE)vB('xatRenderB',cx+W/2+.015,y,z,.03,h-.2,d,0,col.wall);
   if(H.wealth==='rich')vB('xatRenderB',cx,y,z-d/2-.015,W,h-.2,.03,0,col.wall);}
  else{/* a bare storey: the poured columns at the bay lines, proud of the block */
   for(let b=0;b<=n;b++){const x=cx-W/2+W*b/n+(b===0?.13:b===n?-.13:0);vB('xatSlabB',x,y,fz+.02,.26,h-.2,.04,0,col.slab);}}
  /* the slab's edge at the storey's top (the next storey's floor, or the roof's), the stripe band on a painted house */
  const r=run(.05);vB(ren&&S.band==='stripe'?'xatRenderB':'xatSlabB',r[0],y+h-.2,fz+.05,r[1],.2,.1,0,ren&&S.band==='stripe'?col.trim:ren?col.wall:col.slab);
  if(!partyW)vB('xatSlabB',cx-W/2-.05,y+h-.2,z,.1,.2,d,0,ren?col.wall:col.slab);
  if(!partyE)vB('xatSlabB',cx+W/2+.05,y+h-.2,z,.1,.2,d,0,ren?col.wall:col.slab);
  y+=h;}
 const T=ST[ST.length-1],front0=ST[0].cz+ST[0].d/2;
 /* the dado on a painted ground storey; the frieze mural at the painted span's top; the panel beside the door */
 if(xatRendered(H,0)&&S.dado!=='none'){const r=run(.03);vB('xatRenderB',r[0],ST[0].y,front0+.04,r[1],.95,.03,0,col.trim2);}
 if(S.frieze){const m=XATMOD.MURAL[S.frieze],th=m.tile[1],top=S.mural==='wall'&&S.muralSpan==='all'?ST.filter((s,i)=>xatRendered(H,i)).pop():ST[0],r=run(.04);
  if(top){vnReg('painted frieze ('+S.frieze+')',cx,top.cz+top.d/2,W/2,top.y+top.h);vB(xatMurKey(S.frieze)+'B',r[0],top.y+top.h-.2-th-.06,top.cz+top.d/2+.05,r[1],th,.03,0,xC(0xffffff));}}
 if(S.mural==='panel'&&n>=2){const m=XATMOD.MURAL[S.muralSet],db=S.doorBay,nb=db===n-1?db-1:db+1,bw=F.bayW,dw=Math.min(XAT_DOOR_W[H.slots['F.0.'+db]]||1,bw-.45),ww=Math.min(1.2,bw-.9);
  const gap=bw-dw/2-ww/2-.5,w=Math.min(1.8,gap);if(w>=.8){const h=w*m.tile[1]/m.tile[0],x=cx-W/2+bw*(Math.max(db,nb));
   vnReg('painted panel ('+S.muralSet+')',x,front0,w/2,ST[0].y+1.1+h);vB(mural,x,ST[0].y+1.05,front0+.04,w,h,.03,0,xC(0xffffff));}}
 if(S.band==='xanadu'){const r=run(.04);vnReg('star frieze',cx,T.cz+T.d/2,W/2,T.y+T.h);vB('xFriezeC',r[0],T.y+T.h-.68,T.cz+T.d/2+.05,r[1],.45,.04,0,xC(0xffffff));}
 /* every slot through its part */
 const ctx0={col,H,P,g};
 for(const slot of Object.keys(H.slots)){const id=H.slots[slot];if(slot==='F.roof'||slot.startsWith('top.'))continue;
  const fn=XATMOD_DRAW[id];if(!fn){reportErr('xatmod: no part '+id+' for '+slot);continue;}
  const m=slot.split('.');let c=null;
  if(slot.startsWith('F.bal.')){const s=+m[2],st=ST[s];c=Object.assign({},ctx0,{slot,x:cx+(partyW&&!partyE?.15:0),z:st.cz+st.d/2+.03,ry:0,y:st.y,h:st.h,s,w:W-(partyW?.3:0)-(partyE?.3:0),sides:true});}
  else if(slot==='F.terr'){const st=ST[ST.length-2];c=Object.assign({},ctx0,{slot,x:cx,z:st.cz+st.d/2,ry:0,y:st.y+st.h,h:1,s:st,w:W-.3,sides:false});
   vB('xTilesB',cx,st.y+st.h,st.cz+st.d/2-F.setback/2,W-.3,.03,F.setback-.1,0,xC(0xb8694a));}
  else if(slot.startsWith('F.awn.')){const b=+m[2],st=ST[0],bw=W/n;c=Object.assign({},ctx0,{slot,x:cx-W/2+bw*(b+.5),z:st.cz+st.d/2+.03,ry:0,y:st.y,h:st.h,bw,s:0});}
  else{const face=m[0],s=+m[1],b=+m[2],st=ST[s];if(!st)continue;const sill=s?.85:.95;
   if(face==='F'){const bw=W/n;c=Object.assign({},ctx0,{slot,x:cx-W/2+bw*(b+.5),z:st.cz+st.d/2+.03,ry:0,y:st.y,h:st.h,bw,s,sill});}
   else if(face==='B')c=Object.assign({},ctx0,{slot,x:cx+W*.2,z:st.cz-st.d/2-(H.wealth==='rich'?.03:.005),ry:Math.PI,y:st.y,h:st.h,bw:2.2,s,sill});
   else{const fc=F.faces.find(q=>q.id===face);if(!fc)continue;const bw=st.d/fc.bays;
    c=Object.assign({},ctx0,{slot,x:cx+fc.side*(W/2+.03),z:st.cz-st.d/2+bw*(b+.5),ry:fc.side*Math.PI/2,y:st.y,h:st.h,bw,s,sill});}}
  fn(c);}
 /* the roof and its tops */
 const R={cx,cz:T.cz,w:W,d:T.d,y:T.y+T.h},rc=Object.assign({},ctx0,{slot:'F.roof',x:cx,z:T.cz+T.d/2,ry:0});
 vnReg(XATMOD.PARTS[H.slots['F.roof']].name+' (F.roof)',cx,T.cz,Math.max(W,T.d)/2,R.y+XATMOD.ROOF_H[H.slots['F.roof']]);
 const D=xatRoofs[H.slots['F.roof']](rc,R);xatTops(rc,R,D);
 return ST;}

/* a packer's town options for the next proto (tools/kit_pack.py's _xProto sets XMOD_PROTO_OPTS around one XAK.proto call: the
   menu's option entries, kits/xanadu/mod-menu.json); the def's own o wins */
function xatBuild(wealth,G,o){const P=(typeof XMOD_PROTO_OPTS!=='undefined'&&XMOD_PROTO_OPTS)||null;
 if(P){o=Object.assign({},o);for(const k of['frame','mix'])if(o[k]==null&&P[k]!=null)o[k]=P[k];}
 const H=o.house||XATMOD.forDef(wealth,o.v|0,{seed:o.seed,id:o.id,world:o.world,frame:o.frame,mix:o.mix});
 G.userData.xatmod=H;xatDraw(H);}
function buildXatPoor(G,o){reseed(36211+(o.v|0));xatBuild('poor',G,o);}
function buildXatMiddle(G,o){reseed(36221+(o.v|0));xatBuild('middle',G,o);}
function buildXatRich(G,o){reseed(36231+(o.v|0));xatBuild('rich',G,o);}
{const D=XATMOD.MOD_DIMS;
 XA.def({key:'xa_atl_poor',name:'Atitlan block house',family:'Atitlan block houses - poor',tags:XTAG_DW('poor'),w:D.xa_atl_poor.w,d:D.xa_atl_poor.d,h:D.xa_atl_poor.h,fw:D.xa_atl_poor.w,fd:D.xa_atl_poor.d,nv:8,build:buildXatPoor});
 XA.def({key:'xa_atl_middle',name:'Atitlan block house',family:'Atitlan block houses - middle',tags:XTAG_DW('middle'),w:D.xa_atl_middle.w,d:D.xa_atl_middle.d,h:D.xa_atl_middle.h,fw:D.xa_atl_middle.w,fd:D.xa_atl_middle.d,nv:8,build:buildXatMiddle});
 XA.def({key:'xa_atl_rich',name:'Atitlan block house',family:'Atitlan block houses - rich',tags:XTAG_DW('rich'),w:D.xa_atl_rich.w,d:D.xa_atl_rich.d,h:D.xa_atl_rich.h,fw:D.xa_atl_rich.w,fd:D.xa_atl_rich.d,nv:8,build:buildXatRich});}

/* ---------------------------------------------------------------- the showcase: a lake town's slope. Two rows of lots wall to
   wall (a row's first house's west party wall stands bare, its last is an end house open to the east), the lower row's ground
   climbing 0.7 m a lot, the upper row 3.4 m above it behind a stone retaining wall, the lane in front of each row stepped. The
   def's lot: 42 x 34 m, the lower row's fronts at z 15 */
const XAT_STREET=[{z:15,dy:0,rise:.7,lots:['middle','poor','poor','middle','rich']},{z:-1.2,dy:3.4,rise:.7,lots:['poor','middle','poor','poor','middle','poor']}];
function buildXatStreet(G,o){const v=o.v|0,out=[];reseed(36291+v);
 XAT_STREET.forEach((row,ri)=>{const wsum=row.lots.reduce((a,w)=>a+XATMOD.LOTS[w].w,0);let x=-wsum/2;
  row.lots.forEach((w,i)=>{const L=XATMOD.LOTS[w],frame=i===row.lots.length-1?'end':'row',g=row.dy+row.rise*i,lx=x+L.w/2,lz=row.z-L.d/2;
   const H=XATMOD.forDef(w,(v*31+ri*7+i)%24,{frame,id:'xa_atl_street#'+v+'.'+ri+'.'+i});out.push(H);
   /* the lane in front: a stepped concrete strip at the lot's ground; under the upper row, the retaining wall */
   vnReg('lane ('+ri+'.'+i+')',lx,row.z+1.2,L.w/2,g+.1);vB('xatSlabB',lx,g-.25,row.z+1.2,L.w,.25,2.4,0,xC(0xa8a49a));
   if(ri===1){const low=XAT_STREET[0].rise*i;vnReg('retaining wall ('+i+')',lx,row.z+2.6,L.w/2,g);vB('xRubB',lx,low-2,row.z+2.55,L.w,g-low+2.1,.5,0,xC(XPAL.rubble[i%4]));
    vB('xEarthB',lx,low-2,row.z+.3-L.d/2,L.w,g-low+1.7,L.d+.6,0,xC(0x8a7458));}
   xatDraw(H,{x:lx,y:g,z:lz});x+=L.w;});});
 G.userData.xatmod=out;}
XA.def({key:'xa_atl_street',name:'Atitlan slope, two rows',family:'Atitlan block houses - street',tags:XTAG_DW('middle'),w:42,d:34,h:22,fw:41,fd:33,nv:2,build:buildXatStreet});
