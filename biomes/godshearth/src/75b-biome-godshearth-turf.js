// ================================================================= GODSHEARTH — high-caldera sward & Alien-Yellowstone climax guild ([draw])
// Shared across all Godshearth stations (`prismbasin`, `climaxgrove`, `amberheadwall`, `xanaduspill`) in `BIO.kit('godshearth')`:
//   1. `GHTURF.place(o)`        1K-card & multi-part 3D Kobresia frost-turf sward and 15 high-caldera wildflowers/cushions/halophytes
//   2. `GHTURF.placeClimax(o)`  5-stage (`seedling..veteran`) Caldera Dress Hearths (8-18 m) & Multi-Pipe Cathedral Organ-Hearths (14-22 m)
//                               with cupped quicksilver-jade / obsidian-brine radiator sails, conspecific offspring halos, Boil Cups (40-80 degC
//                               pool & terrace lips), symbiotic Shade-Cap parasols (16-38 degC mixed ring), Solfatara Brimstone-Lilies &
//                               Torch-Reeds, Opalized Bobby-Sock Ghost-Stalks, Intracaldera Obsidian-Pancake Coulee crags, and Sulfide Chimneys.
const GHTURF=(function(){
 BIO.kit('godshearth');
 const {TAU,clamp,mix,smooth,qEuler}=BIO.fn,T3=BIO.host.THREE,C=h=>new T3.Color(h);
 const G2=BIO.tex.grey;
 const TX_GRASS=BIO.alphaTex(256,(g,S)=>{g.lineCap='round';for(let i=0;i<110;i++){
  const u=KRAND.unit(KRAND.hash(8150,i,1)),v=KRAND.unit(KRAND.hash(8150,i,2)),w=KRAND.unit(KRAND.hash(8150,i,3));
  const x=S/2+(u-.5)*.5*S,a=-Math.PI/2+(v-.5)*.9,L=S*(.4+.5*w);g.strokeStyle=G2(140+100*w);g.lineWidth=1.6;
  g.beginPath();g.moveTo(x,S);g.quadraticCurveTo(x+Math.cos(a)*L*.5,S+Math.sin(a)*L*.5,x+Math.cos(a)*L,S+Math.sin(a)*L);g.stroke();}},[120,130,80]);
 const TX_CARD=BIO.alphaTex(128,(g,S)=>{g.fillStyle='#ddd';g.beginPath();g.ellipse(S*.5,S*.52,S*.34,S*.44,0,0,TAU);g.fill();},[180,180,180]);
 const WHITE2=BIO.canvasTex(2,2,g=>{g.fillStyle='#fff';g.fillRect(0,0,2,2);});

 const M={
  grass:BIO.leafMat(TX_GRASS,'grass',{swayW:'(position.y)',swayA:.08,alphaTest:.4}),
  gentian:BIO.leafMat(TX_CARD,'gentian',{swayW:'(position.y)',swayA:.05,alphaTest:.42}),
  buttercup:BIO.leafMat(TX_CARD,'buttercup',{swayW:'(position.y)',swayA:.05,alphaTest:.42}),
  primrose:BIO.leafMat(TX_CARD,'primrose',{swayW:'(position.y)',swayA:.05,alphaTest:.42}),
  edel:BIO.leafMat(TX_CARD,'edel',{swayW:'(position.y)',swayA:.04,alphaTest:.42}),
  brimreed:BIO.leafMat(TX_CARD,'brimreed',{swayW:'(position.y)',swayA:.06,alphaTest:.42}),
  embercard:BIO.leafMat(TX_CARD,'embercard',{swayW:'(position.y*0.4)',swayA:.03,alphaTest:.38}),
  hearthring:BIO.leafMat(TX_CARD,'hearthring',{swayW:'(position.y*0.2)',swayA:.02,alphaTest:.38}),
  cushion:BIO.solidMat(WHITE2,0xffffff),
  pleatskin:BIO.solidMat(WHITE2,0xffffff),
  chalicecap:BIO.solidMat(WHITE2,0xffffff),
  waxy:BIO.solidMat(WHITE2,0xffffff),
  ghostbark:BIO.solidMat(WHITE2,0xffffff),
  obsidian:BIO.solidMat(WHITE2,0xffffff),
  tibasalt:BIO.solidMat(WHITE2,0xffffff),
  sulfide:BIO.solidMat(WHITE2,0xffffff),
  sulfurcrust:BIO.solidMat(WHITE2,0xffffff),
  beads:BIO.solidMat(WHITE2,0xffffff),
  jadeiron:BIO.solidMat(WHITE2,0xffffff),
  solid:BIO.solidMat(WHITE2,0xffffff)
 };
 Object.keys(M).forEach(k=>{if(M[k]&&!M[k].userData?.leaf)M[k].vertexColors=true;});
 BIO.libSwap('geyser',{grass:M.grass});
 const LIB=BIO.libSwap('godshearth',M);

 // ---------------------------------------------------------------- geometry builders (indexed BufferGeometry with UVs & vertex colours)
 function mergeGeos(list){
  const pos=[],nor=[],uv=[],col=[],idx=[];let off=0;
  list.forEach(g=>{
   const p=g.attributes.position,n=g.attributes.normal,u=g.attributes.uv,c=g.attributes.color,ix=g.index;
   for(let i=0;i<p.count;i++){
    pos.push(p.getX(i),p.getY(i),p.getZ(i));
    nor.push(n?n.getX(i):0,n?n.getY(i):1,n?n.getZ(i):0);
    uv.push(u?u.getX(i):0,u?u.getY(i):0);
    col.push(c?c.getX(i):1,c?c.getY(i):1,c?c.getZ(i):1);
   }
   if(ix){for(let i=0;i<ix.count;i++)idx.push(ix.getX(i)+off);}
   else{for(let i=0;i<p.count;i++)idx.push(i+off);}
   off+=p.count;
  });
  const out=new T3.BufferGeometry();
  out.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  out.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  out.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  out.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  out.setIndex(idx);
  return out;
 }

 function tintGeo(g,r,gr,b){
  const n=g.attributes.position.count,c=new Float32Array(n*3);
  for(let i=0;i<n;i++){c[i*3]=r;c[i*3+1]=gr;c[i*3+2]=b;}
  g.setAttribute('color',new T3.Float32BufferAttribute(c,3));
  return g;
 }

 // Multi-stem rush / samphire clump (5 angled jointed culms, never a single cylinder!)
 function rushClumpGeo(nStems,spread){
  const gs=[];
  for(let k=0;k<nStems;k++){
   const a=k/nStems*TAU+.4,r=k?(spread*(.45+.55*(k%2))):0,h=.68+.32*((k*3)%4)/3;
   const g=new T3.CylinderGeometry(.016,.032,h,6,3);
   g.translate(0,h*.5,0);
   g.rotateZ((k?(.14+.08*(k%2)):.03)*Math.cos(a));
   g.rotateX((k?(.14+.08*(k%2)):.03)*Math.sin(a));
   g.translate(Math.cos(a)*r,-.02,Math.sin(a)*r);
   tintGeo(g,.82+.05*(k%3),.88+.04*(k%2),.78);
   gs.push(g);
  }
  return mergeGeos(gs);
 }

 // Multi-lobe alpine cushion / moss / dwarf-willow hummock
 function cushionClusterGeo(flatK,lobes){
  const gs=[];
  for(let k=0;k<lobes;k++){
   const a=k/lobes*TAU+.7,d=k?(.22+.12*(k%2)):0,sc=k?(.58+.14*(k%3)):.82;
   const g=BIO.fung.cap({form:'dome',h:.42*flatK,seg:10,rings:3,lump:.16,under:'none',seed:8170+k*7});
   g.scale(sc,sc,sc);
   g.translate(Math.cos(a)*d,-.02,Math.sin(a)*d);
   tintGeo(g,.88+.04*(k%3),.88+.04*(k%2),.86);
   gs.push(g);
  }
  return mergeGeos(gs);
 }

 // Rosette saucer card (3D cupped cross-rosette for center-anchored `card.ember` & `card.rosette.hearthring`)
 function cuppedRosetteGeo(cupH,tiers){
  const pos=[],nor=[],uv=[],col=[],idx=[];
  for(let t=0;t<tiers;t++){
   const sc=1-t*.28,y0=.03+t*.11,ch=cupH*(1+t*.35),N=12,base=pos.length/3;
   pos.push(0,y0,0);nor.push(0,1,0);uv.push(.5,.5);col.push(1,1,1);
   for(let i=0;i<=N;i++){
    const a=i/N*TAU+t*.38,cs=Math.cos(a),sn=Math.sin(a);
    pos.push(cs*.5*sc,y0+ch,sn*.5*sc);
    const nl=Math.hypot(-cs*ch*1.4,1,-sn*ch*1.4);
    nor.push(-cs*ch*1.4/nl,1/nl,-sn*ch*1.4/nl);
    uv.push(.5+cs*.48,.5+sn*.48);
    col.push(1,1,1);
   }
   for(let i=1;i<=N;i++)idx.push(base,base+i+1,base+i);
  }
  const g=new T3.BufferGeometry();
  g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  g.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  g.setIndex(idx);
  return g;
 }

 // Cupped 3D keeled & ribbed Climax Hearth radiator fan blade (`y` 0..1 from hinge, `z` across width, cupped hollow along `-x`):
 // Sunward dorsal face (+x) carries bright quicksilver-celadon photosynthetic vertex shade; skyward radiator hollow (-x) carries
 // deep obsidian-charcoal with warm copper-amber brine midrib & lateral veins so open and half-open crowns read unmistakably alien!
 function climaxFanGeo(ribs,cupK,openTilt){
  const pos=[],nor=[],uv=[],col=[],idx=[],NL=8,NW=ribs*2;
  const ct=Math.cos(openTilt),st=Math.sin(openTilt);
  for(let side=0;side<2;side++){
   const base=pos.length/3,sgn=side===0?1:-1;
   for(let j=0;j<=NL;j++)for(let i=0;i<=NW;i++){
    const v=j/NL,u=i/NW-.5;
    const w=.48*Math.sin(Math.PI*Math.min(1,v*1.12+.06))*(1-.28*v);
    const rib=i%2===0?1:0,mid=1-Math.min(1,Math.abs(u)*3.6);
    const z=u*w*2;
    const cup=-cupK*z*z*(.35+.65*v);
    const lx=cup+.018*rib*(1-v*.6)+sgn*.007,ly=v;
    const rx=lx*ct+ly*st,ry=-lx*st+ly*ct;
    pos.push(rx,ry,z);
    const dcdz=-2*cupK*z*(.35+.65*v);
    let nx=sgn,ny=0,nz=-dcdz*sgn;
    const rnx=nx*ct+ny*st,rny=-nx*st+ny*ct,nl=Math.hypot(rnx,rny,nz)||1;
    nor.push(rnx/nl,rny/nl,nz/nl);
    uv.push(u+.5,v);
    if(side===0){
     /* Dorsal sunward mirror-jade skin: bright quicksilver ribs + celadon photosynthetic trough */
     const sh=(rib?1.08:.82)*(.78+.26*v);
     col.push(sh*.88+mid*.10,sh*.96+mid*.04,sh*.92);
    }else{
     /* Ventral skyward black-body radiator + warm copper-amber heat-pipe midrib & rib veins */
     const vein=Math.max(mid*.85,rib*.42)*(1-.45*v);
     col.push(.11+vein*.64,.11+vein*.28,.13+vein*.08);
    }
   }
   for(let j=0;j<NL;j++)for(let i=0;i<NW;i++){
    const a=base+j*(NW+1)+i,b=a+NW+1;
    if(side===0)idx.push(a,b,a+1,b,b+1,a+1);
    else idx.push(a,a+1,b,b,a+1,b+1);
   }
  }
  const g=new T3.BufferGeometry();
  g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  g.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  g.setIndex(idx);
  return g;
 }

 // Fluted heat-pipe stalk (`pleatskin` UVs wrapped cleanly around 10 flutes, flared root collar)
 function flutedHeatPipeGeo(){
  const NR=8,NS=12,pos=[],nor=[],uv=[],col=[],idx=[];
  for(let j=0;j<=NR;j++){
   const v=j/NR,flare=Math.exp(-v*7.5)*.085,r=mix(.115,.072,v)+flare;
   for(let i=0;i<=NS;i++){
    const u=i/NS,a=u*TAU,fl=1+.09*Math.cos(a*6);
    const cs=Math.cos(a),sn=Math.sin(a),rr=r*fl;
    pos.push(cs*rr,v,sn*rr);
    nor.push(cs,flare*1.4,sn);
    uv.push(u*2,v*3.5);
    const sh=.78+.22*Math.cos(a*6);
    col.push(sh*.92,sh*.96,sh*.94);
   }
  }
  for(let j=0;j<NR;j++)for(let i=0;i<NS;i++){
   const a=j*(NS+1)+i,b=a+NS+1;
   idx.push(a,a+1,b,b,a+1,b+1);
  }
  const g=new T3.BufferGeometry();
  g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  g.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  g.setIndex(idx);
  return g;
 }

 // Buttressed thermotropic limpet foot (`chalicecap` UVs, radial root ribs gripping the fissure crust)
 function limpetCarapaceGeo(lobes){
  const NR=5,NS=20,pos=[],nor=[],uv=[],col=[],idx=[];
  for(let j=0;j<=NR;j++){
   const t=j/NR,r=.06+.94*t;
   for(let i=0;i<=NS;i++){
    const u=i/NS,a=u*TAU,rib=.5+.5*Math.cos(a*lobes);
    const rr=r*(1+.16*rib*Math.sin(t*Math.PI));
    const y=.44*Math.cos(t*Math.PI*.52)+.06*rib*(1-t*.35)-.08*t*t;
    const cs=Math.cos(a),sn=Math.sin(a);
    pos.push(cs*rr,y,sn*rr);
    const nl=Math.hypot(cs*.55,1,sn*.55);
    nor.push(cs*.55/nl,1/nl,sn*.55/nl);
    uv.push(.5+cs*rr*.48,.5+sn*rr*.48);
    const sh=.62+.34*rib*(1-t*.3);
    col.push(sh*.86,sh*.78,sh*.72);
   }
  }
  for(let j=0;j<NR;j++)for(let i=0;i<NS;i++){
   const a=j*(NS+1)+i,b=a+NS+1;
   idx.push(a,b,a+1,b,b+1,a+1);
  }
  const g=new T3.BufferGeometry();
  g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  g.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  g.setIndex(idx);
  return g;
 }

 // Boil-Cup (`kettle`) thermosynthetic bowl: deeply sunken inner convection cup + thick vascularized rim collar
 function boilCupBowlGeo(){
  const NR=7,NS=18,pos=[],nor=[],uv=[],col=[],idx=[];
  // Profile from inner throat (t=0) up over thick lip (t=0.58) down outer rooting skirt (t=1)
  const prof=[[0.04,0.02],[0.26,0.10],[0.44,0.34],[0.52,0.52],[0.56,0.48],[0.50,0.22],[0.58,-0.10],[0.64,-0.28]];
  for(let j=0;j<=NR;j++){
   const pr=prof[j],r0=pr[0],y0=pr[1];
   for(let i=0;i<=NS;i++){
    const u=i/NS,a=u*TAU,lob=1+.08*Math.cos(a*7);
    const cs=Math.cos(a),sn=Math.sin(a),rr=r0*lob;
    pos.push(cs*rr,y0,sn*rr);
    const out=j<3?-0.5:0.65,up=j>=2&&j<=4?1.0:0.45,nl=Math.hypot(cs*out,up,sn*out)||1;
    nor.push(cs*out/nl,up/nl,sn*out/nl);
    uv.push(u*2,j/NR);
    // Warm crimson-amber inner throat -> olive-bronze outer vascular wall
    const warm=j<4?(1-j/4):0;
    col.push(.58+warm*.38,.62-warm*.14,.48-warm*.22);
   }
  }
  for(let j=0;j<NR;j++)for(let i=0;i<NS;i++){
   const a=j*(NS+1)+i,b=a+NS+1;
   idx.push(a,b,a+1,b,b+1,a+1);
  }
  const g=new T3.BufferGeometry();
  g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  g.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  g.setIndex(idx);
  return g;
 }

 // Cauliflower geyserite "bobby-sock" encrustation collar + faceted obsidian coulee crag + tiered sulfide chimney
 function bobbySockGeo(){
  const NR=7,NS=16,pos=[],nor=[],uv=[],col=[],idx=[];
  for(let j=0;j<=NR;j++){
   const v=j/NR,swell=Math.sin(Math.min(1,v*1.18)*Math.PI);
   const r=.26*(1-v*.52)+.16*swell;
   for(let i=0;i<=NS;i++){
    const u=i/NS,a=u*TAU;
    const nod=1+.16*Math.sin(a*5+v*9)+.09*Math.cos(a*8-v*6);
    const cs=Math.cos(a),sn=Math.sin(a),rr=r*nod;
    pos.push(cs*rr,v-.08,sn*rr);
    const nl=Math.hypot(cs,.28,sn);
    nor.push(cs/nl,.28/nl,sn/nl);
    uv.push(u*1.6,v*1.4);
    // Ochre-cream warm mineral staining at foot fading to bright white opalized geyserite rim
    col.push(.96,.91+.07*v,.80+.16*v);
   }
  }
  for(let j=0;j<NR;j++)for(let i=0;i<NS;i++){
   const a=j*(NS+1)+i,b=a+NS+1;
   idx.push(a,a+1,b,b,a+1,b+1);
  }
  const g=new T3.BufferGeometry();
  g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  g.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  g.setIndex(idx);
  return g;
 }

 function obsidianCragGeo(seed0){
  const NR=6,NS=16,pos=[],nor=[],uv=[],col=[],idx=[];
  // Tabular stepped `obsidian-pancake` coulee lobe: broad steep-fronted volcanic glass flow carapace (never spiky cones!)
  for(let j=0;j<=NR;j++){
   const v=j/NR,y=-.42+1.42*(v<.72?v/.72:1-.06*(v-.72)/.28);
   const prof=v<.15?1.14:v<.72?(1.06-.22*(v-.15)/.57):Math.max(.08,(.84)*(1-(v-.72)/.28));
   for(let i=0;i<=NS;i++){
    const u=i/NS,a=u*TAU;
    const fac=.84+.18*Math.cos(a*2+seed0)+.11*Math.sin(a*5-v*3.4+seed0*1.7);
    const step=1+.09*Math.sin(v*21);
    const cs=Math.cos(a),sn=Math.sin(a),rr=prof*fac*step;
    pos.push(cs*rr,y,sn*rr);
    const up=v>=.70?1.0:.28,nl=Math.hypot(cs*(1-up*.6),up,sn*(1-up*.6))||1;
    nor.push(cs*(1-up*.6)/nl,up/nl,sn*(1-up*.6)/nl);
    uv.push(u*2.8,(v+.2)*1.6);
    const sh=.78+.22*v;
    col.push(sh,sh*.95,sh*.98);
   }
  }
  const topBase=pos.length/3;
  pos.push(0,.96,0);nor.push(0,1,0);uv.push(.5,.5);col.push(.96,.92,.95);
  for(let j=0;j<NR;j++)for(let i=0;i<NS;i++){
   const a=j*(NS+1)+i,b=a+NS+1;
   idx.push(a,a+1,b,b,a+1,b+1);
  }
  const last=NR*(NS+1);
  for(let i=0;i<NS;i++)idx.push(topBase,last+i,last+i+1);
  const g=new T3.BufferGeometry();
  g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  g.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  g.setIndex(idx);
  return g;
 }

 function sulfideChimneyGeo(){
  const NR=8,NS=14,pos=[],nor=[],uv=[],col=[],idx=[];
  for(let j=0;j<=NR;j++){
   const v=j/NR,y=-.24+1.24*v;
   const tier=1+.14*Math.sin(v*15.7)*(1-v*.4);
   const r=mix(.54,.19,Math.pow(v,.78))*tier;
   for(let i=0;i<=NS;i++){
    const u=i/NS,a=u*TAU;
    const fl=1+.13*Math.cos(a*6)+.07*Math.sin(a*9+v*7);
    const cs=Math.cos(a),sn=Math.sin(a),rr=r*fl;
    pos.push(cs*rr,y,sn*rr);
    const nl=Math.hypot(cs,.22,sn);
    nor.push(cs/nl,.22/nl,sn/nl);
    uv.push(u*2,v*2.2);
    // Golden-sulfur throat glow near lip (v -> 1)
    const lip=smooth(.68,1,v);
    col.push(.88+lip*.12,.84+lip*.14,.78-lip*.22);
   }
  }
  for(let j=0;j<NR;j++)for(let i=0;i<NS;i++){
   const a=j*(NS+1)+i,b=a+NS+1;
   idx.push(a,a+1,b,b,a+1,b+1);
  }
  const g=new T3.BufferGeometry();
  g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));
  g.setAttribute('normal',new T3.Float32BufferAttribute(nor,3));
  g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  g.setAttribute('color',new T3.Float32BufferAttribute(col,3));
  g.setIndex(idx);
  return g;
 }

 // ---------------------------------------------------------------- item definitions (`BIO.def` in `godshearth` registry)
 // 1. Meadow sward & 15 high-caldera species (upgraded from single untextured primitives to 1K cards & multi-part 3D clusters)
 BIO.def('gturf',GEYSER.G.tuft(),M.grass,{label:'Frost turf (sedge and grass)'});
 BIO.def('ghgentian',GEYSER.G.tuft(),M.gentian,{label:'Prism gentian'});
 BIO.def('ghcushion',cushionClusterGeo(.52,4),M.cushion,{label:'Caldera silica-cushion'});
 BIO.def('ghrush',rushClumpGeo(5,.16),M.solid,{label:'Hot-lake rush'});
 BIO.def('ghbuttercup',GEYSER.G.tuft(),M.buttercup,{label:'Warm-disc buttercup'});
 BIO.def('ghthyme',cushionClusterGeo(.28,3),M.cushion,{label:'Herders\' frost-thyme'});
 BIO.def('ghmoss',cushionClusterGeo(.40,4),M.cushion,{label:'Steam-rim velvet moss'});
 BIO.def('ghlichen',BIO.fung.crust({lobes:7,lobeA:.34,seg:16,rings:2,seed:8177}),M.sulfurcrust,{label:'Banded sinter-lichen'});
 BIO.def('ghprimrose',GEYSER.G.tuft(),M.primrose,{label:'Caldera-wall primrose'});
 BIO.def('ghclover',cushionClusterGeo(.30,3),M.cushion,{label:'Disc-edge trefoil'});
 BIO.def('ghsamphire',rushClumpGeo(6,.18),M.solid,{label:'Borax shore-samphire'});
 BIO.def('ghwillow',cushionClusterGeo(.56,5),M.cushion,{label:'Dwarf caldera-willow'});
 BIO.def('ghfern',GEYSER.G.tuft(),M.grass,{label:'Condensate spleenwort'});
 BIO.def('ghfescue',GEYSER.G.tuft(),M.grass,{label:'Rim bunch-fescue'});
 BIO.def('ghedelweiss',GEYSER.G.tuft(),M.edel,{label:'Godshearth wool-star'});
 const puffGeo=(function(){
  const st=new T3.CylinderGeometry(.11,.15,.26,8,1);st.translate(0,.12,0);tintGeo(st,.84,.80,.70);
  const cp=BIO.fung.cap({form:'dome',h:.54,seg:12,rings:4,lump:.10,under:'none',seed:8183});cp.translate(0,.20,0);tintGeo(cp,.96,.92,.82);
  return mergeGeos([st,cp]);
 })();
 BIO.def('ghpuffball',puffGeo,M.waxy,{label:'Pasture sinter-puffball'});

 // 2. Climax 5-stage Caldera Hearth & Cathedral Organ-Hearth parts + Boil Cup + Shade Cap + Brimstone Lily + Landforms
 // Climax high-flux caldera hearths hold sweeping lotus-parasol crowns (upper sunshield whorl at 46 deg + wide lower convective radiator parasol at 68 deg,
 // folding wider still at night/eclipse via `hearths` breath!), so 15-22 m Organ-Hearths have a monumental alien parasol silhouette day AND night!
 const CFAN_MAT=BIO.animMat('godshearth:cfan',{mode:'breath',vertexColors:true,breath:{key:'hearths',shape:'fold',amp:-.42,albedo:.86}});
 if(LIB.pleatskin&&LIB.pleatskin.map)CFAN_MAT.map=LIB.pleatskin.map;
 BIO.def('gh_cfan',climaxFanGeo(7,.54,.82),CFAN_MAT,{label:'Caldera climax hearth (upper sunshield radiator whorl)'});
 BIO.def('gh_cfan_wide',climaxFanGeo(7,.48,1.18),CFAN_MAT,{label:'Caldera climax hearth (sweeping lower convective parasol)'});
 BIO.def('gh_cstalk',flutedHeatPipeGeo(),M.pleatskin,{label:'Caldera climax hearth (heat-pipe stalk)'});
 BIO.def('gh_cfoot',limpetCarapaceGeo(9),M.chalicecap,{label:'Caldera climax hearth (limpet carapace)'});
 BIO.def('gh_cwax',BIO.fung.bladder({swell:.95,neck:.36,pleats:4,seg:8,rings:4,h:1}),M.waxy,{label:'Hearth-wax chandelier bead'});
 BIO.def('gh_hearthring',cuppedRosetteGeo(.22,2),M.hearthring,{label:'Caldera hearth wax-cone rosette'});

 BIO.def('gh_boilbowl',boilCupBowlGeo(),M.chalicecap,{label:'Boil cup (convection bowl)'});
 BIO.def('gh_boillip',climaxFanGeo(5,.44,.88),M.pleatskin,{label:'Boil cup (radiator lip-fan)'});

 BIO.def('gh_shadestem',BIO.fung.stalk({r0:.07,r1:.045,bend:.16,ribs:6,ribA:.08,seg:7,rings:5}),M.pleatskin,{label:'Shade cap (stalk)'});
 const shadeCapGeo=(function(){
  const g=BIO.fung.cap({form:'umbonate',h:.30,seg:16,rings:4,lump:.08,under:'gills',seed:8191});
  tintGeo(g,.92,.94,.91);
  return g;
 })();
 BIO.def('gh_shadecap',shadeCapGeo,M.waxy,{label:'Shade cap (tilted sun-parasol)'});

 BIO.def('gh_emberlily',cuppedRosetteGeo(.26,2),M.embercard,{label:'Solfatara brimstone-lily'});
 BIO.def('gh_brimreed',GEYSER.G.tuft(),M.brimreed,{label:'Brimstone torch-reed'});

 BIO.def('gh_gstalk',flutedHeatPipeGeo(),M.ghostbark,{label:'Opalized dead hearth stalk'});
 BIO.def('gh_gsock',bobbySockGeo(),M.ghostbark,{label:'Opalized bobby-sock geyserite collar'});

 BIO.def('gh_obsidian_crag',obsidianCragGeo(1.1),M.obsidian,{label:'Intracaldera obsidian-pancake coulee crag'});
 BIO.def('gh_tibasalt_rib',obsidianCragGeo(3.7),M.tibasalt,{label:'Ring-fault titanium-basalt outcrop'});
 BIO.def('gh_sulfide_spire',sulfideChimneyGeo(),M.sulfide,{label:'Hydrothermal sulfide & geyserite vent chimney'});
 BIO.def('gh_sulfur_collar',BIO.fung.crust({lobes:8,lobeA:.32,seg:18,rings:3,seed:8199}),M.sulfurcrust,{label:'Crystalline native-sulfur fumarole collar'});

 const SPECIES=GODSHEARTH_FLORA.SPECIES;
 const PLANTS=GODSHEARTH_FLORA.PLANTS;
 const STAGES=GODSHEARTH_FLORA.STAGES;
 const byKey={};SPECIES.forEach(S=>byKey[S.key]=S);

 const PAL={
  ghgentian:C(0xdde6ff),ghcushion:C(0xc4b890),ghrush:C(0x4a6c38),ghbuttercup:C(0xfff4d6),ghthyme:C(0x9a688c),ghmoss:C(0x568836),
  ghlichen:C(0xeecc88),ghprimrose:C(0xf8e2f0),ghclover:C(0x7aa442),ghsamphire:C(0x9e543c),ghwillow:C(0x6e825a),ghfern:C(0x4e7e36),
  ghfescue:C(0xc4ae6a),ghedelweiss:C(0xf4f6f2),ghpuffball:C(0xeae0c8)
 };
 const CARD_FULL={ghgentian:1,ghbuttercup:1,ghprimrose:1,ghedelweiss:1};
 const SUBS=['ghgentian','ghcushion','ghrush','ghbuttercup','ghthyme','ghmoss','ghlichen','ghprimrose','ghclover','ghsamphire','ghwillow','ghfern','ghfescue','ghedelweiss','ghpuffball'];

 // ---------------------------------------------------------------- 1. Kobresia frost-turf & 15 high-caldera meadow species
 function place(o){
  const q=o.q==null?1:o.q,at=o.at||[0,0],R=o.R==null?1250:o.R,cell=o.cell==null?3.2:o.cell,seed=o.seed==null?8150:o.seed,N=Math.ceil(R*2/cell),st={tufts:0,flora:0};
  const GREEN=C(0x627836),OLIVE=C(0x848642),STRAW=C(0xb8a462);
  for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){
   const s=KRAND.stream(KRAND.cell(seed,ix,iz)),x=at[0]-R+(ix+s.next())*cell,z=at[1]-R+(iz+s.next())*cell;
   if(Math.hypot(x-at[0],z-at[1])>R||BIO.mask(x,z)<=0)continue;
   const a=o.accept(x,z);if(a<=0||s.next()>a*q)continue;
   const h=s.range(.20,.44),y=BIO.terrainH(x,z),cure=clamp(KRAND.fbm(x*.012,.5,z*.012,2,8151)*1.4-.35,0,1);
   const c=GREEN.clone().lerp(OLIVE,s.next()).lerp(STRAW,cure*.78);
   BIO.put('gturf',[x,y-.03,z],qEuler((s.next()-.5)*.2,s.next()*TAU,(s.next()-.5)*.2),[h*2.3,h,h*2.3],C(0xffffff).lerp(c,.85));st.tufts++;
   if(s.next()<.26){
    const it=SUBS[Math.floor(s.next()*SUBS.length)%SUBS.length];
    const isCard=!!CARD_FULL[it];
    const sc=isCard?s.range(.34,.72):s.range(.28,.66);
    const col=PAL[it].clone();
    if(!isCard)col.offsetHSL((s.next()-.5)*.04,(s.next()-.5)*.08,(s.next()-.5)*.08);
    const ySc=it==='ghrush'||it==='ghsamphire'?1.35:isCard?1.15:1;
    BIO.put(it,[x+s.range(-.85,.85),y-(isCard?.03:.02),z+s.range(-.85,.85)],qEuler((s.next()-.5)*.12,s.next()*TAU,(s.next()-.5)*.12),[sc,sc*ySc,sc],col);
    st.flora++;
   }
  }
  if(st.tufts)BIO.register({name:'Frost turf and caldera wildflowers on the caldera floor',key:'turf',kit:'godshearth',x:at[0],z:at[1],y:BIO.terrainH(at[0],at[1])-30,r:R,h:80});
  return st;
 }

 // ---------------------------------------------------------------- 2. 5-Stage Climax Caldera Hearth & Alien-Yellowstone Hydrothermal Guild
 function pickStage(u,hotK){
  if(hotK>.65)return u<.08?'seedling':u<.20?'sapling':u<.38?'juvenile':u<.72?'mature':'veteran';
  return u<.14?'seedling':u<.32?'sapling':u<.56?'juvenile':u<.84?'mature':'veteran';
 }

 function growClimaxTree(x,z,y,heat,stg,seed,idx,toward,st){
  const U=salt=>KRAND.unit(KRAND.hash(seed,idx,salt));
  const hotK=smooth(25,58,heat);
  const FOOT_C=C(0x6e5446).lerp(C(0x8c6852),U(1)*.5);
  const STALK_C=C(0xc4d4cc).lerp(C(0x9cb4a8),U(2)*.5);
  const FAN_C=C(0xdce8e2).lerp(C(0xb6ccc2),U(3)*.5);
  const WAX_C=C(0xf8dea0).lerp(C(0xf2b85c),U(4)*.6);

  if(stg==='seedling'){
   const fr=.36+.24*U(5),h=.65+.65*U(6);
   BIO.register({name:'A caldera hearth seedling (thermotropic bud)',key:'calderahearth',kit:'godshearth',x,z,y,r:fr+.3,h:h+.5,tags:{heat,stage:stg}});
   BIO.put('gh_cfoot',[x,y-.04,z],qEuler(0,U(7)*TAU,0),[fr,fr*.85,fr],FOOT_C);
   BIO.put('gh_hearthring',[x,y+.06,z],qEuler(0,U(8)*TAU,0),[fr*1.35,fr*1.1,fr*1.35],C(0xffffff));
   for(let f=0;f<4;f++){const a=f/4*TAU+U(10+f)*.3;BIO.put('gh_cfan',[x,y+fr*.26,z],qEuler(0,-a,0),[h*.52,h*.58,h*.48],FAN_C);st.climaxFans++;}
   st.stages.seedling++;st.climaxTrees++;
   return {x,z,y,H:h,r:fr,heat,stage:stg};
  }

  const isOrgan=stg==='veteran'&&hotK>.32;
  const nPipes=isOrgan?(3+Math.floor(U(9)*3)):1;
  const H=stg==='sapling'?mix(2.6,4.8,U(11)):stg==='juvenile'?mix(5.4,8.8,U(11)):stg==='mature'?mix(9.8,15.8,U(11))*mix(.88,1.12,hotK):mix(14.8,21.4,U(11))*mix(.9,1.12,hotK);
  const fr=stg==='sapling'?mix(.55,.85,U(12)):stg==='juvenile'?mix(.95,1.45,U(12)):stg==='mature'?mix(1.55,2.45,U(12)):mix(2.45,3.55,U(12));
  const spKey=isOrgan?'siphonorgan':'calderahearth';
  BIO.register({name:isOrgan?'A cathedral organ-hearth (multi-pipe veteran climax elder)':'A caldera climax hearth ('+stg+')',key:spKey,kit:'godshearth',x,z,y,r:fr+.6,h:H+2.5,tags:{heat,stage:stg}});
  BIO.put('gh_cfoot',[x,y-.06,z],qEuler(0,U(13)*TAU,0),[fr,fr*.78,fr],FOOT_C);
  if(stg==='mature'||stg==='veteran'){
   BIO.put('gh_hearthring',[x,y+fr*.18,z],qEuler(0,U(14)*TAU,0),[fr*1.05,fr*.75,fr*1.05],C(0xffffff));
  }

  for(let p=0;p<nPipes;p++){
   const pa=p/nPipes*TAU+U(20)*TAU,pr=p===0?(nPipes>1?fr*.16:0):fr*mix(.28,.46,U(21+p));
   const px=x+Math.cos(pa)*pr,pz=z+Math.sin(pa)*pr,py=BIO.terrainH(px,pz);
   const pH=p===0?H:H*mix(.68,.92,U(30+p));
   const pSc=stg==='sapling'?1.15:stg==='juvenile'?1.55:stg==='mature'?2.15:(p===0?2.75:2.05);
   const leanAmt=(.10+.13*U(40+p))*(p===0?1:1.25);
   const tw=toward||{az:0,alt:52};
   const lq=BIO.leanQ?BIO.leanQ(leanAmt,{toward:{az:tw.az+(p?(p%2?18:-18):0),alt:tw.alt},u:U(50+p)}):[0,0,0,1];
   const Q=new T3.Quaternion(lq[0],lq[1],lq[2],lq[3]);
   BIO.put('gh_cstalk',[px,py-.05,pz],Q,[pSc,pH,pSc],STALK_C);

   const tip=new T3.Vector3(0,pH-.05,0).applyQuaternion(Q);
   const tx=px+tip.x,ty=py+tip.y,tz=pz+tip.z;
   const nFans=stg==='sapling'?6:stg==='juvenile'?9:stg==='mature'?13:(p===0?15:10);
   const fanL=stg==='sapling'?mix(.85,1.25,U(60+p)):stg==='juvenile'?mix(1.35,1.95,U(60+p)):stg==='mature'?mix(2.15,3.05,U(60+p)):mix(2.55,3.45,U(60+p))*(p===0?1:.82);
   const nTiers=stg==='sapling'?1:stg==='juvenile'?2:(p===0&&isOrgan?3:2);

   for(let ti=0;ti<nTiers;ti++){
    const fCount=Math.max(5,Math.round(nFans/(ti===0?1.15:ti===1?1.45:1.85)));
    const yDrop=ti*fanL*.34;
    const tPt=new T3.Vector3(0,Math.max(.5,pH-.05-yDrop),0).applyQuaternion(Q);
    const cx=px+tPt.x,cy=py+tPt.y,cz=pz+tPt.z;
    const lSc=fanL*(ti===0?1.08:1-.12*ti);
    const fanItem=ti===0&&nTiers>1?'gh_cfan_wide':'gh_cfan';
    const tierCol=ti===0&&nTiers>1?C(0x98b4a8).lerp(C(0xd8b48c),U(110+ti)*.35):FAN_C;
    for(let f=0;f<fCount;f++){
     const fa=f/fCount*TAU+ti*.42+U(80+p*17+f)*.16;
     BIO.put(fanItem,[cx,cy,cz],qEuler(0,-fa,0),[lSc,lSc,lSc*mix(.92,1.22,U(120+f))],tierCol);
     st.climaxFans++;
    }
   }

   /* Golden hearth-wax tallow stalactites & beads along mature/veteran heat-pipes */
   if(stg!=='sapling'&&U(150+p)<(isOrgan?.88:.62)){
    const nw=2+Math.floor(U(160+p)*(isOrgan?5:3));
    for(let b=0;b<nw;b++){
     const vf=mix(.26,.84,U(170+p*9+b)),wp=new T3.Vector3(0,pH*vf,0).applyQuaternion(Q);
     const wa=U(190+p*9+b)*TAU,wr=.08+.07*U(210+b)*(isOrgan?1.35:1);
     BIO.put('gh_cwax',[px+wp.x+Math.cos(wa)*pSc*.10,py+wp.y,pz+wp.z+Math.sin(wa)*pSc*.10],null,[wr,wr*1.65,wr],WAX_C);
     st.climaxWax++;
    }
   }
  }
  st.stages[stg]++;st.climaxTrees++;
  if(isOrgan)st.siphonOrgans++;
  return {x,z,y,H,r:fr,heat,stage:stg};
 }

 function placeClimax(o){
  o=o||{};
  const q=o.q==null?1:o.q,seed=o.seed==null?8200:o.seed,heatFn=o.heat||(()=>7),mask=o.mask||(()=>1);
  const waterFn=o.water||(()=>-1e9),at=o.at||[0,0],R=o.R==null?1200:o.R;
  const st={
   climaxTrees:0,siphonOrgans:0,climaxFans:0,climaxWax:0,
   boilCups:0,shadeCaps:0,brimstoneLilies:0,bobbySocks:0,
   obsidianCrags:0,sulfideSpires:0,
   stages:{seedling:0,sapling:0,juvenile:0,mature:0,veteran:0},
   trees:[]
  };

  // A. 5-Stage Climax Caldera Hearths & Multi-Pipe Cathedral Organ-Hearths on 25..60 degC thermal ground
  const cell=o.treeCell==null?11.5:o.treeCell,N=Math.ceil(R*2/cell),placed=[];
  let idx=0;
  for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){
   const s=KRAND.stream(KRAND.cell(seed+11,ix,iz));
   const x=at[0]-R+(ix+s.next())*cell,z=at[1]-R+(iz+s.next())*cell;
   if(Math.hypot(x-at[0],z-at[1])>R||mask(x,z)<=0)continue;
   const t=heatFn(x,z);
   if(t<25.2||t>59.8)continue;
   const y=BIO.terrainH(x,z);
   if(waterFn(x,z)>y-.15)continue;
   const hotK=smooth(25,52,t);
   if(s.next()>(.36+.48*hotK)*q*(o.density==null?1:o.density))continue;
   const minSep=mix(9.5,5.6,hotK);
   if(placed.some(P=>Math.hypot(P.x-x,P.z-z)<minSep))continue;
   const stg=pickStage(s.next(),hotK);
   const rec=growClimaxTree(x,z,y,t,stg,seed+31,idx++,o.toward,st);
   placed.push(rec);st.trees.push(rec);

   /* Conspecific seed-parent dispersal halo (seedling/sapling) around mature & veteran elders */
   if((stg==='mature'||stg==='veteran')&&s.next()<(stg==='veteran'?.72:.45)){
    const nKids=stg==='veteran'&&s.next()<.55?2:1;
    for(let ki=0;ki<nKids;ki++){
     const ka=s.next()*TAU,kd=rec.r+2.2+s.next()*3.8,kx=x+Math.cos(ka)*kd,kz=z+Math.sin(ka)*kd;
     if(Math.hypot(kx-at[0],kz-at[1])>R||mask(kx,kz)<=0)continue;
     const kt=heatFn(kx,kz),ky=BIO.terrainH(kx,kz);
     if(kt<25.2||kt>59.8||waterFn(kx,kz)>ky-.15)continue;
     const kstg=s.next()<.58?'seedling':'sapling';
     const krec=growClimaxTree(kx,kz,ky,kt,kstg,seed+79,idx++,o.toward,st);
     st.trees.push(krec);
    }
   }

   /* Symbiotic Shade-Cap parasols (`16..40 degC` mixed ring or foot margin, tilting sunward to shade the warm limpet foot) */
   if(t<44&&s.next()<.62){
    const nCaps=1+Math.floor(s.next()*3);
    for(let ci=0;ci<nCaps;ci++){
     const ca=s.next()*TAU,cd=rec.r+.45+s.next()*1.35,cx=x+Math.cos(ca)*cd,cz=z+Math.sin(ca)*cd;
     if(mask(cx,cz)<=0)continue;
     const cy=BIO.terrainH(cx,cz);if(waterFn(cx,cz)>cy-.1)continue;
     const ch=.45+1.15*s.next(),cr=ch*(.55+.25*s.next());
     const tiltQ=qEuler(.24+.16*s.next(),ca,0);
     BIO.put('gh_shadestem',[cx,cy-.04,cz],qEuler(.08,ca,0),[ch*.85,ch,ch*.85],C(0xd4dcd6));
     BIO.put('gh_shadecap',[cx,cy+ch*.94,cz],tiltQ,[cr,cr*.85,cr],C(0xeeece4).lerp(C(0xc8d8d0),s.next()*.5));
     st.shadeCaps++;
    }
   }
  }
  if(st.shadeCaps)BIO.register({name:'Symbiotic shade-cap parasols shading hearth feet in the mixed ring',key:'shadecap',kit:'godshearth',x:at[0],z:at[1],y:BIO.terrainH(at[0],at[1])-15,r:R,h:50});

  // B. Thermosynthetic Boil Cups (`kettle`, 40-80 degC hot-pool rims & rimstone terrace lips, clustered reef-chalice colonies across 5 size classes)
  const putBoilCup=(bx,bz,by,sc,seedB,kB)=>{
   const u1=KRAND.unit(KRAND.hash(seedB,kB,1)),u2=KRAND.unit(KRAND.hash(seedB,kB,2));
   const col=C(0xe29a68).lerp(C(0xc8dcd2),u1*.55);
   BIO.put('gh_boilbowl',[bx,by-.05*sc,bz],qEuler((u1-.5)*.08,u2*TAU,(u2-.5)*.08),[sc*1.25,sc*(.85+.28*u1),sc*1.25],col);
   const nLip=5+Math.floor(u1*4);
   for(let f=0;f<nLip;f++){
    const fa=f/nLip*TAU+u2*TAU,fsc=sc*(.56+.24*KRAND.unit(KRAND.hash(seedB,kB,10+f)));
    BIO.put('gh_boillip',[bx+Math.cos(fa)*sc*.52,by+sc*.38,bz+Math.sin(fa)*sc*.52],qEuler(0,-fa,0),[fsc,fsc,fsc],C(0x9ab2a8).lerp(C(0xe8c488),u1*.4));
   }
   st.boilCups++;
  };

  const springs=o.springs||[];
  springs.forEach((sp,si)=>{
   const nCup=Math.max(6,Math.min(30,Math.round(sp.r*1.45*q)));
   for(let k=0;k<nCup;k++){
    const u0=KRAND.unit(KRAND.hash(seed+211,si*97+k,1)),u1=KRAND.unit(KRAND.hash(seed+211,si*97+k,2));
    if(u0>.76)continue;
    const a=k/nCup*TAU+(u1-.5)*.22,rr=sp.r*(.99+.15*KRAND.unit(KRAND.hash(seed+211,si*97+k,3)));
    const bx=sp.x+Math.cos(a)*rr,bz=sp.z+Math.sin(a)*rr;
    if(BIO.mask(bx,bz)<=0)continue;
    const by=Math.max(sp.level-.06,BIO.terrainH(bx,bz));
    const sc=.52+1.05*Math.pow(KRAND.unit(KRAND.hash(seed+211,si*97+k,4)),1.2);
    putBoilCup(bx,bz,by,sc,seed+223,si*97+k);
    if(u0<.34){
     const ba=a+.18,bx2=bx+Math.cos(ba)*sc*.85,bz2=bz+Math.sin(ba)*sc*.85;
     putBoilCup(bx2,bz2,Math.max(sp.level-.06,BIO.terrainH(bx2,bz2)),sc*.58,seed+229,si*97+k);
    }
   }
   if(nCup>0)BIO.register({name:'Boil cups rooted in '+sp.name+'\'s convecting rim',key:'boilcup',kit:'godshearth',x:sp.x,z:sp.z,y:sp.level-2,r:sp.r*1.35+3,h:6});
  });

  if(o.terraceBasins){
   o.terraceBasins.forEach((b,bi)=>{
    const poly=b.poly||[];if(!poly.length)return;
    const step=Math.max(3,Math.floor(poly.length/8));
    for(let k=0;k<poly.length;k+=step){
     const u=KRAND.unit(KRAND.hash(seed+307,bi*41+k,1));if(u>.62)continue;
     const pt=poly[k],bx=pt[0],bz=pt[1];
     const sc=.46+.74*KRAND.unit(KRAND.hash(seed+307,bi*41+k,2));
     putBoilCup(bx,bz,b.y+.03,sc,seed+313,bi*41+k);
    }
   });
   if(o.terraceBasins.length)BIO.register({name:'Boil cups along the warm rimstone terrace lips',key:'boilcup',kit:'godshearth',x:o.terraceBasins[0].poly[0][0],z:o.terraceBasins[0].poly[0][1],y:0,r:85,h:16});
  }

  // C. Solfatara Brimstone-Lilies & Torch-Reeds (`14..48 degC` warm sinter run-off, acid margins, and warm lake beach)
  const bCell=7.5,NB=Math.ceil(R*2/bCell);
  for(let iz=0;iz<NB;iz++)for(let ix=0;ix<NB;ix++){
   const s=KRAND.stream(KRAND.cell(seed+401,ix,iz));
   const x=at[0]-R+(ix+s.next())*bCell,z=at[1]-R+(iz+s.next())*bCell;
   if(Math.hypot(x-at[0],z-at[1])>R||BIO.mask(x,z)<=0)continue;
   const g=typeof GEYSER!=='undefined'&&GEYSER.at?GEYSER.at(x,z):{T:7,film:0,acid:0,spring:0};
   if(g.spring>0)continue;
   const gT=g.T==null?7:g.T,gFilm=g.film==null?0:g.film,gAcid=g.acid==null?0:g.acid;
   const t=Math.max(gT,heatFn(x,z)),y=BIO.terrainH(x,z);
   if(waterFn(x,z)>y-.08)continue;
   const warmZone=smooth(13,20,t)*smooth(52,38,t),acidEdge=smooth(.04,.24,gAcid)*(1-smooth(.55,.85,gAcid));
   const w=Math.max(warmZone*.55,Math.max(gFilm*.85,acidEdge*.75));
   if(w<.08||s.next()>w*.48*q)continue;
   const sc=.46+.74*s.next();
   BIO.put('gh_emberlily',[x,y-.01,z],qEuler((s.next()-.5)*.12,s.next()*TAU,(s.next()-.5)*.12),[sc,sc*.9,sc],C(0xffffff));
   if(s.next()<.65){
    const rh=.68+.98*s.next();
    BIO.put('gh_brimreed',[x+s.range(-.45,.45),y-.03,z+s.range(-.45,.45)],qEuler((s.next()-.5)*.08,s.next()*TAU,(s.next()-.5)*.08),[rh*.78,rh,rh*.78],C(0xffffff));
   }
   st.brimstoneLilies++;
  }
  if(st.brimstoneLilies)BIO.register({name:'Solfatara brimstone-lilies and torch-reeds along warm mineral margins',key:'brimstonelily',kit:'godshearth',x:at[0],z:at[1],y:BIO.terrainH(at[0],at[1])-20,r:R,h:60});

  // D. Opalized "Bobby-Sock" Ghost-Hearth Rings (`deadCenters`: [{x, z, r0, r1, n}])
  (o.deadCenters||[]).forEach((dc,di)=>{
   const nG=Math.round((dc.n==null?46:dc.n)*q);
   for(let i=0;i<nG;i++){
    const u1=KRAND.unit(KRAND.hash(seed+509,di*131+i,1)),u2=KRAND.unit(KRAND.hash(seed+509,di*131+i,2)),u3=KRAND.unit(KRAND.hash(seed+509,di*131+i,3));
    const ring=Math.floor(u1*3),rr=mix(dc.r0,dc.r1,(ring+u2)/3),a=u3*TAU;
    const gx=dc.x+Math.cos(a)*rr,gz=dc.z+Math.sin(a)*rr;
    if(BIO.mask(gx,gz)<=0)continue;
    const gy=BIO.terrainH(gx,gz);if(waterFn(gx,gz)>gy-.05)continue;
    const snapped=KRAND.unit(KRAND.hash(seed+509,di*131+i,4))<.34;
    const H=(snapped?mix(1.8,4.6,u2):mix(5.5,12.8,u2));
    const sockH=mix(.85,2.15,u1),sockR=mix(1.25,2.25,u3);
    const tiltQ=qEuler((u1-.5)*.18,a,(u2-.5)*.18);
    BIO.put('gh_gsock',[gx,gy-.04,gz],qEuler(0,u3*TAU,0),[sockR,sockH,sockR],C(0xf4efe4).lerp(C(0xd8c49c),u1*.45));
    BIO.put('gh_gstalk',[gx,gy-.05,gz],tiltQ,[sockR*.92,H,sockR*.92],C(0xece8de).lerp(C(0xc8c2b4),u2*.4));
    if(snapped){
     const fa=a+(u1-.5)*1.4,fLen=mix(3.2,6.4,u3),fx=gx+Math.cos(fa)*(sockR*.6+.6),fz=gz+Math.sin(fa)*(sockR*.6+.6),fy=BIO.terrainH(fx,fz);
     if(waterFn(fx,fz)<=fy-.05){
      BIO.put('gh_gstalk',[fx,fy+.22,fz],qEuler(Math.PI*.485,fa,(u2-.5)*.16),[sockR*.74,fLen,sockR*.74],C(0xe6e0d2).lerp(C(0xc4b89e),u1*.5));
     }
    }
    st.bobbySocks++;
   }
   BIO.register({name:'Opalized bobby-sock ghost-hearth walk rings',key:'bobbysock',kit:'godshearth',x:dc.x,z:dc.z,y:BIO.terrainH(dc.x,dc.z)-2,r:dc.r1+6,h:18});
  });

  // E. Intracaldera Obsidian-Pancake Coulee Outcrops & Hydrothermal Sulfide/Sulfur Vent Chimneys
  (o.obsidianZones||[]).forEach((oz,oi)=>{
   const nC=oz.n==null?18:oz.n,w0=oz.w0==null?8.0:oz.w0,w1=oz.w1==null?22.0:oz.w1,hMul=oz.hMul==null?.32:oz.hMul;
   for(let i=0;i<nC;i++){
    const u1=KRAND.unit(KRAND.hash(seed+613,oi*83+i,1)),u2=KRAND.unit(KRAND.hash(seed+613,oi*83+i,2)),u3=KRAND.unit(KRAND.hash(seed+613,oi*83+i,3));
    const a=u1*TAU,d=oz.r*Math.sqrt(u2);
    const ox=oz.x+Math.cos(a)*d,oz2=oz.z+Math.sin(a)*d*(oz.e==null?1:oz.e);
    if(BIO.mask(ox,oz2)<=0)continue;
    const oy=BIO.terrainH(ox,oz2);if(waterFn(ox,oz2)>oy-.2)continue;
    const w=mix(w0,w1,u3),h=w*hMul*mix(.7,1.35,KRAND.unit(KRAND.hash(seed+613,oi*83+i,4)));
    const it=oz.kind==='tibasalt'?'gh_tibasalt_rib':'gh_obsidian_crag';
    BIO.put(it,[ox,oy-.30*h,oz2],qEuler((u1-.5)*.07,u2*TAU,(u3-.5)*.07),[w,h,w*mix(.76,1.28,u1)],C(0xffffff));
    st.obsidianCrags++;
   }
   BIO.register({name:oz.name||'Intracaldera obsidian-pancake coulee dome',x:oz.x,z:oz.z,y:BIO.terrainH(oz.x,oz.z)-4,r:oz.r+14,h:32});
  });

  (o.fumaroles||[]).forEach((fm,fi)=>{
   const u1=KRAND.unit(KRAND.hash(seed+719,fi,1)),u2=KRAND.unit(KRAND.hash(seed+719,fi,2));
   const fy=BIO.terrainH(fm.x,fm.z);
   const cr=1.4+2.2*u1,sh=1.3+3.2*u2;
   BIO.put('gh_sulfur_collar',[fm.x,fy+.03,fm.z],qEuler(0,u1*TAU,0),[cr,.24+u2*.18,cr],C(0xfff08a));
   if(u2>.62){
    const rw=.85+1.35*u1;
    BIO.put('gh_sulfide_spire',[fm.x,fy-.12,fm.z],qEuler((u1-.5)*.08,u2*TAU,(u2-.5)*.08),[rw,sh,rw],C(0xffffff));
    st.sulfideSpires++;
   }
  });

  return st;
 }

 return BIO.kitEnd({
  SPECIES,PLANTS,STAGES,byKey,place,placeClimax,
  plantOfItem:it=>{
   for(const k in PLANTS)if(PLANTS[k].items.indexOf(it)>=0)return PLANTS[k];
   for(let i=0;i<SPECIES.length;i++)if(SPECIES[i].items.indexOf(it)>=0)return SPECIES[i];
   return null;
  }
 });
})();
