/* ================================================================= XANADU: modular houses, the frame and the defs (PLAN-MODULAR-HOUSES.md)
   [draw]. xmodDraw(H) draws a record (88p, XMOD.house) in the running def's frame: the plinth, the battered storeys (block, row,
   ell with its wing, roofcourt with its upper storey on the back half), the courses between storeys, the roofline, then every slot
   through its part (88q, XMOD_DRAW) and the roof's tops. The defs xa_mod_poor, xa_mod_middle, xa_mod_rich take o.seed (else
   o.v mapped to a seed by KRAND, so the sheet's variants are eight houses), o.id, o.world, or o.house (a record, an edit of one).
   The record rides on the group (G.userData.xmod) for an exporter. The lot is the def's w x d, centred on its origin; the house
   stands back from the street (+z) by its front margin. Seeds 35201-35299 (the helpers' own picks, by the house's seed).
   HOLLOW (M1b): with the interiors on (VERN.interiors: the Vernacular's 69e opens the placement's hollow list), every storey and
   the wing are drawn through vnBody, so their walls are four walls cut where the parts' openings stand: hollow by construction,
   never matched to a shell. Their rooms are the record's own interior (88p XMOD.interior, H.interior, keyed <def>@<seed>), planned
   inside them when the house is drawn (69e vnIxStructure); the furnishing pass takes it from G.userData.xmod.interior. */
/* a battered storey or the wing: the kit's battered block, or with the interiors on its hollow body (the flat box item of its kind
   leaning in as the batter does: 69e vnBody's k is how far the face recedes, 1 - the batter's top fraction) */
const XMOD_FLAT={wash:'xWashB',earth:'xEarthB',stone:'xRubB',dressed:'vStone'},XMOD_T={poor:.3,middle:.35,rich:.35};
function xmodWall(H,x,y,z,w,h,d,c,kind){const C=VERN.cur;
 if(C&&C.hollow&&H.interior){const k=xnBatterK(w,h,d);vnBody(XMOD_FLAT[kind]||'xWashB',x,y,z,w,h,d,0,c,{t:XMOD_T[H.wealth],k:1-k});return k;}
 return xnWall(x,y,z,w,h,d,0,c,kind);}
const XMOD_WALL={wash:XPAL.wash,ochre:XPAL.ochre,earth:XPAL.earth,stone:XPAL.stone,pink:[0xeab0b8,0xe6a4b0,0xf0bcc2],coral:[0xe8907a,0xec9c84,0xe08670]};
/* pink, coral: the occasional pastel house (the owner, 2026-12-09; 88p styleOf's 'tint' roll), painted over the whitewash (xmodKind
   'wash'); the same hex as the Atitlan houses' (88oc XAT_COL) */
const XMOD_TRIM={blue:XPAL.blue,red:XPAL.red,turquoise:XPAL.turquoise,saffron:XPAL.saffron};
function xmodCols(H){const S=H.style,poor=H.wealth==='poor';
 const wall=xC(xPick(XMOD_WALL[S.wall]||XPAL.wash));
 const trim=xC(S.palette==='earth'?xPick([XPAL.blue,XPAL.red,XPAL.white]):XMOD_TRIM[S.palette]||XPAL.blue);
 const trim2=xC(xPick(XPAL.trim));
 return{wall,trim,trim2,tim:xC(xPick(poor?XPAL.aged:XPAL.timber)),stone:xC(xPick(poor?XPAL.rubble:XPAL.stone)),
  dark:xC(xPick(XPAL.dark)),cloth:xC(xPick(XPAL.cloth)),jali:xC(XPAL.white),maroon:xC(xPick(XPAL.maroon)),gold:xC(xPick(XPAL.gold))};}
const xmodKind=H=>H.style.wall==='earth'?'earth':H.style.wall==='stone'?(H.wealth==='poor'?'stone':'dressed'):'wash';

/* the roofline over the top storey T: returns the deck the tops stand on */
function xmodRoof(H,T,col){const S=H.style,id=H.slots['F.roof'],cx=T.cx,cz=T.cz,tw=T.w*T.k,td=T.d*T.k,y=T.y+T.h;
 /* a planned stair hut (M4) with the interiors on: the slab is cut where the hut stands, and the hut's own planned floor (its
    ladder's well cut out) is drawn there by vnIxStructure */
 const hu=H.interior&&H.interior.hut,C0=VERN.cur,hole=hu&&!hu.closed&&C0&&C0.hollow?[hu.cx-hu.w/2-cx,hu.cx+hu.w/2-cx,hu.cz-hu.d/2-cz,hu.cz+hu.d/2-cz]:null;
 const corner=S.finial==='gold'?'gold':S.finial==='flag'?'flag':S.finial==='pinnacle'?'pinnacle':null;
 const walked=XMOD.STEP(H.frame.kind)||S.top.indexOf('stairhut')>=0,ph=walked?.9:.6;
 if(id==='eave')xnFlatRoof(cx,y,cz,tw,td,0,col.wall,{eave:true,eaveC:col.tim,parapet:.45,corner,hole});
 else if(id==='banded')xnFlatRoof(cx,y,cz,tw,td,0,col.wall,{band:col.maroon,gold:S.band==='gold',parapet:.9,corner,hole});
 else if(id==='fodder'){const top=xnFlatRoof(cx,y,cz,tw,td,0,col.wall,{parapet:.45,corner,hole});xnFodder(cx,top-.4,cz-td/2+.45,Math.max(1,tw-1.4),0);}
 else if(id==='stepped'){const top=xnFlatRoof(cx,y,cz,tw,td,0,col.wall,{parapet:.7,corner:null,hole});const n=Math.max(2,Math.floor((tw-.6)/.9)),fz=cz+(td+.24)/2-.15;
  for(let i=0;i<n;i++)vB('xWashB',cx-(n-1)*.45+i*.9,top,fz,.45,.35,.3,0,col.wall);}
 else xnFlatRoof(cx,y,cz,tw,td,0,col.wall,{parapet:ph,corner,hole});
 return{cx,cz,w:tw,d:td,deck:y+.35};}

/* the tops on the deck, each on its spot (front corners, centre, back corners, back centre) */
function xmodTops(H,R,col){const spots={FL:[-1,1],FR:[1,1],BL:[-1,-1],BR:[1,-1],C:[0,0],BC:[0,-1]},used={};
 const at=(k,inset)=>{const s=spots[k];return[R.cx+s[0]*(R.w/2-inset),R.cz+s[1]*(R.d/2-inset)];};
 const take=ks=>{for(const k of ks)if(!used[k]){used[k]=true;return k;}return null;};
 const order=['stairhut','chhatri','pavilion','badgir','flags','smokepot'];
 const tops=Object.keys(H.slots).filter(k=>k.startsWith('top.')).sort((a,b)=>order.indexOf(H.slots[a])-order.indexOf(H.slots[b]));
 for(const slot of tops){const id=H.slots[slot],y=R.deck;
  if(id==='chhatri'&&R.w>=5){if(!used.FL&&!used.FR){used.FL=used.FR=true;for(const k of['FL','FR']){const p=at(k,1.0);vnReg('corner chhatri ('+slot+')',p[0],p[1],.8,y+2.6);xnChhatri(p[0],y,p[1],.55,2.0,col.stone,H.wealth==='rich'?col.gold:null,6);}}}
  else if(id==='pavilion'&&take(['C'])){vnReg('gilt pavilion ('+slot+')',R.cx,R.cz,1.6,y+3.8);xnChhatri(R.cx,y,R.cz,1.1,2.4,col.stone,col.gold,8);}
  else if(id==='stairhut'){const h=H.interior&&H.interior.hut;if(!h)continue;vnReg('roof stair hut ('+slot+')',h.cx,h.cz,Math.max(h.w,h.d)/2,y+2.6);
   /* the record's spot (88p HUT_SPOTS: the first the planner fits); with the interiors on its walls are hollow and its door onto
      the deck cuts them, over the planned level and its ladder; shut (no spot fits), or with no interiors, a solid hut */
   const C=VERN.cur,open=C&&C.hollow&&!h.closed;
   if(open)vnBody('xWashB',h.cx,y,h.cz,h.w,h.h,h.d,0,col.wall,{t:XMOD_T[H.wealth],floor:false});else vB('xWashB',h.cx,y,h.cz,h.w,h.h,h.d,0,col.wall);
   vB('xWashB',h.cx,y+h.h,h.cz,h.w+.2,.2,h.d+.2,0,col.wall);vnDoor(h.door[0],y,h.door[1],h.ry,.85,1.9,'vWood',col.tim,col.dark,false);
   /* nothing else stands on the hut */
   for(const k in spots){const p=at(k,1.0);if(Math.abs(p[0]-h.cx)<h.w/2+.9&&Math.abs(p[1]-h.cz)<h.d/2+.9)used[k]=true;}}
  else if(id==='badgir'){const k=take(['BR','BL']);if(!k)continue;const p=at(k,1.1);vnReg('wind-catcher ('+slot+')',p[0],p[1],.9,y+3.4);
   vB('xWashB',p[0],y,p[1],1.5,3.0,1.5,0,col.wall);for(let i=0;i<4;i++){const a=i*Math.PI/2,q=loc(p[0],p[1],0,.76,a);xnRoom(q[0],y+2.0,q[1],.32,.75,.06,a);}
   vB('xPaint',p[0],y+3.0,p[1],1.7,.16,1.7,0,col.trim2);}
  else if(id==='flags'){const k=take(['BC','C']);if(!k)continue;const p=at(k,.9);vnReg('prayer flags ('+slot+')',p[0],p[1],.4,y+3.4);
   xnFlagpole(p[0],y,p[1],3.0,col.cloth);const q=at(used.FR?'BR':'FR',.4);xnPennants([p[0],y+2.9,p[1]],[q[0],y+.9,q[1]],8);}
  else if(id==='smokepot'){const k=take(['BC','C','BL']);if(!k)continue;const p=at(k,.8);vnReg('smoke pot ('+slot+')',p[0],p[1],.3,y+.6);vPst('vClayPot',p[0],y,p[1],.16,.5,xC(0x9a5a38));}}}

/* one slot's context: face F (front, +z), B (the back, onto a trade's yard or uphill street), E/W (the sides), L (the ell's wing front) */
function xmodSlotCtx(H,ST,WS,slot,col){const F=H.frame,nd=F.nd?F.nd:0,m=slot.split('.'),face=m[0],s=+m[1],b=+m[2];
 const st=face==='L'?WS:ST[s];if(!st)return null;const sill=s>nd?.8:.9,t=sill+.6,f=1-(1-st.k)*t/st.h;
 if(face==='F'||face==='L'){const n=face==='L'?F.wing.bays:F.bays,wt=st.w*f,bw=wt/n,u=-wt/2+bw*(b+.5);
  return{x:st.cx+u,z:st.cz+st.d*f/2,zb:st.cz+st.d/2,ry:0,y:st.y,h:st.h,bw,s,sill,top:s===ST.length-1,col,H,slot,P:F.plinth,face,b,wt,st};}
 if(face==='B'){const wt=st.w*f,bw=Math.min(wt,3),T=XMOD.STEP(F.kind)?ST[nd]:ST[ST.length-1];
  const bx=s>0?F.cx-T.w*T.k/2+1.1:F.cx+T.w*T.k/2-1.1;
  return{x:bx,z:st.cz-st.d*f/2,zb:st.cz-st.d/2,ry:Math.PI,y:st.y,h:st.h,bw,s,sill,top:false,col,H,slot,P:F.plinth,face,b,wt,st};}
 const fc=F.faces.find(q=>q.id===face);if(!fc)return null;const sd=fc.side,dt=st.d*f,bw=dt/fc.bays,v=-dt/2+bw*(b+.5);
 return{x:st.cx+sd*st.w*f/2,z:st.cz+v,zb:st.cz+v,ry:sd*Math.PI/2,y:st.y,h:st.h,bw,s,sill,top:false,col,H,slot,P:F.plinth,face,b,st};}

/* built-in walkable interior floors with stairwell openings + solid timber stairs when KratorInteriors is not bundled */
function xmodDrawFallbackStairs(H,ST,col){
 if(!ST||ST.length<2)return;
 const F=H.frame,nd=F.nd?F.nd:0,t=XMOD_T[H.wealth]||.35,sw=1.15;
 for(let i=0;i<ST.length-1;i++){
  const s0=ST[i],s1=ST[i+1],iw=Math.max(2.4,s1.w*s1.k-2*t),id=Math.max(2.4,s1.d*s1.k-2*t);
  /* between the downhill undercroft and the uphill residence (i === nd - 1), close a solid floor slab (two separate entries) */
  if(nd&&i===nd-1){vB('vWood',s1.cx,s1.y-.18,s1.cz,iw,.18,id,0,col.tim);continue;}
  const run=Math.min(3.2,Math.max(2.1,id-1.5)),rise=s1.y-s0.y,n=Math.max(8,Math.round(rise/.22));
  const sx=s1.cx-iw*.5+sw*.5+.28,sz0=s1.cz-id*.5+.40,sz1=sz0+run;
  const wx0=sx-sw*.5-.08,wx1=sx+sw*.5+.08,wz0=sz0-.08,wz1=sz1+.08;
  const xL=s1.cx-iw*.5,xR=s1.cx+iw*.5,zB=s1.cz-id*.5,zF=s1.cz+id*.5;
  const slab=(ax,az,bx,bz)=>{const w=bx-ax,d=bz-az;if(w>.08&&d>.08)vB('vWood',(ax+bx)*.5,s1.y-.16,(az+bz)*.5,w,.18,d,0,col.tim);};
  slab(wx1,zB,xR,zF);
  slab(xL,wz1,wx1,zF);
  slab(xL,zB,wx0,wz1);
  slab(xL,zB,wx1,wz0);
  const tread=run/n,rh=rise/n;
  for(let k=0;k<n;k++){
   const stY=s0.y+(k+1)*rh,stZ=sz1-(k+.5)*tread;
   vB('vWood',sx,s0.y,stZ,sw,stY-s0.y,tread+.03,0,col.tim);
  }
  for(const sg of[-1,1]){
   const ox=sx+sg*(sw*.5+.04);
   vBeam([ox,s0.y+.12,sz1],[ox,s1.y-.06,sz0],.14,col.tim,'vWood');
   vBeam([ox,s0.y+.96,sz1],[ox,s1.y+.88,sz0],.06,col.trim||col.tim,'vWood');
   vB('vWood',ox,s0.y,sz1,.07,.96,.07,0,col.tim);
   vB('vWood',ox,s1.y,sz0,.07,.88,.07,0,col.tim);
  }
  vB('vWood',wx1+.04,s1.y,(wz0+wz1)*.5,.08,.92,wz1-wz0,0,col.tim);
 }
}

function xmodDraw(H){reseed(35201+(H.seed%9973));const F=H.frame,S=H.style,col=xmodCols(H),P=F.plinth,kind=xmodKind(H),nd=F.nd?F.nd:0,drop=F.drop?F.drop:0,g0=-drop;
 const C0=VERN.cur,ownHollow=!!(C0&&!C0.hollow&&H.interior&&typeof vnBody==='function');   /* hollow only where the page carries the Vernacular's hollow bodies (the kit sheet does not) */if(ownHollow)C0.hollow=[];
 const hAll=P+F.hs.reduce((a,b)=>a+b,0)+1.5-drop;
 vnReg('Modular house, '+H.wealth+' ('+F.kind+(nd?', '+F.dropKind:'')+', '+F.bays+' bays, '+F.storeys+' storeys)',F.cx,F.cz,Math.max(F.W,F.D)/2,hAll);
 const uKind=H.wealth==='poor'?'stone':'dressed',uFlat=XMOD_FLAT[uKind];
 if(drop>0&&F.skirt)vB(uFlat,F.cx,g0-F.skirt,F.cz,F.W+.16,F.skirt,F.D+.16,0,col.stone);
 xnWall(F.cx,g0,F.cz,F.W+.4,P,F.D+.4,0,col.stone,uKind);
 /* the storeys, each starting where the last one's batter ended; the roof court's upper storey on the back half */
 const ST=[];let y=g0+P,w=F.W,d=F.D,cz=F.cz;
 for(let i=0;i<F.storeys;i++){const h=F.hs[i];
  if(i<nd){
   if(!F.cellar&&VERN.cur&&VERN.cur.hollow&&H.interior){vnBody(uFlat,F.cx,y,cz,w,h,d,0,col.stone,{t:XMOD_T[H.wealth],floor:false});
    if(i===nd-1){const tt=XMOD_T[H.wealth];vB('vWood',F.cx,y+h-.18,cz,w-2*tt+.02,.18,d-2*tt+.02,0,col.tim);}}
   else vB(uFlat,F.cx,y,cz,w,h,d,0,col.stone);
   vB('vStone',F.cx,y+h-.14,cz,w+.22,.16,d+.22,0,col.stone);
   ST.push({cx:F.cx,cz,y,h,w,d,k:1});y+=h;continue;}
  if(XMOD.STEP(F.kind)&&i>nd){const s0=ST[i-1],tw=s0.w*s0.k,td=s0.d*s0.k,UD=Math.min(i===nd+1?F.upper.depth:F.upper.depth2,td-1.6),cd=td-UD;
   /* the court's roof over the front, in front of the upper storey (its floor under the upper storey is the plan's, with
      the stair's hole: 69e vnIxStructure); the parapet's back run stands against the upper storey's front */
   xnFlatRoof(F.cx,y,s0.cz+td/2-cd/2,tw,cd,0,col.wall,{parapet:.9,band:S.band!=='none'?col.maroon:null,gold:S.band==='gold'});
   if(!(VERN.cur&&VERN.cur.hollow&&H.interior))vB('xWashB',F.cx,y,s0.cz-td/2+UD/2,tw,.35,UD,0,col.wall);
   w=F.kind==='terrace'?tw:tw-.8;d=UD;cz=s0.cz-td/2+UD/2;y+=.35;}
  const k=xmodWall(H,F.cx,y,cz,w,h,d,col.wall,kind);ST.push({cx:F.cx,cz,y,h,w,d,k});
  /* the course between storeys (not under the roof court's slab) */
  if(i<F.storeys-1&&!XMOD.STEP(F.kind)){const tw=w*k,td=d*k;
   if(S.course==='twig')xnBand(F.cx,y+h-.5,cz,tw,td,0,.45,col.maroon);
   else vB('xPaint',F.cx,y+h-.08,cz,tw+.06,.1,td+.06,0,S.course==='paint'?col.trim:xC(XPAL.black));}
  y+=h;w*=k;d*=k;}
 /* the ell's wing: one storey on its own plinth (and undercroft stone base on a slope), its low parapet */
 let WS=null;if(F.wing){const g=F.wing,wy=nd?0:P;
  if(drop>0)vB(uFlat,g.cx,g0-(F.skirt||0),g.cz,g.W+.2,drop+(F.skirt||0),g.D+.2,0,col.stone);
  else xnWall(g.cx,0,g.cz,g.W+.4,P,g.D+.4,0,col.stone,uKind);
  vnReg('Modular house, its wing',g.cx,g.cz,Math.max(g.W,g.D)/2,wy+g.h+1);
  const k=xmodWall(H,g.cx,wy,g.cz,g.W,g.h,g.D,col.wall,kind);WS={cx:g.cx,cz:g.cz,y:wy,h:g.h,w:g.W,d:g.D,k};
  xnFlatRoof(g.cx,wy+g.h,g.cz,g.W*k,g.D*k,0,col.wall,{parapet:.45});}
 const R=xmodRoof(H,ST[ST.length-1],col);
 /* every slot through its part; a span part (cumba, rabsel) gets its run and centre */
 for(const slot of Object.keys(H.slots)){const id=H.slots[slot];if(slot==='F.roof'||slot.startsWith('top.'))continue;
  const fn=XMOD_DRAW[id];if(!fn){reportErr('xmod: no part '+id+' for '+slot);continue;}
  let c;if(slot==='F.arcade'){const s0=ST[0],f0=1-(1-s0.k)*1.5/s0.h;c={x:s0.cx,z:s0.cz+s0.d*f0/2,zb:s0.cz+s0.d/2,ry:0,y:s0.y,h:s0.h,bw:s0.w*f0/F.bays,wt:s0.w*f0,n:F.bays,d:F.arcade.d,s:0,col,H,slot,P:F.plinth,face:'F',st:s0};}
  else if(slot.startsWith('yard.')){const n=Object.keys(H.slots).filter(k=>k.startsWith('yard.')).length,i=+slot.split('.')[1],yw=F.W/n;
   c={x:F.cx-F.W/2+yw*(i+.5),z:F.cz-F.D/2-F.yard/2-.1,ry:0,y:0,w:yw-.3,d:F.yard-.4,col,H,slot,P:F.plinth,face:'Y'};}
  else if(slot.indexOf('.awn.')>0){c=xmodSlotCtx(H,ST,WS,'F.0.'+slot.split('.')[2],col);if(c)c.slot=slot;}else c=xmodSlotCtx(H,ST,WS,slot,col);
  if(!c)continue;
  if(id==='cumba'){c.spanX=c.st.cx;c.spanW=c.st.w-.4;}
  if(id==='rabsel'){c.spanX=c.x+c.bw/2;c.spanW=2*c.bw-.5;}
  fn(c);}
 xmodTops(H,R,col);
 /* hollow: the walls now, cut round every part's opening, then the record's rooms planned inside them; fallback draws walkable upper floor slabs with stairwells + solid timber stairs when KratorInteriors is absent */
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior){vnHollowFlush(C);if(typeof KratorInteriors!=='undefined'&&KratorInteriors&&KratorInteriors.sets){vnIxStructure(C,H.interior);xmodDressIxStairs(H,col);}else xmodDrawFallbackStairs(H,ST,col);C.hollow.length=0;}
 else{xmodDrawFallbackStairs(H,ST,col);}
 if(ownHollow&&C0)C0.hollow=null;}

function xmodDressIxStairs(H,col){
 if(!H.interior||typeof VHOLLOW==='undefined'||!VHOLLOW.plans)return;
 const inst=VHOLLOW.plans[H.interior.key];if(!inst||!inst.buildings)return;
 const stC=col.tim,rlC=col.trim||col.tim;
 for(const Bd of inst.buildings){
  for(const S of Bd.stairs||[]){
   if(!S.foot||!S.top||!S.dir)continue;
   const d=S.dir,side=[-d[1],d[0]],hw=S.w*.5+.04;
   for(const sg of[-1,1]){
    const ox=side[0]*sg*hw,oz=side[1]*sg*hw;
    vBeam([S.foot[0]+ox,S.y0+.12,S.foot[1]+oz],[S.top[0]+ox,S.y1-.06,S.top[1]+oz],.14,stC,'vWood');
    vBeam([S.foot[0]+ox,S.y0+.96,S.foot[1]+oz],[S.top[0]+ox,S.y1+.88,S.top[1]+oz],.06,rlC,'vWood');
    vB('vWood',S.foot[0]+ox,S.y0,S.foot[1]+oz,.07,.96,.07,0,stC);
    vB('vWood',S.top[0]+ox,S.y1,S.top[1]+oz,.07,.88,.07,0,stC);
   }
   if(S.kind!=='stair'){
    const rise=S.y1-S.y0,n=Math.max(10,Math.round(rise/.22));
    for(let i=1;i<n;i++){
     const f=i/n;
     vB('vWood',S.foot[0]+(S.top[0]-S.foot[0])*f,S.y0+rise*f-.04,S.foot[1]+(S.top[1]-S.foot[1])*f,S.w,.05,.18,S.ry,stC);
    }
   }
  }
 }
}

/* a packer's town options for the next proto (tools/kit_pack.py's _xProto sets XMOD_PROTO_OPTS around one XAK.proto call, whose
   VERN.place passes only v: the menu's option entries, kits/xanadu/mod-menu.json); the def's own o wins */
function xmodBuild(wealth,G,o){const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 const P=(typeof XMOD_PROTO_OPTS!=='undefined'&&XMOD_PROTO_OPTS)||null;
 if(P){o=Object.assign({},o);for(const k of['frame','trade','small','mix','drop'])if(o[k]==null&&P[k]!=null)o[k]=P[k];}
 const dk=typeof o.drop==='string'?o.drop:null;
 const H=o.house||XMOD.house({wealth,seed:o.seed!=null?o.seed:KMODHOUSE.seedFor(35201,wi,v),id:o.id!=null?o.id:'xa_mod_'+wealth+(dk&&dk!=='flat'?'~'+dk:'')+'#'+v,world:o.world,frame:o.frame,mix:o.mix,trade:o.trade,small:o.small,drop:dk});
 G.userData.xmod=H;xmodDraw(H);}
function buildXaModPoor(G,o){reseed(35211+(o.v|0));xmodBuild('poor',G,o);}
function buildXaModMiddle(G,o){reseed(35221+(o.v|0));xmodBuild('middle',G,o);}
function buildXaModRich(G,o){reseed(35231+(o.v|0));xmodBuild('rich',G,o);}
XA.def({key:'xa_mod_poor',name:'Modular house',family:'Modular houses — poor',tags:XTAG_DW('poor'),w:12,d:12,h:9,fw:11,fd:11,nv:8,build:buildXaModPoor});
XA.def({key:'xa_mod_middle',name:'Modular house',family:'Modular houses — middle',tags:XTAG_DW('middle'),w:16,d:16,h:13,fw:15,fd:15,nv:8,build:buildXaModMiddle});
XA.def({key:'xa_mod_rich',name:'Modular house',family:'Modular houses — rich',tags:XTAG_DW('rich'),w:22,d:22,h:17,fw:21,fd:21,nv:8,build:buildXaModRich});
