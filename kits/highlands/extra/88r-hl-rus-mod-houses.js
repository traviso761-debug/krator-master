/* ================================================================= HIGHLANDS RUSTIC: modular houses, drawer & defs (88r)
   [draw]. hlrusDraw(H) turns an HLRUS_MOD record (88p) and its parts (88q) into a 3D Highlands Rustic dwelling
   combining Alpine/Norse/Carpathian village and Scottish Baronial/Caucasus burgh vernacular with hollow walls
   (vnBody + vnHollowFlush), walkable multi-storey interior stairs (vnIxStructure + built-in fallback stairwell
   cutout & solid timber flights), steep-slope hillside underpinning (o.slope -> frame.slopeDrop), and zero
   electric light (lit:false).
   Registers HL.def keys hl_rus_mod_poor, hl_rus_mod_middle, hl_rus_mod_rich (branch:'rustic', nv:6, seeds 27401..27499). */

const HLRUS_WALL_T={poor:.22,middle:.30,rich:.36};

const HLRUS_FIT=(function(){
 let wired=false;
 return function(){
  if(wired||typeof HLRUS_MOD==='undefined'||typeof KratorInteriors==='undefined')return;
  wired=true;
  const S=KratorInteriors.sets;
  HLRUS_MOD.setFit(function(it){
   const inst=S.instantiate(it,0,0,0,{baseY:0,register:false,seed:0,prefix:'fit.'});
   return inst.buildings.every(function(B){
    const rep=B.report||{};
    return!(rep.warnings&&rep.warnings.length)&&!(rep.unreached&&rep.unreached.length)&&!(rep.dropped&&rep.dropped.length);
   });
  });
 };
})();

function hlrusColors(H){
 const S=H.style,w=H.wealth;
 const aged=hC(vPick(HPAL.aged));
 const pine=hC(vPick(HPAL.pine));
 const tar=hC(vPick(HPAL.tar)).multiplyScalar(rr(1.04,1.22));
 const falu=hC(vPick(HPAL.falu));
 const white=hC(HPAL.white);
 const rubble=hC(vPick(HPAL.rubble));
 const rubbleDark=rubble.clone().multiplyScalar(.82);
 const harl=S.palette==='tbilisi_ochre'
  ?hC(vPick([0xe6cfa2,0xe3d2b4,0xd8c0a0,0xb65a46]))
  :hC(vPick(HPAL_AB.harl));
 const quoin=hC(vPick(HPAL_AB.quoin));
 const koshki=hC(vPick(HPAL_AB.koshki));
 const slate=hC(vPick(HPAL_AB.slate));
 const shingle=hC(vPick(HPAL.shingle));
 const shingleDark=shingle.clone().multiplyScalar(.68);
 const turf=hC(vPick(HPAL.turf));
 const aivani=hC(vPick(HPAL_AB.aivani));
 const bronze=hC(vPick(HPAL_AB.bronze));
 const verdigris=hC(vPick(HPAL_AB.verdigris));

 const log=w==='poor'
  ?(S.palette==='norse_aged'?aged:pine.clone().multiplyScalar(.92))
  :(S.palette==='alpine_tar'||S.palette==='norse_chieftain'?tar:pine);
 const darkWood=log.clone().multiplyScalar(.72);
 const trim=S.palette==='falu_white'?white
  :S.palette==='baronial_harl'?quoin
  :hC(vPick([HPAL.red,HPAL.teal,HPAL.ochre,HPAL.blue]));

 return{
  aged,pine,tar,falu,white,rubble,rubbleDark,harl,quoin,koshki,slate,
  shingle,shingleDark,turf,aivani,bronze,verdigris,log,darkWood,trim
 };
}

function hlrusWallSpec(wallType,col){
 if(wallType==='tar_log')return{item:'hLogB',c:col.tar};
 if(wallType==='log')return{item:'hLogB',c:col.log};
 if(wallType==='falu_board')return{item:'hRUBoardV',c:col.falu};
 if(wallType==='rubble_stone')return{item:'hRubB',c:col.rubble};
 return{item:'vPlaster',c:col.harl};
}

/* built-in walkable interior floors with open stairwell cutouts + solid timber stairs when KratorInteriors is absent */
function hlrusDrawFallbackStairs(H,ST,col){
 if(!ST||ST.length<2)return;
 const t=HLRUS_WALL_T[H.wealth]==null?.30:HLRUS_WALL_T[H.wealth];
 const sw=1.15;
 for(let i=0;i<ST.length-1;i++){
  const s0=ST[i],s1=ST[i+1];
  const iw=Math.max(2.4,s1.w-2*t),id=Math.max(2.4,s1.d-2*t);
  const run=Math.min(3.2,Math.max(2.0,id-1.5));
  const rise=s1.y-s0.y,n=Math.max(8,Math.round(rise/.22));
  const onLeft=i%2===0;
  const sx=onLeft?(s1.cx-iw*.5+sw*.5+.28):(s1.cx+iw*.5-sw*.5-.28);
  const sz0=s1.cz-id*.5+.42,sz1=sz0+run;
  const wx0=sx-sw*.5-.08,wx1=sx+sw*.5+.08,wz0=sz0-.08,wz1=sz1+.08;
  const xL=s1.cx-iw*.5,xR=s1.cx+iw*.5,zB=s1.cz-id*.5,zF=s1.cz+id*.5;
  const slab=(ax,az,bx,bz)=>{
   const w=bx-ax,d=bz-az;
   if(w>.08&&d>.08)vB('vWood',(ax+bx)*.5,s1.y-.16,(az+bz)*.5,w,.18,d,0,col.log);
  };
  /* upper floor slab split cleanly around the open stairwell [wx0..wx1, wz0..wz1] */
  slab(wx1,zB,xR,zF);
  slab(xL,zB,wx0,zF);
  slab(wx0,wz1,wx1,zF);
  slab(wx0,zB,wx1,wz0);
  /* solid walkable timber steps rising from s0.y to s1.y toward -z */
  const tread=run/n,rh=rise/n;
  for(let k=0;k<n;k++){
   const stY=s0.y+(k+1)*rh,stZ=sz1-(k+.5)*tread;
   vB('vWood',sx,s0.y,stZ,sw,stY-s0.y,tread+.03,0,col.darkWood);
  }
  /* inner stairwell guardrail along open edge of the flight */
  const rx=onLeft?(wx1+.04):(wx0-.04);
  vB('hRUBoardV',rx,s1.y,(wz0+wz1)*.5,.08,.92,wz1-wz0,0,col.tar);
 }
}

function hlrusSlotCtx(H,ST,slot,col,gctx){
 const F=H.frame,p=slot.split('.'),face=p[0],s=+p[1],b=+p[2];
 const st=ST[s];
 if(!st)return null;
 const wallT=HLRUS_WALL_T[H.wealth]==null?.30:HLRUS_WALL_T[H.wealth];
 const sill=s===0?.92:.82;
 if(face==='F'){
  const bw=st.w/F.bays;
  let u=-st.w*.5+bw*(b+.5),dw=null;
  const id=H.slots[slot];
  if(s===0&&HLRUS_MOD.PARTS[id]&&HLRUS_MOD.PARTS[id].slot==='door'&&H.interior&&H.interior.bodies[0]){
   const ds=H.interior.bodies[0].doors;
   if(ds&&ds[0]){
    u=ds[0].at[0]-st.cx;
    dw=ds[0].w;
   }
  }
  const porch=H.slots['F.porch'];
  const step=s===0&&porch!=='porch_two_post'&&porch!=='porch_stoop'&&porch!=='porch_cross_gable'&&porch!=='porch_baronial';
  return{
   x:st.cx+u,y:st.y,z:st.cz+st.d*.5,ry:0,bw,h:st.h,s,b,sill,face:'F',
   step,dw,col,H,gctx,wallT,wallW:st.w,wallU:u
  };
 }
 const fc=F.faces.find(q=>q.id===face);
 if(!fc)return null;
 const bw=st.d/fc.bays,v=-st.d*.5+bw*(b+.5);
 return{
  x:st.cx+fc.side*(st.w*.5),y:st.y,z:st.cz+v,ry:fc.side*(Math.PI/2),
  bw,h:st.h,s,b,sill:s===0?.95:.85,face,step:false,col,H,gctx,
  wallT,wallW:st.d,wallU:v
 };
}

function hlrusDraw(H){
 reseed(27401+((H.seed>>>0)%97));
 const F=H.frame,S=H.style,col=hlrusColors(H);
 const wallT=HLRUS_WALL_T[H.wealth]==null?.30:HLRUS_WALL_T[H.wealth];
 const C0=VERN.cur,ownHollow=!!(C0&&!C0.hollow&&H.interior);
 if(ownHollow)C0.hollow=[];

 const hTot=F.plinth+F.hs.reduce((a,b)=>a+b,0)+4.6;
 const rSpan=Math.max(F.W+(F.tower?F.tower.w:0),F.D)*.62+1.2;
 vnReg('Highlands Rustic modular house ('+H.wealth+', '+F.kind+')',F.cx,F.cz,rSpan,hTot,{
  wealth:H.wealth,lit:false,type:['single-family dwelling']
 });

 /* 1. Foundation & steep-slope hillside underpinning */
 hlrusDrawFoundation(H,col);

 /* 2. Storeys via vnBody (hollow by construction) + corner/surface dress */
 const ST=[];
 let y=F.plinth;
 for(let i=0;i<F.storeys;i++){
  const h=F.hs[i];
  const wallType=i===0?S.wallGround:S.wallUpper;
  const ws=hlrusWallSpec(wallType,col);
  vnBody(ws.item,F.cx,y,F.cz,F.W,h,F.D,0,ws.c,{t:wallT});
  const st={cx:F.cx,cz:F.cz,y,h,w:F.W,d:F.D,wallType};
  ST.push(st);
  hlrusDrawCornerDress(H,st,wallType,col);
  y+=h;
 }

 /* 3. Roof & stone chimneys */
 const gctx={door:null,wins:[],roof:null,yard:null,roofTop:y};
 const topSt=ST[ST.length-1];
 hlrusDrawRoof(H,topSt,col,gctx);

 /* 4. Facade openings, porch, upper balcony, emblems/turrets & yard */
 const y1=ST.length>=2?ST[1].y:null;
 const y2=ST.length>=3?ST[2].y:null;
 const doorCtx=hlrusSlotCtx(H,ST,'F.0.'+S.doorBay,col,gctx);
 const doorX=doorCtx?doorCtx.x:F.cx;

 for(const slot of Object.keys(H.slots).sort()){
  if(slot==='F.roof')continue;
  const id=H.slots[slot],fn=HLRUS_DRAW[id];
  if(!fn)continue;
  if(slot==='F.porch'){
   if(doorCtx)fn(doorCtx);
   continue;
  }
  if(slot==='F.balcony'){
   if(y1!=null)fn({H,col,gctx,slot,y1,y2,doorX});
   continue;
  }
  if(slot.indexOf('emblem.')===0||slot.indexOf('yard.')===0){
   fn({H,col,gctx,slot,y1,y2,topSt});
   continue;
  }
  const c=hlrusSlotCtx(H,ST,slot,col,gctx);
  if(c)fn(c);
 }

 /* Rear ground daylight window so back rooms stay bright */
 const rearW=Math.min(1.0,F.W*.25);
 const rearH=H.wealth==='poor'?.72:1.08;
 vnWin(F.cx,F.plinth+.95,F.cz-F.D*.5,Math.PI,rearW,rearH,
  H.wealth==='poor'?'shut':'glass',
  S.wallGround==='harled_stone'?'vStone':'hRUBoardV',
  S.wallGround==='harled_stone'?col.quoin:col.trim,false);

 /* 5. Flush hollow walls + planned rooms or built-in walkable interior stairs */
 const C=VERN.cur;
 if(C&&C.hollow&&C.hollow.length&&H.interior){
  if(C.bands)vnBandsDraw(C);
  if(C._stoops&&typeof vnStoopsDraw==='function')vnStoopsDraw(C);
  vnHollowFlush(C);
  if(typeof KratorInteriors!=='undefined'&&KratorInteriors&&KratorInteriors.sets){
   vnIxStructure(C,H.interior);
  }else{
   hlrusDrawFallbackStairs(H,ST,col);
  }
  C.hollow.length=0;
 }else{
  hlrusDrawFallbackStairs(H,ST,col);
 }
 if(ownHollow&&C0)C0.hollow=null;
}

function hlrusBuild(wealth,G,o){
 HLRUS_FIT();
 o=o||{};
 const wi=['poor','middle','rich'].indexOf(wealth),v=o.v|0;
 const seed=o.seed!=null?(o.seed>>>0):KMODHOUSE.seedFor(27401,wi,v);
 const id=o.id!=null?String(o.id):'hl_rus_mod_'+wealth+'#'+v;
 const H=o.house||HLRUS_MOD.house({wealth,seed,id,world:o.world,slope:o.slope,detailMix:o.detailMix});
 G.userData.xmod=H;
 hlrusDraw(H);
}

function buildHlRusModPoor(G,o){reseed(27411+(o.v|0));hlrusBuild('poor',G,o);}
function buildHlRusModMiddle(G,o){reseed(27431+(o.v|0));hlrusBuild('middle',G,o);}
function buildHlRusModRich(G,o){reseed(27451+(o.v|0));hlrusBuild('rich',G,o);}

HL.def({
 key:'hl_rus_mod_poor',
 name:'Highlands Rustic modular house (poor)',
 branch:'rustic',
 family:'Modular dwellings — poor',
 tags:{wealth:'poor',lit:false,type:['single-family dwelling']},
 w:11,d:11,h:7,nv:6,
 build:buildHlRusModPoor
});
HL.def({
 key:'hl_rus_mod_middle',
 name:'Highlands Rustic modular house (middle)',
 branch:'rustic',
 family:'Modular dwellings — middle',
 tags:{wealth:'middle',lit:false,type:['single-family dwelling']},
 w:15,d:16,h:11,nv:6,
 build:buildHlRusModMiddle
});
HL.def({
 key:'hl_rus_mod_rich',
 name:'Highlands Rustic modular house (rich)',
 branch:'rustic',
 family:'Modular dwellings — rich',
 tags:{wealth:'rich',lit:false,type:['single-family dwelling']},
 w:22,d:22,h:16,nv:6,
 build:buildHlRusModRich
});
