// prefix: ysu
// ================================================================= CYBERPUNK YUSAR ("SCRAP ETERNIAN"): 3D ARCHITECTURAL KIT
// [draw]. Reusable non-hexagonal builders for Carcosa, Henge & Stil-Wok:
//   - Matte Dark-Shibuya shells: anodized alloy, Metropolis ferroconcrete ribs, shipping/stasis containers, soot-blackened Gothic piers;
//   - Mutated Eternian salvage: sawed-off asymmetrical celadon eave hoods (with solid underside soffits & end fascias),
//     soot-blackened pointed lancet arches backlit by alkali-green hydro-vats, and sensor-drilled / Faraday-veiled lintel masks;
//   - High-Voltage & Acid-Rain gear: woven faradayCopper exocages, ribbed steatite porcelain insulator stacks, corona spires,
//     pressurized decon airlock vestibules, catenary HV trunk cables, and forbidden uppercase Latin lumen stencils.

if(typeof BEVEL_KEYS!=='undefined'){
 BEVEL_KEYS.bunker=.035;
 BEVEL_KEYS.concrete=.035;
 BEVEL_KEYS.cutStone=.035;
 BEVEL_KEYS.sootBrick=.03;
}
if(typeof svHwMat==='function'&&typeof MAT!=='undefined'&&MAT.copper&&MAT.copper.map){
 const hw=svHwMat();
 hw.map=MAT.copper.map;
 hw.normalMap=MAT.copper.normalMap||null;
 hw.roughnessMap=MAT.copper.roughnessMap||null;
 hw.roughness=.32;
 hw.metalness=.82;
}

function ysuWalkTarget(name,x,y,z,o){
 if(PLACE_DRY||typeof CURREC==='undefined'||!CURREC)return;
 const opt=o||{};
 const p=new THREE.Vector3(x,y,z).applyMatrix4(CM);
 const list=CURREC.walkTargets||(CURREC.walkTargets=[]);
 list.push({name,x:+p.x.toFixed(3),y:+p.y.toFixed(3),z:+p.z.toFixed(3),outside:!!opt.outside});
}

function ysuWallCol(mk,enclave){
 if(mk==='vulcan')return P('vulcanBlack');
 if(mk==='alloy')return P(enclave==='henge'?'charcoalWeave':'petrolSlate');
 if(mk==='gunmetal')return P('anodizedGunmetal');
 if(mk==='titanium')return P('arcologyTitanium');
 if(mk==='cont')return P(rng()<.45?'petrolSlate':'anodizedGunmetal');
 if(mk==='corr')return P('charcoalWeave');
 if(mk==='steel')return P('anodizedGunmetal');
 if(mk==='lead')return P('leadApron');
 if(mk==='concrete')return P('metroConcrete');
 if(mk==='bunker')return P('bunkerConcrete');
 if(mk==='slag')return P('slagPlinth');
 if(mk==='sootBrick')return P('sootBrick');
 if(mk==='block'||mk==='blockB')return P('sootRelief');
 if(mk==='cutStone')return P('sootStone');
 if(mk==='copper')return P('faradayCopper');
 return P('charcoalWeave');
}

function ysuLumenHex(kind){
 if(kind==='alkali')return 0x58e88c;
 if(kind==='teal')return 0x1ad4c6;
 if(kind==='violet')return 0x9c62e8;
 return 0xf59e24;
}

function ysuLumenPal(kind){
 if(kind==='alkali')return P('alkaliGreen');
 if(kind==='teal')return P('leyTeal');
 if(kind==='violet')return P('veilViolet');
 return P('hvAmber');
}

/* Calibrated wet Dark-Shibuya ferroconcrete lot apron & copper-grounded drainage curb (matches declared w x d within 2%) */
function ysuLotCurb(lotW,lotD,plinthH,seed,o){
 const opt=o||{};
 const hw=lotW*.5-.12,hd=lotD*.5-.12;
 const curbH=Math.min(.24,Math.max(.14,plinthH*.42));
 /* Continuous walkable ground slab so KWALK has y ~ 0 everywhere under cantilevers and skybridges */
 box('pave',0,-.05,0,lotW-.08,.06,lotD-.08,P('shibuyaSlab'));
 svNoWalk(()=>{
  box('bunker',0,.03,-hd,lotW-.12,curbH,.22,P('enclaveCurb'));
  box('bunker',-hw,.03,0,.22,curbH,lotD-.40,P('enclaveCurb'));
  box('bunker',hw,.03,0,.22,curbH,lotD-.40,P('enclaveCurb'));
  const gap=opt.frontGap==null?4.0:opt.frontGap;
  const segW=(lotW-.12-gap)*.5;
  if(segW>.45){
   box('bunker',-(gap*.5+segW*.5),.03,hd,segW,curbH,.22,P('enclaveCurb'));
   box('bunker',gap*.5+segW*.5,.03,hd,segW,curbH,.22,P('enclaveCurb'));
  }
  /* Four corner steel-and-copper Faraday grounding posts */
  for(const sx of[-1,1])for(const sz of[-1,1]){
   cyl('steel',sx*hw,.03,sz*hd,.11,curbH+.22,P('anodizedGunmetal'),8);
   cyl('copper',sx*hw,curbH+.10,sz*hd,.13,.08,P('faradayCopper'),10);
  }
 });
}

/* Vitrified blast-slag / ferroconcrete / soot-ashlar plinth with acid-rain splash skirt & walkable floor slab */
function ysuPlinth(w,d,h,o){
 const opt=o||{};
 if(h<=.02)return;
 const mk=opt.mk||'slag',col=opt.col||ysuWallCol(mk,opt.enclave);
 const topMk=opt.topMk||'pave',topCol=opt.topCol||P(topMk==='planks'?'catwalkPlank':'bunkerConcrete');
 const bat=opt.batter==null?Math.min(.22,h*.30):opt.batter;
 const slabH=Math.min(.14,h*.35);
 svNoWalk(()=>{
  const hw=w*.5,hd=d*.5,bw=hw+bat,bd=hd+bat,sh=Math.max(.04,h-slabH);
  psurf(mk,(u,v)=>[lerp(-bw,bw,u)*lerp(1,hw/bw,v),v*sh,lerp(bd,hd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(bw,-bw,u)*lerp(1,hw/bw,v),v*sh,lerp(-bd,-hd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(bw,hw,v),v*sh,lerp(bd,-bd,u)*lerp(1,hd/bd,v)],2,1,col);
  psurf(mk,(u,v)=>[lerp(-bw,-hw,v),v*sh,lerp(-bd,bd,u)*lerp(1,hd/bd,v)],2,1,col);
  /* Vulcanized rubber acid-rain drip skirt + copper grounding busbar */
  box('vulcan',0,.02,0,w+bat*1.5,.09,d+bat*1.5,P('vulcanBlack'));
  box('copper',0,Math.max(.08,sh*.65),0,w+bat*.6+.04,.045,d+bat*.6+.04,P('faradayCopper'));
 });
 box(topMk,0,h-slabH,0,w,slabH,d,topCol);
}

/* Navigable industrial steel-tread stair flight (riser <= 0.185 m, going >= 0.27 m) */
function ysuNavStair(x0,y0,z0,x1,y1,z1,w,o){
 const opt=o||{};
 const rise=y1-y0,absRise=Math.abs(rise);
 if(absRise<.06)return;
 const n=Math.max(2,Math.ceil(absRise/.182));
 const dx=(x1-x0)/n,dz=(z1-z0)/n,dy=rise/n;
 const len=Math.hypot(x1-x0,z1-z0),yaw=Math.atan2(x1-x0,z1-z0);
 const stepD=Math.max(.27,len/n*1.05);
 for(let i=0;i<n;i++){
  const sx=x0+dx*(i+.5),sz=z0+dz*(i+.5),sy=y0+dy*(i+1);
  W(sx,0,sz,yaw,()=>{
   box('steel',0,sy-.08,0,w,.08,stepD,P('anodizedGunmetal'));
  });
 }
 svNoWalk(()=>{
  W(0,0,0,0,()=>{
   const nx=-Math.cos(yaw),nz=Math.sin(yaw);
   for(const s of[-1,1]){
    const ox=nx*s*(w*.5-.045),oz=nz*s*(w*.5-.045);
    beam('steel',[x0+ox,y0+.04,z0+oz],[x1+ox,y1-.04,z1+oz],.075,P('petrolSlate'));
    if(opt.rail!==false){
     beam('gunmetal',[x0+ox,y0,z0+oz],[x0+ox,y0+.92,z0+oz],.045,P('anodizedGunmetal'));
     beam('gunmetal',[x1+ox,y1,z1+oz],[x1+ox,y1+.92,z1+oz],.045,P('anodizedGunmetal'));
     beam('copper',[x0+ox,y0+.90,z0+oz],[x1+ox,y1+.90,z1+oz],.032,P('faradayCopper'));
    }
   }
  });
 });
}

/* External forged-iron ladder with hoop safety cage (for rooftop HV racks & upper container hatches) */
function ysuIronLadder(x,y0,y1,z,ry,w,o){
 const opt=o||{};
 const h=y1-y0;
 if(h<=.3)return;
 const lw=w||.52;
 svNoWalk(()=>{
  W(x,y0,z,ry||0,()=>{
   for(const sx of[-1,1]){
    box('iron',sx*lw*.5,0,.08,.045,h+.35,.055,P('vulcanBlack'));
   }
   const nr=Math.max(3,Math.floor(h/.30));
   for(let i=1;i<=nr;i++){
    const ry2=(i/(nr+1))*h;
    beam('iron',[-lw*.5,ry2,.08],[lw*.5,ry2,.08],.022,P('anodizedGunmetal'));
   }
   if(opt.cage!==false&&h>=2.0){
    const nh=Math.max(2,Math.floor((h-1.1)/.75));
    for(let k=0;k<=nh;k++){
     const cy=1.15+k*((h-1.25)/Math.max(1,nh));
     ring('iron',0,cy,.34,lw*.62,.02,P('anodizedGunmetal'),0,0,0,10);
    }
    for(const sx of[-lw*.58,0,lw*.58]){
     box('iron',sx,1.15,.34+(sx===0?.26:0),.026,h-1.20,.026,P('anodizedGunmetal'));
    }
   }
  });
 });
}

/* ================================================================ FORBIDDEN LATIN STENCILS & DARK-SHIBUYA LUMEN TOTEMS */

/* Crisp 3D geometric block-glyph renderer for forbidden pre-Cataclysm Latin / Spek-Stak warnings (0% Path2D/canvas) */
function ysuGlyphSegs(ch){
 switch(ch){
  case 'A':return[[0,0,0,1],[1,0,1,1],[0,1,1,1],[0,.5,1,.5]];
  case 'B':return[[0,0,0,1],[0,1,.85,1],[0,.5,.85,.5],[0,0,.85,0],[.85,.5,1,.75],[.85,0,1,.25],[1,.25,1,.45],[1,.55,1,.75]];
  case 'C':return[[0,0,0,1],[0,1,1,1],[0,0,1,0]];
  case 'D':return[[0,0,0,1],[0,1,.75,1],[0,0,.75,0],[.75,1,1,.75],[.75,0,1,.25],[1,.25,1,.75]];
  case 'E':return[[0,0,0,1],[0,1,1,1],[0,.5,.78,.5],[0,0,1,0]];
  case 'F':return[[0,0,0,1],[0,1,1,1],[0,.5,.78,.5]];
  case 'G':return[[0,0,0,1],[0,1,1,1],[0,0,1,0],[1,0,1,.5],[.5,.5,1,.5]];
  case 'H':return[[0,0,0,1],[1,0,1,1],[0,.5,1,.5]];
  case 'I':return[[.5,0,.5,1],[.15,1,.85,1],[.15,0,.85,0]];
  case 'K':return[[0,0,0,1],[0,.5,1,1],[0,.5,1,0]];
  case 'L':return[[0,0,0,1],[0,0,1,0]];
  case 'M':return[[0,0,0,1],[1,0,1,1],[0,1,.5,.45],[.5,.45,1,1]];
  case 'N':return[[0,0,0,1],[1,0,1,1],[0,1,1,0]];
  case 'O':case '0':return[[0,0,0,1],[1,0,1,1],[0,1,1,1],[0,0,1,0]];
  case 'P':return[[0,0,0,1],[0,1,1,1],[1,.5,1,1],[0,.5,1,.5]];
  case 'R':return[[0,0,0,1],[0,1,1,1],[1,.5,1,1],[0,.5,1,.5],[.35,.5,1,0]];
  case 'S':return[[0,1,1,1],[0,.5,0,1],[0,.5,1,.5],[1,0,1,.5],[0,0,1,0]];
  case 'T':return[[.5,0,.5,1],[0,1,1,1]];
  case 'U':return[[0,0,0,1],[1,0,1,1],[0,0,1,0]];
  case 'V':return[[0,1,.5,0],[.5,0,1,1]];
  case 'W':return[[0,1,.25,0],[.25,0,.5,.55],[.5,.55,.75,0],[.75,0,1,1]];
  case 'Y':return[[0,1,.5,.5],[1,1,.5,.5],[.5,0,.5,.5]];
  case '2':return[[0,1,1,1],[1,.5,1,1],[0,.5,1,.5],[0,0,0,.5],[0,0,1,0]];
  case '4':return[[0,.5,0,1],[0,.5,1,.5],[.78,0,.78,1]];
  case '5':return[[0,1,1,1],[0,.5,0,1],[0,.5,1,.5],[1,0,1,.5],[0,0,1,0]];
  case '-':return[[.15,.5,.85,.5]];
  default:return[];
 }
}

/* Anodized gunmetal fascia board stencilled in glowing uppercase Latin ('ISNESLAY STILSTA', 'SPEK STAK', 'HV-BUS 44KV', 'DECON LOCK') */
function ysuLatinFascia(x,y,z,ry,w,h,phrase,lumenKind){
 const text=phrase||'SPEK STAK';
 const lCol=ysuLumenPal(lumenKind||'amber');
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   box('vulcan',0,0,0,w,h,.07,P('vulcanBlack'));
   box('gunmetal',0,h-.04,.01,w+.06,.045,.09,P('anodizedGunmetal'));
   box('gunmetal',0,-.005,.01,w+.06,.045,.09,P('anodizedGunmetal'));
   /* Hazard end chevrons */
   for(const sx of[-1,1]){
    box('copper',sx*(w*.5-.09),h*.14,.025,.08,h*.72,.04,P('hazardYellow'));
   }
   const innerW=w-.44,n=Math.max(1,text.length),slot=innerW/n;
   const gh=h*.54,gy=h*.23,gw=slot*.66,th=Math.max(.016,Math.min(.028,h*.065));
   for(let i=0;i<n;i++){
    const ch=text[i];
    if(ch===' ')continue;
    const x0=-innerW*.5+i*slot+(slot-gw)*.5;
    const segs=ysuGlyphSegs(ch);
    for(let s=0;s<segs.length;s++){
     const sg=segs[s];
     beam('glow',[x0+sg[0]*gw,gy+sg[1]*gh,.048],[x0+sg[2]*gw,gy+sg[3]*gh,.048],th*.5,lCol);
    }
   }
  });
 });
}

/* Projecting vertical Dark-Shibuya cyberpunk lumen light-box totem on steel outrigger brackets */
function ysuShibuyaTotem(x,y,z,ry,h,lumenKind){
 const th=h||2.8,bw=.52,bd=.24;
 const c1=ysuLumenPal(lumenKind||'amber');
 const c2=ysuLumenPal(lumenKind==='amber'?'teal':'amber');
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   /* Steel outrigger brackets bolted to wall at z=0, projecting light-box out to z=0.46 */
   for(const sy of[.24,th-.32]){
    box('steel',0,sy,.22,.10,.08,.44,P('anodizedGunmetal'));
   }
   box('vulcan',0,0,.46,bw,th,bd,P('vulcanBlack'));
   box('copper',0,th,.46,bw+.08,.07,bd+.08,P('faradayCopper'));
   box('copper',0,-.05,.46,bw+.08,.06,bd+.08,P('faradayCopper'));
   /* Stacked vertical lumen sign panels & geometric bars on both faces so street angles read vividly */
   const nCells=Math.max(3,Math.round(th/.62));
   const ch=(th-.24)/nCells;
   for(let i=0;i<nCells;i++){
    const cy=.14+i*ch,col=i%2===0?c1:c2;
    for(const sz of[-1,1]){
     box('glow',0,cy+.04,.46+sz*(bd*.5+.012),bw-.14,ch*.52,.018,col);
     box('glow',(i%2?-.08:.08),cy+ch*.66,.46+sz*(bd*.5+.012),bw*.48,ch*.14,.018,P('stencilWhite'));
    }
   }
   haloAt(0,th*.5,.52,ysuLumenHex(lumenKind||'amber'),false);
  });
 });
}

/* ================================================================ MUTATED / SCAVENGED ETERNIAN FRAGMENTS */

/* Sawed-off asymmetrical salvaged celadon eave hood:
   - Flared curved celadon roof slice whose one corner keeps its upturned Eternian horn while the opposite end is
     raw-sawed flat and capped by a rusted steel angle-plate, bolted onto diagonal steel brackets!
   - Emits BOTH top celadon surface AND exact matching underside soffit + curved end closures (pitfalls.md §31: 0 sky gaps!). */
function ysuChoppedCeladonHood(x,y,z,ry,w,d,o){
 const opt=o||{};
 const chir=opt.chir==null?1:opt.chir;
 const drop=opt.drop==null?Math.max(.38,d*.36):opt.drop;
 const celCol=P('chippedCeladon');
 const soffCol=P('anodizedGunmetal');
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   /* Asymmetric u in [0, 1]: u=0 (chir<0) or u=1 (chir>0) flares upward into an upturned Eternian eave-horn;
      the opposite end is abruptly sawed flat! */
   const hornAt=(u,v)=>{
    const endT=chir>0?u:(1-u);
    return Math.pow(Math.max(0,(endT-.58)/.42),2.0)*(.28*v);
   };
   const spanX=(u,v)=>{
    const endT=chir>0?u:(1-u);
    const flare=Math.pow(Math.max(0,(endT-.62)/.38),1.6)*(.18*v);
    const base=(u-.5)*w;
    return base+(chir>0?flare:-flare);
   };
   const surfY=(u,v)=>lerp(0,-drop,Math.pow(v,.76))+hornAt(u,v);
   const surfZ=v=>v*d;

   /* Top glazed celadon tile sheet (+Y outward: du=+X, dv=(-Y,+Z) -> du x dv = (-Y,-Z), so {flip:true} gives (+Y,+Z) outward!) */
   psurf('celadon',(u,v)=>[spanX(u,v),surfY(u,v),surfZ(v)],10,5,celCol,{flip:true});
   /* Solid bolted steel/timber underside soffit (-0.05 m, opposite facing so eye-level upward views never cull!) */
   psurf('gunmetal',(u,v)=>[spanX(u,v)*.99,surfY(u,v)-.05,surfZ(v)],8,4,soffCol);

   /* Rolled celadon tile ribs + front eave drip-lip + saw-cut raw steel end-cap */
   for(let r=0;r<=5;r++){
    const u=r/5;
    for(let k=0;k<4;k++){
     const v0=k/4,v1=(k+1)/4;
     beam('celadon',[spanX(u,v0),surfY(u,v0)+.022,surfZ(v0)],[spanX(u,v1),surfY(u,v1)+.022,surfZ(v1)],.032,celCol);
    }
   }
   for(let i=0;i<8;i++){
    const u0=i/8,u1=(i+1)/8;
    beam('celadon',[spanX(u0,1),surfY(u0,1)-.025,d],[spanX(u1,1),surfY(u1,1)-.025,d],.045,celCol);
   }
   /* Raw sawed-off end cap in rusted salvage steel vs flared Eternian horn finial on the intact corner */
   const uSaw=chir>0?0:1,uHorn=chir>0?1:0;
   for(let k=0;k<4;k++){
    const v0=k/4,v1=(k+1)/4;
    beam('rust',[spanX(uSaw,v0),surfY(uSaw,v0)-.02,surfZ(v0)],[spanX(uSaw,v1),surfY(uSaw,v1)-.02,surfZ(v1)],.065,P('rustSalvage'));
    beam('celadon',[spanX(uHorn,v0),surfY(uHorn,v0),surfZ(v0)],[spanX(uHorn,v1),surfY(uHorn,v1),surfZ(v1)],.055,celCol);
   }
   cone('celadon',spanX(uHorn,1),surfY(uHorn,1)+.03,d,.065,.18,celCol,7);

   /* Wall ledger bar + diagonal bolted steel angle-brackets & copper drip-chain */
   box('steel',0,-.08,.04,w+.08,.12,.09,P('anodizedGunmetal'));
   for(const sx of[-w*.38,w*.38]){
    beam('steel',[sx,-.56,.04],[sx,surfY(sx<0?0.12:0.88,.82)-.05,d*.82],.048,P('rustSalvage'));
    box('iron',sx,-.58,.03,.12,.16,.06,P('vulcanBlack'));
   }
  });
 });
}

/* Sensor-rigged or Faraday-veiled salvaged Eternian cubist lintel mask (0% cyl+sph mannequin; faceted architectural relief!) */
function ysuSensorMask(x,y,z,ry,sz,mode){
 const s=sz||.58;
 const faraday=mode==='faraday';
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   /* Salvaged stepped Deco corbel backing block */
   box('cutStone',0,-s*.52,.03,s*.96,s*1.06,.09,P('sootStone'));
   /* Faceted cubist Eternian ancestor mask planes (forehead, cheek planes, straight nose bridge, closed mouth bar) */
   box('gunmetal',0,s*.16,.09,s*.76,s*.28,.11,P('anodizedGunmetal'));
   box('gunmetal',-s*.22,-s*.16,.08,s*.28,s*.38,.10,P('anodizedGunmetal'));
   box('gunmetal',s*.22,-s*.16,.08,s*.28,s*.38,.10,P('anodizedGunmetal'));
   box('gunmetal',0,-s*.40,.08,s*.48,s*.18,.10,P('sootStone'));
   box('copper',0,-s*.12,.14,s*.13,s*.42,.09,P('faradayCopper'));
   if(faraday){
    /* Woven copper Faraday mesh veil strapped across the eyes + single side telemetry lens */
    box('copper',0,s*.02,.16,s*.84,s*.24,.04,P('faradayCopper'));
    for(let i=-2;i<=2;i++)box('verdigris',i*s*.15,s*.02,.185,.018,s*.24,.02,P('oxidizedVerdigris'));
    beam('steel',[s*.30,s*.08,.11],[s*.30,s*.08,.11+.13*s],.075*s,P('vulcanBlack'),true,10);
    sph('glow',s*.30,s*.08,.12+.13*s,.055*s,P('leyTeal'),1,8);
   }else{
    /* Drilled-out Heir eyes replaced by asymmetric multi-lens amber/teal optical camera barrels! */
    beam('steel',[-s*.20,s*.05,.10],[-s*.20,s*.05,.10+.16*s],.105*s,P('vulcanBlack'),true,12);
    ring('copper',-s*.20,s*.05,.10+.16*s,.10*s,.022*s,P('faradayCopper'),0,PI*.5,0,12);
    sph('glow',-s*.20,s*.05,.11+.16*s,.072*s,P('hvAmber'),1,8);
    beam('steel',[s*.20,s*.05,.10],[s*.20,s*.05,.10+.12*s],.082*s,P('vulcanBlack'),true,12);
    sph('glow',s*.20,s*.05,.11+.12*s,.055*s,P('leyTeal'),1,8);
   }
   /* Trailing copper telemetry conduit leads */
   beam('cable',[-s*.34,-s*.08,.10],[-s*.56,-s*.34,.04],.022,P('cableBlack'));
   beam('copper',[s*.34,-s*.08,.10],[s*.54,-s*.30,.04],.018,P('faradayCopper'));
  });
 });
}

/* Soot-blackened salvaged Eternian pointed Gothic lancet arch surround + backlit lumen/hydroponic glazing */
function ysuLancetSurround(x,y0,z,ry,w,h,lumenKind){
 const archH=Math.min(.46,w*.42);
 svNoWalk(()=>{
  W(x,y0,z,ry||0,()=>{
   box('cutStone',0,-.07,.03,w+.24,.08,.16,P('sootStone'));
   for(const sx of[-1,1]){
    box('cutStone',sx*(w*.5+.07),0,.03,.14,h,.15,P('sootStone'));
    /* Two-chord pointed Gothic lancet arch ribs meeting at the apex */
    beam('cutStone',[sx*(w*.5+.05),h-.04,.05],[0,h+archH,.06],.075,P('sootStone'));
   }
   /* Pointed tympanum spandrel infill + glowing stained-alabaster / alkali-green lancet traceries */
   psurf('alabaster',(u,v)=>{
    const hw=(w*.5)*(1-v);
    return[(u*2-1)*hw,lerp(h-.02,h+archH-.04,v),.02];
   },4,3,ysuLumenPal(lumenKind||'alkali'),{flip:true});
   if(w>=.85){
    box('cutStone',0,0,.04,.065,h+archH*.78,.09,P('sootStone'));
   }
  });
 });
}

/* ================================================================ FARADAY CAGES, STEATITE HV GEAR, VATS & AIRLOCKS */

/* Ribbed steatite high-voltage porcelain insulator stack (lathed petticoat sheds + copper busbar cap) */
function ysuSteatiteInsulator(x,y,z,h,o){
 const opt=o||{};
 const sh=h||.92,r=(opt.r == null ? .13 : opt.r);
 const pts=[[.08*r/.13,0]];
 const nSheds=Math.max(3,Math.round(sh/.18));
 for(let i=0;i<nSheds;i++){
  const yBase=.06+i*((sh-.14)/nSheds),dy=(sh-.14)/nSheds;
  pts.push([r*.52,yBase]);
  pts.push([r,yBase+dy*.42]);
  pts.push([r*.50,yBase+dy*.78]);
 }
 pts.push([r*.44,sh-.05],[r*.58,sh]);
 svNoWalk(()=>{
  lathe('steatite',x,z,pts.map(p=>[p[0],y+p[1]]),12,P('steatite'));
  cyl('copper',x,y+sh,z,r*.62,.06,P('faradayCopper'),10);
  if(opt.corona){
   ring('copper',x,y+sh+.08,z,r*1.55,.024,P('copperBusbar'),0,0,0,14);
   sph('glow',x,y+sh+.12,z,.055,ysuLumenPal(opt.corona),1,8);
  }
 });
}

/* Rooftop / parapet steatite HV substation rack with copper busbars & optional corona rings */
function ysuSteatiteHVRack(x,y,z,ry,nStacks,o){
 const opt=o||{};
 const n=nStacks||3,span=opt.span||(n-1)*.62,ih=(opt.h == null ? .88 : opt.h);
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   box('steel',0,0,0,span+.52,.10,.38,P('anodizedGunmetal'));
   for(const sx of[-span*.5-.16,span*.5+.16]){
    box('steel',sx,-.22,0,.09,.24,.28,P('rustSalvage'));
   }
   for(let i=0;i<n;i++){
    const ix=n===1?0:lerp(-span*.5,span*.5,i/(n-1));
    ysuSteatiteInsulator(ix,.10,0,ih,{r:.12,corona:i===Math.floor(n/2)?(opt.corona||null):null});
   }
   if(n>=2){
    beam('copper',[-span*.5-.12,.10+ih+.05,0],[span*.5+.12,.10+ih+.05,0],.028,P('copperBusbar'));
   }
  });
 });
}

/* Calibrated Faraday lightning-arrestor / corona spire reaching exact targetY (ensures C.box h within 2%!) */
function ysuCoronaSpire(x,y0,z,targetY,o){
 const opt=o||{};
 const h=targetY-y0;
 if(h<=.10)return;
 const lKind=opt.lumen||'violet';
 svNoWalk(()=>{
  W(x,y0,z,0,()=>{
   box('steel',0,0,0,.44,.12,.44,P('anodizedGunmetal'));
   const insH=Math.min(.78,h*.38);
   ysuSteatiteInsulator(0,.12,0,insH,{r:.13});
   const mastY=.12+insH,mastH=Math.max(.08,h-mastY-.08);
   cyl('copper',0,mastY,0,.042,mastH,P('faradayCopper'),8);
   if(h>=1.1){
    const ryRing=mastY+mastH*.58;
    ring('copper',0,ryRing,0,.28,.024,P('copperBusbar'),0,0,0,14);
    sph('glow',0,ryRing,0,.075,ysuLumenPal(lKind),1,8);
   }
   sph('copper',0,h-.06,0,.06,P('copperBusbar'),1,8);
  });
 });
}

/* Full-building or upper-pod exterior woven faradayCopper lightning-mesh exocage (clear around front portal!) */
function ysuFaradayExocage(w,d,y0,h,o){
 const opt=o||{};
 const pad=opt.pad==null?.26:opt.pad;
 const cw=w+pad*2,cd=d+pad*2;
 const doorGapW=opt.doorGapW==null?2.2:opt.doorGapW;
 const doorGapH=opt.doorGapH==null?2.75:opt.doorGapH;
 const doorX=opt.doorX==null?0:opt.doorX;
 svNoWalk(()=>{
  /* Corner copper bus-columns + ceramic steatite wall stand-offs */
  for(const sx of[-1,1])for(const sz of[-1,1]){
   box('copper',sx*cw*.5,y0,sz*cd*.5,.075,h+.16,.075,P('faradayCopper'));
   for(let sy=y0+.6;sy<y0+h-.2;sy+=2.2){
    beam('steatite',[sx*w*.5,sy,sz*d*.5],[sx*cw*.5,sy,sz*cd*.5],.045,P('steatite'));
   }
  }
  /* Horizontal copper Faraday belt-rings per level (split cleanly across front doorway on ground belt!) */
  const nBelts=Math.max(2,Math.round(h/1.45));
  for(let b=0;b<=nBelts;b++){
   const by=y0+(b/nBelts)*h;
   box('copper',0,by,-cd*.5,cw+.06,.042,.042,P('faradayCopper'));
   box('copper',-cw*.5,by,0,.042,.042,cd,P('faradayCopper'));
   box('copper',cw*.5,by,0,.042,.042,cd,P('faradayCopper'));
   if(by>y0+doorGapH||doorGapW<=0){
    box('copper',0,by,cd*.5,cw+.06,.042,.042,P('faradayCopper'));
   }else{
    const L0=-cw*.5,L1=doorX-doorGapW*.5,R0=doorX+doorGapW*.5,R1=cw*.5;
    if(L1>L0+.15)box('copper',(L0+L1)*.5,by,cd*.5,L1-L0,.042,.042,P('faradayCopper'));
    if(R1>R0+.15)box('copper',(R0+R1)*.5,by,cd*.5,R1-R0,.042,.042,P('faradayCopper'));
   }
  }
  /* Vertical woven copper mesh ribs around all 4 faces + rooftop Faraday cross-grid */
  const step=1.35;
  const nx=Math.max(3,Math.round(cw/step));
  for(let i=1;i<nx;i++){
   const vx=lerp(-cw*.5,cw*.5,i/nx);
   box('copper',vx,y0,-cd*.5,.026,h,.026,P('copperBusbar'));
   if(Math.abs(vx-doorX)<doorGapW*.52){
    if(h>doorGapH+.15)box('copper',vx,y0+doorGapH,cd*.5,.026,h-doorGapH,.026,P('copperBusbar'));
   }else{
    box('copper',vx,y0,cd*.5,.026,h,.026,P('copperBusbar'));
   }
   if(opt.roofGrid!==false){
    box('copper',vx,y0+h+.12,0,.028,.028,cd,P('faradayCopper'));
   }
  }
  const nz=Math.max(3,Math.round(cd/step));
  for(let j=1;j<nz;j++){
   const vz=lerp(-cd*.5,cd*.5,j/nz);
   box('copper',-cw*.5,y0,vz,.026,h,.026,P('copperBusbar'));
   box('copper',cw*.5,y0,vz,.026,h,.026,P('copperBusbar'));
   if(opt.roofGrid!==false){
    box('copper',0,y0+h+.12,vz,cw,.028,.028,P('faradayCopper'));
   }
  }
 });
}

/* Glowing alkaliGreen hydroponic spore/carp tank & glass pH-scrubber sump */
function ysuHydroVatUnit(x,y,z,ry,w,h,o){
 const opt=o||{};
 const vw=w||2.1,vh=h||1.65,vd=(opt.d == null ? .72 : opt.d);
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   box('steel',0,0,0,vw+.12,.18,vd+.10,P('anodizedGunmetal'));
   box('steel',0,vh-.10,0,vw+.12,.10,vd+.10,P('anodizedGunmetal'));
   for(const sx of[-vw*.5,0,vw*.5]){
    box('steel',sx,.18,vd*.5-.04,.07,vh-.28,.08,P('petrolSlate'));
   }
   /* Translucent stained alkaliGreen tank front + glowing nutrient cylinders inside */
   svPane(0,.20,vd*.5-.02,0,vw-.10,vh-.32,{kind:'stained',color:0x58e88c,solid:false,t:.03});
   const nTubes=Math.max(2,Math.round(vw/.58));
   for(let i=0;i<nTubes;i++){
    const tx=lerp(-vw*.36,vw*.36,nTubes===1?.5:i/(nTubes-1));
    cyl('glow',tx,.24,0,.13,vh-.42,P('alkaliGreen'),12);
    cyl('copper',tx,vh,.04,.06,.14,P('faradayCopper'),8);
   }
   /* Side pH neutralization dosing sump */
   cyl('steatite',vw*.5+.22,0,0,.16,.68,P('pallidPorcelain'),10);
   beam('cable',[vw*.5+.22,.64,0],[vw*.42,vh-.04,0],.025,P('cableBlack'));
   if(opt.lit!==false)haloAt(0,vh*.55,vd*.35,0x58e88c,false);
  });
 });
}

/* Draped parabolic catenary bundle of black rubberized HV trunk-cables */
function ysuCatenaryCables(p0,p1,sag,nStrands){
 const n=nStrands||2,s=sag==null?.42:sag;
 svNoWalk(()=>{
  for(let k=0;k<n;k++){
   const offY=-k*.11,sK=s*(1+k*.18);
   let prev=null;
   for(let i=0;i<=6;i++){
    const t=i/6;
    const cur=[
     lerp(p0[0],p1[0],t),
     lerp(p0[1],p1[1],t)+offY-4*sK*t*(1-t),
     lerp(p0[2],p1[2],t)
    ];
    if(prev)beam('cable',prev,cur,.024,P('cableBlack'));
    prev=cur;
   }
  }
 });
}

/* Vulcanized pH 2.5 acid-rain rubberized apron canopy with solid underside steel soffit */
function ysuAcidRainApron(x,y,z,ry,w,d,o){
 const opt=o||{};
 const drop=opt.drop==null?.36:opt.drop;
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   box('steel',0,-.06,.03,w+.08,.10,.08,P('anodizedGunmetal'));
   /* Top vulcanized tarp slope (+Y,+Z outward via {flip:true}) + underside steel soffit (0 backface culling!) */
   psurf('tarp',(u,v)=>[(u-.5)*w,lerp(0,-drop,v)-.05*Math.sin(PI*v),v*d],6,3,P('acidApron'),{flip:true});
   psurf('alloy',(u,v)=>[(u-.5)*(w-.04),lerp(-.04,-drop-.04,v)-.05*Math.sin(PI*v),v*d],6,3,P('vulcanBlack'));
   box('copper',0,-drop-.04,d,w+.06,.06,.07,P('faradayCopper'));
   for(const sx of[-w*.42,w*.42]){
    beam('steel',[sx,-.48,.03],[sx,-drop-.03,d*.88],.04,P('rustSalvage'));
   }
  });
 });
}

/* Caged exterior alkali mist-scrubber / condenser unit */
function ysuScrubberCage(x,y,z,ry,sc){
 const k=sc==null?1:sc;
 svNoWalk(()=>{
  W(x,y,z,ry||0,()=>{
   box('alloy',0,0,.28*k,.92*k,.68*k,.52*k,P('petrolSlate'));
   ring('iron',0,.34*k,.55*k,.22*k,.03*k,P('vulcanBlack'),0,PI*.5,0,12);
   beam('copper',[0,.34*k,.52*k],[0,.34*k,.57*k],.08*k,P('faradayCopper'),true,8);
   /* Protective wire-bar cage */
   for(const sx of[-.48*k,.48*k]){
    beam('steel',[sx,-.18*k,.02],[sx,0,.56*k],.032*k,P('rustSalvage'));
    box('iron',sx,0,.28*k,.03*k,.72*k,.56*k,P('anodizedGunmetal'));
   }
   box('iron',0,.70*k,.28*k,.98*k,.03*k,.56*k,P('anodizedGunmetal'));
  });
 });
}

/* Rooftop alkali exhaust scrubber stack */
function ysuScrubberStack(x,y,z,h,o){
 const opt=o||{};
 const sh=h||2.1;
 svNoWalk(()=>{
  W(x,y,z,0,()=>{
   box('steel',0,0,0,.92,.22,.92,P('anodizedGunmetal'));
   cyl('titanium',0,.22,0,.34,sh-.48,P('arcologyTitanium'),12);
   ring('copper',0,.22+(sh-.48)*.55,0,.37,.035,P('faradayCopper'),0,0,0,12);
   cone('alloy',0,sh-.18,0,.52,.24,P('vulcanBlack'),10);
   if(opt.lumen){
    ring('glow',0,sh-.30,0,.36,.028,ysuLumenPal(opt.lumen),0,0,0,12);
   }
  });
 });
}

/* ================================================================ WALLS, PORTALS & SOLID-SOFFIT ROOFS */

/* Single hollow wall along local X cut cleanly around doors & cyberpunk/Scrap-Eternian windows */
function ysuWallPanel(L,y0,h,ops,o){
 const opt=o||{};
 const t=opt.t==null?.32:opt.t;
 const mk=opt.mk||'alloy',col=opt.col||ysuWallCol(mk,opt.enclave);
 const list=(ops||[]).filter(q=>q&&q.w>0&&q.h>0).slice().sort((a,b)=>a.x-b.x);
 if(!list.length){
  box(mk,0,y0,0,L,h,t,col);
  return;
 }
 let curX=-L*.5;
 const yTop=y0+h;
 for(let i=0;i<list.length;i++){
  const q=list[i];
  const x0=Math.max(-L*.5,q.x-q.w*.5),x1=Math.min(L*.5,q.x+q.w*.5);
  if(x1<=x0+.04)continue;
  if(x0>curX+.04)box(mk,(curX+x0)*.5,y0,0,x0-curX,h,t,col);
  const oy0=Math.max(y0,q.y==null?y0:q.y);
  const oy1=Math.min(yTop,oy0+q.h);
  if(oy0>y0+.04)box(mk,(x0+x1)*.5,y0,0,x1-x0,oy0-y0,t,col);
  if(oy1<yTop-.04)box(mk,(x0+x1)*.5,oy1,0,x1-x0,yTop-oy1,t,col);
  if(q.kind==='window'){
   const ww=x1-x0,wh=oy1-oy0,cx=(x0+x1)*.5;
   windowAt(cx,oy0,t*.5,0,ww,wh,oy0-y0);
   if(q.winStyle==='hydro_vat'){
    svPane(cx,oy0,0,0,ww,wh,{kind:'stained',color:0x58e88c,solid:false,t:.03});
    svNoWalk(()=>{
     box('steel',cx,oy0-.08,t*.5+.10,ww+.18,.08,.26,P('anodizedGunmetal'));
     box('steel',cx,oy1,t*.5+.10,ww+.18,.07,.26,P('anodizedGunmetal'));
     cyl('glow',cx-ww*.22,oy0+.08,t*.5+.08,.085,wh-.16,P('alkaliGreen'),10);
     cyl('glow',cx+ww*.22,oy0+.08,t*.5+.08,.085,wh-.16,P('alkaliGreen'),10);
     for(const sx of[-1,1])box('steel',cx+sx*(ww*.5+.05),oy0,t*.5+.10,.06,wh,.24,P('petrolSlate'));
    });
   }else if(q.winStyle==='lancet'){
    const lCol=q.lumen==='teal'?0x1ad4c6:(q.lumen==='violet'?0x9c62e8:(q.lumen==='amber'?0xf59e24:0x58e88c));
    svPane(cx,oy0,0,0,ww,wh,{kind:'stained',color:lCol,solid:false,t:.03});
    ysuLancetSurround(cx,oy0,t*.5,0,ww,wh,q.lumen||'alkali');
   }else if(q.winStyle==='faraday'){
    svPane(cx,oy0,0,0,ww,wh,{kind:q.lit?'lit':'smoked',solid:false,t:.028});
    svNoWalk(()=>{
     box('copper',cx,oy0-.05,t*.5+.06,ww+.14,.05,.12,P('faradayCopper'));
     box('copper',cx,oy1,t*.5+.06,ww+.14,.05,.12,P('faradayCopper'));
     const nb=Math.max(3,Math.round(ww/.22));
     for(let k=0;k<=nb;k++)box('copper',x0+k*(ww/nb),oy0-.04,t*.5+.09,.022,wh+.08,.022,P('copperBusbar'));
     box('copper',cx,oy0+wh*.5,t*.5+.09,ww+.08,.024,.024,P('faradayCopper'));
    });
   }else{
    /* Armour-wired bulkhead slit / gunmetal bezel */
    svPane(cx,oy0,0,0,ww,wh,{kind:q.lit?'lit':'smoked',solid:false,t:.028});
    svNoWalk(()=>{
     box('gunmetal',cx,oy0-.06,.02,ww+.18,.07,t+.08,P('anodizedGunmetal'));
     box('gunmetal',cx,oy1,.02,ww+.18,.08,t+.08,P('anodizedGunmetal'));
     for(const sx of[-1,1])box('gunmetal',cx+sx*(ww*.5+.05),oy0,.02,.07,wh,t+.08,P('anodizedGunmetal'));
    });
   }
  }
  curX=x1;
 }
 if(curX<L*.5-.04)box(mk,(curX+L*.5)*.5,y0,0,L*.5-curX,h,t,col);
}

/* Four-wall strictly orthogonal room block (0% hex!) with optional soffit, ceiling, Metropolis ribs, or Gothic piers */
function ysuHollowBlock(w,d,y0,h,spec){
 const s=spec||{};
 const t=s.t==null?.32:s.t;
 const mk=s.mk||'alloy',col=s.col||ysuWallCol(mk,s.enclave);
 W(0,0,d*.5-t*.5,0,()=>ysuWallPanel(w,y0,h,s.front,{t,mk,col,enclave:s.enclave}));
 W(0,0,-d*.5+t*.5,PI,()=>ysuWallPanel(w,y0,h,s.back,{t,mk,col,enclave:s.enclave}));
 W(w*.5-t*.5,0,0,PI*.5,()=>ysuWallPanel(d-t*2,y0,h,s.right,{t,mk,col,enclave:s.enclave}));
 W(-w*.5+t*.5,0,0,-PI*.5,()=>ysuWallPanel(d-t*2,y0,h,s.left,{t,mk,col,enclave:s.enclave}));
 svNoWalk(()=>{
  /* Corner structural columns: ISO container castings, Metropolis concrete ribs, or soot-blackened Gothic piers */
  const cMk=s.gothicPiers?'sootBrick':(s.metroRibs?'concrete':'steel');
  const cCol=P(s.gothicPiers?'sootBrick':(s.metroRibs?'metroConcrete':'anodizedGunmetal'));
  const cw=s.gothicPiers?.28:.20;
  for(const sx of[-1,1])for(const sz of[-1,1]){
   box(cMk,sx*(w*.5-.06),y0,sz*(d*.5-.06),cw,h,cw,cCol);
   if(s.gothicPiers){
    /* Stepped Grundtvig organ-pipe pier buttress steps on orthogonal corners */
    box('sootBrick',sx*(w*.5+.06),y0,sz*(d*.5+.06),.18,h*.68,.18,P('sootBrick'));
   }else if(s.containerCorners){
    box('copper',sx*(w*.5-.04),y0+h-.16,sz*(d*.5-.04),.22,.16,.22,P('hazardYellow'));
   }
  }
  if(s.metroRibs){
   for(const sx of[-w*.26,w*.26]){
    box('concrete',sx,y0,-d*.5-.04,.22,h,.14,P('metroConcrete'));
   }
  }
  /* Perimeter steel ring-beam cornice */
  box('steel',0,y0+h-.10,0,w+.10,.11,d+.10,P('vulcanBlack'));
  /* Solid structural underside soffit + steel I-beams for cantilevered upper pods/containers! */
  if(s.soffit){
   box('alloy',0,y0-.10,0,w+.04,.10,d+.04,P('vulcanBlack'));
   for(const sx of[-w*.36,0,w*.36]){
    box('steel',sx,y0-.22,0,.14,.12,d-.08,P('anodizedGunmetal'));
   }
  }
 });
 if(s.soffit){
  /* Walkable floor slab flush at y0 across full w x d inside cantilevered/upper pods! */
  box('planks',0,y0-.08,0,w,.08,d,P('catwalkPlank'));
 }
 if(s.ceiling){
  box('pave',0,y0+h,0,w+.06,.18,d+.06,P('bunkerConcrete'));
 }
}

/* Cyberpunk / Scrap-Eternian front doorway portals + operable unlocked KDOOR leaf */
function ysuDoorPortal(x,y0,z,ry,dw,dh,style,o){
 const opt=o||{};
 W(x,y0,z,ry||0,()=>{
  door(0,0,.04,0,dw,dh);
  if(opt.leaf!==false){
   const leafCol=P(style==='decon_bulkhead'?'arcologyTitanium':(style==='blast_gate'?'leadApron':'petrolSlate'));
   svLeaf(0,0,.02,0,dw-.10,dh-.06,{
    mk:'steel',col:leafCol,hwCol:0xbd6029,
    style:style==='shutter_counter'?'slat':'panel',
    ajar:opt.open==null?.24:opt.open
   });
  }
  svNoWalk(()=>{
   if(style==='decon_bulkhead'){
    for(const sx of[-1,1]){
     box('titanium',sx*(dw*.5+.14),0,.06,.24,dh+.16,.24,P('arcologyTitanium'));
     box('copper',sx*(dw*.5+.14),dh*.5,.12,.26,.10,.16,P('hazardYellow'));
    }
    box('titanium',0,dh,.07,dw+.58,.26,.28,P('arcologyTitanium'));
    cyl('glow',0,dh+.30,.16,.075,.12,P('alkaliGreen'),10);
   }else if(style==='salvaged_lancet_portal'){
    for(const sx of[-1,1]){
     box('sootBrick',sx*(dw*.5+.15),0,.05,.26,dh+.12,.24,P('sootBrick'));
     beam('cutStone',[sx*(dw*.5+.10),dh,.08],[0,dh+.44,.09],.095,P('sootStone'));
    }
    box('cutStone',0,dh-.02,.06,dw+.52,.18,.22,P('sootStone'));
    ysuSensorMask(0,dh+.48,.11,0,.44,'optic');
   }else if(style==='shutter_counter'){
    for(const sx of[-1,1])box('steel',sx*(dw*.5+.11),0,.05,.18,dh+.20,.18,P('anodizedGunmetal'));
    /* Coiled corrugated roll-up shutter drum header */
    beam('corr',[-(dw*.5+.18),dh+.14,.14],[dw*.5+.18,dh+.14,.14],.17,P('charcoalWeave'),true,12);
    box('copper',0,dh+.02,.20,dw+.38,.06,.08,P('faradayCopper'));
   }else if(style==='blast_gate'){
    for(const sx of[-1,1]){
     box('bunker',sx*(dw*.5+.18),0,.06,.32,dh+.22,.28,P('bunkerConcrete'));
     box('lead',sx*(dw*.5+.18),dh*.35,.14,.34,.22,.16,P('leadApron'));
    }
    box('steel',0,dh+.02,.08,dw+.72,.28,.30,P('vulcanBlack'));
    ysuLatinFascia(0,dh+.30,.16,0,dw+.64,.30,'ISNESLAY','amber');
   }else{
    /* Default 'arcology_collar': dark anodized steel collar + copper busbar lintel */
    for(const sx of[-1,1]){
     box('steel',sx*(dw*.5+.12),0,.05,.20,dh+.14,.20,P('anodizedGunmetal'));
    }
    box('alloy',0,dh,.06,dw+.50,.22,.24,P('vulcanBlack'));
    box('copper',0,dh+.18,.12,dw+.44,.06,.14,P('faradayCopper'));
   }
  });
 });
}

/* Cylindrical / octagonal pressurized steel decon airlock vestibule aligned directly on entry axis! */
function ysuDeconAirlock(x,y0,z,ry,w,d,h,o){
 const opt=o||{};
 const dw=(opt.doorW == null ? 1.36 : opt.doorW),dh=(opt.doorH == null ? 2.20 : opt.doorH);
 W(x,0,z,ry||0,()=>{
  /* Walkable vestibule floor + side steel curved shell cheeks leaving a wide clear central portal passage */
  box('steel',0,y0-.10,0,w+.16,.10,d+.12,P('anodizedGunmetal'));
  const cheekW=Math.max(.38,(w-dw)*.5);
  for(const sx of[-1,1]){
   const cx=sx*(dw*.5+cheekW*.5);
   box('titanium',cx,y0,0,cheekW,h-.16,d,P('arcologyTitanium'));
   /* Pressurized bulkhead rib rings */
   for(const rz of[-d*.34,0,d*.34]){
    box('steel',sx*(w*.5+.03),y0,rz,.08,h,.12,P('petrolSlate'));
   }
  }
  /* Arched steel pressure roof & solid underside soffit over the vestibule */
  box('titanium',0,y0+dh,0,dw+.08,h-dh,d,P('arcologyTitanium'));
  psurf('steel',(u,v)=>{
   const ang=lerp(-PI*.46,PI*.46,u);
   return[Math.sin(ang)*(w*.52),y0+h-.18+Math.cos(ang)*.34,(v-.5)*(d+.12)];
  },8,2,P('anodizedGunmetal'),{flip:true});
  psurf('alloy',(u,v)=>{
   const ang=lerp(-PI*.46,PI*.46,u);
   return[Math.sin(ang)*(w*.49),y0+h-.23+Math.cos(ang)*.32,(v-.5)*(d+.08)];
  },8,2,P('vulcanBlack'));
  /* Outer airlock portal + overhead alkali mist manifold + DECON LOCK fascia */
  ysuDoorPortal(0,y0,d*.5,0,dw,dh,'decon_bulkhead',{open:.28});
  svNoWalk(()=>{
   ysuLatinFascia(0,y0+dh+.08,d*.5+.10,0,Math.min(w+.1,2.3),.28,'DECON LOCK','alkali');
   cyl('steatite',w*.5+.22,y0,0,.18,h*.68,P('pallidPorcelain'),10);
   beam('copper',[w*.5+.22,y0+h*.68,0],[w*.35,y0+h-.04,0],.03,P('faradayCopper'));
  });
 });
}

/* Flat arcology / container parapet roof deck with corner copper grounding lugs (seals 100% of wall top) */
function ysuFlatTechRoof(w,d,y0,o){
 const opt=o||{};
 const ph=opt.parapetH==null?.42:opt.parapetH;
 const mk=opt.mk||'alloy',col=ysuWallCol(mk,opt.enclave);
 svNoWalk(()=>{
  W(0,y0,0,0,()=>{
   box('bunker',0,-.04,0,w+.22,.14,d+.22,P('bunkerConcrete'));
   const pw=w+.20,pd=d+.20;
   box(mk,0,.08,pd*.5-.10,pw,ph,.20,col);
   box(mk,0,.08,-pd*.5+.10,pw,ph,.20,col);
   box(mk,pw*.5-.10,.08,0,.20,ph,pd-.40,col);
   box(mk,-pw*.5+.10,.08,0,.20,ph,pd-.40,col);
   box('copper',0,.08+ph,0,pw+.06,.045,pd+.06,P('faradayCopper'));
  });
 });
}

/* Single-slope industrial shed / sawtooth roof:
   - High at -Z (or +Z when highFront=true), low at +Z;
   - Double-sided corrugated/titanium roof sheet + solid underside soffit + exact matching side gable wedges (0 sky gaps!). */
function ysuMonoPitchRoof(w,d,y0,rise,o){
 const opt=o||{};
 const highFront=!!opt.highFront;
 const mk=opt.mk||'corr',col=opt.col||P(mk==='titanium'?'arcologyTitanium':'charcoalWeave');
 const eaveW=w+.36,eaveD=d+.36;
 const yAt=v=>highFront?lerp(0,rise,v):lerp(rise,0,v);
 svNoWalk(()=>{
  W(0,y0,0,0,()=>{
   /* Ceiling tie-plate sealing top of walls */
   box('alloy',0,-.05,0,w+.12,.09,d+.12,P('vulcanBlack'));
   /* Top roof sheet: u along X, v along -d/2..+d/2 -> du=(+X,0,0), dv=(0,dy,+Z) -> du x dv = (0,-Z,+dy); wait:
      (1,0,0) x (0,dy,1) = (0, -1, dy) -> Y component is NEGATIVE! So {flip:true} makes normal strictly +Y outward! */
   psurf(mk,(u,v)=>[(u-.5)*eaveW,yAt(v),(v-.5)*eaveD],6,3,col,{flip:true});
   /* Solid underside soffit (-0.05 m, unflipped = -Y downward normal!) */
   psurf('alloy',(u,v)=>[(u-.5)*(eaveW-.06),yAt(v)-.05,(v-.5)*(eaveD-.06)],6,3,P('vulcanBlack'));

   /* High-side vertical clerestory/back wall closure & low-side fascia */
   const zHigh=highFront?d*.5:-d*.5;
   if(opt.clerestory){
    box('alloy',0,0,zHigh,w,.14,.22,P('vulcanBlack'));
    box('steel',0,rise-.20,zHigh,w+.08,.20,.26,P('anodizedGunmetal'));
    box('copper',0,rise-.04,zHigh+(highFront?.13:-.13),w+.10,.05,.06,P('faradayCopper'));
    svPane(0,.14,zHigh,0,w-.32,Math.max(.16,rise-.34),{kind:'stained',color:(opt.lumenHex == null ? 0x58e88c : opt.lumenHex),solid:false,t:.03});
    const nMul=Math.max(3,Math.round(w/1.85));
    for(let m=0;m<=nMul;m++){
     const mx=lerp(-w*.5+.08,w*.5-.08,m/nMul);
     box('steel',mx,0,zHigh,.11,rise,.25,P('anodizedGunmetal'));
    }
   }else{
    box(mk,0,0,zHigh,w,rise,.24,col);
   }

   /* Exact double-sided triangular side gables at x = -w/2 and x = +w/2 -> ZERO open side wedges! */
   for(const sx of[-1,1]){
    const xG=sx*(w*.5-.04);
    /* u along Z (-d/2..+d/2), v from 0..yAt(u): du=(0,v*dy,+d), dv=(0,+yAt,0) -> du x dv = (-d*yAt, 0, 0) = -X!
       So sx < 0 (-X) is outward unflipped; sx > 0 (+X) needs {flip:true}! */
    psurf(mk,(u,v)=>{
     const topY=Math.max(.04,yAt(u)-.02);
     return[xG,v*topY,(u-.5)*d];
    },4,2,col,sx>0?{flip:true}:undefined);
    psurf('alloy',(u,v)=>{
     const topY=Math.max(.04,yAt(u)-.05);
     return[xG-sx*.05,v*topY,(u-.5)*(d-.08)];
    },4,2,P('vulcanBlack'),sx<0?{flip:true}:undefined);
    beam('steel',[sx*(eaveW*.5-.04),yAt(0),-.5*eaveD],[sx*(eaveW*.5-.04),yAt(1),.5*eaveD],.07,P('anodizedGunmetal'));
   }
  });
 });
}
