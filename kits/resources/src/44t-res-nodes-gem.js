// prefix: res
// ================================================================= THE MINED GOODS' NODES (2): rock crystal, opal, diamond, jade, amber
// Purely natural, unworked gem and crystal geological formations on full PBR library maps:
//   quartz   (v=0 milky-quartz druzy reef, v=1 cathedral smoky-quartz pegmatite, v=2 split basalt amethyst geode bed)
//   opal     (v=0 ironstone boulder-opal basalt contact, v=1 opaline geothermal sinter, v=2 opalized fossil-shell limestone)
//   diamond  (v=0 tepui conglomerate paleoplacer, v=1 weathered kimberlite blue-ground pipe, v=2 scoured river-pothole trap)
//   jade     (v=0 alluvial pounamu nephrite river boulders, v=1 serpentinite-contact tectonic nephrite lens)
//   amber    (v=0 eroded glauconitic blue-earth clifflet, v=1 swamp-forest petrified resin bank)
RES_LOOK.quartz={vein:[0xf2f0ea,0xe6e2da,0xf8f6f2],lump:0xeae4ec,pile:0xf4f8fc,amethyst:[0x8848c4,0x9e5ed8,0x6e32a8]};
RES_LOOK.opal={vein:[0x2896dc,0x2ed492,0xf06e28,0x8e4ce0],lump:0xdad6ce,pile:0xe6e0d4,host:[0x945228,0x784220,0x2e2c32]};
RES_LOOK.diamond={vein:[0xdacbc2,0xcab6ac,0xe2d8ce],lump:0xf6faff,pile:0x9c8c7c,garnet:0x961822,diop:0x22a858};
RES_LOOK.jade={vein:[0x285232,0x34663e,0x204428],lump:0x4ea458,pile:0x485846,host:[0x1e2c22,0x2a3c2e,0x3c5040]};
RES_LOOK.amber={vein:[0xd4821c,0xc06814,0xe89e28,0xa84214],lump:0x687880,pile:0x58646a,lignite:0x28221e};

function resCrystals(n,s,col){resCrystalCluster('glass',0,0,0,n,s,[col],{sides:6,spread:.58,tipFrac:.28});}

function resQuartz(S,rich,v){
 const L=RES_LOOK.quartz,mq=resK('mquartz','stone'),dk=resK('druze','plain'),sm=resK('smoky','stone'),vb=resK('vbasalt','stone'),gr=resK('granite','stone');
 if(v===1){
  /* Cathedral smoky-quartz & clear rock-crystal diverging prisms on granite pegmatite */
  resApron(gr,0,0,.68*S,.58*S,.05*S,resC(gr,0xa8a096));
  for(let i=0;i<3+rich;i++){
   const a=i/(3+rich)*TAU+rr(-.2,.2),r=rr(.14,.34)*S;
   resTor(gr,Math.cos(a)*r,0,Math.sin(a)*r,.26*S,.16*S,.22*S,resC(gr,0xb4aca0),{det:2,cleave:3,ry:a});
  }
  resCrystalCluster(sm,0,.04*S,0,5+rich*3,(.22+.055*rich)*S,[resC(sm,0x584840),resC(sm,0x6e5c50)],{sides:6,spread:.52,tipFrac:.26,taper:.92});
  resCrystalCluster('glass',.05*S,.05*S,.04*S,4+rich*3,(.18+.045*rich)*S,[0xc8b8a8,L.pile],{sides:6,spread:.62,tipFrac:.28});
  resTalus(mq,S,5+rich*4,[resC(mq,L.vein[0]),resC(sm,0x5a4a42)],{rMin:.36,rMax:.68});
  return;
 }
 if(v===2){
  /* Split vesicular flood-basalt pillows lined with sparkling violet amethyst druze */
  resApron(vb,0,0,.7*S,.62*S,.05*S,resC(vb,0x3c3e44));
  const ng=3+rich*2;
  for(let i=0;i<ng;i++){
   const a=i/ng*TAU+rr(-.2,.2),r=i===0?0:rr(.22,.46)*S,rad=(i===0?.26:.18)*S*(1+rich*.12);
   const gx=Math.cos(a)*r,gz=Math.sin(a)*r;
   W(gx,0,gz,a+PI*.25,()=>{
    resTor(vb,0,0,-.04*S,rad,rad*1.05,rad*.85,resC(vb,0x383a40),{det:2,cleave:2,gnarl:.2});
    resTor(dk,0,rad*.22,.03*S,rad*.76,rad*.68,rad*.52,resC(dk,L.amethyst[i%3]),{det:2,cleave:4,faceted:true});
    resCrystalCluster('glass',0,rad*.3,.08*S,4+rich*2,rad*.52,L.amethyst,{sides:6,spread:.68,tipFrac:.32});
   });
  }
  resTalus(vb,S,4+rich*4,[resC(vb,0x3a3c42),L.amethyst[0]],{rMin:.38,rMax:.68});
  return;
 }
 /* v=0: Stepped milky-quartz reef split open into clear druzy hexagonal crystal pockets */
 resApron(mq,0,0,.68*S,.58*S,.048*S,resC(mq,L.vein[1]));
 const strike=rr(0,PI),nb=4+rich*2;
 for(let i=0;i<nb;i++){
  const t=i/(nb-1)-.5,x=Math.cos(strike)*t*S*.62,z=Math.sin(strike)*t*S*.62;
  const bh=(.38-Math.abs(t)*.26)*S*(1+rich*.12);
  WX(x,0,z,strike+rr(-.2,.2),rr(-.12,.12),rr(-.15,.15),()=>{
   resTor(mq,0,0,0,.23*S,bh,.18*S,resC(mq,L.vein[i%3]),{det:2,cleave:5,faceted:true,strata:.5});
   if(i%2===0||rich>0){
    const side=i%2?1:-1;
    resTor(dk,0,bh*.42,side*.1*S,.13*S,bh*.32,.08*S,resC(dk,L.lump),{det:1,cleave:4,faceted:true});
    WX(0,bh*.45,side*.13*S,0,side*.95,0,()=>resCrystalCluster('glass',0,0,0,4+rich*3,(.08+.022*rich)*S,[L.pile,0xe8f0f6],{sides:6,spread:.55,tipFrac:.28}));
   }
  });
 }
 resCrystalCluster('glass',.12*S,.02*S,.28*S,4+rich*3,(.09+.02*rich)*S,[L.pile],{sides:6,spread:.62});
 resTalus(mq,S,5+rich*5,[resC(mq,L.vein[0]),resC(mq,L.vein[2])],{rMin:.38,rMax:.7});
}

function resOpal(S,rich,v){
 const L=RES_LOOK.opal,om=resK('opalmat','stone'),oi=resK('opalinlay','plain'),os=resK('opalsinter','stone'),am=resK('ammolite','plain'),vb=resK('vbasalt','stone');
 if(v===1){
  /* Opaline geothermal hydrated-silica sinter terrace flashing spectral opal seams */
  resApron(os,0,0,.72*S,.64*S,.05*S,resC(os,L.pile));
  for(let b=0;b<2+rich;b++){
   const r=(.54-b*.13)*S,y=.018*S+b*.07*S;
   resStrataLedge(os,0,y,-b*.08*S,r*1.75,.08*S,r*1.12,resC(os,b%2?0xe8ecee:0xd4dce0),{flatTop:.78,strata:.75,cleave:2});
   resBotryoid(oi,0,y+.05*S,-b*.08*S+r*.38,r*.55,4+rich*3,[resC(oi,L.vein[0]),resC(oi,L.vein[1]),resC(oi,L.vein[3])],{S:S,scale:.62});
  }
  psurf('water',(u,vv)=>{const a=u*TAU,r=(.15+.03*rich)*S*vv;return [Math.cos(a)*r,.04*S+(1+rich)*.048*S,Math.sin(a)*r*.78-.08*S];},14,2,0x64b4bc,{up:true});
  return;
 }
 if(v===2){
  /* Opalized fossil-shell limestone shelf studded with iridescent ammolite & precious opal nodules */
  resApron('stone',0,0,.7*S,.6*S,.048*S,0xc8c0b0);
  W(0,0,0,rr(-.3,.3),()=>{
   for(let b=0;b<2+rich;b++){
    resStrataLedge('stone',0,b*.09*S,-b*.12*S,S*(1.02-b*.14),.12*S,.32*S,0xd4ccb8,{strata:.82,flatTop:.7});
    for(let f=0;f<3+rich*2;f++){
     const fx=rr(-.38,.38)*S*(1-b*.12),q=rr(.035,.065)*S;
     resTor(am,fx,b*.09*S+.08*S,-b*.12*S+.1*S,q*1.4,q*.45,q*1.1,resC(am,L.vein[(b+f)%4]),{det:1,cleave:2,sheet:.8,ry:rr(0,TAU)});
    }
   }
  });
  resTalus('stone',S,4+rich*4,[0xd0c8b4,resC(am,L.vein[0])],{rMin:.36,rMax:.68});
  return;
 }
 /* v=0: Rust ironstone concretions & dark basalt dyke split by precious fire & black opal seams (zero mullock cone!) */
 resOutcrop(S*.94,rich,(i,bw,bh,bd)=>{
  const hostM=i%3===2?vb:om;
  if(hostM===vb)resTor(vb,0,.02*S,0,bw*.94,bh*1.04,bd*.9,resC(vb,L.host[2]),{det:2,cleave:4,faceted:true});
  resTor(oi,0,bh*.44,bd*.52,bw*.72,bh*.16,bd*.28,resC(oi,L.vein[i%4]),{det:1,cleave:4,faceted:true});
  for(let f=0;f<2+rich*2;f++){
   const q=rr(.018,.036)*S;
   resTor('glass',rr(-.32,.32)*bw,bh*rr(.36,.56),bd*.58,q*1.5,q*.75,q*.65,L.vein[(i+f)%4],{det:1,cleave:3,faceted:true});
  }
 },{hostKey:'opalmat',apronKey:'opalmat',apronCol:resC(om,0x8a5430),cleave:2,sheet:.5,col:i=>resC(om,L.host[i%2])});
 resTalus(om,S,5+rich*5,[resC(om,L.host[0]),resC(oi,L.vein[0]),resC(vb,L.host[2])],{round:true,rMin:.38,rMax:.7});
}

function resDiamond(S,rich,v){
 const L=RES_LOOK.diamond,tk=resK('tepui','stone'),pk=resK('peridotite','stone'),sk=resK('serpentinite','stone'),ck=resK('cobble','stone');
 if(v===1){
  /* Weathered kimberlite blue-ground diatreme breccia with xenoliths, chrome-diopside & pyrope garnets */
  resApron(sk,0,0,.72*S,.64*S,.055*S,resC(sk,0x485e58));
  const nb=4+rich*2;
  for(let i=0;i<nb;i++){
   const a=i/nb*TAU+rr(-.25,.25),r=i===0?0:rr(.2,.46)*S,h=(i===0?.34:.22)*S*(1+rich*.16);
   resTor(i%2?pk:sk,Math.cos(a)*r,0,Math.sin(a)*r,.24*S,h,.21*S,resC(i%2?pk:sk,i%2?0x465852:0x586c60),{det:2,cleave:3,gnarl:.32});
  }
  resBotryoid('glass',0,.06*S,0,.44*S,4+rich*4,[L.garnet,L.diop],{S:S,scale:.55});
  resCrystalCluster('glass',.06*S,.12*S,.08*S,2+rich*2,(.042+.014*rich)*S,[L.lump],{sides:4,spread:.7,tipFrac:.5});
  resTalus(pk,S,5+rich*5,[resC(pk,0x4a5c54),L.garnet],{rMin:.36,rMax:.68});
  return;
 }
 if(v===2){
  /* Scoured bedrock river pothole concentrating heavy gravel, crimson garnets & diamond octahedra */
  resPlacerBar(S,rich,{payMat:'glass',payCols:[L.lump,L.garnet,L.garnet],payFacet:true,rockKey:'tepui'});
  return;
 }
 /* v=0: Eroded tepui quartzite puddingstone conglomerate bench (zero wooden rocker cradle!) */
 resApron(ck,0,0,.72*S,.62*S,.05*S,resC(ck,L.pile));
 W(0,0,0,rr(-.3,.3),()=>{
  const steps=2+rich;
  for(let s=0;s<steps;s++){
   const h=(.11+.022*rich)*S,y=s*h*.86,z=-.08*S-s*.14*S,sw=S*(1.04-s*.14);
   resStrataLedge(tk,0,y,z,sw,h*1.06,.32*S,resC(tk,L.vein[s%3]),{strata:.75,flatTop:.66});
   resTalus(ck,sw*.5,5+rich*3,[0xa8a094,0x787068,0xcac2b2],{round:true,rMin:.1,rMax:.75,y:y+h*.55,cz:z+.1*S,scale:.55});
  }
  /* Natural gravel lag pocket at toe with pyrope garnets & diamond octahedra */
  resBotryoid('glass',0,.035*S,.22*S,.36*S,4+rich*4,[L.garnet],{S:S,scale:.48});
  for(let d=0;d<2+rich*2;d++){
   const q=(.022+.008*rich)*S;
   resColumn('glass',rr(-.28,.28)*S,.038*S,.22*S+rr(-.1,.1)*S,q,q*1.35,4,L.lump,{tip:q*.65,taper:.95,ry:rr(0,TAU),rx:rr(-.3,.3)});
  }
 });
 resTalus(tk,S,5+rich*4,[resC(tk,L.vein[0]),resC(ck,L.pile)],{round:true,rMin:.38,rMax:.7});
}

function resJade(S,rich,v){
 const L=RES_LOOK.jade,nk=resK('nephrite','bone'),sk=resK('serpentinite','stone'),ck=resK('cobble','stone');
 if(v===1){
  /* Sheared serpentinite-contact crag with white talc-magnesite slickensides & translucent nephrite lenses */
  resOutcrop(S*.9,rich,(i,bw,bh,bd)=>{
   resTor('bone',0,bh*.52,bd*.46,bw*.72,bh*.12,bd*.22,0xdfe4d8,{det:1,cleave:4,sheet:.7});
   resTor(nk,rr(-.12,.12)*bw,bh*.38,-bd*.48,bw*.58,bh*.32,bd*.32,resC(nk,L.lump),{det:2,cleave:2,gnarl:.18});
  },{hostKey:'serpentinite',apronKey:'serpentinite',apronCol:resC(sk,L.pile),cleave:3,strata:.5,col:i=>resC(sk,L.host[i%3])});
  resTalus(nk,S,5+rich*5,[resC(nk,L.lump),resC(sk,L.host[0])],{round:false,rMin:.36,rMax:.68});
  return;
 }
 /* v=0: Clear mountain cobble stream with water-polished pounamu nephrite boulders & russet weathering cortex (zero sawn flat cuts!) */
 resApron(ck,0,0,.72*S,.64*S,.05*S,resC(ck,0x6e746a));
 W(0,0,0,rr(-.3,.3),()=>{
  resStrataLedge(sk,0,.01*S,-.22*S,S*.92,(.22+.04*rich)*S,.28*S,resC(sk,L.host[1]),{strata:.55,cleave:3});
  psurf('water',(u,vv)=>{const t=(u-.5)*1.24*S;return [t,.028*S,.14*S+Math.sin(u*PI)*.08*S+(vv-.5)*.34*S];},14,3,0x3c6c68,{up:true});
  const nb=2+rich*2;
  for(let b=0;b<nb;b++){
   const bx=(b/(nb-1)-.5)*.76*S+rr(-.06,.06)*S,bz=.12*S+rr(-.1,.1)*S,rad=(b===0?.16:.11)*S*(1+rich*.14);
   /* Outer russet-green river boulder with frost-cleaved nephrite window */
   resTor(nk,bx,.015*S,bz,rad*1.25,rad*.78,rad,resC(nk,L.vein[b%3]),{det:2,cleave:1,gnarl:.14,ry:rr(0,TAU)});
   resTor(nk,bx+.03*S,.03*S+rad*.18,bz+rad*.38,rad*.72,rad*.48,rad*.52,resC(nk,L.lump),{det:1,cleave:4,faceted:true});
  }
  resTalus(ck,S,8+rich*5,[resC(ck,0x787c72),resC(sk,L.host[2])],{round:true,rMin:.22,rMax:.66});
 });
}

function resAmber(S,rich,v){
 const L=RES_LOOK.amber,bk=resK('blueearth','earth'),ck=resK('coal','stone'),pk=resK('petrified','wood'),bp=resK('bpeat','earth');
 if(v===1){
  /* Tangled subfossil swamp-wood & wet organic silt bank with honey-amber & cherry resin masses */
  resApron(bp,0,0,.72*S,.62*S,.052*S,resC(bp,0x322c28));
  W(0,0,0,rr(-.3,.3),()=>{
   resStrataLedge(bp,0,.01*S,-.1*S,S*.98,(.16+.03*rich)*S,.34*S,resC(bp,0x38322c),{cleave:1,gnarl:.3});
   for(let r=0;r<3+rich*2;r++){
    const rx=(r/(2+rich*2)-.5)*.78*S;
    tube(pk,t=>[rx+Math.sin(t*PI)*.08*S,(.14-.1*t)*S,-.12*S+t*.38*S],t=>[(.042-.014*t)*S,(.034-.01*t)*S],6,6,resC(pk,0x463426),{caps:true});
   }
   resBotryoid('glass',0,.045*S,.08*S,.42*S,6+rich*5,L.vein,{S:S,scale:.68});
  });
  return;
 }
 /* v=0: Undercut glauconitic blue-earth clay & dark lignite clifflet studded with golden fossil resin nodules */
 resApron(bk,0,0,.72*S,.62*S,.05*S,resC(bk,L.pile));
 W(0,0,0,rr(-.32,.32),()=>{
  resStrataLedge(bk,0,.01*S,-.1*S,S*1.04,(.15+.025*rich)*S,.34*S,resC(bk,L.lump),{strata:.65,flatTop:.65});
  resStrataLedge(ck,0,(.14+.02*rich)*S,-.13*S,S*.98,.065*S,.28*S,resC(ck,L.lignite),{seam:true,strata:.85,faceted:true});
  resStrataLedge('sand',0,(.19+.02*rich)*S,-.16*S,S*.9,.08*S,.25*S,0xa89678,{seam:true,strata:.5,flatTop:.6});
  resBotryoid('glass',0,(.07+.01*rich)*S,.08*S,.44*S,5+rich*5,L.vein,{S:S,scale:.65});
 });
 resTalus(bk,S,4+rich*4,[resC(bk,L.lump),L.vein[0]],{round:true,rMin:.34,rMax:.66});
}

{const node0=resNode;resNode=function(kind,grade,o){const G=RES_ORE.grades[grade],S=G.size,rich=G.rank,v=resVarOf(kind,o);
 if(kind==='quartz')return resQuartz(S,rich,v);if(kind==='opal')return resOpal(S,rich,v);if(kind==='diamond')return resDiamond(S,rich,v);
 if(kind==='jade')return resJade(S,rich,v);if(kind==='amber')return resAmber(S,rich,v);return node0(kind,grade,o);};}
Object.assign(RES_NAME,{quartz:'Rock crystal',opal:'Opal',diamond:'Diamond gravel',jade:'Jade',amber:'Amber'});
Object.assign(RES_H,{quartz:.54,opal:.64,diamond:.56,jade:.46,amber:.42});
defBuilding({key:'node-quartz-low',seed:6740,...resNodeDef('quartz','low')});
defBuilding({key:'node-quartz-medium',seed:6741,...resNodeDef('quartz','medium')});
defBuilding({key:'node-quartz-high',seed:6742,...resNodeDef('quartz','high')});
defBuilding({key:'node-opal-low',seed:6770,...resNodeDef('opal','low')});
defBuilding({key:'node-opal-medium',seed:6771,...resNodeDef('opal','medium')});
defBuilding({key:'node-opal-high',seed:6772,...resNodeDef('opal','high')});
defBuilding({key:'node-diamond-low',seed:6780,...resNodeDef('diamond','low')});
defBuilding({key:'node-diamond-medium',seed:6781,...resNodeDef('diamond','medium')});
defBuilding({key:'node-diamond-high',seed:6782,...resNodeDef('diamond','high')});
defBuilding({key:'node-jade-low',seed:6790,...resNodeDef('jade','low')});
defBuilding({key:'node-jade-medium',seed:6791,...resNodeDef('jade','medium')});
defBuilding({key:'node-jade-high',seed:6792,...resNodeDef('jade','high')});
defBuilding({key:'node-amber-low',seed:6795,...resNodeDef('amber','low')});
defBuilding({key:'node-amber-medium',seed:6796,...resNodeDef('amber','medium')});
defBuilding({key:'node-amber-high',seed:6797,...resNodeDef('amber','high')});
