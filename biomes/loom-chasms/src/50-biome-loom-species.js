// ================================================================= THE LOOM-CHASMS — the 19 native xeno species (data + kit items)
// PLAN.md section 4 & KNOWN_ISSUES.md: native Krator bodies are fungoid hosts with archaeal or photosynthetic partners, adapted here to
// tensile spans across 100-300 m basalt slots, shaded fracture seeps, Mount Caelum's 0.92 atm summit fumaroles, and the White Loom's
// 1.55 atm hypersaline playa and Danakil-like brine pools. Four ecological guilds (LOOM_DATA.GUILDS, 49-biome-loom-data.js):
//   1. Living-cable & aerostat guild   cablespinner, beardmoss, gallbladder, dewcomb, winchknot, anchorclaw, balloonspore (7)
//   2. Slot-wall shade-lover guild     curtain, slotshelf, seepribbon, weepcurtain, cryptcup (5)
//   3. White Loom playa & brine guild  brinemat, glassreed, bladderwart, mirabilitecush (4)
//   4. Mount Caelum fumarole guild     broodcone, ashcushion, silicacrust (3)
// Every species carries complete climate / aridity / abyssal / riparian / koppen tags, disjoint items, and HV harvest metadata.
BIO.kit('loom-chasms');
var LOOM={};
(function(){const {TAU,clamp,lerp,mix,smooth,reseed,rng,rr,ri,pick,fbm,qEuler,qFacing,qUp}=BIO.fn;
const T3=BIO.host.THREE,FG=BIO.fung;
LOOM.DATA=typeof LOOM_DATA!=='undefined'?LOOM_DATA:null;
LOOM.TAGS={climate:'tropic..polar',aridity:'arid..semiarid',abyssal:false,riparian:'no',origin:'krator',koppen:['BWk','BSk','Dsb','XW','ET','Dsc','BWh','XS','Cwb','HT']};
LOOM.KOPPEN={BWk:.36,BSk:.26,Dsb:.08,HF:.06,XW:.05,ET:.04,Dsc:.03,O:.03,BWh:.02,XS:.01,Cwb:.01,HT:.01,EF:.01};
LOOM.BARREN=['EF','HF','O'];
const HV=(wood,edible,med,note,fruit)=>({wood:wood||'none',edible:edible||[],medicinal:!!med,fruit:fruit||null,note:note||'',notes:note||''});
const K=(c,a,r,kp,ab,ex)=>Object.assign({climate:c,aridity:a,abyssal:!!ab,riparian:r,koppen:kp,origin:'krator'},ex||{});
const PK=(name,tags,items,hv,extra)=>Object.assign({name,items,tags:Object.assign({},tags,{harvest:hv})},extra||{});

LOOM.PLANTS={
 /* ---- Guild 1: Living-cable & aerostat guild (7 species) ---- */
 cablespinner:PK('Cable spinner',K('subtropic..cold','arid','no',['BWk','BSk','ET'],false,{zone:'canopy',form:'cable'}),['cable','shoot','bladder','tuber'],
  HV('cordage (the grown cable\'s iron-silica fibre: the Yuni cut fallen cables for wire-rope and winch-hawsers)',[],false,'Chordephytum ferreum: fungoid host growing in tension across 100-300 m slots; pioneer shoots arch up on archaeal gas bladders, grown iron-silica cables hang in tiers.'),{guild:'cable'}),
 beardmoss:PK('Cable beard',K('subtropic..cold','arid..semiarid','no',['BWk','BSk','ET'],false,{zone:'canopy',form:'epiphyte'}),['beard'],
  HV('stuffing; fuel (tinder and mist-wicking padding)',[],false,'Grey-green fungoid-archaeal mist strands hung beneath grown cables, forming the aerial mat where the cable-stryder hunts.'),{guild:'cable'}),
 gallbladder:PK('Gall-bladder bulb',K('subtropic..cold','arid..semiarid','no',['BWk','BSk','ET'],false,{zone:'canopy',form:'epiphyte'}),['gallbulb'],
  HV('water reservoir',['gall-jelly'],true,'Swollen amber-rust nutrient and water-hoarding galls clustered on grown cables; inner mucilage seals wounds and sustains canopy expeditions.'),{guild:'cable'}),
 dewcomb:PK('Dew-comb',K('temperate..cold','arid..semiarid','both',['BWk','BSk','Cwb','Dsb','ET'],false,{zone:'canopy',form:'epiphyte'}),['dewcomb'],
  HV('sponge; water reservoir',[],false,'Paired chitinous-fungoid mist-harvester combs perched upright on windward cables and canyon rims, condensing night katabatic fog into alchemical distillate.'),{guild:'cable'}),
 winchknot:PK('Winch-knot callus',K('subtropic..cold','arid','no',['BWk','BSk','ET'],false,{zone:'canopy',form:'epiphyte'}),['winchknot'],
  HV('turnery; woodcraft (iron-hard siliceous burl for pulley sheaves, bow-nuts and harpoon toggles)',[],false,'Spirally ribbed siliceous tension calluses formed at anchor necks where pioneer lines were winched taut and fused.'),{guild:'cable'}),
 anchorclaw:PK('Anchor-claw holdfast',K('temperate..cold','arid..semiarid','no',['BWk','BSk','Cwb','Dsb','ET'],false,{zone:'rim',form:'crust'}),['anchorclaw'],
  HV('resin; tannin (oxalic rock-etching cement and rust-brown hide tannin)',[],false,'Claw-ribbed basalt rim holdfast rosettes whose oxalic hyphae etch and fuse directly into fractured flood-basalt lips and wadi shoulders.'),{guild:'cable'}),
 balloonspore:PK('Balloon-spore pod',K('temperate..polar','arid..semiarid','no',['BWk','BSk','Cwb','Dsb','Dsc','ET'],false,{zone:'rim',form:'aerostat'}),['balloonpod'],
  HV('silk cordage; fuel (hydrogen-rich pioneer bladders burn with a hot pale flame)',[],false,'Buoyant teal-ochre dispersal pods inflated by hydrogenogenic partner archaea on rim rocks and vent aprons before snapping free on afternoon updrafts.'),{guild:'cable'}),

 /* ---- Guild 2: Slot-wall & fracture shade-lover guild (5 species) ---- */
 curtain:PK('Wall curtain',K('temperate..cold','arid..semiarid','no',['BWk','BSk','ET'],false,{zone:'wall',form:'curtain'}),['curtain'],
  HV('matting',[],false,'Shade-loving fungoid-algal draperies in rust, violet and sage hung down sheer basalt slot walls where night dew runs.'),{guild:'shade'}),
 slotshelf:PK('Basalt shade-shelf',K('temperate..cold','arid..semiarid','both',['BWk','BSk','Cwb','Dsb','ET'],false,{zone:'wall',form:'bracket'}),['slotshelf'],
  HV('marker',['young shelf-margins'],true,'Tiered violet-and-ochre fungoid brackets on dark slot risers and shaded wadi cut-banks; faintly glowing pore-rims mark ledges at dusk and steep into febrifuge tea.'),{guild:'shade'}),
 seepribbon:PK('Fracture seep-ribbon',K('temperate..cold','arid..semiarid','yes',['BWk','BSk','Cwb','Dsb'],false,{zone:'wall',form:'curtain'}),['seepribbon'],
  HV('dye (deep indigo-violet fracture pigment)',[],true,'Iridescent burgundy-and-verdigris pleated thallus ribbons fed by perched groundwater weeping from flood-basalt colonnade joints; cooling burn balm.'),{guild:'shade'}),
 weepcurtain:PK('Weeping mineral curtain',K('subtropic..cold','arid','no',['BWk','BSk','ET'],false,{zone:'wall',form:'curtain'}),['weepcurtain'],
  HV('ochre pigment; bio-ore indicator',[],false,'Calcified ochre-and-verdigris organo-mineral stalactitic curtains whose hyphae precipitate iron hydroxide and opal-A from basalt fracture seeps.'),{guild:'shade'}),
 cryptcup:PK('Slot crypt-cup',K('temperate..cold','arid..semiarid','both',['BWk','BSk','Cwb','Dsb'],false,{zone:'floor',form:'cushion'}),['cryptcup'],
  HV('none',['crypt-cups'],false,'Pale violet bone-rimmed funnel cups carpeting sunless 100-300 m basalt slot bottoms and damp canyon heads; enzyme liquor serves as a hide-bating alchemical reagent.'),{guild:'shade'}),

 /* ---- Guild 3: White Loom hypersaline playa & Danakil brine guild (4 species) ---- */
 brinemat:PK('Living brine-mat',K('tropic..subtropic','arid','yes',['XS','XW','BWh'],true,{zone:'playa',form:'mat'}),['brinemat'],
  HV('pigment (carmine-orange carotenoid dye)',[],false,'Rimmed stromatolitic sheets of halophilic archaea in fiery Danakil carmine, saffron and burnt orange ringing hypersaline brine pools; grazed by halite sifters and used as a salt-curing reagent.'),{guild:'brine'}),
 glassreed:PK('Halophyte glass-reed',K('tropic..subtropic','arid','both',['XS','XW','BWh','BWk'],true,{zone:'playa',form:'halophyte'}),['glassreed'],
  HV('basketry (brine sieves and salt-mats); potash flux',[],false,'Jointed silica-and-halite-armoured translucent reeds along brine-pool seepage aprons and playa margins; burned for soda-ash glassmaking flux.'),{guild:'brine'}),
 bladderwart:PK('Gypsum bladder-wart',K('tropic..subtropic','arid','no',['XS','XW','BWh'],true,{zone:'playa',form:'cushion'}),['saltwart'],
  HV('water reservoir',['pickled bladder-rind'],true,'Squat brine-excreting rose-amber vacuoles wedged in salt-polygon cracks, crusted in white halite rime while hoarding sweet distilled dew inside.'),{guild:'brine'}),
 mirabilitecush:PK('Mirabilite rim-cushion',K('tropic..subtropic','arid','no',['XS','XW','BWh'],true,{zone:'playa',form:'cushion'}),['saltrimcush'],
  HV('soap; alchemical flux',[],true,'Hemispherical frosted-ochre bitter-salt cushions studding raised brine-pool rims; yields Glauber\'s salt crystals for glass flux, dye mordant and physic.'),{guild:'brine'}),

 /* ---- Guild 4: Mount Caelum summit fumarole & parent-colony guild (3 species) ---- */
 broodcone:PK('Spinner brood-cone',K('cold..polar','arid..semiarid','no',['ET','Dsc','HT'],false,{zone:'vent',form:'cone'}),['broodcone'],
  HV('reagent (archaeal gas-bladder starter)',[],false,'Fluted sulfur-lipped nursery chimneys ringing Mount Caelum\'s 0.92 atm fumaroles, culturing thermophilic hydrogen archaea that inoculate pioneer cable-spinner shoots and glow faintly in vent steam.'),{guild:'fumarole'}),
 ashcushion:PK('Warm-ash felt cushion',K('cold..polar','arid..semiarid','no',['ET','Dsc','HT'],false,{zone:'vent',form:'cushion'}),['ashcush'],
  HV('insulation felt; tinder fuel',[],false,'Dense charcoal-russet and saffron-hearted fungoid cushions colonising snow-free geothermal scoria aprons on Mount Caelum, trapping ground warmth against -15 degC nights.'),{guild:'fumarole'}),
 silicacrust:PK('Frost-rim silica crust',K('cold..polar','arid..semiarid','no',['ET','Dsc','HT'],false,{zone:'vent',form:'crust'}),['silicacrust'],
  HV('polishing powder; calendar marker',[],false,'Opaline pearl-blue and sulfur-edged geyserite-lichen plates along the freeze-steam halo of summit fumaroles; concentric sinter rings record vent cycles.'),{guild:'fumarole'})
};

LOOM.SPECIES=[];LOOM.HARVEST={};LOOM.byKey={};
for(const k in LOOM.PLANTS){const P=LOOM.PLANTS[k],rec=Object.assign({key:k},P);LOOM.SPECIES.push(rec);LOOM.byKey[k]=rec;LOOM.HARVEST[k]=P.tags.harvest;}
LOOM.plantOfItem=item=>{for(const k in LOOM.PLANTS)if(LOOM.PLANTS[k].items.indexOf(item)>=0)return LOOM.PLANTS[k];return null;};
LOOM.speciesOfItem=item=>{for(let i=0;i<LOOM.SPECIES.length;i++)if(LOOM.SPECIES[i].items.indexOf(item)>=0)return LOOM.SPECIES[i];return null;};
LOOM.FRUIT_KEYS=[];

LOOM.SPAN={grownR:[.075,.2],shootR:[.02,.035],grownSlack:[.015,.045],shootSlack:[.02,.05],tierStep:[20,40],canopy:[80,150],beardEvery:[3,7],bladderEvery:[9,16],
 density:7800*.35+1000*.65};

const PAL=LOOM.PAL={
 cable:[0x74665a,0x827060,0x685c52],
 tuber:[0xa88466,0x9a7a5e,0xb4906e],
 shoot:[0x9a8c74,0xa8987c],
 bladder:[0x8ab0ac,0x7aa29e,0x9abcb6],
 beard:[0xa4a68c,0x9a9c84,0xb0b096],
 curtain:[0xffffff],
 gallbulb:[0xc88844,0xb87638,0xd69a52],
 dewcomb:[0x94b8b0,0x84a8a2,0xa6c6bc],
 winchknot:[0x7e6854,0x8c745e,0x6e5a4a],
 anchorclaw:[0x9e6a4a,0x8e5c40,0xb07854],
 balloonpod:[0x84bcb4,0x96c8be,0xc4a468],
 slotshelf:[0x9a7096,0xb48468,0x886488],
 seepribbon:[0xffffff],
 weepcurtain:[0xc68c4a,0xb47a40,0x7ea48e],
 cryptcup:[0xb8a4c4,0xc8b6d0,0xa490b4],
 brinemat:[0xd84e28,0xe4742a,0xd89a2e,0xc43c22],
 glassreed:[0xc8e0d8,0xd8ece4,0xb8d4cc],
 saltwart:[0xc88a78,0xd49a84,0x9ab8a4],
 saltrimcush:[0xe4dcc8,0xd8d2be,0xcce0d6],
 broodcone:[0xd8b43c,0xc89634,0xb86830],
 ashcush:[0x7a5648,0x8e6450,0xa87848],
 silicacrust:[0xc8d8e4,0xd8e2ea,0xd8cc8c]
};

// ---------------------------------------------------------------- procedural cards (fallback when the page carries no pack)
reseed(993011);
const G2=BIO.tex.grey,TX={};
TX.hang=BIO.alphaTex(256,(g,S)=>{g.lineCap='round';for(let k=0;k<80;k++){const x0=rr(10,S-10),L=S*rr(.35,.95),dr=rr(-16,16);g.strokeStyle=G2(lerp(130,235,rng()));g.lineWidth=rr(1,2.4);
 g.beginPath();g.moveTo(x0,0);g.quadraticCurveTo(x0+dr*.4,L*.5,x0+dr,L);g.stroke();}},[170,170,170]);
TX.reed=BIO.alphaTex(256,(g,S)=>{g.lineCap='round';for(let k=0;k<56;k++){const x0=S*.5+rr(-44,44),L=S*rr(.45,.94),dx=rr(-28,28);g.strokeStyle=G2(lerp(145,245,rng()));g.lineWidth=rr(1.8,3.6);
 g.beginPath();g.moveTo(x0,S);g.quadraticCurveTo(x0+dx*.45,S-L*.55,x0+dx,S-L);g.stroke();}},[185,195,190]);
LOOM.TEX=TX;

// ---------------------------------------------------------------- geometries
const G={};
G.seg=function(n){const g=new T3.CylinderGeometry(.5,.5,1,n==null?8:n,1,true).translate(0,.5,0),uv=g.attributes.uv;for(let i=0;i<uv.count;i++)uv.setXY(i,uv.getX(i)*2,uv.getY(i)*6);return g;};
G.hang=function(){const pos=[],uv=[],nor=[];
 for(let k=0;k<2;k++){const a=k*Math.PI/2+.4,ca=Math.cos(a),sa=Math.sin(a);const P=[[-.5,0],[.5,0],[.5,-1],[-.5,-1]].map(q=>[ca*q[0],q[1],sa*q[0],q[0]+.5,-q[1]]);
  [0,2,1,0,3,2].forEach(i=>{pos.push(P[i][0],P[i][1],P[i][2]);uv.push(P[i][3],P[i][4]);nor.push(-sa,0,ca);});}
 return BIO.geo._make(pos,nor,uv);};
G.sheet=function(){const pos=[],uv=[],nor=[];const P=[[-.5,0],[.5,0],[.5,-1],[-.5,-1]].map(q=>[q[0],q[1],0,q[0]+.5,-q[1]]);
 [0,2,1,0,3,2].forEach(i=>{pos.push(P[i][0],P[i][1],P[i][2]);uv.push(P[i][3],P[i][4]);nor.push(0,0,1);});return BIO.geo._make(pos,nor,uv);};
G.tuft=function(){const pos=[],uv=[],nor=[];
 for(let k=0;k<3;k++){const a=k/3*Math.PI+.2,ca=Math.cos(a),sa=Math.sin(a);const P=[[-.5,0],[.5,0],[.5,1],[-.5,1]].map(q=>[ca*q[0],q[1],sa*q[0],q[0]+.5,1-q[1]]);
  [0,1,2,0,2,3].forEach(i=>{pos.push(P[i][0],P[i][1],P[i][2]);uv.push(P[i][3],P[i][4]);nor.push(-sa,0,ca);});}
 return BIO.geo._make(pos,nor,uv);};
/* Tethered H2 pioneer balloon-pod: slender anchor-stalk from y=0..0.42 crowned by a pleated ovoid gas pod up to y=1.0 (vertex-shaded) */
G.balloon=function(){const pos=[],nor=[],uv=[],col=[],seg=10;
 const prof=[[0,1,1.08],[.22,.94,1.05],[.36,.78,1],[.34,.56,.92],[.09,.42,.76],[.028,.4,.68],[.036,0,.62]];
 for(let k=0;k<prof.length-1;k++){const [r0,y0,c0]=prof[k],[r1,y1,c1]=prof[k+1],v0=k/(prof.length-1),v1=(k+1)/(prof.length-1);
  for(let j=0;j<seg;j++){const a0=j/seg*TAU,a1=(j+1)/seg*TAU,pl0=k<5?1+.06*Math.cos(a0*6):1,pl1=k<5?1+.06*Math.cos(a1*6):1;
   const p00=[Math.cos(a0)*r0*pl0,y0,Math.sin(a0)*r0*pl0],p10=[Math.cos(a0)*r1*pl0,y1,Math.sin(a0)*r1*pl0],
    p11=[Math.cos(a1)*r1*pl1,y1,Math.sin(a1)*r1*pl1],p01=[Math.cos(a1)*r0*pl1,y0,Math.sin(a1)*r0*pl1];
   const n0=[Math.cos(a0),.22,Math.sin(a0)],n1=[Math.cos(a1),.22,Math.sin(a1)];
   const put=(p,n,u,v,c)=>{const l=Math.hypot(n[0],n[1],n[2])||1;pos.push(p[0],p[1],p[2]);nor.push(n[0]/l,n[1]/l,n[2]/l);uv.push(u,v);col.push(c,c,c);};
   put(p00,n0,j/seg,v0,c0);put(p10,n0,j/seg,v1,c1);put(p11,n1,(j+1)/seg,v1,c1);
   put(p00,n0,j/seg,v0,c0);put(p11,n1,(j+1)/seg,v1,c1);put(p01,n1,(j+1)/seg,v0,c0);}}
 return BIO.geo._make(pos,nor,uv,col);};
/* Fluted 3D organo-mineral stalactitic curtain: rooted at [0,0,0] on a wall, hanging to y=-1, projecting +z (vertex-shaded) */
G.drape=function(){const pos=[],nor=[],uv=[],col=[],cols=10,rows=4,P=[],C=[];
 for(let r=0;r<=rows;r++){const v=r/rows;P[r]=[];C[r]=[];
  for(let j=0;j<=cols;j++){const u=j/cols,x=(u-.5),flute=.5+.5*Math.cos(u*Math.PI*5),tip=.55+.45*flute;
   const y=-v*tip,z=(.04+.13*flute)*(1-v*.65)*Math.sin(Math.min(1,u*Math.PI));
   P[r][j]=[x,y,z];C[r][j]=lerp(.74,1.1,v)*(.88+.16*flute);}}
 for(let r=0;r<rows;r++)for(let j=0;j<cols;j++){
  const a=P[r][j],b=P[r+1][j],c=P[r+1][j+1],d=P[r][j+1],ca=C[r][j],cb=C[r+1][j],cc=C[r+1][j+1],cd=C[r][j+1];
  const ux=b[0]-a[0],uy=b[1]-a[1],uz=b[2]-a[2],vx=d[0]-a[0],vy=d[1]-a[1],vz=d[2]-a[2];
  let nx=uy*vz-uz*vy,ny=uz*vx-ux*vz,nz=ux*vy-uy*vx;const nl=Math.hypot(nx,ny,nz)||1;nx/=nl;ny/=nl;nz/=nl;if(nz<0){nx=-nx;ny=-ny;nz=-nz;}
  const put=(p,u,v,sh)=>{pos.push(p[0],p[1],p[2]);nor.push(nx,ny,nz);uv.push(u,v);col.push(sh,sh,sh);};
  put(a,j/cols,r/rows,ca);put(b,j/cols,(r+1)/rows,cb);put(c,(j+1)/cols,(r+1)/rows,cc);
  put(a,j/cols,r/rows,ca);put(c,(j+1)/cols,(r+1)/rows,cc);put(d,(j+1)/cols,r/rows,cd);}
 return BIO.geo._make(pos,nor,uv,col);};
/* Real 3D rimmed stromatolitic archaeal brine-mat: lobed flat living table with raised curled blister-rim (y=-0.02..0.068, planar UV) */
G.rimMat=function(){const pos=[],nor=[],uv=[],col=[],seg=16,rings=[[0,.024,.9],[.52,.028,.96],[.84,.068,1.12],[1,-.02,.76]],P=[],N=[],C=[];
 for(let r=0;r<rings.length;r++){P[r]=[];N[r]=[];C[r]=[];
  for(let j=0;j<=seg;j++){const a=j/seg*TAU,wob=1+.16*Math.sin(a*5+.7)+.09*Math.cos(a*3-.4),rad=rings[r][0]*wob;
   const x=Math.cos(a)*rad,z=Math.sin(a)*rad,y=rings[r][1]*(r===2?(.85+.3*Math.sin(a*7)):1);
   P[r][j]=[x,y,z];N[r][j]=r===3?[Math.cos(a)*.5,.86,Math.sin(a)*.5]:[0,1,0];C[r][j]=rings[r][2];}}
 for(let r=0;r<rings.length-1;r++)for(let j=0;j<seg;j++){
  const idx=[[r,j],[r+1,j],[r+1,j+1],[r,j],[r+1,j+1],[r,j+1]];
  for(let q=0;q<idx.length;q++){const kr=idx[q][0],kj=idx[q][1],p=P[kr][kj],n=N[kr][kj],sh=C[kr][kj];
   pos.push(p[0],p[1],p[2]);nor.push(n[0],n[1],n[2]);uv.push(p[0]*.5+.5,p[2]*.5+.5);col.push(sh,sh,sh);}}
 return BIO.geo._make(pos,nor,uv,col);};
LOOM.G=G;

// ---------------------------------------------------------------- materials (slots in materials.json -> BIO.libSwap)
const lf=(tex,key,o)=>BIO.leafMat(tex,key,o);
LOOM.MAT={
 cable:BIO.solidMat(null,0xffffff),
 shoot:BIO.solidMat(null,0xffffff),
 tuber:BIO.solidMat(null,0xffffff),
 bladder:BIO.solidMat(null,0xffffff),
 comb:BIO.barkMat(null,0xffffff),
 shelf:BIO.barkMat(null,0xffffff),
 weep:BIO.barkMat(null,0xffffff),
 brinemat:BIO.barkMat(null,0xffffff),
 crystal:BIO.barkMat(null,0xffffff),
 beard:lf(TX.hang,'beard',{swayW:'(-position.y)',swayA:.12,axis:1,alphaTest:.35}),
 curtain:lf(TX.hang,'curtain',{swayW:'(-position.y)',swayA:.04,axis:1,alphaTest:.35}),
 seep:lf(TX.hang,'seep',{swayW:'(-position.y)',swayA:.03,axis:1,alphaTest:.35}),
 glassreed:lf(TX.reed,'glassreed',{swayW:'(position.y)',swayA:.05,alphaTest:.35})
};
const M=LOOM.MAT;
LOOM.LIB=BIO.libSwap('loom-chasms',M);
/* Vertex-coloured barkMat siblings sharing the packed maps of tuber and bladder for BIO.fung.* bodies */
M.tuberV=BIO.barkMat(M.tuber.map||null,0xffffff);if(M.tuber.userData&&M.tuber.userData.libScale)M.tuberV.userData.libScale=M.tuber.userData.libScale;
M.bladderV=BIO.barkMat(M.bladder.map||null,0xffffff);if(M.bladder.userData&&M.bladder.userData.libScale)M.bladderV.userData.libScale=M.bladder.userData.libScale;

// ---------------------------------------------------------------- instanced items (one BIO.def per line for check_cells.py)
BIO.def('cable',G.seg(8),M.cable,{label:'A living cable (grown: iron-silica fibre)'});
BIO.def('shoot',G.seg(5),M.shoot,{label:'A pioneer shoot (arching on its bladders)'});
BIO.def('bladder',new T3.IcosahedronGeometry(1,2),M.bladder,{label:'A shoot\'s gas bladder'});
BIO.def('tuber',BIO.geo.lobe(),M.tuber,{label:'A cable\'s anchor tuber (fused into the basalt)'});
BIO.def('beard',G.hang(),M.beard,{label:'Cable beard (hung from the grown cables)'});
BIO.def('gallbulb',FG.bladder({swell:.74,neck:.2,h:1.25,pleats:9,pleatA:.08,seg:10,rings:5,seed:11}),M.tuberV,{label:'Gall-bladder nutrient bulb (cable epiphyte)'});
BIO.def('dewcomb',FG.comb({w:.95,d:.48,tilt:.32,lobes:4,seg:6}),M.comb,{label:'Dew-comb mist-harvester'});
BIO.def('winchknot',FG.pod({tip:.12,h:1.15,seg:9,rings:5}),M.shelf,{label:'Winch-knot siliceous tension callus'});
BIO.def('anchorclaw',FG.cap({form:'disc',h:.28,seg:12,rings:3,ribs:8,ribK:.78,wav:7,wavA:.06,lump:.14,under:'pores',seed:23}),M.tuberV,{label:'Anchor-claw basalt rim holdfast'});
BIO.def('balloonpod',G.balloon(),M.bladderV,{label:'Balloon-spore H2 pioneer pod'});
BIO.def('curtain',G.sheet(),M.curtain,{label:'Wall curtain (the slot\'s sheer walls)',cliff:true});
BIO.def('slotshelf',FG.bracket({arc:Math.PI*.88,seg:10,thick:.28,droop:.12,wav:5,wavA:.04,lump:.1,seed:31}),M.shelf,{label:'Basalt shade-shelf (fungoid bracket)',cliff:true});
BIO.def('seepribbon',G.sheet(),M.seep,{label:'Fracture seep-ribbon (wet basalt joint)',cliff:true});
BIO.def('weepcurtain',G.drape(),M.weep,{label:'Weeping mineral curtain (iron-opal seep)',cliff:true});
BIO.def('cryptcup',FG.cap({form:'funnel',h:.55,seg:10,rings:3,wav:6,wavA:.05,under:'gills',gillRoof:true,stem:{h:.35,r:.14,seg:6},seed:43}),M.comb,{label:'Slot crypt-cup (dark floor funnel)'});
BIO.def('brinemat',G.rimMat(),M.brinemat,{label:'Living archaeal brine-mat (rimmed stromatolitic crust)'});
BIO.def('glassreed',G.tuft(),M.glassreed,{label:'Halophyte glass-reed'});
BIO.def('saltwart',FG.bladder({swell:.85,neck:.35,h:.85,pleats:7,pleatA:.12,lump:.12,seg:9,rings:4,seed:59}),M.bladderV,{label:'Gypsum bladder-wart (brine-excreting vacuole)'});
BIO.def('saltrimcush',FG.cap({form:'dome',h:.42,seg:10,rings:3,ribs:12,ribK:.82,lump:.15,under:'none',seed:67}),M.crystal,{label:'Mirabilite rim-cushion (bitter-salt dome)'});
BIO.def('broodcone',FG.tube({n:4,r:.16,hMin:.48,spread:.26,seg:7,seed:73}),M.weep,{label:'Spinner brood-cone (sulfur-lip fumarole nursery)'});
BIO.def('ashcush',FG.cap({form:'dome',h:.38,seg:12,rings:4,wav:8,wavA:.03,lump:.14,under:'none',seed:83}),M.tuberV,{label:'Warm-ash felt cushion'});
BIO.def('silicacrust',FG.crust({lobes:6,lobeA:.32,seg:16,rings:3,seed:97}),M.crystal,{label:'Frost-rim opaline silica crust'});
})();
