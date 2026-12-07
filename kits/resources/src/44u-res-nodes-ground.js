// prefix: res
// ================================================================= THE MINED GOODS' NODES (3): peat, quartz sand, alabaster, bitumen
// Purely natural, unworked surficial and evaporite geological formations (zero turf rickles, wooden washing troughs, A-frame
// sawn panes, or square spade cuts):
//   peat       (v=0 blanket-bog sphagnum hag & humic pool, v=1 lowland sedge-fen peat terrace)
//   silica     (v=0 white silica-sand blowout crescent, v=1 tepui orthoquartzite grus apron, v=2 blast-rim trinitite melt glass)
//   alabaster  (v=0 karstic gypsum-alabaster rounded domes, v=1 banded onyx-alabaster cave-rim flowstone)
//   bitumen    (v=0 ropy viscous folded pitch-lake sheet, v=1 conchoidal jet-black gilsonite fault-dyke)
RES_LOOK.peat={vein:[0x3c2c20,0x2e2218,0x4c3828],lump:0x241a14,pile:0x5a4632,water:0x181410,bog:0x8c964c};
RES_LOOK.silica={vein:[0xf6f4ee,0xece8de,0xfcfaf6],lump:0xdcd8d0,pile:0xf2eee6,glass:[0xc4d8be,0xd6e4ce]};
RES_LOOK.alabaster={vein:[0xf4eee2,0xeadec8,0xf8f2e8],lump:0xf2e8d6,pile:0xe2d8c6,onyx:[0xdca458,0xeed4a2,0xc8883c]};
RES_LOOK.bitumen={vein:[0x1c1a18,0x282420,0x322e28],lump:0x121110,pile:0x38342e,water:0x3e484a};

function resPeat(S,rich,v){
 const L=RES_LOOK.peat,pk=resK('peat','earth'),bp=resK('bpeat','earth'),bk=resK('bog','earth'),wk=resK('petrified','wood');
 if(v===1){
  /* Lowland waterlogged black sedge-fen peat terrace & dark tannin seepage channels */
  resApron(bp,0,0,.74*S,.66*S,.042*S,resC(bp,L.lump));
  psurf('water',(u,vv)=>{const t=(u-.5)*1.2*S;return [t,.026*S,.1*S+Math.sin(u*TAU)*.08*S+(vv-.5)*.28*S];},14,3,L.water,{up:true});
  const nt=5+rich*3;
  for(let i=0;i<nt;i++){
   const a=i/nt*TAU+rr(-.2,.2),r=rr(.2,.52)*S;
   resTor(bp,Math.cos(a)*r,.01*S,Math.sin(a)*r,.2*S,(.08+.02*rich)*S,.16*S,resC(bp,L.vein[1]),{det:2,cleave:1,gnarl:.26});
   resTor(bk,Math.cos(a)*r,(.06+.015*rich)*S,Math.sin(a)*r,.16*S,.055*S,.13*S,MAT.bog?0xa4b468:L.bog,{det:1,cleave:0,gnarl:.22});
  }
  return;
 }
 /* v=0: Natural wind/water-eroded blanket-bog sphagnum hag overhanging a mirror-dark humic pool with bog-oak roots */
 resApron(pk,0,0,.74*S,.64*S,.045*S,resC(pk,L.vein[0]));
 W(0,0,0,rr(-.3,.3),()=>{
  const H=(.14+.03*rich)*S;
  resStrataLedge(pk,0,.01*S,-.12*S,S*1.04,H,.36*S,resC(pk,L.vein[0]),{cleave:2,strata:.7,gnarl:.28});
  resStrataLedge(bk,0,H*.78,-.15*S,S*1.02,H*.52,.38*S,MAT.bog?0xb4c274:L.bog,{seam:true,cleave:0,gnarl:.24,flatTop:.5});
  psurf('water',(u,vv)=>{const a=u*TAU;return [Math.cos(a)*(.36+.05*rich)*S*vv,.026*S,.2*S+Math.sin(a)*(.14+.02*rich)*S*vv];},14,2,L.water,{up:true});
  for(let r=0;r<2+rich;r++){
   const rx=(r-(1+rich)*.5)*.34*S;
   tube(wk,t=>[rx+t*.06*S,H*(.55-t*.48),-.02*S+t*.18*S],t=>[(.026-.008*t)*S,(.022-.006*t)*S],5,5,resC(wk,0x3c2c1e),{caps:true});
  }
 });
}

function resSilica(S,rich,v){
 const L=RES_LOOK.silica,sk=resK('qsand','sand'),tk=resK('tepui','stone'),gk=resK('trinitite','stone');
 if(v===1){
  /* Disaggregating pale tepui orthoquartzite ledges shedding drifts of pure crystal grus */
  resApron(sk,0,0,.74*S,.64*S,.065*S,resC(sk,L.vein[0]));
  W(0,0,0,rr(-.3,.3),()=>{
   for(let b=0;b<2+rich;b++){
    resStrataLedge(tk,0,.02*S+b*.085*S,-b*.12*S-.06*S,S*(.96-b*.15),(.11+.02*rich)*S,.28*S,resC(tk,L.vein[b%2]),{strata:.8,cleave:4,flatTop:.65});
   }
  });
  resTalus(tk,S,5+rich*5,[resC(tk,L.vein[0]),resC(sk,L.vein[2])],{rMin:.34,rMax:.68});
  return;
 }
 if(v===2){
  /* Vitrified blast-rim silica melt-glass (trinitite) ridges & shattered white quartz sand */
  resApron(sk,0,0,.72*S,.62*S,.05*S,resC(sk,L.vein[1]));
  const nr=4+rich*3;
  for(let i=0;i<nr;i++){
   const a=i/nr*TAU+rr(-.2,.2),r=i===0?0:rr(.18,.48)*S;
   WX(Math.cos(a)*r,.015*S,Math.sin(a)*r,a,rr(-.25,.25),rr(-.2,.2),()=>{
    resTor(gk,0,0,0,.2*S,(.14+.035*rich)*S*rr(.8,1.15),.14*S,resC(gk,L.glass[i%2]),{det:2,cleave:5,faceted:true});
   });
  }
  resCrystalCluster('glass',0,.04*S,0,4+rich*3,(.08+.02*rich)*S,L.glass,{blade:true,spread:.72});
  return;
 }
 /* v=0: Wind-sculpted dazzling white silica-sand blowout crescent over friable white sandstone */
 resApron(sk,0,0,.76*S,.66*S,.055*S,resC(sk,L.vein[1]));
 W(0,0,0,rr(-.35,.35),()=>{
  /* Crescentic barchan/blowout sand ridge */
  psurf(sk,(u,vv)=>{
   const a=(u-.5)*PI*1.28,rBase=(.34+.18*vv)*S;
   const crest=Math.sin(vv*PI)*Math.cos((u-.5)*PI)*.22*S*(1+rich*.22);
   return [Math.sin(a)*rBase,.016*S+crest,-Math.cos(a)*rBase*.72+.08*S];
  },18,6,resC(sk,L.vein[2]),{up:true});
  resStrataLedge(sk,0,.02*S,-.18*S,S*.76,(.1+.02*rich)*S,.22*S,resC(sk,L.vein[0]),{cleave:2,strata:.6});
 });
 resTalus('stone',S,4+rich*4,[0xf6f4ee,0xe8e4dc],{round:true,rMin:.28,rMax:.64});
}

function resAlabaster(S,rich,v){
 const L=RES_LOOK.alabaster,ak=resK('alabaster','bone'),ok=resK('onyx','bone');
 if(v===1){
  /* Cascading amber-and-ivory banded onyx-alabaster cave-rim flowstone draperies & bosses */
  resApron(ok,0,0,.7*S,.62*S,.05*S,resC(ok,L.pile));
  const nb=4+rich*3;
  for(let i=0;i<nb;i++){
   const a=i/nb*TAU+rr(-.2,.2),r=i===0?0:rr(.16,.44)*S,h=(i<2?.34:.22)*S*(1+rich*.16);
   resTor(ok,Math.cos(a)*r,0,Math.sin(a)*r,.22*S,h,.2*S,resC(ok,L.onyx[i%3]),{det:2,cleave:0,strata:.75,gnarl:.18});
  }
  resCrystalCluster('glass',0,.06*S,.14*S,3+rich*2,(.08+.02*rich)*S,[0xf6e2ba],{sides:6,spread:.45,tipFrac:.18});
  return;
 }
 /* v=0: Water-sculpted translucent honey-cream & snow-white karstic alabaster domes (zero wooden frames!) */
 resApron(ak,0,0,.72*S,.62*S,.05*S,resC(ak,L.pile));
 const nd=4+rich*2;
 for(let i=0;i<nd;i++){
  const a=i/nd*TAU+rr(-.25,.25),r=i===0?0:rr(.18,.46)*S;
  const rx=(i===0?.32:.22)*S,ry=(i===0?.28:.18)*S*(1+rich*.18);
  resTor(ak,Math.cos(a)*r,0,Math.sin(a)*r,rx,ry,rx*.88,resC(ak,L.vein[i%3]),{det:2,cleave:1,smooth:true,sheet:.65,gnarl:.16,ry:rr(0,TAU)});
 }
 resTalus(ak,S,5+rich*4,[resC(ak,L.lump),resC(ak,L.vein[0])],{round:true,rMin:.38,rMax:.68});
}

function resBitumen(S,rich,v){
 const L=RES_LOOK.bitumen,tk=resK('tar','earth'),ck=resK('coal','stone');
 if(v===1){
  /* Conchoidal mirror-glossy jet-black solid gilsonite / asphaltite fault-dyke protruding from marl */
  resApron('earth',0,0,.7*S,.6*S,.048*S,0x7c7468);
  const strike=rr(0,PI),nb=4+rich*2;
  for(let i=0;i<nb;i++){
   const t=i/(nb-1)-.5,x=Math.cos(strike)*t*S*.64,z=Math.sin(strike)*t*S*.64;
   WX(x,0,z,strike+rr(-.12,.12),rr(-.08,.08),rr(-.14,.14),()=>{
    resTor('earth',0,0,-.1*S,.22*S,.12*S,.18*S,0x746c60,{det:1,cleave:2});
    resTor(ck,0,.01*S,0,.16*S,(.28-Math.abs(t)*.16)*S*(1+rich*.18),.14*S,resC(ck,L.lump),{det:2,cleave:5,faceted:true,gnarl:.2});
   });
  }
  resTalus(ck,S,5+rich*5,[resC(ck,L.lump),0x6e665a],{rMin:.36,rMax:.68});
  return;
 }
 /* v=0: Viscous ropy pahoehoe-folded natural pitch-lake sheet with rainwater hollows & gas blisters */
 resApron(tk,0,0,.76*S,.68*S,.038*S,resC(tk,L.vein[1]));
 psurf(tk,(u,vv)=>{
  const a=u*TAU,r=.64*S*(1-vv*.94);
  const rope=Math.sin(vv*PI*5+Math.sin(a*3)*.8)*.014*S*(1+rich*.2);
  return [Math.cos(a)*r,.016*S+Math.sin(vv*PI*.5)*.032*S+rope,Math.sin(a)*r*.88];
 },20,6,resC(tk,L.vein[0]),{up:true});
 psurf('water',(u,vv)=>{const a=u*TAU,r=(.18+.04*rich)*S*vv;return [.1*S+Math.cos(a)*r,.046*S,.08*S+Math.sin(a)*r*.75];},12,2,L.water,{up:true});
 resBotryoid(tk,-.12*S,.038*S,-.06*S,.34*S,4+rich*3,[resC(tk,L.lump),resC(tk,L.vein[2])],{S:S,scale:.62});
}

{const node0=resNode;resNode=function(kind,grade,o){const G=RES_ORE.grades[grade],S=G.size,rich=G.rank,v=resVarOf(kind,o);
 if(kind==='peat')return resPeat(S,rich,v);if(kind==='silica')return resSilica(S,rich,v);if(kind==='alabaster')return resAlabaster(S,rich,v);
 if(kind==='bitumen')return resBitumen(S,rich,v);return node0(kind,grade,o);};}
Object.assign(RES_NAME,{peat:'Peat bog',silica:'Quartz sand',alabaster:'Alabaster',bitumen:'Pitch lake'});
Object.assign(RES_H,{peat:.28,silica:.36,alabaster:.48,bitumen:.38});
defBuilding({key:'node-peat-low',seed:6720,...resNodeDef('peat','low')});
defBuilding({key:'node-peat-medium',seed:6721,...resNodeDef('peat','medium')});
defBuilding({key:'node-peat-high',seed:6722,...resNodeDef('peat','high')});
defBuilding({key:'node-silica-low',seed:6730,...resNodeDef('silica','low')});
defBuilding({key:'node-silica-medium',seed:6731,...resNodeDef('silica','medium')});
defBuilding({key:'node-silica-high',seed:6732,...resNodeDef('silica','high')});
defBuilding({key:'node-alabaster-low',seed:6750,...resNodeDef('alabaster','low')});
defBuilding({key:'node-alabaster-medium',seed:6751,...resNodeDef('alabaster','medium')});
defBuilding({key:'node-alabaster-high',seed:6752,...resNodeDef('alabaster','high')});
defBuilding({key:'node-bitumen-low',seed:6760,...resNodeDef('bitumen','low')});
defBuilding({key:'node-bitumen-medium',seed:6761,...resNodeDef('bitumen','medium')});
defBuilding({key:'node-bitumen-high',seed:6762,...resNodeDef('bitumen','high')});
