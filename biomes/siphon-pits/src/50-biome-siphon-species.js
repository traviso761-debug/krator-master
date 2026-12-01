// ================================================================= SIPHON PITS — species (data + kit items; PLAN.md sections 3 and 4)
// The Siphon lineage come down into the pits, and its 11 machine-wax, CO2-maar, cold-scarp and geothermal-shore xeno cousins (18 species total: 14 native
// xeno, 4 shared cold/riparian):
//   MAAR INVERSION GUILD (pitfloor): woolly siphon (BIO.kin('throne.siphon') in a shaggy machine-wax pelt, the sole tree: true species, capped at 250),
//     siphon felt, suture gall, wax-pot cistern, bellows-root bladder, sulfur-wax vent collar, chimney-spore candle, condensate-veil curtain.
//   COLD SCARP & ARETE GUILD (scarp, arete, upland terraces; zero trees): rim-wax thermal crust, dwarf frost-siphon, frost-polygon cord-rib,
//     rime-feather wirebush, alongside cushion moss, orange rock lichen and scree sedge.
//   MELTWATER BRAID & OSTRUKH POLYNYA SHORE GUILD (terraces, polynya; zero trees): steam-lead wax bladder, wax-sheathed braid-straw, dwarf blue willow,
//     and the crops kits/crops gives Region 98 (CROPS.forBiome('siphon-pits'); 80-host-plan picks them, 60 plants them).
// Tags follow the project rule (climate / aridity / abyssal / riparian / Koppen) plus `heat` (the ground's band, degC), `native`, `alien` and `tree`
// (the tree rule: SIPHON_TREECAP, 40). Every material carries a non-null procedural fallback map so external kin readers (biomes/slabfields) never error
// or hit BIO.sootItems when KMAT.packed('siphon', slot) is absent. Placement is 60-biome-siphon-place.js.
BIO.kit('siphon');
var SIPHON={SITES:SIPHON_SITES,STATIONS:SIPHON_STATIONS,SOUND:SIPHON_SOUND,TREECAP:SIPHON_TREECAP,TREES:[]};
(function(){const {TAU}=BIO.fn;
const T3=BIO.host.THREE,C=h=>new T3.Color(h);SIPHON.C=C;
const K=(c,a,r,kp,o)=>Object.assign({climate:c,aridity:a,abyssal:false,riparian:r,koppen:kp,holy:false,shared:null,alien:true,native:true,tree:false},o||{});
const HV=(wood,edible,medicinal,note)=>({wood,edible:edible||[],medicinal:!!medicinal,note:note||''});
// ---------------------------------------------------------------- palettes (sRGB hex; all lit unmapped-safe tones well above soot threshold)
const PAL=SIPHON.PAL={
 fleece:[0xb88440,0xc8944c,0xa87436,0xd0a058,0x9a6a32],fleeceTip:[0xd8a85a,0xe0b468,0xc8964a],
 felt:[0x9aa864,0x8e9c5a,0xa6b072,0xa8a868,0x86965a],feltDry:[0xb0a070,0xbca880],
 gall:[0xd8a050,0xe4b060,0xc88c40,0xecc078],
 waxpot:[0xd69842,0xe2a852,0xc48636,0xebb866],waxpotLip:[0xe8bc6e,0xf0c87c,0xdcae5c],
 bellows:[0x8c7858,0x9a8462,0x7e6c4e,0xa6906c],bellowsValve:[0xb88444,0xc89452,0xa47438],
 ventcollar:[0xd8b43c,0xe4c24a,0xc69e30,0xecd05c],ventflue:[0xe6c850,0xd4ae38,0xf0d668],
 chimneyspore:[0xc89c58,0xd6aa66,0xb88c4a,0xe0b874],chimneyCap:[0xda9e46,0xe6ae56,0xc88e3c],
 veilAnchor:[0xc88e42,0xd89e50,0xb87e38],veil:[0xe2b264,0xedc074,0xd4a254],
 rimcrust:[0x5e442c,0x6e5034,0x523c28,0x7c5a3a],rimbead:[0xdc9e44,0xe8ae54,0xc88c38],
 frostsiphon:[0xc49250,0xd2a05e,0xb48244,0xdeae6c],frostlip:[0xe2b468,0xedc078,0xd4a458],
 polyrib:[0x9a8e76,0xa89a82,0x8c806a,0xb4a68e],polynode:[0xd09848,0xdca858,0xc0883c],
 rimebush:[0xb89a68,0xc6a876,0xa88c5c,0xd2b684],rimestem:[0x7e6444,0x8c704e,0x70583c],
 steambladder:[0xe0a44c,0xecb45c,0xd29440,0xf2c26e],steamcollar:[0xb48440,0xc2924c,0xa47636],
 braidstraw:[0xc8a862,0xd6b670,0xb89854,0xe0c27c],braidsheath:[0xa88246,0xb89052,0x98743c],
 cushion:[0x8a9a5a,0x96a664,0x7e8e50,0xa2b070],lichen:[0xc87a3a,0xd08a48,0xb86e34,0xd89a58],
 sedge:[0xa89a6a,0xb4a676,0x9a8c60],willow:[0x8aa0b4,0x98acbe,0x7a90a6,0xa4b8c8],
 grain:[0xc8b070,0xd4bc7a,0xbca464],pulse:[0x6a8a44,0x76964c,0x5e7e3c],tuber:[0x4e6a3a,0x5a7644,0x46603a]};
// ---------------------------------------------------------------- the 18 species (disjoint items; 14 native xeno + 4 shared cold/riparian; 1 tree)
const SPECIES=SIPHON.SPECIES=[
 {key:'woollysiphon',name:'Woolly siphon (Siphonostoma velosum)',alien:true,native:true,
  how:'the Throne\'s siphon tree come down into the maars: a hollow chimney trunk 20-30 m tall venting the diatreme\'s steam from its flared lip, wrapped in a shaggy pelt of machine-wax 15 cm deep that sheds the acid condensate and the cold downdraughts; communal groves on the warm ground',
  items:['spfleece','spfringe'],kin:'throne.siphon',tags:K('temperate','subhumid','no',['Cfa'],{heat:[22,60],tree:true,stations:['pitfloor']})},
 {key:'siphonfelt',name:'Siphon felt',alien:true,native:true,
  how:'a spongy native turf, a felt of hollow threads matted over the pit floors, warm and damp under the deck; it browns and thins on the hot ground and dies over 60 degC',
  items:['spfelt','spfelthum'],tags:K('temperate','subhumid','no',['Cfa'],{heat:[10,60],stations:['pitfloor']})},
 {key:'suturegall',name:'Suture gall',alien:true,native:true,
  how:'fleshy amber bulbs that store wax, growing in rows along the damp fractures of the columnar basalt at the walls\' foot, where the deck\'s condensate runs down',
  items:['spgall'],tags:K('temperate','humid','no',['Cfa'],{heat:[12,45],stations:['pitfloor']})},
 {key:'waxpot',name:'Wax-pot cistern (Ceramphora guttata)',alien:true,native:true,
  how:'fluted amber machine-wax condensate cistern cups ringed beneath the drip-lines of woolly-siphon crowns, catching warm mist runoff in pleated urns',
  items:['spwaxpot','spwaxpotlip'],tags:K('temperate','subhumid','no',['Cfa'],{heat:[20,52],stations:['pitfloor']})},
 {key:'bellowsroot',name:'Bellows-root bladder (Pneumatorhiza follis)',alien:true,native:true,
  how:'pleated CO2-pumping pneumatic root-bladders clustered on 18-45 degC spongy maar ground, flexing slowly with soil-gas pressure to ventilate buried rhizomes',
  items:['spbellows','spbellowsvalve'],tags:K('temperate','subhumid','no',['Cfa'],{heat:[18,45],stations:['pitfloor']})},
 {key:'acidventcollar',name:'Sulfur-wax vent collar (Thiocera crateris)',alien:true,native:true,
  how:'crusty yellow-ochre sulfur-wax collars and squat chimneylets ringing 45-68 degC fumarolic hot spots and mud-pot aprons where siphon felt thins out',
  items:['spventcollar','spventflue'],tags:K('temperate','subhumid','no',['Cfa'],{heat:[45,68],stations:['pitfloor']})},
 {key:'chimneyspore',name:'Chimney-spore candle (Ceratubea procera)',alien:true,native:true,
  how:'tall hollow wax-coated spore-candles rising 0.8-1.8 m through calm maar-floor mist to loft spores into convective thermal plumes; an herbaceous column, never a tree',
  items:['spchimneyspore','spchimneycap'],tags:K('temperate','subhumid','no',['Cfa'],{heat:[16,48],stations:['pitfloor']})},
 {key:'condensateveil',name:'Condensate-veil curtain (Velicera pendula)',alien:true,native:true,
  how:'amber-beaded hanging wax-thread curtains anchored to fleshy holdfast shelves on damp columnar basalt walls below the inversion lid beside suture galls',
  items:['spveilanchor','spveil'],tags:K('temperate','humid','no',['Cfa'],{heat:[10,42],stations:['pitfloor']})},
 {key:'rimwaxcrust',name:'Rim-wax thermal crust (Melanocera glacialis)',alien:true,native:true,
  how:'dark-rimmed amber-hearted thermal-absorbing hydrocarbon crusts clinging to wind-scoured basalt column faces and blizzard-swept arete blocks',
  items:['sprimcrust','sprimbead'],tags:K('polar','arid','no',['Dfc','ET'],{heat:[-35,10],stations:['scarp','arete']})},
 {key:'frostsiphon',name:'Dwarf frost-siphon (Siphonostoma nanum)',alien:true,native:true,
  how:'squat 0.2-0.5 m insulated wax-dome dwarf cousin of the woolly siphon hugging subzero rock cracks and leeward basalt pockets on the scarp and arete',
  items:['spfrostsiphon','spfrostlip'],tags:K('cold..polar','semiarid','no',['Dfc','ET'],{heat:[-28,12],stations:['scarp','arete']})},
 {key:'polygonrib',name:'Frost-polygon cord-rib (Cordicera polygona)',alien:true,native:true,
  how:'spongy grey-amber insulating hydrocarbon cords colonizing frost-polygon troughs and periglacial stone-net hollows across the scarp, arete and upper terraces',
  items:['sppolyrib','sppolynode'],tags:K('cold..polar','semiarid','no',['Cwb','Dfc','ET'],{heat:[-30,14],stations:['scarp','arete','terraces']})},
 {key:'rimefeatherbush',name:'Rime-feather wirebush (Pterocera rigida)',alien:true,native:true,
  how:'stiff wire-branched 0.3-0.7 m wax-twigged sub-shrub whose springy hydrophobic twigs shed blizzard rime on talus fans, ledges and cold terrace risers',
  items:['sprimebush','sprimestem'],tags:K('cold..polar','semiarid','no',['Cwb','Dfc','ET'],{heat:[-26,16],stations:['scarp','arete','terraces']})},
 {key:'polynyabladder',name:'Steam-lead wax bladder (Vesicera ostrukhensis)',alien:true,native:true,
  how:'warm-amber translucent wax-bladder clusters colonizing steaming geothermal shore-leads, beach spring aprons and warm qanat outfalls on Lake Ostrukh and seep bars',
  items:['spsteambladder','spsteamcollar'],tags:K('temperate..cold','subhumid','yes',['Cwb'],{heat:[4,44],stations:['polynya','terraces']})},
 {key:'braidstraw',name:'Wax-sheathed braid-straw (Siphonocallamus riparius)',alien:true,native:true,
  how:'hollow machine-wax-sheathed culm tufts 0.5-1.3 m tall lining glacial meltwater braids, qanat channels and warm shore seeps',
  items:['spbraidstraw','spbraidsheath'],tags:K('temperate..cold','subhumid','yes',['Cwb'],{heat:[-12,32],stations:['terraces','polynya']})},
 {key:'cushionmoss',name:'Cushion moss',alien:false,native:false,
  how:'tight olive cushions in the lee of every block on the scarp and the plateau, the frost polygons\' troughs and the ravine\'s scree',
  items:['spcushion'],tags:K('polar','semiarid','no',['Cwb','Dfc','ET'],{alien:false,native:false,heat:[-30,12],stations:['scarp','arete','terraces','polynya']})},
 {key:'rocklichen',name:'Orange rock lichen',alien:false,native:false,
  how:'orange crusts on the basalt\'s faces and the knife-edge\'s blocks, brightest on the windward rime-free side',
  items:['splichen'],tags:K('polar','arid','no',['Dfc','ET'],{alien:false,native:false,heat:[-40,10],stations:['scarp','arete']})},
 {key:'screesedge',name:'Scree sedge',alien:false,native:false,
  how:'tawny sedge tussocks on the talus, lee pockets and fans, the hardy graminoid of the cold stations',
  items:['spsedge'],tags:K('polar','semiarid','no',['Cwb','Dfc','ET'],{alien:false,native:false,heat:[-30,15],stations:['scarp','arete','terraces','polynya']})},
 {key:'bluewillow',name:'Dwarf blue willow',alien:false,native:false,
  how:'a knee-high grey-blue willow on the braids\' banks and bars, the meltwater\'s own shrub (an Earth willow gone wild; a shrub, not a tree)',
  items:['spwillow'],tags:K('temperate..cold','subhumid','yes',['Cwb','Dfb'],{alien:false,native:false,heat:[-20,20],stations:['terraces','polynya']})}] ;
SPECIES.forEach((S,i)=>{S.i=i;});
SIPHON.HARVEST={
 woollysiphon:HV('none (a hollow trunk)',[],false,'Machine-wax: the pelt is harvested by the siphon-ropers and rendered in copper kettles into amber ingots (lubricant, waterproofing, candles).'),
 siphonfelt:HV('none',[],false,'Cut and dried it is bedding and the ropers\' padding.'),
 suturegall:HV('none',['the wax bulbs (rendered, not eaten)'],false,'Rendered with the pelt: a cleaner, paler wax.'),
 waxpot:HV('none',['condensed maar-water (boiled)'],false,'Cistern cup holding condensed drip-water under the woolly siphons; rendered into amber sealing wax and waterproof caulk.'),
 bellowsroot:HV('none',[],true,'Cured pneumatic bladders stitched into smithy bellows and airtight reagent flasks; bitter root sap brewed as a chest physic.'),
 acidventcollar:HV('none',[],false,'Scraped sulfur-wax rind refined as an alchemical reagent, vulcanizing flux and yellow ochre pigment.'),
 chimneyspore:HV('waxy stalk fuel',[],false,'Hollow wax-sheathed stalks harvested whole as slow-burning caravan torches and tinder fuel.'),
 condensateveil:HV('none',[],false,'Waxed curtain threads spun into waterproof survey cordage, snare twine and tallow wicks.'),
 rimwaxcrust:HV('none',[],false,'Dark hydrocarbon wax scraped from exposed basalt rims and melted into frost-proof boot grease and chain lacquer.'),
 frostsiphon:HV('none',[],true,'Dense winter-cured wax fleece prized for insulated roper mittens and frostbite balm.'),
 polygonrib:HV('none',[],false,'Spongy hydrocarbon cord split and twisted into rot-proof pack-saddle rope and stone-wall insulation.'),
 rimefeatherbush:HV('brushwood fuel',[],false,'Wax-impregnated wire twigs that catch a spark in sleet; bundled by caravan drovers as storm fuel and stiff brooms.'),
 polynyabladder:HV('none',['steamed inner pith (famine ration)'],false,'Buoyant wax bladders cured whole as net floats on Lake Ostrukh and rendered into clear waterproofing grease.'),
 braidstraw:HV('waxed straw thatch',['tender spring shoots'],false,'Hollow wax-coated culms woven into waterproof granary thatch, winnowing mats and qanat siphon pipes.'),
 cushionmoss:HV('none',[],false,'Dried cushions stuffed into pack-saddles and boot linings.'),
 rocklichen:HV('none',[],true,'Boiled with alum for a fast orange wool dye and wound wash.'),
 screesedge:HV('thatch',[],false,'Cut in late summer for byre litter and plaited fodder baskets.'),
 bluewillow:HV('withies (baskets)',[],true,'Supple basket withies; willow bark steeped as a fever tea.')};
SPECIES.forEach(S=>{S.tags.harvest=SIPHON.HARVEST[S.key];});
const byKey={},byItem={};SPECIES.forEach(S=>{byKey[S.key]=S;S.items.forEach(it=>{byItem[it]=S;});});
SIPHON.byKey=byKey;
SIPHON.CROP_ITEMS={grain:'spgrain',pulse:'sppulse',tuber:'sptuber'};
SIPHON.speciesOfItem=it=>byItem[it]||null;
SIPHON.plantOfItem=it=>{if(byItem[it])return byItem[it];const c=SIPHON.CROP_OF&&SIPHON.CROP_OF[it];return c?{name:c.name+' (a crop: kits/crops '+c.id+')',tags:null}:null;};
// ---------------------------------------------------------------- textures and materials. The library swaps in by slot (BIO.libSwap, materials.json); every
// material starts with a non-null procedural fallback (TX.white CanvasTexture on surfaces, BIO.alphaTex DataTexture on cards) so external readers without
// the siphon pack (biomes/slabfields) never error or trigger BIO.sootItems.
const TX={};
TX.white=BIO.canvasTex(2,2,(g,w,h)=>{g.fillStyle='#ffffff';g.fillRect(0,0,w,h);});
TX.strand=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<46;k++){const x0=S*((k*37)%100)/100,w=2+(k%3);g.strokeStyle='rgba(170,120,60,1)';g.lineWidth=w;
 g.beginPath();g.moveTo(x0,0);g.quadraticCurveTo(x0+((k*13)%9-4)*3,S*.5,x0+((k*7)%11-5)*4,S*(.6+.38*((k*29)%100)/100));g.stroke();}},[170,120,60]);
TX.veil=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<38;k++){const x0=S*(.06+.88*((k*43)%100)/100),y1=S*(.55+.42*((k*31)%100)/100),xm=x0+((k*11)%7-3)*2.5;
 g.strokeStyle='rgba(210,162,88,1)';g.lineWidth=1.8+(k%2);g.beginPath();g.moveTo(x0,0);g.quadraticCurveTo(xm,y1*.5,x0+((k*17)%9-4)*2,y1);g.stroke();
 for(let b=1;b<=3;b++){const t=b*.27,bx=x0+(xm-x0)*t*.7,by=y1*t;g.fillStyle='rgba(235,192,112,1)';g.beginPath();g.ellipse(bx,by,2.6,3.8,0,0,TAU);g.fill();}}},[210,162,88]);
TX.sedge=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<70;k++){const x0=S*(.35+.3*((k*37)%100)/100),a=-.9+1.8*((k*53)%100)/100;g.strokeStyle='rgba(200,190,150,1)';g.lineWidth=2;
 g.beginPath();g.moveTo(x0,S);g.quadraticCurveTo(x0+a*S*.15,S*.5,x0+a*S*.35,S*(.05+.25*((k*17)%100)/100));g.stroke();}},[200,190,150]);
TX.willow=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<180;k++){const x=S*((k*61)%100)/100,y=S*((k*29+7)%100)/100;g.fillStyle='rgba(150,170,190,1)';g.beginPath();g.ellipse(x,y,2.5,7,(k%7)*.5,0,TAU);g.fill();}},[150,170,190]);
TX.rimebush=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<34;k++){const x0=S*(.42+.16*((k*29)%100)/100),a=-1.1+2.2*((k*47)%100)/100,x1=x0+a*S*.36,y1=S*(.08+.4*((k*19)%100)/100);
 g.strokeStyle='rgba(182,152,102,1)';g.lineWidth=2.2;g.beginPath();g.moveTo(x0,S);g.quadraticCurveTo(x0+a*S*.16,S*.58,x1,y1);g.stroke();
 for(let b=1;b<=3;b++){const t=b*.26,bx=x0+(x1-x0)*t,by=S-(S-y1)*t,sd=(b%2?1:-1)*(8+b*3);g.lineWidth=1.5;g.beginPath();g.moveTo(bx,by);g.lineTo(bx+sd,by-10);g.stroke();}}},[182,152,102]);
TX.braidstraw=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<54;k++){const x0=S*(.32+.36*((k*37)%100)/100),a=-.55+1.1*((k*59)%100)/100,x1=x0+a*S*.24,y1=S*(.04+.26*((k*23)%100)/100);
 g.strokeStyle='rgba(206,174,104,1)';g.lineWidth=2.6;g.beginPath();g.moveTo(x0,S);g.quadraticCurveTo(x0+a*S*.1,S*.48,x1,y1);g.stroke();
 if(k%3===0){g.fillStyle='rgba(224,194,124,1)';g.beginPath();g.ellipse(x1,y1+4,2.8,8,a*.3,0,TAU);g.fill();}}},[206,174,104]);
TX.crop=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<40;k++){const x0=S*(.2+.6*((k*41)%100)/100);g.strokeStyle='rgba(200,180,110,1)';g.lineWidth=2;g.beginPath();g.moveTo(x0,S);g.lineTo(x0+((k*7)%9-4)*5,S*.15);g.stroke();
 g.fillStyle='rgba(220,200,120,1)';g.beginPath();g.ellipse(x0+((k*7)%9-4)*5,S*.18,4,14,0,0,TAU);g.fill();}},[200,180,110]);
const solid=()=>{const m=BIO.solidMat?BIO.solidMat(TX.white):new T3.MeshLambertMaterial({color:0xffffff,map:TX.white});m.vertexColors=true;return m;};
const std=(r,o)=>new T3.MeshStandardMaterial(Object.assign({color:0xffffff,map:TX.white,roughness:r,metalness:0,vertexColors:true},o||{}));
const M=SIPHON.M={
 fleece:solid(),felt:solid(),gall:std(.32),waxpot:std(.28),bellows:solid(),ventcollar:solid(),chimneyspore:std(.38),
 rimcrust:solid(),polyrib:solid(),cushion:solid(),lichen:solid(),steambladder:std(.26),solid:solid(),
 strand:BIO.leafMat(TX.strand,'sp-strand',{aN:true,swayW:'(position.y)',swayA:.05}),
 veil:BIO.leafMat(TX.veil,'sp-veil',{aN:true,swayW:'(-position.y)',swayA:.04}),
 rimebush:BIO.leafMat(TX.rimebush,'sp-rimebush',{aN:true,swayW:'1.0',swayA:.04}),
 braidstraw:BIO.leafMat(TX.braidstraw,'sp-braidstraw',{aN:true,swayW:'1.0',swayA:.07}),
 sedge:BIO.leafMat(TX.sedge,'sp-sedge',{aN:true,swayW:'1.0',swayA:.10}),
 willow:BIO.leafMat(TX.willow,'sp-willow',{aN:true,swayW:'1.0',swayA:.05}),
 grain:BIO.leafMat(TX.crop,'sp-grain',{aN:true,swayW:'1.0',swayA:.08}),
 pulse:BIO.leafMat(TX.crop,'sp-pulse',{aN:true,swayW:'1.0',swayA:.04}),
 tuber:BIO.leafMat(TX.crop,'sp-tuber',{aN:true,swayW:'1.0',swayA:.03})};
SIPHON.SWAP=BIO.libSwap('siphon',M);
// ---------------------------------------------------------------- the items (single-line BIO.def calls; sward: false on xeno cards)
BIO.def('spfleece',BIO.fung.bladder({swell:.8,neck:.9,pleats:16,pleatA:.14,seg:16,rings:5,h:1}),M.fleece,{label:'Woolly siphon (machine-wax pelt)'});
BIO.def('spfringe',BIO.fung.fringe({n:4,r:1,w:.42}),M.strand,{attrs:['aN'],sward:false,label:'Woolly siphon (hanging fleece)'});
BIO.def('spfelt',BIO.fung.crust({lobes:5,lobeA:.35,seg:9,rings:1}),M.felt,{label:'Siphon felt'});
BIO.def('spfelthum',BIO.fung.cap({form:'dome',h:.45,seg:10,rings:3,lump:.45,under:'none',seed:9851}),M.felt,{label:'Siphon felt (hummock)'});
BIO.def('spgall',BIO.fung.bladder({swell:.9,neck:.35,pleats:5,pleatA:.06,seg:10,rings:5,h:1.2}),M.gall,{cliff:true,label:'Suture gall'});
BIO.def('spwaxpot',BIO.fung.bladder({swell:.72,neck:.78,pleats:12,pleatA:.11,seg:14,rings:6,h:1.15,seed:9853}),M.waxpot,{label:'Wax-pot cistern'});
BIO.def('spwaxpotlip',BIO.fung.cap({form:'funnel',h:.34,seg:12,rings:3,wav:8,wavA:.05,under:'pores',poreK:.65,rIn:.35,seed:9853}),M.waxpot,{label:'Wax-pot cistern (rim)'});
BIO.def('spbellows',BIO.fung.bladder({swell:.62,neck:.32,pleats:14,pleatA:.16,seg:14,rings:7,h:1.25,seed:9854}),M.bellows,{label:'Bellows-root bladder'});
BIO.def('spbellowsvalve',BIO.fung.tube({n:1,r:.28,hMin:1,spread:0,seg:8,rimK:1.25,inK:.45,seed:9855}),M.bellows,{label:'Bellows-root (valve)'});
BIO.def('spventcollar',BIO.fung.crust({lobes:7,lobeA:.32,seg:14,rings:3,crustK:.78,seed:9856}),M.ventcollar,{label:'Sulfur-wax vent collar'});
BIO.def('spventflue',BIO.fung.tube({n:4,r:.16,hMin:.45,spread:.28,seg:7,rimK:1.35,inK:.4,seed:9857}),M.ventcollar,{label:'Sulfur-wax vent collar (chimneylets)'});
BIO.def('spchimneyspore',BIO.fung.tube({n:3,r:.14,hMin:.55,spread:.22,seg:8,rimK:1.3,inK:.42,seed:9858}),M.chimneyspore,{label:'Chimney-spore candle'});
BIO.def('spchimneycap',BIO.fung.cap({form:'dome',h:.55,seg:9,rings:3,ribs:6,ribK:.78,under:'pores',poreK:.6,seed:9859}),M.waxpot,{label:'Chimney-spore candle (wax collar)'});
BIO.def('spveilanchor',BIO.fung.bracket({arc:Math.PI*.9,seg:8,thick:.28,droop:.12,wav:4,wavA:.04,seed:9860}),M.gall,{cliff:true,label:'Condensate-veil (holdfast)'});
BIO.def('spveil',BIO.fung.fringe({n:4,r:.28,w:.38}),M.veil,{attrs:['aN'],cliff:true,sward:false,label:'Condensate-veil curtain'});
BIO.def('sprimcrust',BIO.fung.crust({lobes:6,lobeA:.36,seg:12,rings:3,crustK:.68,seed:9861}),M.rimcrust,{cliff:true,label:'Rim-wax thermal crust'});
BIO.def('sprimbead',BIO.fung.cap({form:'dome',h:.42,seg:8,rings:2,lump:.35,under:'none',seed:9862}),M.gall,{cliff:true,label:'Rim-wax thermal crust (bead)'});
BIO.def('spfrostsiphon',BIO.fung.bladder({swell:.85,neck:.48,pleats:10,pleatA:.12,seg:12,rings:5,h:.85,seed:9863}),M.fleece,{label:'Dwarf frost-siphon'});
BIO.def('spfrostlip',BIO.fung.cap({form:'funnel',h:.28,seg:10,rings:2,under:'none',rIn:.25,seed:9864}),M.gall,{label:'Dwarf frost-siphon (pore)'});
BIO.def('sppolyrib',BIO.fung.cap({form:'dome',h:.36,seg:10,rings:3,ribs:8,ribK:.82,lump:.38,under:'none',seed:9865}),M.polyrib,{label:'Frost-polygon cord-rib'});
BIO.def('sppolynode',BIO.fung.pod({tip:.25,h:.9,seg:8,rings:4}),M.gall,{label:'Frost-polygon cord-rib (node)'});
BIO.def('sprimebush',BIO.geo.clump(),M.rimebush,{attrs:['aN'],sward:false,label:'Rime-feather wirebush'});
BIO.def('sprimestem',BIO.fung.tube({n:4,r:.09,hMin:.5,spread:.16,seg:6,rimK:1.1,inK:.5,seed:9866}),M.chimneyspore,{label:'Rime-feather wirebush (rootstock)'});
BIO.def('spsteambladder',BIO.fung.pod({tip:.2,h:1.25,seg:12,rings:6}),M.steambladder,{label:'Steam-lead wax bladder'});
BIO.def('spsteamcollar',BIO.fung.crust({lobes:6,lobeA:.28,seg:12,rings:2,crustK:.8,seed:9867}),M.steambladder,{label:'Steam-lead wax bladder (rosette)'});
BIO.def('spbraidstraw',BIO.geo.clump(),M.braidstraw,{attrs:['aN'],sward:false,label:'Wax-sheathed braid-straw'});
BIO.def('spbraidsheath',BIO.fung.tube({n:6,r:.07,hMin:.45,spread:.24,seg:6,rimK:1.2,inK:.45,seed:9868}),M.chimneyspore,{label:'Wax-sheathed braid-straw (culms)'});
BIO.def('spcushion',BIO.fung.cap({form:'dome',h:.5,seg:7,rings:2,lump:.5,under:'none',seed:9852}),M.cushion,{label:'Cushion moss'});
BIO.def('splichen',BIO.fung.crust({lobes:5,lobeA:.4,seg:8,rings:1}),M.lichen,{cliff:true,label:'Orange rock lichen'});
BIO.def('spsedge',BIO.geo.clump(),M.sedge,{attrs:['aN'],label:'Scree sedge'});
BIO.def('spwillow',BIO.geo.clump(),M.willow,{attrs:['aN'],sward:false,label:'Dwarf blue willow'});
BIO.def('spgrain',BIO.geo.clump(),M.grain,{attrs:['aN'],sward:false,label:'Grain (a crop)'});
BIO.def('sppulse',BIO.geo.clump(),M.pulse,{attrs:['aN'],sward:false,label:'Pulse (a crop)'});
BIO.def('sptuber',BIO.geo.clump(),M.tuber,{attrs:['aN'],sward:false,label:'Tuber (a crop)'});
['spfringe','spveil','sprimebush','spbraidstraw','spwillow','spgrain','sppulse','sptuber'].forEach(n=>{if(BIO.defs[n])BIO.defs[n].sward=false;});
})();
