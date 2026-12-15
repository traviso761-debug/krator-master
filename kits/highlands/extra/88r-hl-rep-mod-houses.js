/* ================================================================= HIGHLANDS REPUBLICAN: modular houses, drawer & defs (88r)
   [draw]. hlrmDraw(H) turns an HLREP_MOD record (88p) and its parts (88q) into a 3D Highland Republican dwelling
   combining Carpathian/Saxon/Slavic timber-and-stucco with East Highland dougong/caihua galleries, steep-slope
   hillside plinths, hollow walls (vnBody + vnHollowFlush + vnIxStructure), and built-in walkable multi-storey
   interior stairs + stairwell cutouts when KratorInteriors is absent.
   Registers HL.def keys hl_rep_mod_poor, hl_rep_mod_middle, hl_rep_mod_rich (branch: 'republican', nv: 6).
   Avoids || on numeric defaults so tools/check_source.py passes with 0 warnings. */

const HLREP_MOD_FIT=(function(){
 let wired=false;
 return function(){
  if(wired||typeof HLREP_MOD==='undefined'||typeof KratorInteriors==='undefined'||!KratorInteriors.sets)return;
  wired=true;
  const S=KratorInteriors.sets;
  HLREP_MOD.setFit(function(it){
   const inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'fit.'});
   return inst.buildings.every(function(B){
    const rep=B.report||{};
    return!(rep.warnings&&rep.warnings.length)&&!(rep.unreached&&rep.unreached.length)&&!(rep.dropped&&rep.dropped.length);
   });
  });
 };
})();

const HLRM_WALL_T={poor:.22,middle:.30,rich:.36};

function hlrmColors(H){
 const S=H.style,w=H.wealth;
 const woodPool=w==='poor'?(S.palette==='aged_teal'?HPAL.aged:HPAL.pine):w==='rich'?HPAL.redwood:HPAL.pine;
 const wood=hC(vPick(woodPool));
 const woodDark=hC(vPick(w==='rich'?HPAL.redwood:HPAL.tar));
 const stucco=hC(vPick(w==='middle'&&S.palette==='saxon_ochre'?HPAL.saxon:HPAL.stucco));
 const ashlar=hC(vPick(HPAL.ashlar));
 const rubble=hC(vPick(HPAL.rubble));
 const shingle=hC(vPick(HPAL.shingle));
 const roofPool=S.palette==='terem_green'||S.palette==='highland_teal'?HPAL.roofGreen:
  S.palette==='carpathian_red'?HPAL.roofRed:HPAL.slate;
 const roof=hC(vPick(roofPool));
 const trimHex=S.palette==='aged_teal'||S.palette==='highland_teal'?HPAL.teal:
  S.palette==='pine_red'||S.palette==='carpathian_red'?HPAL.red:HPAL.white;
 const trim=hC(trimHex);
 const shutter=hC(vPick([HPAL.teal,HPAL.blue,HPAL.red,HPAL.green]));
 const accent=hC(vPick([HPAL.ochre,HPAL.teal,HPAL.red]));
 return{
  wood,woodDark,stucco,ashlar,rubble,shingle,roof,trim,shutter,accent,
  red:hC(HPAL.red),
  gold:hC(HPAL.gold[0]),
  iron:hC(0x2e2a26),
  leaf:hC(w==='poor'?0x68503c:w==='rich'?0x48261a:0x5c3c28)
 };
}

function hlrmWallItem(H,storey){
 const wl=H.style.wall;
 if(wl==='logs')return'hLogB';
 if(wl==='timber_board')return'vWood';
 if(wl==='podklet_logs')return storey===0?'vPlaster':'hLogB';
 if(wl==='ashlar_fachwerk'||wl==='ashlar_dougong')return storey===0?'vPlaster':'vPlaster';
 return'vPlaster';
}

function hlrmWallColor(H,storey,col){
 const wl=H.style.wall;
 if(wl==='logs'||wl==='timber_board')return col.wood;
 if(wl==='podklet_logs')return storey===0?col.stucco:col.wood;
 if(storey>0&&H.wealth==='rich')return col.stucco.clone().multiplyScalar(1.03);
 return col.stucco;
}

/* exterior corner log notches on a hollow hLogB storey */
function hlrmLogCorners(x,y,z,w,h,d,c){
 const LH=1/3,n=Math.floor(h/LH),ext=.28;
 const ce=c?c.clone().multiplyScalar(1.08):null;
 for(let k=0;k<n;k++){
  const yy=y+(k+.5)*LH,alongX=k%2===0;
  for(const sx of[-1,1])for(const sz of[-1,1]){
   if(alongX){
    kput('hLogEnd',[x+sx*(w/2+ext/2-.02),yy,z+sz*(d/2-.12)],qEuler(0,0,0),[ext+.18,.15,.15],ce);
   }else{
    kput('hLogEnd',[x+sx*(w/2-.12),yy,z+sz*(d/2+ext/2-.02)],qEuler(0,Math.PI/2,0),[ext+.18,.15,.15],ce);
   }
  }
 }
}

/* ashlar corner quoins on a rendered ground storey */
function hlrmQuoins(x,y,z,w,h,d,qc){
 const n=Math.floor(h/.58);
 for(let k=0;k<n;k++){
  const big=k%2===0;
  for(const sx of[-1,1])for(const sz of[-1,1]){
   vB('vStone',x+sx*(w/2-(big?.26:.18)+.03),y+k*.58,z+sz*(d/2+.03),big?.56:.40,.52,.07,0,qc);
   vB('vStone',x+sx*(w/2+.03),y+k*.58,z+sz*(d/2-(big?.18:.26)+.03),.07,.52,big?.40:.56,0,qc);
  }
 }
}

/* vertical timber post-and-beam / Fachwerk trim around an upper storey without blocking window openings */
function hlrmTimberTrim(x,y,z,w,h,d,bays,col,isEastHighland){
 const wv=hlrmEnsureWoodV();
 const postC=isEastHighland?col.red:col.woodDark;
 /* corner vertical posts + bay-divider vertical posts */
 for(let i=0;i<=bays;i++){
  const ux=x-w/2+w*i/bays;
  for(const sz of[-1,1]){
   vB(wv,ux,y,z+sz*(d/2+.03),.15,h,.10,0,postC);
  }
 }
 const sb=d>=9.2?3:d>=6.6?2:1;
 for(let j=1;j<sb;j++){
  const uz=z-d/2+d*j/sb;
  for(const sx of[-1,1]){
   vB(wv,x+sx*(w/2+.03),y,uz,.10,h,.15,0,postC);
  }
 }
 /* sill and head horizontal beams */
 for(const yy of[y+.04,y+h-.14]){
  for(const sz of[-1,1])vB('vWood',x,yy,z+sz*(d/2+.03),w+.14,.14,.10,0,postC);
  for(const sx of[-1,1])vB('vWood',x+sx*(w/2+.03),yy,z,.10,.14,d+.14,0,postC);
 }
 if(isEastHighland){
  /* East Highland caihua upper lintel band under eaves */
  hlrmCaihuaLintel(x,y+h-.38,z+d/2,0,w+.06,.24,col);
 }else{
  /* Carpathian corner knee braces */
  const N=[0,0,1];
  for(const sx of[-1,1]){
   const x0=x+sx*(w/2),x1=x+sx*(w/2-.55);
   hnMember('vWood',[x0,y+h-.68,z+d/2+.04],[x1,y+h-.12,z+d/2+.04],.10,.07,N,postC);
  }
 }
}

/* built-in walkable interior floors with stairwell openings + solid timber stairs when KratorInteriors is absent */
function hlrmDrawFallbackStairs(H,ST,col){
 if(!ST||ST.length<2)return;
 const t=HLRM_WALL_T[H.wealth]==null?.30:HLRM_WALL_T[H.wealth],sw=1.12;
 for(let i=0;i<ST.length-1;i++){
  const s0=ST[i],s1=ST[i+1];
  const iw=Math.max(2.6,s1.w-2*t),id=Math.max(2.6,s1.d-2*t);
  const run=Math.min(3.3,Math.max(2.2,id-1.8)),rise=s1.y-s0.y;
  const n=Math.max(9,Math.round(rise/.21));
  /* alternate stairwell side per storey so 3-storey flights never stack onto each other */
  const leftSide=i%2===0;
  const sx=leftSide?(s1.cx-iw*.5+sw*.5+.32):(s1.cx+iw*.5-sw*.5-.32);
  const sz0=s1.cz-id*.5+.48,sz1=sz0+run;
  const wx0=sx-sw*.5-.08,wx1=sx+sw*.5+.08,wz0=sz0-.08,wz1=sz1+.08;
  const xL=s1.cx-iw*.5,xR=s1.cx+iw*.5,zB=s1.cz-id*.5,zF=s1.cz+id*.5;
  const slab=(ax,az,bx,bz)=>{
   const w=bx-ax,d=bz-az;
   if(w>.08&&d>.08)vB('vWood',(ax+bx)*.5,s1.y-.18,(az+bz)*.5,w,.20,d,0,col.wood);
  };
  /* 4-rectangle split leaving clean stairwell cutout [wx0..wx1, wz0..wz1] */
  slab(wx1,zB,xR,zF);
  slab(xL,zB,wx0,zF);
  slab(wx0,wz1,wx1,zF);
  slab(wx0,zB,wx1,wz0);
  const tread=run/n,rh=rise/n;
  for(let k=0;k<n;k++){
   const stY=s0.y+(k+1)*rh,stZ=sz1-(k+.5)*tread;
   vB('vWood',sx,s0.y,stZ,sw,stY-s0.y,tread+.03,0,col.woodDark);
  }
  /* stairwell safety guardrail on the open interior side */
  const railX=leftSide?(wx1+.04):(wx0-.04);
  vB('vWood',railX,s1.y,(wz0+wz1)*.5,.08,.94,wz1-wz0,0,col.woodDark);
 }
}

function hlrmSlotCtx(H,ST,slot,col,gctx){
 const F=H.frame,p=slot.split('.'),face=p[0],s=+p[1],b=+p[2];
 const wallT=HLRM_WALL_T[H.wealth]==null?.30:HLRM_WALL_T[H.wealth];
 if(face==='L'&&F.wing){
  const Wg=F.wing;
  return{x:Wg.cx,y:F.plinth,z:Wg.cz+Wg.D/2,ry:0,bw:Wg.W,h:Wg.h,s:0,b:0,sill:.90,face:'L',
   frameIt:'vWood',step:true,dw:.92,col,H,gctx,wallT:.20};
 }
 const st=ST[s];
 if(!st)return null;
 if(face==='F'){
  const bw=st.w/F.bays;
  let x=st.cx-st.w/2+bw*(b+.5),dw=null;
  const id=H.slots[slot];
  if(s===0&&HLREP_MOD.PARTS[id]&&HLREP_MOD.PARTS[id].slot==='door'&&H.interior&&H.interior.bodies[0]&&H.interior.bodies[0].doors[0]){
   x=H.interior.bodies[0].doors[0].at[0];
   dw=H.interior.bodies[0].doors[0].w;
  }
  /* strictly clamp opening center inside front wall */
  const pad=Math.max(.55,bw*.28);
  x=Math.max(st.cx-st.w/2+pad,Math.min(st.cx+st.w/2-pad,x));
  const step=s===0&&id!=='door_kryltso'&&id!=='door_perron'&&id!=='door_carriage'&&H.slots['F.awn.'+b]!=='awn_dougong_porch';
  const frameIt=(H.wealth!=='poor'&&s===0)?'vStone':'vWood';
  return{x,y:st.y,z:st.cz+st.d/2,ry:0,bw,h:st.h,s,b,sill:s===0?.96:.84,face:'F',frameIt,step,dw,col,H,gctx,wallT};
 }
 const fc=F.faces.find(q=>q.id===face);
 if(!fc)return null;
 const bw=st.d/fc.bays;
 let lz=-st.d/2+bw*(b+.5);
 const pad=Math.max(.55,bw*.28);
 lz=Math.max(-st.d/2+pad,Math.min(st.d/2-pad,lz));
 const frameIt=(H.wealth!=='poor'&&s===0)?'vStone':'vWood';
 return{x:st.cx+fc.side*(st.w/2),y:st.y,z:st.cz+lz,ry:fc.side*(Math.PI/2),bw,h:st.h,s,b,sill:s===0?.98:.86,
  face,frameIt,step:false,dw:null,col,H,gctx,wallT};
}

function hlrmDraw(H){
 reseed(24101+((H.seed>>>0)%9973));
 const F=H.frame,S=H.style,col=hlrmColors(H);
 const wallT=HLRM_WALL_T[H.wealth]==null?.30:HLRM_WALL_T[H.wealth];
 const C0=VERN.cur,ownHollow=!!(C0&&!C0.hollow&&H.interior);
 if(ownHollow)C0.hollow=[];

 const hTot=F.plinth+F.hs.reduce((a,b)=>a+b,0)+4.6;
 const rSpan=F.court?Math.max(F.court.W,F.court.D)*.54:Math.max(F.W+(F.wing?F.wing.W:0),F.D)*.62+1.2;
 vnReg('Highland Republican modular house ('+H.wealth+', '+F.kind+')',F.cx,F.cz,rSpan,hTot,{
  wealth:H.wealth,lit:!!S.lit,type:H.interior?H.interior.types:['single-family dwelling']
 });

 /* 1. Plinth & optional steep-slope hillside underpinning */
 hlrmDrawPlinth(H,col);

 /* 2. Storeys (hollow via vnBody) + cornices + Carpathian/East-Highland framing */
 const gctx={door:null,wins:[],roof:null,yard:null};
 const ST=[];
 let y=F.plinth;
 for(let i=0;i<F.storeys;i++){
  const h=F.hs[i];
  const wIt=hlrmWallItem(H,i),wC=hlrmWallColor(H,i,col);
  vnBody(wIt,F.cx,y,F.cz,F.W,h,F.D,0,wC,{t:wallT});
  ST.push({cx:F.cx,cz:F.cz,y,h,w:F.W,d:F.D});

  if(wIt==='hLogB'){
   hlrmLogCorners(F.cx,y,F.cz,F.W,h,F.D,wC);
  }else if(i===0&&H.wealth!=='poor'){
   hlrmQuoins(F.cx,y,F.cz,F.W,h,F.D,col.ashlar);
  }else if(i>0&&(S.wall==='saxon_fachwerk'||S.wall==='ashlar_fachwerk'||S.wall==='saxon_dougong'||S.wall==='ashlar_dougong'||S.wall==='stucco_terem')){
   const isEH=S.wall==='saxon_dougong'||S.wall==='ashlar_dougong'||S.fusion==='east_highland';
   hlrmTimberTrim(F.cx,y,F.cz,F.W,h,F.D,F.bays,col,isEH);
  }

  if(i+1<F.storeys){
   y=hlrmDrawCornice(H,F.cx,y+h,F.cz,F.W,F.D,col,true,wallT);
  }else{
   const topY=hlrmDrawCornice(H,F.cx,y+h,F.cz,F.W,F.D,col,false,wallT);
   if(F.wing&&typeof KROOF!=='undefined'&&typeof KROOF_DRAW!=='undefined'&&KROOF&&KROOF_DRAW&&KROOF_DRAW.drawKit){
    const Wg=F.wing;
    hlrmDrawCornice(H,Wg.cx,y+h,Wg.cz,Wg.W,Wg.D,col,false,.20);
    const mx0=F.cx-F.W*.5,mx1=F.cx+F.W*.5,mz0=F.cz-F.D*.5,mz1=F.cz+F.D*.5;
    const wx1=Wg.cx+Wg.W*.5,wz0=Wg.cz-Wg.D*.5,wz1=Wg.cz+Wg.D*.5;
    const tPoly=[[mx0,mz0],[mx1,mz0],[mx1,wz0],[wx1,wz0],[wx1,wz1],[mx1,wz1],[mx1,mz1],[mx0,mz1]];
    const sol=KROOF.straightSkeleton(tPoly,null,{eaveY:topY-.04,pitch:.82,overhang:F.overhang,fasciaH:.16});
    const rMat=(typeof MAT!=='undefined'&&MAT&&(MAT.shingle||MAT.roof||MAT.wood))?MAT.shingle||MAT.roof||MAT.wood:null;
    const sMat=(typeof MAT!=='undefined'&&MAT&&MAT.wood)?MAT.wood:rMat;
    if(sol&&rMat){
     KROOF_DRAW.drawKit(THREE,sol,{roof:rMat,soffit:sMat,ridge:sMat},{
      tileM:1.5,ridgeR:.08,roofCol:col.shingle,soffitCol:col.woodDark,ridgeCol:col.trim
     });
     hnStoneChimney(F.cx-F.W*.24,topY+1.15,F.cz-F.D*.14,1.95,.62);
     gctx.roof={x:F.cx,y:topY,z:F.cz,w:F.W,d:F.D,ry:0};
    }else{
     hlrmDrawRoof(H,F.cx,topY,F.cz,F.W,F.D,col,gctx);
    }
   }else{
    hlrmDrawRoof(H,F.cx,topY,F.cz,F.W,F.D,col,gctx);
   }
  }
 }

 /* 3. Optional side wing (plank_lean_to): unified wall height under KROOF hip-and-valley roof */
 if(F.wing){
  const Wg=F.wing,useSkel=typeof KROOF!=='undefined'&&typeof KROOF_DRAW!=='undefined'&&KROOF&&KROOF_DRAW&&KROOF_DRAW.drawKit;
  const wh=useSkel?F.hs[0]:Wg.h;
  vB('hRubB',Wg.cx,0,Wg.cz,Wg.W+.24,F.plinth,Wg.D+.24,0,col.rubble);
  vnBody('vWood',Wg.cx,F.plinth,Wg.cz,Wg.W,wh,Wg.D,0,col.wood.clone().multiplyScalar(.92),{t:.20});
  if(!useSkel){
   vnShedRoof(Wg.cx,F.plinth+Wg.h,Wg.cz,Wg.D+.1,Wg.W,.62,Math.PI/2,'vShingleB',col.shingle,.36,.12);
  }
 }

 /* 4. Facade openings, upper bays, awnings, yard dress & towers/emblems */
 for(const slot of Object.keys(H.slots).sort()){
  if(slot==='F.roof'||slot==='F.cornice')continue;
  const id=H.slots[slot],fn=HLREP_MOD_DRAW[id];
  if(!fn)continue;
  if(slot.indexOf('yard.')===0||slot.indexOf('emblem.')===0){
   fn({H,col,gctx,slot});continue;
  }
  if(slot.indexOf('F.awn.')===0){
   const b=+slot.split('.')[2],dc=hlrmSlotCtx(H,ST,'F.0.'+b,col,gctx);
   if(dc){dc.slot=slot;fn(dc);}
   continue;
  }
  const c=hlrmSlotCtx(H,ST,slot,col,gctx);
  if(c)fn(c);
 }

 /* rear ground window so rear rooms receive daylight */
 vnWin(F.cx,F.plinth+1.05,F.cz-F.D/2,Math.PI,Math.min(1.05,F.W*.22),H.wealth==='poor'?.82:1.22,
  S.lit&&vLit()?'lit':'glass',H.wealth==='poor'?'vWood':'vStone',H.wealth==='poor'?col.trim:col.ashlar,false);

 /* 5. Cross-kit donor accents when available */
 if(typeof izGraftDraw==='function')izGraftDraw(H,gctx);

 /* 6. Hollow wall flush + planned rooms OR built-in walkable interior stairs & stairwell cutouts */
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior){
  if(C.bands)vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  if(typeof KratorInteriors!=='undefined'&&KratorInteriors&&KratorInteriors.sets){
   vnIxStructure(C,H.interior);
  }else{
   hlrmDrawFallbackStairs(H,ST,col);
  }
  C.hollow.length=0;
 }else{
  hlrmDrawFallbackStairs(H,ST,col);
 }
 if(ownHollow&&C0)C0.hollow=null;
}

function hlrmBuild(wealth,G,o){
 HLREP_MOD_FIT();
 o=o||{};
 const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 const seed=o.seed!=null?(o.seed>>>0):KMODHOUSE.seedFor(24101,wi,v);
 const id=o.id!=null?String(o.id):'hl_rep_mod_'+wealth+'#'+v;
 const H=o.house||HLREP_MOD.house({wealth,seed,id,world:o.world,detailMix:o.detailMix,slope:o.slope});
 G.userData.xmod=H;
 hlrmDraw(H);
}

function buildHlRepModPoor(G,o){reseed(24111+((o&&o.v)|0));hlrmBuild('poor',G,o);}
function buildHlRepModMiddle(G,o){reseed(24121+((o&&o.v)|0));hlrmBuild('middle',G,o);}
function buildHlRepModRich(G,o){reseed(24131+((o&&o.v)|0));hlrmBuild('rich',G,o);}

HL.def({key:'hl_rep_mod_poor',branch:'republican',name:'Modular house (poor)',family:'Modular dwellings — poor',
 tags:{wealth:'poor',lit:false,type:['single-family dwelling']},w:14,d:14,h:9,nv:6,build:buildHlRepModPoor});
HL.def({key:'hl_rep_mod_middle',branch:'republican',name:'Modular house (middle)',family:'Modular dwellings — middle',
 tags:{wealth:'middle',lit:false,type:['single-family dwelling']},w:18,d:18,h:13,nv:6,build:buildHlRepModMiddle});
HL.def({key:'hl_rep_mod_rich',branch:'republican',name:'Modular house (rich)',family:'Modular dwellings — rich',
 tags:{wealth:'rich',lit:true,type:['single-family dwelling']},w:24,d:22,h:18,nv:6,build:buildHlRepModRich});
