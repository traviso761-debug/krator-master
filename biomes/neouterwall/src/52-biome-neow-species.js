// ================================================================= NEOW — native species (data + kit items + passes)
// PLAN.md section 4 & 7: expands the NE Outer Wall's native flora from the two cauldron pioneers (50: steam tree fern,
// warm-shore reed) to 17 native species spanning the warm dike-walled cauldron apron (podocarps, wet-wall ferns,
// bracken, bladderwort, sinter sedge, clubmoss, liverwort), the epidote/garnet/marble skarn badlands and gullies
// (metallophyte cushions, garnet lichens, dwarf willow, marble thyme), the wet meadows (cloudberry, cottongrass),
// and the cold rim crest (frost coral). Every species carries KTAGS.VOCAB tags and a non-empty HV(...) harvest record
// audited by tools/check_botany.py. All placement is deterministic via KRAND (NWOW.place / KRAND.hash).
(function(){const {TAU,clamp,lerp,smooth,reseed,rr,ri,pick}=BIO.fn;const qEuler=BIO.qEuler||BIO.fn.qEuler;
const T3=BIO.host.THREE,C=NEOW.C||(h=>new T3.Color(h)),SEED=0x4E57;
const {bright,vary}=BIO.col;
const SEASON_K=NEOW.season||(typeof SEASON==='string'?SEASON:'autumn');
const K=(o)=>Object.assign({climate:'cold',aridity:'humid',abyssal:false,riparian:'both',koppen:['H','Cfb','Dfb','Dfc','ET']},o);
const HV=(wood,edible,medicinal,notes,fruit)=>({wood,edible:edible||[],medicinal:!!medicinal,notes:notes||'',fruit:fruit||null,crop:null});
const BLOOM={spring:.85,summer:1,autumn:.35,winter:.05}[SEASON_K];

// ---------------------------------------------------------------- palettes (sRGB)
const P=NEOW.NAT_PAL={
 podoLeaf:[0x2c5632,0x346238,0x264c2c,0x3e6c40],
 podoBark:[0x523e30,0x5c4636,0x48362a],
 fernWall:[0x3d7434,0x4a823c,0x34662c],
 bracken:{spring:[0x5a8c36,0x689a40],summer:[0x4c7e30,0x588a38],autumn:[0xa47434,0xb8843c,0x8e602a],winter:[0x785c38,0x6a5030]}[SEASON_K],
 bladder:[0xdcc83e,0xe8d652,0x94a846],
 sedge:[0x527a66,0x5e8670,0x6c8e74],
 cushion:[0x4e7a64,0x5a866e,0x466e5c,0x648c74],
 lichen:[0xc85824,0xd86e2c,0xa8b43c,0xb84c20],
 clubmoss:[0x789834,0x86a63c,0x6c8a2c],
 liverwort:[0x3c7e3a,0x488c42,0x347032],
 cloudberry:{spring:[0x5c843c,0x6a9044],summer:[0xd89630,0xe4a63c,0x5c843c],autumn:[0xa84c30,0xb85c38],winter:[0x6e5c42,0x605038]}[SEASON_K],
 cotton:[0xeeeae0,0xf6f2e8,0xe2ddd0],
 willow:{spring:[0x7a9668,0x8aa476],summer:[0x68865c,0x769468],autumn:[0xc4a448,0xb4943e],winter:[0x6e6254,0x7c7060]}[SEASON_K],
 thyme:[0x7e6488,0x8e729a,0x5c7252,0x6c8060],
 coral:[0xc8cec4,0xd4dad0,0xbac2b6]
};

// ---------------------------------------------------------------- the 17 native species (literal objects for check_botany.py)
// Index 0 stays treefern so 50-biome-neow-cauldron.js buildFern() reads NEOW.SPECIES[0] unchanged.
const _tf0=NEOW.SPECIES&&NEOW.SPECIES[0]?NEOW.SPECIES[0]:{};
NEOW.SPECIES=[
 {key:'treefern',name:'Steam tree fern',H:_tf0.H||[2.5,7.5],rb:_tf0.rb||[.16,.3],crownR:_tf0.crownR||[1.8,3.2],leaf:_tf0.leaf||NEOW.PAL.frond,barkC:_tf0.barkC||NEOW.PAL.fernTrunk,
  tags:K({climate:'cold',aridity:'humid',riparian:'both',koppen:['H','Cfb','Dfb'],zone:'grove',earth:'Dicksonia antarctica',
   harvest:HV('fibre (root mantle: planters, walls, kindling)',['young croziers (boiled twice)','pith starch (famine food)'],false,
   'Soft tree fern of the warm cauldrons: a trunk of matted roots under arching fronds on the springs\' warm, wet apron where snow does not lie.')})},
 {key:'reed',name:'Warm-shore reed',items:['reed'],
  tags:K({climate:'cold',aridity:'humid',riparian:'yes',koppen:['H','Dfb','Dfc'],zone:'shore',earth:'Phragmites australis',
   harvest:HV('thatch, mats, arrow shafts',['young shoots','rhizome starch'],false,
   'Common reed in dense beds along the tarn\'s warm shore and round the springs\' cooling run-off: green to autumn, then straw-gold plumes.')})},
 {key:'skarnpodo',name:'Cauldron podocarp',H:[6,13],rb:[.22,.42],crownR:[2.4,4.2],leaf:P.podoLeaf,barkC:P.podoBark,
  tags:K({climate:'cold',aridity:'humid',riparian:'both',koppen:['H','Cfb','Dfb'],zone:'grove',earth:'Podocarpus totara',
   harvest:HV('fine joinery timber, planking, carving wood, pitch resin',['sweet red aril-cones'],false,
   'Evergreen podocarp of the sheltered cauldron floors: fluted cinnamon-brown bark, feathery sprays and fleshy red aril-cones under the dike walls.')})},
 {key:'dikeplum',name:'Dike-ledge plum-pine',H:[1.8,4.2],rb:[.12,.22],crownR:[1.3,2.2],leaf:P.podoLeaf,barkC:P.podoBark,
  tags:K({climate:'cold',aridity:'subhumid',riparian:'no',koppen:['H','Dfb','Dfc'],zone:'talus',earth:'Prumnopitys andina',
   harvest:HV('dense carving wood, tanbark tannin, resinous firewood',['purple drupe-cones (cooked)'],false,
   'Gnarled dwarf mountain podocarp anchoring basalt dike shoulders and skarn talus benches; tough springy wood prized for tool hafts and bows.')})},
 {key:'wallfern',name:'Skarn curtain fern',items:['wallfern'],
  tags:K({climate:'cold',aridity:'humid',riparian:'yes',koppen:['H','Cfb','Dfb'],zone:'grove',earth:'Blechnum chilense',
   harvest:HV('weaving and packing fibre',['young fiddleheads (boiled)'],true,
   'Glossy arching curtain fern draping damp marble-and-epidote seepage ledges and dike bases; crushed fronds yield a cooling medicinal burn poultice.')})},
 {key:'steambracken',name:'Cauldron bracken',items:['steambracken'],
  tags:K({climate:'cold',aridity:'humid',riparian:'no',koppen:['H','Cfb','Dfb'],zone:'grove',earth:'Pteridium esculentum',
   harvest:HV('thatch, bedding, potash soap ash reagent',['roasted rhizome starch (leached)'],false,
   'Waist-high coarse bracken carpeting steam-warmed grove clearings; burned autumn fronds supply high-potash ash for soap and glass flux.')})},
 {key:'bladderpool',name:'Thermal bladderwort',items:['bladderpool'],
  tags:K({climate:'cold',aridity:'humid',riparian:'yes',koppen:['H','Cfb','Dfb'],zone:'mat',earth:'Utricularia vulgaris',
   harvest:HV('none',[],true,
   'Delicate yellow-hooded marsh herb rooting along warm run-off channels and cooling mat edges; yields a gentle medicinal diuretic salve and yellow dye.')})},
 {key:'sintersedge',name:'Sinter tussock-sedge',items:['sintersedge'],
  tags:K({climate:'cold',aridity:'humid',riparian:'yes',koppen:['H','Dfb','Dfc'],zone:'shore',earth:'Carex secta',
   harvest:HV('tough cordage fibre, rope, woven mats and baskets',[],false,
   'Stiff blue-green silica-tolerant tussock sedge ringing sinter pans and tarn margins; its fibrous blades twist into rot-proof harbour cordage.')})},
 {key:'epidotecushion',name:'Epidote skarn-cushion',items:['epidotecushion'],
  tags:K({climate:'cold',aridity:'subhumid',riparian:'no',koppen:['H','Dfc','ET'],zone:'gully',earth:'Silene acaulis',
   harvest:HV('bio-ore ash reagent (copper-iron hyperaccumulator)',[],true,
   'Tight blue-green metallophyte cushion colonizing epidote and magnetite skarn gravel; a reliable ore-indicator whose ash concentrates trace metals.')})},
 {key:'garnetlichen',name:'Garnet-crust lichen',items:['garnetlichen'],
  tags:K({climate:'cold',aridity:'subhumid',riparian:'no',koppen:['H','Dfc','ET'],zone:'talus',earth:'Xanthoria elegans',
   harvest:HV('vivid rust-orange textile dye and pigment',[],true,
   'Flame-orange and chartreuse crustose lichen painting garnet-skarn talus and gneiss blocks; scraped for fast rust-orange wool dye and styptic powder.')})},
 {key:'steamclubmoss',name:'Steam clubmoss',items:['steamclubmoss'],
  tags:K({climate:'cold',aridity:'humid',riparian:'no',koppen:['H','Cfb','Dfb'],zone:'grove',earth:'Lycopodium clavatum',
   harvest:HV('flash-powder spores (tinder, alchemical reagent), yellow mordant dye',[],true,
   'Trailing golden-green clubmoss on warm mossy floor; resinous spores ignite cleanly as tinder or reagent and dust weeping wounds cleanly.')})},
 {key:'cauldronliverwort',name:'Cauldron umbrella-liverwort',items:['cauldronliverwort'],
  tags:K({climate:'cold',aridity:'humid',riparian:'yes',koppen:['H','Cfb','Dfb'],zone:'shore',earth:'Marchantia polymorpha',
   harvest:HV('hygiene wound dressing and cooling poultice',[],true,
   'Emerald leathery thallus mats with umbrella sporophytes on wet warm-spring aprons; prized as a medicinal cooling dressing for steam scalds.')})},
 {key:'cloudberry',name:'Rim cloudberry',items:['cloudberry'],
  tags:K({climate:'cold',aridity:'humid',riparian:'no',koppen:['H','Dfb','Dfc','ET'],zone:'meadow',earth:'Rubus chamaemorus',
   harvest:HV('pale gold dye',['amber cloudberries','vitamin-rich leaf tea'],true,
   'Low leafy bramble of the rain-soaked cauldron meadows; amber berries preserve in their own benzoic acid and ward off winter scurvy.')})},
 {key:'cottongrass',name:'Cauldron cottongrass',items:['cottongrass'],
  tags:K({climate:'cold',aridity:'humid',riparian:'yes',koppen:['H','Dfb','Dfc','ET'],zone:'meadow',earth:'Eriophorum angustifolium',
   harvest:HV('silky stuffing, lamp wicks, cordage fibre, tinder',['sweet stem bases'],true,
   'White silky-plumed sedge nodding over wet meadows, tarn shores and damp skarn gullies; plumes make warm quilting and steady oil-lamp wicks.')})},
 {key:'skarnwillow',name:'Skarn dwarf-willow',items:['skarnwillow'],
  tags:K({climate:'cold',aridity:'humid',riparian:'yes',koppen:['H','Dfb','Dfc','ET'],zone:'gully',earth:'Salix arctica',
   harvest:HV('flexible basketry withies, weaving rods, light kindling fuel',['young spring shoots'],true,
   'Low wind-sculpted willow with silvery catkins along tarn shores and badland gullies; its bark supplies medicinal salicin for fever and aches.')})},
 {key:'marblethyme',name:'Marble-band thyme',items:['marblethyme'],
  tags:K({climate:'cold',aridity:'subhumid',riparian:'no',koppen:['H','Dfc','ET'],zone:'talus',earth:'Thymus polytrichus',
   harvest:HV('aromatic antiseptic wash, insect repellent hygiene oil',['aromatic herb','warming tea'],true,
   'Woody creeping mats with violet blooms on dry white-marble skarn ledges and talus; distilled for antiseptic thyme oil and trail seasoning.')})},
 {key:'frostcoral',name:'Rim frost-coral',items:['frostcoral'],
  tags:K({climate:'polar',aridity:'subhumid',riparian:'no',koppen:['H','ET','EF'],zone:'fellfield',earth:'Stereocaulon paschale',
   harvest:HV('tinder, boot insulation, pale grey dye',['leached famine starch'],false,
   'Pale branching fruticose lichen tufts clinging to wind-scoured rim fellfield and high tundra; boiled with ash for emergency trail starch.')})}
];
NEOW.SPECIES.forEach((S,i)=>S.i=i);

// Register all 17 species in NEOW.PLANTS so NEOW.plantOfItem(item) resolves every item in the inspector
for(const S of NEOW.SPECIES){
 if(S.key==='treefern'){NEOW.PLANTS.fernfrond.tags=S.tags;continue;}
 NEOW.PLANTS[S.key]={name:S.name,items:S.items||[S.key],tags:S.tags};
}

// ---------------------------------------------------------------- procedural textures (greyscale alpha cards + bark)
const RS=KRAND.stream(61377),r=()=>RS.next(),rq=(a,b)=>a+(b-a)*r();
const G2=v=>{const q=Math.round(clamp(v,0,255));return 'rgb('+q+','+q+','+q+')';};
const sprayTex=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';g.strokeStyle=G2(120);g.lineWidth=3;g.beginPath();g.moveTo(S/2,S*.96);g.lineTo(S/2,S*.1);g.stroke();
 for(let k=0;k<22;k++){const t=k/21,y=S*(.9-.76*t),w=S*.38*(1-.55*t);g.strokeStyle=G2(lerp(145,235,r()));g.lineWidth=rq(2,3.4);
  [-1,1].forEach(sd=>{g.beginPath();g.moveTo(S/2,y);g.lineTo(S/2+sd*w,y-S*.08);g.stroke();});}},[90,130,85]);
const fernSmallTex=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let f=0;f<5;f++){const ax=S*(.28+.11*f),ang=(f-2)*.28,len=S*rq(.65,.88);
 g.strokeStyle=G2(140);g.lineWidth=2;const ex=ax+Math.sin(ang)*len,ey=S-Math.cos(ang)*len;g.beginPath();g.moveTo(S/2,S);g.quadraticCurveTo(ax,S-len*.5,ex,ey);g.stroke();
 for(let k=2;k<12;k++){const t=k/12,px=lerp(S/2,ex,t),py=lerp(S,ey,t),w=S*.14*Math.sin(Math.PI*t);g.strokeStyle=G2(lerp(150,230,r()));g.lineWidth=2.2;
  g.beginPath();g.moveTo(px-w,py);g.lineTo(px+w,py-3);g.stroke();}}},[110,145,95]);
const tussockTex=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let k=0;k<28;k++){const a=Math.PI*(.12+.76*k/27),L=S*rq(.55,.92);
 g.strokeStyle=G2(lerp(145,235,r()));g.lineWidth=rq(1.4,2.6);g.beginPath();g.moveTo(S/2,S);g.quadraticCurveTo(S/2-Math.cos(a)*L*.5,S-Math.sin(a)*L*.65,S/2-Math.cos(a)*L,S-Math.sin(a)*L*.9);g.stroke();}},[130,150,120]);
const cottonTex=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let k=0;k<8;k++){const x=S*rq(.2,.8),y=S*rq(.14,.38);
 g.strokeStyle=G2(130);g.lineWidth=1.8;g.beginPath();g.moveTo(S/2+rq(-10,10),S);g.quadraticCurveTo(lerp(S/2,x,.5),S*.6,x,y);g.stroke();
 g.fillStyle=G2(245);g.beginPath();g.arc(x,y,S*rq(.065,.095),0,TAU);g.fill();}},[210,210,200]);
const shrubTex=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let k=0;k<14;k++){const a=Math.PI*(.15+.7*k/13),L=S*rq(.45,.82);
 const ex=S/2-Math.cos(a)*L,ey=S-Math.sin(a)*L;g.strokeStyle=G2(125);g.lineWidth=2.4;g.beginPath();g.moveTo(S/2,S);g.lineTo(ex,ey);g.stroke();
 for(let j=0;j<4;j++){const t=.45+.15*j;g.fillStyle=G2(lerp(160,238,r()));g.beginPath();g.arc(lerp(S/2,ex,t)+rq(-6,6),lerp(S,ey,t)+rq(-5,5),rq(4,7),0,TAU);g.fill();}}},[140,150,130]);
const herbTex=BIO.alphaTex(128,(g,S)=>{g.lineCap='round';for(let k=0;k<9;k++){const x=S*rq(.18,.82),y=S*rq(.22,.56);
 g.strokeStyle=G2(135);g.lineWidth=2;g.beginPath();g.moveTo(S/2+rq(-12,12),S);g.lineTo(x,y);g.stroke();
 g.fillStyle=G2(lerp(185,248,r()));g.beginPath();g.arc(x,y,S*rq(.05,.085),0,TAU);g.fill();}},[170,175,140]);
const padTex=BIO.alphaTex(128,(g,S)=>{for(let k=0;k<18;k++){const a=r()*TAU,d=S*rq(0,.32);
 g.fillStyle=G2(lerp(150,240,r()));g.beginPath();g.arc(S/2+Math.cos(a)*d,S*.62+Math.sin(a)*d*.55,S*rq(.09,.17),0,TAU);g.fill();}},[150,160,145]);
const pc=document.createElement('canvas');pc.width=pc.height=128;{const g=pc.getContext('2d');g.fillStyle='#523e30';g.fillRect(0,0,128,128);
 for(let i=0;i<500;i++){const x=r()*128,y=r()*128;g.fillStyle=r()<.5?'rgba(38,26,18,.5)':'rgba(116,92,70,.4)';g.fillRect(x,y,rq(1,2.5),rq(8,22));}}
const podoBarkTex=new T3.CanvasTexture(pc);podoBarkTex.wrapS=podoBarkTex.wrapT=T3.RepeatWrapping;podoBarkTex.encoding=T3.sRGBEncoding;

// ---------------------------------------------------------------- materials & instanced items
const leaf=(tex,key,sw)=>BIO.leafMat(tex,key,{swayW:'(position.y)',swayA:sw==null?.04:sw,alphaTest:.38});
const MN=NEOW.NAT_M={
 podoSpray:leaf(sprayTex,'podospray',.05),podoBark:BIO.barkMat(podoBarkTex),
 wallfern:leaf(fernSmallTex,'wallfern',.06),steambracken:leaf(fernSmallTex,'steambracken',.07),
 bladderpool:leaf(herbTex,'bladderpool',.04),sintersedge:leaf(tussockTex,'sintersedge',.05),
 epidotecushion:leaf(padTex,'epidotecushion',.008),garnetlichen:leaf(padTex,'garnetlichen',.004),
 steamclubmoss:leaf(padTex,'steamclubmoss',.015),cauldronliverwort:leaf(padTex,'cauldronliverwort',.008),
 cloudberry:leaf(herbTex,'cloudberry',.03),cottongrass:leaf(cottonTex,'cottongrass',.09),
 skarnwillow:leaf(shrubTex,'skarnwillow',.045),marblethyme:leaf(herbTex,'marblethyme',.02),
 frostcoral:leaf(padTex,'frostcoral',.01)
};
BIO.bucket('podobark',MN.podoBark,{label:'Cauldron podocarp trunks'});
const tuft=s=>NWOW.G.tuft(s);
BIO.def('podospray',BIO.geo.frond(3),MN.podoSpray,{label:'Cauldron podocarp foliage'});
BIO.def('wallfern',tuft(.05),MN.wallfern,{label:'Skarn curtain fern'});
BIO.def('steambracken',tuft(.04),MN.steambracken,{label:'Cauldron bracken'});
BIO.def('bladderpool',tuft(.04),MN.bladderpool,{label:'Thermal bladderwort'});
BIO.def('sintersedge',tuft(.05),MN.sintersedge,{label:'Sinter tussock-sedge'});
BIO.def('epidotecushion',tuft(.18),MN.epidotecushion,{label:'Epidote skarn-cushion'});
BIO.def('garnetlichen',tuft(.25),MN.garnetlichen,{label:'Garnet-crust lichen'});
BIO.def('steamclubmoss',tuft(.2),MN.steamclubmoss,{label:'Steam clubmoss'});
BIO.def('cauldronliverwort',tuft(.22),MN.cauldronliverwort,{label:'Cauldron umbrella-liverwort'});
BIO.def('cloudberry',tuft(.08),MN.cloudberry,{label:'Rim cloudberry'});
BIO.def('cottongrass',tuft(.04),MN.cottongrass,{label:'Cauldron cottongrass'});
BIO.def('skarnwillow',tuft(.05),MN.skarnwillow,{label:'Skarn dwarf-willow'});
BIO.def('marblethyme',tuft(.14),MN.marblethyme,{label:'Marble-band thyme'});
BIO.def('frostcoral',tuft(.18),MN.frostcoral,{label:'Rim frost-coral'});

// ---------------------------------------------------------------- podocarp tree builder (skarnpodo & dikeplum)
function buildPodocarp(T,st,lv){
 const S=NEOW.SPECIES[T.sp],H=T.H,n=lv===2?6:3,pts=[],la=T.leanA,le=T.lean;
 BIO.register({name:S.name,key:S.key,x:T.x,z:T.z,y:T.y0,r:T.crownR*.65,h:H+1});
 for(let k=0;k<=n;k++){const t=k/n,b=Math.tan(le)*H*t*t*.45;
  pts.push({x:T.x+Math.cos(la)*b,y:T.y0-.25+(H+.25)*t,z:T.z+Math.sin(la)*b,r:T.rb*(1.25-.82*t),col:bright(C(pick(S.barkC)),rr(.88,1.12))});}
 st.trunk+=BIO.tube('podobark',pts,pts[0].col,{seg:lv===2?7:5,cap:true});
 const tiers=lv===2?5:3,hc=C(pick(S.leaf));
 for(let ti=0;ti<tiers;ti++){
  const f=.38+.6*(ti/(tiers-1||1)),idx=Math.min(n-1,Math.floor(f*n)),p0=pts[idx],p1=pts[idx+1];
  const frac=f*n-idx,bx=lerp(p0.x,p1.x,frac),by=lerp(p0.y,p1.y,frac),bz=lerp(p0.z,p1.z,frac);
  const rad=T.crownR*(1.12-.62*(ti/(tiers-1||1))),cnt=lv===2?ri(5,8):ri(3,5),a0=rr(0,TAU);
  for(let k=0;k<cnt;k++){const a=a0+k/cnt*TAU+rr(-.22,.22),L=rad*rr(.8,1.12);
   BIO.put('podospray',[bx,by,bz],qEuler(rr(-.12,.12),-a,rr(.08,.35)),[L,L*.75,L],bright(vary(hc,.02,.06,.05),rr(.88,1.12)));st.sprays++;}}}

const PSPACE=KSPACE.create({cell:16});
NEOW.PODOCARPS=[];
NEOW.buildPodocarps=function(R,q){
 q=q==null?1:q;const LIST=NEOW.PODOCARPS;LIST.length=0;PSPACE.clear();
 const st={trunk:0,sprays:0,trees:0};const LOD=BIO.radii();
 const ZA=(x,z)=>NEOW.zoneAt?NEOW.zoneAt(x,z):NEOW.at(x,z).zone;
 const warmK=(x,z)=>{const t=NEOW.THERM?NEOW.THERM.excess(x,z):0;return smooth(.3,3.5,t)*(1-smooth(15,24,t));};
 const defs=[
  {sp:2,salt:910,cell:11,pad:3.2,acc:(x,z,Z)=>Z==='grove'?.18+.38*warmK(x,z):Z==='slope'?.09+.14*warmK(x,z):0},
  {sp:3,salt:911,cell:13,pad:2.0,acc:(x,z,Z)=>Z==='talus'?.14:Z==='slope'?.08:Z==='tundra'?.05:0}
 ];
 defs.forEach(D=>{const S=NEOW.SPECIES[D.sp];
  NWOW.place(D.cell,D.salt,(x,z)=>D.acc(x,z,ZA(x,z))*q,(x,y,z,_z,i,j)=>{
   const Z=ZA(x,z);
   if(NWOW.blocked&&NWOW.blocked(x,z,D.pad))return;
   if(PSPACE.some(x,z,D.pad,o=>Math.hypot(x-o.x,z-o.z)<o.r+D.pad))return;
   const F=NEOW.FIELDS(x,z),ZF=NEOW.zoneOf(F);
   if(F.water||F.g>.75||ZF==='mat'||ZF==='sinter'||ZF==='spring'||ZF==='stair'||ZF==='dike'||ZF==='wall'||ZF==='scarp'||ZF==='ice')return;
   const T={x,z,y0:y-.2,sp:D.sp,H:rr(S.H[0],S.H[1]),rb:rr(S.rb[0],S.rb[1]),crownR:rr(S.crownR[0],S.crownR[1]),lean:rr(0,.14),leanA:rr(0,TAU),seed:KRAND.hash(SEED,D.salt,i,j,13),zone:Z};
   T.lv=BIO.lodD(x,z)<LOD.hero?2:1;LIST.push(T);PSPACE.insert({x,z,r:T.crownR*.45+.4},x,z,T.crownR+2);
  },{R,lodMax:LOD.mid});});
 LIST.forEach(T=>{reseed(T.seed);buildPodocarp(T,st,T.lv);st.trees++;});
 return {podocarps:st.trees,sprays:st.sprays,tris:{trunk:st.trunk}};
};

// ---------------------------------------------------------------- native understory, skarn, meadow & crest floor passes
NEOW.buildNativeFloor=function(R,q){
 q=q==null?1:q;const st={plants:0,byKind:{}};const LOD=BIO.radii(),far=LOD.floor[1];
 const BOXES=BIO.host.origin.map(o=>[o[0]-far,o[1]-far,o[0]+far,o[1]+far]);
 const ZA=(x,z)=>NEOW.zoneAt?NEOW.zoneAt(x,z):NEOW.at(x,z).zone;
 const PASSES=[
  {k:'wallfern',salt:960,cell:2.4,pal:P.fernWall,h:[.55,1.15],w:[.9,1.25],acc:Z=>Z==='grove'?.34:Z==='shore'?.18:Z==='talus'?.08:0},
  {k:'steambracken',salt:961,cell:2.6,pal:P.bracken,h:[.75,1.45],w:[.85,1.2],acc:Z=>Z==='grove'?.32:Z==='meadow'?.16:Z==='slope'?.1:0},
  {k:'bladderpool',salt:962,cell:2.2,pal:P.bladder,h:[.22,.42],w:[.75,1.1],acc:Z=>(Z==='mat'?.18:Z==='shore'?.22:0)*BLOOM},
  {k:'sintersedge',salt:963,cell:2.0,pal:P.sedge,h:[.55,1.1],w:[.7,1.05],acc:Z=>Z==='shore'?.38:Z==='mat'?.14:Z==='meadow'?.12:0},
  {k:'epidotecushion',salt:964,cell:2.8,pal:P.cushion,h:[.18,.38],w:[1.1,1.6],acc:Z=>Z==='gully'?.28:Z==='talus'?.22:Z==='fellfield'?.16:0},
  {k:'garnetlichen',salt:965,cell:2.5,pal:P.lichen,h:[.12,.22],w:[1.3,1.9],acc:Z=>Z==='talus'?.3:Z==='gully'?.2:Z==='fellfield'?.22:0},
  {k:'steamclubmoss',salt:966,cell:2.4,pal:P.clubmoss,h:[.18,.36],w:[1.2,1.65],acc:Z=>Z==='grove'?.28:Z==='slope'?.16:Z==='meadow'?.12:0},
  {k:'cauldronliverwort',salt:967,cell:2.2,pal:P.liverwort,h:[.14,.26],w:[1.2,1.7],acc:Z=>Z==='shore'?.26:Z==='grove'?.22:Z==='mat'?.12:0},
  {k:'cloudberry',salt:968,cell:2.4,pal:P.cloudberry,h:[.22,.42],w:[.9,1.25],acc:Z=>(Z==='meadow'?.32:Z==='tundra'?.16:0)*Math.max(.25,BLOOM)},
  {k:'cottongrass',salt:969,cell:2.1,pal:P.cotton,h:[.4,.78],w:[.7,1.05],acc:Z=>Z==='meadow'?.36:Z==='shore'?.24:Z==='gully'?.18:0},
  {k:'skarnwillow',salt:970,cell:3.4,pal:P.willow,h:[.65,1.35],w:[.95,1.35],acc:Z=>Z==='shore'?.22:Z==='gully'?.26:Z==='tundra'?.16:0},
  {k:'marblethyme',salt:971,cell:2.6,pal:P.thyme,h:[.18,.34],w:[1.05,1.45],acc:Z=>(Z==='talus'?.22:Z==='gully'?.18:Z==='tundra'?.12:0)*Math.max(.3,BLOOM)},
  {k:'frostcoral',salt:972,cell:2.6,pal:P.coral,h:[.18,.36],w:[1.0,1.45],acc:Z=>Z==='fellfield'?.3:Z==='tundra'?.18:0}
 ];
 PASSES.forEach(D=>{
  const PTS=[];
  NWOW.place(D.cell,D.salt,(x,z)=>D.acc(ZA(x,z))*q,(x,y,z,_z,i,j)=>{PTS.push([x,y,z,i,j]);},{R,lodMax:far,boxes:BOXES});
  let n=0;
  PTS.forEach(p=>{reseed(KRAND.hash(SEED,D.salt,p[3],p[4]));const h=rr(D.h[0],D.h[1]),w=h*rr(D.w[0],D.w[1]);
   BIO.put(D.k,[p[0],p[1]-.04,p[2]],qEuler(rr(-.08,.08),rr(0,TAU),rr(-.08,.08)),[w,h,w],bright(vary(C(pick(D.pal)),.02,.06,.05),1));n++;});
  st.byKind[D.k]=n;st.plants+=n;
 });
 return st;
};
})();
