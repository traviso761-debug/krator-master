// ================================================================= GALVANIC — species (data + kit items; PLAN.md section 7)
// The battery's life: a native fungoid host whose partner is a wire microbe (PLAN.md section 1: "the life is the wire, not the battery").
// Eighteen native electro-trophic species across five guilds:
//   core circuit   crust, runner, mast, reef, jar
//   anode & ZnS    vitriolmat, sphaleriteweb, sulfurchimney
//   acid & ochre   ochreweir, compassvane, copperplume, vitriolhair
//   deep & flood   cathodetower, ionbladder, greigitesponge, brineshunt
//   tidal & toe    tidevalve, gossanseep
// Strictly zero bioluminescence / zero emissive anywhere: all sheen is thin-film oxide tarnish (BIO.iridBarkMat) or mineral specular.
// Everything here is DATA and kit definitions; placement is 60-galvanic-place.js.
BIO.kit('galvanic');
var GALV={PHYS:GALV_PHYS,SITES:GALV_SITES};
(function(){
 const {TAU,clamp}=BIO.fn;
 const T3=BIO.host.THREE,C=h=>new T3.Color(h);GALV.C=C;
 const H=(seed,a,b,salt)=>KRAND.unit(KRAND.hash(seed>>>0,a|0,b|0,salt|0));
 const K=(r,o)=>Object.assign({climate:'hypertropic',aridity:'semiarid',abyssal:true,riparian:r,koppen:['XV','XA','XS'],holy:false,shared:null,alien:true,native:true,energy:'galvanic',
  partner:'wire microbe (a cable-bacterium-like filament)'},o||{});
 const HV=(wood,edible,medicinal,note,fruit)=>({wood:wood||'none',edible:edible||[],medicinal:!!medicinal,note:note||'',notes:note||'',fruit:fruit||''});

 // ---------------------------------------------------------------- palettes (sRGB hex; all >= 2% linear albedo + mapped, zero soot)
 const PAL=GALV.PAL={
  crust:[0x2a2622,0x322c26,0x3a322a,0x443a2e],crustLive:[0x746232,0x84723a,0x64562c],crustDead:[0x6e6a64,0x7c7872,0x625e58],
  sulfur:[0xdcc442,0xe4cc4c,0xceb43a,0xead65c],sulfurDead:[0xc8c0a0,0xb8b090],
  mast:[0x9c8442,0xa88e4a,0x8c763a,0x7c6c3c],frill:[0xd8d4c4,0xe2dccc,0xcac6b6],
  reef:[0x302c26,0x3a342c,0x2a2622,0x443c30],reefDead:[0x524e4a,0x5e5a54],
  jar:[0x8c5620,0x9e6426,0x7a4a1c],jarSpent:[0x6a6660,0x78746e],
  vitriol:[0x2e8c8e,0x3a9e98,0x4cb0aa,0x8ec4c0],vitriolCryst:[0xa8dad6,0x6ac0bc,0xc8e8e4],
  webLace:[0xca8a2a,0xda9c36,0xb67822],webHub:[0x92541a,0xa66420,0x7e4616],
  sulfVent:[0xe4cc3c,0xd6ba30,0xeee054],
  ochre:[0xc85e20,0xd87428,0xb64e1c,0xe08a32],
  vane:[0x625a4c,0x726856,0x564e42],vaneBlade:[0x7c725c,0x8e8268,0x6c6450],
  plumeStem:[0x8e6838,0x9e7642,0x7c5a30],plumeGill:[0x2e7c8a,0x46689a,0x2c8a76,0x6e548e],
  hair:[0x689a38,0x588e42,0x78a63e,0x4c8248],hairHold:[0x387868,0x428876],
  tower:[0x484038,0x564c42,0x3c3630],towerCrown:[0x7c683c,0x8c7644,0x6c5a34],
  ionSac:[0xcc7e26,0xdc9030,0xb46c1e],ionSpent:[0x78644c,0x6c5a46],
  sponge:[0x48443e,0x565048,0x3e3a36],spongePore:[0x6c604c,0x7a6c56],
  shunt:[0xdec644,0xd0b638,0xe6d254],shuntStilt:[0x6c5c3a,0x7c6a42],
  valve:[0x7c442a,0x8e5032,0x6a3a24],valveLip:[0xdabc44,0xc8ac3a],
  seepSkirt:[0x72343a,0x843e44,0x622e36,0x8e4c3c],seepThroat:[0x8e482c,0x7c3e26]};

 // ---------------------------------------------------------------- the 18 electro-trophic species (0.05-3.2 m stature)
 const SPECIES=GALV.SPECIES=[
  // Core 5 circuit species (PLAN.md section 7)
  {key:'crust',name:'Wire crust',how:'a dark iron-zinc sulfide crust a few millimetres thick filling the contact lines where sphalerite and pyrite grains meet, branching like a printed circuit board; brassy where wet, grey and dead under deep flood brine',
   items:['gvcrust'],tags:K('both',{acid:[1.6,4.5],guild:'contact',maxH:.08})},
  {key:'runner',name:'Sulfur runner',how:'the insulated roots made visible: yellow cords of elemental sulfur 1-4 cm thick laid across the oxidising mud from a sphalerite anode patch to a pyrite cathode, bundled where cells share a trunk line',
   items:['gvrunner'],tags:K('no',{acid:[1.6,4.5],guild:'contact',maxH:.12})},
  {key:'mast',name:'Brass mast',how:'a rod 0.2-1.4 m tall standing on pyrite in shallow acid streams, armoured in pyrite and greigite with a peacock oxide tarnish and crowned by a pale oxygen-reducing frill',
   items:['gvmast','gvfrill'],tags:K('yes',{acid:[1.6,4.0],guild:'ochre',maxH:1.45})},
  {key:'reef',name:'Cell reef',how:'knobbly bronze-black mounds 0.5-3.0 m tall of millennial cathodic oxyhydroxide crust accreted at 0.1-0.25 mm a year over dead masts, wearing an iridescent oxide tarnish',
   items:['gvreef'],tags:K('yes',{acid:[1.6,4.0],guild:'flood',maxH:3.05})},
  {key:'jar',name:'Store jar',how:'a fist- to melon-sized capacitor bladder along flood-line runners banking electrons in mixed-valence magnetite slurry, taut and amber-dark after the dry season and slack after the flood',
   items:['gvjar'],tags:K('both',{acid:[1.6,4.5],guild:'flood',maxH:.36})},

  // Guild 1: Anode & sulfide-grain guild (ZnS / low-pH seepage)
  {key:'vitriolmat',name:'Vitriol mat',how:'a compact 0.05-0.22 m blue-green chalcanthite and white goslarite salt-excreting anode cushion that crystallises excess Zn2+ and Cu2+ sulfates onto porous mineral spires around dissolving sphalerite patches',
   items:['gvvitmat','gvvitcryst'],tags:K('no',{acid:[1.6,3.8],guild:'anode',maxH:.24})},
  {key:'sphaleriteweb',name:'Sphalerite web',how:'a 0.05-0.28 m translucent honey-amber sulfur-resin filament lattice spun tightly over raw sulfide outcrops and chimney rubble to seal micro-fractures against abiotic short-circuiting',
   items:['gvwebmat','gvwebhub'],tags:K('no',{acid:[1.6,4.2],guild:'anode',maxH:.28})},
  {key:'sulfurchimney',name:'Sulfur chimney',how:'a 0.18-0.85 m clustered hollow collar of bright elemental sulfur bleeding warm H2S oxidation vapour around pH 1.6-3.4 mound toes and seep fractures',
   items:['gvsulfcone','gvsulflip'],tags:K('both',{acid:[1.6,3.6],guild:'anode',maxH:.85})},

  // Guild 2: Acid stream & pH 2.8-4 ochre-drop guild
  {key:'ochreweir',name:'Ochre weir',how:'a stepped 0.12-0.55 m rust-orange schwertmannite and jarosite rimstone-building shelf colony that dams shallow acid runs where dilution lifts pH across 2.8-4.0',
   items:['gvweirshelf','gvweirlip'],tags:K('yes',{acid:[2.6,4.2],guild:'ochre',maxH:.55})},
  {key:'compassvane',name:'Compass vane',how:'parallel 0.18-0.75 m rows of flat single-domain greigite-ribbed blades aligned between acid stream flow and Krator\'s magnetic meridian to harvest laminar boundary oxygen',
   items:['gvvanecomb','gvvaneblade'],tags:K('yes',{acid:[1.8,4.2],guild:'ochre',maxH:.75})},
  {key:'copperplume',name:'Copper plume',how:'a 0.22-0.95 m feathery peacock-bornite and chalcopyrite cathode gill tuft waving in swift vitriol riffles and spring outflows to maximise dissolved-oxygen capture',
   items:['gvplumerod','gvplumefrond'],tags:K('yes',{acid:[1.6,3.8],guild:'ochre',maxH:.95})},
  {key:'vitriolhair',name:'Vitriol hair',how:'a 0.06-0.38 m streaming acid-green filamentous mat anchored by chalcanthite holdfasts and trailing downstream in pH 1.6-4.0 channels and terrace lips',
   items:['gvhairstream','gvhairhold'],tags:K('yes',{acid:[1.6,4.0],guild:'ochre',maxH:.38})},

  // Guild 3: Submerged deep-cell & seasonal anoxic flood guild
  {key:'cathodetower',name:'Cathode tower',how:'a fluted 0.65-3.10 m bronze-black magnetite and goethite chimney stack standing in shallow metal brine to pipe electrons from buried anoxic sulfide mud up into oxygenated air',
   items:['gvtowerstack','gvtowercrown'],tags:K('yes',{acid:[1.6,4.4],guild:'brine',maxH:3.15})},
  {key:'ionbladder',name:'Ion bladder',how:'clustered 0.10-0.48 m translucent-amber osmotic membrane sacs banking H+ and bisulfate proton gradients across seasonal flood hollows and bathtub-ring shelves',
   items:['gvionsac','gvionstem'],tags:K('yes',{acid:[1.8,4.5],guild:'flood',maxH:.48})},
  {key:'greigitesponge',name:'Greigite sponge',how:'a 0.12-0.62 m knotted magnetic iron-sulfide floor cushion studded with pore chimneys on seasonal anoxic flood muds and drowned reducing troughs',
   items:['gvsponge','gvspongepore'],tags:K('both',{acid:[1.8,4.5],guild:'flood',maxH:.62})},
  {key:'brineshunt',name:'Brine shunt',how:'a 0.25-1.25 m segmented sulfur-sheathed cable-bridge arching on tarnished sulfide stilts across pooled brine pans so trunk currents bypass conductive salt water without shorting',
   items:['gvshuntseg','gvshuntstilt'],tags:K('yes',{acid:[1.8,4.5],guild:'brine',maxH:1.25})},

  // Guild 4: Tidal-libration crack & gossan-toe boundary guild
  {key:'tidevalve',name:'Tide valve',how:'a 0.12-0.52 m pleated leathery sphincter bulb straddling tidal fault cracks that gapes at the sidereal libration peak (GALV_PHYS.tide) to exhale zinc sulfate and draw fresh oxygenated acid down to the ore',
   items:['gvvalvebulb','gvvalvelip'],tags:K('both',{acid:[1.6,4.2],guild:'tidal',maxH:.52})},
  {key:'gossanseep',name:'Gossan seep collar',how:'a 0.14-0.68 m rainbow-tarnished turgite and specular-hematite ruffled collar strictly hugging the wet redox toe below the gossan water-table line, never ascending onto leached dry caps',
   items:['gvseepskirt','gvseepthroat'],tags:K('yes',{acid:[1.6,3.8],guild:'tidal',maxH:.68})}];
 SPECIES.forEach((S,i)=>{S.i=i;});

 GALV.HARVEST={
  crust:HV('none',[],false,'Scraped iron-zinc sulfide contact crust roasted as a smelting flux reagent and matte-black ceramic stain.','reagent'),
  runner:HV('fuel',[],false,'Dead elemental-sulfur sheaths stripped cleanly from the mud as battery-grade sulfur reagent and blue-burning tinder.','reagent'),
  mast:HV('none',[],false,'Pyrite- and greigite-armoured cathode rods ground as a sulfide ore indicator and brassy pigment; ochre waders crop the soft pale frills.',''),
  reef:HV('none',[],false,'Millennial cathodic oxyhydroxide crust flaked sparingly for Lizardmen oxblood lacquer pigment and iron-mordant dye.',''),
  jar:HV('none',[],false,'Mixed-valence magnetite-slurry bladders tapped for wet-cell capacitor electrolyte reagent; a cut sac bleeds rust and gives a 0.4 V tingle.','reagent'),
  vitriolmat:HV('none',[],true,'Excreted blue chalcanthite and white goslarite salt crust scraped as antiseptic wound wash, hide-currying mordant, and copper-blue pigment.','reagent'),
  sphaleriteweb:HV('resin',[],false,'Cross-linked sulfur-amber insulating resin melted into acid-proof caulking varnish and dielectric coil sealant.','reagent'),
  sulfurchimney:HV('fuel',[],true,'Sublimed flower-of-sulfur vent collars gathered for acid distillation reagent, vulcanising flux, and antiparasitic skin salve.','reagent'),
  ochreweir:HV('none',[],false,'Biogenic schwertmannite and jarosite rimstone shelves levigated into warm golden-ochre pigment and waterproof leather stain.',''),
  compassvane:HV('none',[],false,'Aligned single-domain greigite keel ribs prized by Rift surveyors as lodestone compass needles and magnetic prospecting indicators.','reagent'),
  copperplume:HV('none',[],false,'Peacock-tarnished bornite and chalcopyrite gill tufts calcined as a copper bio-ore indicator and iridescent green-violet glaze colorant.','reagent'),
  vitriolhair:HV('cordage, weaving',[],false,'Acid-cured mineralised sheath fibres retted in brine and spun into rot-proof acid-resistant filter cloth and chemical carboy wicks.',''),
  cathodetower:HV('none',[],false,'Dense bronze-black magnetite and goethite chimney segments sawn into corrosion-proof electrolytic anodes and assaying touchstones.','reagent'),
  ionbladder:HV('none',[],true,'Selective proton-exchange bladder membranes cured as osmotic dialysis skins, battery separators, and caustic-burn poultice wraps.','reagent'),
  greigitesponge:HV('none',[],false,'Knotted magnetic iron-sulfide skeletons dried as heavy-metal-sorbing filter sponges and catalytic reactor beds.','reagent'),
  brineshunt:HV('cordage, resin',[],false,'Segmented sulfur-elastomer cable sheaths split lengthwise into waterproof conduit sleeves and acid-proof gasket rings.',''),
  tidevalve:HV('leather',[],false,'Thick acid-tanned sphincter rinds cured into vitriol-proof alchemist aprons, pump diaphragms, and sidereal tide-clock tells.',''),
  gossanseep:HV('none',[],false,'Iridescent turgite and specular-hematite collars tracing the exact water-table sulfide contact for prospectors and ground into polishing rouge.','reagent')};
 SPECIES.forEach(S=>{S.tags.harvest=GALV.HARVEST[S.key];});
 const byKey={};SPECIES.forEach(S=>{byKey[S.key]=S;});GALV.byKey=byKey;
 GALV.plantOfItem=it=>{for(const S of SPECIES)if(S.items.indexOf(it)>=0)return S;return null;};
 GALV.speciesOfItem=GALV.plantOfItem;

 // ---------------------------------------------------------------- materials (100% mapped via BIO.libSwap; 0 emissive; 0 rng draws)
 const grey=(n,seed)=>typeof document==='undefined'?new T3.Texture():BIO.canvasTex(n,n,(g,w,h)=>{
  const d=g.createImageData(w,h);for(let i=0;i<w*h;i++){const v=198+(H(seed,i%w,(i/w)|0,0x71)-.5)*50;d.data[i*4]=d.data[i*4+1]=d.data[i*4+2]=clamp(v,0,255);d.data[i*4+3]=255;}g.putImageData(d,0,0);});
 const cardFb=seed=>typeof document==='undefined'?new T3.DataTexture(new Uint8Array([212,212,212,255]),1,1,T3.RGBAFormat):BIO.alphaTex(128,(g,S)=>{
  g.fillStyle='rgba(216,216,216,1)';for(let k=0;k<28;k++){const x=S*(.16+.68*H(seed,k,1,0x81)),y=S*(.14+.72*H(seed,k,2,0x81)),r=S*(.06+.05*H(seed,k,3,0x81));
   g.beginPath();g.ellipse(x,y,r,r*.48,H(seed,k,4,0x81)*TAU,0,TAU);g.fill();}},[180,180,180]);
 const solid=sd=>{const m=BIO.solidMat(grey(64,sd));m.vertexColors=true;return m;};
 const std=(sd,rough,metal)=>new T3.MeshStandardMaterial({color:0xffffff,map:grey(64,sd),roughness:rough,metalness:metal,emissive:0x000000,emissiveIntensity:0,vertexColors:true,side:T3.DoubleSide});
 const M=GALV.M={
  sulfide:solid(11),
  sulfur:solid(12),
  tarnish:BIO.iridBarkMat(grey(64,13),'gv-tarnish',[1.14,1.02,.76],[.58,.72,1.58]),
  brine:BIO.iridBarkMat(grey(64,14),'gv-brine',[1.06,.92,.74],[.52,.84,1.38]),
  amber:std(15,.22,.04),
  vitriol:std(16,.34,.06),
  ochre:solid(17),
  sponge:solid(18),
  valve:std(19,.46,.05),
  weblace:BIO.leafMat(cardFb(21),'gv-weblace',{swayW:'0.0',swayA:0,alphaTest:.36}),
  vanefin:BIO.leafMat(cardFb(22),'gv-vanefin',{swayW:'(position.y)',swayA:.015,alphaTest:.38}),
  plumecard:BIO.leafMat(cardFb(23),'gv-plumecard',{swayW:'(position.x)',swayA:.055,alphaTest:.38}),
  haircard:BIO.leafMat(cardFb(24),'gv-haircard',{swayW:'(position.x)',swayA:.075,alphaTest:.35})};
 GALV.SWAP=BIO.libSwap('galvanic',M);
 M.solid=M.sulfide;M.jar=M.amber;

 // ---------------------------------------------------------------- single-line BIO.def items (32 disjoint gv* items)
 BIO.def('gvcrust',BIO.fung.crust({lobes:5,lobeA:.42,seg:10,rings:1,seed:4411}),M.sulfide,{label:'Wire crust'});
 BIO.def('gvrunner',BIO.fung.stalk({r0:1,r1:1,ribs:0,seg:5,rings:1}),M.sulfur,{label:'Sulfur runner'});
 BIO.def('gvmast',BIO.fung.stalk({r0:.035,r1:.022,ribs:5,ribA:.18,seg:7,rings:4,bend:.05}),M.tarnish,{label:'Brass mast'});
 BIO.def('gvfrill',BIO.fung.cap({form:'funnel',h:.12,seg:12,rings:2,wav:7,wavA:.32,under:'none',seed:4412}),M.sulfide,{label:'Brass mast (the frill)'});
 BIO.def('gvreef',BIO.fung.cap({form:'dome',h:.75,seg:14,rings:5,lump:.5,under:'none',seed:4413}),M.tarnish,{label:'Cell reef'});
 BIO.def('gvjar',BIO.fung.bladder({swell:.85,neck:.25,pleats:0,seg:9,rings:5,h:1}),M.amber,{label:'Store jar'});
 BIO.def('gvvitmat',BIO.fung.cap({form:'dome',h:.36,seg:12,rings:3,lump:.28,wav:6,wavA:.06,under:'none',uv:'planar',seed:4414}),M.vitriol,{label:'Vitriol mat cushion'});
 BIO.def('gvvitcryst',BIO.fung.tube({n:6,r:.11,hMin:.45,spread:.32,seg:5,rimK:1.25,seed:4415}),M.vitriol,{label:'Vitriol mat efflorescence'});
 BIO.def('gvwebmat',BIO.geo.mat(),M.weblace,{sward:false,label:'Sphalerite web filament lattice'});
 BIO.def('gvwebhub',BIO.fung.crust({lobes:6,lobeA:.28,seg:12,rings:2,seed:4416}),M.amber,{label:'Sphalerite web resin node'});
 BIO.def('gvsulfcone',BIO.fung.tube({n:4,r:.16,hMin:.52,spread:.24,seg:7,rimK:1.2,seed:4417}),M.sulfur,{label:'Sulfur chimney vent'});
 BIO.def('gvsulflip',BIO.fung.cap({form:'funnel',h:.22,seg:10,rings:2,wav:5,wavA:.14,under:'none',seed:4418}),M.sulfur,{label:'Sulfur chimney collar'});
 BIO.def('gvweirshelf',BIO.fung.bracket({arc:Math.PI*1.15,seg:10,thick:.26,droop:.14,wav:5,wavA:.06,lump:.12,seed:4419}),M.ochre,{label:'Ochre weir rimstone shelf'});
 BIO.def('gvweirlip',BIO.fung.cap({form:'disc',h:.18,seg:12,rings:3,wav:6,wavA:.08,under:'pores',seed:4420}),M.ochre,{label:'Ochre weir step pan'});
 BIO.def('gvvanecomb',BIO.fung.comb({w:1,d:.26,tilt:.12,lobes:4,seg:6}),M.tarnish,{label:'Compass vane greigite rib'});
 BIO.def('gvvaneblade',BIO.geo.bloom(),M.vanefin,{sward:false,label:'Compass vane meridian blade'});
 BIO.def('gvplumerod',BIO.fung.stalk({r0:.05,r1:.028,ribs:4,ribA:.14,seg:6,rings:3,bend:.08}),M.tarnish,{label:'Copper plume cathode stem'});
 BIO.def('gvplumefrond',BIO.geo.frond(3),M.plumecard,{sward:false,label:'Copper plume bornite gill'});
 BIO.def('gvhairstream',BIO.geo.frond(4),M.haircard,{sward:false,label:'Vitriol hair acid streamer'});
 BIO.def('gvhairhold',BIO.fung.crust({lobes:5,lobeA:.25,seg:10,rings:2,seed:4421}),M.vitriol,{label:'Vitriol hair holdfast'});
 BIO.def('gvtowerstack',BIO.fung.stalk({r0:.16,r1:.09,ribs:7,ribA:.22,seg:10,rings:6,bend:.03}),M.brine,{label:'Cathode tower chimney stack'});
 BIO.def('gvtowercrown',BIO.fung.tube({n:5,r:.14,hMin:.48,spread:.22,seg:6,rimK:1.18,seed:4422}),M.tarnish,{label:'Cathode tower orifice crown'});
 BIO.def('gvionsac',BIO.fung.pod({tip:.28,h:1.35,seg:9,rings:5}),M.amber,{label:'Ion bladder proton sac'});
 BIO.def('gvionstem',BIO.fung.crust({lobes:6,lobeA:.22,seg:10,rings:2,seed:4423}),M.sulfur,{label:'Ion bladder basal seal'});
 BIO.def('gvsponge',BIO.fung.cap({form:'dome',h:.58,seg:12,rings:4,lump:.38,ribs:6,ribK:.82,under:'pores',seed:4424}),M.sponge,{label:'Greigite sponge cushion'});
 BIO.def('gvspongepore',BIO.fung.tube({n:5,r:.12,hMin:.4,spread:.28,seg:5,rimK:1.1,seed:4425}),M.sulfide,{label:'Greigite sponge oscula'});
 BIO.def('gvshuntseg',BIO.fung.stalk({r0:1,r1:1,ribs:6,ribA:.16,seg:7,rings:2}),M.sulfur,{label:'Brine shunt insulated cable'});
 BIO.def('gvshuntstilt',BIO.fung.pod({tip:.45,h:1.4,seg:7,rings:4}),M.brine,{label:'Brine shunt terminal stilt'});
 BIO.def('gvvalvebulb',BIO.fung.bladder({swell:.72,neck:.38,pleats:7,pleatA:.12,seg:10,rings:5,h:1.15,seed:4426}),M.valve,{label:'Tide valve sphincter bulb'});
 BIO.def('gvvalvelip',BIO.fung.cap({form:'funnel',h:.24,seg:10,rings:2,wav:7,wavA:.16,under:'none',seed:4427}),M.sulfur,{label:'Tide valve orifice lip'});
 BIO.def('gvseepskirt',BIO.fung.cap({form:'funnel',h:.42,seg:14,rings:3,wav:9,wavA:.18,lump:.15,under:'pores',seed:4428}),M.tarnish,{label:'Gossan seep turgite collar'});
 BIO.def('gvseepthroat',BIO.fung.tube({n:3,r:.15,hMin:.55,spread:.18,seg:6,rimK:1.15,seed:4429}),M.valve,{label:'Gossan seep redox throat'});
})();
