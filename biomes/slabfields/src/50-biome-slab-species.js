// ================================================================= THE SLABFIELDS — species (data + kit items; PLAN.md section 9)
// The Anvil's foot is a dry bench (141 mm, Dsc, +8 degC mean at 3.3 km) where a landslide has laid a field of rubble and blocks. What lives here
// answers what the apron gives: SHADE and DAMP (the voids under and north of the blocks keep their snowmelt: ferns), WATER (the spring line at the
// toe: reed), BARE ROCK (lichen on every block), and the bench's dry ground between (bunch grass; the high country's cushions, read in place from
// biomes/oidong: OIDONG.buildHigh). All four are Earth's kinds, as PLAN.md section 9 has them for the aprons ("talus flora read from the highland
// kits"): no neighbour kit that has them is built yet (the Siphon Pits' is on its own branch; the Loom-Chasms' only planned), so the kit carries
// them until one does, as biomes/highrift carries its tussock. Fauna are the fauna kit's (vertebrate-grade hexapods, never insects).
// Tags follow the project rule (climate / aridity / abyssal / riparian / Koppen) plus `native`. Everything here is DATA and kit definitions;
// placement is 60-biome-slab-place.js.
BIO.kit('slabfields');   // this kit's own registry of items and buckets (core/biome: kits)
var SLAB={SITES:SLAB_SITES};
(function(){const {TAU,clamp,smooth}=BIO.fn;
const T3=BIO.host.THREE,C=h=>new T3.Color(h);SLAB.C=C;
const K=(c,a,r,kp,o)=>Object.assign({climate:c,aridity:a,abyssal:false,riparian:r,koppen:kp,holy:false,shared:null,alien:false,native:false},o||{});
const HV=(wood,edible,medicinal,note)=>({wood,edible:edible||[],medicinal:!!medicinal,note:note||''});
// ---------------------------------------------------------------- palettes (sRGB hex; the colour maths is the core's)
const PAL=SLAB.PAL={
 fern:[0x5e7a46,0x6a8a4e,0x50683e,0x748e56],reed:[0x8a8a52,0x9a9860,0x7a7c48,0xa8a46c],grass:[0xb0a070,0xbcae7e,0xa49464,0xc4b688],
 lichen:[0xc8823a,0xd89448,0xb8b4a8,0xa8a89c,0x9ca46a,0xd8c860],
 voidlung:[0x7a6884,0x8a7894,0x6a5a74,0x94849c],rubblelace:[0xb8c4bc,0xc8d2ca,0xa6b4ac],
 chasmcup:[0xa88a48,0xb89a56,0x947a40,0x7e8a52],dusttube:[0x8e8476,0x9e9484,0x7e766a],
 co2bell:[0x6e7844,0x7e8650,0x5e683a,0x8a7e4a],seepcrust:[0xc46e38,0xd47e44,0x548a84,0x649a92],
 pateracoral:[0x7e9478,0x8ea486,0x6e846a,0x96a68c],tiltmoss:[0x4e7a4a,0x5e8a56,0x6e7a44],
 scarspore:[0xd4b23c,0xe0be48,0xc2a232],tiltcush:[0x727e5c,0x828e6a,0x647052],
 jointcord:[0x8a6c54,0x9a7c62,0x7a5e48],shalebract:[0xc8b482,0xd6c492,0xb8a474]};
// ---------------------------------------------------------------- the species
const X=(c,a,r,kp)=>K(c,a,r,kp,{alien:true,native:true});
const SPECIES=SLAB.SPECIES=[
 {key:'voidfern',name:'Void fern',how:'a low fern in the gaps and on the north side of the apron\'s blocks, where the shade keeps the snowmelt into summer: the one soft green on the rubble',
  items:['slfern'],tags:K('cold-temperate','semiarid','no',['Dsc','Dsb','ET'])},
 {key:'seepreed',name:'Seep reed',how:'reed in the hollows of the spring line at the apron\'s toe, where the rubble\'s water rises',
  items:['slreed'],tags:K('cold-temperate','semiarid','yes',['Dsc','Dsb'])},
 {key:'bunchgrass',name:'Bench bunchgrass',how:'needle grass in tufts on the bench\'s dry ground, thinning onto the apron\'s finer rubble',
  items:['slgrass'],tags:K('cold-temperate','semiarid','no',['Dsc','Dsb','BSk','ET'])},
 {key:'blocklichen',name:'Block lichen',how:'crusts of orange, grey and yellow-green on every block and on the rubble\'s larger stones; the oldest rings date a block\'s fall',
  items:['sllichen'],tags:K('polar','semiarid','no',['Dsc','Dsb','ET','EF'])},
 {key:'voidlung',name:'Apron void-bladder',how:'a pleated grey-violet CO2-fixing fungoid bladder wedged in the cool, damp air pockets beneath sturzstrom basalt blocks',
  items:['slvoidlung'],tags:X('cold-temperate','semiarid','no',['Dsc','Dsb','ET'])},
 {key:'rubblelace',name:'Sturzstrom lace-mat',how:'a pale dew-catching mycelial lace sheet bridging the shaded gaps between freshly collapsed basalt boulders',
  items:['slrubblelace'],tags:X('cold-temperate','semiarid','no',['Dsc','Dsb','ET'])},
 {key:'chasmcup',name:'Block-shadow chalice',how:'clustered ochre-sage condensate cups beneath block overhangs that catch slow snowmelt drip through dry summers',
  items:['slchasmcup'],tags:X('cold-temperate','semiarid','no',['Dsc','Dsb','ET'])},
 {key:'dusttube',name:'Basalt dust-chimney',how:'hollow mineral-crusted breather tubes rising 0.3-0.8 m out of CO2-pooling rubble hollows to vent heavy gas',
  items:['sldusttube'],tags:X('cold-temperate','semiarid','no',['Dsc','Dsb','BSk'])},
 {key:'co2bell',name:'Gas-hollow bell',how:'leathery bronze-olive domes ringing CO2-choked fault-foot hollows where warm fault gas pools on still nights',
  items:['slco2bell'],tags:X('cold-temperate','subhumid','yes',['Dsc','Dsb','BSk'])},
 {key:'seepcrust',name:'Iron-seep rim-crust',how:'rust-and-verdigris mineral-precipitating shelf collars lining cold and warm fault-foot springs along the apron toe',
  items:['slseepcrust'],tags:X('cold-temperate','subhumid','yes',['Dsc','Dsb','BSk'])},
 {key:'pateracoral',name:'Fault-seep coral',how:'branched knobby silica-fungoid tufts anchored to wet spring cobbles along the bradyseismic seep line',
  items:['slpateracoral'],tags:X('cold-temperate','subhumid','yes',['Dsc','Dsb','BSk'])},
 {key:'tiltmoss',name:'Bradyseismic felt',how:'velvety emerald-bronze water-band felt tracking slow tilting shoreline shifts round fault-foot seeps and pools',
  items:['sltiltmoss'],tags:X('cold-temperate','subhumid','yes',['Dsc','Dsb','BSk'])},
 {key:'scarspore',name:'Fresh-scar pioneer',how:'bright sulphur-ochre micro-domes that colonize freshly fractured basalt blocks and collapse scars within a single season',
  items:['slscarspore'],tags:X('polar','arid..semiarid','no',['Dsc','Dsb','BSk','ET'])},
 {key:'tiltcush',name:'Tilted-slab cushion',how:'wind-planed terraced cushions gripping the exposed basalt benches and tilted pahoehoe ramps off the rubble',
  items:['sltiltcush'],tags:X('cold-temperate','semiarid','no',['Dsc','Dsb','BSk','ET'])},
 {key:'jointcord',name:'Basalt-joint runner',how:'segmented leathery root-cords wedged deep into polygonal cooling joints across tilted flood-basalt slabs',
  items:['sljointcord'],tags:X('cold-temperate','arid..semiarid','no',['Dsc','Dsb','BSk','ET'])},
 {key:'shalebract',name:'Bench rattle-pod',how:'papery clustered dry-steppe spore-pods rising from fine basalt grit on the open bench between boulders',
  items:['slshalebract'],tags:X('cold-temperate','semiarid','no',['Dsc','Dsb','BSk'])}];
SPECIES.forEach((S,i)=>{S.i=i;});
SLAB.HARVEST={voidfern:HV('none',['fiddleheads (spring)'],false,'Shaded snowmelt fern of the apron voids.'),
 seepreed:HV('thatch and matting',[],false,'Spring-line reed woven into screens and mats.'),
 bunchgrass:HV('thatch (and bedding)',[],false,'Dry bench bunchgrass used for fodder and bedding.'),
 blocklichen:HV('none',[],true,'Boiled, an orange dye; its rings tell how long a block has lain.'),
 voidlung:HV('none',[],true,'Spongy CO2-void bladder dried as respiratory poultice and tinder.'),
 rubblelace:HV('cordage (fine spun mat fibre)',[],false,'Shaded mycelial lace peeled in sheets for dew-cloths and bandages.'),
 chasmcup:HV('none',['sweet condensate water (sipped in drought)'],false,'Chalice cups hold clean meltwater deep under the apron blocks.'),
 dusttube:HV('hollow dry tubes (blowpipes, bellows nozzles)',[],false,'Mineral-crusted breather tubes cut for hearth bellows.'),
 co2bell:HV('none',[],true,'Leathery gas-hollow dome; its presence warns travellers of night CO2 pools.'),
 seepcrust:HV('none',[],false,'Iron-and-copper-rich seep collar crushed as ochre-teal mineral pigment.'),
 pateracoral:HV('none',[],true,'Branched silica-fungoid tuft ground as fine abrasive and astringent powder.'),
 tiltmoss:HV('caulking felt',[],false,'Dense shoreline felt packed into stone-wall joints and roof seams.'),
 scarspore:HV('none',[],false,'Bright ochre pioneer domes yielding yellow wool dye and dating fresh rockfalls.'),
 tiltcush:HV('fuel (dried resinous cushion)',[],false,'Wind-hardened slab cushion burned as slow high-altitude camp fuel.'),
 jointcord:HV('tough lashings (split joint-cords)',[],false,'Leathery cooling-joint runners braided into pack straps.'),
 shalebract:HV('tinder (dry papery pods)',['parched spore-meal (famine food)'],false,'Papery dry-bench spore pods harvested for dry tinder.')};
SPECIES.forEach(S=>{S.tags.harvest=SLAB.HARVEST[S.key];});
const byKey={};SPECIES.forEach(S=>byKey[S.key]=S);SLAB.byKey=byKey;
SLAB.plantOfItem=it=>{for(const S of SPECIES)if(S.items.indexOf(it)>=0)return S;return null;};
// ---------------------------------------------------------------- textures and materials (a card's procedural map is the fallback when the pack is absent:
// the library card swaps in by its slot, BIO.libSwap, materials.json: fern -> card.fern, reed -> card.reed, grass -> card.stipa)
const TX={};
const blades=(r,g,b,n,curl)=>BIO.alphaTex(256,(c,S)=>{for(let k=0;k<n;k++){const x0=S*(.3+.4*((k*37)%100)/100),a=-.9+1.8*((k*53)%100)/100;c.strokeStyle='rgba('+r+','+g+','+b+',1)';c.lineWidth=2;
 c.beginPath();c.moveTo(x0,S);c.quadraticCurveTo(x0+a*S*curl,S*.5,x0+a*S*curl*2.2,S*(.05+.25*((k*17)%100)/100));c.stroke();}},[r,g,b]);
TX.grass=blades(190,176,130,70,.15);TX.reed=blades(150,150,96,40,.05);
TX.fern=BIO.alphaTex(256,(c,S)=>{c.strokeStyle='rgba(96,130,74,1)';for(let k=0;k<9;k++){const a=-1.1+2.2*k/8;c.lineWidth=2;c.beginPath();c.moveTo(S*.5,S);
 const ex=S*.5+Math.sin(a)*S*.45,ey=S-Math.cos(a)*S*.85;c.lineTo(ex,ey);c.stroke();for(let j=1;j<9;j++){const t=j/9,px=S*.5+(ex-S*.5)*t,py=S+(ey-S)*t,l=S*.07*(1-t*.6);
 c.beginPath();c.moveTo(px,py);c.lineTo(px+Math.cos(a)*l,py+Math.sin(a)*l);c.moveTo(px,py);c.lineTo(px-Math.cos(a)*l,py-Math.sin(a)*l);c.stroke();}}},[96,130,74]);
const wTex=BIO.canvasTex(2,2,(g,w,h)=>{g.fillStyle='#ffffff';g.fillRect(0,0,w,h);});
const solid=()=>{const m=BIO.solidMat?BIO.solidMat(wTex):new T3.MeshLambertMaterial({color:0xffffff,map:wTex});m.vertexColors=true;return m;};
const M=SLAB.M={
 grass:BIO.leafMat(TX.grass,'sl-grass',{aN:true,swayW:'1.0',swayA:.10}),
 reed:BIO.leafMat(TX.reed,'sl-reed',{aN:true,swayW:'.8',swayA:.08}),
 fern:BIO.leafMat(TX.fern,'sl-fern',{aN:true,swayW:'.4',swayA:.03}),
 solid:solid()};
SLAB.SWAP=BIO.libSwap('slabfields',M);
// ---------------------------------------------------------------- the items (single-line BIO.def calls for check_cells.py)
BIO.def('slfern',BIO.geo.clump(),M.fern,{label:'Void fern',attrs:['aN']});
BIO.def('slreed',BIO.geo.clump(),M.reed,{label:'Seep reed',attrs:['aN']});
BIO.def('slgrass',BIO.geo.clump(),M.grass,{label:'Bench bunchgrass',attrs:['aN']});
BIO.def('sllichen',BIO.fung.cap({form:'disc',h:.06,seg:9,rings:2,lump:.4,under:'none',seed:51301}),M.solid,{label:'Block lichen'});
BIO.def('slvoidlung',BIO.fung.bladder({swell:.92,neck:.48,pleats:9,pleatA:.10,seg:10,rings:4,h:.78,seed:51303}),M.solid,{label:'Apron void-bladder'});
BIO.def('slrubblelace',BIO.fung.crust({lobes:7,lobeA:.38,seg:10,rings:2,seed:51305}),M.solid,{label:'Sturzstrom lace-mat'});
BIO.def('slchasmcup',BIO.fung.cap({form:'funnel',h:.48,seg:8,rings:2,wav:5,wavA:.05,under:'none',stem:{h:.4,r:.16,seg:5},seed:51307}),M.solid,{label:'Block-shadow chalice'});
BIO.def('sldusttube',BIO.fung.tube({n:4,r:.07,hMin:.48,spread:.24,seg:5,rimK:1.25,inK:.5,seed:51309}),M.solid,{label:'Basalt dust-chimney'});
BIO.def('slco2bell',BIO.fung.bladder({swell:.85,neck:.42,pleats:6,pleatA:.07,seg:9,rings:4,h:.9,seed:51311}),M.solid,{label:'Gas-hollow bell'});
BIO.def('slseepcrust',BIO.fung.bracket({arc:Math.PI*1.15,seg:7,thick:.20,droop:.08,wav:4,wavA:.07,lump:.06,seed:51313}),M.solid,{label:'Iron-seep rim-crust'});
BIO.def('slpateracoral',BIO.fung.tube({n:6,r:.055,hMin:.38,spread:.36,seg:5,rimK:1.35,inK:.6,seed:51315}),M.solid,{label:'Fault-seep coral'});
BIO.def('sltiltmoss',BIO.fung.crust({lobes:6,lobeA:.30,seg:9,rings:1,seed:51317}),M.solid,{label:'Bradyseismic felt'});
BIO.def('slscarspore',BIO.fung.cap({form:'dome',h:.42,seg:8,rings:2,lump:.32,under:'none',seed:51319}),M.solid,{label:'Fresh-scar pioneer'});
BIO.def('sltiltcush',BIO.fung.cap({form:'dome',h:.52,seg:9,rings:3,ribs:7,ribK:.85,lump:.18,under:'none',seed:51321}),M.solid,{label:'Tilted-slab cushion'});
BIO.def('sljointcord',BIO.fung.crust({lobes:5,lobeA:.42,seg:8,rings:1,seed:51323}),M.solid,{label:'Basalt-joint runner'});
BIO.def('slshalebract',BIO.fung.pod({tip:.32,h:1.15,seg:6,rings:3,seed:51325}),M.solid,{label:'Bench rattle-pod'});
})();
