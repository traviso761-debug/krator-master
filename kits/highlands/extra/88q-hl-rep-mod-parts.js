/* ================================================================= HIGHLANDS REPUBLICAN: modular house parts (88q)
   [draw]. Reusable architectural parts for HLREP_MOD (88p): Carpathian/Saxon/Slavic nalichniki, prichelina lace,
   rospis' friezes, Sibiu eyelid dormers, bochka/shatior/onion towers, and native East Highland dougong bracket
   galleries & caihua painted lintels (no dependency on 73b-hl-frame.js or 89y-hl-furnish.js).
   All top-level names use prefix hlrm / HLREP_MOD_. Avoids || on numeric defaults for tools/check_source.py. */

function hlrmEnsureWoodV(){
 if(typeof KIT!=='undefined'&&KIT.defs&&!KIT.defs.hlrmWoodV&&typeof VBOX!=='undefined'&&typeof MAT!=='undefined'&&MAT.woodV){
  kdef('hlrmWoodV',VBOX,MAT.woodV);
 }
 return(typeof KIT!=='undefined'&&KIT.defs&&KIT.defs.hlrmWoodV)?'hlrmWoodV':'vWood';
}

/* clamp an opening width strictly inside its bay and wall span */
function hlrmClampW(bw,want,pad){
 const m=pad==null?.32:pad;
 return Math.max(.55,Math.min(want,bw-m));
}

/* native East Highland caihua painted architrave / lintel (works without 73b-hl-frame.js) */
function hlrmCaihuaLintel(x,y,z,ry,w,h,col){
 const hh=h==null?.28:h;
 const p=loc(x,z,0,.09,ry),p2=loc(x,z,0,.135,ry);
 const teal=hC(HPAL.teal),blue=hC(HPAL.blue),red=hC(HPAL.red),ochre=hC(HPAL.ochre),wht=hC(HPAL.white);
 vB('hPaint',p[0],y,p[1],w,hh,.10,ry,teal);
 vB('hPaint',p2[0],y+hh*.14,p2[1],Math.max(.3,w-.16),hh*.72,.04,ry,blue);
 vB('hFrzT',p2[0],y+hh*.22,p2[1],Math.max(.24,w-.36),hh*.56,.055,ry);
 vB('hPaint',p2[0],y+hh-.045,p2[1],w+.04,.045,.06,ry,wht);
 vB('hPaint',p2[0],y,p2[1],w+.04,.04,.06,ry,ochre);
 if(w>=1.2){
  for(const sx of[-1,1]){
   const q=loc(x,z,sx*(w/2-.16),.145,ry);
   vB('hPaint',q[0],y+hh*.16,q[1],.22,hh*.68,.05,ry,red);
   vB('hGoldB',q[0],y+hh*.34,q[1],.10,hh*.32,.07,ry,col.gold);
  }
 }
}

/* direct dougong bracket row (immediate draw, no deferred flush queue required) */
function hlrmDougongRow(x,y,z,ry,w,n,s,col){
 const cnt=Math.max(2,n|0),sc=s==null?.38:s;
 const pB=loc(x,z,0,.08,ry);
 vB('hPaint',pB[0],y-.14,pB[1],w,.14,.26,ry,col.woodDark);
 for(let i=0;i<cnt;i++){
  const u=-w/2+w*(i+.5)/cnt;
  const p=loc(x,z,u,.05,ry);
  hnDougong(p[0],y,p[1],ry,sc,col.accent,col.red);
 }
}

/* hillside / flat plinth: rests cleanly at y = 0 on flat lots; extends battered cellar down to -slopeDrop on slopes */
function hlrmDrawPlinth(H,col){
 const F=H.frame,P=F.plinth,sd=F.slopeDrop;
 const isRich=H.wealth==='rich',isPoor=H.wealth==='poor';
 const mainIt=isRich?'vStone':'hRubB',mainC=isRich?col.ashlar:col.rubble;
 vB(mainIt,F.cx,0,F.cz,F.W+.36,P,F.D+.36,0,mainC);
 if(!isPoor){
  vB('vStone',F.cx,P-.14,F.cz,F.W+.48,.16,F.D+.48,0,col.ashlar);
 }
 if(sd>0){
  /* battered hillside underpinning + stepped podklet cellar extending down to y = -sd */
  kput(isRich?'vBatterS':'hBatterRub',[F.cx,-sd,F.cz],null,[F.W+1.05,sd+.08,F.D+1.05],mainC);
  vB('vStone',F.cx,-.08,F.cz,F.W+.62,.14,F.D+.62,0,col.ashlar);
  for(const sx of[-1,1])for(const sz of[-1,1]){
   kput(isRich?'vBatterS':'hBatterRub',[F.cx+sx*(F.W/2+.16),-sd,F.cz+sz*(F.D/2+.16)],null,[.78,sd+P*.45,.78],col.rubble);
  }
  if(sd>=.85){
   /* recessed downhill cellar arch on +z face */
   const ah=Math.min(1.85,sd+P-.35),aw=Math.min(1.6,F.W*.24);
   const az=F.cz+F.D/2+.38;
   kput('hRAArchS',[F.cx,-sd+.04,az],null,[aw+.45,ah,.32],col.ashlar);
   vB('vWood',F.cx,-sd+.04,az-.06,aw*.72,ah*.84,.08,0,col.woodDark);
  }
 }
}

/* between-storey or eave cornice */
function hlrmDrawCornice(H,x,y,z,w,d,col,between,wallT){
 const id=H.slots['F.cornice'];
 const faces=[
  [x,z+d/2,w,0],
  [x,z-d/2,w,Math.PI],
  [x+w/2,z,d,Math.PI/2],
  [x-w/2,z,d,-Math.PI/2]
 ];
 if(id==='cornice_ashlar'){
  const h=.36;
  if(between){
   vnBand('vStone',x,y,z,w+.42,h,d+.42,0,col.ashlar,wallT+.21);
  }else{
   vB('vStone',x,y,z,w+.46,h,d+.46,0,col.ashlar);
  }
  const nd=Math.max(4,Math.round(w/1.1));
  for(let i=0;i<nd;i++){
   const ux=-w/2+w*(i+.5)/nd;
   vB('hGoldB',x+ux,y+h*.25,z+d/2+.24,.12,.14,.06,0,col.gold);
  }
  return y+h;
 }
 if(id==='cornice_caihua'){
  const h=.34;
  if(between){
   vnBand('vWood',x,y,z,w+.32,h,d+.32,0,col.woodDark,wallT+.16);
  }else{
   vB('vWood',x,y,z,w+.36,h,d+.36,0,col.woodDark);
  }
  for(const fc of faces){
   hlrmCaihuaLintel(fc[0],y+.03,fc[1],fc[3],fc[2]+.18,h-.06,col);
   if(!between){
    const nb=Math.max(3,Math.round(fc[2]/2.1));
    hlrmDougongRow(fc[0],y-.08,fc[1],fc[3],fc[2]-.4,nb,.36,col);
   }
  }
  return y+h;
 }
 if(id==='cornice_rospis'){
  const h=.28;
  if(between){
   vnBand('vWood',x,y,z,w+.38,h,d+.38,0,col.wood,wallT+.19);
  }else{
   vB('vWood',x,y,z,w+.34,h,d+.34,0,col.wood);
  }
  for(const fc of faces){
   const p=loc(fc[0],fc[1],0,.18,fc[3]);
   vB('hFrzA',p[0],y+.02,p[1],fc[2]+.12,h-.04,.08,fc[3]);
  }
  if(between){
   const nj=Math.max(3,Math.round(w/1.4));
   for(let i=0;i<=nj;i++){
    const ux=x-w/2+w*i/nj;
    kput('hArmW',[ux,y-.22,z+d/2+.16],qEuler(0,Math.PI/2,0),[.16,.44,.38],col.wood);
   }
  }
  return y+h;
 }
 /* cornice_prichelina */
 const h=.24;
 if(between){
  vnBand('vWood',x,y,z,w+.28,h,d+.28,0,col.wood,wallT+.14);
 }else{
  vB('vWood',x,y,z,w+.28,h,d+.28,0,col.wood);
  const lp=loc(x,z+d/2,0,.18,0);
  kput('hLaceV',[lp[0],y-.16,lp[1]],qEuler(0,0,0),[w+.3,.30,1],col.trim);
 }
 return y+h;
}

/* roofs + dormers + chimneys */
function hlrmDrawRoof(H,x,y,z,w,d,col,gctx){
 const id=H.slots['F.roof'],ov=H.frame.overhang,S=H.style;
 const litK=S.lit&&vLit()?'lit':'glass';
 gctx.roof={x,y,z,w,d,ry:0};

 if(id==='roof_shingle_gable'){
  const pitch=1.08,rise=pitch*d/2;
  const endIt=S.wall==='logs'?'hGableLog':'vGableW';
  hnGable(x,y,z,w,d,pitch,0,'vShingleB',col.shingle,ov,endIt,col.wood);
  hnBarge(x,y,z,w,d,rise,0,ov,col.trim,'lace');
  vnWin(x+w/2+.02,y+rise*.32,z,Math.PI/2,.58,.64,'open','hPaint',col.trim);
  vnWin(x-w/2-.02,y+rise*.32,z,-Math.PI/2,.58,.64,'open','hPaint',col.trim);
  hnStoneChimney(x-w*.24,y+rise*.42,z-d*.14,rise*.72+.85,.62);
 }else if(id==='roof_shingle_hip'){
  const rise=Math.min(3.4,Math.min(w,d)*.42);
  vnHipRoof('hHipSh',x,y,z,w,d,rise,0,col.shingle,ov);
  hnStoneChimney(x+w*.22,y+rise*.45,z-d*.15,rise*.65+.85,.62);
 }else if(id==='roof_scale_gable'){
  const pitch=1.18,rise=pitch*d/2;
  hnGable(x,y,z,w,d,pitch,0,'hGableSc',col.roof,ov,'vGablePl',col.stucco);
  hnBarge(x,y,z,w,d,rise,0,ov,col.trim,'lace');
  if(S.dormers>=1){
   const nd=w>=10?2:1;
   for(let i=0;i<nd;i++){
    const u=nd===2?(i===0?-w*.22:w*.22):0;
    hnRAEyelid(x,y,z,0,d,pitch,1,u,d*.26,1.65,.88,col.roof);
   }
  }
  hnStoneChimney(x-w*.28,y+rise*.48,z-d*.14,rise*.62+.95,.72);
  if(S.chimneys>=2)hnStoneChimney(x+w*.28,y+rise*.48,z-d*.14,rise*.62+.95,.72);
 }else if(id==='roof_slate_hip'){
  const rise=Math.min(4.2,Math.min(w,d)*.46);
  vnHipRoof('hHipSc',x,y,z,w,d,rise,0,col.roof,ov);
  if(S.dormers>=1){
   const dw=1.55,dh=1.25,dz=z+d*.28;
   vB('vPlaster',x,y+.55,dz,dw,dh,1.8,0,col.stucco);
   vnWin(x,y+.82,dz+.90,0,.74,.78,litK,'hPaint',col.trim);
   vnGableRoof(x,y+.55+dh,dz,2.0,dw,dw*.55,Math.PI/2,'hGableSc',col.roof,.18,'vGablePl',col.stucco);
  }
  for(const sx of[-1,1]){
   const fx=x+sx*Math.max(.8,(w-d)*.35);
   vPst('vIron',fx,y+rise-.05,z,.04,.85,col.iron);
   vBall('hGold',fx,y+rise+.82,z,.13,col.gold);
  }
  hnStoneChimney(x-w*.26,y+rise*.45,z-d*.18,rise*.68+.95,.76);
  hnStoneChimney(x+w*.26,y+rise*.45,z-d*.18,rise*.68+.95,.76);
 }else if(id==='roof_slate_gable'){
  const pitch=1.15,rise=pitch*d/2;
  hnGable(x,y,z,w,d,pitch,0,'hGableSc',col.roof,ov,'vGablePl',col.stucco);
  hnBarge(x,y,z,w,d,rise,0,ov,col.trim,'lace');
  /* front gabled dormer / cross-gable accent */
  const nd=w>=12?2:1;
  for(let i=0;i<nd;i++){
   const u=nd===2?(i===0?-w*.24:w*.24):0;
   hnRADormer(x,y,z,0,d,pitch,1,u,d*.28,1.75,1.35,col.stucco,col.roof,col.trim,litK);
  }
  for(const sx of[-1,1]){
   vPst('vIron',x+sx*(w*.42),y+rise-.05,z,.04,.95,col.iron);
   vBall('hGold',x+sx*(w*.42),y+rise+.92,z,.14,col.gold);
  }
  hnStoneChimney(x-w*.28,y+rise*.45,z-d*.16,rise*.65+1.0,.78);
  hnStoneChimney(x+w*.28,y+rise*.45,z-d*.16,rise*.65+1.0,.78);
 }else if(id==='roof_terem_bochka'){
  const rise=Math.min(4.0,Math.min(w,d)*.42);
  vnHipRoof('hHipSc',x,y,z,w,d,rise,0,col.roof,ov);
  /* front and rear kokoshnik gables + central bochka barrel ridge crest */
  for(const sz of[-1,1]){
   const ry=sz>0?0:Math.PI;
   hnKokoshnik(x,y+.12,z+sz*(d/2+.04),ry,3.0,2.1,'hKeelSc',col.roof,true);
   for(const sx of[-1,1]){
    hnKokoshnik(x+sx*(w*.28),y+.10,z+sz*(d/2+.02),ry,1.9,1.35,'hKeelSc',col.roof,true);
   }
  }
  const bw=Math.max(3.2,w*.36);
  hnBochka(x,y+rise-.35,z,bw,3.0,2.15,0,'hKeelSc',col.roof);
  for(const sx of[-1,1]){
   vPst('vIron',x+sx*(bw*.44),y+rise+1.72,z,.04,.95,col.iron);
   vBall('hGold',x+sx*(bw*.44),y+rise+2.68,z,.15,col.gold);
  }
  hnStoneChimney(x-w*.30,y+rise*.42,z-d*.16,rise*.65+1.1,.80);
  hnStoneChimney(x+w*.30,y+rise*.42,z-d*.16,rise*.65+1.1,.80);
 }
}

const HLREP_MOD_DRAW={
 blank:function(){},

 /* ---- WINDOWS ---- */
 win_nalichnik:function(c){
  const w=hlrmClampW(c.bw,c.H.wealth==='poor'?.82:.96,.52);
  const h=c.H.wealth==='poor'?1.02:1.28,wy=c.y+c.sill;
  const kind=c.H.wealth==='poor'?'glass':(c.H.style.lit&&vLit()?'lit':'glass');
  hnNal(c.x,wy,c.z,c.ry,w,h,kind,c.col.trim,{shutters:c.H.wealth!=='poor',keel:c.s>0,accent:c.col.accent});
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_shutter:function(c){
  const w=hlrmClampW(c.bw,c.H.wealth==='poor'?.86:1.05,.52);
  const h=c.H.wealth==='poor'?1.00:1.35,wy=c.y+c.sill;
  const kind=c.H.style.lit&&vLit()?'lit':'glass';
  vnWin(c.x,wy,c.z,c.ry,w,h,kind,c.frameIt,c.frameIt==='vStone'?c.col.ashlar:c.col.trim,false);
  hnRAShutters(c.x,wy,c.z,c.ry,w,h,c.col.shutter);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_lattice:function(c){
  const w=hlrmClampW(c.bw,1.12,.48),h=1.32,wy=c.y+c.sill;
  const kind=c.H.style.lit&&vLit()?'lit':'glass';
  const wv=hlrmEnsureWoodV();
  vnWin(c.x,wy,c.z,c.ry,w,h,kind,'hPaint',c.col.red,false);
  /* lattice mullions + caihua painted lintel head */
  for(const u of[-w*.22,0,w*.22]){
   const mp=loc(c.x,c.z,u,.08,c.ry);
   vB(wv,mp[0],wy+.06,mp[1],.045,h-.12,.05,c.ry,c.col.red);
  }
  const hr=loc(c.x,c.z,0,.08,c.ry);
  vB('hPaint',hr[0],wy+h*.52,hr[1],w-.08,.045,.05,c.ry,c.col.red);
  hlrmCaihuaLintel(c.x,wy+h+.06,c.z,c.ry,w+.32,.24,c.col);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_grille:function(c){
  const w=hlrmClampW(c.bw,1.16,.46),h=1.62,wy=c.y+c.sill;
  const kind=vLit()?'lit':'glass';
  vnWin(c.x,wy,c.z,c.ry,w,h,kind,'vStone',c.col.ashlar,false);
  /* moulded pediment + wrought-iron grille bars */
  const hd=loc(c.x,c.z,0,.14,c.ry);
  vB('vStone',hd[0],wy+h+.06,hd[1],w+.44,.16,.20,c.ry,c.col.ashlar);
  vB('hGoldB',hd[0],wy+h+.12,hd[1],.14,.14,.22,c.ry,c.col.gold);
  const nb=4;
  for(let i=0;i<=nb;i++){
   const gx=loc(c.x,c.z,-w*.42+w*.84*i/nb,.13,c.ry);
   vB('vIron',gx[0],wy+.04,gx[1],.032,h-.08,.032,c.ry,c.col.iron);
  }
  for(const fy of[.28,.72]){
   const hb=loc(c.x,c.z,0,.14,c.ry);
   vB('vIron',hb[0],wy+h*fy,hb[1],w*.90,.032,.032,c.ry,c.col.iron);
  }
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 win_lit:function(c){
  const w=hlrmClampW(c.bw,1.18,.46),h=1.56,wy=c.y+c.sill;
  vnWin(c.x,wy,c.z,c.ry,w,h,vLit()?'lit':'glass',c.frameIt,c.frameIt==='vStone'?c.col.ashlar:c.col.woodDark,true);
  const hd=loc(c.x,c.z,0,.12,c.ry);
  vB('hPaint',hd[0],wy+h+.05,hd[1],w+.38,.14,.16,c.ry,c.col.accent);
  if(c.face==='F')c.gctx.wins.push({x:c.x,y:wy,z:c.z,ry:c.ry,w,h});
 },

 /* ---- UPPER PROJECTION BAYS ---- */
 bay_oriel:function(c){
  const bw=hlrmClampW(c.bw,2.35,.22),bd=.92,p=loc(c.x,c.z,0,bd/2,c.ry);
  const wv=hlrmEnsureWoodV();
  vB('vWood',p[0],c.y-.16,p[1],bw,.18,bd,c.ry,c.col.woodDark);
  for(const sx of[-1,1]){
   const br=loc(c.x,c.z,sx*(bw*.40),bd*.45,c.ry);
   kput('hArmW',[br[0],c.y-.52,br[1]],qEuler(0,c.ry+Math.PI/2,0),[.18,.68,bd+.15],c.col.woodDark);
  }
  vB('vPlaster',p[0],c.y,p[1],bw-.06,c.h-.28,bd-.04,c.ry,c.col.stucco);
  for(const sx of[-1,1]){
   const ps=loc(c.x,c.z,sx*(bw/2-.06),bd-.04,c.ry);
   vB(wv,ps[0],c.y,ps[1],.14,c.h-.24,.14,c.ry,c.col.woodDark);
  }
  const wf=loc(c.x,c.z,0,bd,c.ry);
  vnWin(wf[0],c.y+.65,wf[1],c.ry,Math.min(1.25,bw*.58),1.28,c.H.style.lit&&vLit()?'lit':'glass','vWood',c.col.woodDark,false);
  vnShedRoof(p[0],c.y+c.h-.26,p[1],bw+.22,bd+.16,.42,c.ry,'hScaleB',c.col.roof,.16,.10);
 },

 bay_dougong_gal:function(c){
  const bw=hlrmClampW(c.bw,2.45,.20),bd=1.08,p=loc(c.x,c.z,0,bd/2,c.ry);
  const wv=hlrmEnsureWoodV();
  vB('vWood',p[0],c.y-.16,p[1],bw,.18,bd,c.ry,c.col.woodDark);
  for(const sx of[-1,1]){
   const br=loc(c.x,c.z,sx*(bw*.42),bd*.32,c.ry);
   hnDougong(br[0],c.y-.62,br[1],c.ry,.42,c.col.accent,c.col.red);
   const pr=loc(c.x,c.z,sx*(bw/2-.08),bd-.08,c.ry);
   vB(wv,pr[0],c.y,pr[1],.14,c.h-.22,.14,c.ry,c.col.red);
  }
  /* balustrade + caihua lintel + upturned eave hood */
  const rl=loc(c.x,c.z,0,bd-.06,c.ry);
  kput('hLaceB',[rl[0],c.y+.48,rl[1]],qEuler(0,c.ry,0),[bw-.16,.92,1],c.col.woodDark);
  vB('hPaint',rl[0],c.y+.94,rl[1],bw+.06,.09,.12,c.ry,c.col.red);
  hlrmCaihuaLintel(rl[0],c.y+c.h-.52,rl[1],c.ry,bw,.26,c.col);
  vnShedRoof(p[0],c.y+c.h-.22,p[1],bw+.34,bd+.24,.46,c.ry,'hScaleB',c.col.roof,.22,.12);
  vnWin(c.x,c.y+.45,c.z,c.ry,Math.min(1.18,bw*.54),1.55,c.H.style.lit&&vLit()?'lit':'glass','hPaint',c.col.red,false);
 },

 bay_balcony:function(c){
  const bw=hlrmClampW(c.bw,2.30,.24);
  hnBalcony(c.x,c.y,c.z,c.ry,bw,.98,c.col.woodDark,c.col.trim,true);
  vnWin(c.x,c.y+.36,c.z,c.ry,Math.min(1.10,bw*.52),1.68,c.H.style.lit&&vLit()?'lit':'glass','vWood',c.col.woodDark,false);
 },

 /* ---- DOORS ---- */
 door_izba:function(c){
  const dw=c.dw==null?.95:c.dw,dh=1.95;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vWood',c.col.wood,c.col.leaf,c.step);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 door_saxon:function(c){
  const dw=c.dw==null?1.15:c.dw,dh=2.24;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vStone',c.col.ashlar,c.col.leaf,c.step);
  const hd=loc(c.x,c.z,0,.12,c.ry);
  vB('vStone',hd[0],c.y+dh+.04,hd[1],dw+.52,.20,.22,c.ry,c.col.ashlar);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 door_carriage:function(c){
  const dw=c.dw==null?1.65:c.dw,dh=2.55;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vStone',c.col.ashlar,c.col.woodDark,false);
  const ap=loc(c.x,c.z,0,.14,c.ry);
  kput('hRAArchS',[ap[0],c.y,ap[1]],qEuler(0,c.ry,0),[dw+.68,dh+.42,.26],c.col.ashlar);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 door_kryltso:function(c){
  const dw=c.dw==null?1.15:c.dw,dh=2.25;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vWood',c.col.trim,c.col.leaf,false);
  hnRAKryltso(c.x,0,c.z,c.ry,dw+.35,c.y,c.col.wood,c.H.wealth==='poor'?'hKeelSh':'hKeelSc',c.col.roof,c.col.trim,2.45);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 door_perron:function(c){
  const dw=c.dw==null?1.45:c.dw,dh=2.62;
  vnDoor(c.x,c.y,c.z,c.ry,dw,dh,'vStone',c.col.ashlar,c.col.leaf,false);
  const lnd=loc(c.x,c.z,0,.62,c.ry);
  vB('vStone',lnd[0],0,lnd[1],dw+1.4,c.y,1.24,c.ry,c.col.ashlar);
  const steps=Math.max(3,Math.round(c.y/.20)),stPos=loc(c.x,c.z,0,1.24+steps*.16,c.ry);
  vnStairs(stPos[0],0,stPos[1],c.ry,dw+1.0,c.y,steps,'vStone',c.col.ashlar);
  const hd=loc(c.x,c.z,0,.15,c.ry);
  vB('vStone',hd[0],c.y+dh+.05,hd[1],dw+.72,.24,.26,c.ry,c.col.ashlar);
  vBall('hGold',hd[0],c.y+dh+.38,hd[1],.14,c.col.gold);
  if(c.face==='F'&&!c.gctx.door)c.gctx.door={x:c.x,y:c.y,z:c.z,ry:c.ry,w:dw,h:dh};
 },

 /* ---- AWNINGS, PORCHES & ARCADES ---- */
 awn_stoop:function(c){
  if(c.H.grafts&&c.H.grafts['G.awning'])return;
  const w=Math.min(2.1,c.bw-.15),p=loc(c.x,c.z,0,.58,c.ry);
  const wv=hlrmEnsureWoodV();
  for(const sx of[-1,1]){
   const q=loc(c.x,c.z,sx*(w*.42),1.02,c.ry);
   vB(wv,q[0],0,q[1],.12,c.y+2.18,.12,c.ry,c.col.wood);
  }
  vnShedRoof(p[0],c.y+2.18,p[1],w+.2,1.18,.36,c.ry,'vShingleB',c.col.shingle,.18,.10);
 },

 awn_caihua_hood:function(c){
  if(c.H.grafts&&c.H.grafts['G.awning'])return;
  const w=Math.min(2.3,c.bw-.12),p=loc(c.x,c.z,0,.55,c.ry);
  hlrmCaihuaLintel(c.x,c.y+2.26,c.z,c.ry,w,.24,c.col);
  for(const sx of[-1,1]){
   const bp=loc(c.x,c.z,sx*(w*.38),.12,c.ry);
   hnDougong(bp[0],c.y+2.05,bp[1],c.ry,.34,c.col.accent,c.col.red);
  }
  vnShedRoof(p[0],c.y+2.46,p[1],w+.3,1.15,.38,c.ry,c.H.wealth==='poor'?'vShingleB':'hScaleB',c.H.wealth==='poor'?c.col.shingle:c.col.roof,.20,.10);
 },

 awn_laube_arcade:function(c){
  const F=c.H.frame,ad=1.45,az=F.cz+F.D/2+ad/2;
  vB('vStone',F.cx,0,az,F.W+.1,F.plinth,ad,0,colOrAshlar(c.col));
  const nb=F.bays,bw=F.W/nb;
  for(let i=0;i<nb;i++){
   const ax=F.cx-F.W/2+bw*(i+.5);
   kput('hRAArchS',[ax,F.plinth,F.cz+F.D/2+ad-.18],null,[bw+.06,F.hs[0]-.12,.34],c.col.ashlar);
  }
  vB('vStone',F.cx,F.plinth+F.hs[0]-.14,az,F.W+.24,.18,ad+.12,0,c.col.ashlar);
 },

 awn_dougong_porch:function(c){
  const F=c.H.frame,pd=1.65,pw=Math.min(F.W-.6,Math.max(3.4,c.bw*1.6));
  const pz=F.cz+F.D/2+pd/2,wv=hlrmEnsureWoodV();
  vB('vStone',c.x,0,pz,pw+.2,F.plinth,pd,0,c.col.ashlar);
  const steps=Math.max(2,Math.round(F.plinth/.20));
  vnStairs(c.x,0,F.cz+F.D/2+pd+steps*.16,0,1.4,F.plinth,steps,'vStone',c.col.ashlar);
  const ph=2.65;
  for(const sx of[-1,1]){
   const px=c.x+sx*(pw/2-.18);
   vB('vStone',px,F.plinth,F.cz+F.D/2+pd-.18,.34,.28,.34,0,c.col.ashlar);
   vB(wv,px,F.plinth+.28,F.cz+F.D/2+pd-.18,.18,ph-.28,.18,0,c.col.red);
   hnDougong(px,F.plinth+ph-.18,F.cz+F.D/2+pd-.18,0,.40,c.col.accent,c.col.red);
  }
  hlrmCaihuaLintel(c.x,F.plinth+ph-.32,F.cz+F.D/2+pd-.14,0,pw,.26,c.col);
  vnShedRoof(c.x,F.plinth+ph+.18,pz,pw+.5,pd+.3,.52,0,'hScaleB',c.col.roof,.26,.12);
 },

 awn_villa_loggia:function(c){
  const F=c.H.frame,ld=1.95,lw=Math.min(F.W-1.2,6.2),lz=F.cz+F.D/2+ld/2;
  const wv=hlrmEnsureWoodV();
  vB('vStone',F.cx,0,lz,lw,F.plinth,ld,0,c.col.ashlar);
  const nc=3;
  for(let i=0;i<=nc;i++){
   const lx=F.cx-(lw-.5)/2+(lw-.5)*i/nc;
   if(Math.abs(lx-c.x)<.78)continue;
   vB('vStone',lx,F.plinth,lz+ld*.38,.42,.95,.42,0,c.col.ashlar);
   vB(wv,lx,F.plinth+.95,lz+ld*.38,.20,F.hs[0]-1.15,.20,0,c.col.woodDark);
   hnDougong(lx,F.plinth+F.hs[0]-.36,lz+ld*.38,0,.38,c.col.accent,c.col.red);
  }
  vB('vWood',F.cx,F.plinth+F.hs[0]-.12,lz,lw+.35,.22,ld+.22,0,c.col.woodDark);
  vB('hFrzG',F.cx,F.plinth+F.hs[0]+.10,lz+ld/2+.06,lw+.15,.30,.08,0);
 },

 /* ---- YARD & COMPOUND DRESS ---- */
 yard_woodpile:function(c){
  const F=c.H.frame,wx=F.cx-F.W/2-1.15,wz=F.cz-.2;
  c.gctx.yard={x:wx,y:0,z:wz+1.4,ry:Math.PI/2};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  /* native stacked birch/pine woodpile using hLogX (no FURNISH dependency) */
  for(let row=0;row<4;row++){
   for(let k=0;k<4-Math.floor(row/2);k++){
    kput('hLogX',[wx,row*.22+.12,wz-.65+k*.36+row*.08],qEuler(0,Math.PI/2,0),[.95,.11,.11],c.col.wood);
   }
  }
  vnBarrel(F.cx+F.W/2+.75,0,F.cz+F.D/2-.9,.36,.92,c.col.wood);
  vnFence(F.cx,0,F.cz+.5,Math.min(c.H.lot.w-1.0,F.W+3.8),Math.min(c.H.lot.d-1.0,F.D+3.4),0,c.col.wood,2.2,1.05);
 },

 yard_barrel_fence:function(c){
  const F=c.H.frame,yx=F.cx+F.W/2+.9,yz=F.cz+F.D/2-.8;
  c.gctx.yard={x:yx,y:0,z:yz-1.0,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  vnBarrel(yx,0,yz,.38,.95,c.col.wood);
  vnCrate(yx+.08,0,yz-1.1,.72,.22,c.col.wood);
  vnFence(F.cx,0,F.cz+.4,Math.min(c.H.lot.w-1.0,F.W+3.4),Math.min(c.H.lot.d-1.0,F.D+3.2),0,c.col.wood,2.1,1.08);
 },

 yard_merchant:function(c){
  const F=c.H.frame,zf=F.cz+F.D/2+1.25;
  c.gctx.yard={x:F.cx-F.W/2+.8,y:0,z:zf,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  vB('hCobble',F.cx,.02,zf,F.W+.8,.04,2.2,0,c.col.rubble);
  vnBarrel(F.cx-F.W/2+.7,0,zf-.2,.38,.95,c.col.wood);
  vnCrate(F.cx+F.W/2-.85,0,zf-.2,.76,.18,c.col.wood);
 },

 yard_planter_lamp:function(c){
  const F=c.H.frame,zf=F.cz+F.D/2+1.35;
  c.gctx.yard={x:F.cx+F.W/2-1.1,y:0,z:zf,ry:0};
  if(c.H.grafts&&c.H.grafts['G.yard_dress'])return;
  vB('hAshlarP',F.cx,.02,zf,F.W*.72,.04,2.1,0,c.col.ashlar);
  for(const sx of[-1,1]){
   vnPlanter(F.cx+sx*(F.W/2-1.1),0,zf,1.35,.58,0,c.col.woodDark);
  }
  if(c.H.style.lit&&vLit())vnLampPost(F.cx+F.W/2-.45,0,zf+.75,2.85);
 },

 yard_patrician:function(c){
  const F=c.H.frame,CT=F.court||{W:Math.min(c.H.lot.w-1.2,F.W+5.8),D:Math.min(c.H.lot.d-1.2,F.D+6.8),h:2.15};
  const CW=CT.W,CD=CT.D,h=CT.h,zc=0;
  for(const sx of[-1,1]){
   vB('vStone',sx*CW/2,0,zc,.48,h,CD,0,c.col.rubble);
   vB('vStone',sx*CW/2,h,zc,.72,.22,CD+.22,0,c.col.ashlar);
  }
  vB('vStone',0,0,zc-CD/2,CW,h,.48,0,c.col.rubble);
  vB('vStone',0,h,zc-CD/2,CW+.22,.22,.72,0,c.col.ashlar);
  const segL=Math.max(1.2,CW/2-1.85);
  for(const sx of[-1,1]){
   vB('vStone',sx*(1.85+segL/2),0,zc+CD/2,segL,h,.48,0,c.col.rubble);
   vB('vStone',sx*(1.85+segL/2),h,zc+CD/2,segL+.22,.22,.72,0,c.col.ashlar);
   vB('vStone',sx*2.0,0,zc+CD/2,.82,h+.72,.82,0,c.col.ashlar);
   kput('hPyrSc',[sx*2.0,h+.72,zc+CD/2],null,[1.02,.58,1.02],c.col.roof);
   vBall('hGold',sx*2.0,h+1.34,zc+CD/2,.10,c.col.gold);
   if(vLit())vnLampPost(sx*2.95,0,zc+CD/2+.85,2.95);
  }
  for(let k=-2;k<=2;k++)vB('vIron',k*.55,0,zc+CD/2,.05,h-.22,.05,0,c.col.iron);
  vB('vIron',0,h-.36,zc+CD/2,3.3,.07,.07,0,c.col.iron);
  c.gctx.yard={x:-CW/2+2.0,y:0,z:zc+CD/2-1.5,ry:0};
  if(!(c.H.grafts&&c.H.grafts['G.yard_dress'])){
   for(const sx of[-1,1])vnPlanter(sx*(CW/2-2.2),0,zc+CD/2-1.5,1.9,.72,0,c.col.woodDark);
  }
 },

 /* ---- EMBLEMS & CORNER TOWERS ---- */
 emb_chimney_twin:function(c){
  const F=c.H.frame,yTop=F.plinth+F.hs.reduce((a,b)=>a+b,0);
  hnStoneChimney(F.cx+F.W*.26,yTop+.2,F.cz+F.D*.12,2.1,.56);
 },

 emb_rospis_crest:function(c){
  const F=c.H.frame,yy=F.plinth+F.hs[0]-.45,zf=F.cz+F.D/2+.06;
  vB('hFrzA',F.cx,yy,zf,Math.min(3.6,F.W*.42),.42,.08,0);
  if(typeof KIT!=='undefined'&&KIT.defs&&KIT.defs.hM_d_sun){
   kput('hM_d_sun',[F.cx,yy+.22,zf+.06],qEuler(0,0,0),[.52,.52,1],null);
  }
 },

 emb_caihua_banner:function(c){
  const F=c.H.frame,yy=F.plinth+F.hs[0]-.36,zf=F.cz+F.D/2+.04;
  hlrmCaihuaLintel(F.cx,yy,zf,0,Math.min(4.2,F.W*.48),.32,c.col);
  if(c.H.style.lit&&vLit()){
   const lx=F.cx+F.W/2-.42,lz=zf+.22;
   vB('vIron',lx,F.plinth+2.15,lz,.06,.06,.34,0,c.col.iron);
   vBall('vWinLit',lx,F.plinth+2.00,lz+.16,.12);
  }
 },

 emb_tower_tent:function(c){
  const F=c.H.frame,tw=2.9,tx=F.cx-F.W/2-.72,tz=F.cz+F.D/2-.95;
  const th=F.plinth+F.hs.reduce((a,b)=>a+b,0)+2.2;
  hnTower(tx,0,tz,tw,th,0,{shaft:'stucco',roof:'tent',loggia:true,c:c.col.stucco,qC:c.col.ashlar,roofC:c.col.roof,beamC:c.col.woodDark,trimC:c.col.trim,lit:vLit()});
 },

 emb_tower_onion:function(c){
  const F=c.H.frame,tw=2.9,tx=F.cx+F.W/2+.72,tz=F.cz+F.D/2-.95;
  const th=F.plinth+F.hs.reduce((a,b)=>a+b,0)+1.9;
  hnTower(tx,0,tz,tw,th,0,{shaft:'stucco',roof:'onion',onion:'G',loggia:true,c:c.col.stucco,qC:c.col.ashlar,roofC:c.col.roof,beamC:c.col.woodDark,trimC:c.col.trim,lit:vLit()});
 }
};

function colOrAshlar(col){
 return col&&col.ashlar?col.ashlar:hC(HPAL.ashlar[0]);
}
